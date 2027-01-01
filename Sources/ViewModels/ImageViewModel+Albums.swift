import AppKit
import Foundation

// MARK: - Albums

extension ImageViewModel {

    func selectAlbum(_ album: Album) {
        Log.info("Album gewählt: '\(album.name)' (\(album.photoURLs.count) Fotos)")
        let albumID = album.id
        let photoURLs = album.photoURLs

        navSelection = .album(albumID)

        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }

            let existing = Set(self.collection.documents.map { $0.url.standardizedFileURL })
            let missing = photoURLs.filter { !existing.contains($0.standardizedFileURL) && self.isSupportedFormat($0) }
            if !missing.isEmpty {
                Log.info("Importiere \(missing.count) fehlende Album-Fotos")
                self.importFiles(missing, selectFirst: false)
            }

            if let firstURL = photoURLs.first,
               let idx = self.collection.documentIndexByURL[firstURL.standardized] {
                Log.info("Wähle erstes Album-Foto bei Index \(idx)")
                self.collection.select(index: idx)
                self.loadCurrentImage()
            }
        }
    }

    func createAlbum(name: String) {
        Log.info("EVENT album-create name=\(name)")
        let album = Album(name: name)
        library.albums.append(album)
        library.saveAlbums()
        let idStr = album.id.uuidString, nameStr = album.name
        DispatchQueue.global(qos: .userInitiated).async {
            CatalogStore.shared.saveAlbum(id: idStr, name: nameStr)
        }
        navSelection = .album(album.id) as NavSelection?
        syncAlbumToFilesystem(album)
    }

    func deleteAlbum(_ album: Album) {
        Log.info("EVENT album-delete name=\(album.name) count=\(album.photoURLs.count)")
        removeAlbums([album], message: "Album „\(album.name)“ gelöscht (\(album.photoURLs.count) Fotos)")
    }

    func deleteSelectedSidebarAlbums() {
        let ids = sidebarSelectedAlbumIDs
        guard ids.count > 1 else { return }
        let toDelete = library.albums.filter { ids.contains($0.id) }
        Log.info("EVENT album-delete-batch count=\(toDelete.count)")
        removeAlbums(toDelete, message: "\(toDelete.count) Alben gelöscht")
        sidebarSelectedAlbumIDs = []
        sidebarAnchorAlbumID = nil
    }

    private func removeAlbums(_ albums: [Album], message: String) {
        let ids = Set(albums.map { $0.id })
        let removed = library.albums.enumerated().filter { ids.contains($0.element.id) }
            .map { (index: $0.offset, album: $0.element) }
        guard !removed.isEmpty else { return }
        for album in albums { removeAlbumFromFilesystem(album) }
        library.albums.removeAll { ids.contains($0.id) }
        if case .album(let id) = navSelection, ids.contains(id) { navSelection = .library }
        library.saveAlbums()
        DispatchQueue.global(qos: .userInitiated).async {
            for id in ids { CatalogStore.shared.deleteAlbum(id: id.uuidString) }
        }
        undoNotices.append(UndoNotice(message: message) { [weak self] in self?.restoreAlbums(removed) })
    }

    private func restoreAlbums(_ removed: [(index: Int, album: Album)]) {
        var albums = library.albums
        for entry in removed { albums.insert(entry.album, at: min(entry.index, albums.count)) }
        library.albums = albums
        library.saveAlbums()
        DispatchQueue.global(qos: .userInitiated).async {
            for (_, album) in removed {
                let id = album.id.uuidString
                CatalogStore.shared.saveAlbum(id: id, name: album.name)
                for (order, url) in album.photoURLs.enumerated() {
                    CatalogStore.shared.addImage(path: url.path, toAlbum: id, order: order)
                }
            }
        }
        for entry in removed { syncAlbumToFilesystem(entry.album) }
    }

    func renameAlbum(_ album: Album, to name: String) {
        Log.info("EVENT album-rename old=\(album.name) new=\(name)")
        guard let idx = library.albums.firstIndex(where: { $0.id == album.id }) else { return }
        let oldDir = albumSystemPath(for: album)
        library.albums[idx].name = name
        library.saveAlbums()
        let idStr = album.id.uuidString
        DispatchQueue.global(qos: .userInitiated).async {
            CatalogStore.shared.saveAlbum(id: idStr, name: name)
        }
        syncAlbumToFilesystem(library.albums[idx], removingOldAt: oldDir)
    }

    func setCoverPhoto(_ url: URL, forAlbum album: Album) {
        guard let idx = library.albums.firstIndex(where: { $0.id == album.id }) else { return }
        library.albums[idx].coverPhotoURL = url
        library.saveAlbums()
    }

    func updateAlbum(_ album: Album, name: String, description: String?) {
        guard let idx = library.albums.firstIndex(where: { $0.id == album.id }) else { return }
        let nameChanged = library.albums[idx].name != name
        let oldDir = nameChanged ? albumSystemPath(for: library.albums[idx]) : nil
        library.albums[idx].name = name
        library.albums[idx].albumDescription = description?.isEmpty == false ? description : nil
        library.saveAlbums()
        if nameChanged {
            let idStr = album.id.uuidString
            DispatchQueue.global(qos: .userInitiated).async {
                CatalogStore.shared.saveAlbum(id: idStr, name: name)
            }
            syncAlbumToFilesystem(library.albums[idx], removingOldAt: oldDir)
        }
    }

    func addToAlbum(_ document: ImageDocument, albumID: UUID) {
        guard let idx = library.albums.firstIndex(where: { $0.id == albumID }) else { return }
        guard !library.albums[idx].photoURLs.contains(document.url) else { return }
        library.albums[idx].photoURLs.append(document.url)
        library.saveAlbums()
        let path = document.url.path, albumIDStr = albumID.uuidString
        let order = library.albums[idx].photoURLs.count - 1
        DispatchQueue.global(qos: .userInitiated).async {
            CatalogStore.shared.addImage(path: path, toAlbum: albumIDStr, order: order)
        }
        Log.info("EVENT album-add count=1")
        syncAlbumToFilesystem(library.albums[idx])
    }

    func addSelectedToAlbum(albumID: UUID) {
        guard let idx = library.albums.firstIndex(where: { $0.id == albumID }) else { return }
        var existingURLs = Set(library.albums[idx].photoURLs)
        var newURLs: [URL] = []
        for colIdx in collection.selectedIndices {
            guard colIdx < collection.documents.count else { continue }
            let url = collection.documents[colIdx].url
            guard existingURLs.insert(url).inserted else { continue }
            newURLs.append(url)
        }
        guard !newURLs.isEmpty else { return }
        let baseOrder = library.albums[idx].photoURLs.count
        let albumIDStr = albumID.uuidString
        let entries = newURLs.enumerated().map { (i, url) in (url.path, baseOrder + i) }
        DispatchQueue.global(qos: .userInitiated).async {
            for (path, order) in entries {
                CatalogStore.shared.addImage(path: path, toAlbum: albumIDStr, order: order)
            }
        }
        library.albums[idx].photoURLs.append(contentsOf: newURLs)
        library.saveAlbums()
        Log.info("EVENT album-add count=\(newURLs.count)")
        syncAlbumToFilesystem(library.albums[idx])
    }

    func removeFromAlbum(_ document: ImageDocument, albumID: UUID) {
        guard let idx = library.albums.firstIndex(where: { $0.id == albumID }) else { return }
        Log.info("EVENT album-remove count=1 album=\(library.albums[idx].name)")
        library.albums[idx].photoURLs.removeAll { $0 == document.url }
        library.saveAlbums()
        let path = document.url.path, albumIDStr = albumID.uuidString
        DispatchQueue.global(qos: .userInitiated).async {
            CatalogStore.shared.removeImage(path: path, fromAlbum: albumIDStr)
        }
        syncAlbumToFilesystem(library.albums[idx])
    }

    func removeURLsFromAllAlbums(_ urls: Set<URL>) {
        var albums = library.albums
        var changed = false
        for idx in albums.indices {
            let before = albums[idx].photoURLs.count
            albums[idx].photoURLs.removeAll { urls.contains($0) }
            if albums[idx].photoURLs.count != before { changed = true }
        }
        if changed {
            library.albums = albums
            library.saveAlbums()
        }
    }

    // Called with a snapshot taken on Main; runs fileExists on BG, writes back on Main.
    func purgeStaleAlbumReferences(snapshot: [Album]) {
        var deadURLsByID: [UUID: Set<URL>] = [:]
        for album in snapshot {
            // Nicht eingehängtes Laufwerk ≠ gelöscht: solche Verweise bleiben im Album.
            let dead = Set(album.photoURLs.filter { MissingFile.status(path: $0.path) == .deleted })
            if !dead.isEmpty { deadURLsByID[album.id] = dead }
        }
        guard !deadURLsByID.isEmpty else { return }
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            var albums = self.library.albums
            for idx in albums.indices {
                if let dead = deadURLsByID[albums[idx].id] {
                    albums[idx].photoURLs.removeAll { dead.contains($0) }
                }
            }
            self.library.albums = albums
            self.library.saveAlbums()
        }
    }

    // MARK: - Album Filesystem Sync

    static let albumsSystemFolderName = "Alben"

    var albumsSystemRoot: URL {
        FileManager.default.urls(for: .picturesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("iPhoto")
            .appendingPathComponent(Self.albumsSystemFolderName)
    }

    static func sanitizedFolderName(_ name: String) -> String {
        var s = name
            .replacingOccurrences(of: "/", with: "-")
            .replacingOccurrences(of: ":", with: "-")
            .replacingOccurrences(of: "\0", with: "")
        while s.hasPrefix(".") { s = String(s.dropFirst()) }
        return s.isEmpty ? "Album" : s
    }

    func albumSystemPath(for album: Album) -> URL {
        albumsSystemRoot.appendingPathComponent(Self.sanitizedFolderName(album.name))
    }

    // Manifest maps source-path → dest-filename so we never compare file content.
    private static let manifestFilename = ".iphoto_manifest.json"

    private func loadManifest(at dir: URL) -> [String: String] {
        let url = dir.appendingPathComponent(Self.manifestFilename)
        guard let data = try? Data(contentsOf: url),
              let dict = try? JSONDecoder().decode([String: String].self, from: data) else { return [:] }
        return dict
    }

    private func saveManifest(_ manifest: [String: String], at dir: URL) {
        guard let data = try? JSONEncoder().encode(manifest) else { return }
        try? data.write(to: dir.appendingPathComponent(Self.manifestFilename))
    }

    func syncAlbumToFilesystem(_ album: Album, removingOldAt oldDir: URL? = nil) {
        let photoURLs = album.photoURLs
        let dir = albumSystemPath(for: album)
        let capturedOld = oldDir

        albumFSQueue.async {
            let fm = FileManager.default
            if let old = capturedOld {
                try? fm.removeItem(at: old)
            }
            try? fm.createDirectory(at: dir, withIntermediateDirectories: true)

            var manifest = self.loadManifest(at: dir)
            let wantedPaths = Set(photoURLs.map { $0.standardized.path })

            // Remove dest files whose source is no longer in the album
            for (srcPath, destName) in manifest where !wantedPaths.contains(srcPath) {
                try? fm.removeItem(at: dir.appendingPathComponent(destName))
                manifest.removeValue(forKey: srcPath)
            }
            // Migrate any old symlinks to real files (backward compat)
            if let contents = try? fm.contentsOfDirectory(at: dir, includingPropertiesForKeys: [.isSymbolicLinkKey]) {
                for link in contents where link.lastPathComponent != Self.manifestFilename {
                    guard (try? link.resourceValues(forKeys: [.isSymbolicLinkKey]).isSymbolicLink) == true else { continue }
                    if let dest = try? fm.destinationOfSymbolicLink(atPath: link.path) {
                        let srcURL = URL(fileURLWithPath: dest).standardized
                        try? fm.removeItem(at: link)
                        if wantedPaths.contains(srcURL.path) {
                            try? fm.copyItem(at: srcURL, to: link)
                        }
                    } else {
                        try? fm.removeItem(at: link)
                    }
                }
            }

            // Copy photos not yet in manifest (or claim pre-existing files for migration)
            var usedNames = Set(manifest.values)
            for photoURL in photoURLs {
                let srcPath = photoURL.standardized.path
                if let destName = manifest[srcPath] {
                    let destURL = dir.appendingPathComponent(destName)
                    if fm.fileExists(atPath: destURL.path) {
                        // Re-copy only if source was modified after the destination (stale copy).
                        // Quelle nicht erreichbar (Laufwerk abgesteckt) → vorhandene Kopie behalten.
                        guard fm.fileExists(atPath: srcPath) else { continue }
                        let srcMtime = (try? fm.attributesOfItem(atPath: srcPath))?[.modificationDate] as? Date
                        let dstMtime = (try? fm.attributesOfItem(atPath: destURL.path))?[.modificationDate] as? Date
                        if let s = srcMtime, let d = dstMtime, s <= d { continue }
                        // Fall through to re-copy.
                        try? fm.removeItem(at: destURL)
                    }
                }
                // Find a unique dest filename
                var destName = photoURL.lastPathComponent
                var counter  = 1
                while usedNames.contains(destName) {
                    let base = (photoURL.lastPathComponent as NSString).deletingPathExtension
                    let ext  = (photoURL.lastPathComponent as NSString).pathExtension
                    destName = ext.isEmpty ? "\(base)_\(counter)" : "\(base)_\(counter).\(ext)"
                    counter += 1
                }
                let destURL = dir.appendingPathComponent(destName)
                if fm.fileExists(atPath: destURL.path) {
                    // Pre-existing file (from old sync) — claim it without re-copying
                    manifest[srcPath] = destName
                    usedNames.insert(destName)
                } else if (try? fm.copyItem(at: photoURL, to: destURL)) != nil {
                    manifest[srcPath] = destName
                    usedNames.insert(destName)
                } else {
                    Log.error("ERROR album-fs-sync copy-failed detail=\(photoURL.lastPathComponent) album=\(album.name)")
                }
            }

            self.saveManifest(manifest, at: dir)
            Log.info("Album Filesystem-Sync: \"\(album.name)\" → \(photoURLs.count) Dateien in \(dir.path)")
        }
    }

    private func removeAlbumFromFilesystem(_ album: Album) {
        let dir = albumSystemPath(for: album)
        // Safety: only delete a direct child of albumsSystemRoot to prevent path-traversal damage
        guard dir.deletingLastPathComponent().standardized.path == albumsSystemRoot.standardized.path else {
            Log.error("removeAlbumFromFilesystem: Pfad außerhalb des Album-Roots, Löschen abgebrochen: \(dir.path)")
            return
        }
        albumFSQueue.async {
            do {
                try FileManager.default.removeItem(at: dir)
            } catch {
                Log.error("ERROR album-fs album-dir-remove-failed detail=\(dir.lastPathComponent): \(error.localizedDescription)")
            }
        }
    }
}
