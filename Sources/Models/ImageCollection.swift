import Foundation
import Combine

/// Invariante: Alle Lese- und Schreibzugriffe erfolgen auf dem Main-Thread.
/// Background-Tasks müssen Wert-Kopien (URL, Index) capturen und Ergebnisse via
/// DispatchQueue.main.async zurückschreiben. Verletzungen führten früher zu
/// CoW-Data-Races mit Speicherkorruption (Bugs #7, #8, #13, #28, #29) — die
/// didSet-Preconditions lassen solche Fehler jetzt sofort und eindeutig crashen.
class ImageCollection: ObservableObject {
    @Published var documents: [ImageDocument] = [] {
        didSet {
            dispatchPrecondition(condition: .onQueue(.main))
            documentsRevision &+= 1
            var byID = documentIndexByID
            var byURL = documentIndexByURL
            byID.removeAll(keepingCapacity: true)
            byURL.removeAll(keepingCapacity: true)
            var trashed = 0
            var backedUp = 0
            for (i, doc) in documents.enumerated() {
                byID[doc.id] = i
                byURL[doc.url] = i
                if doc.isTrashed  { trashed  += 1 }
                if doc.isBackedUp { backedUp += 1 }
            }
            documentIndexByID  = byID
            documentIndexByURL = byURL
            trashedCount  = trashed
            backedUpCount = backedUp
        }
    }
    /// Zählt jede Mutation von documents — erlaubt Cache-Konsumenten (visibleDocuments)
    /// zu erkennen, ob aufgelöste Dokument-Kopien noch aktuell sind.
    private(set) var documentsRevision: UInt64 = 0
    /// O(1)-Nachschlag: UUID → Index in documents. Immer synchron mit documents.
    private(set) var documentIndexByID: [UUID: Int] = [:]
    /// O(1)-Nachschlag: URL → Index in documents. Immer synchron mit documents (#3).
    private(set) var documentIndexByURL: [URL: Int] = [:]
    /// Cached counters — maintained in documents.didSet, O(1) reads.
    private(set) var trashedCount:  Int = 0
    private(set) var backedUpCount: Int = 0
    @Published var currentIndex: Int = 0 {
        didSet { dispatchPrecondition(condition: .onQueue(.main)) }
    }
    @Published var selectedIndices: Set<Int> = [] {
        didSet { dispatchPrecondition(condition: .onQueue(.main)) }
    }

    var currentDocument: ImageDocument? {
        guard !documents.isEmpty, currentIndex < documents.count else { return nil }
        return documents[currentIndex]
    }

    var hasNext: Bool { currentIndex < documents.count - 1 }
    var hasPrevious: Bool { currentIndex > 0 }

    func setDocuments(_ docs: [ImageDocument], selectingURL url: URL? = nil) {
        documents = docs.sorted { $0.filename.localizedStandardCompare($1.filename) == .orderedAscending }
        if let url = url, let idx = documents.firstIndex(where: { $0.url == url }) {
            currentIndex = idx
        } else {
            currentIndex = 0
        }
        selectedIndices = [currentIndex]
    }

    func select(index: Int) {
        guard index >= 0 && index < documents.count else { return }
        currentIndex = index
        selectedIndices = [index]
    }

    func next() {
        if hasNext { currentIndex += 1; selectedIndices = [currentIndex] }
    }

    func previous() {
        if hasPrevious { currentIndex -= 1; selectedIndices = [currentIndex] }
    }

    func update(document: ImageDocument, at index: Int) {
        guard index < documents.count else { return }
        documents[index] = document
    }

    /// Wendet viele Änderungen mit nur einem Write (ein Publish, ein Index-Aufbau) an (#3).
    func applyUpdates(_ updates: [(url: URL, change: (inout ImageDocument) -> Void)]) {
        var docs = documents
        var changed = false
        for update in updates {
            guard let i = documentIndexByURL[update.url], i < docs.count else { continue }
            update.change(&docs[i])
            changed = true
        }
        if changed { documents = docs }
    }

    func appendDocuments(_ newDocs: [ImageDocument]) {
        documents.append(contentsOf: newDocs)
    }
}
