import Foundation

final class BookmarkStore {
    static let shared = BookmarkStore()

    // Base64 bleibt bis zum Zugriff unkodiert — JSONDecoder brauchte bei 29k Einträgen 2,3 s (#144).
    private var bookmarks: [String: String] = [:]
    private let fileURL: URL
    // Protects `bookmarks` against concurrent read+write from background threads (image loading)
    // and main-thread writes (import/sync). Missing lock caused SIGSEGV (data race on Dictionary).
    private let lock = NSLock()
    private let writeLock = NSLock()
    // Ohne App-Sandbox sind Security-Scoped-Bookmarks wirkungslos und kosten nur Zeit pro Decode (#99).
    private let sandboxed: Bool

    init(directory: URL? = nil,
         sandboxed: Bool = ProcessInfo.processInfo.environment["APP_SANDBOX_CONTAINER_ID"] != nil) {
        self.sandboxed = sandboxed
        let dir = directory ?? FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("iPhoto")
        fileURL = dir.appendingPathComponent("bookmarks.json")
        guard sandboxed else { return }
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        load()
    }

    // Call after NSOpenPanel grants access to a URL
    func save(url: URL) {
        guard sandboxed, let data = try? url.bookmarkData(
            options: .withSecurityScope,
            includingResourceValuesForKeys: nil,
            relativeTo: nil
        ) else { return }
        lock.lock()
        bookmarks[url.absoluteString] = data.base64EncodedString()
        lock.unlock()
        persist()
    }

    // Batch variant: creates all bookmarks, writes the JSON file only once.
    func save(urls: [URL]) {
        guard sandboxed else { return }
        var created: [String: String] = [:]
        for url in urls {
            if let data = try? url.bookmarkData(
                options: .withSecurityScope,
                includingResourceValuesForKeys: nil,
                relativeTo: nil
            ) { created[url.absoluteString] = data.base64EncodedString() }
        }
        guard !created.isEmpty else { return }
        lock.lock()
        bookmarks.merge(created) { _, new in new }
        lock.unlock()
        persist()
    }

    // Resolves bookmark and starts security-scoped access.
    // Returns the URL to use and a stop closure — caller MUST call stop() when done.
    func access(url: URL) -> (url: URL, stop: () -> Void) {
        guard sandboxed else { return (url, {}) }
        lock.lock()
        let encoded = bookmarks[url.absoluteString]
        lock.unlock()
        let data = encoded.flatMap { Data(base64Encoded: $0) }

        if let data = data {
            var stale = false
            if let resolved = try? URL(
                resolvingBookmarkData: data,
                options: .withSecurityScope,
                relativeTo: nil,
                bookmarkDataIsStale: &stale
            ) {
                let didStart = resolved.startAccessingSecurityScopedResource()
                if stale { refresh(key: url, resolved: resolved) }
                return (resolved, { if didStart { resolved.stopAccessingSecurityScopedResource() } })
            }
        }
        // No bookmark — try direct access (works within same session)
        let didStart = url.startAccessingSecurityScopedResource()
        return (url, { if didStart { url.stopAccessingSecurityScopedResource() } })
    }

    // Ersetzt den ursprünglichen Key, sonst bliebe das Bookmark bei jedem Zugriff veraltet.
    private func refresh(key: URL, resolved: URL) {
        guard let data = try? resolved.bookmarkData(
            options: .withSecurityScope,
            includingResourceValuesForKeys: nil,
            relativeTo: nil
        ) else { return }
        lock.lock()
        bookmarks[key.absoluteString] = data.base64EncodedString()
        lock.unlock()
        persist()
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL),
              let decoded = (try? JSONSerialization.jsonObject(with: data)) as? [String: String] else { return }
        lock.lock()
        bookmarks = decoded
        lock.unlock()
    }

    private func persist() {
        writeLock.lock()
        defer { writeLock.unlock() }
        lock.lock()
        let snap = bookmarks
        lock.unlock()
        guard let data = try? JSONSerialization.data(withJSONObject: snap) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }
}
