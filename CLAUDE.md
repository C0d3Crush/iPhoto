# CLAUDE.md

Photo α (Arbeitstitel „iPhoto“): nativer RAW-Editor für macOS in Swift mit Rust-Kern. Kein Xcode-Projekt, kein SPM, kein XCTest: `build.sh` ruft `swiftc` direkt auf.

Regeln für einzelne Bereiche liegen in `.claude/rules/` und laden nur, wenn du passende Dateien anfasst.

## Befehle

```bash
./scripts/check.sh             # Sekunden: Swift-/Shell-Syntax, clippy, Versionsabgleich. Läuft auch unter Linux
./build.sh                     # build/Photo α.app + build/iphoto-cli (nur macOS, braucht Rust ≥ 1.80)
./Tests/run_all.sh             # alle Pflicht-Suites wie in der CI, setzt build.sh voraus
./Tests/run_<suite>.sh         # einzelne Suite: stacking, catalog, adjustments, librarystore, plugins, cli, viewsmoke
(cd Rust && cargo test --release <name>)   # einzelner Rust-Test
```

- Während der Arbeit nur die betroffene Suite laufen lassen, `run_all.sh` einmal vor dem Commit.
- `run_library.sh`, `run_bench.sh` und `run_perf.sh` laufen nicht in der CI. Ausführen, wenn Decoder, Export oder Thumbnails betroffen sind.
- **Ohne macOS** (Cloud-Agents unter Linux): Swift lässt sich dort nicht bauen. `check.sh` und Rust-Tests laufen lassen, den Rest der CI überlassen und im Commit oder PR sagen, was nicht geprüft ist. Nie „Tests grün“ schreiben, wenn sie nicht liefen.

## Fertig heißt

1. `check.sh` ist grün, auf macOS auch `build.sh` und `run_all.sh`.
2. Jede neue Funktion hat einen Befehl in `iphoto-cli` und einen Test.
3. Version und Changelog sind nachgezogen (siehe unten).
4. Im Abschluss stehen Befehl und Ergebnis der Prüfung. Was nur in der laufenden App sichtbar ist, offen als ungeprüft nennen.

## Was der Code nicht verrät

- **Tempo ist der Produktkern.** Zielgerät ist ein MacBook Pro 2015 (Intel Iris Pro, macOS 11.7). Keine synchrone I/O und kein SQLite auf dem Main-Thread. Nicht raten, sondern messen: `SWITCH`- und `PERF`-Zeilen in `~/Library/Logs/iPhoto/iPhoto.log`.
- **Mindestziel macOS 11.** Kein `async/await`, kein `Task`, keine SwiftUI-APIs ab macOS 12 ohne `#available`. Nebenläufigkeit läuft über GCD.
- **Die CI läuft auf einem aktuellen macOS mit Apple Silicon.** Den RAF-Pfad für macOS 11 testet sie nie. Vor Änderungen an `RAWImageDecoder` die Einträge #37–#45 in `BUGS.md` lesen.
- **Originalfotos nie verlieren.** Vor dem Löschen Inhalte vergleichen (`CardSync`), nie nur Name und Größe. Nicht eingehängtes Laufwerk heißt nicht gelöscht (`MissingFile`).
- Das Repo ist öffentlich: keine privaten Pfade, Dateinamen oder Logzeilen committen.

## Ablauf

- Mehrere Akteure arbeiten gleichzeitig. Vor Beginn `git pull origin main`, Konflikte auflösen, nie force-pushen.
- Commit-Präfix: `feature:`, `bugfix:`, `perf:`, `refactor:`, `docs:`, `test:`, `chore:`, `security:`.
- Nach jeder fertigen Änderung committen und nach `origin main` pushen. Lokal vor dem ersten Push des Tages den Nutzer `! ssh -T git@github.com` ausführen lassen.
- Mit jedem Commit: Version in `Resources/Info.plist` (beide Felder) und neuer Eintrag oben in `CHANGELOG.md`, auf Deutsch und aus Nutzersicht. `feature:` erhöht MINOR, alles andere PATCH, MAJOR nur auf Ansage.
- Fehlerliste und Umgang mit Crash-Reports: `BUGS.md`.
- Geplante Cloud-Agents: `JOBS.md` und `~/.config/claude/agents.yaml`. Keinen Trigger anlegen, ändern oder löschen, ohne beide Dateien nachzuziehen.

## Nachschlagen statt vorab lesen

`ARCHITECTURE.md` (Modulkarte, Schema, CLI-Referenz), `PHILOSOPHY.md` (Warum Rust), `STRATEGY.md` und `DEVPLAN.md` (Richtung), `Tests/README.md` (Schwellwerte). In `CHANGELOG.md` und `Tests/run_plugins.sh` (je über 5.000 Zeilen) gezielt suchen, nie ganz lesen.
