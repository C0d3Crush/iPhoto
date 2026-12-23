import AppKit
import CoreGraphics

// MARK: - Chart Rendering

enum HotPixelCharts {

    struct Images {
        let map: CGImage?
        let cluster: CGImage?
        let distribution: CGImage?
    }

    static let mapSize = CGSize(width: 256, height: 156)
    static let distributionSize = CGSize(width: 256, height: 130)

    /// Rendert alle Charts einmalig — auf einer Background-Queue aufrufen.
    static func render(_ r: HotPixelResult) -> Images {
        Images(
            map: renderHotPixelMap(hotPixels: r.hotPixels, w: r.sensorWidth, h: r.sensorHeight, size: mapSize),
            cluster: renderClusterMap(grid: r.clusterGrid, size: mapSize),
            distribution: renderDistribution(sample: r.sampleDistribution, hotValues: r.hotPixels.map { $0.value },
                                             threshold: r.threshold, size: distributionSize)
        )
    }

    /// 2×-Bitmap für Retina; `draw` arbeitet in Punkt-Koordinaten.
    private static func bitmap(size: CGSize, draw: (CGContext, CGRect) -> Void) -> CGImage? {
        let scale: CGFloat = 2
        guard let ctx = CGContext(
            data: nil, width: Int(size.width * scale), height: Int(size.height * scale),
            bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }
        ctx.scaleBy(x: scale, y: scale)
        NSGraphicsContext.saveGraphicsState()
        defer { NSGraphicsContext.restoreGraphicsState() }
        NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
        draw(ctx, CGRect(origin: .zero, size: size))
        return ctx.makeImage()
    }

    // MARK: Hot Pixel Map

    static func renderHotPixelMap(
        hotPixels: [(x: Int, y: Int, value: Float)],
        w: Int, h: Int,
        size: CGSize
    ) -> CGImage? {
        bitmap(size: size) { ctx, bounds in
            // Background
            ctx.setFillColor(NSColor(white: 0.067, alpha: 1).cgColor)
            ctx.fill(bounds)

            guard w > 0, h > 0 else { return }

            let scaleX = bounds.width  / CGFloat(w)
            let scaleY = bounds.height / CGFloat(h)
            let dotR: CGFloat = max(1.0, min(scaleX, scaleY) * 1.2)

            ctx.setFillColor(NSColor(red: 1.0, green: 0.341, blue: 0.133, alpha: 0.85).cgColor)

            for hp in hotPixels {
                let px = CGFloat(hp.x) * scaleX
                let py = bounds.height - CGFloat(hp.y) * scaleY  // flip Y
                let rect = CGRect(x: px - dotR/2, y: py - dotR/2, width: dotR, height: dotR)
                ctx.fillEllipse(in: rect)
            }
        }
    }

    // MARK: Cluster Map

    static func renderClusterMap(grid: [[Int]], size: CGSize) -> CGImage? {
        bitmap(size: size) { ctx, bounds in
            ctx.setFillColor(NSColor(white: 0.067, alpha: 1).cgColor)
            ctx.fill(bounds)

            let rows = grid.count
            guard rows > 0 else { return }
            let cols = grid[0].count
            guard cols > 0 else { return }

            // Reserve right margin for colorbar
            let colorbarW: CGFloat = 20
            let mapW = bounds.width - colorbarW - 6
            let mapH = bounds.height

            let cellW = mapW / CGFloat(cols)
            let cellH = mapH / CGFloat(rows)

            // Find max for normalization
            var maxVal = 1
            for row in grid { for v in row { if v > maxVal { maxVal = v } } }

            for r in 0..<rows {
                for c in 0..<cols {
                    let val = grid[r][c]
                    let t = CGFloat(val) / CGFloat(maxVal)
                    let color = clusterColor(t: t)
                    ctx.setFillColor(color)
                    let cellRect = CGRect(
                        x: CGFloat(c) * cellW,
                        y: bounds.height - CGFloat(r + 1) * cellH,
                        width: cellW,
                        height: cellH
                    )
                    ctx.fill(cellRect)
                }
            }

            // Colorbar
            let cbX = mapW + 6
            let steps = 100
            for i in 0..<steps {
                let t = CGFloat(i) / CGFloat(steps - 1)
                let color = clusterColor(t: t)
                ctx.setFillColor(color)
                let segH = bounds.height / CGFloat(steps)
                let segRect = CGRect(x: cbX, y: CGFloat(i) * segH, width: colorbarW - 2, height: segH + 1)
                ctx.fill(segRect)
            }

            // Colorbar labels
            let attrs: [NSAttributedString.Key: Any] = [
                .font: NSFont.systemFont(ofSize: 7),
                .foregroundColor: NSColor.white
            ]
            let maxStr = "\(maxVal)" as NSString
            maxStr.draw(at: CGPoint(x: cbX, y: bounds.height - 10), withAttributes: attrs)
            ("0" as NSString).draw(at: CGPoint(x: cbX, y: 1), withAttributes: attrs)

        }
    }

    private static func clusterColor(t: CGFloat) -> CGColor {
        // black → dark-yellow → red
        if t < 0.5 {
            let u = t * 2
            return NSColor(red: u * 0.6, green: u * 0.5, blue: 0, alpha: 1).cgColor
        } else {
            let u = (t - 0.5) * 2
            return NSColor(red: 0.6 + u * 0.4, green: 0.5 - u * 0.5, blue: 0, alpha: 1).cgColor
        }
    }

    // MARK: Distribution Histogram

    static func renderDistribution(
        sample: [Float],
        hotValues: [Float],
        threshold: Float,
        size: CGSize
    ) -> CGImage? {
        bitmap(size: size) { ctx, bounds in
            ctx.setFillColor(NSColor(white: 0.067, alpha: 1).cgColor)
            ctx.fill(bounds)

            guard !sample.isEmpty else { return }

            let bins = 80
            let maxVal: Float = 65535
            let binWidth = maxVal / Float(bins)

            var allBins  = [Int](repeating: 0, count: bins)
            var hotBins  = [Int](repeating: 0, count: bins)

            for v in sample {
                let b = min(Int(v / binWidth), bins - 1)
                allBins[b] += 1
            }
            for v in hotValues {
                let b = min(Int(v / binWidth), bins - 1)
                hotBins[b] += 1
            }

            let maxCount = max(1, allBins.max() ?? 1)
            let barW = bounds.width / CGFloat(bins)

            for i in 0..<bins {
                // All pixels bar
                let allH = CGFloat(allBins[i]) / CGFloat(maxCount) * bounds.height
                let allRect = CGRect(x: CGFloat(i) * barW, y: 0, width: barW - 0.5, height: allH)
                ctx.setFillColor(NSColor(white: 0.27, alpha: 1).cgColor)
                ctx.fill(allRect)

                // Hot pixels bar
                if hotBins[i] > 0 {
                    let hotH = CGFloat(hotBins[i]) / CGFloat(maxCount) * bounds.height
                    let hotRect = CGRect(x: CGFloat(i) * barW, y: 0, width: barW - 0.5, height: hotH)
                    ctx.setFillColor(NSColor(red: 1.0, green: 0.341, blue: 0.133, alpha: 1).cgColor)
                    ctx.fill(hotRect)
                }
            }

            // Threshold line
            let threshX = CGFloat(threshold / maxVal) * bounds.width
            ctx.setStrokeColor(NSColor(red: 1.0, green: 0.596, blue: 0.0, alpha: 1).cgColor)
            ctx.setLineWidth(1.5)
            ctx.move(to: CGPoint(x: threshX, y: 0))
            ctx.addLine(to: CGPoint(x: threshX, y: bounds.height))
            ctx.strokePath()

        }
    }
}
