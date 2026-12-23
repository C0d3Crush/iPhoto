# Wahrgenommene Latenz beim Bildwechsel (Stand 2026-12-23)

## Quellen
| Quelle | Gelesen | Belastbarkeit |
|---|---|---|
| Liu, Heer (2014): *The Effects of Interactive Latency on Exploratory Visual Analysis*, IEEE TVCG. [PDF](https://idl.cs.washington.edu/files/2014-Latency-InfoVis.pdf) | S. 1–3 (Abstract, Methode) | Experiment, n=16; Datenanalyse, nicht Fotos |
| Nielsen Norman Group: [Response Times: The 3 Important Limits](https://www.nngroup.com/articles/response-times-3-important-limits/) | Abruf-Zusammenfassung | Richtlinie, ältere Faustwerte |

## Erkenntnisse (allgemein)
- Etwa 0,1 s wirkt unmittelbar, 1 s hält den Gedankenfluss, ab 10 s braucht es Fortschrittsanzeige und Abbruch (NN/g).
- 500 ms Zusatzlatenz senkten Nutzeraktivität und Datenabdeckung; frühe Verzögerung wirkte nach (Liu, Heer; Ergebnisse laut Abstract).

## Bezug zu iPhoto
Messwerte: `iphoto-cli perf switch` über das gesamte lokale Log (mehrere Versionen).

| Befund | Status | Verweis |
|---|---|---|
| Erster Frame unter 0,1 s | erfüllt im Median (cache-hit, thumbnail-hit ca. 9 ms) | – |
| Scharfes Bild unter 1 s | teilweise (preview-cached/-decoded Median über 2 s) | #144 (bestand) |
| Zeit bis zum scharfen Bild messbar | fehlt | #222 |
| Nachbarn vorladen | erfüllt laut Code (`prefetchAdjacent`, Preview-Prewarming) | #124 noch offen, womöglich erledigt |

## Offen
Keine Studie gesucht-und-gefunden, wie ein unscharfer Platzhalter das Beurteilen von Fotos beeinflusst.
