# iPhoto – Tests

## Alle Tests ausführen

```bash
./build.sh                    # zuerst bauen
./Tests/run_all.sh            # Pflicht-Suites, dieselbe Liste wie in der CI
./Tests/run_all.sh --full     # zusätzlich run_library, run_bench, run_perf, run_inpaint
```

Die Liste der Suites steht nur in `run_all.sh`. Einzelne Suites lassen sich direkt starten, z. B. `./Tests/run_catalog.sh`. Ohne Build prüft `./scripts/check.sh` Syntax und Lint.

Voraussetzung: macOS Command Line Tools (`xcode-select --install`) und Rust ab 1.80.  
Kein Xcode, kein Swift Package Manager — alles wird direkt via `swiftc` kompiliert.

---

## run_library.sh — Bibliotheks-Skalierungstest

**Was wird getestet:** Verarbeitung großer Bildbibliotheken (10 / 100 / 500 / 1000 Bilder).

**Kompilierte Dateien:** `RAWImageDecoder.swift`, `ImageExporter.swift`, `Log.swift`, `BookmarkStore.swift`, `Tests/library/main.swift`

| Sektion | Was geprüft wird | Schwellwert |
|---------|-----------------|-------------|
| 1 Thumbnail sequenziell | Durchsatz 160 px, ein Thread | ≥ 100 Bilder/s |
| 2 Thumbnail parallel | Speedup durch 8 Threads | ≥ 2× Speedup |
| 3 Vorschau parallel | Durchsatz 1500 px | ≥ 5 Bilder/s |
| 4 Vollbild-Decode | Sequenziell bis 100 Bilder | ≥ 1 Bild/s |
| 5 Batch-Export JPEG | Parallel 8 Threads | ≥ 1 Bild/s |
| 6 Speicher-Skalierung | RAM-Verbrauch je Bild | < 10 MB/Bild |
| 7 Stabilitätstest | 1000 × Thumbnail + Vorschau + Export gleichzeitig | 0 Fehler |

**FAIL bedeutet:** Durchsatz zu niedrig, Speicher zu hoch oder Dekodierung/Export schlägt fehl.  
Laufzeit: ~5–7 Minuten (dominiert von Sektion 7: 1000 Export-Operationen parallel).

---

## run_bench.sh — Performance-Benchmarks

**Was wird getestet:** Absolute Geschwindigkeit der Kern-Operationen, gemessen an 3 Bildgrößen.

**Kompilierte Dateien:** `RAWImageDecoder.swift`, `ImageExporter.swift`, `Log.swift`, `BookmarkStore.swift`, `Tests/bench/main.swift`

| Benchmark | 2 MP | 12 MP | 24 MP |
|-----------|------|-------|-------|
| Decode JPEG | < 500 ms | < 1500 ms | < 2500 ms |
| Decode PNG | < 800 ms | < 2500 ms | < 4000 ms |
| Thumbnail 160 px | < 300 ms | < 300 ms | < 300 ms |
| Thumbnail 1500 px | < 500 ms | < 1200 ms | < 2000 ms |
| Export JPEG | < 600 ms | < 1800 ms | < 3000 ms |
| Export PNG | < 1500 ms | < 4000 ms | < 6000 ms |
| Export TIFF | < 1500 ms | < 4000 ms | < 6000 ms |

Ausgabe: Min / Avg / Median / p95 / Max pro Benchmark.  
**FAIL bedeutet:** Avg-Wert überschreitet die Schwelle (alle anderen Statistiken sind informativ).  
Laufzeit: ~1–3 Minuten.

---

## run_perf.sh — CLI-Latenztests

**Was wird getestet:** Laufzeit von `iphoto-cli`-Befehlen (Katalog, Scan, Export, Clustering) gegen feste Schwellwerte, mit temporärer Katalog-DB.

Voraussetzung: `./build.sh` muss vorher ausgeführt worden sein.

**FAIL bedeutet:** Schwellwert überschritten, ein gemessener oder vorbereitender Befehl endet mit Exit-Code ≠ 0, oder eine benötigte ID (Album) fehlt.  
Nicht Teil der CI. Die Ausgabe wird zusätzlich nach `Tests/results/` geschrieben.

---

## run_catalog.sh — SQLite-Katalog-Tests

**Was wird getestet:** Korrektheit und Robustheit von `CatalogStore`.

**Kompilierte Dateien:** `Sources/Utilities/CatalogStore.swift`, `Sources/Models/AdjustmentState.swift`, `Sources/Models/LocalAdjustment.swift`, `Sources/Models/Preset.swift`, `Tests/catalog/main.swift`

| Test | Was geprüft wird |
|------|-----------------|
| 1 Schema-Init | DB-Datei wird angelegt, alle 4 Tabellen vorhanden |
| 2 Upsert Image | Einfügen und Abrufen per Pfad; allImages() |
| 3 Duplikat-Handling | Gleicher Pfad → UPDATE statt Fehler; removeImage() |
| 4 Rating CRUD | Speichern, Überschreiben, Löschen |
| 5 Album CRUD | Album erstellen/umbenennen/löschen; Fotos hinzufügen/entfernen; ON DELETE CASCADE |
| 6 Suche | Dateiname-Suche; Flag-Filter; Rating-Mindest-Filter |
| 7 Performance | 10.000 batchUpsertImages() in < 2 s |
| 8 Concurrent | 8 Threads gleichzeitig schreiben/lesen — kein Crash, alle 800 Bilder vorhanden |
| 9 Migration | Frische DB ohne albums.json → kein Fehler, leere Tabellen |
| 10 Persistenz | DB schließen und neu öffnen → alle Daten noch vorhanden |
| 11 Adjustments | Speichern/Laden (Roundtrip), Upsert, Löschen, nil bei unbekanntem Pfad |
| 12 Presets | Speichern/Laden, Aktualisieren per ID, Löschen |
| 13 EXIF | upsertExif-Roundtrip, nil-Felder, allFilmSimulations, pathsNeedingExifScan |

**FAIL bedeutet:** Falsches Ergebnis, fehlende Daten, Crash oder Timeout.  
Laufzeit: < 30 Sekunden.

---

## run_librarystore.sh — LibraryStore-JSON-Persistenz-Tests

**Was wird getestet:** Korrektheit der JSON-Persistenz von `LibraryStore` (Alben, intelligente Ordner, überwachte Ordner) in Application Support.

**Kompilierte Dateien:** `Sources/ViewModels/LibraryStore.swift`, `Sources/ViewModels/BackgroundActivityState.swift`, `Sources/Models/Album.swift`, `Sources/Models/WatchedFolder.swift`, `Sources/Models/SmartFolder.swift`, `Sources/Models/ImageDocument.swift`, `Sources/Models/MetadataEntry.swift`, `Sources/Models/DetectedVolume.swift`, `Sources/Utilities/Log.swift`, `Sources/Utilities/SwipeDetector.swift`, `Sources/Utilities/GridZoom.swift`, `Tests/librarystore/main.swift`

| Test | Was geprüft wird |
|------|-----------------|
| 1 Alben | Roundtrip; fehlende Datei → leer; korrupte Datei → State unverändert; Überschreiben; leere Liste |
| 2 Intelligente Ordner | Roundtrip inkl. Kriterien, Gruppe, matchAll; fehlende Datei → leer |
| 3 Überwachte Ordner | Roundtrip inkl. Bookmark-Daten, autoSync, Import-Ziel; fehlende Datei → leer |
| 4 Datei-Isolation | saveAlbums() berührt smartFolders.json nicht |
| 5 Fehlerbehandlung | onError-Callback feuert bei nicht beschreibbarem Verzeichnis |
| 8 Fortschritts-Drosselung | `BackgroundActivityState.update` veröffentlicht gedrosselt, Endstand stimmt |
| 9 Gesten | `SwipeDetector`: ein Treffer pro Geste, Aufwärts-Schwelle; `GridZoom`: Einrasten auf Stufen; `RotationDetector`: eine 90°-Drehung pro Geste; `AlbumTree.neighbor`: Sidebar-Reihenfolge |

Die Tests nutzen `LibraryStore(directory:)` mit temporären Verzeichnissen — die echte Bibliothek in Application Support bleibt unberührt.

**FAIL bedeutet:** Datenverlust beim Roundtrip, fehlender Fehler-Callback oder Crash.  
Laufzeit: < 10 Sekunden.

---

## test_formats.sh — Export-Format-Regression

**Was wird getestet:** CLI-Tool `build/iphoto-cli` exportiert alle Formate korrekt.

Voraussetzung: `./build.sh` muss vorher ausgeführt worden sein.

| Test | Was geprüft wird |
|------|-----------------|
| JPEG-Export | Ausgabedatei existiert und hat Inhalt |
| PNG-Export | Ausgabedatei existiert und hat Inhalt |
| TIFF-Export | Ausgabedatei existiert und hat Inhalt |
| HEIF-Export | Als SKIP markiert (benötigt Display-Server) |
| Batch a | Zwei Dateien gleichzeitig exportieren |
| Batch b | Export in Ausgabeverzeichnis |
| info-Kommando | Zeigt Bildgröße und Dateiformat |

**FAIL bedeutet:** `iphoto-cli` gibt Exit-Code ≠ 0 zurück oder Ausgabedatei fehlt.  
Laufzeit: < 10 Sekunden.

---

## run_viewsmoke.sh — View-Rendering-Smoketest

**Was wird getestet:** Die gebaute `build/iPhoto.app` startet mit `IPHOTO_SMOKETEST=1`, wartet 2 s (Zeit für Combine-Subscriptions, LazyStacks, Toolbar-Layout) und beendet sich sauber mit exit(0). Fängt Regressionen ab, die reinen Model-/CatalogStore-Tests entgehen: Force-Unwraps in SwiftUI-Views, Threading-Verstöße bei `@Published`-Zugriff aus BG-Threads, verkorkste Combine-Ketten beim Initialstart.

Voraussetzung: `./build.sh` muss vorher gelaufen sein und ein Display-Server verfügbar sein (auf CI `macos-latest`: WindowServer ist da).

| Ergebnis | Bedeutung |
|----------|-----------|
| PASS (exit 0) | App startet, rendert 2 s ohne Crash, beendet sich sauber |
| FAIL (exit ≠ 0) | App crasht während Layout — CrashReporter schreibt Report nach `~/Documents/bugreports/` |
| FAIL (Timeout) | App hängt >8 s beim Rendern — hartes SIGKILL |

Kein Snapshot-Test — es wird nur "startet ohne Crash" verifiziert, nicht Pixel-Gleichheit. Laufzeit: ~3 Sekunden.

---

## Weitere Suites

| Suite | Was geprüft wird |
|---|---|
| `cargo test` (in `run_all.sh` als `rust`) | Golden-Vektoren und FFI-Grenzen mit zufälligen Größen und Werten |
| `run_stacking.sh` | Erkennung von Belichtungsreihen und Serien |
| `run_adjustments.sh` | Anpassungen: Roundtrip, Undo, Zuschnitt-Geometrie, Maskenstriche |
| `run_plugins.sh` | Hauptabdeckung der CLI mit temporärer Katalog-DB, Farbwerte von Dynamik/Farbton, kaputte RAF-Dateien |
| `run_cli.sh` | Weitere CLI-Befehle |
| `test_faces.sh` | Gesichtserkennung und Gruppierung, meldet nur und blockiert nicht |

---

## Hinweise

- Alle Test-Binaries werden nach dem Lauf automatisch gelöscht (`rm -f "$BIN"`)
- Temporäre Testbilder und Verzeichnisse werden ebenfalls bereinigt
- Test-Ausgaben gehen auf stdout; Fehlermeldungen auf stderr
- Exit-Code 0 = alle Tests bestanden, Exit-Code 1 = mindestens ein FAIL

## run_inpaint.sh

Setup (App und CLI nutzen dieselben Standardpfade): Python 3.10 mit `torch`, `cv2`, `numpy`.

- **LaMa (Standard):** [big-lama.pt](https://github.com/Sanster/models/releases/download/add_big_lama/big-lama.pt) nach `~/.iPhoto/LaMa/big-lama.pt`.
- **CMT (wählbar):** CMT (Ko & Kim, ICCV 2023) mit `demo.py` nach `~/.iPhoto/CMT`, Checkpoint als `checkpoints/places2.pth` darin, dazu ein ausführbares `run_inpaint.sh` (`#!/bin/sh` + `exec python3 demo.py "$@"`).

Läuft mit dem echten Modell (nicht in CI, SKIP ohne Installation; `INPAINT_ENGINE=cmt` testet CMT). Bekannte Pixel werden verdeckt und mit dem Original verglichen.

- FAIL: Pixel außerhalb der Maske geändert, verdecktes Objekt zu ≥ 5 % noch sichtbar, oder mittleres Loch-PSNR unter Mean-Fill.
- FAIL auf den zehn macOS-Schreibtischbildern (3000 px, vier Maskenformen): weniger als 2 dB vor Navier-Stokes, Median über 10 s je Bearbeitung, oder LPIPS im Loch über 0,30 (braucht `pip install lpips`, sonst SKIP).
- Nur Bericht: PSNR (Loch und gesamt) gegen Mean-Fill und Navier-Stokes, SSIM, KL (Helligkeit Loch gegen Umgebung).
- Eigene Bilder: `INPAINT_IMAGES=<ordner> ./Tests/run_inpaint.sh`
