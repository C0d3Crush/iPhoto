import SwiftUI

struct LibraryGridView: View {
    @EnvironmentObject var viewModel: ImageViewModel
    private var badges = BadgeSettings()

    @StateObject private var scroller = AppKitScroller()

    var body: some View {
        GeometryReader { geo in
            let cellWidth = max(156, geo.size.height * (156.0 / 138.0))
            ScrollView(.horizontal, showsIndicators: true) {
                if viewModel.visibleDocuments.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "photo.on.rectangle.angled")
                            .font(.system(size: 40))
                            .foregroundColor(.secondary)
                        Text("Keine Bilder importiert")
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 40)
                } else {
                    LazyHStack(spacing: 12) {
                        ForEach(viewModel.visibleDocuments, id: \.id) { doc in
                            let actualIndex = viewModel.collectionIndex(for: doc) ?? 0
                            let isSelected = viewModel.collection.selectedIndices.contains(actualIndex)
                            let q = viewModel.qualityFlags(for: doc)
                            ThumbnailCell(item: ThumbnailItem(doc), badges: badges.visibility, isSelected: isSelected,
                                          thumbnailWidth: cellWidth,
                                          stackCount: viewModel.stackCounts[doc.id] ?? 0,
                                          isStackExpanded: viewModel.isStackExpanded(doc),
                                          isStackMember: viewModel.stackLeaderByMember[doc.id].map { $0 != doc.id } ?? false,
                                          onStackToggle: { [url = doc.url] in viewModel.toggleStack(leaderURL: url) },
                                          isBlurry: q.blur, isUnder: q.under, isOver: q.over,
                                          isEyesClosed: q.eyes,
                                          onOpen: { if let i = viewModel.collectionIndex(for: doc) { viewModel.selectDocument(at: i) } })
                                .equatable()
                                .frame(width: cellWidth)
                                .contentShape(Rectangle())
                                .onAppear { viewModel.requestVisibleThumbnail(at: actualIndex) }
                                .onTapGesture { handleTap(at: actualIndex) }
                                .contextMenu { ThumbnailContextMenu(doc: doc).environmentObject(viewModel) }
                                .onDrag { NSItemProvider(object: doc.url as NSURL) }
                        }
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(ScrollViewGrabber(scroller: scroller))
                }
            }
            .background(Color(NSColor.controlBackgroundColor))
            .onAppear {
                DispatchQueue.main.async { scrollToCurrent(cellWidth: cellWidth) }
            }
            .onChange(of: viewModel.collection.currentIndex) { _ in
                scrollToCurrent(cellWidth: cellWidth)
            }
        }
    }

    // Kein ScrollViewProxy.scrollTo: hinterlässt auf macOS 11 ein persistentes
    // Scroll-Ziel, das nach Layout-Neuaufbau crasht (Bug #31) — AppKit-Scroll.
    private func scrollToCurrent(cellWidth: CGFloat) {
        guard let cur = viewModel.collection.currentDocument,
              let pos = viewModel.visiblePosition(for: cur.id) else { return }
        scroller.centerHorizontally(position: pos, cellWidth: cellWidth, spacing: 12, padding: 8)
    }

    private func handleTap(at index: Int) {
        let flags = viewModel.lastClickModifiers
        if flags.contains(.command) {
            viewModel.toggleSelection(at: index)
        } else if flags.contains(.shift) {
            viewModel.extendSelection(to: index)
        } else {
            viewModel.selectDocument(at: index)
        }
    }
}
