import Foundation
import SQLite3

// ── Minimale Inline-Kopie von CatalogStore für den Test-Build ────────────────
// (identische Implementierung — wird zusammen mit CatalogStore.swift kompiliert)

// MARK: - Test-Harness

var passed = 0
var failed = 0

func test(_ name: String, _ block: () throws -> Void) {
    do {
        try block()
        print("  PASS  \(name)")
        passed += 1
    } catch {
        print("  FAIL  \(name)  — \(error)")
        failed += 1
    }
}

struct Fail: Error { let msg: String }
func assert(_ cond: Bool, _ msg: String = "Bedingung nicht erfüllt") throws {
    if !cond { throw Fail(msg: msg) }
}
func assertEqual<T: Equatable>(_ a: T, _ b: T, _ msg: String = "") throws {
    if a != b { throw Fail(msg: "\(a) != \(b)  \(msg)") }
}

// MARK: - Hilfsfunktionen

func freshStore(name: String = "test") -> CatalogStore {
    let tmp = FileManager.default.temporaryDirectory
        .appendingPathComponent("iphoto_catalog_test_\(name)_\(Int(Date().timeIntervalSince1970))")
    return CatalogStore(dbPath: tmp.path)
}

// MARK: - Tests

print("")
print("iPhoto CatalogStore-Tests")
print(String(repeating: "=", count: 55))

// ── 1. Schema-Init ────────────────────────────────────────────
print("\n[1  Schema-Init]")
test("DB-Datei wird angelegt") {
    let tmp = FileManager.default.temporaryDirectory
        .appendingPathComponent("catalog_schema_\(Int(Date().timeIntervalSince1970)).db")
    _ = CatalogStore(dbPath: tmp.path)
    try assert(FileManager.default.fileExists(atPath: tmp.path), "DB-Datei fehlt")
}

test("Alle 4 Tabellen vorhanden") {
    let tmp = FileManager.default.temporaryDirectory
        .appendingPathComponent("catalog_tables_\(Int(Date().timeIntervalSince1970)).db")
    _ = CatalogStore(dbPath: tmp.path)
    var db: OpaquePointer?
    sqlite3_open(tmp.path, &db)
    defer { sqlite3_close(db) }
    let tables = ["images", "ratings", "albums", "album_images", "trash"]
    for t in tables {
        var s: OpaquePointer?
        let sql = "SELECT name FROM sqlite_master WHERE type='table' AND name='\(t)'"
        sqlite3_prepare_v2(db, sql, -1, &s, nil)
        let found = sqlite3_step(s) == SQLITE_ROW
        sqlite3_finalize(s)
        try assert(found, "Tabelle '\(t)' fehlt")
    }
}

// ── 2. Upsert Image ───────────────────────────────────────────
print("\n[2  Upsert Image]")
test("Bild einfügen und abrufen") {
    let s = freshStore(name: "upsert")
    s.upsertImage(path: "/tmp/foto.jpg", filename: "foto.jpg", isRAW: false,
                  width: 4000, height: 3000, sizeBytes: 2_000_000,
                  dateTaken: "2024:06:01 12:00:00", cameraMake: "Canon", cameraModel: "EOS R5")
    let img = s.image(forPath: "/tmp/foto.jpg")
    try assert(img != nil, "Bild nicht gefunden")
    try assertEqual(img!.filename, "foto.jpg")
    try assertEqual(img!.width, 4000)
    try assertEqual(img!.cameraMake, "Canon")
    try assertEqual(img!.cameraModel, "EOS R5")
    try assertEqual(img!.isRAW, false)
}

test("allImages() gibt eingefügte Bilder zurück") {
    let s = freshStore(name: "all")
    for i in 1...5 { s.upsertImage(path: "/tmp/img\(i).jpg", filename: "img\(i).jpg", isRAW: false) }
    let all = s.allImages()
    try assertEqual(all.count, 5)
}

// ── 3. Duplicate (Upsert = UPDATE statt Fehler) ───────────────
print("\n[3  Duplikat-Handling]")
test("Gleicher Pfad → UPDATE statt INSERT-Fehler") {
    let s = freshStore(name: "dup")
    s.upsertImage(path: "/tmp/a.jpg", filename: "a.jpg", isRAW: false, width: 100, height: 100)
    s.upsertImage(path: "/tmp/a.jpg", filename: "a.jpg", isRAW: false, width: 4000, height: 3000)
    let all = s.allImages()
    try assertEqual(all.count, 1, "Duplikat wurde eingefügt statt aktualisiert")
    try assertEqual(all[0].width, 4000, "Width nicht aktualisiert")
}

test("removeImage() entfernt Eintrag") {
    let s = freshStore(name: "rm")
    s.upsertImage(path: "/tmp/del.jpg", filename: "del.jpg", isRAW: false)
    s.removeImage(path: "/tmp/del.jpg")
    try assert(s.image(forPath: "/tmp/del.jpg") == nil, "Bild noch vorhanden nach removeImage")
}

// ── 4. Rating CRUD ───────────────────────────────────────────
print("\n[4  Rating CRUD]")
test("Rating speichern und laden") {
    let s = freshStore(name: "rating")
    s.saveRating(path: "/tmp/r.jpg", rating: 4, flag: "pick", colorLabel: "red")
    let r = s.rating(forPath: "/tmp/r.jpg")
    try assert(r != nil, "Rating nicht gefunden")
    try assertEqual(r!.rating, 4)
    try assertEqual(r!.flag, "pick")
    try assertEqual(r!.colorLabel, "red")
}

test("Rating überschreiben") {
    let s = freshStore(name: "rating_upd")
    s.saveRating(path: "/tmp/r.jpg", rating: 2, flag: "none", colorLabel: "none")
    s.saveRating(path: "/tmp/r.jpg", rating: 5, flag: "reject", colorLabel: "green")
    let r = s.rating(forPath: "/tmp/r.jpg")!
    try assertEqual(r.rating, 5)
    try assertEqual(r.flag, "reject")
}

test("removeRating() löscht Eintrag") {
    let s = freshStore(name: "rating_del")
    s.saveRating(path: "/tmp/r.jpg", rating: 3, flag: "none", colorLabel: "none")
    s.removeRating(path: "/tmp/r.jpg")
    try assert(s.rating(forPath: "/tmp/r.jpg") == nil, "Rating noch vorhanden")
}

// ── 5. Album CRUD ────────────────────────────────────────────
print("\n[5  Album CRUD]")
test("Album erstellen und auflisten") {
    let s = freshStore(name: "album")
    s.saveAlbum(id: "abc-123", name: "Urlaub")
    let all = s.allAlbums()
    try assertEqual(all.count, 1)
    try assertEqual(all[0].name, "Urlaub")
}

test("Fotos zu Album hinzufügen und abrufen") {
    let s = freshStore(name: "album_imgs")
    s.saveAlbum(id: "alb1", name: "Sommer")
    s.addImage(path: "/tmp/a.jpg", toAlbum: "alb1", order: 0)
    s.addImage(path: "/tmp/b.jpg", toAlbum: "alb1", order: 1)
    let paths = s.images(inAlbum: "alb1")
    try assertEqual(paths.count, 2)
    try assert(paths.contains("/tmp/a.jpg"))
    try assert(paths.contains("/tmp/b.jpg"))
}

test("Foto aus Album entfernen") {
    let s = freshStore(name: "album_rm")
    s.saveAlbum(id: "alb2", name: "Winter")
    s.addImage(path: "/tmp/x.jpg", toAlbum: "alb2", order: 0)
    s.addImage(path: "/tmp/y.jpg", toAlbum: "alb2", order: 1)
    s.removeImage(path: "/tmp/x.jpg", fromAlbum: "alb2")
    let paths = s.images(inAlbum: "alb2")
    try assertEqual(paths.count, 1)
    try assertEqual(paths[0], "/tmp/y.jpg")
}

test("Album löschen entfernt auch album_images (ON DELETE CASCADE)") {
    let s = freshStore(name: "album_del")
    s.saveAlbum(id: "alb3", name: "ZuLöschen")
    s.addImage(path: "/tmp/z.jpg", toAlbum: "alb3", order: 0)
    s.deleteAlbum(id: "alb3")
    try assertEqual(s.allAlbums().count, 0)
    try assertEqual(s.images(inAlbum: "alb3").count, 0, "album_images nicht kaskadiert gelöscht")
}

test("Album umbenennen (saveAlbum mit gleicher ID)") {
    let s = freshStore(name: "album_rename")
    s.saveAlbum(id: "alb4", name: "Alt")
    s.saveAlbum(id: "alb4", name: "Neu")
    let all = s.allAlbums()
    try assertEqual(all.count, 1)
    try assertEqual(all[0].name, "Neu")
}

// ── 6. Suche ────────────────────────────────────────────────
print("\n[6  Suche]")
test("Textsuche nach Dateiname") {
    let s = freshStore(name: "search")
    s.upsertImage(path: "/tmp/london_01.jpg", filename: "london_01.jpg", isRAW: false)
    s.upsertImage(path: "/tmp/paris_01.jpg",  filename: "paris_01.jpg",  isRAW: false)
    s.upsertImage(path: "/tmp/berlin_01.jpg", filename: "berlin_01.jpg", isRAW: false)
    let r = s.search(query: "london")
    try assertEqual(r.count, 1)
    try assertEqual(r[0].filename, "london_01.jpg")
}

test("Flag-Filter") {
    let s = freshStore(name: "flag")
    s.upsertImage(path: "/tmp/pick1.jpg", filename: "pick1.jpg", isRAW: false)
    s.upsertImage(path: "/tmp/pick2.jpg", filename: "pick2.jpg", isRAW: false)
    s.upsertImage(path: "/tmp/none.jpg",  filename: "none.jpg",  isRAW: false)
    s.saveRating(path: "/tmp/pick1.jpg", rating: 0, flag: "pick", colorLabel: "none")
    s.saveRating(path: "/tmp/pick2.jpg", rating: 0, flag: "pick", colorLabel: "none")
    s.saveRating(path: "/tmp/none.jpg",  rating: 0, flag: "none", colorLabel: "none")
    let picks = s.images(flaggedAs: "pick")
    try assertEqual(picks.count, 2)
}

test("Rating-Filter (mindestens 3 Sterne)") {
    let s = freshStore(name: "rfilter")
    s.upsertImage(path: "/tmp/hi.jpg", filename: "hi.jpg", isRAW: false)
    s.upsertImage(path: "/tmp/lo.jpg", filename: "lo.jpg", isRAW: false)
    s.saveRating(path: "/tmp/hi.jpg", rating: 4, flag: "none", colorLabel: "none")
    s.saveRating(path: "/tmp/lo.jpg", rating: 1, flag: "none", colorLabel: "none")
    let hits = s.images(ratedAtLeast: 3)
    try assertEqual(hits.count, 1)
    try assertEqual(hits[0].filename, "hi.jpg")
}

// ── 7. Performance — 10.000 Upserts ─────────────────────────
print("\n[7  Performance]")
test("10.000 Upserts in < 2 s (batchUpsertImages)") {
    let s = freshStore(name: "perf")
    let items = (0..<10_000).map { i in
        (path: "/tmp/perf_\(i).jpg", filename: "perf_\(i).jpg", isRAW: i % 5 == 0,
         width: 4000, height: 3000, sizeBytes: Int64(3_000_000),
         dateTaken: Optional<String>.none, cameraMake: Optional<String>.none, cameraModel: Optional<String>.none)
    }
    let t0 = Date()
    s.batchUpsertImages(items)
    let dt = Date().timeIntervalSince(t0)
    print(String(format: "       10.000 Batch-Upserts: %.2f s", dt))
    try assert(dt < 2.0, String(format: "Zu langsam: %.2f s > 2.0 s", dt))
    try assertEqual(s.allImages().count, 10_000)
}

// ── 8. Concurrent ────────────────────────────────────────────
print("\n[8  Concurrent (8 Threads)]")
test("8 Threads gleichzeitig schreiben und lesen — kein Crash") {
    let s = freshStore(name: "concurrent")
    let group = DispatchGroup()
    let q = DispatchQueue.global(qos: .userInitiated)
    for t in 0..<8 {
        group.enter()
        q.async {
            for i in 0..<100 {
                let path = "/tmp/t\(t)_\(i).jpg"
                s.upsertImage(path: path, filename: "t\(t)_\(i).jpg", isRAW: false)
                s.saveRating(path: path, rating: i % 6, flag: "none", colorLabel: "none")
                _ = s.image(forPath: path)
                _ = s.rating(forPath: path)
            }
            group.leave()
        }
    }
    group.wait()
    let count = s.allImages().count
    try assert(count == 800, "Erwarte 800 Bilder, got \(count)")
}

// ── 9. Leere DB / Migration ohne JSON ───────────────────────
print("\n[9  Migration]")
test("Frische DB ohne albums.json — kein Fehler, Albums leer") {
    let s = freshStore(name: "migration_empty")
    try assertEqual(s.allAlbums().count, 0, "Unerwartete Albums")
    try assertEqual(s.allImages().count, 0, "Unerwartete Bilder")
}

// ── 10. Persistenz ───────────────────────────────────────────
print("\n[10  Persistenz]")
test("Daten überleben DB-Schließen und Neu-Öffnen") {
    let tmp = FileManager.default.temporaryDirectory
        .appendingPathComponent("catalog_persist_\(Int(Date().timeIntervalSince1970)).db")
    do {
        let s = CatalogStore(dbPath: tmp.path)
        s.upsertImage(path: "/tmp/persist.jpg", filename: "persist.jpg", isRAW: true, width: 6000, height: 4000)
        s.saveRating(path: "/tmp/persist.jpg", rating: 5, flag: "pick", colorLabel: "blue")
        s.saveAlbum(id: "persist-alb", name: "BeständigesAlbum")
        s.addImage(path: "/tmp/persist.jpg", toAlbum: "persist-alb", order: 0)
    } // s wird freigegeben → sqlite3_close

    let s2 = CatalogStore(dbPath: tmp.path)
    let img = s2.image(forPath: "/tmp/persist.jpg")
    try assert(img != nil, "Bild nach Neuöffnen nicht gefunden")
    try assertEqual(img!.width, 6000)
    let r = s2.rating(forPath: "/tmp/persist.jpg")
    try assert(r != nil, "Rating nach Neuöffnen nicht gefunden")
    try assertEqual(r!.rating, 5)
    try assertEqual(r!.flag, "pick")
    let albs = s2.allAlbums()
    try assertEqual(albs.count, 1)
    try assertEqual(albs[0].name, "BeständigesAlbum")
    let paths = s2.images(inAlbum: "persist-alb")
    try assertEqual(paths.count, 1)
}

// ── 11. Adjustments ──────────────────────────────────────────
print("\n[11  Adjustments]")
test("Adjustments speichern und laden (Roundtrip)") {
    let s = freshStore(name: "adjustments")
    var adj = AdjustmentState()
    adj.exposure = 1.5
    adj.contrast = 1.2
    adj.saturation = 0.8
    adj.rotation = 3.5
    adj.turns = 2
    s.saveAdjustments(path: "/tmp/adj.jpg", adjustments: adj)
    let loaded = s.loadAdjustments(path: "/tmp/adj.jpg")
    try assert(loaded != nil, "Adjustments nicht gefunden")
    try assertEqual(loaded!, adj, "Roundtrip verändert Werte")
}
test("Adjustments überschreiben (Upsert)") {
    let s = freshStore(name: "adjustments_upsert")
    var adj = AdjustmentState()
    adj.exposure = 1.0
    s.saveAdjustments(path: "/tmp/adj.jpg", adjustments: adj)
    adj.exposure = -2.0
    s.saveAdjustments(path: "/tmp/adj.jpg", adjustments: adj)
    try assertEqual(s.loadAdjustments(path: "/tmp/adj.jpg")!.exposure, -2.0)
}
test("Adjustments löschen") {
    let s = freshStore(name: "adjustments_delete")
    s.saveAdjustments(path: "/tmp/adj.jpg", adjustments: AdjustmentState())
    s.deleteAdjustments(path: "/tmp/adj.jpg")
    try assert(s.loadAdjustments(path: "/tmp/adj.jpg") == nil, "Adjustments nicht gelöscht")
}
test("Unbekannter Pfad liefert nil") {
    let s = freshStore(name: "adjustments_nil")
    try assert(s.loadAdjustments(path: "/tmp/gibtsnicht.jpg") == nil)
}

// ── 12. Presets ──────────────────────────────────────────────
print("\n[12  Presets]")
test("Preset speichern und laden") {
    let s = freshStore(name: "presets")
    var adj = AdjustmentState()
    adj.warmth = 0.3
    let p = Preset(name: "MeinLook", author: "Tester", adjustments: adj)
    s.savePreset(p)
    let all = s.allUserPresets()
    try assertEqual(all.count, 1)
    try assertEqual(all[0], p, "Preset-Roundtrip verändert Werte")
}
test("Preset aktualisieren (gleiche ID)") {
    let s = freshStore(name: "presets_update")
    var p = Preset(name: "Alt", adjustments: AdjustmentState())
    s.savePreset(p)
    p.name = "Neu"
    s.savePreset(p)
    let all = s.allUserPresets()
    try assertEqual(all.count, 1)
    try assertEqual(all[0].name, "Neu")
}
test("Preset löschen") {
    let s = freshStore(name: "presets_delete")
    let p = Preset(name: "Weg", adjustments: AdjustmentState())
    s.savePreset(p)
    s.deletePreset(id: p.id)
    try assertEqual(s.allUserPresets().count, 0)
}

// ── 13. EXIF ─────────────────────────────────────────────────
print("\n[13  EXIF]")
test("upsertExif und exif(forPath) Roundtrip") {
    let s = freshStore(name: "exif")
    s.upsertImage(path: "/tmp/exif.raf", filename: "exif.raf", isRAW: true)
    s.upsertExif(path: "/tmp/exif.raf", focalLength: 35.0, iso: 800, aperture: 2.0,
                 lensModel: "XF35mmF2", hdr: true, filmSimulation: "Classic Chrome")
    let e = s.exif(forPath: "/tmp/exif.raf")
    try assert(e != nil, "EXIF nicht gefunden")
    try assertEqual(e!.focalLength!, 35.0)
    try assertEqual(e!.iso!, 800)
    try assertEqual(e!.aperture!, 2.0)
    try assertEqual(e!.lensModel!, "XF35mmF2")
    try assert(e!.hdr, "HDR-Flag verloren")
    try assertEqual(e!.filmSimulation!, "Classic Chrome")
}
test("EXIF mit nil-Feldern") {
    let s = freshStore(name: "exif_nil")
    s.upsertImage(path: "/tmp/leer.jpg", filename: "leer.jpg", isRAW: false)
    s.upsertExif(path: "/tmp/leer.jpg", focalLength: nil, iso: nil, aperture: nil, lensModel: nil)
    let e = s.exif(forPath: "/tmp/leer.jpg")
    try assert(e != nil)
    try assert(e!.focalLength == nil && e!.iso == nil && e!.aperture == nil && e!.lensModel == nil)
    try assert(!e!.hdr)
}
test("allFilmSimulations liefert distinct + sortiert") {
    let s = freshStore(name: "exif_filmsim")
    for (i, sim) in ["Velvia", "Acros", "Velvia", "Provia"].enumerated() {
        let path = "/tmp/sim\(i).raf"
        s.upsertImage(path: path, filename: "sim\(i).raf", isRAW: true)
        s.upsertExif(path: path, focalLength: nil, iso: nil, aperture: nil, lensModel: nil, filmSimulation: sim)
    }
    try assertEqual(s.allFilmSimulations(), ["Acros", "Provia", "Velvia"])
}
test("pathsNeedingExifScan schrumpft nach upsertExif") {
    let s = freshStore(name: "exif_scan")
    s.upsertImage(path: "/tmp/a.raf", filename: "a.raf", isRAW: true)
    s.upsertImage(path: "/tmp/b.raf", filename: "b.raf", isRAW: true)
    try assertEqual(s.pathsNeedingExifScan().count, 2)
    s.upsertExif(path: "/tmp/a.raf", focalLength: 23.0, iso: 200, aperture: 4.0, lensModel: nil)
    try assertEqual(s.pathsNeedingExifScan(), ["/tmp/b.raf"])
}

// ── Papierkorb ───────────────────────────────────────────────
print("\n[Papierkorb]")
test("setTrashed markiert Pfade, trashedPaths liefert sie") {
    let s = freshStore(name: "trash_mark")
    s.setTrashed(paths: ["/tmp/t1.raf", "/tmp/t2.raf"], true)
    try assertEqual(s.trashedPaths(), Set(["/tmp/t1.raf", "/tmp/t2.raf"]))
}
test("setTrashed(false) entfernt aus dem Papierkorb") {
    let s = freshStore(name: "trash_restore")
    s.setTrashed(paths: ["/tmp/t1.raf", "/tmp/t2.raf"], true)
    s.setTrashed(paths: ["/tmp/t1.raf"], false)
    try assertEqual(s.trashedPaths(), Set(["/tmp/t2.raf"]))
}
test("setTrashed ist idempotent (doppeltes Markieren)") {
    let s = freshStore(name: "trash_idem")
    s.setTrashed(paths: ["/tmp/t1.raf"], true)
    s.setTrashed(paths: ["/tmp/t1.raf"], true)
    try assertEqual(s.trashedPaths(), Set(["/tmp/t1.raf"]))
}
test("setTrashed mit leerer Liste ist ein No-op") {
    let s = freshStore(name: "trash_empty")
    s.setTrashed(paths: [], true)
    try assert(s.trashedPaths().isEmpty)
}
test("Papierkorb-Markierung überlebt Neu-Öffnen der DB") {
    let tmp = FileManager.default.temporaryDirectory
        .appendingPathComponent("catalog_trash_persist_\(Int(Date().timeIntervalSince1970)).db")
    CatalogStore(dbPath: tmp.path).setTrashed(paths: ["/tmp/p.raf"], true)
    try assertEqual(CatalogStore(dbPath: tmp.path).trashedPaths(), Set(["/tmp/p.raf"]))
}

// ── Serienbild-EXIF (SequenceNumber / AutoBracketing) ────────
print("\n[Serienbild-EXIF]")
test("sequenceNumber und autoBracketing werden persistiert") {
    let s = freshStore(name: "exif_seq")
    s.upsertImage(path: "/tmp/seq.raf", filename: "seq.raf", isRAW: true)
    s.upsertExif(path: "/tmp/seq.raf", focalLength: nil, iso: nil, aperture: nil,
                 lensModel: nil, sequenceNumber: 3, autoBracketing: true)
    let e = s.exif(forPath: "/tmp/seq.raf")
    try assert(e != nil)
    try assertEqual(e!.sequenceNumber!, 3)
    try assert(e!.autoBracketing, "autoBracketing verloren")
}
test("sequenceNumber nil bleibt nil (Einzelbild)") {
    let s = freshStore(name: "exif_seq_nil")
    s.upsertImage(path: "/tmp/solo.raf", filename: "solo.raf", isRAW: true)
    s.upsertExif(path: "/tmp/solo.raf", focalLength: nil, iso: nil, aperture: nil, lensModel: nil)
    let e = s.exif(forPath: "/tmp/solo.raf")
    try assert(e != nil)
    try assert(e!.sequenceNumber == nil && !e!.autoBracketing)
}

// ── SmartFolder-Cache-Invalidierung (#82) ────────────────────
print("\n[SmartFolder-Cache-Invalidierung]")
test("addImage(toAlbum) invalidiert sfOrderedPathsCache") {
    let s = freshStore(name: "sf_album_add")
    let albumID = "album-sf-test"
    s.saveAlbum(id: albumID, name: "SF Test Album")
    s.upsertImage(path: "/tmp/sf_img.raf", filename: "sf_img.raf", isRAW: true)
    var sf = SmartFolder(name: "In Album")
    var crit = SmartFolderCriterion(); crit.attribute = .album; crit.op = .isExact; crit.textValue = "SF Test Album"
    sf.criteria = [crit]
    // Prime the cache with an empty result
    let before = s.orderedPathsForSmartFolder(sf)
    try assert(before?.isEmpty == true, "Erwartet leeres Ergebnis vor addImage")
    // Add image to album — must invalidate cache
    s.addImage(path: "/tmp/sf_img.raf", toAlbum: albumID)
    let after = s.orderedPathsForSmartFolder(sf)
    try assert(after?.contains("/tmp/sf_img.raf") == true, "SmartFolder-Cache nach addImage(toAlbum) nicht invalidiert")
}
test("removeImage(fromAlbum) invalidiert sfOrderedPathsCache") {
    let s = freshStore(name: "sf_album_remove")
    let albumID = "album-sf-rm"
    s.saveAlbum(id: albumID, name: "SF Remove Album")
    s.upsertImage(path: "/tmp/sf_rm.raf", filename: "sf_rm.raf", isRAW: true)
    s.addImage(path: "/tmp/sf_rm.raf", toAlbum: albumID)
    var sf = SmartFolder(name: "In Remove Album")
    var crit = SmartFolderCriterion(); crit.attribute = .album; crit.op = .isExact; crit.textValue = "SF Remove Album"
    sf.criteria = [crit]
    let before = s.orderedPathsForSmartFolder(sf)
    try assert(before?.contains("/tmp/sf_rm.raf") == true, "Bild sollte vor Remove im SF-Ergebnis sein")
    s.removeImage(path: "/tmp/sf_rm.raf", fromAlbum: albumID)
    let after = s.orderedPathsForSmartFolder(sf)
    try assert(after?.contains("/tmp/sf_rm.raf") != true, "SmartFolder-Cache nach removeImage(fromAlbum) nicht invalidiert")
}
test("upsertMotifs invalidiert sfOrderedPathsCache") {
    let s = freshStore(name: "sf_motif")
    s.upsertImage(path: "/tmp/sf_motif.raf", filename: "sf_motif.raf", isRAW: true)
    var sf = SmartFolder(name: "Motiv Sky")
    var crit = SmartFolderCriterion(); crit.attribute = .motif; crit.op = .contains; crit.textValue = "sky"
    sf.criteria = [crit]
    let before = s.orderedPathsForSmartFolder(sf)
    try assert(before?.isEmpty == true, "Erwartet leeres Ergebnis vor upsertMotifs")
    s.upsertMotifs(path: "/tmp/sf_motif.raf", tags: ["sky", "cloud"])
    let after = s.orderedPathsForSmartFolder(sf)
    try assert(after?.contains("/tmp/sf_motif.raf") == true, "SmartFolder-Cache nach upsertMotifs nicht invalidiert")
}

// ── imageCache-Sync (#83) ────────────────────────────────────
print("\n[imageCache-Sync]")
test("batchUpsertImages invalidiert Miss-Cache") {
    let s = freshStore(name: "cache_miss_batch")
    // Prime a cache miss
    let result1 = s.image(forPath: "/tmp/batch_miss.raf")
    try assert(result1 == nil, "Erwartet nil vor Insert")
    // Now batch-upsert the same path
    s.batchUpsertImages([(path: "/tmp/batch_miss.raf", filename: "batch_miss.raf",
                          isRAW: true, width: 100, height: 100, sizeBytes: 1024,
                          dateTaken: nil, cameraMake: nil, cameraModel: nil)])
    let result2 = s.image(forPath: "/tmp/batch_miss.raf")
    try assert(result2 != nil, "batchUpsert hat Miss-Cache nicht invalidiert — image(forPath:) gibt immer noch nil zurück")
}
test("deleteImages entfernt Einträge aus imageCache") {
    let s = freshStore(name: "cache_delete")
    s.upsertImage(path: "/tmp/del_me.raf", filename: "del_me.raf", isRAW: true)
    let before = s.image(forPath: "/tmp/del_me.raf")
    try assert(before != nil, "Bild sollte vor Delete im Cache sein")
    s.deleteImages(paths: ["/tmp/del_me.raf"])
    let after = s.image(forPath: "/tmp/del_me.raf")
    try assert(after == nil, "deleteImages hat Eintrag nicht aus imageCache entfernt")
}

test("Batch-Upserts für EXIF und Qualität (#96)") {
    let s = freshStore(name: "batch96")
    let paths = (0..<3).map { "/tmp/batch\($0).raf" }
    for p in paths { s.upsertImage(path: p, filename: p, isRAW: true) }
    s.upsertExifBatch(paths.enumerated().map { i, p in
        CatalogStore.ExifEntry(path: p, focalLength: Double(i + 20), iso: 100 * (i + 1), aperture: nil, lensModel: nil)
    })
    s.upsertQualityBatch(paths.map {
        CatalogStore.QualityEntry(path: $0, blurScore: 1.5, underRatio: 0, overRatio: 0, phash: 7, phashV: nil, eyeOpenness: nil)
    })
    try assert(s.exif(forPath: paths[2])?.iso == 300, "ISO aus Batch nicht gelesen")
    try assert(s.pathsNeedingExifScan().isEmpty, "EXIF-Scan noch offen")
    try assert(s.pathsNeedingQualityScan().isEmpty, "Quality-Scan noch offen")
}

test("Schwellwert-Lernen: An/Aus driftet nicht (#52)") {
    var l = LearnedThresholds()
    var t = 80.0
    for _ in 0..<5 {
        t = l.apply(key: "blur|a", threshold: t, sample: 20)
        t = l.apply(key: "blur|a", threshold: t, sample: 20)
        try assert(abs(t - 74) < 1e-9, "Zweites An darf nicht weiter verschieben: \(t)")
        t = l.revert(key: "blur|a", threshold: t)
        try assert(abs(t - 80) < 1e-9, "Aus stellt Ausgangswert nicht her: \(t)")
    }
    t = l.apply(key: "under|b", threshold: 0.29, sample: 0.9, cap: 0.30)
    try assert(abs(l.revert(key: "under|b", threshold: t) - 0.29) < 1e-9, "Deckel wird falsch zurückgerechnet")
}

test("ImageDocument: Aufnahmejahr und Video-Flag") {
    var doc = ImageDocument(url: URL(fileURLWithPath: "/tmp/a.MOV"))
    try assert(doc.isVideo, "MOV ist Video")
    doc.metadata = [MetadataEntry(displayName: "Datum", key: "exif.DateTimeOriginal",
                                  category: .quality, value: "2019:05:01 10:00:00", isEditable: false)]
    try assert(doc.captureYear == 2019, "Jahr 2019")
    doc.metadata = []
    try assert(doc.captureYear == nil, "Jahr zurückgesetzt")
}

test("ImageCollection: Sammel-Update schreibt nur einmal") {
    let c = ImageCollection()
    let urls = (0..<3).map { URL(fileURLWithPath: "/tmp/batch\($0).jpg") }
    c.documents = urls.map { ImageDocument(url: $0) }
    let rev = c.documentsRevision
    let missing = URL(fileURLWithPath: "/tmp/fehlt.jpg")
    c.applyUpdates((urls + [missing]).map { url in (url: url, change: { $0.rating = 3 }) })
    try assert(c.documentsRevision == rev + 1, "genau ein Write")
    try assert(c.documents.allSatisfy { $0.rating == 3 }, "alle geändert")
    c.applyUpdates([(url: missing, change: { $0.rating = 1 })])
    try assert(c.documentsRevision == rev + 1, "ohne Treffer kein Write")
}

test("Album: Löschen und Wiederherstellen") {
    let store = freshStore(name: "album_undo")
    let paths = ["/tmp/u1.jpg", "/tmp/u2.jpg"]
    store.saveAlbum(id: "a1", name: "Urlaub")
    for (i, p) in paths.enumerated() { store.addImage(path: p, toAlbum: "a1", order: i) }
    store.deleteAlbum(id: "a1")
    try assert(store.allAlbums().isEmpty, "gelöscht")
    store.saveAlbum(id: "a1", name: "Urlaub")
    for (i, p) in paths.enumerated() { store.addImage(path: p, toAlbum: "a1", order: i) }
    try assertEqual(store.allAlbums().map { $0.name }, ["Urlaub"])
    try assertEqual(store.images(inAlbum: "a1"), paths)
}

test("Person: Löschen und Wiederherstellen") {
    let store = freshStore(name: "person_undo")
    let person = PersonRecord(id: "p1", name: "Anna", coverFaceID: "f1")
    store.insertPerson(person)
    store.insertFaces([FaceRecord(id: "f1", imagePath: "/tmp/u1.jpg", clusterID: "p1",
                                  bbox: .zero, confidence: 1, embeddingData: nil)])
    store.deletePerson(id: "p1")
    try assert(store.allPeople().isEmpty && store.allFaces()[0].clusterID == nil, "gelöscht")
    store.insertPerson(person)
    store.batchUpdateFaceClusters(["f1": "p1"])
    try assertEqual(store.allPeople().map { $0.name ?? "" }, ["Anna"])
    try assert(store.allFaces()[0].clusterID == "p1", "Zuordnung zurück")
}

test("Ereignisgruppen: Tage, ohne Datum zuletzt, Zeilensprung") {
    let items: [String?] = [nil, "2024:05:17 10:00:00", "2024-06-01T08:30:00", "2024:05:17 11:00:00"]
    let sections = EventGrouping.sections(items, day: { $0.flatMap(EventGrouping.dayKey) })
    try assertEqual(sections.map { $0.day ?? "-" }, ["2024-05-17", "2024-06-01", "-"])
    try assertEqual(sections.map { $0.items.count }, [2, 1, 1])
    try assertEqual(EventGrouping.title(forDay: nil), "Ohne Datum")
    try assert(EventGrouping.verticalTarget(counts: [5, 2], position: 2, columns: 3, forward: true) == 4, "kurze Zeile")
    try assert(EventGrouping.verticalTarget(counts: [5, 2], position: 4, columns: 3, forward: true) == 6, "nächster Abschnitt")
    try assert(EventGrouping.verticalTarget(counts: [5, 2], position: 6, columns: 3, forward: false) == 4, "zurück")
    try assert(EventGrouping.row(counts: [5, 2], position: 6, columns: 3)?.row == 2, "Zeile")
}

// ── Ergebnis ─────────────────────────────────────────────────
print("")
print(String(repeating: "=", count: 55))
let total = passed + failed
print("Ergebnis: \(passed) PASS  |  \(failed) FAIL  |  \(total) gesamt")
print(String(repeating: "=", count: 55))
print("")

exit(failed == 0 ? 0 : 1)
