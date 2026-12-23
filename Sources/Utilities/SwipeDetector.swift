import CoreGraphics

/// Erkennt eine horizontale Zwei-Finger-Wischgeste aus Scroll-Deltas — höchstens ein Treffer pro Geste.
struct SwipeDetector {
    enum Direction { case next, previous }
    static let threshold: CGFloat = 60

    private var sum = CGPoint.zero
    private var armed = false

    mutating func begin() {
        sum = .zero
        armed = true
    }

    mutating func add(dx: CGFloat, dy: CGFloat) -> Direction? {
        guard armed else { return nil }
        sum.x += dx
        sum.y += dy
        guard abs(sum.x) >= Self.threshold, abs(sum.x) > 2 * abs(sum.y) else { return nil }
        armed = false
        // Inhalt folgt den Fingern: nach links wischen → nächstes Bild.
        return sum.x < 0 ? .next : .previous
    }
}
