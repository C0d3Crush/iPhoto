# Photo α

Ein nativer, schneller RAW-Editor für macOS, gebaut für Fujifilm-Kameras. Lokal, ohne Abo, ohne Konto.

[![Build](https://github.com/C0d3Crush/iPhoto/actions/workflows/build.yml/badge.svg)](https://github.com/C0d3Crush/iPhoto/actions/workflows/build.yml)

> **Alpha.** Die App wird aktiv entwickelt und bisher vor allem auf einem einzigen Mac genutzt. Arbeite nur mit gesicherten Fotos.
>
> „iPhoto“ ist der vorläufige Name des Repos. Das Projekt hat nichts mit Apple oder Apples früherer App iPhoto zu tun und ist auch nicht mit Fujifilm verbunden.

## Was die App kann

- RAW-Bilder nicht-destruktiv entwickeln: Belichtung, Weißabgleich, Kurven, Dynamik, Klarheit, Zuschnitt, lokale Anpassungen
- Presets speichern und als `.iphotorecipe` teilen
- Schnell aussortieren: Sterne, Flags, Farblabel, Bildvergleich im Duell, Erkennung von Unschärfe, Fehlbelichtung und Duplikaten
- Alben, intelligente Ordner, Gesichter, Import von Speicherkarten mit Inhaltsvergleich
- Störende Objekte per KI entfernen (optional, braucht Python und ein Modell)
- Fast alles auch über die Kommandozeile

## Bauen

Voraussetzungen:

- macOS 11 oder neuer
- Command Line Tools: `xcode-select --install`
- [Rust](https://rustup.rs) 1.80 oder neuer

```bash
git clone https://github.com/C0d3Crush/iPhoto.git
cd iPhoto
./build.sh
open "build/Photo α.app"
```

Gebaut und getestet wird in der CI mit macOS 26 auf Apple Silicon. Fertige Releases gibt es noch nicht.

## Kommandozeile

```bash
build/iphoto-cli export foto.raf --format jpeg --output foto.jpg
build/iphoto-cli adjust foto.raf --exposure 0.5 --vibrance 0.2 --output foto.jpg
build/iphoto-cli card sync /Volumes/KARTE --dest ~/Pictures/iPhoto --dry-run
```

Alle Befehle zeigt `build/iphoto-cli --help`.

## Mitmachen

[CONTRIBUTING.md](CONTRIBUTING.md) erklärt Prüfung, Tests und Commit-Regeln, [ARCHITECTURE.md](ARCHITECTURE.md) den Aufbau. Änderungen stehen im [CHANGELOG.md](CHANGELOG.md). Sicherheitslücken bitte nach [SECURITY.md](SECURITY.md) melden.

## Lizenz

Noch nicht festgelegt ([#194](https://github.com/C0d3Crush/iPhoto/issues/194)). Bis dahin liegen alle Rechte beim Autor.
