import AppKit
import Foundation

// MARK: - Ratings, Flags, Color Labels

extension ImageViewModel {

    /// Seriell, damit schnelle Änderungen in Eingabe-Reihenfolge im Katalog landen.
    static let catalogWriteQueue = DispatchQueue(label: "iphoto.catalog.write", qos: .userInitiated)

    // Tastatur, Panel und Kontextmenü teilen sich denselben Wirkbereich (#208).
    func setRating(_ r: Int) {
        guard let doc = collection.currentDocument else { return }
        setRating(r, for: doc)
    }

    func toggleFlag(_ flag: FlagStatus) {
        guard let doc = collection.currentDocument else { return }
        setFlagStatus(flag, for: doc)
    }

    func setColorLabel(_ label: ColorLabel) {
        guard let doc = collection.currentDocument else { return }
        setColorLabel(label, for: doc)
    }

    /// Bewerten per Taste; optional bei Einzelauswahl zum nächsten Bild (#209).
    /// Kürzel ohne Modifier; stehen auch in der Menüleiste.
    static let plainShortcutKeys: Set<String> = ["p", "P", "x", "X", "0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "\\"]

    func applyPlainShortcut(_ key: String) {
        switch key {
        case "\\":     adj.showOriginal.toggle()
        case "p", "P": markByKey { toggleFlag(.pick) }
        case "x", "X": markByKey { toggleFlag(.reject) }
        case "6":      markByKey { setColorLabel(.red) }
        case "7":      markByKey { setColorLabel(.yellow) }
        case "8":      markByKey { setColorLabel(.green) }
        case "9":      markByKey { setColorLabel(.blue) }
        default:
            if let r = Int(key), (0...5).contains(r) { markByKey { setRating(r) } }
        }
    }

    func markByKey(_ mark: () -> Void) {
        let before = collection.currentDocument?.id
        mark()
        // Fiel das Bild aus dem intelligenten Ordner, wurde schon weitergeschaltet.
        guard AppConfig.defaults.bool(forKey: AppConfig.autoAdvanceKey), !compare.active,
              collection.selectedIndices.count <= 1,
              collection.currentDocument?.id == before else { return }
        next()
    }

    func advanceIfCurrentExcluded(previousVisible: [ImageDocument]) {
        guard case .smartFolder = navSelection else { return }
        guard let cur = collection.currentDocument else { return }
        let newVisible = visibleDocuments
        guard !newVisible.contains(where: { $0.id == cur.id }) else { return }
        guard let pos = previousVisible.firstIndex(where: { $0.id == cur.id }) else { return }
        let targetPos = min(pos, newVisible.count - 1)
        guard targetPos >= 0 else { return }
        let nextDoc = newVisible[targetPos]
        guard let nextIdx = collectionIndex(for: nextDoc) else { return }
        collection.select(index: nextIdx)
        loadCurrentImage()
    }

    private func affectedIndices(for doc: ImageDocument) -> [Int] {
        guard let idx = collection.documentIndexByID[doc.id] else { return [] }
        return TargetScope.indices(
            target: idx, selected: collection.selectedIndices,
            stack: collapsedStackMembers(for: doc)?.compactMap { collectionIndex(for: $0) }
        ).filter { $0 < collection.documents.count }
    }

    func setRating(_ r: Int, for doc: ImageDocument) {
        let prev = visibleDocuments
        let indices = affectedIndices(for: doc)
        guard !indices.isEmpty else { return }
        var docs = collection.documents
        for idx in indices { docs[idx].rating = r }
        collection.documents = docs
        persistRatings(at: indices, label: "Bewertungen speichern…", icon: "star.fill")
        advanceIfCurrentExcluded(previousVisible: prev)
        Log.info("EVENT rating value=\(r) count=\(indices.count)")
    }

    func setFlagStatus(_ flag: FlagStatus, for doc: ImageDocument) {
        let prev = visibleDocuments
        let indices = affectedIndices(for: doc)
        guard !indices.isEmpty else { return }
        let allSet = indices.allSatisfy { collection.documents[$0].flagStatus == flag }
        let newStatus: FlagStatus = allSet ? .none : flag
        var docs = collection.documents
        for idx in indices { docs[idx].flagStatus = newStatus }
        collection.documents = docs
        persistRatings(at: indices, label: "Markierungen speichern…", icon: "flag.fill")
        advanceIfCurrentExcluded(previousVisible: prev)
        Log.info("EVENT flag status=\(newStatus.rawValue) count=\(indices.count)")
    }

    func setColorLabel(_ label: ColorLabel, for doc: ImageDocument) {
        let prev = visibleDocuments
        let indices = affectedIndices(for: doc)
        guard !indices.isEmpty else { return }
        let allSet = indices.allSatisfy { collection.documents[$0].colorLabel == label }
        let newLabel: ColorLabel = allSet ? .none : label
        var docs = collection.documents
        for idx in indices { docs[idx].colorLabel = newLabel }
        collection.documents = docs
        let urls = indices.map { collection.documents[$0].url }
        for url in urls { applyFinderColorLabel(newLabel, to: url) }
        persistRatings(at: indices, label: "Farb-Labels speichern…", icon: "tag.fill")
        advanceIfCurrentExcluded(previousVisible: prev)
        Log.info("EVENT color-label label=\(newLabel.rawValue) count=\(indices.count)")
    }

    private func applyFinderColorLabel(_ label: ColorLabel, to url: URL) {
        DispatchQueue.global(qos: .utility).async {
            let (accessURL, stop) = BookmarkStore.shared.access(url: url)
            defer { stop() }
            var values = URLResourceValues()
            values.labelNumber = label.finderLabelNumber
            var mutableURL = accessURL
            try? mutableURL.setResourceValues(values)
        }
    }

    /// Persistiert Ratings/Flags/Farb-Labels für mehrere Indizes asynchron (#4).
    func persistRatings(at indices: [Int], label: String, icon: String) {
        guard !indices.isEmpty else { return }
        invalidateVisibleOrder()
        struct Snap { let url: URL; let path: String; let rating: Int; let flag: String; let colorLabel: String }
        let snaps: [Snap] = indices.compactMap { idx in
            guard idx < collection.documents.count else { return nil }
            let doc = collection.documents[idx]
            return Snap(url: doc.url, path: doc.url.path,
                        rating: doc.rating, flag: doc.flagStatus.rawValue, colorLabel: doc.colorLabel.rawValue)
        }
        guard !snaps.isEmpty else { return }
        // Always run async — even for small batches avoids sync SQLite on main (#4).
        let showProgress = snaps.count >= 20
        let taskID = UUID()
        if showProgress {
            activity.enqueue(id: taskID, label: label, icon: icon,
                             done: 0, total: snaps.count, summaryVerb: "gespeichert")
        }
        Self.catalogWriteQueue.async { [weak self] in
            for (i, s) in snaps.enumerated() {
                CatalogStore.shared.saveRating(path: s.path, rating: s.rating, flag: s.flag, colorLabel: s.colorLabel)
                if showProgress {
                    let done = i + 1
                    if done % 10 == 0 || done == snaps.count {
                        DispatchQueue.main.async {
                            self?.activity.update(id: taskID, done: done, total: snaps.count)
                        }
                    }
                }
            }
            if showProgress {
                DispatchQueue.main.async { self?.activity.dequeue(id: taskID) }
            }
        }
    }
}
