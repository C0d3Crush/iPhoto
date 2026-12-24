/// Zufällige Seiten im Duell, damit eine Seitenvorliebe nicht immer die Anker-Gruppe trifft (#213).
enum DuelSides {
    static func assign<T>(_ anchor: T, _ partner: T) -> (left: T, right: T) {
        Bool.random() ? (anchor, partner) : (partner, anchor)
    }
}
