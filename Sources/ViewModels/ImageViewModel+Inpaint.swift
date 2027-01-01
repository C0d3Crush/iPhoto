import Foundation
import CoreGraphics

// MARK: - InpaintState

final class InpaintState: ObservableObject {
    @Published var isMaskingMode: Bool = false
    @Published var isRunning: Bool = false
    @Published var resultImage: CGImage? = nil
    @Published var errorMessage: String? = nil
    @Published var statusMessage: String? = nil
    @Published var brushRadius: CGFloat = 20.0
    @Published var isErasing: Bool = false

    // Written by PanScrollView (mask-drawing canvas), read on inpaint submission.
    var pendingMask: MaskStrokes? = nil

    // Last finished pass, so its result can be dropped while the strokes come back.
    var lastPass: (mask: MaskStrokes, base: CGImage?)? = nil

    // Token + URL to detect stale completions after image switch.
    var runToken: UUID = UUID()
    var runURL: URL? = nil
    // Cancel closure to terminate the subprocess when clearing mid-run.
    var cancelProcess: (() -> Void)? = nil

    var engine: InpaintProcessor.Engine {
        get { UserDefaults.standard.string(forKey: "inpaint.engine").flatMap(InpaintProcessor.Engine.init) ?? .lama }
        set { UserDefaults.standard.set(newValue.rawValue, forKey: "inpaint.engine") }
    }
    var lamaModelPath: String {
        get { UserDefaults.standard.string(forKey: "inpaint.lamaModelPath") ?? InpaintProcessor.defaultLaMaPath }
        set { UserDefaults.standard.set(newValue, forKey: "inpaint.lamaModelPath") }
    }
    var cmtDirectory: String {
        get { UserDefaults.standard.string(forKey: "inpaint.cmtDirectory") ?? InpaintProcessor.defaultCMTDirectory }
        set { UserDefaults.standard.set(newValue, forKey: "inpaint.cmtDirectory") }
    }
    var checkpointPath: String {
        get { UserDefaults.standard.string(forKey: "inpaint.checkpointPath") ?? InpaintProcessor.defaultCheckpointPath }
        set { UserDefaults.standard.set(newValue, forKey: "inpaint.checkpointPath") }
    }
    var python3Path: String {
        get { UserDefaults.standard.string(forKey: "inpaint.python3Path") ?? InpaintProcessor.defaultPython3Path }
        set { UserDefaults.standard.set(newValue, forKey: "inpaint.python3Path") }
    }
}

// MARK: - ImageViewModel extension

extension ImageViewModel {

    func startInpaint() {
        guard let doc = collection.currentDocument else {
            inpaint.errorMessage = "Kein Bild geladen"
            return
        }
        guard let strokes = inpaint.pendingMask, !strokes.isEmpty else {
            inpaint.errorMessage = "Keine Maske gezeichnet — zuerst den Bereich anmalen"
            return
        }

        let token = UUID()
        let url   = doc.url
        // A further pass continues on the last result; the displayed image may only be a preview.
        let base  = inpaint.resultImage
        var snap  = adj.adjustments
        let neutral = AdjustmentState()
        for case let key as WritableKeyPath<AdjustmentState, Double> in adj.bypassedAdjustments {
            snap[keyPath: key] = neutral[keyPath: key]
        }
        inpaint.runToken  = token
        inpaint.runURL    = url
        inpaint.isRunning    = true
        inpaint.errorMessage = nil
        inpaint.statusMessage = "\(inpaint.engine.title) läuft… (auf der CPU etwa 10–30 s)"

        let config = InpaintProcessor.Config(
            engine:         inpaint.engine,
            cmtDirectory:   inpaint.cmtDirectory,
            checkpointPath: inpaint.engine == .lama ? inpaint.lamaModelPath : inpaint.checkpointPath,
            python3Path:    inpaint.python3Path
        )

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            do {
                let (accessURL, stopAccess) = BookmarkStore.shared.access(url: url)
                defer { stopAccess() }
                // TIFF/PNG are saved at source depth and profile; doc.cgImage is the 8-bit display decode.
                let lossless = !InpaintProcessor.saveTarget(for: url).format.supportsQuality
                let image: CGImage
                if let base = base {
                    image = base
                } else if snap != neutral {
                    image = try AdjustmentRenderer.renderForExport(document: doc, adjustments: snap,
                                                                   keepDepth: lossless)
                } else if lossless {
                    image = try RAWImageDecoder.decode(url: accessURL, keepDepth: true)
                } else {
                    image = try doc.cgImage ?? RAWImageDecoder.decode(url: accessURL)
                }
                let size = CGSize(width: image.width, height: image.height)
                guard let maskImage = strokes.scaled(to: size).rasterize() else {
                    throw InpaintProcessor.InpaintError.imageConversionFailed
                }
                let result = try InpaintProcessor.run(image: image, mask: maskImage, config: config,
                    taskStarted: { [weak self] process in
                        DispatchQueue.main.async {
                            // Cancelled or replaced before the process had started.
                            guard self?.inpaint.runToken == token else { process.terminate(); return }
                            self?.inpaint.cancelProcess = { process.terminate() }
                        }
                    })
                DispatchQueue.main.async { [weak self] in
                    guard let self = self,
                          self.inpaint.runToken == token,
                          self.collection.currentDocument?.url == url else { return }
                    self.inpaint.lastPass      = (strokes, base)
                    self.inpaint.resultImage   = result
                    self.inpaint.isRunning     = false
                    self.inpaint.statusMessage = "Ergebnis bereit"
                    self.inpaint.isMaskingMode = false
                    self.inpaint.cancelProcess = nil
                    // Applied strokes must not be repeated by the next pass.
                    self.inpaint.pendingMask = nil
                    NotificationCenter.default.post(name: .inpaintClearMask, object: nil)
                }
            } catch {
                DispatchQueue.main.async { [weak self] in
                    guard let self = self, self.inpaint.runToken == token else { return }
                    self.inpaint.isRunning     = false
                    self.inpaint.cancelProcess = nil
                    self.inpaint.errorMessage  = error.localizedDescription
                    self.inpaint.statusMessage = nil
                    Log.error("Inpaint fehlgeschlagen: \(error.localizedDescription)")
                }
            }
        }
    }

    /// Stops the running job; mask and earlier result stay.
    func cancelInpaint() {
        inpaint.runToken      = UUID()
        inpaint.cancelProcess?()
        inpaint.cancelProcess = nil
        inpaint.isRunning     = false
        inpaint.statusMessage = "Abgebrochen"
    }

    /// Drops the last result but keeps its mask, e.g. to refine the strokes and run again.
    func discardInpaintResult() {
        guard !inpaint.isRunning, let pass = inpaint.lastPass else { return }
        inpaint.lastPass      = nil
        inpaint.resultImage   = pass.base
        inpaint.statusMessage = nil
        inpaint.errorMessage  = nil
        inpaint.isMaskingMode = true
        NotificationCenter.default.post(name: .inpaintRestoreMask, object: nil, userInfo: ["mask": pass.mask])
    }

    /// ⌘Z while painting takes back the last stroke. Returns false when there is none.
    func undoInpaintStroke() -> Bool {
        guard inpaint.isMaskingMode, !inpaint.isRunning,
              let mask = inpaint.pendingMask, !mask.strokes.isEmpty else { return false }
        NotificationCenter.default.post(name: .inpaintUndoStroke, object: nil)
        return true
    }

    func clearInpaint() {
        inpaint.runToken      = UUID()   // invalidates any in-flight completion
        inpaint.cancelProcess?()         // terminate subprocess if running
        inpaint.cancelProcess  = nil
        inpaint.isRunning      = false
        inpaint.resultImage    = nil
        inpaint.lastPass       = nil
        inpaint.pendingMask = nil
        inpaint.statusMessage  = nil
        inpaint.errorMessage   = nil
        inpaint.isMaskingMode  = false
        NotificationCenter.default.post(name: .inpaintClearMask, object: nil)
    }

    func saveInpaintResult() {
        guard let result = inpaint.resultImage,
              let sourceURL = inpaint.runURL ?? collection.currentDocument?.url else { return }
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            do {
                let (destURL, format) = InpaintProcessor.saveTarget(for: sourceURL)
                try ImageExporter.exportSingle(image: result, to: destURL, format: format, quality: 0.95, sourceURL: sourceURL, keepProfile: true)
                DispatchQueue.main.async { [weak self] in
                    guard let self = self else { return }
                    self.clearInpaint()
                    self.importFiles([destURL], selectFirst: true)
                }
            } catch {
                DispatchQueue.main.async { [weak self] in
                    self?.inpaint.errorMessage = "Speichern fehlgeschlagen: \(error.localizedDescription)"
                }
            }
        }
    }
}

// MARK: - Notification name

extension Notification.Name {
    static let inpaintClearMask = Notification.Name("iPhoto.inpaintClearMask")
    static let inpaintRestoreMask = Notification.Name("iPhoto.inpaintRestoreMask")
    static let inpaintUndoStroke = Notification.Name("iPhoto.inpaintUndoStroke")
}
