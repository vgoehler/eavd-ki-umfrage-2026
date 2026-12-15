# KI im Studium: Umfrage EAVD (Dezember 2026)

Quarto-Website mit den zusammengefassten Ergebnissen der Kurzumfrage in der Lehrveranstaltung EAVD an der TU Bergakademie Freiberg. Auswertung in R (tidyverse), Umgebung per renv.

Der Datensatz ist nicht Teil dieses Repositorys. Die Seite zeigt nur zusammengefasste Werte, Gruppen unter fünf Personen werden zusammengelegt, Zeitstempel und Freitexte entfernt.

## Bauen

```sh
Rscript -e 'renv::restore()'   # einmalig, Pakete in die Projektbibliothek
make check                     # rendern und _site/ gegen die Rohdaten prüfen
make publish                   # nach GitHub Pages, Branch gh-pages
```

Erwartet den LimeSurvey-Export unter `../results/results-survey512176.csv`.

`lehrender.csv` enthält die Antworten des Lehrenden zum Vergleich. Leere Werte erscheinen in keiner Grafik.
