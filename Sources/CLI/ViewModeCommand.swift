import Foundation
import CoreGraphics
import ImageIO
import CoreImage
import AppKit

// MARK: - ViewMode Command

private let viewModeKey = "library.viewMode"
private let validViewModes = ["grid", "list", "columns", "gallery"]

func runViewMode(_ subArgs: [String]) -> Int32 {
    let sub = subArgs.first ?? ""
    let jsonMode = subArgs.contains("--json")
    switch sub {
    case "get":
        let current = appDefaults().string(forKey: viewModeKey) ?? "gallery"
        if jsonMode {
            let obj: [String: Any] = ["mode": current]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: []),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print(current)
        }
        return 0
    case "set":
        let positional = subArgs.dropFirst().filter { !$0.hasPrefix("--") }
        guard let mode = positional.first else {
            fputs("Fehler: 'viewmode set' benötigt einen Modus: grid|list|columns|gallery\n", stderr)
            return 1
        }
        let lowMode = mode.lowercased()
        guard validViewModes.contains(lowMode) else {
            fputs("Fehler: Unbekannter Modus '\(lowMode)'. Erlaubt: grid, list, columns, gallery\n", stderr)
            return 1
        }
        appDefaults().set(lowMode, forKey: viewModeKey)
        appDefaults().synchronize()
        if jsonMode {
            let obj: [String: Any] = ["mode": lowMode, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: []),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Ansicht gesetzt: \(lowMode)")
        }
        return 0
    default:
        fputs("Fehler: Unbekannter viewmode-Unterbefehl '\(sub)'. Erlaubt: get, set <modus>\n", stderr)
        return 1
    }
}
