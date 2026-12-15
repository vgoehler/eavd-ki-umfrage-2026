# EAVD-Umfrage: Quarto-Bericht. Rendern immer lokal, die Rohdaten liegen in ../results/.

.PHONY: help render preview check publish snapshot

help:  ## diese Übersicht
	@grep -E '^[a-z]+:.*##' $(MAKEFILE_LIST) | awk -F':.*## ' '{printf "  %-10s %s\n", $$1, $$2}'

render:  ## Seite nach _site/ bauen
	quarto render

preview:  ## lokale Vorschau mit Neuladen
	quarto preview

check: render  ## _site/ auf Zeitstempel, Seeds und Freitexte aus den Rohdaten prüfen
	python3 -I check_site.py

publish: check  ## nach GitHub Pages (Branch gh-pages), nur wenn check sauber ist
	quarto publish gh-pages --no-render --no-prompt

snapshot:  ## renv.lock nach Paketänderungen aktualisieren
	Rscript -e 'renv::snapshot(prompt = FALSE)'
