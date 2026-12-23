import Foundation
import CoreGraphics
import ImageIO
import CoreImage
import AppKit

// MARK: - Quality

func runQuality(_ args: [String]) -> Int32 {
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
