import Foundation

// MARK: - WatchedFolder

private func watchedFoldersFileURL() -> URL {
    libraryFileURL("watchedFolders.json", override: "IPHOTO_WATCHED_FILE")
}

private func loadWatchedFoldersList() -> [WatchedFolder] {
    guard let data = try? Data(contentsOf: watchedFoldersFileURL()) else { return [] }
    return (try? JSONDecoder().decode([WatchedFolder].self, from: data)) ?? []
}

private func saveWatchedFoldersList(_ folders: [WatchedFolder]) {
    let url = watchedFoldersFileURL()
    try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(),
                                             withIntermediateDirectories: true)
    if let data = try? JSONEncoder().encode(folders) {
        try? data.write(to: url, options: .atomic)
    }
}

func runWatched(_ args: [String]) -> Int32 {
    let sub = args.first ?? "list"
    let jsonMode = args.contains("--json")

    switch sub {
    case "list":
        let folders = loadWatchedFoldersList()
        if jsonMode {
            let arr: [[String: Any]] = folders.map { f in
                var d: [String: Any] = ["id": f.id.uuidString, "name": f.name]
                if let p = f.bookmarkPath { d["path"] = p }
                d["auto_sync"] = f.autoSync
                d["available"] = f.isAvailable
                d["removable"] = f.isRemovableMedia
                if let dest = f.importDestinationPath { d["import_dest"] = dest }
                return d
            }
            if let data = try? JSONSerialization.data(withJSONObject: arr, options: .prettyPrinted),
               let s = String(data: data, encoding: .utf8) { print(s) }
        } else {
            if folders.isEmpty {
                print("Keine überwachten Ordner konfiguriert.")
            } else {
                for f in folders {
                    let status = f.isAvailable ? "✓" : "✗"
                    let sync   = f.autoSync ? " [auto-sync]" : ""
                    let path   = f.bookmarkPath ?? "(unbekannt)"
                    print("\(status) \(f.name)\(sync)")
                    print("   Pfad: \(path)")
                    print("   ID:   \(f.id.uuidString)")
                }
            }
        }
        return 0

    case "add":
        let positionals = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard let pathStr = positionals.first else {
            fputs("Verwendung: iphoto-cli watched add <pfad> [--auto-sync] [--json]\n", stderr)
            return 1
        }
        let url = URL(fileURLWithPath: pathStr).standardizedFileURL
        guard FileManager.default.fileExists(atPath: url.path) else {
            fputs("Fehler: Verzeichnis nicht gefunden: \(url.path)\n", stderr)
            return 1
        }
        var folders = loadWatchedFoldersList()
        guard !folders.contains(where: { $0.bookmarkPath == url.path }) else {
            fputs("Fehler: Ordner wird bereits überwacht: \(url.path)\n", stderr)
            return 1
        }
        guard let newFolder = try? WatchedFolder(url: url) else {
            fputs("Fehler: Bookmark konnte nicht erstellt werden für: \(url.path)\n", stderr)
            return 1
        }
        var added = newFolder
        if args.contains("--auto-sync") {
            // WatchedFolder is a struct; mutate via local copy
            var mutable = added; mutable.autoSync = true; added = mutable
        }
        folders.append(added)
        saveWatchedFoldersList(folders)
        if jsonMode {
            let obj: [String: Any] = ["id": added.id.uuidString, "name": added.name,
                                      "path": url.path, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Ordner hinzugefügt: \(url.path)")
        }
        return 0

    case "remove":
        let positionals = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard let nameOrId = positionals.first else {
            fputs("Verwendung: iphoto-cli watched remove <name|id> [--json]\n", stderr)
            return 1
        }
        var folders = loadWatchedFoldersList()
        guard let idx = folders.firstIndex(where: {
            $0.id.uuidString.lowercased() == nameOrId.lowercased() ||
            $0.name.lowercased() == nameOrId.lowercased() ||
            $0.bookmarkPath == nameOrId
        }) else {
            fputs("Fehler: Ordner '\(nameOrId)' nicht gefunden\n", stderr)
            return 1
        }
        let removed = folders.remove(at: idx)
        saveWatchedFoldersList(folders)
        if jsonMode {
            let obj: [String: Any] = ["id": removed.id.uuidString, "name": removed.name, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Ordner entfernt: \(removed.name)")
        }
        return 0

    case "check":
        let positionals = args.dropFirst().filter { !$0.hasPrefix("-") }
        let folders = loadWatchedFoldersList()
        let toCheck = positionals.isEmpty ? folders : folders.filter {
            $0.id.uuidString.lowercased() == positionals[0].lowercased() ||
            $0.name.lowercased() == positionals[0].lowercased()
        }
        guard !toCheck.isEmpty else {
            fputs("Fehler: Kein passender Ordner gefunden\n", stderr); return 1
        }
        if jsonMode {
            let arr: [[String: Any]] = toCheck.map { f in
                ["id": f.id.uuidString, "name": f.name,
                 "path": f.bookmarkPath ?? "",
                 "available": f.isAvailable, "removable": f.isRemovableMedia]
            }
            if let d = try? JSONSerialization.data(withJSONObject: arr, options: .prettyPrinted),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            for f in toCheck {
                let avail = f.isAvailable ? "verfügbar" : "nicht erreichbar"
                let rem   = f.isRemovableMedia ? " (Wechselmedium)" : ""
                print("\(f.name): \(avail)\(rem)")
            }
        }
        return 0

    case "set":
        // Entspricht toggleAutoSync / setImportDestination in der App (nur das Feld, kein Rescan).
        let usage = "Verwendung: iphoto-cli watched set <name|id> [--auto-sync on|off] [--import-dest <pfad>|--clear-import-dest] [--json]\n"
        var positionals: [String] = []
        var autoSync: Bool? = nil
        var importDest: String? = nil
        var clearDest = false
        var i = 1
        while i < args.count {
            let a = args[i]
            switch a {
            case "--auto-sync":
                i += 1
                guard i < args.count else { fputs("Fehler: --auto-sync braucht on|off\n", stderr); return 1 }
                switch args[i].lowercased() {
                case "on", "true", "1":   autoSync = true
                case "off", "false", "0": autoSync = false
                default:
                    fputs("Fehler: --auto-sync erlaubt: on|off (war '\(args[i])')\n", stderr); return 1
                }
            case "--import-dest":
                i += 1
                guard i < args.count else { fputs("Fehler: --import-dest braucht einen Pfad\n", stderr); return 1 }
                importDest = URL(fileURLWithPath: args[i]).standardizedFileURL.path
            case "--clear-import-dest":
                clearDest = true
            case "--json":
                break
            default:
                if a.hasPrefix("--") { fputs("Fehler: Unbekannte Option '\(a)'\n", stderr); return 1 }
                positionals.append(a)
            }
            i += 1
        }
        guard positionals.count == 1 else { fputs(usage, stderr); return 1 }
        guard autoSync != nil || importDest != nil || clearDest else {
            fputs("Fehler: Nichts zu ändern — --auto-sync, --import-dest oder --clear-import-dest angeben\n", stderr)
            return 1
        }
        guard !(importDest != nil && clearDest) else {
            fputs("Fehler: --import-dest und --clear-import-dest schließen sich aus\n", stderr); return 1
        }
        if let dest = importDest {
            var isDir: ObjCBool = false
            guard FileManager.default.fileExists(atPath: dest, isDirectory: &isDir), isDir.boolValue else {
                fputs("Fehler: Import-Ziel ist kein vorhandenes Verzeichnis: \(dest)\n", stderr); return 1
            }
        }
        let query = positionals[0]
        var folders = loadWatchedFoldersList()
        guard let idx = folders.firstIndex(where: {
            $0.id.uuidString.lowercased() == query.lowercased() ||
            $0.name.lowercased() == query.lowercased() ||
            $0.bookmarkPath == query
        }) else {
            fputs("Fehler: Ordner '\(query)' nicht gefunden\n", stderr)
            return 1
        }
        var folder = folders[idx]
        let before = (folder.autoSync, folder.importDestinationPath)
        if let v = autoSync { folder.autoSync = v }
        if let dest = importDest { folder.importDestinationPath = dest }
        if clearDest { folder.importDestinationPath = nil }
        let changed = before.0 != folder.autoSync || before.1 != folder.importDestinationPath
        if changed {
            folders[idx] = folder
            saveWatchedFoldersList(folders)
        }
        if jsonMode {
            let obj: [String: Any] = ["id": folder.id.uuidString, "name": folder.name,
                                      "auto_sync": folder.autoSync,
                                      "import_dest": folder.importDestinationPath.map { $0 as Any } ?? NSNull(),
                                      "changed": changed, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            let sync = folder.autoSync ? "an" : "aus"
            let dest = folder.importDestinationPath ?? "(keins)"
            print("\(folder.name): Auto-Sync \(sync), Import-Ziel \(dest)\(changed ? "" : " — unverändert")")
        }
        return 0

    default:
        fputs("Fehler: Unbekannter watched-Unterbefehl '\(sub)'. Erlaubt: list, add, remove, check, set\n", stderr)
        return 1
    }
}
