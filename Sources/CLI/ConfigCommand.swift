import Foundation
import CoreGraphics
import ImageIO
import CoreImage
import AppKit

// MARK: - Config

func runConfig(_ args: [String]) -> Int32 {
    let sub = args.first ?? ""
    switch sub {
    case "show":
        let settings = AppConfig.currentSettings()
        if settings.isEmpty {
            print("{}")
            return 0
        }
        if let data = try? JSONSerialization.data(withJSONObject: settings,
                                                   options: [.prettyPrinted, .sortedKeys]),
           let str = String(data: data, encoding: .utf8) {
            print(str)
        }
        return 0

    case "export":
        let pathIdx = args.firstIndex(of: "--path").map { $0 + 1 }
        let url = pathIdx.flatMap { $0 < args.count ? URL(fileURLWithPath: args[$0]) : nil }
        do {
            let target = try AppConfig.exportToFile(url)
            print("Einstellungen exportiert nach: \(target.path)")
            return 0
        } catch {
            fputs("Fehler beim Exportieren: \(error.localizedDescription)\n", stderr)
            return 1
        }

    case "import":
        guard let p = args.dropFirst().first else {
            fputs("config import: Pfad fehlt\n", stderr)
            return 1
        }
        do {
            try AppConfig.importFromFile(URL(fileURLWithPath: p))
            print("Einstellungen importiert aus: \(p)")
            return 0
        } catch {
            fputs("Fehler beim Importieren: \(error.localizedDescription)\n", stderr)
            return 1
        }

    case "get":
        guard let key = args.dropFirst().first(where: { !$0.hasPrefix("-") }) else {
            fputs("Verwendung: iphoto-cli config get <schlüssel>\n", stderr); return 1
        }
        guard AppConfig.knownKeys.contains(key) else {
            fputs("Fehler: Unbekannter Schlüssel '\(key)'\nBekannte Schlüssel: \(AppConfig.knownKeys.joined(separator: ", "))\n", stderr); return 1
        }
        if let v = AppConfig.defaults.object(forKey: key) {
            print("\(v)")
        } else {
            print("(nicht gesetzt)")
        }
        return 0

    case "set":
        let positional = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard positional.count >= 2 else {
            fputs("Verwendung: iphoto-cli config set <schlüssel> <wert>\n", stderr); return 1
        }
        let key = positional[0], rawValue = positional[1]
        guard AppConfig.knownKeys.contains(key) else {
            fputs("Fehler: Unbekannter Schlüssel '\(key)'\nBekannte Schlüssel: \(AppConfig.knownKeys.joined(separator: ", "))\n", stderr); return 1
        }
        if key == ThumbnailQuality.key, ThumbnailQuality(rawValue: rawValue) == nil {
            fputs("Fehler: \(key) erwartet low, medium oder high\n", stderr); return 1
        }
        if key == PrefetchQuality.key, PrefetchQuality(rawValue: rawValue) == nil {
            fputs("Fehler: \(key) erwartet preview oder full\n", stderr); return 1
        }
        if [AppConfig.autoAdvanceKey, AppConfig.showEloKey, AppConfig.compareSeriesOnlyKey].contains(key), !["true", "false"].contains(rawValue.lowercased()) {
            fputs("Fehler: \(key) erwartet true oder false\n", stderr); return 1
        }
        if rawValue.lowercased() == "true" {
            AppConfig.defaults.set(true, forKey: key)
        } else if rawValue.lowercased() == "false" {
            AppConfig.defaults.set(false, forKey: key)
        } else if let n = Int(rawValue) {
            AppConfig.defaults.set(n, forKey: key)
        } else {
            AppConfig.defaults.set(rawValue, forKey: key)
        }
        AppConfig.defaults.synchronize()
        print("Gesetzt: \(key) = \(rawValue)")
        return 0

    default:
        fputs("Verwendung: iphoto-cli config show|get <key>|set <key> <wert>|export [--path <pfad>]|import <pfad>\n", stderr)
        return 1
    }
}
