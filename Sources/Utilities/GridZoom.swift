import CoreGraphics

/// Feste Thumbnail-Größen im Raster — Slider und Pinch rasten auf denselben Stufen ein.
enum GridZoom {
    static let steps: [CGFloat] = [22, 50, 80, 120, 180, 280, 400]

    static func snap(_ raw: CGFloat) -> CGFloat {
        steps.min(by: { abs($0 - raw) < abs($1 - raw) }) ?? raw
    }
}
