# UI-Ist-Analyse (Stand 2026-12-23, v1.137.5)

Nur aus dem Code abgeleitet, die App wurde nicht ausgeführt.

## Ansichten
- Bildbereich mit Zoom (`ZoomableScrollView`), Thumbnail-Strip, Liste, Vollgitter, Sidebar, Inspector-Panels
- Vergleich (Duell zweier Bilder mit ELO, Tageslimit), Duplikate, Ähnliche, Unschärfe, Augen zu, Personen
- Moduswahl als Overlay mit Kacheln aus Icon, Titel, Untertitel und Farbe (`ModeSwitcherView.swift:159-195`)
- Panelbreiten und Strip-Höhe werden gespeichert

## Kernabläufe
- **Import:** ⌘I oder Drag & Drop, Fortschritt in der Sidebar
- **Sichten:** Pfeiltasten, ⌘/⇧-Klick für Mehrfachauswahl, ⌘F Suche
- **Bewerten:** 0–5 Sterne, P/X, Farb-Labels
- **Vergleichen:** ← links, → rechts, ↑ gleich, ↓ neues Paar (`ImageViewModel.swift:561-568`)
- **Bearbeiten:** Regler-Abschnitte mit Auto/Reset/Bypass, Crop, Kurven, lokale Anpassungen, Inpaint
- **Export:** Sheet mit Format, Qualität, Umfang, Ziel, Fortschrittszähler

## Verifizierte Auffälligkeiten
1. **Fehler bleiben bei geladenem Bild unsichtbar:** `viewModel.errorMessage` wird nur angezeigt, wenn kein Bild da ist (`ContentView.swift:525-547`). Betrifft z. B. Speicherfehler (`ImageViewModel+Save.swift:49`).
2. **Uneinheitlicher Wirkbereich:** `toggleFlag` wirkt auf die Mehrfachauswahl, `setRating(_:)` und `setColorLabel` nur auf das aktuelle Bild (`ImageViewModel+Ratings.swift:11-49`). Ob ein Aufrufer das ausgleicht, ist noch zu prüfen.
3. **Kein Undo für Bewertung, Flag, Label:** `performUndo` kennt Anpassungen, Vergleich und Papierkorb (`ImageViewModel+Adjustments.swift:117-131`).
4. **Bestätigung trotz Undo:** Der interne Papierkorb fragt modal nach (`ImageViewModel+Selection.swift:52-61`), obwohl er wiederherstellbar und per ⌘Z rückgängig zu machen ist.
5. **Kein automatisches Weiterspringen beim Bewerten:** Es wird nur weitergeschaltet, wenn das Bild aus der Ansicht fällt (`advanceIfCurrentExcluded`).
6. **Accessibility:** Keine `.accessibility*`-Modifier in `Sources/`; vorhanden sind `.help()`-Tooltips.
7. **Kleine Schrift und Ziele:** Untertitel 11 pt, Schließen-Icon 14 pt mit 8 pt Padding (`ModeSwitcherView.swift:132-135`).

## Noch zu prüfen
- Abbrechen bei langem Export oder Import (kein Mechanismus gefunden, nicht gezielt geprüft)
- Auffindbarkeit der Tastenkürzel ohne Kontextmenü
- Verhalten in der laufenden App (Layout, Kontrast, VoiceOver)
