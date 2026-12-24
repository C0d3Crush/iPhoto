import Foundation
import CoreGraphics
import ImageIO
import CoreImage
import AppKit

// MARK: - Argument Parsing

struct CLIArgs {
    var inputs: [URL] = []
    var format: ExportFormat = .jpeg
    var formatGiven = false
    var outputURL: URL? = nil
    var outputDir: URL? = nil
    var cancelAfter: Int? = nil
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
    var pythonPath: String = InpaintProcessor.defaultPython3Path
    var cmtPath: String = InpaintProcessor.defaultCMTDirectory
    var checkpointPath: String? = nil     // default depends on the engine
    var engine: InpaintProcessor.Engine = .lama
    var maskPath: String? = nil
    var inpaintTimeout: Double = 300
    var strokes: [String] = []
}

func parseArgs(_ args: [String]) -> CLIArgs? {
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
            result.formatGiven = true
        case "--output":
            i += 1
            guard i < args.count else { fputs("Fehler: --output braucht einen Pfad\n", stderr); return nil }
            result.outputURL = URL(fileURLWithPath: args[i])
        case "--cancel-after":
            i += 1
            guard i < args.count, let n = Int(args[i]), n >= 0 else {
                fputs("Fehler: --cancel-after braucht eine Zahl ≥ 0\n", stderr); return nil
            }
            result.cancelAfter = n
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
        case "--engine":
            i += 1
            guard i < args.count, let e = InpaintProcessor.Engine(rawValue: args[i].lowercased()) else {
                fputs("Fehler: --engine erlaubt: lama|cmt\n", stderr); return nil
            }
            result.engine = e
        case "--python":
            i += 1
            guard i < args.count else { fputs("Fehler: --python braucht einen Pfad\n", stderr); return nil }
            result.pythonPath = args[i]
        case "--cmt":
            i += 1
            guard i < args.count else { fputs("Fehler: --cmt braucht einen Pfad\n", stderr); return nil }
            result.cmtPath = args[i]
        case "--stroke":
            i += 1
            guard i < args.count else { fputs("Fehler: --stroke braucht radius:x,y[;x,y…]\n", stderr); return nil }
            result.strokes.append(args[i])
        case "--erase":
            i += 1
            guard i < args.count else { fputs("Fehler: --erase braucht radius:x,y[;x,y…]\n", stderr); return nil }
            result.strokes.append("-" + args[i])
        case "--mask":
            i += 1
            guard i < args.count else { fputs("Fehler: --mask braucht einen Pfad\n", stderr); return nil }
            result.maskPath = args[i]
        case "--timeout":
            i += 1
            guard i < args.count, let v = Double(args[i]), v > 0, v <= 86_400 else {
                fputs("Fehler: --timeout braucht Sekunden (1–86400)\n", stderr); return nil
            }
            result.inpaintTimeout = v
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

func envDBPath() -> String? {
    ProcessInfo.processInfo.environment["IPHOTO_CATALOG_DB"]
}

/// Ablage der Bibliotheks-JSONs: eigener Env-Override → Ordner der Test-DB → Application Support.
func libraryFileURL(_ name: String, override: String) -> URL {
    if let p = ProcessInfo.processInfo.environment[override], !p.isEmpty {
        return URL(fileURLWithPath: (p as NSString).expandingTildeInPath)
    }
    if let db = envDBPath(), !db.isEmpty {
        return URL(fileURLWithPath: db).deletingLastPathComponent().appendingPathComponent(name)
    }
    return FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("iPhoto").appendingPathComponent(name)
}

func appDefaults() -> UserDefaults {
    let suite = ProcessInfo.processInfo.environment["IPHOTO_DEFAULTS_SUITE"] ?? "com.c0d3cru5h.iPhoto12"
    return UserDefaults(suiteName: suite) ?? UserDefaults.standard
}

func envAlbumsJSONURL() -> URL {
    libraryFileURL("albums.json", override: "IPHOTO_ALBUMS_JSON")
}

/// Alben der App-Seitenleiste (albums.json). nil = Datei fehlt oder ist nicht lesbar.
func loadJSONAlbums() -> [Album]? {
    guard let data = try? Data(contentsOf: envAlbumsJSONURL()) else { return nil }
    return try? JSONDecoder().decode([Album].self, from: data)
}

func saveJSONAlbums(_ albums: [Album]) -> Bool {
    let url = envAlbumsJSONURL()
    try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(),
                                             withIntermediateDirectories: true)
    guard let data = try? JSONEncoder().encode(albums) else { return false }
    return (try? data.write(to: url, options: .atomic)) != nil
}

/// Album per UUID oder Name finden (Groß-/Kleinschreibung egal); ID hat Vorrang vor Name.
func jsonAlbumIndex(_ albums: [Album], query: String) -> Int? {
    let q = query.lowercased()
    return albums.firstIndex(where: { $0.id.uuidString.lowercased() == q })
        ?? albums.firstIndex(where: { $0.name.lowercased() == q })
}

// MARK: - Shared Formatters

enum CLIDate {
    static let iso8601 = ISO8601DateFormatter()
}

/// Gleicher Dateiname aus anderem Ordner bekommt innerhalb eines Laufs "-2", "-3", …
func uniqueExportName(_ base: String, used: inout Set<String>) -> String {
    let stem = (base as NSString).deletingPathExtension
    let ext = (base as NSString).pathExtension
    var name = base
    var n = 2
    while used.contains(name.lowercased()) {
        name = ext.isEmpty ? "\(stem)-\(n)" : "\(stem)-\(n).\(ext)"
        n += 1
    }
    used.insert(name.lowercased())
    return name
}
