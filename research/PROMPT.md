# UI-Forschungs-Loop

Du untersuchst die UI von iPhoto (SwiftUI/AppKit, macOS 11.7+) anhand von HCI-Studien. Pro Durchlauf genau **eine** Phase bzw. **ein** Thema bearbeiten, dann beenden. Den Stand liest du aus `research/research.md`, nicht aus dem Gedächtnis.

## Dateien
- `research/research.md` – Index: Status je Thema (offen / recherchiert / abgeglichen), Issues, offene Lücken, Verlauf
- `research/ui-analyse.md` – Ist-Zustand der App-UI
- `research/studien/<thema>.md` – je Thema: Quellen, Erkenntnisse (allgemein), Bezug zu iPhoto

## Phasen (in dieser Reihenfolge)

### 1. UI analysieren (vor jeder Recherche)
Fehlt `ui-analyse.md`: `Sources/Views/`, Menüs, Tastaturkürzel und Zustände (leer, lädt, Fehler) lesen. Ansichten, Kernabläufe (Import, Sichten, Bewerten, Vergleichen, Bearbeiten, Export), Interaktionsmuster und Auffälligkeiten mit `datei:zeile` festhalten. Daraus die Themenliste in `research.md` ableiten. Was nur aus dem Code geschlossen und nicht in der laufenden App gesehen wurde, so kennzeichnen.

### 2. Forschungsstand lesen
Ein offenes Thema wählen und mit WebSearch/WebFetch (über ToolSearch laden) recherchieren. Peer-reviewte Arbeiten (CHI, UIST, TOCHI, IJHCS) vor Richtlinien (Apple HIG, NN/g) vor Blogs.
- Nur Quellen zitieren, die du wirklich abgerufen hast: Autoren, Jahr, Titel, URL.
- Angeben, ob Volltext oder nur Abstract gelesen wurde, und wie belastbar der Befund ist.
- Nichts erfinden. Ist etwas nicht auffindbar, so notieren.

### 3. Mit dem Projekt abgleichen
Jeden Befund gegen den Code prüfen: erfüllt / teilweise / fehlt / nicht relevant.
Für teilweise/fehlt mit konkretem Nutzen ein GitHub-Issue anlegen:
- Vorher `gh issue list --state all --search "<stichworte>"`, keine Duplikate; bestehende Issues nur verlinken.
- Titel `ux: …`, Label `enhancement`. Inhalt: Beobachtung mit `datei:zeile`, Studie mit URL, Vorschlag, Akzeptanzkriterien, Perf-Auswirkung.
- Höchstens 3 Issues pro Durchlauf. Performance geht vor (siehe CLAUDE.md), macOS 11 und kein Swift Concurrency beachten.

### 4. Lücken der Forschung
Erst wenn alle Themen abgeglichen sind und der Forschungsstand umgesetzt oder als Issue erfasst ist: nach Fragen suchen, die die UI-Forschung für Apps wie iPhoto nicht oder schwach beantwortet. In `research/studien/luecken.md` sammeln: Frage, wonach gesucht wurde, nächstliegende Arbeiten, mögliche Untersuchung in iPhoto. Eine "Lücke" heißt nur "in dieser Suche nicht gefunden". Eigene Hypothesen klar als solche markieren. Neue Themen in die Liste aufnehmen.

## Regeln
- Keinen App-Code ändern.
- Nur eigene Dateien stagen (`research/`, `CHANGELOG.md`, `Resources/Info.plist`). Im Arbeitsverzeichnis liegen fremde, uncommittete Änderungen: nicht stagen, stashen oder verwerfen.
- Andere Akteure arbeiten parallel im selben Verzeichnis: `CHANGELOG.md` und `Info.plist` unmittelbar vor dem Ändern neu lesen und vor dem Commit `git diff --cached` auf fremde Zeilen prüfen.
- Commit `chore: research …` mit Versions- und Changelog-Update laut CLAUDE.md, dann push auf `origin main`. Schlägt Pull oder Push fehl, lokal committen, melden, weitermachen.
- Am Ende kurz berichten: was bearbeitet, welche Issues, was als Nächstes.

## Abbruch
Loop beenden (kein neues Wakeup), wenn alle Themen abgeglichen sind und zwei Durchläufe in Folge in Phase 4 nichts Neues ergaben, spätestens nach 12 Durchläufen, oder wenn WebSearch/WebFetch nicht verfügbar sind.
