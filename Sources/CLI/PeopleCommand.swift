import Foundation
import CoreGraphics
import ImageIO

// MARK: - People

func runPeople(_ args: [String]) -> Int32 {
    let sub = args.first ?? "list"
    let jsonMode = args.contains("--json")
    let catalog = CatalogStore(dbPath: envDBPath())

    if sub == "scan" {
        // Collect image paths (all non-flag args after "scan")
        let paths: [String] = args.dropFirst().filter { !$0.hasPrefix("-") }
        guard !paths.isEmpty else {
            fputs("Verwendung: iphoto-cli people scan <bild1> [<bild2> ...]\n", stderr)
            return 1
        }
        var totalFaces = 0
        var results: [[String: Any]] = []
        for path in paths {
            let url = URL(fileURLWithPath: path)
            guard let src = CGImageSourceCreateWithURL(url as CFURL, nil),
                  let img = CGImageSourceCreateThumbnailAtIndex(src, 0, [
                      kCGImageSourceThumbnailMaxPixelSize: 1024,
                      kCGImageSourceCreateThumbnailFromImageAlways: true,
                      kCGImageSourceCreateThumbnailWithTransform: true
                  ] as CFDictionary) else {
                fputs("Warnung: Konnte \(path) nicht laden\n", stderr)
                continue
            }
            let filename = url.lastPathComponent
            catalog.upsertImage(path: path, filename: filename, isRAW: false,
                                width: img.width, height: img.height)
            let faces = FaceDetector.detect(in: img, imagePath: path)
            if !faces.isEmpty { catalog.insertFaces(faces) }
            catalog.markFaceScanned(path: path)
            totalFaces += faces.count
            results.append(["path": path, "faces": faces.count])
        }
        if jsonMode {
            if let data = try? JSONSerialization.data(withJSONObject: results, options: .prettyPrinted),
               let str = String(data: data, encoding: .utf8) { print(str) }
        } else {
            for r in results {
                print("\(r["faces"]!) Gesicht(er): \(r["path"]!)")
            }
            print("Gesamt: \(totalFaces) Gesicht(er) in \(paths.count) Bild(ern)")
        }
        return 0
    }

    switch sub {
    case "list":
        let people = catalog.allPeople()
        if jsonMode {
            // Face-Counts einmal vorberechnen statt allFaces() pro Person (war O(P·F) + P SQL-Queries)
            var faceCounts: [String: Int] = [:]
            for f in catalog.allFaces() { if let c = f.clusterID { faceCounts[c, default: 0] += 1 } }
            var arr: [[String: Any]] = []
            for p in people {
                var obj: [String: Any] = ["id": p.id]
                if let n = p.name { obj["name"] = n }
                obj["face_count"] = faceCounts[p.id] ?? 0
                arr.append(obj)
            }
            if let data = try? JSONSerialization.data(withJSONObject: arr, options: .prettyPrinted),
               let str = String(data: data, encoding: .utf8) {
                print(str)
            }
        } else {
            if people.isEmpty {
                print("Keine Personen im Katalog.")
            } else {
                for p in people {
                    let name = p.name ?? "(unbenannt)"
                    print("\(p.id)  \(name)")
                }
            }
        }
        return 0

    case "faces":
        var filterPath: String? = nil
        var i = 1
        while i < args.count {
            if args[i] == "--path", i + 1 < args.count { filterPath = args[i + 1]; i += 2 }
            else { i += 1 }
        }
        let faces: [FaceRecord]
        if let path = filterPath {
            faces = catalog.faces(forPath: path)
        } else {
            faces = catalog.allFaces()
        }
        if jsonMode {
            var arr: [[String: Any]] = []
            for f in faces {
                var obj: [String: Any] = [
                    "id": f.id,
                    "image_path": f.imagePath,
                    "confidence": f.confidence,
                    "bbox": ["x": f.bbox.origin.x, "y": f.bbox.origin.y, "w": f.bbox.width, "h": f.bbox.height]
                ]
                if let cid = f.clusterID { obj["cluster_id"] = cid }
                arr.append(obj)
            }
            if let data = try? JSONSerialization.data(withJSONObject: arr, options: .prettyPrinted),
               let str = String(data: data, encoding: .utf8) {
                print(str)
            }
        } else {
            if faces.isEmpty {
                print("Keine Gesichter gefunden.")
            } else {
                for f in faces {
                    let cluster = f.clusterID ?? "unzugeordnet"
                    print("\(f.id)  conf=\(String(format: "%.2f", f.confidence))  person=\(cluster)  \(f.imagePath)")
                }
            }
        }
        return 0

    case "cluster":
        var epsilon: Float = FaceClusterer.defaultEpsilon
        var i = 1
        while i < args.count {
            if args[i] == "--epsilon", i + 1 < args.count, let v = Float(args[i + 1]) {
                guard v > 0 else {
                    fputs("Fehler: --epsilon muss größer als 0 sein (angegeben: \(args[i + 1]))\n", stderr)
                    return 1
                }
                epsilon = v; i += 2
            } else { i += 1 }
        }
        let faces = catalog.allFaces()
        guard !faces.isEmpty else {
            if jsonMode {
                let empty: [String: Any] = ["clusters": 0, "noise": 0, "total_faces": 0]
                if let data = try? JSONSerialization.data(withJSONObject: empty, options: .prettyPrinted),
                   let str = String(data: data, encoding: .utf8) { print(str) }
            } else {
                print("Keine Gesichter im Katalog.")
            }
            return 0
        }

        let clusterMap = FaceClusterer.cluster(faces: faces, epsilon: epsilon)
        let clusterCount = Set(clusterMap.values.filter { $0 >= 0 }).count
        let noiseCount   = clusterMap.values.filter { $0 < 0 }.count

        catalog.deleteAutoGeneratedPeople()
        var assignments = [String: String?]()
        let clusters = Dictionary(grouping: faces.filter { (clusterMap[$0.id] ?? -1) >= 0 },
                                  by: { clusterMap[$0.id]! })
        for cFaces in clusters.values {
            let person = PersonRecord(id: UUID().uuidString, name: nil, coverFaceID: cFaces.first?.id)
            catalog.insertPerson(person)
            for face in cFaces { assignments[face.id] = person.id }
        }
        for face in faces where (clusterMap[face.id] ?? -1) < 0 { assignments[face.id] = nil }
        catalog.batchUpdateFaceClusters(assignments)

        if jsonMode {
            let obj: [String: Any] = ["clusters": clusterCount, "noise": noiseCount, "total_faces": faces.count]
            if let data = try? JSONSerialization.data(withJSONObject: obj, options: .prettyPrinted),
               let str = String(data: data, encoding: .utf8) { print(str) }
        } else {
            print("Clustering abgeschlossen: \(clusterCount) Gruppen, \(noiseCount) nicht zugeordnet (\(faces.count) Gesichter gesamt)")
        }
        return 0

    case "rename":
        guard args.count >= 3 else {
            fputs("Verwendung: iphoto-cli people rename <id> <name> [--json]\n", stderr)
            return 1
        }
        let personID = args[1]
        let newName  = args[2]
        let all = catalog.allPeople()
        guard let person = all.first(where: { $0.id == personID }) else {
            fputs("Fehler: Person '\(personID)' nicht im Katalog\n", stderr)
            return 1
        }
        var updated = person; updated.name = newName
        catalog.updatePerson(updated)
        if jsonMode {
            if let data = try? JSONSerialization.data(withJSONObject: ["id": personID, "name": newName]),
               let str = String(data: data, encoding: .utf8) { print(str) }
        } else {
            print("Person umbenannt: \(personID) → \(newName)")
        }
        return 0

    case "export-names":
        // people export-names --output <datei.csv> [--json]
        var exportOut: URL? = nil
        var i = 1
        while i < args.count {
            if args[i] == "--output", i + 1 < args.count {
                exportOut = URL(fileURLWithPath: args[i + 1]); i += 2
            } else { i += 1 }
        }
        let people = catalog.allPeople()
        let csv = "id,name\n" + people.map { p in
            let name = (p.name ?? "").replacingOccurrences(of: "\"", with: "\"\"")
            return "\(p.id),\"\(name)\""
        }.joined(separator: "\n")
        if let out = exportOut {
            do { try csv.write(to: out, atomically: true, encoding: .utf8) }
            catch { fputs("Fehler beim Schreiben: \(error.localizedDescription)\n", stderr); return 1 }
            if jsonMode {
                let obj: [String: Any] = ["output": out.path, "count": people.count, "ok": true]
                if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
                   let s = String(data: d, encoding: .utf8) { print(s) }
            } else {
                print("Exportiert: \(people.count) Person(en) → \(out.path)")
            }
        } else {
            print(csv)
        }
        return 0

    case "import-names":
        // people import-names <datei.csv> [--json]
        let importPath = args.dropFirst().first { !$0.hasPrefix("-") }
        guard let importFile = importPath else {
            fputs("Verwendung: iphoto-cli people import-names <datei.csv>\n", stderr); return 1
        }
        let importURL = URL(fileURLWithPath: importFile)
        guard FileManager.default.fileExists(atPath: importURL.path) else {
            fputs("Fehler: Datei nicht gefunden: \(importURL.path)\n", stderr); return 1
        }
        guard let content = try? String(contentsOf: importURL, encoding: .utf8) else {
            fputs("Fehler: Datei konnte nicht gelesen werden\n", stderr); return 1
        }
        var lines = content.components(separatedBy: "\n").filter { !$0.isEmpty }
        if lines.first?.lowercased().hasPrefix("id,") == true { lines.removeFirst() }
        var updated = 0
        for line in lines {
            let cols = line.components(separatedBy: ",")
            guard cols.count >= 2 else { continue }
            let id   = cols[0].trimmingCharacters(in: .whitespaces)
            var name = cols.dropFirst().joined(separator: ",").trimmingCharacters(in: .whitespaces)
            if name.hasPrefix("\"") && name.hasSuffix("\"") {
                name = String(name.dropFirst().dropLast()).replacingOccurrences(of: "\"\"", with: "\"")
            }
            let all = catalog.allPeople()
            if let person = all.first(where: { $0.id == id }) {
                var p = person; p.name = name.isEmpty ? nil : name
                catalog.updatePerson(p)
                updated += 1
            }
        }
        if jsonMode {
            let obj: [String: Any] = ["updated": updated, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Namen aktualisiert: \(updated) Person(en)")
        }
        return 0

    case "delete":
        // people delete <id> [--json] — Person löschen, Gesichter bleiben (unzugeordnet)
        guard let personID = args.dropFirst().first(where: { !$0.hasPrefix("-") }) else {
            fputs("Verwendung: iphoto-cli people delete <id> [--json]\n", stderr); return 1
        }
        guard catalog.allPeople().contains(where: { $0.id == personID }) else {
            fputs("Fehler: Person '\(personID)' nicht im Katalog\n", stderr); return 1
        }
        catalog.deletePerson(id: personID)
        if jsonMode {
            let obj: [String: Any] = ["id": personID, "deleted": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Person gelöscht: \(personID)")
        }
        return 0

    case "merge":
        // people merge <quelle-id> <ziel-id> [--dry-run] [--json]
        // Hängt alle Gesichter der Quelle an die Ziel-Person und löscht die Quelle.
        // Name/Cover des Ziels bleiben; fehlen sie dort, werden sie von der Quelle übernommen.
        let mergeUsage = "Verwendung: iphoto-cli people merge <quelle-id> <ziel-id> [--dry-run] [--json]\n"
        var mergeIDs: [String] = []
        var dryRun = false
        for a in args.dropFirst() {
            if a == "--json" { continue }
            if a == "--dry-run" { dryRun = true; continue }
            if a.hasPrefix("-") { fputs("Fehler: Unbekannte Option: \(a)\n", stderr); return 1 }
            mergeIDs.append(a)
        }
        guard mergeIDs.count == 2 else { fputs(mergeUsage, stderr); return 1 }
        let sourceID = mergeIDs[0], targetID = mergeIDs[1]
        guard sourceID != targetID else {
            fputs("Fehler: Quelle und Ziel sind identisch\n", stderr); return 1
        }
        let mergePeople = catalog.allPeople()
        guard let source = mergePeople.first(where: { $0.id == sourceID }) else {
            fputs("Fehler: Person '\(sourceID)' nicht im Katalog\n", stderr); return 1
        }
        guard let target = mergePeople.first(where: { $0.id == targetID }) else {
            fputs("Fehler: Person '\(targetID)' nicht im Katalog\n", stderr); return 1
        }
        // Ein Durchlauf über alle Gesichter: Quelle einsammeln, Ziel zählen
        var assignments: [String: String?] = [:]
        var targetFaces = 0
        for f in catalog.allFaces() {
            if f.clusterID == sourceID { assignments[f.id] = .some(targetID) }
            else if f.clusterID == targetID { targetFaces += 1 }
        }
        var merged = target
        if merged.name == nil { merged.name = source.name }
        if merged.coverFaceID == nil { merged.coverFaceID = source.coverFaceID }
        if !dryRun {
            catalog.batchUpdateFaceClusters(assignments)   // eine Transaktion
            if merged.name != target.name || merged.coverFaceID != target.coverFaceID {
                catalog.updatePerson(merged)
            }
            catalog.deletePerson(id: sourceID)
        }
        if jsonMode {
            var obj: [String: Any] = [
                "source": sourceID, "target": targetID,
                "moved_faces": assignments.count,
                "target_faces": targetFaces + assignments.count,
                "dry_run": dryRun, "ok": true
            ]
            if let n = merged.name { obj["name"] = n }
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            let label = merged.name ?? "(unbenannt)"
            let verb = dryRun ? "Würde zusammenführen" : "Zusammengeführt"
            print("\(verb): \(sourceID) → \(targetID) [\(label)], \(assignments.count) Gesicht(er) verschoben")
        }
        return 0

    case "reset":
        // people reset [--json] — alle Cluster-Zuordnungen lösen, unbenannte Personen löschen
        let before = catalog.allPeople()
        catalog.resetAllClusters()
        let kept = catalog.allPeople().count
        let removed = before.count - kept
        if jsonMode {
            let obj: [String: Any] = ["removed_people": removed, "kept_named": kept, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Cluster zurückgesetzt: \(removed) unbenannte Person(en) gelöscht, \(kept) benannte behalten")
        }
        return 0

    default:
        fputs("Fehler: Unbekannter people-Unterbefehl '\(sub)'. Erlaubt: list, faces, cluster, rename, delete, merge, reset, export-names, import-names\n", stderr)
        return 1
    }
}
