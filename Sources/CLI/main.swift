import Foundation
import CoreGraphics
import ImageIO
import CoreImage
import AppKit

// MARK: - Usage

func printUsage() {
    print("""
    Verwendung:
      iphoto-cli export <eingabe> --format jpeg|png|tiff|heif [--output <pfad>] [--quality 0.9] [--json]
      iphoto-cli export <datei1> <datei2> ... --format jpeg --output-dir <ordner> [--json]
      iphoto-cli export <datei1> <datei2> ... --output-dir <ordner> --cancel-after N [--json]
      iphoto-cli hdr <ordner> --output-dir <ziel>
      iphoto-cli info <eingabe> [--json]
      iphoto-cli hotpixel <ordner> [--output-dir <ziel>] [--json]
      iphoto-cli shortcuts [--json]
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
<<<<<<< Updated upstream
      iphoto-cli inpaint <datei> (--mask <png> | --stroke radius:x,y[;x,y…] …) [--output <ziel>] [--engine lama|cmt] [--python /usr/local/bin/python3.10] [--checkpoint <modell>] [--cmt ~/.iPhoto/CMT] [--format jpeg|png|tiff|heif] [--quality 0.0-1.0] [--timeout 300]
=======
      iphoto-cli inpaint <datei> (--mask <png> | --stroke radius:x,y[;x,y…] …) [--exposure N] [--output <ziel>] [--python /usr/local/bin/python3.10] [--cmt ~/.iPhoto/CMT] [--checkpoint ~/.iPhoto/CMT/checkpoints/places2.pth] [--format jpeg|png|tiff|heif] [--quality 0.0-1.0] [--timeout 300]
>>>>>>> Stashed changes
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
      iphoto-cli config set prefetch.quality preview|full
      iphoto-cli config set culling.autoAdvance true|false
      iphoto-cli config set compare.showElo true|false
      iphoto-cli config set compare.seriesOnly true|false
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
      iphoto-cli elo suggest [--count N] [--series] [--include-trashed] [--json]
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
      iphoto-cli catalog events [--asc] [--json]
      iphoto-cli catalog describe [<datei>] [--json]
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
      iphoto-cli crashreport build [--log <datei>] [--json]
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
    inpaint:  KI-basiertes Inpainting via LaMa (Standard) oder CMT (benötigt Python mit torch, cv2 und das Modell); --json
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

// MARK: - Commands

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
if firstArg == "shortcuts" {
    exit(runShortcuts(Array(rawArgs.dropFirst(2))))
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
