setwd(dirname(rstudioapi::getActiveDocumentContext()$path))

options(stringAsFactors = FALSE ) 
library(readr)
library(dplyr)
library(stringr)
library(tidyr)
library(quanteda)
library(topicmodels)
library(slam)
library(ggplot2)
library(quanteda.textstats)

set.seed(1)

files <- list.files(
  "../data/raw_texts/raw_texts",
  pattern = "\\.txt$",
  full.names = TRUE,
  recursive = TRUE
)

scripts_df <- tibble(
  title = tools::file_path_sans_ext(basename(files)),
  text  = sapply(files, read_file)
)

clean_title <- function(x){
  x %>%
    tolower() %>% 
    gsub("_[0-9]+$", "", .) %>% 
    gsub("[^a-z0-9 ]", "", .) %>% 
    trimws()
}

scripts_df$title_clean <- clean_title(scripts_df$title) 
metadata <- 
  read.csv("../data/movie_metadata/movie_meta_data.csv")
metadata$title_clean <- clean_title(metadata$title)
# 1️⃣ Prüfen ob Scripts Duplikate haben
scripts_df %>% 
  count(title_clean) %>% 
  filter(n > 1) 

# Falls Duplikate vorhanden → entfernen 
scripts_df_clean <- scripts_df %>% 
  group_by(title_clean) %>%
  slice(1) %>% 
  ungroup() 
# 2⃣ Metadata Duplikate entfernen 
metadata_clean <- metadata %>% 
  group_by(title_clean) %>% 
  slice(1) %>% 
  ungroup()

# 3️ Sauberer 1:1Join
merged_df <- inner_join( scripts_df_clean, metadata_clean, by = "title_clean" )
cat("Number of merged films:", nrow(merged_df), "\n")
merged_df <- inner_join(
  scripts_df_clean,
  metadata_clean,
  by = "title_clean"
)

saveRDS(merged_df, "../results/merged_df.rds") 
# 4️ Kontrollcheck
any(duplicated(merged_df$title_clean))

dim(merged_df)
dim(scripts_df) 
dim(metadata)
#TOKENISIERUNG
corpus_all <- corpus(
  merged_df$text,
  docnames = merged_df$title_clean
)
custom_stopwords <- c(
  "int","ext","day","night","continued",
  "door","shot","close","cut","fade",
  "br","car","house",
  "function","var","https","http",
  "font","align","content","icon","cont",
  "script","pov","pink","blue","yellow","also","bam",
  
  # screenplay artefacts
  "yeah","okay","hey","uh","um","hmm",
  "dont","cant","im","youre","thats",
  "look","looks","see","know","back",
  "one","now","get","got","going","try"
)

tokens_all <- corpus_all %>%
  tokens(remove_punct = TRUE,
         remove_numbers = TRUE,
         remove_symbols = TRUE) %>%
  tokens_tolower()

# nur Wörter mit mindestens 3 Buchstaben
tokens_all <- tokens_keep(tokens_all,
                          pattern = "^[a-z]{3,}$",
                          valuetype = "regex")

tokens_all <- tokens_remove(tokens_all, stopwords("en"))
tokens_all <- tokens_remove(tokens_all, custom_stopwords)


name_words <- c(
  # sehr häufige männliche Namen
  "jack","john","james","jim","jimmy","joe","tom","tony","dan","danny",
  "dave","david","mike","mark","matt","paul","peter","sam","steve",
  "brian","bruce","chris","kevin","ryan","eric","adam","eddie","ray",
  "larry","phil","ron","ted","doug","don","jerry","fred","wayne",
  "alan","neil","barry","graham","oliver","ethan","martin","simon",
  "henry","edward","marcus","carter","bob", "lincoln", "kane", "sheppard", "daniel", "ian", "weber", "robbie","manny","tim", "alex","mitch",
  "les", "gabriel", "clyde", "jacob", "bond", "marty", "thomas", "william", "scott", "jason", "chuck", "robin",
  # weibliche Namen
  "mary","anna","annie","anne","sarah","kate","katie","amy","emma",
  "lisa","lily","jill","carol","diana","rachel","helen","elizabeth",
  "grace","emily","rose","wendy","vivian","beth","audrey","abby","kelly", "kathy","lena", "peyton", "louise","hannah","ann","sheryl",
  "alice", "karen", "betty", "joan", "maggie",
  
  # häufige Script-Rollenbezeichnungen
  "mom","dad","sir","lady","mrs","miss","doctor", "cameraman", "captain","ops"
)
tokens_all <- tokens_remove(tokens_all, name_words)

top_words <- textstat_frequency(dfm(tokens_all), n = 300)

remove_words <- top_words$feature


DTM <- tokens_all %>%
  tokens_remove(remove_words) %>%
  dfm() %>%
  dfm_trim(min_docfreq = 5)

DTM <- DTM[rowSums(DTM) > 0, ]
library(tidytext)

tidy_dtm <- tidy(DTM)

saveRDS(tidy_dtm, "../results/tidy_dtm.rds")


K <- 25

lda_model <- LDA(
  DTM,
  k = K,
  method = "Gibbs",
  control = list(
    iter = 500,
    seed = 1,
    alpha = 0.02
  )
)

tmResult <- posterior(lda_model)

beta  <- tmResult$terms
theta <- tmResult$topics

top5terms <- terms(lda_model, 5)
topicNames <- apply(top5terms, 2, paste, collapse = " ")

topic_summary <- data.frame(
  topic = 1:K,
  label = topicNames
)

print(topic_summary)

saveRDS(theta, "../results/theta.rds")
saveRDS(beta, "../results/beta.rds")
saveRDS(topicNames, "../results/topicNames.rds")
saveRDS(lda_model, "../results/lda_model.rds")
