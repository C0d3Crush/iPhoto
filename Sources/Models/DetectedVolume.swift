import Foundation

struct DetectedVolume: Identifiable, Equatable {
    let id: UUID
    let name: String
    let url: URL
}

/// Unterscheidet gelöschte Dateien von solchen auf gerade nicht eingehängten Laufwerken.
enum MissingFile {
    enum Status { case present, deleted, offline }

    static func status(
        path: String,
        exists: (String) -> Bool = { FileManager.default.fileExists(atPath: $0) }
    ) -> Status {
        if exists(path) { return .present }
        let comps = path.split(separator: "/", omittingEmptySubsequences: true)
        if comps.count >= 2, comps[0] == "Volumes", !exists("/Volumes/\(comps[1])") { return .offline }
        return .deleted
    }
}
