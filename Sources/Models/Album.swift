import Foundation

struct Album: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var photoURLs: [URL]
    /// Übergeordneter AlbumFolder — nil = auf Root-Ebene sichtbar.
    var parentID: UUID?
    /// Optional custom cover photo — shown first in mosaic. nil = erster Treffer aus photoURLs.
    var coverPhotoURL: URL?
    /// Optional free-text description shown in the detail sheet.
    var albumDescription: String?

    init(name: String, parentID: UUID? = nil) {
        self.id = UUID()
        self.name = name
        self.photoURLs = []
        self.parentID = parentID
        self.coverPhotoURL = nil
        self.albumDescription = nil
    }

    private enum CodingKeys: String, CodingKey {
        case id, name, photoURLs, parentID, coverPhotoURL, albumDescription
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decode(UUID.self, forKey: .id)
        self.name = try c.decode(String.self, forKey: .name)
        self.photoURLs = try c.decode([URL].self, forKey: .photoURLs)
        self.parentID = try c.decodeIfPresent(UUID.self, forKey: .parentID)
        self.coverPhotoURL = try c.decodeIfPresent(URL.self, forKey: .coverPhotoURL)
        self.albumDescription = try c.decodeIfPresent(String.self, forKey: .albumDescription)
    }
}

/// Container für Alben (und andere AlbumFolders). Enthält selbst keine Fotos —
/// beim Klick werden die Fotos aller enthaltenen Alben rekursiv aggregiert.
struct AlbumFolder: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    /// Übergeordneter Folder — nil = Root-Ebene.
    var parentID: UUID?

    init(name: String, parentID: UUID? = nil) {
        self.id = UUID()
        self.name = name
        self.parentID = parentID
    }
}

/// Flache, eingerückte Zeilenliste des Album-Baums (Ordner vor Alben, je Ebene nach Name).
enum AlbumTree {
    enum Node {
        case folder(AlbumFolder)
        case album(Album)
    }
    struct Row: Identifiable {
        let node: Node
        let depth: Int
        var id: UUID {
            switch node {
            case .folder(let f): return f.id
            case .album(let a):  return a.id
            }
        }
    }

    static func rows(folders: [AlbumFolder], albums: [Album], expanded: Set<UUID>) -> [Row] {
        let folderIDs = Set(folders.map { $0.id })
        // Verwaiste parentID → Root, damit nichts unsichtbar wird.
        func parent(_ id: UUID?) -> UUID? { id.flatMap { folderIDs.contains($0) ? $0 : nil } }
        let subFolders = Dictionary(grouping: folders, by: { parent($0.parentID) })
        let subAlbums  = Dictionary(grouping: albums,  by: { parent($0.parentID) })
        var result: [Row] = []
        func visit(_ id: UUID?, depth: Int) {
            for f in (subFolders[id] ?? []).sorted(by: { $0.name.localizedStandardCompare($1.name) == .orderedAscending }) {
                result.append(Row(node: .folder(f), depth: depth))
                if expanded.contains(f.id) { visit(f.id, depth: depth + 1) }
            }
            for a in (subAlbums[id] ?? []).sorted(by: { $0.name.localizedStandardCompare($1.name) == .orderedAscending }) {
                result.append(Row(node: .album(a), depth: depth))
            }
        }
        visit(nil, depth: 0)
        return result
    }

    /// Nachbaralbum in Sidebar-Reihenfolge (alle Ordner aufgeklappt), ohne Umlauf.
    static func neighbor(of albumID: UUID, offset: Int, folders: [AlbumFolder], albums: [Album]) -> UUID? {
        let ids = rows(folders: folders, albums: albums, expanded: Set(folders.map { $0.id }))
            .compactMap { row -> UUID? in
                if case .album(let a) = row.node { return a.id }
                return nil
            }
        guard let i = ids.firstIndex(of: albumID), ids.indices.contains(i + offset) else { return nil }
        return ids[i + offset]
    }
}

enum NavSelection: Hashable {
    case library
    case album(UUID)
    case albumFolder(UUID)
    case folder(UUID)
    case smartFolder(UUID)
    case volume(UUID)
    case trash
    case backup
    case duplicates
    case similar
    // Temporärer Scope auf eine einzelne Similar-Gruppe: main viewer + Pfeiltasten
    // iterieren nur innerhalb dieser Gruppe. Int = Index in quality.similarGroups.
    case similarGroup(Int)
    case blurry
    case underexposed
    case overexposed
    case closedEyes
    case eloRange(Double, Double)   // min (inclusive) … max (inclusive)
    case people
    case personDetail(String)       // personID
    case projectFolder(String)      // path: immediate subdir of a project root folder
    case subfolder(String)          // path: any subfolder of a watched folder (sidebar tree)
}
