import Foundation
import CoreGraphics
import ImageIO
import CoreImage
import AppKit

// MARK: - Rating Command

func runRatingList(_ args: [String]) -> Int32 {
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

func runRating(_ args: CLIArgs) -> Int32 {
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

// MARK: - Rating Batch-Set

func runRatingBatchSet(_ args: [String]) -> Int32 {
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

func runRatingExport(_ args: [String]) -> Int32 {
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

func runRatingImport(_ args: [String]) -> Int32 {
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

// MARK: - rating histogram

func runRatingHistogram(_ args: [String]) -> Int32 {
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
