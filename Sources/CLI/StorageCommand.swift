import Foundation

// MARK: - Storage

func runStorage(_ args: [String]) -> Int32 {
    let jsonMode = args.contains("--json")
    let catalog  = CatalogStore(dbPath: envDBPath())

    let images   = catalog.allImages()
    let trashed  = catalog.trashedPaths()
    let backedUp = catalog.backedUpPaths()

    let totalCount  = images.count
    let trashedCount = trashed.count
    let backedCount  = backedUp.count
    let totalBytes: Int64 = images.reduce(0) { $0 + $1.sizeBytes }

    if jsonMode {
        let obj: [String: Any] = [
            "total_images":   totalCount,
            "backed_up":      backedCount,
            "trashed":        trashedCount,
            "library_bytes":  totalBytes
        ]
        if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
           let s = String(data: d, encoding: .utf8) { print(s) }
    } else {
        let fmt = ByteCountFormatter()
        fmt.allowedUnits = [.useGB, .useMB, .useKB]
        fmt.countStyle = .file
        print("Speicherübersicht:")
        print("  Bilder gesamt:  \(totalCount)")
        print("  Gesichert:      \(backedCount)")
        print("  Papierkorb:     \(trashedCount)")
        print("  Bibliotheksgröße: \(fmt.string(fromByteCount: totalBytes))")
    }
    return 0
}
