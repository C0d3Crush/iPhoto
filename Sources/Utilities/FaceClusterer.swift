import Accelerate
import Foundation

// Complete-Linkage-Clustering auf VNFeaturePrint-Embeddings (2048×Float32, 8 KB/Face).
//
// Distanzmetrik: Cosinus-Distanz (1 − cos_sim), normalisiert auf [0, 1].
// Linkage: Complete-Linkage — zwei Cluster werden nur zusammengeführt, wenn
// ALLE Paare (a ∈ A, b ∈ B) mit Abstand ≤ epsilon. Verhindert das "Chaining"-Artefakt
// von DBSCAN, bei dem ein Brückenpunkt zwei weit auseinanderliegende Gruppen verbindet.
//
// Epsilon 0.12: typische same-person Paare aus modernen Farbfotos < 0.10,
// cross-person Paare > 0.15. Nutzer kann falsche Gruppen manuell trennen.
//
// Komplexität: typisch O(N²) — pro Cluster wird der nächste Nachbar gecacht und die
// Distanz nach einem Merge per Lance-Williams (Maximum) fortgeschrieben.
// Speicher: N² Floats (10 000 Faces ≈ 400 MB).

struct FaceClusterer {
    static let defaultEpsilon: Float = 0.12
    static let defaultMinPts: Int    = 1

    // Gibt [faceID: clusterIndex] zurück.
    static func cluster(faces: [FaceRecord],
                        epsilon: Float = defaultEpsilon,
                        minPts: Int    = defaultMinPts) -> [String: Int] {
        guard !faces.isEmpty else { return [:] }

        let n = faces.count
        var dist = distanceMatrix(faces.map { extractEmbedding($0) })

        var memberOf = Array(0..<n)          // memberOf[i] = Cluster-ID von Face i
        var active = [Bool](repeating: true, count: n)
        var nearest = [Int](repeating: -1, count: n)
        var nearestDist = [Float](repeating: .infinity, count: n)

        func findNearest(_ i: Int) {
            var best = -1
            var bestDist = Float.infinity
            for k in 0..<n where k != i && active[k] {
                let d = dist[i * n + k]
                if d < bestDist { bestDist = d; best = k }
            }
            nearest[i] = best
            nearestDist[i] = bestDist
        }
        for i in 0..<n { findNearest(i) }

        while true {
            var a = -1
            var bestDist = epsilon
            for i in 0..<n where active[i] && nearestDist[i] < bestDist {
                bestDist = nearestDist[i]
                a = i
            }
            guard a >= 0 else { break }
            let b = nearest[a]

            active[b] = false
            for i in 0..<n where memberOf[i] == b { memberOf[i] = a }
            for k in 0..<n where active[k] && k != a {
                let d = max(dist[a * n + k], dist[b * n + k])
                dist[a * n + k] = d
                dist[k * n + a] = d
            }
            // Distanzen wachsen nur — neu suchen muss nur, wer auf a oder b zeigte.
            findNearest(a)
            for k in 0..<n where active[k] && k != a && (nearest[k] == a || nearest[k] == b) {
                findNearest(k)
            }
        }

        // Cluster-IDs auf 0..N normieren
        var idMap = [Int: Int]()
        var nextId = 0
        var result = [String: Int]()
        for (i, face) in faces.enumerated() {
            let cid = memberOf[i]
            if idMap[cid] == nil { idMap[cid] = nextId; nextId += 1 }
            result[face.id] = idMap[cid]!
        }
        return result
    }

    // MARK: - Helpers

    /// Flache N×N-Matrix der Cosinus-Distanzen, zeilenweise parallel berechnet.
    private static func distanceMatrix(_ embeddings: [[Float]]) -> [Float] {
        let n = embeddings.count
        // Einmal normieren, dann ist jede Distanz nur noch ein Skalarprodukt.
        let unit: [[Float]] = embeddings.map { e in
            var sum: Float = 0
            vDSP_svesq(e, 1, &sum, vDSP_Length(e.count))
            guard sum > 0 else { return [] }
            let norm = sum.squareRoot()
            return e.map { $0 / norm }
        }
        var dist = [Float](repeating: 0, count: n * n)
        dist.withUnsafeMutableBufferPointer { out in
            DispatchQueue.concurrentPerform(iterations: n) { i in
                for j in (i + 1)..<n {
                    var d: Float = 1.0
                    if unit[i].count == unit[j].count, !unit[i].isEmpty {
                        var dot: Float = 0
                        vDSP_dotpr(unit[i], 1, unit[j], 1, &dot, vDSP_Length(unit[i].count))
                        d = max(0, 1.0 - dot)
                    } else {
                        d = cosineDistance(embeddings[i], embeddings[j])
                    }
                    out[i * n + j] = d
                    out[j * n + i] = d
                }
            }
        }
        return dist
    }

    static func extractEmbedding(_ face: FaceRecord) -> [Float] {
        guard let data = face.embeddingData, data.count >= 4, data.count % 4 == 0 else {
            return []
        }
        return data.withUnsafeBytes { Array($0.bindMemory(to: Float.self)) }
    }

    static func cosineDistance(_ a: [Float], _ b: [Float]) -> Float {
        guard !a.isEmpty, !b.isEmpty else { return 1.0 }
        var dot: Float = 0, na: Float = 0, nb: Float = 0
        let len = min(a.count, b.count)
        for i in 0..<len {
            dot += a[i] * b[i]
            na  += a[i] * a[i]
            nb  += b[i] * b[i]
        }
        guard na > 0, nb > 0 else { return 1.0 }
        return max(0, 1.0 - dot / (na.squareRoot() * nb.squareRoot()))
    }
}
