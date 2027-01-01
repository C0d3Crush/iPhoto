# iPhoto – Architecture

## Übersicht

iPhoto ist eine native macOS-Fotobetrachtungs- und Bearbeitungs-App.  
Geschrieben in Swift/SwiftUI, kompiliert direkt via `swiftc` ohne Xcode-Projekt.  
Minimum Deployment Target: **macOS 11.0 (Big Sur)**.

```
┌─────────────────────────────────────────────────────────────────┐
│                          SwiftUI Views                          │
│  ContentView · SidebarView · InspectorView · LibraryGridView   │
│  ThumbnailCell · ZoomableScrollView · CropEditorView · CurvesView │
└──────────────────────────┬──────────────────────────────────────┘
                           │  @EnvironmentObject / @Published
┌──────────────────────────▼──────────────────────────────────────┐
│                       ImageViewModel (+Extensions)              │
│  Selektion · Zoom · Export · Crop · Bewertung · Album · Ordner │
│  People · HDR · Inpaint · SmartFolders · Volumes · Backup      │
└──────┬──────────┬──────────┬──────────┬────────────────────────┘
       │          │          │          │
  ImageCollection │    AnalysisEngine   MetadataService
  (Docs/Index)    │    (Histogramm/     (EXIF/IPTC lesen/
                  │     Waveform/       schreiben)
                  │     Rust-FFI)
                  │
         ┌────────▼──────────────────────────────────────────┐
         │                  Utilities                        │
         │  RAWImageDecoder · ImageExporter · CatalogStore   │
         │  BookmarkStore · VersionStore · Log              │
         │  FaceDetector · QualityAssessor · EloRating       │
         │  ThumbnailDiskCache · BackupService · PluginStore │
         └─────────────────────┬─────────────────────────────┘
                               │  C-FFI
         ┌─────────────────────▼─────────────────────────────┐
         │              Rust/FFI Core (libiphoto_rs)         │
         │  blur · exposure · phash · hotpixel · waveform    │
         └───────────────────────────────────────────────────┘
```

---

## Schichten

### Views (`Sources/Views/`)

Reine SwiftUI-Views ohne eigene Logik. Alle Aktionen delegieren an `ImageViewModel`.

| Datei | Zweck |
|-------|-------|
| `ContentView.swift` | Haupt-Layout: NavSidebar links, ZoomableScrollView Mitte, Inspector rechts |
| `AlbumBannerView.swift` | Album-Banner über dem Grid (aus `ContentView` extrahiert) |
| `ToolbarSearchField.swift` | Suchfeld in der Toolbar (aus `ContentView` extrahiert) |
| `SearchBarView.swift` | Suchleiste mit Filter-Syntax (aus `NavSidebarView` extrahiert) |
| `NavSidebarView.swift` | Linke Navigations-Sidebar: Bibliothek, Alben, Ordner, Smart Folders, Volumes, Papierkorb … |
| `NavSidebarSection.swift` | Enum der Sidebar-Sektionen + persistierte Reihenfolge (`nav.sectionOrder`) |
| `NavSidebarRows.swift` | Zeilen-Views der Sidebar (`AlbumRow`, `FolderRow`, `SidebarSubfolderRow`, `SidebarFileRow`, `VolumeRow`) + `NavSectionDropDelegate` |
| `NavSidebarSheets.swift` | Sidebar-Sheets (`AlbumNameSheet`, `MoveToGroupSheet`, `GroupRenameSheet`) |
| `ProjectPickerView.swift` | Projekt-Auswahl (Projekte = benannte Ordner-Sets, siehe `ProjectStore`) |
| `VerboseLogView.swift` | Log- und Konsolen-Panel („Für Geeks") |
| `LogTextView.swift` | NSTextView-Brücke für Log- und Konsolen-Ausgabe (ohne `ScrollViewProxy`) |
| `LibraryGridView.swift` | Horizontaler Thumbnail-Strip unten |
| `SidebarView.swift` | Horizontaler Thumbnail-Strip (Album-/Ordner-Ansicht) |
| `ThumbnailCell.swift` | Einzelne Thumbnail-Zelle mit Bewertungs-Badge |
| `ZoomableScrollView.swift` | `NSViewRepresentable`-Wrapper um `NSScrollView` für Zoom/Pan |
| `AppKitScroller.swift` | Scrollt das SwiftUI-Grid über die `NSScrollView` und erkennt dort Wischgesten |
| `InspectorView.swift` | Rechte Sidebar mit Plugin-Blöcken (Drag & Drop, ein-/ausklappbar) |
| `AdjustmentsPanel.swift` | Belichtung, Kontrast, Sättigung, Kurven, Crop |
| `AnalysePanel.swift` | Histogramm, Waveform, RGB-Parade, Gradationskurven |
| `MetadataPanel.swift` | EXIF/IPTC anzeigen und editieren |
| `VersionHistorySheet.swift` | Gespeicherte Bildversionen anzeigen und wiederherstellen |
| `CropEditorView.swift` | Interaktiver Zuschnitt-Editor |
| `CurvesView.swift` | Tonwertkurven-Editor mit 5 Kontrollpunkten |
| `ModeSwitcherView.swift` | Kachel-Umschalter zwischen Bibliothek, Bildvergleich, Duplikaten, ähnlichen Bildern u. a. |
| `NavigationPanel.swift` | Navigations-Panel mit Alben, Album-Ordnern (rekursiv), Ordnern und Import-Fortschritt |
| `LibraryFullGridView.swift` | Vollflächiges Thumbnail-Raster, nach Jahren gruppiert |
| `LibraryListView.swift` | Listenansicht mit Spalten |
| `LibraryColumnsView.swift` | Spaltenansicht der Bibliothek |
| `AlbumGridExpandedView.swift` | Raster der Alben, Album-Ordner und Smart Folders |
| `ThumbnailContextMenu.swift` | Kontextmenü der Thumbnails mit Tastenkürzel-Hinweisen |
| `CompareView.swift` | Bildvergleich (ELO-Duelle) und ELO-Verteilungsgraph |
| `ComparePanel.swift` | Panel zum Bildvergleich, Filtern nach ELO-Bereich |
| `DuplicatesSheet.swift` | Ansicht exakter Duplikate, gruppiert |
| `SimilarView.swift` | Cluster ähnlicher Bilder (pHash), bestes Bild auswählen |
| `SimilarPanel.swift` | Panel: Anzahl der Ähnlichkeitsgruppen, neu gruppieren |
| `BlurryView.swift` | Liste unscharfer Bilder |
| `ExposureView.swift` | Liste fehlbelichteter Bilder |
| `ClosedEyesView.swift` | Liste von Bildern mit geschlossenen Augen |
| `PeopleView.swift` | Übersicht der erkannten Personen |
| `PeoplePanel.swift` | Inspector-Panel: Gesichter und Personen des aktuellen Bilds |
| `FaceCropTile.swift` | Gesichtsausschnitt aus einem `FaceRecord`, lädt lazy |
| `RatingPanel.swift` | Sterne, Flag und Farblabel |
| `PresetsPanel.swift` | Presets anwenden und speichern |
| `LocalAdjustmentsPanel.swift` | Liste und Editor der lokalen Anpassungen |
| `AdjustmentValueField.swift` | Editierbares Zahlenfeld neben einem Anpassungs-Regler |
| `HistogramView.swift` | Histogramm-Darstellung |
| `WaveformView.swift` | Waveform-Darstellung |
| `ToolboxPanel.swift` | Werkzeugauswahl (Verschieben, Zuschnitt, Zoom, Drehen, Inpaint, Pinsel …) |
| `InpaintPanel.swift` | Bedienung des KI-Inpaintings |
| `HotPixelPanel.swift` | Hotpixel-Analyse mit Diagrammen und Top-10-Liste |
| `StoragePanel.swift` | Speicherplatz-Übersicht mit Empfehlungen |
| `TrashSizeBar.swift` | Zeigt, wie viel Platz das Leeren des Papierkorbs freigibt |
| `PluginPanelView.swift` | Darstellung eines Plugin-Panels |
| `CustomActionBar.swift` | Aktionsleiste mit speicherbarer Reihenfolge |
| `SortMenuButton.swift` | Sortier-Menü |
| `ExportSheet.swift` | Export-Dialog mit Fortschritt |
| `HDRMergeSheet.swift` | Dialog für den HDR-Merge |
| `SmartFolderSheet.swift` | Smart Folder anlegen und bearbeiten (Kriterien) |
| `SettingsView.swift` | Einstellungen-Fenster |
| `WhatsNewView.swift` | „Neu in dieser Version“-Fenster |
| `DropTargetView.swift` | AppKit-Brücke für Drag & Drop von Dateien |
| `CameraPreviewView.swift` | AppKit-Brücke für die Kamera-Vorschau |
| `TetherView.swift` | Live-Vorschau beim Tethered Shooting |

### ViewModel (`Sources/ViewModels/`)

Single Source of Truth. Alle `@Published` Properties; SwiftUI leitet alle Änderungen davon ab. `ImageViewModel.swift` ist in thematische Extensions aufgeteilt:

| Datei | Zuständigkeit |
|-------|--------------|
| `ImageViewModel.swift` | Kern-State, Init, `importFiles()`, Dispatch |
| `ImageViewModel+Loading.swift` | Dünne Wrapper (`loadCurrentImage()`, `loadFullRes()`, `prefetchAdjacent()`) → `ImageLoadingOrchestrator`, wo die 3-Phasen-Logik liegt |
| `ImageViewModel+Adjustments.swift` | `AdjustmentState`, Live-Pipeline, `applyAdjustments()` |
| `ImageViewModel+Albums.swift` | Album-CRUD, Zuordnung |
| `ImageViewModel+AlbumFolders.swift` | Album-Ordner-Verwaltung |
| `ImageViewModel+Ratings.swift` | Sterne, Flags, Farbmarken |
| `ImageViewModel+Selection.swift` | Mehrfachauswahl |
| `ImageViewModel+Thumbnails.swift` | Dünner Wrapper → Thumbnail-Laden im `ImageLoadingOrchestrator` (`ThumbnailDiskCache`-Integration) |
| `ImageViewModel+Projects.swift` | Projekt öffnen/schließen, Projektordner-Scan |
| `ImageViewModel+People.swift` | Gesichtserkennung, Clustering, Namen |
| `ImageViewModel+SmartFolders.swift` | Smart-Folder-Abfragen + Sync |
| `ImageViewModel+HDR.swift` | HDR-Merge-Workflow |
| `ImageViewModel+Inpaint.swift` | KI-Inpainting (Python-Bridge zu LaMa/CMT) |
| `ImageViewModel+Compare.swift` | Side-by-Side-Vergleich |
| `ImageViewModel+Backup.swift` | Backup-Einstellungen + Ausführung |
| `ImageViewModel+Context.swift` | Kontextmenü-Aktionen |
| `ImageViewModel+FinderOpen.swift` | „Öffnen mit“ aus dem Finder samt Ordner-Kontext |
| `ImageViewModel+MetadataScan.swift` | Hintergrund-EXIF-Scan |
| `ImageViewModel+QualityDetection.swift` | Blur-/Belichtungs-/Closed-Eye-Scan |
| `ImageViewModel+Save.swift` | Nicht-destruktives Speichern, Versionierung |
| `ImageViewModel+Volumes.swift` | Eingehängte Volumes erkennen, Karten-Sync-Aufruf (nutzt `CardSync`) |
| `ImageViewModel+WatchedFolders.swift` | Überwachte Ordner, Auto-Import |
| `ImageLoadingOrchestrator.swift` | Koordiniert Phase-1/2/3-Laden; emittiert `SWITCH`-Metriken |
| `ImageLoadingOrchestrator+LibraryScans.swift` | Bibliotheksweite Hintergrund-Scans (`scanExifForLibrary`, `scanQualityForLibrary`, `scanMotifForLibrary`); 100er-Batch-Flush mit einem Array-Write auf Main |
| `LibraryStore.swift` | JSON-Persistenz für Alben, Album-Ordner, SmartFolders, WatchedFolders; Saves asynchron über eine serielle Queue, die vor jedem Load geleert wird |
| `AdjustmentSessionState.swift` | Flüchtiger Edit-Session-Zustand |
| `BackgroundActivityState.swift` | Fortschrittsanzeige für Hintergrund-Scans |
| `ComparisonState.swift` | State für Side-by-Side |
| `HDRMergeState.swift` | HDR-Job-State |
| `QualityDetectionState.swift` | Scan-Fortschritt Qualitätsprüfung |
| `VersionHistoryState.swift` | Aktive Versionshistorie |

**Datenladen (3 Phasen):**
1. **Phase 1** (sofort): vorhandenes 160 px Thumbnail anzeigen, `fitToWindowRequested = true`
2. **Phase 2** (`userInitiated`): 1500 px Vorschau aus dem `ThumbnailDiskCache` laden, sonst dekodieren und dort ablegen; Hauptviewer updaten
3. **Phase 3** (nach 1,5 s Betrachtungszeit oder Zoom >1): Vollbild dekodieren

### Models (`Sources/Models/`)

| Datei | Zweck |
|-------|-------|
| `ImageDocument.swift` | Struct pro Foto: URL, Pixeldaten (cgImage/previewImage/thumbnail), Metadaten, Bewertung |
| `ImageCollection.swift` | Observable Array + Index + Mehrfachauswahl |
| `RAWImageDecoder.swift` | Dekodierung via ImageIO; RAF-Fallback (Fujifilm embedded JPEG) |
| `AdjustmentState.swift` | Codable/Equatable-Struct mit allen 16 Edit-Parametern |
| `AdjustmentHistory.swift` | Undo/Redo-Stack von `AdjustmentState`-Snapshots |
| `AdjustmentRenderer.swift` | Rendert `AdjustmentState` via CoreImage-Pipeline |
| `Album.swift` | Album-Struct, `AlbumTree` (Sidebar-Reihenfolge, Nachbaralbum) + `NavSelection`-Enum |
| `SmartFolder.swift` | Smart-Folder-Struct mit Filterdefinition |
| `WatchedFolder.swift` | Ordner mit Security-Scoped-Bookmark |
| `MetadataEntry.swift` | EXIF/IPTC-Eintrag (displayName, key, category, value) |
| `Preset.swift` | Benanntes Anpassungs-Preset (Codable, `.iphotorecipe`-kompatibel) |
| `Plugin.swift` | Plugin-Descriptor (Metadaten + UI-Konfiguration) |
| `FaceRecord.swift` | Erkanntes Gesicht mit Embedding-Vektor + Cluster-ID |
| `LocalAdjustment.swift` | Lokale Anpassungs-Maske (Pinsel/Gradient + Parameter) |
| `StackDetector.swift` | Erkennt Bracket-/Burst-Sequenzen aus EXIF-Daten |
| `EventGrouping.swift` | Gliederung des Rasters nach Aufnahmetagen |
| `TargetScope.swift` | Wirkbereich von Bewertung, Flag und Label (Auswahl, Stapel, Einzelbild) |
| `DuelSides.swift` | Zufällige Seitenverteilung im Bildvergleich |
| `MaskStrokes.swift` | Inpaint-Maske als Pinselstriche, erst bei Bedarf gerastert |
| `ShortcutCatalog.swift` | Liste aller Tastenkürzel für App und CLI |
| `ThumbnailDescription.swift` | VoiceOver-Text der Vorschaubilder |
| `PeopleState.swift` | Observable State für Gesichtserkennung |
| `LibraryViewMode.swift` | Enum: grid / list / columns / gallery |
| `BackupSettings.swift` | Backup-Konfiguration (Qualität, Modus, Zielordner) |
| `DetectedVolume.swift` | Eingehängtes Volume (Name, URL, Kapazität) |
| `HDRMerger.swift` | HDR-Merge-Logik (Belichtungsreihe → HDR-Stack) |
| `HotPixelResult.swift` | Ergebnis der Hotpixel-Analyse |
| `BuiltinPlugins.swift` | Definitionen der Builtin-Panels, von App und CLI genutzt |
| `Project.swift` | Projekt-Struct (Name + Ordnerpfade, `lastOpenedAt`) |
| `SearchParser.swift` | Parst `iphoto-cli search`-Tokens in `CatalogStore`-Abfragen |
| `CurveMath.swift` | Spline-Auswertung der Tonwertkurven |

### Utilities (`Sources/Utilities/`)

| Datei | Zweck |
|-------|-------|
| `CatalogStore.swift` | **SQLite-Katalog** — primäre Persistenz (Schema + Migration); In-Memory-Cache für `image(forPath:)` (Startup-Preload) und SmartFolder-Ergebnisse |
| `CatalogStore+Ratings.swift` | ELO, Sterne, Flags, Farbmarken, Bildarchiv-Markierungen (`backed_up`) |
| `CatalogStore+Adjustments.swift` | `AdjustmentState` pro Bild speichern/laden |
| `CatalogStore+Albums.swift` | Album-CRUD + `album_images` |
| `CatalogStore+Backup.swift` | Backup-Job-State persistieren |
| `CatalogStore+People.swift` | `faces` + `people` Tabellen |
| `CatalogStore+Quality.swift` | Qualitäts-Columns + Overrides |
| `CatalogStore+Motifs.swift` | Motiv-Tag-Columns |
| `CatalogStore+Integrity.swift` | Integritäts-Check: verwaiste Zeilen in `ratings`/`trash`/`album_images`/`adjustments`/`faces` finden und löschen (`catalog orphans`) |
| `ImageExporter.swift` | JPEG/PNG/TIFF/HEIF-Export; Metal-GPU sRGB-Konvertierung (CIContext) |
| `ImageExporter+Batch.swift` | `exportBatch()` als Extension (CLI-kompatibel, kein AppKit) |
| `AnalysisEngine.swift` | Histogramm (vImage/SIMD), Waveform, RGB-Parade (teils via Rust-FFI) |
| `MetadataService.swift` | EXIF/IPTC lesen (ImageIO) und schreiben (CGImageDestination) |
| `BookmarkStore.swift` | Security-Scoped Bookmarks für Sandbox-Dateizugriff |
| `VersionStore.swift` | Backup-Versionen (Dateisystem + JSON-Index) |
| `ThumbnailDiskCache.swift` | Disk-Cache für 80/160 px Thumbnails und 1500 px Previews (Limit 1 GB, älteste Dateien werden verdrängt) |
| `FaceDetector.swift` | Vision-Framework-Wrapper für Gesichtserkennung |
| `FaceClusterer.swift` | Embedding-Clustering (DBSCAN) → `people`-Zuordnung |
| `ClosedEyeDetector.swift` | Eye-Aspect-Ratio-Erkennung (geschlossene Augen) |
| `BlurDetector.swift` | Schärfe-Score via Rust-FFI (`iphoto_blur_score`) |
| `ExposureDetector.swift` | Über-/Unterbelichtungs-Ratio via Rust-FFI (BT.709-Luma) |
| `QualityAssessor.swift` | Kombiniert Blur + Belichtung + Closed-Eye zu Qualitätsurteil |
| `SimilarityGrouper.swift` | Gruppiert Bilder per pHash + Union-Find |
| `EloRating.swift` | ELO-Algorithmus für paarweise Bildvergleiche |
| `MotifAssessor.swift` | Schreibt/liest manuelle Motiv-Tags |
| `HotPixelAnalyzer.swift` | Hotpixel-Erkennung via Rust-FFI |
| `ImageAutoEnhancer.swift` | Auto-Enhance (Bildanalyse → vorgeschlagene Anpassungen) |
| `BackupService.swift` | Backup-Job ausführen (Resizing, Metadaten, Zielordner) |
| `SmartFolderSQLGenerator.swift` | Übersetzt SmartFolder-Filter in SQL-Abfragen |
| `CardSync.swift` | Speicherkarten-Sync (geteilt von App und CLI): `plan()` erkennt „bereits vorhanden“ nur per Byte-Vergleich (auch `_N`-Varianten), `execute()` verifiziert Kopien per vollständigem Byte-Vergleich, bevor Originale freigegeben werden |
| `SmartFolderFileSync.swift` | Synchronisiert Smart-Folder-Ergebnisse auf Disk |
| `AppConfig.swift` | Key-Value-Konfigurationsdatei (`config.json`) |
| `ProjectStore.swift` | Projekte laden/speichern (`projects.json`), zuletzt geöffnetes Projekt |
| `PluginStore.swift` | Plugin-Verzeichnis einlesen, laden, auflisten |
| `InpaintProcessor.swift` | Bridge zu Python: LaMa (Standard) oder CMT |
| `LensFilters.swift` | Vignette + Verzeichnung via CoreImage |
| `GridZoom.swift` | Feste Thumbnail-Stufen für Slider und Pinch im Raster |
| `HotPixelCharts.swift` | Rendert die Diagramme der Hotpixel-Analyse |
| `SwipeDetector.swift` | Erkennt Zwei-Finger-Wischgesten aus Scroll-Deltas (ein Treffer pro Geste) |
| `CropGeometry.swift` | Crop-Box-Mathematik in normalisierten Bildkoordinaten (0…1) |
| `LearnedThresholds.swift` | Merkt sich Schwellwert-Verschiebungen je Qualitäts-Override, damit An/Aus verlustfrei ist |
| `TetherManager.swift` | Tethered-Shooting-Verbindung |
| `Heartbeat.swift` | Laufzeitstatus (App-Aliveness-Signal für CLI-Skripte) |
| `Log.swift` | File-Logger → `~/Library/Logs/iPhoto/iPhoto.log` |
| `CrashReporter.swift` | Uncaught-Exception-Handler mit Sheet-Anzeige |
| `FileOpenHelper.swift` | `NSOpenPanel`-Wrapper |
| `Data+Extensions.swift` | Allgemeine Data-Hilfsmethoden |

### App (`Sources/App/`)

| Datei | Zweck |
|-------|-------|
| `iPhotoApp.swift` | SwiftUI App-Einstiegspunkt, Szenen-Konfiguration |
| `AppDelegate.swift` | AppKit-Lifecycle, `NotificationCenter`-Brücke zu `ImageViewModel` |
| `PluginCommands.swift` | Menükommandos für geladene Plugins |

---

## Rust/FFI Core (`Rust/crates/iphoto_rs/`)

Performance-kritische Algorithmen sind in eine Rust-Library (`libiphoto_rs`) ausgelagert, die via C-FFI (`BridgingHeader.h`) in Swift eingebunden wird.

| Modul | Funktion |
|-------|---------|
| `blur.rs` | Laplacian-Schärfe-Score (Varianz) |
| `exposure.rs` | BT.709-Luma-Histogramm, Unter-/Überbelichtungs-Ratio |
| `phash.rs` | 64-Bit perceptual Hash (DCT) + vertikaler Hash |
| `hotpixel.rs` | Hotpixel-Erkennung |
| `waveform.rs` | Waveform-Daten für `AnalysisEngine` |
| `similarity.rs` | Hamming-Distanz für pHash-Vergleiche |
| `oklab.rs` | OkLab-basierter LUT-Builder für Vibrance und Hue-Rotation |

---

## Datenfluß

```
Nutzer öffnet Datei(en)
        │
        ▼
ImageViewModel.importFiles()
        │
        ├── BookmarkStore.createBookmark()   (Sandbox-Zugriff sichern)
        ├── ImageCollection.append()
        ├── loadThumbnails()                 (.background QoS — 80 px Platzhalter)
        └── loadCurrentImage()
                │
                ├── Phase 1: doc.thumbnail anzeigen (sofort, 160 px aus ThumbnailDiskCache)
                ├── Phase 2: 1500 px Preview — ThumbnailDiskCache, sonst RAWImageDecoder.thumbnail()  (.userInitiated)
                └── Phase 3: RAWImageDecoder.decode()  (nach 1,5 s / Zoom)
                        │
                        ├── MetadataService.readPhotoMetadata()
                        ├── CatalogStore.rating()
                        └── CatalogStore.upsertImage()

Bild anzeigen
        │
        ▼
ZoomableScrollView (NSScrollView)
        │
        ├── Proportionaler Zoom bei Qualitäts-Upgrade (ratio = oldWidth/newWidth)
        └── fitToWindow() bei neuem Bild (synchron in updateNSView)

Anpassungen
        │
        ▼
ImageViewModel.applyAdjustments()
        │
        └── CIImage-Pipeline (AdjustmentRenderer):
            Belichtung → Helligkeit/Kontrast → Sättigung → Farbwärme → Farbstich
            → Klarheit/Textur/Dunst → R/G/B-Kurven (CIColorCube LUT)
            → Lokale Anpassungen → Crop + Rotation → Metal-GPU Render (adjCIContext)

Export
        │
        ▼
ImageExporter.exportSingle()
        │
        ├── convertToSRGB() via CIContext (Metal GPU)
        └── CGImageDestinationFinalize() → JPEG/PNG/TIFF/HEIF
```

---

## Persistenz

Persistente Daten liegen in `~/Library/Application Support/iPhoto/` (Thumbnail-Cache: `~/Library/Caches/iPhoto/`):

| Datei/Ordner | Format | Inhalt |
|---|---|---|
| `catalog.db` | SQLite (WAL) | **Primäre Datenquelle**: Bilder, Bewertungen, ELO, Alben, Presets, Anpassungen, Gesichter, Bildarchiv-Markierungen |
| `ratings.json` | JSON | Legacy-Bewertungen (Fallback, bleibt parallel) |
| `albums.json` | JSON | Legacy-Alben (Fallback, wird bei erstem Start migriert) |
| `bookmarks.json` | JSON | Security-Scoped Bookmarks für importierte URLs |
| `watchedFolders.json` | JSON | Überwachte Ordner (URL + Bookmark) |
| `albumFolders.json` | JSON | Album-Ordner (Gruppierung von Alben) |
| `smartFolders.json` | JSON | Smart-Folder-Definitionen |
| `projects.json` | JSON | Projekte (`ProjectStore`) |
| `versions/<hash>/` | Verzeichnisse | Backup-Versionen je Bild (index.json + Pixeldateien) |
| `~/Library/Caches/iPhoto/thumbs/` | Bilddateien | ThumbnailDiskCache (80/160 px Thumbnails + 1500 px Previews, max. 1 GB) |
| `config.json` | JSON | App-Konfiguration (`AppConfig`) |

Logging: `~/Library/Logs/iPhoto/iPhoto.log`

### CatalogStore — Schema

```sql
images       (id, path UNIQUE, filename, size_bytes, width, height,
              date_taken, camera_make, camera_model, is_raw, imported_at,
              focal_length, iso, aperture, lens_model, film_simulation,
              sequence_number, auto_bracket, hdr, exif_scanned,
              blur_score, under_ratio, over_ratio, phash, phash_v,
              blur_override, under_override, over_override, eyes_closed_override,
              eye_openness, quality_scanned,
              duplicate_group_id, similar_group_id,
              face_scanned, motif_tags, motif_scanned)

ratings      (image_path PK, rating, flag, color_label, updated_at,
              elo REAL DEFAULT 1500, elo_matches INTEGER DEFAULT 0)

trash        (image_path PK, trashed_at)

backed_up    (image_path PK, backed_at)

albums       (id PK, name, created_at)

album_images (album_id FK→albums, image_path, sort_order)
             PRIMARY KEY (album_id, image_path)

adjustments  (image_path PK, data TEXT, updated_at)

presets      (id PK, name, author, data TEXT, created_at)

faces        (id PK, image_path, bbox_x/y/w/h, embedding BLOB,
              cluster_id, confirmed_name)
             INDEX idx_faces_image_path, idx_faces_cluster_id

people       (id PK, name, created_at)
```

**WAL-Modus** (`PRAGMA journal_mode=WAL`) erlaubt parallele Lesezugriffe ohne Schreibsperre.  
**Fremdschlüssel** (`PRAGMA foreign_keys=ON`) sorgen für automatisches Kaskadieren beim Album-Löschen.  
**batchUpsertImages()** verpackt N Inserts in eine einzige Transaktion (10.000 Einträge ≈ 0,08 s).  
**Migrationen** laufen via `ALTER TABLE ... ADD COLUMN` — idempotent, safe für bestehende DBs.

---

## AppKit-Bridges

- **`ZoomableScrollView`** — `NSViewRepresentable` um `NSScrollView`. Zoom-Korrektur bei Qualitäts-Upgrade wird **synchron** in `updateNSView` angewendet (verhindert einen Frame mit falscher Vergrößerung).
- **`DropTargetView`** — registriert sich für Datei-URL-Drops, validiert Erweiterungen, delegiert an `ImageViewModel`.
- **`PanScrollView`** — `NSScrollView`-Subklasse mit Hand-Cursor, Drag-to-Pan und Mausrad-Zoom.

---

## CLI (`Sources/CLI/`)

`main.swift` enthält nur `printUsage()` und den Dispatch; jeder Befehl hat eine eigene `*Command.swift`, Argument-Parsing und gemeinsame Helfer liegen in `CLISupport.swift`. Neue CLI-Dateien müssen in `build.sh` eingetragen werden.

`build/iphoto-cli` ist ein eigenständiges Kommandozeilen-Tool. Es läuft ohne Oberfläche, linkt aber wie die App gegen AppKit.

Für Skripte und Tests (`Tests/run_plugins.sh`) lassen sich die Datenquellen umleiten, ohne die echte Bibliothek anzufassen: `IPHOTO_CATALOG_DB`, `IPHOTO_ALBUMS_JSON`, `IPHOTO_ALBUMFOLDERS_FILE`, `IPHOTO_WATCHED_FILE`, `IPHOTO_PROJECTS_FILE`, `IPHOTO_BOOKMARKS_FILE`, `IPHOTO_BUGREPORT_DIR`, `IPHOTO_LOG_FILE`.

```
# Export & Info
iphoto-cli export <datei> --format jpeg|png|tiff|heif [--output <pfad>] [--quality 0.9] [--json]
iphoto-cli export <datei1> <datei2> ... --format jpeg --output-dir <ordner> [--json]
iphoto-cli export --list-formats [--json]
iphoto-cli info <datei> [--json]

# Bildanpassungen
iphoto-cli adjust <datei> --output <ziel> [--exposure N] [--brightness N] [--contrast N]
                  [--saturation N] [--warmth N] [--clarity N] [--sharpen N]
                  [--crop x,y,w,h] [--rotate 90|180|270] [--preset <name>]
iphoto-cli adjustments list|get|delete [<bildpfad>] [--json]
iphoto-cli adjustments set <bildpfad> [--exposure N] [--contrast N] ... [--reset] [--json]
iphoto-cli adjustments copy <quelle> <ziel1> [...] [--exclude-geometry] [--exclude-local]
                            [--include-crop] [--skip-existing] [--dry-run] [--json]
iphoto-cli local-adjustments list|clear <bildpfad> [--json]

# Presets
iphoto-cli preset list|apply|save|export|import|delete [--name <name>] [--json]

# Bewertungen & ELO
iphoto-cli rating <datei> [--set 0-5] [--flag pick|reject|none] [--color farbe] [--json]
iphoto-cli rating list [--flag ...] [--min-rating N] [--json]
iphoto-cli rating histogram [--json]
iphoto-cli rating export [--output <datei.json|.csv>] [--format json|csv] [--include-unrated] [--json]
iphoto-cli rating import <datei.json|.csv> [--skip-existing] [--dry-run] [--json]
iphoto-cli rating batch-set <bild1> [...] [--set N] [--flag ...] [--json]
iphoto-cli elo get|list|set|match|reset [<bildpfad>] [--winner left|right|draw] [--json]
iphoto-cli elo predict <links> <rechts> [--json]
iphoto-cli elo stats [--bucket N] [--json]
iphoto-cli elo suggest [--count N] [--include-trashed] [--json]

# Katalog & Suche
iphoto-cli catalog stats|path|vacuum|export|scan-needed|backup-now|list|remove|get|add|prune|cameras|timeline|orphans|formats|largest|folders|megapixels [--json]
iphoto-cli catalog cameras [--json]
iphoto-cli catalog timeline [--by year|month|day] [--json]
iphoto-cli catalog orphans [--fix] [--json]
iphoto-cli catalog formats [--json]            # Bilder pro Dateiendung (RAW-Anteil, Bytes)
iphoto-cli catalog largest [--limit N] [--json]  # größte Dateien (Standard 10)
iphoto-cli catalog folders [--limit N] [--json]  # Bilder pro Ordner, absteigend
iphoto-cli catalog megapixels [--json]           # Verteilung nach Auflösungsklassen
iphoto-cli search <text> [--flag ...] [--rating N] [--color ...] [--camera ...] [--date ...] [--json]
iphoto-cli duplicate list|similar [--json]
iphoto-cli duplicate regroup [--threshold 0-64] [--dry-run] [--json]
iphoto-cli duplicate clear [--exact|--similar|--all] [--json]

# Alben & Ordner
iphoto-cli album list|create|delete|add|remove|images|reorder|rename|export [--json]
iphoto-cli album duplicate <album-id|name> <neuer-name> [--json]
iphoto-cli album merge <quelle> <ziel> [--keep-source] [--dry-run] [--json]
iphoto-cli album purge-stale [--dry-run] [--json]
iphoto-cli album move <album-id|name> --folder <ordner-id|name> | --root [--json]
iphoto-cli album describe <album-id|name> [--set <text> | --clear] [--json]
iphoto-cli project list|show|create|rename|delete|add-folder|remove-folder [--json]
iphoto-cli albumfolder list|create|rename|delete [--json]
iphoto-cli albumfolder move <id|name> --parent <id|name> | --root [--json]
iphoto-cli bookmarks list [--missing] [--json]
iphoto-cli bookmarks stats|path [--json]
iphoto-cli bookmarks remove <pfad|file-url> [...] [--json]
iphoto-cli bookmarks prune [--dry-run] [--json]
iphoto-cli watched list|add|remove|check [<pfad>] [--auto-sync] [--json]
iphoto-cli watched set <name|id> [--auto-sync on|off] [--import-dest <pfad>|--clear-import-dest] [--json]
iphoto-cli card sync <quelle> [--dest <ordner>] [--free-up-space] [--dry-run] [--json]
iphoto-cli smartfolder list|query|create|update|rename|delete|sync [<name>] [--json]
iphoto-cli smartfolder sql <name> [--count] [--json]
iphoto-cli smartfolder count [<name>] [--json]

# Metadaten & EXIF
iphoto-cli metadata get|set <bildpfad> [--title X] [--caption X] [--keywords X]
                    [--copyright X] [--lat N] [--lon N] [--json]
iphoto-cli exif get|set|films <bildpfad> [--iso N] [--focal MM] [--aperture F]
               [--lens NAME] [--film NAME] [--json]
iphoto-cli exif stats [--by lens|iso|aperture|focal|film|camera] [--limit N] [--json]

# Ausrüstungs-Statistik
iphoto-cli gear summary [--json]
iphoto-cli gear cameras|lenses [--limit N] [--json]
iphoto-cli gear focal|iso|aperture [--limit N] [--json]

# Qualität & Analyse
iphoto-cli analyse <datei|ordner> [--blur-threshold N] [--shadow N] [--highlight N] [--json]
iphoto-cli quality scan|list|get|override [--blur|--under|--over|--eyes-closed on|off] [--json]
iphoto-cli quality stats [--blur-threshold N] [--shadow R] [--highlight R] [--eye-threshold R] [--include-trashed] [--json]
iphoto-cli hotpixel <ordner>
iphoto-cli autoenhance <datei|ordner> [--json]   # Auto-Licht/Farbe-Analyse (ImageAutoEnhancer)

# Gesichter / People
iphoto-cli people scan|list|faces|cluster|rename|delete|merge|reset|export-names|import-names [--json]
iphoto-cli people merge <quelle-id> <ziel-id> [--dry-run] [--json]

# Motiv-Tags
iphoto-cli motif get|list|set|find|stats <bildpfad> [<tags>] [--json]
iphoto-cli motif rename <alt> <neu> [--dry-run] [--json]
iphoto-cli motif remove <tag> [--dry-run] [--json]

# Weitere
iphoto-cli hdr <ordner> --output-dir <ziel> [--json]
iphoto-cli inpaint <datei> --mask <png> [--output <ziel>] [--engine lama|cmt] [--python ...] [--checkpoint ...] [--cmt ...] [--timeout s] [--json]
iphoto-cli query filters|parse|run [<suchtext>] [--blur-threshold N] [--include-trashed] [--json]
iphoto-cli stack list|query [<bildpfad>] [--json]
iphoto-cli trash list|mark|mark-rejected|restore|empty [--json]
iphoto-cli archive list|mark|unmark|pending [<bildpfad> ...] [--all] [--include-trashed] [--json]
iphoto-cli collect --output-dir <ordner> [--flag ...] [--color ...] [--min-rating N]
                   [--include-trashed] [--dry-run] [--overwrite] [--json]
iphoto-cli version list|backup|restore|delete [--json]
iphoto-cli cache stats|clear [--json]
iphoto-cli backup get|set [--quality N] [--mode rename|skip|overwrite] [--json]
iphoto-cli backup run <datei…> [--dest <pfad>] [--mode ...] [--long-side N] [--quality N] [--json]
iphoto-cli storage info [--json]
iphoto-cli perf path [--json]
iphoto-cli perf switch [--log <datei>] [--last-session] [--label <tag>] [--slowest N] [--json]
iphoto-cli config show|get|set|export|import [<key>] [<wert>] [--json]
iphoto-cli plugins list|dir|status [--json]
iphoto-cli plugins enable|disable <plugin-id> [--json]
iphoto-cli plugin run --command <befehl> --path <bildpfad>
iphoto-cli bugreport list|show|fix|reopen|path [--fixed|--all] [--json]
iphoto-cli viewmode get|set <grid|list|columns|gallery> [--json]
iphoto-cli crashreport build [--log <datei>] [--json]
```

---

## Build

```bash
./build.sh                     # → build/Photo α.app + build/iphoto-cli
open "build/Photo α.app"
```

Voraussetzungen: Command Line Tools und Rust ab 1.80. `scripts/check.sh` prüft Syntax und Lint ohne Build, die CI (`.github/workflows/build.yml`) führt beides bei jedem Push und PR aus.

Auto-Erkennung von Architektur (arm64/x86_64) und bestem verfügbaren macOS SDK ≥ 11.  
Alle `Sources/**/*.swift` außer `Sources/CLI/` werden zu `Photo α.app` kompiliert.  
Die Rust-Library (`libiphoto_rs.a`) wird via `cargo build --release` erzeugt und statisch gelinkt.
