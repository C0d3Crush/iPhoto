import Foundation

// MARK: - Stack

func runStack(_ args: [String]) -> Int32 {
    guard let sub = args.first else {
        fputs("Verwendung: iphoto-cli stack list|query [opts]\n", stderr)
        return 1
    }
    let jsonMode = args.contains("--json")
    let catalog  = CatalogStore(dbPath: envDBPath())
    let raw      = catalog.allImagesWithSeqNumbers()

    // Build StackDetector items and keep path mapping
    var idToPath: [UUID: String] = [:]
    let items: [StackDetector.Item] = raw.map { entry in
        let id = UUID()
        idToPath[id] = entry.path
        return StackDetector.Item(id: id, filename: entry.filename, seq: entry.seq)
    }
    let result = StackDetector.detect(items)

    switch sub {
    case "list":
        // Build stack groups: leader → member paths (leader first)
        var stacks: [(leader: String, members: [String], count: Int)] = []
        for (leaderID, memberIDs) in result.membersByLeader {
            guard let leaderPath = idToPath[leaderID] else { continue }
            let memberPaths = memberIDs.compactMap { idToPath[$0] }.sorted()
            stacks.append((leaderPath, memberPaths, memberIDs.count))
        }
        stacks.sort { $0.leader < $1.leader }
        if jsonMode {
            let objects: [[String: Any]] = stacks.map {
                ["leader": $0.leader, "members": $0.members, "count": $0.count]
            }
            if let data = try? JSONSerialization.data(withJSONObject: objects),
               let str = String(data: data, encoding: .utf8) { print(str) }
            else { print("[]") }
        } else {
            if stacks.isEmpty { print("Keine Serienbild-Stapel im Katalog.") }
            else {
                for s in stacks {
                    print("Stapel (\(s.count) Bilder):")
                    print("  Leader: \(s.leader)")
                    for m in s.members { print("    \(m)") }
                }
            }
        }
        return 0

    case "query":
        guard let path = args.dropFirst().first(where: { !$0.hasPrefix("--") }) else {
            fputs("Verwendung: iphoto-cli stack query <bildpfad> [--json]\n", stderr)
            return 1
        }
        guard let myID = idToPath.first(where: { $0.value == path })?.key else {
            fputs("Fehler: Pfad nicht im Katalog oder keine Sequenznummer\n", stderr)
            return 1
        }
        guard let leaderID = result.leaderByMember[myID],
              let leaderPath = idToPath[leaderID],
              let memberIDs = result.membersByLeader[leaderID] else {
            if jsonMode { print("{\"stack\":null}") } else { print("Bild gehört zu keinem Stapel.") }
            return 0
        }
        let memberPaths = memberIDs.compactMap { idToPath[$0] }.sorted()
        if jsonMode {
            let obj: [String: Any] = ["leader": leaderPath, "members": memberPaths, "count": memberIDs.count]
            if let data = try? JSONSerialization.data(withJSONObject: obj),
               let str = String(data: data, encoding: .utf8) { print(str) }
        } else {
            print("Stapel (\(memberIDs.count) Bilder), Leader: \(leaderPath)")
            for m in memberPaths { print("  \(m)") }
        }
        return 0

    default:
        fputs("Verwendung: iphoto-cli stack list|query [opts]\n", stderr)
        return 1
    }
}
