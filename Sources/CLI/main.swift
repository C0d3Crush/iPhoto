import Foundation
import CoreGraphics
import ImageIO
import CoreImage
import AppKit

// MARK: - Usage

private func printUsage() {
    print("""
    Verwendung:
      iphoto-cli export <eingabe> --format jpeg|png|tiff|heif [--output <pfad>] [--quality 0.9] [--json]
      iphoto-cli export <datei1> <datei2> ... --format jpeg --output-dir <ordner> [--json]
      iphoto-cli hdr <ordner> --output-dir <ziel>
      iphoto-cli info <eingabe> [--json]
      iphoto-cli hotpixel <ordner> [--output-dir <ziel>] [--json]
      iphoto-cli rating <datei> [--set 0-5] [--flag pick|reject|none] [--color red|yellow|green|blue|none] [--remove] [--json]
      iphoto-cli adjust <datei> --output <ziel> [--format jpeg|png|tiff|heif] [--quality 0.9]
                        [--exposure N] [--brightness N] [--contrast N] [--saturation N]
                        [--warmth N] [--tint N] [--vibrance N] [--hue N]
                        [--clarity N] [--sharpen N] [--preset <name>]
                        [--crop x,y,w,h] [--rotate 90|180|270]
      iphoto-cli preset list [--json]
      iphoto-cli preset apply <datei> --name <name> --output <ziel> [--format jpeg] [--quality 0.9] [--json]
      iphoto-cli preset save <bildpfad> --name <name> [--author <text>] [--json]
      iphoto-cli preset export <name> --output <datei.iphotorecipe> [--json]
      iphoto-cli preset import <datei.iphotorecipe> [--json]
      iphoto-cli preset delete <name>
      iphoto-cli analyse <datei|ordner> [--json] [--blur-threshold N] [--shadow N] [--highlight N]
      iphoto-cli inpaint <datei> --mask <png> --output <ziel> [--python /usr/bin/python3] [--cmt ~/cmt] [--checkpoint ~/cmt/checkpoints]
      iphoto-cli plugins list [--json]
      iphoto-cli plugins dir
      iphoto-cli plugins status [--json]
      iphoto-cli plugins enable <plugin-id> [--json]
      iphoto-cli plugins disable <plugin-id> [--json]
      iphoto-cli plugin run --command <befehl> --path <bildpfad>
      iphoto-cli viewmode get [--json]
      iphoto-cli viewmode set <grid|list|columns|gallery> [--json]
      iphoto-cli people scan <bild1> [<bild2> ...] [--json]
      iphoto-cli people list [--json]
      iphoto-cli people faces [--path <bildpfad>] [--json]
      iphoto-cli people cluster [--epsilon 0.12] [--json]
      iphoto-cli people rename <id> <name> [--json]
      iphoto-cli people delete <id> [--json]
      iphoto-cli people merge <quelle-id> <ziel-id> [--dry-run] [--json]
      iphoto-cli people reset [--json]
      iphoto-cli people export-names [--output <datei.csv>] [--json]
      iphoto-cli people import-names <datei.csv> [--json]
      iphoto-cli album list|create|delete|add|remove|images|reorder|duplicate|merge [--json]
      iphoto-cli album rename <album-id|name> <neuer-name> [--json]
      iphoto-cli album export <album-id|name> --output-dir <ordner> [--dry-run] [--overwrite] [--json]
      iphoto-cli album purge-stale [--dry-run] [--json]
      iphoto-cli album duplicate <album-id|name> <neuer-name> [--json]
      iphoto-cli album merge <quelle> <ziel> [--keep-source] [--dry-run] [--json]
      iphoto-cli album move <album-id|name> --folder <ordner-id|name> | --root [--json]
      iphoto-cli album describe <album-id|name> [--set <text> | --clear] [--json]
      iphoto-cli quality scan|list|get [--json]
      iphoto-cli quality override list | <bildpfad> [--blur|--under|--over|--eyes-closed on|off] [--clear] [--json]
      iphoto-cli quality stats [--blur-threshold N] [--shadow R] [--highlight R] [--eye-threshold R] [--include-trashed] [--json]
      iphoto-cli version list|backup|restore|delete [--json]
      iphoto-cli search <text> [--flag pick|reject|none] [--rating N] [--color farbe] [--camera modell] [--date YYYY-MM-DD] [--json]
      iphoto-cli catalog stats|path|vacuum|export|scan-needed|backup-now|list|remove|get|add|prune|cameras|timeline|orphans|formats|largest [--json]
      iphoto-cli albumfolder list|create|rename|delete [--json]
      iphoto-cli albumfolder move <id|name> --parent <id|name> | --root [--json]
      iphoto-cli motif get <bildpfad> [--json]
      iphoto-cli motif list [--json]
      iphoto-cli motif set <bildpfad> <tag1,tag2,...> [--json]
      iphoto-cli motif find <tag> [--json]
      iphoto-cli motif stats [--json]
      iphoto-cli motif rename <alt> <neu> [--dry-run] [--json]
      iphoto-cli motif remove <tag> [--dry-run] [--json]
      iphoto-cli duplicate list|similar [--json]
      iphoto-cli duplicate regroup [--threshold 0-64] [--dry-run] [--json]
      iphoto-cli duplicate clear [--exact|--similar|--all] [--json]
      iphoto-cli config show|get <key>|set <key> <wert>|export [--path <pfad>]|import <pfad>
      iphoto-cli config set thumbnail.quality low|medium|high
      iphoto-cli metadata get <bildpfad> [--json]
      iphoto-cli metadata set <bildpfad> [--title X] [--caption X] [--keywords X]
                              [--copyright X] [--creator X] [--date "YYYY:MM:DD HH:MM:SS"]
                              [--lat N] [--lon N] [--json]
      iphoto-cli cache stats|clear [--json]
      iphoto-cli project list|create|delete|scan [--json]
      iphoto-cli watched list [--json]
      iphoto-cli watched add <pfad> [--auto-sync] [--json]
      iphoto-cli watched remove <name|id> [--json]
      iphoto-cli watched check [<name|id>] [--json]
      iphoto-cli watched set <name|id> [--auto-sync on|off] [--import-dest <pfad>|--clear-import-dest] [--json]
      iphoto-cli project list|show <name|id>|create <name> [--folder <pfad>]...|delete <name|id> [--json]
      iphoto-cli project rename <name|id> <neuer-name> [--json]
      iphoto-cli project add-folder|remove-folder <name|id> <pfad> [--json]
      iphoto-cli backup get [--json]
      iphoto-cli backup set [--quality 0.85] [--mode rename|skip|overwrite] [--dest <pfad>]
                            [--downscale|--no-downscale] [--long-side 2560]
                            [--metadata|--no-metadata] [--json]
      iphoto-cli backup run <datei…> [--dest <pfad>] [--mode rename|skip|overwrite]
                            [--long-side N] [--quality 0.85] [--json]
      iphoto-cli rating list [--flag pick|reject] [--color farbe] [--min-rating N] [--json]
      iphoto-cli smartfolder list [--json]
      iphoto-cli smartfolder query <name> [--json]
      iphoto-cli smartfolder create <name> [--rating-min N] [--flag pick|reject] [--color farbe] [--json]
      iphoto-cli smartfolder update <name> [--rating-min N] [--flag pick|reject] [--color farbe]
      iphoto-cli smartfolder rename <alter-name> <neuer-name>
      iphoto-cli smartfolder delete <name> [--json]
      iphoto-cli smartfolder sync [<name>] [--json]
      iphoto-cli smartfolder sql <name> [--count] [--json]
      iphoto-cli smartfolder count [<name>] [--json]
      iphoto-cli local-adjustments list <bildpfad> [--json]
      iphoto-cli local-adjustments clear <bildpfad> [--json]
      iphoto-cli rating histogram [--json]
      iphoto-cli rating export [--output <datei.json|.csv>] [--format json|csv] [--include-unrated] [--json]
      iphoto-cli rating import <datei.json|.csv> [--skip-existing] [--dry-run] [--json]
      iphoto-cli autoenhance <datei|ordner> [--json]
      iphoto-cli exif get <bildpfad> [--json]
      iphoto-cli exif set <bildpfad> [--iso N] [--focal MM] [--aperture F] [--lens NAME]
                          [--film NAME] [--hdr true|false] [--json]
      iphoto-cli exif films [--json]
      iphoto-cli exif stats [--by lens|iso|aperture|focal|film|camera] [--limit N] [--json]
      iphoto-cli stack list [--json]
      iphoto-cli stack query <bildpfad> [--json]
      iphoto-cli storage info [--json]
      iphoto-cli trash list [--json]
      iphoto-cli trash mark <bildpfad> [--json]
      iphoto-cli trash mark-rejected [--dry-run] [--json]
      iphoto-cli trash restore <bildpfad>|--all [--json]
      iphoto-cli trash empty [--json]
      iphoto-cli archive list [--json]
      iphoto-cli archive mark <bildpfad> [...] [--json]
      iphoto-cli archive unmark <bildpfad> [...]|--all [--json]
      iphoto-cli archive pending [--include-trashed] [--json]
      iphoto-cli elo get <bildpfad> [--json]
      iphoto-cli elo list [--json]
      iphoto-cli elo set <bildpfad> <wert> [--matches N] [--json]
      iphoto-cli elo match <links> <rechts> [--winner left|right|draw] [--json]
      iphoto-cli elo reset <bildpfad> [<bildpfad>...] | --all [--json]
      iphoto-cli elo today [--json]
      iphoto-cli elo predict <links> <rechts> [--json]
      iphoto-cli elo stats [--bucket N] [--json]
      iphoto-cli elo suggest [--count N] [--include-trashed] [--json]
      iphoto-cli adjustments list [--json]
      iphoto-cli adjustments get <bildpfad> [--json]
      iphoto-cli adjustments delete <bildpfad> [--json]
      iphoto-cli adjustments set <bildpfad> [--exposure N] [--brightness N] [--contrast N] [--saturation N]
                                 [--vibrance N] [--hue N] [--warmth N] [--tint N] [--clarity N]
                                 [--texture N] [--dehaze N] [--sharpen N] [--sharpen-radius N]
                                 [--luma-noise N] [--color-noise N] [--vignette N] [--vignette-radius N]
                                 [--distortion N] [--ca N]
                                 [--rotation N] [--turns 0-3] [--reset] [--json]
      iphoto-cli adjustments copy <quelle> <ziel1> [<ziel2>...] [--exclude-geometry] [--exclude-local]
                                  [--include-crop] [--skip-existing] [--dry-run] [--json]
      iphoto-cli rating batch-set <bild1> [<bild2>...] [--set N] [--flag pick|reject|none] [--color farbe] [--json]
      iphoto-cli export --list-formats [--json]
      iphoto-cli catalog scan-needed [--json]
      iphoto-cli catalog backup-now [--json]
      iphoto-cli catalog list [--limit N] [--json]
      iphoto-cli catalog remove <pfad> [<pfad> ...] [--json]
      iphoto-cli catalog get <pfad> [--json]
      iphoto-cli catalog add <pfad> [<pfad> ...] [--json]
      iphoto-cli catalog prune [--dry-run] [--json]
      iphoto-cli catalog cameras [--json]
      iphoto-cli catalog timeline [--by year|month|day] [--json]
      iphoto-cli catalog orphans [--fix] [--json]
      iphoto-cli catalog formats [--json]
      iphoto-cli catalog largest [--limit N] [--json]
      iphoto-cli catalog folders [--limit N] [--json]
      iphoto-cli catalog megapixels [--json]
      iphoto-cli catalog orientation [--json]     Quer-/Hochformat/Quadrat-Verteilung
      iphoto-cli catalog filesizes [--json]       Dateigrößen-Verteilung + Gesamtgröße
      iphoto-cli query filters [--json]
      iphoto-cli query parse <suchtext> [--json]
      iphoto-cli query run <suchtext> [--blur-threshold 80] [--include-trashed] [--json]
      iphoto-cli bugreport list [--fixed|--all] [--json]
      iphoto-cli bugreport show <name> [--json]
      iphoto-cli bugreport fix <name> [<name>...] [--json]
      iphoto-cli bugreport reopen <name> [<name>...] [--json]
      iphoto-cli bugreport path [--json]
      iphoto-cli bookmarks list [--missing] [--json]
      iphoto-cli bookmarks stats [--json]
      iphoto-cli bookmarks remove <pfad|file-url> [...] [--json]
      iphoto-cli bookmarks prune [--dry-run] [--json]
      iphoto-cli bookmarks path [--json]
      iphoto-cli gear summary [--json]
      iphoto-cli gear cameras|lenses [--limit N] [--json]
      iphoto-cli gear focal|iso|aperture [--limit N] [--json]
      iphoto-cli perf path [--json]
      iphoto-cli perf switch [--log <datei>] [--last-session] [--label <tag>] [--slowest N] [--json]
      iphoto-cli collect --output-dir <ordner> [--flag pick|reject|none] [--color farbe] [--min-rating N]
                         [--include-trashed] [--dry-run] [--overwrite] [--json]
      iphoto-cli card sync <quelle> [--dest <ordner>] [--free-up-space] [--dry-run] [--json]

    Formate:  jpeg (Standard), png, tiff, heif
    Quality:  0.0–1.0, nur für jpeg und heif (Standard: 0.9)
    hdr:      Erzeugt 6 Preset-Varianten aus allen RAWs im Ordner (Vergleich); --json
    info:     Gibt alle EXIF/IPTC/GPS-Metadaten aus; --json für maschinenlesbare Ausgabe
    rating:   Liest/schreibt Bewertung, Flag und Farblabel; 'list' zeigt alle bewerteten Bilder;
              export/import sichert Bewertungen als JSON/CSV (Import validiert atomar)
    adjust:   Wendet Bildanpassungen an und exportiert das Ergebnis
    preset:   Zeigt Built-in-Presets oder wendet einen an
    analyse:  Analysiert Schärfe und Belichtung (Blur + Exposure)
    inpaint:  KI-basiertes Inpainting via CMT (benötigt Python + CMT-Installation); --json
    plugins:  Listet installierte Plugins/Panels auf oder zeigt den Plugin-Ordner; dir --json; status/enable/disable schalten Panels an/aus
    album:    Alben erstellen, bearbeiten, umbenennen, Bilder hinzufügen/entfernen, in Ordner exportieren
    quality:  Qualitätsanalyse (Blur, Belichtung, Closed-Eye) scannen und lesen; list --sort blur|rating|elo
    version:  Versionshistorie eines Bildes sichern, anzeigen oder wiederherstellen
    search:   Bilder im Katalog nach Text, Flag (none/pick/reject), Rating (0-5), Farbe, Kamera, Datum
    catalog:  Statistiken (inkl. ELO-Anzahl), Pfad, vacuum --json, export
              cameras: Bilder pro Kamera; timeline: Bilder pro Jahr/Monat/Tag (--by)
              orphans: verwaiste Bewertungen/Papierkorb/Album/Anpassungen/Gesichter (--fix löscht)
    motif:    Motiv-Tags eines Bildes anzeigen
    elo:      ELO-Scores lesen, auflisten (nach Score sortiert) und setzen
              predict: Gewinnchance + ELO-Prognose ohne Speichern; stats: Verteilung/Histogramm
              suggest: nächste Duell-Paare (wenig gespielt + ähnliches ELO)
    duplicate:Duplikate und ähnliche Bilder aus dem Katalog anzeigen
              regroup: Ähnlichkeitsgruppen aus gespeicherten pHashes neu berechnen; clear: Gruppen zurücksetzen
    config:   Einstellungen anzeigen, lesen (get <key>), schreiben (set <key> <wert>), ex-/importieren
    query:    App-Suchsyntax (bewertung:5 typ:raw vor:2024 nach:2023-06 kamera:x album:x markiert:pick
              unscharf:ja motiv:x elo:>=1600 farbe:rot + Freitext) parsen oder gegen den Katalog ausführen
    bugreport:Crash-Berichte aus ~/Documents/bugreports auflisten, anzeigen, nach fixed/ verschieben
              (fix) oder wieder öffnen (reopen); Ordner per IPHOTO_BUGREPORT_DIR überschreibbar
    bookmarks:Security-Scoped-Bookmarks (bookmarks.json) auflisten, Statistik, einzeln entfernen oder
              verwaiste Einträge aufräumen (prune; offline-Volumes bleiben); Datei per IPHOTO_BOOKMARKS_FILE
    gear:     Kamera-/Objektiv-Statistik aus dem Katalog: Rangliste nach Häufigkeit (cameras/lenses),
              Histogramme für Brennweite/ISO/Blende, summary mit Min/Max/Median
    perf:     SWITCH-Latenzmetriken aus ~/Library/Logs/iPhoto/iPhoto.log auswerten: n/median/p95/max
              pro Anzeigepfad (cache-hit, preview-hit, full-res …), --slowest N; Datei per IPHOTO_LOG_FILE
    collect:  Kopiert alle Bilder, die Flag/Farbe/Mindest-Rating erfüllen (Standard: alle Picks), in einen
              Ordner; Papierkorb ausgeschlossen (außer --include-trashed), Namenskollisionen → name-2.ext
    adjustments: gespeicherte Bearbeitungen auflisten/lesen/löschen; set schreibt Reglerwerte ohne Rendern,
              copy überträgt sie auf andere Bilder (eine Transaktion; --exclude-geometry behält Crop/Drehung)
    metadata: IPTC/EXIF/GPS-Felder eines Bildes lesen (get) und schreiben (set); nur JPEG/PNG/TIFF
    albumfolder: move hängt einen Album-Ordner in einen anderen (--parent) oder auf die Root-Ebene (--root);
              Zyklen werden abgelehnt; Datei per IPHOTO_ALBUMFOLDERS_FILE
    album:    move hängt ein Album der Seitenleiste (albums.json) in einen Album-Ordner (--folder) oder auf
              die Root-Ebene (--root); describe liest/setzt/löscht die Beschreibung; Datei per IPHOTO_ALBUMS_JSON
    watched:  set schaltet Auto-Sync an/aus und setzt/löscht das Import-Ziel; Datei per IPHOTO_WATCHED_FILE
    project:  Projekte (projects.json, wie Projekt-Auswahl in der App) auflisten/anlegen/umbenennen/löschen,
              Ordner hinzufügen/entfernen; fehlende Ordner in --json als missing_folders; Datei per IPHOTO_PROJECTS_FILE
    """)
}

// MARK: - Argument Parsing

private struct CLIArgs {
    var inputs: [URL] = []
    var format: ExportFormat = .jpeg
    var outputURL: URL? = nil
    var outputDir: URL? = nil
    var quality: Double = 0.9
    var command: String = "export"
    var jsonOutput: Bool = false

    // rating flags
    var ratingSet: Int? = nil
    var ratingFlag: String? = nil
    var ratingColor: String? = nil
    var ratingRemove: Bool = false

    // adjust flags
    var exposure: Double? = nil
    var brightness: Double? = nil
    var contrast: Double? = nil
    var saturation: Double? = nil
    var warmth: Double? = nil
    var tint: Double? = nil
    var vibrance: Double? = nil
    var hue: Double? = nil
    var clarity: Double? = nil
    var sharpen: Double? = nil
    var presetName: String? = nil

    // crop / rotate flags (for adjust command)
    var cropRect: CGRect? = nil           // normalized 0-1 coords: x,y,w,h
    var rotateTurns: Int? = nil           // 1=90°, 2=180°, 3=270°

    // analyse flags
    var blurThreshold: Double = 80.0
    var shadowThreshold: Double = 0.08
    var highlightThreshold: Double = 0.08

    // inpaint flags
    var pythonPath: String = "/usr/bin/python3"
    var cmtPath: String = "~/cmt"
    var checkpointPath: String = "~/cmt/checkpoints"
    var maskPath: String? = nil
}

private func parseArgs(_ args: [String]) -> CLIArgs? {
    var result = CLIArgs()
    var i = 1
    guard i < args.count else { printUsage(); return nil }
    result.command = args[i]; i += 1

    while i < args.count {
        let arg = args[i]
        switch arg {
        case "--format":
            i += 1
            guard i < args.count else { fputs("Fehler: --format braucht einen Wert\n", stderr); return nil }
            guard let fmt = ExportFormat(rawValue: args[i].uppercased()) else {
                fputs("Fehler: Unbekanntes Format '\(args[i])'. Erlaubt: jpeg, png, tiff, heif\n", stderr)
                return nil
            }
            result.format = fmt
        case "--output":
            i += 1
            guard i < args.count else { fputs("Fehler: --output braucht einen Pfad\n", stderr); return nil }
            result.outputURL = URL(fileURLWithPath: args[i])
        case "--output-dir":
            i += 1
            guard i < args.count else { fputs("Fehler: --output-dir braucht einen Pfad\n", stderr); return nil }
            result.outputDir = URL(fileURLWithPath: args[i])
        case "--quality":
            i += 1
            guard i < args.count, let q = Double(args[i]) else {
                fputs("Fehler: --quality braucht eine Zahl (0.0–1.0)\n", stderr); return nil
            }
            result.quality = max(0, min(1, q))
        case "--json":
            result.jsonOutput = true
        case "--set":
            i += 1
            guard i < args.count, let r = Int(args[i]), r >= 0, r <= 5 else {
                fputs("Fehler: --set braucht eine Zahl 0–5\n", stderr); return nil
            }
            result.ratingSet = r
        case "--flag":
            i += 1
            guard i < args.count else { fputs("Fehler: --flag braucht einen Wert\n", stderr); return nil }
            let f = args[i].lowercased()
            guard ["pick", "reject", "none"].contains(f) else {
                fputs("Fehler: --flag erlaubt: pick|reject|none\n", stderr); return nil
            }
            result.ratingFlag = f
        case "--color":
            i += 1
            guard i < args.count else { fputs("Fehler: --color braucht einen Wert\n", stderr); return nil }
            let c = args[i].lowercased()
            guard ["red", "yellow", "green", "blue", "none"].contains(c) else {
                fputs("Fehler: --color erlaubt: red|yellow|green|blue|none\n", stderr); return nil
            }
            result.ratingColor = c
        case "--remove":
            result.ratingRemove = true
        case "--exposure":
            i += 1
            guard i < args.count, let v = Double(args[i]) else { fputs("Fehler: --exposure braucht eine Zahl\n", stderr); return nil }
            result.exposure = v
        case "--brightness":
            i += 1
            guard i < args.count, let v = Double(args[i]) else { fputs("Fehler: --brightness braucht eine Zahl\n", stderr); return nil }
            result.brightness = v
        case "--contrast":
            i += 1
            guard i < args.count, let v = Double(args[i]) else { fputs("Fehler: --contrast braucht eine Zahl\n", stderr); return nil }
            result.contrast = v
        case "--saturation":
            i += 1
            guard i < args.count, let v = Double(args[i]) else { fputs("Fehler: --saturation braucht eine Zahl\n", stderr); return nil }
            result.saturation = v
        case "--warmth":
            i += 1
            guard i < args.count, let v = Double(args[i]) else { fputs("Fehler: --warmth braucht eine Zahl\n", stderr); return nil }
            result.warmth = v
        case "--tint":
            i += 1
            guard i < args.count, let v = Double(args[i]) else { fputs("Fehler: --tint braucht eine Zahl\n", stderr); return nil }
            result.tint = v
        case "--vibrance":
            i += 1
            guard i < args.count, let v = Double(args[i]) else { fputs("Fehler: --vibrance braucht eine Zahl\n", stderr); return nil }
            result.vibrance = v
        case "--hue":
            i += 1
            guard i < args.count, let v = Double(args[i]) else { fputs("Fehler: --hue braucht eine Zahl\n", stderr); return nil }
            result.hue = v
        case "--clarity":
            i += 1
            guard i < args.count, let v = Double(args[i]) else { fputs("Fehler: --clarity braucht eine Zahl\n", stderr); return nil }
            result.clarity = v
        case "--sharpen":
            i += 1
            guard i < args.count, let v = Double(args[i]) else { fputs("Fehler: --sharpen braucht eine Zahl\n", stderr); return nil }
            result.sharpen = v
        case "--preset", "--name":
            i += 1
            guard i < args.count else { fputs("Fehler: \(arg) braucht einen Namen\n", stderr); return nil }
            result.presetName = args[i]
        case "--blur-threshold":
            i += 1
            guard i < args.count, let v = Double(args[i]) else { fputs("Fehler: --blur-threshold braucht eine Zahl\n", stderr); return nil }
            guard v > 0 else { fputs("Fehler: --blur-threshold muss größer als 0 sein\n", stderr); return nil }
            result.blurThreshold = v
        case "--shadow":
            i += 1
            guard i < args.count, let v = Double(args[i]) else { fputs("Fehler: --shadow braucht eine Zahl\n", stderr); return nil }
            result.shadowThreshold = v
        case "--highlight":
            i += 1
            guard i < args.count, let v = Double(args[i]) else { fputs("Fehler: --highlight braucht eine Zahl\n", stderr); return nil }
            result.highlightThreshold = v
        case "--python":
            i += 1
            guard i < args.count else { fputs("Fehler: --python braucht einen Pfad\n", stderr); return nil }
            result.pythonPath = args[i]
        case "--cmt":
            i += 1
            guard i < args.count else { fputs("Fehler: --cmt braucht einen Pfad\n", stderr); return nil }
            result.cmtPath = args[i]
        case "--mask":
            i += 1
            guard i < args.count else { fputs("Fehler: --mask braucht einen Pfad\n", stderr); return nil }
            result.maskPath = args[i]
        case "--checkpoint":
            i += 1
            guard i < args.count else { fputs("Fehler: --checkpoint braucht einen Pfad\n", stderr); return nil }
            result.checkpointPath = args[i]
        case "--crop":
            i += 1
            guard i < args.count else { fputs("Fehler: --crop braucht x,y,w,h (normalisiert 0-1)\n", stderr); return nil }
            let parts = args[i].split(separator: ",").compactMap { Double($0) }
            guard parts.count == 4 else {
                fputs("Fehler: --crop Format: x,y,w,h (z.B. 0.1,0.1,0.8,0.8)\n", stderr); return nil
            }
            result.cropRect = CGRect(x: parts[0], y: parts[1], width: parts[2], height: parts[3])
        case "--rotate":
            i += 1
            guard i < args.count else { fputs("Fehler: --rotate braucht 90, 180 oder 270\n", stderr); return nil }
            let deg = args[i]
            switch deg {
            case "90":  result.rotateTurns = 1
            case "180": result.rotateTurns = 2
            case "270": result.rotateTurns = 3
            default:
                fputs("Fehler: --rotate erlaubt: 90, 180, 270\n", stderr); return nil
            }
        default:
            result.inputs.append(URL(fileURLWithPath: arg))
        }
        i += 1
    }
    return result
}

// MARK: - Helper: Env DB Path

private func envDBPath() -> String? {
    ProcessInfo.processInfo.environment["IPHOTO_CATALOG_DB"]
}

/// Ablage der Bibliotheks-JSONs: eigener Env-Override → Ordner der Test-DB → Application Support.
private func libraryFileURL(_ name: String, override: String) -> URL {
    if let p = ProcessInfo.processInfo.environment[override], !p.isEmpty {
        return URL(fileURLWithPath: (p as NSString).expandingTildeInPath)
    }
    if let db = envDBPath(), !db.isEmpty {
        return URL(fileURLWithPath: db).deletingLastPathComponent().appendingPathComponent(name)
    }
    return FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("iPhoto").appendingPathComponent(name)
}

private func appDefaults() -> UserDefaults {
    let suite = ProcessInfo.processInfo.environment["IPHOTO_DEFAULTS_SUITE"] ?? "com.c0d3cru5h.iPhoto12"
    return UserDefaults(suiteName: suite) ?? UserDefaults.standard
}

private func envAlbumsJSONURL() -> URL {
    libraryFileURL("albums.json", override: "IPHOTO_ALBUMS_JSON")
}

/// Alben der App-Seitenleiste (albums.json). nil = Datei fehlt oder ist nicht lesbar.
private func loadJSONAlbums() -> [Album]? {
    guard let data = try? Data(contentsOf: envAlbumsJSONURL()) else { return nil }
    return try? JSONDecoder().decode([Album].self, from: data)
}

private func saveJSONAlbums(_ albums: [Album]) -> Bool {
    let url = envAlbumsJSONURL()
    try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(),
                                             withIntermediateDirectories: true)
    guard let data = try? JSONEncoder().encode(albums) else { return false }
    return (try? data.write(to: url, options: .atomic)) != nil
}

/// Album per UUID oder Name finden (Groß-/Kleinschreibung egal); ID hat Vorrang vor Name.
private func jsonAlbumIndex(_ albums: [Album], query: String) -> Int? {
    let q = query.lowercased()
    return albums.firstIndex(where: { $0.id.uuidString.lowercased() == q })
        ?? albums.firstIndex(where: { $0.name.lowercased() == q })
}

// MARK: - Commands

private func runExport(_ args: CLIArgs) -> Int32 {
    guard !args.inputs.isEmpty else {
        fputs("Fehler: Keine Eingabedatei angegeben\n", stderr)
        return 1
    }

    let isBatch = args.inputs.count > 1 || args.outputDir != nil
    var jsonResults: [[String: Any]] = []

    if isBatch {
        guard let dir = args.outputDir else {
            fputs("Fehler: Bei mehreren Dateien --output-dir <ordner> angeben\n", stderr)
            return 1
        }
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let silent = args.jsonOutput
        var failed = 0
        for input in args.inputs {
            let stem = input.deletingPathExtension().lastPathComponent
            let outURL = dir.appendingPathComponent(stem).appendingPathExtension(args.format.fileExtension)
            let ok = exportOne(input: input, output: outURL, format: args.format, quality: args.quality, silent: silent)
            if !ok { failed += 1 }
            jsonResults.append(["input": input.lastPathComponent, "output": outURL.path, "ok": ok])
        }
        if args.jsonOutput,
           let data = try? JSONSerialization.data(withJSONObject: jsonResults, options: .prettyPrinted),
           let str = String(data: data, encoding: .utf8) { print(str) }
        return failed == 0 ? 0 : 1
    } else {
        let input = args.inputs[0]
        let outURL: URL
        if let explicit = args.outputURL {
            outURL = explicit
        } else {
            let stem = input.deletingPathExtension().lastPathComponent
            outURL = input.deletingLastPathComponent()
                .appendingPathComponent(stem)
                .appendingPathExtension(args.format.fileExtension)
        }
        let ok = exportOne(input: input, output: outURL, format: args.format, quality: args.quality, silent: args.jsonOutput)
        if args.jsonOutput {
            let obj: [String: Any] = ["input": input.lastPathComponent, "output": outURL.path, "ok": ok]
            if let data = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let str = String(data: data, encoding: .utf8) { print(str) }
        }
        return ok ? 0 : 1
    }
}

// RAWImageDecoder verbietet den RAF-Embedded-Decode auf dem Main-Thread (Bugs #43/#44,
// dispatchPrecondition). Die CLI läuft komplett auf Main und muss dafür ausweichen.
private func offMain<T>(_ work: () throws -> T) throws -> T {
    try withoutActuallyEscaping(work) { work in
        var result: Result<T, Error>?
        let group = DispatchGroup()
        DispatchQueue.global(qos: .userInitiated).async(group: group) {
            result = Result(catching: work)
        }
        group.wait()
        return try result!.get()
    }
}

private func decodeOffMain(url: URL) throws -> CGImage {
    try offMain { try RAWImageDecoder.decode(url: url) }
}

@discardableResult
private func exportOne(input: URL, output: URL, format: ExportFormat, quality: Double, silent: Bool = false) -> Bool {
    do {
        let image = try decodeOffMain(url: input)
        try ImageExporter.exportSingle(image: image, to: output, format: format, quality: quality, sourceURL: input)
        guard FileManager.default.fileExists(atPath: output.path),
              let attrs = try? FileManager.default.attributesOfItem(atPath: output.path),
              (attrs[.size] as? Int ?? 0) > 0 else {
            fputs("FAIL \(input.lastPathComponent): Ausgabedatei nicht geschrieben oder leer\n", stderr)
            return false
        }
        if !silent { print("OK  \(output.path)") }
        return true
    } catch {
        fputs("FAIL \(input.lastPathComponent): \(error.localizedDescription)\n", stderr)
        return false
    }
}

private func runInfo(_ args: CLIArgs) -> Int32 {
    guard let input = args.inputs.first else {
        fputs("Fehler: Keine Eingabedatei angegeben\n", stderr)
        return 1
    }
    guard FileManager.default.fileExists(atPath: input.path) else {
        fputs("Fehler: Datei nicht gefunden: \(input.path)\n", stderr)
        return 1
    }

    let entries = MetadataService().readPhotoMetadata(from: input)

    if args.jsonOutput {
        var dict: [String: String] = [:]
        dict["file"] = input.lastPathComponent
        for e in entries where !e.value.isEmpty { dict[e.key] = e.value }
        if let data = try? JSONSerialization.data(withJSONObject: dict, options: [.prettyPrinted, .sortedKeys]),
           let str = String(data: data, encoding: .utf8) {
            print(str)
        }
        return 0
    }

    // Gruppenüberschriften
    let groups: [(String, MetadataCategory)] = [
        ("Allgemein", .general), ("Aufnahme", .dateTime),
        ("Kamera",    .camera),  ("GPS",      .location),
    ]
    print("━━━  \(input.lastPathComponent)  ━━━")
    for (title, cat) in groups {
        let inCat = entries.filter { $0.category == cat && !$0.value.isEmpty }
        guard !inCat.isEmpty else { continue }
        print("\n[\(title)]")
        let maxLen = inCat.map { $0.displayName.count }.max() ?? 0
        for e in inCat {
            let pad = String(repeating: " ", count: maxLen - e.displayName.count)
            print("  \(e.displayName)\(pad)  \(e.value)")
        }
    }
    print("")
    return 0
}

private func runHotPixel(_ args: CLIArgs) -> Int32 {
    guard let dir = args.inputs.first else {
        fputs("Fehler: Ordner angeben — iphoto-cli hotpixel <ordner>\n", stderr)
        return 1
    }
    var isDir: ObjCBool = false
    guard FileManager.default.fileExists(atPath: dir.path, isDirectory: &isDir), isDir.boolValue else {
        fputs("Fehler: '\(dir.path)' ist kein Ordner\n", stderr)
        return 1
    }

    let imageExts: Set<String> = ["raf","cr2","cr3","nef","arw","dng","orf","rw2","nrw","pef",
                                   "srw","erf","kdc","dcr","raw","rwl","mrw","3fr","mef","iiq",
                                   "x3f","srf","sr2","jpg","jpeg","tiff","tif","png","heic","heif"]
    let urls = (try? FileManager.default.contentsOfDirectory(
        at: dir, includingPropertiesForKeys: nil
    ))?.filter { imageExts.contains($0.pathExtension.lowercased()) }
      .sorted { $0.lastPathComponent < $1.lastPathComponent } ?? []

    guard !urls.isEmpty else {
        fputs("Fehler: Keine Bilddateien in '\(dir.path)'\n", stderr)
        return 1
    }

    if !args.jsonOutput {
        print("Hot-Pixel-Analyse: \(urls.count) Datei(en) in \(dir.lastPathComponent)")
    }

    guard let result = try? offMain({ HotPixelAnalyzer.analyze(urls: urls, progress: { status, pct in
        guard !args.jsonOutput else { return }
        let bar = String(repeating: "█", count: Int(pct * 30))
            + String(repeating: "░", count: 30 - Int(pct * 30))
        print("\r[\(bar)] \(Int(pct * 100))%  \(status)          ", terminator: "")
        fflush(stdout)
    }) }) else {
        fputs("Fehler: Analyse fehlgeschlagen (keine Frames dekodierbar)\n", stderr)
        return 1
    }

    if let outDir = args.outputDir {
        let charts = HotPixelCharts.render(result)
        let files = [("map", charts.map), ("cluster", charts.cluster), ("distribution", charts.distribution)]
        do {
            try FileManager.default.createDirectory(at: outDir, withIntermediateDirectories: true)
            for (name, image) in files {
                guard let image = image,
                      let data = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:]) else {
                    fputs("Fehler: Chart '\(name)' konnte nicht gerendert werden\n", stderr)
                    return 1
                }
                try data.write(to: outDir.appendingPathComponent("\(name).png"))
            }
        } catch {
            fputs("Fehler: Charts nicht geschrieben — \(error.localizedDescription)\n", stderr)
            return 1
        }
    }

    if args.jsonOutput {
        let topPixels: [[String: Any]] = result.hotPixels.prefix(10).map {
            ["x": $0.x, "y": $0.y, "value": $0.value]
        }
        let obj: [String: Any] = [
            "sensor_width":  result.sensorWidth,
            "sensor_height": result.sensorHeight,
            "frame_count":   result.frameCount,
            "dark_mean":     result.darkMean,
            "dark_std":      result.darkStd,
            "threshold":     result.threshold,
            "hot_count":     result.hotCount,
            "grade":         result.grade,
            "grade_label":   result.gradeLabel,
            "top_pixels":    topPixels
        ]
        if let data = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
           let str = String(data: data, encoding: .utf8) { print(str) }
        return 0
    }

    print("\n")
    print("╔══════════════════════════════════════════════════╗")
    print("║           HOT-PIXEL-ANALYSE ERGEBNIS             ║")
    print("╚══════════════════════════════════════════════════╝")
    print("  Sensor       : \(result.sensorWidth) × \(result.sensorHeight) px")
    print("  Frames        : \(result.frameCount)")
    print("  Dunkel-Mittel : \(String(format: "%.1f", result.darkMean))  σ = \(String(format: "%.1f", result.darkStd))")
    print("  Schwelle      : \(String(format: "%.1f", result.threshold))")
    print("")
    print("  Hot Pixel     : \(result.hotCount)")
    print("  Bewertung     : \(result.grade) — \(result.gradeLabel)")
    print("")

    if !result.hotPixels.isEmpty {
        print("  Top-10 hellste Hot Pixel:")
        print("  ─────────────────────────────────────────")
        print("   #   X      Y      Wert")
        let top = Array(result.hotPixels.prefix(10))
        for i in 0..<top.count {
            print(String(format: "  %2d  %-6d %-6d %.1f", i + 1, top[i].x, top[i].y, top[i].value))
        }
        print("")
    }

    // ASCII cluster grid (20×20)
    print("  Cluster-Grid (20×20, Wert = Anzahl Hot Pixel pro Zelle):")
    for row in result.clusterGrid {
        let line = row.map { v -> String in
            switch v {
            case 0:       return "·"
            case 1...3:   return "+"
            case 4...10:  return "▪"
            default:      return "█"
            }
        }.joined()
        print("  \(line)")
    }
    print("")
    return 0
}

// MARK: - Rating Command

private func runRatingList(_ args: [String]) -> Int32 {
    let jsonMode = args.contains("--json")
    let catalog = CatalogStore(dbPath: envDBPath())
    var all = catalog.allRatings()

    if let fi = args.firstIndex(of: "--flag"), fi + 1 < args.count {
        let flag = args[fi + 1].lowercased()
        guard FlagStatus(rawValue: flag) != nil else {
            fputs("Fehler: Ungültiger Flag-Wert '\(args[fi + 1])'. Erlaubt: none, pick, reject\n", stderr)
            return 1
        }
        all = all.filter { $0.value.flag == flag }
    }
    if let ci = args.firstIndex(of: "--color"), ci + 1 < args.count {
        let color = args[ci + 1].lowercased()
        guard ColorLabel(rawValue: color) != nil else {
            fputs("Fehler: Ungültige Farbe '\(args[ci + 1])'. Erlaubt: none, red, yellow, green, blue\n", stderr)
            return 1
        }
        all = all.filter { $0.value.colorLabel == color }
    }
    if let ri = args.firstIndex(of: "--min-rating"), ri + 1 < args.count {
        guard let n = Int(args[ri + 1]), n >= 0, n <= 5 else {
            fputs("Fehler: --min-rating muss zwischen 0 und 5 liegen (angegeben: \(args[ri + 1]))\n", stderr)
            return 1
        }
        all = all.filter { $0.value.rating >= n }
    }

    let sorted = all.sorted { $0.key < $1.key }
    if jsonMode {
        let arr = sorted.map { (path, e) -> [String: Any] in
            ["path": path, "rating": e.rating, "flag": e.flag, "color": e.colorLabel]
        }
        if let d = try? JSONSerialization.data(withJSONObject: arr, options: .prettyPrinted),
           let s = String(data: d, encoding: .utf8) { print(s) }
    } else {
        if sorted.isEmpty { print("(keine bewerteten Bilder)") }
        else {
            for (path, e) in sorted {
                print("rating=\(e.rating)  flag=\(e.flag)  color=\(e.colorLabel)  \(path)")
            }
        }
        print("Gesamt: \(sorted.count) Bild(er)")
    }
    return 0
}

private func runRating(_ args: CLIArgs) -> Int32 {
    guard let input = args.inputs.first else {
        fputs("Fehler: Datei angeben — iphoto-cli rating <datei>\n", stderr)
        return 1
    }
    guard FileManager.default.fileExists(atPath: input.path) else {
        fputs("Fehler: Datei nicht gefunden: \(input.path)\n", stderr)
        return 1
    }

    let catalog = CatalogStore(dbPath: envDBPath())
    let path = input.path

    if args.ratingRemove {
        catalog.removeRating(path: path)
        print("Rating entfernt: \(input.lastPathComponent)")
        return 0
    }

    // If any write flag is present, save and then read back
    if args.ratingSet != nil || args.ratingFlag != nil || args.ratingColor != nil {
        // Read current values as base
        let current = catalog.rating(forPath: path)
        let newRating = args.ratingSet ?? (current?.rating ?? 0)
        let newFlag   = args.ratingFlag ?? (current?.flag ?? "none")
        let newColor  = args.ratingColor ?? (current?.colorLabel ?? "none")
        catalog.saveRating(path: path, rating: newRating, flag: newFlag, colorLabel: newColor)
        print("Gespeichert: rating=\(newRating) flag=\(newFlag) color=\(newColor)")
    }

    // Read back current state
    let entry = catalog.rating(forPath: path)
    let rating    = entry?.rating     ?? 0
    let flag      = entry?.flag       ?? "none"
    let color     = entry?.colorLabel ?? "none"

    if args.jsonOutput {
        let dict: [String: Any] = [
            "path":   path,
            "rating": rating,
            "flag":   flag,
            "color":  color
        ]
        if let data = try? JSONSerialization.data(withJSONObject: dict, options: [.prettyPrinted, .sortedKeys]),
           let str = String(data: data, encoding: .utf8) {
            print(str)
        }
    } else {
        print("Datei  : \(input.lastPathComponent)")
        print("Rating : \(rating)")
        print("Flag   : \(flag)")
        print("Farbe  : \(color)")
    }
    return 0
}

// MARK: - Adjust Command

/// Build AdjustmentState from CLI args, optionally starting from a named preset.
private func buildAdjustmentState(_ args: CLIArgs) -> AdjustmentState? {
    var state: AdjustmentState

    if let name = args.presetName {
        // Try built-in presets first, then user presets from catalog
        let catalog = CatalogStore(dbPath: envDBPath())
        let all = Preset.builtIn + catalog.allUserPresets()
        guard let found = all.first(where: { $0.name.lowercased() == name.lowercased() }) else {
            fputs("Fehler: Preset '\(name)' nicht gefunden.\n", stderr)
            fputs("Verfügbare Presets: \(all.map { $0.name }.joined(separator: ", "))\n", stderr)
            return nil
        }
        state = found.adjustments
    } else {
        state = AdjustmentState()
    }

    // Apply CLI overrides on top of preset
    if let v = args.exposure    { state.exposure    = v }
    if let v = args.brightness  { state.brightness  = v }
    if let v = args.contrast    { state.contrast    = v }
    if let v = args.saturation  { state.saturation  = v }
    if let v = args.warmth      { state.warmth      = v }
    if let v = args.tint        { state.tint        = v }
    if let v = args.vibrance    { state.vibrance    = v }
    if let v = args.hue         { state.hue         = v }
    if let v = args.clarity     { state.clarity     = v }
    if let v = args.sharpen     { state.sharpenAmount = v }
    if let v = args.cropRect    { state.cropRect    = v }
    if let v = args.rotateTurns { state.turns       = v }

    return state
}

private func runAdjust(_ args: CLIArgs) -> Int32 {
    guard let input = args.inputs.first else {
        fputs("Fehler: Eingabedatei angeben — iphoto-cli adjust <datei> --output <ziel>\n", stderr)
        return 1
    }
    guard let output = args.outputURL else {
        fputs("Fehler: --output <ziel> ist erforderlich\n", stderr)
        return 1
    }
    guard FileManager.default.fileExists(atPath: input.path) else {
        fputs("Fehler: Datei nicht gefunden: \(input.path)\n", stderr)
        return 1
    }

    guard let state = buildAdjustmentState(args) else { return 1 }

    do {
        let cg = try decodeOffMain(url: input)
        let ci = CIImage(cgImage: cg)
        let adjusted = AdjustmentRenderer.pipeline(ci, snap: state, exposureApplied: false, wbApplied: false)
        guard let outCG = AdjustmentRenderer.context.createCGImage(adjusted, from: adjusted.extent) else {
            fputs("Fehler: Bild konnte nicht gerendert werden\n", stderr)
            return 1
        }
        try ImageExporter.exportSingle(image: outCG, to: output, format: args.format, quality: args.quality, sourceURL: input)
        guard FileManager.default.fileExists(atPath: output.path),
              let attrs = try? FileManager.default.attributesOfItem(atPath: output.path),
              (attrs[.size] as? Int ?? 0) > 0 else {
            fputs("FAIL \(input.lastPathComponent): Ausgabedatei nicht geschrieben oder leer\n", stderr)
            return 1
        }
        if args.jsonOutput {
            let obj: [String: Any] = [
                "input": input.lastPathComponent,
                "output": output.path,
                "format": args.format.rawValue.lowercased(),
                "ok": true
            ]
            if let data = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let str = String(data: data, encoding: .utf8) { print(str) }
        } else {
            print("OK  \(output.path)")
        }
        return 0
    } catch {
        fputs("FAIL \(input.lastPathComponent): \(error.localizedDescription)\n", stderr)
        return 1
    }
}

// MARK: - Preset Command

private func runPreset(_ subArgs: [String]) -> Int32 {
    guard !subArgs.isEmpty else {
        fputs("Fehler: 'preset list' oder 'preset apply' angeben\n", stderr)
        return 1
    }
    let sub = subArgs[0]

    switch sub {
    case "list":
        let jsonOutput = subArgs.contains("--json")
        let catalog = CatalogStore(dbPath: envDBPath())
        let all = Preset.builtIn + catalog.allUserPresets()

        if jsonOutput {
            let dicts: [[String: Any]] = all.map { p in
                var d: [String: Any] = ["id": p.id.uuidString, "name": p.name]
                if let author = p.author { d["author"] = author }
                d["builtin"] = Preset.builtIn.contains(where: { $0.id == p.id })
                return d
            }
            if let data = try? JSONSerialization.data(withJSONObject: dicts, options: [.prettyPrinted]),
               let str = String(data: data, encoding: .utf8) {
                print(str)
            }
        } else {
            print("Verfügbare Presets (\(all.count)):")
            let builtin = Preset.builtIn
            for p in all {
                let tag = builtin.contains(where: { $0.id == p.id }) ? "[Built-in]" : "[Nutzer]  "
                let author = p.author.map { " (\($0))" } ?? ""
                print("  \(tag)  \(p.name)\(author)")
            }
        }
        return 0

    case "apply":
        // Build a fake CLIArgs from remaining args and delegate to runAdjust
        var remaining = Array(subArgs.dropFirst())
        // Extract non-flag positional as input
        var inputURL: URL? = nil
        var outputURL: URL? = nil
        var presetName: String? = nil
        var format: ExportFormat = .jpeg
        var quality: Double = 0.9
        var j = 0
        while j < remaining.count {
            let tok = remaining[j]
            switch tok {
            case "--name":
                j += 1
                if j < remaining.count { presetName = remaining[j] }
            case "--output":
                j += 1
                if j < remaining.count { outputURL = URL(fileURLWithPath: remaining[j]) }
            case "--format":
                j += 1
                if j < remaining.count, let fmt = ExportFormat(rawValue: remaining[j].uppercased()) {
                    format = fmt
                }
            case "--quality":
                j += 1
                if j < remaining.count, let q = Double(remaining[j]) { quality = q }
            default:
                if !tok.hasPrefix("--") { inputURL = URL(fileURLWithPath: tok) }
            }
            j += 1
        }

        guard let input = inputURL else {
            fputs("Fehler: Eingabedatei angeben — iphoto-cli preset apply <datei> --name <name> --output <ziel>\n", stderr)
            return 1
        }
        guard let output = outputURL else {
            fputs("Fehler: --output <ziel> ist erforderlich\n", stderr)
            return 1
        }
        guard let name = presetName else {
            fputs("Fehler: --name <preset-name> ist erforderlich\n", stderr)
            return 1
        }
        guard FileManager.default.fileExists(atPath: input.path) else {
            fputs("Fehler: Datei nicht gefunden: \(input.path)\n", stderr)
            return 1
        }

        let catalog = CatalogStore(dbPath: envDBPath())
        let all = Preset.builtIn + catalog.allUserPresets()
        guard let preset = all.first(where: { $0.name.lowercased() == name.lowercased() }) else {
            fputs("Fehler: Preset '\(name)' nicht gefunden.\n", stderr)
            fputs("Verfügbare Presets: \(all.map { $0.name }.joined(separator: ", "))\n", stderr)
            return 1
        }

        let jsonModeApply = subArgs.contains("--json")
        do {
            let cg = try decodeOffMain(url: input)
            let ci = CIImage(cgImage: cg)
            let adjusted = AdjustmentRenderer.pipeline(ci, snap: preset.adjustments, exposureApplied: false, wbApplied: false)
            guard let outCG = AdjustmentRenderer.context.createCGImage(adjusted, from: adjusted.extent) else {
                fputs("Fehler: Bild konnte nicht gerendert werden\n", stderr)
                return 1
            }
            try ImageExporter.exportSingle(image: outCG, to: output, format: format, quality: quality, sourceURL: input)
            if jsonModeApply {
                let obj: [String: Any] = ["input": input.lastPathComponent, "output": output.path,
                                          "preset": name, "ok": true]
                if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
                   let s = String(data: d, encoding: .utf8) { print(s) }
            } else {
                print("OK  \(output.path)")
            }
            return 0
        } catch {
            fputs("FAIL \(input.lastPathComponent): \(error.localizedDescription)\n", stderr)
            return 1
        }

    case "delete":
        let deletePositional = subArgs.dropFirst().filter { !$0.hasPrefix("--") }
        guard let nameOrId = deletePositional.first else {
            fputs("Fehler: 'preset delete <name>' — Name angeben\n", stderr)
            return 1
        }
        let jsonDelete = subArgs.contains("--json")
        let catalog = CatalogStore(dbPath: envDBPath())
        let userPresets = catalog.allUserPresets()
        guard let found = userPresets.first(where: {
            $0.name.lowercased() == nameOrId.lowercased() || $0.id.uuidString.lowercased() == nameOrId.lowercased()
        }) else {
            fputs("Fehler: Nutzer-Preset '\(nameOrId)' nicht gefunden\n", stderr)
            return 1
        }
        catalog.deletePreset(id: found.id)
        if jsonDelete {
            let obj: [String: Any] = ["name": found.name, "id": found.id.uuidString, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Preset gelöscht: \(found.name)")
        }
        return 0

    case "save":
        // preset save <bildpfad> --name <name> [--author <text>] [--json]
        let positionals = subArgs.dropFirst().filter { !$0.hasPrefix("-") }
        var saveName: String? = nil
        var saveAuthor: String? = nil
        var savePath: String? = positionals.first
        var si = 1
        while si < subArgs.count {
            switch subArgs[si] {
            case "--name":   si += 1; if si < subArgs.count { saveName = subArgs[si] }
            case "--author": si += 1; if si < subArgs.count { saveAuthor = subArgs[si] }
            default: break
            }
            si += 1
        }
        let jsonSave = subArgs.contains("--json")
        guard let imgPath = savePath else {
            fputs("Verwendung: iphoto-cli preset save <bildpfad> --name <name>\n", stderr); return 1
        }
        guard let pName = saveName else {
            fputs("Fehler: --name <name> ist erforderlich\n", stderr); return 1
        }
        let catalog = CatalogStore(dbPath: envDBPath())
        let adj = catalog.loadAdjustments(path: imgPath) ?? AdjustmentState()
        let newPreset = Preset(name: pName, author: saveAuthor, adjustments: adj)
        catalog.savePreset(newPreset)
        if jsonSave {
            let obj: [String: Any] = ["name": pName, "id": newPreset.id.uuidString, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Preset gespeichert: \(pName) (\(newPreset.id.uuidString))")
        }
        return 0

    case "export":
        // preset export <name> --output <datei.iphotorecipe> [--json]
        let exportPositionals = subArgs.dropFirst().filter { !$0.hasPrefix("-") }
        var exportOutput: URL? = nil
        var ei = 1
        while ei < subArgs.count {
            if subArgs[ei] == "--output", ei + 1 < subArgs.count {
                exportOutput = URL(fileURLWithPath: subArgs[ei + 1]); ei += 2
            } else { ei += 1 }
        }
        let jsonExport = subArgs.contains("--json")
        guard let exportName = exportPositionals.first else {
            fputs("Verwendung: iphoto-cli preset export <name> --output <datei.iphotorecipe>\n", stderr); return 1
        }
        guard let outFile = exportOutput else {
            fputs("Fehler: --output <datei.iphotorecipe> ist erforderlich\n", stderr); return 1
        }
        let catalogE = CatalogStore(dbPath: envDBPath())
        let allE = Preset.builtIn + catalogE.allUserPresets()
        guard let found = allE.first(where: { $0.name.lowercased() == exportName.lowercased() }) else {
            fputs("Fehler: Preset '\(exportName)' nicht gefunden\n", stderr); return 1
        }
        do {
            let encoder = JSONEncoder(); encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            let data = try encoder.encode(found)
            try data.write(to: outFile)
        } catch {
            fputs("Fehler beim Schreiben: \(error.localizedDescription)\n", stderr); return 1
        }
        if jsonExport {
            let obj: [String: Any] = ["name": found.name, "output": outFile.path, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Preset exportiert: \(outFile.path)")
        }
        return 0

    case "import":
        // preset import <datei.iphotorecipe> [--json]
        let importPositionals = subArgs.dropFirst().filter { !$0.hasPrefix("-") }
        let jsonImport = subArgs.contains("--json")
        guard let importFile = importPositionals.first else {
            fputs("Verwendung: iphoto-cli preset import <datei.iphotorecipe>\n", stderr); return 1
        }
        let importURL = URL(fileURLWithPath: importFile)
        guard FileManager.default.fileExists(atPath: importURL.path) else {
            fputs("Fehler: Datei nicht gefunden: \(importURL.path)\n", stderr); return 1
        }
        do {
            let data = try Data(contentsOf: importURL)
            let decoded = try JSONDecoder().decode(Preset.self, from: data)
            let importedPreset = Preset(name: decoded.name, author: decoded.author, adjustments: decoded.adjustments)
            let catalogI = CatalogStore(dbPath: envDBPath())
            catalogI.savePreset(importedPreset)
            if jsonImport {
                let obj: [String: Any] = ["name": importedPreset.name, "id": importedPreset.id.uuidString, "ok": true]
                if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
                   let s = String(data: d, encoding: .utf8) { print(s) }
            } else {
                print("Preset importiert: \(importedPreset.name) (\(importedPreset.id.uuidString))")
            }
        } catch {
            fputs("Fehler beim Importieren: \(error.localizedDescription)\n", stderr); return 1
        }
        return 0

    default:
        fputs("Fehler: Unbekannter preset-Unterbefehl '\(sub)'. Erlaubt: list, apply, delete, save, export, import\n", stderr)
        return 1
    }
}

// MARK: - Analyse Command

private let imageExtensions: Set<String> = [
    "raf","cr2","cr3","nef","arw","dng","orf","rw2","nrw","pef",
    "srw","erf","kdc","dcr","raw","rwl","mrw","3fr","mef","iiq",
    "x3f","srf","sr2","jpg","jpeg","tiff","tif","png","heic","heif"
]

private func collectImageURLs(at url: URL) -> [URL] {
    var isDir: ObjCBool = false
    guard FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir) else { return [] }
    if isDir.boolValue {
        guard let enumerator = FileManager.default.enumerator(
            at: url, includingPropertiesForKeys: nil,
            options: [.skipsHiddenFiles]
        ) else { return [] }
        var results: [URL] = []
        for case let fileURL as URL in enumerator {
            if imageExtensions.contains(fileURL.pathExtension.lowercased()) {
                results.append(fileURL)
            }
        }
        return results.sorted { $0.lastPathComponent < $1.lastPathComponent }
    } else {
        return imageExtensions.contains(url.pathExtension.lowercased()) ? [url] : []
    }
}

private struct AnalyseResult {
    let path: String
    let filename: String
    let blurScore: Double
    let underRatio: Double
    let overRatio: Double
    let isBlurry: Bool
    let isUnder: Bool
    let isOver: Bool
}

private func runAnalyse(_ args: CLIArgs) -> Int32 {
    guard let input = args.inputs.first else {
        fputs("Fehler: Datei oder Ordner angeben — iphoto-cli analyse <datei|ordner>\n", stderr)
        return 1
    }

    let urls = collectImageURLs(at: input)
    guard !urls.isEmpty else {
        fputs("Fehler: Keine Bilddateien gefunden in '\(input.path)'\n", stderr)
        return 1
    }

    let maxDim = 1600
    var results: [AnalyseResult] = []

    for url in urls {
        // Decode at reduced size for speed
        guard let src = CGImageSourceCreateWithURL(url as CFURL, nil) else { continue }
        let hint: [CFString: Any] = [
            kCGImageSourceThumbnailMaxPixelSize: maxDim,
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true
        ]
        guard let cg = CGImageSourceCreateThumbnailAtIndex(src, 0, hint as CFDictionary) else { continue }

        let blur  = BlurDetector.score(from: cg)
        let exp   = ExposureDetector.analyze(from: cg)

        let isBlurry = blur < args.blurThreshold
        let isUnder  = exp.underRatio > args.shadowThreshold
        let isOver   = exp.overRatio  > args.highlightThreshold

        results.append(AnalyseResult(
            path:      url.path,
            filename:  url.lastPathComponent,
            blurScore: blur,
            underRatio: exp.underRatio,
            overRatio:  exp.overRatio,
            isBlurry:  isBlurry,
            isUnder:   isUnder,
            isOver:    isOver
        ))
    }

    guard !results.isEmpty else {
        fputs("Fehler: Keine Bilder konnten geladen werden in '\(input.path)'\n", stderr)
        return 1
    }

    if args.jsonOutput {
        let dicts: [[String: Any]] = results.map { r in
            var flags: [String] = []
            if r.isBlurry { flags.append("UNSCHARF") }
            if r.isUnder  { flags.append("UNTER") }
            if r.isOver   { flags.append("ÜBER") }
            return [
                "path":       r.path,
                "filename":   r.filename,
                "blur_score": r.blurScore,
                "under_ratio": r.underRatio,
                "over_ratio":  r.overRatio,
                "flags":      flags
            ] as [String: Any]
        }
        if let data = try? JSONSerialization.data(withJSONObject: dicts, options: [.prettyPrinted]),
           let str = String(data: data, encoding: .utf8) {
            print(str)
        }
        return 0
    }

    // Table output
    let colName = 36
    func pad(_ s: String, _ w: Int) -> String {
        s.count >= w ? String(s.prefix(w - 1)) + "…" : s + String(repeating: " ", count: w - s.count)
    }
    let header = "\(pad("Dateiname", colName))  \(pad("Blur", 9))  \(pad("Belicht.", 9))  Flags"
    print(header)
    print(String(repeating: "─", count: header.count + 2))

    for r in results {
        var flags: [String] = []
        if r.isBlurry { flags.append("UNSCHARF") }
        if r.isUnder  { flags.append("UNTER") }
        if r.isOver   { flags.append("ÜBER") }
        let flagStr = flags.isEmpty ? "OK" : flags.joined(separator: " ")
        let blurStr = String(format: "%9.1f", r.blurScore)
        let expStr  = String(format: "%9.3f", r.underRatio)
        print("\(pad(r.filename, colName))  \(blurStr)  \(expStr)  \(flagStr)")
    }
    print("")
    print("Gesamt: \(results.count) Datei(en)  " +
          "Unscharf: \(results.filter { $0.isBlurry }.count)  " +
          "Unterbelichtet: \(results.filter { $0.isUnder }.count)  " +
          "Überbelichtet: \(results.filter { $0.isOver }.count)")
    return 0
}

// MARK: - Inpaint Command

private func runInpaint(_ args: CLIArgs) -> Int32 {
    guard let input = args.inputs.first else {
        fputs("Fehler: Eingabedatei angeben — iphoto-cli inpaint <datei> --output <ziel>\n", stderr)
        return 1
    }
    guard let outputDir = args.outputURL ?? args.outputDir else {
        fputs("Fehler: --output <ziel> ist erforderlich\n", stderr)
        return 1
    }
    guard FileManager.default.fileExists(atPath: input.path) else {
        fputs("Fehler: Datei nicht gefunden: \(input.path)\n", stderr)
        return 1
    }

    guard let maskPath = args.maskPath else {
        fputs("Fehler: --mask <png> ist erforderlich (weiß = Bereich inpainten)\n", stderr)
        return 1
    }
    let cg: CGImage
    let mask: CGImage
    do {
        cg = try decodeOffMain(url: input)
        let raw = try decodeOffMain(url: URL(fileURLWithPath: maskPath))
        guard raw.width == cg.width, raw.height == cg.height else {
            fputs("Fehler: Maske (\(raw.width)×\(raw.height)) passt nicht zur Bildgröße (\(cg.width)×\(cg.height))\n", stderr)
            return 1
        }
        guard let binary = InpaintProcessor.binaryMask(raw), !binary.isEmpty else {
            fputs("Fehler: Maske ist leer oder unlesbar — nichts zu inpainten\n", stderr)
            return 1
        }
        mask = binary.image
    } catch {
        fputs("Fehler: Bild oder Maske konnte nicht geladen werden — \(error.localizedDescription)\n", stderr)
        return 1
    }

    let config = InpaintProcessor.Config(
        cmtDirectory:   args.cmtPath,
        checkpointPath: args.checkpointPath,
        python3Path:    args.pythonPath
    )

    do {
        try InpaintProcessor.validateSetup(config: config)
    } catch {
        fputs("Fehler: Inpaint-Setup ungültig — \(error.localizedDescription)\n", stderr)
        fputs("Tipp: CMT installieren unter https://github.com/vt-vl-lab/3d-photo-inpainting\n", stderr)
        return 1
    }

    do {
        let result = try InpaintProcessor.run(image: cg, mask: mask, config: config)
        let outURL = outputDir.appendingPathExtension("png")
        try? FileManager.default.createDirectory(
            at: outputDir.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        guard let dest = CGImageDestinationCreateWithURL(outURL as CFURL, "public.png" as CFString, 1, nil) else {
            fputs("Fehler: Ausgabedatei konnte nicht erstellt werden\n", stderr)
            return 1
        }
        CGImageDestinationAddImage(dest, result, nil)
        guard CGImageDestinationFinalize(dest) else {
            fputs("Fehler: Schreiben fehlgeschlagen\n", stderr)
            return 1
        }
        if args.jsonOutput {
            let obj: [String: Any] = ["input": input.lastPathComponent, "output": outURL.path, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("OK  \(outURL.path)")
        }
        return 0
    } catch {
        fputs("FAIL \(input.lastPathComponent): \(error.localizedDescription)\n", stderr)
        return 1
    }
}

// MARK: - HDR Test

private struct HDRPreset {
    let name: String       // Dateiname-Suffix
    let label: String      // Beschreibung
    let contrast: Float
    let saturation: Float
    let exposedness: Float
}

private let hdrPresets: [HDRPreset] = [
    HDRPreset(name: "A_default",      label: "Standard      c=1.0 s=1.0 e=1.0",  contrast: 1.0, saturation: 1.0, exposedness: 1.0),
    HDRPreset(name: "B_no_sat",       label: "Kein Sättigung c=1.0 s=0.0 e=1.0",  contrast: 1.0, saturation: 0.0, exposedness: 1.0),
    HDRPreset(name: "C_contrast",     label: "Kontrast-Heavy c=2.0 s=0.5 e=1.0",  contrast: 2.0, saturation: 0.5, exposedness: 1.0),
    HDRPreset(name: "D_exposure",     label: "Exposition-Hvy c=1.0 s=1.0 e=2.0",  contrast: 1.0, saturation: 1.0, exposedness: 2.0),
    HDRPreset(name: "E_natural",      label: "Natural        c=1.5 s=0.0 e=1.5",  contrast: 1.5, saturation: 0.0, exposedness: 1.5),
    HDRPreset(name: "F_gentle",       label: "Sanft          c=0.5 s=0.5 e=1.5",  contrast: 0.5, saturation: 0.5, exposedness: 1.5),
]

private func runHDR(_ args: CLIArgs) -> Int32 {
    let rawExts: Set<String> = ["raf","cr2","cr3","nef","arw","dng","orf","rw2","nrw","pef",
                                 "srw","erf","kdc","dcr","raw","rwl","mrw","3fr","mef","iiq",
                                 "x3f","srf","sr2","jpg","jpeg","tiff","tif","png","heic","heif"]

    // Eingabe: Ordner oder explizite Dateien
    var inputURLs: [URL]
    if args.inputs.count == 1 {
        var isDir: ObjCBool = false
        FileManager.default.fileExists(atPath: args.inputs[0].path, isDirectory: &isDir)
        if isDir.boolValue {
            inputURLs = (try? FileManager.default.contentsOfDirectory(
                at: args.inputs[0], includingPropertiesForKeys: nil
            ))?.filter { rawExts.contains($0.pathExtension.lowercased()) }
              .sorted { $0.lastPathComponent < $1.lastPathComponent } ?? []
        } else {
            inputURLs = args.inputs
        }
    } else {
        inputURLs = args.inputs
    }

    guard inputURLs.count >= 2 else {
        fputs("Fehler: Mindestens 2 Bilder für HDR-Merge benötigt (gefunden: \(inputURLs.count))\n", stderr)
        return 1
    }

    let outDir: URL
    if let d = args.outputDir {
        outDir = d
    } else if let d = args.inputs.first.map({ $0.deletingLastPathComponent() }) {
        outDir = d
    } else {
        fputs("Fehler: --output-dir <ordner> angeben\n", stderr)
        return 1
    }
    try? FileManager.default.createDirectory(at: outDir, withIntermediateDirectories: true)

    print("HDR-Merge: \(inputURLs.count) Bilder")
    for url in inputURLs { print("  · \(url.lastPathComponent)") }
    print("")
    print("Dekodiere RAWs…")

    // Alle Bilder einmalig dekodieren
    var cgImages: [CGImage] = []
    for url in inputURLs {
        do {
            let img = try decodeOffMain(url: url)
            cgImages.append(img)
            print("  ✓ \(url.lastPathComponent)  \(img.width)×\(img.height)")
        } catch {
            fputs("  ✗ \(url.lastPathComponent): \(error.localizedDescription)\n", stderr)
        }
    }

    guard cgImages.count >= 2 else {
        fputs("Fehler: Weniger als 2 Bilder dekodierbar\n", stderr)
        return 1
    }

    print("")
    print("Erzeuge \(hdrPresets.count) Preset-Varianten…")
    print(String(repeating: "─", count: 56))

    var failed = 0
    for preset in hdrPresets {
        let outURL = outDir.appendingPathComponent("hdr_\(preset.name).tiff")
        let opts = HDRMerger.Options(
            contrastWeight:   preset.contrast,
            saturationWeight: preset.saturation,
            exposednessWeight: preset.exposedness
        )
        print("[\(preset.name)]  \(preset.label)")
        let t0 = Date()
        guard let merged = HDRMerger.merge(cgImages: cgImages, options: opts) else {
            fputs("  ✗ Merge fehlgeschlagen\n", stderr)
            failed += 1
            continue
        }
        let elapsed = Date().timeIntervalSince(t0)

        // Als TIFF speichern (verlustfrei)
        guard let dest = CGImageDestinationCreateWithURL(outURL as CFURL, "public.tiff" as CFString, 1, nil) else {
            fputs("  ✗ TIFF-Ziel konnte nicht erstellt werden\n", stderr)
            failed += 1
            continue
        }
        CGImageDestinationAddImage(dest, merged, nil)
        if CGImageDestinationFinalize(dest) {
            print("  → \(outURL.lastPathComponent)  (\(String(format: "%.1f", elapsed))s)")
        } else {
            fputs("  ✗ TIFF schreiben fehlgeschlagen\n", stderr)
            failed += 1
        }
    }

    if args.jsonOutput {
        let obj: [String: Any] = [
            "input_count":  inputURLs.count,
            "decoded":      cgImages.count,
            "presets_ok":   hdrPresets.count - failed,
            "presets_total": hdrPresets.count,
            "output_dir":   outDir.path,
            "ok":           failed == 0
        ]
        if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
           let s = String(data: d, encoding: .utf8) { print(s) }
    } else {
        print(String(repeating: "─", count: 56))
        print("Fertig. \(hdrPresets.count - failed)/\(hdrPresets.count) erfolgreich → \(outDir.path)")
    }
    return failed == 0 ? 0 : 1
}

// MARK: - Shared Formatters

private enum CLIDate {
    static let iso8601 = ISO8601DateFormatter()
}

// MARK: - Plugins Command

private func runPlugins(_ subArgs: [String]) -> Int32 {
    let pluginDir: URL
    if let override = ProcessInfo.processInfo.environment["IPHOTO_PLUGINS_DIR"] {
        pluginDir = URL(fileURLWithPath: override)
    } else {
        pluginDir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("iPhoto/Plugins")
    }

    let sub = subArgs.first ?? "list"
    let jsonOutput = subArgs.contains("--json")

    switch sub {
    case "dir":
        if jsonOutput {
            let obj: [String: Any] = ["dir": pluginDir.path]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: []),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print(pluginDir.path)
        }
        return 0
    case "list":
        let urls = (try? FileManager.default.contentsOfDirectory(
            at: pluginDir, includingPropertiesForKeys: nil, options: .skipsHiddenFiles
        ).filter { $0.pathExtension == "json" }.sorted { $0.lastPathComponent < $1.lastPathComponent }) ?? []

        struct PluginInfo: Codable {
            let id: String
            let name: String
            let icon: String
            let builtin: String?
            let order: Int
            let defaultEnabled: Bool
        }

        var infos: [PluginInfo] = []
        for url in urls {
            guard let data = try? Data(contentsOf: url),
                  let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let id = obj["id"] as? String,
                  let name = obj["name"] as? String else { continue }
            infos.append(PluginInfo(
                id: id,
                name: name,
                icon: obj["icon"] as? String ?? "puzzlepiece.extension",
                builtin: obj["builtin"] as? String,
                order: obj["order"] as? Int ?? 99,
                defaultEnabled: obj["defaultEnabled"] as? Bool ?? true
            ))
        }
        infos.sort { $0.order < $1.order }

        if jsonOutput {
            if let data = try? JSONEncoder().encode(infos),
               let str = String(data: data, encoding: .utf8) {
                print(str)
            }
        } else {
            func padRight(_ s: String, _ w: Int) -> String {
                s.count >= w ? s : s + String(repeating: " ", count: w - s.count)
            }
            print("Plugin-Ordner: \(pluginDir.path)")
            print("─────────────────────────────────────")
            for p in infos {
                let kind = p.builtin != nil ? "[builtin:\(p.builtin!)]" : "[extern]"
                let orderStr = padRight(String(p.order), 4)
                let nameStr  = padRight(p.name, 30)
                print("  \(orderStr)  \(nameStr)  \(kind)  \(p.id)")
            }
            print("─────────────────────────────────────")
            print("  \(infos.count) Plugins/Panels")
        }
        return 0
    case "status", "enable", "disable":
        // Aktivierungsstatus der Panels — gleiche UserDefaults-Schlüssel wie PluginStore
        // (storageKey aus dem Plugin-JSON, sonst "plugin.<id>").
        for a in subArgs.dropFirst() where a.hasPrefix("--") && a != "--json" {
            fputs("Fehler: Unbekannte Option '\(a)' für 'plugins \(sub)'\n", stderr)
            return 1
        }
        let stateURLs = (try? FileManager.default.contentsOfDirectory(
            at: pluginDir, includingPropertiesForKeys: nil, options: .skipsHiddenFiles
        ).filter { $0.pathExtension == "json" }) ?? []

        var states: [(id: String, name: String, order: Int, defaultEnabled: Bool, key: String)] = []
        for url in stateURLs {
            guard let data = try? Data(contentsOf: url),
                  let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let id = obj["id"] as? String,
                  let name = obj["name"] as? String else { continue }
            let storageKey = obj["storageKey"] as? String ?? ""
            states.append((
                id: id,
                name: name,
                order: obj["order"] as? Int ?? 99,
                defaultEnabled: obj["defaultEnabled"] as? Bool ?? true,
                key: storageKey.isEmpty ? "plugin.\(id)" : storageKey
            ))
        }
        states.sort { $0.order != $1.order ? $0.order < $1.order : $0.name < $1.name }
        let defaults = UserDefaults.standard

        if sub == "status" {
            var rows: [[String: Any]] = []
            for p in states {
                let stored = defaults.object(forKey: p.key) as? Bool
                rows.append([
                    "id": p.id,
                    "name": p.name,
                    "enabled": stored ?? p.defaultEnabled,
                    "defaultEnabled": p.defaultEnabled,
                    "overridden": stored != nil
                ])
            }
            if jsonOutput {
                if let d = try? JSONSerialization.data(withJSONObject: rows, options: []),
                   let s = String(data: d, encoding: .utf8) { print(s) }
            } else {
                var enabledCount = 0
                for row in rows {
                    let on = row["enabled"] as? Bool ?? false
                    if on { enabledCount += 1 }
                    let mark = on ? "[an] " : "[aus]"
                    let note = (row["overridden"] as? Bool ?? false) ? "" : "  (Standard)"
                    let rowID = row["id"] as? String ?? ""
                    let rowName = row["name"] as? String ?? ""
                    print("  \(mark)  \(rowID)  —  \(rowName)\(note)")
                }
                print("  \(enabledCount) von \(rows.count) Plugins/Panels aktiv")
            }
            return 0
        }

        let positional = subArgs.dropFirst().filter { !$0.hasPrefix("--") }
        guard let targetID = positional.first else {
            fputs("Fehler: 'plugins \(sub)' benötigt eine Plugin-ID (siehe 'plugins status')\n", stderr)
            return 1
        }
        guard let target = states.first(where: { $0.id == targetID }) else {
            fputs("Fehler: Unbekanntes Plugin '\(targetID)' (siehe 'plugins status')\n", stderr)
            return 1
        }
        let newValue = sub == "enable"
        let previous = (defaults.object(forKey: target.key) as? Bool) ?? target.defaultEnabled
        defaults.set(newValue, forKey: target.key)
        defaults.synchronize()
        if jsonOutput {
            let obj: [String: Any] = [
                "id": target.id,
                "enabled": newValue,
                "changed": previous != newValue,
                "ok": true
            ]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: []),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            let verb = newValue ? "aktiviert" : "deaktiviert"
            print("Plugin '\(target.id)' \(verb)")
        }
        return 0
    case "run":
        // plugin run --command <shell-cmd> --path <bildpfad>
        // Führt einen Shell-Befehl aus ({path} wird durch den Bildpfad ersetzt) und gibt stdout aus.
        guard let ci = subArgs.firstIndex(of: "--command"), ci + 1 < subArgs.count,
              let pi = subArgs.firstIndex(of: "--path"),    pi + 1 < subArgs.count else {
            fputs("Verwendung: iphoto-cli plugin run --command <befehl> --path <bildpfad>\n", stderr)
            return 1
        }
        let runCommand = subArgs[ci + 1]
        let runPath    = subArgs[pi + 1]
        let escaped = runPath.replacingOccurrences(of: "'", with: "'\\''")
        let resolved = runCommand.replacingOccurrences(of: "{path}", with: "'\(escaped)'")
        let proc = Process()
        proc.launchPath = "/bin/zsh"
        proc.arguments  = ["-c", resolved]
        proc.environment = ProcessInfo.processInfo.environment
            .merging(["IPHOTO_PATH": runPath]) { _, new in new }
        let outPipe = Pipe()
        proc.standardOutput = outPipe
        proc.standardError  = FileHandle.nullDevice
        guard (try? proc.run()) != nil else { return 1 }
        let tout = DispatchWorkItem { proc.terminate() }
        DispatchQueue.global().asyncAfter(deadline: .now() + 5, execute: tout)
        let data = outPipe.fileHandleForReading.readDataToEndOfFile()
        proc.waitUntilExit()
        tout.cancel()
        let output = (String(data: data, encoding: .utf8) ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        print(output)
        return 0

    default:
        fputs("Fehler: Unbekannter plugins-Unterbefehl '\(sub)'. Erlaubt: list, dir, status, enable, disable, run\n", stderr)
        return 1
    }
}

// MARK: - ViewMode Command

private let viewModeKey = "library.viewMode"
private let validViewModes = ["grid", "list", "columns", "gallery"]

private func runViewMode(_ subArgs: [String]) -> Int32 {
    let sub = subArgs.first ?? ""
    let jsonMode = subArgs.contains("--json")
    switch sub {
    case "get":
        let current = appDefaults().string(forKey: viewModeKey) ?? "gallery"
        if jsonMode {
            let obj: [String: Any] = ["mode": current]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: []),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print(current)
        }
        return 0
    case "set":
        let positional = subArgs.dropFirst().filter { !$0.hasPrefix("--") }
        guard let mode = positional.first else {
            fputs("Fehler: 'viewmode set' benötigt einen Modus: grid|list|columns|gallery\n", stderr)
            return 1
        }
        let lowMode = mode.lowercased()
        guard validViewModes.contains(lowMode) else {
            fputs("Fehler: Unbekannter Modus '\(lowMode)'. Erlaubt: grid, list, columns, gallery\n", stderr)
            return 1
        }
        appDefaults().set(lowMode, forKey: viewModeKey)
        appDefaults().synchronize()
        if jsonMode {
            let obj: [String: Any] = ["mode": lowMode, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: []),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Ansicht gesetzt: \(lowMode)")
        }
        return 0
    default:
        fputs("Fehler: Unbekannter viewmode-Unterbefehl '\(sub)'. Erlaubt: get, set <modus>\n", stderr)
        return 1
    }
}

// MARK: - People

private func runPeople(_ args: [String]) -> Int32 {
    let sub = args.first ?? "list"
    let jsonMode = args.contains("--json")
    let catalog = CatalogStore(dbPath: envDBPath())

    if sub == "scan" {
        // Collect image paths (all non-flag args after "scan")
        let paths: [String] = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard !paths.isEmpty else {
            fputs("Verwendung: iphoto-cli people scan <bild1> [<bild2> ...]\n", stderr)
            return 1
        }
        var totalFaces = 0
        var results: [[String: Any]] = []
        for path in paths {
            let url = URL(fileURLWithPath: path)
            guard let src = CGImageSourceCreateWithURL(url as CFURL, nil),
                  let img = CGImageSourceCreateThumbnailAtIndex(src, 0, [
                      kCGImageSourceThumbnailMaxPixelSize: 1024,
                      kCGImageSourceCreateThumbnailFromImageAlways: true,
                      kCGImageSourceCreateThumbnailWithTransform: true
                  ] as CFDictionary) else {
                fputs("Warnung: Konnte \(path) nicht laden\n", stderr)
                continue
            }
            let filename = url.lastPathComponent
            catalog.upsertImage(path: path, filename: filename, isRAW: false,
                                width: img.width, height: img.height)
            let faces = FaceDetector.detect(in: img, imagePath: path)
            if !faces.isEmpty { catalog.insertFaces(faces) }
            catalog.markFaceScanned(path: path)
            totalFaces += faces.count
            results.append(["path": path, "faces": faces.count])
        }
        if jsonMode {
            if let data = try? JSONSerialization.data(withJSONObject: results, options: .prettyPrinted),
               let str = String(data: data, encoding: .utf8) { print(str) }
        } else {
            for r in results {
                print("\(r["faces"]!) Gesicht(er): \(r["path"]!)")
            }
            print("Gesamt: \(totalFaces) Gesicht(er) in \(paths.count) Bild(ern)")
        }
        return 0
    }

    switch sub {
    case "list":
        let people = catalog.allPeople()
        if jsonMode {
            // Face-Counts einmal vorberechnen statt allFaces() pro Person (war O(P·F) + P SQL-Queries)
            var faceCounts: [String: Int] = [:]
            for f in catalog.allFaces() { if let c = f.clusterID { faceCounts[c, default: 0] += 1 } }
            var arr: [[String: Any]] = []
            for p in people {
                var obj: [String: Any] = ["id": p.id]
                if let n = p.name { obj["name"] = n }
                obj["face_count"] = faceCounts[p.id] ?? 0
                arr.append(obj)
            }
            if let data = try? JSONSerialization.data(withJSONObject: arr, options: .prettyPrinted),
               let str = String(data: data, encoding: .utf8) {
                print(str)
            }
        } else {
            if people.isEmpty {
                print("Keine Personen im Katalog.")
            } else {
                for p in people {
                    let name = p.name ?? "(unbenannt)"
                    print("\(p.id)  \(name)")
                }
            }
        }
        return 0

    case "faces":
        var filterPath: String? = nil
        var i = 1
        while i < args.count {
            if args[i] == "--path", i + 1 < args.count { filterPath = args[i + 1]; i += 2 }
            else { i += 1 }
        }
        let faces: [FaceRecord]
        if let path = filterPath {
            faces = catalog.faces(forPath: path)
        } else {
            faces = catalog.allFaces()
        }
        if jsonMode {
            var arr: [[String: Any]] = []
            for f in faces {
                var obj: [String: Any] = [
                    "id": f.id,
                    "image_path": f.imagePath,
                    "confidence": f.confidence,
                    "bbox": ["x": f.bbox.origin.x, "y": f.bbox.origin.y, "w": f.bbox.width, "h": f.bbox.height]
                ]
                if let cid = f.clusterID { obj["cluster_id"] = cid }
                arr.append(obj)
            }
            if let data = try? JSONSerialization.data(withJSONObject: arr, options: .prettyPrinted),
               let str = String(data: data, encoding: .utf8) {
                print(str)
            }
        } else {
            if faces.isEmpty {
                print("Keine Gesichter gefunden.")
            } else {
                for f in faces {
                    let cluster = f.clusterID ?? "unzugeordnet"
                    print("\(f.id)  conf=\(String(format: "%.2f", f.confidence))  person=\(cluster)  \(f.imagePath)")
                }
            }
        }
        return 0

    case "cluster":
        var epsilon: Float = FaceClusterer.defaultEpsilon
        var i = 1
        while i < args.count {
            if args[i] == "--epsilon", i + 1 < args.count, let v = Float(args[i + 1]) {
                guard v > 0 else {
                    fputs("Fehler: --epsilon muss größer als 0 sein (angegeben: \(args[i + 1]))\n", stderr)
                    return 1
                }
                epsilon = v; i += 2
            } else { i += 1 }
        }
        let faces = catalog.allFaces()
        guard !faces.isEmpty else {
            if jsonMode {
                let empty: [String: Any] = ["clusters": 0, "noise": 0, "total_faces": 0]
                if let data = try? JSONSerialization.data(withJSONObject: empty, options: .prettyPrinted),
                   let str = String(data: data, encoding: .utf8) { print(str) }
            } else {
                print("Keine Gesichter im Katalog.")
            }
            return 0
        }

        let clusterMap = FaceClusterer.cluster(faces: faces, epsilon: epsilon)
        let clusterCount = Set(clusterMap.values.filter { $0 >= 0 }).count
        let noiseCount   = clusterMap.values.filter { $0 < 0 }.count

        catalog.deleteAutoGeneratedPeople()
        var assignments = [String: String?]()
        let clusters = Dictionary(grouping: faces.filter { (clusterMap[$0.id] ?? -1) >= 0 },
                                  by: { clusterMap[$0.id]! })
        for cFaces in clusters.values {
            let person = PersonRecord(id: UUID().uuidString, name: nil, coverFaceID: cFaces.first?.id)
            catalog.insertPerson(person)
            for face in cFaces { assignments[face.id] = person.id }
        }
        for face in faces where (clusterMap[face.id] ?? -1) < 0 { assignments[face.id] = nil }
        catalog.batchUpdateFaceClusters(assignments)

        if jsonMode {
            let obj: [String: Any] = ["clusters": clusterCount, "noise": noiseCount, "total_faces": faces.count]
            if let data = try? JSONSerialization.data(withJSONObject: obj, options: .prettyPrinted),
               let str = String(data: data, encoding: .utf8) { print(str) }
        } else {
            print("Clustering abgeschlossen: \(clusterCount) Gruppen, \(noiseCount) nicht zugeordnet (\(faces.count) Gesichter gesamt)")
        }
        return 0

    case "rename":
        guard args.count >= 3 else {
            fputs("Verwendung: iphoto-cli people rename <id> <name> [--json]\n", stderr)
            return 1
        }
        let personID = args[1]
        let newName  = args[2]
        let all = catalog.allPeople()
        guard let person = all.first(where: { $0.id == personID }) else {
            fputs("Fehler: Person '\(personID)' nicht im Katalog\n", stderr)
            return 1
        }
        var updated = person; updated.name = newName
        catalog.updatePerson(updated)
        if jsonMode {
            if let data = try? JSONSerialization.data(withJSONObject: ["id": personID, "name": newName]),
               let str = String(data: data, encoding: .utf8) { print(str) }
        } else {
            print("Person umbenannt: \(personID) → \(newName)")
        }
        return 0

    case "export-names":
        // people export-names --output <datei.csv> [--json]
        var exportOut: URL? = nil
        var i = 1
        while i < args.count {
            if args[i] == "--output", i + 1 < args.count {
                exportOut = URL(fileURLWithPath: args[i + 1]); i += 2
            } else { i += 1 }
        }
        let people = catalog.allPeople()
        let csv = "id,name\n" + people.map { p in
            let name = (p.name ?? "").replacingOccurrences(of: "\"", with: "\"\"")
            return "\(p.id),\"\(name)\""
        }.joined(separator: "\n")
        if let out = exportOut {
            do { try csv.write(to: out, atomically: true, encoding: .utf8) }
            catch { fputs("Fehler beim Schreiben: \(error.localizedDescription)\n", stderr); return 1 }
            if jsonMode {
                let obj: [String: Any] = ["output": out.path, "count": people.count, "ok": true]
                if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
                   let s = String(data: d, encoding: .utf8) { print(s) }
            } else {
                print("Exportiert: \(people.count) Person(en) → \(out.path)")
            }
        } else {
            print(csv)
        }
        return 0

    case "import-names":
        // people import-names <datei.csv> [--json]
        let importPath = args.dropFirst().first { !$0.hasPrefix("-") }
        guard let importFile = importPath else {
            fputs("Verwendung: iphoto-cli people import-names <datei.csv>\n", stderr); return 1
        }
        let importURL = URL(fileURLWithPath: importFile)
        guard FileManager.default.fileExists(atPath: importURL.path) else {
            fputs("Fehler: Datei nicht gefunden: \(importURL.path)\n", stderr); return 1
        }
        guard let content = try? String(contentsOf: importURL, encoding: .utf8) else {
            fputs("Fehler: Datei konnte nicht gelesen werden\n", stderr); return 1
        }
        var lines = content.components(separatedBy: "\n").filter { !$0.isEmpty }
        if lines.first?.lowercased().hasPrefix("id,") == true { lines.removeFirst() }
        var updated = 0
        for line in lines {
            let cols = line.components(separatedBy: ",")
            guard cols.count >= 2 else { continue }
            let id   = cols[0].trimmingCharacters(in: .whitespaces)
            var name = cols.dropFirst().joined(separator: ",").trimmingCharacters(in: .whitespaces)
            if name.hasPrefix("\"") && name.hasSuffix("\"") {
                name = String(name.dropFirst().dropLast()).replacingOccurrences(of: "\"\"", with: "\"")
            }
            let all = catalog.allPeople()
            if let person = all.first(where: { $0.id == id }) {
                var p = person; p.name = name.isEmpty ? nil : name
                catalog.updatePerson(p)
                updated += 1
            }
        }
        if jsonMode {
            let obj: [String: Any] = ["updated": updated, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Namen aktualisiert: \(updated) Person(en)")
        }
        return 0

    case "delete":
        // people delete <id> [--json] — Person löschen, Gesichter bleiben (unzugeordnet)
        guard let personID = args.dropFirst().first(where: { !$0.hasPrefix("-") }) else {
            fputs("Verwendung: iphoto-cli people delete <id> [--json]\n", stderr); return 1
        }
        guard catalog.allPeople().contains(where: { $0.id == personID }) else {
            fputs("Fehler: Person '\(personID)' nicht im Katalog\n", stderr); return 1
        }
        catalog.deletePerson(id: personID)
        if jsonMode {
            let obj: [String: Any] = ["id": personID, "deleted": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Person gelöscht: \(personID)")
        }
        return 0

    case "merge":
        // people merge <quelle-id> <ziel-id> [--dry-run] [--json]
        // Hängt alle Gesichter der Quelle an die Ziel-Person und löscht die Quelle.
        // Name/Cover des Ziels bleiben; fehlen sie dort, werden sie von der Quelle übernommen.
        let mergeUsage = "Verwendung: iphoto-cli people merge <quelle-id> <ziel-id> [--dry-run] [--json]\n"
        var mergeIDs: [String] = []
        var dryRun = false
        for a in args.dropFirst() {
            if a == "--json" { continue }
            if a == "--dry-run" { dryRun = true; continue }
            if a.hasPrefix("-") { fputs("Fehler: Unbekannte Option: \(a)\n", stderr); return 1 }
            mergeIDs.append(a)
        }
        guard mergeIDs.count == 2 else { fputs(mergeUsage, stderr); return 1 }
        let sourceID = mergeIDs[0], targetID = mergeIDs[1]
        guard sourceID != targetID else {
            fputs("Fehler: Quelle und Ziel sind identisch\n", stderr); return 1
        }
        let mergePeople = catalog.allPeople()
        guard let source = mergePeople.first(where: { $0.id == sourceID }) else {
            fputs("Fehler: Person '\(sourceID)' nicht im Katalog\n", stderr); return 1
        }
        guard let target = mergePeople.first(where: { $0.id == targetID }) else {
            fputs("Fehler: Person '\(targetID)' nicht im Katalog\n", stderr); return 1
        }
        // Ein Durchlauf über alle Gesichter: Quelle einsammeln, Ziel zählen
        var assignments: [String: String?] = [:]
        var targetFaces = 0
        for f in catalog.allFaces() {
            if f.clusterID == sourceID { assignments[f.id] = .some(targetID) }
            else if f.clusterID == targetID { targetFaces += 1 }
        }
        var merged = target
        if merged.name == nil { merged.name = source.name }
        if merged.coverFaceID == nil { merged.coverFaceID = source.coverFaceID }
        if !dryRun {
            catalog.batchUpdateFaceClusters(assignments)   // eine Transaktion
            if merged.name != target.name || merged.coverFaceID != target.coverFaceID {
                catalog.updatePerson(merged)
            }
            catalog.deletePerson(id: sourceID)
        }
        if jsonMode {
            var obj: [String: Any] = [
                "source": sourceID, "target": targetID,
                "moved_faces": assignments.count,
                "target_faces": targetFaces + assignments.count,
                "dry_run": dryRun, "ok": true
            ]
            if let n = merged.name { obj["name"] = n }
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            let label = merged.name ?? "(unbenannt)"
            let verb = dryRun ? "Würde zusammenführen" : "Zusammengeführt"
            print("\(verb): \(sourceID) → \(targetID) [\(label)], \(assignments.count) Gesicht(er) verschoben")
        }
        return 0

    case "reset":
        // people reset [--json] — alle Cluster-Zuordnungen lösen, unbenannte Personen löschen
        let before = catalog.allPeople()
        catalog.resetAllClusters()
        let kept = catalog.allPeople().count
        let removed = before.count - kept
        if jsonMode {
            let obj: [String: Any] = ["removed_people": removed, "kept_named": kept, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Cluster zurückgesetzt: \(removed) unbenannte Person(en) gelöscht, \(kept) benannte behalten")
        }
        return 0

    default:
        fputs("Fehler: Unbekannter people-Unterbefehl '\(sub)'. Erlaubt: list, faces, cluster, rename, delete, merge, reset, export-names, import-names\n", stderr)
        return 1
    }
}

// MARK: - WatchedFolder

private func watchedFoldersFileURL() -> URL {
    libraryFileURL("watchedFolders.json", override: "IPHOTO_WATCHED_FILE")
}

private func loadWatchedFoldersList() -> [WatchedFolder] {
    guard let data = try? Data(contentsOf: watchedFoldersFileURL()) else { return [] }
    return (try? JSONDecoder().decode([WatchedFolder].self, from: data)) ?? []
}

private func saveWatchedFoldersList(_ folders: [WatchedFolder]) {
    let url = watchedFoldersFileURL()
    try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(),
                                             withIntermediateDirectories: true)
    if let data = try? JSONEncoder().encode(folders) {
        try? data.write(to: url, options: .atomic)
    }
}

private func runWatched(_ args: [String]) -> Int32 {
    let sub = args.first ?? "list"
    let jsonMode = args.contains("--json")

    switch sub {
    case "list":
        let folders = loadWatchedFoldersList()
        if jsonMode {
            let arr: [[String: Any]] = folders.map { f in
                var d: [String: Any] = ["id": f.id.uuidString, "name": f.name]
                if let p = f.bookmarkPath { d["path"] = p }
                d["auto_sync"] = f.autoSync
                d["available"] = f.isAvailable
                d["removable"] = f.isRemovableMedia
                if let dest = f.importDestinationPath { d["import_dest"] = dest }
                return d
            }
            if let data = try? JSONSerialization.data(withJSONObject: arr, options: .prettyPrinted),
               let s = String(data: data, encoding: .utf8) { print(s) }
        } else {
            if folders.isEmpty {
                print("Keine überwachten Ordner konfiguriert.")
            } else {
                for f in folders {
                    let status = f.isAvailable ? "✓" : "✗"
                    let sync   = f.autoSync ? " [auto-sync]" : ""
                    let path   = f.bookmarkPath ?? "(unbekannt)"
                    print("\(status) \(f.name)\(sync)")
                    print("   Pfad: \(path)")
                    print("   ID:   \(f.id.uuidString)")
                }
            }
        }
        return 0

    case "add":
        let positionals = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard let pathStr = positionals.first else {
            fputs("Verwendung: iphoto-cli watched add <pfad> [--auto-sync] [--json]\n", stderr)
            return 1
        }
        let url = URL(fileURLWithPath: pathStr).standardizedFileURL
        guard FileManager.default.fileExists(atPath: url.path) else {
            fputs("Fehler: Verzeichnis nicht gefunden: \(url.path)\n", stderr)
            return 1
        }
        var folders = loadWatchedFoldersList()
        guard !folders.contains(where: { $0.bookmarkPath == url.path }) else {
            fputs("Fehler: Ordner wird bereits überwacht: \(url.path)\n", stderr)
            return 1
        }
        guard let newFolder = try? WatchedFolder(url: url) else {
            fputs("Fehler: Bookmark konnte nicht erstellt werden für: \(url.path)\n", stderr)
            return 1
        }
        var added = newFolder
        if args.contains("--auto-sync") {
            // WatchedFolder is a struct; mutate via local copy
            var mutable = added; mutable.autoSync = true; added = mutable
        }
        folders.append(added)
        saveWatchedFoldersList(folders)
        if jsonMode {
            let obj: [String: Any] = ["id": added.id.uuidString, "name": added.name,
                                      "path": url.path, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Ordner hinzugefügt: \(url.path)")
        }
        return 0

    case "remove":
        let positionals = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard let nameOrId = positionals.first else {
            fputs("Verwendung: iphoto-cli watched remove <name|id> [--json]\n", stderr)
            return 1
        }
        var folders = loadWatchedFoldersList()
        guard let idx = folders.firstIndex(where: {
            $0.id.uuidString.lowercased() == nameOrId.lowercased() ||
            $0.name.lowercased() == nameOrId.lowercased() ||
            $0.bookmarkPath == nameOrId
        }) else {
            fputs("Fehler: Ordner '\(nameOrId)' nicht gefunden\n", stderr)
            return 1
        }
        let removed = folders.remove(at: idx)
        saveWatchedFoldersList(folders)
        if jsonMode {
            let obj: [String: Any] = ["id": removed.id.uuidString, "name": removed.name, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Ordner entfernt: \(removed.name)")
        }
        return 0

    case "check":
        let positionals = args.dropFirst().filter { !$0.hasPrefix("-") }
        let folders = loadWatchedFoldersList()
        let toCheck = positionals.isEmpty ? folders : folders.filter {
            $0.id.uuidString.lowercased() == positionals[0].lowercased() ||
            $0.name.lowercased() == positionals[0].lowercased()
        }
        guard !toCheck.isEmpty else {
            fputs("Fehler: Kein passender Ordner gefunden\n", stderr); return 1
        }
        if jsonMode {
            let arr: [[String: Any]] = toCheck.map { f in
                ["id": f.id.uuidString, "name": f.name,
                 "path": f.bookmarkPath ?? "",
                 "available": f.isAvailable, "removable": f.isRemovableMedia]
            }
            if let d = try? JSONSerialization.data(withJSONObject: arr, options: .prettyPrinted),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            for f in toCheck {
                let avail = f.isAvailable ? "verfügbar" : "nicht erreichbar"
                let rem   = f.isRemovableMedia ? " (Wechselmedium)" : ""
                print("\(f.name): \(avail)\(rem)")
            }
        }
        return 0

    case "set":
        // Entspricht toggleAutoSync / setImportDestination in der App (nur das Feld, kein Rescan).
        let usage = "Verwendung: iphoto-cli watched set <name|id> [--auto-sync on|off] [--import-dest <pfad>|--clear-import-dest] [--json]\n"
        var positionals: [String] = []
        var autoSync: Bool? = nil
        var importDest: String? = nil
        var clearDest = false
        var i = 1
        while i < args.count {
            let a = args[i]
            switch a {
            case "--auto-sync":
                i += 1
                guard i < args.count else { fputs("Fehler: --auto-sync braucht on|off\n", stderr); return 1 }
                switch args[i].lowercased() {
                case "on", "true", "1":   autoSync = true
                case "off", "false", "0": autoSync = false
                default:
                    fputs("Fehler: --auto-sync erlaubt: on|off (war '\(args[i])')\n", stderr); return 1
                }
            case "--import-dest":
                i += 1
                guard i < args.count else { fputs("Fehler: --import-dest braucht einen Pfad\n", stderr); return 1 }
                importDest = URL(fileURLWithPath: args[i]).standardizedFileURL.path
            case "--clear-import-dest":
                clearDest = true
            case "--json":
                break
            default:
                if a.hasPrefix("--") { fputs("Fehler: Unbekannte Option '\(a)'\n", stderr); return 1 }
                positionals.append(a)
            }
            i += 1
        }
        guard positionals.count == 1 else { fputs(usage, stderr); return 1 }
        guard autoSync != nil || importDest != nil || clearDest else {
            fputs("Fehler: Nichts zu ändern — --auto-sync, --import-dest oder --clear-import-dest angeben\n", stderr)
            return 1
        }
        guard !(importDest != nil && clearDest) else {
            fputs("Fehler: --import-dest und --clear-import-dest schließen sich aus\n", stderr); return 1
        }
        if let dest = importDest {
            var isDir: ObjCBool = false
            guard FileManager.default.fileExists(atPath: dest, isDirectory: &isDir), isDir.boolValue else {
                fputs("Fehler: Import-Ziel ist kein vorhandenes Verzeichnis: \(dest)\n", stderr); return 1
            }
        }
        let query = positionals[0]
        var folders = loadWatchedFoldersList()
        guard let idx = folders.firstIndex(where: {
            $0.id.uuidString.lowercased() == query.lowercased() ||
            $0.name.lowercased() == query.lowercased() ||
            $0.bookmarkPath == query
        }) else {
            fputs("Fehler: Ordner '\(query)' nicht gefunden\n", stderr)
            return 1
        }
        var folder = folders[idx]
        let before = (folder.autoSync, folder.importDestinationPath)
        if let v = autoSync { folder.autoSync = v }
        if let dest = importDest { folder.importDestinationPath = dest }
        if clearDest { folder.importDestinationPath = nil }
        let changed = before.0 != folder.autoSync || before.1 != folder.importDestinationPath
        if changed {
            folders[idx] = folder
            saveWatchedFoldersList(folders)
        }
        if jsonMode {
            let obj: [String: Any] = ["id": folder.id.uuidString, "name": folder.name,
                                      "auto_sync": folder.autoSync,
                                      "import_dest": folder.importDestinationPath.map { $0 as Any } ?? NSNull(),
                                      "changed": changed, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            let sync = folder.autoSync ? "an" : "aus"
            let dest = folder.importDestinationPath ?? "(keins)"
            print("\(folder.name): Auto-Sync \(sync), Import-Ziel \(dest)\(changed ? "" : " — unverändert")")
        }
        return 0

    default:
        fputs("Fehler: Unbekannter watched-Unterbefehl '\(sub)'. Erlaubt: list, add, remove, check, set\n", stderr)
        return 1
    }
}

// MARK: - BackupConfig

private func runBackupConfig(_ args: [String]) -> Int32 {
    let sub = args.first ?? "get"
    let jsonMode = args.contains("--json")
    let d = appDefaults()

    switch sub {
    case "get":
        let quality   = (d.object(forKey: "backup.jpegQuality") as? Double) ?? 0.85
        let metadata  = (d.object(forKey: "backup.copyMetadata") as? Bool) ?? true
        let downscale = (d.object(forKey: "backup.downscaleEnabled") as? Bool) ?? false
        let longSide  = (d.object(forKey: "backup.longSidePixels") as? Int) ?? 2560
        let mode      = d.string(forKey: "backup.collisionMode") ?? "rename"
        let destPath  = d.string(forKey: "backup.destinationDisplayPath")
            ?? (FileManager.default.urls(for: .picturesDirectory, in: .userDomainMask)[0]
                .appendingPathComponent("iPhoto/Backups").path)
        if jsonMode {
            let obj: [String: Any] = [
                "jpeg_quality": quality,
                "copy_metadata": metadata,
                "downscale_enabled": downscale,
                "long_side_pixels": longSide,
                "collision_mode": mode,
                "destination": destPath
            ]
            if let data = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: data, encoding: .utf8) { print(s) }
        } else {
            print("Backup-Konfiguration:")
            print("  Zielordner:    \(destPath)")
            print("  JPEG-Qualität: \(Int(quality * 100))%")
            print("  Metadaten:     \(metadata ? "ja" : "nein")")
            print("  Herunterskal.: \(downscale ? "ja (\(longSide)px lange Seite)" : "nein")")
            print("  Kollision:     \(mode)")
        }
        return 0

    case "set":
        var i = 1
        while i < args.count {
            switch args[i] {
            case "--quality":
                i += 1
                if i < args.count, let v = Double(args[i]), v > 0, v <= 1 {
                    d.set(v, forKey: "backup.jpegQuality")
                } else {
                    fputs("Fehler: --quality braucht eine Zahl 0.1–1.0\n", stderr); return 1
                }
            case "--mode":
                i += 1
                if i < args.count, ["rename","skip","overwrite"].contains(args[i]) {
                    d.set(args[i], forKey: "backup.collisionMode")
                } else {
                    fputs("Fehler: --mode erlaubt: rename, skip, overwrite\n", stderr); return 1
                }
            case "--dest":
                i += 1
                if i < args.count {
                    let url = URL(fileURLWithPath: args[i])
                    d.set(url.path, forKey: "backup.destinationDisplayPath")
                } else {
                    fputs("Fehler: --dest braucht einen Pfad\n", stderr); return 1
                }
            case "--downscale":
                d.set(true, forKey: "backup.downscaleEnabled")
            case "--no-downscale":
                d.set(false, forKey: "backup.downscaleEnabled")
            case "--long-side":
                i += 1
                if i < args.count, let v = Int(args[i]), v >= 100 {
                    d.set(v, forKey: "backup.longSidePixels")
                } else {
                    fputs("Fehler: --long-side braucht eine Zahl ≥ 100\n", stderr); return 1
                }
            case "--metadata":
                d.set(true, forKey: "backup.copyMetadata")
            case "--no-metadata":
                d.set(false, forKey: "backup.copyMetadata")
            default: break
            }
            i += 1
        }
        d.synchronize()
        if jsonMode {
            let obj: [String: Any] = ["ok": true]
            if let data = try? JSONSerialization.data(withJSONObject: obj),
               let s = String(data: data, encoding: .utf8) { print(s) }
        } else {
            print("Backup-Konfiguration gespeichert.")
        }
        return 0

    case "run":
        // Parse sources and options
        var sources: [URL] = []
        var destPath: String? = nil
        var modeStr: String? = nil
        var longSide: Int? = nil
        var quality: Double? = nil
        var i = 1
        while i < args.count {
            let a = args[i]
            if a == "--dest", i + 1 < args.count {
                destPath = args[i + 1]; i += 2
            } else if a == "--mode", i + 1 < args.count {
                modeStr = args[i + 1]; i += 2
            } else if a == "--long-side", i + 1 < args.count {
                longSide = Int(args[i + 1]); i += 2
            } else if a == "--quality", i + 1 < args.count {
                quality = Double(args[i + 1]); i += 2
            } else if a == "--json" {
                i += 1
            } else if !a.hasPrefix("--") {
                sources.append(URL(fileURLWithPath: a)); i += 1
            } else {
                i += 1
            }
        }
        guard !sources.isEmpty else {
            fputs("Fehler: backup run benötigt mindestens eine Quelldatei.\n", stderr)
            return 1
        }
        let root: URL
        if let dp = destPath {
            root = URL(fileURLWithPath: dp)
        } else {
            root = FileManager.default.urls(for: .picturesDirectory, in: .userDomainMask)[0]
                .appendingPathComponent("iPhoto/Backups")
        }
        let settings = BackupSettings()
        if let q = quality { settings.jpegQuality = q }
        if let ls = longSide { settings.longSidePixels = ls; settings.downscaleEnabled = true }
        if let m = modeStr, let mode = BackupSettings.CollisionMode(rawValue: m) {
            settings.collisionMode = mode
        }
        var written = 0, skipped = 0, failed = 0
        let batch = BackupService.Batch()
        var results = [BackupService.Result?](repeating: nil, count: sources.count)
        let resultsLock = NSLock()
        _ = try? offMain {
            DispatchQueue.concurrentPerform(iterations: sources.count) { idx in
                let result = BackupService.backup(source: sources[idx], root: root,
                                                  settings: settings, batch: batch)
                resultsLock.lock()
                results[idx] = result
                resultsLock.unlock()
            }
        }
        for (src, result) in zip(sources, results) {
            switch result ?? .failed(reason: "Backup fehlgeschlagen") {
            case .written:   written += 1
            case .skipped:   skipped += 1
            case .failed(let r):
                failed += 1
                if !jsonMode { fputs("FAIL \(src.lastPathComponent): \(r)\n", stderr) }
            }
        }
        if jsonMode {
            let obj: [String: Any] = ["written": written, "skipped": skipped, "failed": failed]
            if let data = try? JSONSerialization.data(withJSONObject: obj, options: [.sortedKeys]),
               let s = String(data: data, encoding: .utf8) { print(s) }
        } else {
            print("Backup: \(written) geschrieben, \(skipped) übersprungen, \(failed) fehlgeschlagen.")
        }
        return failed > 0 ? 1 : 0

    default:
        fputs("Fehler: Unbekannter backup-Unterbefehl '\(sub)'. Erlaubt: get, set, run\n", stderr)
        return 1
    }
}

// MARK: - SmartFolder

private func smartFolderFileURL() -> URL {
    if let dbPath = envDBPath() {
        return URL(fileURLWithPath: dbPath).deletingLastPathComponent()
            .appendingPathComponent("smartFolders.json")
    }
    return FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("iPhoto/smartFolders.json")
}

private func loadSmartFolders() -> [SmartFolder] {
    guard let data = try? Data(contentsOf: smartFolderFileURL()),
          let arr  = try? JSONDecoder().decode([SmartFolder].self, from: data)
    else { return [] }
    return arr
}

private func saveSmartFolders(_ folders: [SmartFolder]) -> Bool {
    let url = smartFolderFileURL()
    try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(),
                                             withIntermediateDirectories: true)
    guard let data = try? JSONEncoder().encode(folders) else { return false }
    return (try? data.write(to: url)) != nil
}

private func parseSFCriteria(_ args: [String]) -> [SmartFolderCriterion] {
    var criteria: [SmartFolderCriterion] = []
    if let idx = args.firstIndex(of: "--rating-min"), idx + 1 < args.count {
        if let n = Int(args[idx + 1]), n >= 0, n <= 5 {
            var c = SmartFolderCriterion()
            c.attribute = .rating; c.op = .greaterThan; c.ratingValue = n
            criteria.append(c)
        } else {
            fputs("Fehler: --rating-min muss zwischen 0 und 5 liegen (angegeben: \(args[idx + 1]))\n", stderr)
        }
    }
    if let idx = args.firstIndex(of: "--flag"), idx + 1 < args.count,
       let f = FlagStatus(rawValue: args[idx + 1].lowercased()) {
        var c = SmartFolderCriterion()
        c.attribute = .flag; c.op = .isExact; c.flagValue = f
        criteria.append(c)
    }
    if let idx = args.firstIndex(of: "--color"), idx + 1 < args.count,
       let col = ColorLabel(rawValue: args[idx + 1].lowercased()) {
        var c = SmartFolderCriterion()
        c.attribute = .colorLabel; c.op = .isExact; c.colorValue = col
        criteria.append(c)
    }
    return criteria
}

private func runSmartFolder(_ args: [String]) -> Int32 {
    guard let sub = args.first else {
        fputs("Verwendung: iphoto-cli smartfolder list|query|create|update|rename|delete|sync|sql|count [opts]\n", stderr)
        return 1
    }
    let subArgs  = Array(args.dropFirst())
    let jsonMode = args.contains("--json")

    switch sub {
    case "list":
        let folders = loadSmartFolders()
        if jsonMode {
            let items = folders.map { ["id": $0.id.uuidString, "name": $0.name] }
            if let data = try? JSONSerialization.data(withJSONObject: items),
               let str = String(data: data, encoding: .utf8) { print(str) }
            else { print("[]") }
        } else {
            if folders.isEmpty { print("(keine Smart-Ordner)") }
            else { folders.forEach { print("[\($0.id.uuidString)] \($0.name)") } }
        }
        return 0

    case "query":
        guard let name = subArgs.first(where: { !$0.hasPrefix("--") }) else {
            fputs("Verwendung: iphoto-cli smartfolder query <name> [--json]\n", stderr)
            return 1
        }
        guard let sf = loadSmartFolders().first(where: { $0.name == name }) else {
            fputs("Fehler: Smart-Ordner '\(name)' nicht gefunden\n", stderr)
            return 1
        }
        let catalog = CatalogStore(dbPath: envDBPath())
        guard let paths = catalog.orderedPathsForSmartFolder(sf) else {
            fputs("Fehler: Smart-Ordner enthält nicht ausführbare Kriterien (runtime-only)\n", stderr)
            return 1
        }
        if jsonMode {
            if let data = try? JSONSerialization.data(withJSONObject: paths),
               let str = String(data: data, encoding: .utf8) { print(str) }
            else { print("[]") }
        } else {
            if paths.isEmpty { print("(keine Treffer)") }
            else { paths.forEach { print($0) } }
        }
        return 0

    case "create":
        guard let name = subArgs.first(where: { !$0.hasPrefix("--") }) else {
            fputs("Verwendung: iphoto-cli smartfolder create <name> [--rating-min N] [--flag pick|reject] [--color red|yellow|green|blue] [--json]\n", stderr)
            return 1
        }
        var folders = loadSmartFolders()
        guard !folders.contains(where: { $0.name == name }) else {
            fputs("Fehler: Smart-Ordner '\(name)' existiert bereits\n", stderr)
            return 1
        }
        var sf = SmartFolder(name: name)
        sf.criteria = parseSFCriteria(subArgs)
        folders.append(sf)
        guard saveSmartFolders(folders) else {
            fputs("Fehler: Konnte Smart-Ordner nicht speichern\n", stderr)
            return 1
        }
        if jsonMode {
            if let data = try? JSONEncoder().encode(sf),
               let str = String(data: data, encoding: .utf8) { print(str) }
        } else {
            print("Smart-Ordner erstellt: [\(sf.id.uuidString)] \(name)")
        }
        return 0

    case "update":
        let positional = subArgs.filter { !$0.hasPrefix("--") }
        guard let name = positional.first else {
            fputs("Verwendung: iphoto-cli smartfolder update <name> [--rating-min N] [--flag pick|reject] [--color red|yellow|green|blue]\n", stderr)
            return 1
        }
        var folders = loadSmartFolders()
        guard let idx = folders.firstIndex(where: { $0.name == name }) else {
            fputs("Fehler: Smart-Ordner '\(name)' nicht gefunden\n", stderr)
            return 1
        }
        folders[idx].criteria = parseSFCriteria(subArgs)
        guard saveSmartFolders(folders) else {
            fputs("Fehler: Konnte Smart-Ordner nicht speichern\n", stderr)
            return 1
        }
        if jsonMode {
            if let data = try? JSONEncoder().encode(folders[idx]),
               let str = String(data: data, encoding: .utf8) { print(str) }
        } else {
            print("Smart-Ordner aktualisiert: \(name)")
        }
        return 0

    case "rename":
        let positional = subArgs.filter { !$0.hasPrefix("--") }
        guard positional.count >= 2 else {
            fputs("Verwendung: iphoto-cli smartfolder rename <alter-name> <neuer-name>\n", stderr)
            return 1
        }
        let oldName = positional[0]; let newName = positional[1]
        var folders = loadSmartFolders()
        guard let idx = folders.firstIndex(where: { $0.name == oldName }) else {
            fputs("Fehler: Smart-Ordner '\(oldName)' nicht gefunden\n", stderr)
            return 1
        }
        guard !folders.contains(where: { $0.name == newName }) else {
            fputs("Fehler: Smart-Ordner '\(newName)' existiert bereits\n", stderr)
            return 1
        }
        folders[idx].name = newName
        guard saveSmartFolders(folders) else {
            fputs("Fehler: Konnte Smart-Ordner nicht speichern\n", stderr)
            return 1
        }
        if jsonMode {
            let obj: [String: Any] = ["old_name": oldName, "new_name": newName, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Smart-Ordner umbenannt: \(oldName) → \(newName)")
        }
        return 0

    case "delete":
        guard let name = subArgs.first(where: { !$0.hasPrefix("--") }) else {
            fputs("Verwendung: iphoto-cli smartfolder delete <name>\n", stderr)
            return 1
        }
        var folders = loadSmartFolders()
        let before = folders.count
        folders.removeAll { $0.name == name }
        guard folders.count < before else {
            fputs("Fehler: Smart-Ordner '\(name)' nicht gefunden\n", stderr)
            return 1
        }
        guard saveSmartFolders(folders) else {
            fputs("Fehler: Konnte Smart-Ordner nicht speichern\n", stderr)
            return 1
        }
        let jsonDelete = subArgs.contains("--json")
        if jsonDelete {
            let obj: [String: Any] = ["name": name, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Smart-Ordner gelöscht: \(name)")
        }
        return 0

    case "sync":
        let catalog = CatalogStore(dbPath: envDBPath())
        let targetName = subArgs.first(where: { !$0.hasPrefix("--") })
        let folders = loadSmartFolders()
        let toSync = targetName.map { n in folders.filter { $0.name == n } } ?? folders
        if let name = targetName, toSync.isEmpty {
            fputs("Fehler: Smart-Ordner '\(name)' nicht gefunden\n", stderr)
            return 1
        }
        var synced: [[String: Any]] = []
        for sf in toSync {
            guard let paths = catalog.orderedPathsForSmartFolder(sf) else { continue }
            let urls = paths.map { URL(fileURLWithPath: $0) }
            SmartFolderFileSync.sync(sf, matchingURLs: urls)
            synced.append(["name": sf.name, "count": paths.count])
        }
        if jsonMode {
            let obj: [String: Any] = ["synced": synced, "total": synced.count, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: .prettyPrinted),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            if synced.isEmpty { print("(keine synchronisierbaren Smart-Ordner)") }
            else {
                for s in synced { print("Sync: \(s["name"]!)  (\(s["count"]!) Bilder)") }
                let dir = SmartFolderFileSync.root.path
                print("Symlinks unter: \(dir)")
            }
        }
        return 0

    case "sql":
        // Zeigt das vom SmartFolderSQLGenerator erzeugte SQL — Debugging für Smart-Ordner-Regeln.
        guard let name = subArgs.first(where: { !$0.hasPrefix("--") }) else {
            fputs("Verwendung: iphoto-cli smartfolder sql <name> [--count] [--json]\n", stderr)
            return 1
        }
        guard let sf = loadSmartFolders().first(where: { $0.name == name }) else {
            fputs("Fehler: Smart-Ordner '\(name)' nicht gefunden\n", stderr)
            return 1
        }
        let countMode = subArgs.contains("--count")
        let version = (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String) ?? "cli"
        let sql = countMode
            ? SmartFolderSQLGenerator.generateCount(for: sf)
            : SmartFolderSQLGenerator.generate(for: sf, version: version)
        let runtimeOnly = SmartFolderSQLGenerator.hasRuntimeOnlyCriteria(sf)
        if jsonMode {
            let obj: [String: Any] = ["name": sf.name, "id": sf.id.uuidString,
                                      "kind": countMode ? "count" : "select",
                                      "criteria": sf.criteria.count,
                                      "matchAll": sf.matchAll,
                                      "runtimeOnly": runtimeOnly,
                                      "sql": sql]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print(sql)
            if runtimeOnly {
                fputs("Hinweis: enthält Laufzeit-Kriterien — SQL ist nicht vollständig ausführbar\n", stderr)
            }
        }
        return 0

    case "count":
        // Sidebar-Badge-Zähler (COUNT-Query ohne ORDER BY/LIMIT) für einen oder alle Smart-Ordner.
        let targetName = subArgs.first(where: { !$0.hasPrefix("--") })
        let folders = loadSmartFolders()
        let selected = targetName.map { n in folders.filter { $0.name == n } } ?? folders
        if let name = targetName, selected.isEmpty {
            fputs("Fehler: Smart-Ordner '\(name)' nicht gefunden\n", stderr)
            return 1
        }
        let catalog = CatalogStore(dbPath: envDBPath())
        let t0 = Date()
        var rows: [[String: Any]] = []
        rows.reserveCapacity(selected.count)
        for sf in selected {
            var row: [String: Any] = ["name": sf.name, "id": sf.id.uuidString]
            if let n = catalog.countForSmartFolder(sf) {
                row["count"] = n
                row["runtimeOnly"] = false
            } else {
                row["count"] = NSNull()
                row["runtimeOnly"] = true
            }
            rows.append(row)
        }
        let ms = Int(Date().timeIntervalSince(t0) * 1000)
        if jsonMode {
            let obj: [String: Any] = ["folders": rows, "total": rows.count, "ms": ms]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            if rows.isEmpty { print("(keine Smart-Ordner)") }
            for r in rows {
                let c = (r["count"] as? Int).map { String($0) } ?? "– (Laufzeit-Kriterien)"
                print("\(r["name"]!): \(c)")
            }
        }
        return 0

    default:
        fputs("Verwendung: iphoto-cli smartfolder list|query|create|update|rename|delete|sync|sql|count [opts]\n", stderr)
        return 1
    }
}

// MARK: - Stack

private func runStack(_ args: [String]) -> Int32 {
    guard let sub = args.first else {
        fputs("Verwendung: iphoto-cli stack list|query [opts]\n", stderr)
        return 1
    }
    let jsonMode = args.contains("--json")
    let catalog  = CatalogStore(dbPath: envDBPath())
    let raw      = catalog.allImagesWithSeqNumbers()

    // Build StackDetector items and keep path mapping
    var idToPath: [UUID: String] = [:]
    let items: [StackDetector.Item] = raw.map { entry in
        let id = UUID()
        idToPath[id] = entry.path
        return StackDetector.Item(id: id, filename: entry.filename, seq: entry.seq)
    }
    let result = StackDetector.detect(items)

    switch sub {
    case "list":
        // Build stack groups: leader → member paths (leader first)
        var stacks: [(leader: String, members: [String], count: Int)] = []
        for (leaderID, memberIDs) in result.membersByLeader {
            guard let leaderPath = idToPath[leaderID] else { continue }
            let memberPaths = memberIDs.compactMap { idToPath[$0] }.sorted()
            stacks.append((leaderPath, memberPaths, memberIDs.count))
        }
        stacks.sort { $0.leader < $1.leader }
        if jsonMode {
            let objects: [[String: Any]] = stacks.map {
                ["leader": $0.leader, "members": $0.members, "count": $0.count]
            }
            if let data = try? JSONSerialization.data(withJSONObject: objects),
               let str = String(data: data, encoding: .utf8) { print(str) }
            else { print("[]") }
        } else {
            if stacks.isEmpty { print("Keine Serienbild-Stapel im Katalog.") }
            else {
                for s in stacks {
                    print("Stapel (\(s.count) Bilder):")
                    print("  Leader: \(s.leader)")
                    for m in s.members { print("    \(m)") }
                }
            }
        }
        return 0

    case "query":
        guard let path = args.dropFirst().first(where: { !$0.hasPrefix("--") }) else {
            fputs("Verwendung: iphoto-cli stack query <bildpfad> [--json]\n", stderr)
            return 1
        }
        guard let myID = idToPath.first(where: { $0.value == path })?.key else {
            fputs("Fehler: Pfad nicht im Katalog oder keine Sequenznummer\n", stderr)
            return 1
        }
        guard let leaderID = result.leaderByMember[myID],
              let leaderPath = idToPath[leaderID],
              let memberIDs = result.membersByLeader[leaderID] else {
            if jsonMode { print("{\"stack\":null}") } else { print("Bild gehört zu keinem Stapel.") }
            return 0
        }
        let memberPaths = memberIDs.compactMap { idToPath[$0] }.sorted()
        if jsonMode {
            let obj: [String: Any] = ["leader": leaderPath, "members": memberPaths, "count": memberIDs.count]
            if let data = try? JSONSerialization.data(withJSONObject: obj),
               let str = String(data: data, encoding: .utf8) { print(str) }
        } else {
            print("Stapel (\(memberIDs.count) Bilder), Leader: \(leaderPath)")
            for m in memberPaths { print("  \(m)") }
        }
        return 0

    default:
        fputs("Verwendung: iphoto-cli stack list|query [opts]\n", stderr)
        return 1
    }
}

// MARK: - Storage

private func runStorage(_ args: [String]) -> Int32 {
    let jsonMode = args.contains("--json")
    let catalog  = CatalogStore(dbPath: envDBPath())

    let images   = catalog.allImages()
    let trashed  = catalog.trashedPaths()
    let backedUp = catalog.backedUpPaths()

    let totalCount  = images.count
    let trashedCount = trashed.count
    let backedCount  = backedUp.count
    let totalBytes: Int64 = images.reduce(0) { $0 + $1.sizeBytes }

    if jsonMode {
        let obj: [String: Any] = [
            "total_images":   totalCount,
            "backed_up":      backedCount,
            "trashed":        trashedCount,
            "library_bytes":  totalBytes
        ]
        if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
           let s = String(data: d, encoding: .utf8) { print(s) }
    } else {
        let fmt = ByteCountFormatter()
        fmt.allowedUnits = [.useGB, .useMB, .useKB]
        fmt.countStyle = .file
        print("Speicherübersicht:")
        print("  Bilder gesamt:  \(totalCount)")
        print("  Gesichert:      \(backedCount)")
        print("  Papierkorb:     \(trashedCount)")
        print("  Bibliotheksgröße: \(fmt.string(fromByteCount: totalBytes))")
    }
    return 0
}

// MARK: - Trash

private func runTrash(_ args: [String]) -> Int32 {
    guard let sub = args.first else {
        fputs("Verwendung: iphoto-cli trash list|mark|mark-rejected|restore|empty [opts]\n", stderr)
        return 1
    }
    let jsonMode = args.contains("--json")
    let catalog  = CatalogStore(dbPath: envDBPath())

    switch sub {
    case "list":
        let paths = Array(catalog.trashedPaths()).sorted()
        if jsonMode {
            if let data = try? JSONSerialization.data(withJSONObject: paths),
               let str = String(data: data, encoding: .utf8) { print(str) }
            else { print("[]") }
        } else {
            if paths.isEmpty { print("(Papierkorb leer)") }
            else { paths.forEach { print($0) } }
        }
        return 0

    case "mark":
        let paths = Array(args.dropFirst()).filter { !$0.hasPrefix("--") }
        guard !paths.isEmpty else {
            fputs("Verwendung: iphoto-cli trash mark <bildpfad> [...]\n", stderr)
            return 1
        }
        catalog.setTrashed(paths: paths, true)
        if jsonMode {
            let obj: [String: Any] = ["count": paths.count, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("\(paths.count) Bild(er) in den Papierkorb verschoben")
        }
        return 0

    case "restore":
        let subArgs = Array(args.dropFirst()).filter { !$0.hasPrefix("--") }
        if subArgs.first == "--all" || args.contains("--all") {
            let all = Array(catalog.trashedPaths())
            catalog.setTrashed(paths: all, false)
            if jsonMode {
                let obj: [String: Any] = ["count": all.count, "ok": true]
                if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
                   let s = String(data: d, encoding: .utf8) { print(s) }
            } else {
                print("\(all.count) Bild(er) aus dem Papierkorb wiederhergestellt")
            }
        } else {
            guard !subArgs.isEmpty else {
                fputs("Verwendung: iphoto-cli trash restore <bildpfad>|--all\n", stderr)
                return 1
            }
            catalog.setTrashed(paths: subArgs, false)
            if jsonMode {
                let obj: [String: Any] = ["count": subArgs.count, "ok": true]
                if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
                   let s = String(data: d, encoding: .utf8) { print(s) }
            } else {
                print("\(subArgs.count) Bild(er) wiederhergestellt")
            }
        }
        return 0

    case "mark-rejected":
        // trash mark-rejected [--dry-run] [--json] — alle als "reject" markierten Bilder
        // in einem Rutsch in den Papierkorb legen (bereits getrashte werden übersprungen).
        let extra = args.dropFirst().filter { !$0.hasPrefix("-") }
        let unknownFlags = args.dropFirst().filter { $0.hasPrefix("-") && $0 != "--json" && $0 != "--dry-run" }
        guard extra.isEmpty, unknownFlags.isEmpty else {
            fputs("Verwendung: iphoto-cli trash mark-rejected [--dry-run] [--json]\n", stderr)
            return 1
        }
        let dryRun = args.contains("--dry-run")
        let already = catalog.trashedPaths()
        let rejected = catalog.images(flaggedAs: FlagStatus.reject.rawValue)
            .map { $0.path }
            .filter { !already.contains($0) }
            .sorted()
        if !dryRun && !rejected.isEmpty { catalog.setTrashed(paths: rejected, true) }
        if jsonMode {
            let obj: [String: Any] = ["paths": rejected, "count": rejected.count,
                                      "dry_run": dryRun, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            rejected.forEach { print($0) }
            print(dryRun ? "\(rejected.count) abgelehnte(s) Bild(er) würden in den Papierkorb verschoben (Probelauf)"
                         : "\(rejected.count) abgelehnte(s) Bild(er) in den Papierkorb verschoben")
        }
        return 0

    case "empty":
        let count = catalog.emptyTrash()
        if jsonMode {
            let obj: [String: Any] = ["count": count, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Papierkorb geleert: \(count) Einträge entfernt")
        }
        return 0

    default:
        fputs("Verwendung: iphoto-cli trash list|mark|mark-rejected|restore|empty [opts]\n", stderr)
        return 1
    }
}

// MARK: - Archive (Bildarchiv / backed_up)

private func runArchive(_ args: [String]) -> Int32 {
    let usage = "Verwendung: iphoto-cli archive list|mark|unmark|pending [opts]\n"
    guard let sub = args.first else { fputs(usage, stderr); return 1 }
    let jsonMode = args.contains("--json")
    let rest = Array(args.dropFirst())
    let positional = rest.filter { !$0.hasPrefix("-") }
    let flags = rest.filter { $0.hasPrefix("-") }

    func emit(_ obj: [String: Any]) {
        if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
           let s = String(data: d, encoding: .utf8) { print(s) }
    }

    switch sub {
    case "list":
        guard positional.isEmpty, flags.allSatisfy({ $0 == "--json" }) else {
            fputs("Verwendung: iphoto-cli archive list [--json]\n", stderr); return 1
        }
        let catalog = CatalogStore(dbPath: envDBPath())
        let paths = catalog.backedUpPaths().sorted()
        if jsonMode {
            emit(["paths": paths, "count": paths.count])
        } else if paths.isEmpty {
            print("(keine archivierten Bilder)")
        } else {
            paths.forEach { print($0) }
        }
        return 0

    case "mark":
        guard !positional.isEmpty, flags.allSatisfy({ $0 == "--json" }) else {
            fputs("Verwendung: iphoto-cli archive mark <bildpfad> [...] [--json]\n", stderr); return 1
        }
        let catalog = CatalogStore(dbPath: envDBPath())
        let knownPaths = Set(catalog.allImages().map { $0.path })
        var normalized: [String] = []; var unknown: [String] = []
        for p in positional {
            let abs = URL(fileURLWithPath: (p as NSString).expandingTildeInPath).standardizedFileURL.path
            if knownPaths.contains(abs) { normalized.append(abs) }
            else { unknown.append(abs); fputs("Warnung: Bild nicht im Katalog: \(abs)\n", stderr) }
        }
        let unique = Array(Set(normalized)).sorted()
        if !unique.isEmpty { catalog.setBackedUp(paths: unique, true); catalog.flush() }
        if jsonMode { emit(["count": unique.count, "unknown": unknown, "ok": unknown.isEmpty]) }
        else { print("\(unique.count) Bild(er) als archiviert markiert") }
        return unknown.count == positional.count && !positional.isEmpty ? 1 : 0

    case "unmark":
        let all = rest.contains("--all")
        guard flags.allSatisfy({ $0 == "--json" || $0 == "--all" }),
              all ? positional.isEmpty : !positional.isEmpty else {
            fputs("Verwendung: iphoto-cli archive unmark <bildpfad> [...]|--all [--json]\n", stderr); return 1
        }
        let catalog = CatalogStore(dbPath: envDBPath())
        let existing = catalog.backedUpPaths()
        let targets: [String]
        if all {
            targets = Array(existing)
        } else {
            targets = positional.compactMap { p -> String? in
                let abs = URL(fileURLWithPath: (p as NSString).expandingTildeInPath).standardizedFileURL.path
                return existing.contains(abs) ? abs : nil
            }
        }
        catalog.setBackedUp(paths: targets, false)
        catalog.flush()
        if jsonMode { emit(["count": targets.count, "ok": true]) }
        else { print("\(targets.count) Archiv-Markierung(en) entfernt") }
        return 0

    case "pending":
        // Katalogbilder, die noch nicht archiviert und nicht im Papierkorb sind.
        let allowed: Set<String> = ["--json", "--include-trashed"]
        guard positional.isEmpty, flags.allSatisfy({ allowed.contains($0) }) else {
            fputs("Verwendung: iphoto-cli archive pending [--include-trashed] [--json]\n", stderr); return 1
        }
        let catalog = CatalogStore(dbPath: envDBPath())
        let backed = catalog.backedUpPaths()
        let trashed: Set<String> = rest.contains("--include-trashed") ? [] : catalog.trashedPaths()
        let pending = catalog.allImages()
            .filter { !backed.contains($0.path) && !trashed.contains($0.path) }
            .sorted { $0.path < $1.path }
        let bytes = pending.reduce(Int64(0)) { $0 + $1.sizeBytes }
        if jsonMode {
            emit(["paths": pending.map { $0.path }, "count": pending.count, "bytes": bytes])
        } else {
            pending.forEach { print($0.path) }
            let fmt = ByteCountFormatter()
            fmt.countStyle = .file
            print("\(pending.count) Bild(er) noch nicht archiviert (\(fmt.string(fromByteCount: bytes)))")
        }
        return 0

    default:
        fputs(usage, stderr)
        return 1
    }
}

// MARK: - AlbumFolder

private func albumFoldersFileURL() -> URL {
    libraryFileURL("albumFolders.json", override: "IPHOTO_ALBUMFOLDERS_FILE")
}

private func loadAlbumFoldersList() -> [AlbumFolder] {
    guard let data = try? Data(contentsOf: albumFoldersFileURL()) else { return [] }
    return (try? JSONDecoder().decode([AlbumFolder].self, from: data)) ?? []
}

private func saveAlbumFoldersList(_ folders: [AlbumFolder]) {
    let url = albumFoldersFileURL()
    try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(),
                                             withIntermediateDirectories: true)
    if let data = try? JSONEncoder().encode(folders) { try? data.write(to: url, options: .atomic) }
}

private func runAlbumFolder(_ args: [String]) -> Int32 {
    let sub = args.first ?? "list"
    let jsonMode = args.contains("--json")

    switch sub {
    case "list":
        let folders = loadAlbumFoldersList()
        if jsonMode {
            let arr: [[String: Any]] = folders.map { f in
                var d: [String: Any] = ["id": f.id.uuidString, "name": f.name]
                if let p = f.parentID { d["parent_id"] = p.uuidString }
                return d
            }
            if let data = try? JSONSerialization.data(withJSONObject: arr, options: .prettyPrinted),
               let s = String(data: data, encoding: .utf8) { print(s) }
        } else {
            if folders.isEmpty { print("Keine Album-Ordner vorhanden.") }
            for f in folders {
                let parent = f.parentID.map { " (in: \($0.uuidString.prefix(8))…)" } ?? ""
                print("[\(f.id.uuidString.prefix(8))…]  \(f.name)\(parent)")
            }
        }
        return 0

    case "create":
        let positionals = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard let name = positionals.first else {
            fputs("Verwendung: iphoto-cli albumfolder create <name> [--parent <id>] [--json]\n", stderr); return 1
        }
        var folders = loadAlbumFoldersList()
        var parentID: UUID? = nil
        if let pIdx = args.firstIndex(of: "--parent") {
            guard pIdx + 1 < args.count, let id = UUID(uuidString: args[pIdx + 1]),
                  folders.contains(where: { $0.id == id }) else {
                fputs("Fehler: --parent braucht die ID eines vorhandenen Album-Ordners\n", stderr); return 1
            }
            parentID = id
        }
        guard !folders.contains(where: { $0.parentID == parentID && $0.name.lowercased() == name.lowercased() }) else {
            fputs("Fehler: Album-Ordner '\(name)' existiert auf dieser Ebene bereits\n", stderr); return 1
        }
        let newFolder = AlbumFolder(name: name, parentID: parentID)
        folders.append(newFolder)
        saveAlbumFoldersList(folders)
        if jsonMode {
            let obj: [String: Any] = ["id": newFolder.id.uuidString, "name": newFolder.name, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Ordner erstellt: \(newFolder.name) (\(newFolder.id.uuidString))")
        }
        return 0

    case "rename":
        let positionals = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard positionals.count >= 2 else {
            fputs("Verwendung: iphoto-cli albumfolder rename <id|name> <neuer-name> [--json]\n", stderr); return 1
        }
        let query = positionals[0]; let newName = positionals[1]
        var folders = loadAlbumFoldersList()
        guard let idx = folders.firstIndex(where: {
            $0.id.uuidString.lowercased() == query.lowercased() ||
            $0.name.lowercased() == query.lowercased()
        }) else {
            fputs("Fehler: Album-Ordner '\(query)' nicht gefunden\n", stderr); return 1
        }
        let oldName = folders[idx].name
        guard !folders.contains(where: { $0.id != folders[idx].id && $0.parentID == folders[idx].parentID
                                         && $0.name.lowercased() == newName.lowercased() }) else {
            fputs("Fehler: Album-Ordner '\(newName)' existiert auf dieser Ebene bereits\n", stderr); return 1
        }
        folders[idx].name = newName
        saveAlbumFoldersList(folders)
        if jsonMode {
            let obj: [String: Any] = ["id": folders[idx].id.uuidString, "name": newName, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Ordner umbenannt: \(oldName) → \(newName)")
        }
        return 0

    case "delete":
        let positionals = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard let query = positionals.first else {
            fputs("Verwendung: iphoto-cli albumfolder delete <id|name> [--json]\n", stderr); return 1
        }
        var folders = loadAlbumFoldersList()
        guard let idx = folders.firstIndex(where: {
            $0.id.uuidString.lowercased() == query.lowercased() ||
            $0.name.lowercased() == query.lowercased()
        }) else {
            fputs("Fehler: Album-Ordner '\(query)' nicht gefunden\n", stderr); return 1
        }
        let removed = folders.remove(at: idx)
        // Promote children to parent (match app behaviour)
        let newParent = removed.parentID
        for i in folders.indices where folders[i].parentID == removed.id {
            folders[i].parentID = newParent
        }
        saveAlbumFoldersList(folders)
        // Also promote albums
        // envAlbumsJSONURL respektiert IPHOTO_ALBUMS_JSON — Tests/Skripte fassen die echte albums.json nicht an
        if var albums = loadJSONAlbums() {
            var promoted = false
            for i in albums.indices where albums[i].parentID == removed.id {
                albums[i].parentID = newParent
                promoted = true
            }
            if promoted { _ = saveJSONAlbums(albums) }
        }
        if jsonMode {
            let obj: [String: Any] = ["id": removed.id.uuidString, "name": removed.name, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Ordner gelöscht: \(removed.name)")
        }
        return 0

    case "move":
        // Entspricht moveAlbumFolder in der App: Ziel muss existieren, keine Zyklen.
        let usage = "Verwendung: iphoto-cli albumfolder move <id|name> --parent <id|name> | --root [--json]\n"
        var positionals: [String] = []
        var parentQuery: String? = nil
        var toRoot = false
        var i = 1
        while i < args.count {
            let a = args[i]
            switch a {
            case "--parent":
                i += 1
                guard i < args.count else { fputs("Fehler: --parent braucht <id|name>\n", stderr); return 1 }
                parentQuery = args[i]
            case "--root":
                toRoot = true
            case "--json":
                break
            default:
                if a.hasPrefix("--") { fputs("Fehler: Unbekannte Option '\(a)'\n", stderr); return 1 }
                positionals.append(a)
            }
            i += 1
        }
        guard positionals.count == 1, (parentQuery != nil) != toRoot else { fputs(usage, stderr); return 1 }
        var folders = loadAlbumFoldersList()
        func indexOf(_ query: String) -> Int? {
            let q = query.lowercased()
            return folders.firstIndex(where: { $0.id.uuidString.lowercased() == q || $0.name.lowercased() == q })
        }
        guard let idx = indexOf(positionals[0]) else {
            fputs("Fehler: Album-Ordner '\(positionals[0])' nicht gefunden\n", stderr); return 1
        }
        let folderID = folders[idx].id
        var newParent: UUID? = nil
        if let pq = parentQuery {
            guard let pIdx = indexOf(pq) else {
                fputs("Fehler: Ziel-Ordner '\(pq)' nicht gefunden\n", stderr); return 1
            }
            let targetID = folders[pIdx].id
            guard targetID != folderID else {
                fputs("Fehler: Ordner kann nicht in sich selbst verschoben werden\n", stderr); return 1
            }
            // Zyklus-Schutz: vom Ziel aus die Vorfahren-Kette hochlaufen (O(Tiefe) dank Dictionary)
            var parentByID: [UUID: UUID] = [:]
            for f in folders { if let p = f.parentID { parentByID[f.id] = p } }
            var visited = Set<UUID>()
            var cursor: UUID? = parentByID[targetID]
            while let cur = cursor, visited.insert(cur).inserted {
                if cur == folderID {
                    fputs("Fehler: Ziel '\(folders[pIdx].name)' liegt innerhalb von '\(folders[idx].name)' — Zyklus nicht erlaubt\n", stderr)
                    return 1
                }
                cursor = parentByID[cur]
            }
            newParent = targetID
        }
        let changed = folders[idx].parentID != newParent
        if changed {
            folders[idx].parentID = newParent
            saveAlbumFoldersList(folders)
        }
        if jsonMode {
            let obj: [String: Any] = ["id": folderID.uuidString, "name": folders[idx].name,
                                      "parent_id": newParent.map { $0.uuidString as Any } ?? NSNull(),
                                      "changed": changed, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            let target = newParent.flatMap { p in folders.first(where: { $0.id == p })?.name } ?? "Root-Ebene"
            print("Ordner verschoben: \(folders[idx].name) → \(target)\(changed ? "" : " (unverändert)")")
        }
        return 0

    default:
        fputs("Fehler: Unbekannter albumfolder-Unterbefehl '\(sub)'. Erlaubt: list, create, rename, delete, move\n", stderr)
        return 1
    }
}

// MARK: - Album

private func runAlbum(_ args: [String]) -> Int32 {
    let sub = args.first ?? ""
    let jsonMode = args.contains("--json")
    let catalog = CatalogStore(dbPath: envDBPath())

    switch sub {
    case "list":
        let albums = catalog.allAlbums()
        if jsonMode {
            let arr = albums.map { ["id": $0.id, "name": $0.name] }
            if let d = try? JSONSerialization.data(withJSONObject: arr, options: .prettyPrinted),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            if albums.isEmpty { print("(keine Alben)") }
            else { albums.forEach { print("\($0.id)  \($0.name)") } }
        }
        return 0

    case "create":
        guard let name = args.dropFirst().first(where: { !$0.hasPrefix("-") }), !name.isEmpty else {
            fputs("Verwendung: iphoto-cli album create <name>\n", stderr); return 1
        }
        let id = UUID().uuidString
        catalog.saveAlbum(id: id, name: name)
        if jsonMode {
            if let d = try? JSONSerialization.data(withJSONObject: ["id": id, "name": name]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Album erstellt: \(id)  \(name)")
        }
        return 0

    case "delete":
        guard let id = args.dropFirst().first(where: { !$0.hasPrefix("-") }) else {
            fputs("Verwendung: iphoto-cli album delete <id>\n", stderr); return 1
        }
        catalog.deleteAlbum(id: id)
        if jsonMode {
            let obj: [String: Any] = ["id": id, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: []),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Album gelöscht: \(id)")
        }
        return 0

    case "add":
        let positional = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard positional.count >= 2 else {
            fputs("Verwendung: iphoto-cli album add <album-id> <bild1> [<bild2>...]\n", stderr); return 1
        }
        let albumID = positional[0]
        let paths = Array(positional.dropFirst())
        for (i, p) in paths.enumerated() { catalog.addImage(path: p, toAlbum: albumID, order: i) }
        if jsonMode {
            let obj: [String: Any] = ["album_id": albumID, "count": paths.count, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("\(paths.count) Bild(er) zu Album \(albumID) hinzugefügt")
        }
        return 0

    case "remove":
        let positional = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard positional.count >= 2 else {
            fputs("Verwendung: iphoto-cli album remove <album-id> <bild1> [<bild2>...]\n", stderr); return 1
        }
        let albumID = positional[0]
        let paths = Array(positional.dropFirst())
        for p in paths { catalog.removeImage(path: p, fromAlbum: albumID) }
        if jsonMode {
            let obj: [String: Any] = ["album_id": albumID, "count": paths.count, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("\(paths.count) Bild(er) aus Album \(albumID) entfernt")
        }
        return 0

    case "images":
        guard let id = args.dropFirst().first(where: { !$0.hasPrefix("-") }) else {
            fputs("Verwendung: iphoto-cli album images <album-id> [--json]\n", stderr); return 1
        }
        let paths = catalog.images(inAlbum: id)
        if jsonMode {
            if let d = try? JSONSerialization.data(withJSONObject: paths, options: .prettyPrinted),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            if paths.isEmpty { print("(leer)") }
            else { paths.forEach { print($0) } }
        }
        return 0

    case "reorder":
        let positional = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard positional.count >= 2 else {
            fputs("Verwendung: iphoto-cli album reorder <album-id> <bild1> [<bild2>...]\n", stderr); return 1
        }
        let albumID = positional[0]
        let paths = Array(positional.dropFirst())
        for (i, p) in paths.enumerated() { catalog.setSortOrder(albumID: albumID, path: p, order: i) }
        if jsonMode {
            let obj: [String: Any] = ["album_id": albumID, "count": paths.count, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("\(paths.count) Bild(er) in Album \(albumID) neu sortiert")
        }
        return 0

    case "rename":
        let positional = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard positional.count >= 2 else {
            fputs("Verwendung: iphoto-cli album rename <album-id|name> <neuer-name> [--json]\n", stderr); return 1
        }
        let key = positional[0]
        let newName = positional[1].trimmingCharacters(in: .whitespaces)
        guard !newName.isEmpty else {
            fputs("Fehler: Neuer Name darf nicht leer sein\n", stderr); return 1
        }
        let albums = catalog.allAlbums()
        guard let album = albums.first(where: { $0.id == key }) ?? albums.first(where: { $0.name == key }) else {
            fputs("Fehler: Album nicht gefunden: \(key)\n", stderr); return 1
        }
        catalog.saveAlbum(id: album.id, name: newName)
        if jsonMode {
            let obj: [String: Any] = ["id": album.id, "old_name": album.name, "name": newName, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Album umbenannt: \(album.name) → \(newName)")
        }
        return 0

    case "export":
        // Kopiert alle Bilder eines Albums (in Album-Reihenfolge) in einen Zielordner.
        var key: String? = nil
        var outDir: String? = nil
        var dryRun = false
        var overwrite = false
        var i = 1
        while i < args.count {
            let a = args[i]
            switch a {
            case "--output-dir":
                i += 1
                guard i < args.count else { fputs("Fehler: --output-dir braucht einen Pfad\n", stderr); return 1 }
                outDir = args[i]
            case "--dry-run": dryRun = true
            case "--overwrite": overwrite = true
            case "--json": break
            default:
                if a.hasPrefix("-") { fputs("Fehler: Unbekannte Option: \(a)\n", stderr); return 1 }
                if key == nil { key = a }
                else { fputs("Fehler: Unerwartetes Argument: \(a)\n", stderr); return 1 }
            }
            i += 1
        }
        guard let albumKey = key, let dest = outDir, !dest.isEmpty else {
            fputs("Verwendung: iphoto-cli album export <album-id|name> --output-dir <ordner> [--dry-run] [--overwrite] [--json]\n", stderr)
            return 1
        }
        let albums = catalog.allAlbums()
        guard let album = albums.first(where: { $0.id == albumKey }) ?? albums.first(where: { $0.name == albumKey }) else {
            fputs("Fehler: Album nicht gefunden: \(albumKey)\n", stderr); return 1
        }
        let fm = FileManager.default
        let destURL = URL(fileURLWithPath: (dest as NSString).expandingTildeInPath)
        if !dryRun {
            do { try fm.createDirectory(at: destURL, withIntermediateDirectories: true) }
            catch {
                fputs("Fehler: Zielordner kann nicht angelegt werden: \(error.localizedDescription)\n", stderr); return 1
            }
        }
        var copied: [String] = []
        var skipped: [String] = []
        var missing: [String] = []
        var failed: [String] = []
        for p in catalog.images(inAlbum: album.id) {
            guard fm.fileExists(atPath: p) else { missing.append(p); continue }
            let target = destURL.appendingPathComponent((p as NSString).lastPathComponent)
            if fm.fileExists(atPath: target.path) {
                if !overwrite { skipped.append(p); continue }
                if !dryRun { try? fm.removeItem(at: target) }
            }
            if dryRun { copied.append(p); continue }
            do { try fm.copyItem(at: URL(fileURLWithPath: p), to: target); copied.append(p) }
            catch { failed.append(p) }
        }
        if jsonMode {
            let obj: [String: Any] = [
                "album_id": album.id, "name": album.name, "output_dir": destURL.path,
                "dry_run": dryRun, "copied": copied.count, "skipped": skipped.count,
                "missing": missing.count, "failed": failed.count,
                "paths": copied, "ok": failed.isEmpty
            ]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            let verb = dryRun ? "würden kopiert" : "kopiert"
            print("Album \(album.name): \(copied.count) \(verb), \(skipped.count) übersprungen, \(missing.count) fehlend, \(failed.count) Fehler → \(destURL.path)")
        }
        return failed.isEmpty ? 0 : 1

    case "duplicate":
        // album duplicate <album-id|name> <neuer-name> [--json] — Kopie mit gleicher Bildreihenfolge
        let positional = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard positional.count == 2 else {
            fputs("Verwendung: iphoto-cli album duplicate <album-id|name> <neuer-name> [--json]\n", stderr); return 1
        }
        let newName = positional[1].trimmingCharacters(in: .whitespaces)
        guard !newName.isEmpty else {
            fputs("Fehler: Neuer Name darf nicht leer sein\n", stderr); return 1
        }
        let albums = catalog.allAlbums()
        guard let src = albums.first(where: { $0.id == positional[0] }) ?? albums.first(where: { $0.name == positional[0] }) else {
            fputs("Fehler: Album nicht gefunden: \(positional[0])\n", stderr); return 1
        }
        let newID = UUID().uuidString
        let paths = catalog.images(inAlbum: src.id)
        catalog.saveAlbum(id: newID, name: newName)
        for (i, p) in paths.enumerated() { catalog.addImage(path: p, toAlbum: newID, order: i) }
        if jsonMode {
            let obj: [String: Any] = ["id": newID, "name": newName, "source_id": src.id,
                                      "source_name": src.name, "count": paths.count, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Album dupliziert: \(src.name) → \(newName) (\(paths.count) Bild(er), \(newID))")
        }
        return 0

    case "merge":
        // album merge <quelle> <ziel> [--keep-source] [--dry-run] [--json]
        // Hängt Bilder der Quelle (ohne Duplikate) ans Ziel an; Quelle wird danach gelöscht.
        let keepSource = args.contains("--keep-source")
        let dryRun = args.contains("--dry-run")
        let known: Set<String> = ["--keep-source", "--dry-run", "--json"]
        if let bad = args.dropFirst().first(where: { $0.hasPrefix("-") && !known.contains($0) }) {
            fputs("Fehler: Unbekannte Option: \(bad)\n", stderr); return 1
        }
        let positional = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard positional.count == 2 else {
            fputs("Verwendung: iphoto-cli album merge <quelle-id|name> <ziel-id|name> [--keep-source] [--dry-run] [--json]\n", stderr); return 1
        }
        let albums = catalog.allAlbums()
        func find(_ key: String) -> (id: String, name: String)? {
            albums.first(where: { $0.id == key }) ?? albums.first(where: { $0.name == key })
        }
        guard let src = find(positional[0]) else {
            fputs("Fehler: Quell-Album nicht gefunden: \(positional[0])\n", stderr); return 1
        }
        guard let dst = find(positional[1]) else {
            fputs("Fehler: Ziel-Album nicht gefunden: \(positional[1])\n", stderr); return 1
        }
        guard src.id != dst.id else {
            fputs("Fehler: Quelle und Ziel sind dasselbe Album\n", stderr); return 1
        }
        let dstPaths = catalog.images(inAlbum: dst.id)
        var seen = Set(dstPaths)
        var added: [String] = []
        var already = 0
        for p in catalog.images(inAlbum: src.id) {
            if seen.insert(p).inserted { added.append(p) } else { already += 1 }
        }
        if !dryRun {
            for (i, p) in added.enumerated() { catalog.addImage(path: p, toAlbum: dst.id, order: dstPaths.count + i) }
            if !keepSource { catalog.deleteAlbum(id: src.id) }
        }
        let sourceDeleted = !dryRun && !keepSource
        if jsonMode {
            let obj: [String: Any] = ["source_id": src.id, "source_name": src.name,
                                      "target_id": dst.id, "target_name": dst.name,
                                      "added": added.count, "already_present": already,
                                      "target_count": dstPaths.count + added.count,
                                      "source_deleted": sourceDeleted, "dry_run": dryRun, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            let prefix = dryRun ? "[dry-run] " : ""
            print("\(prefix)\(src.name) → \(dst.name): \(added.count) Bild(er) hinzugefügt, \(already) bereits vorhanden")
            if sourceDeleted { print("Quell-Album gelöscht: \(src.name)") }
        }
        return 0

    case "move":
        // Album der App-Seitenleiste (albums.json) in einen Album-Ordner hängen oder auf die Root-Ebene holen
        let usage = "Verwendung: iphoto-cli album move <album-id|name> --folder <ordner-id|name> | --root [--json]\n"
        var positionals: [String] = []
        var folderQuery: String? = nil
        var toRoot = false
        var i = 1
        while i < args.count {
            let a = args[i]
            switch a {
            case "--folder":
                guard i + 1 < args.count else { fputs(usage, stderr); return 1 }
                folderQuery = args[i + 1]
                i += 1
            case "--root":
                toRoot = true
            case "--json":
                break
            default:
                if a.hasPrefix("--") { fputs("Fehler: Unbekannte Option '\(a)'\n", stderr); return 1 }
                positionals.append(a)
            }
            i += 1
        }
        guard positionals.count == 1, (folderQuery != nil) != toRoot else { fputs(usage, stderr); return 1 }
        guard var albums = loadJSONAlbums() else {
            fputs("Keine albums.json gefunden\n", stderr); return 1
        }
        guard let idx = jsonAlbumIndex(albums, query: positionals[0]) else {
            fputs("Fehler: Album '\(positionals[0])' nicht gefunden\n", stderr); return 1
        }
        var newParent: UUID? = nil
        var targetName = "Root-Ebene"
        if let fq = folderQuery {
            let q = fq.lowercased()
            guard let folder = loadAlbumFoldersList().first(where: {
                $0.id.uuidString.lowercased() == q || $0.name.lowercased() == q
            }) else {
                fputs("Fehler: Album-Ordner '\(fq)' nicht gefunden\n", stderr); return 1
            }
            newParent = folder.id
            targetName = folder.name
        }
        let changed = albums[idx].parentID != newParent
        if changed {
            albums[idx].parentID = newParent
            guard saveJSONAlbums(albums) else {
                fputs("Fehler: albums.json konnte nicht geschrieben werden\n", stderr); return 1
            }
        }
        if jsonMode {
            let obj: [String: Any] = ["id": albums[idx].id.uuidString, "name": albums[idx].name,
                                      "parent_id": newParent.map { $0.uuidString as Any } ?? NSNull(),
                                      "changed": changed, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Album verschoben: \(albums[idx].name) → \(targetName)\(changed ? "" : " (unverändert)")")
        }
        return 0

    case "describe":
        // Beschreibung eines Albums (albums.json) lesen, setzen (--set) oder löschen (--clear)
        let usage = "Verwendung: iphoto-cli album describe <album-id|name> [--set <text> | --clear] [--json]\n"
        var positionals: [String] = []
        var newText: String? = nil
        var clear = false
        var i = 1
        while i < args.count {
            let a = args[i]
            switch a {
            case "--set":
                guard i + 1 < args.count else { fputs(usage, stderr); return 1 }
                newText = args[i + 1]
                i += 1
            case "--clear":
                clear = true
            case "--json":
                break
            default:
                if a.hasPrefix("--") { fputs("Fehler: Unbekannte Option '\(a)'\n", stderr); return 1 }
                positionals.append(a)
            }
            i += 1
        }
        guard positionals.count == 1, !(newText != nil && clear) else { fputs(usage, stderr); return 1 }
        guard var albums = loadJSONAlbums() else {
            fputs("Keine albums.json gefunden\n", stderr); return 1
        }
        guard let idx = jsonAlbumIndex(albums, query: positionals[0]) else {
            fputs("Fehler: Album '\(positionals[0])' nicht gefunden\n", stderr); return 1
        }
        var changed = false
        if newText != nil || clear {
            // Wie in der App: leerer Text bedeutet "keine Beschreibung"
            let trimmed = (newText ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let value: String? = trimmed.isEmpty ? nil : trimmed
            changed = albums[idx].albumDescription != value
            if changed {
                albums[idx].albumDescription = value
                guard saveJSONAlbums(albums) else {
                    fputs("Fehler: albums.json konnte nicht geschrieben werden\n", stderr); return 1
                }
            }
        }
        let desc = albums[idx].albumDescription
        if jsonMode {
            let obj: [String: Any] = ["id": albums[idx].id.uuidString, "name": albums[idx].name,
                                      "description": desc.map { $0 as Any } ?? NSNull(),
                                      "changed": changed, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else if newText != nil || clear {
            print("Beschreibung von '\(albums[idx].name)' \(desc == nil ? "gelöscht" : "gesetzt")\(changed ? "" : " (unverändert)")")
        } else {
            print(desc ?? "(keine Beschreibung)")
        }
        return 0

    case "purge-stale":
        // Remove references to deleted files from all albums; --dry-run only reports
        let dryRun = args.contains("--dry-run")
        let albumsURL = envAlbumsJSONURL()
        guard let data = try? Data(contentsOf: albumsURL),
              var albums = try? JSONDecoder().decode([Album].self, from: data) else {
            fputs("Keine albums.json gefunden\n", stderr); return 1
        }
        var removed = 0
        var changedAlbumIDs: [String] = []
        for idx in albums.indices {
            let before = albums[idx].photoURLs.count
            let dead = albums[idx].photoURLs.filter { !FileManager.default.fileExists(atPath: $0.path) }
            if !dead.isEmpty {
                changedAlbumIDs.append(albums[idx].id.uuidString)
                removed += dead.count
                if !dryRun { albums[idx].photoURLs.removeAll { !FileManager.default.fileExists(atPath: $0.path) } }
            }
            _ = before
        }
        if !dryRun && removed > 0 {
            if let out = try? JSONEncoder().encode(albums) { try? out.write(to: albumsURL) }
        }
        if jsonMode {
            let obj: [String: Any] = ["removed": removed, "albums_changed": changedAlbumIDs, "dry_run": dryRun]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: .prettyPrinted),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            if removed == 0 { print("Keine veralteten Verweise gefunden.") }
            else { print("\(dryRun ? "[dry-run] " : "")\(removed) veraltete Verweis(e) in \(changedAlbumIDs.count) Album(en) \(dryRun ? "gefunden" : "entfernt").") }
        }
        return 0

    default:
        fputs("Verwendung: iphoto-cli album list|create|delete|add|remove|images|reorder|rename|export|duplicate|merge|move|describe|purge-stale\n", stderr)
        return 1
    }
}

// MARK: - Quality

private func runQuality(_ args: [String]) -> Int32 {
    let sub = args.first ?? ""
    let jsonMode = args.contains("--json")
    let catalog = CatalogStore(dbPath: envDBPath())

    switch sub {
    case "scan":
        let imageExts: Set<String> = ["jpg","jpeg","png","tiff","tif","heic","heif","gif","bmp","webp",
                                       "cr2","cr3","nef","arw","dng","orf","rw2","nrw","raf","pef",
                                       "srw","erf","kdc","dcr","raw","rwl","mrw","3fr","mef","iiq","x3f"]
        let rawPaths = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard !rawPaths.isEmpty else {
            fputs("Verwendung: iphoto-cli quality scan <bild-oder-ordner> [...]\n", stderr); return 1
        }
        var expandedPaths: [String] = []
        for p in rawPaths {
            var isDir: ObjCBool = false
            if FileManager.default.fileExists(atPath: p, isDirectory: &isDir) {
                if isDir.boolValue {
                    let urls = (try? FileManager.default.contentsOfDirectory(
                        at: URL(fileURLWithPath: p), includingPropertiesForKeys: nil
                    ))?.filter { imageExts.contains($0.pathExtension.lowercased()) }
                      .sorted { $0.lastPathComponent < $1.lastPathComponent } ?? []
                    expandedPaths.append(contentsOf: urls.map { $0.path })
                } else {
                    expandedPaths.append(p)
                }
            } else {
                fputs("Fehler: Pfad nicht gefunden: \(p)\n", stderr)
            }
        }
        guard !expandedPaths.isEmpty else { return 1 }
        let paths = expandedPaths
        var results: [(path: String, blur: Double, under: Double, over: Double)] = []
        for path in paths {
            let url = URL(fileURLWithPath: path)
            guard let r = try? offMain({ QualityAssessor.assess(url: url) }) else {
                fputs("Warnung: Konnte \(path) nicht laden\n", stderr); continue
            }
            catalog.upsertImage(path: path, filename: url.lastPathComponent, isRAW: false)
            catalog.upsertQuality(path: path, blurScore: r.blurScore,
                                  underRatio: r.underRatio, overRatio: r.overRatio,
                                  phash: r.phash, phashV: r.phashV, eyeOpenness: r.eyeOpenness)
            results.append((path, r.blurScore, r.underRatio, r.overRatio))
        }
        if jsonMode {
            let objects: [[String: Any]] = results.map {
                ["path": $0.path, "blur": $0.blur, "under": $0.under, "over": $0.over]
            }
            if let d = try? JSONSerialization.data(withJSONObject: objects, options: .prettyPrinted),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            for r in results {
                print(String(format: "blur=%.1f  under=%.2f  over=%.2f  %@",
                             r.blur, r.under, r.over, r.path))
            }
            print("Gesamt: \(results.count) Bild(er) analysiert")
        }
        return 0

    case "list":
        let all = catalog.allQualityRecords()
        let sortKey: String
        if let si = args.firstIndex(of: "--sort"), si + 1 < args.count {
            sortKey = args[si + 1].lowercased()
        } else { sortKey = "path" }
        let sorted: [(key: String, value: QualityRecord)]
        switch sortKey {
        case "blur":    sorted = all.sorted { ($0.value.blurScore ?? 0) > ($1.value.blurScore ?? 0) }
        case "rating":  let ratings = catalog.allRatings()
                        sorted = all.sorted { (ratings[$0.key]?.rating ?? 0) > (ratings[$1.key]?.rating ?? 0) }
        case "elo":     let elos = catalog.allElos()
                        sorted = all.sorted { (elos[$0.key]?.elo ?? 0) > (elos[$1.key]?.elo ?? 0) }
        default:        sorted = all.sorted { $0.key < $1.key }
        }
        if jsonMode {
            let arr = sorted.map { (path, q) -> [String: Any] in
                var d: [String: Any] = ["path": path, "blur": q.blurScore ?? 0,
                                        "under": q.underRatio ?? 0, "over": q.overRatio ?? 0]
                if let e = q.eyeOpenness { d["eye_openness"] = e }
                return d
            }
            if let d = try? JSONSerialization.data(withJSONObject: arr, options: .prettyPrinted),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            if sorted.isEmpty { print("(keine Quality-Daten)") }
            for (path, q) in sorted {
                print(String(format: "blur=%.1f  under=%.2f  over=%.2f  %@",
                             q.blurScore ?? 0, q.underRatio ?? 0, q.overRatio ?? 0, path))
            }
        }
        return 0

    case "get":
        guard let path = args.dropFirst().first(where: { !$0.hasPrefix("-") }) else {
            fputs("Verwendung: iphoto-cli quality get <bildpfad> [--json]\n", stderr); return 1
        }
        guard let q = catalog.quality(forPath: path) else {
            fputs("Keine Quality-Daten für \(path)\n", stderr); return 1
        }
        if jsonMode {
            var d: [String: Any] = ["path": path, "blur": q.blurScore ?? 0,
                                    "under": q.underRatio ?? 0, "over": q.overRatio ?? 0]
            if let e = q.eyeOpenness { d["eye_openness"] = e }
            if let dd = try? JSONSerialization.data(withJSONObject: d, options: .prettyPrinted),
               let s = String(data: dd, encoding: .utf8) { print(s) }
        } else {
            print(String(format: "blur=%.1f  under=%.2f  over=%.2f  %@",
                         q.blurScore ?? 0, q.underRatio ?? 0, q.overRatio ?? 0, path))
        }
        return 0

    case "override":
        return runQualityOverride(Array(args.dropFirst()), catalog: catalog, jsonMode: jsonMode)

    case "stats":
        return runQualityStats(Array(args.dropFirst()), catalog: catalog, jsonMode: jsonMode)

    default:
        fputs("Verwendung: iphoto-cli quality scan|list|get|override|stats\n", stderr)
        return 1
    }
}

// Aggregierte Quality-Übersicht: wie viele Bilder gescannt/offen sind und wie viele die
// Blur-/Belichtungs-/Augen-Schwellen reißen. Gleiche Flag-Logik wie `refreshQualityLists()`
// in der App (Overrides unterdrücken das Flag, Papierkorb zählt nicht mit). Zwei SELECTs
// (alle Records + offene Pfade), danach ein einziger O(N)-Durchlauf.
private func runQualityStats(_ args: [String], catalog: CatalogStore, jsonMode: Bool) -> Int32 {
    let usage = "Verwendung: iphoto-cli quality stats [--blur-threshold N] [--shadow R] [--highlight R] [--eye-threshold R] [--include-trashed] [--json]\n"
    var blurT = BlurDetector.defaultThreshold
    var shadowT = ExposureDetector.defaultShadowClipThreshold
    var highlightT = ExposureDetector.defaultHighlightClipThreshold
    var eyeT = ClosedEyeDetector.defaultThreshold
    var includeTrashed = false
    var i = 0
    while i < args.count {
        let a = args[i]
        switch a {
        case "--json":
            break
        case "--include-trashed":
            includeTrashed = true
        case "--blur-threshold", "--shadow", "--highlight", "--eye-threshold":
            guard i + 1 < args.count, let v = Double(args[i + 1]), v.isFinite, v > 0 else {
                fputs("Fehler: \(a) braucht eine positive Zahl\n" + usage, stderr); return 1
            }
            if a == "--blur-threshold" { blurT = v }
            else if a == "--shadow" { shadowT = v }
            else if a == "--highlight" { highlightT = v }
            else { eyeT = v }
            i += 1
        default:
            fputs("Fehler: Unbekanntes Argument '\(a)'\n" + usage, stderr); return 1
        }
        i += 1
    }

    let trashed: Set<String> = includeTrashed ? [] : catalog.trashedPaths()
    let records = catalog.allQualityRecords()
    var pending = 0
    for path in catalog.pathsNeedingQualityScan() where !trashed.contains(path) { pending += 1 }

    var scanned = 0, blurry = 0, under = 0, over = 0, eyes = 0, flagged = 0, withEyeData = 0
    var ovBlur = 0, ovUnder = 0, ovOver = 0, ovEyes = 0
    var blurN = 0
    var blurSum = 0.0, blurMin = Double.infinity, blurMax = -Double.infinity
    for (path, q) in records where !trashed.contains(path) {
        scanned += 1
        if q.blurOverride { ovBlur += 1 }
        if q.underOverride { ovUnder += 1 }
        if q.overOverride { ovOver += 1 }
        if q.eyesClosedOverride { ovEyes += 1 }
        if let b = q.blurScore {
            blurN += 1; blurSum += b
            if b < blurMin { blurMin = b }
            if b > blurMax { blurMax = b }
        }
        if q.eyeOpenness != nil { withEyeData += 1 }
        var any = false
        if !q.blurOverride, let b = q.blurScore, b < blurT { blurry += 1; any = true }
        if !q.underOverride, let r = q.underRatio, r >= shadowT { under += 1; any = true }
        if !q.overOverride, let r = q.overRatio, r >= highlightT { over += 1; any = true }
        if !q.eyesClosedOverride, let e = q.eyeOpenness, e < eyeT { eyes += 1; any = true }
        if any { flagged += 1 }
    }
    let total = scanned + pending
    let blurAvg = blurN > 0 ? blurSum / Double(blurN) : 0

    if jsonMode {
        func r2(_ v: Double) -> Double { (v * 100).rounded() / 100 }
        var d: [String: Any] = [
            "total": total, "scanned": scanned, "pending": pending,
            "flagged": flagged, "clean": scanned - flagged,
            "blurry": blurry, "underexposed": under, "overexposed": over, "eyes_closed": eyes,
            "with_eye_data": withEyeData,
            "include_trashed": includeTrashed,
            "overrides": ["blur": ovBlur, "under": ovUnder, "over": ovOver, "eyes_closed": ovEyes],
            "thresholds": ["blur": blurT, "shadow": shadowT, "highlight": highlightT, "eye": eyeT]
        ]
        if blurN > 0 {
            d["blur"] = ["min": r2(blurMin), "max": r2(blurMax), "average": r2(blurAvg)]
        } else {
            d["blur"] = NSNull()
        }
        if let dd = try? JSONSerialization.data(withJSONObject: d, options: [.prettyPrinted, .sortedKeys]),
           let s = String(data: dd, encoding: .utf8) { print(s) }
    } else {
        print("Bilder:          \(total)  (gescannt \(scanned), offen \(pending))")
        print("Auffällig:       \(flagged)  (unauffällig \(scanned - flagged))")
        print(String(format: "Unscharf:        %ld  (Blur < %.1f)", blurry, blurT))
        print(String(format: "Unterbelichtet:  %ld  (Schatten ≥ %.2f)", under, shadowT))
        print(String(format: "Überbelichtet:   %ld  (Lichter ≥ %.2f)", over, highlightT))
        print(String(format: "Augen zu:        %ld  (Öffnung < %.2f, %ld Bild(er) mit Gesicht)", eyes, eyeT, withEyeData))
        print("Overrides:       blur \(ovBlur), under \(ovUnder), over \(ovOver), eyes-closed \(ovEyes)")
        if blurN > 0 {
            print(String(format: "Blur-Score:      min %.1f  Ø %.1f  max %.1f", blurMin, blurAvg, blurMax))
        }
    }
    return 0
}

// Nutzer-Korrekturen der Quality-Flags ("Bild ist doch nicht unscharf") — gleiche Spalten,
// die BlurryView/ExposureView in der App respektieren.
private func runQualityOverride(_ args: [String], catalog: CatalogStore, jsonMode: Bool) -> Int32 {
    let usage = "Verwendung: iphoto-cli quality override list [--json]\n" +
                "       iphoto-cli quality override <bildpfad> [--blur on|off] [--under on|off] [--over on|off] [--eyes-closed on|off] [--clear] [--json]\n"
    let rest = args.filter { $0 != "--json" }
    func emit(_ obj: Any) {
        if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
           let s = String(data: d, encoding: .utf8) { print(s) }
    }
    guard let first = rest.first, !first.hasPrefix("--") else {
        fputs(usage, stderr); return 1
    }

    if first == "list" {
        let all = catalog.allQualityOverrides().sorted { $0.key < $1.key }
        if jsonMode {
            emit(all.map { ["path": $0.key, "blur": $0.value.blur, "under": $0.value.under,
                            "over": $0.value.over, "eyes_closed": $0.value.eyesClosed] as [String: Any] })
        } else {
            if all.isEmpty { print("(keine Overrides)") }
            for (path, o) in all {
                var flags: [String] = []
                if o.blur { flags.append("blur") }
                if o.under { flags.append("under") }
                if o.over { flags.append("over") }
                if o.eyesClosed { flags.append("eyes-closed") }
                print("\(flags.joined(separator: ","))  \(path)")
            }
        }
        return 0
    }

    let path = first
    guard catalog.image(forPath: path) != nil else {
        fputs("Fehler: Bild nicht im Katalog: \(path)\n", stderr); return 1
    }
    var blur: Bool? = nil, under: Bool? = nil, over: Bool? = nil, eyes: Bool? = nil
    let opts = Array(rest.dropFirst())
    var i = 0
    while i < opts.count {
        let key = opts[i]
        if key == "--clear" {
            blur = false; under = false; over = false; eyes = false
            i += 1; continue
        }
        guard ["--blur", "--under", "--over", "--eyes-closed"].contains(key) else {
            fputs("Fehler: Unbekannte Option \(key)\n", stderr); fputs(usage, stderr); return 1
        }
        guard i + 1 < opts.count else {
            fputs("Fehler: Wert fehlt für \(key)\n", stderr); return 1
        }
        let val: Bool
        switch opts[i + 1].lowercased() {
        case "on", "true", "1", "yes":  val = true
        case "off", "false", "0", "no": val = false
        default:
            fputs("Fehler: Ungültiger Wert '\(opts[i + 1])' für \(key) (on|off)\n", stderr); return 1
        }
        switch key {
        case "--blur":  blur = val
        case "--under": under = val
        case "--over":  over = val
        default:        eyes = val
        }
        i += 2
    }
    let changed = blur != nil || under != nil || over != nil || eyes != nil
    if changed {
        catalog.setQualityOverride(path: path, blur: blur, under: under, over: over, eyesClosed: eyes)
    }
    let q = catalog.quality(forPath: path)
    let state: [String: Any] = ["path": path,
                                "blur": q?.blurOverride ?? false,
                                "under": q?.underOverride ?? false,
                                "over": q?.overOverride ?? false,
                                "eyes_closed": q?.eyesClosedOverride ?? false,
                                "changed": changed]
    if jsonMode { emit(state) }
    else {
        print("Pfad:         \(path)")
        print("Blur:         \(q?.blurOverride ?? false)")
        print("Unterbel.:    \(q?.underOverride ?? false)")
        print("Überbel.:     \(q?.overOverride ?? false)")
        print("Augen zu:     \(q?.eyesClosedOverride ?? false)")
    }
    return 0
}

// MARK: - Version

private func runCrashReport(_ args: [String]) -> Int32 {
    let sub = args.first ?? ""
    let jsonMode = args.contains("--json")
    if sub == "build" {
        let logFlag = args.firstIndex(of: "--log").flatMap { idx -> String? in
            let next = args.index(after: idx)
            return next < args.endIndex ? args[next] : nil
        }
        let logText: String
        if let path = logFlag {
            logText = (try? String(contentsOfFile: path, encoding: .utf8)) ?? ""
        } else {
            let logURL = FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask)[0]
                .appendingPathComponent("Logs/iPhoto/iPhoto.log")
            logText = (try? String(contentsOf: logURL, encoding: .utf8)) ?? ""
        }
        // Extract last session segment (currentID nil = checkAndMark ran before Log.init())
        let sessionMarker = "###SESSION_START###"
        let session: String = {
            let parts = logText.components(separatedBy: sessionMarker)
            guard parts.count >= 2 else { return logText }
            return sessionMarker + parts[parts.count - 1]
        }()
        if jsonMode {
            let escaped = session
                .replacingOccurrences(of: "\\", with: "\\\\")
                .replacingOccurrences(of: "\"", with: "\\\"")
                .replacingOccurrences(of: "\n", with: "\\n")
            print("{\"session\":\"\(escaped)\"}")
        } else {
            print(session)
        }
        return 0
    }
    fputs("Verwendung: iphoto-cli crashreport build [--log <datei>] [--json]\n", stderr)
    return 1
}

private func runVersion(_ args: [String]) -> Int32 {
    let sub = args.first ?? ""
    let jsonMode = args.contains("--json")
    let store = VersionStore.shared

    switch sub {
    case "list":
        guard let path = args.dropFirst().first(where: { !$0.hasPrefix("-") }) else {
            fputs("Verwendung: iphoto-cli version list <bildpfad> [--json]\n", stderr); return 1
        }
        let url = URL(fileURLWithPath: path)
        let versions = store.loadVersions(for: url)
        if jsonMode {
            let arr = versions.map { v -> [String: Any] in
                var d: [String: Any] = ["id": v.id.uuidString,
                                        "date": CLIDate.iso8601.string(from: v.date),
                                        "ext": v.ext]
                if let lbl = v.label { d["label"] = lbl }
                return d
            }
            if let d = try? JSONSerialization.data(withJSONObject: arr, options: .prettyPrinted),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            if versions.isEmpty { print("(keine Versionen)") }
            for v in versions {
                let lbl = v.label.map { "  [\($0)]" } ?? ""
                print("\(v.id.uuidString)  \(v.date)\(lbl)")
            }
        }
        return 0

    case "backup":
        let positional = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard let path = positional.first else {
            fputs("Verwendung: iphoto-cli version backup <bildpfad> [--label <text>]\n", stderr); return 1
        }
        var label: String? = nil
        if let li = args.firstIndex(of: "--label"), li + 1 < args.count {
            label = args[li + 1]
        }
        let url = URL(fileURLWithPath: path)
        do {
            let meta = try store.backupFile(at: url, label: label)
            if jsonMode {
                var obj: [String: Any] = ["id": meta.id.uuidString, "path": path, "ext": meta.ext]
                if let lbl = meta.label { obj["label"] = lbl }
                if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
                   let s = String(data: d, encoding: .utf8) { print(s) }
            } else {
                print("Version gesichert: \(meta.id.uuidString)")
            }
        } catch {
            fputs("Fehler beim Backup: \(error)\n", stderr); return 1
        }
        return 0

    case "restore":
        let positional = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard positional.count >= 2 else {
            fputs("Verwendung: iphoto-cli version restore <bildpfad> <version-id>\n", stderr); return 1
        }
        let path = positional[0]
        let versionIDStr = positional[1]
        let url = URL(fileURLWithPath: path)
        let versions = store.loadVersions(for: url)
        guard let meta = versions.first(where: { $0.id.uuidString == versionIDStr }) else {
            fputs("Version nicht gefunden: \(versionIDStr)\n", stderr); return 1
        }
        do {
            try store.restoreVersion(meta, to: url)
            if jsonMode {
                let obj: [String: Any] = ["id": versionIDStr, "path": path, "ok": true]
                if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
                   let s = String(data: d, encoding: .utf8) { print(s) }
            } else {
                print("Version \(versionIDStr) wiederhergestellt: \(path)")
            }
        } catch {
            fputs("Fehler bei Wiederherstellung: \(error)\n", stderr); return 1
        }
        return 0

    case "delete":
        let positional = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard positional.count >= 2 else {
            fputs("Verwendung: iphoto-cli version delete <bildpfad> <version-id>\n", stderr); return 1
        }
        let path = positional[0]
        let versionIDStr = positional[1]
        let url = URL(fileURLWithPath: path)
        let versions = store.loadVersions(for: url)
        guard let meta = versions.first(where: { $0.id.uuidString == versionIDStr }) else {
            fputs("Version nicht gefunden: \(versionIDStr)\n", stderr); return 1
        }
        store.deleteVersion(meta, for: url)
        if jsonMode {
            let obj: [String: Any] = ["id": versionIDStr, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Version \(versionIDStr) gelöscht")
        }
        return 0

    default:
        fputs("Verwendung: iphoto-cli version list|backup|restore|delete\n", stderr)
        return 1
    }
}

// MARK: - Search

private func runSearch(_ args: [String]) -> Int32 {
    let jsonMode = args.contains("--json")
    let catalog = CatalogStore(dbPath: envDBPath())

    // --flag pick|reject|none
    if let fi = args.firstIndex(of: "--flag"), fi + 1 < args.count {
        let flag = args[fi + 1].lowercased()
        guard FlagStatus(rawValue: flag) != nil else {
            fputs("Fehler: Ungültiger Flag-Wert '\(args[fi + 1])'. Erlaubt: none, pick, reject\n", stderr)
            return 1
        }
        let images = catalog.images(flaggedAs: flag)
        return printCatalogImages(images, jsonMode: jsonMode)
    }

    // --rating N
    if let ri = args.firstIndex(of: "--rating"), ri + 1 < args.count,
       let n = Int(args[ri + 1]) {
        guard n >= 0 && n <= 5 else {
            fputs("Fehler: Bewertung muss zwischen 0 und 5 liegen (angegeben: \(n))\n", stderr)
            return 1
        }
        let images = catalog.images(ratedAtLeast: n)
        return printCatalogImages(images, jsonMode: jsonMode)
    }

    // --color red|yellow|green|blue|none
    if let ci = args.firstIndex(of: "--color"), ci + 1 < args.count {
        let color = args[ci + 1].lowercased()
        guard ColorLabel(rawValue: color) != nil else {
            fputs("Fehler: Ungültige Farbe '\(args[ci + 1])'. Erlaubt: none, red, yellow, green, blue\n", stderr)
            return 1
        }
        let images = catalog.images(withColorLabel: color)
        return printCatalogImages(images, jsonMode: jsonMode)
    }

    // --camera <model|make>
    if let ci = args.firstIndex(of: "--camera"), ci + 1 < args.count {
        let camera = args[ci + 1]
        let images = catalog.images(withCamera: camera)
        return printCatalogImages(images, jsonMode: jsonMode)
    }

    // --date YYYY-MM-DD (Präfix-Match auf date_taken)
    if let di = args.firstIndex(of: "--date"), di + 1 < args.count {
        let datePrefix = args[di + 1]
        let images = catalog.images(onDate: datePrefix)
        return printCatalogImages(images, jsonMode: jsonMode)
    }

    // Freitext-Suche
    let query = args.filter { !$0.hasPrefix("-") }.joined(separator: " ")
    guard !query.isEmpty else {
        fputs("Verwendung: iphoto-cli search <text> [--json]\n" +
              "           iphoto-cli search --flag pick|reject|none [--json]\n" +
              "           iphoto-cli search --rating <1-5> [--json]\n" +
              "           iphoto-cli search --color <farbe> [--json]\n" +
              "           iphoto-cli search --camera <modell> [--json]\n" +
              "           iphoto-cli search --date YYYY-MM-DD [--json]\n", stderr)
        return 1
    }
    let images = catalog.search(query: query)
    return printCatalogImages(images, jsonMode: jsonMode)
}

private func printCatalogImages(_ images: [CatalogImage], jsonMode: Bool) -> Int32 {
    if jsonMode {
        let arr = images.map { img -> [String: Any] in
            var d: [String: Any] = ["path": img.path, "filename": img.filename,
                                    "width": img.width, "height": img.height]
            if let dt = img.dateTaken { d["date_taken"] = dt }
            if let cm = img.cameraModel { d["camera"] = cm }
            return d
        }
        if let d = try? JSONSerialization.data(withJSONObject: arr, options: .prettyPrinted),
           let s = String(data: d, encoding: .utf8) { print(s) }
    } else {
        if images.isEmpty { print("(keine Ergebnisse)") }
        else { images.forEach { print($0.path) } }
        print("Gesamt: \(images.count) Bild(er)")
    }
    return 0
}

// MARK: - Catalog

/// Entfernt Bilder samt Bewertung, Gesichtern, Anpassungen, Album-Zuordnung und
/// Papierkorb-Eintrag aus dem Katalog. Dateien auf der Platte bleiben unberührt.
private func removeCatalogEntries(_ paths: [String], catalog: CatalogStore) {
    guard !paths.isEmpty else { return }
    let albumIDs = catalog.allAlbums().map { $0.id }
    for p in paths {
        for aid in albumIDs { catalog.removeImage(path: p, fromAlbum: aid) }
        catalog.removeRating(path: p)
        catalog.deleteFaces(forPath: p)
        catalog.deleteAdjustments(path: p)
        catalog.removeImage(path: p)
    }
    catalog.setTrashed(paths: paths, false)
}

private func runCatalog(_ args: [String]) -> Int32 {
    let sub = args.first ?? "stats"
    let jsonMode = args.contains("--json")
    let catalog = CatalogStore(dbPath: envDBPath())

    switch sub {
    case "stats":
        let dbPath = envDBPath() ?? "(Standard: ~/Library/Application Support/iPhoto/catalog.db)"
        let imageCount  = catalog.imageCount()
        let albumCount  = catalog.allAlbums().count
        let faceCount   = catalog.allFaces().count
        let peopleCount = catalog.allPeople().count
        let rs = catalog.ratingStats()
        let eloCount = catalog.eloCount()

        if jsonMode {
            let d: [String: Any] = ["db_path": dbPath, "images": imageCount,
                                    "albums": albumCount, "faces": faceCount,
                                    "people": peopleCount,
                                    "rated": rs.rated, "flagged": rs.flagged,
                                    "by_flag": rs.byFlag, "by_color": rs.byColor,
                                    "elo_count": eloCount]
            if let dd = try? JSONSerialization.data(withJSONObject: d, options: .prettyPrinted),
               let s = String(data: dd, encoding: .utf8) { print(s) }
        } else {
            print("Katalog:   \(dbPath)")
            print("Bilder:    \(imageCount)")
            print("Alben:     \(albumCount)")
            print("Gesichter: \(faceCount)")
            print("Personen:  \(peopleCount)")
            print("Bewertet:  \(rs.rated)")
            print("Markiert:  \(rs.flagged)")
            print("ELO:       \(eloCount)")
            if !rs.byFlag.isEmpty {
                rs.byFlag.sorted { $0.key < $1.key }.forEach { print("  Flagge \($0.key): \($0.value)") }
            }
            if !rs.byColor.isEmpty {
                rs.byColor.sorted { $0.key < $1.key }.forEach { print("  Farbe \($0.key): \($0.value)") }
            }
        }
        return 0

    case "path":
        let dbPath = envDBPath() ?? "(Standard: ~/Library/Application Support/iPhoto/catalog.db)"
        print(dbPath)
        return 0

    case "vacuum":
        let dbPathVac = envDBPath() ?? ""
        let sizeBefore = (try? FileManager.default.attributesOfItem(atPath: dbPathVac))?[.size] as? Int ?? 0
        catalog.vacuum()
        let sizeAfter = (try? FileManager.default.attributesOfItem(atPath: dbPathVac))?[.size] as? Int ?? 0
        if jsonMode {
            let obj: [String: Any] = ["path": dbPathVac, "size_before": sizeBefore,
                                      "size_after": sizeAfter, "saved": sizeBefore - sizeAfter, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            let saved = sizeBefore - sizeAfter
            print("Katalog optimiert: \(dbPathVac)")
            if sizeBefore > 0 { print("Größe: \(sizeAfter) B (gespart: \(saved) B)") }
        }
        return 0

    case "export":
        guard let outIdx = args.firstIndex(of: "--output"), outIdx + 1 < args.count else {
            fputs("Verwendung: iphoto-cli catalog export --output <ziel.db>\n", stderr); return 1
        }
        let dest = args[outIdx + 1]
        guard catalog.exportTo(path: dest) else {
            fputs("Fehler: Katalog-Export fehlgeschlagen → \(dest)\n", stderr); return 1
        }
        if jsonMode {
            let obj: [String: Any] = ["output": dest, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Katalog exportiert: \(dest)")
        }
        return 0

    case "scan-needed":
        let exif    = catalog.pathsNeedingExifScan()
        let quality = catalog.pathsNeedingQualityScan()
        let motif   = catalog.pathsNeedingMotifScan()
        let face    = catalog.pathsNeedingFaceScan()
        if jsonMode {
            let obj: [String: Any] = [
                "exif": exif, "quality": quality, "motif": motif, "face": face,
                "total_exif": exif.count, "total_quality": quality.count,
                "total_motif": motif.count, "total_face": face.count
            ]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: .prettyPrinted),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Ausstehende Scans:")
            print("  EXIF:     \(exif.count)")
            print("  Qualität: \(quality.count)")
            print("  Motiv:    \(motif.count)")
            print("  Gesicht:  \(face.count)")
            let total = exif.count + quality.count + motif.count + face.count
            print("Gesamt: \(total) Scan-Aufgaben")
        }
        return 0

    case "backup-now":
        if let path = catalog.backupNow() {
            if jsonMode {
                let obj: [String: Any] = ["backup": path, "ok": true]
                if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
                   let s = String(data: d, encoding: .utf8) { print(s) }
            } else {
                print("Backup erstellt: \(path)")
            }
            return 0
        } else {
            fputs("Fehler: Backup fehlgeschlagen\n", stderr)
            return 1
        }

    case "list":
        // catalog list [--limit N] [--json]
        var limit: Int? = nil
        if let li = args.firstIndex(of: "--limit") {
            guard li + 1 < args.count, let n = Int(args[li + 1]), n > 0 else {
                fputs("Fehler: --limit erwartet eine positive Ganzzahl\n", stderr); return 1
            }
            limit = n
        }
        var images = catalog.allImages()
        if let n = limit, images.count > n { images = Array(images.prefix(n)) }
        if jsonMode {
            let arr: [[String: Any]] = images.map { (img: CatalogImage) -> [String: Any] in
                var o: [String: Any] = ["path": img.path, "filename": img.filename,
                                        "width": img.width, "height": img.height,
                                        "is_raw": img.isRAW, "size_bytes": img.sizeBytes]
                if let d = img.dateTaken { o["date_taken"] = d }
                let cam = [img.cameraMake, img.cameraModel].compactMap { $0 }.joined(separator: " ")
                if !cam.isEmpty { o["camera"] = cam }
                return o
            }
            if let d = try? JSONSerialization.data(withJSONObject: arr, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else if images.isEmpty {
            print("(keine Bilder im Katalog)")
        } else {
            for img in images { print("\(img.width)x\(img.height)  \(img.path)") }
        }
        return 0

    case "remove":
        // catalog remove <pfad> [<pfad> ...] [--json]
        // Entfernt Bilder samt Bewertung, Gesichtern, Anpassungen, Album-Zuordnung und Papierkorb-Eintrag.
        // Die Dateien auf der Platte bleiben unberührt.
        let paths = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard !paths.isEmpty else {
            fputs("Verwendung: iphoto-cli catalog remove <pfad> [<pfad> ...] [--json]\n", stderr); return 1
        }
        let missing = paths.filter { catalog.image(forPath: $0) == nil }
        guard missing.isEmpty else {
            missing.forEach { fputs("Fehler: Bild nicht im Katalog: \($0)\n", stderr) }
            return 1
        }
        removeCatalogEntries(Array(paths), catalog: catalog)
        if jsonMode {
            let obj: [String: Any] = ["removed": paths, "count": paths.count, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Aus Katalog entfernt: \(paths.count) Bild(er)")
        }
        return 0

    case "get":
        // catalog get <pfad> [--json] — einzelnen Katalog-Eintrag anzeigen
        guard let path = args.dropFirst().first(where: { !$0.hasPrefix("-") }) else {
            fputs("Verwendung: iphoto-cli catalog get <pfad> [--json]\n", stderr); return 1
        }
        guard let img = catalog.image(forPath: path) else {
            fputs("Fehler: Bild nicht im Katalog: \(path)\n", stderr); return 1
        }
        let cam = [img.cameraMake, img.cameraModel].compactMap { $0 }.joined(separator: " ")
        if jsonMode {
            var o: [String: Any] = ["path": img.path, "filename": img.filename,
                                    "width": img.width, "height": img.height,
                                    "is_raw": img.isRAW, "size_bytes": img.sizeBytes,
                                    "imported_at": img.importedAt]
            if let d = img.dateTaken { o["date_taken"] = d }
            if !cam.isEmpty { o["camera"] = cam }
            if let d = try? JSONSerialization.data(withJSONObject: o, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Pfad:       \(img.path)")
            print("Maße:       \(img.width)x\(img.height)")
            print("Größe:      \(img.sizeBytes) Bytes")
            print("RAW:        \(img.isRAW)")
            print("Aufnahme:   \(img.dateTaken ?? "—")")
            print("Kamera:     \(cam.isEmpty ? "—" : cam)")
            print("Importiert: \(img.importedAt)")
        }
        return 0

    case "add":
        // catalog add <pfad> [<pfad> ...] [--json]
        // Registriert Bilder direkt im Katalog. Liest nur Header-Properties (kein Pixel-Decode),
        // parallel über alle Dateien, dann ein einziger Batch-Insert in einer Transaktion.
        let paths = Array(args.dropFirst().filter { !$0.hasPrefix("-") })
        guard !paths.isEmpty else {
            fputs("Verwendung: iphoto-cli catalog add <pfad> [<pfad> ...] [--json]\n", stderr); return 1
        }
        let fm = FileManager.default
        let missing = paths.filter { !fm.fileExists(atPath: $0) }
        guard missing.isEmpty else {
            missing.forEach { fputs("Fehler: Datei nicht gefunden: \($0)\n", stderr) }
            return 1
        }
        typealias Item = (path: String, filename: String, isRAW: Bool, width: Int, height: Int,
                          sizeBytes: Int64, dateTaken: String?, cameraMake: String?, cameraModel: String?)
        var items = [Item?](repeating: nil, count: paths.count)
        let lock = NSLock()
        DispatchQueue.concurrentPerform(iterations: paths.count) { idx in
            let p = paths[idx]
            let url = URL(fileURLWithPath: p)
            let attrs = try? FileManager.default.attributesOfItem(atPath: p)
            let size = (attrs?[.size] as? NSNumber)?.int64Value ?? 0
            var w = 0, h = 0
            var date: String? = nil, make: String? = nil, model: String? = nil
            let opts = [kCGImageSourceShouldCache: false] as CFDictionary
            if let src = CGImageSourceCreateWithURL(url as CFURL, opts),
               let props = CGImageSourceCopyPropertiesAtIndex(src, 0, opts) as? [CFString: Any] {
                w = (props[kCGImagePropertyPixelWidth] as? NSNumber)?.intValue ?? 0
                h = (props[kCGImagePropertyPixelHeight] as? NSNumber)?.intValue ?? 0
                if let exif = props[kCGImagePropertyExifDictionary] as? [CFString: Any] {
                    date = exif[kCGImagePropertyExifDateTimeOriginal] as? String
                }
                if let tiff = props[kCGImagePropertyTIFFDictionary] as? [CFString: Any] {
                    make = tiff[kCGImagePropertyTIFFMake] as? String
                    model = tiff[kCGImagePropertyTIFFModel] as? String
                }
            }
            let item: Item = (path: p, filename: url.lastPathComponent,
                              isRAW: ImageDocument.rawExtensions.contains(url.pathExtension.lowercased()),
                              width: w, height: h, sizeBytes: size,
                              dateTaken: date, cameraMake: make, cameraModel: model)
            lock.lock(); items[idx] = item; lock.unlock()
        }
        catalog.batchUpsertImages(items.compactMap { $0 })
        if jsonMode {
            let obj: [String: Any] = ["added": paths, "count": paths.count, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Im Katalog registriert: \(paths.count) Bild(er)")
        }
        return 0

    case "prune":
        // catalog prune [--dry-run] [--json]
        // Entfernt Katalog-Einträge, deren Datei nicht mehr auf der Platte liegt
        // (verschoben/gelöscht außerhalb der App). Existenz-Check parallel.
        // Pfade unter /Volumes/<X>/ werden übersprungen wenn das Volume nicht gemountet ist —
        // analog zu `bookmarks prune` — um Datenverlust bei abgesteckten externen Laufwerken zu verhindern.
        let extra = args.dropFirst().filter { !$0.hasPrefix("-") }
        let unknownFlags = args.dropFirst().filter { $0.hasPrefix("-") && $0 != "--json" && $0 != "--dry-run" }
        guard extra.isEmpty, unknownFlags.isEmpty else {
            fputs("Verwendung: iphoto-cli catalog prune [--dry-run] [--json]\n", stderr); return 1
        }
        let dryRun = args.contains("--dry-run")
        let fm = FileManager.default
        let allPaths = catalog.allImages().map { $0.path }
        var exists = [Bool](repeating: true, count: allPaths.count)
        exists.withUnsafeMutableBufferPointer { buf in
            guard let base = buf.baseAddress else { return }
            DispatchQueue.concurrentPerform(iterations: allPaths.count) { idx in
                base[idx] = fm.fileExists(atPath: allPaths[idx])
            }
        }
        var missing: [String] = []
        var offlineKept = 0
        for (path, fileExists) in zip(allPaths, exists) where !fileExists {
            // Skip paths on unmounted volumes to avoid data loss on reconnect.
            let comps = path.split(separator: "/", omittingEmptySubsequences: true)
            if comps.count >= 2, comps[0] == "Volumes",
               !fm.fileExists(atPath: "/Volumes/\(comps[1])") {
                offlineKept += 1
            } else {
                missing.append(path)
            }
        }
        missing.sort()
        if !dryRun && !missing.isEmpty { removeCatalogEntries(missing, catalog: catalog) }
        if jsonMode {
            let obj: [String: Any] = ["missing": missing, "count": missing.count,
                                      "checked": allPaths.count, "dry_run": dryRun,
                                      "offline_kept": offlineKept, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            missing.forEach { print($0) }
            if dryRun {
                print("Fehlende Dateien: \(missing.count) von \(allPaths.count) (Probelauf, nichts entfernt); \(offlineKept) offline (behalten)")
            } else {
                print("Aus Katalog entfernt: \(missing.count) von \(allPaths.count) Bild(er) (Datei fehlt); \(offlineKept) offline (behalten)")
            }
        }
        return 0

    case "cameras":
        // catalog cameras [--json] — Bilder pro Kamera (Make + Model), ein Durchlauf O(N)
        let unknownFlags = args.dropFirst().filter { $0 != "--json" }
        guard unknownFlags.isEmpty else {
            fputs("Verwendung: iphoto-cli catalog cameras [--json]\n", stderr); return 1
        }
        var buckets: [String: (count: Int, raw: Int, bytes: Int64)] = [:]
        var unknown = 0
        let images = catalog.allImages()
        for img in images {
            guard let cam = cameraDisplayName(make: img.cameraMake, model: img.cameraModel) else { unknown += 1; continue }
            var b = buckets[cam] ?? (count: 0, raw: 0, bytes: 0)
            b.count += 1
            if img.isRAW { b.raw += 1 }
            b.bytes += img.sizeBytes
            buckets[cam] = b
        }
        let sorted = buckets.sorted { $0.value.count != $1.value.count ? $0.value.count > $1.value.count : $0.key < $1.key }
        if jsonMode {
            let arr: [[String: Any]] = sorted.map {
                ["camera": $0.key, "count": $0.value.count, "raw": $0.value.raw, "size_bytes": $0.value.bytes] as [String: Any]
            }
            let obj: [String: Any] = ["cameras": arr, "unknown": unknown, "total": images.count]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else if images.isEmpty {
            print("(keine Bilder im Katalog)")
        } else {
            for (cam, b) in sorted { print(String(format: "%6ld  (%ld RAW)  ", b.count, b.raw) + cam) }
            if unknown > 0 { print(String(format: "%6ld  ", unknown) + "(ohne Kamera-Angabe)") }
            print("Kameras: \(sorted.count)  Bilder: \(images.count)")
        }
        return 0

    case "timeline":
        // catalog timeline [--by year|month|day] [--json] — Bilder pro Aufnahmezeitraum
        var granularity = "month"
        var rest = Array(args.dropFirst())
        if let bi = rest.firstIndex(of: "--by") {
            guard bi + 1 < rest.count, ["year", "month", "day"].contains(rest[bi + 1]) else {
                fputs("Fehler: --by erwartet year, month oder day\n", stderr); return 1
            }
            granularity = rest[bi + 1]
            rest.removeSubrange(bi...(bi + 1))
        }
        guard rest.allSatisfy({ $0 == "--json" }) else {
            fputs("Verwendung: iphoto-cli catalog timeline [--by year|month|day] [--json]\n", stderr); return 1
        }
        let prefixLen = granularity == "year" ? 4 : (granularity == "month" ? 7 : 10)
        var buckets: [String: Int] = [:]
        var undated = 0
        let images = catalog.allImages()
        for img in images {
            // EXIF "YYYY:MM:DD HH:MM:SS" oder ISO "YYYY-MM-DDTHH:MM:SS" → "YYYY-MM-DD"
            guard let raw = img.dateTaken, raw.count >= 10 else { undated += 1; continue }
            let datePart = String(raw.prefix(10)).replacingOccurrences(of: ":", with: "-")
            let comps = datePart.split(separator: "-")
            guard comps.count == 3, comps[0].count == 4, comps[1].count == 2, comps[2].count == 2,
                  comps.allSatisfy({ part in part.allSatisfy { ch in ch.isNumber } }),
                  !datePart.hasPrefix("0000") else { undated += 1; continue }
            buckets[String(datePart.prefix(prefixLen)), default: 0] += 1
        }
        let sorted = buckets.sorted { $0.key < $1.key }
        if jsonMode {
            let arr: [[String: Any]] = sorted.map { ["period": $0.key, "count": $0.value] as [String: Any] }
            let obj: [String: Any] = ["by": granularity, "periods": arr,
                                      "undated": undated, "total": images.count]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else if images.isEmpty {
            print("(keine Bilder im Katalog)")
        } else {
            let maxCount = max(sorted.map { $0.value }.max() ?? 1, 1)
            for (period, n) in sorted {
                let bar = String(repeating: "█", count: max(1, n * 40 / maxCount))
                print("\(period.padding(toLength: 10, withPad: " ", startingAt: 0)) \(String(format: "%6ld", n))  \(bar)")
            }
            if undated > 0 { print("ohne Datum \(String(format: "%6ld", undated))") }
        }
        return 0

    case "orphans":
        // catalog orphans [--fix] [--json]
        // Integritäts-Check: Bewertungen, Papierkorb-, Album-, Anpassungs- und Gesichts-Zeilen,
        // deren Bild nicht (mehr) im Katalog steht, plus Album-Zuordnungen auf gelöschte Alben.
        // Ohne --fix nur Bericht; mit --fix werden die Zeilen in einer Transaktion gelöscht.
        let rest = Array(args.dropFirst())
        guard rest.allSatisfy({ $0 == "--json" || $0 == "--fix" }) else {
            fputs("Verwendung: iphoto-cli catalog orphans [--fix] [--json]\n", stderr); return 1
        }
        let fix = rest.contains("--fix")
        let orphans = catalog.orphanRows()
        let keys = CatalogStore.orphanChecks.map { $0.key }
        let counts = orphans.mapValues { $0.count }
        let total = counts.values.reduce(0, +)
        let removed: [String: Int] = (fix && total > 0) ? catalog.deleteOrphanRows() : [:]
        if jsonMode {
            var obj: [String: Any] = ["orphans": orphans, "counts": counts, "total": total,
                                      "fixed": fix, "ok": true]
            if fix { obj["removed"] = removed.isEmpty ? Dictionary(uniqueKeysWithValues: keys.map { ($0, 0) }) : removed }
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else if total == 0 {
            print("Keine verwaisten Einträge — Katalog konsistent")
        } else {
            for k in keys {
                guard let list = orphans[k], !list.isEmpty else { continue }
                print("\(k) (\(list.count)):")
                list.forEach { print("  \($0)") }
            }
            if fix {
                let n = removed.values.reduce(0, +)
                print("Entfernt: \(n) verwaiste Zeile(n)")
            } else {
                print("Verwaist: \(total) Eintrag/Einträge (Bericht; --fix zum Entfernen)")
            }
        }
        return 0

    case "formats":
        // catalog formats [--json] — Bilder pro Dateiendung (RAW-Flag, Bytes), ein Durchlauf O(N)
        guard args.dropFirst().allSatisfy({ $0 == "--json" }) else {
            fputs("Verwendung: iphoto-cli catalog formats [--json]\n", stderr); return 1
        }
        var buckets: [String: (count: Int, raw: Int, bytes: Int64)] = [:]
        let images = catalog.allImages()
        for img in images {
            let ext = (img.filename as NSString).pathExtension.lowercased()
            let key = ext.isEmpty ? "(ohne)" : ext
            var b = buckets[key] ?? (count: 0, raw: 0, bytes: 0)
            b.count += 1
            if img.isRAW { b.raw += 1 }
            b.bytes += img.sizeBytes
            buckets[key] = b
        }
        let sorted = buckets.sorted { $0.value.count != $1.value.count ? $0.value.count > $1.value.count : $0.key < $1.key }
        if jsonMode {
            let arr: [[String: Any]] = sorted.map {
                ["extension": $0.key, "count": $0.value.count, "raw": $0.value.raw, "size_bytes": $0.value.bytes] as [String: Any]
            }
            let obj: [String: Any] = ["formats": arr, "total": images.count]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else if images.isEmpty {
            print("(keine Bilder im Katalog)")
        } else {
            for (ext, b) in sorted { print(String(format: "%6ld  ", b.count) + ext + (b.raw > 0 ? " (RAW)" : "")) }
            print("Formate: \(sorted.count)  Bilder: \(images.count)")
        }
        return 0

    case "largest":
        // catalog largest [--limit N] [--json] — die größten Dateien im Katalog (Standard: 10)
        var limit = 10
        var i = 1
        while i < args.count {
            if args[i] == "--json" { i += 1; continue }
            if args[i] == "--limit", i + 1 < args.count, let n = Int(args[i + 1]), n > 0 { limit = n; i += 2; continue }
            fputs("Verwendung: iphoto-cli catalog largest [--limit N] [--json]\n", stderr); return 1
        }
        let top = catalog.allImages()
            .sorted { $0.sizeBytes != $1.sizeBytes ? $0.sizeBytes > $1.sizeBytes : $0.path < $1.path }
            .prefix(limit)
        if jsonMode {
            let arr: [[String: Any]] = top.map { ["path": $0.path, "size_bytes": $0.sizeBytes] as [String: Any] }
            let obj: [String: Any] = ["largest": arr, "count": arr.count]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else if top.isEmpty {
            print("(keine Bilder im Katalog)")
        } else {
            let fmt = ByteCountFormatter(); fmt.countStyle = .file
            for img in top { print(fmt.string(fromByteCount: img.sizeBytes) + "  " + img.path) }
        }
        return 0

    case "folders":
        // catalog folders [--limit N] [--json] — Bilder pro Ordner, absteigend (Standard: alle), ein Durchlauf O(N)
        var limit = Int.max
        var i = 1
        while i < args.count {
            if args[i] == "--json" { i += 1; continue }
            if args[i] == "--limit", i + 1 < args.count, let n = Int(args[i + 1]), n > 0 { limit = n; i += 2; continue }
            fputs("Verwendung: iphoto-cli catalog folders [--limit N] [--json]\n", stderr); return 1
        }
        var byDir: [String: (count: Int, bytes: Int64)] = [:]
        let images = catalog.allImages()
        for img in images {
            let dir = (img.path as NSString).deletingLastPathComponent
            var b = byDir[dir] ?? (count: 0, bytes: 0)
            b.count += 1
            b.bytes += img.sizeBytes
            byDir[dir] = b
        }
        let rows = byDir.sorted { $0.value.count != $1.value.count ? $0.value.count > $1.value.count : $0.key < $1.key }
            .prefix(limit)
        if jsonMode {
            let arr: [[String: Any]] = rows.map { ["folder": $0.key, "count": $0.value.count, "size_bytes": $0.value.bytes] as [String: Any] }
            let obj: [String: Any] = ["folders": arr, "total_folders": byDir.count, "total": images.count]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else if images.isEmpty {
            print("(keine Bilder im Katalog)")
        } else {
            for (dir, b) in rows { print(String(format: "%6ld  ", b.count) + dir) }
            print("Ordner: \(byDir.count)  Bilder: \(images.count)")
        }
        return 0

    case "megapixels":
        // catalog megapixels [--json] — Verteilung der Bilder nach Auflösungsklassen
        guard args.dropFirst().allSatisfy({ $0 == "--json" }) else {
            fputs("Verwendung: iphoto-cli catalog megapixels [--json]\n", stderr); return 1
        }
        let labels = ["<2 MP", "2–6 MP", "6–12 MP", "12–24 MP", "24–48 MP", "≥48 MP", "unbekannt"]
        var counts = [Int](repeating: 0, count: labels.count)
        let images = catalog.allImages()
        for img in images {
            let mp = Double(img.width) * Double(img.height) / 1_000_000.0
            let idx: Int
            if img.width <= 0 || img.height <= 0 { idx = 6 }
            else if mp < 2 { idx = 0 } else if mp < 6 { idx = 1 } else if mp < 12 { idx = 2 }
            else if mp < 24 { idx = 3 } else if mp < 48 { idx = 4 } else { idx = 5 }
            counts[idx] += 1
        }
        if jsonMode {
            let arr: [[String: Any]] = zip(labels, counts).map { ["range": $0, "count": $1] as [String: Any] }
            let obj: [String: Any] = ["buckets": arr, "total": images.count]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else if images.isEmpty {
            print("(keine Bilder im Katalog)")
        } else {
            for (l, c) in zip(labels, counts) where c > 0 { print(String(format: "%6ld  ", c) + l) }
            print("Bilder: \(images.count)")
        }
        return 0

    case "orientation":
        // catalog orientation [--json] — Quer-/Hochformat/Quadrat nach Breite×Höhe, ein Durchlauf O(N)
        guard args.dropFirst().allSatisfy({ $0 == "--json" }) else {
            Log.error("ERROR catalog-orientation detail=unbekanntes_flag")
            fputs("Verwendung: iphoto-cli catalog orientation [--json]\n", stderr); return 1
        }
        let t0 = Date()
        let keys = ["landscape", "portrait", "square", "unknown"]
        var counts: [String: Int] = [:]
        let images = catalog.allImages()
        for img in images {
            let k: String
            if img.width <= 0 || img.height <= 0 { k = "unknown" }
            else if img.width > img.height { k = "landscape" }
            else if img.width < img.height { k = "portrait" }
            else { k = "square" }
            counts[k, default: 0] += 1
        }
        if jsonMode {
            let arr: [[String: Any]] = keys.map { ["orientation": $0, "count": counts[$0] ?? 0] as [String: Any] }
            let obj: [String: Any] = ["orientations": arr, "total": images.count]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else if images.isEmpty {
            print("(keine Bilder im Katalog)")
        } else {
            for k in keys where (counts[k] ?? 0) > 0 { print(String(format: "%6ld  ", counts[k] ?? 0) + k) }
            print("Bilder: \(images.count)")
        }
        Log.info("EVENT catalog-orientation total=\(images.count) landscape=\(counts["landscape"] ?? 0) portrait=\(counts["portrait"] ?? 0)")
        Log.perf("PERF catalog-orientation count=\(images.count) ms=\(Int(Date().timeIntervalSince(t0) * 1000))")
        return 0

    case "filesizes":
        // catalog filesizes [--json] — Verteilung der Bilder nach Dateigröße inkl. Summe, ein Durchlauf O(N)
        guard args.dropFirst().allSatisfy({ $0 == "--json" }) else {
            Log.error("ERROR catalog-filesizes detail=unbekanntes_flag")
            fputs("Verwendung: iphoto-cli catalog filesizes [--json]\n", stderr); return 1
        }
        let t0 = Date()
        let mb: Int64 = 1_048_576
        let labels = ["<1 MB", "1–5 MB", "5–20 MB", "20–50 MB", "≥50 MB"]
        var counts = [Int](repeating: 0, count: labels.count)
        var bytes = [Int64](repeating: 0, count: labels.count)
        let images = catalog.allImages()
        var totalBytes: Int64 = 0
        for img in images {
            let b = img.sizeBytes
            let idx: Int
            if b < mb { idx = 0 } else if b < 5 * mb { idx = 1 } else if b < 20 * mb { idx = 2 }
            else if b < 50 * mb { idx = 3 } else { idx = 4 }
            counts[idx] += 1; bytes[idx] += b; totalBytes += b
        }
        if jsonMode {
            let arr: [[String: Any]] = (0..<labels.count).map {
                ["range": labels[$0], "count": counts[$0], "bytes": bytes[$0]] as [String: Any]
            }
            let obj: [String: Any] = ["buckets": arr, "total": images.count, "total_bytes": totalBytes]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else if images.isEmpty {
            print("(keine Bilder im Katalog)")
        } else {
            for i in 0..<labels.count where counts[i] > 0 {
                print(String(format: "%6ld  ", counts[i]) + labels[i] + "  (\(bytes[i]) B)")
            }
            print("Bilder: \(images.count)  Gesamt: \(totalBytes) B")
        }
        Log.info("EVENT catalog-filesizes total=\(images.count) total_bytes=\(totalBytes)")
        Log.perf("PERF catalog-filesizes count=\(images.count) ms=\(Int(Date().timeIntervalSince(t0) * 1000))")
        return 0

    default:
        fputs("Verwendung: iphoto-cli catalog stats|path|vacuum|export|scan-needed|backup-now|list|remove|get|add|prune|cameras|timeline|orphans|formats|largest|folders|megapixels|orientation|filesizes [--json]\n", stderr)
        return 1
    }
}

// MARK: - Elo

private func runElo(_ args: [String]) -> Int32 {
    let sub = args.first ?? "list"
    let jsonMode = args.contains("--json")
    let catalog = CatalogStore(dbPath: envDBPath())

    switch sub {
    case "get":
        guard let path = args.dropFirst().first(where: { !$0.hasPrefix("-") }) else {
            fputs("Verwendung: iphoto-cli elo get <bildpfad> [--json]\n", stderr); return 1
        }
        if let e = catalog.elo(forPath: path) {
            if jsonMode {
                let d: [String: Any] = ["path": path, "elo": e.elo, "matches": e.matches]
                if let dd = try? JSONSerialization.data(withJSONObject: d, options: .prettyPrinted),
                   let s = String(data: dd, encoding: .utf8) { print(s) }
            } else {
                print("ELO: \(String(format: "%.1f", e.elo))  Duelle: \(e.matches)")
            }
        } else {
            if jsonMode { print("{\"path\":\"\(path)\",\"elo\":null}") }
            else { print("Kein ELO-Eintrag für diesen Pfad.") }
        }
        return 0

    case "list":
        let all = catalog.allElos()
        let sorted = all.sorted { $0.value.elo > $1.value.elo }
        if jsonMode {
            let arr = sorted.map { ["path": $0.key, "elo": $0.value.elo, "matches": $0.value.matches] as [String: Any] }
            if let d = try? JSONSerialization.data(withJSONObject: arr, options: .prettyPrinted),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            if sorted.isEmpty { print("(keine ELO-Einträge im Katalog)") }
            else {
                print("ELO     Duelle  Pfad")
                print(String(repeating: "─", count: 60))
                for (path, e) in sorted {
                    print(String(format: "%-6.1f  %-6d  %@", e.elo, e.matches, path))
                }
            }
        }
        return 0

    case "set":
        let positional = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard positional.count >= 2, let elo = Double(positional[1]) else {
            fputs("Verwendung: iphoto-cli elo set <bildpfad> <elo-wert> [--matches N]\n", stderr); return 1
        }
        guard elo >= 0 && elo <= 9999 else {
            fputs("Fehler: ELO-Wert muss zwischen 0 und 9999 liegen (angegeben: \(positional[1]))\n", stderr); return 1
        }
        let path = positional[0]
        var matches = catalog.elo(forPath: path)?.matches ?? 0
        if let mi = args.firstIndex(of: "--matches"), mi + 1 < args.count {
            guard let m = Int(args[mi + 1]), m >= 0 else {
                fputs("Fehler: --matches muss eine nicht-negative ganze Zahl sein\n", stderr); return 1
            }
            matches = m
        }
        catalog.saveElo(path: path, elo: elo, eloMatches: matches)
        if jsonMode {
            let d: [String: Any] = ["path": path, "elo": elo, "matches": matches, "ok": true]
            if let dd = try? JSONSerialization.data(withJSONObject: d, options: []),
               let s = String(data: dd, encoding: .utf8) { print(s) }
        } else {
            print("ELO gesetzt: \(String(format: "%.1f", elo)) (\(matches) Duelle) → \(path)")
        }
        return 0

    case "match":
        // Duell zwischen zwei Bildern — nutzt dieselbe EloRating.update-Logik wie der Duell-Modus der App.
        let positional = args.dropFirst().filter { !$0.hasPrefix("-") }
        let usage = "Verwendung: iphoto-cli elo match <links> <rechts> [--winner left|right|draw] [--json]\n"
        guard positional.count >= 2 else { fputs(usage, stderr); return 1 }
        let leftPath = positional[0], rightPath = positional[1]
        guard leftPath != rightPath else {
            fputs("Fehler: Ein Bild kann nicht gegen sich selbst antreten\n", stderr); return 1
        }
        var winner = "left"
        if let wi = args.firstIndex(of: "--winner") {
            guard wi + 1 < args.count else { fputs(usage, stderr); return 1 }
            winner = args[wi + 1].lowercased()
        }
        let leftScore: Double
        switch winner {
        case "left":  leftScore = 1.0
        case "right": leftScore = 0.0
        case "draw":  leftScore = 0.5
        default:
            fputs("Fehler: Ungültiger --winner '\(winner)'. Erlaubt: left, right, draw\n", stderr); return 1
        }
        let l = catalog.elo(forPath: leftPath) ?? (elo: EloRating.initial, matches: 0)
        let r = catalog.elo(forPath: rightPath) ?? (elo: EloRating.initial, matches: 0)
        let res = EloRating.update(leftRating: l.elo, leftMatches: l.matches,
                                   rightRating: r.elo, rightMatches: r.matches,
                                   leftScore: leftScore)
        catalog.saveElo(path: leftPath, elo: res.left, eloMatches: l.matches + 1)
        catalog.saveElo(path: rightPath, elo: res.right, eloMatches: r.matches + 1)
        catalog.setLastCompared(paths: [leftPath, rightPath], day: CatalogStore.dayString())
        if jsonMode {
            let d: [String: Any] = [
                "winner": winner,
                "left":  ["path": leftPath,  "before": l.elo, "elo": res.left,  "matches": l.matches + 1] as [String: Any],
                "right": ["path": rightPath, "before": r.elo, "elo": res.right, "matches": r.matches + 1] as [String: Any],
                "ok": true
            ]
            if let dd = try? JSONSerialization.data(withJSONObject: d, options: .prettyPrinted),
               let s = String(data: dd, encoding: .utf8) { print(s) }
        } else {
            print(String(format: "Links:  %.1f → %.1f  %@", l.elo, res.left, leftPath))
            print(String(format: "Rechts: %.1f → %.1f  %@", r.elo, res.right, rightPath))
        }
        return 0

    case "reset":
        let resetAll = args.contains("--all")
        let positional = args.dropFirst().filter { !$0.hasPrefix("-") }
        var targets: [String]
        if resetAll {
            targets = Array(catalog.allElos().keys).sorted()
        } else {
            guard !positional.isEmpty else {
                fputs("Verwendung: iphoto-cli elo reset <bildpfad> [<bildpfad>...] | --all [--json]\n", stderr); return 1
            }
            targets = []
            for p in positional {
                guard catalog.elo(forPath: p) != nil else {
                    fputs("Fehler: Kein ELO-Eintrag für '\(p)'\n", stderr); return 1
                }
                targets.append(p)
            }
        }
        for p in targets { catalog.saveElo(path: p, elo: EloRating.initial, eloMatches: 0) }
        catalog.setLastCompared(paths: targets, day: nil)
        if jsonMode {
            let d: [String: Any] = ["reset": targets.count, "paths": targets, "elo": EloRating.initial, "ok": true]
            if let dd = try? JSONSerialization.data(withJSONObject: d, options: []),
               let s = String(data: dd, encoding: .utf8) { print(s) }
        } else {
            print("\(targets.count) ELO-Eintrag/Einträge auf \(Int(EloRating.initial)) zurückgesetzt")
        }
        return 0

    case "today":
        // Heute bereits verglichene Bilder (Pro-Bild-Tageslimit).
        let paths = catalog.pathsCompared(on: CatalogStore.dayString()).sorted()
        if jsonMode {
            if let d = try? JSONSerialization.data(withJSONObject: paths, options: .withoutEscapingSlashes),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print(paths.isEmpty ? "(heute noch nichts verglichen)" : paths.joined(separator: "\n"))
        }
        return 0

    case "predict":
        // Read-only: Gewinnwahrscheinlichkeit + projizierte ELO-Änderung je Ausgang, ohne zu speichern.
        let positional = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard positional.count >= 2 else {
            fputs("Verwendung: iphoto-cli elo predict <links> <rechts> [--json]\n", stderr); return 1
        }
        let leftPath = positional[0], rightPath = positional[1]
        guard leftPath != rightPath else {
            fputs("Fehler: Ein Bild kann nicht gegen sich selbst antreten\n", stderr); return 1
        }
        let l = catalog.elo(forPath: leftPath) ?? (elo: EloRating.initial, matches: 0)
        let r = catalog.elo(forPath: rightPath) ?? (elo: EloRating.initial, matches: 0)
        let pLeft = EloRating.expected(l.elo, r.elo)
        var outcomes: [String: [String: Double]] = [:]
        for (name, score) in [("left", 1.0), ("right", 0.0), ("draw", 0.5)] {
            let res = EloRating.update(leftRating: l.elo, leftMatches: l.matches,
                                       rightRating: r.elo, rightMatches: r.matches,
                                       leftScore: score)
            outcomes[name] = ["left": res.left, "right": res.right]
        }
        if jsonMode {
            let d: [String: Any] = [
                "left":  ["path": leftPath,  "elo": l.elo, "matches": l.matches] as [String: Any],
                "right": ["path": rightPath, "elo": r.elo, "matches": r.matches] as [String: Any],
                "p_left": pLeft, "p_right": 1.0 - pLeft,
                "outcomes": outcomes
            ]
            if let dd = try? JSONSerialization.data(withJSONObject: d, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: dd, encoding: .utf8) { print(s) }
        } else {
            print(String(format: "Links:  %.1f (%d Duelle)  %@", l.elo, l.matches, leftPath))
            print(String(format: "Rechts: %.1f (%d Duelle)  %@", r.elo, r.matches, rightPath))
            print(String(format: "Gewinnchance links: %.1f %%  rechts: %.1f %%", pLeft * 100, (1 - pLeft) * 100))
            for name in ["left", "right", "draw"] {
                let o = outcomes[name]!
                let label = name == "left" ? "Links gewinnt " : name == "right" ? "Rechts gewinnt" : "Unentschieden "
                print(String(format: "  %@ → %.1f / %.1f", label, o["left"]!, o["right"]!))
            }
        }
        return 0

    case "stats":
        // Verteilung der ELO-Scores im Katalog (Bucket-Breite per --bucket, Default 100).
        var bucket = 100
        if let bi = args.firstIndex(of: "--bucket") {
            guard bi + 1 < args.count, let b = Int(args[bi + 1]), b > 0 else {
                fputs("Fehler: --bucket muss eine positive ganze Zahl sein\n", stderr); return 1
            }
            bucket = b
        }
        let values = catalog.allElos().values.map { $0 }
        let elos = values.map { $0.elo }.sorted()
        let n = elos.count
        let totalMatches = values.reduce(0) { $0 + $1.matches }
        let duels = totalMatches / 2
        let played = values.filter { $0.matches > 0 }.count
        let mean = n > 0 ? elos.reduce(0, +) / Double(n) : 0
        let median: Double = n == 0 ? 0 : (n % 2 == 1 ? elos[n / 2] : (elos[n / 2 - 1] + elos[n / 2]) / 2)
        // Fixed 6-bucket ELO distribution (same as app's compareEloBuckets)
        let fixedBuckets: [(label: String, lo: Double, hi: Double)] = [
            ("< 1300",    -.infinity, 1300),
            ("1300–1400", 1300,       1400),
            ("1400–1500", 1400,       1500),
            ("1500–1600", 1500,       1600),
            ("1600–1700", 1600,       1700),
            ("≥ 1700",    1700,       .infinity)
        ]
        if jsonMode {
            let bucketArr: [[String: Any]] = fixedBuckets.map { b in
                let count = elos.filter { $0 >= b.lo && $0 < b.hi }.count
                return ["label": b.label, "count": count] as [String: Any]
            }
            var d: [String: Any] = [
                "count": n, "duels": duels, "played": played, "buckets": bucketArr
            ]
            d["min"]    = n > 0 ? elos.first! : NSNull()
            d["max"]    = n > 0 ? elos.last!  : NSNull()
            d["median"] = n > 0 ? median       : NSNull()
            if let dd = try? JSONSerialization.data(withJSONObject: d, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: dd, encoding: .utf8) { print(s) }
        } else {
            var hist: [Int: Int] = [:]
            for e in elos { hist[Int((e / Double(bucket)).rounded(.down)) * bucket, default: 0] += 1 }
            let dynBuckets = hist.keys.sorted()
            guard n > 0 else { print("(keine ELO-Einträge im Katalog)"); return 0 }
            print(String(format: "Einträge: %d  Duelle gesamt: %d  Gespielt: %d", n, duels, played))
            print(String(format: "Min: %.1f  Max: %.1f  Mittel: %.1f  Median: %.1f",
                         elos.first!, elos.last!, mean, median))
            let maxCount = hist.values.max() ?? 1
            for b in dynBuckets {
                let c = hist[b]!
                let bar = String(repeating: "█", count: max(1, c * 30 / maxCount))
                print(String(format: "%5d–%-5d %5d  %@", b, b + bucket, c, bar))
            }
        }
        return 0

    case "suggest":
        // Schlägt Duell-Paare vor — gleiche Strategie wie nextComparePair() der App,
        // aber deterministisch und ohne Mehrfachverwendung eines Bildes:
        // Anker = am wenigsten gespielt, Gegner = nächstgelegenes ELO.
        var count = 5
        if let ci = args.firstIndex(of: "--count") {
            guard ci + 1 < args.count, let n = Int(args[ci + 1]), n > 0 else {
                fputs("Fehler: --count muss eine positive ganze Zahl sein\n", stderr); return 1
            }
            count = n
        }
        let includeTrashed = args.contains("--include-trashed")
        let elosDict = catalog.allElos()
        var pool: [String: (elo: Double, matches: Int)] = elosDict
        for img in catalog.allImages() where pool[img.path] == nil {
            pool[img.path] = (elo: EloRating.initial, matches: 0)
        }
        if !includeTrashed {
            for p in catalog.trashedPaths() { pool.removeValue(forKey: p) }
        }
        guard pool.count >= 2 else {
            fputs("Fehler: Mindestens 2 Bilder im Katalog nötig (gefunden: \(pool.count))\n", stderr); return 1
        }
        // Anker-Reihenfolge: wenigste Duelle zuerst, dann Pfad (stabil/deterministisch).
        let anchors = pool.sorted { a, b in
            a.value.matches != b.value.matches ? a.value.matches < b.value.matches : a.key < b.key
        }
        var used = Set<String>()
        var pairs: [(left: String, right: String, l: (elo: Double, matches: Int), r: (elo: Double, matches: Int))] = []
        for anchor in anchors where pairs.count < count {
            guard !used.contains(anchor.key) else { continue }
            var best: (key: String, value: (elo: Double, matches: Int))?
            var bestDist = Double.infinity
            for cand in anchors where cand.key != anchor.key && !used.contains(cand.key) {
                let dist = abs(cand.value.elo - anchor.value.elo)
                // anchors ist bereits nach (matches, path) sortiert → erster Treffer gewinnt bei Gleichstand
                if dist < bestDist { best = cand; bestDist = dist }
            }
            guard let partner = best else { break }
            used.insert(anchor.key); used.insert(partner.key)
            pairs.append((anchor.key, partner.key, anchor.value, partner.value))
        }
        if jsonMode {
            let arr = pairs.map { p -> [String: Any] in
                [
                    "left":  ["path": p.left,  "elo": p.l.elo, "matches": p.l.matches] as [String: Any],
                    "right": ["path": p.right, "elo": p.r.elo, "matches": p.r.matches] as [String: Any],
                    "eloDiff": abs(p.l.elo - p.r.elo),
                    "expectedLeft": EloRating.expected(p.l.elo, p.r.elo)
                ]
            }
            if let dd = try? JSONSerialization.data(withJSONObject: arr, options: .prettyPrinted),
               let s = String(data: dd, encoding: .utf8) { print(s) }
        } else {
            for (i, p) in pairs.enumerated() {
                print(String(format: "%2d. %.1f (%d) vs %.1f (%d)  p(links)=%.2f",
                             i + 1, p.l.elo, p.l.matches, p.r.elo, p.r.matches,
                             EloRating.expected(p.l.elo, p.r.elo)))
                print("    \(p.left)\n    \(p.right)")
            }
        }
        return 0

    default:
        fputs("Verwendung: iphoto-cli elo get|list|set|match|reset|today|predict|stats|suggest [opts]\n", stderr)
        return 1
    }
}

// MARK: - Rating Batch-Set

private func runRatingBatchSet(_ args: [String]) -> Int32 {
    let jsonMode = args.contains("--json")
    var ratingValue: Int? = nil
    var flagValue = "none"
    var colorValue = "none"
    var paths: [String] = []
    var i = 0
    while i < args.count {
        switch args[i] {
        case "--set":
            if i + 1 < args.count, let n = Int(args[i + 1]) { ratingValue = n; i += 2 }
            else { fputs("Fehler: --set braucht eine Zahl\n", stderr); return 1 }
        case "--flag":
            if i + 1 < args.count { flagValue = args[i + 1].lowercased(); i += 2 }
            else { fputs("Fehler: --flag braucht einen Wert\n", stderr); return 1 }
        case "--color":
            if i + 1 < args.count { colorValue = args[i + 1].lowercased(); i += 2 }
            else { fputs("Fehler: --color braucht einen Wert\n", stderr); return 1 }
        case "--json": i += 1
        default:
            if !args[i].hasPrefix("-") { paths.append(args[i]) }
            i += 1
        }
    }
    guard !paths.isEmpty else {
        fputs("Verwendung: iphoto-cli rating batch-set <bild1> [<bild2>...] [--set N] [--flag X] [--color X] [--json]\n", stderr)
        return 1
    }
    if let r = ratingValue, r < 0 || r > 5 {
        fputs("Fehler: --set muss zwischen 0 und 5 liegen (angegeben: \(r))\n", stderr); return 1
    }
    if flagValue != "none", FlagStatus(rawValue: flagValue) == nil {
        fputs("Fehler: Ungültiger Flag-Wert '\(flagValue)'. Erlaubt: none, pick, reject\n", stderr); return 1
    }
    if colorValue != "none", ColorLabel(rawValue: colorValue) == nil {
        fputs("Fehler: Ungültige Farbe '\(colorValue)'. Erlaubt: none, red, yellow, green, blue\n", stderr); return 1
    }
    let catalog = CatalogStore(dbPath: envDBPath())
    var results: [[String: Any]] = []
    var batch: [(path: String, rating: Int, flag: String, colorLabel: String)] = []
    batch.reserveCapacity(paths.count)
    for path in paths {
        let existing = catalog.rating(forPath: path)
        let r = ratingValue ?? (existing?.rating ?? 0)
        let f = flagValue != "none" ? flagValue : (existing?.flag ?? "none")
        let c = colorValue != "none" ? colorValue : (existing?.colorLabel ?? "none")
        batch.append((path, r, f, c))
        results.append(["path": path, "rating": r, "flag": f, "color": c])
    }
    catalog.saveRatings(batch)   // eine Transaktion statt N Commits
    if jsonMode {
        let obj: [String: Any] = ["count": paths.count, "results": results, "ok": true]
        if let d = try? JSONSerialization.data(withJSONObject: obj, options: .prettyPrinted),
           let s = String(data: d, encoding: .utf8) { print(s) }
    } else {
        print("\(paths.count) Bild(er) bewertet")
    }
    return 0
}

// MARK: - Rating Export / Import CLI

private func ratingCSVField(_ s: String) -> String {
    if s.contains(",") || s.contains("\"") || s.contains("\n") {
        return "\"" + s.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }
    return s
}

/// Minimaler RFC-4180-Zeilenparser (Anführungszeichen, verdoppelte Quotes).
private func ratingCSVParseLine(_ line: String) -> [String] {
    var fields: [String] = []
    var cur = ""
    var inQuotes = false
    var chars = Array(line)
    var i = 0
    if chars.last == "\r" { chars.removeLast() }
    while i < chars.count {
        let c = chars[i]
        if inQuotes {
            if c == "\"" {
                if i + 1 < chars.count, chars[i + 1] == "\"" { cur.append("\""); i += 1 }
                else { inQuotes = false }
            } else { cur.append(c) }
        } else {
            if c == "\"" { inQuotes = true }
            else if c == "," { fields.append(cur); cur = "" }
            else { cur.append(c) }
        }
        i += 1
    }
    fields.append(cur)
    return fields
}

private func printRatingJSON(_ obj: [String: Any]) {
    if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
       let s = String(data: d, encoding: .utf8) { print(s) }
}

private func runRatingExport(_ args: [String]) -> Int32 {
    var jsonMode = false
    var outputPath: String? = nil
    var format: String? = nil
    var includeUnrated = false
    var i = 0
    while i < args.count {
        switch args[i] {
        case "--json": jsonMode = true; i += 1
        case "--include-unrated": includeUnrated = true; i += 1
        case "--output", "-o":
            guard i + 1 < args.count else { fputs("Fehler: --output braucht einen Pfad\n", stderr); return 1 }
            outputPath = args[i + 1]; i += 2
        case "--format":
            guard i + 1 < args.count else { fputs("Fehler: --format braucht json|csv\n", stderr); return 1 }
            format = args[i + 1].lowercased(); i += 2
        default:
            fputs("Fehler: Unbekannte Option '\(args[i])'\n", stderr)
            fputs("Verwendung: iphoto-cli rating export [--output <datei.json|.csv>] [--format json|csv] [--include-unrated] [--json]\n", stderr)
            return 1
        }
    }
    let fmt = format ?? ((outputPath?.lowercased().hasSuffix(".csv") ?? false) ? "csv" : "json")
    guard fmt == "json" || fmt == "csv" else {
        fputs("Fehler: Ungültiges Format '\(fmt)'. Erlaubt: json, csv\n", stderr); return 1
    }

    let catalog = CatalogStore(dbPath: envDBPath())
    let all = catalog.allRatings()
    let entries = all
        .filter { includeUnrated || $0.value.rating > 0 || $0.value.flag != "none" || $0.value.colorLabel != "none" }
        .sorted { $0.key < $1.key }

    let content: String
    if fmt == "csv" {
        var lines = ["path,rating,flag,color"]
        lines.reserveCapacity(entries.count + 1)
        for (p, v) in entries {
            lines.append("\(ratingCSVField(p)),\(v.rating),\(v.flag),\(v.colorLabel)")
        }
        content = lines.joined(separator: "\n") + "\n"
    } else {
        let arr = entries.map { (path, e) -> [String: Any] in
            ["path": path, "rating": e.rating, "flag": e.flag, "color": e.colorLabel]
        }
        let obj: [String: Any] = ["version": 1, "count": arr.count, "ratings": arr]
        guard let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
              let s = String(data: d, encoding: .utf8) else {
            fputs("Fehler: JSON-Serialisierung fehlgeschlagen\n", stderr); return 1
        }
        content = s + "\n"
    }

    guard let out = outputPath else {
        // Ohne --output: Inhalt direkt auf stdout (für Pipes)
        print(content, terminator: "")
        return 0
    }
    do {
        try content.write(toFile: out, atomically: true, encoding: .utf8)
    } catch {
        fputs("Fehler: Konnte '\(out)' nicht schreiben: \(error.localizedDescription)\n", stderr); return 1
    }
    if jsonMode {
        printRatingJSON(["ok": true, "count": entries.count, "format": fmt, "output": out])
    } else {
        print("\(entries.count) Bewertung(en) exportiert nach \(out) (\(fmt))")
    }
    return 0
}

private func runRatingImport(_ args: [String]) -> Int32 {
    var jsonMode = false
    var dryRun = false
    var skipExisting = false
    var inputPath: String? = nil
    for a in args {
        switch a {
        case "--json": jsonMode = true
        case "--dry-run": dryRun = true
        case "--skip-existing": skipExisting = true
        default:
            if a.hasPrefix("-") {
                fputs("Fehler: Unbekannte Option '\(a)'\n", stderr); return 1
            }
            if inputPath != nil { fputs("Fehler: Nur eine Eingabedatei erlaubt\n", stderr); return 1 }
            inputPath = a
        }
    }
    guard let input = inputPath else {
        fputs("Verwendung: iphoto-cli rating import <datei.json|.csv> [--skip-existing] [--dry-run] [--json]\n", stderr)
        return 1
    }
    guard let data = FileManager.default.contents(atPath: input),
          let text = String(data: data, encoding: .utf8) else {
        fputs("Fehler: Datei nicht lesbar: \(input)\n", stderr); return 1
    }

    // Rohe Einträge sammeln (JSON oder CSV, per Inhalt erkannt)
    var raw: [(line: Int, path: String, rating: String, flag: String, color: String)] = []
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    if trimmed.hasPrefix("{") || trimmed.hasPrefix("[") {
        guard let obj = try? JSONSerialization.jsonObject(with: data) else {
            fputs("Fehler: Ungültiges JSON in \(input)\n", stderr); return 1
        }
        let list: [Any]
        if let arr = obj as? [Any] { list = arr }
        else if let dict = obj as? [String: Any], let arr = dict["ratings"] as? [Any] { list = arr }
        else { fputs("Fehler: JSON braucht ein Array oder {\"ratings\": [...]}\n", stderr); return 1 }
        for (idx, item) in list.enumerated() {
            guard let d = item as? [String: Any] else {
                raw.append((idx + 1, "", "", "", "")); continue
            }
            let r: String
            if let s = d["rating"] as? String { r = s }
            else if let v = d["rating"] { r = "\(v)" }   // NSNumber → "4" bzw. "4.5" (→ ungültig)
            else { r = "0" }
            raw.append((idx + 1, d["path"] as? String ?? "", r,
                        (d["flag"] as? String) ?? "none",
                        (d["color"] as? String) ?? (d["colorLabel"] as? String) ?? "none"))
        }
    } else {
        let lines = text.components(separatedBy: "\n")
        var lineNo = 0
        for line in lines {
            lineNo += 1
            if line.trimmingCharacters(in: .whitespaces).isEmpty { continue }
            let f = ratingCSVParseLine(line)
            if lineNo == 1, f.first?.lowercased() == "path" { continue }  // Header
            raw.append((lineNo, f.count > 0 ? f[0] : "", f.count > 1 ? f[1] : "0",
                        f.count > 2 && !f[2].isEmpty ? f[2] : "none",
                        f.count > 3 && !f[3].isEmpty ? f[3] : "none"))
        }
    }

    // Validieren — bei Fehlern wird nichts geschrieben (atomar)
    var valid: [(path: String, rating: Int, flag: String, colorLabel: String)] = []
    var errors: [String] = []
    var seen: [String: Int] = [:]
    for e in raw {
        let flag = e.flag.lowercased(), color = e.color.lowercased()
        if e.path.isEmpty { errors.append("Eintrag \(e.line): Pfad fehlt"); continue }
        guard let r = Int(e.rating.trimmingCharacters(in: .whitespaces)), (0...5).contains(r) else {
            errors.append("Eintrag \(e.line): ungültige Bewertung '\(e.rating)' (0–5)"); continue
        }
        guard FlagStatus(rawValue: flag) != nil else {
            errors.append("Eintrag \(e.line): ungültiges Flag '\(e.flag)'"); continue
        }
        guard ColorLabel(rawValue: color) != nil else {
            errors.append("Eintrag \(e.line): ungültige Farbe '\(e.color)'"); continue
        }
        // Doppelte Pfade: letzter gewinnt (O(1) via Dictionary statt firstIndex)
        if let idx = seen[e.path] { valid[idx] = (e.path, r, flag, color) }
        else { seen[e.path] = valid.count; valid.append((e.path, r, flag, color)) }
    }
    if !errors.isEmpty {
        if jsonMode {
            printRatingJSON(["ok": false, "errors": errors, "imported": 0, "skipped": 0])
        }
        for err in errors { fputs("Fehler: \(err)\n", stderr) }
        fputs("Import abgebrochen — keine Bewertung geschrieben\n", stderr)
        return 1
    }

    let catalog = CatalogStore(dbPath: envDBPath())
    var toWrite = valid
    var skipped = 0
    if skipExisting {
        let existing = catalog.allRatings()   // ein Query statt N Einzel-Lookups
        toWrite = valid.filter { existing[$0.path] == nil }
        skipped = valid.count - toWrite.count
    }
    if !dryRun { catalog.saveRatings(toWrite) }

    if jsonMode {
        printRatingJSON(["ok": true, "imported": toWrite.count, "skipped": skipped,
                         "dry_run": dryRun, "errors": [String]()])
    } else {
        let prefix = dryRun ? "[Probelauf] " : ""
        print("\(prefix)\(toWrite.count) Bewertung(en) importiert, \(skipped) übersprungen")
    }
    return 0
}

// MARK: - Adjustments CLI

private func runAdjustments(_ args: [String]) -> Int32 {
    let sub = args.first ?? "list"
    let jsonMode = args.contains("--json")
    let catalog = CatalogStore(dbPath: envDBPath())

    switch sub {
    case "list":
        let paths = catalog.allModifiedPaths().sorted()
        if jsonMode {
            if let d = try? JSONSerialization.data(withJSONObject: paths, options: .prettyPrinted),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            if paths.isEmpty { print("(keine gespeicherten Anpassungen)") }
            else {
                for p in paths { print(p) }
                print("Gesamt: \(paths.count) Bild(er) mit Anpassungen")
            }
        }
        return 0

    case "get":
        let positional = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard let path = positional.first else {
            fputs("Verwendung: iphoto-cli adjustments get <bildpfad> [--json]\n", stderr); return 1
        }
        guard let adj = catalog.loadAdjustments(path: path) else {
            if jsonMode { print("{}") } else { print("Keine Anpassungen für: \(path)") }
            return 0
        }
        if jsonMode {
            let d: [String: Any] = [
                "path": path,
                "exposure": adj.exposure, "brightness": adj.brightness,
                "contrast": adj.contrast, "saturation": adj.saturation,
                "vibrance": adj.vibrance, "hue": adj.hue,
                "warmth": adj.warmth, "tint": adj.tint,
                "clarity": adj.clarity, "texture": adj.texture, "dehaze": adj.dehaze,
                "sharpen_amount": adj.sharpenAmount, "sharpen_radius": adj.sharpenRadius,
                "luma_noise": adj.lumaNoise, "color_noise": adj.colorNoise,
                "rotation": adj.rotation, "turns": adj.turns,
                "vignette_amount": adj.vignetteAmount, "distortion": adj.distortion
            ]
            if let dd = try? JSONSerialization.data(withJSONObject: d, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: dd, encoding: .utf8) { print(s) }
        } else {
            print("Anpassungen für: \(path)")
            print("  Belichtung:  \(adj.exposure)")
            print("  Helligkeit:  \(adj.brightness)")
            print("  Kontrast:    \(adj.contrast)")
            print("  Sättigung:   \(adj.saturation)")
            print("  Vibrance:    \(adj.vibrance)")
            print("  Rotation:    \(adj.rotation)°  Drehungen: \(adj.turns)")
        }
        return 0

    case "delete":
        let positional = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard let path = positional.first else {
            fputs("Verwendung: iphoto-cli adjustments delete <bildpfad> [--json]\n", stderr); return 1
        }
        catalog.deleteAdjustments(path: path)
        if jsonMode {
            let d: [String: Any] = ["path": path, "ok": true]
            if let dd = try? JSONSerialization.data(withJSONObject: d, options: []),
               let s = String(data: dd, encoding: .utf8) { print(s) }
        } else {
            print("Anpassungen gelöscht: \(path)")
        }
        return 0

    case "set":
        return runAdjustmentsSet(Array(args.dropFirst()), catalog: catalog, jsonMode: jsonMode)

    case "copy":
        return runAdjustmentsCopy(Array(args.dropFirst()), catalog: catalog, jsonMode: jsonMode)

    default:
        fputs("Verwendung: iphoto-cli adjustments list|get|set|copy|delete [opts]\n", stderr)
        return 1
    }
}

/// Numerische Regler, die `adjustments set` kennt: Flag → (Bereich, Setter).
/// Bereiche entsprechen den Schiebereglern in AdjustmentsPanel / CropEditorView.
private let adjustmentSetFields: [(flag: String, range: ClosedRange<Double>, apply: (inout AdjustmentState, Double) -> Void)] = [
    ("--exposure",       -2...2,     { $0.exposure = $1 }),
    ("--brightness",     -0.5...0.5,    { $0.brightness = $1 }),
    ("--contrast",       0.5...1.5,    { $0.contrast = $1 }),
    ("--saturation",     0...2,      { $0.saturation = $1 }),
    ("--vibrance",       -1...1,     { $0.vibrance = $1 }),
    ("--hue",            -180...180, { $0.hue = $1 }),
    ("--warmth",         -50...50, { $0.warmth = $1 }),
    ("--tint",           -50...50, { $0.tint = $1 }),
    ("--clarity",        -1...1, { $0.clarity = $1 }),
    ("--texture",        -1...1, { $0.texture = $1 }),
    ("--dehaze",         -1...1, { $0.dehaze = $1 }),
    ("--sharpen",        0...150,    { $0.sharpenAmount = $1 }),
    ("--sharpen-radius", 0.5...3,    { $0.sharpenRadius = $1 }),
    ("--luma-noise",     0...100,    { $0.lumaNoise = $1 }),
    ("--color-noise",    0...100,    { $0.colorNoise = $1 }),
    ("--vignette",       -100...100, { $0.vignetteAmount = $1 }),
    ("--vignette-radius", 0.3...1,   { $0.vignetteRadius = $1 }),
    ("--distortion",     -100...100, { $0.distortion = $1 }),
    ("--ca",             0...100,    { $0.caAmount = $1 }),
    ("--rotation",       -45...45,   { $0.rotation = $1 }),
]

private func adjustmentSummaryDict(_ adj: AdjustmentState) -> [String: Any] {
    [
        "exposure": adj.exposure, "brightness": adj.brightness,
        "contrast": adj.contrast, "saturation": adj.saturation,
        "vibrance": adj.vibrance, "hue": adj.hue,
        "warmth": adj.warmth, "tint": adj.tint,
        "clarity": adj.clarity, "texture": adj.texture, "dehaze": adj.dehaze,
        "sharpen_amount": adj.sharpenAmount, "sharpen_radius": adj.sharpenRadius,
        "luma_noise": adj.lumaNoise, "color_noise": adj.colorNoise,
        "rotation": adj.rotation, "turns": adj.turns,
        "vignette_amount": adj.vignetteAmount, "vignette_radius": adj.vignetteRadius,
        "distortion": adj.distortion, "ca_amount": adj.caAmount,
        "local_adjustments": adj.localAdjustments.count
    ]
}

private func printAdjustmentsJSON(_ obj: Any) {
    if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
       let s = String(data: d, encoding: .utf8) { print(s) }
}

/// adjustments set <bildpfad> [--exposure N ...] [--turns 0-3] [--reset] [--json]
/// Schreibt Reglerwerte nicht-destruktiv in den Katalog (wie das Bearbeiten-Panel),
/// ohne das Bild zu rendern. Bestehende Werte bleiben erhalten, außer bei --reset.
private func runAdjustmentsSet(_ args: [String], catalog: CatalogStore, jsonMode: Bool) -> Int32 {
    let usage = "Verwendung: iphoto-cli adjustments set <bildpfad> [--exposure N] [--contrast N] ... [--turns 0-3] [--reset] [--json]\n"
    var path: String? = nil
    var reset = false
    var updates: [(Int, Double)] = []      // Index in adjustmentSetFields → Wert
    var turns: Int? = nil
    var i = 0
    while i < args.count {
        let a = args[i]
        if a == "--json" { i += 1; continue }
        if a == "--reset" { reset = true; i += 1; continue }
        if a == "--turns" {
            guard i + 1 < args.count, let t = Int(args[i + 1]), (0...3).contains(t) else {
                fputs("Fehler: --turns erwartet 0, 1, 2 oder 3\n", stderr); return 1
            }
            turns = t; i += 2; continue
        }
        if a.hasPrefix("--") {
            guard let idx = adjustmentSetFields.firstIndex(where: { $0.flag == a }) else {
                fputs("Fehler: Unbekannte Option \(a)\n", stderr); fputs(usage, stderr); return 1
            }
            let field = adjustmentSetFields[idx]
            guard i + 1 < args.count, let v = Double(args[i + 1]), v.isFinite else {
                fputs("Fehler: \(a) erwartet eine Zahl\n", stderr); return 1
            }
            guard field.range.contains(v) else {
                fputs("Fehler: \(a) außerhalb des Bereichs \(field.range.lowerBound)…\(field.range.upperBound)\n", stderr)
                return 1
            }
            updates.append((idx, v)); i += 2; continue
        }
        if path == nil { path = a } else {
            fputs("Fehler: Nur ein Bildpfad erlaubt (zusätzlich: \(a))\n", stderr); return 1
        }
        i += 1
    }
    guard let imagePath = path else { fputs(usage, stderr); return 1 }
    guard !updates.isEmpty || turns != nil || reset else {
        fputs("Fehler: Keine Anpassung angegeben\n", stderr); fputs(usage, stderr); return 1
    }

    var state = reset ? AdjustmentState() : (catalog.loadAdjustments(path: imagePath) ?? AdjustmentState())
    for (idx, v) in updates { adjustmentSetFields[idx].apply(&state, v) }
    if let t = turns { state.turns = t }
    catalog.saveAdjustments(path: imagePath, adjustments: state)

    if jsonMode {
        var d = adjustmentSummaryDict(state)
        d["path"] = imagePath
        d["ok"] = true
        var changed: [String: Any] = [:]
        for (idx, v) in updates { changed[String(adjustmentSetFields[idx].flag.dropFirst(2))] = v }
        if let t = turns { changed["turns"] = t }
        d["changed"] = changed
        d["reset"] = reset
        printAdjustmentsJSON(d)
    } else {
        print("Anpassungen gespeichert: \(imagePath)")
        for (idx, v) in updates { print("  \(adjustmentSetFields[idx].flag.dropFirst(2)): \(v)") }
        if let t = turns { print("  turns: \(t)") }
    }
    return 0
}

/// adjustments copy <quelle> <ziel1> [<ziel2>...] [--exclude-geometry] [--exclude-local]
///                  [--skip-existing] [--dry-run] [--json]
/// Überträgt die gespeicherten Anpassungen eines Bildes auf andere ("Anpassungen kopieren/einfügen").
/// Alle Ziele werden in einer einzigen SQLite-Transaktion geschrieben.
private func runAdjustmentsCopy(_ args: [String], catalog: CatalogStore, jsonMode: Bool) -> Int32 {
    let usage = "Verwendung: iphoto-cli adjustments copy <quelle> <ziel1> [<ziel2>...] [--exclude-geometry] [--exclude-local] [--skip-existing] [--dry-run] [--json]\n"
    let known: Set<String> = ["--json", "--include-crop", "--exclude-geometry", "--exclude-local", "--skip-existing", "--dry-run"]
    if let bad = args.first(where: { $0.hasPrefix("--") && !known.contains($0) }) {
        fputs("Fehler: Unbekannte Option \(bad)\n", stderr); fputs(usage, stderr); return 1
    }
    // Geometry (crop/rotation/turns) excluded by default; opt-in via --include-crop.
    let includeCrop     = args.contains("--include-crop")
    let excludeGeometry = !includeCrop || args.contains("--exclude-geometry")
    let excludeLocal    = args.contains("--exclude-local")
    let skipExisting    = args.contains("--skip-existing")
    let dryRun          = args.contains("--dry-run")
    let positional = args.filter { !$0.hasPrefix("--") }
    guard positional.count >= 2 else { fputs(usage, stderr); return 1 }
    let source = positional[0]
    guard let srcState = catalog.loadAdjustments(path: source) else {
        fputs("Fehler: Keine gespeicherten Anpassungen für Quelle: \(source)\n", stderr); return 1
    }

    // Ziele deduplizieren (Reihenfolge stabil), Quelle selbst ignorieren.
    var seen = Set<String>([source])
    let targets = positional.dropFirst().filter { seen.insert($0).inserted }
    guard !targets.isEmpty else {
        fputs("Fehler: Kein Ziel angegeben (Quelle kann nicht ihr eigenes Ziel sein)\n", stderr); return 1
    }

    // Eine Abfrage für alle vorhandenen Einträge statt loadAdjustments() pro Ziel —
    // nur nötig, wenn Ziel-Werte erhalten bleiben sollen.
    let existing = catalog.allModifiedPaths()
    var items: [(path: String, adjustments: AdjustmentState)] = []
    var skipped: [String] = []
    items.reserveCapacity(targets.count)
    for t in targets {
        let hasExisting = existing.contains(t)
        if skipExisting && hasExisting { skipped.append(t); continue }
        var newState = srcState
        if excludeGeometry || excludeLocal {
            let old = hasExisting ? (catalog.loadAdjustments(path: t) ?? AdjustmentState()) : AdjustmentState()
            if excludeGeometry {
                newState.cropRect = old.cropRect
                newState.cropAspect = old.cropAspect
                newState.rotation = old.rotation
                newState.turns    = old.turns
            }
            if excludeLocal { newState.localAdjustments = old.localAdjustments }
        }
        items.append((path: t, adjustments: newState))
    }

    let written = dryRun ? 0 : catalog.saveAdjustmentsBatch(items)
    if jsonMode {
        printAdjustmentsJSON([
            "source": source,
            "targets": items.map { $0.path },
            "skipped": skipped,
            "copied": dryRun ? items.count : written,
            "dry_run": dryRun,
            "include_crop": includeCrop,
            "exclude_geometry": excludeGeometry,
            "exclude_local": excludeLocal,
            "ok": dryRun || written == items.count
        ] as [String: Any])
    } else {
        let verb = dryRun ? "Würde kopieren" : "Kopiert"
        print("\(verb): Anpassungen von \(source) → \(dryRun ? items.count : written) Bild(er)")
        for t in items { print("  \(t.path)") }
        if !skipped.isEmpty { print("Übersprungen (bereits bearbeitet): \(skipped.count)") }
    }
    return (dryRun || written == items.count) ? 0 : 1
}

// MARK: - Motif

private func runMotif(_ args: [String]) -> Int32 {
    let sub = args.first ?? ""
    let jsonMode = args.contains("--json")
    let catalog = CatalogStore(dbPath: envDBPath())

    switch sub {
    case "get":
        guard let path = args.dropFirst().first(where: { !$0.hasPrefix("-") }) else {
            fputs("Verwendung: iphoto-cli motif get <bildpfad> [--json]\n", stderr); return 1
        }
        let tags = catalog.motifs(forPath: path) ?? []
        if jsonMode {
            let d: [String: Any] = ["path": path, "motifs": tags]
            if let dd = try? JSONSerialization.data(withJSONObject: d, options: .prettyPrinted),
               let s = String(data: dd, encoding: .utf8) { print(s) }
        } else {
            if tags.isEmpty { print("(keine Motiv-Tags)") }
            else { print(tags.joined(separator: ", ")) }
        }
        return 0

    case "list":
        guard args.dropFirst().allSatisfy({ $0 == "--json" }) else {
            fputs("Verwendung: iphoto-cli motif list [--json]\n", stderr); return 1
        }
        let all = catalog.allMotifs()
        if jsonMode {
            let arr = all.map { ["path": $0.path, "motifs": $0.tags] as [String: Any] }
            if let d = try? JSONSerialization.data(withJSONObject: arr, options: .prettyPrinted),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            if all.isEmpty { print("(keine Motiv-Tags im Katalog)") }
            else { all.forEach { print("\($0.path)  \($0.tags.joined(separator: ","))") } }
        }
        return 0

    case "set":
        // motif set <bildpfad> <tag1,tag2,...> — manuelle Korrektur der Motiv-Tags.
        let positional = args.dropFirst().filter { !$0.hasPrefix("--") }
        guard positional.count >= 2 else {
            fputs("Verwendung: iphoto-cli motif set <bildpfad> <tag1,tag2,...> [--json]\n", stderr); return 1
        }
        let path = positional[positional.startIndex]
        guard catalog.image(forPath: path) != nil else {
            fputs("Fehler: Bild nicht im Katalog: \(path)\n", stderr); return 1
        }
        // Normalisieren: trimmen, lowercase, leere entfernen, Reihenfolge-stabil deduplizieren.
        var seen = Set<String>()
        let tags = positional.dropFirst()
            .flatMap { $0.split(separator: ",") }
            .map { $0.trimmingCharacters(in: .whitespaces).lowercased() }
            .filter { !$0.isEmpty && seen.insert($0).inserted }
        catalog.upsertMotifs(path: path, tags: tags)
        if jsonMode {
            let d: [String: Any] = ["path": path, "motifs": tags, "ok": true]
            if let dd = try? JSONSerialization.data(withJSONObject: d, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: dd, encoding: .utf8) { print(s) }
        } else {
            print(tags.isEmpty ? "Motiv-Tags geleert: \(path)" : "Motiv-Tags gesetzt: \(tags.joined(separator: ", "))")
        }
        return 0

    case "find":
        guard let tag = args.dropFirst().first(where: { !$0.hasPrefix("-") })?
                .trimmingCharacters(in: .whitespaces).lowercased(), !tag.isEmpty else {
            fputs("Verwendung: iphoto-cli motif find <tag> [--json]\n", stderr); return 1
        }
        // Ein einziger SELECT über alle Motive, Filter in-memory (O(N)).
        let paths = catalog.allMotifs().filter { $0.tags.contains(tag) }.map { $0.path }
        if jsonMode {
            let d: [String: Any] = ["tag": tag, "count": paths.count, "paths": paths]
            if let dd = try? JSONSerialization.data(withJSONObject: d, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: dd, encoding: .utf8) { print(s) }
        } else {
            if paths.isEmpty { print("(keine Bilder mit Motiv '\(tag)')") }
            else { paths.forEach { print($0) } }
        }
        return 0

    case "stats":
        var counts: [String: Int] = [:]
        let all = catalog.allMotifs()
        for entry in all { for t in entry.tags { counts[t, default: 0] += 1 } }
        let sorted = counts.sorted { $0.value != $1.value ? $0.value > $1.value : $0.key < $1.key }
        if jsonMode {
            let arr = sorted.map { ["tag": $0.key, "count": $0.value] as [String: Any] }
            let d: [String: Any] = ["images": all.count, "tags": arr]
            if let dd = try? JSONSerialization.data(withJSONObject: d, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: dd, encoding: .utf8) { print(s) }
        } else {
            if sorted.isEmpty { print("(keine Motiv-Tags im Katalog)") }
            else {
                print("\(all.count) Bild(er) mit Motiv-Tags")
                sorted.forEach { e in
                    let n = String(e.value)
                    print(String(repeating: " ", count: max(0, 6 - n.count)) + n + "  " + e.key)
                }
            }
        }
        return 0

    case "rename", "remove":
        // motif rename <alt> <neu> | motif remove <tag> — Tag katalogweit umbenennen/entfernen.
        // Ein SELECT über alle Motive, Änderung in-memory, ein Batch-UPDATE in einer Transaktion.
        let isRename = sub == "rename"
        let dryRun = args.contains("--dry-run")
        let known: Set<String> = ["--json", "--dry-run"]
        if let bad = args.dropFirst().first(where: { $0.hasPrefix("-") && !known.contains($0) }) {
            fputs("Fehler: Unbekannte Option '\(bad)'\n", stderr); return 1
        }
        let positional = args.dropFirst().filter { !$0.hasPrefix("-") }
            .map { $0.trimmingCharacters(in: .whitespaces).lowercased() }
        let usage = isRename
            ? "Verwendung: iphoto-cli motif rename <alt> <neu> [--dry-run] [--json]\n"
            : "Verwendung: iphoto-cli motif remove <tag> [--dry-run] [--json]\n"
        guard positional.count == (isRename ? 2 : 1), !positional.contains(where: { $0.isEmpty }) else {
            fputs(usage, stderr); return 1
        }
        let oldTag = positional[0]
        let newTag: String? = isRename ? positional[1] : nil
        if let n = newTag, n.contains(",") {
            fputs("Fehler: Tag darf kein Komma enthalten: \(n)\n", stderr); return 1
        }
        if let n = newTag, n == oldTag {
            fputs("Fehler: Alter und neuer Tag sind identisch: \(n)\n", stderr); return 1
        }
        var changes: [(path: String, tags: [String])] = []
        for entry in catalog.allMotifs() where entry.tags.contains(oldTag) {
            var seen = Set<String>()
            let updated = entry.tags
                .compactMap { (t: String) -> String? in t == oldTag ? newTag : t }
                .filter { seen.insert($0).inserted }
            changes.append((entry.path, updated))
        }
        if !dryRun { catalog.upsertMotifsBatch(changes) }
        if jsonMode {
            var d: [String: Any] = ["tag": oldTag, "count": changes.count,
                                    "paths": changes.map { $0.path }, "dryRun": dryRun]
            if let n = newTag { d["newTag"] = n }
            if let dd = try? JSONSerialization.data(withJSONObject: d, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: dd, encoding: .utf8) { print(s) }
        } else if changes.isEmpty {
            print("(keine Bilder mit Motiv '\(oldTag)')")
        } else {
            let verb = isRename ? "'\(oldTag)' → '\(newTag!)' umbenannt" : "'\(oldTag)' entfernt"
            print("\(dryRun ? "[Probelauf] " : "")\(verb) in \(changes.count) Bild(ern)")
        }
        return 0

    default:
        fputs("Verwendung: iphoto-cli motif get|list|set|find|stats|rename|remove [--json]\n", stderr)
        return 1
    }
}

// MARK: - Duplicate

private func runDuplicate(_ args: [String]) -> Int32 {
    let sub = args.first ?? "list"
    let jsonMode = args.contains("--json")
    let catalog = CatalogStore(dbPath: envDBPath())

    switch sub {
    case "list":
        let groups = catalog.loadDuplicateGroups()
        if jsonMode {
            if let d = try? JSONSerialization.data(withJSONObject: groups, options: .prettyPrinted),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            if groups.isEmpty { print("(keine Duplikate)") }
            for (i, g) in groups.enumerated() {
                print("Gruppe \(i+1):")
                g.forEach { print("  \($0)") }
            }
        }
        return 0

    case "similar":
        let groups = catalog.loadSimilarGroups()
        if jsonMode {
            if let d = try? JSONSerialization.data(withJSONObject: groups, options: .prettyPrinted),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            if groups.isEmpty { print("(keine ähnlichen Bilder)") }
            for (i, g) in groups.enumerated() {
                print("Gruppe \(i+1):")
                g.forEach { print("  \($0)") }
            }
        }
        return 0

    case "regroup":
        // duplicate regroup [--threshold N] [--dry-run] [--json]
        // Berechnet die Ähnlichkeitsgruppen aus den bereits persistierten pHashes neu
        // (identisch zu "Neu gruppieren" in der App): kein Decode, ein Bulk-SELECT +
        // Seed-and-Pull im Rust-Core. Papierkorb-Bilder werden ausgelassen.
        let usage = "Verwendung: iphoto-cli duplicate regroup [--threshold 0-64] [--dry-run] [--json]\n"
        var threshold = SimilarityGrouper.defaultMaxHammingDistance
        var rest = Array(args.dropFirst())
        if let ti = rest.firstIndex(of: "--threshold") {
            guard ti + 1 < rest.count, let t = Int(rest[ti + 1]), (0...64).contains(t) else {
                fputs("Fehler: --threshold erwartet eine Ganzzahl 0–64\n", stderr)
                fputs(usage, stderr); return 1
            }
            threshold = t
            rest.removeSubrange(ti...(ti + 1))
        }
        let unknown = rest.filter { $0 != "--json" && $0 != "--dry-run" }
        guard unknown.isEmpty else {
            fputs("Fehler: Unbekannte Argumente: \(unknown.joined(separator: " "))\n", stderr)
            fputs(usage, stderr); return 1
        }
        let dryRun = rest.contains("--dry-run")
        let trashed = catalog.trashedPaths()
        let records = catalog.allQualityRecords()
        var docs: [ImageDocument] = []
        docs.reserveCapacity(records.count)
        for (path, rec) in records where !trashed.contains(path) {
            guard let h = rec.phash, let v = rec.phashV else { continue }
            var doc = ImageDocument(url: URL(fileURLWithPath: path))
            doc.phash = h
            doc.phashV = v
            docs.append(doc)
        }
        let groups = SimilarityGrouper.groups(from: docs, maxDistance: threshold)
            .map { $0.map { $0.url.path } }
        if !dryRun { catalog.setSimilarGroups(groups) }
        if jsonMode {
            let d: [String: Any] = ["groups": groups, "group_count": groups.count,
                                    "images_grouped": groups.reduce(0) { $0 + $1.count },
                                    "hashed": docs.count, "threshold": threshold,
                                    "dry_run": dryRun]
            if let dd = try? JSONSerialization.data(withJSONObject: d, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: dd, encoding: .utf8) { print(s) }
        } else {
            for (i, g) in groups.enumerated() {
                print("Gruppe \(i+1):")
                g.forEach { print("  \($0)") }
            }
            let verb = dryRun ? "(Trockenlauf, nicht gespeichert)" : "gespeichert"
            print("\(groups.count) Gruppe(n) aus \(docs.count) Bild(ern) mit pHash, Schwelle \(threshold) — \(verb)")
        }
        return 0

    case "clear":
        // duplicate clear [--exact|--similar|--all] [--json]
        // Setzt die gespeicherten Gruppen-IDs zurück (z. B. vor einem frischen Scan).
        let rest = Array(args.dropFirst())
        let allowed: Set<String> = ["--json", "--exact", "--similar", "--all"]
        let unknown = rest.filter { !allowed.contains($0) }
        guard unknown.isEmpty else {
            fputs("Fehler: Unbekannte Argumente: \(unknown.joined(separator: " "))\n", stderr)
            fputs("Verwendung: iphoto-cli duplicate clear [--exact|--similar|--all] [--json]\n", stderr)
            return 1
        }
        let anyScope = rest.contains("--exact") || rest.contains("--similar")
        let clearExact = rest.contains("--all") || !anyScope || rest.contains("--exact")
        let clearSimilar = rest.contains("--all") || !anyScope || rest.contains("--similar")
        var exactCleared = 0, similarCleared = 0
        if clearExact {
            exactCleared = catalog.loadDuplicateGroups().count
            catalog.setDuplicateGroups([])
        }
        if clearSimilar {
            similarCleared = catalog.loadSimilarGroups().count
            catalog.setSimilarGroups([])
        }
        if jsonMode {
            var d: [String: Any] = ["ok": true]
            if clearExact { d["duplicate_groups_cleared"] = exactCleared }
            if clearSimilar { d["similar_groups_cleared"] = similarCleared }
            if let dd = try? JSONSerialization.data(withJSONObject: d, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: dd, encoding: .utf8) { print(s) }
        } else {
            if clearExact { print("Duplikat-Gruppen entfernt: \(exactCleared)") }
            if clearSimilar { print("Ähnlichkeits-Gruppen entfernt: \(similarCleared)") }
        }
        return 0

    default:
        fputs("Verwendung: iphoto-cli duplicate list|similar [--json]\n" +
              "           iphoto-cli duplicate regroup [--threshold 0-64] [--dry-run] [--json]\n" +
              "           iphoto-cli duplicate clear [--exact|--similar|--all] [--json]\n", stderr)
        return 1
    }
}

// MARK: - Config

private func runConfig(_ args: [String]) -> Int32 {
    let sub = args.first ?? ""
    switch sub {
    case "show":
        let settings = AppConfig.currentSettings()
        if settings.isEmpty {
            print("{}")
            return 0
        }
        if let data = try? JSONSerialization.data(withJSONObject: settings,
                                                   options: [.prettyPrinted, .sortedKeys]),
           let str = String(data: data, encoding: .utf8) {
            print(str)
        }
        return 0

    case "export":
        let pathIdx = args.firstIndex(of: "--path").map { $0 + 1 }
        let url = pathIdx.flatMap { $0 < args.count ? URL(fileURLWithPath: args[$0]) : nil }
        do {
            let target = try AppConfig.exportToFile(url)
            print("Einstellungen exportiert nach: \(target.path)")
            return 0
        } catch {
            fputs("Fehler beim Exportieren: \(error.localizedDescription)\n", stderr)
            return 1
        }

    case "import":
        guard let p = args.dropFirst().first else {
            fputs("config import: Pfad fehlt\n", stderr)
            return 1
        }
        do {
            try AppConfig.importFromFile(URL(fileURLWithPath: p))
            print("Einstellungen importiert aus: \(p)")
            return 0
        } catch {
            fputs("Fehler beim Importieren: \(error.localizedDescription)\n", stderr)
            return 1
        }

    case "get":
        guard let key = args.dropFirst().first(where: { !$0.hasPrefix("-") }) else {
            fputs("Verwendung: iphoto-cli config get <schlüssel>\n", stderr); return 1
        }
        guard AppConfig.knownKeys.contains(key) else {
            fputs("Fehler: Unbekannter Schlüssel '\(key)'\nBekannte Schlüssel: \(AppConfig.knownKeys.joined(separator: ", "))\n", stderr); return 1
        }
        if let v = AppConfig.defaults.object(forKey: key) {
            print("\(v)")
        } else {
            print("(nicht gesetzt)")
        }
        return 0

    case "set":
        let positional = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard positional.count >= 2 else {
            fputs("Verwendung: iphoto-cli config set <schlüssel> <wert>\n", stderr); return 1
        }
        let key = positional[0], rawValue = positional[1]
        guard AppConfig.knownKeys.contains(key) else {
            fputs("Fehler: Unbekannter Schlüssel '\(key)'\nBekannte Schlüssel: \(AppConfig.knownKeys.joined(separator: ", "))\n", stderr); return 1
        }
        if key == ThumbnailQuality.key, ThumbnailQuality(rawValue: rawValue) == nil {
            fputs("Fehler: \(key) erwartet low, medium oder high\n", stderr); return 1
        }
        if rawValue.lowercased() == "true" {
            AppConfig.defaults.set(true, forKey: key)
        } else if rawValue.lowercased() == "false" {
            AppConfig.defaults.set(false, forKey: key)
        } else if let n = Int(rawValue) {
            AppConfig.defaults.set(n, forKey: key)
        } else {
            AppConfig.defaults.set(rawValue, forKey: key)
        }
        AppConfig.defaults.synchronize()
        print("Gesetzt: \(key) = \(rawValue)")
        return 0

    default:
        fputs("Verwendung: iphoto-cli config show|get <key>|set <key> <wert>|export [--path <pfad>]|import <pfad>\n", stderr)
        return 1
    }
}

// MARK: - Metadata

private func runMetadata(_ args: [String]) -> Int32 {
    let sub = args.first ?? ""
    let jsonMode = args.contains("--json")
    let svc = MetadataService()

    switch sub {
    case "get":
        guard let path = args.dropFirst().first(where: { !$0.hasPrefix("-") }) else {
            fputs("Verwendung: iphoto-cli metadata get <bildpfad> [--json]\n", stderr); return 1
        }
        let url = URL(fileURLWithPath: path)
        let entries = svc.readPhotoMetadata(from: url)
        let editable = entries.filter { $0.isEditable }
        if jsonMode {
            var dict: [String: String] = [:]
            for e in editable { dict[e.key] = e.value }
            if let d = try? JSONSerialization.data(withJSONObject: dict, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            if editable.isEmpty { print("(keine editierbaren Felder)") }
            for e in editable { print("\(e.displayName): \(e.value)") }
        }
        return 0

    case "set":
        guard let path = args.dropFirst().first(where: { !$0.hasPrefix("-") }) else {
            fputs("Verwendung: iphoto-cli metadata set <bildpfad> [--title X] [--caption X] [--keywords X] [--copyright X] [--creator X] [--date X] [--lat N] [--lon N]\n", stderr); return 1
        }
        let url = URL(fileURLWithPath: path)
        let ext = url.pathExtension.lowercased()
        guard ["jpg","jpeg","png","tiff","tif"].contains(ext) else {
            fputs("Fehler: metadata set unterstützt nur JPEG/PNG/TIFF-Dateien (nicht '\(ext)')\n", stderr); return 1
        }
        var entries = svc.defaultEntries()
        func setEntry(key: String, value: String) {
            if let i = entries.firstIndex(where: { $0.key == key }) { entries[i].value = value }
        }
        var i = 1
        while i < args.count {
            let a = args[i]
            func next() -> String? { guard i + 1 < args.count else { return nil }; i += 1; return args[i] }
            switch a {
            case "--title":    if let v = next() { setEntry(key: "iptc.ObjectName", value: v) }
            case "--caption":  if let v = next() { setEntry(key: "iptc.Caption", value: v) }
            case "--keywords": if let v = next() { setEntry(key: "iptc.Keywords", value: v) }
            case "--copyright":if let v = next() { setEntry(key: "iptc.Copyright", value: v) }
            case "--creator":  if let v = next() { setEntry(key: "iptc.Creator", value: v) }
            case "--date":     if let v = next() { setEntry(key: "exif.DateTimeOriginal", value: v) }
            case "--lat":      if let v = next() { setEntry(key: "gps.Latitude", value: v) }
            case "--lon":      if let v = next() { setEntry(key: "gps.Longitude", value: v) }
            default: break
            }
            i += 1
        }
        do {
            try svc.writePhotoMetadataSync(url: url, entries: entries)
            if jsonMode {
                let obj: [String: Any] = ["path": path, "ok": true]
                if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
                   let s = String(data: d, encoding: .utf8) { print(s) }
            } else {
                print("Metadaten gespeichert: \(path)")
            }
        } catch {
            fputs("Fehler beim Schreiben: \(error.localizedDescription)\n", stderr); return 1
        }
        return 0

    default:
        fputs("Verwendung: iphoto-cli metadata get|set\n", stderr)
        return 1
    }
}

// MARK: - Cache

private func runCache(_ args: [String]) -> Int32 {
    let sub = args.first ?? ""
    let cache = ThumbnailDiskCache.shared
    switch sub {
    case "stats":
        let s = cache.stats
        let mb = Double(s.bytes) / 1_048_576
        if args.contains("--json") {
            let obj: [String: Any] = ["count": s.count, "bytes": s.bytes,
                                      "mb": String(format: "%.2f", mb)]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: .prettyPrinted),
               let str = String(data: d, encoding: .utf8) { print(str) }
        } else {
            print("\(s.count) Thumbnails · \(String(format: "%.2f", mb)) MB")
        }
        return 0
    case "clear":
        cache.clearAll()
        print("Thumbnail-Cache geleert.")
        return 0
    default:
        fputs("Verwendung: iphoto-cli cache stats|clear [--json]\n", stderr)
        return 1
    }
}

// MARK: - Local Adjustments CLI

private func runLocalAdjustments(_ args: [String]) -> Int32 {
    let sub = args.first ?? ""
    let jsonMode = args.contains("--json")
    let catalog = CatalogStore(dbPath: envDBPath())

    switch sub {
    case "list":
        guard let path = args.dropFirst().first(where: { !$0.hasPrefix("-") }) else {
            fputs("Verwendung: iphoto-cli local-adjustments list <bildpfad> [--json]\n", stderr); return 1
        }
        guard let adj = catalog.loadAdjustments(path: path) else {
            if jsonMode {
                let d: [String: Any] = ["path": path, "count": 0, "masks": [Any]()]
                if let dd = try? JSONSerialization.data(withJSONObject: d, options: .prettyPrinted),
                   let s = String(data: dd, encoding: .utf8) { print(s) }
            } else {
                print("Keine lokalen Anpassungen für: \(path)")
            }
            return 0
        }
        let masks = adj.localAdjustments
        if jsonMode {
            var items: [[String: Any]] = []
            for m in masks {
                var maskInfo: [String: Any] = [
                    "id": m.id.uuidString, "label": m.label,
                    "intensity": m.intensity, "inverted": m.inverted
                ]
                switch m.mask {
                case .linearGradient(let sx, let sy, let ex, let ey):
                    maskInfo["mask_type"] = "linear"
                    maskInfo["startX"] = sx; maskInfo["startY"] = sy
                    maskInfo["endX"] = ex;   maskInfo["endY"] = ey
                case .radialGradient(let cx, let cy, let r, let f):
                    maskInfo["mask_type"] = "radial"
                    maskInfo["centerX"] = cx; maskInfo["centerY"] = cy
                    maskInfo["radius"] = r;   maskInfo["feather"] = f
                }
                maskInfo["delta"] = [
                    "exposure": m.delta.exposure, "brightness": m.delta.brightness,
                    "contrast": m.delta.contrast, "saturation": m.delta.saturation,
                    "warmth": m.delta.warmth, "tint": m.delta.tint
                ]
                items.append(maskInfo)
            }
            let obj: [String: Any] = ["path": path, "count": masks.count, "masks": items]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: .prettyPrinted),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            if masks.isEmpty { print("Keine lokalen Anpassungen für: \(path)") }
            else {
                print("\(masks.count) lokale Maske(n) für: \(path)")
                for (i, m) in masks.enumerated() {
                    let typeStr: String
                    switch m.mask {
                    case .linearGradient: typeStr = "linear"
                    case .radialGradient: typeStr = "radial"
                    }
                    let label = m.label.isEmpty ? "(ohne Label)" : m.label
                    print("  \(i+1). [\(typeStr)] \(label)  Intensität: \(m.intensity)")
                }
            }
        }
        return 0

    case "clear":
        guard let path = args.dropFirst().first(where: { !$0.hasPrefix("-") }) else {
            fputs("Verwendung: iphoto-cli local-adjustments clear <bildpfad> [--json]\n", stderr); return 1
        }
        guard var adj = catalog.loadAdjustments(path: path) else {
            if jsonMode {
                let d: [String: Any] = ["path": path, "cleared": 0, "ok": true]
                if let dd = try? JSONSerialization.data(withJSONObject: d, options: .prettyPrinted),
                   let s = String(data: dd, encoding: .utf8) { print(s) }
            } else {
                print("Keine Anpassungen gefunden für: \(path)")
            }
            return 0
        }
        let count = adj.localAdjustments.count
        adj.localAdjustments = []
        catalog.saveAdjustments(path: path, adjustments: adj)
        if jsonMode {
            let d: [String: Any] = ["path": path, "cleared": count, "ok": true]
            if let dd = try? JSONSerialization.data(withJSONObject: d, options: .prettyPrinted),
               let s = String(data: dd, encoding: .utf8) { print(s) }
        } else {
            print("\(count) lokale Maske(n) entfernt: \(path)")
        }
        return 0

    default:
        fputs("Verwendung: iphoto-cli local-adjustments list|clear <bildpfad> [--json]\n", stderr)
        return 1
    }
}

// MARK: - rating histogram

private func runRatingHistogram(_ args: [String]) -> Int32 {
    let jsonMode = args.contains("--json")
    if let bad = args.first(where: { $0 != "--json" }) {
        fputs("Fehler: Unbekanntes Argument '\(bad)'\nVerwendung: iphoto-cli rating histogram [--json]\n", stderr)
        return 1
    }
    let catalog = CatalogStore(dbPath: envDBPath())
    let dist = catalog.ratingDistribution()
    let catalogTotal = catalog.allImages().count
    var buckets: [Int] = Array(repeating: 0, count: 6)
    for (stars, n) in dist where stars >= 1 && stars <= 5 { buckets[stars] = n }
    let rated = buckets[1...5].reduce(0, +)
    // Ratings können für Pfade existieren, die (noch) nicht im images-Table stehen.
    let total = max(catalogTotal, rated)
    buckets[0] = total - rated
    let weighted = (1...5).reduce(0) { $0 + $1 * buckets[$1] }
    let avg = rated > 0 ? Double(weighted) / Double(rated) : 0
    if jsonMode {
        var byStars: [String: Int] = [:]
        for i in 0...5 { byStars[String(i)] = buckets[i] }
        let d: [String: Any] = ["total": total, "rated": rated, "unrated": buckets[0],
                                "average": (avg * 100).rounded() / 100, "byStars": byStars]
        if let dd = try? JSONSerialization.data(withJSONObject: d, options: [.prettyPrinted, .sortedKeys]),
           let s = String(data: dd, encoding: .utf8) { print(s) }
    } else {
        let maxN = max(1, buckets.max() ?? 1)
        for i in stride(from: 5, through: 0, by: -1) {
            let label = i == 0 ? "ohne " : String(repeating: "★", count: i).padding(toLength: 5, withPad: " ", startingAt: 0)
            let bar = String(repeating: "█", count: buckets[i] * 30 / maxN)
            print("\(label) \(String(format: "%6ld", buckets[i]))  \(bar)")
        }
        print("Bewertet: \(rated) / \(total)  Ø \(String(format: "%.2f", avg))")
    }
    return 0
}

// MARK: - exif get / set / films

private func exifDict(path: String, _ e: (focalLength: Double?, iso: Int?, aperture: Double?, lensModel: String?, hdr: Bool, filmSimulation: String?, sequenceNumber: Int?, autoBracketing: Bool)) -> [String: Any] {
    var d: [String: Any] = ["path": path, "hdr": e.hdr, "autoBracketing": e.autoBracketing]
    func orNull<T>(_ v: T?) -> Any { if let v = v { return v } else { return NSNull() } }
    d["focalLength"] = orNull(e.focalLength)
    d["iso"] = orNull(e.iso)
    d["aperture"] = orNull(e.aperture)
    d["lens"] = orNull(e.lensModel)
    d["film"] = orNull(e.filmSimulation)
    d["sequenceNumber"] = orNull(e.sequenceNumber)
    return d
}

private func printExifJSON(_ obj: Any) {
    if let dd = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
       let s = String(data: dd, encoding: .utf8) { print(s) }
}

private func runAutoEnhance(_ args: [String]) -> Int32 {
    let jsonMode = args.contains("--json")
    let paths = args.filter { !$0.hasPrefix("--") }
    guard let first = paths.first else {
        fputs("Verwendung: iphoto-cli autoenhance <datei|ordner> [--json]\n", stderr)
        return 1
    }
    let input = URL(fileURLWithPath: first)
    guard FileManager.default.fileExists(atPath: input.path) else {
        fputs("Fehler: '\(first)' nicht gefunden\n", stderr)
        return 1
    }
    let urls = collectImageURLs(at: input)
    guard !urls.isEmpty else {
        fputs("Fehler: Keine Bilddateien gefunden in '\(first)'\n", stderr)
        return 1
    }
    var rows: [[String: Any]] = []
    var failed = 0
    for url in urls {
        guard let cg = try? decodeOffMain(url: url) else {
            fputs("Warnung: '\(url.lastPathComponent)' nicht lesbar\n", stderr)
            failed += 1
            continue
        }
        let l = ImageAutoEnhancer.analyzeLight(cg)
        let c = ImageAutoEnhancer.analyzeColor(cg)
        rows.append(["path": url.path, "exposure": l.exposure, "brightness": l.brightness,
                     "contrast": l.contrast, "saturation": c.saturation, "vibrance": c.vibrance])
    }
    if jsonMode {
        if let d = try? JSONSerialization.data(withJSONObject: rows, options: [.prettyPrinted, .sortedKeys]),
           let str = String(data: d, encoding: .utf8) { print(str) } else { print("[]") }
    } else {
        for r in rows {
            print(String(format: "%@  exposure=%+.2f contrast=%.2f saturation=%.2f vibrance=%.2f",
                         (r["path"] as? String ?? ""), r["exposure"] as? Double ?? 0,
                         r["contrast"] as? Double ?? 1, r["saturation"] as? Double ?? 1,
                         r["vibrance"] as? Double ?? 0))
        }
    }
    return rows.isEmpty ? 1 : 0
}

private func runExif(_ args: [String]) -> Int32 {
    let jsonMode = args.contains("--json")
    let sub = args.first ?? ""
    let rest = Array(args.dropFirst()).filter { $0 != "--json" }

    switch sub {
    case "get":
        guard let path = rest.first, !path.hasPrefix("--") else {
            fputs("Verwendung: iphoto-cli exif get <bildpfad> [--json]\n", stderr); return 1
        }
        let catalog = CatalogStore(dbPath: envDBPath())
        guard let e = catalog.exif(forPath: path) else {
            fputs("Fehler: Bild nicht im Katalog: \(path)\n", stderr); return 1
        }
        if jsonMode { printExifJSON(exifDict(path: path, e)) }
        else {
            func f<T>(_ v: T?) -> String { if let v = v { return "\(v)" } else { return "—" } }
            print("Pfad:        \(path)")
            print("Brennweite:  \(f(e.focalLength))")
            print("ISO:         \(f(e.iso))")
            print("Blende:      \(f(e.aperture))")
            print("Objektiv:    \(f(e.lensModel))")
            print("Filmsim.:    \(f(e.filmSimulation))")
            print("HDR:         \(e.hdr)")
            print("Sequenz:     \(f(e.sequenceNumber))")
            print("Bracketing:  \(e.autoBracketing)")
        }
        return 0

    case "set":
        guard let path = rest.first, !path.hasPrefix("--") else {
            fputs("Verwendung: iphoto-cli exif set <bildpfad> [--iso N] [--focal MM] [--aperture F] [--lens NAME] [--film NAME] [--hdr true|false] [--json]\n", stderr)
            return 1
        }
        let opts = Array(rest.dropFirst())
        guard !opts.isEmpty else {
            fputs("Fehler: Mindestens ein Feld angeben (--iso, --focal, --aperture, --lens, --film, --hdr)\n", stderr)
            return 1
        }
        let catalog = CatalogStore(dbPath: envDBPath())
        if catalog.image(forPath: path) == nil {
            guard FileManager.default.fileExists(atPath: path) else {
                fputs("Fehler: Bild weder im Katalog noch auf der Festplatte: \(path)\n", stderr); return 1
            }
            catalog.upsertImage(path: path, filename: URL(fileURLWithPath: path).lastPathComponent,
                                isRAW: ImageDocument.rawExtensions.contains(URL(fileURLWithPath: path).pathExtension.lowercased()))
        }
        let cur = catalog.exif(forPath: path)
        var focal = cur?.focalLength, iso = cur?.iso, ap = cur?.aperture
        var lens = cur?.lensModel, film = cur?.filmSimulation, hdr = cur?.hdr ?? false
        var i = 0
        while i < opts.count {
            let key = opts[i]
            guard i + 1 < opts.count else {
                fputs("Fehler: Wert fehlt für \(key)\n", stderr); return 1
            }
            let val = opts[i + 1]
            switch key {
            case "--iso":
                guard let n = Int(val), n > 0 else { fputs("Fehler: Ungültiger ISO-Wert '\(val)'\n", stderr); return 1 }
                iso = n
            case "--focal":
                guard let v = Double(val), v > 0 else { fputs("Fehler: Ungültige Brennweite '\(val)'\n", stderr); return 1 }
                focal = v
            case "--aperture":
                guard let v = Double(val), v > 0 else { fputs("Fehler: Ungültige Blende '\(val)'\n", stderr); return 1 }
                ap = v
            case "--lens": lens = val.isEmpty ? nil : val
            case "--film": film = val.isEmpty ? nil : val
            case "--hdr":
                switch val.lowercased() {
                case "true", "1", "yes": hdr = true
                case "false", "0", "no": hdr = false
                default: fputs("Fehler: --hdr erwartet true|false (angegeben: \(val))\n", stderr); return 1
                }
            default:
                fputs("Fehler: Unbekannte Option '\(key)'\n", stderr); return 1
            }
            i += 2
        }
        catalog.upsertExif(path: path, focalLength: focal, iso: iso, aperture: ap, lensModel: lens,
                           hdr: hdr, filmSimulation: film, sequenceNumber: cur?.sequenceNumber,
                           autoBracketing: cur?.autoBracketing ?? false)
        guard let e = catalog.exif(forPath: path) else {
            fputs("Fehler: EXIF konnte nicht gespeichert werden: \(path)\n", stderr); return 1
        }
        if jsonMode {
            var d = exifDict(path: path, e); d["ok"] = true
            printExifJSON(d)
        } else {
            print("EXIF gespeichert: \(path)")
        }
        return 0

    case "films":
        let films = CatalogStore(dbPath: envDBPath()).allFilmSimulations()
        if jsonMode { printExifJSON(films) }
        else if films.isEmpty { print("(keine Filmsimulationen im Katalog)") }
        else { films.forEach { print($0) } }
        return 0

    case "stats":
        // Ausrüstungs-/Aufnahme-Statistik: Häufigkeiten je EXIF-Feld per GROUP BY.
        let fieldMap: [(key: String, column: String, label: String)] = [
            ("camera", "camera_model", "Kamera"), ("lens", "lens_model", "Objektiv"),
            ("focal", "focal_length", "Brennweite"), ("aperture", "aperture", "Blende"),
            ("iso", "iso", "ISO"), ("film", "film_simulation", "Filmsimulation")]
        var selected = fieldMap
        var limit = 0
        var i = 0
        while i < rest.count {
            let a = rest[i]
            switch a {
            case "--by":
                guard i + 1 < rest.count else { fputs("Fehler: --by braucht einen Wert\n", stderr); return 1 }
                let keys = rest[i + 1].lowercased().split(separator: ",").map { String($0) }
                let unknown = keys.filter { k in !fieldMap.contains { $0.key == k } }
                if keys.isEmpty || !unknown.isEmpty {
                    fputs("Fehler: Unbekanntes Feld '\(unknown.joined(separator: ","))' — erlaubt: \(fieldMap.map { $0.key }.joined(separator: ", "))\n", stderr)
                    return 1
                }
                selected = fieldMap.filter { keys.contains($0.key) }
                i += 2
            case "--limit":
                guard i + 1 < rest.count, let n = Int(rest[i + 1]), n > 0 else {
                    fputs("Fehler: --limit erwartet eine positive Zahl\n", stderr); return 1
                }
                limit = n; i += 2
            default:
                fputs("Fehler: Unbekannte Option '\(a)'\n", stderr)
                fputs("Verwendung: iphoto-cli exif stats [--by lens|iso|aperture|focal|film|camera] [--limit N] [--json]\n", stderr)
                return 1
            }
        }
        let catalog = CatalogStore(dbPath: envDBPath())
        let total = catalog.imageCount()
        // REAL-Spalten liefern "35.0" — ganzzahlige Werte ohne Nachkomma ausgeben.
        func tidy(_ v: String) -> String { v.hasSuffix(".0") ? String(v.dropLast(2)) : v }
        var results: [(key: String, label: String, rows: [(value: String, count: Int)], distinct: Int)] = []
        for f in selected {
            let all = catalog.exifDistribution(column: f.column).map { (value: tidy($0.value), count: $0.count) }
            results.append((key: f.key, label: f.label, rows: limit > 0 ? Array(all.prefix(limit)) : all, distinct: all.count))
        }
        if jsonMode {
            var fields: [String: Any] = [:]
            for r in results {
                fields[r.key] = ["distinct": r.distinct,
                                 "values": r.rows.map { ["value": $0.value, "count": $0.count] as [String: Any] }] as [String: Any]
            }
            printExifJSON(["images": total, "fields": fields] as [String: Any])
        } else {
            print("Bilder im Katalog: \(total)")
            for r in results {
                print("")
                print("\(r.label) (\(r.distinct) verschiedene):")
                if r.rows.isEmpty { print("  (keine Daten)"); continue }
                let width = r.rows.map { $0.value.count }.max() ?? 0
                for row in r.rows {
                    let pct = total > 0 ? Double(row.count) * 100 / Double(total) : 0
                    print("  \(row.value.padding(toLength: width, withPad: " ", startingAt: 0))  \(String(format: "%5d", row.count))  \(String(format: "%5.1f%%", pct))")
                }
            }
        }
        return 0

    default:
        fputs("Verwendung: iphoto-cli exif get|set|films|stats ... [--json]\n", stderr)
        return 1
    }
}

// MARK: - query (App-Suchsyntax: bewertung:5 typ:raw elo:>=1600 …)

private let queryRawExts: Set<String> = ["cr2","cr3","nef","nrw","arw","srf","sr2","dng","orf","rw2","raf","pef","srw","erf","kdc","dcr","raw","rwl","mrw","3fr","mef","iiq","x3f"]

private func queryDateParse(_ s: String) -> Date? {
    let fmt = DateFormatter()
    fmt.locale = Locale(identifier: "en_US_POSIX")
    fmt.timeZone = TimeZone(identifier: "UTC")
    if s.count == 4 { fmt.dateFormat = "yyyy";    return fmt.date(from: s) }
    if s.count == 7 { fmt.dateFormat = "yyyy-MM"; return fmt.date(from: s) }
    fmt.dateFormat = "yyyy-MM-dd"; return fmt.date(from: s)
}

/// Parst date_taken aus dem Katalog (EXIF "yyyy:MM:dd HH:mm:ss" oder ISO-ähnlich).
private func queryDateKey(_ raw: String?) -> Date {
    guard let raw = raw, !raw.isEmpty else { return Date.distantPast }
    let fmt = DateFormatter()
    fmt.locale = Locale(identifier: "en_US_POSIX")
    fmt.timeZone = TimeZone(identifier: "UTC")
    for f in ["yyyy:MM:dd HH:mm:ss", "yyyy-MM-dd HH:mm:ss", "yyyy-MM-dd'T'HH:mm:ss", "yyyy-MM-dd"] {
        fmt.dateFormat = f
        if let d = fmt.date(from: String(raw.prefix(f.replacingOccurrences(of: "'", with: "").count))) { return d }
    }
    return Date.distantPast
}

private let queryColorMap: [String: String] = ["rot": "red", "gelb": "yellow", "grün": "green", "gruen": "green", "blau": "blue"]

private func queryEloPredicate(_ val: String) -> ((Double) -> Bool)? {
    if val.hasPrefix(">="), let t = Double(val.dropFirst(2)) { return { $0 >= t } }
    if val.hasPrefix("<="), let t = Double(val.dropFirst(2)) { return { $0 <= t } }
    if val.hasPrefix(">"),  let t = Double(val.dropFirst(1)) { return { $0 >  t } }
    if val.hasPrefix("<"),  let t = Double(val.dropFirst(1)) { return { $0 <  t } }
    if let t = Double(val) { return { $0 >= t } }
    return nil
}

/// Validiert einen Filter-Wert; nil = gültig, sonst Fehlermeldung.
private func queryValidate(_ tok: SearchToken) -> String? {
    let val = tok.value.lowercased()
    switch tok.key {
    case "bewertung":
        guard let r = Int(val), (0...5).contains(r) else { return "bewertung:\(tok.value) — erwartet 0–5" }
    case "vor", "nach":
        guard queryDateParse(val) != nil else { return "\(tok.key):\(tok.value) — erwartet JJJJ, JJJJ-MM oder JJJJ-MM-TT" }
    case "markiert":
        guard ["pick", "reject", "ja", "nein"].contains(val) else { return "markiert:\(tok.value) — erwartet pick, reject, ja, nein" }
    case "unscharf":
        guard ["ja", "nein"].contains(val) else { return "unscharf:\(tok.value) — erwartet ja, nein" }
    case "elo":
        guard queryEloPredicate(val) != nil else { return "elo:\(tok.value) — erwartet z.B. >=1600, <1500, 1700" }
    case "farbe":
        guard queryColorMap[val] != nil else { return "farbe:\(tok.value) — erwartet rot, gelb, grün, blau" }
    default: break
    }
    return nil
}

private func printQueryJSON(_ obj: Any) {
    if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
       let s = String(data: d, encoding: .utf8) { print(s) }
}

private func runQuery(_ args: [String]) -> Int32 {
    let jsonMode = args.contains("--json")
    let sub = args.first ?? ""
    var rest = Array(args.dropFirst()).filter { $0 != "--json" }

    switch sub {
    case "filters":
        if jsonMode {
            printQueryJSON(FilterDefinition.all.map {
                ["key": $0.key, "label": $0.label, "hint": $0.hint, "suggestions": $0.valueSuggestions] as [String: Any]
            })
        } else {
            for f in FilterDefinition.all {
                print("\(f.key.padding(toLength: 10, withPad: " ", startingAt: 0)) \(f.label.padding(toLength: 16, withPad: " ", startingAt: 0)) \(f.hint)")
            }
        }
        return 0

    case "parse":
        let raw = rest.joined(separator: " ")
        guard !raw.trimmingCharacters(in: .whitespaces).isEmpty else {
            fputs("Verwendung: iphoto-cli query parse <suchtext> [--json]\n", stderr); return 1
        }
        let q = SearchQuery.parse(raw)
        let warnings = q.filters.compactMap { queryValidate($0) }
        if jsonMode {
            printQueryJSON([
                "raw": q.raw,
                "free_text": q.freeText,
                "filters": q.filters.map { ["key": $0.key, "value": $0.value] },
                "warnings": warnings,
            ] as [String: Any])
        } else {
            print("Freitext: \(q.freeText.isEmpty ? "—" : q.freeText)")
            if q.filters.isEmpty { print("Filter:   —") }
            for f in q.filters { print("Filter:   \(f.key) = \(f.value)") }
            for w in warnings { print("Warnung:  \(w)") }
        }
        return 0

    case "run":
        var blurT = 80.0
        if let bi = rest.firstIndex(of: "--blur-threshold") {
            guard bi + 1 < rest.count, let v = Double(rest[bi + 1]), v > 0 else {
                fputs("Fehler: --blur-threshold braucht eine positive Zahl\n", stderr); return 1
            }
            blurT = v
            rest.removeSubrange(bi...(bi + 1))
        }
        let includeTrashed = rest.contains("--include-trashed")
        rest.removeAll { $0 == "--include-trashed" }
        let raw = rest.joined(separator: " ")
        guard !raw.trimmingCharacters(in: .whitespaces).isEmpty else {
            fputs("Verwendung: iphoto-cli query run <suchtext> [--blur-threshold N] [--include-trashed] [--json]\n", stderr); return 1
        }
        let q = SearchQuery.parse(raw)
        let errors = q.filters.compactMap { queryValidate($0) }
        guard errors.isEmpty else {
            errors.forEach { fputs("Fehler: Ungültiger Filter \($0)\n", stderr) }
            return 1
        }

        let catalog = CatalogStore(dbPath: envDBPath())
        var result = catalog.allImages()
        if !includeTrashed {
            let trashed = catalog.trashedPaths()
            if !trashed.isEmpty { result = result.filter { !trashed.contains($0.path) } }
        }
        // Lookup-Tabellen nur laden, wenn ein Filter sie braucht (je ein Bulk-SELECT, kein N+1).
        let keys = Set(q.filters.map { $0.key })
        let needRatings = keys.contains("bewertung") || keys.contains("markiert") || keys.contains("farbe")
        let ratings: [String: (rating: Int, flag: String, colorLabel: String)] = needRatings ? catalog.allRatings() : [:]
        let elos: [String: (elo: Double, matches: Int)] = keys.contains("elo") ? catalog.allElos() : [:]
        let motifs: [String: [String]] = keys.contains("motiv")
            ? Dictionary(catalog.allMotifs().map { ($0.path, $0.tags) }, uniquingKeysWith: { a, _ in a }) : [:]
        let quality: [String: QualityRecord] = keys.contains("unscharf") ? catalog.allQualityRecords() : [:]

        if !q.freeText.isEmpty {
            let t = q.freeText.lowercased()
            result = result.filter { img in
                img.filename.lowercased().contains(t)
                || (img.cameraModel?.lowercased().contains(t) ?? false)
                || (img.cameraMake?.lowercased().contains(t) ?? false)
            }
        }

        for f in q.filters {
            let val = f.value.lowercased()
            switch f.key {
            case "bewertung":
                let r = Int(val)!
                result = result.filter { (ratings[$0.path]?.rating ?? 0) == r }
            case "typ":
                if val == "raw" {
                    result = result.filter { $0.isRAW || queryRawExts.contains(($0.path as NSString).pathExtension.lowercased()) }
                } else {
                    let alt: Set<String> = val == "jpg" ? ["jpg", "jpeg"] : (val == "tiff" ? ["tif", "tiff"] : [val])
                    result = result.filter { alt.contains(($0.path as NSString).pathExtension.lowercased()) }
                }
            case "vor":
                let d = queryDateParse(val)!
                result = result.filter { queryDateKey($0.dateTaken) < d }
            case "nach":
                let d = queryDateParse(val)!
                result = result.filter { queryDateKey($0.dateTaken) > d }
            case "kamera":
                result = result.filter {
                    ($0.cameraModel?.lowercased().contains(val) ?? false) || ($0.cameraMake?.lowercased().contains(val) ?? false)
                }
            case "album":
                let ids = catalog.allAlbums().filter { $0.name.lowercased().contains(val) }.map { $0.id }
                var paths = Set<String>()
                for id in ids { paths.formUnion(catalog.images(inAlbum: id)) }
                result = result.filter { paths.contains($0.path) }
            case "markiert":
                result = result.filter {
                    let flag = ratings[$0.path]?.flag ?? "none"
                    switch val {
                    case "pick":   return flag == "pick"
                    case "reject": return flag == "reject"
                    case "ja":     return flag != "none"
                    default:       return flag == "none"
                    }
                }
            case "unscharf":
                let blurry: (String) -> Bool = { p in
                    guard let r = quality[p], !r.blurOverride, let s = r.blurScore else { return false }
                    return s < blurT
                }
                result = result.filter { val == "ja" ? blurry($0.path) : !blurry($0.path) }
            case "motiv":
                result = result.filter { img in motifs[img.path]?.contains { $0.lowercased().contains(val) } ?? false }
            case "elo":
                let pred = queryEloPredicate(val)!
                result = result.filter { pred(elos[$0.path]?.elo ?? EloRating.initial) }
            case "farbe":
                let c = queryColorMap[val]!
                result = result.filter { ratings[$0.path]?.colorLabel == c }
            default: break
            }
        }
        return printCatalogImages(result, jsonMode: jsonMode)

    default:
        fputs("Verwendung: iphoto-cli query filters|parse|run [--json]\n", stderr)
        return 1
    }
}

// MARK: - bookmarks (Security-Scoped-Bookmarks in bookmarks.json verwalten)

private func bookmarksFileURL() -> URL {
    libraryFileURL("bookmarks.json", override: "IPHOTO_BOOKMARKS_FILE")
}

/// Lädt bookmarks.json im selben Format wie `BookmarkStore` ([absoluteString: Data]).
/// nil = Datei existiert, ist aber nicht dekodierbar; leeres Dict = Datei fehlt.
private func loadBookmarksFile(_ url: URL) -> [String: Data]? {
    guard FileManager.default.fileExists(atPath: url.path) else { return [:] }
    guard let data = try? Data(contentsOf: url),
          let decoded = try? JSONDecoder().decode([String: Data].self, from: data) else { return nil }
    return decoded
}

private func saveBookmarksFile(_ dict: [String: Data], to url: URL) -> Bool {
    guard let data = try? JSONEncoder().encode(dict) else { return false }
    try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    return (try? data.write(to: url, options: .atomic)) != nil
}

/// Status eines Bookmark-Eintrags: ok, missing (Datei fehlt), offline (Volume nicht gemountet), invalid (kein file://-Key).
private func bookmarkStatus(key: String) -> (path: String?, status: String) {
    guard let u = URL(string: key), u.isFileURL else { return (nil, "invalid") }
    let path = u.path
    if FileManager.default.fileExists(atPath: path) { return (path, "ok") }
    // Externe Volumes: nicht gemountet ≠ gelöscht — solche Einträge nie automatisch entfernen.
    let comps = (path as NSString).pathComponents
    if comps.count >= 3, comps[1] == "Volumes" {
        let volRoot = "/Volumes/" + comps[2]
        if !FileManager.default.fileExists(atPath: volRoot) { return (path, "offline") }
    }
    return (path, "missing")
}

private func runBookmarks(_ args: [String]) -> Int32 {
    let sub = args.first ?? ""
    let jsonMode = args.contains("--json")
    let fileURL = bookmarksFileURL()
    let positional = args.dropFirst().filter { !$0.hasPrefix("-") }
    let flags = args.dropFirst().filter { $0.hasPrefix("-") }

    func checkFlags(_ allowed: [String]) -> Bool {
        for f in flags where !allowed.contains(f) {
            fputs("Fehler: Unbekannte Option: \(f)\n", stderr); return false
        }
        return true
    }
    func load() -> [String: Data]? {
        guard let d = loadBookmarksFile(fileURL) else {
            fputs("Fehler: bookmarks.json nicht lesbar: \(fileURL.path)\n", stderr); return nil
        }
        return d
    }

    switch sub {
    case "path":
        guard checkFlags(["--json"]) else { return 1 }
        if jsonMode { printBugReportJSON(["path": fileURL.path]) } else { print(fileURL.path) }
        return 0

    case "list":
        guard checkFlags(["--json", "--missing"]) else { return 1 }
        guard let dict = load() else { return 1 }
        let onlyBroken = args.contains("--missing")
        var rows: [[String: Any]] = []
        for key in dict.keys.sorted() {
            let st = bookmarkStatus(key: key)
            if onlyBroken && st.status == "ok" { continue }
            rows.append(["key": key, "path": st.path.map { $0 as Any } ?? NSNull(), "status": st.status,
                         "bytes": dict[key]?.count ?? 0])
        }
        if jsonMode {
            printBugReportJSON(rows)
        } else if rows.isEmpty {
            print(onlyBroken ? "(keine verwaisten Bookmarks)" : "(keine Bookmarks)")
        } else {
            for r in rows {
                let label = (r["path"] as? String) ?? (r["key"] as? String ?? "")
                print("[\(r["status"] as? String ?? "")] \(label)")
            }
        }
        return 0

    case "stats":
        guard checkFlags(["--json"]) else { return 1 }
        guard let dict = load() else { return 1 }
        var counts: [String: Int] = ["ok": 0, "missing": 0, "offline": 0, "invalid": 0]
        var totalBytes = 0
        for (key, data) in dict {
            counts[bookmarkStatus(key: key).status, default: 0] += 1
            totalBytes += data.count
        }
        let attrs = try? FileManager.default.attributesOfItem(atPath: fileURL.path)
        let fileSize = (attrs?[.size] as? NSNumber)?.intValue ?? 0
        if jsonMode {
            printBugReportJSON(["total": dict.count, "ok": counts["ok"]!, "missing": counts["missing"]!,
                                "offline": counts["offline"]!, "invalid": counts["invalid"]!,
                                "bookmark_bytes": totalBytes, "file_bytes": fileSize, "path": fileURL.path] as [String: Any])
        } else {
            print("Bookmarks gesamt: \(dict.count)")
            print("  ok:       \(counts["ok"]!)")
            print("  fehlend:  \(counts["missing"]!)")
            print("  offline:  \(counts["offline"]!)")
            print("  ungültig: \(counts["invalid"]!)")
            print(String(format: "Dateigröße: %.1f KB", Double(fileSize) / 1024))
        }
        return 0

    case "remove":
        guard checkFlags(["--json"]) else { return 1 }
        guard !positional.isEmpty else {
            fputs("Verwendung: iphoto-cli bookmarks remove <pfad|file-url> [...] [--json]\n", stderr); return 1
        }
        guard var dict = load() else { return 1 }
        var removed: [String] = []
        var notFound: [String] = []
        for p in positional {
            // Pfad oder file://-URL akzeptieren; Key ist url.absoluteString wie im BookmarkStore.
            let key: String
            if p.hasPrefix("file://") { key = p }
            else { key = URL(fileURLWithPath: (p as NSString).expandingTildeInPath).absoluteString }
            if dict.removeValue(forKey: key) != nil { removed.append(key) }
            else if dict.removeValue(forKey: key + "/") != nil { removed.append(key + "/") }
            else { notFound.append(p) }
        }
        if !removed.isEmpty, !saveBookmarksFile(dict, to: fileURL) {
            fputs("Fehler: bookmarks.json konnte nicht geschrieben werden\n", stderr); return 1
        }
        if jsonMode {
            printBugReportJSON(["ok": notFound.isEmpty, "removed": removed, "not_found": notFound] as [String: Any])
        } else {
            for r in removed { print("Entfernt: \(r)") }
            for n in notFound { fputs("Nicht gefunden: \(n)\n", stderr) }
        }
        return notFound.isEmpty ? 0 : 1

    case "prune":
        guard checkFlags(["--json", "--dry-run"]) else { return 1 }
        guard var dict = load() else { return 1 }
        let dryRun = args.contains("--dry-run")
        var pruned: [String] = []
        var offline = 0
        for key in dict.keys.sorted() {
            switch bookmarkStatus(key: key).status {
            case "missing", "invalid": pruned.append(key)
            case "offline": offline += 1
            default: break
            }
        }
        if !dryRun && !pruned.isEmpty {
            for k in pruned { dict.removeValue(forKey: k) }
            guard saveBookmarksFile(dict, to: fileURL) else {
                fputs("Fehler: bookmarks.json konnte nicht geschrieben werden\n", stderr); return 1
            }
        }
        if jsonMode {
            printBugReportJSON(["dry_run": dryRun, "pruned": pruned.count, "kept": dict.count - (dryRun ? pruned.count : 0),
                                "offline_kept": offline, "keys": pruned] as [String: Any])
        } else {
            for k in pruned { print("\(dryRun ? "Würde entfernen" : "Entfernt"): \(k)") }
            print("\(pruned.count) verwaiste Bookmarks \(dryRun ? "gefunden" : "entfernt"); \(offline) offline (behalten)")
        }
        return 0

    default:
        fputs("""
        Verwendung:
          iphoto-cli bookmarks path [--json]
          iphoto-cli bookmarks list [--missing] [--json]
          iphoto-cli bookmarks stats [--json]
          iphoto-cli bookmarks remove <pfad|file-url> [...] [--json]
          iphoto-cli bookmarks prune [--dry-run] [--json]

        """, stderr)
        return 1
    }
}

// MARK: - bugreport (CrashReporter-Berichte in ~/Documents/bugreports verwalten)

private func bugReportDir() -> URL {
    if let override = ProcessInfo.processInfo.environment["IPHOTO_BUGREPORT_DIR"], !override.isEmpty {
        return URL(fileURLWithPath: (override as NSString).expandingTildeInPath, isDirectory: true)
    }
    return FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent("Documents/bugreports", isDirectory: true)
}

private struct BugReportEntry {
    let name: String
    let url: URL
    let fixed: Bool
    let size: Int64
    let modified: Date?
}

private func bugReportEntries(in dir: URL, fixed: Bool) -> [BugReportEntry] {
    let fm = FileManager.default
    let keys: [URLResourceKey] = [.isRegularFileKey, .fileSizeKey, .contentModificationDateKey]
    guard let urls = try? fm.contentsOfDirectory(at: dir, includingPropertiesForKeys: keys,
                                                 options: [.skipsHiddenFiles]) else { return [] }
    var out: [BugReportEntry] = []
    for u in urls {
        guard let v = try? u.resourceValues(forKeys: Set(keys)), v.isRegularFile == true else { continue }
        out.append(BugReportEntry(name: u.lastPathComponent, url: u, fixed: fixed,
                                  size: Int64(v.fileSize ?? 0), modified: v.contentModificationDate))
    }
    // Dateinamen enthalten den Zeitstempel (iPhoto_Crash_yyyy-MM-dd_HHmmss) → neueste zuerst
    return out.sorted { $0.name > $1.name }
}

private func bugReportJSON(_ e: BugReportEntry) -> [String: Any] {
    var obj: [String: Any] = ["name": e.name, "path": e.url.path, "fixed": e.fixed, "size": e.size]
    if let m = e.modified { obj["modified"] = CLIDate.iso8601.string(from: m) }
    return obj
}

private func printBugReportJSON(_ obj: Any) {
    if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
       let s = String(data: d, encoding: .utf8) { print(s) }
}

/// Nur reine Dateinamen zulassen — kein Pfad-Traversal aus dem Bugreport-Ordner heraus.
private func validBugReportName(_ name: String) -> Bool {
    !name.isEmpty && !name.contains("/") && name != "." && name != ".." && !name.hasPrefix(".")
}

private func runBugReport(_ args: [String]) -> Int32 {
    let sub = args.first ?? ""
    let jsonMode = args.contains("--json")
    let fm = FileManager.default
    let openDir = bugReportDir()
    let fixedDir = openDir.appendingPathComponent("fixed", isDirectory: true)
    let positional = args.dropFirst().filter { !$0.hasPrefix("-") }

    switch sub {
    case "path":
        if jsonMode { printBugReportJSON(["path": openDir.path, "fixed_path": fixedDir.path]) }
        else { print(openDir.path) }
        return 0

    case "list":
        for a in args.dropFirst() where a.hasPrefix("-") && !["--json", "--fixed", "--all"].contains(a) {
            fputs("Fehler: Unbekannte Option: \(a)\n", stderr); return 1
        }
        let showFixed = args.contains("--fixed")
        let showAll = args.contains("--all")
        var entries: [BugReportEntry] = []
        if !showFixed || showAll { entries += bugReportEntries(in: openDir, fixed: false) }
        if showFixed || showAll { entries += bugReportEntries(in: fixedDir, fixed: true) }
        if jsonMode {
            printBugReportJSON(entries.map(bugReportJSON))
        } else if entries.isEmpty {
            print(showFixed && !showAll ? "(keine behobenen Bugreports)" : "(keine offenen Bugreports)")
        } else {
            for e in entries {
                let kb = String(format: "%.1f KB", Double(e.size) / 1024)
                print("\(e.fixed ? "[behoben] " : "")\(e.name)  \(kb)")
            }
        }
        return 0

    case "show":
        guard let name = positional.first else {
            fputs("Verwendung: iphoto-cli bugreport show <name> [--json]\n", stderr); return 1
        }
        guard validBugReportName(name) else {
            fputs("Fehler: Ungültiger Bugreport-Name: \(name)\n", stderr); return 1
        }
        let candidates: [(URL, Bool)] = [(openDir.appendingPathComponent(name), false),
                                         (fixedDir.appendingPathComponent(name), true)]
        guard let hit = candidates.first(where: { fm.fileExists(atPath: $0.0.path) }) else {
            fputs("Fehler: Bugreport nicht gefunden: \(name)\n", stderr); return 1
        }
        let url = hit.0
        let isFixed = hit.1
        guard let content = try? String(contentsOf: url, encoding: .utf8) else {
            fputs("Fehler: Bugreport nicht lesbar: \(url.path)\n", stderr); return 1
        }
        if jsonMode {
            printBugReportJSON(["name": name, "path": url.path, "fixed": isFixed, "content": content])
        } else {
            print(content)
        }
        return 0

    case "fix", "reopen":
        let fixing = sub == "fix"
        guard !positional.isEmpty else {
            fputs("Verwendung: iphoto-cli bugreport \(sub) <name> [<name>...] [--json]\n", stderr); return 1
        }
        let src = fixing ? openDir : fixedDir
        let dst = fixing ? fixedDir : openDir
        var moved: [String] = []
        var errors: [String] = []
        for name in positional {
            guard validBugReportName(name) else { errors.append("\(name): ungültiger Name"); continue }
            let from = src.appendingPathComponent(name)
            let to = dst.appendingPathComponent(name)
            guard fm.fileExists(atPath: from.path) else {
                errors.append("\(name): nicht gefunden in \(src.path)"); continue
            }
            if fm.fileExists(atPath: to.path) {
                errors.append("\(name): existiert bereits in \(dst.path)"); continue
            }
            do {
                try fm.createDirectory(at: dst, withIntermediateDirectories: true)
                try fm.moveItem(at: from, to: to)
                moved.append(name)
            } catch {
                errors.append("\(name): \(error.localizedDescription)")
            }
        }
        if jsonMode {
            printBugReportJSON(["action": sub, "moved": moved, "errors": errors,
                                "ok": errors.isEmpty, "destination": dst.path])
        } else {
            let verb = fixing ? "als behoben markiert" : "wieder geöffnet"
            for n in moved { print("\(n) \(verb)") }
        }
        for e in errors { fputs("Fehler: \(e)\n", stderr) }
        return errors.isEmpty ? 0 : 1

    default:
        fputs("Verwendung: iphoto-cli bugreport list [--fixed|--all]|show <name>|fix <name>...|reopen <name>...|path [--json]\n", stderr)
        return 1
    }
}

// MARK: - gear (Kamera-/Objektiv-/Belichtungsstatistik aus dem Katalog)

/// Zahl ohne überflüssige Nachkommastellen: 35.0 → "35", 2.8 → "2.8".
private func gearNumberLabel(_ v: Double) -> String {
    if v == v.rounded() && abs(v) < 1e9 { return String(Int(v)) }
    return String(format: "%.1f", v)
}

/// "Canon" + "Canon EOS R5" wird zu "Canon EOS R5"; nil, wenn beides fehlt.
private func cameraDisplayName(make: String?, model: String?) -> String? {
    let make = make?.trimmingCharacters(in: .whitespaces) ?? ""
    let model = model?.trimmingCharacters(in: .whitespaces) ?? ""
    if model.isEmpty { return make.isEmpty ? nil : make }
    if make.isEmpty || model.lowercased().hasPrefix(make.lowercased()) { return model }
    return "\(make) \(model)"
}

private func runGear(_ args: [String]) -> Int32 {
    let usage = "Verwendung: iphoto-cli gear summary|cameras|lenses|focal|iso|aperture [--limit N] [--json]\n"
    let jsonMode = args.contains("--json")
    let sub = args.first ?? "summary"
    let valid: Set<String> = ["summary", "cameras", "lenses", "focal", "iso", "aperture"]
    guard valid.contains(sub) else {
        fputs("Fehler: Unbekannter gear-Befehl '\(sub)'\n", stderr); fputs(usage, stderr); return 1
    }

    // Optionen parsen
    var limit: Int? = nil
    let opts = Array(args.dropFirst())
    var i = 0
    while i < opts.count {
        let key = opts[i]
        switch key {
        case "--json": i += 1
        case "--limit":
            guard i + 1 < opts.count, let n = Int(opts[i + 1]), n > 0 else {
                fputs("Fehler: --limit erwartet eine positive Ganzzahl\n", stderr); return 1
            }
            limit = n; i += 2
        default:
            fputs("Fehler: Unbekannte Option '\(key)'\n", stderr); fputs(usage, stderr); return 1
        }
    }

    let catalog = CatalogStore(dbPath: envDBPath())
    // Ein einziger SELECT für die Bilder; EXIF kommt aus dem beim Öffnen geladenen
    // In-Memory-Cache (kein SQLite-Query pro Bild).
    let images = catalog.allImages()
    let unknown = "(unbekannt)"

    var cameras: [String: Int] = [:]
    var lenses: [String: Int] = [:]
    var focal: [Double: Int] = [:]
    var iso: [Int: Int] = [:]
    var aperture: [Double: Int] = [:]
    var withExif = 0
    for img in images {
        let cam = cameraDisplayName(make: img.cameraMake, model: img.cameraModel) ?? unknown
        cameras[cam, default: 0] += 1

        guard let e = catalog.exif(forPath: img.path) else {
            lenses[unknown, default: 0] += 1
            continue
        }
        if e.focalLength != nil || e.iso != nil || e.aperture != nil || e.lensModel != nil { withExif += 1 }
        let lens = e.lensModel?.trimmingCharacters(in: .whitespaces) ?? ""
        lenses[lens.isEmpty ? unknown : lens, default: 0] += 1
        if let f = e.focalLength, f > 0 { focal[(f * 10).rounded() / 10, default: 0] += 1 }
        if let n = e.iso, n > 0 { iso[n, default: 0] += 1 }
        if let a = e.aperture, a > 0 { aperture[(a * 10).rounded() / 10, default: 0] += 1 }
    }

    /// Nach Anzahl absteigend, bei Gleichstand alphabetisch; "(unbekannt)" immer zuletzt.
    func ranked(_ d: [String: Int]) -> [(name: String, count: Int)] {
        let sorted = d.map { (name: $0.key, count: $0.value) }.sorted {
            if ($0.name == unknown) != ($1.name == unknown) { return $1.name == unknown }
            return $0.count != $1.count ? $0.count > $1.count : $0.name < $1.name
        }
        if let l = limit { return Array(sorted.prefix(l)) }
        return sorted
    }
    func histogram<K: Comparable & Hashable>(_ d: [K: Int], label: (K) -> String, value: (K) -> Any) -> [[String: Any]] {
        var rows = d.keys.sorted().map { k -> [String: Any] in ["value": value(k), "label": label(k), "count": d[k] ?? 0] }
        if let l = limit {
            // Bei Limit die häufigsten Werte behalten, Ausgabe bleibt aufsteigend sortiert.
            let top = Set(d.sorted { $0.value != $1.value ? $0.value > $1.value : $0.key < $1.key }
                           .prefix(l).map { label($0.key) })
            rows = rows.filter { top.contains($0["label"] as? String ?? "") }
        }
        return rows
    }
    func median<K: Comparable & Hashable>(_ d: [K: Int]) -> K? {
        let total = d.values.reduce(0, +)
        guard total > 0 else { return nil }
        var acc = 0
        for k in d.keys.sorted() {
            acc += d[k] ?? 0
            if acc * 2 >= total { return k }
        }
        return nil
    }
    func printRows(_ rows: [[String: Any]], unit: String) {
        if rows.isEmpty { print("(keine Daten im Katalog)"); return }
        let maxCount = rows.compactMap { $0["count"] as? Int }.max() ?? 1
        for r in rows {
            let c = r["count"] as? Int ?? 0
            let bar = String(repeating: "█", count: max(1, c * 30 / max(1, maxCount)))
            let lbl = (r["label"] as? String ?? "") + unit
            let num = String(c)
            let numPadded = String(repeating: " ", count: max(0, 6 - num.count)) + num
            print(lbl.padding(toLength: 12, withPad: " ", startingAt: 0) + " " + numPadded + "  " + bar)
        }
    }

    switch sub {
    case "cameras", "lenses":
        let rows = ranked(sub == "cameras" ? cameras : lenses)
        let key = sub == "cameras" ? "camera" : "lens"
        if jsonMode {
            printExifJSON(rows.map { [key: $0.name, "count": $0.count] as [String: Any] })
        } else if rows.isEmpty {
            print("(keine Bilder im Katalog)")
        } else {
            let width = min(40, max(10, rows.map { $0.name.count }.max() ?? 10))
            for r in rows { print("\(r.name.padding(toLength: width, withPad: " ", startingAt: 0))  \(r.count)") }
        }
        return 0

    case "focal":
        let rows = histogram(focal, label: gearNumberLabel, value: { $0 as Any })
        if jsonMode { printExifJSON(rows) } else { printRows(rows, unit: " mm") }
        return 0

    case "iso":
        let rows = histogram(iso, label: { String($0) }, value: { $0 as Any })
        if jsonMode { printExifJSON(rows) } else { printRows(rows, unit: "") }
        return 0

    case "aperture":
        let rows = histogram(aperture, label: { "f/" + gearNumberLabel($0) }, value: { $0 as Any })
        if jsonMode { printExifJSON(rows) } else { printRows(rows, unit: "") }
        return 0

    default: // summary
        func orNull(_ v: Any?) -> Any { v ?? NSNull() }
        let topCam = ranked(cameras).first { $0.name != unknown }
        let topLens = ranked(lenses).first { $0.name != unknown }
        let obj: [String: Any] = [
            "images": images.count,
            "with_exif": withExif,
            "cameras": cameras.keys.filter { $0 != unknown }.count,
            "lenses": lenses.keys.filter { $0 != unknown }.count,
            "top_camera": orNull(topCam?.name),
            "top_lens": orNull(topLens?.name),
            "focal_min": orNull(focal.keys.min()), "focal_max": orNull(focal.keys.max()),
            "focal_median": orNull(median(focal)),
            "iso_min": orNull(iso.keys.min()), "iso_max": orNull(iso.keys.max()),
            "iso_median": orNull(median(iso)),
            "aperture_min": orNull(aperture.keys.min()), "aperture_max": orNull(aperture.keys.max()),
            "aperture_median": orNull(median(aperture))
        ]
        if jsonMode { printExifJSON(obj); return 0 }
        func range<T>(_ lo: T?, _ hi: T?, _ med: T?, _ fmt: (T) -> String) -> String {
            guard let lo = lo, let hi = hi else { return "—" }
            let m = med.map { " (Median \(fmt($0)))" } ?? ""
            return "\(fmt(lo)) – \(fmt(hi))\(m)"
        }
        print("Bilder:        \(images.count)")
        print("Mit EXIF:      \(withExif)")
        let camCount = cameras.keys.filter { $0 != unknown }.count
        let lensCount = lenses.keys.filter { $0 != unknown }.count
        var camLine = "Kameras:       \(camCount)"
        if let t = topCam { camLine += "  (meist: \(t.name), \(t.count)×)" }
        var lensLine = "Objektive:     \(lensCount)"
        if let t = topLens { lensLine += "  (meist: \(t.name), \(t.count)×)" }
        print(camLine)
        print(lensLine)
        let focalLine = range(focal.keys.min(), focal.keys.max(), median(focal), { (v: Double) -> String in gearNumberLabel(v) + " mm" })
        let isoLine = range(iso.keys.min(), iso.keys.max(), median(iso), { (v: Int) -> String in String(v) })
        let apLine = range(aperture.keys.min(), aperture.keys.max(), median(aperture), { (v: Double) -> String in "f/" + gearNumberLabel(v) })
        print("Brennweite:    \(focalLine)")
        print("ISO:           \(isoLine)")
        print("Blende:        \(apLine)")
        return 0
    }
}

// MARK: - perf (SWITCH-Latenzmetriken aus iPhoto.log)

/// Pfad des App-Logs. Überschreibbar per IPHOTO_LOG_FILE (Tests). Bewusst NICHT über
/// Log.shared — dessen init() schreibt einen Session-Marker in die Datei.
private func perfLogPath() -> String {
    if let override = ProcessInfo.processInfo.environment["IPHOTO_LOG_FILE"], !override.isEmpty {
        return (override as NSString).expandingTildeInPath
    }
    let dir = FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask)[0]
    return dir.appendingPathComponent("Logs/iPhoto/iPhoto.log").path
}

private struct PerfSwitchSample {
    let timestamp: String
    let label: String
    let ms: Double
    let file: String
}

/// Parst `SWITCH <label> <ms> ms: <datei>`-Zeilen (ImageLoadingOrchestrator).
/// Ein einziger Durchlauf über den Text, schneller Substring-Vorfilter pro Zeile.
private func parsePerfSwitchLines(_ text: String, lastSessionOnly: Bool) -> [PerfSwitchSample] {
    var body = Substring(text)
    if lastSessionOnly, let r = text.range(of: "###SESSION_START###", options: .backwards) {
        body = text[r.upperBound...]
    }
    var out: [PerfSwitchSample] = []
    for line in body.split(separator: "\n", omittingEmptySubsequences: true) {
        guard let r = line.range(of: "SWITCH ") else { continue }
        let rest = line[r.upperBound...]
        let parts = rest.split(separator: " ", maxSplits: 3, omittingEmptySubsequences: true)
        guard parts.count >= 3, parts[2].hasPrefix("ms"), let ms = Double(parts[1]), ms >= 0 else { continue }
        var ts = ""
        if line.hasPrefix("["), let close = line.firstIndex(of: "]") {
            ts = String(line[line.index(after: line.startIndex)..<close])
        }
        let file = parts.count > 3 ? String(parts[3]) : ""
        out.append(PerfSwitchSample(timestamp: ts, label: String(parts[0]), ms: ms, file: file))
    }
    return out
}

/// Nearest-Rank-Perzentil auf bereits sortiertem Array.
private func perfPercentile(_ sorted: [Double], _ p: Double) -> Double {
    guard !sorted.isEmpty else { return 0 }
    let rank = Int((p / 100.0 * Double(sorted.count)).rounded(.up))
    return sorted[max(0, min(sorted.count - 1, rank - 1))]
}

private func runPerf(_ args: [String]) -> Int32 {
    let usage = """
    Verwendung: iphoto-cli perf path [--json]
                iphoto-cli perf switch [--log <datei>] [--last-session] [--label <tag>] [--slowest N] [--json]

    """
    let jsonMode = args.contains("--json")
    guard let sub = args.first else { fputs(usage, stderr); return 1 }

    func emit(_ obj: Any) {
        if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
           let s = String(data: d, encoding: .utf8) { print(s) }
    }
    func r1(_ v: Double) -> Double { (v * 10).rounded() / 10 }

    switch sub {
    case "path":
        guard args.dropFirst().allSatisfy({ $0 == "--json" }) else {
            fputs("Fehler: Unbekannte Option für 'perf path'\n", stderr); fputs(usage, stderr); return 1
        }
        let path = perfLogPath()
        let attrs = try? FileManager.default.attributesOfItem(atPath: path)
        let size = (attrs?[.size] as? NSNumber)?.intValue ?? 0
        if jsonMode {
            let obj: [String: Any] = ["path": path, "exists": attrs != nil, "size_bytes": size]
            emit(obj)
        } else {
            print(path + (attrs == nil ? "  (nicht vorhanden)" : "  (\(size) Bytes)"))
        }
        return 0

    case "switch":
        var logPath = perfLogPath()
        var lastSession = false
        var labelFilter: String? = nil
        var slowest = 0
        let opts = Array(args.dropFirst())
        var i = 0
        while i < opts.count {
            let key = opts[i]
            switch key {
            case "--json": i += 1
            case "--last-session": lastSession = true; i += 1
            case "--log":
                guard i + 1 < opts.count, !opts[i + 1].hasPrefix("--") else {
                    fputs("Fehler: --log erwartet einen Dateipfad\n", stderr); return 1
                }
                logPath = (opts[i + 1] as NSString).expandingTildeInPath; i += 2
            case "--label":
                guard i + 1 < opts.count, !opts[i + 1].hasPrefix("--") else {
                    fputs("Fehler: --label erwartet einen Tag (z.B. cache-hit)\n", stderr); return 1
                }
                labelFilter = opts[i + 1]; i += 2
            case "--slowest":
                guard i + 1 < opts.count, let n = Int(opts[i + 1]), n > 0 else {
                    fputs("Fehler: --slowest erwartet eine positive Ganzzahl\n", stderr); return 1
                }
                slowest = n; i += 2
            default:
                fputs("Fehler: Unbekannte Option '\(key)'\n", stderr); fputs(usage, stderr); return 1
            }
        }

        guard let data = FileManager.default.contents(atPath: logPath) else {
            fputs("Fehler: Log-Datei nicht gefunden: \(logPath)\n", stderr); return 1
        }
        let text = String(decoding: data, as: UTF8.self)
        var samples = parsePerfSwitchLines(text, lastSessionOnly: lastSession)
        if let lf = labelFilter { samples = samples.filter { $0.label == lf } }

        // Gruppieren nach Label (ein Durchlauf, Dictionary statt firstIndex-Suche).
        var byLabel: [String: [Double]] = [:]
        for s in samples { byLabel[s.label, default: []].append(s.ms) }
        let order = ["cache-hit", "thumbnail-hit", "preview-hit", "preview-decoded", "full-res", "full-res-decode"]
        let labels = byLabel.keys.sorted {
            let a = order.firstIndex(of: $0) ?? order.count, b = order.firstIndex(of: $1) ?? order.count
            return a != b ? a < b : $0 < $1
        }
        func stats(_ values: [Double]) -> [String: Any] {
            let v = values.sorted()
            let mean = v.isEmpty ? 0 : v.reduce(0, +) / Double(v.count)
            return ["count": v.count, "min_ms": r1(v.first ?? 0), "max_ms": r1(v.last ?? 0),
                    "mean_ms": r1(mean), "median_ms": r1(perfPercentile(v, 50)), "p95_ms": r1(perfPercentile(v, 95))]
        }
        var rows: [[String: Any]] = []
        for l in labels {
            var row = stats(byLabel[l] ?? [])
            row["label"] = l
            rows.append(row)
        }
        // "switches" = echte Bildwechsel; full-res-decode ist eine Decoder-Teilmessung.
        let switchValues = samples.filter { $0.label != "full-res-decode" }.map { $0.ms }
        let total = stats(switchValues)
        let slow = slowest > 0 ? Array(samples.sorted { $0.ms > $1.ms }.prefix(slowest)) : []

        if jsonMode {
            var obj: [String: Any] = ["log": logPath, "last_session": lastSession,
                                      "samples": samples.count, "labels": rows, "switches": total]
            if let lf = labelFilter { obj["label_filter"] = lf }
            if slowest > 0 {
                obj["slowest"] = slow.map { s -> [String: Any] in
                    ["label": s.label, "ms": r1(s.ms), "file": s.file, "timestamp": s.timestamp]
                }
            }
            emit(obj)
        } else {
            if samples.isEmpty { print("Keine SWITCH-Einträge in \(logPath)"); return 0 }
            print("SWITCH-Latenzen (\(samples.count) Messungen)\(lastSession ? " — letzte Session" : "")")
            func pad(_ s: String, _ n: Int) -> String { s.count >= n ? s : s + String(repeating: " ", count: n - s.count) }
            func lpad(_ s: String, _ n: Int) -> String { s.count >= n ? s : String(repeating: " ", count: n - s.count) + s }
            func fmt(_ v: Any?) -> String { String(format: "%.1f", (v as? Double) ?? 0) }
            print(pad("Label", 18) + lpad("n", 6) + lpad("median", 10) + lpad("p95", 10) + lpad("max", 10))
            var totalRow = total
            totalRow["label"] = "= switches"
            for row in rows + [totalRow] {
                guard let n = row["count"] as? Int, n > 0 else { continue }
                print(pad(row["label"] as? String ?? "", 18) + lpad("\(n)", 6)
                      + lpad(fmt(row["median_ms"]), 10) + lpad(fmt(row["p95_ms"]), 10) + lpad(fmt(row["max_ms"]), 10))
            }
            if !slow.isEmpty {
                print("\nLangsamste \(slow.count):")
                for s in slow { print("  \(String(format: "%8.1f", s.ms)) ms  \(pad(s.label, 16)) \(s.file)  \(s.timestamp)") }
            }
        }
        return 0

    default:
        fputs("Fehler: Unbekannter perf-Befehl '\(sub)'\n", stderr); fputs(usage, stderr); return 1
    }
}

// MARK: - Collect (gefilterte Bilder in Ordner kopieren)

/// Kopiert alle Bilder, die einem Rating-/Flag-/Farb-Filter entsprechen, in einen Zielordner.
/// Ohne Filter werden alle Picks gesammelt. Papierkorb-Einträge sind standardmäßig ausgeschlossen.
private func runCollect(_ args: [String]) -> Int32 {
    let usage = "Verwendung: iphoto-cli collect --output-dir <ordner> [--flag pick|reject|none] [--color farbe] [--min-rating N] [--include-trashed] [--dry-run] [--overwrite] [--json]\n"
    var jsonMode = false
    var outDir: String? = nil
    var flagFilter: String? = nil
    var colorFilter: String? = nil
    var minRating: Int? = nil
    var includeTrashed = false
    var dryRun = false
    var overwrite = false
    var i = 0
    while i < args.count {
        let a = args[i]
        switch a {
        case "--output-dir":
            i += 1
            guard i < args.count, !args[i].isEmpty else { fputs("Fehler: --output-dir braucht einen Pfad\n", stderr); return 1 }
            outDir = args[i]
        case "--flag":
            i += 1
            guard i < args.count, FlagStatus(rawValue: args[i].lowercased()) != nil else {
                fputs("Fehler: Ungültiger Flag-Wert. Erlaubt: none, pick, reject\n", stderr); return 1
            }
            flagFilter = args[i].lowercased()
        case "--color":
            i += 1
            guard i < args.count, ColorLabel(rawValue: args[i].lowercased()) != nil else {
                fputs("Fehler: Ungültige Farbe. Erlaubt: none, red, yellow, green, blue\n", stderr); return 1
            }
            colorFilter = args[i].lowercased()
        case "--min-rating":
            i += 1
            guard i < args.count, let n = Int(args[i]), n >= 0, n <= 5 else {
                fputs("Fehler: --min-rating muss zwischen 0 und 5 liegen\n", stderr); return 1
            }
            minRating = n
        case "--include-trashed": includeTrashed = true
        case "--dry-run": dryRun = true
        case "--overwrite": overwrite = true
        case "--json": jsonMode = true
        default:
            fputs("Fehler: Unbekanntes Argument: \(a)\n", stderr)
            fputs(usage, stderr)
            return 1
        }
        i += 1
    }
    guard let dest = outDir else { fputs(usage, stderr); return 1 }
    if flagFilter == nil && colorFilter == nil && minRating == nil { flagFilter = "pick" }

    let catalog = CatalogStore(dbPath: envDBPath())
    let trashed: Set<String> = includeTrashed ? [] : catalog.trashedPaths()
    // Ein Durchlauf über alle Ratings, dann nach Pfad sortieren (deterministische Reihenfolge).
    let matches = catalog.allRatings().filter { (path, e) in
        if trashed.contains(path) { return false }
        if let f = flagFilter, e.flag != f { return false }
        if let c = colorFilter, e.colorLabel != c { return false }
        if let r = minRating, e.rating < r { return false }
        return true
    }.keys.sorted()

    let fm = FileManager.default
    let destURL = URL(fileURLWithPath: (dest as NSString).expandingTildeInPath)
    if !dryRun {
        do { try fm.createDirectory(at: destURL, withIntermediateDirectories: true) }
        catch { fputs("Fehler: Zielordner kann nicht angelegt werden: \(error.localizedDescription)\n", stderr); return 1 }
    }

    var copied: [[String: String]] = []
    var skipped: [String] = []
    var missing: [String] = []
    var failed: [String] = []
    var usedNames = Set<String>()   // Namenskollisionen innerhalb dieses Laufs (gleicher Dateiname, anderer Ordner)
    for p in matches {
        guard fm.fileExists(atPath: p) else { missing.append(p); continue }
        let base = (p as NSString).lastPathComponent
        var name = base
        if usedNames.contains(name.lowercased()) {
            let stem = (base as NSString).deletingPathExtension
            let ext = (base as NSString).pathExtension
            var n = 2
            repeat {
                name = ext.isEmpty ? "\(stem)-\(n)" : "\(stem)-\(n).\(ext)"
                n += 1
            } while usedNames.contains(name.lowercased())
        }
        usedNames.insert(name.lowercased())
        let target = destURL.appendingPathComponent(name)
        if fm.fileExists(atPath: target.path) {
            if !overwrite { skipped.append(p); continue }
            if !dryRun { try? fm.removeItem(at: target) }
        }
        if dryRun { copied.append(["source": p, "target": target.path]); continue }
        do {
            try fm.copyItem(at: URL(fileURLWithPath: p), to: target)
            copied.append(["source": p, "target": target.path])
        } catch { failed.append(p) }
    }

    if jsonMode {
        var filter: [String: Any] = ["include_trashed": includeTrashed]
        if let f = flagFilter { filter["flag"] = f }
        if let c = colorFilter { filter["color"] = c }
        if let r = minRating { filter["min_rating"] = r }
        let obj: [String: Any] = [
            "output_dir": destURL.path, "dry_run": dryRun, "filter": filter,
            "matched": matches.count, "copied": copied.count, "skipped": skipped.count,
            "missing": missing.count, "failed": failed.count,
            "files": copied, "missing_paths": missing, "ok": failed.isEmpty
        ]
        if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
           let s = String(data: d, encoding: .utf8) { print(s) }
    } else {
        let verb = dryRun ? "würden kopiert" : "kopiert"
        print("\(matches.count) Treffer: \(copied.count) \(verb), \(skipped.count) übersprungen, \(missing.count) fehlend, \(failed.count) Fehler → \(destURL.path)")
        for c in copied { print("  \(c["source"] ?? "") → \(c["target"] ?? "")") }
    }
    return failed.isEmpty ? 0 : 1
}

// MARK: - project (Projekte in projects.json verwalten, analog ProjectStore)

private func projectsFileURL() -> URL {
    libraryFileURL("projects.json", override: "IPHOTO_PROJECTS_FILE")
}

/// Lädt projects.json im selben Format wie `ProjectStore` (Default-JSONEncoder).
/// nil = Datei existiert, ist aber nicht dekodierbar; leeres Array = Datei fehlt.
private func loadProjectsFile(_ url: URL) -> [Project]? {
    guard FileManager.default.fileExists(atPath: url.path) else { return [] }
    guard let data = try? Data(contentsOf: url),
          let projects = try? JSONDecoder().decode([Project].self, from: data) else { return nil }
    return projects
}

private func saveProjectsFile(_ projects: [Project], to url: URL) -> Bool {
    do {
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(),
                                                withIntermediateDirectories: true)
        let data = try JSONEncoder().encode(projects)
        try data.write(to: url, options: .atomic)
        return true
    } catch {
        fputs("Fehler: projects.json konnte nicht geschrieben werden: \(error.localizedDescription)\n", stderr)
        return false
    }
}

private func projectJSON(_ p: Project) -> [String: Any] {
    var d: [String: Any] = [
        "id": p.id.uuidString,
        "name": p.name,
        "folders": p.folderPaths,
        "folder_count": p.folderPaths.count,
        "missing_folders": p.folderPaths.filter { !FileManager.default.fileExists(atPath: $0) },
        "created_at": CLIDate.iso8601.string(from: p.createdAt)
    ]
    if let last = p.lastOpenedAt { d["last_opened_at"] = CLIDate.iso8601.string(from: last) }
    return d
}

private func printProjectJSON(_ obj: Any) {
    if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
       let s = String(data: d, encoding: .utf8) { print(s) }
}

/// Sucht ein Projekt per UUID (case-insensitive) oder exaktem Namen (case-insensitive).
private func findProjectIndex(_ projects: [Project], _ key: String) -> Int? {
    let k = key.lowercased()
    if let i = projects.firstIndex(where: { $0.id.uuidString.lowercased() == k }) { return i }
    return projects.firstIndex(where: { $0.name.lowercased() == k })
}

private func runProject(_ args: [String]) -> Int32 {
    let usage = """
    Verwendung: iphoto-cli project list [--json]
                iphoto-cli project show <name|id> [--json]
                iphoto-cli project create <name> [--folder <pfad>]... [--json]
                iphoto-cli project rename <name|id> <neuer-name> [--json]
                iphoto-cli project delete <name|id> [--json]
                iphoto-cli project add-folder <name|id> <pfad> [--json]
                iphoto-cli project remove-folder <name|id> <pfad> [--json]

    """
    let sub = args.first ?? "list"
    let jsonMode = args.contains("--json")
    let rest = Array(args.dropFirst())

    // Positionsargumente + wiederholbares --folder einsammeln
    var positionals: [String] = []
    var folderArgs: [String] = []
    var i = 0
    while i < rest.count {
        let a = rest[i]
        if a == "--folder" {
            i += 1
            guard i < rest.count, !rest[i].isEmpty else {
                fputs("Fehler: --folder braucht einen Pfad\n", stderr); return 1
            }
            folderArgs.append(rest[i])
        } else if a == "--json" {
            // bereits ausgewertet
        } else if a.hasPrefix("--") {
            fputs("Fehler: Unbekannte Option '\(a)'\n", stderr); fputs(usage, stderr); return 1
        } else {
            positionals.append(a)
        }
        i += 1
    }

    let fileURL = projectsFileURL()
    guard var projects = loadProjectsFile(fileURL) else {
        fputs("Fehler: projects.json ist beschädigt und konnte nicht gelesen werden: \(fileURL.path)\n", stderr)
        return 1
    }

    func standardized(_ p: String) -> String {
        URL(fileURLWithPath: (p as NSString).expandingTildeInPath).standardizedFileURL.path
    }

    switch sub {
    case "list":
        let sorted = projects.sorted {
            ($0.lastOpenedAt ?? $0.createdAt) > ($1.lastOpenedAt ?? $1.createdAt)
        }
        if jsonMode {
            printProjectJSON(sorted.map(projectJSON))
        } else if sorted.isEmpty {
            print("Keine Projekte vorhanden.")
        } else {
            for p in sorted {
                print("\(p.name) — \(p.folderPaths.count) Ordner")
                print("   ID: \(p.id.uuidString)")
            }
        }
        return 0

    case "show":
        guard let key = positionals.first else { fputs(usage, stderr); return 1 }
        guard let idx = findProjectIndex(projects, key) else {
            fputs("Fehler: Projekt '\(key)' nicht gefunden\n", stderr); return 1
        }
        let p = projects[idx]
        if jsonMode {
            printProjectJSON(projectJSON(p))
        } else {
            print("\(p.name)")
            print("   ID: \(p.id.uuidString)")
            for f in p.folderPaths {
                let mark = FileManager.default.fileExists(atPath: f) ? "✓" : "✗"
                print("   \(mark) \(f)")
            }
        }
        return 0

    case "create":
        guard let rawName = positionals.first else { fputs(usage, stderr); return 1 }
        let name = rawName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { fputs("Fehler: Projektname darf nicht leer sein\n", stderr); return 1 }
        guard !projects.contains(where: { $0.name.lowercased() == name.lowercased() }) else {
            fputs("Fehler: Projekt '\(name)' existiert bereits\n", stderr); return 1
        }
        var folders: [String] = []
        var seen = Set<String>()
        for f in folderArgs {
            let path = standardized(f)
            var isDir: ObjCBool = false
            guard FileManager.default.fileExists(atPath: path, isDirectory: &isDir), isDir.boolValue else {
                fputs("Fehler: Ordner nicht gefunden: \(path)\n", stderr); return 1
            }
            if seen.insert(path).inserted { folders.append(path) }
        }
        let p = Project(name: name, folderPaths: folders)
        projects.append(p)
        guard saveProjectsFile(projects, to: fileURL) else { return 1 }
        if jsonMode {
            var d = projectJSON(p); d["ok"] = true
            printProjectJSON(d)
        } else {
            print("Projekt erstellt: \(p.name) (\(p.id.uuidString))")
        }
        return 0

    case "rename":
        guard positionals.count >= 2 else { fputs(usage, stderr); return 1 }
        guard let idx = findProjectIndex(projects, positionals[0]) else {
            fputs("Fehler: Projekt '\(positionals[0])' nicht gefunden\n", stderr); return 1
        }
        let newName = positionals[1].trimmingCharacters(in: .whitespacesAndNewlines)
        guard !newName.isEmpty else { fputs("Fehler: Projektname darf nicht leer sein\n", stderr); return 1 }
        let targetID = projects[idx].id
        guard !projects.contains(where: { $0.id != targetID && $0.name.lowercased() == newName.lowercased() }) else {
            fputs("Fehler: Projekt '\(newName)' existiert bereits\n", stderr); return 1
        }
        let oldName = projects[idx].name
        projects[idx].name = newName
        guard saveProjectsFile(projects, to: fileURL) else { return 1 }
        if jsonMode {
            printProjectJSON(["id": targetID.uuidString, "old_name": oldName, "name": newName, "ok": true])
        } else {
            print("Projekt umbenannt: \(oldName) → \(newName)")
        }
        return 0

    case "delete":
        guard let key = positionals.first else { fputs(usage, stderr); return 1 }
        guard let idx = findProjectIndex(projects, key) else {
            fputs("Fehler: Projekt '\(key)' nicht gefunden\n", stderr); return 1
        }
        let removed = projects.remove(at: idx)
        guard saveProjectsFile(projects, to: fileURL) else { return 1 }
        if jsonMode {
            printProjectJSON(["id": removed.id.uuidString, "name": removed.name, "ok": true])
        } else {
            print("Projekt gelöscht: \(removed.name)")
        }
        return 0

    case "add-folder", "remove-folder":
        guard positionals.count >= 2 else { fputs(usage, stderr); return 1 }
        guard let idx = findProjectIndex(projects, positionals[0]) else {
            fputs("Fehler: Projekt '\(positionals[0])' nicht gefunden\n", stderr); return 1
        }
        let path = standardized(positionals[1])
        if sub == "add-folder" {
            var isDir: ObjCBool = false
            guard FileManager.default.fileExists(atPath: path, isDirectory: &isDir), isDir.boolValue else {
                fputs("Fehler: Ordner nicht gefunden: \(path)\n", stderr); return 1
            }
            guard !projects[idx].folderPaths.contains(path) else {
                fputs("Fehler: Ordner ist bereits Teil des Projekts: \(path)\n", stderr); return 1
            }
            projects[idx].folderPaths.append(path)
        } else {
            // Entfernen akzeptiert auch nicht mehr existierende Ordner (offline/gelöscht)
            let raw = positionals[1]
            guard let fIdx = projects[idx].folderPaths.firstIndex(where: { $0 == path || $0 == raw }) else {
                fputs("Fehler: Ordner ist nicht Teil des Projekts: \(path)\n", stderr); return 1
            }
            projects[idx].folderPaths.remove(at: fIdx)
        }
        guard saveProjectsFile(projects, to: fileURL) else { return 1 }
        if jsonMode {
            var d = projectJSON(projects[idx]); d["ok"] = true
            printProjectJSON(d)
        } else {
            let verb = sub == "add-folder" ? "hinzugefügt" : "entfernt"
            print("Ordner \(verb): \(path) (\(projects[idx].name), \(projects[idx].folderPaths.count) Ordner)")
        }
        return 0

    case "--help", "-h", "help":
        print(usage, terminator: "")
        return 0

    default:
        fputs("Fehler: Unbekannter Unterbefehl 'project \(sub)'\n", stderr)
        fputs(usage, stderr)
        return 1
    }
}

// MARK: - Card Sync

private func runCardSync(_ args: [String]) -> Int32 {
    var source: String? = nil
    var dest: String? = nil
    var freeUpSpace = false
    var dryRun = false
    var jsonMode = false
    var i = 0
    while i < args.count {
        switch args[i] {
        case "sync":
            i += 1
            if i < args.count && !args[i].hasPrefix("-") { source = args[i] }
        case "--dest":
            i += 1
            if i < args.count { dest = args[i] }
        case "--free-up-space": freeUpSpace = true
        case "--dry-run":       dryRun = true
        case "--json":          jsonMode = true
        default:
            if source == nil && !args[i].hasPrefix("-") { source = args[i] }
        }
        i += 1
    }

    guard let src = source else {
        fputs("Verwendung: iphoto-cli card sync <quelle> [--dest <ordner>] [--free-up-space] [--dry-run] [--json]\n", stderr)
        return 1
    }

    let srcURL = URL(fileURLWithPath: (src as NSString).expandingTildeInPath)
    let destURL: URL
    if let d = dest {
        destURL = URL(fileURLWithPath: (d as NSString).expandingTildeInPath)
    } else {
        destURL = FileManager.default
            .urls(for: .picturesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("iPhoto")
    }

    let extensions = ImageDocument.supportedExtensions
    let sourceFiles = CardSync.imageFiles(on: srcURL, extensions: extensions)

    if sourceFiles.isEmpty {
        if jsonMode {
            print("{\"ok\":true,\"source\":\"\(src)\",\"found\":0,\"copied\":0,\"already_present\":0,\"failed\":0,\"freed\":0}")
        } else {
            print("Keine Bilddateien in \(src) gefunden.")
        }
        return 0
    }

    try? FileManager.default.createDirectory(at: destURL, withIntermediateDirectories: true)
    let (toCopy, alreadyPresent) = CardSync.plan(sourceFiles: sourceFiles, dest: destURL)

    if dryRun {
        if jsonMode {
            var arr = "["
            arr += toCopy.map { p in
                "{\"src\":\"\(p.src.path)\",\"dest\":\"\(p.dest.path)\"}"
            }.joined(separator: ",")
            arr += "]"
            print("{\"ok\":true,\"dry_run\":true,\"would_copy\":\(toCopy.count),\"already_present\":\(alreadyPresent.count),\"files\":\(arr)}")
        } else {
            print("Trockenlauf — nichts wird kopiert oder gelöscht.")
            print("Zu kopieren:    \(toCopy.count)")
            print("Bereits vorhanden: \(alreadyPresent.count)")
            for (src, dest) in toCopy {
                print("  \(src.lastPathComponent) → \(dest.path)")
            }
        }
        return 0
    }

    let result = CardSync.execute(
        sourceFiles: sourceFiles,
        toCopy: toCopy,
        alreadyPresent: alreadyPresent,
        freeUpSpace: freeUpSpace
    )

    if jsonMode {
        print("{\"ok\":true,\"copied\":\(result.copied.count),\"already_present\":\(alreadyPresent.count),\"failed\":\(result.failed),\"freed\":\(result.freed),\"kept\":\(result.kept)}")
    } else {
        print("Karten-Sync abgeschlossen:")
        print("  Kopiert:         \(result.copied.count)")
        print("  Bereits vorhanden: \(alreadyPresent.count)")
        if result.failed > 0 { print("  Fehlgeschlagen:  \(result.failed)") }
        if freeUpSpace {
            print("  Von Karte gelöscht: \(result.freed)")
            if result.kept > 0 { print("  Auf Karte behalten: \(result.kept) (nicht verifiziert)") }
        }
    }
    return result.failed > 0 ? 1 : 0
}

// MARK: - Entry Point

let rawArgs = CommandLine.arguments
guard rawArgs.count >= 2 else { printUsage(); exit(0) }

let firstArg = rawArgs[1]
if firstArg == "preset" {
    exit(runPreset(Array(rawArgs.dropFirst(2))))
}
if firstArg == "plugins" {
    exit(runPlugins(Array(rawArgs.dropFirst(2))))
}
if firstArg == "viewmode" {
    exit(runViewMode(Array(rawArgs.dropFirst(2))))
}
if firstArg == "people" {
    exit(runPeople(Array(rawArgs.dropFirst(2))))
}
if firstArg == "album" {
    exit(runAlbum(Array(rawArgs.dropFirst(2))))
}
if firstArg == "quality" {
    exit(runQuality(Array(rawArgs.dropFirst(2))))
}
if firstArg == "version" {
    exit(runVersion(Array(rawArgs.dropFirst(2))))
}
if firstArg == "crashreport" {
    exit(runCrashReport(Array(rawArgs.dropFirst(2))))
}
if firstArg == "search" {
    exit(runSearch(Array(rawArgs.dropFirst(2))))
}
if firstArg == "catalog" {
    exit(runCatalog(Array(rawArgs.dropFirst(2))))
}
if firstArg == "motif" {
    exit(runMotif(Array(rawArgs.dropFirst(2))))
}
if firstArg == "elo" {
    exit(runElo(Array(rawArgs.dropFirst(2))))
}
// rating list is a subcommand; intercept before CLIArgs parsing
if firstArg == "rating", rawArgs.count >= 3, rawArgs[2] == "list" {
    exit(runRatingList(Array(rawArgs.dropFirst(3))))
}
if firstArg == "duplicate" {
    exit(runDuplicate(Array(rawArgs.dropFirst(2))))
}
if firstArg == "smartfolder" {
    exit(runSmartFolder(Array(rawArgs.dropFirst(2))))
}
if firstArg == "stack" {
    exit(runStack(Array(rawArgs.dropFirst(2))))
}
if firstArg == "storage" {
    exit(runStorage(Array(rawArgs.dropFirst(2))))
}
if firstArg == "trash" {
    exit(runTrash(Array(rawArgs.dropFirst(2))))
}
if firstArg == "archive" {
    exit(runArchive(Array(rawArgs.dropFirst(2))))
}
if firstArg == "adjustments" {
    exit(runAdjustments(Array(rawArgs.dropFirst(2))))
}
if firstArg == "export", rawArgs.contains("--list-formats") {
    let jsonMode = rawArgs.contains("--json")
    if jsonMode {
        print("[\"jpeg\", \"png\", \"tiff\", \"heif\"]")
    } else {
        print("jpeg\npng\ntiff\nheif")
    }
    exit(0)
}
// rating batch-set intercept before CLIArgs parsing
if firstArg == "rating", rawArgs.count >= 3, rawArgs[2] == "batch-set" {
    exit(runRatingBatchSet(Array(rawArgs.dropFirst(3))))
}
if firstArg == "config" {
    exit(runConfig(Array(rawArgs.dropFirst(2))))
}
if firstArg == "cache" {
    exit(runCache(Array(rawArgs.dropFirst(2))))
}
if firstArg == "project" {
    exit(runProject(Array(rawArgs.dropFirst(2))))
}
if firstArg == "watched" {
    exit(runWatched(Array(rawArgs.dropFirst(2))))
}
if firstArg == "backup" {
    exit(runBackupConfig(Array(rawArgs.dropFirst(2))))
}
if firstArg == "albumfolder" {
    exit(runAlbumFolder(Array(rawArgs.dropFirst(2))))
}
if firstArg == "metadata" {
    exit(runMetadata(Array(rawArgs.dropFirst(2))))
}
if firstArg == "local-adjustments" {
    exit(runLocalAdjustments(Array(rawArgs.dropFirst(2))))
}
if firstArg == "rating", rawArgs.count >= 3, rawArgs[2] == "export" {
    exit(runRatingExport(Array(rawArgs.dropFirst(3))))
}
if firstArg == "rating", rawArgs.count >= 3, rawArgs[2] == "import" {
    exit(runRatingImport(Array(rawArgs.dropFirst(3))))
}
if firstArg == "rating", rawArgs.count >= 3, rawArgs[2] == "histogram" {
    exit(runRatingHistogram(Array(rawArgs.dropFirst(3))))
}
if firstArg == "autoenhance" {
    exit(runAutoEnhance(Array(rawArgs.dropFirst(2))))
}
if firstArg == "exif" {
    exit(runExif(Array(rawArgs.dropFirst(2))))
}
if firstArg == "query" {
    exit(runQuery(Array(rawArgs.dropFirst(2))))
}
if firstArg == "bugreport" {
    exit(runBugReport(Array(rawArgs.dropFirst(2))))
}
if firstArg == "bookmarks" {
    exit(runBookmarks(Array(rawArgs.dropFirst(2))))
}
if firstArg == "gear" {
    exit(runGear(Array(rawArgs.dropFirst(2))))
}
if firstArg == "perf" {
    exit(runPerf(Array(rawArgs.dropFirst(2))))
}
if firstArg == "collect" {
    exit(runCollect(Array(rawArgs.dropFirst(2))))
}
if firstArg == "card" {
    exit(runCardSync(Array(rawArgs.dropFirst(2))))
}
if firstArg == "project" {
    exit(runProject(Array(rawArgs.dropFirst(2))))
}

guard let parsed = parseArgs(rawArgs) else { exit(1) }

let exitCode: Int32
switch parsed.command {
case "export":
    exitCode = runExport(parsed)
case "info":
    exitCode = runInfo(parsed)
case "hdr":
    exitCode = runHDR(parsed)
case "hotpixel":
    exitCode = runHotPixel(parsed)
case "rating":
    exitCode = runRating(parsed)
case "adjust":
    exitCode = runAdjust(parsed)
case "analyse", "analyze":
    exitCode = runAnalyse(parsed)
case "inpaint":
    exitCode = runInpaint(parsed)
case "--help", "-h", "help":
    printUsage()
    exitCode = 0
default:
    fputs("Fehler: Unbekannter Befehl '\(parsed.command)'\n", stderr)
    printUsage()
    exitCode = 1
}

exit(exitCode)
