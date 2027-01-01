# Mitmachen

Danke für dein Interesse. Für größere Änderungen bitte zuerst ein Issue öffnen. Solange die Lizenz nicht feststeht ([#194](https://github.com/C0d3Crush/iPhoto/issues/194)), können Code-Beiträge von außen noch nicht übernommen werden. Fehlerberichte helfen trotzdem sofort.

## Einrichten

macOS 11+, Command Line Tools und Rust ab 1.80, siehe [README](README.md#bauen). Optional: `brew install shellcheck`.

## Prüfen

```bash
./scripts/check.sh      # Syntax und Lint, wenige Sekunden
./build.sh              # App und CLI
./Tests/run_all.sh      # Pflicht-Suites wie in der CI
```

Dieselben Skripte laufen bei jedem Pull Request automatisch.

## Regeln

- **Commits und PR-Titel** beginnen mit `feature:`, `bugfix:`, `perf:`, `refactor:`, `docs:`, `test:`, `chore:` oder `security:`.
- **Neue Funktionen** brauchen einen Befehl in `iphoto-cli` und einen Test in `Tests/run_plugins.sh`.
- **Tempo:** keine synchrone I/O und kein SQLite auf dem Main-Thread.
- **macOS 11** bleibt lauffähig: GCD statt `async/await`, neuere APIs nur hinter `#available`.
- **Version und Changelog** gehören zu jeder Änderung: `Resources/Info.plist` und `CHANGELOG.md`.
- **Keine privaten Daten:** keine echten Fotos, Pfade oder Logzeilen ins Repo.

Der Umgangston steht im [Verhaltenskodex](CODE_OF_CONDUCT.md).
