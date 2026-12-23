import Foundation

// MARK: - Plugins Command

// Wie in der App: eingebettete Builtins plus Nutzer-JSONs, unabhängig davon, ob die App schon lief.
private func pluginDefinitions(in dir: URL) -> [[String: Any]] {
    let userFiles = (try? FileManager.default.contentsOfDirectory(
        at: dir, includingPropertiesForKeys: nil, options: .skipsHiddenFiles
    ).filter { $0.pathExtension == "json" && !$0.lastPathComponent.hasPrefix("builtin-") }
     .sorted { $0.lastPathComponent < $1.lastPathComponent }) ?? []
    let blobs = BuiltinPlugins.all.map { Data($0.json.utf8) }
        + userFiles.compactMap { try? Data(contentsOf: $0) }
    return blobs.compactMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }
}

func runPlugins(_ subArgs: [String]) -> Int32 {
    let pluginDir: URL
    if let override = ProcessInfo.processInfo.environment["IPHOTO_PLUGINS_DIR"] {
        pluginDir = URL(fileURLWithPath: override)
    } else {
        pluginDir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("iPhoto/Plugins")
    }

    let sub = subArgs.first ?? "list"
    let jsonOutput = subArgs.contains("--json")

    switch sub {
    case "dir":
        try? FileManager.default.createDirectory(at: pluginDir, withIntermediateDirectories: true)
        if jsonOutput {
            let obj: [String: Any] = ["dir": pluginDir.path]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: []),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print(pluginDir.path)
        }
        return 0
    case "list":
        struct PluginInfo: Codable {
            let id: String
            let name: String
            let icon: String
            let builtin: String?
            let order: Int
            let defaultEnabled: Bool
        }

        var infos: [PluginInfo] = []
        for obj in pluginDefinitions(in: pluginDir) {
            guard let id = obj["id"] as? String,
                  let name = obj["name"] as? String else { continue }
            infos.append(PluginInfo(
                id: id,
                name: name,
                icon: obj["icon"] as? String ?? "puzzlepiece.extension",
                builtin: obj["builtin"] as? String,
                order: obj["order"] as? Int ?? 99,
                defaultEnabled: obj["defaultEnabled"] as? Bool ?? true
            ))
        }
        infos.sort { $0.order < $1.order }

        if jsonOutput {
            if let data = try? JSONEncoder().encode(infos),
               let str = String(data: data, encoding: .utf8) {
                print(str)
            }
        } else {
            func padRight(_ s: String, _ w: Int) -> String {
                s.count >= w ? s : s + String(repeating: " ", count: w - s.count)
            }
            print("Plugin-Ordner: \(pluginDir.path)")
            print("─────────────────────────────────────")
            for p in infos {
                let kind = p.builtin != nil ? "[builtin:\(p.builtin!)]" : "[extern]"
                let orderStr = padRight(String(p.order), 4)
                let nameStr  = padRight(p.name, 30)
                print("  \(orderStr)  \(nameStr)  \(kind)  \(p.id)")
            }
            print("─────────────────────────────────────")
            print("  \(infos.count) Plugins/Panels")
        }
        return 0
    case "status", "enable", "disable":
        // Aktivierungsstatus der Panels — gleiche UserDefaults-Schlüssel wie PluginStore
        // (storageKey aus dem Plugin-JSON, sonst "plugin.<id>").
        for a in subArgs.dropFirst() where a.hasPrefix("--") && a != "--json" {
            fputs("Fehler: Unbekannte Option '\(a)' für 'plugins \(sub)'\n", stderr)
            return 1
        }
        var states: [(id: String, name: String, order: Int, defaultEnabled: Bool, key: String)] = []
        for obj in pluginDefinitions(in: pluginDir) {
            guard let id = obj["id"] as? String,
                  let name = obj["name"] as? String else { continue }
            let storageKey = obj["storageKey"] as? String ?? ""
            states.append((
                id: id,
                name: name,
                order: obj["order"] as? Int ?? 99,
                defaultEnabled: obj["defaultEnabled"] as? Bool ?? true,
                key: storageKey.isEmpty ? "plugin.\(id)" : storageKey
            ))
        }
        states.sort { $0.order != $1.order ? $0.order < $1.order : $0.name < $1.name }
        let defaults = UserDefaults.standard

        if sub == "status" {
            var rows: [[String: Any]] = []
            for p in states {
                let stored = defaults.object(forKey: p.key) as? Bool
                rows.append([
                    "id": p.id,
                    "name": p.name,
                    "enabled": stored ?? p.defaultEnabled,
                    "defaultEnabled": p.defaultEnabled,
                    "overridden": stored != nil
                ])
            }
            if jsonOutput {
                if let d = try? JSONSerialization.data(withJSONObject: rows, options: []),
                   let s = String(data: d, encoding: .utf8) { print(s) }
            } else {
                var enabledCount = 0
                for row in rows {
                    let on = row["enabled"] as? Bool ?? false
                    if on { enabledCount += 1 }
                    let mark = on ? "[an] " : "[aus]"
                    let note = (row["overridden"] as? Bool ?? false) ? "" : "  (Standard)"
                    let rowID = row["id"] as? String ?? ""
                    let rowName = row["name"] as? String ?? ""
                    print("  \(mark)  \(rowID)  —  \(rowName)\(note)")
                }
                print("  \(enabledCount) von \(rows.count) Plugins/Panels aktiv")
            }
            return 0
        }

        let positional = subArgs.dropFirst().filter { !$0.hasPrefix("--") }
        guard let targetID = positional.first else {
            fputs("Fehler: 'plugins \(sub)' benötigt eine Plugin-ID (siehe 'plugins status')\n", stderr)
            return 1
        }
        guard let target = states.first(where: { $0.id == targetID }) else {
            fputs("Fehler: Unbekanntes Plugin '\(targetID)' (siehe 'plugins status')\n", stderr)
            return 1
        }
        let newValue = sub == "enable"
        let previous = (defaults.object(forKey: target.key) as? Bool) ?? target.defaultEnabled
        defaults.set(newValue, forKey: target.key)
        defaults.synchronize()
        if jsonOutput {
            let obj: [String: Any] = [
                "id": target.id,
                "enabled": newValue,
                "changed": previous != newValue,
                "ok": true
            ]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: []),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            let verb = newValue ? "aktiviert" : "deaktiviert"
            print("Plugin '\(target.id)' \(verb)")
        }
        return 0
    case "run":
        // plugin run --command <shell-cmd> --path <bildpfad>
        // Führt einen Shell-Befehl aus ({path} wird durch den Bildpfad ersetzt) und gibt stdout aus.
        guard let ci = subArgs.firstIndex(of: "--command"), ci + 1 < subArgs.count,
              let pi = subArgs.firstIndex(of: "--path"),    pi + 1 < subArgs.count else {
            fputs("Verwendung: iphoto-cli plugin run --command <befehl> --path <bildpfad>\n", stderr)
            return 1
        }
        let runCommand = subArgs[ci + 1]
        let runPath    = subArgs[pi + 1]
        let escaped = runPath.replacingOccurrences(of: "'", with: "'\\''")
        let resolved = runCommand.replacingOccurrences(of: "{path}", with: "'\(escaped)'")
        let proc = Process()
        proc.launchPath = "/bin/zsh"
        proc.arguments  = ["-c", resolved]
        proc.environment = ProcessInfo.processInfo.environment
            .merging(["IPHOTO_PATH": runPath]) { _, new in new }
        let outPipe = Pipe()
        proc.standardOutput = outPipe
        proc.standardError  = FileHandle.nullDevice
        guard (try? proc.run()) != nil else { return 1 }
        let tout = DispatchWorkItem { proc.terminate() }
        DispatchQueue.global().asyncAfter(deadline: .now() + 5, execute: tout)
        let data = outPipe.fileHandleForReading.readDataToEndOfFile()
        proc.waitUntilExit()
        tout.cancel()
        let output = (String(data: data, encoding: .utf8) ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        print(output)
        return 0

    default:
        fputs("Fehler: Unbekannter plugins-Unterbefehl '\(sub)'. Erlaubt: list, dir, status, enable, disable, run\n", stderr)
        return 1
    }
}
