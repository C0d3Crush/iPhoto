import Foundation

// MARK: - SmartFolder

private func smartFolderFileURL() -> URL {
    if let dbPath = envDBPath() {
        return URL(fileURLWithPath: dbPath).deletingLastPathComponent()
            .appendingPathComponent("smartFolders.json")
    }
    return FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("iPhoto/smartFolders.json")
}

private func loadSmartFolders() -> [SmartFolder] {
    guard let data = try? Data(contentsOf: smartFolderFileURL()),
          let arr  = try? JSONDecoder().decode([SmartFolder].self, from: data)
    else { return [] }
    return arr
}

private func saveSmartFolders(_ folders: [SmartFolder]) -> Bool {
    let url = smartFolderFileURL()
    try? FileManager.default.createDirectory(at: url.deletingLastPathComponent(),
                                             withIntermediateDirectories: true)
    guard let data = try? JSONEncoder().encode(folders) else { return false }
    return (try? data.write(to: url)) != nil
}

private func parseSFCriteria(_ args: [String]) -> [SmartFolderCriterion] {
    var criteria: [SmartFolderCriterion] = []
    if let idx = args.firstIndex(of: "--rating-min"), idx + 1 < args.count {
        if let n = Int(args[idx + 1]), n >= 0, n <= 5 {
            var c = SmartFolderCriterion()
            c.attribute = .rating; c.op = .greaterThan; c.ratingValue = n
            criteria.append(c)
        } else {
            fputs("Fehler: --rating-min muss zwischen 0 und 5 liegen (angegeben: \(args[idx + 1]))\n", stderr)
        }
    }
    if let idx = args.firstIndex(of: "--flag"), idx + 1 < args.count,
       let f = FlagStatus(rawValue: args[idx + 1].lowercased()) {
        var c = SmartFolderCriterion()
        c.attribute = .flag; c.op = .isExact; c.flagValue = f
        criteria.append(c)
    }
    if let idx = args.firstIndex(of: "--color"), idx + 1 < args.count,
       let col = ColorLabel(rawValue: args[idx + 1].lowercased()) {
        var c = SmartFolderCriterion()
        c.attribute = .colorLabel; c.op = .isExact; c.colorValue = col
        criteria.append(c)
    }
    return criteria
}

func runSmartFolder(_ args: [String]) -> Int32 {
    guard let sub = args.first else {
        fputs("Verwendung: iphoto-cli smartfolder list|query|create|update|rename|delete|sync|sql|count [opts]\n", stderr)
        return 1
    }
    let subArgs  = Array(args.dropFirst())
    let jsonMode = args.contains("--json")

    switch sub {
    case "list":
        let folders = loadSmartFolders()
        if jsonMode {
            let items = folders.map { ["id": $0.id.uuidString, "name": $0.name] }
            if let data = try? JSONSerialization.data(withJSONObject: items),
               let str = String(data: data, encoding: .utf8) { print(str) }
            else { print("[]") }
        } else {
            if folders.isEmpty { print("(keine Smart-Ordner)") }
            else { folders.forEach { print("[\($0.id.uuidString)] \($0.name)") } }
        }
        return 0

    case "query":
        guard let name = subArgs.first(where: { !$0.hasPrefix("--") }) else {
            fputs("Verwendung: iphoto-cli smartfolder query <name> [--json]\n", stderr)
            return 1
        }
        guard let sf = loadSmartFolders().first(where: { $0.name == name }) else {
            fputs("Fehler: Smart-Ordner '\(name)' nicht gefunden\n", stderr)
            return 1
        }
        let catalog = CatalogStore(dbPath: envDBPath())
        guard let paths = catalog.orderedPathsForSmartFolder(sf) else {
            fputs("Fehler: Smart-Ordner enthält nicht ausführbare Kriterien (runtime-only)\n", stderr)
            return 1
        }
        if jsonMode {
            if let data = try? JSONSerialization.data(withJSONObject: paths),
               let str = String(data: data, encoding: .utf8) { print(str) }
            else { print("[]") }
        } else {
            if paths.isEmpty { print("(keine Treffer)") }
            else { paths.forEach { print($0) } }
        }
        return 0

    case "create":
        guard let name = subArgs.first(where: { !$0.hasPrefix("--") }) else {
            fputs("Verwendung: iphoto-cli smartfolder create <name> [--rating-min N] [--flag pick|reject] [--color red|yellow|green|blue] [--json]\n", stderr)
            return 1
        }
        var folders = loadSmartFolders()
        guard !folders.contains(where: { $0.name == name }) else {
            fputs("Fehler: Smart-Ordner '\(name)' existiert bereits\n", stderr)
            return 1
        }
        var sf = SmartFolder(name: name)
        sf.criteria = parseSFCriteria(subArgs)
        folders.append(sf)
        guard saveSmartFolders(folders) else {
            fputs("Fehler: Konnte Smart-Ordner nicht speichern\n", stderr)
            return 1
        }
        if jsonMode {
            if let data = try? JSONEncoder().encode(sf),
               let str = String(data: data, encoding: .utf8) { print(str) }
        } else {
            print("Smart-Ordner erstellt: [\(sf.id.uuidString)] \(name)")
        }
        return 0

    case "update":
        let positional = subArgs.filter { !$0.hasPrefix("--") }
        guard let name = positional.first else {
            fputs("Verwendung: iphoto-cli smartfolder update <name> [--rating-min N] [--flag pick|reject] [--color red|yellow|green|blue]\n", stderr)
            return 1
        }
        var folders = loadSmartFolders()
        guard let idx = folders.firstIndex(where: { $0.name == name }) else {
            fputs("Fehler: Smart-Ordner '\(name)' nicht gefunden\n", stderr)
            return 1
        }
        folders[idx].criteria = parseSFCriteria(subArgs)
        guard saveSmartFolders(folders) else {
            fputs("Fehler: Konnte Smart-Ordner nicht speichern\n", stderr)
            return 1
        }
        if jsonMode {
            if let data = try? JSONEncoder().encode(folders[idx]),
               let str = String(data: data, encoding: .utf8) { print(str) }
        } else {
            print("Smart-Ordner aktualisiert: \(name)")
        }
        return 0

    case "rename":
        let positional = subArgs.filter { !$0.hasPrefix("--") }
        guard positional.count >= 2 else {
            fputs("Verwendung: iphoto-cli smartfolder rename <alter-name> <neuer-name>\n", stderr)
            return 1
        }
        let oldName = positional[0]; let newName = positional[1]
        var folders = loadSmartFolders()
        guard let idx = folders.firstIndex(where: { $0.name == oldName }) else {
            fputs("Fehler: Smart-Ordner '\(oldName)' nicht gefunden\n", stderr)
            return 1
        }
        guard !folders.contains(where: { $0.name == newName }) else {
            fputs("Fehler: Smart-Ordner '\(newName)' existiert bereits\n", stderr)
            return 1
        }
        folders[idx].name = newName
        guard saveSmartFolders(folders) else {
            fputs("Fehler: Konnte Smart-Ordner nicht speichern\n", stderr)
            return 1
        }
        if jsonMode {
            let obj: [String: Any] = ["old_name": oldName, "new_name": newName, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Smart-Ordner umbenannt: \(oldName) → \(newName)")
        }
        return 0

    case "delete":
        guard let name = subArgs.first(where: { !$0.hasPrefix("--") }) else {
            fputs("Verwendung: iphoto-cli smartfolder delete <name>\n", stderr)
            return 1
        }
        var folders = loadSmartFolders()
        let before = folders.count
        folders.removeAll { $0.name == name }
        guard folders.count < before else {
            fputs("Fehler: Smart-Ordner '\(name)' nicht gefunden\n", stderr)
            return 1
        }
        guard saveSmartFolders(folders) else {
            fputs("Fehler: Konnte Smart-Ordner nicht speichern\n", stderr)
            return 1
        }
        let jsonDelete = subArgs.contains("--json")
        if jsonDelete {
            let obj: [String: Any] = ["name": name, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Smart-Ordner gelöscht: \(name)")
        }
        return 0

    case "sync":
        let catalog = CatalogStore(dbPath: envDBPath())
        let targetName = subArgs.first(where: { !$0.hasPrefix("--") })
        let folders = loadSmartFolders()
        let toSync = targetName.map { n in folders.filter { $0.name == n } } ?? folders
        if let name = targetName, toSync.isEmpty {
            fputs("Fehler: Smart-Ordner '\(name)' nicht gefunden\n", stderr)
            return 1
        }
        var synced: [[String: Any]] = []
        for sf in toSync {
            guard let paths = catalog.orderedPathsForSmartFolder(sf) else { continue }
            let urls = paths.map { URL(fileURLWithPath: $0) }
            SmartFolderFileSync.sync(sf, matchingURLs: urls)
            synced.append(["name": sf.name, "count": paths.count])
        }
        if jsonMode {
            let obj: [String: Any] = ["synced": synced, "total": synced.count, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: .prettyPrinted),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            if synced.isEmpty { print("(keine synchronisierbaren Smart-Ordner)") }
            else {
                for s in synced { print("Sync: \(s["name"]!)  (\(s["count"]!) Bilder)") }
                let dir = SmartFolderFileSync.root.path
                print("Symlinks unter: \(dir)")
            }
        }
        return 0

    case "sql":
        // Zeigt das vom SmartFolderSQLGenerator erzeugte SQL — Debugging für Smart-Ordner-Regeln.
        guard let name = subArgs.first(where: { !$0.hasPrefix("--") }) else {
            fputs("Verwendung: iphoto-cli smartfolder sql <name> [--count] [--json]\n", stderr)
            return 1
        }
        guard let sf = loadSmartFolders().first(where: { $0.name == name }) else {
            fputs("Fehler: Smart-Ordner '\(name)' nicht gefunden\n", stderr)
            return 1
        }
        let countMode = subArgs.contains("--count")
        let version = (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String) ?? "cli"
        let sql = countMode
            ? SmartFolderSQLGenerator.generateCount(for: sf)
            : SmartFolderSQLGenerator.generate(for: sf, version: version)
        let runtimeOnly = SmartFolderSQLGenerator.hasRuntimeOnlyCriteria(sf)
        if jsonMode {
            let obj: [String: Any] = ["name": sf.name, "id": sf.id.uuidString,
                                      "kind": countMode ? "count" : "select",
                                      "criteria": sf.criteria.count,
                                      "matchAll": sf.matchAll,
                                      "runtimeOnly": runtimeOnly,
                                      "sql": sql]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print(sql)
            if runtimeOnly {
                fputs("Hinweis: enthält Laufzeit-Kriterien — SQL ist nicht vollständig ausführbar\n", stderr)
            }
        }
        return 0

    case "count":
        // Sidebar-Badge-Zähler (COUNT-Query ohne ORDER BY/LIMIT) für einen oder alle Smart-Ordner.
        let targetName = subArgs.first(where: { !$0.hasPrefix("--") })
        let folders = loadSmartFolders()
        let selected = targetName.map { n in folders.filter { $0.name == n } } ?? folders
        if let name = targetName, selected.isEmpty {
            fputs("Fehler: Smart-Ordner '\(name)' nicht gefunden\n", stderr)
            return 1
        }
        let catalog = CatalogStore(dbPath: envDBPath())
        let t0 = Date()
        var rows: [[String: Any]] = []
        rows.reserveCapacity(selected.count)
        for sf in selected {
            var row: [String: Any] = ["name": sf.name, "id": sf.id.uuidString]
            if let n = catalog.countForSmartFolder(sf) {
                row["count"] = n
                row["runtimeOnly"] = false
            } else {
                row["count"] = NSNull()
                row["runtimeOnly"] = true
            }
            rows.append(row)
        }
        let ms = Int(Date().timeIntervalSince(t0) * 1000)
        if jsonMode {
            let obj: [String: Any] = ["folders": rows, "total": rows.count, "ms": ms]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            if rows.isEmpty { print("(keine Smart-Ordner)") }
            for r in rows {
                let c = (r["count"] as? Int).map { String($0) } ?? "– (Laufzeit-Kriterien)"
                print("\(r["name"]!): \(c)")
            }
        }
        return 0

    default:
        fputs("Verwendung: iphoto-cli smartfolder list|query|create|update|rename|delete|sync|sql|count [opts]\n", stderr)
        return 1
    }
}
