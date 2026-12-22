import Foundation

final class BookmarkStore {
    static let shared = BookmarkStore()

    // Base64 bleibt bis zum Zugriff unkodiert — JSONDecoder brauchte bei 29k Einträgen 2,3 s (#144).
    private var bookmarks: [String: String] = [:]
    private let fileURL: URL
    // Protects `bookmarks` against concurrent read+write from background threads (image loading)
    // and main-thread writes (import/sync). Missing lock caused SIGSEGV (data race on Dictionary).
    private let lock = NSLock()

    private init() {
        let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("iPhoto")
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        fileURL = dir.appendingPathComponent("bookmarks.json")
        load()
    }

    // Call after NSOpenPanel grants access to a URL
    func save(url: URL) {
        guard let data = try? url.bookmarkData(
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
                if stale { save(url: resolved) }
                return (resolved, { if didStart { resolved.stopAccessingSecurityScopedResource() } })
            }
        }
        // No bookmark — try direct access (works within same session)
        let didStart = url.startAccessingSecurityScopedResource()
        return (url, { if didStart { url.stopAccessingSecurityScopedResource() } })
    }

    private func load() {
        guard let data = try? Data(contentsOf: fileURL),
              let decoded = (try? JSONSerialization.jsonObject(with: data)) as? [String: String] else { return }
        lock.lock()
        bookmarks = decoded
        lock.unlock()
    }

    private func persist() {
        lock.lock()
        let snap = bookmarks
        lock.unlock()
        guard let data = try? JSONSerialization.data(withJSONObject: snap) else { return }
        try? data.write(to: fileURL, options: .atomic)
    }
}
