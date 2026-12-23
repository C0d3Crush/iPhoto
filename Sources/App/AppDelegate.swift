import AppKit

class AppDelegate: NSObject, NSApplicationDelegate {

    // Beim Kaltstart kann das Open-Event vor dem Abonnieren durch ImageViewModel ankommen (#86).
    private static var launchURLs: [URL] = []
    private static var hasURLSubscriber = false

    /// Ab jetzt per Notification zustellen; liefert die bis dahin gepufferten URLs.
    static func claimLaunchURLs() -> [URL] {
        hasURLSubscriber = true
        defer { launchURLs = [] }
        return launchURLs
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Read the crash log BEFORE installCrashHandlers() — because installCrashHandlers()
        // accesses Log.shared which triggers Log.init() which may rotate (delete) the log
        // file if it exceeds 2 MB, destroying the crashed session's data.
        if let report = CrashReporter.checkAndMark() {
            CrashReporter.saveReport(report)
        }
        CrashReporter.installCrashHandlers()
        Heartbeat.shared.start()
        // Bookmarks vorab laden, damit der erste Bildwechsel nicht darauf wartet (#144).
        DispatchQueue.global(qos: .userInitiated).async { _ = BookmarkStore.shared }
        // Stale ratings.json (keyed by non-stable Swift hashValue) — remove once on upgrade.
        let ratingsURL = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("iPhoto/ratings.json")
        try? FileManager.default.removeItem(at: ratingsURL)

        // View-Rendering-Smoketest: wenn per Umgebungsvariable aktiviert, wartet die
        // App 2 s (Zeit fuer Combine-Subscriptions, LazyStacks, Toolbar-Layout) und
        // beendet dann exit(0). Crashes waehrend Layout landen im CrashReporter und
        // liefern beim naechsten Start Nicht-0-Exit — der Test-Runner interpretiert
        // das als FAIL. Kein Ersatz fuer echte Snapshots, aber faengt regressionelle
        // Force-Unwraps und Threading-Verstoesse in Views.
        if ProcessInfo.processInfo.environment["IPHOTO_SMOKETEST"] == "1" {
            Log.info("SMOKETEST: aktiv, beende nach 2 s")
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                Log.info("SMOKETEST: OK, exit(0)")
                CrashReporter.markCleanExit()
                exit(0)
            }
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        LibraryStore.flushPendingSaves()
        CatalogStore.shared.flush()
        CrashReporter.markCleanExit()
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        guard Self.hasURLSubscriber else { Self.launchURLs.append(contentsOf: urls); return }
        NotificationCenter.default.post(name: .openURLs, object: urls)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return true
    }
}
