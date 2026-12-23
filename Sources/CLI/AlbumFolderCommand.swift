import Foundation

// MARK: - AlbumFolder

private func albumFoldersFileURL() -> URL {
    libraryFileURL("albumFolders.json", override: "IPHOTO_ALBUMFOLDERS_FILE")
}

func loadAlbumFoldersList() -> [AlbumFolder] {
    guard let data = try? Data(contentsOf: albumFoldersFileURL()) else { return [] }
    return (try? JSONDecoder().decode([AlbumFolder].self, from: data)) ?? []
}

private func saveAlbumFoldersList(_ folders: [AlbumFolder]) {
    let url = albumFoldersFileURL()
    try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(),
                                             withIntermediateDirectories: true)
    if let data = try? JSONEncoder().encode(folders) { try? data.write(to: url, options: .atomic) }
}

func runAlbumFolder(_ args: [String]) -> Int32 {
    let sub = args.first ?? "list"
    let jsonMode = args.contains("--json")

    switch sub {
    case "list":
        let folders = loadAlbumFoldersList()
        if jsonMode {
            let arr: [[String: Any]] = folders.map { f in
                var d: [String: Any] = ["id": f.id.uuidString, "name": f.name]
                if let p = f.parentID { d["parent_id"] = p.uuidString }
                return d
            }
            if let data = try? JSONSerialization.data(withJSONObject: arr, options: .prettyPrinted),
               let s = String(data: data, encoding: .utf8) { print(s) }
        } else {
            if folders.isEmpty { print("Keine Album-Ordner vorhanden.") }
            for f in folders {
                let parent = f.parentID.map { " (in: \($0.uuidString.prefix(8))…)" } ?? ""
                print("[\(f.id.uuidString.prefix(8))…]  \(f.name)\(parent)")
            }
        }
        return 0

    case "create":
        let positionals = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard let name = positionals.first else {
            fputs("Verwendung: iphoto-cli albumfolder create <name> [--parent <id>] [--json]\n", stderr); return 1
        }
        var folders = loadAlbumFoldersList()
        var parentID: UUID? = nil
        if let pIdx = args.firstIndex(of: "--parent") {
            guard pIdx + 1 < args.count, let id = UUID(uuidString: args[pIdx + 1]),
                  folders.contains(where: { $0.id == id }) else {
                fputs("Fehler: --parent braucht die ID eines vorhandenen Album-Ordners\n", stderr); return 1
            }
            parentID = id
        }
        guard !folders.contains(where: { $0.parentID == parentID && $0.name.lowercased() == name.lowercased() }) else {
            fputs("Fehler: Album-Ordner '\(name)' existiert auf dieser Ebene bereits\n", stderr); return 1
        }
        let newFolder = AlbumFolder(name: name, parentID: parentID)
        folders.append(newFolder)
        saveAlbumFoldersList(folders)
        if jsonMode {
            let obj: [String: Any] = ["id": newFolder.id.uuidString, "name": newFolder.name, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Ordner erstellt: \(newFolder.name) (\(newFolder.id.uuidString))")
        }
        return 0

    case "rename":
        let positionals = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard positionals.count >= 2 else {
            fputs("Verwendung: iphoto-cli albumfolder rename <id|name> <neuer-name> [--json]\n", stderr); return 1
        }
        let query = positionals[0]; let newName = positionals[1]
        var folders = loadAlbumFoldersList()
        guard let idx = folders.firstIndex(where: {
            $0.id.uuidString.lowercased() == query.lowercased() ||
            $0.name.lowercased() == query.lowercased()
        }) else {
            fputs("Fehler: Album-Ordner '\(query)' nicht gefunden\n", stderr); return 1
        }
        let oldName = folders[idx].name
        guard !folders.contains(where: { $0.id != folders[idx].id && $0.parentID == folders[idx].parentID
                                         && $0.name.lowercased() == newName.lowercased() }) else {
            fputs("Fehler: Album-Ordner '\(newName)' existiert auf dieser Ebene bereits\n", stderr); return 1
        }
        folders[idx].name = newName
        saveAlbumFoldersList(folders)
        if jsonMode {
            let obj: [String: Any] = ["id": folders[idx].id.uuidString, "name": newName, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Ordner umbenannt: \(oldName) → \(newName)")
        }
        return 0

    case "delete":
        let positionals = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard let query = positionals.first else {
            fputs("Verwendung: iphoto-cli albumfolder delete <id|name> [--json]\n", stderr); return 1
        }
        var folders = loadAlbumFoldersList()
        guard let idx = folders.firstIndex(where: {
            $0.id.uuidString.lowercased() == query.lowercased() ||
            $0.name.lowercased() == query.lowercased()
        }) else {
            fputs("Fehler: Album-Ordner '\(query)' nicht gefunden\n", stderr); return 1
        }
        let removed = folders.remove(at: idx)
        // Promote children to parent (match app behaviour)
        let newParent = removed.parentID
        for i in folders.indices where folders[i].parentID == removed.id {
            folders[i].parentID = newParent
        }
        saveAlbumFoldersList(folders)
        // Also promote albums
        // envAlbumsJSONURL respektiert IPHOTO_ALBUMS_JSON — Tests/Skripte fassen die echte albums.json nicht an
        if var albums = loadJSONAlbums() {
            var promoted = false
            for i in albums.indices where albums[i].parentID == removed.id {
                albums[i].parentID = newParent
                promoted = true
            }
            if promoted { _ = saveJSONAlbums(albums) }
        }
        if jsonMode {
            let obj: [String: Any] = ["id": removed.id.uuidString, "name": removed.name, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Ordner gelöscht: \(removed.name)")
        }
        return 0

    case "move":
        // Entspricht moveAlbumFolder in der App: Ziel muss existieren, keine Zyklen.
        let usage = "Verwendung: iphoto-cli albumfolder move <id|name> --parent <id|name> | --root [--json]\n"
        var positionals: [String] = []
        var parentQuery: String? = nil
        var toRoot = false
        var i = 1
        while i < args.count {
            let a = args[i]
            switch a {
            case "--parent":
                i += 1
                guard i < args.count else { fputs("Fehler: --parent braucht <id|name>\n", stderr); return 1 }
                parentQuery = args[i]
            case "--root":
                toRoot = true
            case "--json":
                break
            default:
                if a.hasPrefix("--") { fputs("Fehler: Unbekannte Option '\(a)'\n", stderr); return 1 }
                positionals.append(a)
            }
            i += 1
        }
        guard positionals.count == 1, (parentQuery != nil) != toRoot else { fputs(usage, stderr); return 1 }
        var folders = loadAlbumFoldersList()
        func indexOf(_ query: String) -> Int? {
            let q = query.lowercased()
            return folders.firstIndex(where: { $0.id.uuidString.lowercased() == q || $0.name.lowercased() == q })
        }
        guard let idx = indexOf(positionals[0]) else {
            fputs("Fehler: Album-Ordner '\(positionals[0])' nicht gefunden\n", stderr); return 1
        }
        let folderID = folders[idx].id
        var newParent: UUID? = nil
        if let pq = parentQuery {
            guard let pIdx = indexOf(pq) else {
                fputs("Fehler: Ziel-Ordner '\(pq)' nicht gefunden\n", stderr); return 1
            }
            let targetID = folders[pIdx].id
            guard targetID != folderID else {
                fputs("Fehler: Ordner kann nicht in sich selbst verschoben werden\n", stderr); return 1
            }
            // Zyklus-Schutz: vom Ziel aus die Vorfahren-Kette hochlaufen (O(Tiefe) dank Dictionary)
            var parentByID: [UUID: UUID] = [:]
            for f in folders { if let p = f.parentID { parentByID[f.id] = p } }
            var visited = Set<UUID>()
            var cursor: UUID? = parentByID[targetID]
            while let cur = cursor, visited.insert(cur).inserted {
                if cur == folderID {
                    fputs("Fehler: Ziel '\(folders[pIdx].name)' liegt innerhalb von '\(folders[idx].name)' — Zyklus nicht erlaubt\n", stderr)
                    return 1
                }
                cursor = parentByID[cur]
            }
            newParent = targetID
        }
        let changed = folders[idx].parentID != newParent
        if changed {
            folders[idx].parentID = newParent
            saveAlbumFoldersList(folders)
        }
        if jsonMode {
            let obj: [String: Any] = ["id": folderID.uuidString, "name": folders[idx].name,
                                      "parent_id": newParent.map { $0.uuidString as Any } ?? NSNull(),
                                      "changed": changed, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            let target = newParent.flatMap { p in folders.first(where: { $0.id == p })?.name } ?? "Root-Ebene"
            print("Ordner verschoben: \(folders[idx].name) → \(target)\(changed ? "" : " (unverändert)")")
        }
        return 0

    default:
        fputs("Fehler: Unbekannter albumfolder-Unterbefehl '\(sub)'. Erlaubt: list, create, rename, delete, move\n", stderr)
        return 1
    }
}
