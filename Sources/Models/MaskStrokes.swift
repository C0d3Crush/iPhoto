import CoreGraphics

/// Inpaint mask as brush strokes in image coordinates (origin bottom-left); rasterized only on demand.
struct MaskStrokes {
    struct Stroke {
        var radius: CGFloat
        var points: [CGPoint]
        var erase = false
    }

    let size: CGSize
    var strokes: [Stroke] = []

    var isEmpty: Bool { !strokes.contains { !$0.erase } }

    /// Same strokes on another resolution of the same picture.
    func scaled(to newSize: CGSize) -> MaskStrokes {
        guard newSize != size, size.width > 0, size.height > 0 else { return self }
        let sx = newSize.width / size.width, sy = newSize.height / size.height
        return MaskStrokes(size: newSize, strokes: strokes.map { stroke in
            Stroke(radius: stroke.radius * sx,
                   points: stroke.points.map { CGPoint(x: $0.x * sx, y: $0.y * sy) },
                   erase: stroke.erase)
        })
    }

    /// Paints in `color`; eraser strokes paint `eraser`, or clear to transparency without one.
    func draw(in ctx: CGContext, color: CGColor, eraser: CGColor? = nil, clip: CGRect) {
        ctx.saveGState()
        defer { ctx.restoreGState() }
        ctx.setLineCap(.round)
        ctx.setLineJoin(.round)
        for stroke in strokes {
            guard let first = stroke.points.first else { continue }
            let r = stroke.radius
            let paint = stroke.erase ? eraser ?? color : color
            ctx.setBlendMode(stroke.erase && eraser == nil ? .clear : .normal)
            ctx.setFillColor(paint)
            ctx.setStrokeColor(paint)
            if stroke.points.count == 1 {
                let dot = CGRect(x: first.x - r, y: first.y - r, width: r * 2, height: r * 2)
                if dot.intersects(clip) { ctx.fillEllipse(in: dot) }
            } else {
                ctx.setLineWidth(r * 2)
                ctx.addLines(between: stroke.points)
                ctx.strokePath()
            }
        }
    }

    /// White-on-black grayscale mask at image size. Call off the main thread.
    func rasterize() -> CGImage? {
        guard let ctx = CGContext(data: nil, width: Int(size.width), height: Int(size.height),
                                  bitsPerComponent: 8, bytesPerRow: 0,
                                  space: CGColorSpaceCreateDeviceGray(),
                                  bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return nil }
        let bounds = CGRect(origin: .zero, size: size)
        ctx.setFillColor(gray: 0, alpha: 1)
        ctx.fill(bounds)
        draw(in: ctx, color: CGColor(gray: 1, alpha: 1), eraser: CGColor(gray: 0, alpha: 1), clip: bounds)
        return ctx.makeImage()
    }
}
