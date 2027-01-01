import AppKit
import CoreImage

// MARK: - Adjustments Pipeline

extension ImageViewModel {

    func applyAdjustments(hiRes: Bool = false) {
        guard hasActiveAdjustments, let source = currentImage else {
            adj.adjustedImage = nil
            adj.displayImageVersion = UUID()
            return
        }

        var snap = adj.adjustments
        if !adj.bypassedAdjustments.isEmpty {
            let neutral = AdjustmentState()
            for kp in adj.bypassedAdjustments {
                if let dkp = kp as? WritableKeyPath<AdjustmentState, Double> {
                    snap[keyPath: dkp] = neutral[keyPath: dkp]
                }
            }
        }
        let token       = UUID()
        adj.renderToken = token
        let useRAW      = collection.currentDocument?.isRAW ?? false
        let rawURL      = collection.currentDocument?.url
        let nativeSize  = imageSize
        let startedAt   = Date()
        // Draft-Cap: 800 px während aktivem Slider-Drag; Hi-Res-Upgrade auf 1500 px
        // nach 250 ms Ruhe (siehe ImageViewModel.init-Debouncer-Kaskade).
        let scaleCap: Double = hiRes ? 1500.0 : 800.0

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }

            var ci: CIImage
            var exposureApplied = false
            var wbApplied = false

            let longestEdge  = max(nativeSize.width, nativeSize.height)
            let previewScale = longestEdge > 0 ? min(1.0, scaleCap / Double(longestEdge)) : 1.0

            if useRAW, let url = rawURL,
               let result = AdjustmentRenderer.rawPipeline(url: url, snap: snap,
                                                           scale: previewScale, draftMode: true) {
                ci = result.image
                exposureApplied = result.exposureApplied
                wbApplied = result.wbApplied
            } else {
                ci = CIImage(cgImage: source)
            }

            ci = AdjustmentRenderer.pipeline(ci, snap: snap,
                                             exposureApplied: exposureApplied, wbApplied: wbApplied)

            let result = self.adj.ciContext.createCGImage(ci, from: ci.extent)
            let ms = Int(Date().timeIntervalSince(startedAt) * 1000)
            DispatchQueue.main.async { [weak self] in
                guard let self = self, self.adj.renderToken == token else { return }
                self.adj.adjustedImage = result
                self.adj.displayImageVersion = UUID()
                let mode = hiRes ? "hi-res" : "draft"
                Log.info("ADJUST \(mode) \(ms) ms scale=\(String(format: "%.2f", previewScale))")
            }
        }
    }

    // MARK: - Rotation

    func rotateLeft() {
        adj.adjustments.turns = ((adj.adjustments.turns - 1) % 4 + 4) % 4
        adj.history.commit(adj.adjustments)
        applyAdjustments()
    }

    func rotateRight() {
        adj.adjustments.turns = (adj.adjustments.turns + 1) % 4
        adj.history.commit(adj.adjustments)
        applyAdjustments()
    }

    // MARK: - Undo / Redo

    func resetAdjustments() {
        adj.adjustments = AdjustmentState()
        adj.adjustedImage = nil
        versions.pendingMetadataEntries = nil
    }

    func revertAdjustments() {
        adj.adjustments = adj.lastPersisted
        applyAdjustments(hiRes: true)
    }

    func undoAdjustments() {
        guard let prev = adj.history.undo() else { return }
        adj.isUndoRedoing = true
        adj.adjustments = prev
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
            self?.adj.isUndoRedoing = false
        }
    }

    func redoAdjustments() {
        guard let next = adj.history.redo() else { return }
        adj.isUndoRedoing = true
        adj.adjustments = next
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
            self?.adj.isUndoRedoing = false
        }
    }

    // MARK: - Unified Undo

    /// Gemeinsamer Weg für Menü und ⌘Z: beim Maskieren der letzte Pinselstrich, dann Anpassungen, sonst die jüngste Aktion aus
    /// Vergleichsurteil, Papierkorb und Datei-Speichern.
    func performUndo() {
        if undoInpaintStroke() { return }
        if !compare.active && adj.history.canUndo {
            undoAdjustments()
            return
        }
        pruneTrashUndoStack()
        // Im Vergleichsmodus nie ins Datei-Undo fallen (#165)
        switch UndoOrder.latest(compare: compareUndoEntry?.date,
                                trash: trashUndoStack.last?.date,
                                save: compare.active ? nil : versions.undoStack.last?.date) {
        case .compare:
            if let entry = compareUndoEntry {
                undoCompare(entry)
                compareUndoEntry = nil
            }
        case .trash: undoTrash()
        case .save:  undoSave()
        case nil:    break
        }
    }

    func performRedo() {
        if adj.history.canRedo { redoAdjustments() }
        else { redoSave() }
    }

    // MARK: - Presets

    func applyPreset(_ preset: Preset) {
        Log.info("EVENT preset-apply name=\(preset.name)")
        adj.adjustments = preset.adjustments
    }

    func saveCurrentAsPreset(name: String, author: String? = nil) {
        Log.info("EVENT preset-save name=\(name)")
        let p = Preset(name: name, author: author, adjustments: adj.adjustments)
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            CatalogStore.shared.savePreset(p)
            let presets = CatalogStore.shared.allUserPresets()
            DispatchQueue.main.async { self?.adj.userPresets = presets }
        }
    }

    func deletePreset(_ preset: Preset) {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            CatalogStore.shared.deletePreset(id: preset.id)
            let presets = CatalogStore.shared.allUserPresets()
            DispatchQueue.main.async { self?.adj.userPresets = presets }
        }
    }

    func exportRecipe(_ preset: Preset) {
        guard let data = try? JSONEncoder().encode(preset) else { return }
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "\(preset.name).iphotorecipe"
        panel.allowedFileTypes = ["iphotorecipe"]
        panel.begin { [weak self] response in
            guard response == .OK, let url = panel.url else { return }
            do {
                try data.write(to: url)
            } catch {
                Log.error("Rezept exportieren fehlgeschlagen: \(error)")
                DispatchQueue.main.async {
                    self?.bannerError = "Rezept exportieren fehlgeschlagen: \(error.localizedDescription)"
                }
            }
        }
    }

    func importRecipe() {
        let panel = NSOpenPanel()
        panel.allowedFileTypes = ["iphotorecipe"]
        panel.allowsMultipleSelection = false
        panel.begin { [weak self] response in
            guard response == .OK, let url = panel.url else { return }
            DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                do {
                    var preset = try JSONDecoder().decode(Preset.self, from: Data(contentsOf: url))
                    preset.id = UUID()
                    CatalogStore.shared.savePreset(preset)
                    let presets = CatalogStore.shared.allUserPresets()
                    DispatchQueue.main.async { self?.adj.userPresets = presets }
                } catch {
                    Log.error("ERROR recipe-import detail=\(url.lastPathComponent) reason=\(error.localizedDescription)")
                    DispatchQueue.main.async {
                        let alert = NSAlert()
                        alert.messageText = "Recipe konnte nicht importiert werden"
                        alert.informativeText = "\(url.lastPathComponent): \(error.localizedDescription)"
                        alert.runModal()
                    }
                }
            }
        }
    }

    // MARK: - Copy / Paste

    func copyAdjustments() {
        adj.copiedAdjustments = adj.adjustments
    }

    func pasteAdjustments() {
        guard let src = adj.copiedAdjustments else { return }
        let targets: [Int] = collection.selectedIndices.isEmpty
            ? [collection.currentIndex]
            : Array(collection.selectedIndices)

        // Collect (index, path) pairs for non-current targets.
        var otherTargets: [(idx: Int, path: String)] = []
        for idx in targets where idx < collection.documents.count {
            if idx == collection.currentIndex {
                adj.adjustments = src
            } else {
                otherTargets.append((idx, collection.documents[idx].url.path))
            }
        }

        guard !otherTargets.isEmpty else { return }
        let snapshot = src
        let otherPaths = otherTargets.map { $0.path }

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            for path in otherPaths {
                CatalogStore.shared.saveAdjustments(path: path, adjustments: snapshot)
            }
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                // Update adj cache so next image switch picks up the new state.
                for path in otherPaths {
                    self.loader.notifyAdjustmentPersisted(path: path, state: snapshot)
                }
                // Batch write-back: set hasPersistedAdjustments flag in one array mutation.
                var docs = self.collection.documents
                for (idx, _) in otherTargets where idx < docs.count {
                    docs[idx].hasPersistedAdjustments = true
                }
                self.collection.documents = docs
            }
        }
    }

    func persistAdjustmentsForCurrent() {
        guard let doc = collection.currentDocument else { return }
        // Unverändert seit Laden/letztem Speichern → kein synchroner SQLite-Write pro Bildwechsel
        guard adj.adjustments != adj.lastPersisted else { return }
        let hasAdj = adj.adjustments != AdjustmentState()
        let path = doc.url.path
        let snapshot = adj.adjustments
        // Persist asynchronously — no sync SQLite on main per image switch.
        DispatchQueue.global(qos: .userInitiated).async {
            if hasAdj {
                CatalogStore.shared.saveAdjustments(path: path, adjustments: snapshot)
            } else {
                CatalogStore.shared.deleteAdjustments(path: path)
            }
        }
        adj.lastPersisted = adj.adjustments
        loader.notifyAdjustmentPersisted(path: doc.url.path, state: hasAdj ? adj.adjustments : nil)
        if let idx = collection.documentIndexByID[doc.id] {
            collection.documents[idx].hasPersistedAdjustments = hasAdj
        }
    }

    func adjustmentLabel() -> String {
        let a = adj.adjustments
        var parts: [String] = []
        if a.exposure   != 0 { parts.append(String(format: "Belichtung %+.1f EV", a.exposure)) }
        if a.brightness != 0 { parts.append(String(format: "Helligkeit %+.2f",    a.brightness)) }
        if a.contrast   != 1 { parts.append(String(format: "Kontrast %.2f",       a.contrast)) }
        if a.saturation != 1 { parts.append(String(format: "Sättigung %.2f",      a.saturation)) }
        if a.warmth     != 0 { parts.append(String(format: "Wärme %+.2f",         a.warmth)) }
        if a.turns      != 0 { parts.append("\(a.turns * 90)° gedreht") }
        if a.rotation   != 0 { parts.append(String(format: "Rotation %.1f°",      a.rotation)) }
        if a.cropRect != CGRect(x: 0, y: 0, width: 1, height: 1) { parts.append("Zugeschnitten") }
        let curveDefault = zip(a.curvePoints, CurvesView.defaultPoints).allSatisfy {
            abs($0.x - $1.x) < 0.001 && abs($0.y - $1.y) < 0.001
        }
        if !curveDefault { parts.append("Kurve") }
        return parts.isEmpty ? "Anpassungen" : parts.joined(separator: " · ")
    }
}
