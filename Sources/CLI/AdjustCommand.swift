import Foundation
import CoreGraphics
import ImageIO
import CoreImage
import AppKit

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

func runAdjust(_ args: CLIArgs) -> Int32 {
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

// MARK: - Adjustments CLI

func runAdjustments(_ args: [String]) -> Int32 {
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

// MARK: - Local Adjustments CLI

func runLocalAdjustments(_ args: [String]) -> Int32 {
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

func runAutoEnhance(_ args: [String]) -> Int32 {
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
