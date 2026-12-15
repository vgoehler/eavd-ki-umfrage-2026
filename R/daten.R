# Daten laden, rekodieren und auswerten.
#
# Die Rohdaten liegen außerhalb des Repos in ../results/ und werden nie mit
# veröffentlicht. Jede Seite des Berichts lädt diese Datei mit source("R/daten.R").

suppressPackageStartupMessages({
  library(dplyr)
  library(tidyr)
  library(readr)
  library(forcats)
  library(stringr)
  library(ggplot2)
})

ROHDATEN <- "../results/results-survey512176.csv"

# Anwesende in der Veranstaltung am 14.12.2026, in der die Umfrage lief.
ANWESEND <- 44

# Gruppen unter dieser Größe werden nicht einzeln ausgewiesen.
MIN_GRUPPE <- 5

# ------------------------------------------------------------------ Labels

STUDIENGANG <- c(
  S01 = "Bachelor Additive Fertigung", S02 = "Bachelor Angewandte Naturwissenschaft",
  S03 = "Bachelor Geologie / Mineralogie", S04 = "Bachelor Geoökologie",
  S05 = "Bachelor Industriearchäologie", S06 = "Bachelor Materialwissenschaft und Werkstofftechnologie",
  S07 = "Bachelor Space Resources", S08 = "Bachelor Umweltsystemwissenschaften - Geoökologie",
  S09 = "Bachelor Wirtschaftsingenieurwesen", S10 = "Diplom Advanced Components",
  S11 = "Diplom Fahrzeugbau", S12 = "Diplom Geoingenieurwesen",
  S13 = "Diplom Geotechnik und Bergbau", S14 = "Diplom Geotechnik, Bergbau und Geo-Energiesysteme",
  S15 = "Diplom Markscheidewesen und Angewandte Geodäsie", S16 = "Diplom Materialwissenschaft und Werkstofftechnologie",
  S17 = "Diplom Nanotechnologie", S18 = "Diplom Werkstoffwissenschaft und Werkstofftechnologie",
  S19 = "Diplom Wirtschaftsingenieurwesen", S20 = "Master Energie- und Ressourcenwirtschaft"
)

ZUSTIMMUNG <- c("stimme nicht zu", "stimme eher nicht zu", "stimme eher zu", "stimme voll zu")

DL_STUNDEN <- c(
  "1" = "keine", "2" = "weniger als 1 Stunde", "3" = "1 bis 3 Stunden",
  "4" = "3 bis 5 Stunden", "5" = "mehr als 5 Stunden", "9" = "kann ich nicht sagen"
)

KI_HAEUFIGKEIT <- c("1" = "nie", "2" = "seltener als monatlich", "3" = "monatlich",
                    "4" = "wöchentlich", "5" = "täglich")

DL_ITEMS <- c(
  DL13 = "Ich nutze im Rahmen meines Studiums gerne frei zugängliche digitale Lernangebote.",
  DL14 = "Die digitalen Angebote der Lehrenden im Rahmen meines Studiums sind interessant.",
  DL15 = "Die digitalen Angebote der Lehrenden bereichern die Präsenzlehre.",
  DL16 = "Ich würde mir wünschen, dass die Lehrenden mehr digitale Angebote entwickeln.",
  DL18 = "Ich bevorzuge interaktive digitale Angebote gegenüber solchen, die nur Wissen darstellen."
)

KIZ_ITEMS <- c(
  Z01 = "Inhalte erklären lassen", Z02 = "Übungsaufgaben lösen", Z03 = "Prüfungsvorbereitung",
  Z04 = "Texte schreiben oder überarbeiten", Z05 = "Übersetzen",
  Z06 = "Daten auswerten oder Diagramme erstellen", Z07 = "Code schreiben", Z08 = "Recherche"
)

KH_ITEMS <- c(
  KH03 = "Ich prüfe, ob die Antworten einer KI fachlich stimmen.",
  KH04 = "Mir ist klar, wann ich KI in meinen Lehrveranstaltungen nutzen darf und wann nicht.",
  KH05 = "Wenn ich eine Antwort der KI für falsch halte, widerspreche ich ihr.",
  KH06 = "Bei der Arbeit mit KI entscheide ich, welche ihrer Vorschläge ich übernehme."
)

MAILS_ITEMS <- tibble::tribble(
  ~item, ~bereich, ~facette, ~text,
  "M01", "AI Literacy", "Detect AI", "Ich kann erkennen, ob ich es mit einer Anwendung zu tun habe, die auf KI basiert.",
  "M03", "AI Self-Efficacy", "Learning", "Obwohl es häufig neue KI-Anwendungen gibt, gelingt es mir, mein Wissen und meine Fähigkeiten aktuell zu halten.",
  "M04", "AI Self-Competency", "Emotion Regulation", "Ich kann damit umgehen, wenn mich Interaktionen mit KI frustrieren oder ängstigen.",
  "M05", "AI Literacy", "AI Ethics", "Ich kann abwägen, welche Konsequenzen die Nutzung von KI für die Gesellschaft hat.",
  "M07", "AI Literacy", "Apply AI", "Ich kann KI sinnvoll einsetzen, um meine Ziele zu erreichen.",
  "M08", "AI Self-Efficacy", "Problem-Solving", "Auch anstrengende und komplizierte Aufgaben bei der Zusammenarbeit mit künstlicher Intelligenz kann ich in der Regel gut lösen.",
  "M09", "AI Self-Competency", "Persuasion Literacy", "Ich kann verhindern, dass KI mich in meinen Entscheidungen beeinflusst.",
  "M10", "AI Literacy", "Understand AI", "Ich kann einschätzen, welche Vor- und Nachteile der Einsatz einer KI mit sich bringt."
)

# Lösungsschlüssel AILIT-S, siehe Statistik_Praxisumfrage/Auswertungsanleitung_SNAIL_AILIT.md
AILIT_KEY <- c(r374q0 = "AI01a", r588q0 = "AI02b", r177q0 = "AI03a", r350q0 = "AI04a",
               r268q0 = "AI06c", r1023q0 = "AI07b", r942q0 = "AI08d", r347q0 = "AI09b",
               r15q0 = "AI10b")
AILIT_REIHENFOLGE <- c("AI05c", "AI05d", "AI05a", "AI05b", "AI05e")
AILIT_THEMA <- c(
  r374q0 = "1 Anwendungsbereiche von KI", r588q0 = "2 Teilgebiete von KI",
  r177q0 = "3 KI schlägt Expert:innen", r350q0 = "4 überwachtes vs. unüberwachtes Lernen",
  r768q0 = "5 Schritte beim überwachten Lernen", r268q0 = "6 Einfluss der Entwickler:innen",
  r1023q0 = "7 Was das Verhalten bestimmt", r942q0 = "8 nicht repräsentative Trainingsdaten",
  r347q0 = "9 Black-Box-Problematik", r15q0 = "10 Risiko Predictive Policing"
)

# ------------------------------------------------------------------ Laden

roh <- read_delim(ROHDATEN, delim = ";", col_types = cols(.default = col_character()),
                  na = c(""), progress = FALSE)

n_gestartet <- nrow(roh)

# Nur abgeschlossene Fragebögen. Zeitstempel, Seed und Freitexte werden sofort
# entfernt und sind in keiner weiteren Tabelle vorhanden.
daten <- roh |>
  filter(!is.na(submitdate)) |>
  select(-any_of(c("id", "submitdate", "lastpage", "startlanguage", "seed",
                   "startdate", "datestamp", "STG01[other]", "KIZ[other]", "WUNSCH")),
         -ends_with("Time"), -starts_with("groupTime"), -any_of("interviewtime")) |>
  mutate(person = row_number())

n_freitext <- sum(!is.na(roh$WUNSCH[!is.na(roh$submitdate)]) &
                    str_trim(roh$WUNSCH[!is.na(roh$submitdate)]) != "")

n <- nrow(daten)

# ------------------------------------------------------------------ Person

person <- daten |>
  transmute(
    person,
    abschluss = case_when(
      STG01 == "-oth-" ~ "anderer Studiengang",
      TRUE ~ word(STUDIENGANG[STG01], 1)
    ),
    studiengang = coalesce(unname(STUDIENGANG[STG01]), "anderer Studiengang"),
    semester = factor(case_when(
      SEM01 %in% c("1", "2") ~ "1. oder 2.",
      SEM01 %in% c("3", "4") ~ "3. oder 4.",
      SEM01 == "5" ~ "5. und höher"
    ), levels = c("1. oder 2.", "3. oder 4.", "5. und höher"))
  ) |>
  # Kleine Studiengänge fallen in "weitere <Abschluss>", damit niemand einzeln erkennbar ist.
  add_count(studiengang, name = "n_sg") |>
  mutate(studiengang_gruppe = if_else(n_sg >= MIN_GRUPPE, studiengang,
                                      paste("weitere", abschluss))) |>
  select(-n_sg)

# Bleibt danach eine Gruppe zu klein, geht sie in der kleinsten "weitere"-Gruppe auf.
repeat {
  groessen <- count(person, studiengang_gruppe)
  zu_klein <- groessen |> filter(n < MIN_GRUPPE) |> slice_min(n, n = 1, with_ties = FALSE)
  if (nrow(zu_klein) == 0 || nrow(groessen) < 2) break
  ziel <- groessen |>
    filter(studiengang_gruppe != zu_klein$studiengang_gruppe,
           str_starts(studiengang_gruppe, "weitere")) |>
    slice_min(n, n = 1, with_ties = FALSE)
  if (nrow(ziel) == 0) ziel <- groessen |> filter(studiengang_gruppe != zu_klein$studiengang_gruppe) |>
      slice_min(n, n = 1, with_ties = FALSE)
  neu <- paste(ziel$studiengang_gruppe, "und andere")
  person <- person |>
    mutate(studiengang_gruppe = if_else(studiengang_gruppe %in% c(zu_klein$studiengang_gruppe,
                                                                  ziel$studiengang_gruppe),
                                        neu, studiengang_gruppe))
}

# ------------------------------------------------------------------ Skalen

likert_lang <- function(prefix, items) {
  daten |>
    select(person, all_of(paste0(prefix, "[", names(items), "]"))) |>
    pivot_longer(-person, names_to = "item", values_to = "wert") |>
    mutate(item = str_remove_all(item, paste0("^", prefix, "\\[|\\]$")),
           wert = as.integer(wert)) |>
    filter(!is.na(wert)) |>
    mutate(antwort = factor(ZUSTIMMUNG[wert], levels = ZUSTIMMUNG),
           text = unname(items[item]))
}

dl <- likert_lang("DL", DL_ITEMS)
kh <- likert_lang("KH", KH_ITEMS)

ki_nutzung <- daten |>
  transmute(person, haeufigkeit = factor(KI_HAEUFIGKEIT[KIN01], levels = KI_HAEUFIGKEIT))

dl_stunden <- daten |>
  transmute(person, stunden = factor(DL_STUNDEN[DL05], levels = DL_STUNDEN))

kiz <- daten |>
  filter(KIN01 != "1") |>
  select(person, all_of(paste0("KIZ[", names(KIZ_ITEMS), "]"))) |>
  pivot_longer(-person, names_to = "item", values_to = "gewaehlt") |>
  mutate(item = str_remove_all(item, "^KIZ\\[|\\]$"),
         zweck = unname(KIZ_ITEMS[item]),
         gewaehlt = !is.na(gewaehlt) & gewaehlt == "Y")

mails <- daten |>
  select(person, starts_with("MAILS[")) |>
  pivot_longer(-person, names_to = "item", values_to = "wert") |>
  mutate(item = str_remove_all(item, "^MAILS\\[|\\]$"), wert = as.integer(wert)) |>
  left_join(MAILS_ITEMS, by = "item")

mails_person <- mails |>
  group_by(person, bereich) |>
  summarise(wert = mean(wert, na.rm = TRUE), .groups = "drop")

mails_gesamt <- mails |>
  group_by(person) |>
  summarise(mails = mean(wert, na.rm = TRUE), .groups = "drop")

# ------------------------------------------------------------------ AILIT

ailit <- bind_rows(
  lapply(names(AILIT_KEY), \(col) tibble(person = daten$person, aufgabe = col,
                                         richtig = coalesce(daten[[col]] == AILIT_KEY[[col]], FALSE))),
  tibble(person = daten$person, aufgabe = "r768q0",
         richtig = Reduce(`&`, lapply(1:5, \(i) coalesce(daten[[paste0("r768q0[", i, "]")]] ==
                                                          AILIT_REIHENFOLGE[i], FALSE))))
) |>
  mutate(thema = factor(AILIT_THEMA[aufgabe], levels = AILIT_THEMA))

ailit_person <- ailit |>
  group_by(person) |>
  summarise(punkte = sum(richtig), .groups = "drop")

# ------------------------------------------------------------------ Lehrender

# Die eigenen Antworten des Lehrenden zum Vergleich, öffentlich im Repo.
# Leere Werte erscheinen in keiner Grafik.
LEHRENDER_NAME <- "Volker Göhler"
LEHRENDER_LABEL <- paste("Antwort von", LEHRENDER_NAME)

lehrender <- read_csv("lehrender.csv", col_types = cols(.default = col_character()),
                      progress = FALSE) |>
  filter(!is.na(wert), str_trim(wert) != "")
lw <- setNames(lehrender$wert, lehrender$item)

hat_lehrender <- function(items) any(items %in% names(lw))
lehrender_wert <- function(item) unname(lw[item])
lehrender_zahl <- function(item) suppressWarnings(as.numeric(lehrender_wert(item)))

# ------------------------------------------------------------------ Darstellung

FARBE <- "#257de0"
FARBEN_ZUSTIMMUNG <- c("stimme nicht zu" = "#c43a3b", "stimme eher nicht zu" = "#f2a3a3",
                       "stimme eher zu" = "#84b9f3", "stimme voll zu" = "#1757ac")

theme_set(
  theme_minimal(base_size = 12) +
    theme(panel.grid.minor = element_blank(),
          panel.grid.major.y = element_blank(),
          plot.title.position = "plot",
          legend.position = "top",
          legend.title = element_blank(),
          axis.title = element_text(colour = "#666666"),
          axis.text = element_text(colour = "#191919"))
)

prozent <- function(x, digits = 0) {
  format(round(100 * x, digits), decimal.mark = ",", nsmall = digits) |> paste0(" %")
}

zahl <- function(x, digits = 1) format(round(x, digits), decimal.mark = ",", nsmall = digits)

# Gestapelte Balken für Zustimmungsskalen, Ablehnung links, Zustimmung rechts.
# Die Antwort des Lehrenden sitzt als Raute in der Mitte ihres Segments.
likert_plot <- function(df) {
  anteile <- df |>
    count(item, text, antwort, .drop = FALSE) |>
    group_by(item, text) |>
    mutate(anteil = n / sum(n)) |>
    arrange(antwort, .by_group = TRUE) |>
    mutate(
      p = setNames(anteil, as.character(antwort)),
      xmin = case_when(antwort == ZUSTIMMUNG[1] ~ -(anteil + p[ZUSTIMMUNG[2]]),
                       antwort == ZUSTIMMUNG[2] ~ -anteil,
                       antwort == ZUSTIMMUNG[3] ~ 0,
                       antwort == ZUSTIMMUNG[4] ~ p[ZUSTIMMUNG[3]]),
      xmax = xmin + anteil,
      zustimmung = p[ZUSTIMMUNG[3]] + p[ZUSTIMMUNG[4]]
    ) |>
    ungroup() |>
    select(-p) |>
    mutate(label = fct_reorder(str_wrap(text, 45), zustimmung),
           y = as.numeric(label))
  marker <- anteile |>
    filter(as.character(as.integer(antwort)) == lehrender_wert(item)) |>
    mutate(x = (xmin + xmax) / 2,
           x = if_else(xmin == xmax, xmin, x))
  g <- ggplot(anteile) +
    geom_rect(aes(xmin = xmin, xmax = xmax, ymin = y - 0.35, ymax = y + 0.35, fill = antwort),
              colour = "white", linewidth = 0.5) +
    geom_vline(xintercept = 0, colour = "#666666", linewidth = 0.4) +
    scale_fill_manual(values = FARBEN_ZUSTIMMUNG, breaks = ZUSTIMMUNG, drop = FALSE) +
    scale_y_continuous(breaks = seq_along(levels(anteile$label)), labels = levels(anteile$label),
                       expand = expansion(add = 0.5)) +
    scale_x_continuous(labels = \(x) paste0(abs(round(100 * x)), " %"),
                       limits = c(-1, 1), breaks = seq(-1, 1, 0.25)) +
    labs(x = "Anteil der Antworten (links Ablehnung, rechts Zustimmung)", y = NULL) +
    guides(fill = guide_legend(nrow = 2, order = 1))
  lehrender_marker(g, marker, aes(x = x, y = y))
}

# Raute mit weißem Ring für die Antwort des Lehrenden.
lehrender_marker <- function(g, df, mapping, size = 4) {
  if (nrow(df) == 0) return(g)
  g +
    geom_point(data = df, mapping = mapping, shape = 23, size = size + 1.5,
               fill = "white", colour = "white", inherit.aes = FALSE) +
    geom_point(data = df, mapping = modifyList(mapping, aes(shape = LEHRENDER_LABEL)),
               size = size, fill = "#191919", colour = "white", stroke = 0.8,
               inherit.aes = FALSE) +
    scale_shape_manual(values = setNames(23, LEHRENDER_LABEL)) +
    guides(shape = guide_legend(order = 2))
}

# Balken für eine Einfachauswahl, die Kategorie des Lehrenden trägt die Raute.
kategorie_plot <- function(df, var, item, codes, xlab) {
  zaehl <- df |> count({{ var }}, .drop = FALSE) |> mutate(anteil = n / sum(n))
  names(zaehl)[1] <- "kat"
  marker <- zaehl |> filter(as.character(kat) %in% unname(codes[lehrender_wert(item)])) |>
    mutate(x = if_else(anteil == 0, 0.04 * max(zaehl$anteil), anteil / 2))
  g <- ggplot(zaehl, aes(x = anteil, y = fct_rev(kat))) +
    geom_col(fill = FARBE, width = 0.7) +
    geom_text(aes(label = n), hjust = -0.4, size = 3.5, colour = "#666666") +
    scale_x_continuous(labels = scales::label_percent(suffix = " %"), expand = expansion(mult = c(0.03, 0.12))) +
    labs(x = xlab, y = NULL)
  lehrender_marker(g, marker, aes(x = x, y = fct_rev(kat)))
}

# Tabelle der Anteile je Item, als Tabellenansicht zu den Grafiken.
likert_tabelle <- function(df) {
  df |>
    count(text, antwort, .drop = FALSE) |>
    group_by(text) |>
    mutate(n_item = sum(n), anteil = prozent(n / n_item)) |>
    ungroup() |>
    select(Aussage = text, n = n_item, antwort, anteil) |>
    pivot_wider(names_from = antwort, values_from = anteil)
}
