import Foundation
import CoreGraphics
import ImageIO
import CoreImage
import AppKit

// MARK: - Metadata

func runMetadata(_ args: [String]) -> Int32 {
    let sub = args.first ?? ""
    let jsonMode = args.contains("--json")
    let svc = MetadataService()

    switch sub {
    case "get":
        guard let path = args.dropFirst().first(where: { !$0.hasPrefix("-") }) else {
            fputs("Verwendung: iphoto-cli metadata get <bildpfad> [--json]\n", stderr); return 1
        }
        let url = URL(fileURLWithPath: path)
        let entries = svc.readPhotoMetadata(from: url)
        let editable = entries.filter { $0.isEditable }
        if jsonMode {
            var dict: [String: String] = [:]
            for e in editable { dict[e.key] = e.value }
            if let d = try? JSONSerialization.data(withJSONObject: dict, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            if editable.isEmpty { print("(keine editierbaren Felder)") }
            for e in editable { print("\(e.displayName): \(e.value)") }
        }
        return 0

    case "set":
        guard let path = args.dropFirst().first(where: { !$0.hasPrefix("-") }) else {
            fputs("Verwendung: iphoto-cli metadata set <bildpfad> [--title X] [--caption X] [--keywords X] [--copyright X] [--creator X] [--date X] [--lat N] [--lon N]\n", stderr); return 1
        }
        let url = URL(fileURLWithPath: path)
        let ext = url.pathExtension.lowercased()
        guard ["jpg","jpeg","png","tiff","tif"].contains(ext) else {
            fputs("Fehler: metadata set unterstützt nur JPEG/PNG/TIFF-Dateien (nicht '\(ext)')\n", stderr); return 1
        }
        var entries = svc.defaultEntries()
        func setEntry(key: String, value: String) {
            if let i = entries.firstIndex(where: { $0.key == key }) { entries[i].value = value }
        }
        var i = 1
        while i < args.count {
            let a = args[i]
            func next() -> String? { guard i + 1 < args.count else { return nil }; i += 1; return args[i] }
            switch a {
            case "--title":    if let v = next() { setEntry(key: "iptc.ObjectName", value: v) }
            case "--caption":  if let v = next() { setEntry(key: "iptc.Caption", value: v) }
            case "--keywords": if let v = next() { setEntry(key: "iptc.Keywords", value: v) }
            case "--copyright":if let v = next() { setEntry(key: "iptc.Copyright", value: v) }
            case "--creator":  if let v = next() { setEntry(key: "iptc.Creator", value: v) }
            case "--date":     if let v = next() { setEntry(key: "exif.DateTimeOriginal", value: v) }
            case "--lat":      if let v = next() { setEntry(key: "gps.Latitude", value: v) }
            case "--lon":      if let v = next() { setEntry(key: "gps.Longitude", value: v) }
            default: break
            }
            i += 1
        }
        do {
            try svc.writePhotoMetadataSync(url: url, entries: entries)
            if jsonMode {
                let obj: [String: Any] = ["path": path, "ok": true]
                if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
                   let s = String(data: d, encoding: .utf8) { print(s) }
            } else {
                print("Metadaten gespeichert: \(path)")
            }
        } catch {
            fputs("Fehler beim Schreiben: \(error.localizedDescription)\n", stderr); return 1
        }
        return 0

    default:
        fputs("Verwendung: iphoto-cli metadata get|set\n", stderr)
        return 1
    }
}
