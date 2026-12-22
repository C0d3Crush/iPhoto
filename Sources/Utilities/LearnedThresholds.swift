import Foundation

/// Merkt sich je Override, wie weit er den Schwellwert verschoben hat — so ist
/// An/Aus am selben Bild verlustfrei statt den Schwellwert immer weiter zu ziehen.
struct LearnedThresholds {
    private(set) var deltas: [String: Double]

    init(deltas: [String: Double] = [:]) { self.deltas = deltas }

    mutating func apply(key: String, threshold: Double, sample: Double,
                        weight: Double = 0.1, cap: Double = .infinity) -> Double {
        guard deltas[key] == nil else { return threshold }
        let new = min(cap, (1 - weight) * threshold + weight * sample)
        deltas[key] = new - threshold
        return new
    }

    mutating func revert(key: String, threshold: Double) -> Double {
        threshold - (deltas.removeValue(forKey: key) ?? 0)
    }

    /// Nach einer manuellen Schwellwert-Änderung gibt es nichts mehr zurückzurechnen.
    mutating func forget(prefix: String) {
        deltas = deltas.filter { !$0.key.hasPrefix(prefix) }
    }
}
