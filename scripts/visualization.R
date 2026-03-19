
library(dplyr)
library(tidyr)
library(stringr)
library(ggplot2)

lda_model <- readRDS("lda_model.rds")
merged_df <- readRDS("merged_df.rds")
theta <- readRDS("theta.rds")
beta <- readRDS("beta.rds")
topicNames <- readRDS("topicNames.rds")
tidy_dtm <- readRDS("tidy_dtm.rds")

K <- length(topicNames)

topic_summary <- data.frame(
  topic = 1:K,
  label = topicNames
)

print(topic_summary)




theta_df <- as.data.frame(theta)
theta_df$title_clean <- rownames(theta_df)

theta_genres <- left_join(
  theta_df,
  merged_df %>% select(title_clean, genres),
  by = "title_clean"
)

genre_topic_summary <- theta_genres %>%
  separate_rows(genres, sep = ", ") %>%
  group_by(genres) %>%
  summarise(across(where(is.numeric), mean),
            .groups = "drop")

saveRDS(genre_topic_summary, "genre_topic_summary.rds")

genre_long <- genre_topic_summary %>%
  pivot_longer(-genres,
               names_to = "topic",
               values_to = "avg_gamma")

ggplot(genre_long,
       aes(x = topic,
           y = genres,
           fill = avg_gamma)) +
  geom_tile() +
  scale_fill_gradient(low = "white",
                      high = "darkred") +
  theme_minimal() +
  theme(axis.text.y = element_text(size = 8))

genre_long <- genre_long %>%
  mutate(topic = as.numeric(topic)) %>%
  arrange(topic)

colnames(theta_df)

list.files()
scifi_docs <- theta_genres %>%
  filter(str_detect(genres, "Sci-Fi"))


scifi_means <- scifi_docs %>%
  summarise(across(where(is.numeric), mean))
print(scifi_means)

alien_docs <- theta_df %>%
  filter(title_clean %in% c("arrival", "annihilation", "war of the worlds"))

alien_long <- alien_docs %>%
  pivot_longer(-title_clean,
               names_to = "topic",
               values_to = "gamma")

top_alien_topics <- alien_long %>%
  group_by(title_clean) %>%
  slice_max(gamma, n = 5)

print(top_alien_topics)


colnames(theta_df)




library(ggplot2)
library(tidytext)

tidy_dtm %>%
  filter(document %in% c("arrival","annihilation","war of the worlds")) %>%
  group_by(document) %>%
  slice_max(count, n = 25) %>%
  ggplot(aes(count, reorder_within(term, count, document), fill = document)) +
  geom_col(show.legend = FALSE) +
  facet_wrap(~document, scales = "free") +
  scale_y_reordered()


library(dplyr)

top_words <- tidy_dtm %>%
  filter(document %in% c("arrival","annihilation","war of the worlds")) %>%
  group_by(document) %>%
  slice_max(count, n = 15)


print(top_words, n = 50)   # zeigt bis zu 50 Zeilen





alien_docs <- theta_df %>%
  filter(title_clean %in% c(
    "arrival",
    "annihilation",
    "war of the worlds"
  ))

alien_long <- alien_docs %>%
  pivot_longer(
    -title_clean,
    names_to = "topic",
    values_to = "gamma"
  )

ggplot(
  alien_long,
  aes(
    x = topic,
    y = title_clean,
    fill = gamma
  )
) +
  geom_tile() +
  scale_fill_gradient(
    low = "white",
    high = "darkblue"
  ) +
  theme_minimal()




