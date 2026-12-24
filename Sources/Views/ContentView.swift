import SwiftUI
import AppKit


struct ContentView: View {
    @EnvironmentObject var viewModel: ImageViewModel

    @AppStorage("actionBar.order")       private var actionBarOrderRaw: String = ""
    @AppStorage("albumPanel.width")      private var albumPanelWidthStored: Double = 320
    // Live width drives the frame; AppStorage is only written on drag end to avoid UserDefaults latency.
    @State private var albumPanelLive: CGFloat = 320

    @AppStorage("gallery.stripHeight")   private var stripHeightStored: Double = 138
    @State private var stripHeightLive: CGFloat = 138

    // Nav toolbar visibility
    @AppStorage("navtoolbar.showSidebar")    private var navShowSidebar    = true
    @AppStorage("navtoolbar.showViewMode")   private var navShowViewMode   = true
    @AppStorage("navtoolbar.showNavigation") private var navShowNavigation = true
    @AppStorage("navtoolbar.showInspector")  private var navShowInspector  = true
    @AppStorage("navtoolbar.showShare")      private var navShowShare      = true
    @AppStorage("navtoolbar.showTag")        private var navShowTag        = true
    @AppStorage("navtoolbar.showMore")       private var navShowMore       = true
    @AppStorage("navtoolbar.showSearch")     private var navShowSearch     = true
    @AppStorage("navtoolbar.showSort")       private var navShowGridSort   = true
    @AppStorage("navtoolbar.showSlider")     private var navShowSlider     = true
    @AppStorage("settings.geekMode")         private var geekPanelVisible  = false

    // Per-item action bar visibility
    @AppStorage("toolbar.item.sort")        private var showSort        = true
    @AppStorage("toolbar.item.eye")         private var showEye         = true
    @AppStorage("toolbar.item.rotateLeft")  private var showRotateLeft  = true
    @AppStorage("toolbar.item.rotateRight") private var showRotateRight = true
    @AppStorage("toolbar.item.zoomOut")     private var showZoomOut     = true
    @AppStorage("toolbar.item.fitToWindow") private var showFitToWindow = true
    @AppStorage("toolbar.item.actualSize")  private var showActualSize  = true
    @AppStorage("toolbar.item.zoomIn")      private var showZoomIn      = true

    private var toolbarOrder: [ActionBarItem] {
        if actionBarOrderRaw.isEmpty { return ActionBarItem.allCases }
        let saved = actionBarOrderRaw.split(separator: ",")
            .compactMap { ActionBarItem(rawValue: String($0)) }
        let missing = ActionBarItem.allCases.filter { !saved.contains($0) }
        return saved.isEmpty ? ActionBarItem.allCases : saved + missing
    }

    private var isGridViewActive: Bool {
        if viewModel.showFullGrid { return true }
        return viewModel.libraryViewMode == .grid
    }

    private func snapGridSize(_ raw: CGFloat) {
        let snapped = GridZoom.snap(raw)
        if snapped != viewModel.gridThumbnailSize {
            viewModel.gridThumbnailSize = snapped
        }
    }

    private func toolbarItemVisible(_ item: ActionBarItem) -> Bool {
        switch item {
        case .sort:        return showSort
        case .eye:         return showEye
        case .rotateLeft:  return showRotateLeft
        case .rotateRight: return showRotateRight
        case .zoomOut:     return showZoomOut
        case .fitToWindow: return showFitToWindow
        case .actualSize:  return showActualSize
        case .zoomIn:      return showZoomIn
        }
    }

    var body: some View {
        ZStack {
            layoutArea
            if viewModel.modeSwitcherEnabled && viewModel.showModeSwitcher {
                ModeSwitcherView()
                    .environmentObject(viewModel)
                    .transition(.opacity)
                    .zIndex(100)
            }
        }
        .toolbar {
            ToolbarItemGroup(placement: .navigation) {
                PanelToggleGroup(
                    showSidebar: navShowSidebar,
                    showInspector: navShowInspector,
                    sidebarActive: viewModel.navSidebarVisible,
                    inspectorActive: viewModel.inspectorVisible,
                    consoleActive: geekPanelVisible,
                    onToggleSidebar: { viewModel.navSidebarVisible.toggle() },
                    onToggleInspector: { viewModel.toggleInspector() },
                    onToggleConsole: { geekPanelVisible.toggle() }
                )

                if viewModel.modeSwitcherEnabled {
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            viewModel.showModeSwitcher.toggle()
                        }
                    }) {
                        Image(systemName: "square.grid.2x2")
                            .opacity(viewModel.showModeSwitcher ? 1.0 : 0.6)
                    }
                    .help("Ansicht wählen (⌘M)")
                    .keyboardShortcut("m", modifiers: .command)
                }

                if viewModel.qualityDetailActive {
                    Button(action: { viewModel.qualityDetailActive = false }) {
                        Image(systemName: "square.grid.3x3")
                    }
                    .help("Zurück zur Übersicht")
                }

                if case .personDetail = viewModel.navSelection {
                    Button(action: { viewModel.navSelection = .people }) {
                        Image(systemName: "person.2")
                    }
                    .help("Zurück zu Menschen")
                }

                let isLibrary = viewModel.navSelection == .library || viewModel.navSelection == nil
                let showModePicker = !viewModel.compare.active
                    && (isLibrary ? navShowViewMode : true)
                if showModePicker {
                    Menu {
                        ForEach(LibraryViewMode.allCases, id: \.self) { mode in
                            Button(action: { viewModel.libraryViewMode = mode }) {
                                Label(
                                    mode.displayName,
                                    systemImage: viewModel.libraryViewMode == mode ? "checkmark" : mode.icon
                                )
                            }
                        }
                    } label: {
                        Image(systemName: viewModel.libraryViewMode.icon)
                    }
                    .help("Ansicht wählen")
                    .menuStyle(BorderlessButtonMenuStyle())
                    .fixedSize()
                }

                if !viewModel.compare.active && navShowNavigation {
                    Button(action: { viewModel.previous() }) {
                        Image(systemName: "chevron.left")
                    }
                    .disabled(!viewModel.collection.hasPrevious)
                    .help("Vorheriges Bild (⌘←)")

                    Button(action: { viewModel.next() }) {
                        Image(systemName: "chevron.right")
                    }
                    .disabled(!viewModel.collection.hasNext)
                    .help("Nächstes Bild (→)")
                }
            }

            ToolbarItemGroup(placement: .automatic) {
                if !viewModel.compare.active {
                    if isGridViewActive {
                        if navShowGridSort {
                            SortMenuButton().environmentObject(viewModel).fixedSize()
                        }
                        if navShowSlider {
                            HStack(spacing: 6) {
                                Image(systemName: "square.grid.3x3")
                                    .font(.system(size: 10)).foregroundColor(.secondary)
                                Slider(value: $viewModel.gridThumbnailSize, in: 22...400)
                                    .frame(width: 120)
                                    .onChange(of: viewModel.gridThumbnailSize) { snapGridSize($0) }
                                Image(systemName: "square.grid.2x2")
                                    .font(.system(size: 10)).foregroundColor(.secondary)
                            }
                            .help("Rastergröße anpassen")
                        }
                    }
                    ForEach(toolbarOrder.filter { toolbarItemVisible($0) }, id: \.self) { item in
                        toolbarButton(for: item)
                    }
                }
            }

            ToolbarItemGroup(placement: .primaryAction) {
                if viewModel.toolbarSearchVisible {
                    ToolbarSearchField(query: $viewModel.searchQuery)
                        .environmentObject(viewModel)
                        .transition(.opacity)
                }

                if navShowShare {
                    Button(action: shareCurrentImage) {
                        Image(systemName: "square.and.arrow.up")
                    }
                    .help("Teilen")
                    .disabled(viewModel.collection.currentDocument == nil)
                }

                if navShowTag {
                    Menu {
                        Button(action: { viewModel.setColorLabel(.red) })    { Label("Rot",  systemImage: "tag.fill").foregroundColor(.red) }
                        Button(action: { viewModel.setColorLabel(.yellow) }) { Label("Gelb", systemImage: "tag.fill").foregroundColor(.yellow) }
                        Button(action: { viewModel.setColorLabel(.green) })  { Label("Grün", systemImage: "tag.fill").foregroundColor(.green) }
                        Button(action: { viewModel.setColorLabel(.blue) })   { Label("Blau", systemImage: "tag.fill").foregroundColor(.blue) }
                        Divider()
                        Button("Kein Label") { viewModel.setColorLabel(.none) }
                    } label: {
                        Image(systemName: "tag")
                    }
                    .help("Farblabel setzen")
                    .disabled(viewModel.collection.currentDocument == nil)
                    .menuStyle(BorderlessButtonMenuStyle())
                    .fixedSize()
                }

                if navShowMore {
                    Menu {
                        Button("Exportieren…")        { viewModel.showExportSheet = true }
                        Divider()
                        Button("Im Finder zeigen")    { showInFinder() }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                    .help("Weitere Aktionen")
                    .menuStyle(BorderlessButtonMenuStyle())
                    .fixedSize()
                }

                if navShowSearch {
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            viewModel.toolbarSearchVisible.toggle()
                        }
                        if !viewModel.toolbarSearchVisible { viewModel.searchQuery = "" }
                    } label: {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(viewModel.toolbarSearchVisible ? .accentColor : .primary)
                    }
                    .help("Suchen (⌘F)")
                    .keyboardShortcut("f", modifiers: .command)
                }
            }
        }
        .onChange(of: viewModel.navSelection) { sel in
            viewModel.qualityDetailActive = false
            if viewModel.compare.active { viewModel.stopCompareMode() }
            if case .album = sel {} else { viewModel.sidebarSelectedAlbumIDs = []; viewModel.sidebarAnchorAlbumID = nil }
            if case .smartFolder = sel {} else { viewModel.sidebarSelectedSmartFolderIDs = []; viewModel.sidebarAnchorSmartFolderID = nil }
        }
        .onChange(of: viewModel.windowTitle) { title in
            NSApp.mainWindow?.title = title
        }
        .onAppear {
            NSApp.mainWindow?.title = viewModel.windowTitle
            albumPanelLive = CGFloat(albumPanelWidthStored)
            stripHeightLive = CGFloat(stripHeightStored)
        }
        .sheet(isPresented: $viewModel.hdr.showSheet, onDismiss: {
            viewModel.hdr.error = nil
            viewModel.hdr.resultURL = nil
        }) {
            HDRMergeSheet(
                isPresented: $viewModel.hdr.showSheet,
                docs: viewModel.selectedDocsForHDR
            )
            .environmentObject(viewModel)
        }
        .sheet(isPresented: $viewModel.showExportSheet) {
            let selectedDocs = viewModel.collection.selectedIndices
                .sorted()
                .compactMap { idx -> ImageDocument? in
                    guard idx < viewModel.collection.documents.count else { return nil }
                    return viewModel.collection.documents[idx]
                }
            ExportSheet(
                documents: viewModel.collection.documents,
                selectedDocuments: selectedDocs,
                currentDocument: viewModel.collection.currentDocument,
                currentAdjustments: viewModel.hasActiveAdjustments ? viewModel.adj.adjustments : nil,
                isPresented: $viewModel.showExportSheet
            )
        }
    }

    private func shareCurrentImage() {
        guard let url = viewModel.collection.currentDocument?.url else { return }
        let picker = NSSharingServicePicker(items: [url as Any])
        if let contentView = NSApp.mainWindow?.contentView {
            picker.show(relativeTo: .zero, of: contentView, preferredEdge: .maxY)
        }
    }

    private func showInFinder() {
        guard let url = viewModel.collection.currentDocument?.url else { return }
        NSWorkspace.shared.activateFileViewerSelecting([url])
    }

    @ViewBuilder
    private func toolbarButton(for item: ActionBarItem) -> some View {
        switch item {
        case .sort:
            SortMenuButton().environmentObject(viewModel).fixedSize()
        case .eye:
            Button(action: { viewModel.adj.showOriginal.toggle() }) {
                Image(systemName: viewModel.adj.showOriginal ? "eye.slash" : "eye")
            }
            .help(item.helpText)
            .disabled(viewModel.currentImage == nil)
        case .rotateLeft:
            Button(action: { viewModel.rotateLeft() }) { Image(systemName: item.icon) }
                .help(item.helpText).disabled(viewModel.currentImage == nil)
                .keyboardShortcut("[", modifiers: .command)
        case .rotateRight:
            Button(action: { viewModel.rotateRight() }) { Image(systemName: item.icon) }
                .help(item.helpText).disabled(viewModel.currentImage == nil)
                .keyboardShortcut("]", modifiers: .command)
        case .zoomOut:
            Button(action: { viewModel.zoomOut() }) { Image(systemName: item.icon) }
                .help(item.helpText).disabled(viewModel.currentImage == nil)
                .keyboardShortcut("-", modifiers: .command)
        case .fitToWindow:
            Button(action: { viewModel.fitToWindow() }) { Image(systemName: item.icon) }
                .help(item.helpText).disabled(viewModel.currentImage == nil)
        case .actualSize:
            Button(action: { viewModel.actualSize() }) { Image(systemName: item.icon) }
                .help(item.helpText).disabled(viewModel.currentImage == nil)
                .keyboardShortcut("0", modifiers: .command)
        case .zoomIn:
            Button(action: { viewModel.zoomIn() }) { Image(systemName: item.icon) }
                .help(item.helpText).disabled(viewModel.currentImage == nil)
                .keyboardShortcut("=", modifiers: .command)
        }
    }

    // Minimum album-panel width; below the snap threshold we close the expanded view.
    private let albumPanelMin: CGFloat = 200
    private let albumPanelSnapClose: CGFloat = 160

    @ViewBuilder private var layoutArea: some View {
        GeometryReader { geo in
            HStack(spacing: 0) {
                if viewModel.navSidebarVisible {
                    let maxW = max(albumPanelMin, geo.size.width - 120)
                    let panelW = max(albumPanelMin, min(albumPanelLive, maxW))

                    Group {
                        if viewModel.sidebarAlbumExpanded {
                            AlbumGridExpandedView()
                                .environmentObject(viewModel)
                        } else {
                            NavSidebarView()
                                .environmentObject(viewModel)
                        }
                    }
                    .frame(width: panelW)
                    .frame(maxHeight: .infinity)
                    .transition(.move(edge: .leading).combined(with: .opacity))

                    AlbumPanelDivider(
                        currentWidth: panelW,
                        minWidth: albumPanelMin,
                        maxWidth: maxW,
                        snapClose: albumPanelSnapClose,
                        onDrag: { delta in
                            albumPanelLive = max(albumPanelMin, min(albumPanelLive + delta, maxW))
                        },
                        onRelease: { finalW in
                            albumPanelWidthStored = Double(albumPanelLive)
                        }
                    )
                }

                ZStack { mainContent }
                    .overlay(errorBanner, alignment: .top)
                    .overlay(undoHint, alignment: .bottom)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                if viewModel.inspectorVisible {
                    Divider()
                    InspectorView()
                        .environmentObject(viewModel)
                }
            }
        }
    }

    @ViewBuilder private var errorBanner: some View {
        if let message = viewModel.bannerError {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(.orange)
                Text(message)
                    .font(.callout)
                    .fixedSize(horizontal: false, vertical: true)
                Button(action: { viewModel.bannerError = nil }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(PlainButtonStyle())
                .help("Meldung schließen")
            }
            .padding(10)
            .background(RoundedRectangle(cornerRadius: 8).fill(Color(NSColor.controlBackgroundColor)))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.orange.opacity(0.6), lineWidth: 1))
            .padding(10)
        }
    }

    @ViewBuilder private var undoHint: some View {
        if let notice = viewModel.undoNotices.last {
            HStack(spacing: 10) {
                Text(notice.message)
                    .font(.callout)
                Button("Rückgängig") { viewModel.performUndo(notice) }
                Button(action: { viewModel.undoNotices.removeAll { $0.id == notice.id } }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(PlainButtonStyle())
                .help("Hinweis schließen")
            }
            .padding(10)
            .background(RoundedRectangle(cornerRadius: 8).fill(Color(NSColor.controlBackgroundColor)))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.secondary.opacity(0.3), lineWidth: 1))
            .padding(10)
        }
    }

    @ViewBuilder private var mainContent: some View {
        let inQualityOverview = !viewModel.qualityDetailActive
            && (viewModel.navSelection == .blurry
                || viewModel.navSelection == .underexposed
                || viewModel.navSelection == .overexposed
                || viewModel.navSelection == .closedEyes)

        if viewModel.compare.active {
            CompareView()
                .environmentObject(viewModel)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if viewModel.navSelection == .trash {
            VStack(spacing: 0) {
                if viewModel.showFullGrid {
                    LibraryFullGridView()
                        .environmentObject(viewModel)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    detailWithStrip
                }
                TrashSizeBar()
                    .environmentObject(viewModel)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if viewModel.navSelection == .people {
            PeopleView()
                .environmentObject(viewModel)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if viewModel.navSelection == .duplicates {
            DuplicatesView()
                .environmentObject(viewModel)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if viewModel.navSelection == .similar {
            SimilarView()
                .environmentObject(viewModel)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if inQualityOverview && viewModel.navSelection == .blurry {
            BlurryView()
                .environmentObject(viewModel)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if inQualityOverview && viewModel.navSelection == .closedEyes {
            ClosedEyesView()
                .environmentObject(viewModel)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if inQualityOverview {
            ExposureView()
                .environmentObject(viewModel)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            switch viewModel.libraryViewMode {
            case .grid:
                LibraryFullGridView()
                    .environmentObject(viewModel)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            case .list:
                LibraryListView()
                    .environmentObject(viewModel)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            case .columns:
                LibraryColumnsView()
                    .environmentObject(viewModel)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            case .gallery:
                detailWithStrip
            }
        }
    }

    private let stripMin: CGFloat = 138
    private let stripMax: CGFloat = 600

    @ViewBuilder private var detailWithStrip: some View {
        VStack(spacing: 0) {
            DetailView()
                .environmentObject(viewModel)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            if !viewModel.collection.documents.isEmpty {
                StripDivider(
                    onDrag: { delta in
                        stripHeightLive = max(stripMin, min(stripHeightLive + delta, stripMax))
                    },
                    onRelease: {
                        stripHeightStored = Double(stripHeightLive)
                    }
                )
                LibraryGridView()
                    .environmentObject(viewModel)
                    .frame(height: stripHeightLive)
            }
        }

        if viewModel.adj.cropToolActive, let img = viewModel.currentImage {
            CropEditorView(
                image: img,
                initialCrop: viewModel.adj.adjustments.cropRect,
                initialRotation: viewModel.adj.adjustments.rotation,
                initialAspect: viewModel.adj.adjustments.cropAspect,
                turns: viewModel.adj.adjustments.turns
            )
            .environmentObject(viewModel)
        }
    }
}

struct DetailView: View {
    @EnvironmentObject var viewModel: ImageViewModel

    private func handleSwipe(_ direction: SwipeDetector.Direction) {
        switch direction {
        case .next: viewModel.next()
        case .previous: viewModel.previous()
        case .up:
            // Der Papierkorb hat seinen eigenen Raster-Schalter.
            if viewModel.navSelection == .trash {
                viewModel.showFullGrid = true
            } else {
                viewModel.libraryViewMode = .grid
            }
        }
    }

    var body: some View {
        ZStack {
            Color(NSColor.windowBackgroundColor)
                .ignoresSafeArea()

            if viewModel.tetherMode {
                TetherInlineView()
                    .environmentObject(viewModel)
            } else if viewModel.isLoading {
                VStack(spacing: 12) {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle())
                        .scaleEffect(1.2)
                    Text("Bild wird geladen…")
                        .foregroundColor(.secondary)
                }
            } else if !viewModel.visibleDocuments.isEmpty,
                      let image = viewModel.adj.showOriginal ? viewModel.currentImage
                        : (viewModel.inpaint.resultImage
                           ?? viewModel.adj.adjustedImage
                           ?? viewModel.currentImage) {
                ZoomableScrollView(
                    image: image,
                    documentID: viewModel.collection.currentDocument?.id,
                    zoomFactor: $viewModel.zoomFactor,
                    fitToWindow: $viewModel.fitToWindowRequested,
                    maskModeEnabled: viewModel.inpaint.isMaskingMode,
                    brushRadius: viewModel.inpaint.brushRadius,
                    isErasing: viewModel.inpaint.isErasing,
                    onMaskUpdate: { mask in viewModel.inpaint.pendingMask = mask },
                    onSwipe: handleSwipe,
                    onRotate: { $0 == .left ? viewModel.rotateLeft() : viewModel.rotateRight() }
                )

            } else if let err = viewModel.errorMessage {
                VStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 48))
                        .foregroundColor(.orange)
                    Text(err)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
            } else {
                VStack(spacing: 16) {
                    Image(systemName: "photo.on.rectangle.angled")
                        .font(.system(size: 64))
                        .foregroundColor(.secondary)
                    Text("Bilder hier ablegen")
                        .font(.title2)
                        .foregroundColor(.secondary)
                    Text("oder ⌘O zum Öffnen")
                        .foregroundColor(Color(NSColor.tertiaryLabelColor))
                }
            }

            DropTargetView()
                .environmentObject(viewModel)
        }
    }
}

struct LoadingBar: View {
    @ObservedObject var activity: BackgroundActivityState
    @State private var showPopover = false

    private var queue: [BackgroundActivityState.LoadingTask] { activity.loadingQueue }

    // Die Sidebar prüft loadingQueue.isEmpty, aber LoadingBar beobachtet activity selbst:
    // leert dequeue() die Queue, rendert SwiftUI diesen Body noch einmal, bevor die
    // Sidebar die View entfernt — queue[0] würde dann trappen (SIGILL, Bug #34).
    @ViewBuilder var body: some View {
        if let task = queue.first {
            bar(task: task, pending: queue.count - 1,
                taskPaused: activity.pausedTasks.contains(task.id))
        }
    }

    private func bar(task: BackgroundActivityState.LoadingTask,
                     pending: Int, taskPaused: Bool) -> some View {
        VStack(spacing: 0) {
            Divider()
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Image(systemName: task.icon)
                        .font(.system(size: 10))
                        .foregroundColor(.secondary)
                    Text(task.label)
                        .font(.system(size: 10))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                    Spacer()
                    if task.total > 0 {
                        Text("\(task.done) / \(task.total)")
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundColor(.secondary)
                    }
                    Button {
                        activity.togglePause(id: task.id)
                    } label: {
                        Image(systemName: taskPaused ? "play.fill" : "pause.fill")
                            .font(.system(size: 8))
                            .foregroundColor(.secondary)
                            .padding(3)
                            .background(Color.secondary.opacity(0.15))
                            .cornerRadius(4)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .help(taskPaused ? "Fortsetzen" : "Pausieren")
                    if pending > 0 {
                        Button {
                            showPopover.toggle()
                        } label: {
                            Text("+\(pending)")
                                .font(.system(size: 9))
                                .foregroundColor(.secondary)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 2)
                                .background(Color.secondary.opacity(0.15))
                                .cornerRadius(4)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .popover(isPresented: $showPopover, arrowEdge: .bottom) {
                            QueuePopover(activity: activity)
                        }
                    }
                }
                if taskPaused {
                    ProgressView(value: task.progress)
                        .progressViewStyle(LinearProgressViewStyle())
                        .frame(maxWidth: .infinity)
                        .opacity(0.4)
                } else if task.total > 0 {
                    ProgressView(value: task.progress)
                        .progressViewStyle(LinearProgressViewStyle())
                        .frame(maxWidth: .infinity)
                } else {
                    ProgressView()
                        .progressViewStyle(LinearProgressViewStyle())
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(Color(NSColor.windowBackgroundColor))
        }
        .transition(.move(edge: .bottom).combined(with: .opacity))
        .animation(.easeInOut(duration: 0.2), value: task.progress)
    }
}

struct QueuePopover: View {
    @ObservedObject var activity: BackgroundActivityState

    private var queue: [BackgroundActivityState.LoadingTask] { activity.loadingQueue }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Ausstehende Aufgaben")
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.secondary)
                .padding(.horizontal, 14)
                .padding(.top, 12)
                .padding(.bottom, 8)

            Divider()

            ForEach(Array(queue.enumerated()), id: \.element.id) { i, t in
                let paused = activity.pausedTasks.contains(t.id)
                HStack(spacing: 10) {
                    Image(systemName: t.icon)
                        .font(.system(size: 12))
                        .foregroundColor(paused ? .secondary : (i == 0 ? .accentColor : .secondary))
                        .frame(width: 16)
                    VStack(alignment: .leading, spacing: 3) {
                        HStack {
                            Text(t.label)
                                .font(.system(size: 12))
                                .lineLimit(1)
                            Spacer()
                            if paused {
                                Text("Pausiert")
                                    .font(.system(size: 10))
                                    .foregroundColor(.secondary)
                            } else if i == 0 {
                                Text("Aktiv")
                                    .font(.system(size: 10))
                                    .foregroundColor(.accentColor)
                            }
                        }
                        if t.total > 0 {
                            HStack(spacing: 6) {
                                ProgressView(value: t.progress)
                                    .progressViewStyle(LinearProgressViewStyle())
                                    .opacity(paused ? 0.4 : 1)
                                Text("\(t.done)/\(t.total)")
                                    .font(.system(size: 10, design: .monospaced))
                                    .foregroundColor(.secondary)
                            }
                        } else {
                            ProgressView()
                                .progressViewStyle(LinearProgressViewStyle())
                                .opacity(paused ? 0.4 : 1)
                        }
                    }
                    Button {
                        activity.togglePause(id: t.id)
                    } label: {
                        Image(systemName: paused ? "play.fill" : "pause.fill")
                            .font(.system(size: 10))
                            .foregroundColor(.secondary)
                            .padding(4)
                            .background(Color.secondary.opacity(0.15))
                            .cornerRadius(4)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .help(paused ? "Fortsetzen" : "Pausieren")
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 8)

                if i < queue.count - 1 {
                    Divider().padding(.leading, 40)
                }
            }
        }
        .padding(.bottom, 10)
        .frame(minWidth: 280)
    }
}

// MARK: - Panel toggle group (Xcode-style)

private struct PanelToggleGroup: View {
    let showSidebar: Bool
    let showInspector: Bool
    let sidebarActive: Bool
    let inspectorActive: Bool
    let consoleActive: Bool
    let onToggleSidebar: () -> Void
    let onToggleInspector: () -> Void
    let onToggleConsole: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            if showSidebar {
                panelButton(icon: "sidebar.left", active: sidebarActive, isFirst: true,
                            isLast: !showInspector, action: onToggleSidebar)
                    .help("Navigation ein-/ausblenden")
            }
            if showInspector {
                panelButton(icon: "sidebar.right", active: inspectorActive,
                            isFirst: !showSidebar, isLast: false, action: onToggleInspector)
                    .help("Inspector ein-/ausblenden (⌥⌘I)")
                    .keyboardShortcut("i", modifiers: [.command, .option])
            }
            panelButton(icon: "terminal", active: consoleActive,
                        isFirst: !showSidebar && !showInspector, isLast: true, action: onToggleConsole)
                .help("Log / Konsole ein-/ausblenden")
        }
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill(Color(NSColor.controlColor))
                .shadow(color: .black.opacity(0.12), radius: 1, x: 0, y: 1)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 6)
                .strokeBorder(Color(NSColor.separatorColor), lineWidth: 0.5)
        )
    }

    private func panelButton(icon: String, active: Bool,
                              isFirst: Bool, isLast: Bool,
                              action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: active ? .medium : .regular))
                .foregroundColor(active ? Color.primary : Color.secondary)
                .frame(width: 28, height: 22)
                .background(
                    active
                        ? RoundedRectangle(cornerRadius: isFirst && isLast ? 6 : (isFirst ? 6 : (isLast ? 6 : 0)))
                            .fill(Color(NSColor.selectedControlColor).opacity(0.35))
                        : nil
                )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Resizable gallery strip divider

private struct StripDivider: View {
    let onDrag: (CGFloat) -> Void
    let onRelease: () -> Void

    @State private var hovered = false
    @State private var dragStart: CGFloat = 0

    var body: some View {
        Rectangle()
            .fill(hovered
                  ? Color.accentColor.opacity(0.6)
                  : Color(NSColor.separatorColor))
            .frame(height: 4)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
            .onHover { hovered = $0 }
            .gesture(
                DragGesture(minimumDistance: 1, coordinateSpace: .global)
                    .onChanged { v in
                        let delta = v.translation.height - dragStart
                        dragStart = v.translation.height
                        onDrag(delta)
                    }
                    .onEnded { _ in
                        dragStart = 0
                        onRelease()
                    }
            )
            .cursor(.resizeUpDown)
    }
}

// MARK: - Resizable album-panel divider

private struct AlbumPanelDivider: View {
    let currentWidth: CGFloat
    let minWidth: CGFloat
    let maxWidth: CGFloat
    let snapClose: CGFloat
    let onDrag: (CGFloat) -> Void
    let onRelease: (CGFloat) -> Void

    @State private var hovered = false
    @State private var dragStart: CGFloat = 0

    var body: some View {
        Rectangle()
            .fill(hovered
                  ? Color.accentColor.opacity(0.6)
                  : Color(NSColor.separatorColor))
            .frame(width: 4)
            .frame(maxHeight: .infinity)
            .contentShape(Rectangle())
            .onHover { hovered = $0 }
            .gesture(
                DragGesture(minimumDistance: 1, coordinateSpace: .global)
                    .onChanged { v in
                        let delta = v.translation.width - dragStart
                        dragStart = v.translation.width
                        onDrag(delta)
                    }
                    .onEnded { _ in
                        dragStart = 0
                        onRelease(currentWidth)
                    }
            )
            .cursor(.resizeLeftRight)
    }
}

private extension View {
    func cursor(_ cursor: NSCursor) -> some View {
        self.onHover { inside in
            if inside { cursor.push() } else { NSCursor.pop() }
        }
    }
}

