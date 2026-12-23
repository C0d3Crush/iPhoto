# Fehlerrückmeldung und Systemstatus (Stand 2026-12-23)

## Quellen
| Quelle | Gelesen | Belastbarkeit |
|---|---|---|
| Harrison, Amento, Kuznetsov, Bell (2007): *Rethinking the Progress Bar*, UIST. [PDF](https://chrisharrison.net/projects/progressbars/ProgBarHarrison.pdf) | Volltext | Experiment, n=22, Balken von 5,5 s |
| McCrickard, Catrambone, Chewar, Stasko (2003): *Establishing tradeoffs that leverage attention for utility*, IJHCS 58. [PDF](https://faculty.cc.gatech.edu/~john.stasko/papers/ijhcs03.pdf) | S. 1–3 | Nebenanzeigen, nicht Fehlermeldungen |
| Nielsen Norman Group: [Ten Usability Heuristics](https://www.nngroup.com/articles/ten-usability-heuristics/) | Abruf-Zusammenfassung | Richtlinie, keine Evidenz |

## Erkenntnisse (allgemein)
- Pausen und Verlangsamung gegen Ende lassen Vorgänge länger wirken; beschleunigende Balken wirken schneller (Harrison).
- Bei Vorgängen mit bekanntem Umfang und stabilem Fortschritt genügt laut Autoren der normale lineare Balken (Harrison).
- Meldungen wägen Unterbrechung, Reaktion und Verständnis gegeneinander ab (McCrickard).
- Status soll zeitnah sichtbar sein; Fehler in Klartext mit Lösungsvorschlag (NN/g).

## Bezug zu iPhoto
| Befund | Status | Verweis |
|---|---|---|
| Fortschritt bei langen Aufgaben | erfüllt (Ladeleiste, Export-Zähler) | – |
| Fortschrittsbalken-Verlauf | nicht relevant (bekannter Umfang) | – |
| Fehler sichtbar | teilweise (nur ohne Bild) | #216 |
| Export-Ergebnis mit Fehlerliste | erfüllt | – |
| Abbrechen wirkt wie beschriftet | fehlt beim Export | #217 |
| Inpaint abbrechen | fehlt | #189 (bestand bereits) |

## Offen
Keine kontrollierte Studie zur Platzierung von Fehlermeldungen in Desktop-Apps gefunden (kurze Suche). Verhalten nicht in der laufenden App geprüft.
