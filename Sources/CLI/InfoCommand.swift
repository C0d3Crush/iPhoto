import Foundation
import CoreGraphics
import ImageIO
import CoreImage
import AppKit

func runInfo(_ args: CLIArgs) -> Int32 {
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
