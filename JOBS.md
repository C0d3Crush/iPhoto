# JOBS.md — Automatisierte Agents im Projekt

Alle Cloud-Agenten die auf dem iPhoto-Repo laufen. Verwaltung: https://claude.ai/code/scheduled

---

## Aktive Agents

### iPhoto-CLI-Entwickler
**Trigger-ID:** `trig_01NP6YvxPjHpoFrT3P241iUR`
**Takt:** Dienstag 20 Uhr (Berlin)
**Aufgabe:** Sucht Lücken in der CLI-Abdeckung (`iphoto-cli`), implementiert 1–2 neue Subcommands pro Run, schreibt Tests in `Tests/run_plugins.sh`, fügt Logging hinzu, pusht direkt auf `main`.
**Schreibt:** `Sources/CLI/main.swift`, `Tests/run_plugins.sh`, `CHANGELOG.md`, `Resources/Info.plist`

---

### iPhoto-Logging-Verbesserer
**Trigger-ID:** `trig_01EKDTLxf1Th219NLP7uwqnr`
**Takt:** Montag 4 Uhr (Berlin)
**Aufgabe:** Auditiert Log-Ausgaben im Code — Bug-IDs, Ladezeiten, Nutzerverhalten. Verbessert Konsistenz und Vollständigkeit der Log-Einträge.
**Schreibt:** Swift-Quelldateien, pusht auf `main`

---

### iPhoto-Project-Manager
**Trigger-ID:** `trig_018Dm79VAkcmwKncx2nYg8QZ`
**Takt:** Freitag 9:19 Uhr (Berlin)
**Aufgabe:** Automatischer Project Manager — prüft offene Issues, priorisiert, erstellt neue Issues, koordiniert zwischen Agents.
**Schreibt:** GitHub Issues

---

### iPhoto-Dokumentations-Agent
**Trigger-ID:** `trig_01CHEznbasPtXHUEJUa5hbyn`
**Takt:** Donnerstag 16:00 Uhr (Berlin)
**Aufgabe:** Analysiert neuen Code und verfeinert Dokumentation — ARCHITECTURE.md, PHILOSOPHY.md, STRATEGY.md, DEVPLAN.md.
**Schreibt:** Markdown-Dateien, pusht auf `main`

---

### iPhoto-Refactor-Agent
**Trigger-ID:** `trig_01Wr5AwDaUmKHPZdaGCqQaaY`
**Takt:** Jeden Montag 10 Uhr (Berlin)
**Aufgabe:** Wartbarkeits-Refactors — Komplexität reduzieren, Views/ViewModels aufräumen, ohne Features zu ändern.
**Schreibt:** Swift-Quelldateien, pusht auf `main`

---

### iPhoto-Rust-Doktor
**Trigger-ID:** `trig_016AUQ4THEAXRNxoLfxz1pqx`
**Takt:** Jeden Dienstag 9 Uhr (Berlin)
**Aufgabe:** Scannt Swift-Code auf Stellen wo Rust messbaren Gewinn bringt (CPU-bound, Apple-unabhängig, Pixel-Iteration, O(N²)+). Erstellt GitHub Issues mit konkretem Migrationsplan.
**Schreibt:** GitHub Issues (`perf: X in Rust/rayon auslagern`)

---

### iPhoto-Performance-Doktor
**Trigger-ID:** `trig_01NH1cWXdjFgxrwjqgqwB3sF`
**Takt:** Jeden Mittwoch 9 Uhr (Berlin)
**Aufgabe:** Analysiert Hot-Path-Code und `logs/switch_metrics.txt` auf Performance-Probleme (Main-Thread-I/O, O(N²)-Loops, per-frame Observer, fehlende Debounces). Erstellt GitHub Issues mit Datei+Zeile, Beweis und Fix-Vorschlag.
**Liest:** `logs/switch_metrics.txt` (wird lokal per `scripts/sync_logs.sh` aktualisiert)
**Schreibt:** GitHub Issues (`perf: X`)

---

### iPhoto-Release-Manager
**Trigger-ID:** `trig_01Urhii7vxAN4k5gzq9rgdG2`
**Takt:** Sonntag 10 Uhr (Berlin)
**Aufgabe:** Analysiert Commits seit letztem Tag, entscheidet ob ein Release sinnvoll ist (≥2 neue Commits). Bestimmt Release-Typ (major/minor/patch), schreibt WhatsNew.json (Apple-Stil, max 5 Items), bumpt Version in Info.plist, aktualisiert CHANGELOG.md, erstellt GitHub Release + Git-Tag. Bei Major-Release X.0.0 ≥ 2.0.0: promotet α → β im App-Namen.
**Schreibt:** `Resources/WhatsNew.json`, `Resources/Info.plist`, `CHANGELOG.md`, Git-Tag, GitHub Release

---

## Log-Sync (lokal)

Damit der Performance-Doktor echte Laufzeit-Daten sieht, werden Bildwechsel-Latenzen ins Repo gepusht. Das Repo ist öffentlich, deshalb nur Datum, Ladepfad und Millisekunden – keine Logzeilen, Pfade oder Dateinamen. Vorher ansehen mit `--dry-run`:

```bash
./scripts/sync_logs.sh
```

Oder als automatischen Cron alle 2h einrichten:
```bash
crontab -e
# einfügen:
0 */2 * * * cd /Users/c0d3_cru5h/Developer/iOS-macOS/iPhoto && ./scripts/sync_logs.sh
```
