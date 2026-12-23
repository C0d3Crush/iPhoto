import Foundation
import CoreGraphics
import ImageIO
import CoreImage
import AppKit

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

func printExifJSON(_ obj: Any) {
    if let dd = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
       let s = String(data: dd, encoding: .utf8) { print(s) }
}

func runExif(_ args: [String]) -> Int32 {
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
