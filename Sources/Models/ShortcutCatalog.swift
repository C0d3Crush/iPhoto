import Foundation

// Einzige Liste aller Tastenkürzel — für Übersicht (App) und `iphoto-cli shortcuts`.
enum ShortcutCatalog {
    static let groups: [(category: String, entries: [(action: String, keys: String)])] = [
        ("Navigation", [
            ("Nächstes Bild", "→"), ("Vorheriges Bild", "⌘←"),
            ("Zeile nach oben / unten", "↑ / ↓"), ("Fokus zur Seitenleiste", "←"),
            ("Fokus zurück zum Bild (aus der Seitenleiste)", "→"),
            ("Album in der Seitenleiste wechseln", "↑ / ↓"),
            ("Ansicht wählen", "⌘M"), ("Suchen", "⌘F"), ("Inspector ein-/ausblenden", "⌥⌘I"),
        ]),
        ("Auswahl", [
            ("Auswahl erweitern", "⇧← → ↑ ↓"), ("Alle auswählen", "⌘A"),
        ]),
        ("Zoom und Ansicht", [
            ("Vergrößern", "⌘="), ("Verkleinern", "⌘−"), ("Originalgröße", "⌘0"),
            ("Original ein-/ausblenden", "\\"),
        ]),
        ("Drehen", [
            ("90° links drehen", "⌘["), ("90° rechts drehen", "⌘]"),
        ]),
        ("Bewertung", [
            ("Als Pick markieren", "P"), ("Als Abgelehnt markieren", "X"),
            ("Bewertung 1–5", "1 – 5"), ("Bewertung entfernen", "0"),
        ]),
        ("Farblabel", [
            ("Label Rot", "6"), ("Label Gelb", "7"), ("Label Grün", "8"), ("Label Blau", "9"),
        ]),
        ("Vergleichsmodus", [
            ("Linkes / rechtes Bild gewinnt", "← / →"), ("Gleich gut", "↑"), ("Nächstes Paar", "↓"),
        ]),
        ("Inpaint-Maske", [
            ("Radieren", "⌥ + Ziehen"), ("Letzten Strich zurücknehmen", "⌘Z"),
        ]),
        ("Datei", [
            ("Projekte", "⌘⇧P"), ("Importieren", "⌘I"), ("Exportieren", "⌘E"),
            ("In Papierkorb (im Album: aus Album entfernen)", "⌘⌫"), ("Alle entfernen", "⌘⇧D"),
        ]),
        ("Speicher", [
            ("Als Backup sichern", "⌘B"), ("Sichern & Original in Papierkorb", "⌘⇧B"),
            ("Papierkorb leeren", "⌘⇧⌫"), ("Duplikate prüfen", "⌘⇧U"), ("Backup-Ordner öffnen", "⌘⇧K"),
        ]),
        ("Bearbeiten", [
            ("Rückgängig", "⌘Z"), ("Wiederholen", "⌘⇧Z"), ("Plugins neu laden", "⌥⌘R"),
        ]),
    ]
}
