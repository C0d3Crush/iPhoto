---
paths:
  - "Sources/CLI/**/*.swift"
  - "Tests/run_plugins.sh"
  - "Tests/run_cli.sh"
---
# CLI

Neuer Befehl `iphoto-cli <bereich> <aktion> [flags]`:

1. Eigene Datei `Sources/CLI/<Name>Command.swift`, gemeinsame Helfer in `CLISupport.swift`.
2. In `build.sh` unter `CLI_SOURCES` eintragen (`check.sh` prüft das).
3. In `main.swift` verteilen und in `printUsage()` beschreiben, dazu die CLI-Liste in `ARCHITECTURE.md`.
4. Test in `Tests/run_plugins.sh` **vor** dem Summary-Block, mit `IPHOTO_CATALOG_DB` auf einer temporären Datei.

- `--json` überall anbieten. Befehle, die ändern oder löschen, bekommen `--dry-run`.
- Unbekannte Flags sind ein Fehler mit Exit-Code ungleich 0.
- Die Testskripte laufen mit Bash 3.2: keine assoziativen Arrays, kein `mapfile`.
