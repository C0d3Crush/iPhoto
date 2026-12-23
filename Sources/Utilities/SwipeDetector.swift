import CoreGraphics

/// Erkennt eine Zwei-Finger-Wischgeste (seitwärts oder nach oben) aus Scroll-Deltas — höchstens ein Treffer pro Geste.
struct SwipeDetector {
    enum Direction { case next, previous, up }
    static let threshold: CGFloat = 60
    // Höher als seitwärts: ein versehentliches Scrollen soll die Ansicht nicht verlassen.
    static let upThreshold: CGFloat = 100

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
        if sum.y <= -Self.upThreshold, abs(sum.y) > 2 * abs(sum.x) {
            armed = false
            return .up
        }
        guard abs(sum.x) >= Self.threshold, abs(sum.x) > 2 * abs(sum.y) else { return nil }
        armed = false
        // Inhalt folgt den Fingern: nach links wischen → nächstes Bild.
        return sum.x < 0 ? .next : .previous
    }
}

/// Zwei-Finger-Drehung → höchstens eine 90°-Drehung pro Geste.
struct RotationDetector {
    enum Direction { case left, right }
    static let threshold: CGFloat = 25

    private var sum: CGFloat = 0
    private var armed = false

    mutating func begin() {
        sum = 0
        armed = true
    }

    // NSEvent.rotation: positive Grad = gegen den Uhrzeigersinn.
    mutating func add(degrees: CGFloat) -> Direction? {
        guard armed else { return nil }
        sum += degrees
        guard abs(sum) >= Self.threshold else { return nil }
        armed = false
        return sum > 0 ? .left : .right
    }
}
