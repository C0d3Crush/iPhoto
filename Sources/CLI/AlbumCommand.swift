import Foundation

// MARK: - Album

func runAlbum(_ args: [String]) -> Int32 {
    let sub = args.first ?? ""
    let jsonMode = args.contains("--json")
    let catalog = CatalogStore(dbPath: envDBPath())

    switch sub {
    case "list":
        let albums = catalog.allAlbums()
        if jsonMode {
            let arr = albums.map { ["id": $0.id, "name": $0.name] }
            if let d = try? JSONSerialization.data(withJSONObject: arr, options: .prettyPrinted),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            if albums.isEmpty { print("(keine Alben)") }
            else { albums.forEach { print("\($0.id)  \($0.name)") } }
        }
        return 0

    case "create":
        guard let name = args.dropFirst().first(where: { !$0.hasPrefix("-") }), !name.isEmpty else {
            fputs("Verwendung: iphoto-cli album create <name>\n", stderr); return 1
        }
        let id = UUID().uuidString
        catalog.saveAlbum(id: id, name: name)
        if jsonMode {
            if let d = try? JSONSerialization.data(withJSONObject: ["id": id, "name": name]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Album erstellt: \(id)  \(name)")
        }
        return 0

    case "delete":
        guard let id = args.dropFirst().first(where: { !$0.hasPrefix("-") }) else {
            fputs("Verwendung: iphoto-cli album delete <id>\n", stderr); return 1
        }
        catalog.deleteAlbum(id: id)
        if jsonMode {
            let obj: [String: Any] = ["id": id, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: []),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Album gelöscht: \(id)")
        }
        return 0

    case "add":
        let positional = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard positional.count >= 2 else {
            fputs("Verwendung: iphoto-cli album add <album-id> <bild1> [<bild2>...]\n", stderr); return 1
        }
        let albumID = positional[0]
        let paths = Array(positional.dropFirst())
        for (i, p) in paths.enumerated() { catalog.addImage(path: p, toAlbum: albumID, order: i) }
        if jsonMode {
            let obj: [String: Any] = ["album_id": albumID, "count": paths.count, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("\(paths.count) Bild(er) zu Album \(albumID) hinzugefügt")
        }
        return 0

    case "remove":
        let positional = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard positional.count >= 2 else {
            fputs("Verwendung: iphoto-cli album remove <album-id> <bild1> [<bild2>...]\n", stderr); return 1
        }
        let albumID = positional[0]
        let paths = Array(positional.dropFirst())
        for p in paths { catalog.removeImage(path: p, fromAlbum: albumID) }
        if jsonMode {
            let obj: [String: Any] = ["album_id": albumID, "count": paths.count, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("\(paths.count) Bild(er) aus Album \(albumID) entfernt")
        }
        return 0

    case "images":
        guard let id = args.dropFirst().first(where: { !$0.hasPrefix("-") }) else {
            fputs("Verwendung: iphoto-cli album images <album-id> [--json]\n", stderr); return 1
        }
        let paths = catalog.images(inAlbum: id)
        if jsonMode {
            if let d = try? JSONSerialization.data(withJSONObject: paths, options: .prettyPrinted),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            if paths.isEmpty { print("(leer)") }
            else { paths.forEach { print($0) } }
        }
        return 0

    case "reorder":
        let positional = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard positional.count >= 2 else {
            fputs("Verwendung: iphoto-cli album reorder <album-id> <bild1> [<bild2>...]\n", stderr); return 1
        }
        let albumID = positional[0]
        let paths = Array(positional.dropFirst())
        for (i, p) in paths.enumerated() { catalog.setSortOrder(albumID: albumID, path: p, order: i) }
        if jsonMode {
            let obj: [String: Any] = ["album_id": albumID, "count": paths.count, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("\(paths.count) Bild(er) in Album \(albumID) neu sortiert")
        }
        return 0

    case "rename":
        let positional = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard positional.count >= 2 else {
            fputs("Verwendung: iphoto-cli album rename <album-id|name> <neuer-name> [--json]\n", stderr); return 1
        }
        let key = positional[0]
        let newName = positional[1].trimmingCharacters(in: .whitespaces)
        guard !newName.isEmpty else {
            fputs("Fehler: Neuer Name darf nicht leer sein\n", stderr); return 1
        }
        let albums = catalog.allAlbums()
        guard let album = albums.first(where: { $0.id == key }) ?? albums.first(where: { $0.name == key }) else {
            fputs("Fehler: Album nicht gefunden: \(key)\n", stderr); return 1
        }
        catalog.saveAlbum(id: album.id, name: newName)
        if jsonMode {
            let obj: [String: Any] = ["id": album.id, "old_name": album.name, "name": newName, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Album umbenannt: \(album.name) → \(newName)")
        }
        return 0

    case "export":
        // Kopiert alle Bilder eines Albums (in Album-Reihenfolge) in einen Zielordner.
        var key: String? = nil
        var outDir: String? = nil
        var dryRun = false
        var overwrite = false
        var i = 1
        while i < args.count {
            let a = args[i]
            switch a {
            case "--output-dir":
                i += 1
                guard i < args.count else { fputs("Fehler: --output-dir braucht einen Pfad\n", stderr); return 1 }
                outDir = args[i]
            case "--dry-run": dryRun = true
            case "--overwrite": overwrite = true
            case "--json": break
            default:
                if a.hasPrefix("-") { fputs("Fehler: Unbekannte Option: \(a)\n", stderr); return 1 }
                if key == nil { key = a }
                else { fputs("Fehler: Unerwartetes Argument: \(a)\n", stderr); return 1 }
            }
            i += 1
        }
        guard let albumKey = key, let dest = outDir, !dest.isEmpty else {
            fputs("Verwendung: iphoto-cli album export <album-id|name> --output-dir <ordner> [--dry-run] [--overwrite] [--json]\n", stderr)
            return 1
        }
        let albums = catalog.allAlbums()
        guard let album = albums.first(where: { $0.id == albumKey }) ?? albums.first(where: { $0.name == albumKey }) else {
            fputs("Fehler: Album nicht gefunden: \(albumKey)\n", stderr); return 1
        }
        let fm = FileManager.default
        let destURL = URL(fileURLWithPath: (dest as NSString).expandingTildeInPath)
        if !dryRun {
            do { try fm.createDirectory(at: destURL, withIntermediateDirectories: true) }
            catch {
                fputs("Fehler: Zielordner kann nicht angelegt werden: \(error.localizedDescription)\n", stderr); return 1
            }
        }
        var copied: [String] = []
        var skipped: [String] = []
        var missing: [String] = []
        var failed: [String] = []
        var usedNames = Set<String>()
        for p in catalog.images(inAlbum: album.id) {
            guard fm.fileExists(atPath: p) else { missing.append(p); continue }
            let name = uniqueExportName((p as NSString).lastPathComponent, used: &usedNames)
            let target = destURL.appendingPathComponent(name)
            if fm.fileExists(atPath: target.path) {
                if !overwrite { skipped.append(p); continue }
                if !dryRun { try? fm.removeItem(at: target) }
            }
            if dryRun { copied.append(p); continue }
            do { try fm.copyItem(at: URL(fileURLWithPath: p), to: target); copied.append(p) }
            catch { failed.append(p) }
        }
        if jsonMode {
            let obj: [String: Any] = [
                "album_id": album.id, "name": album.name, "output_dir": destURL.path,
                "dry_run": dryRun, "copied": copied.count, "skipped": skipped.count,
                "missing": missing.count, "failed": failed.count,
                "paths": copied, "ok": failed.isEmpty
            ]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            let verb = dryRun ? "würden kopiert" : "kopiert"
            print("Album \(album.name): \(copied.count) \(verb), \(skipped.count) übersprungen, \(missing.count) fehlend, \(failed.count) Fehler → \(destURL.path)")
        }
        return failed.isEmpty ? 0 : 1

    case "duplicate":
        // album duplicate <album-id|name> <neuer-name> [--json] — Kopie mit gleicher Bildreihenfolge
        let positional = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard positional.count == 2 else {
            fputs("Verwendung: iphoto-cli album duplicate <album-id|name> <neuer-name> [--json]\n", stderr); return 1
        }
        let newName = positional[1].trimmingCharacters(in: .whitespaces)
        guard !newName.isEmpty else {
            fputs("Fehler: Neuer Name darf nicht leer sein\n", stderr); return 1
        }
        let albums = catalog.allAlbums()
        guard let src = albums.first(where: { $0.id == positional[0] }) ?? albums.first(where: { $0.name == positional[0] }) else {
            fputs("Fehler: Album nicht gefunden: \(positional[0])\n", stderr); return 1
        }
        let newID = UUID().uuidString
        let paths = catalog.images(inAlbum: src.id)
        catalog.saveAlbum(id: newID, name: newName)
        for (i, p) in paths.enumerated() { catalog.addImage(path: p, toAlbum: newID, order: i) }
        if jsonMode {
            let obj: [String: Any] = ["id": newID, "name": newName, "source_id": src.id,
                                      "source_name": src.name, "count": paths.count, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Album dupliziert: \(src.name) → \(newName) (\(paths.count) Bild(er), \(newID))")
        }
        return 0

    case "merge":
        // album merge <quelle> <ziel> [--keep-source] [--dry-run] [--json]
        // Hängt Bilder der Quelle (ohne Duplikate) ans Ziel an; Quelle wird danach gelöscht.
        let keepSource = args.contains("--keep-source")
        let dryRun = args.contains("--dry-run")
        let known: Set<String> = ["--keep-source", "--dry-run", "--json"]
        if let bad = args.dropFirst().first(where: { $0.hasPrefix("-") && !known.contains($0) }) {
            fputs("Fehler: Unbekannte Option: \(bad)\n", stderr); return 1
        }
        let positional = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard positional.count == 2 else {
            fputs("Verwendung: iphoto-cli album merge <quelle-id|name> <ziel-id|name> [--keep-source] [--dry-run] [--json]\n", stderr); return 1
        }
        let albums = catalog.allAlbums()
        func find(_ key: String) -> (id: String, name: String)? {
            albums.first(where: { $0.id == key }) ?? albums.first(where: { $0.name == key })
        }
        guard let src = find(positional[0]) else {
            fputs("Fehler: Quell-Album nicht gefunden: \(positional[0])\n", stderr); return 1
        }
        guard let dst = find(positional[1]) else {
            fputs("Fehler: Ziel-Album nicht gefunden: \(positional[1])\n", stderr); return 1
        }
        guard src.id != dst.id else {
            fputs("Fehler: Quelle und Ziel sind dasselbe Album\n", stderr); return 1
        }
        let dstPaths = catalog.images(inAlbum: dst.id)
        var seen = Set(dstPaths)
        var added: [String] = []
        var already = 0
        for p in catalog.images(inAlbum: src.id) {
            if seen.insert(p).inserted { added.append(p) } else { already += 1 }
        }
        if !dryRun {
            for (i, p) in added.enumerated() { catalog.addImage(path: p, toAlbum: dst.id, order: dstPaths.count + i) }
            if !keepSource { catalog.deleteAlbum(id: src.id) }
        }
        let sourceDeleted = !dryRun && !keepSource
        if jsonMode {
            let obj: [String: Any] = ["source_id": src.id, "source_name": src.name,
                                      "target_id": dst.id, "target_name": dst.name,
                                      "added": added.count, "already_present": already,
                                      "target_count": dstPaths.count + added.count,
                                      "source_deleted": sourceDeleted, "dry_run": dryRun, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            let prefix = dryRun ? "[dry-run] " : ""
            print("\(prefix)\(src.name) → \(dst.name): \(added.count) Bild(er) hinzugefügt, \(already) bereits vorhanden")
            if sourceDeleted { print("Quell-Album gelöscht: \(src.name)") }
        }
        return 0

    case "move":
        // Album der App-Seitenleiste (albums.json) in einen Album-Ordner hängen oder auf die Root-Ebene holen
        let usage = "Verwendung: iphoto-cli album move <album-id|name> --folder <ordner-id|name> | --root [--json]\n"
        var positionals: [String] = []
        var folderQuery: String? = nil
        var toRoot = false
        var i = 1
        while i < args.count {
            let a = args[i]
            switch a {
            case "--folder":
                guard i + 1 < args.count else { fputs(usage, stderr); return 1 }
                folderQuery = args[i + 1]
                i += 1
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
        guard positionals.count == 1, (folderQuery != nil) != toRoot else { fputs(usage, stderr); return 1 }
        guard var albums = loadJSONAlbums() else {
            fputs("Keine albums.json gefunden\n", stderr); return 1
        }
        guard let idx = jsonAlbumIndex(albums, query: positionals[0]) else {
            fputs("Fehler: Album '\(positionals[0])' nicht gefunden\n", stderr); return 1
        }
        var newParent: UUID? = nil
        var targetName = "Root-Ebene"
        if let fq = folderQuery {
            let q = fq.lowercased()
            guard let folder = loadAlbumFoldersList().first(where: {
                $0.id.uuidString.lowercased() == q || $0.name.lowercased() == q
            }) else {
                fputs("Fehler: Album-Ordner '\(fq)' nicht gefunden\n", stderr); return 1
            }
            newParent = folder.id
            targetName = folder.name
        }
        let changed = albums[idx].parentID != newParent
        if changed {
            albums[idx].parentID = newParent
            guard saveJSONAlbums(albums) else {
                fputs("Fehler: albums.json konnte nicht geschrieben werden\n", stderr); return 1
            }
        }
        if jsonMode {
            let obj: [String: Any] = ["id": albums[idx].id.uuidString, "name": albums[idx].name,
                                      "parent_id": newParent.map { $0.uuidString as Any } ?? NSNull(),
                                      "changed": changed, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Album verschoben: \(albums[idx].name) → \(targetName)\(changed ? "" : " (unverändert)")")
        }
        return 0

    case "describe":
        // Beschreibung eines Albums (albums.json) lesen, setzen (--set) oder löschen (--clear)
        let usage = "Verwendung: iphoto-cli album describe <album-id|name> [--set <text> | --clear] [--json]\n"
        var positionals: [String] = []
        var newText: String? = nil
        var clear = false
        var i = 1
        while i < args.count {
            let a = args[i]
            switch a {
            case "--set":
                guard i + 1 < args.count else { fputs(usage, stderr); return 1 }
                newText = args[i + 1]
                i += 1
            case "--clear":
                clear = true
            case "--json":
                break
            default:
                if a.hasPrefix("--") { fputs("Fehler: Unbekannte Option '\(a)'\n", stderr); return 1 }
                positionals.append(a)
            }
            i += 1
        }
        guard positionals.count == 1, !(newText != nil && clear) else { fputs(usage, stderr); return 1 }
        guard var albums = loadJSONAlbums() else {
            fputs("Keine albums.json gefunden\n", stderr); return 1
        }
        guard let idx = jsonAlbumIndex(albums, query: positionals[0]) else {
            fputs("Fehler: Album '\(positionals[0])' nicht gefunden\n", stderr); return 1
        }
        var changed = false
        if newText != nil || clear {
            // Wie in der App: leerer Text bedeutet "keine Beschreibung"
            let trimmed = (newText ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            let value: String? = trimmed.isEmpty ? nil : trimmed
            changed = albums[idx].albumDescription != value
            if changed {
                albums[idx].albumDescription = value
                guard saveJSONAlbums(albums) else {
                    fputs("Fehler: albums.json konnte nicht geschrieben werden\n", stderr); return 1
                }
            }
        }
        let desc = albums[idx].albumDescription
        if jsonMode {
            let obj: [String: Any] = ["id": albums[idx].id.uuidString, "name": albums[idx].name,
                                      "description": desc.map { $0 as Any } ?? NSNull(),
                                      "changed": changed, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else if newText != nil || clear {
            print("Beschreibung von '\(albums[idx].name)' \(desc == nil ? "gelöscht" : "gesetzt")\(changed ? "" : " (unverändert)")")
        } else {
            print(desc ?? "(keine Beschreibung)")
        }
        return 0

    case "purge-stale":
        // Remove references to deleted files from all albums; --dry-run only reports.
        // Files on unmounted volumes are kept, as in `catalog prune`.
        let dryRun = args.contains("--dry-run")
        let albumsURL = envAlbumsJSONURL()
        guard let data = try? Data(contentsOf: albumsURL),
              var albums = try? JSONDecoder().decode([Album].self, from: data) else {
            fputs("Keine albums.json gefunden\n", stderr); return 1
        }
        var removed = 0
        var offlineKept = 0
        var changedAlbumIDs: [String] = []
        for idx in albums.indices {
            var dead = Set<URL>()
            for url in albums[idx].photoURLs {
                switch MissingFile.status(path: url.path) {
                case .present: break
                case .offline: offlineKept += 1
                case .deleted: dead.insert(url)
                }
            }
            if !dead.isEmpty {
                changedAlbumIDs.append(albums[idx].id.uuidString)
                removed += dead.count
                if !dryRun { albums[idx].photoURLs.removeAll { dead.contains($0) } }
            }
        }
        if !dryRun && removed > 0 {
            if let out = try? JSONEncoder().encode(albums) { try? out.write(to: albumsURL) }
        }
        if jsonMode {
            let obj: [String: Any] = ["removed": removed, "offline_kept": offlineKept, "albums_changed": changedAlbumIDs, "dry_run": dryRun]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: .prettyPrinted),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            if removed == 0 { print("Keine veralteten Verweise gefunden.") }
            else { print("\(dryRun ? "[dry-run] " : "")\(removed) veraltete Verweis(e) in \(changedAlbumIDs.count) Album(en) \(dryRun ? "gefunden" : "entfernt").") }
            if offlineKept > 0 { print("\(offlineKept) Verweis(e) auf nicht eingehängte Laufwerke behalten.") }
        }
        return 0

    default:
        fputs("Verwendung: iphoto-cli album list|create|delete|add|remove|images|reorder|rename|export|duplicate|merge|move|describe|purge-stale\n", stderr)
        return 1
    }
}
