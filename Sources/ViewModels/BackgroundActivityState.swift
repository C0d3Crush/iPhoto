import Foundation
import Combine

/// Sichtbare Hintergrund-Aktivität: Lade-/Sync-Warteschlange (Sidebar-Fortschrittsbalken)
/// und Import-Fortschritt pro Ordner/Volume. Zugriff nur vom Main-Thread.
final class BackgroundActivityState: ObservableObject {

    struct ImportProgress {
        var folderName: String
        var completed: Int
        var total: Int
    }

    struct LoadingTask: Identifiable {
        let id: UUID
        var label: String
        var icon: String
        var done: Int
        var total: Int
        var summaryVerb: String = "geladen"
        var startedAt: Date = Date()
        var progress: Double { total > 0 ? Double(done) / Double(total) : 0 }
    }

    @Published var importProgress: [UUID: ImportProgress] = [:]
    @Published var completedImports: Set<UUID> = []
    @Published var loadingQueue: [LoadingTask] = []
    @Published var loadingSummary: String? = nil
    @Published var pausedTasks: Set<UUID> = []
    private var loadingSummaryToken = UUID()
    private var pendingWork: [() -> Void] = []

    // Jede Änderung zeichnet alle Views neu (#113) — Fortschritt höchstens 10×/s übernehmen.
    private static let progressInterval: TimeInterval = 0.1
    private var pendingProgress: [UUID: (done: Int, total: Int)] = [:]
    private var lastProgressFlush = Date.distantPast
    private var progressFlushScheduled = false

    // Pausen-Status lock-geschützt gespiegelt: Worker-Threads dürfen @Published
    // nicht abseits des Main-Threads lesen, blockieren aber auf dieser Condition.
    private let pauseCondition = NSCondition()
    private var pausedTasksSync: Set<UUID> = []

    func togglePause(id: UUID) {
        pauseCondition.lock()
        if pausedTasksSync.contains(id) {
            pausedTasksSync.remove(id)
        } else {
            pausedTasksSync.insert(id)
        }
        pausedTasks = pausedTasksSync
        pauseCondition.broadcast()
        pauseCondition.unlock()
    }

    /// Blockiert den aufrufenden Hintergrund-Thread, solange die Aufgabe pausiert ist.
    func waitWhilePaused(id: UUID) {
        pauseCondition.lock()
        while pausedTasksSync.contains(id) { pauseCondition.wait() }
        pauseCondition.unlock()
    }

    /// Thread-sicherer Schnell-Check ohne Blockieren (für Worker-Threads).
    func isPaused(id: UUID) -> Bool {
        pauseCondition.lock()
        defer { pauseCondition.unlock() }
        return pausedTasksSync.contains(id)
    }

    private func clearPause(id: UUID) {
        pauseCondition.lock()
        pausedTasksSync.remove(id)
        pausedTasks = pausedTasksSync
        pauseCondition.broadcast()
        pauseCondition.unlock()
    }

    func enqueue(id: UUID, label: String, icon: String, done: Int = 0, total: Int = 0, summaryVerb: String = "geladen") {
        loadingSummary = nil
        pendingProgress[id] = nil
        if let idx = loadingQueue.firstIndex(where: { $0.id == id }) {
            loadingQueue[idx].label = label
            loadingQueue[idx].done  = done
            loadingQueue[idx].total = total
        } else {
            loadingQueue.append(LoadingTask(id: id, label: label, icon: icon, done: done, total: total, summaryVerb: summaryVerb))
        }
    }

    /// Schreibt auch `importProgress[id]` fort, falls vorhanden.
    func update(id: UUID, done: Int, total: Int) {
        guard loadingQueue.contains(where: { $0.id == id }) else { return }
        pendingProgress[id] = (done, total)
        let wait = Self.progressInterval - Date().timeIntervalSince(lastProgressFlush)
        if done >= total || wait <= 0 {
            flushProgress()
        } else if !progressFlushScheduled {
            progressFlushScheduled = true
            DispatchQueue.main.asyncAfter(deadline: .now() + wait) { [weak self] in
                self?.progressFlushScheduled = false
                self?.flushProgress()
            }
        }
    }

    private func flushProgress() {
        guard !pendingProgress.isEmpty else { return }
        var queue = loadingQueue
        var imports = importProgress
        var importsChanged = false
        for (id, p) in pendingProgress {
            if let idx = queue.firstIndex(where: { $0.id == id }) {
                queue[idx].done  = p.done
                queue[idx].total = p.total
            }
            if imports[id] != nil {
                imports[id]?.completed = p.done
                imports[id]?.total = p.total
                importsChanged = true
            }
        }
        pendingProgress = [:]
        lastProgressFlush = Date()
        loadingQueue = queue
        if importsChanged { importProgress = imports }
    }

    /// Startet `work` sofort, wenn keine Aufgabe läuft — sonst wird es in die
    /// Warteschlange gestellt und nach Abschluss der aktuellen Aufgabe gestartet.
    func enqueueWork(_ work: @escaping () -> Void) {
        if loadingQueue.isEmpty && pendingWork.isEmpty {
            work()
        } else {
            pendingWork.append(work)
        }
    }

    func dequeue(id: UUID) {
        clearPause(id: id)
        pendingProgress[id] = nil
        let finished = loadingQueue.first { $0.id == id }
        loadingQueue.removeAll { $0.id == id }

        // Nächste ausstehende Aufgabe starten, Zusammenfassung noch nicht zeigen.
        if loadingQueue.isEmpty, !pendingWork.isEmpty {
            let next = pendingWork.removeFirst()
            next()
            return
        }

        // Nur bei vollständig abgeschlossenen Aufgaben mit bekanntem Umfang und leerer
        // Warteschlange die Zusammenfassung zeigen (nicht bei Abbruch/Fehler).
        guard loadingQueue.isEmpty && pendingWork.isEmpty,
              let t = finished, t.total > 0, t.done >= t.total else { return }
        let secs = Date().timeIntervalSince(t.startedAt)
        let secText = secs < 10
            ? String(format: "%.1f", secs).replacingOccurrences(of: ".", with: ",")
            : "\(Int(secs.rounded()))"
        loadingSummary = "\(t.total) \(t.total == 1 ? "Bild" : "Bilder") in \(secText) Sekunden \(t.summaryVerb)"
        let token = UUID()
        loadingSummaryToken = token
        DispatchQueue.main.asyncAfter(deadline: .now() + 6) { [weak self] in
            guard let self = self, self.loadingSummaryToken == token else { return }
            self.loadingSummary = nil
        }
    }
}
