import Foundation

struct SearchToken: Equatable {
    let key: String   // empty = free text
    let value: String
    var isFilter: Bool { !key.isEmpty }
}

struct SearchQuery: Equatable {
    let tokens: [SearchToken]
    let raw: String

    var freeText: String {
        tokens.filter { !$0.isFilter }.map { $0.value }.joined(separator: " ")
    }
    var filters: [SearchToken] { tokens.filter { $0.isFilter } }

    static func parse(_ raw: String) -> SearchQuery {
        var tokens: [SearchToken] = []
        for part in raw.components(separatedBy: " ") where !part.isEmpty {
            if let ci = part.firstIndex(of: ":"), ci != part.startIndex {
                let key = String(part[..<ci]).lowercased()
                let value = String(part[part.index(after: ci)...])
                if !value.isEmpty, FilterDefinition.all.contains(where: { $0.key == key }) {
                    tokens.append(SearchToken(key: key, value: value))
                    continue
                }
            }
            tokens.append(SearchToken(key: "", value: part))
        }
        return SearchQuery(tokens: tokens, raw: raw)
    }
}

/// Date handling for vor:/nach:, shared by app and CLI.
enum SearchDate {
    private static func parse(_ s: String, _ format: String) -> Date? {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(identifier: "UTC")
        f.dateFormat = format
        return f.date(from: s)
    }

    static func bound(_ value: String) -> Date? {
        parse(value, value.count == 4 ? "yyyy" : value.count == 7 ? "yyyy-MM" : "yyyy-MM-dd")
    }

    /// EXIF or ISO-like capture date; nil means undated, which matches neither vor: nor nach:.
    static func taken(_ raw: String?) -> Date? {
        guard let raw = raw, !raw.isEmpty else { return nil }
        for (format, length) in [("yyyy:MM:dd HH:mm:ss", 19), ("yyyy-MM-dd HH:mm:ss", 19),
                                 ("yyyy-MM-dd'T'HH:mm:ss", 19), ("yyyy-MM-dd", 10)] {
            if let d = parse(String(raw.prefix(length)), format) { return d }
        }
        return nil
    }
}

struct FilterDefinition {
    let key: String
    let icon: String
    let label: String
    let hint: String
    let valueSuggestions: [String]

    private static let recentYears: [String] = {
        let year = Calendar(identifier: .gregorian).component(.year, from: Date())
        return (0 ..< 4).map { String(year - $0) }
    }()

    static let all: [FilterDefinition] = [
        .init(key: "bewertung",  icon: "star.fill",                         label: "Bewertung",      hint: "1–5",                    valueSuggestions: ["5","4","3","2","1"]),
        .init(key: "typ",        icon: "doc",                               label: "Typ",             hint: "jpg, raw, png, heic…",   valueSuggestions: ["jpg","raw","png","heic","tiff"]),
        .init(key: "vor",        icon: "calendar",                          label: "Vor Datum",       hint: "JJJJ oder JJJJ-MM-TT",  valueSuggestions: recentYears),
        .init(key: "nach",       icon: "calendar.badge.clock",              label: "Nach Datum",      hint: "JJJJ oder JJJJ-MM-TT",  valueSuggestions: recentYears),
        .init(key: "kamera",     icon: "camera",                            label: "Kamera",          hint: "Hersteller oder Modell", valueSuggestions: []),
        .init(key: "album",      icon: "photo.on.rectangle",                label: "Album",           hint: "Albumname",              valueSuggestions: []),
        .init(key: "markiert",   icon: "flag",                              label: "Markiert",        hint: "pick, reject",           valueSuggestions: ["pick","reject"]),
        .init(key: "unscharf",   icon: "eye.trianglebadge.exclamationmark", label: "Unscharf",        hint: "ja / nein",              valueSuggestions: ["ja","nein"]),
        .init(key: "motiv",      icon: "tag",                               label: "Motiv",           hint: "erkanntes Motiv",        valueSuggestions: []),
        .init(key: "elo",        icon: "chart.line.uptrend.xyaxis",         label: "ELO",             hint: ">=1600  <=1800  >1500  <2000",   valueSuggestions: [">=1600",">=1700",">=1800","<=1600","<=1500","<1500"]),
        .init(key: "farbe",      icon: "circle.fill",                       label: "Farbmarkierung",  hint: "rot, gelb, grün, blau",  valueSuggestions: ["rot","gelb","grün","blau"]),
    ]
}
