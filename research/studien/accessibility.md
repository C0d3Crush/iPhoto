# Accessibility: VoiceOver, Zielgrößen, Kontrast (Stand 2026-12-23)

## Quellen
| Quelle | Gelesen | Belastbarkeit |
|---|---|---|
| Morris, Johnson, Bennett, Cutrell (2018): *Rich Representations of Visual Content for Screen Reader Users*, CHI. [PDF](https://www.microsoft.com/en-us/research/wp-content/uploads/2018/01/images_chi_two_appendices.pdf) | S. 1–4 (Abstract, Einleitung, Forschungsstand, Entwurf) | Begutachtet; Evaluation (n=14 laut Abstract) nicht gelesen |
| W3C: [WCAG 2.2, 2.5.8 Target Size](https://www.w3.org/WAI/WCAG22/Understanding/target-size-minimum.html) | Abruf-Zusammenfassung | Web-Norm |
| W3C: [WCAG 2.2, 1.4.3 Contrast](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html) | Abruf-Zusammenfassung | Web-Norm |
| W3C: [WCAG 2.2, 4.1.2 Name, Role, Value](https://www.w3.org/WAI/WCAG22/Understanding/name-role-value.html) | Abruf-Zusammenfassung | Web-Norm |

## Erkenntnisse (allgemein)
- Ohne Alternativtext sagt ein Screenreader nur „Bild“ oder überspringt es (Morris).
- Bedienelemente brauchen programmatisch bestimmbaren Namen, Rolle und Zustand (WCAG 4.1.2).
- Zeigerziele mindestens 24×24 CSS-px, Ausnahmen u. a. bei genügend Abstand (WCAG 2.5.8).
- Textkontrast mindestens 4,5:1, großer Text 3:1 (WCAG 1.4.3).

## Bezug zu iPhoto
WCAG gilt für Web-Inhalte; hier als Maßstab übertragen.

| Befund | Status | Verweis |
|---|---|---|
| Beschreibung der Thumbnails | fehlt | #225 |
| Name, Rolle, Zustand eigener Bedienelemente | fehlt | #226 |
| Zielgrößen | teilweise (Filter-Kreuz, Chevron zu klein; Sterne 32 pt erfüllt) | #227 |
| Textkontrast | nicht geprüft (nicht gemessen) | – |

## Offen
Weder mit VoiceOver noch mit Kontrastmessung in der laufenden App geprüft. Apple HIG nicht gelesen.
