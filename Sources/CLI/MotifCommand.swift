import Foundation

// MARK: - Motif

func runMotif(_ args: [String]) -> Int32 {
    let sub = args.first ?? ""
    let jsonMode = args.contains("--json")
    let catalog = CatalogStore(dbPath: envDBPath())

    switch sub {
    case "get":
        guard let path = args.dropFirst().first(where: { !$0.hasPrefix("-") }) else {
            fputs("Verwendung: iphoto-cli motif get <bildpfad> [--json]\n", stderr); return 1
        }
        let tags = catalog.motifs(forPath: path) ?? []
        if jsonMode {
            let d: [String: Any] = ["path": path, "motifs": tags]
            if let dd = try? JSONSerialization.data(withJSONObject: d, options: .prettyPrinted),
               let s = String(data: dd, encoding: .utf8) { print(s) }
        } else {
            if tags.isEmpty { print("(keine Motiv-Tags)") }
            else { print(tags.joined(separator: ", ")) }
        }
        return 0

    case "list":
        guard args.dropFirst().allSatisfy({ $0 == "--json" }) else {
            fputs("Verwendung: iphoto-cli motif list [--json]\n", stderr); return 1
        }
        let all = catalog.allMotifs()
        if jsonMode {
            let arr = all.map { ["path": $0.path, "motifs": $0.tags] as [String: Any] }
            if let d = try? JSONSerialization.data(withJSONObject: arr, options: .prettyPrinted),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            if all.isEmpty { print("(keine Motiv-Tags im Katalog)") }
            else { all.forEach { print("\($0.path)  \($0.tags.joined(separator: ","))") } }
        }
        return 0

    case "set":
        // motif set <bildpfad> <tag1,tag2,...> — manuelle Korrektur der Motiv-Tags.
        let positional = args.dropFirst().filter { !$0.hasPrefix("--") }
        guard positional.count >= 2 else {
            fputs("Verwendung: iphoto-cli motif set <bildpfad> <tag1,tag2,...> [--json]\n", stderr); return 1
        }
        let path = positional[positional.startIndex]
        guard catalog.image(forPath: path) != nil else {
            fputs("Fehler: Bild nicht im Katalog: \(path)\n", stderr); return 1
        }
        // Normalisieren: trimmen, lowercase, leere entfernen, Reihenfolge-stabil deduplizieren.
        var seen = Set<String>()
        let tags = positional.dropFirst()
            .flatMap { $0.split(separator: ",") }
            .map { $0.trimmingCharacters(in: .whitespaces).lowercased() }
            .filter { !$0.isEmpty && seen.insert($0).inserted }
        catalog.upsertMotifs(path: path, tags: tags)
        if jsonMode {
            let d: [String: Any] = ["path": path, "motifs": tags, "ok": true]
            if let dd = try? JSONSerialization.data(withJSONObject: d, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: dd, encoding: .utf8) { print(s) }
        } else {
            print(tags.isEmpty ? "Motiv-Tags geleert: \(path)" : "Motiv-Tags gesetzt: \(tags.joined(separator: ", "))")
        }
        return 0

    case "find":
        guard let tag = args.dropFirst().first(where: { !$0.hasPrefix("-") })?
                .trimmingCharacters(in: .whitespaces).lowercased(), !tag.isEmpty else {
            fputs("Verwendung: iphoto-cli motif find <tag> [--json]\n", stderr); return 1
        }
        // Ein einziger SELECT über alle Motive, Filter in-memory (O(N)).
        let paths = catalog.allMotifs().filter { $0.tags.contains(tag) }.map { $0.path }
        if jsonMode {
            let d: [String: Any] = ["tag": tag, "count": paths.count, "paths": paths]
            if let dd = try? JSONSerialization.data(withJSONObject: d, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: dd, encoding: .utf8) { print(s) }
        } else {
            if paths.isEmpty { print("(keine Bilder mit Motiv '\(tag)')") }
            else { paths.forEach { print($0) } }
        }
        return 0

    case "stats":
        var counts: [String: Int] = [:]
        let all = catalog.allMotifs()
        for entry in all { for t in entry.tags { counts[t, default: 0] += 1 } }
        let sorted = counts.sorted { $0.value != $1.value ? $0.value > $1.value : $0.key < $1.key }
        if jsonMode {
            let arr = sorted.map { ["tag": $0.key, "count": $0.value] as [String: Any] }
            let d: [String: Any] = ["images": all.count, "tags": arr]
            if let dd = try? JSONSerialization.data(withJSONObject: d, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: dd, encoding: .utf8) { print(s) }
        } else {
            if sorted.isEmpty { print("(keine Motiv-Tags im Katalog)") }
            else {
                print("\(all.count) Bild(er) mit Motiv-Tags")
                sorted.forEach { e in
                    let n = String(e.value)
                    print(String(repeating: " ", count: max(0, 6 - n.count)) + n + "  " + e.key)
                }
            }
        }
        return 0

    case "rename", "remove":
        // motif rename <alt> <neu> | motif remove <tag> — Tag katalogweit umbenennen/entfernen.
        // Ein SELECT über alle Motive, Änderung in-memory, ein Batch-UPDATE in einer Transaktion.
        let isRename = sub == "rename"
        let dryRun = args.contains("--dry-run")
        let known: Set<String> = ["--json", "--dry-run"]
        if let bad = args.dropFirst().first(where: { $0.hasPrefix("-") && !known.contains($0) }) {
            fputs("Fehler: Unbekannte Option '\(bad)'\n", stderr); return 1
        }
        let positional = args.dropFirst().filter { !$0.hasPrefix("-") }
            .map { $0.trimmingCharacters(in: .whitespaces).lowercased() }
        let usage = isRename
            ? "Verwendung: iphoto-cli motif rename <alt> <neu> [--dry-run] [--json]\n"
            : "Verwendung: iphoto-cli motif remove <tag> [--dry-run] [--json]\n"
        guard positional.count == (isRename ? 2 : 1), !positional.contains(where: { $0.isEmpty }) else {
            fputs(usage, stderr); return 1
        }
        let oldTag = positional[0]
        let newTag: String? = isRename ? positional[1] : nil
        if let n = newTag, n.contains(",") {
            fputs("Fehler: Tag darf kein Komma enthalten: \(n)\n", stderr); return 1
        }
        if let n = newTag, n == oldTag {
            fputs("Fehler: Alter und neuer Tag sind identisch: \(n)\n", stderr); return 1
        }
        var changes: [(path: String, tags: [String])] = []
        for entry in catalog.allMotifs() where entry.tags.contains(oldTag) {
            var seen = Set<String>()
            let updated = entry.tags
                .compactMap { (t: String) -> String? in t == oldTag ? newTag : t }
                .filter { seen.insert($0).inserted }
            changes.append((entry.path, updated))
        }
        if !dryRun { catalog.upsertMotifsBatch(changes) }
        if jsonMode {
            var d: [String: Any] = ["tag": oldTag, "count": changes.count,
                                    "paths": changes.map { $0.path }, "dryRun": dryRun]
            if let n = newTag { d["newTag"] = n }
            if let dd = try? JSONSerialization.data(withJSONObject: d, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: dd, encoding: .utf8) { print(s) }
        } else if changes.isEmpty {
            print("(keine Bilder mit Motiv '\(oldTag)')")
        } else {
            let verb = isRename ? "'\(oldTag)' → '\(newTag!)' umbenannt" : "'\(oldTag)' entfernt"
            print("\(dryRun ? "[Probelauf] " : "")\(verb) in \(changes.count) Bild(ern)")
        }
        return 0

    default:
        fputs("Verwendung: iphoto-cli motif get|list|set|find|stats|rename|remove [--json]\n", stderr)
        return 1
    }
}
