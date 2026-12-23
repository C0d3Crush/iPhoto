# Paarvergleich und Rating-Verfahren (Stand 2026-12-23)

## Quellen
| Quelle | Gelesen | Belastbarkeit |
|---|---|---|
| Mantiuk, Tomaszewska, Mantiuk (2012): *Comparison of four subjective methods for image quality assessment*, CGF 31(8). [PDF](https://www.cl.cam.ac.uk/~rkm38/pdfs/mantiuk12cfms.pdf) | S. 1–6 | kontrolliert; Bildqualität, nicht persönliche Vorliebe |
| Cosley, Lam, Albert, Konstan, Riedl (2003): *Is Seeing Believing?*, CHI. [PDF](https://www.cs.cornell.edu/~danco/research/papers/conform-chi2003.pdf) | Volltext | drei Experimente, 536 Personen; Filme |
| Perez-Ortiz, Mantiuk (2017): *A practical guide and software for analysing pairwise comparison experiments*. [arXiv](https://arxiv.org/abs/1712.03686) | nur Abstract | Methodenleitfaden |
| Mikhailiuk et al. (2020): *Active Sampling for Pairwise Comparisons …*. [arXiv](https://arxiv.org/abs/2004.05691) | nur Abstract | Algorithmik |
| Zürn et al. (2019), siehe [culling.md](culling.md) | Volltext | qualitativ, n=10 |

## Erkenntnisse (allgemein)
- Erzwungene Wahl zwischen zwei Bildern hatte die kleinste Messvarianz und war bei mäßiger Zahl an Bedingungen am zeiteffizientesten (Mantiuk).
- Sortierende Paarauswahl konzentriert Vergleiche auf ähnliche Bedingungen und spart Durchgänge; Sitzungen waren gegen Ermüdung auf 30 min begrenzt (Mantiuk).
- Bei teuren Vergleichen lohnt die Wahl informativer Paare (Mikhailiuk).
- Angezeigte Vorhersagen ziehen Urteile an, auch falsche (Cosley).
- Vergleiche über verschiedene Motive wirkten teils unfair (Zürn).

## Bezug zu iPhoto
| Befund | Status | Verweis |
|---|---|---|
| Paarvergleich als Verfahren | erfüllt | – |
| Informative Paare | erfüllt (ELO-Nähe, wenig verglichene zuerst) | – |
| Begrenzung gegen Ermüdung | teilweise (Tageslimit je Bild, keine Sitzungsgrenze) | kein Issue, Nutzen unklar |
| Ausgewogene Bildposition | fehlt | #213 |
| Urteil ohne angezeigten Wert | fehlt | #214 |
| Vergleich innerhalb ähnlicher Bilder | fehlt | #215 |
| Synchroner Zoom im Duell | fehlt | kein Issue, keine Studie gesucht oder gefunden |

## Offen
Nicht gezielt gesucht: Positionseffekte beim Vergleich eigener Fotos, Ermüdung bei Vorlieben-Urteilen. #165 (Undo stellt Paar wieder her) ist laut Code womöglich schon umgesetzt, nicht zur Laufzeit geprüft.
