import Foundation
import CoreGraphics
import ImageIO
import CoreImage
import AppKit

// MARK: - Elo

func runElo(_ args: [String]) -> Int32 {
    let sub = args.first ?? "list"
    let jsonMode = args.contains("--json")
    let catalog = CatalogStore(dbPath: envDBPath())

    switch sub {
    case "get":
        guard let path = args.dropFirst().first(where: { !$0.hasPrefix("-") }) else {
            fputs("Verwendung: iphoto-cli elo get <bildpfad> [--json]\n", stderr); return 1
        }
        if let e = catalog.elo(forPath: path) {
            if jsonMode {
                let d: [String: Any] = ["path": path, "elo": e.elo, "matches": e.matches]
                if let dd = try? JSONSerialization.data(withJSONObject: d, options: .prettyPrinted),
                   let s = String(data: dd, encoding: .utf8) { print(s) }
            } else {
                print("ELO: \(String(format: "%.1f", e.elo))  Duelle: \(e.matches)")
            }
        } else {
            if jsonMode { print("{\"path\":\"\(path)\",\"elo\":null}") }
            else { print("Kein ELO-Eintrag für diesen Pfad.") }
        }
        return 0

    case "list":
        let all = catalog.allElos()
        let sorted = all.sorted { $0.value.elo > $1.value.elo }
        if jsonMode {
            let arr = sorted.map { ["path": $0.key, "elo": $0.value.elo, "matches": $0.value.matches] as [String: Any] }
            if let d = try? JSONSerialization.data(withJSONObject: arr, options: .prettyPrinted),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            if sorted.isEmpty { print("(keine ELO-Einträge im Katalog)") }
            else {
                print("ELO     Duelle  Pfad")
                print(String(repeating: "─", count: 60))
                for (path, e) in sorted {
                    print(String(format: "%-6.1f  %-6d  %@", e.elo, e.matches, path))
                }
            }
        }
        return 0

    case "set":
        let positional = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard positional.count >= 2, let elo = Double(positional[1]) else {
            fputs("Verwendung: iphoto-cli elo set <bildpfad> <elo-wert> [--matches N]\n", stderr); return 1
        }
        guard elo >= 0 && elo <= 9999 else {
            fputs("Fehler: ELO-Wert muss zwischen 0 und 9999 liegen (angegeben: \(positional[1]))\n", stderr); return 1
        }
        let path = positional[0]
        var matches = catalog.elo(forPath: path)?.matches ?? 0
        if let mi = args.firstIndex(of: "--matches"), mi + 1 < args.count {
            guard let m = Int(args[mi + 1]), m >= 0 else {
                fputs("Fehler: --matches muss eine nicht-negative ganze Zahl sein\n", stderr); return 1
            }
            matches = m
        }
        catalog.saveElo(path: path, elo: elo, eloMatches: matches)
        if jsonMode {
            let d: [String: Any] = ["path": path, "elo": elo, "matches": matches, "ok": true]
            if let dd = try? JSONSerialization.data(withJSONObject: d, options: []),
               let s = String(data: dd, encoding: .utf8) { print(s) }
        } else {
            print("ELO gesetzt: \(String(format: "%.1f", elo)) (\(matches) Duelle) → \(path)")
        }
        return 0

    case "match":
        // Duell zwischen zwei Bildern — nutzt dieselbe EloRating.update-Logik wie der Duell-Modus der App.
        let positional = args.dropFirst().filter { !$0.hasPrefix("-") }
        let usage = "Verwendung: iphoto-cli elo match <links> <rechts> [--winner left|right|draw] [--json]\n"
        guard positional.count >= 2 else { fputs(usage, stderr); return 1 }
        let leftPath = positional[0], rightPath = positional[1]
        guard leftPath != rightPath else {
            fputs("Fehler: Ein Bild kann nicht gegen sich selbst antreten\n", stderr); return 1
        }
        var winner = "left"
        if let wi = args.firstIndex(of: "--winner") {
            guard wi + 1 < args.count else { fputs(usage, stderr); return 1 }
            winner = args[wi + 1].lowercased()
        }
        let leftScore: Double
        switch winner {
        case "left":  leftScore = 1.0
        case "right": leftScore = 0.0
        case "draw":  leftScore = 0.5
        default:
            fputs("Fehler: Ungültiger --winner '\(winner)'. Erlaubt: left, right, draw\n", stderr); return 1
        }
        let l = catalog.elo(forPath: leftPath) ?? (elo: EloRating.initial, matches: 0)
        let r = catalog.elo(forPath: rightPath) ?? (elo: EloRating.initial, matches: 0)
        let res = EloRating.update(leftRating: l.elo, leftMatches: l.matches,
                                   rightRating: r.elo, rightMatches: r.matches,
                                   leftScore: leftScore)
        catalog.saveElo(path: leftPath, elo: res.left, eloMatches: l.matches + 1)
        catalog.saveElo(path: rightPath, elo: res.right, eloMatches: r.matches + 1)
        catalog.setLastCompared(paths: [leftPath, rightPath], day: CatalogStore.dayString())
        if jsonMode {
            let d: [String: Any] = [
                "winner": winner,
                "left":  ["path": leftPath,  "before": l.elo, "elo": res.left,  "matches": l.matches + 1] as [String: Any],
                "right": ["path": rightPath, "before": r.elo, "elo": res.right, "matches": r.matches + 1] as [String: Any],
                "ok": true
            ]
            if let dd = try? JSONSerialization.data(withJSONObject: d, options: .prettyPrinted),
               let s = String(data: dd, encoding: .utf8) { print(s) }
        } else {
            print(String(format: "Links:  %.1f → %.1f  %@", l.elo, res.left, leftPath))
            print(String(format: "Rechts: %.1f → %.1f  %@", r.elo, res.right, rightPath))
        }
        return 0

    case "reset":
        let resetAll = args.contains("--all")
        let positional = args.dropFirst().filter { !$0.hasPrefix("-") }
        var targets: [String]
        if resetAll {
            targets = Array(catalog.allElos().keys).sorted()
        } else {
            guard !positional.isEmpty else {
                fputs("Verwendung: iphoto-cli elo reset <bildpfad> [<bildpfad>...] | --all [--json]\n", stderr); return 1
            }
            targets = []
            for p in positional {
                guard catalog.elo(forPath: p) != nil else {
                    fputs("Fehler: Kein ELO-Eintrag für '\(p)'\n", stderr); return 1
                }
                targets.append(p)
            }
        }
        for p in targets { catalog.saveElo(path: p, elo: EloRating.initial, eloMatches: 0) }
        catalog.setLastCompared(paths: targets, day: nil)
        if jsonMode {
            let d: [String: Any] = ["reset": targets.count, "paths": targets, "elo": EloRating.initial, "ok": true]
            if let dd = try? JSONSerialization.data(withJSONObject: d, options: []),
               let s = String(data: dd, encoding: .utf8) { print(s) }
        } else {
            print("\(targets.count) ELO-Eintrag/Einträge auf \(Int(EloRating.initial)) zurückgesetzt")
        }
        return 0

    case "today":
        // Heute bereits verglichene Bilder (Pro-Bild-Tageslimit).
        let paths = catalog.pathsCompared(on: CatalogStore.dayString()).sorted()
        if jsonMode {
            if let d = try? JSONSerialization.data(withJSONObject: paths, options: .withoutEscapingSlashes),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print(paths.isEmpty ? "(heute noch nichts verglichen)" : paths.joined(separator: "\n"))
        }
        return 0

    case "predict":
        // Read-only: Gewinnwahrscheinlichkeit + projizierte ELO-Änderung je Ausgang, ohne zu speichern.
        let positional = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard positional.count >= 2 else {
            fputs("Verwendung: iphoto-cli elo predict <links> <rechts> [--json]\n", stderr); return 1
        }
        let leftPath = positional[0], rightPath = positional[1]
        guard leftPath != rightPath else {
            fputs("Fehler: Ein Bild kann nicht gegen sich selbst antreten\n", stderr); return 1
        }
        let l = catalog.elo(forPath: leftPath) ?? (elo: EloRating.initial, matches: 0)
        let r = catalog.elo(forPath: rightPath) ?? (elo: EloRating.initial, matches: 0)
        let pLeft = EloRating.expected(l.elo, r.elo)
        var outcomes: [String: [String: Double]] = [:]
        for (name, score) in [("left", 1.0), ("right", 0.0), ("draw", 0.5)] {
            let res = EloRating.update(leftRating: l.elo, leftMatches: l.matches,
                                       rightRating: r.elo, rightMatches: r.matches,
                                       leftScore: score)
            outcomes[name] = ["left": res.left, "right": res.right]
        }
        if jsonMode {
            let d: [String: Any] = [
                "left":  ["path": leftPath,  "elo": l.elo, "matches": l.matches] as [String: Any],
                "right": ["path": rightPath, "elo": r.elo, "matches": r.matches] as [String: Any],
                "p_left": pLeft, "p_right": 1.0 - pLeft,
                "outcomes": outcomes
            ]
            if let dd = try? JSONSerialization.data(withJSONObject: d, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: dd, encoding: .utf8) { print(s) }
        } else {
            print(String(format: "Links:  %.1f (%d Duelle)  %@", l.elo, l.matches, leftPath))
            print(String(format: "Rechts: %.1f (%d Duelle)  %@", r.elo, r.matches, rightPath))
            print(String(format: "Gewinnchance links: %.1f %%  rechts: %.1f %%", pLeft * 100, (1 - pLeft) * 100))
            for name in ["left", "right", "draw"] {
                let o = outcomes[name]!
                let label = name == "left" ? "Links gewinnt " : name == "right" ? "Rechts gewinnt" : "Unentschieden "
                print(String(format: "  %@ → %.1f / %.1f", label, o["left"]!, o["right"]!))
            }
        }
        return 0

    case "stats":
        // Verteilung der ELO-Scores im Katalog (Bucket-Breite per --bucket, Default 100).
        var bucket = 100
        if let bi = args.firstIndex(of: "--bucket") {
            guard bi + 1 < args.count, let b = Int(args[bi + 1]), b > 0 else {
                fputs("Fehler: --bucket muss eine positive ganze Zahl sein\n", stderr); return 1
            }
            bucket = b
        }
        let values = catalog.allElos().values.map { $0 }
        let elos = values.map { $0.elo }.sorted()
        let n = elos.count
        let totalMatches = values.reduce(0) { $0 + $1.matches }
        let duels = totalMatches / 2
        let played = values.filter { $0.matches > 0 }.count
        let mean = n > 0 ? elos.reduce(0, +) / Double(n) : 0
        let median: Double = n == 0 ? 0 : (n % 2 == 1 ? elos[n / 2] : (elos[n / 2 - 1] + elos[n / 2]) / 2)
        // Fixed 6-bucket ELO distribution (same as app's compareEloBuckets)
        let fixedBuckets: [(label: String, lo: Double, hi: Double)] = [
            ("< 1300",    -.infinity, 1300),
            ("1300–1400", 1300,       1400),
            ("1400–1500", 1400,       1500),
            ("1500–1600", 1500,       1600),
            ("1600–1700", 1600,       1700),
            ("≥ 1700",    1700,       .infinity)
        ]
        if jsonMode {
            let bucketArr: [[String: Any]] = fixedBuckets.map { b in
                let count = elos.filter { $0 >= b.lo && $0 < b.hi }.count
                return ["label": b.label, "count": count] as [String: Any]
            }
            var d: [String: Any] = [
                "count": n, "duels": duels, "played": played, "buckets": bucketArr
            ]
            d["min"]    = n > 0 ? elos.first! : NSNull()
            d["max"]    = n > 0 ? elos.last!  : NSNull()
            d["median"] = n > 0 ? median       : NSNull()
            if let dd = try? JSONSerialization.data(withJSONObject: d, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: dd, encoding: .utf8) { print(s) }
        } else {
            var hist: [Int: Int] = [:]
            for e in elos { hist[Int((e / Double(bucket)).rounded(.down)) * bucket, default: 0] += 1 }
            let dynBuckets = hist.keys.sorted()
            guard n > 0 else { print("(keine ELO-Einträge im Katalog)"); return 0 }
            print(String(format: "Einträge: %d  Duelle gesamt: %d  Gespielt: %d", n, duels, played))
            print(String(format: "Min: %.1f  Max: %.1f  Mittel: %.1f  Median: %.1f",
                         elos.first!, elos.last!, mean, median))
            let maxCount = hist.values.max() ?? 1
            for b in dynBuckets {
                let c = hist[b]!
                let bar = String(repeating: "█", count: max(1, c * 30 / maxCount))
                print(String(format: "%5d–%-5d %5d  %@", b, b + bucket, c, bar))
            }
        }
        return 0

    case "suggest":
        // Schlägt Duell-Paare vor — gleiche Strategie wie nextComparePair() der App,
        // aber deterministisch und ohne Mehrfachverwendung eines Bildes:
        // Anker = am wenigsten gespielt, Gegner = nächstgelegenes ELO.
        var count = 5
        if let ci = args.firstIndex(of: "--count") {
            guard ci + 1 < args.count, let n = Int(args[ci + 1]), n > 0 else {
                fputs("Fehler: --count muss eine positive ganze Zahl sein\n", stderr); return 1
            }
            count = n
        }
        let includeTrashed = args.contains("--include-trashed")
        let elosDict = catalog.allElos()
        var pool: [String: (elo: Double, matches: Int)] = elosDict
        for img in catalog.allImages() where pool[img.path] == nil {
            pool[img.path] = (elo: EloRating.initial, matches: 0)
        }
        if !includeTrashed {
            for p in catalog.trashedPaths() { pool.removeValue(forKey: p) }
        }
        // --series: nur Bilder eines Serienbild-Stapels, Gegner aus demselben Stapel.
        var series: [String: Int]?
        if args.contains("--series") {
            var pathByID: [UUID: String] = [:]
            let items = catalog.allImagesWithSeqNumbers().filter { pool[$0.path] != nil }.map { e -> StackDetector.Item in
                let id = UUID()
                pathByID[id] = e.path
                return StackDetector.Item(id: id, filename: e.filename, seq: e.seq)
            }
            var map: [String: Int] = [:]
            for (n, ids) in StackDetector.detect(items).membersByLeader.values.enumerated() {
                for id in ids { map[pathByID[id]!] = n }
            }
            pool = pool.filter { map[$0.key] != nil }
            series = map
            guard pool.count >= 2 else {
                fputs("Fehler: Keine Serie mit mindestens 2 Bildern im Katalog\n", stderr); return 1
            }
        }
        guard pool.count >= 2 else {
            fputs("Fehler: Mindestens 2 Bilder im Katalog nötig (gefunden: \(pool.count))\n", stderr); return 1
        }
        // Anker-Reihenfolge: wenigste Duelle zuerst, dann Pfad (stabil/deterministisch).
        let anchors = pool.sorted { a, b in
            a.value.matches != b.value.matches ? a.value.matches < b.value.matches : a.key < b.key
        }
        var used = Set<String>()
        var pairs: [(left: String, right: String, l: (elo: Double, matches: Int), r: (elo: Double, matches: Int))] = []
        for anchor in anchors where pairs.count < count {
            guard !used.contains(anchor.key) else { continue }
            var best: (key: String, value: (elo: Double, matches: Int))?
            var bestDist = Double.infinity
            for cand in anchors where cand.key != anchor.key && !used.contains(cand.key)
                && series?[cand.key] == series?[anchor.key] {
                let dist = abs(cand.value.elo - anchor.value.elo)
                // anchors ist bereits nach (matches, path) sortiert → erster Treffer gewinnt bei Gleichstand
                if dist < bestDist { best = cand; bestDist = dist }
            }
            guard let partner = best else { continue }
            used.insert(anchor.key); used.insert(partner.key)
            pairs.append((anchor.key, partner.key, anchor.value, partner.value))
        }
        if jsonMode {
            let arr = pairs.map { p -> [String: Any] in
                [
                    "left":  ["path": p.left,  "elo": p.l.elo, "matches": p.l.matches] as [String: Any],
                    "right": ["path": p.right, "elo": p.r.elo, "matches": p.r.matches] as [String: Any],
                    "eloDiff": abs(p.l.elo - p.r.elo),
                    "expectedLeft": EloRating.expected(p.l.elo, p.r.elo)
                ]
            }
            if let dd = try? JSONSerialization.data(withJSONObject: arr, options: .prettyPrinted),
               let s = String(data: dd, encoding: .utf8) { print(s) }
        } else {
            for (i, p) in pairs.enumerated() {
                print(String(format: "%2d. %.1f (%d) vs %.1f (%d)  p(links)=%.2f",
                             i + 1, p.l.elo, p.l.matches, p.r.elo, p.r.matches,
                             EloRating.expected(p.l.elo, p.r.elo)))
                print("    \(p.left)\n    \(p.right)")
            }
        }
        return 0

    default:
        fputs("Verwendung: iphoto-cli elo get|list|set|match|reset|today|predict|stats|suggest [opts]\n", stderr)
        return 1
    }
}
