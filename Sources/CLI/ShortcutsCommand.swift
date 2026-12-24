import Foundation

// MARK: - shortcuts (Kürzelübersicht wie im Hilfe-Menü)

func runShortcuts(_ args: [String]) -> Int32 {
    guard args.allSatisfy({ $0 == "--json" }) else {
        fputs("Verwendung: iphoto-cli shortcuts [--json]\n", stderr); return 1
    }
    if args.contains("--json") {
        let groups = ShortcutCatalog.groups.map { group in
            ["category": group.category,
             "entries": group.entries.map { ["action": $0.action, "keys": $0.keys] }] as [String: Any]
        }
        if let d = try? JSONSerialization.data(withJSONObject: ["groups": groups], options: [.prettyPrinted, .sortedKeys]),
           let s = String(data: d, encoding: .utf8) { print(s) }
    } else {
        for group in ShortcutCatalog.groups {
            print(group.category)
            for e in group.entries { print("  \(e.keys)\t\(e.action)") }
        }
    }
    return 0
}
