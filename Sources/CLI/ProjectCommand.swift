import Foundation

// MARK: - project (Projekte in projects.json verwalten, analog ProjectStore)

private func projectsFileURL() -> URL {
    libraryFileURL("projects.json", override: "IPHOTO_PROJECTS_FILE")
}

/// Lädt projects.json im selben Format wie `ProjectStore` (Default-JSONEncoder).
/// nil = Datei existiert, ist aber nicht dekodierbar; leeres Array = Datei fehlt.
private func loadProjectsFile(_ url: URL) -> [Project]? {
    guard FileManager.default.fileExists(atPath: url.path) else { return [] }
    guard let data = try? Data(contentsOf: url),
          let projects = try? JSONDecoder().decode([Project].self, from: data) else { return nil }
    return projects
}

private func saveProjectsFile(_ projects: [Project], to url: URL) -> Bool {
    do {
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(),
                                                withIntermediateDirectories: true)
        let data = try JSONEncoder().encode(projects)
        try data.write(to: url, options: .atomic)
        return true
    } catch {
        fputs("Fehler: projects.json konnte nicht geschrieben werden: \(error.localizedDescription)\n", stderr)
        return false
    }
}

private func projectJSON(_ p: Project) -> [String: Any] {
    var d: [String: Any] = [
        "id": p.id.uuidString,
        "name": p.name,
        "folders": p.folderPaths,
        "folder_count": p.folderPaths.count,
        "missing_folders": p.folderPaths.filter { !FileManager.default.fileExists(atPath: $0) },
        "created_at": CLIDate.iso8601.string(from: p.createdAt)
    ]
    if let last = p.lastOpenedAt { d["last_opened_at"] = CLIDate.iso8601.string(from: last) }
    return d
}

private func printProjectJSON(_ obj: Any) {
    if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
       let s = String(data: d, encoding: .utf8) { print(s) }
}

/// Sucht ein Projekt per UUID (case-insensitive) oder exaktem Namen (case-insensitive).
private func findProjectIndex(_ projects: [Project], _ key: String) -> Int? {
    let k = key.lowercased()
    if let i = projects.firstIndex(where: { $0.id.uuidString.lowercased() == k }) { return i }
    return projects.firstIndex(where: { $0.name.lowercased() == k })
}

func runProject(_ args: [String]) -> Int32 {
    let usage = """
    Verwendung: iphoto-cli project list [--json]
                iphoto-cli project show <name|id> [--json]
                iphoto-cli project create <name> [--folder <pfad>]... [--json]
                iphoto-cli project rename <name|id> <neuer-name> [--json]
                iphoto-cli project delete <name|id> [--json]
                iphoto-cli project add-folder <name|id> <pfad> [--json]
                iphoto-cli project remove-folder <name|id> <pfad> [--json]

    """
    let sub = args.first ?? "list"
    let jsonMode = args.contains("--json")
    let rest = Array(args.dropFirst())

    // Positionsargumente + wiederholbares --folder einsammeln
    var positionals: [String] = []
    var folderArgs: [String] = []
    var i = 0
    while i < rest.count {
        let a = rest[i]
        if a == "--folder" {
            i += 1
            guard i < rest.count, !rest[i].isEmpty else {
                fputs("Fehler: --folder braucht einen Pfad\n", stderr); return 1
            }
            folderArgs.append(rest[i])
        } else if a == "--json" {
            // bereits ausgewertet
        } else if a.hasPrefix("--") {
            fputs("Fehler: Unbekannte Option '\(a)'\n", stderr); fputs(usage, stderr); return 1
        } else {
            positionals.append(a)
        }
        i += 1
    }

    let fileURL = projectsFileURL()
    guard var projects = loadProjectsFile(fileURL) else {
        fputs("Fehler: projects.json ist beschädigt und konnte nicht gelesen werden: \(fileURL.path)\n", stderr)
        return 1
    }

    func standardized(_ p: String) -> String {
        URL(fileURLWithPath: (p as NSString).expandingTildeInPath).standardizedFileURL.path
    }

    switch sub {
    case "list":
        let sorted = projects.sorted {
            ($0.lastOpenedAt ?? $0.createdAt) > ($1.lastOpenedAt ?? $1.createdAt)
        }
        if jsonMode {
            printProjectJSON(sorted.map(projectJSON))
        } else if sorted.isEmpty {
            print("Keine Projekte vorhanden.")
        } else {
            for p in sorted {
                print("\(p.name) — \(p.folderPaths.count) Ordner")
                print("   ID: \(p.id.uuidString)")
            }
        }
        return 0

    case "show":
        guard let key = positionals.first else { fputs(usage, stderr); return 1 }
        guard let idx = findProjectIndex(projects, key) else {
            fputs("Fehler: Projekt '\(key)' nicht gefunden\n", stderr); return 1
        }
        let p = projects[idx]
        if jsonMode {
            printProjectJSON(projectJSON(p))
        } else {
            print("\(p.name)")
            print("   ID: \(p.id.uuidString)")
            for f in p.folderPaths {
                let mark = FileManager.default.fileExists(atPath: f) ? "✓" : "✗"
                print("   \(mark) \(f)")
            }
        }
        return 0

    case "create":
        guard let rawName = positionals.first else { fputs(usage, stderr); return 1 }
        let name = rawName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { fputs("Fehler: Projektname darf nicht leer sein\n", stderr); return 1 }
        guard !projects.contains(where: { $0.name.lowercased() == name.lowercased() }) else {
            fputs("Fehler: Projekt '\(name)' existiert bereits\n", stderr); return 1
        }
        var folders: [String] = []
        var seen = Set<String>()
        for f in folderArgs {
            let path = standardized(f)
            var isDir: ObjCBool = false
            guard FileManager.default.fileExists(atPath: path, isDirectory: &isDir), isDir.boolValue else {
                fputs("Fehler: Ordner nicht gefunden: \(path)\n", stderr); return 1
            }
            if seen.insert(path).inserted { folders.append(path) }
        }
        let p = Project(name: name, folderPaths: folders)
        projects.append(p)
        guard saveProjectsFile(projects, to: fileURL) else { return 1 }
        if jsonMode {
            var d = projectJSON(p); d["ok"] = true
            printProjectJSON(d)
        } else {
            print("Projekt erstellt: \(p.name) (\(p.id.uuidString))")
        }
        return 0

    case "rename":
        guard positionals.count >= 2 else { fputs(usage, stderr); return 1 }
        guard let idx = findProjectIndex(projects, positionals[0]) else {
            fputs("Fehler: Projekt '\(positionals[0])' nicht gefunden\n", stderr); return 1
        }
        let newName = positionals[1].trimmingCharacters(in: .whitespacesAndNewlines)
        guard !newName.isEmpty else { fputs("Fehler: Projektname darf nicht leer sein\n", stderr); return 1 }
        let targetID = projects[idx].id
        guard !projects.contains(where: { $0.id != targetID && $0.name.lowercased() == newName.lowercased() }) else {
            fputs("Fehler: Projekt '\(newName)' existiert bereits\n", stderr); return 1
        }
        let oldName = projects[idx].name
        projects[idx].name = newName
        guard saveProjectsFile(projects, to: fileURL) else { return 1 }
        if jsonMode {
            printProjectJSON(["id": targetID.uuidString, "old_name": oldName, "name": newName, "ok": true])
        } else {
            print("Projekt umbenannt: \(oldName) → \(newName)")
        }
        return 0

    case "delete":
        guard let key = positionals.first else { fputs(usage, stderr); return 1 }
        guard let idx = findProjectIndex(projects, key) else {
            fputs("Fehler: Projekt '\(key)' nicht gefunden\n", stderr); return 1
        }
        let removed = projects.remove(at: idx)
        guard saveProjectsFile(projects, to: fileURL) else { return 1 }
        if jsonMode {
            printProjectJSON(["id": removed.id.uuidString, "name": removed.name, "ok": true])
        } else {
            print("Projekt gelöscht: \(removed.name)")
        }
        return 0

    case "add-folder", "remove-folder":
        guard positionals.count >= 2 else { fputs(usage, stderr); return 1 }
        guard let idx = findProjectIndex(projects, positionals[0]) else {
            fputs("Fehler: Projekt '\(positionals[0])' nicht gefunden\n", stderr); return 1
        }
        let path = standardized(positionals[1])
        if sub == "add-folder" {
            var isDir: ObjCBool = false
            guard FileManager.default.fileExists(atPath: path, isDirectory: &isDir), isDir.boolValue else {
                fputs("Fehler: Ordner nicht gefunden: \(path)\n", stderr); return 1
            }
            guard !projects[idx].folderPaths.contains(path) else {
                fputs("Fehler: Ordner ist bereits Teil des Projekts: \(path)\n", stderr); return 1
            }
            projects[idx].folderPaths.append(path)
        } else {
            // Entfernen akzeptiert auch nicht mehr existierende Ordner (offline/gelöscht)
            let raw = positionals[1]
            guard let fIdx = projects[idx].folderPaths.firstIndex(where: { $0 == path || $0 == raw }) else {
                fputs("Fehler: Ordner ist nicht Teil des Projekts: \(path)\n", stderr); return 1
            }
            projects[idx].folderPaths.remove(at: fIdx)
        }
        guard saveProjectsFile(projects, to: fileURL) else { return 1 }
        if jsonMode {
            var d = projectJSON(projects[idx]); d["ok"] = true
            printProjectJSON(d)
        } else {
            let verb = sub == "add-folder" ? "hinzugefügt" : "entfernt"
            print("Ordner \(verb): \(path) (\(projects[idx].name), \(projects[idx].folderPaths.count) Ordner)")
        }
        return 0

    case "--help", "-h", "help":
        print(usage, terminator: "")
        return 0

    default:
        fputs("Fehler: Unbekannter Unterbefehl 'project \(sub)'\n", stderr)
        fputs(usage, stderr)
        return 1
    }
}
