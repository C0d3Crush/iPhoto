import Foundation

// MARK: - Trash

func runTrash(_ args: [String]) -> Int32 {
    guard let sub = args.first else {
        fputs("Verwendung: iphoto-cli trash list|mark|mark-rejected|restore|empty [opts]\n", stderr)
        return 1
    }
    let jsonMode = args.contains("--json")
    let catalog  = CatalogStore(dbPath: envDBPath())

    switch sub {
    case "list":
        let paths = Array(catalog.trashedPaths()).sorted()
        if jsonMode {
            if let data = try? JSONSerialization.data(withJSONObject: paths),
               let str = String(data: data, encoding: .utf8) { print(str) }
            else { print("[]") }
        } else {
            if paths.isEmpty { print("(Papierkorb leer)") }
            else { paths.forEach { print($0) } }
        }
        return 0

    case "mark":
        let paths = Array(args.dropFirst()).filter { !$0.hasPrefix("--") }
        guard !paths.isEmpty else {
            fputs("Verwendung: iphoto-cli trash mark <bildpfad> [...]\n", stderr)
            return 1
        }
        catalog.setTrashed(paths: paths, true)
        if jsonMode {
            let obj: [String: Any] = ["count": paths.count, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("\(paths.count) Bild(er) in den Papierkorb verschoben")
        }
        return 0

    case "restore":
        let subArgs = Array(args.dropFirst()).filter { !$0.hasPrefix("--") }
        if subArgs.first == "--all" || args.contains("--all") {
            let all = Array(catalog.trashedPaths())
            catalog.setTrashed(paths: all, false)
            if jsonMode {
                let obj: [String: Any] = ["count": all.count, "ok": true]
                if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
                   let s = String(data: d, encoding: .utf8) { print(s) }
            } else {
                print("\(all.count) Bild(er) aus dem Papierkorb wiederhergestellt")
            }
        } else {
            guard !subArgs.isEmpty else {
                fputs("Verwendung: iphoto-cli trash restore <bildpfad>|--all\n", stderr)
                return 1
            }
            catalog.setTrashed(paths: subArgs, false)
            if jsonMode {
                let obj: [String: Any] = ["count": subArgs.count, "ok": true]
                if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
                   let s = String(data: d, encoding: .utf8) { print(s) }
            } else {
                print("\(subArgs.count) Bild(er) wiederhergestellt")
            }
        }
        return 0

    case "mark-rejected":
        // trash mark-rejected [--dry-run] [--json] — alle als "reject" markierten Bilder
        // in einem Rutsch in den Papierkorb legen (bereits getrashte werden übersprungen).
        let extra = args.dropFirst().filter { !$0.hasPrefix("-") }
        let unknownFlags = args.dropFirst().filter { $0.hasPrefix("-") && $0 != "--json" && $0 != "--dry-run" }
        guard extra.isEmpty, unknownFlags.isEmpty else {
            fputs("Verwendung: iphoto-cli trash mark-rejected [--dry-run] [--json]\n", stderr)
            return 1
        }
        let dryRun = args.contains("--dry-run")
        let already = catalog.trashedPaths()
        let rejected = catalog.images(flaggedAs: FlagStatus.reject.rawValue)
            .map { $0.path }
            .filter { !already.contains($0) }
            .sorted()
        if !dryRun && !rejected.isEmpty { catalog.setTrashed(paths: rejected, true) }
        if jsonMode {
            let obj: [String: Any] = ["paths": rejected, "count": rejected.count,
                                      "dry_run": dryRun, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            rejected.forEach { print($0) }
            print(dryRun ? "\(rejected.count) abgelehnte(s) Bild(er) würden in den Papierkorb verschoben (Probelauf)"
                         : "\(rejected.count) abgelehnte(s) Bild(er) in den Papierkorb verschoben")
        }
        return 0

    case "empty":
        let count = catalog.emptyTrash()
        if jsonMode {
            let obj: [String: Any] = ["count": count, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Papierkorb geleert: \(count) Einträge entfernt")
        }
        return 0

    default:
        fputs("Verwendung: iphoto-cli trash list|mark|mark-rejected|restore|empty [opts]\n", stderr)
        return 1
    }
}
