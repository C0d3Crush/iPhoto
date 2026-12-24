import SwiftUI

@main
struct iPhotoApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var viewModel = ImageViewModel()
    @StateObject private var projectStore = ProjectStore.shared
    @State private var showProjectPicker: Bool = false
    @State private var loadingInitiated: Bool = false
    @State private var showWhatsNew: Bool = false
    @State private var whatsNewData: WhatsNewData? = nil

    var body: some Scene {
        WindowGroup {
            // Picker als Sheet: ein View-Tausch im Vollbildfenster hinterlässt schwarze Ränder (#130).
            ContentView()
                .environmentObject(viewModel)
                .frame(minWidth: 600, minHeight: 400)
                .onAppear {
                    guard !loadingInitiated else { return }
                    if let p = ProjectStore.shared.lastProject {
                        loadingInitiated = true
                        viewModel.openProject(p)
                        checkWhatsNew()
                    } else {
                        DispatchQueue.main.async {
                            guard !loadingInitiated else { return }
                            if viewModel.pendingOpenURLs.isEmpty {
                                showProjectPicker = true
                            } else {
                                loadingInitiated = true
                                viewModel.openWithoutProject()
                            }
                        }
                    }
                }
                .onReceive(NotificationCenter.default.publisher(for: .openURLs)) { _ in
                    // "Open with iPhoto" arrived before a project was chosen —
                    // skip the picker; pendingOpenURLs will be drained.
                    guard !loadingInitiated else { return }
                    ProjectStore.shared.lastProjectID = nil
                    viewModel.openWithoutProject()
                    loadingInitiated = true
                    showProjectPicker = false
                }
                .sheet(isPresented: $showWhatsNew) {
                    if let data = whatsNewData {
                        WhatsNewView(data: data) {
                            WhatsNewLoader.markSeen(data.version)
                            showWhatsNew = false
                        }
                    }
                }
                // Eigene View-Ebene: macOS 11 bedient nur ein .sheet pro View.
                .background(EmptyView().sheet(isPresented: $showProjectPicker) { projectPicker })
        }
        Settings {
            SettingsView().environmentObject(viewModel)
        }
        .commands {
            PluginCommands()
            CommandGroup(replacing: .appInfo) {
                Button("Über iPhoto") {
                    NSApp.orderFrontStandardAboutPanel(nil)
                }
            }
            CommandGroup(replacing: .undoRedo) {
                Button("Rückgängig") {
                    NotificationCenter.default.post(name: .undoRequested, object: nil)
                }
                .keyboardShortcut("z", modifiers: .command)
                Button("Wiederholen") {
                    NotificationCenter.default.post(name: .redoRequested, object: nil)
                }
                .keyboardShortcut("z", modifiers: [.command, .shift])
            }
            CommandGroup(replacing: .newItem) {}
            CommandGroup(replacing: .help) {
                Button("Tastenkürzel…") { ShortcutsWindow.show() }
            }
            CommandMenu("Markieren") {
                Button("Als Pick markieren") {
                    NotificationCenter.default.post(name: .flagPickRequested, object: nil)
                }
                .keyboardShortcut("p", modifiers: [])
                Button("Als Abgelehnt markieren") {
                    NotificationCenter.default.post(name: .flagRejectRequested, object: nil)
                }
                .keyboardShortcut("x", modifiers: [])
                Divider()
                ForEach(0...5, id: \.self) { stars in
                    shortcutButton(stars == 0 ? "Keine Bewertung" : String(repeating: "★", count: stars), "\(stars)")
                }
                Divider()
                ForEach(Array(["Rot", "Gelb", "Grün", "Blau"].enumerated()), id: \.offset) { i, color in
                    shortcutButton("Farblabel \(color)", "\(i + 6)")
                }
            }
            CommandGroup(after: .toolbar) {
                shortcutButton("Original ein-/ausblenden", "\\")
            }
            CommandMenu("Speicher") {
                Button("Ausgewählte sichern") {
                    NotificationCenter.default.post(name: .backupRequested, object: nil)
                }
                .keyboardShortcut("b", modifiers: .command)
                Button("Sichern & Original in Papierkorb") {
                    NotificationCenter.default.post(name: .backupAndTrashRequested, object: nil)
                }
                .keyboardShortcut("b", modifiers: [.command, .shift])
                Button("Papierkorb leeren") {
                    NotificationCenter.default.post(name: .emptyTrashRequested, object: nil)
                }
                .keyboardShortcut(KeyEquivalent.delete, modifiers: [.command, .shift])
                Button("Duplikate prüfen") {
                    NotificationCenter.default.post(name: .checkDuplicatesRequested, object: nil)
                }
                .keyboardShortcut("u", modifiers: [.command, .shift])
                Button("Backup-Ordner öffnen") {
                    NotificationCenter.default.post(name: .openBackupFolderRequested, object: nil)
                }
                .keyboardShortcut("k", modifiers: [.command, .shift])
            }
            CommandGroup(after: .newItem) {
                Button("Projekte…") {
                    showProjectPicker = true
                }
                .keyboardShortcut("p", modifiers: [.command, .shift])

                Divider()

                Button("Importieren…") {
                    NotificationCenter.default.post(name: .importRequested, object: nil)
                }
                .keyboardShortcut("i", modifiers: .command)

                Button("Exportieren…") {
                    NotificationCenter.default.post(name: .exportRequested, object: nil)
                }
                .keyboardShortcut("e", modifiers: .command)

                Divider()

                Button("Alle entfernen") {
                    NotificationCenter.default.post(name: .clearCollection, object: nil)
                }
                .keyboardShortcut("d", modifiers: [.command, .shift])
            }
        }
    }

    private func shortcutButton(_ title: String, _ key: String) -> some View {
        Button(title) {
            NotificationCenter.default.post(name: .plainShortcutRequested, object: key)
        }
        .keyboardShortcut(KeyEquivalent(Character(key)), modifiers: [])
    }

    private var projectPicker: some View {
        ProjectPickerView(
            onOpen: { project in
                ProjectStore.shared.setLastOpened(project)
                viewModel.openProject(project)
                loadingInitiated = true
                showProjectPicker = false
            },
            onOpenWithoutProject: {
                ProjectStore.shared.lastProjectID = nil
                viewModel.openWithoutProject()
                loadingInitiated = true
                showProjectPicker = false
            },
            onCancel: loadingInitiated ? { showProjectPicker = false } : nil
        )
    }

    private func checkWhatsNew() {
        guard let data = WhatsNewLoader.load(), WhatsNewLoader.shouldShow(data) else { return }
        whatsNewData = data
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            showWhatsNew = true
        }
    }
}

// Fenster und Inhalt entstehen erst beim ersten Öffnen.
enum ShortcutsWindow {
    private static var window: NSWindow?

    static func show() {
        if window == nil {
            let w = NSWindow(contentViewController: NSHostingController(
                rootView: ShortcutsTab().frame(width: 520, height: 500)))
            w.title = "Tastenkürzel"
            w.isReleasedWhenClosed = false
            w.center()
            window = w
        }
        window?.makeKeyAndOrderFront(nil)
    }
}

extension Notification.Name {
    static let importRequested          = Notification.Name("importRequested")
    static let exportRequested          = Notification.Name("exportRequested")
    static let openURLs                 = Notification.Name("openURLs")
    static let clearCollection          = Notification.Name("clearCollection")
    static let flagPickRequested        = Notification.Name("flagPickRequested")
    static let flagRejectRequested      = Notification.Name("flagRejectRequested")
    static let plainShortcutRequested   = Notification.Name("plainShortcutRequested")
    static let undoRequested            = Notification.Name("undoRequested")
    static let redoRequested            = Notification.Name("redoRequested")
    static let backupRequested          = Notification.Name("backupRequested")
    static let emptyTrashRequested      = Notification.Name("emptyTrashRequested")
    static let checkDuplicatesRequested = Notification.Name("checkDuplicatesRequested")
    static let openBackupFolderRequested   = Notification.Name("openBackupFolderRequested")
    static let backupAndTrashRequested     = Notification.Name("backupAndTrashRequested")
}
