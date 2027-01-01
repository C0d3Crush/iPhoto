import Foundation
import Combine

// ═════════════════════════════════════════════════════════════
//  iPhoto LibraryStore Test Suite
//  JSON-Persistenz von Alben, überwachten Ordnern und
//  intelligenten Ordnern — Roundtrip, Fehlerfälle, Isolation.
// ═════════════════════════════════════════════════════════════

var passed = 0
var failed = 0

func test(_ name: String, _ block: () throws -> Void) {
    do {
        try block()
        passed += 1
        print("  PASS  \(name)")
    } catch {
        failed += 1
        print("  FAIL  \(name)  — \(error)")
    }
}

struct Fail: Error { let msg: String }

func assert(_ cond: Bool, _ msg: String = "Bedingung nicht erfüllt") throws {
    if !cond { throw Fail(msg: msg) }
}

func assertEqual<T: Equatable>(_ a: T, _ b: T, _ msg: String = "") throws {
    if a != b { throw Fail(msg: "\(a) != \(b)  \(msg)") }
}

/// Frisches, isoliertes Verzeichnis pro Test.
func freshDir(name: String) -> URL {
    let dir = FileManager.default.temporaryDirectory
        .appendingPathComponent("iphoto_librarystore_test_\(name)_\(UUID().uuidString)")
    try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    return dir
}

print("")
print(String(repeating: "═", count: 55))
print(" iPhoto LibraryStore Tests")
print(String(repeating: "═", count: 55))

// ── 1. Alben ─────────────────────────────────────────────────
print("\n[1  Alben]")
test("Alben speichern und laden (Roundtrip)") {
    let dir = freshDir(name: "albums")
    let s1 = LibraryStore(directory: dir)
    var a = Album(name: "Urlaub 2026")
    a.photoURLs = [URL(fileURLWithPath: "/tmp/a.jpg"), URL(fileURLWithPath: "/tmp/b.raf")]
    let b = Album(name: "Familie")
    s1.albums = [a, b]
    s1.saveAlbums()

    let s2 = LibraryStore(directory: dir)
    s2.loadAlbums()
    try assertEqual(s2.albums, [a, b], "Album-Roundtrip verändert Daten")
}
test("Fehlende albums.json — State bleibt leer, kein Fehler") {
    let s = LibraryStore(directory: freshDir(name: "albums_missing"))
    s.loadAlbums()
    try assertEqual(s.albums.count, 0)
}
test("Korrupte albums.json — State bleibt unverändert") {
    let dir = freshDir(name: "albums_corrupt")
    try Data("kein json {{{".utf8).write(to: dir.appendingPathComponent("albums.json"))
    let s = LibraryStore(directory: dir)
    s.albums = [Album(name: "Bestand")]
    s.loadAlbums()
    try assertEqual(s.albums.count, 1, "Korrupte Datei darf State nicht löschen")
    try assertEqual(s.albums[0].name, "Bestand")
}
test("Überschreiben: letzter Save gewinnt") {
    let dir = freshDir(name: "albums_overwrite")
    let s1 = LibraryStore(directory: dir)
    s1.albums = [Album(name: "Alt")]
    s1.saveAlbums()
    s1.albums[0].name = "Neu"
    s1.saveAlbums()

    let s2 = LibraryStore(directory: dir)
    s2.loadAlbums()
    try assertEqual(s2.albums.count, 1)
    try assertEqual(s2.albums[0].name, "Neu")
}
test("Leere Album-Liste speichern und laden") {
    let dir = freshDir(name: "albums_empty")
    let s1 = LibraryStore(directory: dir)
    s1.albums = [Album(name: "Wird gelöscht")]
    s1.saveAlbums()
    s1.albums = []
    s1.saveAlbums()

    let s2 = LibraryStore(directory: dir)
    s2.loadAlbums()
    try assertEqual(s2.albums.count, 0)
}

// ── 2. Intelligente Ordner ───────────────────────────────────
print("\n[2  Intelligente Ordner]")
test("SmartFolders speichern und laden (Roundtrip)") {
    let dir = freshDir(name: "smartfolders")
    var criterion = SmartFolderCriterion()
    criterion.attribute = .filmSimulation
    criterion.op = .isExact
    criterion.textValue = "Classic Chrome"
    var sf = SmartFolder(name: "Chrome-Bilder")
    sf.criteria = [criterion]
    sf.matchAll = true
    sf.group = "Filmsimulationen"

    let s1 = LibraryStore(directory: dir)
    s1.smartFolders = [sf]
    s1.saveSmartFolders()

    let s2 = LibraryStore(directory: dir)
    s2.loadSmartFolders()
    try assertEqual(s2.smartFolders.count, 1)
    try assertEqual(s2.smartFolders[0].id, sf.id)
    try assertEqual(s2.smartFolders[0].name, "Chrome-Bilder")
    try assertEqual(s2.smartFolders[0].group, "Filmsimulationen")
    try assertEqual(s2.smartFolders[0].matchAll, true)
    try assertEqual(s2.smartFolders[0].criteria.count, 1)
    try assertEqual(s2.smartFolders[0].criteria[0].textValue, "Classic Chrome")
}
test("Fehlende smartFolders.json — State bleibt leer") {
    let s = LibraryStore(directory: freshDir(name: "smartfolders_missing"))
    s.loadSmartFolders()
    try assertEqual(s.smartFolders.count, 0)
}

// ── 3. Überwachte Ordner ─────────────────────────────────────
print("\n[3  Überwachte Ordner]")
test("WatchedFolders speichern und laden (Roundtrip)") {
    let dir = freshDir(name: "watched")
    // init(url:) erzeugt Security-Scoped Bookmarks — im unsandboxed CLI-Binary
    // nicht möglich. Für den Persistenz-Roundtrip via Codable konstruieren.
    let id = UUID()
    let bookmark = Data("fake-bookmark-bytes".utf8)
    let json: [String: Any] = [
        "id": id.uuidString,
        "name": "Testordner",
        "bookmarkData": bookmark.base64EncodedString(),
        "autoSync": true,
        "isDefaultLibrary": true,
        "importDestinationPath": "/tmp/import",
    ]
    let wf = try JSONDecoder().decode(
        WatchedFolder.self,
        from: JSONSerialization.data(withJSONObject: json))

    let s1 = LibraryStore(directory: dir)
    s1.watchedFolders = [wf]
    s1.saveWatchedFolders()

    let s2 = LibraryStore(directory: dir)
    s2.loadWatchedFolders()
    try assertEqual(s2.watchedFolders.count, 1)
    try assertEqual(s2.watchedFolders[0].id, id)
    try assertEqual(s2.watchedFolders[0].name, "Testordner")
    try assertEqual(s2.watchedFolders[0].autoSync, true)
    try assertEqual(s2.watchedFolders[0].isDefaultLibrary, true)
    try assertEqual(s2.watchedFolders[0].importDestinationPath, "/tmp/import")
    try assertEqual(s2.watchedFolders[0].bookmarkData, bookmark)
}
test("Fehlende watchedFolders.json — State bleibt leer") {
    let s = LibraryStore(directory: freshDir(name: "watched_missing"))
    s.loadWatchedFolders()
    try assertEqual(s.watchedFolders.count, 0)
}

// ── 4. Isolation der drei Dateien ────────────────────────────
print("\n[4  Datei-Isolation]")
test("saveAlbums berührt smartFolders.json nicht") {
    let dir = freshDir(name: "isolation")
    let s1 = LibraryStore(directory: dir)
    var sf = SmartFolder(name: "Bleibt")
    sf.matchAll = true
    s1.smartFolders = [sf]
    s1.saveSmartFolders()

    s1.albums = [Album(name: "NeuesAlbum")]
    s1.saveAlbums()

    let s2 = LibraryStore(directory: dir)
    s2.loadAlbums()
    s2.loadSmartFolders()
    try assertEqual(s2.albums.count, 1)
    try assertEqual(s2.smartFolders.count, 1)
    try assertEqual(s2.smartFolders[0].name, "Bleibt")
}

// ── 5. Fehlerbehandlung ──────────────────────────────────────
print("\n[5  Fehlerbehandlung]")
test("onError feuert bei nicht beschreibbarem Verzeichnis") {
    // Pfad unter einer regulären Datei → createDirectory und write scheitern
    let blocker = FileManager.default.temporaryDirectory
        .appendingPathComponent("iphoto_librarystore_blocker_\(UUID().uuidString)")
    try Data("datei".utf8).write(to: blocker)
    let s = LibraryStore(directory: blocker.appendingPathComponent("sub"))

    var errorMessage: String?
    s.onError = { errorMessage = $0 }
    s.albums = [Album(name: "SchlägtFehl")]
    s.saveAlbums()

    // onError kommt via DispatchQueue.main.async — RunLoop kurz drehen
    let deadline = Date().addingTimeInterval(2)
    while errorMessage == nil && Date() < deadline {
        RunLoop.main.run(until: Date().addingTimeInterval(0.05))
    }
    try assert(errorMessage != nil, "onError wurde nicht aufgerufen")
    try assert(errorMessage!.contains("Album-Datei"), "Meldung nennt Datei nicht: \(errorMessage!)")
}

// ── 6. flushPendingSaves ──────────────────────────────────────
print("\n[6  flushPendingSaves]")
test("flushPendingSaves — Datei enthält neuen Stand nach Flush") {
    let dir = freshDir(name: "flush")
    let s = LibraryStore(directory: dir)
    s.albums = [Album(name: "FlushAlbum")]
    s.saveAlbums()
    // Without flush the async write may not have landed on disk yet.
    LibraryStore.flushPendingSaves()
    let s2 = LibraryStore(directory: dir)
    s2.loadAlbums()
    try assertEqual(s2.albums.count, 1)
    try assertEqual(s2.albums[0].name, "FlushAlbum")
}

test("AlbumTree: Sub-Ordner verschachtelt, zugeklappt verborgen, verwaiste Alben im Root") {
    let top = AlbumFolder(name: "Top")
    let sub = AlbumFolder(name: "Sub", parentID: top.id)
    let inSub = Album(name: "Innen", parentID: sub.id)
    let orphan = Album(name: "Verwaist", parentID: UUID())
    func describe(_ expanded: Set<UUID>) -> [String] {
        AlbumTree.rows(folders: [sub, top], albums: [inSub, orphan], expanded: expanded).map { row in
            switch row.node {
            case .folder(let f): return "\(row.depth):\(f.name)"
            case .album(let a):  return "\(row.depth):\(a.name)"
            }
        }
    }
    try assertEqual(describe([]), ["0:Top", "0:Verwaist"])
    try assertEqual(describe([top.id, sub.id]), ["0:Top", "1:Sub", "2:Innen", "0:Verwaist"])
}

// ── 7. BookmarkStore ─────────────────────────────────────────
print("\n[7  BookmarkStore]")
test("Ohne Sandbox: keine Bookmarks, access liefert die URL unverändert") {
    let dir = freshDir(name: "bm_plain")
    let file = dir.appendingPathComponent("a.jpg")
    try Data("x".utf8).write(to: file)
    let store = BookmarkStore(directory: dir, sandboxed: false)
    store.save(url: file)
    store.save(urls: [file])
    try assert(!FileManager.default.fileExists(atPath: dir.appendingPathComponent("bookmarks.json").path),
               "bookmarks.json darf nicht entstehen")
    try assertEqual(store.access(url: file).url, file)
}

// ── 8. BackgroundActivityState ───────────────────────────────
print("\n[8  BackgroundActivityState]")
test("1000 schnelle Updates: gedrosselt veröffentlicht, Endstand stimmt") {
    let state = BackgroundActivityState()
    let id = UUID()
    state.enqueue(id: id, label: "L", icon: "folder", done: 0, total: 1000)
    state.importProgress[id] = .init(folderName: "F", completed: 0, total: 1000)
    var publishes = 0
    let sub = state.objectWillChange.sink { publishes += 1 }
    for i in 1...999 { state.update(id: id, done: i, total: 1000) }
    try assert(publishes <= 6, "zu viele Publishes: \(publishes)")
    RunLoop.main.run(until: Date().addingTimeInterval(0.3))
    try assertEqual(state.loadingQueue.first?.done, 999)
    try assertEqual(state.importProgress[id]?.completed, 999)
    state.update(id: id, done: 1000, total: 1000)
    try assertEqual(state.loadingQueue.first?.done, 1000)
    sub.cancel()
}
test("dequeue verwirft ausstehenden Fortschritt") {
    let state = BackgroundActivityState()
    let id = UUID()
    state.enqueue(id: id, label: "L", icon: "folder", done: 0, total: 10)
    state.update(id: id, done: 1, total: 10)
    state.update(id: id, done: 2, total: 10)
    state.dequeue(id: id)
    RunLoop.main.run(until: Date().addingTimeInterval(0.2))
    try assert(state.loadingQueue.isEmpty)
}

// ── 9. SwipeDetector ─────────────────────────────────────────
print("\n[9  SwipeDetector]")
test("Album-Nachbar folgt der Sidebar-Reihenfolge ohne Umlauf") {
    let folder = AlbumFolder(name: "Ordner")
    var inside = Album(name: "Z im Ordner")
    inside.parentID = folder.id
    let a = Album(name: "A"), b = Album(name: "B")
    func next(_ id: UUID, _ offset: Int) -> UUID? {
        AlbumTree.neighbor(of: id, offset: offset, folders: [folder], albums: [b, a, inside])
    }
    try assert(next(inside.id, 1) == a.id)
    try assert(next(a.id, 1) == b.id)
    try assert(next(a.id, -1) == inside.id)
    try assert(next(b.id, 1) == nil)
    try assert(next(inside.id, -1) == nil)
}
test("Drehgeste liefert eine 90°-Drehung pro Geste") {
    var rotation = RotationDetector()
    try assert(rotation.add(degrees: 90) == nil, "ohne begin kein Treffer")
    rotation.begin()
    try assert(rotation.add(degrees: 10) == nil)
    try assert(rotation.add(degrees: 20) == .left)
    try assert(rotation.add(degrees: 90) == nil)
    rotation.begin()
    try assert(rotation.add(degrees: -30) == .right)
}
test("Raster-Zoom rastet auf feste Stufen ein") {
    try assert(GridZoom.snap(120 * 1.1) == 120)
    try assert(GridZoom.snap(120 * 1.4) == 180)
    try assert(GridZoom.snap(120 * 0.5) == 50)
    try assert(GridZoom.snap(5) == 22)
    try assert(GridZoom.snap(2000) == 400)
}
test("Ein Treffer pro Geste, Richtung folgt den Fingern") {
    var swipe = SwipeDetector()
    try assert(swipe.add(dx: -100, dy: 0) == nil, "ohne begin kein Treffer")
    swipe.begin()
    try assert(swipe.add(dx: -30, dy: 2) == nil)
    try assert(swipe.add(dx: -40, dy: 2) == .next)
    try assert(swipe.add(dx: -200, dy: 0) == nil, "nur einmal pro Geste")
    swipe.begin()
    try assert(swipe.add(dx: 70, dy: 0) == .previous)
}
test("Wischen nach oben braucht die höhere Schwelle") {
    var swipe = SwipeDetector()
    swipe.begin()
    try assert(swipe.add(dx: 0, dy: -80) == nil)
    try assert(swipe.add(dx: 5, dy: -30) == .up)
    try assert(swipe.add(dx: 0, dy: -200) == nil, "nur ein Treffer pro Geste")
}
test("Abwärts- oder schräges Scrollen löst nicht aus") {
    var swipe = SwipeDetector()
    swipe.begin()
    try assert(swipe.add(dx: 5, dy: 200) == nil)
    swipe.begin()
    try assert(swipe.add(dx: 80, dy: 60) == nil)
}

print("\n[Datenverlust-Schutz]")
test("Abgestecktes Laufwerk ist nicht gelöscht") {
    let mounted: Set<String> = ["/Volumes/SSD", "/Volumes/SSD/a.raf"]
    func status(_ p: String) -> MissingFile.Status { MissingFile.status(path: p) { mounted.contains($0) } }
    try assert(status("/Volumes/SSD/a.raf") == .present)
    try assert(status("/Volumes/SSD/b.raf") == .deleted, "Laufwerk da, Datei weg")
    try assert(status("/Volumes/Weg/a.raf") == .offline)
    try assert(status("/Users/x/a.raf") == .deleted)
}
test("Karte leeren: gleicher Name + gleiche Größe ist keine Kopie") {
    let card = freshDir(name: "card"), dest = freshDir(name: "dest")
    let src = card.appendingPathComponent("DSCF0001.RAF")
    try Data("NEU".utf8).write(to: src)
    try Data("ALT".utf8).write(to: dest.appendingPathComponent("DSCF0001.RAF"))
    try assertEqual(CardSync.filesWithoutCopy(sourceFiles: [src], dest: dest), [src])

    let plan = CardSync.plan(sourceFiles: [src], dest: dest)
    let result = CardSync.execute(sourceFiles: [src], toCopy: plan.toCopy,
                                  alreadyPresent: plan.alreadyPresent, freeUpSpace: false)
    try assertEqual(result.copied.map { $0.lastPathComponent }, ["DSCF0001_1.RAF"])
    try assertEqual(CardSync.filesWithoutCopy(sourceFiles: [src], dest: dest), [])
}
test("Karte leeren: die Datei selbst zählt nicht als Kopie") {
    let card = freshDir(name: "selfcopy")
    let src = card.appendingPathComponent("DSCF0001.RAF")
    try Data("NEU".utf8).write(to: src)
    try assertEqual(CardSync.filesWithoutCopy(sourceFiles: [src], dest: card), [src])
}
test("Karte leeren: zwei gleiche, noch nicht importierte Dateien fehlen beide") {
    let card = freshDir(name: "twins"), dest = freshDir(name: "twinsdest")
    let files = ["100", "101"].map { card.appendingPathComponent($0).appendingPathComponent("DSCF0001.RAF") }
    for f in files {
        try FileManager.default.createDirectory(at: f.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data("NEU".utf8).write(to: f)
    }
    try assertEqual(CardSync.filesWithoutCopy(sourceFiles: files, dest: dest), files)
}

// ── Ergebnis ─────────────────────────────────────────────────
print("")
print(String(repeating: "=", count: 55))
let total = passed + failed
print("Ergebnis: \(passed) PASS  |  \(failed) FAIL  |  \(total) gesamt")
print(String(repeating: "=", count: 55))
print("")

exit(failed == 0 ? 0 : 1)
