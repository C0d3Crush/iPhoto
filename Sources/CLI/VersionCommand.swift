import Foundation
import CoreGraphics
import ImageIO
import CoreImage
import AppKit

// MARK: - Version

func runCrashReport(_ args: [String]) -> Int32 {
    let sub = args.first ?? ""
    let jsonMode = args.contains("--json")
    if sub == "build" {
        let logFlag = args.firstIndex(of: "--log").flatMap { idx -> String? in
            let next = args.index(after: idx)
            return next < args.endIndex ? args[next] : nil
        }
        let logText: String
        if let path = logFlag {
            logText = (try? String(contentsOfFile: path, encoding: .utf8)) ?? ""
        } else {
            let logURL = FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask)[0]
                .appendingPathComponent("Logs/iPhoto/iPhoto.log")
            logText = (try? String(contentsOf: logURL, encoding: .utf8)) ?? ""
        }
        // Extract last session segment (currentID nil = checkAndMark ran before Log.init())
        let sessionMarker = "###SESSION_START###"
        let session: String = {
            let parts = logText.components(separatedBy: sessionMarker)
            guard parts.count >= 2 else { return logText }
            return sessionMarker + parts[parts.count - 1]
        }()
        if jsonMode {
            let escaped = session
                .replacingOccurrences(of: "\\", with: "\\\\")
                .replacingOccurrences(of: "\"", with: "\\\"")
                .replacingOccurrences(of: "\n", with: "\\n")
            print("{\"session\":\"\(escaped)\"}")
        } else {
            print(session)
        }
        return 0
    }
    fputs("Verwendung: iphoto-cli crashreport build [--log <datei>] [--json]\n", stderr)
    return 1
}

func runVersion(_ args: [String]) -> Int32 {
    let sub = args.first ?? ""
    let jsonMode = args.contains("--json")
    let store = VersionStore.shared

    switch sub {
    case "list":
        guard let path = args.dropFirst().first(where: { !$0.hasPrefix("-") }) else {
            fputs("Verwendung: iphoto-cli version list <bildpfad> [--json]\n", stderr); return 1
        }
        let url = URL(fileURLWithPath: path)
        let versions = store.loadVersions(for: url)
        if jsonMode {
            let arr = versions.map { v -> [String: Any] in
                var d: [String: Any] = ["id": v.id.uuidString,
                                        "date": CLIDate.iso8601.string(from: v.date),
                                        "ext": v.ext]
                if let lbl = v.label { d["label"] = lbl }
                return d
            }
            if let d = try? JSONSerialization.data(withJSONObject: arr, options: .prettyPrinted),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            if versions.isEmpty { print("(keine Versionen)") }
            for v in versions {
                let lbl = v.label.map { "  [\($0)]" } ?? ""
                print("\(v.id.uuidString)  \(v.date)\(lbl)")
            }
        }
        return 0

    case "backup":
        let positional = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard let path = positional.first else {
            fputs("Verwendung: iphoto-cli version backup <bildpfad> [--label <text>]\n", stderr); return 1
        }
        var label: String? = nil
        if let li = args.firstIndex(of: "--label"), li + 1 < args.count {
            label = args[li + 1]
        }
        let url = URL(fileURLWithPath: path)
        do {
            let meta = try store.backupFile(at: url, label: label)
            if jsonMode {
                var obj: [String: Any] = ["id": meta.id.uuidString, "path": path, "ext": meta.ext]
                if let lbl = meta.label { obj["label"] = lbl }
                if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
                   let s = String(data: d, encoding: .utf8) { print(s) }
            } else {
                print("Version gesichert: \(meta.id.uuidString)")
            }
        } catch {
            fputs("Fehler beim Backup: \(error)\n", stderr); return 1
        }
        return 0

    case "restore":
        let positional = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard positional.count >= 2 else {
            fputs("Verwendung: iphoto-cli version restore <bildpfad> <version-id>\n", stderr); return 1
        }
        let path = positional[0]
        let versionIDStr = positional[1]
        let url = URL(fileURLWithPath: path)
        let versions = store.loadVersions(for: url)
        guard let meta = versions.first(where: { $0.id.uuidString == versionIDStr }) else {
            fputs("Version nicht gefunden: \(versionIDStr)\n", stderr); return 1
        }
        do {
            try store.restoreVersion(meta, to: url)
            if jsonMode {
                let obj: [String: Any] = ["id": versionIDStr, "path": path, "ok": true]
                if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
                   let s = String(data: d, encoding: .utf8) { print(s) }
            } else {
                print("Version \(versionIDStr) wiederhergestellt: \(path)")
            }
        } catch {
            fputs("Fehler bei Wiederherstellung: \(error)\n", stderr); return 1
        }
        return 0

    case "delete":
        let positional = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard positional.count >= 2 else {
            fputs("Verwendung: iphoto-cli version delete <bildpfad> <version-id>\n", stderr); return 1
        }
        let path = positional[0]
        let versionIDStr = positional[1]
        let url = URL(fileURLWithPath: path)
        let versions = store.loadVersions(for: url)
        guard let meta = versions.first(where: { $0.id.uuidString == versionIDStr }) else {
            fputs("Version nicht gefunden: \(versionIDStr)\n", stderr); return 1
        }
        var trashed: URL?
        store.deleteVersion(meta, for: url) { trashed = $0 }
        store.waitUntilIdle()
        guard let trashURL = trashed else {
            fputs("Fehler: Version konnte nicht in den Papierkorb verschoben werden\n", stderr); return 1
        }
        if jsonMode {
            let obj: [String: Any] = ["id": versionIDStr, "ok": true, "trashPath": trashURL.path]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Version \(versionIDStr) in den Papierkorb verschoben: \(trashURL.path)")
        }
        return 0

    default:
        fputs("Verwendung: iphoto-cli version list|backup|restore|delete\n", stderr)
        return 1
    }
}
