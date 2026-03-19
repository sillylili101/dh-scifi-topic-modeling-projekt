# DH Topic Modeling Sci-Fi

Projektarbeit Digital Humanities – Topic Modeling auf Filmskripten

## Daten
Die Filmskripte (raw_texts) stammen von Kaggle und müssen separat selbst 
heruntergeladen werden:
https://www.kaggle.com/datasets/gufukuro/movie-scripts-corpus 

## Achtung
merged_df.rds überschreitet das GitHub-Dateilimit (100MB) und ist somit
nicht enthalten. Sie wird durch Ausführen von der Datei vorverarbeitung.R 
automatisch neu erstellt.

## Skripte
- vorverarbeitung.R: Textvorverarbeitung und LDA-Training des Models
- analysis.R: Visualisierungen durch Statistiken/Heatmaps

## Ergebnisse
Alle RDS-Dateien und Grafiken sind  im Ordner results/ vorhanden
