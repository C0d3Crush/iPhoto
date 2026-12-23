import Foundation
import CoreGraphics
import ImageIO
import CoreImage
import AppKit

func runHotPixel(_ args: CLIArgs) -> Int32 {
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
