import AppKit
import Foundation

// MARK: - Bildvergleich (Duell-Modus, ELO-basiert)

enum CompareVerdict {
    case left, right, equal
}

extension ImageViewModel {

    func toggleCompareMode() {
        if compare.active {
            stopCompareMode()
        } else {
            startCompareMode()
        }
    }

    func startCompareMode() {
        compare.active = true
        compare.isPreparing = true
        let day = CatalogStore.dayString()
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let paths = CatalogStore.shared.pathsCompared(on: day)
            DispatchQueue.main.async { [weak self] in
                guard let self = self, self.compare.active else { return }
                self.compare.comparedDay = day
                self.compare.comparedToday = paths
                self.compare.isPreparing = false
                self.nextComparePair()
            }
        }
    }

    func stopCompareMode() {
        compare.active = false
        compare.leftID = nil
        compare.rightID = nil
        compare.lastPair = []
        compare.failedPreviewURLs = []
    }

    var compareLeftDocument: ImageDocument? {
        guard let id = compare.leftID,
              let idx = collection.documentIndexByID[id],
              idx < collection.documents.count else { return nil }
        let doc = collection.documents[idx]
        return (!doc.isTrashed && !doc.isBackedUp) ? doc : nil
    }

    var compareRightDocument: ImageDocument? {
        guard let id = compare.rightID,
              let idx = collection.documentIndexByID[id],
              idx < collection.documents.count else { return nil }
        let doc = collection.documents[idx]
        return (!doc.isTrashed && !doc.isBackedUp) ? doc : nil
    }

    // MARK: ELO-Verteilung

    /// Buckets für die Histogramm-Anzeige. Klassisches ELO-Raster mit 6 Stufen
    /// um die Baseline 1500 — ähnliche Optik wie das alte 0-5-Sterne-Histogramm.
    struct EloBucket: Identifiable {
        let id: Int
        let range: Range<Double>
        let label: String
        let short: String
    }

    static let compareEloBuckets: [EloBucket] = [
        EloBucket(id: 0, range: -.infinity ..< 1300, label: "< 1300",     short: "1300−"),
        EloBucket(id: 1, range: 1300 ..< 1400,       label: "1300–1400", short: "1300"),
        EloBucket(id: 2, range: 1400 ..< 1500,       label: "1400–1500", short: "1400"),
        EloBucket(id: 3, range: 1500 ..< 1600,       label: "1500–1600", short: "1500"),
        EloBucket(id: 4, range: 1600 ..< 1700,       label: "1600–1700", short: "1600"),
        EloBucket(id: 5, range: 1700 ..< .infinity,  label: "≥ 1700",    short: "1700+"),
    ]

    static func bucketIndex(forElo elo: Double) -> Int {
        for b in compareEloBuckets where b.range.contains(elo) { return b.id }
        return compareEloBuckets.count - 1
    }

    // MARK: Paar-Auswahl

    /// Wählt das nächste Duell-Paar. Strategie:
    /// 1) Bevorzuge Bilder mit wenigen bisherigen Matches (neue Bilder stabilisieren
    ///    sich schnell, bestehende driften nicht unnötig).
    /// 2) Als Gegner das nächstgelegene ELO — so ergeben sich aussagekräftige
    ///    Duelle statt einseitiger Blowouts.
    func nextComparePair() {
        iphotoBreadcrumb("nextComparePair: start")
        guard !compare.isPreparing else { return }
        // Serien-Modus: eingeklappte Stapel zeigen nur den Anführer, daher aus der Collection auffüllen.
        var seriesByID: [UUID: UUID] = [:]
        var pooled = visibleDocuments
        if compareSeriesOnly {
            var members: [ImageDocument] = []
            for leader in pooled {
                for id in stackMembersByLeader[leader.id] ?? [] {
                    guard let idx = collection.documentIndexByID[id] else { continue }
                    seriesByID[id] = leader.id
                    members.append(collection.documents[idx])
                }
            }
            pooled = members
        }
        var candidates = pooled.filter {
            !$0.isTrashed && !$0.isBackedUp && !compare.failedPreviewURLs.contains($0.url)
        }
        compare.allComparedToday = false
        rollOverComparedDay()
        if comparePerImageDailyLimit && !compare.comparedToday.isEmpty && candidates.count >= 2 {
            candidates = candidates.filter { !compare.comparedToday.contains($0.url.path) }
            compare.allComparedToday = candidates.count < 2
        }
        if compareSeriesOnly {
            var sizes: [UUID: Int] = [:]
            for doc in candidates { sizes[seriesByID[doc.id]!, default: 0] += 1 }
            candidates = candidates.filter { sizes[seriesByID[$0.id]!]! >= 2 }
        }
        guard candidates.count >= 2 else {
            compare.leftID = nil
            compare.rightID = nil
            return
        }

        // Anchor aus dem Pool der am wenigsten gespielten Bilder wählen
        let minMatches = candidates.map(\.eloMatches).min() ?? 0
        let leastPlayed = candidates.filter { $0.eloMatches <= minMatches + 2 }
        let pool = leastPlayed.count >= 2 ? leastPlayed : candidates
        // Überspringen soll im Serien-Modus nicht in derselben Zweier-Serie hängen bleiben.
        let lastSeries = Set(compare.lastPair.compactMap { seriesByID[$0] })
        let fresh = pool.filter { !lastSeries.contains(seriesByID[$0.id] ?? $0.id) }
        guard let anchor = (fresh.isEmpty ? pool : fresh).randomElement() else { return }

        // Partner: nächstgelegenes ELO (exkl. Anchor, möglichst nicht das letzte Paar)
        let others = candidates.filter { $0.id != anchor.id && seriesByID[$0.id] == seriesByID[anchor.id] }
        let closer: (ImageDocument, ImageDocument) -> Bool = {
            abs($0.elo - anchor.elo) < abs($1.elo - anchor.elo)
        }
        var partner = others.min(by: closer)!
        if others.count > 1,
           Set([anchor.id, partner.id]) == compare.lastPair,
           let alt = others.filter({ $0.id != partner.id }).min(by: closer) {
            partner = alt
        }

        (compare.leftID, compare.rightID) = DuelSides.assign(anchor.id, partner.id)
        compare.lastPair = Set([anchor.id, partner.id])
        ensureComparePreview(forID: anchor.id)
        ensureComparePreview(forID: partner.id)
    }

    // MARK: Duell auflösen

    /// ELO-Update beider Bilder nach dem Verdict. Sterne (rating) werden bewusst
    /// nicht angefasst — ELO ist ein separater Ranking-Score.
    func resolveCompare(_ verdict: CompareVerdict) {
        Log.info("EVENT compare-resolve verdict=\(verdict)")
        iphotoBreadcrumb("resolveCompare: start (\(verdict))")
        // Tageslimit prüfen (0 = unbegrenzt)
        if compareDailyLimit > 0 {
            let today = ComparisonState.todayString()
            if UserDefaults.standard.string(forKey: "compare.dailyDate") != today {
                compare.dailyCount = 0
                UserDefaults.standard.set(today, forKey: "compare.dailyDate")
            }
            if compare.dailyCount >= compareDailyLimit {
                stopCompareMode()
                return
            }
        }

        defer {
            iphotoBreadcrumb("resolveCompare: nextComparePair")
            nextComparePair()
        }
        guard let left = compareLeftDocument,
              let right = compareRightDocument else { return }

        compareUndoEntry = CompareUndoEntry(
            leftID: left.id, rightID: right.id,
            leftElo: left.elo, rightElo: right.elo,
            leftMatches: left.eloMatches, rightMatches: right.eloMatches,
            newlyCompared: [left.url.path, right.url.path].filter { !compare.comparedToday.contains($0) }
        )

        let leftScore: Double
        switch verdict {
        case .left:  leftScore = 1.0
        case .right: leftScore = 0.0
        case .equal: leftScore = 0.5
        }

        let (newLeft, newRight) = EloRating.update(
            leftRating: left.elo, leftMatches: left.eloMatches,
            rightRating: right.elo, rightMatches: right.eloMatches,
            leftScore: leftScore
        )
        applyEloUpdates([(left.id, newLeft), (right.id, newRight)])
        rollOverComparedDay()
        compare.comparedToday.formUnion([left.url.path, right.url.path])
        persistCompared(paths: [left.url.path, right.url.path], day: compare.comparedDay)

        if compareDailyLimit > 0 {
            compare.dailyCount += 1
            UserDefaults.standard.set(compare.dailyCount, forKey: "compare.dailyCount")
        }
        iphotoBreadcrumb("resolveCompare: done")
    }

    private func rollOverComparedDay() {
        let today = CatalogStore.dayString()
        guard compare.comparedDay != today else { return }
        compare.comparedDay = today
        compare.comparedToday = []
    }

    // MARK: Compare Undo

    func undoCompare(_ entry: CompareUndoEntry) {
        struct SaveOp { let path: String; let elo: Double; let matches: Int }
        var ops: [SaveOp] = []
        var docs = collection.documents
        if let idx = collection.documentIndexByID[entry.leftID], idx < docs.count {
            docs[idx].elo = entry.leftElo
            docs[idx].eloMatches = entry.leftMatches
            ops.append(SaveOp(path: docs[idx].url.path, elo: entry.leftElo, matches: entry.leftMatches))
        }
        if let idx = collection.documentIndexByID[entry.rightID], idx < docs.count {
            docs[idx].elo = entry.rightElo
            docs[idx].eloMatches = entry.rightMatches
            ops.append(SaveOp(path: docs[idx].url.path, elo: entry.rightElo, matches: entry.rightMatches))
        }
        collection.documents = docs
        invalidateVisibleOrder()
        compare.comparedToday.subtract(entry.newlyCompared)
        compare.allComparedToday = false
        if compare.active {
            compare.leftID = entry.leftID
            compare.rightID = entry.rightID
            compare.lastPair = [entry.leftID, entry.rightID]
            ensureComparePreview(forID: entry.leftID)
            ensureComparePreview(forID: entry.rightID)
        }
        if compareDailyLimit > 0 && compare.dailyCount > 0 {
            compare.dailyCount -= 1
            UserDefaults.standard.set(compare.dailyCount, forKey: "compare.dailyCount")
        }
        Self.compareWriteQueue.async {
            for op in ops { CatalogStore.shared.saveElo(path: op.path, elo: op.elo, eloMatches: op.matches) }
        }
        persistCompared(paths: entry.newlyCompared, day: nil)
    }

    // MARK: ELO-Konvergenz

    /// Konvergenz-Faktor 0.0–1.0: wie stabil ist das ELO-Ranking.
    /// Zielwert: 20 Duelle pro Bild (K-Faktor stabilisiert sich ab ~30 Matches).
    var eloConvergenceFactor: Double {
        let docs = visibleDocuments.filter { !$0.isTrashed && !$0.isBackedUp }
        guard !docs.isEmpty else { return 0 }
        let target: Double = 20
        let sum = docs.reduce(0.0) { $0 + min(1.0, Double($1.eloMatches) / target) }
        return sum / Double(docs.count)
    }

    private static let compareWriteQueue = DispatchQueue(label: "iphoto.compare.write", qos: .userInitiated)

    private func persistCompared(paths: [String], day: String?) {
        Self.compareWriteQueue.async { CatalogStore.shared.setLastCompared(paths: paths, day: day) }
    }

    private func applyEloUpdates(_ updates: [(id: UUID, elo: Double)]) {
        var docs = collection.documents
        var ops: [(path: String, elo: Double, matches: Int)] = []
        for update in updates {
            guard let idx = collection.documentIndexByID[update.id], idx < docs.count else { continue }
            docs[idx].elo = update.elo
            docs[idx].eloMatches += 1
            ops.append((docs[idx].url.path, update.elo, docs[idx].eloMatches))
        }
        iphotoBreadcrumb("applyEloUpdates: write \(ops.count)")
        collection.documents = docs
        Self.compareWriteQueue.async {
            for op in ops { CatalogStore.shared.saveElo(path: op.path, elo: op.elo, eloMatches: op.matches) }
        }
    }

    private func ensureComparePreview(forID id: UUID) {
        // Frisch aus der Collection auflösen — Kopien aus visibleDocuments können veraltet sein
        guard let idx0 = collection.documentIndexByID[id], idx0 < collection.documents.count else { return }
        let doc = collection.documents[idx0]
        guard
              doc.cgImage == nil, doc.previewImage == nil else { return }
        let url = doc.url
        guard !compare.loadInFlight.contains(url) else { return }
        compare.loadInFlight.insert(url)
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            autoreleasepool {
                let (accessURL, stopAccess) = BookmarkStore.shared.access(url: url)
                defer { stopAccess() }

                // Stage 1: quick 1500px preview for immediate display.
                let preview: CGImage?
                do {
                    preview = try RAWImageDecoder.thumbnail(url: accessURL, maxDimension: 1500)
                } catch {
                    Log.error("Vergleichs-Preview fehlgeschlagen '\(url.lastPathComponent)': \(error.localizedDescription)")
                    preview = nil
                }
                DispatchQueue.main.async { [weak self] in
                    guard let self = self else { return }
                    self.compare.loadInFlight.remove(url)
                    guard let preview = preview else {
                        self.compare.failedPreviewURLs.insert(url)
                        self.nextComparePair()
                        return
                    }
                    guard let idx = self.collection.documentIndexByURL[url],
                          self.collection.documents[idx].previewImage == nil else { return }
                    var doc = self.collection.documents[idx]
                    doc.previewImage = preview
                    self.collection.documents[idx] = doc
                }

                // Stage 2: decode full-res into cgImage for crisp zoom.
                guard preview != nil else { return }
                let (accessURL2, stopAccess2) = BookmarkStore.shared.access(url: url)
                defer { stopAccess2() }
                let fullRes: CGImage?
                do { fullRes = try RAWImageDecoder.decode(url: accessURL2) }
                catch {
                    Log.error("ERROR compare full-res-decode-failed detail=\(url.lastPathComponent) reason=\(error.localizedDescription)")
                    fullRes = nil
                }
                guard let fullRes = fullRes else { return }
                DispatchQueue.main.async { [weak self] in
                    guard let self = self,
                          let idx = self.collection.documentIndexByURL[url],
                          self.collection.documents[idx].cgImage == nil else { return }
                    var doc = self.collection.documents[idx]
                    doc.cgImage = fullRes
                    self.collection.documents[idx] = doc
                }
            }
        }
    }
}
