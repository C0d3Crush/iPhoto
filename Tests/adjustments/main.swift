import Foundation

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

func state(exposure: Double = 0, turns: Int = 0) -> AdjustmentState {
    var s = AdjustmentState()
    s.exposure = exposure
    s.turns = turns
    return s
}

print("")
print("iPhoto AdjustmentHistory-Tests")
print(String(repeating: "=", count: 55))

// ── 1. Commit ────────────────────────────────────────────────
print("\n[1  Commit]")

test("Commit eines neuen Stands legt Undo-Schritt an") {
    var h = AdjustmentHistory()
    try assert(h.commit(state(exposure: 1)), "Commit muss true liefern")
    try assert(h.canUndo)
    try assertEqual(h.lastCommitted, state(exposure: 1))
}

test("Commit eines unveränderten Stands wird ignoriert") {
    var h = AdjustmentHistory()
    h.commit(state(exposure: 1))
    try assert(!h.commit(state(exposure: 1)), "Doppelter Commit muss false liefern")
    try assertEqual(h.undoStack.count, 1)
}

test("Commit verwirft die Redo-Historie") {
    var h = AdjustmentHistory()
    h.commit(state(exposure: 1))
    _ = h.undo()
    try assert(h.canRedo)
    h.commit(state(exposure: 2))
    try assert(!h.canRedo, "Redo muss nach Commit leer sein")
}

// ── 2. Undo / Redo ───────────────────────────────────────────
print("\n[2  Undo / Redo]")

test("Undo liefert den vorherigen Stand") {
    var h = AdjustmentHistory()
    h.commit(state(exposure: 1))
    h.commit(state(exposure: 2))
    try assertEqual(h.undo(), state(exposure: 1))
    try assertEqual(h.lastCommitted, state(exposure: 1))
}

test("Undo auf leerer Historie liefert nil") {
    var h = AdjustmentHistory()
    try assert(h.undo() == nil)
    try assert(!h.canUndo && !h.canRedo)
}

test("Redo stellt den rückgängig gemachten Stand wieder her") {
    var h = AdjustmentHistory()
    h.commit(state(exposure: 1))
    _ = h.undo()
    try assertEqual(h.redo(), state(exposure: 1))
    try assert(!h.canRedo)
}

test("Redo ohne vorheriges Undo liefert nil") {
    var h = AdjustmentHistory()
    h.commit(state(exposure: 1))
    try assert(h.redo() == nil)
}

test("Undo/Redo-Roundtrip über mehrere Schritte ist verlustfrei") {
    var h = AdjustmentHistory()
    for i in 1...5 { h.commit(state(exposure: Double(i))) }
    for i in stride(from: 4, through: 0, by: -1) {
        try assertEqual(h.undo(), state(exposure: Double(i)))
    }
    try assert(!h.canUndo)
    for i in 1...5 {
        try assertEqual(h.redo(), state(exposure: Double(i)))
    }
    try assert(!h.canRedo)
    try assertEqual(h.lastCommitted, state(exposure: 5))
}

test("Rotation (turns) läuft durch Undo korrekt zurück") {
    var h = AdjustmentHistory()
    h.commit(state(turns: 1))
    h.commit(state(turns: 2))
    try assertEqual(h.undo()?.turns, 1)
    try assertEqual(h.undo()?.turns, 0)
}

// ── 3. Tiefenbegrenzung ──────────────────────────────────────
print("\n[3  Tiefenbegrenzung]")

test("Undo-Stack ist auf maxDepth begrenzt, älteste Einträge fallen heraus") {
    var h = AdjustmentHistory()
    for i in 1...(AdjustmentHistory.maxDepth + 10) {
        h.commit(state(exposure: Double(i)))
    }
    try assertEqual(h.undoStack.count, AdjustmentHistory.maxDepth)
    // Ältester verbliebener Eintrag: Stand vor dem letzten maxDepth-Commit
    try assertEqual(h.undoStack.first, state(exposure: 10))
}

// ── 4. Reset ─────────────────────────────────────────────────
print("\n[4  Reset]")

test("Reset verwirft beide Stacks und setzt lastCommitted") {
    var h = AdjustmentHistory()
    h.commit(state(exposure: 1))
    _ = h.undo()
    h.reset(to: state(exposure: 9))
    try assert(!h.canUndo && !h.canRedo)
    try assertEqual(h.lastCommitted, state(exposure: 9))
}

// ── 5. Crop-Geometrie ────────────────────────────────────────
print("\n[5  Crop-Geometrie]")

func near(_ a: CGFloat, _ b: CGFloat) -> Bool { abs(a - b) < 0.0001 }

test("Resize am Bildrand begrenzt die Größe, Origin bleibt (#154)") {
    let start = CGRect(x: 0.5, y: 0.5, width: 0.4, height: 0.4)
    let r = CropGeometry.drag(.br, from: start, dx: 0.3, dy: 0.3, aspect: nil)
    try assert(near(r.minX, 0.5) && near(r.minY, 0.5) && near(r.width, 0.5) && near(r.height, 0.5))
}

test("Aspect-Lock bleibt an allen Rändern erhalten (#156)") {
    let start = CGRect(x: 0.3, y: 0.3, width: 0.4, height: 0.3)
    let handles: [CropGeometry.Handle] = [.tl, .tc, .tr, .ml, .mr, .bl, .bc, .br]
    for h in handles {
        for d in [CGFloat(-2), 2] {
            let r = CropGeometry.drag(h, from: start, dx: d, dy: d, aspect: 4.0 / 3.0)
            try assert(near(r.width / r.height, 4.0 / 3.0))
            try assert(r.minX >= -0.0001 && r.minY >= -0.0001 && r.maxX <= 1.0001 && r.maxY <= 1.0001)
        }
    }
}

test("Seitenverhältnis-Lock übersteht Speichern/Laden (#157)") {
    var s = AdjustmentState()
    s.cropAspect = 4.0 / 3.0
    let back = try JSONDecoder().decode(AdjustmentState.self, from: JSONEncoder().encode(s))
    try assertEqual(back.cropAspect, s.cropAspect)
}

test("Crop-Bezugsfläche folgt Turns und Begradigung (#155)") {
    let s = CGSize(width: 400, height: 200)
    let t = CropGeometry.canvasSize(of: s, turns: 1, degrees: 0)
    try assert(near(t.width, 200) && near(t.height, 400))
    let r = CropGeometry.canvasSize(of: s, turns: 0, degrees: -30)
    let box = CGRect(origin: .zero, size: s).applying(CGAffineTransform(rotationAngle: .pi / 6))
    try assert(near(r.width, box.width) && near(r.height, box.height))
}

test("⌘Z nimmt die jüngste Aktion zurück (#219)") {
    let old = Date(timeIntervalSince1970: 100), new = Date(timeIntervalSince1970: 200)
    try assert(UndoOrder.latest(compare: nil, trash: new, save: nil) == .trash)
    try assert(UndoOrder.latest(compare: nil, trash: new, save: old) == .trash)
    try assert(UndoOrder.latest(compare: nil, trash: old, save: new) == .save)
    try assert(UndoOrder.latest(compare: old, trash: new, save: nil) == .trash)
    try assert(UndoOrder.latest(compare: new, trash: old, save: nil) == .compare)
    try assert(UndoOrder.latest(compare: nil, trash: nil, save: nil) == nil)
}

test("Bewertung wirkt auf Auswahl, sonst Stapel, sonst Einzelbild (#208)") {
    try assert(TargetScope.indices(target: 1, selected: [1, 3], stack: [1, 2]).sorted() == [1, 3])
    try assert(TargetScope.indices(target: 1, selected: [1], stack: [1, 2]) == [1, 2])
    try assert(TargetScope.indices(target: 5, selected: [1, 3], stack: nil) == [5])
}

test("Duell-Anker erscheint links wie rechts (#213)") {
    var anchorLeft = 0
    for _ in 0..<1000 {
        let pair = DuelSides.assign("anchor", "partner")
        try assert(Set([pair.left, pair.right]) == ["anchor", "partner"])
        if pair.left == "anchor" { anchorLeft += 1 }
    }
    try assert((400...600).contains(anchorLeft))
}

test("Inpaint-Maske skaliert von Preview auf Vollbild (#183)") {
    var mask = MaskStrokes(size: CGSize(width: 100, height: 50))
    mask.strokes.append(.init(radius: 5, points: [CGPoint(x: 10, y: 20)]))
    let full = mask.scaled(to: CGSize(width: 400, height: 200))
    try assertEqual(full.strokes[0].radius, 20)
    try assertEqual(full.strokes[0].points[0], CGPoint(x: 40, y: 80))
    try assertEqual(full.rasterize()?.width, 400)
}

test("Inpaint-Radierer nimmt nur den überstrichenen Teil weg (#189)") {
    var mask = MaskStrokes(size: CGSize(width: 100, height: 20))
    mask.strokes.append(.init(radius: 8, points: [CGPoint(x: 0, y: 10), CGPoint(x: 100, y: 10)]))
    mask.strokes.append(.init(radius: 10, points: [CGPoint(x: 80, y: 10)], erase: true))
    let image = mask.scaled(to: CGSize(width: 200, height: 40)).rasterize()!
    let data = image.dataProvider!.data! as Data
    try assertEqual(data[20 * image.bytesPerRow + 40], 255)
    try assertEqual(data[20 * image.bytesPerRow + 160], 0)
    try assert(!mask.isEmpty)
}

// ── Ergebnis ─────────────────────────────────────────────────
print("")
print(String(repeating: "=", count: 55))
print("Ergebnis: \(passed) PASS  |  \(failed) FAIL  |  \(passed + failed) gesamt")
print(String(repeating: "=", count: 55))
exit(failed == 0 ? 0 : 1)
