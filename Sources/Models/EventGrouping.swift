import Foundation

// Gliederung nach Aufnahmetag plus Zeilen-Geometrie eines Rasters mit Abschnitten.
enum EventGrouping {
    static let undatedTitle = "Ohne Datum"

    private static let months = ["Januar", "Februar", "März", "April", "Mai", "Juni", "Juli",
                                 "August", "September", "Oktober", "November", "Dezember"]

    /// "YYYY:MM:DD …" (EXIF) oder "YYYY-MM-DD…" (ISO) → "YYYY-MM-DD".
    static func dayKey(_ raw: String) -> String? {
        let p = raw.prefix(10).split(whereSeparator: { $0 == ":" || $0 == "-" })
        guard p.count == 3, p[0].count == 4, p[1].count == 2, p[2].count == 2,
              let y = Int(p[0]), let m = Int(p[1]), let d = Int(p[2]),
              y > 1800, (1...12).contains(m), (1...31).contains(d) else { return nil }
        return "\(p[0])-\(p[1])-\(p[2])"
    }

    static func title(forDay key: String?) -> String {
        guard let p = key?.split(separator: "-"), p.count == 3,
              let m = Int(p[1]), let d = Int(p[2]) else { return undatedTitle }
        return "\(d). \(months[m - 1]) \(p[0])"
    }

    /// Linear; Abschnitte in Reihenfolge des ersten Auftretens, ohne Datum zuletzt.
    static func sections<T>(_ items: [T], day: (T) -> String?) -> [(day: String?, items: [T])] {
        var out: [(day: String?, items: [T])] = []
        var index: [String: Int] = [:]
        var undated: [T] = []
        for item in items {
            guard let key = day(item) else { undated.append(item); continue }
            if let i = index[key] {
                out[i].items.append(item)
            } else {
                index[key] = out.count
                out.append((day: key, items: [item]))
            }
        }
        if !undated.isEmpty { out.append((day: nil, items: undated)) }
        return out
    }

    private static func locate(_ counts: [Int], _ position: Int) -> (section: Int, start: Int)? {
        var start = 0
        for (s, n) in counts.enumerated() {
            if position >= start && position < start + n { return (s, start) }
            start += n
        }
        return nil
    }

    /// Position eine Zeile darüber/darunter; jeder Abschnitt beginnt in einer neuen Zeile.
    static func verticalTarget(counts: [Int], position: Int, columns: Int, forward: Bool) -> Int? {
        guard columns > 0, let (s, start) = locate(counts, position) else { return nil }
        let i = position - start, n = counts[s], col = i % columns
        if forward {
            if i / columns < (n - 1) / columns { return start + min(i + columns, n - 1) }
            guard s + 1 < counts.count else { return nil }
            return start + n + min(col, counts[s + 1] - 1)
        }
        if i >= columns { return position - columns }
        guard s > 0 else { return nil }
        let prev = counts[s - 1]
        return start - prev + min((prev - 1) / columns * columns + col, prev - 1)
    }

    static func row(counts: [Int], position: Int, columns: Int) -> (row: Int, total: Int)? {
        guard columns > 0, let (s, start) = locate(counts, position) else { return nil }
        var row = (position - start) / columns, total = 0
        for (i, n) in counts.enumerated() {
            let rows = (n + columns - 1) / columns
            if i < s { row += rows }
            total += rows
        }
        return (row, total)
    }
}
