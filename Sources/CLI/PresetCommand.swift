import Foundation
import CoreGraphics
import ImageIO
import CoreImage
import AppKit

// MARK: - Preset Command

func runPreset(_ subArgs: [String]) -> Int32 {
    guard !subArgs.isEmpty else {
        fputs("Fehler: 'preset list' oder 'preset apply' angeben\n", stderr)
        return 1
    }
    let sub = subArgs[0]

    switch sub {
    case "list":
        let jsonOutput = subArgs.contains("--json")
        let catalog = CatalogStore(dbPath: envDBPath())
        let all = Preset.builtIn + catalog.allUserPresets()

        if jsonOutput {
            let dicts: [[String: Any]] = all.map { p in
                var d: [String: Any] = ["id": p.id.uuidString, "name": p.name]
                if let author = p.author { d["author"] = author }
                d["builtin"] = Preset.builtIn.contains(where: { $0.id == p.id })
                return d
            }
            if let data = try? JSONSerialization.data(withJSONObject: dicts, options: [.prettyPrinted]),
               let str = String(data: data, encoding: .utf8) {
                print(str)
            }
        } else {
            print("Verfügbare Presets (\(all.count)):")
            let builtin = Preset.builtIn
            for p in all {
                let tag = builtin.contains(where: { $0.id == p.id }) ? "[Built-in]" : "[Nutzer]  "
                let author = p.author.map { " (\($0))" } ?? ""
                print("  \(tag)  \(p.name)\(author)")
            }
        }
        return 0

    case "apply":
        // Build a fake CLIArgs from remaining args and delegate to runAdjust
        var remaining = Array(subArgs.dropFirst())
        // Extract non-flag positional as input
        var inputURL: URL? = nil
        var outputURL: URL? = nil
        var presetName: String? = nil
        var format: ExportFormat = .jpeg
        var quality: Double = 0.9
        var j = 0
        while j < remaining.count {
            let tok = remaining[j]
            switch tok {
            case "--name":
                j += 1
                if j < remaining.count { presetName = remaining[j] }
            case "--output":
                j += 1
                if j < remaining.count { outputURL = URL(fileURLWithPath: remaining[j]) }
            case "--format":
                j += 1
                if j < remaining.count, let fmt = ExportFormat(rawValue: remaining[j].uppercased()) {
                    format = fmt
                }
            case "--quality":
                j += 1
                if j < remaining.count, let q = Double(remaining[j]) { quality = q }
            default:
                if !tok.hasPrefix("--") { inputURL = URL(fileURLWithPath: tok) }
            }
            j += 1
        }

        guard let input = inputURL else {
            fputs("Fehler: Eingabedatei angeben — iphoto-cli preset apply <datei> --name <name> --output <ziel>\n", stderr)
            return 1
        }
        guard let output = outputURL else {
            fputs("Fehler: --output <ziel> ist erforderlich\n", stderr)
            return 1
        }
        guard let name = presetName else {
            fputs("Fehler: --name <preset-name> ist erforderlich\n", stderr)
            return 1
        }
        guard FileManager.default.fileExists(atPath: input.path) else {
            fputs("Fehler: Datei nicht gefunden: \(input.path)\n", stderr)
            return 1
        }

        let catalog = CatalogStore(dbPath: envDBPath())
        let all = Preset.builtIn + catalog.allUserPresets()
        guard let preset = all.first(where: { $0.name.lowercased() == name.lowercased() }) else {
            fputs("Fehler: Preset '\(name)' nicht gefunden.\n", stderr)
            fputs("Verfügbare Presets: \(all.map { $0.name }.joined(separator: ", "))\n", stderr)
            return 1
        }

        let jsonModeApply = subArgs.contains("--json")
        do {
            let cg = try decodeOffMain(url: input)
            let ci = CIImage(cgImage: cg)
            let adjusted = AdjustmentRenderer.pipeline(ci, snap: preset.adjustments, exposureApplied: false, wbApplied: false)
            guard let outCG = AdjustmentRenderer.context.createCGImage(adjusted, from: adjusted.extent) else {
                fputs("Fehler: Bild konnte nicht gerendert werden\n", stderr)
                return 1
            }
            try ImageExporter.exportSingle(image: outCG, to: output, format: format, quality: quality, sourceURL: input)
            if jsonModeApply {
                let obj: [String: Any] = ["input": input.lastPathComponent, "output": output.path,
                                          "preset": name, "ok": true]
                if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
                   let s = String(data: d, encoding: .utf8) { print(s) }
            } else {
                print("OK  \(output.path)")
            }
            return 0
        } catch {
            fputs("FAIL \(input.lastPathComponent): \(error.localizedDescription)\n", stderr)
            return 1
        }

    case "delete":
        let deletePositional = subArgs.dropFirst().filter { !$0.hasPrefix("--") }
        guard let nameOrId = deletePositional.first else {
            fputs("Fehler: 'preset delete <name>' — Name angeben\n", stderr)
            return 1
        }
        let jsonDelete = subArgs.contains("--json")
        let catalog = CatalogStore(dbPath: envDBPath())
        let userPresets = catalog.allUserPresets()
        guard let found = userPresets.first(where: {
            $0.name.lowercased() == nameOrId.lowercased() || $0.id.uuidString.lowercased() == nameOrId.lowercased()
        }) else {
            fputs("Fehler: Nutzer-Preset '\(nameOrId)' nicht gefunden\n", stderr)
            return 1
        }
        catalog.deletePreset(id: found.id)
        if jsonDelete {
            let obj: [String: Any] = ["name": found.name, "id": found.id.uuidString, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Preset gelöscht: \(found.name)")
        }
        return 0

    case "save":
        // preset save <bildpfad> --name <name> [--author <text>] [--json]
        let positionals = subArgs.dropFirst().filter { !$0.hasPrefix("-") }
        var saveName: String? = nil
        var saveAuthor: String? = nil
        var savePath: String? = positionals.first
        var si = 1
        while si < subArgs.count {
            switch subArgs[si] {
            case "--name":   si += 1; if si < subArgs.count { saveName = subArgs[si] }
            case "--author": si += 1; if si < subArgs.count { saveAuthor = subArgs[si] }
            default: break
            }
            si += 1
        }
        let jsonSave = subArgs.contains("--json")
        guard let imgPath = savePath else {
            fputs("Verwendung: iphoto-cli preset save <bildpfad> --name <name>\n", stderr); return 1
        }
        guard let pName = saveName else {
            fputs("Fehler: --name <name> ist erforderlich\n", stderr); return 1
        }
        let catalog = CatalogStore(dbPath: envDBPath())
        let adj = catalog.loadAdjustments(path: imgPath) ?? AdjustmentState()
        let newPreset = Preset(name: pName, author: saveAuthor, adjustments: adj)
        catalog.savePreset(newPreset)
        if jsonSave {
            let obj: [String: Any] = ["name": pName, "id": newPreset.id.uuidString, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Preset gespeichert: \(pName) (\(newPreset.id.uuidString))")
        }
        return 0

    case "export":
        // preset export <name> --output <datei.iphotorecipe> [--json]
        let exportPositionals = subArgs.dropFirst().filter { !$0.hasPrefix("-") }
        var exportOutput: URL? = nil
        var ei = 1
        while ei < subArgs.count {
            if subArgs[ei] == "--output", ei + 1 < subArgs.count {
                exportOutput = URL(fileURLWithPath: subArgs[ei + 1]); ei += 2
            } else { ei += 1 }
        }
        let jsonExport = subArgs.contains("--json")
        guard let exportName = exportPositionals.first else {
            fputs("Verwendung: iphoto-cli preset export <name> --output <datei.iphotorecipe>\n", stderr); return 1
        }
        guard let outFile = exportOutput else {
            fputs("Fehler: --output <datei.iphotorecipe> ist erforderlich\n", stderr); return 1
        }
        let catalogE = CatalogStore(dbPath: envDBPath())
        let allE = Preset.builtIn + catalogE.allUserPresets()
        guard let found = allE.first(where: { $0.name.lowercased() == exportName.lowercased() }) else {
            fputs("Fehler: Preset '\(exportName)' nicht gefunden\n", stderr); return 1
        }
        do {
            let encoder = JSONEncoder(); encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            let data = try encoder.encode(found)
            try data.write(to: outFile)
        } catch {
            fputs("Fehler beim Schreiben: \(error.localizedDescription)\n", stderr); return 1
        }
        if jsonExport {
            let obj: [String: Any] = ["name": found.name, "output": outFile.path, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("Preset exportiert: \(outFile.path)")
        }
        return 0

    case "import":
        // preset import <datei.iphotorecipe> [--json]
        let importPositionals = subArgs.dropFirst().filter { !$0.hasPrefix("-") }
        let jsonImport = subArgs.contains("--json")
        guard let importFile = importPositionals.first else {
            fputs("Verwendung: iphoto-cli preset import <datei.iphotorecipe>\n", stderr); return 1
        }
        let importURL = URL(fileURLWithPath: importFile)
        guard FileManager.default.fileExists(atPath: importURL.path) else {
            fputs("Fehler: Datei nicht gefunden: \(importURL.path)\n", stderr); return 1
        }
        do {
            let data = try Data(contentsOf: importURL)
            let decoded = try JSONDecoder().decode(Preset.self, from: data)
            let importedPreset = Preset(name: decoded.name, author: decoded.author, adjustments: decoded.adjustments)
            let catalogI = CatalogStore(dbPath: envDBPath())
            catalogI.savePreset(importedPreset)
            if jsonImport {
                let obj: [String: Any] = ["name": importedPreset.name, "id": importedPreset.id.uuidString, "ok": true]
                if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
                   let s = String(data: d, encoding: .utf8) { print(s) }
            } else {
                print("Preset importiert: \(importedPreset.name) (\(importedPreset.id.uuidString))")
            }
        } catch {
            fputs("Fehler beim Importieren: \(error.localizedDescription)\n", stderr); return 1
        }
        return 0

    default:
        fputs("Fehler: Unbekannter preset-Unterbefehl '\(sub)'. Erlaubt: list, apply, delete, save, export, import\n", stderr)
        return 1
    }
}
