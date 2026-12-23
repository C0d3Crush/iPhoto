import Foundation

// MARK: - BackupConfig

func runBackupConfig(_ args: [String]) -> Int32 {
    let sub = args.first ?? "get"
    let jsonMode = args.contains("--json")
    let d = appDefaults()

    switch sub {
    case "get":
        let quality   = (d.object(forKey: "backup.jpegQuality") as? Double) ?? 0.85
        let metadata  = (d.object(forKey: "backup.copyMetadata") as? Bool) ?? true
        let downscale = (d.object(forKey: "backup.downscaleEnabled") as? Bool) ?? false
        let longSide  = (d.object(forKey: "backup.longSidePixels") as? Int) ?? 2560
        let mode      = d.string(forKey: "backup.collisionMode") ?? "rename"
        let destPath  = d.string(forKey: "backup.destinationDisplayPath")
            ?? (FileManager.default.urls(for: .picturesDirectory, in: .userDomainMask)[0]
                .appendingPathComponent("iPhoto/Backups").path)
        if jsonMode {
            let obj: [String: Any] = [
                "jpeg_quality": quality,
                "copy_metadata": metadata,
                "downscale_enabled": downscale,
                "long_side_pixels": longSide,
                "collision_mode": mode,
                "destination": destPath
            ]
            if let data = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: data, encoding: .utf8) { print(s) }
        } else {
            print("Backup-Konfiguration:")
            print("  Zielordner:    \(destPath)")
            print("  JPEG-Qualität: \(Int(quality * 100))%")
            print("  Metadaten:     \(metadata ? "ja" : "nein")")
            print("  Herunterskal.: \(downscale ? "ja (\(longSide)px lange Seite)" : "nein")")
            print("  Kollision:     \(mode)")
        }
        return 0

    case "set":
        var i = 1
        while i < args.count {
            switch args[i] {
            case "--quality":
                i += 1
                if i < args.count, let v = Double(args[i]), v > 0, v <= 1 {
                    d.set(v, forKey: "backup.jpegQuality")
                } else {
                    fputs("Fehler: --quality braucht eine Zahl 0.1–1.0\n", stderr); return 1
                }
            case "--mode":
                i += 1
                if i < args.count, ["rename","skip","overwrite"].contains(args[i]) {
                    d.set(args[i], forKey: "backup.collisionMode")
                } else {
                    fputs("Fehler: --mode erlaubt: rename, skip, overwrite\n", stderr); return 1
                }
            case "--dest":
                i += 1
                if i < args.count {
                    let url = URL(fileURLWithPath: args[i])
                    d.set(url.path, forKey: "backup.destinationDisplayPath")
                } else {
                    fputs("Fehler: --dest braucht einen Pfad\n", stderr); return 1
                }
            case "--downscale":
                d.set(true, forKey: "backup.downscaleEnabled")
            case "--no-downscale":
                d.set(false, forKey: "backup.downscaleEnabled")
            case "--long-side":
                i += 1
                if i < args.count, let v = Int(args[i]), v >= 100 {
                    d.set(v, forKey: "backup.longSidePixels")
                } else {
                    fputs("Fehler: --long-side braucht eine Zahl ≥ 100\n", stderr); return 1
                }
            case "--metadata":
                d.set(true, forKey: "backup.copyMetadata")
            case "--no-metadata":
                d.set(false, forKey: "backup.copyMetadata")
            default: break
            }
            i += 1
        }
        d.synchronize()
        if jsonMode {
            let obj: [String: Any] = ["ok": true]
            if let data = try? JSONSerialization.data(withJSONObject: obj),
               let s = String(data: data, encoding: .utf8) { print(s) }
        } else {
            print("Backup-Konfiguration gespeichert.")
        }
        return 0

    case "run":
        // Parse sources and options
        var sources: [URL] = []
        var destPath: String? = nil
        var modeStr: String? = nil
        var longSide: Int? = nil
        var quality: Double? = nil
        var i = 1
        while i < args.count {
            let a = args[i]
            if a == "--dest", i + 1 < args.count {
                destPath = args[i + 1]; i += 2
            } else if a == "--mode", i + 1 < args.count {
                modeStr = args[i + 1]; i += 2
            } else if a == "--long-side", i + 1 < args.count {
                longSide = Int(args[i + 1]); i += 2
            } else if a == "--quality", i + 1 < args.count {
                quality = Double(args[i + 1]); i += 2
            } else if a == "--json" {
                i += 1
            } else if !a.hasPrefix("--") {
                sources.append(URL(fileURLWithPath: a)); i += 1
            } else {
                i += 1
            }
        }
        guard !sources.isEmpty else {
            fputs("Fehler: backup run benötigt mindestens eine Quelldatei.\n", stderr)
            return 1
        }
        let root: URL
        if let dp = destPath {
            root = URL(fileURLWithPath: dp)
        } else {
            root = FileManager.default.urls(for: .picturesDirectory, in: .userDomainMask)[0]
                .appendingPathComponent("iPhoto/Backups")
        }
        let settings = BackupSettings()
        if let q = quality { settings.jpegQuality = q }
        if let ls = longSide { settings.longSidePixels = ls; settings.downscaleEnabled = true }
        if let m = modeStr, let mode = BackupSettings.CollisionMode(rawValue: m) {
            settings.collisionMode = mode
        }
        var written = 0, skipped = 0, failed = 0
        let batch = BackupService.Batch()
        var results = [BackupService.Result?](repeating: nil, count: sources.count)
        let resultsLock = NSLock()
        _ = try? offMain {
            DispatchQueue.concurrentPerform(iterations: sources.count) { idx in
                let result = BackupService.backup(source: sources[idx], root: root,
                                                  settings: settings, batch: batch)
                resultsLock.lock()
                results[idx] = result
                resultsLock.unlock()
            }
        }
        for (src, result) in zip(sources, results) {
            switch result ?? .failed(reason: "Backup fehlgeschlagen") {
            case .written:   written += 1
            case .skipped:   skipped += 1
            case .failed(let r):
                failed += 1
                if !jsonMode { fputs("FAIL \(src.lastPathComponent): \(r)\n", stderr) }
            }
        }
        if jsonMode {
            let obj: [String: Any] = ["written": written, "skipped": skipped, "failed": failed]
            if let data = try? JSONSerialization.data(withJSONObject: obj, options: [.sortedKeys]),
               let s = String(data: data, encoding: .utf8) { print(s) }
        } else {
            print("Backup: \(written) geschrieben, \(skipped) übersprungen, \(failed) fehlgeschlagen.")
        }
        return failed > 0 ? 1 : 0

    default:
        fputs("Fehler: Unbekannter backup-Unterbefehl '\(sub)'. Erlaubt: get, set, run\n", stderr)
        return 1
    }
}
