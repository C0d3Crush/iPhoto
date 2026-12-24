/// Wirkbereich für Bewertung, Flag und Label: Mehrfachauswahl vor Stapel vor Einzelbild.
enum TargetScope {
    static func indices(target: Int, selected: Set<Int>, stack: @autoclosure () -> [Int]?) -> [Int] {
        if selected.count > 1 && selected.contains(target) { return Array(selected) }
        return stack() ?? [target]
    }
}
