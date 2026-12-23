import SwiftUI
import AppKit

struct ZoomableScrollView: NSViewRepresentable {
    let image: CGImage
    @Binding var zoomFactor: CGFloat
    @Binding var fitToWindow: Bool
    var alwaysFitOnImageChange: Bool = false
    // Inpaint mask drawing
    var maskModeEnabled: Bool = false
    var brushRadius: CGFloat = 20.0
    var onMaskUpdate: ((NSBitmapImageRep?) -> Void)? = nil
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

            scrollView.resetMask()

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
    private var maskCtx: CGContext?
    private(set) var imageSize: CGSize = .zero

    override var isOpaque: Bool { false }

    /// Pass all mouse events through to PanScrollView.
    override func hitTest(_ point: NSPoint) -> NSView? { nil }

    func initialize(size: CGSize) {
        imageSize = size
        guard let ctx = CGContext(
            data: nil,
            width: Int(size.width), height: Int(size.height),
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceGray(),
            bitmapInfo: CGImageAlphaInfo.none.rawValue
        ) else { return }
        ctx.setFillColor(gray: 0, alpha: 1)
        ctx.fill(CGRect(origin: .zero, size: size))
        maskCtx = ctx
    }

    func paint(at point: NSPoint, radius: CGFloat) {
        guard let ctx = maskCtx else { return }
        ctx.setFillColor(gray: 1, alpha: 1)
        ctx.fillEllipse(in: CGRect(
            x: point.x - radius, y: point.y - radius,
            width: radius * 2,   height: radius * 2
        ))
        setNeedsDisplay(bounds)
    }

    func clear() {
        guard let ctx = maskCtx else { return }
        ctx.setFillColor(gray: 0, alpha: 1)
        ctx.fill(CGRect(origin: .zero, size: imageSize))
        setNeedsDisplay(bounds)
    }

    var maskImage: CGImage? { maskCtx?.makeImage() }

    var hasPaint: Bool {
        guard let ctx = maskCtx, let data = ctx.data else { return false }
        let total = ctx.bytesPerRow * Int(imageSize.height)
        let ptr = data.bindMemory(to: UInt8.self, capacity: total)
        for i in 0..<total { if ptr[i] != 0 { return true } }
        return false
    }

    /// Returns an NSBitmapImageRep wrapping a white-on-black grayscale mask image.
    var maskBitmap: NSBitmapImageRep? {
        guard let img = maskImage else { return nil }
        return NSBitmapImageRep(cgImage: img)
    }

    override func draw(_ dirtyRect: NSRect) {
        guard let ctx = NSGraphicsContext.current?.cgContext,
              let maskImg = maskCtx?.makeImage() else { return }
        ctx.saveGState()
        ctx.clip(to: bounds, mask: maskImg)
        ctx.setFillColor(CGColor(red: 1, green: 0, blue: 0, alpha: 0.5))
        ctx.fill(bounds)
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
    var brushRadius: CGFloat = 20.0
    var onMaskUpdate: ((NSBitmapImageRep?) -> Void)?

    private weak var maskOverlay: MaskOverlayView?
    private var lastDrawPoint: NSPoint?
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
    }

    deinit {
        if let obs = clearObserver { NotificationCenter.default.removeObserver(obs) }
    }

    // Called by ZoomableScrollView.updateNSView when a new image is set.
    func resetMask() {
        maskOverlay?.removeFromSuperview()
        maskOverlay = nil
        onMaskUpdate?(nil)
    }

    // Erst beim ersten Pinselstrich: Puffer in Bildgröße kostet Zeit beim Bildwechsel und Zeichnen (#188).
    private func paintingOverlay() -> MaskOverlayView? {
        if let overlay = maskOverlay { return overlay }
        guard let docView = documentView else { return nil }
        let overlay = MaskOverlayView(frame: NSRect(origin: .zero, size: docView.frame.size))
        overlay.initialize(size: docView.frame.size)
        docView.addSubview(overlay)
        maskOverlay = overlay
        return overlay
    }

    // MARK: - Cursor

    override func resetCursorRects() {
        addCursorRect(bounds, cursor: maskModeEnabled ? .crosshair : .openHand)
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
            paintAt(event: event)
            lastDrawPoint = docPoint(for: event)
        } else {
            dragStart = event.locationInWindow
            scrollOrigin = contentView.bounds.origin
            NSCursor.closedHand.push()
        }
    }

    override func mouseDragged(with event: NSEvent) {
        if maskModeEnabled {
            let current = docPoint(for: event)
            if let last = lastDrawPoint {
                // Interpolate for smooth strokes
                let dist = hypot(current.x - last.x, current.y - last.y)
                let steps = max(1, Int(dist / max(1, brushRadius * 0.4)))
                for i in 1...steps {
                    let t = CGFloat(i) / CGFloat(steps)
                    let p = NSPoint(x: last.x + (current.x - last.x) * t,
                                   y: last.y + (current.y - last.y) * t)
                    paintingOverlay()?.paint(at: p, radius: brushRadius)
                }
            } else {
                paintingOverlay()?.paint(at: current, radius: brushRadius)
            }
            lastDrawPoint = current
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
            lastDrawPoint = nil
            // Publish the updated mask bitmap to SwiftUI
            onMaskUpdate?(maskOverlay?.maskBitmap)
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

    private func paintAt(event: NSEvent) {
        let p = docPoint(for: event)
        paintingOverlay()?.paint(at: p, radius: brushRadius)
    }
}
