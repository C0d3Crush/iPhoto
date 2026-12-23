import SwiftUI
import AppKit

// NSTextView statt LazyVStack + ScrollViewProxy.scrollTo (Crash-Muster auf macOS 11, Bugs #30/#31).
struct LogTextView: NSViewRepresentable {
    struct Line: Equatable {
        let text: String
        let color: NSColor
    }

    let lines: [Line]

    final class Coordinator { var shown: [Line] = [] }

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeNSView(context: Context) -> NSScrollView { Self.makeScrollView() }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        // Höhen-Drag am Panel ruft updateNSView pro Frame — nur bei neuen Zeilen neu setzen.
        guard context.coordinator.shown != lines else { return }
        context.coordinator.shown = lines
        Self.show(lines, in: scrollView)
    }

    static func makeScrollView() -> NSScrollView {
        let scrollView = NSTextView.scrollableTextView()
        if let textView = scrollView.documentView as? NSTextView {
            textView.isEditable = false
            textView.backgroundColor = .textBackgroundColor
            textView.textContainerInset = NSSize(width: 3, height: 4)
        }
        return scrollView
    }

    static func show(_ lines: [Line], in scrollView: NSScrollView) {
        guard let textView = scrollView.documentView as? NSTextView,
              let storage = textView.textStorage else { return }
        let font = NSFont.monospacedSystemFont(ofSize: 9, weight: .regular)
        let paragraph = NSMutableParagraphStyle()
        paragraph.paragraphSpacing = 3
        let text = NSMutableAttributedString()
        for (i, line) in lines.enumerated() {
            text.append(NSAttributedString(
                string: i == 0 ? line.text : "\n" + line.text,
                attributes: [.font: font, .foregroundColor: line.color, .paragraphStyle: paragraph]))
        }
        storage.setAttributedString(text)
        if let container = textView.textContainer {
            textView.layoutManager?.ensureLayout(for: container)
        }
        textView.scrollToEndOfDocument(nil)
    }
}
