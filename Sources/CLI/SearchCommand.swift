import Foundation
import CoreGraphics
import ImageIO
import CoreImage
import AppKit

// MARK: - Search

func runSearch(_ args: [String]) -> Int32 {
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

func printCatalogImages(_ images: [CatalogImage], jsonMode: Bool) -> Int32 {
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
