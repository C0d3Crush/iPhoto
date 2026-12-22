import CoreGraphics

/// Reine Crop-Box-Mathematik in normalisierten Bildkoordinaten (0…1).
enum CropGeometry {
    enum Handle: Equatable, Hashable {
        case tl, tc, tr, ml, mr, bl, bc, br, move
    }

    static let minSize: CGFloat = 0.05

    /// Bounding-Box nach 90°-Turns und Begradigung — Bezugssystem von `cropRect` (wie im Renderer).
    static func canvasSize(of size: CGSize, turns: Int, degrees: Double) -> CGSize {
        let s = turns % 2 == 0 ? size : CGSize(width: size.height, height: size.width)
        let a = CGFloat(degrees) * .pi / 180
        let c = abs(cos(a)), n = abs(sin(a))
        return CGSize(width: s.width * c + s.height * n, height: s.width * n + s.height * c)
    }

    /// Die dem Handle gegenüberliegende Kante bleibt fix; am Bildrand wird die Größe begrenzt.
    /// `aspect` ist Breite/Höhe in normalisierten Einheiten (Pixel-Ratio ÷ Bild-Ratio).
    static func drag(_ handle: Handle, from start: CGRect, dx: CGFloat, dy: CGFloat,
                     aspect: CGFloat?) -> CGRect {
        if handle == .move {
            var r = start
            r.origin.x = max(0, min(1 - r.width,  r.origin.x + dx))
            r.origin.y = max(0, min(1 - r.height, r.origin.y + dy))
            return r
        }

        let left   = handle == .tl || handle == .ml || handle == .bl
        let right  = handle == .tr || handle == .mr || handle == .br
        let top    = handle == .tl || handle == .tc || handle == .tr
        let bottom = handle == .bl || handle == .bc || handle == .br

        var minX = start.minX, maxX = start.maxX, minY = start.minY, maxY = start.maxY
        if left   { minX = max(0, min(maxX - minSize, minX + dx)) }
        if right  { maxX = min(1, max(minX + minSize, maxX + dx)) }
        if top    { minY = max(0, min(maxY - minSize, minY + dy)) }
        if bottom { maxY = min(1, max(minY + minSize, maxY + dy)) }

        guard let aspect = aspect, aspect > 0 else {
            return CGRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY)
        }

        // Verfügbare Höhe von der festen Y-Kante aus.
        let maxH = top ? maxY : 1 - minY
        let x: CGFloat, w: CGFloat, h: CGFloat
        if handle == .tc || handle == .bc {
            h = min(maxY - minY, maxH, 1 / aspect)
            w = h * aspect
            x = max(0, min(1 - w, start.midX - w / 2))
        } else {
            h = min((maxX - minX) / aspect, maxH)
            w = h * aspect
            x = left ? maxX - w : minX
        }
        return CGRect(x: x, y: top ? maxY - h : minY, width: w, height: h)
    }
}
