import SwiftUI
import AppKit

struct ZoomableScrollView: NSViewRepresentable {
    let image: CGImage
    var documentID: UUID? = nil
    @Binding var zoomFactor: CGFloat
    @Binding var fitToWindow: Bool
    var alwaysFitOnImageChange: Bool = false
    // Inpaint mask drawing
    var maskModeEnabled: Bool = false
    var brushRadius: CGFloat = 20.0
    var isErasing: Bool = false
    var onMaskUpdate: ((MaskStrokes?) -> Void)? = nil
    var onSwipe: ((SwipeDetector.Direction) -> Void)? = nil
    var onRotate: ((RotationDetector.Direction) -> Void)? = nil

    func makeNSView(context: Context) -> PanScrollView {
        let scrollView = PanScrollView()
        scrollView.allowsMagnification = true
        scrollView.minMagnification = 0.01
        scrollView.maxMagnification = 32.0
        scrollView.hasHorizontalScroller = true
        scrollView.hasVerticalScroller = true
        scrollView.autohidesScrollers = true

        let clipView = CenteredClipView()
        clipView.drawsBackground = true
        clipView.backgroundColor = .windowBackgroundColor
        scrollView.contentView = clipView

        let imageView = NSImageView()
        imageView.imageScaling = .scaleNone
        imageView.imageAlignment = .alignCenter
        imageView.autoresizingMask = []
        scrollView.documentView = imageView

        context.coordinator.imageView = imageView
        context.coordinator.scrollView = scrollView

        scrollView.onMagnificationChange = { [weak coordinator = context.coordinator] mag in
            // Während Pinch kein @Published-Write pro Frame; liveMagnifyEnded schreibt den Endwert (#132)
            guard coordinator?.scrollView?.isLiveMagnifying != true else { return }
            coordinator?.zoomFactor.wrappedValue = mag
        }

        scrollView.onSmartZoom = { [weak coordinator = context.coordinator] in
            guard let coordinator = coordinator else { return }
            if abs(coordinator.zoomFactor.wrappedValue - 1.0) < 0.05 {
                coordinator.fitToWindow()
            } else {
                coordinator.scrollView?.magnification = 1.0
                coordinator.zoomFactor.wrappedValue = 1.0
            }
        }

        NotificationCenter.default.addObserver(
            context.coordinator,
            selector: #selector(Coordinator.liveMagnifyBegan(_:)),
            name: NSScrollView.willStartLiveMagnifyNotification,
            object: scrollView
        )
        NotificationCenter.default.addObserver(
            context.coordinator,
            selector: #selector(Coordinator.liveMagnifyEnded(_:)),
            name: NSScrollView.didEndLiveMagnifyNotification,
            object: scrollView
        )

        return scrollView
    }

    func updateNSView(_ scrollView: PanScrollView, context: Context) {
        let coordinator = context.coordinator

        // Inpaint props (always update, cheap)
        scrollView.maskModeEnabled = maskModeEnabled
        scrollView.brushRadius = brushRadius
        scrollView.isErasing = isErasing
        scrollView.onMaskUpdate = onMaskUpdate
        scrollView.onSwipe = onSwipe
        scrollView.onRotate = onRotate

        let imageChanged = coordinator.lastCGImage !== image
        if imageChanged {
            Log.trace("ZoomableScrollView: neues Bild angezeigt \(image.width)×\(image.height)")
            let oldWidth = CGFloat(coordinator.lastCGImage?.width ?? 0)
            coordinator.lastCGImage = image
            let newSize = NSSize(width: image.width, height: image.height)
            let nsImage = NSImage(cgImage: image, size: newSize)
            coordinator.imageView?.image = nsImage
            coordinator.imageView?.frame = NSRect(origin: .zero, size: newSize)

            if coordinator.lastDocumentID == documentID {
                scrollView.rescaleMask(to: newSize)
            } else {
                coordinator.lastDocumentID = documentID
                scrollView.resetMask()
            }

            if fitToWindow || alwaysFitOnImageChange {
                coordinator.fitToWindow()
                DispatchQueue.main.async { self.fitToWindow = false }
            } else if oldWidth > 0, let sv = coordinator.scrollView {
                let ratio = oldWidth / CGFloat(image.width)
                let adjusted = min(max(sv.magnification * ratio, sv.minMagnification), sv.maxMagnification)
                sv.magnification = adjusted
                coordinator.zoomFactor.wrappedValue = adjusted
            }
            return
        }

        if fitToWindow {
            DispatchQueue.main.async {
                coordinator.fitToWindow()
                self.fitToWindow = false
            }
        } else if !scrollView.isLiveMagnifying, !scrollView.inLiveResize, !scrollView.refitPending,
                  abs(scrollView.magnification - zoomFactor) > 0.001 {
            scrollView.magnification = zoomFactor
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(zoomFactor: $zoomFactor) }

    class Coordinator: NSObject {
        var zoomFactor: Binding<CGFloat>
        weak var imageView: NSImageView?
        weak var scrollView: PanScrollView?
        var lastCGImage: CGImage?
        var lastDocumentID: UUID?

        init(zoomFactor: Binding<CGFloat>) { self.zoomFactor = zoomFactor }

        func fitToWindow() {
            guard let scrollView = scrollView,
                  let imageView = imageView,
                  let img = imageView.image else { return }
            guard img.size.width > 0, img.size.height > 0 else { return }
            guard let clamped = scrollView.fitScale else {
                DispatchQueue.main.async { [weak self] in self?.fitToWindow() }
                return
            }
            scrollView.magnification = clamped
            zoomFactor.wrappedValue = clamped
        }

        @objc func liveMagnifyBegan(_ n: Notification) {
            (n.object as? PanScrollView)?.isLiveMagnifying = true
        }

        @objc func liveMagnifyEnded(_ n: Notification) {
            guard let sv = n.object as? PanScrollView else { return }
            sv.isLiveMagnifying = false
            zoomFactor.wrappedValue = sv.magnification
        }
    }
}

// MARK: - CenteredClipView

private class CenteredClipView: NSClipView {
    override func constrainBoundsRect(_ proposedBounds: NSRect) -> NSRect {
        var rect = super.constrainBoundsRect(proposedBounds)
        guard let doc = documentView else { return rect }
        let docFrame = doc.frame
        if rect.width > docFrame.width  { rect.origin.x = (docFrame.width  - rect.width)  / 2 }
        if rect.height > docFrame.height { rect.origin.y = (docFrame.height - rect.height) / 2 }
        return rect
    }
}

// MARK: - MaskOverlayView

/// Transparent NSView placed as subview of documentView (= image-space coordinates).
/// Paints a red overlay where the user has brushed the mask.
private class MaskOverlayView: NSView {
    private(set) var mask: MaskStrokes

    override init(frame: NSRect) {
        mask = MaskStrokes(size: frame.size)
        super.init(frame: frame)
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    override var isOpaque: Bool { false }

    /// Pass all mouse events through to PanScrollView.
    override func hitTest(_ point: NSPoint) -> NSView? { nil }

    func beginStroke(at point: NSPoint, radius: CGFloat, erase: Bool) {
        mask.strokes.append(.init(radius: radius, points: [point], erase: erase))
        invalidate(from: point, to: point, radius: radius)
    }

    func extendStroke(to point: NSPoint) {
        let i = mask.strokes.count - 1
        guard i >= 0, let last = mask.strokes[i].points.last else { return }
        mask.strokes[i].points.append(point)
        invalidate(from: last, to: point, radius: mask.strokes[i].radius)
    }

    func rescale(to size: CGSize) {
        mask = mask.scaled(to: size)
        setFrameSize(size)
        needsDisplay = true
    }

    func undoStroke() {
        guard mask.strokes.popLast() != nil else { return }
        needsDisplay = true
    }

    func restore(_ saved: MaskStrokes) {
        mask = saved.scaled(to: frame.size)
        needsDisplay = true
    }

    func clear() {
        mask.strokes = []
        needsDisplay = true
    }

    private func invalidate(from a: NSPoint, to b: NSPoint, radius: CGFloat) {
        setNeedsDisplay(NSRect(x: min(a.x, b.x), y: min(a.y, b.y),
                               width: abs(a.x - b.x), height: abs(a.y - b.y))
            .insetBy(dx: -radius - 1, dy: -radius - 1))
    }

    override func draw(_ dirtyRect: NSRect) {
        guard !mask.isEmpty, let ctx = NSGraphicsContext.current?.cgContext else { return }
        ctx.saveGState()
        ctx.clip(to: dirtyRect)
        // One transparency layer: overlapping strokes must not darken.
        ctx.setAlpha(0.5)
        ctx.beginTransparencyLayer(in: dirtyRect, auxiliaryInfo: nil)
        mask.draw(in: ctx, color: CGColor(red: 1, green: 0, blue: 0, alpha: 1), clip: dirtyRect)
        ctx.endTransparencyLayer()
        ctx.restoreGState()
    }
}

// MARK: - PanScrollView

class PanScrollView: NSScrollView {
    var onMagnificationChange: ((CGFloat) -> Void)?
    var onSmartZoom: (() -> Void)?
    var isLiveMagnifying = false
    var onSwipe: ((SwipeDetector.Direction) -> Void)?
    private var swipe = SwipeDetector()
    var onRotate: ((RotationDetector.Direction) -> Void)?
    private var rotation = RotationDetector()

    // Mask drawing
    var maskModeEnabled: Bool = false {
        didSet {
            window?.invalidateCursorRects(for: self)
        }
    }
    /// Radius in screen points, so the brush looks the same at every zoom level.
    var brushRadius: CGFloat = 20.0 {
        didSet { if brushRadius != oldValue { window?.invalidateCursorRects(for: self) } }
    }
    var isErasing = false
    var onMaskUpdate: ((MaskStrokes?) -> Void)?
    private var undoObserver: NSObjectProtocol?
    private var restoreObserver: NSObjectProtocol?

    private weak var maskOverlay: MaskOverlayView?
    private var clearObserver: NSObjectProtocol?

    private var dragStart: NSPoint?
    private var scrollOrigin: NSPoint?

    // MARK: - Fit bei Größen-/Bildschirmwechsel (#163, #164)

    var refitPending = false

    var fitScale: CGFloat? {
        guard let image = (documentView as? NSImageView)?.image else { return nil }
        let view = contentSize, size = image.size
        guard view.width > 0, view.height > 0, size.width > 0, size.height > 0 else { return nil }
        let scale = min(view.width / size.width, view.height / size.height)
        return min(max(scale, minMagnification), maxMagnification)
    }

    override func setFrameSize(_ newSize: NSSize) {
        // Nur ein eingepasstes Bild bleibt eingepasst; manueller Zoom bleibt unangetastet.
        let wasFitted = fitScale.map { abs(magnification - $0) < 0.001 } ?? false
        super.setFrameSize(newSize)
        guard wasFitted, let scale = fitScale, abs(scale - magnification) > 0.0001 else { return }
        magnification = scale
        if !inLiveResize { publishRefit() }
    }

    override func viewDidEndLiveResize() {
        super.viewDidEndLiveResize()
        publishRefit()
    }

    // Async: setFrameSize läuft während des SwiftUI-Layouts.
    private func publishRefit() {
        guard !refitPending else { return }
        refitPending = true
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.refitPending = false
            self.onMagnificationChange?(self.magnification)
        }
    }

    override func viewDidChangeBackingProperties() {
        super.viewDidChangeBackingProperties()
        documentView?.needsDisplay = true
        maskOverlay?.needsDisplay = true
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        guard clearObserver == nil else { return }
        clearObserver = NotificationCenter.default.addObserver(
            forName: .inpaintClearMask, object: nil, queue: .main
        ) { [weak self] _ in
            self?.maskOverlay?.clear()
            self?.onMaskUpdate?(nil)
        }
        undoObserver = NotificationCenter.default.addObserver(
            forName: .inpaintUndoStroke, object: nil, queue: .main
        ) { [weak self] _ in
            guard let overlay = self?.maskOverlay else { return }
            overlay.undoStroke()
            self?.onMaskUpdate?(overlay.mask)
        }
        restoreObserver = NotificationCenter.default.addObserver(
            forName: .inpaintRestoreMask, object: nil, queue: .main
        ) { [weak self] note in
            guard let self = self, let saved = note.userInfo?["mask"] as? MaskStrokes,
                  let size = self.documentView?.frame.size, size.height > 0, saved.size.height > 0,
                  // Rotated or cropped since then: the strokes no longer fit.
                  abs(saved.size.width / saved.size.height - size.width / size.height) < 0.01,
                  let overlay = self.ensureOverlay() else { return }
            overlay.restore(saved)
            self.onMaskUpdate?(overlay.mask)
        }
    }

    deinit {
        if let obs = clearObserver { NotificationCenter.default.removeObserver(obs) }
        if let obs = undoObserver { NotificationCenter.default.removeObserver(obs) }
        if let obs = restoreObserver { NotificationCenter.default.removeObserver(obs) }
    }

    // Same document in another resolution keeps the mask; a changed aspect ratio (rotate, crop) cannot.
    func rescaleMask(to size: NSSize) {
        guard let overlay = maskOverlay else { return }
        let old = overlay.mask.size
        guard abs(old.width / old.height - size.width / size.height) < 0.01 else { return resetMask() }
        overlay.rescale(to: size)
        onMaskUpdate?(overlay.mask)
    }

    // Called by ZoomableScrollView.updateNSView when another document is shown.
    func resetMask() {
        guard let overlay = maskOverlay else { return }
        overlay.removeFromSuperview()
        maskOverlay = nil
        onMaskUpdate?(nil)
    }

    // MARK: - Cursor

    override func resetCursorRects() {
        addCursorRect(bounds, cursor: maskModeEnabled ? brushCursor() : .openHand)
    }

    private func brushCursor() -> NSCursor {
        let side = brushRadius * 2 + 4
        let image = NSImage(size: NSSize(width: side, height: side), flipped: false) { rect in
            // Dark ring under a light one stays visible on any picture.
            for (color, width) in [(NSColor.black, CGFloat(3)), (NSColor.white, CGFloat(1))] {
                color.setStroke()
                let ring = NSBezierPath(ovalIn: rect.insetBy(dx: 2, dy: 2))
                ring.lineWidth = width
                ring.stroke()
            }
            return true
        }
        return NSCursor(image: image, hotSpot: NSPoint(x: side / 2, y: side / 2))
    }

    // MARK: - Zoom / Magnification

    override func magnify(with event: NSEvent) {
        super.magnify(with: event)
        onMagnificationChange?(magnification)
    }

    override func smartMagnify(with event: NSEvent) {
        onSmartZoom?()
    }

    override func scrollWheel(with event: NSEvent) {
        if event.phase == [] && event.momentumPhase == [] {
            let factor: CGFloat = event.deltaY > 0 ? 1.1 : (1.0 / 1.1)
            let newMag = min(max(magnification * factor, minMagnification), maxMagnification)
            let mouseInView = convert(event.locationInWindow, from: nil)
            setMagnification(newMag, centeredAt: mouseInView)
            onMagnificationChange?(magnification)
        } else {
            detectSwipe(event)
            super.scrollWheel(with: event)
        }
    }

    override func rotate(with event: NSEvent) {
        guard let onRotate = onRotate, !maskModeEnabled else { return super.rotate(with: event) }
        if event.phase.contains(.began) { rotation.begin() }
        if let direction = rotation.add(degrees: CGFloat(event.rotation)) { onRotate(direction) }
    }

    // Nur wenn in Wischrichtung nichts zu verschieben ist — sonst gehört die Geste dem Pan.
    private func detectSwipe(_ event: NSEvent) {
        guard let onSwipe = onSwipe, !maskModeEnabled, event.momentumPhase == [],
              let size = documentView?.frame.size else { return }
        if event.phase.contains(.began) { swipe.begin() }
        if let direction = swipe.add(dx: event.scrollingDeltaX, dy: event.scrollingDeltaY) {
            let fits = direction == .up
                ? size.height * magnification <= contentSize.height + 1
                : size.width * magnification <= contentSize.width + 1
            if fits { onSwipe(direction) }
        }
    }

    // MARK: - Mouse (pan + mask drawing)

    override func mouseDown(with event: NSEvent) {
        if maskModeEnabled {
            beginStroke(at: docPoint(for: event), erase: isErasing || event.modifierFlags.contains(.option))
        } else {
            dragStart = event.locationInWindow
            scrollOrigin = contentView.bounds.origin
            NSCursor.closedHand.push()
        }
    }

    override func mouseDragged(with event: NSEvent) {
        if maskModeEnabled {
            maskOverlay?.extendStroke(to: docPoint(for: event))
        } else {
            guard let start = dragStart, let origin = scrollOrigin else { return }
            let dx = event.locationInWindow.x - start.x
            let dy = event.locationInWindow.y - start.y
            contentView.scroll(to: NSPoint(x: origin.x - dx, y: origin.y - dy))
            reflectScrolledClipView(contentView)
        }
    }

    override func mouseUp(with event: NSEvent) {
        if maskModeEnabled {
            onMaskUpdate?(maskOverlay?.mask)
        } else {
            dragStart = nil; scrollOrigin = nil
            NSCursor.pop()
        }
    }

    // MARK: - Helpers

    private func docPoint(for event: NSEvent) -> NSPoint {
        guard let docView = documentView else {
            return convert(event.locationInWindow, from: nil)
        }
        return docView.convert(event.locationInWindow, from: nil)
    }

    private func ensureOverlay() -> MaskOverlayView? {
        if maskOverlay == nil, let docView = documentView {
            let overlay = MaskOverlayView(frame: NSRect(origin: .zero, size: docView.frame.size))
            docView.addSubview(overlay)
            maskOverlay = overlay
        }
        return maskOverlay
    }

    private func beginStroke(at point: NSPoint, erase: Bool) {
        ensureOverlay()?.beginStroke(at: point, radius: brushRadius / magnification, erase: erase)
    }
}
