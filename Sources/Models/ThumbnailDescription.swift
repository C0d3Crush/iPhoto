import Foundation

// VoiceOver-Beschreibung einer Rasterzelle; nur vorhandene Werte, kein I/O.
enum ThumbnailDescription {
    static func label(filename: String, rating: Int, flag: FlagStatus, color: ColorLabel,
                      isHDR: Bool = false, edited: Bool = false, stackCount: Int = 0,
                      blurry: Bool = false, under: Bool = false, over: Bool = false,
                      eyesClosed: Bool = false, bestInStack: Bool = false) -> String {
        var parts = [filename]
        if rating == 1 { parts.append("1 Stern") }
        if rating > 1 { parts.append("\(rating) Sterne") }
        switch flag {
        case .pick:   parts.append("als Pick markiert")
        case .reject: parts.append("als Reject markiert")
        case .none:   break
        }
        switch color {
        case .red:    parts.append("Farblabel Rot")
        case .yellow: parts.append("Farblabel Gelb")
        case .green:  parts.append("Farblabel Grün")
        case .blue:   parts.append("Farblabel Blau")
        case .none:   break
        }
        if isHDR { parts.append("HDR") }
        if edited { parts.append("bearbeitet") }
        if stackCount > 1 { parts.append("Stapel mit \(stackCount) Bildern") }
        if bestInStack { parts.append("bestes Bild im Stapel") }
        if blurry { parts.append("unscharf") }
        if under { parts.append("unterbelichtet") }
        if over { parts.append("überbelichtet") }
        if eyesClosed { parts.append("geschlossene Augen") }
        return parts.joined(separator: ", ")
    }
}
