# Sicherheit

## Melden

Bitte melde Sicherheitslücken nicht als öffentliches Issue. Nutze auf GitHub unter **Security → Report a vulnerability** die private Meldung. Ist der Knopf nicht da, öffne ein Issue ohne Details und bitte um einen privaten Kontakt.

Hilfreich sind: Version, macOS, Schritte zum Nachstellen und mögliche Folgen. Das Projekt wird in der Freizeit gepflegt, eine feste Antwortzeit gibt es nicht.

## Unterstützte Versionen

Nur der aktuelle Stand von `main`.

## Gut zu wissen

- Plugins in `~/Library/Application Support/iPhoto/Plugins` führen Shell-Befehle mit deinen Rechten aus. Nur Plugins einsetzen, deren JSON du gelesen hast.
- Die App läuft ohne Sandbox und ist nur ad hoc signiert.
