import Foundation
import CoreGraphics
import ImageIO
import CoreImage
import AppKit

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

func runCatalog(_ args: [String]) -> Int32 {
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

    case "events":
        // catalog events [--asc] [--json] — Abschnitte nach Aufnahmetag wie im Raster
        let rest = Array(args.dropFirst())
        guard rest.allSatisfy({ $0 == "--json" || $0 == "--asc" }) else {
            fputs("Verwendung: iphoto-cli catalog events [--asc] [--json]\n", stderr); return 1
        }
        let asc = rest.contains("--asc")
        let ordered = catalog.allImages()
            .map { r -> (name: String, day: String?, date: String) in
                let raw = r.dateTaken ?? ""
                return (r.filename, EventGrouping.dayKey(raw), raw)
            }
            .sorted { a, b in
                // erst Tag, dann Uhrzeit — ISO und EXIF trennen verschieden
                let x = (a.day ?? "", String(a.date.dropFirst(11))), y = (b.day ?? "", String(b.date.dropFirst(11)))
                return asc ? x < y : x > y
            }
        let sections = EventGrouping.sections(ordered) { $0.day }
        if jsonMode {
            let arr: [[String: Any]] = sections.map {
                ["title": EventGrouping.title(forDay: $0.day), "day": $0.day as Any? ?? NSNull(),
                 "files": $0.items.map { $0.name }] as [String: Any]
            }
            if let d = try? JSONSerialization.data(withJSONObject: ["events": arr], options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else if ordered.isEmpty {
            print("(keine Bilder im Katalog)")
        } else {
            for s in sections { print("\(EventGrouping.title(forDay: s.day))  (\(s.items.count))") }
        }
        return 0

    case "describe":
        // catalog describe [<datei>] [--json] — VoiceOver-Text der Rasterzellen (ohne Qualitäts-Badges)
        let files = args.dropFirst().filter { $0 != "--json" }
        guard files.count <= 1, !files.contains(where: { $0.hasPrefix("-") }) else {
            fputs("Verwendung: iphoto-cli catalog describe [<datei>] [--json]\n", stderr); return 1
        }
        var images = catalog.allImages()
        if let file = files.first {
            let path = URL(fileURLWithPath: file).standardizedFileURL.path
            images = images.filter { $0.path == path || $0.filename == file }
            guard !images.isEmpty else { fputs("Nicht im Katalog: \(file)\n", stderr); return 1 }
        }
        let ratings = catalog.allRatings()
        let edits = catalog.loadAdjustments(paths: images.map { $0.path })
        let described = images.map { img -> (name: String, label: String) in
            let r = ratings[img.path]
            return (img.filename, ThumbnailDescription.label(
                filename: img.filename, rating: r?.rating ?? 0,
                flag: FlagStatus(rawValue: r?.flag ?? "") ?? .none,
                color: ColorLabel(rawValue: r?.colorLabel ?? "") ?? .none,
                edited: edits[img.path] != nil))
        }
        if jsonMode {
            let arr = described.map { ["file": $0.name, "label": $0.label] }
            if let d = try? JSONSerialization.data(withJSONObject: ["images": arr], options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            for d in described { print(d.label) }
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
