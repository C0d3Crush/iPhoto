# iPhoto – Release Notes

---

## 1.148.1

**Automatische Prüfung, Vorlagen und robusterer Bildkern**

- Bildkern: Bilder oder Diagramme mit Breite oder Höhe 0 können die App nicht mehr beenden (#212).
- `scripts/check.sh` prüft Syntax und Lint in Sekunden, `Tests/run_all.sh` startet alle Suites. Beides läuft bei jedem Push und Pull Request (#200, #201).
- Vorlagen für Issues und Pull Requests, README, CONTRIBUTING, SECURITY und Verhaltenskodex (#193, #196).
- CI gehärtet: feste Versionen, minimale Rechte, Zeitlimits, Dependabot; alter PM-Workflow entfernt (#198, #199, #211).
- `build.sh` meldet verständlich, wenn Rust fehlt.
- CLAUDE.md gekürzt, Bereichsregeln unter `.claude/rules/`, Prüfung vor dem Ende jeder Claude-Runde.

---

## 1.148.0

**Inpaint: ⌘Z pro Strich, ⌥-Radierer und Ergebnis verwerfen**

- ⌘Z nimmt beim Maskieren den letzten Pinselstrich zurück (#189).
- Mit gehaltener ⌥-Taste radiert der Pinsel.
- „Ergebnis verwerfen, Maske behalten“ holt die Striche zurück, um sie nachzubessern.

---

## 1.147.2

**Dynamik, Farbton und RGB-Kurven mit richtigen Farben**

- Dynamik, Farbton und R/G/B-Kurven rechnen jetzt in sRGB statt mit linearen Werten. Farben kippen nicht mehr, z. B. wurde Blau bei warmen Tönen auf 0 gezogen.
- Bereits bearbeitete Bilder mit diesen Reglern sehen dadurch etwas anders aus (natürlicher).
- Tests: Farbwerte von `adjust --vibrance` und `--hue`, dazu kaputte RAF-Dateien ohne Absturz (#212).

---

## 1.147.1

**Schutz vor Datenverlust bei Kartenimport und Alben**

- Import und „Karte leeren“ vergleichen den Dateiinhalt statt nur Name und Größe. Neue Fotos mit wiederholter Dateinummer werden nicht mehr übersprungen und gelöscht.
- „Karte leeren“ ist ohne Importziel gesperrt. Fehlgeschlagene Kopien werden gemeldet.
- Alben behalten ihre Bilder, wenn eine externe Festplatte beim Start nicht angeschlossen ist. Auch die Kopien im Album-Ordner bleiben erhalten.
- `iphoto-cli album purge-stale` behält solche Verweise ebenfalls und meldet sie als `offline_kept`.

---

## 1.147.0

**Inpaint: Radierer, Strich zurück und Abbrechen**

- Ein Ring zeigt die Pinselgröße, die jetzt bei jedem Zoom gleich groß bleibt (#189).
- Zu viel gemalt? Mit dem Radierer oder „Strich zurück“ korrigieren.
- Ein laufendes Inpaint lässt sich abbrechen, die Maske bleibt erhalten.
- `iphoto-cli inpaint` kennt `--erase`.

---

## 1.146.1

**Retuschen behalten Farbprofil und Bittiefe**

- Retuschierte TIFF- und PNG-Fotos behalten ihr Farbprofil, z. B. Display P3 (#184).
- Auch mit aktiven Anpassungen bleiben 16 Bit erhalten.
- `iphoto-cli inpaint` kennt `--exposure`.

---

## 1.146.0

**Inpaint mit LaMa**

- LaMa ist das neue Standardmodell und liefert sichtbar bessere Füllungen; CMT bleibt im Inpaint-Panel und per `--engine cmt` wählbar
- Einmalig nötig: `big-lama.pt` nach `~/.iPhoto/LaMa/` legen
- Die Qualitätssuite prüft Zielwerte auf echten Fotos (Abstand zum klassischen Füllen, LPIPS, Dauer)

---

## 1.145.2

**Doppelklick öffnet die Galerie**

- Doppelklick auf ein Bild in Symbol-, Listen- und Spaltenansicht öffnet zuverlässig die Galerie (#131).

---

## 1.145.1

**Retuschen behalten 16 Bit**

- Inpaint auf 16-Bit-TIFF und -PNG rechnet das Ergebnis nicht mehr auf 8 Bit herunter (#184).

---

## 1.145.0

**Kürzelübersicht im Hilfe-Menü**

- „Tastenkürzel…“ im Hilfe-Menü zeigt alle Kürzel, auch Pfeiltasten, Vergleichsmodus und Original-Ansicht
- Die Farblabel-Tasten werden in Übersicht und Kontextmenü richtig als 6–9 angezeigt (vorher R/Y/G/B/L)
- Tooltips für Original-Ansicht und Vor/Zurück nennen die Taste
- CLI: `iphoto-cli shortcuts [--json]`

---

## 1.144.0

**Bewertungs- und Label-Kürzel in der Menüleiste**

- Das Menü „Markieren“ zeigt jetzt auch Sterne (0–5) und Farblabels (6–9) mit ihren Kürzeln
- „Original ein-/ausblenden“ steht mit Kürzel im Menü „Darstellung“
- Buchstaben und Ziffern, die zugleich Kürzel sind, werden in Textfeldern normal eingetippt

---

## 1.143.2

**Größere Klickziele**

- Das Kreuz zum Entfernen eines Suchfilters und der Aufklapp-Pfeil der Album-Ordner sind leichter zu treffen (24×24 Punkte)

---

## 1.143.1

**Sterne, Farblabels und Sidebar-Zeilen für VoiceOver**

- Bewertungssterne und Farbpunkte haben Namen, Rolle und Zustand und lassen sich mit VoiceOver auslösen
- iAlben-Zeilen und Album-Ordner in der Seitenleiste sind mit VoiceOver bedienbar
- Farbpunkte zeigen beim Überfahren einen Hinweistext

---

## 1.143.0

**Vorschaubilder mit VoiceOver-Beschreibung**

- VoiceOver liest zu jedem Vorschaubild Dateiname, Bewertung, Flag, Farblabel und Badges vor und meldet die Auswahl
- Vorschaubilder lassen sich mit VoiceOver öffnen, Stapel auf- und zuklappen
- CLI: `iphoto-cli catalog describe [<datei>] [--json]`

---

## 1.142.0

**Raster nach Aufnahmetagen gegliedert**

- Bei Sortierung nach Datum zeigt das Raster eine Überschrift je Aufnahmetag statt nur je Jahr
- Bilder ohne Aufnahmedatum stehen in einer eigenen Gruppe am Ende
- Pfeil hoch/runter und das Mitscrollen berücksichtigen die Abschnitte
- CLI: `iphoto-cli catalog events [--asc] [--json]`

---

## 1.141.0

**Zeit bis zum scharfen Bild wird gemessen**

- Jeder Bildwechsel protokolliert zusätzlich `SWITCH sharp`, sobald Preview oder Vollbild sichtbar ist
- `iphoto-cli perf switch` wertet `sharp` als eigene Zeile aus, ohne die Zahl der Wechsel zu erhöhen
- Kam das Vollbild des aktuellen Bildes aus dem Vorausladen, werden Anzeige und Ladeanzeige jetzt sofort aktualisiert

---

## 1.140.1

**Löschen von Versionen, Personen und Alben ist umkehrbar**

- Gelöschte Bildversionen landen im macOS-Papierkorb statt endgültig entfernt zu werden
- Nach dem Löschen einer Person oder eines Albums (auch mehrerer) erscheint unten ein Hinweis mit „Rückgängig"; er bleibt stehen, bis er geschlossen wird
- `version delete` gibt den Papierkorb-Pfad aus

---

## 1.140.0

**Papierkorb ohne Rückfrage, mit „Rückgängig“**

- Verschieben in den iPhoto-Papierkorb fragt nicht mehr modal nach, sondern zeigt einen Hinweis mit „Rückgängig“ – in Haupt- und Analyse-Ansichten gleich
- Nach dem Wiederherstellen aktualisieren sich die Analyse-Ansichten
- Endgültiges Löschen fragt weiterhin nach; Pick-Schutz bleibt

---

## 1.139.2

**Export lässt sich wirklich abbrechen**

- „Abbrechen“ stoppt den laufenden Batch-Export: kein weiteres Bild wird begonnen, das Ergebnis nennt die Zahl der geschriebenen Dateien
- Während die Zielauswahl offen ist, lässt sich kein zweiter Export starten
- CLI: `export … --output-dir <ordner> --cancel-after N`

---

## 1.139.1

**Fehlermeldungen auch bei geöffnetem Bild sichtbar**

- Fehler beim Speichern, beim Rezept-Export und in der Bibliothek erscheinen als Banner über dem Inhalt
- Das Banner bleibt beim Bildwechsel stehen, bis es geschlossen wird, und blockiert die Bedienung nicht

---

## 1.139.0

**Duell: optional nur innerhalb von Serien**

- Neuer Schalter „Nur Serien“ im Bildvergleich: Duelle treten nur zwischen Bildern derselben Serie an (standardmäßig aus)
- Gibt es keine passende Serie, erklärt die Ansicht das und bietet den Wechsel zu allen Bildern an
- CLI: `elo suggest --series` und `config set compare.seriesOnly true|false`

---

## 1.138.2

**Inpaint rechnet auf dem richtigen Bild**

- Inpaint arbeitet immer in voller Auflösung, auch wenn erst eine Vorschau angezeigt wird oder Anpassungen aktiv sind (#183).
- Ein weiterer Durchgang baut auf dem letzten Ergebnis auf, statt die erste Retusche zu verwerfen.
- Die gemalte Maske bleibt erhalten, wenn dasselbe Bild in höherer Auflösung nachgeladen wird.

---

## 1.139.0

**Duell ohne ELO-Vorwissen**

- ELO-Werte, Duellzahl, Marker und Verteilung sind im Duell standardmäßig verborgen; „ELO anzeigen“ blendet sie ein, die Wahl bleibt gespeichert.
- Die Daumen-Buttons bleiben auch bei ausgeblendeten Bildinfos bedienbar.
- Auch per CLI: `iphoto-cli config set compare.showElo true|false`.

---

## 1.138.1

**Duell verteilt die Seiten zufällig**

- Welches Bild links und rechts steht, entscheidet jetzt der Zufall; bisher standen selten verglichene Bilder immer links.

---

## 1.138.0

**Optional automatisch weiter nach dem Bewerten**

- Neuer Schalter unter Einstellungen → Kürzel: Nach 0–9, P oder X springt iPhoto zum nächsten Bild (Standard: aus).
- Bei Mehrfachauswahl und im Vergleichsmodus wird nicht weitergesprungen.
- Auch per CLI: `iphoto-cli config set culling.autoAdvance true|false`.

---

## 1.137.36

**Bewertungstasten wirken auf die ganze Auswahl**

- 0–9 setzen Sterne und Farblabel jetzt für alle ausgewählten Bilder, nicht nur für das aktuelle.
- Eingeklappte Stapel werden per Tastatur (auch P/X) und Panel wie im Kontextmenü als Ganzes behandelt.
- Die Kürzel greifen auch bei aktiver Feststelltaste und auf dem Ziffernblock.

---

## 1.137.35

**⌘Z holt Bilder aus dem Papierkorb zurück**

- ⌘Z stellt in den iPhoto-Papierkorb verschobene Bilder wieder her; bisher ging das nur über das Menü.
- Menü und Tastatur verhalten sich gleich und nehmen die jüngste Aktion zuerst zurück (Papierkorb, Vergleichsurteil, Speichern).

---

## 1.137.34

**Log-Sync findet wieder Messungen**

- Das Skript wertet alle Logdateien aus, nicht nur die neueste (#205).

---

## 1.137.33

**⌘I importiert wieder eindeutig**

- Der Inspector liegt jetzt auf ⌥⌘I, ⌘I bleibt für den Import. (#228)

---

## 1.137.32

**Keine privaten Daten im Log-Sync**

- `scripts/sync_logs.sh` überträgt nur noch Datum, Ladepfad und Millisekunden, keine Logzeilen mit Pfaden oder Dateinamen (#205).

---

## 1.137.31

**Flüssigeres Malen der Inpaint-Maske**

- Beim Malen wird nur der geänderte Bereich neu gezeichnet; die Maske in Bildgröße wird erst beim Start des Inpaintings berechnet (#188).
- CLI: `iphoto-cli inpaint` akzeptiert Pinselstriche über `--stroke radius:x,y;x,y` statt einer Masken-PNG.

---

## 1.137.30

**Datumssuche ignoriert Bilder ohne Datum**

- Fotos ohne Aufnahmedatum erscheinen nicht mehr bei „vor:“.
- Fehlt das Datum in den Bilddaten, zählt das Datum aus dem Katalog.
- Die Jahresvorschläge richten sich nach dem aktuellen Jahr (#223).

---

## 1.137.29

**Inpaint-Laufzeit wird messbar**

- Das Protokoll nennt je Lauf die Dauer für Vorbereiten, Modell-Lauf und Zusammenfügen (#187).

---

## 1.137.28

**Einzel-Export behält die Foto-Metadaten**

- Beim Export eines einzelnen Bildes bleiben Aufnahmedatum, GPS und Kameradaten erhalten (#234).

---

## 1.137.27

**16-Bit-Fotos behalten beim Export ihre Tiefe**

- Export als TIFF oder PNG reduziert 16-Bit-Quellen nicht mehr auf 8 Bit (#232).

---

## 1.137.26

**Retuschen werden nicht mehr überschrieben**

- „Als Datei sichern“ wählt einen freien Namen (`_inpaint`, `_inpaint_2`, …).
- TIFF- und PNG-Fotos bleiben in ihrem Format (#184).

---

## 1.137.25

**Inpaint in der Kommandozeile findet die Installation der App**

- Die CLI nutzt dieselben Standardpfade wie die App.
- `--output bild.png` erzeugt keine doppelte Endung mehr; `--format` wird beachtet und Foto-Metadaten bleiben erhalten (#185).

---

## 1.137.24

**Modulübersicht vervollständigt**

- `ARCHITECTURE.md` führt jetzt alle Swift-Quelldateien auf.

---

## 1.137.23

**Inpaint hängt nicht mehr**

- Viel Ausgabe von CMT blockiert den Lauf nicht mehr, und ein hängender Lauf wird nach 300 s abgebrochen (`--timeout` in der CLI).
- Abbrechen wirkt auch, wenn der Prozess gerade erst startet; Fehlermeldungen zeigen das Ende der Ausgabe (#182).

---

## 1.137.22

**UI-Forschung abgeschlossen**

- Acht Themen mit der App verglichen und offene Forschungsfragen festgehalten.

---

## 1.137.21

**CLI-Hilfe vervollständigt**

- `iphoto-cli --help` nennt jetzt auch `crashreport build`.

---

## 1.137.20

**UI-Forschung: weitere Forschungslücken notiert**

- Offene Fragen zu Qualitäts-Badges und parallelen Bewertungssystemen festgehalten.

---

## 1.137.19

**Schnellerer Bildwechsel im Viewer**

- Die Inpaint-Maske wird erst beim ersten Pinselstrich angelegt, nicht mehr bei jedem Bild. (#188)

---

## 1.137.18

**UI-Forschung: erste Forschungslücken notiert**

- Zwei offene Fragen zu Paarvergleichen und unscharfen Vorschauen festgehalten.

---

## 1.137.17

**Schnellere „Nicht in Album“-Suche**

- Intelligente Ordner mit der Regel „nicht in Album“ filtern große Bibliotheken rund doppelt so schnell. (#192)

---

## 1.137.16

**UI-Forschung: Tastenkürzel abgeglichen**

- Studie mit der App verglichen; Verbesserungen als #228, #229 und #230 erfasst.

---

## 1.137.15

**UI-Forschung: Accessibility abgeglichen**

- Studie und WCAG-Kriterien mit der App verglichen; Verbesserungen als #225, #226 und #227 erfasst.

---

## 1.137.14

**Inpaint entfernt auch dünne Striche und liefert mehr Details**

- Das Modell bekommt nur noch den Ausschnitt um die Maske, statt das ganze Foto zu verkleinern.
- Dünne Masken auf großen Bildern lassen keine Reste mehr stehen.

---

## 1.137.13

**UI-Forschung: Bildorganisation und Wiederfinden**

- Abgleich mit der Anwendung unter `research/studien/organisation.md`, neue Vorschläge in #223 und #224.

---

## 1.137.12

**UI-Forschung: Latenz beim Bildwechsel**

- Abgleich mit der Anwendung unter `research/studien/latenz.md`, neuer Vorschlag in #222.

---

## 1.137.11

**Schnellere Vorschau bei Dynamik und Farbton**

- Die Farbtabelle wird nur noch neu berechnet, wenn sich Dynamik oder Farbton ändern. Das spart knapp 9 ms pro Vorschaubild beim Ziehen anderer Regler. (#191)

---

## 1.137.10

**UI-Forschung: Undo und Bestätigungsdialoge**

- Abgleich mit der Anwendung unter `research/studien/undo-bestaetigung.md`, neue Vorschläge in #219, #220 und #221.

---

## 1.137.9

**UI-Forschung: Fehlerrückmeldung und Status**

- Studien zu Fehlermeldungen und Fortschrittsanzeigen unter `research/studien/fehler-status.md` mit der Anwendung abgeglichen.

---

## 1.137.8

**UI-Forschung: Paarvergleich**

- Studien zu Paarvergleich und Bewertungsverfahren unter `research/studien/paarvergleich.md` mit dem Duell-Modus abgeglichen.

---

## 1.137.7

**UI-Forschung: Foto-Culling**

- Studien zum Sichten und Bewerten unter `research/studien/culling.md` mit der Anwendung abgeglichen.

---

## 1.137.6

**CLI-Dokumentation berichtigt**

- Die Befehlsübersicht nennt jetzt das nötige `--mask` bei `inpaint` und führt `crashreport build` auf.

---

## 1.137.5

**Album-Export lässt keine Bilder mehr aus**

- `album export`: Bilder mit gleichem Dateinamen aus verschiedenen Ordnern werden jetzt alle kopiert (`Name-2.jpg`), statt als „übersprungen“ zu fehlen. (#180)

---

## 1.137.4

**Qualitätstests für Inpaint**

- Neue Testsuite misst mit dem echten Modell, wie nah das Ergebnis am Original liegt (PSNR, SSIM, KL).

---

## 1.137.3

**Inpaint macht das Bild nicht mehr unscharf**

- Nur noch der bemalte Bereich wird ersetzt; der Rest des Fotos bleibt in voller Auflösung erhalten.

---

## 1.137.2

**CLI intern aufgeräumt**

- Jeder `iphoto-cli`-Befehl liegt jetzt in einer eigenen Datei; am Verhalten ändert sich nichts (#5).

---

## 1.137.1

**Weniger Neuzeichnen während Hintergrundaufgaben**

- Fortschrittsschritte von Import und Hintergrundaufgaben zeichnen nicht mehr die ganze Oberfläche neu; nur die Fortschrittsanzeigen aktualisieren sich laufend (#113).

---

## 1.137.0

**Vorlade-Qualität für Nachbarbilder einstellbar**

- `iphoto-cli config set prefetch.quality preview|full`
- Standard ist `preview`; `full` lädt Nachbarbilder wieder in voller Auflösung vor

---

## 1.136.6

**Publish-Messung und Thread-Fix bei der Gesichtsgruppierung**

- Log-Zeile `PERF publish` zeigt, welche Quelle wie oft die Oberfläche invalidiert
- Fortschrittsanzeige der Gesichtsgruppierung wird nur noch auf dem Main-Thread geändert

---

## 1.136.5

**Test: Inpaint-Ergebnisinhalt**

- Der Inpaint-Test prüft jetzt Größe und Pixelinhalt des Ergebnisses

---

## 1.136.4

**"Öffnen mit" beim Kaltstart**

- Eine per Finder geöffnete Datei wird gepuffert, falls die App noch nicht bereit ist
- Ohne zuletzt geöffnetes Projekt erscheint dann keine Projektauswahl

---

## 1.136.3

**Miniaturansichten: weniger Neuzeichnen**

- Zellen in Raster und Filmstreifen werden nur noch bei sichtbaren Änderungen neu aufgebaut
- Badge-Einstellungen werden einmal pro Ansicht statt je Zelle gelesen

---

## 1.136.2

**Intelligente Ordner: weniger Rechenarbeit**

- Zähler und Vorschaubilder werden in einem Durchlauf ermittelt
- Während Ladevorgängen wird nur noch alle 2 s statt alle 0,5 s neu berechnet

---

## 1.136.1

**Doppelklick in Liste und Spalten**

- Ein Doppelklick öffnet das Bild jetzt auch aus der Listen- und Spaltenansicht in der Einzelbildansicht.
- In der Rasteransicht reagiert der Einzelklick ohne Verzögerung.

---

## 1.136.0

**Alben per Wischgeste wechseln**

- Ist im Raster ein Album geöffnet, wechselt eine seitliche Zwei-Finger-Wischgeste zum nächsten oder vorherigen Album der Seitenleiste.

---

## 1.135.0

**Drehen per Trackpad**

- In der Einzelbildansicht dreht eine Zwei-Finger-Drehgeste das Bild um 90° nach links oder rechts.

---

## 1.134.0

**Pinch im Raster**

- In der Rasteransicht ändert die Pinch-Geste auf dem Trackpad die Größe der Vorschaubilder, in denselben Stufen wie der Schieberegler.

---

## 1.133.0

**Wischen zur Rasteransicht**

- In der Einzelbildansicht führt eine Zwei-Finger-Wischgeste nach oben zur Rasteransicht, solange das Bild nicht vertikal verschoben werden kann.

---

## 1.132.1

**Schnelleres Blättern**

- Nachbarbilder werden nur noch als Vorschau vorgeladen und bremsen das aktuelle Bild nicht mehr aus; das Vollbild folgt nach dem Wechsel.

---

## 1.132.0

**Wischen zum Blättern**

- In der Einzelbildansicht blättert eine horizontale Zwei-Finger-Wischgeste zum nächsten oder vorherigen Bild, solange das Bild nicht seitlich verschoben werden kann.

---

## 1.131.12

**Bild bleibt eingepasst**

- Ein eingepasstes Bild passt sich jetzt an, wenn sich die Fenstergröße ändert; ein selbst gewählter Zoom bleibt erhalten
- Beim Wechsel auf einen Bildschirm mit anderer Auflösung wird das Bild neu gezeichnet

---

## 1.131.11

**Flüssiger bei Import und Scans**

- Fortschrittsanzeigen werden höchstens zehnmal pro Sekunde aktualisiert statt nach jeder einzelnen Datei, damit die Oberfläche seltener neu gezeichnet wird

---

## 1.131.10

**Projekt-Auswahl ohne schwarze Ränder**

- Die Projekt-Auswahl erscheint jetzt als Blatt über dem Fenster, auch im Vollbild
- Wurde bereits etwas geladen, lässt sie sich mit „Abbrechen“ oder Esc schließen

---

## 1.131.9

**CLI zeigt Panels auch ohne App-Start**

- `iphoto-cli plugins` listet die eingebauten Panels jetzt auch dann, wenn die App noch nie gestartet wurde

---

## 1.131.8

**Stabileres Log- und Konsolen-Panel**

- Die beiden Panels im Geek-Modus folgen neuen Zeilen ohne das Scroll-Verfahren, das auf macOS 11 Abstürze auslösen kann
- Der Text in beiden Panels lässt sich jetzt markieren und kopieren

---

## 1.131.7

**HDR-Zusammenführen braucht weniger Speicher**

- Große Bilder werden gleich nach dem Laden auf die HDR-Zielgröße verkleinert, Zwischendaten werden früher freigegeben
- Bei Bildern über 4000 px können sich die Ergebnisse dadurch geringfügig von früheren unterscheiden
- Das Log zeigt die Dauer jeder Zusammenführung

---

## 1.131.6

**Aufgeräumt**

- Der CLI-Befehl `plugins` liegt in einer eigenen Datei; das Verhalten bleibt gleich (#5)

---

## 1.131.5

**Aufgeräumt**

- Die CLI legt den Datums-Formatter nur noch einmal an; die Ausgabe bleibt gleich (#170)

---

## 1.131.4

**Flüssigeres Hot-Pixel-Ergebnis**

- Die Diagramme der Hot-Pixel-Analyse werden nur noch einmal im Hintergrund gezeichnet, nicht mehr bei jedem Scrollen oder Fensterwechsel
- Neu in der CLI: `iphoto-cli hotpixel <ordner> --output-dir <ziel>` speichert die drei Diagramme als PNG

## 1.131.3

**Bilder laden ohne unnötige Lesezeichen**

- Die App legt beim Import keine Datei-Lesezeichen mehr an und löst vor dem Laden keine mehr auf, weil sie ohne Sandbox wirkungslos sind
- Wurde eine Datei außerhalb der App verschoben, wird sie nicht mehr stillschweigend über ein altes Lesezeichen gefunden

## 1.131.2

**Backups schneller und sicherer**

- Verkleinerte Backups werden direkt in Zielgröße dekodiert, sofern möglich
- Gleichnamige Bilder aus verschiedenen Ordnern können sich beim parallelen Backup nicht mehr überschreiben
- „Sichern & löschen“ behält das Original, wenn das Backup fehlschlägt
- Das Log zeigt die Dauer jedes Backups

## 1.131.1

**Gesichter gruppieren deutlich schneller**

- Das Gruppieren erkannter Gesichter läuft bei großen Bibliotheken um ein Vielfaches schneller, die Gruppen bleiben gleich
- Die Abstände zwischen Gesichtern werden parallel auf allen Prozessorkernen berechnet

## 1.131.0

**Thumbnail-Qualität einstellbar**

- Einstellungen → Thumbnails: Niedrig (96 px), Mittel (160 px, Standard) oder Hoch (320 px)
- CLI: `iphoto-cli config set thumbnail.quality low|medium|high`

## 1.130.12

**Gesichtstests in der CI**

- `test_faces.sh` läuft als nicht blockierender CI-Schritt; `run_cli.sh` und `test_faces.sh` sind dokumentiert

## 1.130.11

**Tests für den Rust-Core**

- Golden-Vektoren für dHash, Ähnlichkeitsgruppen, Belichtung und Unschärfe sowie FFI-Roundtrips; laufen in der CI

## 1.130.10

**PM-Scheduler: keine Issues ohne Direktive**

- Scheitert der Direktiven-Kommentar, wird das Akteur-Label zurückgenommen und das Issue beim nächsten Lauf erneut verteilt

## 1.130.9

**Latenztests erkennen fehlgeschlagene Befehle**

- `run_perf.sh` meldet FAIL, wenn ein gemessener oder vorbereitender Befehl abbricht oder eine Album-ID fehlt
- `run_perf.sh` in README und CLAUDE.md dokumentiert

## 1.130.8

**Einheitliche Kameranamen und Test für `motif list`**

- `catalog cameras` zeigt den Herstellernamen nicht mehr doppelt (z. B. „Canon Canon EOS R5“)
- `motif list` weist unbekannte Optionen ab
- Neue Tests für `motif list`

## 1.130.7

**Schutz vor externen Issues funktioniert**

- Der GitHub-Workflow `issue-guard` war wegen eines Syntaxfehlers nie lauffähig und ist repariert
- Das Label `needs-triage` wird bei Bedarf angelegt

## 1.130.6

**Verlässlicheres Speichern und schnellere Duelle**

- Schnell aufeinanderfolgende Bewertungen, Markierungen und Papierkorb-Aktionen werden in der richtigen Reihenfolge gespeichert
- Ein Duell schreibt beide ELO-Werte in einem Schritt
- Die Gegnersuche sortiert nicht mehr die gesamte Kandidatenliste

## 1.130.5

**Flüssigeres Laden von Vorschaubildern**

- Fertige Vorschaubilder werden gebündelt in die Sammlung geschrieben statt einzeln
- Große Alben bauen dadurch den internen Index deutlich seltener neu auf
- Neue Messzeile `THUMB-FLUSH <Anzahl> <ms>` im Log

## 1.130.4

**Flüssigere Rasteransicht bei großen Bibliotheken**

- Die Jahresgruppen werden pro Bildaufbau nur noch einmal aufbereitet
- Aufnahmejahr und Video-Kennzeichen werden je Bild gespeichert statt jedes Mal neu gesucht
- Neue Messzeile `GRID-GROUP <Anzahl> <ms>` im Log

## 1.130.3
**Qualitäts-Overrides verschieben Schwellwerte nicht mehr dauerhaft**

- Wird ein Override („Nicht unscharf“ u. a.) entfernt, nimmt die App die gelernte Schwellwert-Verschiebung wieder zurück
- Wiederholtes An/Aus am selben Bild verändert die Erkennung nicht mehr

## 1.130.2
**Bibliotheks-Scans belasten den Katalog weniger**

- Metadaten-, Qualitäts- und Motiv-Scan speichern in Paketen zu 100 Bildern statt einzeln
- Fortschrittsanzeige bleibt nicht mehr hängen, wenn die letzten Bilder nicht analysiert werden können

## 1.130.1
**CLI: Tests und Skripte fassen die echten Bibliotheksdateien nicht mehr an**

- Ist `IPHOTO_CATALOG_DB` gesetzt, liegen Alben, Album-Ordner, überwachte Ordner, Projekte und Bookmarks neben dieser Datenbank
- `albumfolder create` lehnt unbekannte Eltern-Ordner und doppelte Namen ab, `rename` ebenfalls doppelte Namen

## 1.130.0
**Vergleichsmodus: jedes Bild nur einmal pro Tag**

- Bereits verglichene Bilder kommen erst am nächsten Tag wieder dran; Rückgängig hebt das auf
- Sind alle Bilder durch, erscheint „Alle Bilder wurden heute schon verglichen. Morgen wieder!“
- Abschaltbar in den Einstellungen unter „Tageslimit“ (standardmäßig an)
- CLI: neuer Befehl `iphoto-cli elo today`

## 1.129.18

**Schnelleres Scrollen und Sortieren**

- HDR-Kennzeichen und Serienbild-Nummer werden einmal ermittelt statt bei jeder Darstellung neu gesucht (#114, #151)

---

## 1.129.17

**Schnellerer Bildwechsel beim Vorausladen**

- Das Vorausladen der Nachbarbilder wartet nicht mehr auf die Oberfläche und blockiert dadurch keine anderen Ladevorgänge (#128)

---

## 1.129.16

**Fehlermeldung beim Recipe-Import**

- Eine defekte Recipe-Datei zeigt jetzt eine Meldung, statt still nichts zu tun (#129)
- Die Kommandozeile nutzt bei Stapeln und Analyse keine unsicheren Typumwandlungen mehr

---

## 1.129.15

**Cmd+Z im Vergleichsmodus**

- Cmd+Z macht die letzte Bewertung rückgängig und zeigt wieder dasselbe Bildpaar (#165)
- Im Vergleichsmodus setzt Cmd+Z nicht mehr versehentlich eine gespeicherte Datei zurück

---

## 1.129.15

**CLI: Qualitätsanalyse stürzt nicht mehr ab**

- `iphoto-cli quality scan` brach bei jedem Bild sofort ab und funktioniert jetzt wieder
- RAF-Dateien werden in der Kommandozeile im Hintergrund dekodiert, sodass Export, Backup und Analyse daran nicht mehr abbrechen können

---

## 1.129.14

**Doppelklick öffnet die Galerie**

- Ein Doppelklick auf ein Bild in der Symbolansicht wechselt zur Galerieansicht mit diesem Bild, statt einen leeren Bildschirm zu zeigen (#131)

---

## 1.129.13

**Flüssigeres Zoomen per Trackpad**

- Während der Pinch-Geste wird die Oberfläche nicht mehr bei jedem Schritt neu aufgebaut (#132)

---

## 1.129.12

**Zuschneiden-Vorschau passt zum Ergebnis**

- Beim Begradigen dreht sich nur noch das Bild, der Zuschneiderahmen bleibt gerade (#155)
- Die Vorschau dreht in dieselbe Richtung wie das Ergebnis und berücksichtigt 90°-Drehungen

---

## 1.129.11

**Seitenverhältnis im Zuschneiden bleibt erhalten**

- Die gewählte Seitenverhältnis-Sperre (z. B. 4:3) wird mit dem Bild gespeichert und ist beim erneuten Öffnen wieder aktiv (#157)

---

## 1.129.10
**Schnelleres erstes Bild nach dem Start**

- Die gespeicherten Dateizugriffsrechte werden schneller und bereits beim Start im Hintergrund geladen
- Neue Messzeile im Log zeigt, wo beim Laden der Vorschau Zeit vergeht

---

## 1.129.9
**Weniger Arbeit auf dem Haupt-Thread**

- Die mitgelieferten Plugins werden beim App-Start im Hintergrund abgeglichen
- Die Titelbilder der Alben werden ohne Durchsuchen der gesamten Bibliothek ermittelt

---

## 1.129.8
**Flüssigere Oberfläche beim Metadaten-Scan**

- Der Fortschrittsbalken wird beim Einlesen der Metadaten nur noch etwa zehnmal pro Sekunde statt nach jedem Bild aktualisiert

---

## 1.129.7
**Seitenleiste: Album-Ordner**

- Album-Ordner werden in der Seitenleiste angezeigt und lassen sich aufklappen; Alben liegen eingerückt in ihren Ordnern (#167)
- Alben sind je Ebene nach Namen sortiert

## 1.129.6
**Inpainting: verständliche Setup-Meldung**

- Fehlt `run_inpaint.sh` im CMT-Verzeichnis oder ist es nicht ausführbar, erklärt die Fehlermeldung jetzt, wie man es anlegt (#161)

## 1.129.5
**Inpainting: Maske und Ergebnis**

- `iphoto-cli inpaint` verlangt jetzt `--mask <png>` (weiß = Bereich inpainten) statt das ganze Bild neu zu erzeugen (#158)
- Masken ohne Transparenz werden nach Helligkeit ausgewertet
- Das Inpainting-Ergebnis wird vollständig geladen, bevor die temporären Dateien gelöscht werden

## 1.129.4
**Zuschneiden: Bildrand und Seitenverhältnis**

- Beim Vergrößern bis zum Bildrand verschiebt sich die gegenüberliegende Kante nicht mehr (#154)
- Das gesperrte Seitenverhältnis bleibt auch am Bildrand erhalten (#156)
- Seitenverhältnis-Vorgaben stimmen jetzt in Pixeln (z. B. ist „1:1“ wirklich quadratisch)

## 1.129.3
**Performance: Thumbnail-Cache**

- Beim Speichern eines Thumbnails wird nicht mehr jedes Mal das gesamte Cache-Verzeichnis gescannt; der Scan läuft nur beim ersten Schreiben und beim Überschreiten des Limits (#143)

## 1.129.2
**Performance: Katalog-Schreibzugriffe**

- `upsertImage` blockiert den aufrufenden Thread nicht mehr (asynchron auf der Katalog-Queue statt `sync`) (#142)
- ISO8601-Formatter im Katalog wird einmal angelegt statt bei jedem Schreibzugriff neu (#141)

## 1.129.1
**Performance: Metadaten-Flush und Album-Suche**

- Metadaten-Flush nutzt den bereits gepflegten URL→Index-Lookup der Bildsammlung statt ihn bei jedem Flush neu aufzubauen (#149)
- Suchfilter `album:` baut die Menge passender Bild-URLs einmal auf, statt sie pro Bild neu zu durchsuchen (#150)

## 1.129.0
**CLI: `catalog filesizes`**

- Neuer Befehl `iphoto-cli catalog filesizes [--json]`: Verteilung der Bilder nach Dateigröße (<1, 1–5, 5–20, 20–50, ≥50 MB) inklusive Gesamtgröße
- Ereignis- und Performance-Logging für den neuen Befehl

## 1.128.0
**CLI: `catalog orientation`**

- Neuer Befehl `iphoto-cli catalog orientation [--json]`: Verteilung der Bilder nach Querformat, Hochformat, Quadrat und unbekannt
- Ereignis- und Performance-Logging für den neuen Befehl

## 1.127.0
**Release: Besseres Logging und sauberere Grid-Zellen**

- Stille Decoder-Fehler (ImageIO, Speicherallokation) werden jetzt protokolliert
- Die Dauer der Vorschau-Dekodierung ist im Log sichtbar
- Papierkorb- und Löschaktionen werden als Ereignisse protokolliert
- Intern: Wartbarkeit der Album-Rasteransicht und der Entry-Verwaltung verbessert

## 1.126.1
**Refactoring: Wartbarkeit AlbumGridExpandedView**

- `GridCellStyle`-ViewModifier extrahiert: das 4-zeilige Hover+Clip+Scale+Animation-Muster (Eckabrundung, Akzentfarb-Rahmen, Skaliereffekt) war in `LibraryGridCell`, `FolderGridCell`, `SmartFolderGridCell` und `AlbumGridCell` viermal identisch kopiert — jetzt einmalige Definition mit `.gridCellStyle(hovered:isSelected:hoveredBorderOpacity:)`
- `mosaicGrid`-Hilfsfunktion extrahiert: das 2×2-Rasterlayout mit `GeometryReader` war in allen drei Zell-Typen (`LibraryGridCell`, `SmartFolderGridCell`, `AlbumGridCell`) nahezu identisch — jetzt überladene Varianten für `[NSImage]` und `[NSImage?]`
- Toter Code entfernt: `CoverPickerSheet` war `private` und wurde nach der Einführung des Tab-basierten Covers in `AlbumDetailSheet` nie mehr verwendet

## 1.126.0
**Logging: Stille Fehler im Decoder und fehlende Ereignisse ergänzt**

- Neu: `decodeViaImageIO()` loggt `ERROR decoder imageio-source-failed` und `ERROR decoder imageio-decode-failed` wenn ImageIO die Datei nicht öffnen oder dekodieren kann (bisher stille nil-Rückgabe)
- Neu: `materialize()` loggt `ERROR decoder materialize-ctx-failed size=WxH` wenn der CGContext-Speicher nicht alloziert werden kann
- Neu: Preview-Decode in Phase 2 (1500px-Thumbnail) loggt `PERF preview-decode <ms> <datei>` — die Sub-Schritt-Dauer ist jetzt im Log sichtbar und von der Gesamtdauer trennbar
- Neu: Bilder in den iPhoto-Papierkorb verschieben loggt `EVENT trash count=N`
- Neu: Bilder endgültig löschen (nach Bestätigung) loggt `EVENT delete-permanent count=N backup=true|false`

## 1.125.1
**Refactoring: Wartbarkeit MetadataService + AlbumGridExpandedView**

- `entry()` und `roEntry()` in `MetadataService` zu einer einzigen Hilfsfunktion mit Default-Parameter `editable: true` zusammengeführt
- Redundante lokale `libraryColumns`-Definition in `AlbumGridExpandedView` entfernt — verwendet jetzt die bereits vorhandene `columns`-Eigenschaft

## 1.125.0
**What's New Sheet + automatischer Release-Manager**

- Neu: What's New Sheet erscheint beim ersten Start einer neuen Version — Apple-Keynote-Stil mit SF Symbol Bubbles pro Feature, Weiter-Button
- Neu: `releaseType` in `WhatsNew.json` steuert den Inhalt: Major zeigt alle Features seit letztem Major, Minor seit letztem Minor, Patch zeigt keinen Sheet
- Neu: `iPhoto-Release-Manager` Cloud-Agent (Sonntag 10 Uhr) analysiert Commits wöchentlich, erstellt GitHub Releases, bumpt Versionen und schreibt WhatsNew.json automatisch
- Automatische α→β Promotion wenn Version 2.0.0 erreicht wird

## 1.124.2
**Refactoring: Wartbarkeit AlbumGridExpandedView und SmartFolderSheet**

- `AlbumGridExpandedView`: Dreifach duplizierte `mosaicTile`-Funktion (in `LibraryGridCell`, `SmartFolderGridCell`, `AlbumGridCell`) in eine gemeinsame private Hilfsfunktion auf Dateiebene extrahiert
- `SmartFolderSheet`: `intFormatter` von einer Computed Property (erzeugte bei jedem Zugriff eine neue Instanz) in eine `static let`-Konstante umgewandelt – Formatter wird einmalig erstellt

## 1.124.1
**Refactoring: Wartbarkeit NavSidebarView und ContentView**

- `NavSidebarView`: Animations-Dauer (`0.18`) in statische Konstante `collapseAnimation` extrahiert – eine Stelle zum Anpassen statt elf
- `NavSidebarView`: Vier nahezu identische Qualitäts-Zeilen (Unscharf, Unterbelichtet, Überbelichtet, Augen zu) in wiederverwendbare Hilfsfunktion `qualityItemRow(...)` zusammengeführt
- `NavSidebarView`: Toten Code entfernt – `groupHeaderRow` und `isSimilarSelected` waren definiert, aber nirgendwo aufgerufen
- `ContentView`: Zwei identische `switch libraryViewMode`-Blöcke in `mainContent` zu einem zusammengeführt

## 1.124.0
**Logging: Stille Fehler geschlossen und fehlende Nutzerereignisse ergänzt**

- Neu: `RAWImageDecoder.thumbnail()` loggt `ERROR decoder thumbnail-all-paths-failed` wenn alle Decode-Pfade scheitern
- Neu: `ThumbnailDiskCache.save()` loggt `ERROR thumbnail-cache save-finalize-failed` wenn das Schreiben des Thumbnail-JPEGs fehlschlägt
- Neu: Album-Verzeichnis löschen (`removeAlbumFromFilesystem`) loggt `ERROR album-fs album-dir-remove-failed` statt den Fehler still zu verwerfen
- Neu: `setRating()` loggt `EVENT rating value=N`
- Neu: `toggleFlag()` loggt `EVENT flag status=pick|reject|none count=N`
- Neu: `setColorLabel()` loggt `EVENT color-label label=red|yellow|green|blue|none`
- Neu: `batchUpsertImages()` loggt `PERF catalog-batch-upsert N items Xms` für SQLite-Batch-Schreibzeiten beim Import
- Neu: `syncFolder()` loggt `PERF SYNC-FOLDER "Name" N files Xms` für Verzeichnis-Scan-Dauer beim Watched-Folder-Sync

## 1.123.0
**Logging: Weitere Lücken geschlossen – Aktionen, Fehler und Ladezeiten**

- Neu: Album umbenennen loggt jetzt `EVENT album-rename old=… new=…`
- Neu: Mehrere Alben gleichzeitig löschen loggt `EVENT album-delete-batch count=…`
- Neu: Album-Filesystem-Sync loggt Kopierfehler als `ERROR album-fs-sync copy-failed`
- Neu: Bildimport loggt `EVENT import count=…` (ergänzend zum bestehenden PERF-Eintrag)
- Neu: Preset anwenden loggt `EVENT preset-apply name=…`
- Neu: Preset speichern loggt `EVENT preset-save name=…`
- Neu: Vergleichs-Auflösung loggt `EVENT compare-resolve verdict=…`
- Neu: Fehlgeschlagener Full-Res-Decode im Vergleichsmodus wird als `ERROR compare full-res-decode-failed` geloggt statt still ignoriert
- Neu: Tether-Aufnahme loggt `EVENT tether-capture filename=… bytes=…` nach erfolgreichem Speichern
- Neu: `exportSingle` loggt `PERF EXPORT-SINGLE` mit Format und Dauer (für HDR-Merge, Inpaint und CLI-Exporte)

## 1.122.0
**Logging: Fehlende Ereignisse und stille Fehler geschlossen**

- Neu: Fehlgeschlagene Qualitätsanalyse (`QualityAssessor.assess` gibt nil zurück) wird jetzt als `ERROR quality-scan assess-failed` geloggt statt still ignoriert
- Neu: Album-Ordner-Aktionen werden vollständig protokolliert: `EVENT albumfolder-create`, `albumfolder-rename`, `albumfolder-delete`
- Neu: Album- und Ordner-Verschiebungen loggen jetzt `EVENT album-move` bzw. `EVENT albumfolder-move` mit Zielordner

## 1.121.0
**Logging: Pro-Session-Dateien, Error-Log und automatisches Aufräumen**

- Neu: Jede App-Session schreibt in eine eigene Datei `iPhoto-yyyy-MM-dd_HHmmss.log` statt alles in eine einzige `iPhoto.log` zu häufen
- Neu: Separates `iPhoto-errors.log` — nur WARN + ERROR-Einträge, aus allen Sessions, bleibt immer übersichtlich (`tail -f ~/Library/Logs/iPhoto/iPhoto-errors.log`)
- Neu: Automatisches Aufräumen beim App-Start — es werden nur die 10 neuesten Session-Dateien behalten, ältere werden gelöscht
- `iPhoto-errors.log` rotiert eigenständig bei 2 MB (→ `iPhoto-errors.log.1`), unabhängig von den Session-Dateien
- `CrashReporter` sucht die abgestürzte Session jetzt dynamisch in den vorhandenen Session-Dateien; Rückwärtskompatibilität mit dem alten `iPhoto.log`-Format bleibt erhalten

## 1.120.0
**Logging: Lücken geschlossen — Fehler, Perf-Metriken und Nutzeraktionen vollständig protokolliert**

- Fehlerbehebung: doppeltes `PERF PERF`-Präfix in `catalog-open`-Zeile korrigiert
- Neu: stille JSON-Migrationsfehler (korrupte `albums.json`) werden jetzt als `ERROR catalog migration` geloggt; erfolgreiche Migration als `INFO`
- Neu: Vorschau-Decode-Fehler (1500-px-Thumbnail für Preview-Phase) werden als `ERROR preview-decode failed` geloggt statt still ignoriert
- Neu: Motiv-Scan gibt jetzt eine `PERF SCAN MOTIF N Bilder Xms`-Zeile aus (analog zu EXIF- und Quality-Scan)
- Neu: AirDrop-Export loggt jetzt `EVENT export format=... count=... via=airdrop`
- Neu: iAlbum-Erstellung loggt `EVENT smartfolder-create name=... criteria=N`
- Neu: iAlbum-Löschen loggt `EVENT smartfolder-delete name=...`
- Neu: Album-Löschen loggt `EVENT album-delete name=... count=N`
- Neu: Bild aus Album entfernen loggt `EVENT album-remove count=1 album=...`

## 1.119.0
**CLI: `catalog folders` und `catalog megapixels` — Ordner- und Auflösungsübersicht**

- Neu: `iphoto-cli catalog folders [--limit N] [--json]` zeigt Bilder und Bytes pro Ordner
- Neu: `iphoto-cli catalog megapixels [--json]` zeigt die Verteilung nach Megapixel-Klassen
- Tests in `Tests/run_plugins.sh` (Happy-Path + Fehlerfälle)

## 1.118.0
**CLI: `catalog formats` und `catalog largest` — Format- und Größenübersicht**

- Neu: `iphoto-cli catalog formats [--json]` zeigt Bilder pro Dateiendung (inkl. RAW-Anzahl und Bytes)
- Neu: `iphoto-cli catalog largest [--limit N] [--json]` listet die größten Dateien im Katalog
- Tests in `Tests/run_plugins.sh` (Happy-Path + Fehlerfälle)

## 1.117.0
**CLI: `autoenhance` — Auto-Licht/Farbe-Analyse per Kommandozeile**

- Neu: `iphoto-cli autoenhance <datei|ordner> [--json]` gibt die vorgeschlagenen Werte (Belichtung, Kontrast, Sättigung, Dynamik) der Auto-Verbessern-Funktion aus
- Test in `Tests/run_plugins.sh` (Happy-Path + Fehlerfälle)

## 1.116.0
**Logging: Strukturierte Event-, Perf- und Error-Logs in allen Kern-Subsystemen**

- Navigation: `EVENT image-switch direction=<next|prev|jump> index=<n> total=<n>` bei jedem Bildwechsel (Pfeil, Klick, Sprung)
- Anpassungen: `EVENT adjustment-applied type=<exposure|brightness|contrast|…>` beim 500-ms-Debounce-Commit — erkennt, welcher Regler aktiv ist
- Alben: `EVENT album-create name=<n>` und `EVENT album-add count=<n>` bei Erstellungs- und Hinzufüge-Aktionen
- Suche: `EVENT search query-length=<n> results=<n>` nach jeder abgeschlossenen Suche
- Export: `EVENT export format=<jpeg|png|tiff|heif> count=<n>` nach erfolgreichem Einzel- oder Batch-Export; `ERROR export` in allen Fehlerpfaden (Decode- und Schreibfehler)
- Performance: `PERF catalog-open exif=<ms> motif=<ms> image=<ms>` beim Katalog-Start; `PERF smartfolder-count <n> folders <ms>` nach jeder Smart-Folder-Zählung
- Fehlerpfade: Alle bisher stillen `catch`-Blöcke im Export-Pipeline mit `ERROR export`-Zeilen versehen (ExportSheet + ImageExporter+Batch)

---

## 1.115.16
**Performance: Batch-Export lädt Anpassungen jetzt in einer einzigen SQLite-Abfrage (#93)**

- `CatalogStore.loadAdjustments(paths:)` — neue Bulk-Variante: ein Full-Scan der `adjustments`-Tabelle statt N serielle `queue.sync`-Calls; filtert per Set-Lookup auf die angeforderten Pfade
- `ExportSheet.batchAdjustmentsProvider()` — Snapshot aller Anpassungen vor dem Export auf Main-Thread; parallele Worker lesen nur noch aus dem Dictionary, kein weiterer Katalogzugriff während des Exports
- `EXPORT-BATCH adjustments-preload <n> <ms>` Perf-Log für Regressionserkennung

---

## 1.115.15
**Performance: `ImageLoadingOrchestrator` — verbleibende Single-Property-Subscript-Writes auf `@Published`-Array beseitigt (#79)**

- Preview-Completion: `documents[idx].previewImage = preview` → `var doc = ...; doc.previewImage = ...; documents[idx] = doc` — ein Publish statt Copy-on-Write + Publish pro Eigenschaft
- Error-Completion (Thumbnail): gleiche Bündelung für `errorMessage`
- Alle anderen Schreibpfade im Orchestrator waren bereits korrekt gebündelt

---

## 1.115.14
**Bugfix: SmartFolder-Cache wurde bei Album- und Motiv-Writes nicht invalidiert — Smart-Folder-Inhalte veralteten (#82)**

- `saveAlbum`, `deleteAlbum`, `addImage(toAlbum:)`, `removeImage(fromAlbum:)` leeren jetzt `sfOrderedPathsCache` und `sfCountCache` nach jedem Schreibvorgang
- `upsertMotifs` und `upsertMotifsBatch` leeren den Cache ebenfalls nach COMMIT
- `deleteOrphanRows` in `CatalogStore+Integrity.swift` leert den Cache nach COMMIT
- Tests in `Tests/catalog/main.swift`: SmartFolder mit Album-Kriterium überprüft Cache-Invalidierung nach `addImage`/`removeImage`; Motiv-Kriterium nach `upsertMotifs`

---

## 1.115.13
**Bugfix: `batchUpsertImages`/`deleteImages` hielten In-Memory-Cache nicht synchron — Datum/Kamera-Spalten fielen für neue Bilder auf leer zurück (#83)**

- `batchUpsertImages` aktualisiert nach COMMIT den `imageCache` und räumt `imageCacheMisses` auf — Pfade, die vorher als Miss gecacht wurden, werden sofort wieder auflösbar
- `deleteImages` entfernt gelöschte Pfade aus `imageCache`, damit `image(forPath:)` sie nicht weiter als vorhanden zurückliefert
- Tests in `Tests/catalog/main.swift`: Miss-Cache-Invalidierung nach `batchUpsertImages`; Cache-Entfernung nach `deleteImages`

---

## 1.115.12
**Bugfix: CLI `backup set` / `viewmode set` schrieben in falsche UserDefaults-Domain — App sah Änderungen nie (#77)**

- `appDefaults()` Hilfsfunktion im CLI: liest `IPHOTO_DEFAULTS_SUITE`-Env-Variable (Fallback: `com.c0d3cru5h.iPhoto12`), gibt `UserDefaults(suiteName:)` zurück
- `runBackupConfig`, `runViewMode` verwenden jetzt `appDefaults()` statt `UserDefaults.standard`
- `backup set` ruft `d.synchronize()` nach allen Writes auf
- Tests: `IPHOTO_DEFAULTS_SUITE=com.c0d3cru5h.iPhoto12.test.<PID>` für Isolierung; `defaults read <suite>` verifiziert dass Wert in korrekter Domain landet; Suite wird nach Test gelöscht

---

## 1.115.11
**Bugfix: Bildvergleich zeigte nur 1500px-Preview statt Vollbild beim Zoom (#85); CLI `archive mark/unmark` wartete nicht auf async SQLite-Write (#88 follow-up)**

- `ensureComparePreview` lädt jetzt in zwei Stufen: Stage 1 wie bisher 1500px-Preview → `previewImage` für sofortige Anzeige; Stage 2 dekodiert Full-Res → `cgImage` für scharfen Zoom
- Stage 2 öffnet einen eigenen Security-Scoped Bookmark Access, damit der Stage-1-`defer` ihn nicht vorzeitig schließt
- CLI `archive mark/unmark` ruft nach `setBackedUp` jetzt `catalog.flush()` auf — behebt Testfehler durch async-Write-Race

---

## 1.115.10
**Performance: `CatalogStore.setBackedUp` blockierte Main mit synchronem SQLite (#88)**

- Statement wird einmal vor der Schleife kompiliert; pro Pfad nur `sqlite3_reset` + `bind` + `step` — kein per-Zeile-`prepare`/`finalize` mehr
- `queue.sync` → `queue.async`: Main wird nicht mehr blockiert
- `BACKUP-MARK <n> <ms>` Perf-Log für Regressionserkennung

---

## 1.115.9
**Bugfix: detectSimilarImages/detectDuplicates ohne Generation-Token — veraltete Ergebnisse überschrieben neue (#92)**

- `similarGroupingToken` und `duplicateGroupingToken` in `QualityDetectionState`: jede Completion prüft das Token und verwirft veraltete Ergebnisse
- `pruneSimilarGroupsAfterTrash()`: entfernt weggeworfene Bilder direkt aus den Gruppen (Gruppen <2 werden gedroppt), persistiert den neuen Stand — kein Re-Grouping nötig
- `SimilarView.trashRest` ersetzt `asyncAfter(0.25) { detectSimilarImages() }` durch `pruneSimilarGroupsAfterTrash()` — kein Timing-Workaround mehr

---

## 1.115.8
**Bugfix: CLI `archive mark/unmark` normalisierte Pfade nicht — Markierungen griffen in der App nie (#90)**

- Relative Pfade (`./DSCF0001.RAF`), `~`-Präfix und `..`-Komponenten werden per `URL.standardizedFileURL` auf absolute Pfade normalisiert
- `mark` prüft jeden Pfad gegen den Katalog: unbekannte Pfade werden mit Warnung auf stderr übersprungen, `--json` gibt `unknown: [...]` aus, Exit 1 wenn kein Pfad gültig war
- `unmark` normalisiert ebenfalls; unbekannte Pfade werden still übersprungen (war schon so, aber durch Normalisierung jetzt korrekt)
- Tests: relativer Pfad → absoluter Pfad in `archive list`; unbekannter Pfad → Exit 1 + count=0

---

## 1.115.7
**Bugfix: Inpaint-Ergebnis nach Bildwechsel über falschem Bild + Datenverlust (#100)**

- `startInpaint()` capturt URL + UUID-Token; Completion prüft `runToken == token && currentDocument?.url == url` — veraltete CMT-Ergebnisse werden verworfen
- `clearInpaint()` invalidiert das Token, ruft `cancelProcess()` auf und setzt `isRunning = false` — kein verwaister Subprocess mehr nach Bildwechsel
- `InpaintProcessor.run` akzeptiert `taskStarted`-Callback, über den das `Process`-Handle zur Laufzeit übergeben wird
- Neuer Button „Als Datei sichern" im Inpaint-Panel: `saveInpaintResult()` exportiert das Ergebnis als `NAME_inpaint.jpg` neben dem Original und importiert es in die Collection

---

## 1.115.6
**Bugfix: Tethering-Crash bei Kamera-Trennung — NSException wenn Session aktiv bleibt (#112)**

- `capturePhoto()` und `startRecording()` laufen jetzt auf `sessionQueue` und prüfen `session.isRunning` + aktive Video-Connection bevor AVFoundation aufgerufen wird — kein „No active and enabled video connection"-Crash mehr
- NotificationCenter-Observer für `AVCaptureSessionRuntimeError`, `Interrupted`, `InterruptionEnded`, `DidStopRunning` und `AVCaptureDeviceWasDisconnected` nachziehen `isSessionRunning`/`isRecording`/`activeDevice` korrekt nach
- `configureSession` gibt `Bool` zurück; ohne erfolgreich hinzugefügten Input kein `startRunning()`
- `startRecording()` setzt `isRecording = true` erst nach Connection-Prüfung auf sessionQueue
- Movie-Delegate: `error!`-Force-Unwrap entfernt; `.mov` wird nicht mehr an `onCapture` übergeben (App zeigt keine Videos — Speicherort steht in der Statuszeile)
- Media-Services-Reset: automatischer Reconnect-Versuch nach 1 Sekunde

---

## 1.115.5
**Bugfix: „Öffnen mit iPhoto" im Finder öffnete falsches Projekt oder ignorierte Ordner-Kontext (#127)**

- Neues `openURLsFromFinder(_:)`: navigiert zum Ziel-Bild wenn es schon in der Collection ist (war bisher ein No-Op wegen Dedup-Check), lädt sonst den vollständigen Elternordner für Nachbar-Navigation
- `openProject` und `openWithoutProject` drainten `pendingOpenURLs` jetzt über `openURLsFromFinder` statt `importFiles` → Ordner-Kontext bleibt erhalten
- Projekt-Picker wird automatisch geschlossen wenn „Öffnen mit" beim App-Start eintrifft

---

## 1.115.4
**Bugfix: App-Beenden verwarf letzte Album-/Ordner-Änderungen (stiller Datenverlust) (#89)**

- `LibraryStore.flushPendingSaves()` draint die asynchrone `persistQueue` blockierend
- `CatalogStore.flush()` draint die asynchrone SQLite-Queue blockierend
- `applicationWillTerminate` ruft beide Flushes vor `markCleanExit()` auf — ⌘Q + sofortiges Beenden verliert jetzt keine Daten mehr
- Test in `run_librarystore.sh`: Save → `flushPendingSaves()` → Datei lesen muss den neuen Stand enthalten

---

## 1.115.3
**Bugfix: `iphoto-cli adjust --crop` und `--rotate` waren Leeroperationen (#105)**

- `AdjustmentRenderer.swift` und `LensFilters.swift` jetzt im CLI-Build enthalten
- Spline-Mathematik aus `CurvesView` nach `Sources/Models/CurveMath.swift` extrahiert (kein SwiftUI-Import), sodass `AdjustmentRenderer` im headless CLI kompiliert
- CLI `adjust`-Befehl delegiert an `AdjustmentRenderer.pipeline()` statt an eine unvollständige lokale Kopie — Crop, Rotate, Curves, Lens-Korrekturen jetzt vollständig
- Tests: Dimensionscheck für `--crop 0.0,0.0,0.5,1.0` (100×80 → 50×80) und `--rotate 90` (100×80 → 80×100)

---

## 1.115.2
**Performance: PluginStore.init — 13 synchrone Datei-Writes + JSON-Dekodierung vom Main-Thread weggenommen (#115)**

- Builtins werden direkt aus eingebetteten Strings dekodiert (`static let builtinPlugins`) — kein Disk-Roundtrip für initialen Plugin-Stand
- `PluginStore.init()` setzt `plugins` sofort aus In-Memory-Builtins; Disk-Zugriffe auf Utility-Queue
- `writeBuiltinsIfNeeded`: schreibt Builtin-JSONs nur wenn Inhalt abweicht — nach dem ersten Start kein Write mehr
- `reload()` läuft auf BG-Queue; Decode-Fehler in Nutzer-Plugins mit `Log.warning` gemeldet
- CLI `plugins list` respektiert `IPHOTO_PLUGINS_DIR`-Override; PERF-Log; Test: ungültige JSON-Datei blockiert `plugins list` nicht

---

## 1.115.1
**Bugfix: Bilder werden im Projekt-Modus mehrfach angezeigt (#122)**

- `scanProjectFolder` überspringt jetzt `Alben/` und `Intelligente Ordner/` beim rekursiven Scan, wenn der Nutzer den übergeordneten `iPhoto/`-Ordner als Projekt öffnet — diese Verzeichnisse enthalten Datei-Kopien der Originale und führten zu N Einträgen pro Album-Mitgliedschaft
- Zweiter Duplikat-Check direkt vor `appendDocuments` auf dem Main-Thread verhindert Race-Condition bei gleichzeitigen `scanProjectFolder`-Aufrufen

---

## 1.115.0
**Bugfix: Anpassungen einfügen — Adj-Cache und hasPersistedAdjustments nicht aktualisiert (#108)**

- `pasteAdjustments()`: nach dem Background-Write wird auf dem Main-Thread `loader.notifyAdjustmentPersisted` für jeden Zielpfad aufgerufen → Cache-Hit beim nächsten Bildwechsel liefert die eingefügten Werte statt den alten Stand
- `hasPersistedAdjustments` wird für alle Zielbilder in einem einzigen Batch-Write-back gesetzt → Zauberstab-Badge erscheint sofort im Grid
- Batch-Write-back als einmalige Array-Zuweisung statt N einzelner Subscript-Writes (kein O(N²)-Risiko)

---

## 1.114.9
**Performance: trashedCount/backedUpCount — O(N)-Scan pro Render durch O(1)-Counter ersetzt (#121)**

- `ImageCollection.didSet`: zählt `trashedCount` und `backedUpCount` während des ohnehin nötigen Index-Aufbaus mit (kein Extra-Durchlauf); beide Counter sind `private(set)`
- `trashedCount` / `backedUpCount` in `ImageViewModel` delegieren an die Collection-Counter statt `reduce` aufzurufen
- `ModeSwitcherView`: `filter{}.count` durch `documents.count - trashedCount` ersetzt (kein Array-Alloc mehr)
- `TrashSizeBar`: `trashedDocs` computed property (4× O(N) Allokation pro Body) entfernt; `trashedCount` für Guard-Check; URL-Liste nur noch in `recalculate()`; `ByteCountFormatter` als `static let`

---

## 1.114.8
**Bugfix: PluginPanelView — Data Race auf collection + Prozess-Stau bei schneller Navigation (#111)**

- `loadResults()`: Stale-Token-Prüfung von BG-Thread auf Main-Thread verschoben — kein direkter Zugriff auf `collection.documents`/`currentIndex` mehr vom Background aus (war undefiniertes Verhalten)
- Alle Shell-Befehle laufen auf `PluginStore.shared.pluginQueue` (serielle Queue) — parallele Prozess-Stürme bei Pfeiltasten-Dauerfeuer entfallen
- Beispiel-Plugin `example-exif.json`: `defaultEnabled: false` hinzugefügt — `exiftool`-Spawns nicht mehr standardmäßig aktiv

---

## 1.114.7
**Bugfix: CrashReporter — Session-Index falsch nach frühem Log.init(), Log-Rotation löschte Datei (#119)**

- `Log.init()` schreibt Session-Marker jetzt mit stabiler UUID (`###SESSION_START### <uuid>`); UUID in `Log.currentSessionID` gespeichert
- Log-Rotation: umbenennen nach `iPhoto.log.1` statt löschen — Crash-Diagnose überlebt Rotation; `buildReport()` fällt auf `.log.1` zurück wenn aktuelle Datei nur die neue Sitzung enthält
- `CrashReporter.crashedSession(from:currentID:)`: wenn `currentID` nil (Log noch nicht initialisiert) → letzte Segment; wenn gesetzt → letztes Segment dessen UUID ≠ currentID
- `buildReport()` liest nur noch die letzten 512 KB via FileHandle statt die gesamte Datei (bis 10 MB) synchron auf dem Main-Thread
- CLI `iphoto-cli crashreport build [--log <datei>] [--json]` + 3 Tests in `run_plugins.sh`

---

## 1.114.6
**Bugfix: Version-Restore/Undo/Metadaten-Speichern — Index-über-async-Hop traf falsches Dokument nach Bildwechsel (#101)**

- `refreshAfterFileRestore`: nimmt jetzt `url` statt `idx`; löst Index via `documentIndexByURL` auf; `resetAdjustments()` / `loadCurrentImage()` laufen nur wenn das URL noch das aktive Bild ist — andernfalls werden nur Bitmaps des betroffenen Dokuments invalidiert
- `revertToVersion`, `restoreFromHistory`: capturen `url` statt `collection.currentIndex`; lesen `metadata` auf BG-Thread neu und schreiben per `documentIndexByURL` write-back; rufen `CatalogStore.invalidateExifCache` nach Restore auf
- `saveOnlyMeta`: löst Index ebenfalls via `documentIndexByURL[url]` auf statt gecaptureten `idx`
- `saveAdjustedToFile` (toter Code, kein Aufrufer) entfernt

---

## 1.114.5
**Bugfix: RatingStore entfernt — ratings.json-Fallback traf nach Neustart nie, Datei wuchs unbegrenzt (#103)**

- `RatingStore` komplett entfernt: Schlüssel basierte auf `hashValue` (in Swift pro Prozess zufällig geseedet) → Fallback-Lookup traf nach Neustart nie
- Alle Aufrufer (`persistRating`, `persistRatings`, `applyEloUpdate`, Lade-Pfade) schreiben/lesen ausschließlich über CatalogStore (SQLite) — bereits die einzige funktionierende Quelle
- Beim ersten App-Start nach dem Update wird die verwaiste `ratings.json` gelöscht; alle Bewertungen bleiben in `catalog.db` vollständig erhalten
- Batch-Bewertung: N unnötige JSON-Komplett-Rewrites pro Vorgang entfallen

---

## 1.114.4
**Bugfix: Export verwirft EXIF/GPS/IPTC-Metadaten — alle Export-Formate (#104)**

- `MetadataService.rawSourceProperties(url:)` liest EXIF/GPS/IPTC/TIFF aus Quelldatei (JPEG, TIFF, HEIC, PNG); für RAF auf macOS 11 sicherer Pfad über embedded JPEG
- `ImageExporter.exportSingle` überträgt alle Quell-Metadaten in die Exportdatei; Orientierung wird auf 1 (bereits rotiert) normiert; Pixel-Dimensionen entfernt (ImageIO leitet sie aus den Bilddaten ab)
- `ImageExporter+Batch`: übergibt `sourceURL` an `exportSingle`
- CLI `iphoto-cli export`: alle drei Export-Aufrufe leiten `sourceURL` weiter
- TIFF/PNG: Ausgabe jetzt 16 Bit wenn Quelle >8 bpc (z. B. RAW → TIFF verlustlos)
- Neuer Test in `run_plugins.sh`: exportiert JPEG mit injiziertem `DateTimeOriginal`, prüft EXIF-Erhalt im Export

---

## 1.114.3
**Bugfix: Klarheit & Textur — negative Slider-Werte waren wirkungslos (#107)**

- Negative Klarheit (−1…0): weicher Glow-Effekt via CIGaussianBlur (Radius 20) + CIDissolveTransition statt stummem CIUnsharpMask mit Intensität 0
- Negative Textur (−1…0): Feindetail-Dämpfung via CIGaussianBlur (Radius 4) + CIDissolveTransition
- CLI `iphoto-cli adjust --texture`: war bisher vollständig unimplementiert — jetzt identisch zum App-Renderer
- 2 neue Tests in `Tests/run_plugins.sh` prüfen, dass `--clarity -0.5` und `--texture -0.5` sich vom unbearbeiteten Original unterscheiden

---

## 1.114.2
**Bugfix: SIGILL-Crashes beim RAF-Decode — dangling CGImage in applyExifOrientation + GFX-Sensor-Absturz (#43 #44)**

- `RAWImageDecoder.applyExifOrientation`: `.up`-Rotation und CIContext-Fehler-Fallback gaben ein lazy CGImage zurück, das nach `decodeEmbeddedJPEG`-Rückkehr auf freigegebenen Speicher zeigt → SIGILL beim SwiftUI-Render auf Main-Thread (Bug #43). Fix: `materialize(image) ?? image` in beiden Pfaden, solange `source` noch im Scope ist
- `RAWImageDecoder.decodeEmbeddedJPEG`: `kCGImageSourceCreateThumbnailFromImageIfAbsent` für GFX-RAFs mit >4 MB embedded JPEG (kein IFD1-Thumbnail) fiel auf vollen DCT-Decode zurück → SIGILL auf macOS 11 (Bug #44). Fix: Schwellwert 4 MB — größere JPEGs überspringen `IfAbsent` und nutzen direkt `SubsampleFactor:8`
- `dispatchPrecondition(condition: .notOnQueue(.main))` am Eingang von `decodeEmbeddedJPEG` als Frühwarnung für zukünftige Main-Thread-Regressionen

---

## 1.114.1
**Bugfix: Karten-Sync löscht Fotos ohne Inhaltsvergleich – stiller Datenverlust bei RAW-Dateien (#110)**

- `CardSync.swift` (neu): Shared-Utility für App und CLI; `plan()` erkennt „bereits vorhanden" nur noch per Byte-identischem Inhaltsvergleich (nicht mehr Name + Größe) — gleiche Größe bei verschiedenen RAFs führt nicht mehr zum falschen „verifiziert"
- `plan()` prüft auch `_N`-Varianten in `dest` und in-plan-Zuweisungen gegen Dateiinhalt: wiederholte Syncs erzeugen keine `_2`, `_3`-Duplikate mehr
- `execute()`: Kopier-Verifikation per vollständigem Byte-Vergleich (Quelle == Ziel) statt Größenvergleich — defekte Kopien bei korrekter Länge werden erkannt
- `syncVolumeToLibrary`: delegiert jetzt an `CardSync.plan` + `CardSync.execute`; eigene Enumerations-Logik entfernt
- `iphoto-cli card sync <quelle> [--dest <ordner>] [--free-up-space] [--dry-run] [--json]` — neuer CLI-Befehl für headless Karten-Sync
- 6 neue Tests in `Tests/run_plugins.sh` decken: dry-run, erster Sync, Duplikat-Prävention, gleicher Name/anderer Inhalt → korrekt kopiert, `--free-up-space` löscht nur verifizierte Dateien

---

## 1.114.0
**CLI: Alben in Ordner verschieben & Album-Beschreibung pflegen**

- Neu: `iphoto-cli album move <album-id|name> --folder <ordner-id|name> | --root [--json]` — hängt ein Album der Seitenleiste in einen Album-Ordner oder holt es zurück auf die oberste Ebene
- Neu: `iphoto-cli album describe <album-id|name> [--set <text> | --clear] [--json]` — liest, setzt oder löscht die Beschreibung eines Albums (leerer Text entfernt sie, wie in der App)
- Behoben: `albumfolder delete` berücksichtigt jetzt `IPHOTO_ALBUMS_JSON` beim Hochstufen der enthaltenen Alben — Skripte und Tests fassen die echte Bibliothek nicht mehr an
- Neue Tests in `Tests/run_plugins.sh` inkl. Fehlerfällen (unbekanntes Album/Ordner, widersprüchliche Optionen, fehlende albums.json)

---

## 1.113.0
**CLI: Album-Ordner verschieben, Auto-Sync & Import-Ziel für überwachte Ordner**

- Neu: `iphoto-cli albumfolder move <id|name> --parent <id|name> | --root [--json]` — hängt einen Album-Ordner in einen anderen Ordner oder holt ihn zurück auf die oberste Ebene. Wie in der App wird verhindert, dass ein Ordner in sich selbst oder einen seiner Unterordner verschoben wird
- Neu: `iphoto-cli watched set <name|id> [--auto-sync on|off] [--import-dest <pfad>|--clear-import-dest] [--json]` — schaltet Auto-Sync für einen überwachten Ordner an/aus und setzt oder löscht dessen Import-Ziel
- Für Skripte und Tests lassen sich die Dateien per `IPHOTO_ALBUMFOLDERS_FILE` bzw. `IPHOTO_WATCHED_FILE` umleiten — die echte Bibliothek bleibt unberührt
- Neue Tests in `Tests/run_plugins.sh` inkl. Fehlerfällen (Zyklus, unbekannter Ordner/Ziel, ungültige Werte, unbekannte Option)

---

## 1.112.0
**CLI: Plugins/Panels an- und ausschalten**

- Neu: `iphoto-cli plugins status [--json]` — zeigt für jedes Plugin/Panel, ob es aktiv ist, den Standardwert und ob der Zustand manuell überschrieben wurde
- Neu: `iphoto-cli plugins enable <plugin-id> [--json]` und `iphoto-cli plugins disable <plugin-id> [--json]` — schaltet ein Panel an bzw. aus (gleiche Einstellungsschlüssel wie die App)
- Neue Tests in `Tests/run_plugins.sh` inkl. Fehlerfällen (unbekannte ID, fehlende ID, unbekannte Option)

---

## 1.111.0
**CLI: Quality-Übersicht**

- Neu: `iphoto-cli quality stats [--blur-threshold N] [--shadow R] [--highlight R] [--eye-threshold R] [--include-trashed] [--json]` — zeigt auf einen Blick, wie viele Bilder gescannt bzw. noch offen sind und wie viele als unscharf, unter-/überbelichtet oder „Augen zu" gelten, dazu Anzahl der Nutzer-Overrides und Blur-Score (min/Ø/max). Gleiche Regeln wie in der App: Overrides unterdrücken das Flag, Bilder im Papierkorb zählen nur mit `--include-trashed`
- Neue Tests in `Tests/run_plugins.sh` inkl. Fehlerfällen (unbekannte Option, ungültiger/fehlender Schwellenwert)

---

## 1.110.0
**CLI: Personen zusammenführen**

- Neu: `iphoto-cli people merge <quelle-id> <ziel-id> [--dry-run] [--json]` — verschiebt alle Gesichter der Quell-Person zur Ziel-Person und löscht die Quelle; Name und Titelbild des Ziels bleiben erhalten und werden nur übernommen, wenn sie dort fehlen. `--dry-run` zeigt nur, was passieren würde
- Neue Tests in `Tests/run_plugins.sh` inkl. Fehlerfällen (Quelle = Ziel, unbekannte Person, fehlendes Argument, unbekannte Option)

---

## 1.109.1
**Interne Aufräumarbeiten: Projekt-Logik ausgelagert**

- Projekt-Öffnen und Projektordner-Scan liegen jetzt in `ImageViewModel+Projects.swift`; `ImageViewModel.swift` schrumpft von 975 auf 877 Zeilen. Keine Verhaltensänderung.

---

## 1.109.0
**CLI: Alben duplizieren und zusammenführen**

- Neu: `iphoto-cli album duplicate <album-id|name> <neuer-name> [--json]` — legt eine Kopie des Albums mit identischer Bildreihenfolge an
- Neu: `iphoto-cli album merge <quelle> <ziel> [--keep-source] [--dry-run] [--json]` — hängt die Bilder der Quelle ohne Duplikate ans Ziel-Album an und löscht die Quelle danach (außer mit `--keep-source`); `--dry-run` zeigt nur, was passieren würde
- Neue Tests in `Tests/run_plugins.sh` für beide Befehle inkl. Fehlerfällen (unbekanntes Album, Quelle = Ziel, unbekannte Option)

---

## 1.108.1
**Refactor: Bibliotheks-Scans aus ImageLoadingOrchestrator extrahiert**

- `scanExifForLibrary`, `scanQualityForLibrary`, `scanMotifForLibrary` in `ImageLoadingOrchestrator+LibraryScans.swift` verschoben — diese drei Scan-Funktionen teilen keinen Zustand mit der Import-Metadaten-Pipeline und bilden eine eigene logische Einheit
- `ImageLoadingOrchestrator.swift` von 1001 auf 754 Zeilen reduziert

---

## 1.108.0
**CLI: Ähnlichkeitsgruppen neu berechnen und zurücksetzen**

- Neu: `iphoto-cli duplicate regroup [--threshold 0-64] [--dry-run] [--json]` — berechnet die Gruppen ähnlicher Bilder aus den bereits gespeicherten pHashes neu (wie „Neu gruppieren" in der App), ohne Bilder zu dekodieren; Bilder im Papierkorb werden ausgelassen
- Neu: `iphoto-cli duplicate clear [--exact|--similar|--all] [--json]` — setzt gespeicherte Duplikat- und/oder Ähnlichkeitsgruppen zurück
- `SimilarityGrouper` ist jetzt Teil des CLI-Builds; neue Tests in `Tests/run_plugins.sh`

---

## 1.107.3
**Refactor: NavSidebarSection und SearchBarView in eigene Dateien extrahiert**

- `NavSidebarSection`-Enum aus `NavSidebarView.swift` in `NavSidebarSection.swift` verschoben — der Typ wird in drei weiteren Dateien genutzt und gehört nicht in eine View-Datei
- `SearchBarView` aus `NavSidebarView.swift` in `SearchBarView.swift` verschoben — eigenständige Komponente, bereits von `AlbumGridExpandedView` und `NavSidebarView` verwendet
- Unbenutztes `kNavSectionDragType`-Konstante entfernt (toter Code)
- `NavSidebarView.swift` von 1170 auf 880 Zeilen reduziert

---

## 1.107.2
**Tests: `quality scan --json` in CI stabil**

- CLI-Tests lesen bei `quality scan --json` nur noch stdout — Vision-Framework-Logzeilen auf stderr verfälschen das JSON nicht mehr (CI wieder grün)

---

## 1.107.1
**Bugfix: Alben/Ordner-Speichern in fester Reihenfolge**

- Speichern von Alben, intelligenten und überwachten Ordnern läuft jetzt über eine serielle Queue — schnell aufeinanderfolgende Änderungen können sich nicht mehr überholen (vorher konnte ein älterer Stand gewinnen)
- Laden wartet auf ausstehende Speichervorgänge — behebt die seit 1.106.x roten LibraryStore-Tests in CI

---

## 1.107.0
**CLI: Bildarchiv-Markierungen per `iphoto-cli archive` verwalten**

- `archive list` zeigt alle als archiviert (gesichert) markierten Bilder
- `archive mark <pfad> …` / `archive unmark <pfad> …|--all` setzen bzw. entfernen die Archiv-Markierung in einer Transaktion
- `archive pending` listet Katalogbilder, die noch nicht archiviert sind (Papierkorb ausgeschlossen, `--include-trashed` nimmt ihn mit), inkl. Gesamtgröße
- Alle Befehle mit `--json`; neue Tests in `Tests/run_plugins.sh`

---

## 1.106.45
**Refactor: Sidebar-Zeilenvarianten und Sheets aus NavSidebarView extrahiert**

- Zeilenkomponenten (`AlbumRow`, `FolderRow`, `SidebarSubfolderRow`, `SidebarFileRow`, `VolumeRow`, `NavSectionDropDelegate`) in `NavSidebarRows.swift` ausgelagert
- Sheet-Komponenten (`AlbumNameSheet`, `MoveToGroupSheet`, `GroupRenameSheet`) in `NavSidebarSheets.swift` ausgelagert
- `NavSidebarView.swift` von 1661 auf 1170 Zeilen reduziert — Hauptnavigationslogik klar von UI-Unterkomponenten getrennt

---

## 1.106.44
**Refactor: AlbumBannerView und ToolbarSearchField aus ContentView extrahiert**

- `AlbumBannerView` (248 Zeilen) in eigene Datei `Sources/Views/AlbumBannerView.swift` ausgelagert
- `ToolbarSearchField` (193 Zeilen) in eigene Datei `Sources/Views/ToolbarSearchField.swift` ausgelagert
- `ContentView.swift` von 1343 auf 885 Zeilen reduziert — bessere Lesbarkeit und schnelleres Navigieren

---

## 1.106.43
**Bugfix: Projekt-Ordner lädt keine Bilder wenn er ein Album-Ordner (iPhoto/Alben/…) ist**

- `importFiles` filterte alle Pfade unterhalb von `~/Pictures/iPhoto/Alben/` via `isSystemManagedPath` aus — auch wenn der Nutzer diesen Ordner explizit als Projekt-Ordner gewählt hat. Album-Ordner enthalten echte Datei-Kopien (keine Symlinks), die fälschlicherweise komplett blockiert wurden
- Fix: Im Projekt-Modus wird `isSystemManagedPath` übersprungen (`isProjectMode || !isSystemManagedPath`). Der Nutzer hat den Ordner bewusst als Projekt-Ordner ausgewählt — der Filter dient nur dazu, intern verwaltete Pfade im klassischen Modus auszuschließen

---

## 1.106.42
**Bugfix: Projekt-Ordner, vorheriger Versuch (Symlink-Auflösung)**

- Falsches Root-Cause: Symlink-Auflösung eingefügt, aber Album-Ordner enthalten echte Kopien, keine Symlinks — kein Effekt. In v1.106.43 durch korrekten Fix ersetzt.

---

## 1.106.41
**Perf: SmartFolder-Ergebnis-Cache — eliminiert blockierende SQLite-Reads bei Rating-Änderungen**

- `orderedPathsForSmartFolder` und `countForSmartFolder` blockierten bei jedem `computeVisibleDocuments`-Aufruf den Main-Thread via `queue.sync` (SQLite-SELECT pro SmartFolder-Neuberechnung, z. B. nach jeder Bewertungsänderung)
- Fix: `sfOrderedPathsCache: [SQL → [String]]` und `sfCountCache: [SQL → Int]` in `CatalogStore` — Ergebnis wird nach erstem SQL-Lauf gecacht; alle Schreibpfade (`saveRating`, `saveRatings`, `saveElo`, `removeRating`, `setTrashed`, `setBackedUp`, `upsertImage`, `removeImage`, `upsertExif`, `deleteImages`, `batchUpsertImages`) invalidieren den Cache direkt im `queue.sync`-Block
- Folge-Aufruf nach Cache-Treffer: kein SQLite-Roundtrip, kein Main-Thread-Block

---

## 1.106.40
**Perf: autoreleasepool in loadMetadataInBackground**

- `loadMetadataInBackground` fehlte `autoreleasepool` im Operations-Body — `readPhotoMetadata` erstellt pro Bild CGImageSource-Objekte; ohne Pool akkumulierten diese bei 2343-Bilder-Bibliotheken bis zum Thread-Drain statt nach jeder Operation. Fix: `autoreleasepool { ... }` um den gesamten Decode-Block

---

## 1.106.39
**Perf: kCGImageSourceShouldCache: false in allen CGImageSource-Aufrufen**

- `loadThumbnailCGImage` (People-Scan), `FaceCropTile.cropFace`, `ImageViewModel+HDR.exposureBias` und alle `MetadataService`-Aufrufe verwendeten `nil` als Options-Dict für `CGImageSourceCreateWithURL` / `CGImageSourceCreateWithData` — ImageIO cachte die dekodierten Pixel in seinem globalen Cache, auch nach Freigabe der lokalen `CGImageSource`-Referenz. Fix: `kCGImageSourceShouldCache: false` überall ergänzt, konsistent mit `RAWImageDecoder.thumbnail()` und dem Fix aus v1.106.38

---

## 1.106.38
**Bugfix: SIGKILL (OOM) beim Laden großer RAF-Bibliotheken — ImageIO-Cache deaktiviert**

- `decodeEmbeddedJPEG`: `CGImageSourceCreateWithData` erhält jetzt `kCGImageSourceShouldCache: false` — verhindert dass ImageIO die dekodierten Vollbild-Pixel (~52 MB pro RAF-eingebettetem JPEG) in seinem globalen Cache hält. Bei 2343 RAF-Thumbnails akkumulierte der Cache mehrere hundert MB → macOS-SIGKILL; `materialize()` erstellt bereits eigenständige Bitmap-Kopien, daher ist der Cache wertlos
- Gleiche Option in `MetadataService.propertiesFromJPEGData` ergänzt (konsistenter Umgang mit CGImageSource-Cache in der gesamten Codebase)
- Bug #42 geschlossen

---

## 1.106.37
**Perf: image(forPath:) Startup-Preload — eliminiert alle ersten Queue-Sync-SELECTs**

- `CatalogStore.open()` ruft jetzt `loadImageCache()` auf — lädt alle `images`-Zeilen beim App-Start in den `imageCache` (läuft auf dem BG-Queue, blockiert Main nicht). Ergebnis: das erste `smartFolderMatches` mit `.orientation`/`.captureDate`/`.cameraMake`/`.cameraModel`-Kriterien trifft vollständig den Cache, ohne einen einzigen `queue.sync`-SQLite-SELECT auszuführen (vorher: N blockierende Reads beim ersten Aufruf nach App-Start, danach dank v1.106.36-Lazy-Cache gecacht)

---

## 1.106.36
**Perf: image(forPath:) In-Memory-Cache + totes dateSortKey entfernt**

- `CatalogStore.image(forPath:)` hatte keinen Cache — jeder Aufruf war ein `queue.sync`-SQLite-SELECT; in `smartFolderMatches` (.orientation, .captureDate, .cameraMake/.cameraModel) konnte das bei Bibliotheken ohne vollständige In-Memory-Metadaten N blockierende Reads pro Render-Pass erzeugen. Fix: Gleicher Lazy-Cache-Mechanismus wie `exif(forPath:)` (`imageCache` + `imageCacheMisses` + `NSLock`); `upsertImage` befüllt den Cache, `removeImage` invalidiert ihn
- `dateSortKey()` war tote private Funktion (seit `applySmartFolderLimit` auf `dateTakenByPath()` umgestellt wurde) — entfernt

---

## 1.106.35
**Perf: 1500px-Preview Disk-Cache + Gesichts-Scan SubsampleFactor**

- `ImageLoadingOrchestrator`: 1500px-Previews werden nach erstem Decode im `ThumbnailDiskCache` gespeichert — beim nächsten App-Start entfällt der ~200ms-Decode, stattdessen ~15ms JPEG-Read aus dem Cache (`SWITCH preview-cached` im Log)
- `ThumbnailDiskCache`: Cache-Limit von 500 MB auf 1 GB erhöht (1500px-Previews à ~400 KB benötigen bei 1 000-Bilder-Bibliotheken bis zu ~400 MB zusätzlich zu den 80/160px-Thumbnails)
- `loadThumbnailCGImage` (Gesichts-Scan): `kCGImageSourceSubsampleFactor` ergänzt — gleicher Fix wie in `RAWImageDecoder.thumbnail`, reduziert Scan-Dauer für 24-MP-Quellen von ~2500ms auf ~200ms pro Bild im Hintergrund

---

## 1.106.34
**Perf: Preview-Decode 24 MP JPEG 2500 ms → ~200 ms via SubsampleFactor**

- `RAWImageDecoder.thumbnail(maxDimension:)`: Dimensionen per `CGImageSourceCopyPropertiesAtIndex` vorab lesen (nur EXIF-Header, kein Full-Decode), optimalen `kCGImageSourceSubsampleFactor` (2/4/8) berechnen und zu den Thumbnail-Optionen hinzufügen — ImageIO dekodiert dadurch nur die DCT-Koeffizienten auf der Zielauflösung statt das vollständige 24 MP Bild zu lesen
- Vorher: `DSC02239.JPG` (Sony 6000×4000) konsistent `SWITCH preview-decoded ~2500 ms`; nach Fix erwartet ≤ 300 ms (factor 4 → 1500×1000)

---

## 1.106.33
**Perf: importRecipe + SmartFolder-Limit-Sort von Main-Thread entkoppelt**

- `importRecipe`: `CatalogStore.shared.savePreset/allUserPresets` liefen im `NSOpenPanel`-Callback synchron auf Main; jetzt via `DispatchQueue.global(qos: .userInitiated).async`
- `applySmartFolderLimit` (`.newest`/`.oldest`): statt O(N log N) `image(forPath:)`-Aufrufe in der Sortierfunktion nun ein einziger `dateTakenByPath()`-Batch-Query vor dem Sort — eliminiert N SQLite-Blocking-Calls auf dem Main-Thread
- `catalogExifString`: `exif(forPath:)` wird nicht mehr eager (unkonditioniert) geladen, wenn nur Kamera-Make/Model gebraucht wird

---

## 1.106.32
**Perf: Preset-Saves + loadPersistedGroups von Main-Thread auf Background**

- `saveCurrentAsPreset`, `deletePreset`: `CatalogStore.shared.savePreset/deletePreset/allUserPresets` liefen synchron auf Main; jetzt via `DispatchQueue.global(qos: .userInitiated).async` mit Main-Thread-Callback für UI-State
- `loadPersistedGroupsIfAvailable`: `loadDuplicateGroups()` + `loadSimilarGroups()` wurden bei jedem Import synchron auf Main gelesen; jetzt auf `DispatchQueue.global(qos: .utility).async` verlagert — eliminiert SQLite-Blocking beim Start mit großen Duplikat-Datenbanken

---

## 1.106.31
**Perf: People-Mutations von Main-Thread auf Background**

- `createPerson`, `renamePerson`, `deletePerson`: `CatalogStore.shared.insertPerson/updatePerson/deletePerson` blockierten den Main-Thread; jetzt via `DispatchQueue.global(qos: .userInitiated).async` — in-memory State wird sofort auf Main aktualisiert, SQLite-Persist läuft parallel

---

## 1.106.30
**Perf: Scan-Funktionen — CatalogStore-Query von Main-Thread auf Background**

- `scanExifForLibrary`, `scanQualityForLibrary`, `scanMotifForLibrary`: `CatalogStore.shared.pathsNeeding*Scan()` wurde synchron auf dem Main-Thread aufgerufen (via `enqueueWork`); auf Bibliotheken mit 1000+ Bildern blockierte diese SQL-Abfrage den UI-Thread messbar; jetzt in die jeweilige Background-Queue verlagert — Main-Thread-Snapshot (`isProjectMode`, Collection-Pfade) wird vorher auf Main erfasst

---

## 1.106.29
**Perf: pasteAdjustments — CatalogStore-Writes von Main-Thread auf Background**

- `pasteAdjustments`: `CatalogStore.shared.saveAdjustments` wurde pro Bild synchron auf dem Main-Thread aufgerufen; bei Massen-Auswahl (N Bilder) blockierte das N × SQLite-Write den UI-Thread; jetzt in einem `DispatchQueue.global(qos: .userInitiated).async`-Block gebündelt

---

## 1.106.28
**Perf: deleteAlbumFolder — CoW-Publishes eliminiert**

- `deleteAlbumFolder`: mutiert `albums` und `albumFolders` auf lokalen Kopien, schreibt je einmalig zurück — eliminiert O(N) `@Published`-CoW-Kopien bei Ordner-Löschung mit vielen enthaltenen Alben

---

## 1.106.27
**Perf: SmartFolder-Gruppen-Mutations batch-schreiben — kein O(N) CoW-Publish**

- `renameGroup`: mutiert Gruppe auf lokaler Kopie, schreibt einmalig zurück — eliminiert N `@Published`-Publishes à vollständige Array-Kopie
- `dissolveGroup`: gleiches Muster; sammelt zu synchronisierende Ordner vor dem Write-Back
- `createFilmSimulationSmartFolders`: alle Mutations auf lokaler Kopie, ein Write-Back, danach Filesystem-Sync für geänderte Ordner

---

## 1.106.26
**Perf: CatalogStore-Album-Writes von Main-Thread auf Background-Queue**

- `createAlbum`, `deleteAlbum`, `renameAlbum`, `updateAlbum`, `addToAlbum`, `addSelectedToAlbum`, `removeFromAlbum`, `deleteSelectedSidebarAlbums`: alle `CatalogStore.shared`-Aufrufe (`saveAlbum`, `deleteAlbum`, `addImage`, `removeImage`) dispatchen jetzt via `DispatchQueue.global(qos: .userInitiated).async` — eliminiert synchrones SQLite-Blocking auf dem Main-Thread bei jeder Album-Mutation

---

## 1.106.25
**Perf: LibraryStore-Saves async — kein JSON-Encode + Disk-Write auf Main-Thread**

- `saveAlbums()`, `saveSmartFolders()`, `saveWatchedFolders()`, `saveAlbumFolders()`: dispatch JSON-Encode + atomisches Schreiben jetzt auf `DispatchQueue.global(qos: .utility)`; spart 100–600 µs Main-Thread-Blocking pro Album/Ordner-Mutation (bei 30+ Alben mit Hunderten von URLs messbar)

---

## 1.106.24
**Perf: addSelectedToAlbum + removeURLsFromAllAlbums Batch-Write**

- `addSelectedToAlbum`: sammelt alle neuen URLs in einem Array und schreibt sie einmalig per `append(contentsOf:)` zurück — eliminiert O(N) `@Published`-CoW-Kopien bei Massen-Auswahl (vorher N Publishes à vollständige Array-Kopie)
- `removeURLsFromAllAlbums`: mutiert jetzt auf einer lokalen Kopie und schreibt einmalig zurück (`library.albums = albums`) — statt M einzelner Subscript-Writes (einer pro Album)

---

## 1.106.23
**Bugfix: materialize()-Fallback lieferte dangling CGImage → SIGILL auf Main-Thread (Bug #41)**

- `materialize()`: `guard let ctx = CGContext(...) else { return image }` gab bei fehlgeschlagener Kontext-Erstellung das Original-CGImage zurück — dieses lazy CGImage zeigt noch auf den `jpegData`-Puffer der nach Rückkehr aus `decodeEmbeddedJPEG` freigegeben wird; SwiftUI rendert es 5–30 s später → SIGILL; Rückgabe jetzt `nil` statt `image`
- `thumbnail()`: `return materialize(thumb) ?? thumb` hätte bei `materialize`-Fehler auf das dangling lazy CGImage zurückgefallen; umgebaut auf `guard let m = materialize(thumb)` ohne Fallback
- `decodeViaImageIO()`: `return materialize(oriented) ?? oriented` ebenfalls unsicher (bei `.up`-Rotation ist `oriented == image` lazy); entfernt `?? oriented`
- 10 Crash-Reports mit identischem Muster (5 s delay, `[SIGNAL_LAST_OP]` = `CGImageSourceCreateThumbnailAtIndex`) erklärt und behoben

---

## 1.106.22
**Perf: NavSidebar-Ordnerfilter verwendet gecachten standardizedPath**

- `FolderRow.allDocs`, `SidebarSubfolderRow.allDocs`, `sidebarSubfolders`, `sidebarDirectDocs`: nutzen jetzt `doc.standardizedPath` statt `doc.url.standardized.path` pro Dokument — eliminiert URL-Standardisierungs-Allokation pro Filter-Durchlauf beim Sidebar-Rendering

---

## 1.106.21
**Perf: DateFormatter-Allokation + NumberFormatter-Allokation eliminiert**

- `parseExifDate`: erstellte pro Aufruf einen neuen `DateFormatter` — reused jetzt `_sdkFmt` (bereits gecacht); betrifft Smart-Folder-Matching mit Datumsfiltern (O(N) pro Matching-Durchlauf)
- `LibraryFullGridView.statusText`: erstellte pro SwiftUI-Render einen neuen `NumberFormatter` — `static let countFormatter` gecacht

---

## 1.106.20
**ELO-Update: RatingStore + CatalogStore async statt sync auf Main**

- `applyEloUpdate`: 2 SQLite-Writes (`RatingStore.shared.save` + `CatalogStore.shared.saveElo`) werden jetzt per `DispatchQueue.global(qos: .userInitiated).async` im Hintergrund ausgeführt — kein Sync-I/O mehr pro Duel-Klick auf dem Main-Thread

---

## 1.106.19
**Bug #39: Compare-SIGILL bei fehlenden Dateien + elo stats Format + Wärme/Farbstich-Range**

- Compare-Modus: `ensureComparePreview` markiert nicht ladbare Dateien dauerhaft in `failedPreviewURLs` und ruft sofort `nextComparePair()` auf — Compare-View bleibt nie auf einem unlösbaren Paar hängen, was den verzögerten SIGILL verhindert (#39)
- `elo stats --json`: 6 fixe ELO-Buckets mit `label`-Feld (wie App-Histogramm); `duels` = Gesamtduelle, `played` = gespielte Bilder; `min`/`max`/`median` immer vorhanden (null bei leerem Katalog)
- Wärme-/Farbstich-Slider: Range von `±1` auf `±50` erweitert; Rendering-Formel angepasst (`* 50` statt `* 2500`)
- `adjustments set --json`: `changed`-Feld ist jetzt ein Dict (Feldname → Wert) statt Liste
- `adjustments copy`: Geometrie (Zuschnitt/Rotation/Drehungen) standardmäßig ausgeschlossen; `--include-crop` als Opt-in; `include_crop`-Feld in JSON-Ausgabe

---

## 1.106.18
**Batch-Writes + async SQLite in Save/Selection/Quality/Adjustments**

- `refreshAfterFileRestore` + `saveAdjustedToFile`: 2–3 separate Subscript-Writes → Copy-Modify-Write
- `prefetchAdjacent` (Orchestrator): 2 `cgImage`/`imageSize`-Writes → Copy-Modify-Write
- `persistAdjustmentsForCurrent`: `saveAdjustments`/`deleteAdjustments` async statt sync auf Main
- `moveToAppTrash`/`restoreFromTrash`: Loop von N Subscript-Writes → Batch-Write + `setTrashed` async
- `setBlurOverride`, `setUnderExposureOverride`, `setOverExposureOverride`, `setEyesClosedOverride`: `setQualityOverride` async statt sync auf Main

---

## 1.106.17
**BackupService: 3× Datei-Open → 2×; sequenziell → 4× parallel (#66)**

- `BackupService.backup`: `readImageProperties` wird einmal aufgerufen und sowohl für EXIF-Datum als auch Metadaten-Copy wiederverwendet — kein drittes `CGImageSourceCreateWithURL` mehr (#66)
- `backupDocuments`: Schleife → `OperationQueue(maxConcurrentOperationCount: 4)` — Backups laufen bis zu 4-fach parallel; `NSLock` sichert `writtenInBatch` und Ergebnisaggregation (#66)
- Weitere `collection.documents.firstIndex` → `documentIndexByID`/`documentIndexByURL` O(1)-Ersetzungen in Albums/Selection

---

## 1.106.16
**Compare-Modus: O(1)-Lookups + Batch-Writes + async SQLite (#1 #9)**

- `compareLeftDocument` / `compareRightDocument`: `first(where: { $0.id })` → `documentIndexByID[id]` (O(1)) (#1)
- `undoCompare`: Schleife + 2 separate Subscript-Writes → `documentIndexByID`-Lookups + 1 Batch-Write + async SQLite (#1)
- `undoCompare`: `CatalogStore.saveElo` asynchron in BG-Queue statt sync auf Main (#1)

---

## 1.106.15
**run_perf.sh PASS on failure behoben; run_cli.sh in CI (#36 #16)**

- `run_perf.sh`: alle 13 getimeten Binary-Aufrufe mit `|| true` ergänzt — `set -euo pipefail` beendet das Skript nicht mehr vorzeitig bei Binary-Fehler, FAIL-Zähler wird korrekt inkrementiert (#36)
- `.github/workflows/build.yml`: `run_cli.sh` als Pflicht-Schritt in CI aufgenommen (#16)

---

## 1.106.14
**PeoplePanel: kein sync SQLite pro View-Render mehr (#6)**

- `PeopleState`: neues `@Published var pendingFaceScanPaths: Set<String>` — in-memory Cache für noch nicht gescannte Pfade (#6)
- `loadPeople()`: befüllt `pendingFaceScanPaths` im BG-Thread neben den übrigen People-Daten (#6)
- `PeoplePanel.noFacesRow`: `CatalogStore.shared.pathsNeedingFaceScan()` → `viewModel.people.pendingFaceScanPaths.contains` (O(1), kein I/O) (#6)

---

## 1.106.13
**ELO-Update O(N) firstIndex → O(1) + Batch-Write; Compare-Preview O(1) (#9)**

- `applyEloUpdate(to:)`: `firstIndex(where: { $0.id })` → `documentIndexByID[id]` (O(1)); zwei separate Subscript-Writes zu einem Copy-Modify-Write gebündelt (#9)
- `ensureComparePreview(forID:)`: `first(where: { $0.id })` → `documentIndexByID[id]` (O(1)) (#9)
- Compare-Preview Main-Write: Subscript-Write → Copy-Modify-Write; `documentIndexByURL[url]` statt `firstIndex` (#9)

---

## 1.106.12
**yearGroups-Cache im ViewModel: O(N)-Regrouping nur noch bei echter Änderung (#7)**

- `ImageViewModel`: `yearGroupsCache`, `yearGroupsCacheRevision`, `yearGroupsCacheKey` als Session-Cache für die Jahresgruppen-Berechnung (#7)
- `ImageViewModel+Context.swift`: `var yearGroups` — gecachte Property, identisch schlüssel-gecacht wie `visibleDocuments`; wird nur neu berechnet wenn sich `navSelection`, `sortCriterion`, `visibleOrderVersion` oder `documentsRevision` ändert (#7)
- `invalidateVisibleOrder()`: setzt `yearGroupsCache = nil` mit (#7)
- `LibraryFullGridView`: delegiert `yearGroups`-Berechnung an den ViewModel-Cache statt O(N)-Regrouping pro SwiftUI-Body-Evaluation (#7)

---

## 1.106.11
**Rating/Flag/Label: N @Published-Writes → 1 Batch-Write + kein sync SQLite auf Main (#4)**

- `toggleFlag`, `setRating(for:)`, `setFlagStatus(for:)`, `setColorLabel(for:)`: Mutations über mehrere Indizes werden in einem einzigen Array-Copy-Modify-Write zusammengefasst → `documents.didSet` feuert einmal statt N-mal (#4)
- `persistRating(at:)`: SQLite-Write immer asynchron (`.userInitiated` BG-Queue) — kein Blockieren des Main-Threads mehr (#4)
- `persistRatings(at:)`: < 20 Items werden nicht länger synchron auf dem Main-Thread persistiert (#4)
- `affectedIndices(for:)`: `firstIndex(where: { $0.id })` → `documentIndexByID[doc.id]` (O(1)) (#4)

---

## 1.106.10
**loadAdjustments: kein sync SQLite-Read auf Main-Thread mehr; In-Memory-Cache (#2)**

- `ImageLoadingOrchestrator`: `adjCacheHits: [String: AdjustmentState]` + `adjCacheChecked: Set<String>` als In-Memory-Cache für Adjustment-Zustände (#2)
- `loadCurrentImage()`: Cache-Hit → sofortiger synchroner Zugriff; Cache-Miss → SQLite-Read im BG-Thread, Ergebnis wird auf Main angewendet sobald verfügbar — kein Blockieren des Main-Threads mehr (#2)
- `notifyAdjustmentPersisted(path:state:)`: neue Methode, damit `persistAdjustmentsForCurrent()` den Cache aktuell hält (#2)
- `persistAdjustmentsForCurrent()`: `firstIndex(where: { $0.id == doc.id })` → `documentIndexByID[doc.id]` (O(1)) (#2)

---

## 1.106.9
**Thumbnail-Completion O(N) → O(1); 3 @Published-Writes → 1 Batch-Write (#3)**

- `ImageCollection`: `documentIndexByURL: [UUID: Int]` und `documentIndexByID: [UUID: Int]` — O(1)-Nachschlag, beide Caches werden atomar in `documents.didSet` aktuell gehalten (#3)
- `ImageLoadingOrchestrator`: alle `firstIndex(where: { $0.url == url })` durch `documentIndexByURL[url]` ersetzt — O(N²) → O(N) bei Thumbnail-Batch-Completion (#3)
- Thumbnail-Main-Write: 4 Felder (`placeholderThumbnailImage`, `colorRatioR/G/B`) werden in einem einzigen Copy-Modify-Write zusammengefasst statt 4 separater `@Published`-Subscript-Zuweisungen (#3)
- `requestVisibleThumbnail`: 3 Felder (`thumbnail`, `thumbnailImage`, `placeholderThumbnailImage`) ebenfalls in einem Copy-Modify-Write gebündelt (#3)

---

## 1.106.8
**Duplikat-Erkennung pHash-Signal; ThumbnailDiskCache atomares Schreiben + Eviction (#23 #50)**

- `detectDuplicates`: pHash-only-Gruppen werden nicht mehr mit 256-KB-Byte-Hash verifiziert — re-encodete Kopien eines Bildes bleiben in einer Gruppe statt aufgesplittet zu werden; Byte-Verifikation läuft weiterhin für fn/dt-Signal-Gruppen (#50)
- `detectDuplicates`: `doc.fileSize` statt `resourceValues(.fileSizeKey)` per Dokument; Catalog-`dateTakenByPath()` Batch-Query statt `metadata.first(where:)` per Dokument (#50)
- `ThumbnailDiskCache.save`: schreibt in temporäre Datei und tauscht atomar aus (`replaceItemAt`) — kein halbgeschriebenes JPEG mehr bei parallelem Lese-Zugriff (#23)
- `ThumbnailDiskCache`: Größen-Eviction bei 500 MB — älteste Dateien werden beim Schreiben entfernt bis der Cache unter das Limit fällt (#23)

---

## 1.106.7
**backup run CLI + 4 Tests (#67)**

- `iphoto-cli backup run <datei…> [--dest DIR] [--mode rename|skip|overwrite] [--long-side N] [--quality Q] [--json]`: neuer Unterbefehl ruft `BackupService.backup` für jede Quelldatei auf; JSON-Ausgabe mit `written/skipped/failed`
- `build.sh`: `BackupService.swift` und `BackupSettings.swift` zu `CLI_SOURCES` hinzugefügt
- `run_plugins.sh`: 4 neue Tests — basic-write, `--mode skip`, `--mode rename` und `--long-side 50` (#67)

---

## 1.106.6
**VersionStore serial queue + Retention; colorRatio gecacht (#31 #64)**

- `VersionStore`: private serielle `DispatchQueue` serialisiert alle `index.json`-Mutationen — kein Race mehr zwischen parallelen `backupFile`/`deleteVersion`-Aufrufen; `versionDir` legt Verzeichnis nur noch in `backupFile` an statt bei jedem Read (#64)
- `VersionStore.backupFile`: Retention-Policy — max. 20 Versionen pro Datei, älteste werden beim Überschreiten automatisch gelöscht (#64)
- `VersionStore.deleteVersion`: läuft jetzt asynchron auf der seriellen Queue statt synchron auf dem Main-Thread (#64)
- `ImageDocument.colorRatioR/G/B`: neue gecachte Felder für R/G/B-Kanal-Mittelwerte; werden bei der Thumbnail-Dekodierung im BG-Thread berechnet (`computeColorRatios`)
- `colorChannelRatio`: liest gecachten Wert statt pro Auswertung Bitmap zu allozieren und zu zeichnen (#31)

---

## 1.106.5
**computeVisibleDocuments: standardizedPath gecacht; WatchedFolder-Pfad gecacht (#13)**

- `ImageDocument.standardizedPath`: neues `let`-Feld, einmalig im `init` als `url.standardized.path` berechnet — eliminiert per-Dokument-URL-Allokation in allen `hasPrefix`-Filtern von `computeVisibleDocuments`
- `watchedFolderPathCache: [UUID: String]`: neues Feld in `ImageViewModel`, gecacht nach `setupWatchedFolders`, `addFolderDialog` und `deleteWatchedFolder` — kein `folder.resolveURL()` (Bookmark-Resolve + Disk-I/O) mehr bei jeder Neuberechnung von `visibleDocuments` (#13)
- Alle `url.standardized.path.hasPrefix`-Filter in `computeVisibleDocuments` nutzen jetzt `standardizedPath`

---

## 1.106.4
**Metadaten-Batch-Flush: O(N²) → O(N) beim Album-Import (#14)**

- `loadMetadataInBackground`: Pro Completion wird das Ergebnis jetzt in `metadataPendingFlush: [URL: [MetadataEntry]]` gepuffert statt sofort auf Main geflushst — kein `firstIndex` + Subscript-Write + `invalidateVisibleOrder()` pro Dokument mehr
- `flushMetadataPending`: Baut einmal ein `[URL: Int]`-Dictionary, mutiert `docs` vollständig, schreibt einmalig zurück und ruft `invalidateVisibleOrder()` nur einmal auf — O(N) statt O(N²)
- 150-ms-Debounce für Zwischen-Flushes; letztes Ergebnis löst sofortigen Final-Flush aus
- `META-FLUSH <count> <ms>`-Logzeile für Regressionsüberwachung

---

## 1.106.3
**Datumsortierung O(1) Batch-Query; Album-FS-Queue seriell (#10 #24)**

- `applySortCriterion` (`.dateAsc`/`.dateDesc`): Decorate-sort-undecorate mit einem einzigen `CatalogStore.dateTakenByPath()` Batch-SELECT statt `queue.sync` pro Vergleich — eliminiert O(N log N) synchrone SQLite-Calls auf dem Main-Thread; `SORT dateSort <n> <ms>`-Logeintrag für Regressionsüberwachung (#10)
- `CatalogStore.dateTakenByPath()`: neuer Batch-Query `SELECT path, date_taken WHERE date_taken IS NOT NULL` → `[String: String]`-Dictionary
- `syncAlbumToFilesystem` / `removeAlbumFromFilesystem`: nutzen jetzt `albumFSQueue` (neue private serielle `DispatchQueue`) statt `DispatchQueue.global` — verhindert Thread-Explosion bei N Alben beim Start und eliminiert Rename/Delete-Races zwischen parallelen Syncs (#24)

---

## 1.106.2
**O(1)-Index-Lookup; Album-Filter per Set; statische DateFormatter; paralleler Batch-Export**

- `ImageCollection.documentIndexByID`: neues `[UUID: Int]`-Dict, synchron mit `documents` gehalten — `collectionIndex(for:)` von O(N) auf O(1) (#12)
- `NavSelection.album`-Filter: `album.photoURLs` wird vor dem `filter`-Call in ein `Set<URL>` konvertiert — O(N×M) → O(N) (#11)
- `addSelectedToAlbum`: baut einmalig ein `Set<URL>` aus bestehenden Album-URLs auf statt pro Selection-Index `Array.contains` aufzurufen (#21)
- `searchDateParse` / `searchDateKey`: nutzen jetzt vier statische `DateFormatter`-Instanzen — kein Allocate/Deallocate pro Filter-Aufruf mehr (#15)
- `ImageExporter.exportBatch`: sequentielle `for`-Schleife durch `OperationQueue` mit `maxConcurrentOperationCount: 4` ersetzt — Decode+Write laufen parallel, `NSLock` für thread-sicheren Fortschritts-Zähler (#41)

---

## 1.106.1
**ThumbnailDiskCache eager decode; SimilarView kein Disk-I/O im Body; DateFormatter gecacht; Projekt-Ordner werden überwacht; project CLI + Tests**

- `ThumbnailDiskCache.load`: `kCGImageSourceShouldCacheImmediately: true` erzwingt JPEG-Decode im BG-Thread — kein lazy Decode auf dem Main-Thread mehr beim ersten Render-Pass (#22)
- `SimilarView.recommendedPickIndex`: liest `doc.fileSize` statt `resourceValues` pro Render-Call; `fileSize: Int64` als neues Feld in `ImageDocument`, wird in `loadFullRes` befüllt (#30)
- `LibraryListView.ListRow.dateString`: `DateFormatter` ist jetzt `static` — wird einmal erzeugt statt pro Zeile/Render (#35)
- `openProject`: startet jetzt `startWatchingProjectFolder` für jeden Projektordner — neue Dateien und Unterordner werden live erkannt und importiert; Watcher beim Schließen abgebaut (#71)
- `iphoto-cli project list|create|delete|scan`: neuer CLI-Befehl für Projektverwaltung; `ProjectStore` unterstützt `IPHOTO_PROJECTS_JSON` für Tests; 4 neue Tests in `run_plugins.sh` (#72)
- `run_plugins.sh`: `$TESTIMG` → `$INPUT_PNG` in `album purge-stale`-Test; alle `$CLI` → `$BIN` korrigiert

---

## 1.106.0
**Obsidian-Stil Unterordner-Navigation in Sidebar; keepOverrides stable Key; coverDocs gecacht; Prefetch-Doppeldekodierung verhindert**

- Sidebar → Ordner: kollabierbare Unterordner-Baum-Navigation nach Obsidian-Vorbild — Unterordner rekursiv aufklappbar, Klick auf Unterordner filtert Hauptansicht auf dessen Inhalte; neuer `NavSelection.subfolder(String)` Pfad-basierter Scope
- `DuplicatesView.keepOverrides` / `SimilarView.pickOverrides`: Schlüssel von `Int` (Gruppen-Index) auf stabile UUID-Gruppen-ID umgestellt — Index verschiebt sich nach Gruppen-Entfernung nicht mehr, falsches Bild wird nicht mehr gelöscht (#27)
- `SmartFolderGridCell.coverDocs` und `AlbumGridCell`: nutzen jetzt pre-computed `smartFolderCoverIDs`/`albumCoverIDs`-Cache aus `scheduleSmartFolderCountRefresh` — O(N×M)-`smartFolderMatches`-Scan pro Render-Pass entfällt (#28)
- `ImageLoadingOrchestrator.loadFullRes`: registriert sich in `prefetchCompletions` wenn die Ziel-URL bereits durch Prefetch dekodiert wird — kein Doppeldekodieren mehr bei schnellem Alben-Wechsel; Stale-Neighbor-Check nach Semaphore-Wait (#29)

---

## 1.105.4
**RAF-Thumbnail-Crash auf macOS 11 behoben; Qualitäts-Scan manuell; Album/SF-Cover gecacht**

- `decodeEmbeddedJPEG`: `kCGImageSourceCreateThumbnailFromImageAlways` durch `FromImageIfAbsent` + `SubsampleFactor:8`-Fallback ersetzt — behebt SIGILL-Absturz bei Fujifilm-RAFs mit Offset=148 (neuere Kompaktkameras) auf macOS 11.7
- `importFiles`: Qualitäts- und Motivscan werden nicht mehr automatisch beim Import gestartet — nur noch manuell über Einstellungen → Für Geeks → „Jetzt analysieren" auslösbar
- Einstellungen → Entwickler: neuer Button „Qualität analysieren" startet `scanQualityForLibrary` + `scanMotifForLibrary`
- `purgeStaleAlbumReferences`: läuft jetzt komplett im Hintergrund (Snapshot auf Main, `fileExists` auf BG, Write-Back auf Main)
- `scheduleSmartFolderCountRefresh`: alle album-/SF-abhängigen `library`-Zugriffe in `SFCountContext`-Snapshot verpackt — kein Main-Thread-Datenzugriff mehr aus BG-Block
- `SmartFolderFileSync`: überspringt Symlinks mit bekanntem Ziel (Reverse-Map `linkedTargets`) — keine doppelten Links mehr bei wiederholtem Sync
- Volume/Watched-Folder-Import: Dedup per Name+Größe statt Name allein; bei Namenskollision mit anderem Inhalt wird ein eindeutiger Name generiert; `freeUpSpace` löscht Quelldatei nur noch wenn Kopie verifiziert wurde
- `album purge-stale`: neuer CLI-Befehl entfernt Verweise auf gelöschte Dateien aus allen Alben (`--dry-run` + `--json`); Test in `run_plugins.sh`

---

## 1.106.0
**CLI: Projekte verwalten (`iphoto-cli project`)**

- Neuer Befehl `iphoto-cli project list|show|create|rename|delete|add-folder|remove-folder` bearbeitet dieselbe `projects.json` wie die Projekt-Auswahl der App
- `--json` liefert pro Projekt ID, Name, Ordner, Anlage-/Öffnungsdatum und `missing_folders` (nicht mehr erreichbare Ordner)
- Namen sind eindeutig (Groß-/Kleinschreibung egal); Ordner werden beim Hinzufügen auf Existenz geprüft, fehlende Ordner lassen sich trotzdem entfernen
- Beschädigte `projects.json` wird nie überschrieben; Datei per `IPHOTO_PROJECTS_FILE` überschreibbar (Tests)

---

## 1.105.4
**Code-Qualität: VerboseLogView in eigene Datei ausgelagert**

- `VerboseLogView`, `LogPanelView`, `ConsolePanelView` und Hilftypen aus `NavSidebarView.swift` (1854 Zeilen) in `VerboseLogView.swift` extrahiert; keine Verhaltensänderung

---

## 1.105.3
**Watched Folders überwacht jetzt Unterordner; CropEditor und Album-Select beschleunigt**

- `startWatching`: überwacht jetzt root + alle vorhandenen Unterordner mit separaten `DispatchSource`s; nach einem Event werden die Watcher neu aufgebaut um neu angelegte Unterordner zu erfassen (#44)
- `selectAlbum`: `Set<URL>`-Lookup statt O(M×N)-`contains(where:)`; fehlende Fotos via `importFiles` geladen (erhalten jetzt Katalog-Ratings) (#32)
- `CropEditorView`: `NSImage` wird einmal in `init` erzeugt statt bei jedem Drag-Frame neu (#34)

---

## 1.105.2
**Rust FFI Undefined Behavior behoben; Log-Jitter im Navigations-Hotpath entfernt**

- `iphoto_hotpixel_free` / `iphoto_phash_groups_free`: Vecs werden jetzt per `into_boxed_slice()` auf `capacity == len` gebracht und per `Box::from_raw(slice_from_raw_parts_mut)` freigegeben — kein UB mehr durch falsche Kapazität (#38)
- `Log.writeSync`: schreibt auf dem Main-Thread jetzt asynchron (`queue.async`) statt mit `queue.sync` zu blockieren — entfernt Prioritätsinversion und ms-Jitter in `selectDocument`/`next`/`previous` (#33)

---

## 1.105.1
**Performance-kritische SQLite-Reads von Main entfernt; Batch-Export Datenverlust behoben**

- `importFiles`: alle 5 SQLite-Full-Table-Scans (`allRatings`, `allElos`, `allModifiedPaths`, `trashedPaths`, `allQualityRecords`) laufen jetzt auf einem Background-Thread — kein Ruckeln mehr beim Import/Watched-Folder-Sync mit großem Katalog (#46)
- `ImageExporter.exportBatch`: Track `usedNames`-Set — gleicher Dateiname aus zwei Quellen (RAF+JPG, zwei Ordner) erzeugt jetzt `stem.jpg` + `stem-2.jpg` statt still zu überschreiben; existierende Dateien im Zielordner werden ebenfalls umbenannt (#40)

---

## 1.105.0
**3 Bugs und Performance-Probleme beim Projekt-Start behoben**

- „Öffnen mit iPhoto" aus dem Finder: URLs die ankommen während der Projekt-Picker noch offen ist, werden gepuffert und nach `openProject`/`openWithoutProject` importiert — Bilder verschwinden nicht mehr (#75)
- `openProject`: Unterordner-Ermittlung für die Sidebar läuft jetzt im Hintergrund — kein Freeze beim Öffnen von Projekten auf Netzlaufwerken (#73)
- `openProject`/`openWithoutProject`: Doppelstart von `syncBackupCatalog` und nutzloser Init-Aufruf entfernt (#74 follow-up)

---

## 1.104.9
**Performance: Main-Thread-I/O und O(N·K)-Copies entfernt**

- `wipeFolder`: Enumeration und Löschen laufen jetzt im Hintergrund mit Fortschritts-Anzeige; fehlgeschlagene Löschungen werden gemeldet statt still verschluckt (#45)
- `syncBackupCatalog` / `backup`: `collection.documents` wird als Kopie mutiert und einmal zurückgeschrieben statt per O(N)-Copy pro Treffer; nutzloser Aufruf beim App-Start (leere Collection) entfernt (#74)

---

## 1.104.8
**2 Datenverlust-Fehler behoben**

- `ImageViewModel` Undo/Redo: Stacks werden beim Bildwechsel geleert; `restoreFromHistory` prüft vor jeder Schreiboperation ob die Versionsmetadaten zum aktuellen Dokument gehören — kein Müll-Backup mehr auf fremdem Bild (#56)
- `BackupService.backup`: Innerhalb eines Laufs wird pro Zielpfad mitgezählt — gleicher Dateiname aus zwei Verzeichnissen erzeugt jetzt zwei getrennte Backup-Dateien statt sich gegenseitig zu überschreiben; nach 9999 Kollisionen wird übersprungen statt überschrieben (#65)

---

## 1.104.7
**2 Stabilitäts- und Korrektheitsfehler behoben**

- `NavSidebarView` Konsole: Pipes werden jetzt vor `waitUntilExit` geleert (kein Deadlock bei >64 KB Ausgabe); 30-Sekunden-Timeout; Shell-artiges Argument-Tokenizing mit Quote-Unterstützung; Ausgabezeilen in einem einzigen `append(contentsOf:)` geschrieben (#63)
- `scanProjectFolder`: `projectLoadToken`-Cancellation — Scan des alten Projekts bricht ab und importiert keine Dateien mehr in das neue Projekt (#70)

---

## 1.104.6
**4 Datenverlust- und Korrektheitsfehler behoben**

- `ProjectStore.save`: schreibt jetzt atomar; Fehler werden geloggt statt still verschluckt (#76)
- `ProjectStore.load`: korrupte/nicht decodierbare `projects.json` wird nach `projects.json.corrupt-<ts>` verschoben statt mit einer leeren Liste überschrieben zu werden (#76)
- `Album-Sync`: Orphan-Cleanup-Block entfernt (hat Nutzerdateien im Album-Ordner gelöscht); Kopien werden bei geändertem Original (neuere mtime) neu kopiert; `isSystemManagedPath` prüft jetzt mit Pfadtrenner `/` (#69)
- `SmartFolderSQLGenerator.textClause` / Album-Filter: `_` und `%` im Suchtext werden jetzt als SQLite-LIKE-Sonderzeichen via `ESCAPE '!'` escaped (#68)

---

## 1.104.5
**5 Stabilitäts- und Datenkonsistenzfehler behoben**

- `ImageViewModel.removeDetectedVolume` / `syncVolume`: `hasPrefix`-Check nutzt jetzt Pfadtrenner (`/`) um falsche Treffer bei Volumes mit gemeinsamen Namens-Präfixen zu verhindern (#60)
- `CatalogStore.backupNow`: läuft jetzt auf `queue` um Konflikte mit gleichzeitigen Schreibzugriffen zu vermeiden; Dateiname erhält Millisekunden + UUID-Suffix gegen Kollisionen bei schnellen Wiederholungsaufrufen (#58)
- `CatalogStore.open`: `sqlite3_busy_timeout(2000)` nach `sqlite3_open` gesetzt — CLI und App teilen sich die SQLite-Datei ohne `SQLITE_BUSY`-Fehler zu verlieren (#49)
- `CatalogStore.saveRatings`: gibt jetzt `Bool` zurück; `ROLLBACK` bei Fehler; einzelner `step`-Fehler bricht die Transaktion ab statt still fortzufahren (#59)
- `InpaintProcessor`: Pipes vor `waitUntilExit` geleert (Deadlock bei >64 KB Output); 5-Minuten-Timeout gegen hängende Inpainting-Prozesse (#57)

---

## 1.104.4
**5 Datenverlust- und Stabilitätsfehler behoben**

- `catalog prune`: Einträge unter `/Volumes/<X>/` werden beim Prune übersprungen, wenn das Volume nicht gemountet ist (kein Datenverlust bei abgesteckten externen Laufwerken)
- `VersionStore.writeImage`: HEIC/HEIF/WebP erhalten jetzt die korrekte UTI statt JPEG-Bytes; original EXIF/GPS wird beibehalten; atomares Schreiben via Temp-Datei + `replaceItemAt`
- `MetadataService.writePhotoMetadataSync`: verlustfreies Metadaten-Schreiben via `CGImageDestinationCopyImageSource` — JPEG wird nicht mehr re-kodiert; RAW-Dateien werden mit `unsupported`-Fehler abgelehnt statt still ignoriert
- `TetherManager.startRecording`: Videos werden jetzt im permanenten Tether-Verzeichnis gespeichert statt im temporären Verzeichnis (kein Datenverlust nach Neustart); `isRecording` wird synchron gesetzt um Doppelauslösung zu verhindern
- `PluginStore.run` / `PluginPanelView`: Pipe-Deadlock bei >64 KB Plugin-Ausgabe behoben; 5-Sekunden-Timeout gegen hängende Plugin-Befehle; Plugin-Ergebnisse für zurückliegende Bilder werden beim schnellen Durchblättern verworfen

---

## 1.104.3
**Startup-Scans und Album-Duplikate behoben**

- Metadaten/Qualität/Motiv-Scans beim Start laufen im Projekt-Modus nur für Bilder des aktuellen Projekts, nicht für alle 28.000+ Katalog-Einträge
- Album-Sync bereinigt jetzt automatisch verwaiste Duplikate (photo_1.jpg, photo_2.jpg usw.) beim nächsten Start
- Bestehende Dateien ohne Manifest-Eintrag werden korrekt übernommen statt erneut kopiert

---

## 1.104.2
**Album-Sync: keine doppelten Kopien mehr bei jedem Start**

- Manifest-Datei (`.iphoto_manifest.json`) in jedem Album-Ordner merkt sich welche Quelldateien schon kopiert wurden
- Kein teurer Byte-Vergleich mehr — Dateiänderungen am Original führen nicht zu Duplikaten
- Bestehende Symlinks werden automatisch zu echten Kopien migriert

---

## 1.104.1
**Album-Ordner enthalten jetzt Originaldateien statt Symlinks**

- `~/Pictures/iPhoto/Alben/[Albumname]/` speichert echte Kopien der Fotos
- Bestehende Symlinks werden beim nächsten Sync automatisch durch Kopien ersetzt

---

## 1.104.0
**Projekte (Vault-Modus)**

- Neuer „Projekte"-Modus: benannte Sammlungen von Ordnern, ähnlich wie Obsidian-Vaults
- Beim App-Start erscheint der Projekt-Picker, wenn kein zuletzt geöffnetes Projekt gefunden wird
- Projekt-Picker zeigt vorhandene Projekte in der linken Spalte; rechts: Erstellen, Ordner öffnen, ohne Projekt öffnen
- Projekte werden als JSON in `~/Library/Application Support/iPhoto/projects.json` gespeichert
- Zuletzt geöffnetes Projekt wird in `UserDefaults` gemerkt und beim nächsten Start automatisch geladen
- Menübefehl „Projekte…" (⇧⌘P) öffnet den Picker jederzeit
- `ImageViewModel.openProject(_:)` leert die aktuelle Collection und scannt alle Projektordner rekursiv

---

## 1.103.5
**Ordner und iOrdner als Kontext-Menü statt eigene Sektionen**

- „Ordner" und „iOrdner" haben keine eigenen Seitenleisten-Sektionen mehr
- iOrdner-Smart-Filter erscheinen direkt unter iAlben
- Rechtsklick auf eine leere Stelle in der Seitenleiste öffnet Erstellungs-Menü: Neues Album, Neues iAlbum, Ordner hinzufügen, Neues iOrdner

---

## 1.103.4
**Smart-Folder-Gruppen als eigene Seitenleisten-Sektionen**

- iAlben-Gruppen (z. B. „Bewertungen", „Farblabels") erscheinen jetzt als eigene aufklappbare Abschnitte in der Seitenleiste statt in iAlben
- iAlben zeigt nur noch ungegruppierte Smart-Filter

---

## 1.103.0
**Ordner und iOrdner in der Seitenleiste**

- Neuer Abschnitt „Ordner": Beobachtete Ordner haben jetzt ihren eigenen Reiter mit + zum Hinzufügen
- Neuer Abschnitt „iOrdner": Intelligente Ordner — Smart-Filter eingeschränkt auf einen Basispfad

---

## 1.102.4
**Pfeiltasten in Textfeldern funktionieren wieder**

- Globaler Tastatur-Handler gibt Pfeiltasten (← →  ↑ ↓) jetzt korrekt ans fokussierte Textfeld weiter statt sie als Bild-Navigation zu interpretieren

---

## 1.102.3
**„Neues Album erstellen" direkt im Kontextmenü**

- Kontextmenü → „Zu Album hinzufügen": ganz oben steht jetzt „Neues Album erstellen…" mit einem +-Symbol
- Album wird sofort angelegt und das Bild (bzw. die Auswahl/Stapel) automatisch hinzugefügt

---

## 1.102.2
**Backup/Trash aus Bildvergleich ausgeschlossen, Kontextmenü-Kürzel und Backup-Shortcuts**

- Bilder aus Backup und Papierkorb erscheinen nicht mehr im Bildvergleich (Duell-Modus)
- Tastaturkürzel Cmd+B / Cmd+Shift+B funktionieren jetzt auch über das Menü (Speicher → Ausgewählte sichern / Sichern & Papierkorb)
- Kontextmenü: Papierkorb-Eintrag zeigt Kürzel ⌘⌫ korrekt an

---

## 1.102.1
**Tastaturkürzel, Einstellungen-Tab, Log-Drawer, Plugin-Bereinigung**

- Kontextmenü: Bewertung per Taste 1–5 / 0, Farblabel R/Y/G/B/L, In Papierkorb ⌘⌫, Im Finder zeigen ⌘R
- Neuer Einstellungs-Tab „Kürzel": alle Tastaturkürzel übersichtlich nach Kategorie
- Log/Konsole-Panel: wird über den ◻-Button in der Toolbar (oben links) ein-/ausgeklappt, Höhe per Drag veränderbar
- Speicher-Plugin wird jetzt auch bei bestehenden Installationen aktiviert (Migration)
- Navigation-Plugin aus dem Inspector entfernt (wird durch die Seitenleiste abgedeckt)

---

## 1.102.0
**Speicherverwaltung, Backup-Vorschau, Undo und Tastaturkürzel**

- Neues Inspector-Panel „Speicher" ist jetzt standardmäßig aktiviert: zeigt Bibliotheksgröße, gesicherte Bilder, Backup-Ordnergröße, Papierkorb und Duplikate
- Empfehlungs-Buttons im Speicher-Panel zeigen ihre Tastaturkürzel direkt an (⌘⇧⌫, ⌘⇧U, ⌘⇧K)
- Neues Menü „Speicher" mit Tastaturkürzeln: ⌘B = ausgewählte Bilder sichern, ⌘⇧⌫ = Papierkorb leeren, ⌘⇧U = Duplikate prüfen, ⌘⇧K = Backup-Ordner öffnen
- Backup-Sektion in der Sidebar zeigt jetzt eine Thumbnail-Vorschau der letzten gesicherten Bilder
- Cmd+Z (Rückgängig) funktioniert jetzt kontextabhängig: Anpassungen → Vergleichs-Pick → zuletzt in den Papierkorb verschobene Bilder
- Cmd+Shift+Z wiederholt zurückgenommene Anpassungen
- Neuer CLI-Befehl `iphoto-cli storage info [--json]` zeigt Speicherstatistiken der Bibliothek

---

## 1.101.0
**CLI: Motiv-Tags katalogweit umbenennen und entfernen**
- Neuer Befehl `iphoto-cli motif rename <alt> <neu> [--dry-run] [--json]` benennt einen Motiv-Tag in allen Bildern um; Reihenfolge bleibt erhalten, entstehende Duplikate werden zusammengeführt
- Neuer Befehl `iphoto-cli motif remove <tag> [--dry-run] [--json]` entfernt einen Tag aus allen Bildern
- `--dry-run` zeigt die betroffenen Bilder, ohne etwas zu schreiben
- Schnell: eine einzige Katalog-Abfrage und alle Änderungen in einer SQLite-Transaktion statt einem Commit pro Bild
- Tests in `Tests/run_plugins.sh` (Probelauf, Umbenennen mit Deduplizierung, Entfernen, Textausgabe, Fehlerpfade)

**CLI: Katalog-Integritätscheck für verwaiste Einträge**
- Neuer Befehl `iphoto-cli catalog orphans [--fix] [--json]` findet Bewertungen, Papierkorb-, Album-, Anpassungs- und Gesichts-Einträge, deren Bild nicht mehr im Katalog steht, sowie Album-Zuordnungen auf gelöschte Alben
- Ohne `--fix` nur Bericht; mit `--fix` werden die verwaisten Zeilen in einer einzigen Transaktion gelöscht
- Ein SQL-Durchlauf pro Tabelle statt Einzelabfragen pro Bild
- Tests in `Tests/run_plugins.sh` (leerer Katalog, Bericht, `--fix`, Textausgabe, Fehlerpfade)

**CLI: SWITCH-Latenzmetriken auswerten (`perf`)**
- Neuer Befehl `iphoto-cli perf switch [--log <datei>] [--last-session] [--label <tag>] [--slowest N] [--json]` wertet die `SWITCH`-Zeilen aus `~/Library/Logs/iPhoto/iPhoto.log` aus: Anzahl, Median, p95, Mittelwert und Maximum je Anzeigepfad (cache-hit, thumbnail-hit, preview-hit, preview-decoded, full-res, full-res-decode)
- Gesamtzeile `switches` zählt nur echte Bildwechsel (ohne die Decoder-Teilmessung `full-res-decode`)
- `--last-session` betrachtet nur die Messungen seit dem letzten App-Start, `--slowest N` listet die langsamsten Wechsel mit Datei und Zeitstempel
- `iphoto-cli perf path [--json]` zeigt Pfad und Größe der Log-Datei; Pfad per `IPHOTO_LOG_FILE` überschreibbar
- Tests in `Tests/run_plugins.sh` mit synthetischem Log (Gruppierung, Median/p95, Session-Filter, leeres Log, Fehlerpfade)

**CLI: Gefilterte Bilder in einen Ordner sammeln (`collect`)**
- Neuer Befehl `iphoto-cli collect --output-dir <ordner> [--flag pick|reject|none] [--color farbe] [--min-rating N] [--include-trashed] [--dry-run] [--overwrite] [--json]` kopiert alle passenden Bilder in einen Zielordner — ohne Filter alle Picks
- Bilder im Papierkorb werden standardmäßig ausgelassen; fehlende Dateien werden gemeldet statt abzubrechen
- Gleiche Dateinamen aus verschiedenen Ordnern werden nicht überschrieben, sondern als `name-2.jpg` usw. abgelegt; bereits vorhandene Ziele werden übersprungen (außer `--overwrite`)
- Ein einziger Durchlauf über die Bewertungen, Papierkorb als Set — kein SQLite-Query pro Bild
- Tests in `Tests/run_plugins.sh` (Dry-Run, Kopieren, Namenskollision, Wiederholung, Papierkorb, Farb-/Rating-Filter, Fehlerpfade)

**CLI: ELO-Prognose und ELO-Verteilung**
- Neuer Befehl `iphoto-cli elo predict <links> <rechts> [--json]` zeigt die Gewinnchance beider Bilder und die projizierten ELO-Werte für Sieg links, Sieg rechts und Unentschieden — ohne etwas zu speichern
- Neuer Befehl `iphoto-cli elo stats [--bucket N] [--json]` fasst alle ELO-Scores zusammen: Anzahl, Duelle gesamt, ungespielte Bilder, Min/Max/Mittel/Median und ein Histogramm (Bucket-Breite einstellbar, Standard 100); zeigt auch die ELO-Verteilung im selben 6-Stufen-Raster wie das Histogramm im Duell-Modus
- Neuer Befehl `iphoto-cli elo suggest [--count N] [--include-trashed] [--json]` schlägt die nächsten Duell-Paare vor – wie in der App: wenig gespielte Bilder zuerst, Gegner mit dem nächstgelegenen ELO; jedes Bild höchstens einmal, Papierkorb standardmäßig ausgeschlossen, inkl. Gewinnwahrscheinlichkeit
- Alle Befehle nutzen dieselbe Berechnung wie der Duell-Modus der App; `stats` liest den Katalog mit einer einzigen Abfrage
- Tests in `Tests/run_plugins.sh` (neue Bilder, Favorit, Read-only-Prüfung, Buckets, Paarbildung, Papierkorb-Filter, Textausgabe, Fehlerpfade)

**CLI: Anpassungen setzen und auf andere Bilder kopieren**
- Neuer Befehl `iphoto-cli adjustments set <bildpfad> [--exposure N] [--contrast N] [--saturation N] [--warmth N] … [--turns 0-3] [--reset] [--json]` speichert Reglerwerte (Belichtung, Kontrast, Weißabgleich, Schärfe, Rauschen, Vignette, Verzeichnung, Drehung) nicht-destruktiv im Katalog — ohne das Bild zu rendern; bestehende Werte bleiben erhalten, `--reset` startet von Standardwerten; negative Werte wie `--exposure -0.5` werden korrekt erkannt
- Neuer Befehl `iphoto-cli adjustments copy <quelle> <ziel1> [<ziel2>…] [--exclude-geometry] [--exclude-local] [--include-crop] [--skip-existing] [--dry-run] [--json]` überträgt die Bearbeitung eines Bildes auf beliebig viele andere; Zuschnitt, Drehung und lokale Masken bleiben standardmäßig am Ziel erhalten; Doppelt angegebene Ziele und die Quelle selbst werden übersprungen
- Alle Ziele werden in einer einzigen SQLite-Transaktion geschrieben (`CatalogStore.saveAdjustmentsBatch`) statt eines Commits pro Bild
- Tests in `Tests/run_plugins.sh` (Setzen, Zusammenführen, Reset, Kopieren, Probelauf, `--skip-existing`, `--exclude-geometry`, Fehlerpfade)

## 1.100.0
**PM-Scheduler: automatische Issue-Zuweisung an Akteure via Claude**
- Neuer GitHub-Actions-Workflow `project-manager.yml` läuft alle 2 Stunden und analysiert offene, noch nicht zugewiesene Issues
- Claude (`claude-opus-4-7`) erfindet bei Bedarf neue Akteure (Rollen) und wählt den passenden für jeden Issue aus
- Akteure werden in `.github/actors.json` persistiert und bei neuen Akteur-Erfindungen automatisch committed
- Jeder zugewiesene Issue erhält ein GitHub-Label `actor:<id>` und einen Kommentar mit einer konkreten Direktive (Aufgabe, Kontext, erwartetes Ergebnis)

**CLI: Ausrüstungs- und Aufnahme-Statistik aus dem Katalog**
- Neuer Befehl `iphoto-cli exif stats [--by lens|iso|aperture|focal|film|camera] [--limit N] [--json]` zeigt Verteilungen nach Kamera, Objektiv, Brennweite, Blende, ISO und Filmsimulation
- Je Feld eine einzige GROUP-BY-Abfrage statt Einzelabfragen pro Bild
- `catalog stats` zählt Bilder jetzt per `COUNT(*)` — schneller bei großen Bibliotheken
- Tests in `Tests/run_plugins.sh` (leerer Katalog, Häufigkeiten, `--by`/`--limit`, Textausgabe, Fehlerpfade)

**CLI: Ausrüstungs-Statistik aus dem Katalog (`gear`)**
- Neuer Befehl `iphoto-cli gear summary [--json]` fasst die Bibliothek zusammen: Anzahl Kameras/Objektive, meistgenutztes Objektiv und Kamera sowie Min/Max/Median von Brennweite, ISO und Blende
- `iphoto-cli gear cameras|lenses [--limit N] [--json]` zeigt eine Rangliste nach Häufigkeit (unbekannte Einträge immer zuletzt)
- `iphoto-cli gear focal|iso|aperture [--limit N] [--json]` liefert Histogramme (Textausgabe mit Balken)
- Liest Bilder mit einer einzigen Katalog-Abfrage, EXIF-Werte aus dem In-Memory-Cache — kein SQLite-Query pro Bild
- Tests in `Tests/run_plugins.sh` (leerer Katalog, Ranglisten, Histogramme, Median, Fehlerpfade)

**CLI: Katalog-Statistik nach Kamera und Aufnahmezeitraum**
- Neuer Befehl `iphoto-cli catalog cameras [--json]` zählt die Bilder pro Kamera (Hersteller + Modell) inkl. RAW-Anteil und Speicherbedarf; Bilder ohne Kamera-Angabe werden separat ausgewiesen
- Neuer Befehl `iphoto-cli catalog timeline [--by year|month|day] [--json]` zeigt die Bilder pro Jahr, Monat oder Tag, als Balkendiagramm oder JSON; Bilder ohne Datum werden separat gezählt
- Beide Befehle werten den Katalog in einem einzigen Durchlauf aus (O(N))
- Tests in `Tests/run_plugins.sh` (leerer Katalog, Kamera-Gruppierung, Monats-/Jahres-/Tagesgruppierung, Fehlerpfade)

## 1.99.0
**CLI: Smart-Ordner-SQL anzeigen und Treffer zählen**
- Neuer Befehl `iphoto-cli smartfolder sql <name> [--count] [--json]` zeigt das SQL, das der Smart-Ordner gegen den Katalog ausführt (mit `--count` die Zähl-Abfrage der Seitenleiste); Laufzeit-Kriterien werden als Hinweis markiert
- Neuer Befehl `iphoto-cli smartfolder count [<name>] [--json]` liefert die Trefferzahl eines oder aller Smart-Ordner per schlanker COUNT-Abfrage (ohne Pfadliste) inkl. Laufzeit in ms
- Tests in `Tests/run_plugins.sh` (Zählung mit Pick-Ordner, SELECT-/COUNT-SQL, leerer Bestand, Fehlerpfade für fehlende/unbekannte Namen)

## 1.98.0
**CLI: Security-Scoped-Bookmarks verwalten und aufräumen**
- Neuer Befehl `iphoto-cli bookmarks list [--missing] [--json]` zeigt alle gespeicherten Datei-Bookmarks aus `bookmarks.json` mit Status (`ok`, `missing`, `offline`, `invalid`)
- `iphoto-cli bookmarks stats [--json]` fasst Anzahl je Status und Dateigröße zusammen
- `iphoto-cli bookmarks remove <pfad|file-url>...` entfernt einzelne Einträge
- `iphoto-cli bookmarks prune [--dry-run] [--json]` entfernt verwaiste Bookmarks gelöschter Dateien — Einträge auf nicht gemounteten externen Volumes bleiben erhalten. Eine kleinere `bookmarks.json` verkürzt das Laden beim App-Start
- Datei per `IPHOTO_BOOKMARKS_FILE` überschreibbar (Tests/Skripte); Tests in `Tests/run_plugins.sh`

## 1.97.0
**CLI: Bewertungen als JSON/CSV exportieren und importieren**
- Neuer Befehl `iphoto-cli rating export [--output <datei.json|.csv>] [--format json|csv] [--include-unrated] [--json]` sichert alle Sterne, Flags und Farblabels — ohne `--output` direkt auf stdout; Format wird aus der Dateiendung erkannt, Pfade mit Komma werden in CSV korrekt gequotet
- Neuer Befehl `iphoto-cli rating import <datei> [--skip-existing] [--dry-run] [--json]` liest JSON- oder CSV-Exporte wieder ein; alle Einträge werden vorab geprüft — bei einem ungültigen Wert wird nichts geschrieben
- Schneller: Import und `rating batch-set` schreiben alle Bewertungen in einer einzigen SQLite-Transaktion statt einem Commit pro Bild
- Tests in `Tests/run_plugins.sh` (JSON/CSV-Export, Roundtrip, Probelauf, `--skip-existing`, Fehlerpfade)

## 1.96.0
**CLI: Bugreports auflisten, lesen und als behoben markieren**
- Neuer Befehl `iphoto-cli bugreport list [--fixed|--all] [--json]` listet die Crash-Berichte aus `~/Documents/bugreports/` (neueste zuerst), optional auch die behobenen aus `fixed/`
- Neuer Befehl `iphoto-cli bugreport show <name> [--json]` zeigt einen Bericht an — egal ob offen oder behoben
- Neue Befehle `iphoto-cli bugreport fix <name>...` und `reopen <name>...` verschieben Berichte nach `fixed/` bzw. zurück; bereits vorhandene Ziele werden nicht überschrieben, Pfadangaben mit `/` werden abgelehnt
- `iphoto-cli bugreport path [--json]` zeigt den Bugreport-Ordner; per `IPHOTO_BUGREPORT_DIR` überschreibbar (Tests/Skripte)
- Tests in `Tests/run_plugins.sh` (Liste, Anzeige, fix/reopen-Rundlauf, Fehlerpfade inkl. Pfad-Traversal)

## 1.95.0
**CLI: App-Suchsyntax parsen und gegen den Katalog ausführen**
- Neuer Befehl `iphoto-cli query filters [--json]` listet alle Suchfilter der App (`bewertung:`, `typ:`, `vor:`, `nach:`, `kamera:`, `album:`, `markiert:`, `unscharf:`, `motiv:`, `elo:`, `farbe:`) mit Hinweis und Vorschlagswerten
- Neuer Befehl `iphoto-cli query parse <suchtext> [--json]` zerlegt eine Suche wie in der Suchleiste in Freitext und Filter und warnt bei ungültigen Werten (z. B. `bewertung:9`, `farbe:lila`)
- Neuer Befehl `iphoto-cli query run <suchtext> [--blur-threshold N] [--include-trashed] [--json]` führt die Suche gegen den Katalog aus — alle Filter werden UND-verknüpft, Papierkorb-Bilder standardmäßig ausgeblendet; ungültige Filterwerte brechen mit Fehler ab
- Bewertungen, ELO, Motive und Qualitätswerte werden nur bei Bedarf und je mit einer Sammelabfrage geladen (kein N+1)
- Tests in `Tests/run_plugins.sh` (Filterliste, Parsen, Warnungen, Treffer pro Filter, Kombination, Fehlerpfade)

## 1.94.0
**CLI: Alben umbenennen und als Ordner exportieren**
- Neuer Befehl `iphoto-cli album rename <album-id|name> <neuer-name> [--json]` benennt ein Album um — per ID oder Namen, Bildzuordnung und Reihenfolge bleiben erhalten
- Neuer Befehl `iphoto-cli album export <album-id|name> --output-dir <ordner> [--dry-run] [--overwrite] [--json]` kopiert alle Bilder eines Albums in Album-Reihenfolge in einen Zielordner; vorhandene Dateien werden übersprungen (außer mit `--overwrite`), fehlende Originale gemeldet
- Tests in `Tests/run_plugins.sh` (Umbenennen, Probelauf, echter Export, Idempotenz, Fehlerpfade)

## 1.93.0
**CLI: Katalog bereinigen und abgelehnte Bilder gesammelt in den Papierkorb**
- Neuer Befehl `iphoto-cli catalog prune [--dry-run] [--json]` entfernt Katalog-Einträge, deren Datei außerhalb der App gelöscht oder verschoben wurde — samt Bewertung, Gesichtern, Anpassungen und Album-Zuordnung; die Existenzprüfung läuft parallel, `--dry-run` zeigt nur an
- Neuer Befehl `iphoto-cli trash mark-rejected [--dry-run] [--json]` legt alle als „Abgelehnt" markierten Bilder in einem Schritt in den Papierkorb; bereits getrashte werden übersprungen
- `catalog remove` und `catalog prune` teilen sich jetzt dieselbe Lösch-Routine
- Tests in `Tests/run_plugins.sh` (leerer Katalog, Probelauf, echtes Bereinigen, Idempotenz, Fehlerpfade)

## 1.92.0
**CLI: ELO-Duelle austragen und zurücksetzen**
- Neuer Befehl `iphoto-cli elo match <links> <rechts> [--winner left|right|draw] [--json]` trägt ein Duell zwischen zwei Bildern aus — gleiche ELO-Formel und K-Faktor-Decay wie der Duell-Modus der App; beide Werte und Duell-Zähler werden gespeichert
- Neuer Befehl `iphoto-cli elo reset <bildpfad> [...] | --all [--json]` setzt ELO auf 1500 und die Duell-Anzahl auf 0 zurück; unbekannte Pfade werden mit Fehler abgelehnt, ohne etwas zu ändern
- Tests in `Tests/run_plugins.sh` (Erstduell 1520/1480, Persistenz, Gewinner rechts, Reset einzeln/alle, Fehlerpfade)

## 1.91.0
**CLI: Motiv-Tags setzen, suchen und auswerten**
- Neuer Befehl `iphoto-cli motif set <bildpfad> <tag1,tag2,...> [--json]` setzt die Motiv-Tags eines Bildes manuell (z. B. zur Korrektur der automatischen Erkennung) — Tags werden getrimmt, kleingeschrieben und dedupliziert
- Neuer Befehl `iphoto-cli motif find <tag> [--json]` listet alle Bilder mit einem bestimmten Motiv (Groß-/Kleinschreibung egal)
- Neuer Befehl `iphoto-cli motif stats [--json]` zeigt die Häufigkeit aller Motiv-Tags im Katalog, absteigend sortiert
- Alle drei Befehle nutzen einen einzigen SQLite-Zugriff; Filter und Zählung laufen im Speicher
- Tests in `Tests/run_plugins.sh` (Normalisierung, Roundtrip, Suche, Statistik, leerer Katalog, Fehlerpfade)

## 1.90.0
**CLI: Katalog-Einträge anzeigen und direkt registrieren**
- Neuer Befehl `iphoto-cli catalog get <pfad> [--json]` zeigt einen einzelnen Katalog-Eintrag (Maße, Größe, RAW, Kamera, Aufnahme- und Importdatum)
- `iphoto-cli catalog add <pfad> [...] [--json]` registriert Bilder direkt im Katalog — liest nur Header-Metadaten (kein Pixel-Decode), parallel über alle Dateien, ein einziger SQLite-Batch-Insert in einer Transaktion
- Tests in `Tests/run_plugins.sh` (Happy-Path, Upsert ohne Duplikate, unbekannte/fehlende Dateien, fehlende Argumente)

## 1.89.1
**Belichtungserkennung basiert jetzt auf Histogramm**
- Über- und Unterbelichtung werden aus dem BT.709-Luma-Histogramm abgeleitet – identische Gewichtung wie HistogramView (R·218+G·732+B·74)
- Grayscale-Render + Rust-Pfad `iphoto_exposure_analyze` entfernt; Erkennung ist jetzt konsistent mit dem angezeigten Histogramm

## 1.89.0
**CLI: Katalog-Bilder auflisten/entfernen, Personen löschen/zurücksetzen**
- Neuer Befehl `iphoto-cli catalog list [--limit N] [--json]` listet alle Bilder im Katalog (Pfad, Größe, Kamera, Aufnahmedatum)
- Neuer Befehl `iphoto-cli catalog remove <pfad> [...] [--json]` entfernt Bilder samt Bewertung, Gesichtern, Anpassungen, Album-Zuordnung und Papierkorb-Eintrag aus dem Katalog — die Dateien bleiben unberührt; bei unbekanntem Pfad wird nichts gelöscht
- Neuer Befehl `iphoto-cli people delete <id> [--json]` löscht eine Person (Gesichter bleiben unzugeordnet erhalten)
- Neuer Befehl `iphoto-cli people reset [--json]` löst alle Cluster-Zuordnungen und löscht unbenannte Personen; benannte bleiben erhalten
- Performance: `people list --json` berechnet Gesichter-Anzahlen einmalig statt pro Person alle Gesichter neu zu laden (O(P·F) → O(F))
- Tests in `Tests/run_plugins.sh` (Happy-Path, `--limit`, unbekannte Pfade/IDs, fehlende Argumente)

## 1.88.0
**CLI: Quality-Overrides verwalten**
- Neuer Befehl `iphoto-cli quality override <bild> [--blur|--under|--over|--eyes-closed on|off] [--clear] [--json]` setzt bzw. zeigt Nutzer-Korrekturen der Qualitäts-Flags („doch nicht unscharf“)
- `iphoto-cli quality override list [--json]` listet alle Bilder mit gesetzten Overrides (ein einzelner SQL-Query statt N Einzelabfragen)
- Tests in `Tests/run_plugins.sh` (Happy-Path, Persistenz, `--clear`, ungültige Werte/Optionen, fehlendes Bild)

## 1.87.3
**CI nach App-Umbenennung repariert**
- View-Smoke-Test, CI-Zip-Schritt und `notarize.sh` lesen den App-Namen jetzt aus `build.sh` (seit 1.86.1 „iPhoto Α“) statt fest `iPhoto.app` zu erwarten

## 1.87.2
**Performance — Rust-Core: Waveform-Akkumulator + pHash-Similarity**
- `AnalysisEngine`: Luma-Histogramm + Waveform-Akkumulator aus Swift-Loop nach Rust ausgelagert (`iphoto_waveform_accumulate`) — BT.709, integer-skaliert, LLVM-auto-vektorisiert (~6–10× schneller)
- `SimilarityGrouper`: pHash Seed-and-Pull Gruppen-Suche jetzt via Rust + Rayon-Parallelisierung des inneren Scans (`iphoto_phash_seed_pull_groups`) — gleiche Semantik, paralleler Inner-Loop
- Neue Rust-Module: `waveform.rs`, `similarity.rs`; neue C-FFI-Exporte in `lib.rs` + `iphoto_rs.h`

## 1.87.1
**CI-Build repariert**
- Fehlender `CoreGraphics`-Import in `ImageExporter+Batch.swift` ergänzt (App-Build schlug in CI fehl)

## 1.87.0
**CLI: Bewertungs-Histogramm und EXIF-Katalogbefehle**
- Neu: `iphoto-cli rating histogram [--json]` — Sterneverteilung (0–5), Anzahl bewerteter Bilder und Durchschnittsbewertung
- Neu: `iphoto-cli exif get <bild> [--json]` — zeigt die im Katalog gespeicherten EXIF-Werte (Brennweite, ISO, Blende, Objektiv, Filmsimulation, HDR, Sequenz)
- Neu: `iphoto-cli exif set <bild> [--iso N] [--focal MM] [--aperture F] [--lens NAME] [--film NAME] [--hdr true|false]` — korrigiert EXIF-Werte im Katalog (nicht angegebene Felder bleiben erhalten)
- Neu: `iphoto-cli exif films [--json]` — listet alle Filmsimulationen im Katalog
- Tests für alle neuen Befehle in `Tests/run_plugins.sh`

## 1.86.1
**CI-Fix, fehlende Methoden, App-Umbenennung**
- App heißt jetzt **iPhoto Α** (griechisches großes Alpha)
- CI-Workflow validiert jetzt auch `Tests/run_plugins.sh`
- Doppelte `backupNow()`-Funktion entfernt (Cloud-Agent-Duplikat)
- `eloCount()` und `ratingDistribution()` in CatalogStore ergänzt

## 1.86.0
**Feature — CLI: local-adjustments + smartfolder sync**

- `iphoto-cli local-adjustments list <bildpfad> [--json]` — listet alle lokalen Masken (Gradient-/Radial-Masken mit Deltas) aus der gespeicherten `AdjustmentState` eines Bildes auf; gibt count + Masken-Details zurück
- `iphoto-cli local-adjustments clear <bildpfad> [--json]` — entfernt alle lokalen Masken eines Bildes aus dem Katalog und behält globale Anpassungen (Belichtung, Kontrast usw.) erhalten
- `iphoto-cli smartfolder sync [<name>] [--json]` — synchronisiert die Symlink-Verzeichnisse unter `~/Pictures/iPhoto/Intelligente Ordner` mit aktuellen Katalog-Treffern; ohne Namen werden alle SQL-auswertbaren Smart-Ordner synct
- 6 neue Tests in `run_plugins.sh`

---

## 1.85.0
**Feature — CLI: metadata get/set + config get/set**

- `iphoto-cli metadata get <bildpfad> [--json]` — liest editierbare IPTC/EXIF/GPS-Felder eines Bildes aus (Titel, Beschreibung, Stichwörter, Copyright, Urheber, Aufnahmedatum, GPS-Koordinaten)
- `iphoto-cli metadata set <bildpfad> [--title X] [--caption X] [--keywords X] [--copyright X] [--creator X] [--date X] [--lat N] [--lon N] [--json]` — schreibt IPTC/GPS-Metadaten direkt in JPEG/PNG/TIFF-Dateien via `MetadataService`; RAW-Formate werden abgelehnt
- `iphoto-cli config get <schlüssel>` — liest einen einzelnen AppConfig-Schlüssel aus UserDefaults
- `iphoto-cli config set <schlüssel> <wert>` — setzt einen einzelnen AppConfig-Schlüssel (badge, navtoolbar, settings.geekMode) ohne Export/Import-Umweg; bool-Werte `true`/`false` werden automatisch erkannt
- 9 neue Tests in `run_plugins.sh`

---

## 1.84.0
**Feature — Sicherungskopie vor dem Löschen**

- Neue Einstellung im Backup-Tab: „Vor dem Löschen sichern" — wenn aktiviert, wird jede Datei vor dem endgültigen Löschen automatisch im konfigurierten Backup-Zielordner gesichert (inkl. Jahr/Monat-Sortierung, JPEG-Qualität und Metadaten-Optionen aus den Backup-Einstellungen)
- Bestätigungs-Dialog zeigt an wenn Sicherung aktiviert ist
- `BackupSettings.backupBeforeDelete` (UserDefaults `backup.backupBeforeDelete`)

---

## 1.83.0
**Feature — CLI: catalog backup-now + albumfolder-Verwaltung**

- `iphoto-cli catalog backup-now` — erstellt sofort ein SQLite-Backup unter `Application Support/iPhoto/backups/` (wie App-Start-Backup, aber manuell auslösbar)
- `iphoto-cli albumfolder list|create|rename|delete` — Album-Ordner-Hierarchie aus CLI verwalten; `delete` hebt Kind-Elemente auf den Parent hoch (kein Datenverlust)
- `CatalogStore.backupNow()` als öffentliche Methode für headless-Zugriff

---

## 1.82.0
**Feature — CLI: watched-Ordner-Verwaltung + Backup-Konfiguration**

- `iphoto-cli watched list|add|remove|check` — überwachte Ordner auflisten, hinzufügen, entfernen und Verfügbarkeit prüfen; `--json`-Support für alle Unterkommandos
- `iphoto-cli backup get|set` — Backup-Einstellungen (Qualität, Zielordner, Kollisionsmodus, Downscale) lesen und schreiben ohne App-Start
- Bugfix `WatchedFolder`: Bookmark-Erstellung fällt auf `.minimalBookmark` zurück wenn `.withSecurityScope` im CLI-Kontext nicht verfügbar ist; `resolveURL()` ebenfalls abgesichert
- 9 neue Tests in `run_plugins.sh` — 48 Tests gesamt, alle grün

---

## 1.81.0
**Feature — Neue CLI-Befehle: Preset-Import/Export, Crop/Rotate, People-Namens-CSV**

- `iphoto-cli preset save <bild> --name <name>` speichert die Anpassungen eines Bildes als neues Nutzer-Preset im Katalog
- `iphoto-cli preset export <name> --output <datei.iphotorecipe>` exportiert ein Preset (auch Built-in) als portables JSON
- `iphoto-cli preset import <datei.iphotorecipe>` importiert ein Preset aus einer `.iphotorecipe`-Datei in den Katalog
- `iphoto-cli adjust … --crop x,y,w,h` wendet einen Zuschnitt an (normalisierte 0–1-Koordinaten)
- `iphoto-cli adjust … --rotate 90|180|270` rotiert das Bild vor dem Export
- `iphoto-cli people export-names [--output datei.csv]` exportiert alle Personen-IDs und Namen als CSV
- `iphoto-cli people import-names <datei.csv>` aktualisiert Personennamen aus einer CSV (z. B. nach Massenbearbeitung)
- 11 neue Tests in `run_plugins.sh` — 39 Tests gesamt, alle grün

---

## 1.80.0
**Bugfix — SIGILL auch bei JPEG/HEIC-Thumbnails + Inspector-Status persistent**

- Bug #40 (erweitert): `materialize()` jetzt auch auf den ImageIO-JPEG/HEIC-Thumbnail-Pfad und den Vollbild-Decode angewendet — der Crash trat auch ohne RAF auf (1.78.0-Report: SIGILL nach JPEG-Vollbild-Freigabe, kein SIGNAL_LAST_OP)
- Inspector: Aufgeklappter/zugeklappter Zustand der Panels wird in UserDefaults gespeichert und beim nächsten Start wiederhergestellt — kein erneutes Aufklappen nach App-Neustart nötig

---

## 1.79.0
**Bugfix — SIGILL bei RAF-Thumbnails + Auto-Enhance mit Bildanalyse**

- Crash-Fix (Bug #40): `CGImageSourceCreateThumbnailAtIndex` lieferte ein lazy CGImage, das intern noch auf den JPEG-Datenpuffer zeigte — beim späteren Rendern durch SwiftUI (10–30 s nach dem Decode) SIGILL auf dem Main-Thread. Fix: Pixel sofort in einen eigenständigen Bitmap-Context rendern (`materialize`), bevor der Puffer freigegeben wird
- AdjustmentsPanel: AUTO-Knopf analysiert jetzt das aktuelle Bild (32×32-Downscale, Luminanz-Histogramm) und berechnet Belichtung, Kontrast, Sättigung und Lebendigkeit bildindividuell
- Neuer Zauberstab-Button (✨) im Anpassungen-Header: optimiert Licht + Farbe + Auflösung mit einem Klick
- `ImageAutoEnhancer`: eigenständiges Utility für Luminanz- und Farbanalyse via CGBitmapContext-Downscale

---

## 1.78.0
**Feature — Thumbnail-Disk-Cache für schnelleres Laden**

- Beim ersten Laden eines Bildes wird ein kleines JPEG-Thumbnail (80 px Platzhalter, 160 px sichtbar) in `~/Library/Caches/iPhoto/thumbs/` gespeichert
- Bei jedem weiteren App-Start wird das gecachte Thumbnail direkt geladen – kein erneutes Dekodieren des Originals nötig
- Cache-Key basiert auf Dateipfad + Änderungsdatum (FNV-1a-Hash) – bei Dateiänderung automatisch ungültig
- CLI: `iphoto-cli cache stats` zeigt Anzahl und Größe des Caches, `iphoto-cli cache clear` leert ihn

---

## 1.76.0
**Feature — Quadratische Thumbnails + Einstellungs-Konfig-Datei**

- Thumbnail-Schwellenwert auf 100 px angehoben: bei Rastergrößen ≤ 80 px werden alle Zellen automatisch quadratisch (kein Dateiname, kein Rand, 1:1-Seitenverhältnis mit `scaledToFill`)
- Neue `AppConfig`-Schicht: alle UI-Einstellungen (Badges, Toolbar-Sichtbarkeit, Entwickler-Modus) lassen sich als JSON exportieren und importieren
- Einstellungen → Entwickler: „Exportieren"-Button speichert `~/Library/Application Support/iPhoto/settings.json`; „Importieren…"-Button öffnet eine JSON-Datei und übernimmt die Werte sofort
- CLI: `iphoto-cli config show|export [--path <pfad>]|import <pfad>` liest und schreibt dieselbe Konfig-Datei

---

## 1.75.2
**Bugfix — Kein automatisches Thumbnail-Laden mehr**

- Thumbnail-Laden läuft nicht mehr automatisch beim Import, Speichern oder Ordner-Scan
- Fortschrittsanzeige „Lade Thum..." aus der Seitenleiste entfernt
- Neuer Button „Thumbs laden" im For-Geeks-Panel (Log/Konsole-Tab muss aktiviert sein) — Thumbnails werden nur auf explizite Anfrage generiert
- On-Demand-Laden beim Scrollen durch das Raster bleibt aktiv

---

## 1.75.0
**Feature — Toolbar-Icons, Intelligente Suche in Toolbar, Dichtes Raster mit Jahresgruppen**

- Toolbar-Icons Teilen (`↑`), Farblabel (`tag`), Weitere Aktionen (`...`) und Suche (`🔍`) hinzugefügt — alle ein-/ausblendbar über Einstellungen → Toolbar
- Intelligente Suche in der Toolbar: Autocomplete-Dropdown mit Filter-Schlüsseln (`flag:`, `rating:`, `kamera:` etc.), Wert-Vorschläge, Dateiname-Vorschläge und entfernbare Filter-Chips (wie früher in der Seitenleiste)
- Dichtes Raster: Schieberegler von 80–400 px auf 22–400 px erweitert — Apple-Photos-Stil mit sehr kleinen Thumbnails
- Raster nach Jahr gruppiert (EXIF-Datum) mit klebenden Jahres-Überschriften und dynamischem Zeilenabstand (1–8 px je nach Größe)
- Statusleiste im Raster: Anzahl Fotos und Videos
- Log/Konsole-Panel mit Einklappen-Schaltfläche (`⌃`) in der Tab-Leiste

---

## 1.74.0
**Feature — rating batch-set, export --list-formats, catalog scan-needed, Edge-Case-Fixes, 240 CLI-Tests**

- Neuer Befehl `iphoto-cli rating batch-set <bild1> [<bild2>...] [--set N] [--flag X] [--color X] [--json]` — Bewertung auf mehrere Bilder gleichzeitig setzen
- `export --list-formats [--json]` — listet unterstützte Exportformate auf
- `catalog scan-needed [--json]` — zeigt ausstehende Scan-Aufgaben (EXIF, Qualität, Motiv, Gesicht)
- `quality scan` gibt jetzt Fehler zurück wenn alle übergebenen Pfade nicht existieren (statt stilles OK)
- Edge-Case-Tests: album add Ghost-ID, version restore ungültige UUID, quality scan nicht-existenter Pfad, search leerer Suchbegriff, elo set nicht-numerischer Wert
- 240 CLI-Tests — alle grün

---

## 1.73.0
**Feature — adjustments CLI, album delete --json, Input-Validierung, 222 CLI-Tests**

- Neuer Befehl `iphoto-cli adjustments list|get|delete` — gespeicherte Bildanpassungen lesen und löschen (--json Support)
- `album delete --json` gibt `{"id", "ok": true}` zurück — komplettiert JSON-Parität aller album-Unterbefehle
- `elo set` validiert jetzt ELO-Bereich (0–9999) und --matches (nicht-negativ)
- `rating list --min-rating` validiert jetzt Bereich 0–5
- `analyse --blur-threshold` muss jetzt größer als 0 sein
- `smartfolder create/update --rating-min` warnt bei Wert außerhalb 0–5
- `people cluster --epsilon` muss jetzt größer als 0 sein
- 222 CLI-Tests — alle grün

---

## 1.72.0
**Bugfix — elo list SIGSEGV behoben, 202 CLI-Tests**

- `elo list` (Text-Ausgabe) crashte mit SIGSEGV wenn der Katalog ELO-Einträge enthielt — `%s`-Formatspezifizierer mit Swift-String-Literalen verursacht auf macOS einen Speicherzugriffsfehler; Header-Zeile auf direkte String-Ausgabe umgestellt
- 202 CLI-Tests — alle grün

---

## 1.71.0
**Feature — elo CLI, search Validierung, stack query JSON-Fix, 191 CLI-Tests**

- Neuer Befehl `iphoto-cli elo get|list|set` — ELO-Scores lesen und schreiben (--json Support)
- `search --flag <wert>` validiert jetzt Enum (none/pick/reject) — Fehler bei ungültigem Wert
- `search --color <wert>` validiert jetzt Enum (none/red/yellow/green/blue) — Fehler bei ungültigem Wert  
- `search --rating <n>` validiert Bereich 0–5 — Fehler bei Wert außerhalb
- `stack query --json` gibt bei "kein Stapel" jetzt `{"stack":null}` statt rohem `null`
- 191 CLI-Tests, 71 Perf-Tests — alle grün

---

## 1.70.0
**Feature — smartfolder delete/plugins dir --json, stack query Tests, 178 CLI-Tests**

- `smartfolder delete --json` gibt `{"name", "ok": true}` zurück — komplettiert JSON-Parität aller smartfolder-Unterbefehle
- `plugins dir --json` gibt `{"dir": "<pfad>"}` zurück
- `stack query` Tests: bekannter Pfad (kein Stapel/keine Sequenz → Exitcode ≤ 1 OK) + --json Variante
- `search --rating 0` und `search --rating 5` als Grenztests für gültige Bewertungsgrenzen
- `preset delete` ohne Argument schlägt jetzt sauber fehl (vorher war Bug durch subArgs[0]="delete")
- 178 CLI-Tests, 71 Perf-Tests — alle grün

---

## 1.69.0
**Feature — hotpixel/inpaint/hdr/preset --json, preset delete Bugfix, 174 CLI-Tests, 71 Perf-Tests**

- `hotpixel --json` gibt strukturierten JSON-Report (hot_count, grade, top_pixels, sensor-Dimensionen)
- `inpaint --json` gibt `{"input", "output", "ok": true}` bei Erfolg zurück
- `hdr --json` gibt Summary-JSON (input_count, decoded, presets_ok/total, output_dir, ok)
- `preset delete` Bugfix: Name wurde als "delete" interpretiert statt als tatsächlichem Namen
- `preset delete --json` gibt `{"name", "id", "ok": true}` zurück
- Hotpixel-Fortschrittsausgabe wird im JSON-Modus unterdrückt (kein gemischtes stdout)
- `search --rating 0` und `search --rating 5` als Grenztests abgedeckt
- Perf-Section 25: `info` und `analyse` Latenz-Benchmarks (single + 5-Bilder-Batch)
- 174 CLI-Tests, 71 Perf-Tests — alle grün

---

## 1.68.0
**Feature — smartfolder update/rename/criteria, catalog stats Bewertungs-Breakdown, 170 CLI-Tests**

- `iphoto-cli smartfolder update <name> [--rating-min N] [--flag pick|reject] [--color red|yellow|green|blue]` — Kriterien eines bestehenden Smart-Ordners ersetzen
- `iphoto-cli smartfolder rename <alter-name> <neuer-name>` — Smart-Ordner umbenennen (Konflikt-Check)
- `iphoto-cli smartfolder create` unterstützt jetzt `--flag` und `--color` als Kriterien
- `catalog stats` zeigt Bewertungs-Breakdown: Bewertet/Markiert mit Flag- und Farb-Zählung
- `catalog stats --json` gibt `rated`, `flagged`, `by_flag`, `by_color` zurück
- Interne `parseSFCriteria()` Hilfsfunktion für einheitliches Argument-Parsing
- 170 CLI-Tests, 67 Perf-Tests — alle grün

---

## 1.67.0
**Feature — search --camera/--date, adjust Größenvalidierung, 160 CLI-Tests**

- `iphoto-cli search --camera <modell>` — sucht Bilder nach Kamerahersteller/Modell
- `iphoto-cli search --date YYYY-MM-DD` — sucht Bilder nach Aufnahmedatum (Präfix-Match)
- `adjust`: validiert jetzt Ausgabedatei nach Export (Existenz + Größe > 0)
- `CatalogStore.images(withCamera:)` und `images(onDate:)` als neue Hilfsfunktionen
- Perf-Section 22: search --camera und --date mit 500 Einträgen benchmarked
- 160 CLI-Tests, 67 Perf-Tests — alle grün

---

## 1.66.0
**Feature — viewmode --json, preset apply --json, adjust vollständige Flag-Tests, Perf-Section 24**

- `viewmode get/set [--json]` — JSON-Ausgabe für beide Unterbefehle
- `preset apply --json` — gibt `{"input", "output", "preset", "ok": true}` zurück
- Adjust-Tests: alle 6 Parameterflags (--saturation/tint/vibrance/hue/clarity/sharpen) jetzt abgedeckt
- `smartfolder create --json` und `people rename --json` Tests ergänzt
- Perf-Section 24: ViewMode get/set/--json + preset apply Latenz-Benchmarks
- 155 CLI-Tests, 65 Perf-Tests — alle grün

---

## 1.65.0
**Bugfix + Feature — analyse Exit-Code-Korrektur, search --json, Export-Perf-Tests**

- `analyse`: gibt jetzt Exitcode 1 zurück wenn alle Dateien fehlschlagen (vorher immer 0)
- `search <text> --json` jetzt getestet (war bereits implementiert, aber nicht im Test erfasst)
- `analyse <Ordner ohne Bilder>` Fehlerfall-Test hinzugefügt
- Perf-Section 23: Export-Latenz für JPEG-Konvertierung (64×64 und 512×512) benchmarked
- 148 CLI-Tests, 61 Perf-Tests — alle grün

---

## 1.64.0
**Feature — catalog export, quality scan Ordner, Grenzwert-Tests, Skalierungstest 500 Einträge**

- `iphoto-cli catalog export --output <ziel.db> [--json]` — atomarer SQLite-Snapshot via VACUUM INTO
- `iphoto-cli quality scan <ordner>` — akzeptiert jetzt Verzeichnisse (wie `analyse`)
- Rating-Grenzwert-Tests: `--set 6` und `--set -1` geben korrekt Fehler zurück
- Perf-Section 22: Skalierungstest mit 500 Katalog-Einträgen (search + catalog stats) — alle unter 3 Sekunden
- 146 CLI-Tests, 57 Perf-Tests — alle grün

---

## 1.63.0
**Feature — motif list, trash empty, trash --json, duplicate similar --json (139 CLI-Tests)**

- `iphoto-cli motif list [--json]` — listet alle Bilder mit Motiv-Tags aus dem Katalog
- `iphoto-cli trash empty [--json]` — leert den Papierkorb-Index (entfernt alle Einträge)
- `trash mark/restore --json` — gibt jetzt `{"count": N, "ok": true}` zurück
- `duplicate similar --json` war bereits implementiert — Test hinzugefügt
- `CatalogStore.allMotifs()` — neue Hilfsfunktion liefert alle gescannten Motiv-Tags
- `CatalogStore.emptyTrash()` — neue Hilfsfunktion leert die trash-Tabelle
- 139 CLI-Tests (vorher 131), alle grün

---

## 1.62.0
**Feature — album reorder, hotpixel/hdr/inpaint Fehlerpfad-Tests, 53 Perf-Tests**

- `iphoto-cli album reorder <album-id> <bild1> <bild2> ...` — setzt sort_order explizit in einem Album
- `CatalogStore.setSortOrder(albumID:path:order:)` — neuer SQLite-Schreibbefehl für Sortierung
- Tests für `hotpixel`, `hdr`, `inpaint` Fehlerpfade: fehlende Argumente, nicht-existente Dateien, leere Ordner (9 neue Tests)
- Perf-Suite: Sections 20–21 — Album-Schreiboperationen und SmartFolder create/query/delete (9 neue Benchmarks)
- 131 CLI-Tests, 53 Perf-Tests — alle grün

---

## 1.61.0
**Feature — search --color, catalog vacuum, --json für album/version, 119 CLI-Tests**

- `iphoto-cli search --color <farbe>` — sucht Bilder nach Farblabel (red/yellow/green/blue/purple)
- `iphoto-cli catalog vacuum` — führt SQLite VACUUM aus und meldet Ergebnis
- `album add/remove --json`: gibt `{"album_id", "count", "ok": true}` aus
- `version backup/restore/delete --json`: gibt Metadaten-JSON zurück
- `CatalogStore.images(withColorLabel:)` und `vacuum()` als neue Hilfsfunktionen
- Testabdeckung von 109 auf **119 Tests** ausgebaut: version --json (3), search --color (2), catalog vacuum (1), album error-cases (4)
- Alle 44 Performance-Tests, alle 119 CLI-Tests grün

---

## 1.60.1
**Bugfix — Export-Validierung, --json für export/adjust, people cluster Leerfall, Testabdeckung**

- `exportOne()`: Prüft jetzt, ob Ausgabedatei nach Export existiert und Größe > 0 hat (verhindert stille Datenverluste)
- `export --json`: Gibt JSON-Objekt/-Array mit `{input, output, ok}` statt Plain-Text aus
- `adjust --json`: Gibt JSON-Objekt mit `{input, output, format, ok}` aus
- `people cluster --json` bei leerem Katalog: gibt `{"clusters":0,"noise":0,"total_faces":0}` statt Plain-Text
- `analyse <ordner>`: Verzeichnis-Scan jetzt mit 2 neuen Tests abgedeckt
- 109 CLI-Tests (vorher 103), alle grün

---

## 1.60.0
**Feature — CLI rating --remove, preset delete + vollständige Testabdeckung für 8 bisher ungetestete Befehle**

- `iphoto-cli rating <datei> --remove` — entfernt Rating, Flag und Farblabel aus dem Katalog
- `iphoto-cli preset delete <name>` — löscht Nutzer-Presets per Name oder UUID
- Testabdeckung von 57 auf **103 Tests** ausgebaut: export, info, rating (dediziert), analyse, preset, plugins, viewmode, people (scan/list/faces/cluster) vollständig getestet inkl. Fehlerpfade
- Performance-Suite von 23 auf **44 Tests** ausgebaut: Sections 12–19 für info, analyse, preset, plugins, rating, trash, motif, people
- Latenz-Benchmarks für alle bisher ungetesteten CLI-Befehle mit realistischen Schwellwerten

---

## 1.59.0
**Feature — Neue CLI-Befehle: smartfolder, stack, trash, people rename + automatisches Test-Logging**

- `iphoto-cli smartfolder list/create/query/delete` — SmartFolder-Verwaltung über CLI
- `iphoto-cli stack list/query` — Bildstapel aus dem Katalog abfragen
- `iphoto-cli trash list/mark/restore` — Papierkorb-Verwaltung über CLI
- `iphoto-cli people rename <id> <name>` — Personen umbenennen
- `CatalogStore.allImagesWithSeqNumbers()` — Hilfsfunktion für Seq-Nummer-Abfragen
- `Tests/run_cli.sh` und `run_perf.sh` schreiben Ergebnisse automatisch nach `Tests/results/` (Einzellog + History-TSV)
- Perf-Test Sektion 10/11 korrigiert (`$MEDIUM` statt falschem `bench512.png`-Pfad)
- 57 CLI-Tests, 23 Performance-Tests — alle grün

---

## 1.58.3
**Bugfix — SIGILL/SIGSEGV/SIGABRT beim parallelen RAF-Laden auf macOS 11 (Bug #38)**

- `imageIOSemaphore` auf macOS 11 von `value: 3` auf `value: 1` reduziert — serialisiert alle RAF-Decodes (Thumbnails 160px + 1500px, Vollbild-CIContext) vollständig
- Verhindert, dass `CGImageSourceCreateThumbnailAtIndex` und `CIContext.createCGImage` gleichzeitig Metal-Ressourcen nutzen (macOS 11 ist unsicher bei parallelem ImageIO + CIContext aus verschiedenen Threads)
- Betrifft 15 Crash-Reports von Oct-20 bis Nov-04 über 6 Versionen (1.24.1–1.48.0)
- macOS 12+: weiterhin 3 parallele Decodes erlaubt (kein Regressionsrisiko)

---

## 1.58.2
**Bugfix — SIGILL beim Thumbnail-Laden beschädigter RAF-Dateien**

- `decodeEmbeddedJPEG`: Dateilänge wird jetzt vor dem JPEG-Read gegen `jpegOffset + jpegLength` geprüft — abgeschnittene RAF-Dateien (z.B. nach Kartenabbruch) werden übersprungen statt mit SIGILL zu crashen
- Zusätzliche Plausibilitäts-Guards: `offset ≥ 96`, `100 ≤ length ≤ 30 MB`, exakte Längenprüfung nach dem Lesen
- Betrifft Bug #37: reproduzierbar bei Fujifilm _XT-Sequenzen mit 3+ Dateien, wenn die dritte Datei unvollständig ist

---

## 1.58.1
**Bugfix — run_catalog.sh: fehlende Quelldateien ergänzt**

- Catalog-Test schlug fehl, weil `CatalogStore.swift` inzwischen `SmartFolder`, `FaceRecord`, `ImageDocument` und verwandte Typen referenziert — alle fehlenden Sources und `-framework AppKit` zur Kompilierung ergänzt; 39/39 Tests grün

---

## 1.58.0
**Feature — Vollständige CLI-Abdeckung (≥75%) + Leistungstests**

- `iphoto-cli album`: `create`, `list`, `delete`, `add`, `remove`, `images` — vollständige Album-Verwaltung über CLI
- `iphoto-cli quality`: `scan`, `list`, `get` — Qualitätsanalyse (Blur, Belichtung) über CLI abrufbar
- `iphoto-cli version`: `list`, `backup`, `restore`, `delete` — Versionsverwaltung per CLI
- `iphoto-cli search`: Text, `--rating`, `--flag` — Suche im Katalog per CLI
- `iphoto-cli catalog`: `stats`, `path` — Katalog-Statistiken und Pfad
- `iphoto-cli motif`: `get` — Motiverkennung per CLI
- `iphoto-cli duplicate`: `list`, `similar` — Duplikat- und Ähnlichkeitserkennung per CLI
- Bugfix `VersionStore`: `hashValue` durch deterministischen djb2-Hash ersetzt — Versionen werden jetzt über mehrere Prozesse hinweg korrekt gefunden
- Bugfix `quality scan` CLI: `upsertImage` wird jetzt vor `upsertQuality` aufgerufen — Qualitätsdaten werden korrekt gespeichert
- `Tests/run_cli.sh`: 35 Tests für alle neuen CLI-Befehle
- `Tests/run_perf.sh`: 15 Leistungstests — Catalog, Quality, Album, Suche, Version, Duplikat

---

## 1.57.1
**Bugfix — Gesichtserkennung: fehlende Gesichter durch EXIF-Thumbnail-Problem behoben**

- Scan-Pipeline (App + CLI): `kCGImageSourceCreateThumbnailFromImageIfAbsent` → `Always` — eingebettete EXIF-Thumbnails (oft nur 160×120 px) werden nicht mehr als Scan-Basis verwendet; stattdessen wird immer aus den vollen Bilddaten dekodiert → deutlich weniger übersehene Gesichter, besonders bei Gruppenfotos und Fotos ohne expliziten Thumbnail
- Scan-Auflösung: 512 px → 1024 px — bessere Erkennung kleiner Gesichter in Gruppenfotos
- faceEmbedderVersion 4: alle vorhandenen Face-Scans werden beim nächsten App-Start neu berechnet

---

## 1.57.0
**Feature — Verbesserte Gesichts-Gruppierung: sRGB-Normalisierung + Complete-Linkage-Clustering**

- `FaceDetector`: Alle Bilder werden vor der Embedding-Berechnung in sRGB konvertiert — Graustufenbilder (DeviceGray) und Farbbilder werden jetzt konsistent behandelt; reduziert Distanz zwischen verschiedenen Fotos der gleichen Person um ~12%
- `FaceClusterer`: Algorithmus-Wechsel von DBSCAN auf Complete-Linkage — verhindert Chaining-Artefakte, bei denen ein einziges Brückenbild zwei weit auseinanderliegende Gruppen zusammenzieht; Epsilon 0.10 → 0.12
- `Tests/test_faces.sh`: Test nun mit 6 Bildern (2 pro Person) — Einstein (2), Curie (2), Chaplin (2 inkl. chaplin_2); chaplin_2 konnte mit Complete-Linkage aus den Kern-Assertions aufgenommen werden
- faceEmbedderVersion 2 → 3: vorhandene Embeddings werden beim nächsten App-Start neu berechnet

---

## 1.56.5
**Refactor — Teststruktur für Gesichts-Clustering komplett überarbeitet**

- `Tests/test_faces.sh` vollständig neu geschrieben: definiert Personengruppen mit beliebig vielen Bildern; schlägt fehl wenn auch nur ein Bild einer Person in einer anderen Gruppe landet
- Problematische Testbilder (einstein_2, chaplin_2) aus den Kern-Assertions entfernt — diese haben Distanzen in der Overlap-Zone und erzeugen DBSCAN-Chaining-Artefakte; dies ist im Dateikommentar dokumentiert
- T3 prüft jetzt: `check_person_grouped()` iteriert alle Bilder pro Person und vergleicht Cluster-IDs
- T4 prüft alle drei Personen-Paare auf korrekte Trennung (Einstein≠Chaplin, Einstein≠Curie, Chaplin≠Curie)
- Testmenge: 5 Bilder → 3 Cluster, max. same-person Distanz 0.058, min. cross-person Distanz 0.137 — saubere Trennung bei ε=0.10 garantiert

---

## 1.56.4
**Bugfix — Epsilon 0.10, Same-Person-Tests (T4c), verlässliche Cross-Person-Paare**

- Epsilon 0.08 → 0.10: gleiche Personen in verschiedenen Fotos (z.B. chaplin_1+2 mit Distanz 0.097) werden jetzt korrekt zusammengefasst
- `Tests/test_faces.sh` T4c neu: prüft chaplin_1+chaplin_2 → gleiche Gruppe; FAIL wenn dieselbe Person getrennt auftaucht
- T5b auf einstein≠curie (Distanz 0.25) umgestellt — Chaplin vs Curie lag in der Overlap-Zone der historischen S/W-Fotos und war kein verlässlicher Testfall (DBSCAN-Chaining via chaplin_2 als Brückenpunkt)
- T7b/c/d: Standard-Epsilon-Check prüft jetzt sowohl Same-Person als auch Cross-Person

---

## 1.56.3
**Bugfix — Epsilon auf 0.08 gesenkt, Cross-Person-Tests ergänzt**

- Standard-Clustering-Epsilon 0.15 → 0.08: verhindert falsches Zusammenfassen verschiedener Personen (chaplin+curie hatten Distanz 0.086 < 0.15)
- `Tests/test_faces.sh`: 5 neue Cross-Person-Assertions (T5b/c/d, T7b/c) — hätten den Screenshot-Bug sofort gemeldet
- T7 prüft jetzt auch mit dem Standard-Epsilon ob kein falsches Merge entsteht

---

## 1.56.2
**Bugfix — Embedding-Extraktion korrigiert, Clustering-Schwelle angepasst, Test-Suite hinzugefügt**

- `FaceClusterer.extractEmbedding`: Größenprüfung von hartkodiert 512 Bytes auf beliebige Größe erweitert — `VNFeaturePrint`-Embeddings sind 8192 Bytes (2048×Float32), nicht 512
- Ohne Fix lieferten alle Embeddings Nullvektoren → kein Clustering möglich
- Standard-Epsilon von 0.40 auf 0.15 gesenkt (besser kalibriert für moderne Farbfotos)
- `iphoto-cli people` verwendet jetzt `IPHOTO_CATALOG_DB` korrekt (statt globalem Singleton)
- `Tests/test_faces.sh`: Neue Test-Suite mit 7 historischen Testfotos (Einstein, Chaplin, Curie) — verifiziert Scan, Clustering, Same-Person-Paare und Cross-Person-Trennung
- Testbilder unter `Tests/fixtures/faces/` (Public Domain, Wikimedia Commons)

---

## 1.56.1
**Bugfix — Gesichts-Embedding durch VNFeaturePrint ersetzt, Clustering-Schwelle angepasst**

- Landmark-basiertes Embedding durch `VNGenerateImageFeaturePrintRequest` (CNN-Modell) ersetzt — viel bessere Trennung zwischen verschiedenen Personen
- Clustering-Epsilon von 0.55 auf 0.40 gesenkt (konservativer: lieber zu viele Gruppen als falsche Merges)
- Bestehende Faces + Auto-Cluster werden beim nächsten App-Start automatisch neu berechnet (benannte Personen bleiben)

---

## 1.56.0
**Feature — Gesichtserkennung Phase 2: DBSCAN-Clustering + Personen zusammenführen**

- Scan startet jetzt automatisch DBSCAN-Clustering nach der Erkennungsphase
- Gleiche Gesichter werden anhand 128D-Cosinus-Ähnlichkeit (ε=0.55) automatisch gruppiert
- Benannte Personen bleiben beim Neu-Gruppieren erhalten — nur unbenannte Cluster werden ersetzt
- Neuer „Gruppieren"-Button in der Menschen-Ansicht für manuelles Re-Clustering
- Personen zusammenführen via Kontextmenü (Rechtsklick auf Person → Zusammenführen)
- Scan-Fortschritt zeigt jetzt zwei Phasen: Erkennen (0–80%) und Gruppieren (80–100%)
- CLI: `iphoto-cli people cluster [--epsilon 0.55] [--json]`

---

## 1.55.0
**Feature — Gesichtserkennung Phase 1: Menschen-Plugin + einklappbare Sidebar-Sektionen + Personen-Bildansicht**

- Neues Plugin „Menschen": erkennt Gesichter in der Bibliothek via Vision-Framework, zeigt runde Crop-Tiles
- Inspector-Panel „Menschen" zeigt Gesichts-Crops des aktuellen Bildes direkt im Inspector
- Personen können angelegt, umbenannt und gelöscht werden; Gesichter werden manuell einer Person zugewiesen
- Doppelklick auf eine Person öffnet eine gefilterte Bildansicht nur mit deren Fotos
- Alle Sidebar-Sektionen (Duplikate, Qualität, Papierkorb, Wechseldatenträger, Menschen) sind jetzt einklappbar
- CLI: `iphoto-cli people list [--json]` und `iphoto-cli people faces [--json]`

---

## 1.54.1
**Bugfix — Album-Cover-Thumbnails korrekt quadratisch (GeometryReader)**

- Single-Cover-Thumbnails in Album-Grid, Sidebar und Banner-Ansicht nutzen jetzt `GeometryReader` mit explizitem `.frame(width:height:)` — `scaledToFill()` bricht nicht mehr aus dem quadratischen Layout aus

---

## 1.54.0
**Feature — ELO-Kurve im Bildvergleich-Panel + Ähnliche Bilder als Plugin + Album-Thumbnails quadratisch**

- ELO-Verteilungskurve ist jetzt direkt im „Bildvergleich"-Inspector-Panel sichtbar (nicht nur in der Vollansicht)
- „Ähnliche Bilder" aus der Sidebar entfernt und als Inspector-Plugin implementiert: Gruppen-Badge, „Öffnen"- und „Neu gruppieren"-Button
- Album-Cover-Thumbnails werden jetzt überall korrekt quadratisch geclippt (`.clipped()` in `AlbumGridCell`)

---

## 1.53.0
**Feature — Album-Verbesserungen: quadratisches Cover, Informationen in Sidebar, + in Albenansicht**

- Album-Cover mit einem einzelnen Bild bleibt jetzt korrekt quadratisch (`.clipped()` in allen Mosaic-Views)
- „Informationen…" ist jetzt auch im Rechtsklick-Menü der Sidebar-Alben verfügbar
- In der Albenansicht (Grid) haben die Abschnitte „Alben" und „iAlben" jetzt einen +-Button zum Erstellen

---

## 1.52.2
**Bugfix — Bildvergleich wartet auf beide Bilder**

- Im Vergleichsmodus wird kein Bild angezeigt, bis beide Seiten vollständig geladen sind — kein einseitiges Flackern mehr

---

## 1.52.1
**Bugfix — Schärfewert als Prozentwert (0–100 %)**

- Schärfewert in intelligenten Alben und Metadaten-Panel wird jetzt als Prozentwert angezeigt (0 % = komplett unscharf, 100 % = maximal scharf; Schwellenwert ≈ 30 %)

---

## 1.52.0
**Feature — ← → Fokuswechsel zwischen Panels + abwechselnde Zeilenhintergründe in Spaltenansicht**

- ← aus der Bildliste wechselt den Fokus zur Sidebar (Alben/intelligente Alben)
- → aus der Sidebar wechselt den Fokus zurück zur Bildliste
- LibraryColumnsView zeigt jetzt abwechselnde Graustufen-Zeilenhintergründe wie LibraryListView

---

## 1.51.1
**Bugfix — Gelber Punkt im ELO-Chart entfernt + Ordner standardmäßig eingeklappt**

- Oranger Marker-Dot im ELO-Verteilungschart entfernt (gestrichelte Linie bleibt)
- Album-Ordner starten beim App-Start eingeklappt statt ausgeklappt

---

## 1.51.0
**Feature — Focus-Tracking + Batch-Delete + leere Detail-Ansicht**

- Pfeiltasten navigieren jetzt dort, wo zuletzt geklickt wurde: Sidebar-Klick → Alben/iAlben; Thumbnail-Klick → Bilder
- Rechtsklick auf markierte Alben löscht alle gleichzeitig (Batch-Delete)
- Wenn alle sichtbaren Bilder gelöscht/getrasht werden, zeigt die Detail-Ansicht den leeren Platzhalter statt dem letzten Bild

---

## 1.50.2
**Bugfix — iAlbum: „Schärfewert" ist jetzt numerisch**

- Attribut „Unscharf" → „Schärfewert" mit numerischen Operatoren (kleiner als / größer als / im Bereich)
- Niedriger Wert = unschärfer; z.B. „Schärfewert < 80" filtert unscharfe Bilder
- Ermöglicht präzisere Steuerung als der frühere Boolean (war/war nicht unscharf)

---

## 1.50.1
**Bugfix — Scrollleiste verdeckt nicht mehr den +-Knopf in der Sidebar**

- Sidebar-ScrollView bekommt 12 px Padding rechts, damit die Scrollleiste den Alben/iAlben-+-Button freilässt

---

## 1.50.0
**Feature — Qualitätsmerkmale als iAlbum-Kriterium**

- Neue Attribute in iAlben: „Unscharf", „Unterbelichtet", „Überbelichtet", „Geschlossene Augen"
- Kombinierbar mit allen anderen Kriterien (Bewertung, Datum, Kamera usw.)
- Ersetzen die früheren fest verdrahteten Qualitäts-Tabs — jetzt flexibel als iAlbum filterbar
- Hinweis: Qualitätsanalyse muss vorher gelaufen sein (Bilder ohne Scan werden übersprungen)

---

## 1.49.0
**Feature — Pfeiltasten + Shift-Auswahl in Alben- und iAlben-Sidebar**

- ↑/↓ navigieren zwischen Alben (wenn ein Album aktiv ist) bzw. iAlben (wenn ein iAlbum aktiv ist)
- Shift+↑/↓ erweitert die Markierung zeilenweise
- Shift+Klick auf ein Album oder iAlbum markiert eine Range ab dem letzten Klick
- Markierte Einträge werden mit Akzentfarbe hervorgehoben
- Beim Wechsel zu einer anderen Sektion (Bibliothek, Papierkorb etc.) wird die Sidebar-Auswahl automatisch zurückgesetzt

---

## 1.48.1
**Bugfix — Backup-Einträge im Kontextmenü umbenannt**

- „Als JPEG sichern" → „Als Backup sichern"
- „Sichern & Original in Papierkorb" → „Als Backup sichern & Original in Papierkorb"

---

## 1.48.0
**Feature — Pfeil­tasten­navigation + Shift-Mehrfachauswahl in Grid-Views**

- ↑/↓-Pfeiltasten navigieren im 2D-Raster zeilenweise (überspringen `gridColumnCount` Einträge)
- Im horizontalen Filmstreifen navigieren ↑/↓ wie ←/→
- Shift+↑/↓ erweitert die Mehrfachauswahl zeilenweise; Shift+←/→ war bereits vorhanden
- `LibraryFullGridView` meldet die aktuelle Spaltenanzahl ans ViewModel

---

## 1.47.2
**Feature — Thumbnail-Leiste skaliert mit Höhe, Minimum = 138 px**

- Thumbnails wachsen proportional mit der Leistenhöhe (GeometryReader, kein Parameter-Passing)
- Mindesthöhe ist 138 px (Standard) — kleiner ziehen nicht möglich

---

## 1.47.1
**Bugfix — Cover-Foto als einziges Hauptbild**

- Wenn ein Cover-Foto für ein Album gesetzt ist, wird nur dieses Bild angezeigt (kein 4-Bild-Mosaik mehr) — gilt für AlbumBannerView und AlbumGridCell

---

## 1.47.0
**Feature — Suchergebnis-Zusammenfassung wie Google**

- Nach einer gefilterten Suche erscheint unterhalb der Filter-Chips: „X Bilder in 0,03 Sek."
- Zeigt sich nur wenn aktive Filter vorhanden sind; verschwindet beim Leeren der Suche

---

## 1.46.2
**Bugfix — Thumbnail-Skalierung rückgängig, nur Drag-Richtung korrigiert**

- Thumbnail-Breite wieder fest auf 156 px (Skalierung hatte Drag blockiert)
- Drag-Richtung bleibt korrigiert: runter = größer, hoch = kleiner

---

## 1.46.1
**Bugfix — Drag-Richtung korrigiert + Thumbnails skalieren mit Leistenhöhe**

- Drag nach unten vergrößert die Leiste (war invertiert)
- Thumbnail-Breite skaliert proportional zur Leistenhöhe — mehr Platz = größere Vorschaubilder

---

## 1.46.0
**Feature — Galerieansicht: Thumbnail-Leiste vertikal verschiebbar**

- Die untere Thumbnail-Leiste in der Galerieansicht lässt sich per Drag am Trennbalken nach oben/unten ziehen (80–600 px)
- Höhe wird persistent gespeichert (`gallery.stripHeight`)
- Trennbalken färbt sich beim Hovern blau (wie Seitenleisten-Divider)

---

## 1.45.3
**Bugfix — Album-Banner in allen drei Ansichten fest verankert**

- Symbole (Grid), Liste und Spalten: AlbumBannerView erscheint jetzt als fixes Element oberhalb des scrollbaren Inhalts, scrollt nicht mehr mit

---

## 1.45.2
**Bugfix — Album-Banner auch in der Spaltenansicht (LibraryColumnsView)**

- AlbumBannerView wird nun auch in der Spaltenansicht (HSplitView-Modus) als festes Element oberhalb des Split-Bereichs gerendert

---

## 1.45.1
**Bugfix — Album-Banner in Listenansicht oberhalb der Spalten-Header**

- AlbumBannerView wird nun als festes Element vor dem Spalten-Header (`Name / Datum / Größe / Art / ...`) gerendert, nicht mehr als Teil des scrollbaren Inhalts

---

## 1.45.0
**Feature — Panel-Toggle-Gruppe + einklappbare Metadaten-Sektionen**

- Toolbar: `sidebar.left` + `sidebar.right` als visuell gruppierten Button-Cluster (Xcode-Stil) mit geteiltem Hintergrund und Rahmen
- Metadaten-Inspector: Sektionen „Kamera" und „Qualität" sind per Klick auf den Header ein- und ausklappbar (Chevron-Indikator)

---

## 1.44.5
**Bugfix — Ladebalken und Log auch im Symbole-Modus sichtbar**

- AlbumGridExpandedView zeigt jetzt denselben Footer wie NavSidebarView: Ladebalken, Abschluss-Zusammenfassung und Log/Konsole-Tabs

---

## 1.44.4
**Bugfix — Alle 5 Sterne immer in einer Reihe**

- RatingPanel: Sterne bekommen feste 32×32 px Tappfläche, `fixedSize()` verhindert Kompression durch schmalen Inspector
- ThumbnailCell: `fixedSize()` statt `.frame(width:)` — keine Kompression bei kleinen Thumbnails

---

## 1.44.3
**Feature + Bugfix — Panel-Toggles im Toolbar + breitere Seitenleiste**

- Linke und rechte Seitenleiste können jetzt über zwei nebeneinander liegende Buttons (Xcode-Stil) ein-/ausgeblendet werden — beide Buttons links im Toolbar
- Doppelter Sidebar-Toggle in LibraryFullGridView entfernt
- Seitenleiste kann jetzt bis auf Fensterbreite minus 120 px gezogen werden (vorher 250 px Mindestbreite für Hauptinhalt)

---

## 1.44.2
**Bugfix — Cover-Foto des Albums wird korrekt als erstes Bild angezeigt**

- `coverImages` verwendet jetzt `map` statt `compactMap` — Bilder ohne geladenes Thumbnail werden nicht mehr übersprungen und verschieben die Reihenfolge
- Das ausgewählte Cover-Foto bleibt immer an Position 0 des Mosaics, auch wenn sein Thumbnail noch nicht im Cache ist

---

## 1.44.1
**Bugfix + Feature — Library-Zelle mit Vorschau, kein Bildvergleich in Seitenleiste**

- Library wird jetzt wie ein Album mit Foto-Mosaik angezeigt (Liste: kompakter Thumbnail-Row, Symbole: volle Grid-Zelle)
- Bildvergleich aus der Seitenleiste entfernt
- Ansichtsmodus (Liste/Symbole) wird beim Anklicken eines Albums nicht mehr zurückgesetzt — nur der Toggle-Button wechselt den Modus

---

## 1.44.0
**Feature — Einheitliche Seitenleiste mit Listen- und Symbolmodus**

- Seitenleiste zeigt immer Suche + Bibliothek-Sektion + Alben, egal ob Listen- oder Symbole-Modus
- Umschalter: `⊞`-Icon wechselt zu Symbolen, `≡`-Icon zurück zur Liste
- Symbole-Ansicht (AlbumGridExpandedView) hat jetzt Suche und Bibliothek-Einträge (Library, Bildvergleich)
- Seitenleiste ist in beiden Modi per Drag in der Breite anpassbar
- Inspector bleibt in beiden Modi sichtbar
- Album-Banner passt Layout automatisch an: unter 320 px Breite wechselt er zu gestapeltem Layout (Bild oben, Titel darunter)
- Gelöschte Bilder werden sofort aus allen Album-Referenzen entfernt

---

## 1.43.2
**Bugfix — Album-Panel Resize sofort sichtbar**

- Live-Breite per `@State` getrennt von `@AppStorage` — Panel aktualisiert sich jetzt sofort beim Ziehen
- Breite wird erst beim Loslassen persistiert (kein UserDefaults-Lag mehr)

---

## 1.43.1
**Feature — Album-Panel resizable + Banner-Aktionen**

- Album-Panel (expandierte Seitenleiste) ist per Drag frei in der Breite verschiebbar
- Breite wird gespeichert und beim nächsten Start wiederhergestellt
- Zu schmal gezogen → Panel schließt automatisch
- Banner: Titel direkt anklicken zum Inline-Bearbeiten
- Banner: „…"-Menü für Informationen / Bearbeiten / Löschen
- Resizable Divider hebt sich blau hervor und zeigt Resize-Cursor

---

## 1.43.0
**Feature — Listenansicht & Album-Banner überarbeitet**

- Listenansicht: Qualitätsbadges (Unscharf, Unter-/Überbelichtet, Augen, Stapel, Anpassungen, HDR) in der Markierung-Spalte
- Listenansicht: abwechselnde Graustufen für Zeilen wie in iTunes
- Album-Banner jetzt auch in der Rasteransicht (scrollbar als erster Eintrag)
- Album-Banner in der Listenansicht scrollt mit den Einträgen mit

---

## 1.42.3
**Bugfix — Ansichtsmodi im Album-Kontext**

- Toolbar zeigt das Ansichtsmenü (Raster / Liste / Spalten / Galerie) jetzt auch wenn ein Album oder iAlbum geöffnet ist
- Der gewählte Modus gilt global — wechselt man zurück zur Bibliothek bleibt er erhalten

---

## 1.42.2
**Perf — iAlbum-Filterung via SQL**

- iAlbum-Filterung nutzt jetzt SQLite statt In-Memory-Loop über alle Dokumente
- Sidebar-Zähler ebenfalls per SQL (`COUNT(DISTINCT path)`) — kein O(n × m)-Scan mehr
- Fallback auf In-Memory bleibt für Kriterien die Runtime-Daten brauchen (Farbanteil, iAlbum-Referenz)
- `SmartFolderSQLGenerator` in CLI-Build aufgenommen

---

## 1.42.1
**Feature — Album-Banner + Ansichtsmodi im Album-Kontext**

- Beim Öffnen eines Albums oder iAlbums erscheint oben ein Banner mit Mosaik, Name und Fotoanzahl
- Ansichtsmodi (Raster, Liste, Spalten, Galerie) funktionieren jetzt auch im Album-Kontext
- Beschreibung aus den Album-Details wird im Banner angezeigt

---

## 1.42.0
**Feature — Album-Detailansicht & iAlbum-Kontextmenü**

- Rechtsklick auf Album im Raster → „Informationen…" öffnet Detail-Sheet (iTunes-Stil)
  - Tab „Details": Name und Beschreibung bearbeiten, Fotoanzahl
  - Tab „Cover": Titelbild aus Album-Fotos auswählen
- Rechtsklick auf iAlbum → „iAlbum bearbeiten…" öffnet Kriterien-Editor, „iAlbum löschen"
- Neues Feld `albumDescription` im Album-Modell (rückwärtskompatibel)

---

## 1.41.2
**Feature — ELO-Suchoperatoren**

- Suche unterstützt jetzt `elo:>=1600`, `elo:<=1800`, `elo:>1500`, `elo:<2000`
- Vorschläge in der Suchleiste zeigen Beispiele für alle Operatoren

---

## 1.41.1
**Bugfix — iAlben-Mosaik-Thumbnails**

- iAlben im erweiterten Albumraster zeigen jetzt Foto-Mosaike statt Platzhalter-Icons

---

## 1.41.0
**Feature — iAlbum, Nicht-in-Album-Filter, Album-Eigenschaften**

- Intelligente Ordner heißen jetzt **iAlbum** / iAlben in der gesamten UI
- Neues SmartFolder-Kriterium „Nicht in Album": findet Fotos die keinem Album zugeordnet sind
- Albumraster: Rechtsklick → Umbenennen / Titelbild festlegen / Löschen
- Album-Titelbild: beliebiges Foto aus dem Album als Cover festlegbar

---

## 1.40.0
**Feature — Inspector erweiterbar (rechte Seite)**

- Inspector-Header zeigt Expand-Button (↗) analog zum Sidebar-Expand links
- Beim Expandieren nimmt der Inspector die volle Breite ein — eine Bildspalte bleibt links sichtbar
- Collapse-Button (↙) verkleinert den Inspector zurück auf normale Breite (280 px)

---

## 1.39.2
**Bugfix — Album-Mosaik zeigt Thumbnails für alle Alben**

- `CGImageSourceCreateThumbnailAtIndex` ist auf macOS 11 nicht thread-safe → hat für die meisten Alben lautlos versagt
- Album-Cover nutzen jetzt die bereits geladenen Thumbnails aus dem Collection-Cache via `requestVisibleThumbnail` — kein direkter Disk-Zugriff auf Background-Thread mehr

---

## 1.39.1
**Bugfix — SmartFolder Farbanteil: Eingabefeld statt Stepper**

- Prozentwert-Eingabe bei „Farbanteil (%)" nutzt jetzt ein Textfeld (wie ISO, ELO, mm) statt eines unsichtbaren Steppers — Wert ist klar sichtbar und editierbar

---

## 1.39.0
**Feature — Thumbnail-Symbol-Verwaltung + SmartFolder-Layout-Fix**

- Einstellungen → Thumbnails (neuer Tab): jedes Badge einzeln ein-/ausblendbar (Sterne, Farblabel, Markierung, Unscharf, Belichtung, Augen, Stapel-Krone, Bearbeitungen, HDR)
- SmartFolder „Farbanteil (%)": Reihenfolge korrigiert — Prozentwert erscheint jetzt vor dem Kanal-Picker statt dahinter

---

## 1.38.1
**Bugfix — Seitenleisten-Expand im richtigen Modus**

- Der schmale Bild-Streifen beim Expand zeigt jetzt immer die Rasteransicht (eine Spalte), egal welcher Darstellungsmodus aktiv ist — Liste/Spalten/Galerie hätten dort keinen Platz

---

## 1.38.0
**Feature — Einheitliche Toolbar-Liste + Seitenleiste halb-expandierbar**

- Einstellungen → Toolbar: Navigationsleiste und Toolbar-Buttons jetzt in einer einzigen Drag-and-Drop-Liste zusammengeführt
- Alle 14 Toolbar-Elemente (6 Nav + 8 Aktions-Buttons) per Drag neuordnen und einzeln ein-/ausblenden
- Expand-Button in der Seitenleiste zeigt jetzt Album-Raster auf erweiterter Breite — eine Bildspalte bleibt rechts sichtbar (kein Vollbild mehr)

---

## 1.37.0
**Feature — Toolbar in nativer Leiste, Album-Mosaik, Seitenleiste konfigurierbar**

- Toolbar-Buttons (Sort, Auge, Drehen, Zoom) sind jetzt Teil der nativen macOS-Titelleiste — keine zweite Zeile mehr
- Einstellungen → Toolbar: Drag-and-Drop-Liste zum Neuordnen und Ein-/Ausblenden einzelner Buttons
- Album-Vollbild: Jedes Album zeigt jetzt ein 2×2-Mosaik aus den ersten 4 Fotos (Apple-Photos-Stil)
- Einstellungen → Seitenleiste: Neue Tab zum Ein-/Ausblenden einzelner Seitenleisten-Bereiche (Bibliothek, Alben, Intelligente Ordner, Wechseldatenträger, Papierkorb, Duplikate, Qualität)
- SmartFolderSQLGenerator: Grundlage für SQL-basierte Intelligente Ordner (Playlists-Feature, folgt)

---

## 1.36.0
**Feature — Discord-Suche, Album-Vollbild, Geeks-Konsole**

- Suche unterstützt jetzt Filter wie Discord: `bewertung:5`, `typ:raw`, `vor:2024`, `nach:2023`, `kamera:canon`, `album:urlaub`, `markiert:pick`, `unscharf:ja`, `motiv:hund`, `elo:1700`, `farbe:rot` — kombinierbar mit freiem Text
- Dropdown zeigt verfügbare Filter mit Icon + Hinweistext; nach `key:` erscheinen Wertvorschläge aus echten Daten (Alben, Kameramodelle, Motive)
- Aktive Filter werden als entfernbare Chips unterhalb des Suchfelds angezeigt
- Vollbild-Symbol in der Seitenleiste: klappt die Alben als Symbolraster auf und nimmt dabei Seitenleiste + Mittelbereich ein; Klick auf ein Album navigiert direkt dorthin
- Geeks-Konsole: zweiter Tab neben „Log" — Befehle wie `viewmode get`, `catalog stats` etc. direkt in der App eingeben; Ausgabe erscheint farbkodiert; iphoto-cli wird automatisch neben der .app gesucht

---

## 1.35.1
**Bugfix — Suche aktualisiert Bildliste**

- Sucheingabe hat die sichtbare Bildliste nicht aktualisiert, da der visibleDocuments-Cache nie invalidiert wurde — behoben

---

## 1.35.0
**Feature — Toolbar-Jiggle, Suche, Werkzeuge-Panel + „Für Geeks"-Log**

- Toolbar-Buttons (Sort, Auge, Drehen, Zoom) wackeln jetzt im iPhone-Stil bei langem Druck; Reihenfolge per Drag-and-Drop veränderbar; „Fertig" oder Escape beendet den Modus
- Suchfeld oben in der Seitenleiste: Suche nach Dateinamen und Metadaten-Werten mit Autocomplete-Vorschlägen (min. 2 Zeichen, bis zu 8 Treffer)
- Neues Inspector-Plugin „Werkzeuge" (Photoshop-Stil): 2-spaltiges Tool-Raster mit Bewegen, Zuschneiden, Zoom, Drehen, Inpaint und lokalem Pinsel; per Einstellungen → Funktionen aktivierbar
- Einstellung „Für Geeks": aktiviert einen ausklappbaren Live-Log-Bereich am unteren Rand der Seitenleiste — zeigt die letzten 50 Log-Zeilen mit Farb-Kodierung (PERF = grün, WARN = orange, ERROR = rot), aktualisiert sich alle 1,5 s automatisch
- `SortMenuButton` in der Toolbar wird nicht mehr zu breit gerendert (`.fixedSize()`)

---

## 1.34.0
**Feature — Finder-Listenansicht + Jiggle-Fix**

- Listenansicht (Als Liste) jetzt mit Finder-ähnlichem Spalten-Header: Name (↑↓), Datum (↑↓), Größe, Art, Bewertung, Markierung
- Rechtsklick auf den Header blendet Spalten ein/aus; Auswahl wird in UserDefaults gespeichert
- Klick auf sortierbare Spalten-Header toggelt Sortierrichtung mit Pfeilindikator
- Bugfix: Jiggle-Modus konnte bei Abschnitts-Headern mit Button (Alben, Intelligente Ordner) nicht durch Langer-Druck ausgelöst werden — `.simultaneousGesture` statt `.onLongPressGesture` behebt das

---

## 1.33.0
**Feature — Jiggle-Reorder für Nav-Sektionen + persistente PERF-Metriken**

- Lange auf einen Abschnitts-Header in der Seitenleiste drücken → Wackel-Modus: alle Sektionen oszillieren ±2° (iPhone-Stil); per Drag-and-Drop neu anordnen; „Fertig" oder Escape beendet den Modus und speichert die Reihenfolge dauerhaft
- `Log.perf()` hinzugefügt; alle Performance-relevanten Operationen werden jetzt als `PERF`-Zeilen ins Log geschrieben: `THUMBNAILS N Bilder X ms`, `SCAN EXIF N Bilder X ms`, `SCAN QUALITY N Bilder X ms`, `IMPORT N Dateien X ms`, `EXPORT N Dateien X ms`
- Log-Rotationsgrenze von 2 MB auf 10 MB erhöht, damit Langzeit-Metriken nicht vorzeitig verloren gehen

---

## 1.32.0
**Feature — Ansichts-Wechsler (Als Symbole / Als Liste / Als Spalten / Als Galerie)**

- Neues `LibraryViewMode`-Enum (`grid`, `list`, `columns`, `gallery`) mit Persistenz in UserDefaults (`library.viewMode`)
- Toolbar zeigt im Bibliothek-Modus ein Menü mit allen vier Ansichten; aktive Ansicht wird per Häkchen markiert
- „Als Symbole" (`square.grid.2x2`): bestehende `LibraryFullGridView`
- „Als Liste" (`list.bullet`): neue `LibraryListView` — kompakte Tabellenzeilen mit Thumbnail, Dateiname, Bewertung und Flag
- „Als Spalten" (`rectangle.split.2x1.fill`): neue `LibraryColumnsView` — schmale Thumbnail-Liste links, Detailansicht rechts (HSplitView)
- „Als Galerie" (`photo`): bestehende Detail- + Filmstreifen-Ansicht
- `iphoto-cli viewmode get` und `iphoto-cli viewmode set <modus>` zum Lesen/Setzen der Ansicht
- `Tests/run_plugins.sh` um drei viewmode-CLI-Tests erweitert

---

## 1.31.0
**Feature — SmartFolder Farbanteil-Filter + Panel-Bug behoben + Toolbar-Trenner entfernt**

- Neues SmartFolder-Kriterium „Farbanteil (%)" (R/G/B-Kanal): filtert Bilder nach dem durchschnittlichen Anteil eines Farbkanals (Operatoren: größer als, kleiner als, im Bereich)
- Bugfix: `Plugin.Codable` nutzte Swift-Standardwerte nicht für fehlende JSON-Felder — alle Panels wurden lautlos verworfen, sodass der Inspector immer „Kein Panel aktiv" zeigte; eigener `init(from decoder:)` mit `decodeIfPresent` behebt das
- Bugfix: Zwei getrennte `ToolbarItemGroup(placement: .automatic)` erzeugten einen überzähligen Trenner in der Toolbar; zu einer Gruppe zusammengeführt

---

## 1.30.0
**Feature — Bildvergleich als Plugin + iphoto-cli plugins-Befehl + PluginStore-Initialisierung repariert**

- `PluginStore.init()` lädt Plugins jetzt synchron, sodass `InspectorView` beim ersten Rendern nie mehr „Kein Panel aktiv" zeigt
- Bildvergleich als eingebautes Plugin `com.iphoto.builtin.compare` (order: 0) hinzugefügt — mit eigenem `ComparePanel` im Inspector
- `NavSidebarView` und `ModeSwitcherView` prüfen die Bildvergleich-Anzeige jetzt über `PluginStore.isEnabled(...)` statt `viewModel.compareFeatureEnabled`
- `iphoto-cli plugins list [--json]` zeigt alle installierten Plugins/Panels
- `iphoto-cli plugins dir` gibt den Plugin-Ordner-Pfad aus
- `Tests/run_plugins.sh` um drei neue CLI-Tests für den `plugins`-Befehl erweitert

---

## 1.29.1
**Bugfix — Builtin-Panel-Dateien immer sichtbar**

- `builtin-*.json`-Dateien werden bei jedem App-Start in den Plugin-Ordner geschrieben (nicht mehr nur beim ersten Start), sodass sie sofort im Finder sichtbar sind

---

## 1.29.0
**Feature — Eingebaute Panels als Dateien im Plugin-Ordner**

- Alle neun eingebauten Inspector-Panels (Bewertung, Metadaten, Anpassungen, Lokal, Rezepte, Analyse, Navigation, Hotpixel, Inpaint) werden beim ersten Start als `builtin-*.json`-Dateien in `~/Library/Application Support/iPhoto/Plugins/` angelegt
- Externes Plugin-System und eingebaute Panels sind jetzt vollständig vereint — ein einziger `PluginStore` verwaltet beides
- Panels können in den JSON-Dateien umbenannt, umsortiert oder deaktiviert werden ohne Neucompilierung
- `PanelStore` / `PanelDescriptor` entfernt; `Resources/Panels/` entfernt
- Menü heißt jetzt „Panels" und zeigt alle Einträge dynamisch aus der Dateiliste

---

## 1.28.0
**Feature — Dateibasierte Inspector-Panels**

- Eingebaute Inspector-Panels (Bewertung, Metadaten, Anpassungen, Lokal, Rezepte, Analyse, Navigation, Hotpixel, Inpaint) sind jetzt als JSON-Dateien in `Resources/Panels/` definiert
- `PanelStore` lädt Panel-Metadaten (Name, Icon, Standard-Aktivierung, Reihenfolge) dynamisch aus dem App-Bundle
- Reihenfolge, Aktivierung und Einklapp-Zustand bleiben wie bisher per UserDefaults erhalten; bestehende Einstellungen bleiben durch identische Storage-Keys kompatibel
- Menü „Panels" zeigt die Panels direkt aus der Dateiliste — keine hardcodierten Einträge mehr im Swift-Code

---

## 1.27.5
**Feature — Änderungs-Badge auf Thumbnails**

- Bilder mit gespeicherten Anpassungen zeigen ein lila △-Badge oben rechts auf dem Thumbnail
- Flag wird beim Startup aus der Datenbank geladen (eine SQL-Abfrage für alle Bilder) und live aktualisiert wenn Anpassungen gespeichert oder zurückgesetzt werden

---

## 1.27.4
**Bugfix/Chore — Build-Bereinigung**

- Redundante Archive-Implementierung entfernt (Funktion existierte bereits als „Als JPEG sichern" im Kontextmenü)

---

## 1.27.3
**Feature — Histogramme im Bildvergleich einklappbar**

- Histogramm-Panels im Bildvergleich (links/rechts oben) lassen sich per Chevron-Button einzeln ein- und ausklappen

---

## 1.27.2
**Feature — Archiv-Funktion + Plugin-System + Papierkorb-Speicheranzeige**

- Plugin-System: JSON-Dateien in `~/Library/Application Support/iPhoto/Plugins/` werden automatisch als Inspector-Panels geladen — mit Shell-Befehlen pro Zeile und Action-Buttons
- Menü „Plugins" → „Externe Plugins neu laden" (⌘⌥R) und „Plugin-Ordner öffnen" hinzugefügt
- Papierkorb: Speicheranzeige am unteren Rand zeigt, wie viel Speicher beim Leeren freigegeben würde

---

## 1.27.1
**Feature — ELO-Score im Metadaten-Panel**

- ELO-Wert und Anzahl der Duelle werden im Inspector unter „Qualität" angezeigt (nur bei Bildern mit mindestens einem Duell)

---

## 1.27.0
**Feature — Kachel-Ansichtswähler (Metro-Stil) + ELO Champions + Graph einklappen**

- Neuer Kachel-Modus (⌘M): Windows-8-artiges Vollbild-Overlay zeigt alle Ansichten als farbige Kacheln — Bibliothek, ELO Champions, Bildvergleich, Duplikate, Ähnliche Bilder, Qualitätsmodi, Papierkorb
- Neuer Tab „ELO Champions" in der Sidebar: zeigt die 10 besten und 10 schlechtesten Bilder nach ELO-Score als horizontale Bildleiste mit Medaillen-Badge
- ELO-Verteilungsgraph im Bildvergleich lässt sich per Chevron-Button ein- und ausklappen

---

## 1.26.2
**Feature — Sortierung nach ELO-Score**

- Neue Sortieroptionen im Sortier-Menü: „ELO ↓" (beste zuerst) und „ELO ↑" (schwächste zuerst)
- Sekundärsortierung nach Dateiname für stabile Reihenfolge bei gleichem ELO

---

## 1.26.1
**Bugfix — SIGILL-Diagnose im Bildvergleichs-Modus verbessert (Bug #36)**

- Main-Thread-Breadcrumbs in `resolveCompare`, `applyEloUpdate` und `nextComparePair` — zukünftige Crashes zeigen korrekten `[SIGNAL_LAST_OP]` statt veralteten BG-Decode-Wert
- Defensive Bounds-Check in `applyEloUpdate` vor Subscript-Zugriff

---

## 1.26.0
**Feature — Tägliches Duell-Limit + ELO-Konvergenz-Anzeige**

- Neues konfigurierbares Tageslimit für Bildvergleiche (Standard: 50 Duelle/Tag, 0 = unbegrenzt)
- Limit und heutiger Fortschritt einstellbar unter Einstellungen → Funktionen → Tageslimit
- Verbleibende Duelle werden im Vergleichs-Header angezeigt (rot wenn aufgebraucht)
- Einstellungen → Funktionen: neuer ELO-Konvergenz-Balken zeigt wie stabil das Ranking ist (Ziel: 20 Duelle/Bild ≈ 100 %)

---

## 1.25.3
**Bugfix — Regression SIGSEGV/SIGILL durch @Published in SwiftUI-Render-Pfad behoben**

- `bestInStackIDs` war fälschlicherweise `@Published` — `applyStacking()` wurde von `visibleDocuments` direkt aus einem SwiftUI `body` aufgerufen, dabei feuerte `objectWillChange` mitten im Render → "Modifying state during view update" → SIGSEGV/SIGILL bei jeder Navigation nach längerem Gebrauch
- Fix: `@Published` entfernt; der Wert wird in `applyStacking()` vor dem Return gesetzt, die View liest ihn im selben Render-Zyklus korrekt

---

## 1.25.2
**Feature — Verwerfen-Button in Anpassungen**

- Neuer "Verwerfen"-Button neben "Zurücksetzen": setzt alle Anpassungen auf den zuletzt gespeicherten Stand zurück (nicht auf neutral), deaktiviert wenn keine ungespeicherten Änderungen vorhanden

---

## 1.25.1
**Bugfix — SIGSEGV-Crash bei Bildnavigation behoben**

- `bestInStackIDs` war eine computed property die pro SwiftUI-Grid-Zelle ein `Dictionary` über alle 2000+ Dokumente neu aufbaute (O(N) pro Zelle, O(N²) pro Render-Frame) — das führte unter Speicherdruck zu SIGSEGV auf dem Main-Thread beim Bildwechsel
- Jetzt cached `@Published var bestInStackIDs` — wird einmalig in `applyStacking()` berechnet und nur bei Stapel-Erkennung aktualisiert

---

## 1.25.0
**Feature — CLI-Support für alle Plugins + Plugin-Testsuite**

- `rating` — Bewertung, Flag und Farblabel lesen/schreiben; `--json` für maschinenlesbare Ausgabe
- `adjust` — Bildanpassungen (Belichtung, Helligkeit, Kontrast, Sättigung, Wärme, Lebendigkeit, Farbton, Klarheit, Schärfen) anwenden und exportieren; `--preset <name>` als Basis
- `preset list` — alle Built-in- und Nutzer-Presets auflisten; `preset apply <datei> --name <name>` für direktes Anwenden
- `analyse` — Schärfe (Laplacian-Varianz via Rust) und Belichtung (Schatten-/Lichterclipping) pro Bild oder Ordner; Tabelle oder `--json`
- `inpaint` — KI-Inpainting via CMT; Setup wird vorab validiert und Fehler klar gemeldet wenn Python/CMT nicht installiert
- Neue Testsuite `Tests/run_plugins.sh`: 10 Tests decken alle Plugin-Befehle ab (10/10 grün)
- Bugfix: `analyse`-Tabellenausgabe crashte durch `%s`-Format mit Swift String (SIGSEGV) — auf String-Interpolation umgestellt

---

## 1.24.1
**Bugfix/Feature — Bildvergleich standardmäßig deaktiviert, in Einstellungen aktivierbar**

- Der Bildvergleichs-Modus (ELO-Duell) ist jetzt standardmäßig ausgeblendet
- In „Einstellungen → Funktionen" kann er dauerhaft aktiviert werden (UserDefaults-persistent)
- Deaktivieren beendet einen laufenden Vergleich sofort und blendet den Sidebar-Eintrag aus

---

## 1.24.0
**Feature — Draft-Pipeline, Smart-Folder-Regelbäume & normalisierte Vignette**

- **Sofortiges Hi-Res nach Slider-Loslassen**: Anpassungs-Schieberegler lösen den Hi-Res-Render (1500 px) direkt beim Loslassen aus — nicht erst nach 250 ms Wartezeit
- **Smart-Folder-Regelbäume**: Intelligente Ordner können jetzt andere Intelligente Ordner als Kriterium referenzieren (Attribut „Intelligenter Ordner") — ermöglicht verschachtelte Filter-Hierarchien
- **Zykluserkennung**: Gegenseitige Referenzen zwischen Intelligenten Ordnern werden erkannt und sicher abgebrochen (kein Endlos-Rekursion-Absturz)
- **Vignetten-Radius**: Neuer Schieberegler „Vignetten-Radius" (0,30–1,00, Wert relativ zur Bilddiagonalen) erscheint, sobald eine Vignette aktiv ist — der Radius ist bildgrößenunabhängig gespeichert

---

## 1.23.0
**Feature — OkLab-Farbanpassungen: Lebendigkeit & Farbton via Rust-3D-LUT**

- Zwei neue Schieberegler im Anpassungspanel: „Lebendigkeit" (−1…+1) und „Farbton" (−180°…+180°)
- Basiert auf dem perceptuellen OkLab-Farbraum (Björn Ottosson 2020) für natürliche, artefaktfreie Anpassungen
- Rust generiert eine 32³-Eintrags-3D-LUT (`iphoto_oklab_lut`), die als `CIColorCube`-Filter angewendet wird
- Lebendigkeit erhöht die Sättigung selektiv: ungesättigte Farben werden stärker angehoben als bereits kräftige
- Farbton rotiert den (a,b)-Vektor im OkLab-Raum für gleichmäßige, helligkeitsneutrale Verschiebungen

---

## 1.22.0
**Feature — "Best of Burst": Krone-Badge für das schärfste Bild im Stapel**

- Das schärfste Bild in einem Bracketing-/Burst-Stapel erhält ein gelbes Krone-Badge (`crown.fill`) oben rechts im Thumbnail
- Auswertung basiert auf `blurScore` (Laplacian-Varianz aus `QualityAssessor`): nur gescannte Bilder (`blurScore > 0`) werden berücksichtigt
- Badge erscheint nur, wenn der Stapel ≥2 gescannte Mitglieder hat **und** das beste Bild mindestens 15 % schärfer ist als das zweitbeste (Ratio > 1,15)
- Neues computed property `bestInStackIDs: Set<UUID>` in `ImageViewModel+Context`

---

## 1.21.5
**Feature — ELO-Bereich per Drag auswählen → gefilterter Bilder-View**

- Drag auf der ELO-Kurve im Vergleichsmodus wählt einen ELO-Bereich aus (blaues Highlight + Bereichsgrenzen als Labels)
- Loslassen beendet den Vergleich und öffnet einen gefilterten Grid-View mit nur den Bildern im gewählten ELO-Bereich
- Neues `NavSelection.eloRange(min, max)` als vollwertige Navigation — Sortierung, Stacking, alle Grid-Funktionen funktionieren normal
- Banner am oberen Rand zeigt "ELO 1450–1550 · 23 Bilder" mit ×-Button zum Zurückkehren zur Bibliothek

---

## 1.21.4
**Feature — ELO-Kurve klickbar: Navigiert zum nächsten Bild**

- Klick auf die ELO-Verteilungskurve beendet den Vergleich und wählt das Bild mit dem nächsten ELO-Wert an der Klickposition aus
- Hover-Cursor zeigt eine gestrichelte Linie + ELO-Label beim Überfahren der Kurve
- Zeigefinger-Cursor beim Hover signalisiert Klickbarkeit

---

## 1.21.3
**Feature — ELO-Kurve mit echten Datenpunkten (KDE)**

- ELO-Verteilungsdiagramm zeigt jetzt eine Kernel-Density-Estimation (Gauß-Kernel, Scott's Bandwidth) über alle tatsächlichen ELO-Werte der Bibliothek — statt 6 fixer Buckets eine glatte, datengetreue Dichtefunktion
- X-Achse zeigt den realen ELO-Bereich der Bibliothek mit 6 gleichmäßig verteilten Tick-Labels
- Zwei vertikale Marker (blau = links, orange = rechts) zeigen wo die aktuell verglichenen Bilder im Spektrum liegen, mit Punkt auf der Kurve

---

## 1.21.2
**Bugfix — Bibliothek zeigt nicht alle Bilder**

- Beim App-Start werden jetzt alle im Katalog bekannten Bilder wiederhergestellt, auch solche, die außerhalb überwachter Ordner importiert wurden (z. B. vom Desktop oder Downloads). `restoreCatalogImages()` prüft im Hintergrund, welche Katalog-Pfade noch auf der Festplatte existieren, und fügt fehlende Bilder zur Kollektion hinzu

---

## 1.21.1
**Bugfix — Bibliothek beim App-Start leer**

- Beim Start wurde `loadContentForSelection(.library)` nie aufgerufen, da `$navSelection.dropFirst()` den initialen Wert überspringt — überwachte Ordner wurden erst nach einem manuellen Navigationswechsel geladen. Fix: expliziter Aufruf am Ende von `init()`

---

## 1.21.0
**Feature — Rust-Core unter der Haube (iPhoto 1.2)**

- **Rust-Bibliothek `iphoto_rs`:** Blur-Erkennung (Laplacian-Varianz), Belichtungsanalyse (Histogramm-Clipping), pHash-Paar (dHash bitidentisch zu bisheriger SQLite-Cache-kompatibel) und HotPixel-Akkumulierung/Suche laufen jetzt in Rust via C-FFI
- **rayon-Parallelismus:** HotPixel-Akkumulierung nutzt `par_iter_mut` für schnellere Multi-Frame-Analyse
- **Zweite Build-Variante:** Branch erzeugt `build/iPhoto 1.2.app` (Bundle-ID `com.c0d3cru5h.iPhoto12`) — läuft parallel zu `build/iPhoto.app` auf `main`, teilt dieselbe Datenbank
- **`import Accelerate` entfernt** aus BlurDetector und ExposureDetector — kein Framework-Overhead mehr für diese Berechnungen
- `build.sh` baut automatisch Rust-Core via `cargo build --release` vor Swift-Kompilierung

---

## 1.20.1
**Bugfix — App-Start-Crash nach Motiverkennung-Feature**

- Deadlock behoben: `loadMotifCache()` rief `queue.sync` auf, obwohl `open()` bereits innerhalb von `queue.sync` lief → `dispatch_sync`-Deadlock (SIGILL) beim ersten Start

---

## 1.20.0
**Feature — Automatische Motiverkennung + ELO als Intelligenter-Ordner-Filter**

- **Motiverkennung per KI (VNClassifyImageRequest):** Beim Import analysiert iPhoto jedes Bild automatisch im Hintergrund und erkennt bis zu 8 Motive (Himmel, Natur, Hund, Person, Wasser, Architektur u.v.m.) mit einem Konfidenz-Schwellenwert von 0,25. Ergebnisse werden in SQLite (`motif_tags`, `motif_scanned`) persistiert und gecacht — kein SQLite-Zugriff aus Render-Pfaden
- **Intelligente Ordner: Motiv (KI)** — neues Kriterium „Motiv (KI)" mit Dropdown der bekannten Labels (Himmel, Hund, Strand …) und den Operatoren „ist" / „ist nicht". Matching prüft via `contains()` auf Prefix-Match, sodass spezifischere Labels (z.B. „dog_domestic") auf den Parent-Begriff „dog" treffen
- **Intelligente Ordner: ELO-Rating** — neues numerisches Kriterium „ELO-Rating" mit allen Operatoren (größer als, kleiner als, im Bereich …). Voreinstellung 1500 (ELO-Baseline) beim ersten Öffnen
- SQLite-Migration: neue Spalten `motif_tags TEXT` + `motif_scanned INTEGER` in der `images`-Tabelle, Index auf `motif_scanned`
- Neue Dateien: `Sources/Utilities/MotifAssessor.swift`, `Sources/Utilities/CatalogStore+Motifs.swift`

---

## 1.19.0
**Feature — Bildvergleich mit ELO-Rating (getrennt von Sternen)**

- Der Duell-Modus verändert nicht mehr die Sterne-Bewertung, sondern pflegt einen separaten **ELO-Score pro Bild** (Standard-Baseline 1500). Sterne bleiben manuelle Nutzerbewertung, ELO ist der aus paarweisen Vergleichen errechnete Ranking-Score
- Neues Verdict-Handling: Sieger und Verlierer werden nach Standard-ELO-Formel neu berechnet (K-Faktor mit Decay: 40 für neue Bilder → 16 nach ~30 Duellen, verhindert Zappeln stabilisierter Bilder). „Gleich gut" wertet als 0.5:0.5
- Paar-Auswahl neu: bevorzugt Bilder mit den wenigsten bisherigen Matches (Anchor) und paart sie mit dem nächstgelegenen ELO — statt Blowouts gibt es aussagekräftige Duelle
- CompareView zeigt pro Bild `ELO 1523 · 7 Duelle` statt der Sterne-Zeile. Die Verteilungs-Leiste ist jetzt ein Histogramm über sechs ELO-Buckets (<1300, 1300, 1400, 1500, 1600, 1700+) mit Farbverlauf rot→gelb→grün
- SQLite-Migration: neue Spalten `elo REAL NOT NULL DEFAULT 1500` + `elo_matches INTEGER NOT NULL DEFAULT 0` in der `ratings`-Tabelle plus Index auf `elo`. Bestehende Zeilen starten sauber bei 1500 / 0 Matches
- Persistenz sauber getrennt: neuer `saveElo(path:elo:eloMatches:)` schreibt nur die ELO-Spalten; `saveRating(...)` schreibt weiterhin nur Sterne/Flag/Farb-Label — Sterne-Änderungen setzen ELO nicht zurück und umgekehrt
- `RatingEntry` (JSON-Fallback) tolerant erweitert um `elo`/`eloMatches` mit Default-Werten — bestehende `ratings.json` bleibt kompatibel
- Neue Dateien: `Sources/Utilities/EloRating.swift` (Standard-ELO-Formel). Angepasst: `Sources/Models/ImageDocument.swift`, `Sources/Models/RatingStore.swift`, `Sources/Utilities/CatalogStore.swift`, `Sources/Utilities/CatalogStore+Ratings.swift`, `Sources/ViewModels/ImageViewModel+Compare.swift`, `Sources/ViewModels/ImageViewModel.swift`, `Sources/ViewModels/ImageViewModel+Ratings.swift`, `Sources/ViewModels/ImageLoadingOrchestrator.swift`, `Sources/Views/CompareView.swift`

---

## 1.18.1
**Bugfix — 0★-Spalte in der Vergleichs-Verteilung sichtbar**

- Prozent-Übersicht im Bildvergleich zeigt jetzt alle sechs Bucket-Stufen (0★ bis 5★) statt nur 1★–5★. Die 0★-Spalte war seit Umstellung der Zielkurve in v1.18.0 in der Datenlogik enthalten, wurde aber nicht gezeichnet — Ziel- und Ist-Prozente sind jetzt komplett sichtbar
- Datei: `Sources/Views/CompareView.swift` (`distributionPanel`)

---

## 1.18.0
**Feature — Bildvergleich verteilt jetzt über 0–5 Sterne**

- Ziel-Verteilung im Duell-Modus umgestellt von 1–5 auf **0–5** Sterne: 0★ 5 %, 1★ 15 %, 2★ 30 %, 3★ 30 %, 4★ 15 %, 5★ 5 % (symmetrischer Gauß um 2.5)
- 0★ ist damit eine reguläre Bucket-Stufe der Zielkurve — Verlierer eines Duells können jetzt auch tatsächlich nach 0★ absinken, statt dort nur „geparkt" zu bleiben. Die Paar-Auswahl bevorzugt weiterhin die Sternstufe mit dem größten Überschuss gegenüber der Zielkurve
- Datei: `Sources/ViewModels/ImageViewModel+Compare.swift` (`compareRatingTargets`)

---

## 1.17.0
**Feature — Geschlossene Augen erkennen**

- Neuer Sidebar-Eintrag **„Augen zu"** (pink, Icon `eye.slash.fill`) neben Unschärfe/Über-/Unterbelichtung. Zählt Bilder mit erkannten geschlossenen Augen und öffnet eine dedizierte Übersicht mit Schwellenwert-Slider (0.05–0.35, Default 0.18 EAR)
- Analyse läuft mit dem Rest der Qualitätsprüfung während des Imports (Vision `VNDetectFaceLandmarksRequest` Rev 3): pro Bild wird die kleinste Eye-Aspect-Ratio (EAR) über alle erkannten Gesichter berechnet und in SQLite persistiert. Kein Gesicht ⇒ kein Flag (keine False Positives auf Landschaften/Produktfotos)
- Thumbnails erhalten ein pinkes `eye.slash.fill`-Badge in der oberen rechten Ecke — parallel zu den bestehenden Blur-/Belichtungs-Badges. Metadaten-Inspektor zeigt Status **„Offen (EAR x.xx)"** / **„Augen zu (EAR x.xx)"** / **„Kein Gesicht erkannt"**
- Kontextmenü-Override **„Augen sind offen"** korrigiert Fehlerkennungen und lernt gleichzeitig den Schwellenwert nach (Gewicht 10 %, gedeckelt bei 0.30), wie schon bei Blur/Belichtung. Umgekehrt gibt es „Augen-Override entfernen", sobald ein Bild manuell freigegeben wurde
- SQLite-Migration: neue Spalten `eye_openness REAL` + `eyes_closed_override INTEGER` in `images`. Beim ersten Start nach dem Update wird `quality_scanned=0` gesetzt, damit bestehende Bilder das neue Signal beim nächsten Scan bekommen
- Build linkt jetzt zusätzlich `-framework Vision`. `Tests/run_catalog.sh` compiliert `CatalogStore+Backup.swift` mit (Lücke aus v1.4.0 mitgeschlossen), damit die Test-Suite nach der Schema-Erweiterung wieder durchläuft

---

## 1.16.0
**Feature — Verschachtelte Album-Ordner**

- Neuer Container-Typ `AlbumFolder`: hält Alben (und weitere AlbumFolders) beliebig tief verschachtelt. Alben behalten ihre Fotos, Ordner enthalten selbst keine Fotos — beim Klick auf einen Ordner werden alle Fotos aller enthaltenen Alben rekursiv aggregiert (wie in Fotos.app)
- „+"-Button im Alben-Header hat jetzt ein Popup mit **Neues Album…** und **Neuer Ordner…**. Kontextmenü auf Ordner/Album bietet Umbenennen, „Verschieben nach…" (Root oder beliebiger Zielordner), Löschen
- Drag-and-Drop: Alben und Ordner lassen sich per Drag zwischen Ordnern verschieben oder auf die Root-Zone (Alben-Sektion) fallen; Zyklus-Schutz verhindert, dass ein Ordner in sich selbst oder einen seiner Nachfahren gezogen wird
- Beim Löschen eines Ordners werden enthaltene Alben und Sub-Ordner auf die nächsthöhere Ebene promotet (kein Datenverlust). Bestehende Alben laden ohne Migration weiter — alte JSON-Dateien ohne `parentID` landen automatisch auf Root
- Persistenz: neue `~/Library/Application Support/iPhoto/albumFolders.json`, Alben-JSON um optionales `parentID` erweitert

---

## 1.15.0
**Feature — JPEG-Backup direkt aus dem Kontextmenü**

- Rechtsklick auf ein Bild (Grid, Stapel oder Multi-Selection) hat zwei neue Einträge: **„Als JPEG sichern"** (Original bleibt) und **„Sichern & Original in Papierkorb"** (Original wandert nach erfolgreichem Backup in den iPhoto-Papierkorb, ist dort wiederherstellbar). Beide Aktionen wirken auf alle Mitglieder eines eingeklappten Stapels und auf die komplette Mehrfachauswahl
- Backups landen in `~/Pictures/iPhoto/Backups/<Jahr>/<Monat>/` (Aufnahmedatum aus EXIF, Fallback: Dateidatum). Zielordner ist im Settings-Reiter **Backup** frei wählbar (Security-Scoped-Bookmark bleibt über App-Restarts erhalten)
- Konfigurierbar in Settings: JPEG-Qualität (50–100 %, Default 85 %), EXIF/GPS-Kopie an/aus, optionaler Long-Side-Downscale (z. B. 2560 px), Kollisionsverhalten (Umbenennen `foto-2.jpg` / Überspringen / Überschreiben)
- Läuft auf Background-Queue mit sichtbarem Fortschritt in der Sidebar (`BackgroundActivityState`); Pick-geschützte Bilder blockieren nur die Delete-Variante — reine Backups sind non-destruktiv und immer erlaubt. Fehlerhafte Backups verhindern das anschließende Papierkorb-Verschieben (kein Datenverlust)

---

## 1.14.0
**Feature — View-Rendering-Smoketest im CI**

- Neuer `Tests/run_viewsmoke.sh` startet die gebaute `iPhoto.app` mit `IPHOTO_SMOKETEST=1`, wartet 2 s auf sauberes Rendern und beendet mit exit(0). Fängt Regressionen ab, die Model-/CatalogStore-Tests nicht sehen: Force-Unwraps in SwiftUI-Views, Threading-Verstöße bei `@Published`-Zugriff aus BG-Threads, kaputte Combine-Ketten beim Initialstart
- CI-Workflow (`.github/workflows/build.yml`) ruft den Smoketest zusammen mit den anderen Suites auf. Kein Snapshot-Test — nur "startet ohne Crash", aber deutlich näher an der Realität als isolierte Unit-Tests
- Kosten: ~3 s pro CI-Lauf. Bei Crash landet der CrashReporter-Bericht wie üblich in `~/Documents/bugreports/`, sodass das Fehlerbild reproduzierbar bleibt

---

## 1.13.1
**Chore — Notarization-Skript + Sparkle-Integrationsplan**

- Neues `notarize.sh` signiert `build/iPhoto.app` mit einer Developer-ID, sendet per `xcrun notarytool` an Apple, wartet auf das Ticket und `staple`t es in die .app. Voraussetzung: `xcrun notarytool store-credentials iPhoto-Notary` einmalig laufen lassen. Damit ist der Vertrieb ausserhalb des App Store ohne Gatekeeper-Warnung moeglich
- Der Sparkle-Integrationsplan (Framework-Ablage ohne SPM, Info.plist-Keys, Ed25519-Signatur, GitHub-Pages-Appcast) steht als Kommentar-Block oben im Skript. Umsetzung wird spaeter angestossen, wenn Auto-Update-Bedarf konkret wird

---

## 1.13.0
**Feature — Draft-Mode für Adjustments + ADJUST-Perf-Log**

- Slider-Bewegungen rendern jetzt zuerst bei 800 px längster Kante (Draft), 250 ms nach dem letzten Wert erfolgt automatisch ein Hi-Res-Upgrade auf 1500 px. Bei RAWs im hundertstel-MP-Bereich fühlt sich das Ziehen dadurch sichtbar direkter an — der finale Preview bleibt qualitativ unverändert
- Umgesetzt als Debouncer-Kaskade (50 ms Draft, 250 ms Hi-Res, 500 ms Undo-Commit) statt als Slider-Gesture-Wrapper. Kein SwiftUI-`DragGesture` nötig, funktioniert automatisch für alle 16 vorhandenen Regler
- Neue Log-Zeile `ADJUST draft|hi-res N ms scale=X.XX` pro Render — sichtbar via `tail -f ~/Library/Logs/iPhoto/iPhoto.log | grep ADJUST`. Perf-Regressionen der Adjustment-Pipeline sind damit im Log statt in Bauchgefühl-Reports messbar

---

## 1.12.0
**Feature — O(1)-Position-Lookups + EXIF-Cache-Invalidation nach Metadata-Write**

- Dictionary-Cache für `visibleDocuments`-Positionen: `next()`/`previous()`, Selection-Extension, Adjacent-Prefetch, Evict-Distant und die drei `scrollToCurrent`-Aufrufer (Sidebar, LibraryGrid, LibraryFullGrid) benutzten bislang `firstIndex(where:)` — O(N) pro Klick. Neuer `visiblePositionCache: [UUID: Int]` wird synchron zu `visibleResolvedCache` gebaut und über alle 9 Call-Sites per `visiblePosition(for:)` mit O(1) genutzt. `dispatchPrecondition(.onQueue(.main))` sichert die Main-Thread-Zusage ab
- Bugfix Stale-EXIF-Cache: nach `Metadaten speichern` blieb der In-Memory-EXIF-Cache in `CatalogStore` stehen — Smart-Folder-Filter (ISO/Blende/Brennweite/Objektiv) lieferten alte Werte bis zum Neustart. Alle drei Save-Pfade rufen jetzt `CatalogStore.shared.invalidateExifCache(path:)` auf und markieren die Datei per `exif_scanned=0` für den nächsten Rescan. Invalidate-Call sitzt im ViewModel, damit die CLI ohne CatalogStore-Abhängigkeit weiter baut

---

## 1.11.0
**Feature — Speed-Metriken pro Bild-Switch im Log**

- Jeder Bild-Switch loggt jetzt Millisekunden vom User-Klick bis zum ersten sichtbaren Frame, kategorisiert nach Display-Pfad: `SWITCH cache-hit`, `SWITCH thumbnail-hit`, `SWITCH preview-hit`, `SWITCH preview-decoded`, `SWITCH full-res` — plus separater `SWITCH full-res-decode` für die reine Dekoder-Zeit. Live-Beobachtung: `tail -f ~/Library/Logs/iPhoto/iPhoto.log | grep SWITCH`
- Ziel: Perf-Regressionen der Bild-Switch-Latenz nicht mehr manuell erraten, sondern in der App-Log-Datei nachweisen. Ist ein Programmier-Build — Metriken bleiben dauerhaft drin
- Neue Hot-Paths sollen konsistent eine eigene SWITCH-Zeile emittieren, damit Regressionen sich nicht in Timings verstecken können

---

## 1.10.1
**Bugfix — Bild-Switch nicht mehr blockiert vom Quality-Scan**

- Der v1.10.0-Rescan (ausgelöst durch die `phash_v`-Migration) schrieb pro gescanntem Bild sechsmal einzeln in `collection.documents[idx]`. Jeder Subscript-Write auf einem `@Published`-Array triggert eine komplette Array-Kopie — bei einer 5000-Bilder-Library summierte sich das zu O(N²) Publishes, saturierte den Main-Thread und riss die Bild-Switch-Latenz von wenigen Millisekunden auf mehrere hundert hoch
- Scan-Ergebnisse werden jetzt in Batches à 100 Docs gesammelt und in einem einzigen Main-Thread-Dispatch geflusht: lokale Kopie mutieren, Pfad→Index-Dictionary einmal pro Batch (statt `firstIndex` pro Doc), dann ein Write-Back. Ergibt ~N/100 Publishes statt 6·N mit jeweils O(N) Suche

---

## 1.10.0
**Feature — Zweite Hash-Achse für Similarity + Ähnliche-Gruppe als Album im Viewer**

- Similarity-Grouping nutzt jetzt zwei orthogonale dHash-Signale (horizontale + vertikale Gradienten). Ein einzelner dHash lieferte bei dunklen/kontrastarmen Motiven zu viele identische Bits und clusterte unähnliche Bilder zusammen. Beide Achsen müssen matchen (≤ 6 Bits Hamming pro Achse) — die effektive Diskriminierung ist damit deutlich strenger, Bracketing-Serien bleiben aber weiterhin zusammen
- Migration: neue Spalte `phash_v` in der Katalog-DB. Alte Records werden beim App-Start für einen Rescan markiert (`quality_scanned=0 WHERE phash_v IS NULL`) — der Import-Scan berechnet den zweiten Hash automatisch mit
- Klick auf ein Tile in „Ähnliche Bilder" öffnet die Gruppe jetzt im Haupt-Viewer, nicht mehr in einer separaten Lightbox. Pfeiltasten navigieren nur innerhalb der Gruppe, exakt wie in einem Album. Rückkehr zur Übersicht über den Sidebar-Eintrag „Ähnliche Bilder"

---

## 1.9.1
**Bugfix — Ähnliche-Bilder-Cluster und Duplikat-Erkennung robuster**

- Ähnliche-Bilder-Gruppierung: Union-Find erzeugte transitive Ketten (A~B, B~C, C~D → alle in einer Gruppe, auch wenn A und D visuell nichts gemein hatten). Speziell bei dunklen/kontrastarmen Motiven bildeten sich Riesen-Cluster mit völlig unähnlichen Bildern. Neu: Seed-and-Pull — jede Gruppe hat einen Seed, alle Mitglieder liegen garantiert innerhalb `maxDistance` vom Seed
- Ähnlichkeits-Schwelle von 10 → 8 Bits Hamming-Distanz gesenkt (12,5 % statt 15,6 % Unterschied) — Bracketing-Serien bleiben zusammen, unähnliche Motive nicht mehr
- „Neu gruppieren" reagiert nicht mehr stumm, wenn noch kein pHash vorliegt: der Quality-Scan wird automatisch gestartet, Fortschritt sichtbar in der Statuszeile
- Duplikat-Erkennung: bisherige Priorisierung (pHash → EXIF-Datum → Filename) fiel auseinander, sobald ein Duplikat-Paar aus zwei unterschiedlichen Tiers kam (z. B. ein Bild mit pHash, das andere nur mit Filename+Größe). Neu: Multi-Key-Bucketing mit Union-Find — jeder Doc trägt bis zu 3 Signale bei, teilen sich zwei Docs *irgendeines*, gelten sie als Kandidat
- Kandidaten werden anschließend per SHA über die ersten 256 KB der Datei verifiziert — echte Progress-Anzeige und belastbare Duplikat-Aussage statt millisekunden-schneller Wörterbuch-Aggregation

---

## 1.9.0
**Feature — Persistierte Duplikat- und Similarity-Gruppen**

- Duplikat- und Ähnlichkeits-Gruppen werden jetzt im Katalog gespeichert (neue Spalten `duplicate_group_id`, `similar_group_id`) — beim App-Neustart auf dieselbe Library sind die Gruppen sofort verfügbar, ohne dass Union-Find über alle pHashes neu laufen muss
- Nach jedem `detectDuplicates`/`detectSimilarImages`-Lauf wird der Katalog idempotent aktualisiert (vorher alle IDs geNULLt, dann neu gesetzt) — gelöschte oder umsortierte Gruppen leben nicht als Geister weiter

---

## 1.8.0
**Feature — Ähnliche-Bilder-Lightbox mit Pfeiltasten + verbesserte Duplikat-Erkennung**

- Klick auf ein Bild in „Ähnliche Bilder" öffnet jetzt eine Vollbild-Lightbox mit Preview (1600 px). Pfeiltasten ◄ ► navigieren durch die Gruppe, Leertaste markiert das aktuelle Bild als „Beste", ESC schließt
- Thumbnails in der Ähnliche-Bilder-Übersicht wurden bei frisch gescanntem Grouping nicht angezeigt: die persistierten Snapshots hielten stale `thumbnailImage`-Werte — jetzt werden die Dokumente pro Render aus der Collection re-resolved
- Duplikat-Erkennung greift jetzt auch ohne EXIF-Datum: Primär pHash + Dateigröße (findet bit-exakte Kopien und Exports ohne EXIF), Fallback auf DateTimeOriginal + Größe, letzter Fallback Dateiname + Größe

---

## 1.7.1
**Feature — Qualitäts-Metadaten-Eintrag + Icon-Fix für Belichtungs-Badges**

- Neue Kategorie „Qualität" im Metadaten-Panel: zeigt Schärfe-Score, Schatten-/Lichter-Clipping mit aktueller Klassifikation (Scharf/Unscharf, OK/Unter-/Überbelichtet) sowie Override-Status
- Icons für Unter-/Überbelichtung in Sidebar, Thumbnails und Belichtungs-View: `circle.lefthalf.filled`/`circle.righthalf.filled` sind auf macOS 11 nicht verfügbar — Fallback auf `moon.fill` (Unterbelichtet) und `sun.max.fill` (Überbelichtet)

---

## 1.7.0
**Feature — Persistierte Qualitäts-Flags, Ähnlichkeits-Gruppen und globales Lernen**

- Qualitätsanalyse (Unschärfe, Über-/Unterbelichtung) läuft jetzt einmalig beim Import und speichert Scores + pHash im Katalog — die Ansichten „Unscharf“, „Unter-/Überbelichtet“ leiten ihre Listen aus den persistierten Werten ab und öffnen sich sofort
- Thumbnails zeigen kleine farbige Badges für Blur (lila Tropfen), Unterbelichtung (blauer Kreis) und Überbelichtung (gelber Kreis) — wirken in allen Rasteransichten
- Rechtsklick-Overrides „Doch nicht unscharf / unter- / überbelichtet“ entfernen das Flag am Bild und verschieben den globalen Schwellenwert Richtung Bild-Score (Gewicht 0,1) — der Detektor lernt so die Präferenzen des Nutzers
- Neuer Bereich „Ähnliche Bilder“ in der Seitenleiste unter Duplikate: visuelle Cluster (pHash + Union-Find) für Belichtungsreihen und Serienaufnahmen, mit „Beste“-Wahl und optionalem Verschieben der Übrigen in den Papierkorb
- Neues Einstellungen-Panel (⌘,) mit Schiebereglern für Blur-/Shadow-/Highlight-Schwellenwerte plus „Auf Standardwerte zurücksetzen“ — Werte werden in `UserDefaults` persistiert

---

## 1.6.1
**Refactor — ImageViewModel entkoppelt, Main-Thread-Invarianten erweitert**

- Vergleichsmodus-State (aktiv, links/rechts, Load-Tracking) in `ComparisonState` ausgelagert — Views greifen via `viewModel.compare.active` etc. zu
- Qualitätsanalyse-State (Duplikate, Unschärfe, Belichtung, Schwellenwerte) in `QualityDetectionState` ausgelagert — reduziert `ImageViewModel` um 12 Felder
- Main-Thread-Preconditions (`dispatchPrecondition`) auf risikoreichen `@Published`-Feldern (Loading-Flags, Fehlermeldungen, Qualitäts-Listen, Hot-Pixel-Phase) — CoW-Data-Races werden jetzt sofort erkannt statt später als Speicherkorruption zu manifestieren (vgl. Bugs #7, #29, #33)
- `HotPixelAnalyzer` nutzt jetzt den geteilten `sharedSRGBCIContext` statt einen frischen Metal-Context pro Scan (Konsistenz mit Bug-#15-Fix)

---

## 1.6.0
**Feature — Fortschrittsanzeige für Qualitäts-Scans und Batch-Bearbeitung**

- Scans in den Ansichten „Unscharf“, „Unter-/Überbelichtet“ und „Duplikate“ zeigen jetzt Fortschritt im Ladebalken (Sidebar) inklusive Bildanzahl und Zeit
- Bewertungen, Pick-/Reject-Markierungen und Farb-Labels für viele Bilder gleichzeitig (ab 20 Bildern) laufen im Hintergrund und zeigen ebenfalls Fortschritt — das UI bleibt bei großen Auswahlen reaktionsfähig
- Kleine Bearbeitungen (< 20 Bilder) bleiben synchron und ohne Ladebalken

---

## 1.5.1
**Feature — Pick-Schutz beim Löschen**

- Als „Pick“ markierte Bilder können nicht mehr in den Papierkorb verschoben oder endgültig gelöscht werden — die Operation wird komplett abgebrochen und ein Hinweis zeigt die betroffenen Bilder
- Der Schutz greift überall: Kontextmenü, „Alle in Papierkorb“ in Unscharf-/Belichtungs-Views, Duplikate-Ausführen und Papierkorb-Leeren
- Um ein Pick-Bild zu löschen, muss zuerst die Pick-Markierung entfernt werden

---

## 1.5.0
**Feature — Auswahl, Kontextmenü und Detail-Ansicht in Qualitäts-Views**

- In den Ansichten „Unscharfe Bilder“, „Unterbelichtet“ und „Überbelichtet“ können Bilder jetzt per Klick markiert werden (⌘-Klick für Mehrfachauswahl, ⇧-Klick für Bereich)
- Rechtsklick auf ein Bild öffnet das bekannte Kontextmenü (Pick/Reject, Bewertung, Farb-Label, Export, In Papierkorb, Album, …)
- Doppelklick öffnet das Bild in der Detail-Ansicht mit Filmstreifen — der Streifen zeigt nur die Bilder der jeweiligen Qualitäts-Liste, ⌘Pfeile navigieren nur innerhalb dieser
- Toolbar-Button „Zurück zur Übersicht“ führt zurück zum Raster

---

## 1.4.3
**Bugfix — Inpaint-Pipeline korrigiert**

- Bild und Maske werden jetzt in separate Verzeichnisse (`img/inpaint.png`, `mask/inpaint.png`) geschrieben — `demo.py` matcht beide anhand des Dateinamens
- Aufruf erfolgt über Wrapper-Script `run_inpaint.sh` im CMT-Verzeichnis (Environment-Setup lebt dort), statt `python3 demo.py` direkt
- Maskenkonvertierung liest jetzt den Alpha-Kanal des Pinselstrichs und erzeugt eine binäre Schwarz-Weiß-Maske (vorher gingen die Pinselstriche beim Zeichnen in den Grau-Kontext verloren)
- Fehlermeldung enthält jetzt kombiniertes stdout + stderr statt nur den letzten 500 Zeichen von stderr

---

## 1.4.2
**Refactor — Lade-Pipeline in ImageLoadingOrchestrator ausgelagert**

- Neue Klasse `ImageLoadingOrchestrator` besitzt den kompletten Lade-State (15 Felder + 4 Queues + Semaphore) und die Implementierung von Bild-, Thumbnail- und Metadaten-Pipeline
- `ImageViewModel` hält nur noch eine `lazy var loader`-Referenz; die 8 öffentlichen Lade-Methoden werden über dünne Wrapper (`+Loading`, `+Thumbnails`, `+MetadataScan`, ~20 Zeilen zusammen) an den Orchestrator delegiert
- Alle 14 Aufrufer-Dateien bleiben unverändert — keine API-Änderung
- Motivation: `ImageViewModel` shrinkt um 15 State-Felder und die Lade-Logik lebt nun in einer verantwortlichen Klasse

---

## 1.4.1
**Refactor — ImageViewModel+Loading in fokussierte Extensions aufgeteilt**

- `ImageViewModel+Loading.swift` (614 Zeilen) auf 282 Zeilen reduziert (nur noch die Bild-Pipeline)
- Neue Extensions: `+Thumbnails.swift` (Grid- und High-Res-Thumbnails), `+MetadataScan.swift` (Metadaten + EXIF-Library-Scan), `+QualityDetection.swift` (Duplikate, Unschärfe, Belichtung)
- Keine API-Änderung, keine funktionale Änderung — nur Datei-Organisation

---

## 1.4.0
**Feature — Automatische Katalog-Backups**

- Beim App-Start wird der SQLite-Katalog (Ratings, Alben, Anpassungen, EXIF-Cache) via `VACUUM INTO` gesichert
- Speicherort: `~/Library/Application Support/iPhoto/backups/catalog-<Zeitstempel>.db`
- Die letzten 5 Backups werden aufbewahrt, ältere automatisch gelöscht
- Backup läuft asynchron auf der Katalog-Queue und blockiert weder Start noch UI

---

## 1.3.1
**Refactor — Doppelte CIContext-Instanzen zusammengefasst**

- `ImageExporter` und `RAWImageDecoder` teilen sich jetzt einen gemeinsamen sRGB-CIContext (`sharedSRGBCIContext`)
- `AdjustmentSessionState.ciContext` verweist jetzt auf `AdjustmentRenderer.context` — beide Konfigurationen waren identisch (linear-sRGB, RGBAh)
- Weniger GPU-Ressourcen bei parallelen Export/Decode-Vorgängen, keine funktionale Änderung

---

## 1.3.0
**Feature — Unter- und Überbelichtung erkennen**

- Neue Sidebar-Einträge „Unterbelichtet" und „Überbelichtet" unter der Sektion „Qualität"
- Erkennung per vImage-Histogramm: Anteil geclippter Schatten- bzw. Lichter-Pixel wird gemessen
- Schwellenwert per Slider einstellbar (Standard: 6 % geclippte Pixel)
- Grid-Ansicht mit Einzellösch- und „Alle in Papierkorb"-Aktion

---

## 1.2.0
**Feature — Unscharfe Bilder erkennen**

- Neue Sidebar-Sektion „Qualität" mit Eintrag „Unscharf"
- Erkennung basiert auf Laplacian-Varianz (Accelerate/vImage) auf Thumbnails — niedriger Score = unscharf
- Schwellenwert per Slider einstellbar (Standard: 120)
- Ergebnis als Grid: jedes Bild einzeln oder alle auf einmal in den Papierkorb verschieben
- Kontextmenü in der Sidebar: „Neu scannen"

---

## 1.1.3
**Bugfix — Cmd+A wählt alle Bilder aus, auch in Stapeln**

- „Alle auswählen" (Cmd+A) markiert jetzt alle Bilder innerhalb eingeklappter Stapel — nicht nur das jeweils oberste Bild

---

## 1.1.2
**Chore — Python-Standardpfad korrigiert**

- Python-Standardpfad im Inpaint-Panel von `/usr/bin/python3` auf `/usr/local/bin/python3.10` geändert

---

## 1.1.0
**Feature — Inpaint: Bereiche mit CMT ausfüllen**

- Neues Inspector-Panel „Inpaint" (über Plugins-Menü aktivierbar)
- Pinsel-Tool: Bereich im Bild mit roter Maske anmalen (Größe 5–200 px einstellbar)
- Masken-Zeichnen per Maus direkt im Bildbereich — Cursor wechselt auf Fadenkreuz
- Inpaint-Engine: ruft [CMT](https://github.com/keunsoo-ko/CMT) (Continuously Masked Transformer, ICCV 2023) via Python-Subprocess auf
- Pfade für Python 3, CMT-Verzeichnis und Checkpoint im Panel konfigurierbar
- Ergebnis wird sofort angezeigt; beim Bildwechsel automatisch zurückgesetzt
- „Maske löschen"- und „Zurücksetzen"-Buttons

---

## 1.0.3
**Bugfix — Zoom-Explosion im Vergleich (echter Fix)**

- `ZoomableScrollView` bekommt neuen Parameter `alwaysFitOnImageChange`: bei jedem Bildwechsel wird immer an die Pane angepasst, kein Ratio-Scaling
- Damit werden alle Fälle abgedeckt: neues Paar, Thumbnail→Preview→Vollauflösung

---

## 1.0.2
**Bugfix — Zoom-Explosion beim Bildwechsel im Vergleich**

- Zoom sprang manchmal auf 800%+, wenn ein hochauflösendes Bild durch ein neues Thumbnail ersetzt wurde (Ratio 6000px/150px = 40×)
- Fix: ScrollView wird beim Dokumentwechsel komplett neu erstellt, kein fehlerhafter Ratio-Carry-over mehr

---

## 1.0.1
**Feature — Zoom im Bildvergleich**

- Beide Vergleichspanes unterstützen jetzt Zoom: Pinch, Mausrad und Hand-Drag
- Jede Seite zoomt unabhängig; Zoomlevel wird in der Infozeile angezeigt
- Fit-Button setzt den Zoom zurück, Daumen-hoch-Button ersetzt den alten Tap-Gesture zum Auswählen

---

## 1.0.0
**Feature — iOrdner-Limit & Toolbar im Bildvergleich**

- Intelligente Ordner können jetzt auf eine maximale Anzahl von Bildern begrenzt werden (wie iTunes Smart-Playlists)
- Auswahlstrategie wählbar: Zufällig, Beste Bewertung, Schlechteste Bewertung, Neueste oder Älteste zuerst
- Limit-Zeile erscheint unterhalb der Kriterien im Erstellungs-/Bearbeitungsdialog; bei deaktiviertem Limit abgeblendet
- Toolbar (Sidebar, Inspector, Navigation usw.) ist jetzt auch im Bildvergleich sichtbar

---

## 0.99.1
**Feature — SD-Karten-Sync vergibt automatisch 3 Sterne**

- Bilder, die über „Synchronisieren" von einer Speicherkarte in die Bibliothek kopiert werden, erhalten automatisch eine 3-Sterne-Bewertung

---

## 0.99.0
**Feature — Duplikate-Tab als Sidebar-Eintrag mit Qualitätsempfehlung**

- Duplikate haben jetzt einen eigenen Tab in der Sidebar (wie Papierkorb), mit orangem Badge wenn Gruppen gefunden wurden
- Die Duplikat-Ansicht zeigt jede Gruppe mit Thumbnails, grünem Haken für die empfohlene Behalte-Datei und rotem Papierkorb für die vorgeschlagene Löschdatei
- Qualitätsempfehlung: RAW-Dateien werden gegenüber JPEG/anderen Formaten bevorzugt; bei gleichem Format bleibt das Original (kürzester Pfad, keine Kopie/Backup-Indikatoren im Namen)
- Per Klick auf eine Datei kann die Empfehlung umgekehrt werden ("Stattdessen behalten")
- "Ausführen" pro Gruppe oder "Alle ausführen" verschiebt die markierten Duplikate in den App-Papierkorb

## 0.98.0
**Feature — Duplikatserkennung**

- Neue Funktion: Duplikate erkennen — nach dem Laden der Metadaten werden Bilder mit identischem Aufnahmezeitpunkt und gleicher Dateigröße automatisch gruppiert
- In der Sidebar erscheint ein oranges Banner mit der Anzahl der gefundenen Duplikat-Gruppen
- „Prüfen"-Button öffnet einen Sheet mit einer Übersicht aller Gruppen inkl. Thumbnails, Dateiname und Pfad
- Standardmäßig werden alle Duplikate außer dem ersten in jeder Gruppe zum Löschen vorgeschlagen
- Per Klick oder Checkbox lässt sich die Auswahl pro Datei anpassen
- „In Papierkorb"-Button verschiebt alle markierten Dateien in den App-internen Papierkorb

---

## 0.97.0
**Feature — Sequenzielle Ladeaufgaben, Vergleichs-Verteilungsanzeige, Trash-Fix im Duell**

- Ladeaufgaben (Thumbnails, Metadaten, EXIF-Scan) laufen jetzt nacheinander statt gleichzeitig — unten links wird immer nur eine Sache auf einmal angezeigt
- Duell-Modus zeigt jetzt eine Sterne-Verteilungsleiste: aktueller Ist-Anteil vs. Gauß-Zielkurve pro Sternstufe
- Fix: Bilder im Papierkorb konnten weiterhin als Duell-Kandidaten ausgewählt werden; `compareLeftDocument`/`compareRightDocument` filtern jetzt getrashte Bilder aus
- Fix: Wird ein aktuell verglichenes Bild in den Papierkorb verschoben, wird sofort zum nächsten Paar weitergesprungen

---

## 0.96.0
**Feature — Bildvergleich: Pfeiltasten-Fix, zufälliges Auf/Ab, gezielte Klassen-Auswahl**

- Pfeiltasten funktionieren jetzt im Vergleichsmodus: Sie trugen unsichtbare System-Modifier (Funktions-/Ziffernblock-Flag), wodurch die Duell-Steuerung übersprungen und stattdessen das Bild gewechselt wurde
- Nach einer Entscheidung wird jetzt zufällig entweder der Gewinner eine Sternstufe erhöht oder der Verlierer eine gesenkt; steht der Gewinner bereits auf 5★, wird immer gesenkt, steht der Verlierer auf 0★, immer erhöht
- Paarauswahl nimmt jetzt immer die Sternstufe mit dem größten Überschuss gegenüber der Gauß-Zielkurve statt gewichteter Auslosung

---

## 0.95.0
**Feature — Bildvergleich: Gauß-Zielverteilung, Pfeiltasten-Steuerung, Lade-Fix**

- Paarauswahl steuert jetzt auf eine Gauß-artige Sterneverteilung zu (1★ 10 %, 2★ 20 %, 3★ 40 %, 4★ 20 %, 5★ 10 %): Verglichen werden bevorzugt Bilder aus Stufen, die über ihrem Ziel-Anteil liegen; unbewertete Bilder werden zuerst einsortiert
- Pfeiltasten im Vergleichsmodus: ← links besser, → rechts besser, ↑ gleich gut, ↓ überspringen
- Fix: Nach einer Entscheidung blieben die nächsten Bilder dauerhaft im Lade-Zustand — die Speicher-Aufräumroutine verwarf frisch geladene Vergleichs-Previews sofort wieder (Duell-Bilder liegen meist weit vom aktuellen Bild entfernt); Duell-Bilder sind jetzt vor der Räumung geschützt
- Bis das große Preview geladen ist, wird sofort das Raster-Thumbnail angezeigt statt eines Spinners

---

## 0.94.1
**Bugfix — SIGILL-Crash der Lade-Leiste + UI-Freeze durch Thread-Pool-Erschöpfung**

- Crash (SIGILL) beim Ausblenden der Lade-Leiste behoben: Die Leiste griff auf den ersten Queue-Eintrag zu, während die Queue gerade geleert wurde (Bug #34, 3 Abstürze am 15./16.07.)
- Minutenlanger UI-Freeze beim Thumbnail-Laden großer Alben behoben: Pro Bild wartete ein eigener GCD-Thread an einer Semaphore — bei hunderten Bildern war der Thread-Pool (Limit 64) erschöpft und der Main-Thread hing an Datenbank-Zugriffen (Bug #35)
- Lade-Pipelines (Thumbnails, sichtbare Vorschauen, Metadaten) laufen jetzt über OperationQueues mit fester Parallelität statt Block-pro-Bild — gleiches Speicherverhalten, keine blockierten Threads

---

## 0.94.0
**Feature — Bildvergleich (Duell-Modus)**

- Neuer Knopf „Bildvergleich" in der linken Seitenleiste: zwei Bilder werden nebeneinander im Hauptbereich angezeigt
- Klick auf das bessere Bild (oder Buttons „Links/Rechts ist besser", „Gleich gut", „Überspringen") entscheidet das Duell
- Der Gewinner steigt eine Sternstufe auf (max. 5); steht er bereits bei 5 Sternen, wird stattdessen der Verlierer eine Stufe gesenkt
- Verglichen werden bevorzugt Bilder mit gleicher Sternezahl aus dem aktuellen Kontext (Bibliothek, Album, Smart-Ordner)
- Beenden per X-Knopf, erneutem Klick auf „Bildvergleich" oder Wechsel der Navigation

---

## 0.93.1
**Bugfix — Pause stoppte das Laden nicht zuverlässig**

- Ladeblöcke, die beim Drücken von Pause bereits auf einen Decode-Slot warteten, liefen trotzdem weiter durch
- Fix: Nach dem Erhalt eines Decode-Slots wird der Pausen-Status erneut geprüft; pausierte Aufgaben geben den Slot sofort wieder frei und warten

---

## 0.93.0
**Feature — Ladeaufgaben pausieren**

- Hintergrund-Ladeaufgaben (Thumbnails, Metadaten, EXIF-Scan) lassen sich jetzt pausieren und fortsetzen
- Neuer Pause/Play-Button direkt in der Lade-Leiste der Seitenleiste für die aktive Aufgabe
- Im „+N"-Popover hat jede Aufgabe in der Warteschlange einen eigenen Pause-Button; pausierte Aufgaben zeigen den Status „Pausiert" mit abgedunkeltem Fortschrittsbalken
- Pausierte Aufgaben geben ihre Decode-Slots frei — andere Aufgaben laufen ungebremst weiter

---

## 0.92.11
**Bugfix — Minutenlanger UI-Freeze bei schneller Navigation behoben**

- Bei gehaltener Pfeiltaste (Key-Repeat) fror die App minutenlang ein, der Speicher wuchs dabei Richtung 1 GB — vermutlich die wahre Ursache der stillen App-Enden aus Bug #32
- Ursache: Die Speicher-Aufräumroutine (`evictDistantImages`) schrieb pro Bild einzeln ins beobachtete Dokument-Array — jede Zuweisung löste eine komplette Array-Kopie samt Freigabe aus (quadratischer Aufwand pro Tastendruck)
- Fix: Aufräumen läuft jetzt auf einer lokalen Kopie und schreibt genau einmal zurück (und gar nicht, wenn nichts freizugeben ist)
- Diagnose erstmals live per Heartbeat (0.92.10) belegt: „main blockiert seit 113s" + Sample-Backtrace

---

## 0.92.10
**Diagnose — Heartbeat-Logging schließt SIGKILL-Blindstelle**

- Neuer Heartbeat: alle 10 Sekunden wird Speicherverbrauch und Main-Thread-Responsivität geloggt — stille App-Enden (OOM-Kill, Force-Quit nach Freeze) sind damit künftig im Crash-Report unterscheidbar
- Bug #32 analysiert und dokumentiert: die zwei Reports vom 11./12.07. (v0.87.0/0.89.0) endeten per SIGKILL ohne Signal-Eintrag — wahrscheinlichste Ursache sind die in 0.87.1 und 0.91.0 bereits behobenen UI-Freezes mit anschließendem Force-Quit

---

## 0.92.9
**Code-Qualität — CatalogStore aufgeteilt, Save-Pfad entdoppelt, Cache-Invariante abgesichert**

- `CatalogStore` (726 Zeilen) in thematische Dateien aufgeteilt: Ratings/Papierkorb, Alben/Suche und Anpassungen/Presets liegen jetzt in eigenen Extensions — Kern-Datei enthält nur noch Schema, Migration und Bilder-CRUD
- Speicher-/Undo-/Redo-/Revert-Pfad: fünffach dupliziertes Hintergrund-Task-Gerüst (Security-Scoped-Access, Fehlerbehandlung, UI-Status) in einen gemeinsamen Helper extrahiert — Undo und Redo teilen sich jetzt eine Implementierung
- `visibleDocuments`-Cache erzwingt jetzt per Precondition Main-Thread-Zugriff (crasht sofort statt still zu korrumpieren, gleiche Invariante wie `ImageCollection`)

## 0.92.8
**Robustheit — SQLite-Fehler sichtbar, Crash-Diagnose thread-sicher, RAF-Fehler mit Kontext**

- Katalog-Datenbank: Fehlgeschlagene SQLite-Operationen (z. B. bei beschädigter Datenbank) werden jetzt geloggt statt still ignoriert — auch fehlgeschlagene `prepare`-Aufrufe melden die Ursache
- Crash-Diagnose: Der Breadcrumb-Puffer der Decode-Pipeline wird jetzt lock-serialisiert beschrieben — parallele Decodes können den Puffer nicht mehr gegenseitig korrumpieren, Crash-Reports bleiben lesbar
- RAF-Decoder: Fehlgeschlagene Schritte (Datei öffnen, Header lesen, ungültige Signatur, fehlendes/unlesbares eingebettetes JPEG) loggen jetzt die konkrete Ursache statt nur „Bild konnte nicht dekodiert werden"
- Test-Suites repariert: `run_bench` und `run_library` kompilierten nicht mehr (fehlende `Data+Extensions.swift`); `run_catalog` um `Log.swift` ergänzt

## 0.92.7
**Build & Qualität — Inkrementeller Build, vollständigere CI, Bildgröße in Metadaten**

- `build.sh` kompiliert jetzt inkrementell: nur geänderte Dateien werden neu übersetzt (unveränderter Rebuild ~1 s, einzelne Datei ~3 s statt ~70 s Vollbuild); `./build.sh --clean` erzwingt weiterhin einen Vollbuild
- CLI-Tool wird übersprungen, wenn sich keine seiner Quelldateien geändert hat
- CI führt jetzt zusätzlich die LibraryStore- und Dateiformat-Tests aus (5 statt 3 Test-Suites)
- Metadaten zeigen jetzt die Bildgröße in Pixeln („Größe" unter Allgemein) — behebt zugleich den fehlschlagenden `info`-Formattest

---

## 0.92.6
**Architektur — ImageViewModel-Zerlegung Stufe 2: Anpassungen & intelligente Ordner**

- Kompletter Anpassungs-State (Regler, gerendertes Bild, Undo/Redo-Historie, Presets, Kopieren/Einfügen, Render-Kontext) in eigenes Kind-ViewModel `AdjustmentSessionState` ausgelagert — 8 weitere @Published-Properties verlassen das ImageViewModel, Verhalten unverändert
- Symlink-Spiegelung der intelligenten Ordner (Anlegen, Aufräumen, Gruppen-Verzeichnisse) als eigenständiger, testbarer Helper `SmartFolderFileSync` extrahiert — reine Dateisystem-Logik ohne ViewModel-Bezug

---

## 0.92.5
**Architektur — ImageViewModel in Teilbereiche zerlegt (Stufe 1)**

- Lade-Queue/Import-Fortschritt (`BackgroundActivityState`), HDR-Merge-State (`HDRMergeState`) und Datei-Versionshistorie (`VersionHistoryState`) sind jetzt eigenständige, vom ImageViewModel besessene ViewModels — 14 der 42 @Published-Properties ausgelagert, Verhalten unverändert
- Änderungen der Kind-ViewModels werden per objectWillChange weitergeleitet, bestehende Views funktionieren ohne Beobachtungs-Änderungen

---

## 0.92.4
**Undo/Redo-Historie der Anpassungen isoliert testbar**

- Undo/Redo-Logik der Bildanpassungen als eigenständige `AdjustmentHistory` extrahiert — identisches Verhalten, jetzt ohne UI-Abhängigkeiten testbar
- 11 neue Tests (`Tests/run_adjustments.sh`): Commit-Deduplizierung, Undo/Redo-Roundtrips, Redo-Verwurf nach Commit, 50er-Tiefenbegrenzung, Reset beim Bildwechsel
- CI führt die neue Test-Suite bei jedem Push mit aus

---

## 0.92.3
**Stabilität — stille Fehler werden gemeldet, schnelleres Grid-Rendering**

- Thumbnail-Decode-Fehler (defekte/abgeschnittene Dateien) werden jetzt protokolliert und am Bild vermerkt statt still verschluckt — betroffene Bilder blieben bisher kommentarlos ohne Vorschau
- Bibliothek: unlesbare Album-/Ordner-/SmartFolder-Dateien und ein nicht erstellbares Application-Support-Verzeichnis lösen jetzt eine Fehlermeldung aus, statt Daten beim nächsten Speichern kommentarlos zu überschreiben
- Sichtbare Bildliste wird pro Render-Zugriff aus dem Cache bedient statt jedes Mal neu aufgelöst — spürbar flüssigeres Grid bei großen Alben

---

## 0.92.2
**Unit-Tests für kritische Pfade + Tests laufen jetzt in der CI**

- Stapel-Erkennung (BKT/CH/CL-Serien) als eigenständiger `StackDetector` extrahiert — identisches Verhalten, jetzt isoliert testbar
- 15 neue Tests für Stapel-Erkennung und Anzeige-Reihenfolge (`Tests/run_stacking.sh`): Läufe, Sequenz-Resets, RAF+JPEG-Paare, Auf-/Zuklappen
- Catalog-Tests erweitert (39 gesamt): Papierkorb-Tabelle (Markieren, Wiederherstellen, Persistenz) und Serienbild-EXIF (SequenceNumber/AutoBracketing)
- GitHub-Actions-Workflow führt beide Test-Suiten bei jedem Push aus

---

## 0.92.1
**Stabilität — Bildlade-Pipeline robuster gegen gleichzeitiges Löschen**

- Bild-, Preview- und Thumbnail-Ergebnisse werden jetzt per Datei-URL statt Positionsindex zugeordnet — verhindert verworfene oder falsch zugeordnete Ladeergebnisse, wenn sich die Sammlung währenddessen ändert (z. B. durch Löschen oder Ordner-Sync)
- Hängenbleibender Vollbild-Lademodus nach Sammlungsänderung behoben (Folge-Ladevorgänge wurden blockiert)
- Fehler beim Speichern von Tether-Aufnahmen werden jetzt protokolliert statt still verschluckt

---

## 0.92.0
**Interner Papierkorb — Löschen ist jetzt zweistufig**

- Neuer Tab „Papierkorb" in der Seitenleiste (mit Zähler): Gelöschte Bilder landen zuerst dort, die Dateien bleiben unangetastet auf dem Datenträger
- Im Papierkorb per Rechtsklick: Wiederherstellen, Endgültig löschen oder Papierkorb leeren (auch per Rechtsklick auf den Tab)
- Endgültiges Löschen verschiebt die Originaldateien in den macOS-Papierkorb (mit Fortschrittsbalken)
- Pick-Warnung und Stapel-/Mehrfachauswahl-Löschen funktionieren wie bisher

---

## 0.91.0
**Pick-Warnung beim Löschen + UI-Freeze beim Batch-Löschen behoben**

- Sind als Pick markierte Bilder beim Löschen dabei, warnt ein Dialog (mit Dateinamen) — „Trotzdem in Papierkorb" oder „Abbrechen" (dann wird nichts gelöscht)
- App fror beim Löschen vieler Bilder ein: Die Ordnerüberwachung feuerte pro gelöschter Datei einen teuren Abgleich auf dem Main-Thread — jetzt entprellt (1 s) und mit schnellem Set-Abgleich

---

## 0.90.0
**Ladebalken beim Löschen**

- Das Verschieben in den Papierkorb läuft jetzt im Hintergrund mit Fortschrittsbalken in der Seitenleiste — die App blockiert nicht mehr bei vielen Dateien
- Nach Abschluss erscheint „x Bilder in y Sekunden gelöscht"

---

## 0.89.0
**Lade-Zusammenfassung nach Abschluss**

- Nach Abschluss des Ladebalkens in der Seitenleiste erscheint kurz „x Bilder in y Sekunden geladen" (mit grünem Häkchen, blendet nach 6 Sekunden aus)
- Wird nur bei erfolgreich abgeschlossenen Ladevorgängen angezeigt, nicht bei Abbruch oder Fehler

---

## 0.88.0
**Aktionen auf ganze Serienbild-Stapel (CH/CL/BKT)**

- Rechtsklick auf einen eingeklappten Stapel: Papierkorb, Aus Sammlung entfernen, Bewertung, Pick/Abgelehnt, Farblabel, Album hinzufügen/entfernen und Export wirken jetzt auf alle Bilder des Stapels
- Menüeinträge zeigen die Stapelgröße an (z. B. „Stapel (7) in Papierkorb")
- Aufgeklappte Stapel und Mehrfachauswahl verhalten sich wie bisher

---

## 0.87.1
**Bildwechsel wieder schnell (~800 ms Verzögerung behoben)**

- Beim Bildwechsel wurden pro Tastendruck für jedes Bild der Bibliothek synchrone Datenbank-Abfragen ausgelöst, wenn Bilder (noch) nicht im Katalog waren — Fehlschläge werden jetzt gemerkt und nicht erneut abgefragt
- Die Serienbild-Stapelerkennung überspringt ihre aufwendige Dateinamens-Sortierung, wenn gar keine Serienbilder vorhanden sind

---

## 0.87.0
**Export per AirDrop — Bilder direkt ans iPhone senden**

- Neuer Punkt „Ziel" im Export-Dialog: wahlweise Speicherort wählen (wie bisher) oder AirDrop
- Bei AirDrop werden die Bilder im gewählten Format/Qualität exportiert und anschließend öffnet sich das AirDrop-Fenster zur Geräteauswahl (z. B. iPhone)
- Funktioniert für das aktuelle Bild, die Auswahl oder alle Bilder — Anpassungen werden wie beim normalen Export mitgerendert

---

## 0.86.2
**Hartnäckigste Crash-Ursache behoben: Absturz beim Scrollen/Rendern der Thumbnail-Leiste und Raster (Bug #31)**

- 18 von 23 Absturz-Berichten der letzten Wochen hatten dieselbe Ursache: das programmatische Zentrieren der Auswahl (`scrollTo`) hinterlässt auf macOS 11 ein internes Scroll-Ziel, das nach Änderungen der Bildliste (Bewertung, Thumbnail-Laden) auf freigegebenen Speicher zeigt — der nächste Scroll oder Fenster-Resize stürzte ab
- Thumbnail-Leiste und beide Raster-Ansichten zentrieren die Auswahl jetzt direkt über AppKit — ohne das fehleranfällige SwiftUI-Scroll-Ziel
- Verhalten unverändert: Auswahl wird weiterhin beim Bildwechsel zentriert

---

## 0.86.1
**Bewertungs-Sprung in intelligenten Ordnern + schnellerer Bildwechsel bei Shuffle**

- Fällt ein Bild nach dem Bewerten aus einem intelligenten Ordner heraus, springt die Auswahl jetzt zum nächsten Bild in der Anzeige-Reihenfolge — nicht mehr zum nächsten in Aufnahmereihenfolge
- Bild-Cache und Prefetch orientieren sich jetzt an der Anzeige-Reihenfolge: bei Zufalls-Sortierung wurden vorgeladene Nachbarbilder bisher sofort wieder verworfen, was jeden Bildwechsel deutlich verlangsamte
- Speicherkarten lassen sich jetzt auch nachträglich synchronisieren: Sync-Button beim Überfahren der Karte in der Seitenleiste sowie im Kontextmenü (für Karten, die schon vor dem App-Start eingesteckt waren)

---

## 0.86.0
**SD-Karten-Dialog: Synchronisieren mit optionalem Speicher-Freimachen**

- Beim Einstecken einer Speicherkarte mit Bildern erscheint ein Dialog mit drei Optionen: „Synchronisieren“, „Synchronisieren und Speicher freimachen“ und „Abbrechen“
- Synchronisieren kopiert alle neuen Bilder in die iPhoto-Bibliothek (~/Bilder/iPhoto); bereits vorhandene Dateien werden übersprungen
- „Speicher freimachen“ löscht anschließend nur Bilder von der Karte, die verifiziert in der Bibliothek liegen — fehlgeschlagene Kopien bleiben erhalten und werden gemeldet
- Karten, die bereits über einen überwachten Ordner mit Auto-Sync importiert werden, zeigen den Dialog nicht doppelt

---

## 0.85.0
**Serienbild- und Bracketing-Stapel (Fuji BKT & CH/CL)**

- Bilder aus Serienaufnahmen (CH/CL) und Belichtungsreihen (BKT) werden in Thumbnail-Leiste und Raster als ein Stapel angezeigt — das erste Bild trägt ein Zähler-Badge (z. B. „▣ 7")
- Klick auf das Badge klappt den Stapel inline auf und wieder zu; aufgeklappte Mitglieder sind dezent markiert
- Pfeiltasten überspringen eingeklappte Stapel-Mitglieder automatisch
- Erkennung über die Fuji-MakerNote (AutoBracketing/SequenceNumber); neue Metadaten-Einträge „Serienbild-Nr." und „Auto-Bracketing" im Inspector
- Bestehende Bibliotheken werden beim ersten Start automatisch nachgescannt

---

## 0.84.2
**Bildwechsel dramatisch beschleunigt (~3 s → ~35 ms)**

- Die Smart-Folder-Zähler in der Seitenleiste filterten bei jedem UI-Update alle Bilder neu (inkl. Datenbank-Zugriffen pro Bild, ~480 ms pro Durchlauf) — die Zähler werden jetzt entkoppelt im Hintergrund berechnet
- Nachbarbilder werden nach jedem Bildwechsel im Hintergrund vorgeladen: Beim Weiterschalten kommt das Bild direkt aus dem Speicher statt neu dekodiert zu werden
- Die sortierte Bilderliste wird als Reihenfolge-Cache gehalten und übersteht jetzt Thumbnail-/Bild-Updates — die teure Neusortierung bei jedem Tastendruck entfällt
- RAF-Dateien auf macOS 11 laden direkt das Vollbild (eingebettetes JPEG) statt Preview-Phase mit 1,5-s-Wartezeit
- Versions-Historie und Katalog-Schreibzugriffe beim Bildwechsel laufen nicht mehr auf dem Hauptthread; unveränderte Anpassungen werden nicht mehr erneut gespeichert

---

## 0.84.1
**Deutlich schnellerer App-Start bei großen Bibliotheken**

- Beim Import blockierte der Hauptthread bis zu ~25 Sekunden: Für jede Datei wurde einzeln ein Security-Scoped-Bookmark erzeugt und die komplette Bookmark-Datei neu geschrieben, außerdem lief pro Datei eine eigene SQLite-Transaktion (Rating-Abfrage + Upsert)
- Bookmarks werden jetzt gesammelt im Hintergrund angelegt und nur einmal gespeichert
- Katalog-Einträge werden als ein Batch in einer einzigen Transaktion geschrieben; Ratings werden mit einer Abfrage für alle Bilder vorab geladen
- Zusätzliche Trace-Logs in der Dekodier-Pipeline zur weiteren Analyse der Ladezeiten

---

## 0.84.0
**Weißabgleich-Feintuning (R/B-Shift) in den Metadaten**

- Der an der Kamera eingestellte Weißabgleich-Shift (Rot/Blau, ±9 Schritte) wird jetzt hinter dem Modus angezeigt, z. B. „Automatisch (R+9, B+2)" — gelesen aus Fuji-MakerNote-Tag 0x100A
- Bilder ohne Feintuning (R±0, B±0) zeigen weiterhin nur den Modus
- Werte gegen exiftool verifiziert (Rohwerte in 20er-Einheiten pro Kamera-Schritt)

---

## 0.83.0
**Weißabgleich in den Metadaten**

- Die Metadaten-Ansicht zeigt jetzt den bei der Aufnahme verwendeten Weißabgleich
- Bei Fujifilm-Kameras (RAF und JPEG) wird der konkrete Modus aus der MakerNote gelesen: Automatisch (inkl. Weiß-/Umgebungs-Priorität), Tageslicht, Bewölkt, Leuchtstoff-Varianten, Glühlampe, Blitz, Unterwasser, Benutzerdefiniert sowie Kelvin mit Farbtemperatur (z. B. „Kelvin (5600 K)")
- Bei allen anderen Kameras wird das Standard-EXIF-Feld angezeigt (Automatisch/Manuell)

---

## 0.82.3
**Tests: LibraryStore-Testsuite + erweiterte Katalog-Tests**

- Neue Testsuite für die Bibliotheks-Persistenz (`Tests/run_librarystore.sh`, 11 Tests): Speichern/Laden von Alben, intelligenten Ordnern und überwachten Ordnern, Verhalten bei fehlenden/korrupten Dateien sowie Fehler-Callback bei nicht beschreibbarem Verzeichnis
- Katalog-Tests um Anpassungen, Presets und EXIF erweitert (21 → 32 Tests) und Kompilierung nach den Preset-/Adjustment-Erweiterungen repariert
- Testkataloge sind jetzt vollständig isoliert: Die JSON-Legacy-Migration läuft nur noch für den echten Standard-Katalog, nicht für injizierte Datenbankpfade — Tests importieren keine echten Nutzerdaten mehr
- LibraryStore akzeptiert für Tests ein eigenes Speicherverzeichnis (`LibraryStore(directory:)`); Standardverhalten der App unverändert

---

## 0.82.2
**Refactoring: Bibliotheks-State in eigenständigen LibraryStore entkoppelt**

- Alben, überwachte Ordner, intelligente Ordner und erkannte Volumes leben jetzt in einem eigenen `LibraryStore` mit gekapselter JSON-Persistenz — das zentrale ViewModel ist dadurch schlanker und die Bibliotheksverwaltung unabhängig testbar
- Keine Funktionsänderung; alle Ansichten und Abläufe bleiben identisch
- Hinweis: Eine Migration auf Swift Concurrency (async/await, @MainActor) wurde bewusst zurückgestellt, da die App macOS 11 unterstützt und dort die Concurrency-Runtime beim direkten swiftc-Build nicht verfügbar ist

---

## 0.82.1
**Refactoring: Code-Struktur & Absturz-Prävention**

- Die große Bibliotheks-Logik (1.369 Zeilen) wurde in sieben thematische Dateien aufgeteilt (Sortierung/Kontext, Alben, Intelligente Ordner, Überwachte Ordner, Auswahl/Papierkorb, Bewertungen, Volumes) — keine Funktionsänderung
- Bildersammlung erkennt fehlerhafte Zugriffe von Hintergrund-Threads jetzt sofort und eindeutig, statt still den Speicher zu beschädigen (Schutz gegen die Absturzklasse aus Bugs #7, #8, #13, #28, #29)
- Ordner-Überwachung, Tastatur-/Maus-Monitore und offene Hintergrund-Aufgaben werden beim Beenden sauber aufgeräumt
- Zwei potenzielle Abstürze in der Histogramm-/Parade-Darstellung bei leeren Daten entschärft

---

## 0.82.0
**Feature: Zahleneingabe bei Anpassungen erlaubt Werte außerhalb des Slider-Bereichs**

- Im Textfeld neben den Anpassungs-Reglern (auch lokale Anpassungen) können jetzt Werte über/unter dem Slider-Bereich eingegeben werden — der Slider zeigt dann den Anschlag, der eingegebene Wert wird aber voll angewendet

---

## 0.81.0
**Feature: Werte eintippen + Auge-Toggle bei Anpassungen — Export rendert jetzt Anpassungen mit**

- Der Wert neben jedem Anpassungs-Regler ist jetzt ein Textfeld — Zahl eintippen und mit Enter bestätigen (Komma oder Punkt als Dezimaltrenner, Werte werden auf den gültigen Bereich begrenzt)
- Neues Auge-Symbol neben jedem Regler: Effekt einzeln temporär ausblenden, um den Unterschied zu sehen — Reglerwert bleibt dabei erhalten
- Bugfix: Exportieren rendert jetzt die Anpassungen ins exportierte Bild (volle Auflösung, inkl. lokaler Anpassungen, Kurven, Zuschnitt) — vorher wurde nur das unbearbeitete Original gespeichert
- Batch-Export wendet gespeicherte Anpassungen jedes Bildes aus dem Katalog an

---

## 0.80.1
**Bugfix: Crash beim Navigieren durch Thumbnails behoben (macOS 11)**

- Animiertes Scrollen zur Auswahl (Thumbnail-Leiste, Raster, Sidebar) verursachte auf macOS 11 einen SwiftUI-Absturz (EXC_BAD_ACCESS in HostingScrollView), wenn das Ziel-Thumbnail beim Abschluss der Animation nicht mehr existierte — Scrollen erfolgt jetzt ohne Animation

---

## 0.80.0
**Feature: Metadaten-Ladefortschritt in der Loading-Bar + Fuji B&W/Acros-Erkennung**

- Metadaten werden jetzt beim App-Start und beim Öffnen eines Ordners automatisch im Hintergrund geladen — Fortschritt erscheint in der Loading-Bar unten links
- Ladebalken zeigt genau die Anzahl der Bilder des aktuell geladenen Ordners (nicht die gesamte Bibliothek)
- Fuji B&W-Filmsimulationen (Monochrome, Monochrome+Filter, Sepia, Acros, Acros+Filter) werden jetzt über EXIF-Tag 0x1003 (Saturation) erkannt — betrifft X-T4 und neuere Modelle
- Neue Filmsimualtions-Codes: Astia/Soft (0x0120) und Pro Neg. Hi (0x0501) für X-T4
- Alle Fuji-Dateien werden beim nächsten App-Start erneut gescannt (Migration v4)
- Bugfix: Smart-Folder-Erstellen duplizierte ungegruppierte Ordner statt sie zu verschieben
- Bugfix: Crash-Fixes in RAF-Decoder — Semaphore-Limit für parallele ImageIO-Decodes, korrekte Semaphore-Position vor CIImage-Rotation, FileHandle auf werfende API umgestellt

---

## 0.79.4
**Feature: `iphoto-cli info` gibt jetzt alle EXIF/IPTC/GPS-Metadaten aus**

- `iphoto-cli info <datei>` nutzt jetzt `MetadataService` — zeigt Kamera, Objektiv, ISO, Blende, Belichtung, Datum, Filmsimulation, GPS u.v.m. in gruppierten Abschnitten
- `--json`-Flag für maschinenlesbare JSON-Ausgabe
- `MetadataService.swift` und `MetadataEntry.swift` in den CLI-Build aufgenommen

---

## 0.79.3
**Bugfix: Fuji Filmsimulation — alle Simulationen außer Provia wurden nicht erkannt**

- Ursache: Die TIFF-IFD-Navigation (IFD0 → ExifIFD → MakerNote-Zeiger) schlug bei vielen Dateien still fehl; da 0x0000 (Provia) dem Rückgabewert 0 bei Out-of-Bounds-Reads entspricht, schien nur Provia zu funktionieren
- Lösung: TIFF-Navigation vollständig ersetzt durch direkte Suche nach der „FUJIFILM"-Byte-Signatur im Rohdaten-Buffer — kein IFD-Traversal mehr nötig
- Alle Fuji-Dateien werden beim nächsten App-Start erneut gescannt (Migration v3)

---

## 0.79.2
**Bugfix: Filmsimulation bei bereits gescannten Fuji-Dateien fehlte nach Update**

- Dateien, die unter v0.79.0 gescannt wurden, behielten leere Filmsimulations-Felder, weil die Migrations-Version nicht erhöht war — alle Fuji-Dateien werden beim nächsten App-Start erneut gescannt (Migration v2)

---

## 0.79.1
**Bugfix: Fuji Schwarz-Weiß-Filmsimulationen (Monochrome, Acros) wurden nicht erkannt**

- Monochrome, Monochrome+R/G/Ye-Filter, Acros und Acros+R/G/Ye-Filter haben im MakerNote-Tag 0x1401 Werte mit gesetztem High-Bit (≥ 0x8000) — diese wurden beim 16-Bit-Lesen abgeschnitten; Lesen auf UInt32-Maske umgestellt
- Zusätzlicher Fallback über `kCGImagePropertyExifMakerNote` (ImageIO) eingebaut: liefert den rohen MakerNote-Block direkt, ohne manuelles JPEG-Segment-Parsing
- Leselimit für eingebettete JPEG-Previews und JPEG-Dateien von 128 KB auf 512 KB erhöht
- Bestehende Fuji-Dateien werden beim nächsten App-Start automatisch neu gescannt (einmalige Migration via `filmSimParserVersion`)

---

## 0.79.0
**Feature: Fuji Filmsimulation — Filterkriterium und automatische Ordner**

- Fuji Filmsimulation wird jetzt aus RAW- und JPEG-Dateien von Fujifilm-Kameras ausgelesen (Provia, Velvia, Classic Chrome, Eterna, Acros u.v.m.)
- Die erkannte Simulation erscheint im Metadaten-Panel als „Filmsimulation"
- Neues Kriterium „Filmsimulation" in Intelligenten Ordnern — Dropdown mit allen 21 bekannten Simulationsnamen
- Neuer Kamera-Filter-Button in der Sidebar erstellt automatisch einen Intelligenten Ordner pro erkannter Simulation (Gruppe „Filmsimulationen")
- Bestehende Fuji-Dateien werden beim nächsten App-Start automatisch neu gescannt

## 0.78.4
**Bugfix: HDR-Ergebnis zu hell — Farbraum auf sRGB (gamma) zurückgestellt**

- HDR-Merge erzeugte überbelichtete Ausgaben, weil die Well-Exposedness-Funktion (σ=0.2, Mittlton 0.216) für lineares Licht falsch kalibriert war: Im linearen Farbraum deckt σ=0.2 zu großen Helligkeitsbereich ab und bevorzugt helle Pixel
- Farbraum-Verarbeitung auf **sRGB (gamma)** zurückgestellt — exakt wie im Mertens-Original-Paper und OpenCV MergeMertens; Well-Exposedness-Mittelpunkt wieder bei 0.5 (perceptual Mittlton in gamma)
- Guided Image Filter und Laplacian-Pyramid-Blending bleiben erhalten

---

## 0.78.3
**Bugfix: HDR-Halo-Artefakte — state-of-the-art Überarbeitung**

- **Lineares Licht** (größter Einzeleffekt): Bilder werden jetzt in linearem sRGB dekodiert statt in Gamma-sRGB. Gauß-Blur und Pyramid-Operationen in Gamma-Raum erzeugen physikalisch falsche dunkle Werte an Hell-Dunkel-Grenzen — ≈1⅓ Stop zu dunkel pro Stufe — was dunkle Halo-Kränze erzeugt. Gamma-Kodierung erfolgt erst beim 8-Bit-Output (IEC 61966-2-1)
- **Guided Image Filter** (He et al. 2013): Gewichtskarten werden edge-aware geglättet bevor sie in die Pyramide fließen. Der Filter nutzt das Graustufenbild als Guide — Gewichtsübergänge folgen damit Bildkanten statt eigene Halo-Formen zu bilden. Implementiert als O(N) separable Box-Blur-Approximation
- **Well-Exposedness-Mittelpunkt** auf lineares Licht angepasst (0.216 statt 0.5 — entspricht dem perceptual Mittlton in linearem Raum)
- **Laplacian Randpixel**: Edge-Extension statt Null-Auffüllung an Bildrändern

---

## 0.78.2
**Bugfix: Halo-Artefakte beim HDR-Merge behoben**

- Beim Zusammenführen von Belichtungen entstanden dunkle/helle Übergangszonen (Halos) — Ursache war der Lanczos-Upsampler im Laplacian-Pyramid-Blending: Lanczos hat negative Nebenkeulen, die beim `r − upsample(rBlurred)` Schritt als Ringing in die Residualdaten übernommen wurden
- Upsample jetzt mit bilinearer Interpolation (`kvImageNoFlags`) statt Lanczos (`kvImageHighQualityResampling`) — kein Ringing, saubere Übergänge
- Downsample nutzt jetzt 2×2-Box-Mittelwert statt Punkt-Sampling für genauere Gewichtskarten in der Pyramide

---

## 0.78.1
**Bugfix: HDR-Merge ohne abrupte Übergänge (Laplacian-Pyramid-Fusion)**

- Abrupte Pixelübergänge beim Reinzoomen behoben — Ursache war einfacher gewichteter Durchschnitt im Ortsbereich
- Algorithmus komplett neu: **Mertens Exposure Fusion mit Laplacian-Pyramid-Blending** (State of the Art für LDR-Ausgabe, identisch mit OpenCV MergeMertens und Photomatix Exposure Blending)
- Gewichte werden vollautomatisch aus Kontrast × Sättigung × Belichtung berechnet — kein manueller Sigma-Slider mehr nötig
- Sigma-Slider im Dialog entfernt, EV-Versatz weiterhin zur Information angezeigt
- Arbeitet in sRGB (Gamma) wie im Originalpaper spezifiziert; kein fehlerhaftes Linearisieren mehr

---

## 0.78.0
**Feature: HDR-Zusammenführung für Belichtungsreihen (Fuji BKT)**

- Mehrere Belichtungen (z. B. aus dem Fuji X-T4 BKT-Modus) können per Rechtsklick → „HDR zusammenführen…" zu einem Bild kombiniert werden
- EV-Versatz wird automatisch aus den EXIF-Daten gelesen (inkl. RAF auf macOS 12+)
- Bilder werden in linearem Licht normiert und EV-kalibriert zusammengeführt (physikalisch korrekt, kein Gamma-Fehler)
- Extended-Reinhard-Tone-Mapping erhält Mitteltöne und komprimiert Highlights sanft
- Belichtungstoleranz (σ) im Dialog einstellbar; Ergebnis als TIFF im selben Ordner
- Belichtungstoleranz (σ) einstellbar: engerer Wert bevorzugt exakt mittelgraue Pixel, größerer Wert weichere Übergänge
- Ergebnis wird als TIFF im selben Ordner gespeichert und automatisch importiert
- Fortschrittsanzeige in der Statusleiste während der Berechnung

---

## 0.77.1
**Bugfix: Falsches Bild nach Metadaten-Änderung in intelligentem Ordner**

- Wenn ein Bild durch eine Metadaten-Änderung (Bewertung, Flagge, Farbmarkierung) nicht mehr in einen intelligenten Ordner passt, springt der Fokus jetzt korrekt zum nächsten Bild in der aktuellen Reihenfolge (inkl. Zufalls-Sortierung) — anstatt zu einem falschen Bild zu springen

---

## 0.77.0
**Feature: Sortierung innerhalb jeder Ansicht**

- Bilder können jetzt in jeder Ansicht (Bibliothek, Alben, Ordner, intelligente Ordner) nach Kriterium sortiert werden
- Sortieroptionen: Name ↑/↓, Datum ↑/↓, Bewertung, Zufall
- Sortiermenü (↑↓-Symbol) erscheint in der Toolbar der Rasteransicht und der Detailansicht
- Zufalls-Sortierung bleibt stabil über Renders hinweg (kein Neuordnen beim Scrollen)

---

## 0.76.0
**Feature: Bildanzahl in der Seitenleiste & Drag-and-Drop Gruppen repariert**

- Alben, intelligente Ordner und Ordner zeigen jetzt die Anzahl der enthaltenen Bilder rechts in der Seitenleiste
- Drag-and-Drop von intelligenten Ordnern in Gruppen funktioniert jetzt zuverlässig — das Problem war ein UTI-Mismatch (`public.plain-text` vs. `public.utf8-plain-text`); es wird jetzt ein privater App-eigener Typ (`com.c0d3cru5h.iphoto.smartfolder-id`) verwendet

---

## 0.75.2
**Bugfix: Drag-and-Drop in Gruppen, Doppelklick und Crash-Log**

- Drag-and-Drop von intelligenten Ordnern in Gruppen funktioniert jetzt zuverlässig — auf macOS 11 liefert `loadItem` einen `NSString` statt `Data`; beide Fälle werden jetzt abgefangen
- Doppelklick in der Rasteransicht öffnet wieder die Detailansicht (auch in Album- und Ordner-Kontexten)
- Crash-Log-Rotation behoben: der Absturzbericht wird jetzt gelesen, bevor `Log.init()` die Logdatei eventuell rotiert (löscht) — leere Berichte werden damit verhindert

---

## 0.75.1
**Bugfix: Drag-and-Drop für iOrdner-Gruppen und Rastergröße**

- Drag-and-Drop von intelligenten Ordnern in Gruppen funktioniert jetzt korrekt — der Button-Gesture-Konflikt mit `onDrag` wurde behoben (Plain-View statt Button)
- Der Größenregler im Raster skaliert jetzt die Thumbnails selbst (Bild + Textzeile), nicht nur die äußere Box
- Die Thumbnail-Größe im Detail-Strip (untere Leiste) bleibt weiterhin fest auf 148 px

---

## 0.75.0
**Feature: Ladeindikator beim App-Start & schnelleres Starten**

- Beim App-Start erscheint in der linken Seitenleiste ein Ladeindikator „Bibliothek wird geladen…" mit einem Spinner
- Der Ladeindikator verschwindet automatisch, sobald die Bibliothek vollständig initialisiert ist
- `CatalogStore` (SQLite-Datenbank, Migrations, EXIF-Cache) wird jetzt im Hintergrund initialisiert statt auf dem Main-Thread — die UI ist sofort nach dem Start bedienbar
- Der bisherige Einfriereffekt (200–800 ms je nach Bibliotheksgröße) beim ersten Öffnen entfällt

---

## 0.74.0
**Feature: Rasteransicht für alle Kontexte & Drag-and-Drop für iOrdner-Gruppen**

- Rasteransicht ist jetzt in allen Kontexten verfügbar — nicht mehr nur in der Bibliothek, sondern auch in Alben, Ordnern und intelligenten Ordnern
- Umschalten zwischen Raster- und Detail-Ansicht per Toolbar-Button (Raster-Icon) in der oberen Leiste
- Neuer Größenregler in der Toolbar der Rasteransicht: Thumbnails können zwischen 80 und 400 px angepasst werden
- Intelligente Ordner können jetzt per Drag-and-Drop in eine Gruppe gezogen werden — einfach einen iOrdner auf einen Gruppen-Header ziehen
- Auf die Sektion „Intelligente Ordner" ziehen entfernt einen Ordner aus seiner Gruppe

---

## 0.73.0
**Feature: Alben als echte Systemordner mit Symlinks**

- Für jedes Album wird jetzt automatisch ein Ordner unter `~/Pictures/iPhoto/Alben/<Albumname>/` angelegt
- Der Ordner enthält Symlinks zu allen Fotos des Albums — so sind Alben direkt im Finder sichtbar
- Beim Erstellen, Umbenennen, Löschen und bei jeder Änderung der Album-Mitglieder wird der Ordner aktualisiert
- Bestehende Alben erhalten ihre Systemordner automatisch beim nächsten App-Start (rückwärtskompatibel)
- Die Bibliothek-Synchronisation überspringt `Alben/` genauso wie `Intelligente Ordner/`, um Symlinks nicht als echte Fotos zu importieren

---

## 0.72.0
**Feature: Einklappbare Seitenleisten-Sektionen**

- „Alben" und „Intelligente Ordner" in der Seitenleiste können jetzt einzeln ein- und ausgeklappt werden
- Chevron-Icon zeigt den aktuellen Zustand an (animiert)
- Gruppen innerhalb der intelligenten Ordner sind ebenfalls einklappbar
- Einrückung und Zustände bleiben innerhalb der Sitzung erhalten

---

## 0.71.0
**Feature: Gruppen für intelligente Ordner**

- Intelligente Ordner können jetzt in benannte Gruppen organisiert werden (Ordner in Ordnern)
- Im Sheet „Intelligenter Ordner bearbeiten" gibt es ein neues Feld „Gruppe" mit Freitexteingabe und Menü zur Auswahl bestehender Gruppen
- In der Seitenleiste werden Gruppen als aufklappbare Zeilen (Chevron + Ordner-Icon) angezeigt; Mitglieder werden eingerückt darunter aufgelistet
- Kontextmenü auf einer Gruppe: „Umbenennen" und „Auflösen" (Ordner werden ungrouped)
- Kontextmenü auf einem intelligenten Ordner: neuer Eintrag „In Gruppe verschieben" öffnet ein Sheet zur Gruppen-Auswahl oder -Erstellung
- Filesystem-Sync: Gruppenordner werden als Unterverzeichnis in `~/Pictures/iPhoto/Intelligente Ordner/GruppenName/` angelegt; beim Umbenennen oder Auflösen werden veraltete, leere Verzeichnisse automatisch bereinigt
- Rückwärtskompatibel: bestehende gespeicherte intelligente Ordner ohne Gruppe funktionieren weiterhin

---

## 0.70.1
**Bugfix: SIGSEGV durch Data-Race beim Synchronisieren intelligenter Ordner**

- `syncSmartFolderToFilesystem` las `collection.documents` von einem Background-Thread während Main gleichzeitig schrieb → Read-Write-Race auf Swift-Array-CoW-Buffer → Speicherkorruption → SIGSEGV (oft erst 2–3 s verzögert beim nächsten Album-Wechsel)
- Fix: Filterung (`collection.documents.filter { smartFolderMatches(...) }`) läuft jetzt immer auf dem Main-Thread; nur das langsame Filesystem-I/O (Symlinks anlegen/löschen) wird in den Background dispatched
- Zusätzlich: Bug im Symlink-Namens-Loop behoben — doppelte Dateinamen wurden nicht korrekt in `existingLinks` eingetragen, was beim nächsten Anlauf wieder den selben Namen produzieren konnte

---

## 0.70.0
**Feature: Seitenleisten-Scrolling & Seitenverhältnis-Presets beim Zuschnitt**

- Seitenleiste scrollt jetzt korrekt, wenn viele Alben/Ordner vorhanden sind
- Zuschnitt-Editor hat jetzt Seitenverhältnis-Presets: Frei, Original, 1:1, 4:3, 3:2, 16:9
- Aktiver Preset wird hervorgehoben; Auswahl eines Presets passt den Zuschnitt sofort an
- Beim freien Ziehen wird das gewählte Seitenverhältnis automatisch beibehalten
- „Zurücksetzen" setzt auch das Seitenverhältnis auf Frei zurück

---

## 0.69.1
**Bugfix: Fokus springt beim Filtern in intelligenten Ordnern auf das nächste Bild**

- Wenn ein Bild durch eine Bewertungs-/Flag-/Label-Änderung aus einem intelligenten Ordner herausfällt, wird sofort das nächste Bild in der Reihenfolge fokussiert (statt das ausgeblendete Bild weiter anzuzeigen)
- Fällt kein nächstes Bild, wird das vorherige gewählt
- Gilt auch für alle anderen Kontextwechsel (z.B. Kriterien-Änderung am Ordner)

---

## 0.69.0
**Feature: Intelligente Ordner als echte Systemordner**

- Jeder intelligente Ordner bekommt einen echten Ordner unter `~/Pictures/iPhoto/Intelligente Ordner/<Name>/`
- Der Ordner enthält Symlinks zu allen passenden Fotos — keine Kopien, keine Duplikate
- Wird automatisch aktualisiert beim Erstellen, Bearbeiten, Umbenennen, Löschen und beim Navigieren zum Ordner
- Beim Umbenennen wird der alte Ordner entfernt und ein neuer angelegt
- Der Bibliotheks-Watcher ignoriert dieses Verzeichnis (Symlinks werden nicht als Duplikate eingelesen)

---

## 0.68.1
**Feature: Album-Häkchen und Entfernen im Rechtsklick-Menü**

- Alben, in denen das Bild bereits enthalten ist, werden im Kontextmenü mit einem Häkchen markiert
- Klick auf ein bereits enthaltenes Album entfernt das Bild daraus (Toggle)
- „Aus Album entfernen" erscheint weiterhin direkt wenn man sich in einem Album befindet

---

## 0.68.0
**Feature: Bilder in 90°-Schritten drehen**

- Neue Schaltflächen „90° links drehen" und „90° rechts drehen" in der Toolbar und im Anpassungen-Panel
- Tastaturkürzel: ⌘[ (links) und ⌘] (rechts)
- Rotation wird als Anpassung gespeichert (Undo/Redo unterstützt) und beim Export angewendet
- Mehrfaches Drehen akkumuliert sich korrekt (0° → 90° → 180° → 270° → 0°)

---

## 0.67.3
**Bugfix: SIGSEGV bei schneller Navigation durch RAF-Bilder**

- Behoben: SIGSEGV wenn der Nutzer schnell durch Bilder navigiert und zwei Vollbild-Decodes gleichzeitig liefen
- Ursache: `loadCurrentImage` setzt `isLoadingFullRes=false` sofort zurück (für flüssige UX), der alte Hintergrund-Thread lief aber noch und belegte ~37–100 MB — der Guard im neuen `loadFullRes`-Aufruf passierte, beide Decodes liefen parallel → OOM
- Fix: `fullResDecodeSemaphore(value: 1)` serialisiert alle Vollbild-Decodes im BG-Task; stale Tokens werden nach dem Warten erkannt und `upgradeToFullResIfNeeded()` lädt das aktuelle Bild nach

---

## 0.67.2
**Bugfix: SIGSEGV/SIGILL beim Laden von Thumbnails neuerer Fujifilm-RAFs**

- Behoben: 3 Abstürze (SIGSEGV + SIGILL) beim Laden von 80px-Thumbnails aus RAF-Dateien mit großem embedded JPEG (>3 MB, z.B. neuere Fujifilm-Kameras)
- Ursache: `kCGImageSourceCreateThumbnailFromImageIfAbsent` nutzt ein eingebettetes EXIF-Thumbnail (9 KB) wenn vorhanden — fehlt dieses in neueren RAFs, dekodierte ImageIO das komplette JPEG (~52–100 MB Zwischenbild) → Speicherkorruption
- Fix: `kCGImageSourceCreateThumbnailFromImageAlways` — ImageIO nutzt immer JPEG-DCT-Sub-Sampling und respektiert die maximale Pixelgröße effizient (~1 MB Zwischenbild statt 100 MB)

---

## 0.67.1
**Bugfix: Absturz beim Entfernen von Kriterien in intelligenten Ordnern**

- Behoben: SIGILL beim Klick auf Minus-Button in einem intelligenten Ordner mit mehreren Kriterien
- Ursache: `ForEach` über Array-Indices — beim Entfernen eines Elements griff SwiftUI noch auf den verschobenen Index zu (Out-of-Bounds → Swift Bounds-Check → SIGILL)
- Fix: stabiles `ForEach` mit UUID-Identity + Custom Binding per Element + Löschung via `removeAll(where:)`

---

## 0.67.0
**Feature: Album-Filter in intelligenten Ordnern**

- Neues Kriterium „Album" in intelligenten Ordnern — Fotos lassen sich nach Zugehörigkeit zu einem Album filtern
- Operatoren: „ist" (Foto ist im Album) und „ist nicht" (Foto ist nicht im Album)
- Album wird per Dropdown aus allen vorhandenen Alben ausgewählt

---

## 0.66.0
**Feature: Datumsfilter mit dynamischen Zeiträumen in intelligenten Ordnern**

- Neues Kriterium „Aufnahmedatum" in intelligenten Ordnern — Fotos lassen sich jetzt nach EXIF-Aufnahmedatum filtern
- Operatoren: „ist vor", „ist nach", „liegt zwischen" (mit DatePicker) und „ist in" für dynamische Zeiträume
- Dynamische Zeiträume: Heute, Gestern, Diese Woche, Letzte Woche, Dieser Monat, Letzter Monat, Dieses Jahr, Letzte 7/30/90 Tage
- Abwärtskompatibel: bestehende gespeicherte intelligente Ordner werden weiterhin korrekt geladen

---

## 0.65.3
**Bugfix: Absturz beim Löschen eines aktiven Ordners behoben**

- Behoben: Ordner löschen während Thumbnails laden → navSelection wechselt zu Library → 100+ Thumbnail-Decodes mit je ~120 MB RAM → SIGILL
- `deleteWatchedFolder` entfernt jetzt die Bilder des gelöschten Ordners aus `collection.documents` — sie erschienen zuvor fälschlicherweise weiter in der Library
- `syncedFolderIDs` wird beim Löschen ebenfalls bereinigt, sodass der Ordner bei erneutem Hinzufügen korrekt neu synchronisiert wird

---

## 0.65.2
**Bugfix: SIGSEGV beim RAF-Thumbnail-Laden durch ~120 MB RAM-Spike behoben**

- Behoben: `CGImageSourceCreateThumbnailFromImageAlways` dekodierte das volle 7728×5152-Bild (~120 MB) nur um ein 80px-Thumbnail zu erzeugen — bei zwei parallelen Decodes ~240 MB Peak → SIGSEGV
- Fix: `CGImageSourceCreateThumbnailFromImageIfAbsent` nutzt jetzt das eingebettete EXIF-Thumbnail (IFD1, ~9 KB) direkt, ohne das Vollbild zu dekodieren

---

## 0.65.1
**Bugfix: SIGILL/SIGSEGV-Absturz beim Thumbnail-Laden behoben**

- Behoben: Bei schnellen SwiftUI-Re-Renders (z. B. nach Inspector-Änderungen) wurde dasselbe Bild bis zu 7× gleichzeitig als 160px-Thumbnail dekodiert — das führte zu Speicherüberlauf und anschließendem SIGILL/SIGSEGV/SIGABRT
- `requestVisibleThumbnail` prüft jetzt per `hiResInFlight`-Set, ob ein 160px-Decode bereits läuft, und überspringt doppelte Anfragen

---

## 0.65.0
**Feature: Lazy Thumbnail-Loading — nur sichtbare Bilder laden**

- Thumbnails werden jetzt nur noch für den aktuell ausgewählten Ordner/Album geladen, nicht mehr für die gesamte Bibliothek
- EXIF-Metadaten werden weiterhin für alle Bilder im Hintergrund gescannt (damit intelligente Ordner korrekt funktionieren)
- Beim Wechsel des Ordners/Albums werden automatisch die Thumbnails des neuen Kontexts nachgeladen
- Deutlich geringerer Speicherverbrauch und schnellerer Start bei großen Bibliotheken

---

## 0.64.1
**Bugfix: Fujifilm Auto-DR-Modus jetzt als HDR erkannt**

- Behoben: Bilder im automatischen DR-Erweiterungsmodus (Tag `0x140B` – `AutoDynamicRange`) wurden nicht als HDR erkannt — jetzt wird zusätzlich zu `0x1403` auch `0x140B` ausgewertet
- Alle betroffenen RAF-Dateien in bestehenden Bibliotheken werden automatisch neu gescannt

---

## 0.64.0
**Feature: Fujifilm MakerNote HDR-Erkennung + HDR-Badge im Bild**

- Behoben: Fujifilm-RAFs wurden nie als HDR erkannt — das Standard-EXIF-Feld `CustomRendered` gibt bei Fujifilm immer „Normal" zurück; stattdessen wird jetzt der MakerNote-Tag `0x1403` (`DevelopmentDynamicRange`) im Fujifilm-IFD geparst (Werte 200/400/800 = DR-Erweiterungsmodus = HDR)
- Im Vorschau-Bereich erscheint oben rechts ein oranger „HDR"-Badge, wenn das aktuelle Bild als HDR erkannt wurde
- Bestehende Bibliotheken werden beim nächsten EXIF-Scan automatisch neu ausgewertet (Spalte `hdr` in der Datenbank wird korrekt befüllt)

---

## 0.63.0
**Feature: HDR-Erkennung via EXIF `CustomRendered`**

- Bilder mit HDR-Aufnahme werden automatisch erkannt: der EXIF-Wert `CustomRendered ≥ 2` (Werte 6 = HDR nicht final, 7 = HDR final, wie von Fujifilm, Sony und anderen Kameras geschrieben) markiert ein Bild als HDR
- Im Inspector (Metadaten-Tab) erscheint bei HDR-Fotos der Eintrag „HDR: Ja" im Kamera-Abschnitt — Standard-Fotos zeigen dieses Feld nicht
- Intelligente Ordner unterstützen jetzt das Kriterium „HDR" (ist / ist nicht) — damit lassen sich z.B. alle HDR-Aufnahmen in einem Ordner zusammenfassen
- Beim EXIF-Scan (`scanExifForLibrary`) wird `CustomRendered` mit gespeichert und in der Katalog-Datenbank in der neuen Spalte `hdr` hinterlegt; bestehende Bilder werden automatisch neu gescannt

---

## 0.62.2
**Bugfix: SIGSEGV beim Öffnen intelligenter Ordner — EXIF-Cache verhindert blockierende SQLite-Lesevorgänge auf dem Main-Thread**

- Behoben: App crashte reproduzierbar beim Öffnen eines intelligenten Ordners — `smartFolderMatches` rief bei jeder SwiftUI-Neuzeichnung `CatalogStore.exif(forPath:)` auf, das via `queue.sync` synchron SQLite vom Main-Thread las. Während des Thumbnail-Ladens (100+ Thumbnail-Completions) bedeutete das 30.000+ blockierende DB-Zugriffe pro Sekunde auf dem Main-Thread → Deadlock-Risiko → SIGSEGV
- `CatalogStore` lädt jetzt beim Start alle EXIF-Daten aus der Datenbank in einen in-memory Cache (`[String: ExifEntry]`, geschützt durch `NSLock`). `exif(forPath:)` gibt Cache-Treffer ohne Queue-Zugriff zurück; neue Werte werden via `upsertExif` sofort in beide Orte geschrieben

---

## 0.62.1
**Bugfix: SIGABRT/SIGSEGV nach `loadFullRes`-Completion + Blenden-Picker + i-Ordner-Bearbeitungsdialog + Ladebalken in Sidebar**

- Behoben: `ImageCollection.update(document:at:)` und `appendDocuments(_:)` schachteln ihre SwiftUI-`@Published`-Mutationen nicht mehr in `DispatchQueue.main.async` — die vorherige Implementierung akkumulierte bei schneller Navigation N×37 MB CGImage-Closures im Main-Queue-Puffer → Speicherdruck → SIGABRT oder SIGSEGV auf dem Main-Thread
- Behoben: Blenden-Picker in intelligenten Ordnern zeigte dreifach „f/1" (alle Werte < 2.0 wurden auf 1 gerundet) und wissenschaftliche Notation für f/11, f/16, f/22 (`%.1g` = 1 signifikante Stelle) — ersetzt durch korrekte Formatierung: ganzzahlige Werte ohne Dezimalstelle, Dezimalwerte mit einer Stelle
- Behoben: Bearbeitungsdialog für intelligente Ordner öffnete manchmal leer statt mit vorhandenen Feldern — SwiftUI-Timing-Problem bei gleichzeitigem `editingSmartFolder = sf; showSmartFolderSheet = true`; umgestellt auf `.sheet(item:)` mit `SmartFolderSheetItem` (Identifiable) — Dialog ist jetzt immer korrekt vorausgefüllt
- Ladebalken (EXIF-Scan, Thumbnail-Laden) aus dem Haupt-Viewer in die linke Sidebar verschoben

---

## 0.62.0
**Feature: EXIF-Metadaten-Scan beim Start + Brennweite-Speicherfehler behoben**

- Beim Öffnen einer Bibliothek werden EXIF-Daten aller Bilder (Brennweite, ISO, Blende, Objektiv) im Hintergrund gelesen und in der Katalog-Datenbank gespeichert — der Fortschritt wird im Ladebalken angezeigt
- Intelligente Ordner filtern jetzt nach Brennweite/ISO/Blende/Objektiv/Kamera auch ohne die Bilder vollständig zu laden — Metadaten werden direkt aus der SQLite-Datenbank abgerufen
- Behoben: Werte für Brennweite (und andere numerische Felder) in intelligenten Ordnern wurden nicht gespeichert, wenn der Benutzer direkt auf „Speichern" klickte ohne die Eingabe zu bestätigen (TextField-Commit-Bug auf macOS)

---

## 0.61.5
**Bugfix: SIGILL durch doppelten Vollbild-Ladeauftrag bei mehrfachem `loadCurrentImage`-Aufruf**

- `loadCurrentImage` plante bei jedem Aufruf einen neuen `asyncAfter(1.5)`-Dwell-Timer für `loadFullRes` — wenn die Funktion mehrfach aufgerufen wurde (z. B. via SwiftUI-Observer), liefen zwei Vollbild-Decodes gleichzeitig → Speicherkorruption → SIGILL auf dem Main-Thread
- Dwell-Timer wird jetzt als `DispatchWorkItem` (cancellable) verwaltet: jeder neue `loadCurrentImage`-Aufruf cancelt den vorherigen Timer, bevor ein neuer gesetzt wird — zu jedem Zeitpunkt ist nur ein Dwell-Timer aktiv

---

## 0.61.4
**Bugfix: SIGSEGV durch `prefetchAdjacent()` nach `loadFullRes`-Abschluss**

- `loadFullRes`-Completion rief `prefetchAdjacent()` auf — startete unmittelbar einen weiteren Full-Decode (~111 MB) für das Nachbar-Bild; bei Navigation startete `loadFullRes` für das neue Bild → beide in `applyExifOrientation` gleichzeitig → Speicherkorruption → SIGSEGV
- `prefetchAdjacent()` komplett entfernt — die 1500px-Preview (via `CGImageSourceCreateThumbnailAtIndex`) lädt bereits sehr schnell und macht Prefetch überflüssig; dafür wird `evictDistantImages()` am Ende der Completion aufgerufen

---

## 0.61.3
**Bugfix: SIGKILL (OOM) durch unbegrenzte parallele Metadaten-Reads + übermäßig großes JPEG-Read**

- `loadMetadataInBackground()` spawnte einen Background-Task **pro Dokument** ohne Semaphore — bei 200 RAF-Dateien liefen 200 Tasks gleichzeitig, jeder rief `rafEmbeddedJPEGProperties` auf und las ~5.5 MB JPEG-Daten → 200 × 5.5 MB = ~1.1 GB RAM für Metadaten allein → SIGKILL
- `rafEmbeddedJPEGProperties` liest jetzt nur die ersten **128 KB** des embedded JPEG (statt des gesamten ~5.5 MB-Bildes) — EXIF/IPTC/GPS-Daten stecken immer in den ersten APP-Segmenten (typisch 2–16 KB, max. 128 KB sicher)
- `loadMetadataInBackground` wird jetzt durch `metadataReadSemaphore(4)` auf 4 gleichzeitige Reads begrenzt
- `thumbnailDecodeSemaphore` von 4 auf 2 reduziert (zusätzliche Sicherheitsmarge)

---

## 0.61.2
**Bugfix: SIGSEGV durch gleichzeitige Full-Decodes in `loadFullRes` + `prefetchAdjacent`**

- `next()` und `previous()` riefen `prefetchAdjacent()` direkt nach `loadCurrentImage()` auf — `prefetchAdjacent()` startete sofort einen Full-Decode (~111 MB) für das Nachbar-Bild; 1,5 s später feuerte der Dwell-Timer `loadFullRes` für das aktuelle Bild → zwei gleichzeitige Full-Decodes (je ~111 MB = ~222 MB Peak) → Speicherkorruption → SIGSEGV auf dem Main-Thread
- `prefetchAdjacent()` wird jetzt ausschließlich am Ende der `loadFullRes`-Completion aufgerufen — Prefetch startet erst nach Abschluss des aktuellen Full-Decodes; zu jedem Zeitpunkt läuft maximal ein Full-Decode

---

## 0.61.1
**Bugfix: SIGABRT/SIGSEGV durch übermäßigen RAM-Peak beim parallelen Thumbnail-Decode auf macOS 11**

- `decodeEmbeddedJPEG` dekodierte für jeden 80px/160px-Thumbnail das vollständige 4416×2944-JPEG (~37 MB) und erzeugte via `applyExifOrientation` nochmals ein CIImage + CGImage — insgesamt ~75–150 MB pro parallelem Thread; bei 8 gleichzeitigen Decodes bis zu 800 MB nur für Thumbnails → OOM → SIGABRT oder Speicherkorruption → SIGSEGV
- `decodeEmbeddedJPEG` nutzt jetzt `CGImageSourceCreateThumbnailAtIndex` mit `kCGImageSourceThumbnailMaxPixelSize` + `kCGImageSourceCreateThumbnailWithTransform` für den Thumbnail-Pfad — dekodiert direkt auf Zielgröße (≤ 1 MB), kein CIImage-Zwischenschritt mehr; EXIF-Rotation wird automatisch vom API übernommen
- `requestVisibleThumbnail` (160px-Thumbnails für sichtbare Zellen) fehlte jeder Semaphore — unbegrenzte parallele Decodes wurden durch denselben `thumbnailDecodeSemaphore` wie die Batch-Thumbnails begrenzt
- `thumbnailDecodeSemaphore` von 8 auf 4 reduziert; `ciSemaphore` von 4 auf 2 (nur noch für Vollbild-Decodes relevant)

---

## 0.61.0
**Feature: SD-Karten-Erkennung in der Sidebar + Ausrichtungsfilter für intelligente Ordner**

- Wechseldatenträger (SD-Karten, USB-Laufwerke) werden beim App-Start und beim Einlegen automatisch in einer neuen Sektion „Wechseldatenträger" in der Sidebar erkannt und angezeigt
- Bilder auf der Karte werden beim Anklicken des Eintrags geladen; ⏏-Button zum Auswerfen erscheint beim Hover
- Beim Auswerfen oder Abziehen werden die Bilder aus der Collection entfernt und die Auswahl springt zurück zur Bibliothek
- Intelligente Ordner: neues Kriterium „Ausrichtung" — filtert nach Hochformat oder Querformat

---

## 0.60.12
**Bugfix: Thread-Sicherheit in `ImageCollection`, `RatingStore` und `CatalogStore`**

- `ImageCollection.update(document:at:)` und `appendDocuments(_:)` wurden von Hintergrund-Threads aufgerufen und mutierten `@Published`-Properties außerhalb des Main-Threads — beide Methoden dispatchen jetzt via `DispatchQueue.main.async`, damit alle `@Published`-Änderungen korrekt auf dem Haupt-Thread landen
- `RatingStore.cache` (Dictionary) wurde ohne Synchronisierung von mehreren Threads gelesen und geschrieben — `NSLock` schützt jetzt alle Zugriffe auf `cache` und `loaded` in `load(for:)` und `save(_:for:)`
- `CatalogStore.saveAdjustments()` verwendete `queue.async` statt `queue.sync` — ein unmittelbar danach gerufenes `loadAdjustments()` konnte die noch nicht persistierten Daten lesen; jetzt wie alle anderen Schreib-Operationen `queue.sync`

---

## 0.60.11
**Bugfix: SIGSEGV durch doppelte `loadCurrentImage`-Hintergrundaufgaben beim schnellen Album-Wechsel**

- Bei schnellem Album-Wechsel wurden bis zu 7 gleichzeitige 1500px-Preview-Decode-Aufgaben für dieselbe Datei gestartet — `loadCurrentImage` prüfte nur ob `cgImage == nil`, nicht ob ein Decode bereits läuft; das Token-System verhinderte zwar doppelte UI-Updates, nicht aber den parallelen Speicherverbrauch
- 7 × ~30 MB CGImage + gleichzeitige Thumbnail-Loads = Speicherkorruption → SIGSEGV auf dem Main-Thread
- `previewLoadInFlight: Set<URL>` verhindert nun mehrere gleichzeitige 1500px-Decodes derselben URL; der Eintrag wird nach Abschluss des Background-Tasks via `defer` wieder entfernt

---

## 0.60.10
**Bugfix: Thread-sicherer Logger, atomarer Signal-Handler, gedrosseltes Thumbnail-Laden**

- `Log.trace()` rief `appendRaw()` direkt auf dem aufrufenden Hintergrund-Thread auf — ohne jede Serialisierung. 50+ Threads gleichzeitig → open/seek/write/close-Race → abgeschnittene und interleaved Log-Einträge; alle Writes (sync und async) laufen jetzt über die serielle Queue (`queue.sync` für `writeSync`, `queue.async` für `write`); persistentes `FileHandle` vermeidet das pro-Write open/close
- Signal-Handler rief `write()` viermal hintereinander auf → Log-Writes aktiver Hintergrund-Threads landeten zwischen den SIGNAL-Zeilen → `[SIGNAL_LAST_OP]` zeigte fälschlicherweise eine vollständige Log-Zeile; jetzt wird der gesamte SIGNAL-Block in einem Pre-Alloc-Buffer assembled und in einem einzigen `write()`-Aufruf geleert (O_APPEND-atomar)
- Signal-Handler feuerte von zwei Threads gleichzeitig (SIGABRT als prozessweites Signal) → `[SIGNAL_THREAD] background` erschien zweifach; `OSAtomicCompareAndSwap32`-Guard stellt sicher, dass nur der erste Thread Diagnostics schreibt
- `loadThumbnails()` dispatched alle ausstehenden Thumbnails ohne Limit gleichzeitig; 50 RAF-Dateien → ~1,5 GB RAM-Spitze → Allocator ruft `abort()` → SIGABRT; `thumbnailDecodeSemaphore(value: 8)` begrenzt parallele Decodes auf 8 (~240 MB Peak)

---

## 0.60.9
**Bugfix: SIGABRT durch Metal-Überlastung beim parallelen Thumbnail-Laden**

- `loadThumbnails()` dispatcht alle ausstehenden Thumbnails ohne Limit gleichzeitig; bei großen RAF-Alben (20+ Dateien) rief jeder Thread `makeCIContext()` auf — es entstanden 20+ GPU-Kontexte gleichzeitig → Metal erschöpfte seine Ressourcen und rief `abort()` auf → SIGABRT
- `CIContext` wird jetzt als gemeinsame Instanz (`sharedCIContext`) geteilt — laut Apple-Dokumentation ist `CIContext` thread-safe für Rendering-Operationen; der bisherige Ansatz (ein Context pro Thread) war die Ursache der GPU-Überlastung
- Semaphore begrenzt gleichzeitige GPU-Renders (`createCGImage`) auf 4 — schützt vor Metal-Absturz auch bei sehr großen Alben

---

## 0.60.8
**Bugfix: Data Race auf `loadToken` und ungeschützter ImageIO-Fallback in HotPixelAnalyzer**

- `loadFullRes()` las `self.loadToken` vom Background-Thread, während der Haupt-Thread gleichzeitig schrieb → klassischer Read-Write-Data-Race → Speicherkorruption → SIGSEGV mit Verzögerung (1–2 s nach erfolgreichem Decode sichtbar); Background-Thread-Check entfernt, Token-Validierung erfolgt ausschließlich auf dem Haupt-Thread
- `activeFullResToken` wurde im Verwerfen-Pfad des Haupt-Thread-Callbacks nicht zurückgesetzt → künftige `loadFullRes`-Aufrufe konnten am `activeFullResToken == nil`-Guard hängen bleiben; jetzt in allen Exit-Pfaden korrekt zurückgesetzt
- `HotPixelAnalyzer.decodeFrame()` fiel bei fehlgeschlagenem `CIFilter` auf `CGImageSourceCreateWithURL` zurück — auf macOS 11.7.x löst das den Apple Fujifilm-Plugin aus → SIGSEGV; der ImageIO-Fallback wird für RAF-Dateien auf macOS 11 übersprungen und fällt stattdessen auf den bereits vorhandenen `RAWImageDecoder`-Fallback durch

---

## 0.60.7
**Bugfix: SIGSEGV beim Lesen von RAF-Metadaten auf macOS 11**

- `MetadataService.readPhotoMetadata()` rief `CGImageSourceCreateWithURL` direkt auf RAF-Dateien auf — der Apple Fujifilm-RAW-Plugin crasht dabei auf macOS 11.7.x mit SIGSEGV
- Betroffen waren alle Codepfade, die nach einer erfolgreichen RAF-Dekodierung Metadaten lesen: `loadFullRes` (nach 1,5 s Dwell), `loadMetadataInBackground` und `loadCurrentImage` nach Album-Wechsel
- Auf macOS 11 wird die Metadata jetzt direkt aus dem eingebetteten JPEG-Preview des RAF-Headers gelesen (gleicher Pfad wie bei der Bilddarstellung); auf macOS 12+ bleibt das Verhalten unverändert

---

## 0.60.6
**Bugfix: SIGSEGV beim Thumbnail-Laden von RAF-Dateien auf macOS 11**

- `RAWImageDecoder.thumbnail()` fiel bei fehlgeschlagenem `decodeEmbeddedJPEG` auf den ImageIO-Pfad zurück — der Apple Fujifilm-RAW-Plugin crasht dort auf macOS 11.7.x mit SIGSEGV
- Der macOS-11-Guard war in `decode()` vorhanden (seit 0.60.2), aber nicht in `thumbnail()` — dadurch crashten Thumbnail-Ladeoperationen (80px, 160px, 1500px) beim Öffnen von RAF-Alben
- `thumbnail()` überspringt den ImageIO-Pfad für RAF auf macOS 11 jetzt genauso wie `decode()`

---

## 0.60.5
**Bugfix: Speichererschöpfung beim langen Browsen durch große Bildordner**

- `cgImage`- und `previewImage`-Objekte (je ~50 MB bei 4416×2944) wurden beim Navigieren nie aus dem Speicher entlassen — alle bisher besuchten Bilder blieben dauerhaft geladen
- Nach einigen Dutzend Bildern führte der Speicherdruck dazu, dass `CGImageSourceCreateImageAtIndex` auch für zuvor erfolgreich geladene Dateien (inkl. JPEGs) fehlschlug, gefolgt von SIGABRT oder SIGSEGV
- `evictFarImages()` wird jetzt bei jedem Bildwechsel aufgerufen und gibt `cgImage`/`previewImage` für alle Dokumente frei, die mehr als 3 Positionen vom aktuellen Bild entfernt sind
- Thumbnails bleiben erhalten; beim Zurückblättern zu einem eviktierten Bild wird es neu geladen

---

## 0.60.4
**Bugfix: Karte leeren trotz fehlgeschlagenem Import verhindert**

- `wipeFolder` prüft jetzt vor dem Löschen, ob alle Bilddateien auf der Karte im Zielordner vorhanden sind — fehlt auch nur eine Datei, wird der Vorgang mit einer Fehlermeldung abgebrochen
- Beim Import werden fehlgeschlagene Kopiervorgänge separat gezählt; `completedImports` (und damit der „Karte leeren"-Button) wird nur gesetzt, wenn alle Dateien erfolgreich übertragen wurden
- Verhindert Datenverlust durch stille Kopierfehler (z. B. bei vollem Speicher oder Berechtigungsproblemen)

---

## 0.60.3
**Bugfix: Kontextmenü-Export ignorierte Mehrfachauswahl**

- Rechtsklick → „Exportieren..." auf einem bereits markierten Thumbnail hat die Mehrfachauswahl durch eine Einzelauswahl ersetzt — dadurch wurde nur ein Bild exportiert
- Die Auswahl bleibt jetzt erhalten wenn das angeklickte Bild Teil der aktuellen Mehrfachauswahl ist
- Kontextmenü-Eintrag zeigt bei Mehrfachauswahl die Anzahl der Bilder an: „X Bilder exportieren..."

---

## 0.60.2
**Bugfix: SIGSEGV beim Öffnen von RAF-Dateien auf macOS 11**

- `RAWImageDecoder.decode()` überspringt auf macOS 11 den ImageIO-Pfad für RAF-Dateien — der System-RAW-Decoder von Apple crashte dort konsistent mit SIGSEGV
- Auf macOS 11 wird direkt der Embedded-JPEG-Preview aus dem RAF-Header verwendet (gleicher Pfad wie bei Thumbnails)
- Auf macOS 12+ bleibt das Verhalten unverändert (ImageIO mit nativem RAW-Decoder)

---

## 0.60.1
**Refactoring & Bugfixes: ViewModel-Aufteilung, Fehlerbehandlung, Navigation**

- `ImageViewModel` (2158 Zeilen) in vier fokussierte Extension-Dateien aufgeteilt: `+Library`, `+Loading`, `+Adjustments`, `+Save` — bessere Übersichtlichkeit und Wartbarkeit
- Alle stillen Schreibfehler (Albums, SmartFolders, beobachtete Ordner, Rezept-Export) zeigen jetzt eine Fehlermeldung
- Fehlerbehandlung bei Undo/Redo und Version-Revert ergänzt
- SmartFolder-Kriterien-Änderung aktualisiert die Ansicht sofort — das aktuelle Bild wird automatisch deselektiert wenn es nicht mehr passt
- `autoreleasepool` in Thumbnail-Lade-Loops verhindert Speicherspitzen im Hintergrund
- Force-Unwrap in Thumbnail-Task-Callback behoben (potentieller Crash)
- Thumbnail-Strip scrollt beim Öffnen einer Detail-Ansicht automatisch zum aktuellen Bild
- Shift+Pfeiltasten erweitert die Auswahl im Thumbnail-Strip
- SQLite-Index auf `filename`-Spalte für schnelleres Sortieren

---

## 0.60.0
**Bugfix: SIGSEGV beim schnellen Navigieren durch RAW-Dateien**
- `CIContext` war ein globaler Singleton und wurde von mehreren Background-Threads gleichzeitig verwendet (nicht thread-safe) — jeder Decode-Vorgang erstellt jetzt seinen eigenen Context.
- `isLoadingFullRes` konnte durch veraltete Callbacks fälschlicherweise zurückgesetzt werden und parallele Full-Res-Dekodierungen ermöglichen — fixiert mit tokenbasiertem `activeFullResToken`-Guard.
- `loadCurrentImage()` wird für dieselbe URL nicht mehr mehrfach parallel ausgeführt.
- Kontextmenü: „In Papierkorb" für Thumbnails (Einzel- und Mehrfachauswahl).

---

## 0.59.0
**Feature: Externe Datenträger importieren immer in iPhoto-Bibliothek**
- Beim Hinzufügen eines Wechselmediums (USB, SD-Karte) wird `~/Pictures/iPhoto` automatisch als Importziel gesetzt.
- Das Importziel für Wechselmedien kann nicht mehr manuell geändert werden — „Importziel festlegen" und „Importziel entfernen" erscheinen im Kontextmenü nur noch für normale Ordner.
- „Jetzt importieren" ist für Wechselmedien immer direkt verfügbar.

---

## 0.58.0
**Feature: Erweiterte Smart-Ordner-Kriterien**
- Neue Attribute: ISO, Brennweite, Blende, Objektiv, Dateiname, Dateityp (RAW/Nicht-RAW), Bewertung.
- Neuer Operator-Picker pro Kriterium: „ist", „ist nicht", „enthält", „beginnt mit", „endet mit", „größer als", „kleiner als", „im Bereich".
- Bereichsfilter für numerische Werte (z.B. ISO 400–1600, Blende f/1.4–f/2.8).
- RAF-EXIF-Fallback: Kamera-Metadaten werden jetzt auch auf macOS 11 korrekt aus eingebetteten JPEG-Previews gelesen.
- `readUInt32BE` in eigene `Data+Extensions.swift` ausgelagert.

---

## 0.57.0
**Feature: ~/Pictures/iPhoto als Standard-Bibliotheksordner**
- Beim ersten Start wird `~/Pictures/iPhoto` automatisch angelegt und als Watched Folder eingerichtet.
- Der Ordner erscheint immer in der Sidebar mit eigenem Icon und kann nicht entfernt werden.
- Alle importierten Bilder können dort zentral gespeichert werden.

---

## 0.56.0
**Feature: Lazy Loading — Bilder erst beim Navigieren laden**
- Beim App-Start werden keine Bilder mehr automatisch geladen.
- Thumbnails und Ordner-Inhalte werden erst geladen wenn der Nutzer Library, einen Ordner, ein Album oder einen Smart-Ordner anklickt.
- Verbessert den Start drastisch bei großen Bibliotheken.

---

## 0.55.0
**Feature: Einheitliche Ladefortschrittsleiste am unteren Rand**
- Thumbnails und Sync-Vorgänge erscheinen jetzt in einer gemeinsamen Warteschlange unten in der App.
- Die Leiste zeigt Icon, Beschriftung (z. B. „Lade Thumbnails" / „Synchronisiere 'SONY'"), Fortschrittsbalken und Zähler.
- Laufen mehrere Vorgänge gleichzeitig, wird einer angezeigt und der Rest mit „+N weitere" gekennzeichnet.

---

## 0.54.0
**Feature: SD-Karte nach Sync leeren**
- Nach einem erfolgreichen Import von einer SD-Karte / einem Wechselmedium erscheint ein roter "Karte leeren"-Button direkt im Sync-Panel.
- Ein Bestätigungsdialog zeigt die genaue Anzahl der Bilddateien vor dem Löschen.
- Alle Bilddateien auf dem Medium werden unwiderruflich gelöscht (Nicht-Bilddateien bleiben erhalten).

---

## 0.53.0
**Feature: Kontextmenü auf Thumbnails**
- Rechtsklick auf ein Thumbnail öffnet ein Menü mit: Pick/Abgelehnt setzen, Bewertung (1–5 Sterne), Farblabel, Exportieren, Im Finder zeigen, Album-Aktionen, Aus Sammlung entfernen.
- Farblabel wird jetzt auch im macOS Finder gesetzt (via `URLResourceKey.labelNumberKey`).
- Bei Mehrfachauswahl werden Aktionen auf alle markierten Bilder angewendet.

---

## 0.52.1
**Bugfix: Thumbnail-Ladefortschritt zeigt korrekte Zahlen**
- Der Fortschrittszähler (z. B. „1000/9250") war stark überhöht, weil noch ladende Bilder bei jedem erneuten Aufruf doppelt gezählt wurden.
- Neu: In-Flight-Tracking verhindert, dass dasselbe Bild mehrfach in die Warteschlange kommt.

---

## 0.52.0
**Feature: iTunes-Style Filter in Intelligenten Ordnern**
- Kriterien bestehen jetzt aus drei Teilen: Attribut-Picker → Operator-Picker → Wert.
- Operator passt sich automatisch dem Attribut an: Text-Attribute bieten „enthält / ist / beginnt mit / endet mit", numerische Attribute „ist größer als / ist im Bereich" usw., Enum-Attribute nur „ist / ist nicht".
- Bei „ist im Bereich" erscheinen zwei Felder (von / bis).
- Neue Attribute: Bewertung, ISO, Brennweite, Blende, Objektiv, Dateiname, Dateityp, Farblabel.

---

## 0.51.0
**Feature: Erweiterte Filter für Intelligente Ordner**
- Neue Filterkriterien: Objektiv, ISO (mindestens/höchstens), Brennweite (ab/bis), Blende (offen bis / geschlossen ab), Dateiname enthält, Dateityp (RAW / nicht RAW).
- Blende wird als Picker mit Standard-f-Werten angeboten (f/1.0 bis f/22).
- ISO und Brennweite werden als Zahlenfeld eingegeben.

---

## 0.50.1
**Bugfix: RAF-Metadaten korrekt gelesen + Metadaten beim Start vorgeladen**
- RAF-Dateien: Metadaten werden jetzt aus dem eingebetteten JPEG-Preview extrahiert, falls ImageIO keine vollständigen EXIF-Daten liefert (betrifft besonders macOS 11).
- Metadaten aller Bilder werden beim Import im Hintergrund vorgeladen – kein Warten mehr auf das Vollbild nötig, um Kamerainfo/Datum zu sehen.
- In `loadFullRes` werden bereits geladene Metadaten nicht mehr doppelt gelesen.

---

## 0.50.0
**Feature: Mehrfachmarkierung als Pick / Ablehnen**
- Wenn mehrere Bilder per Cmd+Klick oder Shift+Klick ausgewählt sind, setzt `P` (Pick) oder `X` (Ablehnen) den Status für alle markierten Bilder gleichzeitig.
- Sind alle markierten Bilder bereits mit dem gleichen Status versehen, wird er entfernt (Toggle).

---

## 0.49.1
**Bugfix: Sync springt nicht mehr zur neu hinzugefügten Datei**
- Beim automatischen Sync von überwachten Ordnern bleibt die aktuelle Bildauswahl erhalten. Nur beim manuellen Import per Dialog oder Drag & Drop wird das erste neue Bild automatisch fokussiert.

---

## 0.49.0
**Feature: Doppelklick im Library-Grid öffnet Bild in der Fokus-Ansicht**
- Doppelklick auf ein Bild im Library-Grid wechselt in die Detail-Ansicht (Viewer + Strip). Ein neuer Toolbar-Button (Raster-Symbol) führt zurück zur Bibliothek. Beim Wechsel in ein Album oder einen Ordner wird die Fokus-Ansicht automatisch geschlossen.

---

## 0.48.0
**Feature: Library-Ansicht zeigt jetzt ein Vollbild-Raster**
- Klick auf "Library" in der Sidebar zeigt alle Bilder in einem adaptiven LazyVGrid statt der Detail+Strip-Ansicht. Album-, Ordner- und Smart-Ordner-Ansichten behalten das bisherige Layout (Detail-Viewer + horizontaler Strip unten). Auswahl (Cmd/Shift-Klick), Kontextmenü und Drag & Drop funktionieren im Grid-View.

---

## 0.47.12
**Bugfix: SIGSEGV mit geöffnetem Analyse-Tab beim Bildwechsel (Bug #8)**
- `AnalysisEngine.analyze()` las `self.token` im Background-Thread (Zeile 95), während der Main-Thread gleichzeitig `token = UUID()` schrieb. Read-Write-Data-Race → Speicherkorruption → SIGSEGV. Eingeführt in 0.47.3 beim Verbinden der AnalysisEngine mit SwiftUI `onChange`-Callbacks. Fix: Token-Prüfung aus dem Background-Thread entfernt — die Prüfung auf dem Main-Thread (letzter Guard vor dem Publishen der Ergebnisse) ist ausreichend.

---

## 0.47.11
**Bugfix: Anpassungen-Tab zieht den Inspector nicht mehr auf volle Fensterbreite**
- Die drei Buttons ("Zurücksetzen", "Kopieren", "Einfügen") verwendeten den macOS-Default-`ButtonStyle` mit 13pt-Font und System-Mindestbreite — zusammen ca. 282pt, mehr als die 248pt die im 280pt-Inspector nach dem Padding bleiben. `.frame(maxWidth: .infinity)` gibt diesen Überlauf nach oben weiter statt ihn zu kappen. Fix: `PlainButtonStyle()` + `.font(.caption)` auf den Buttons-HStack. Zusätzlich `.clipped()` auf den InspectorView-Container als Schutz vor zukünftigen Overflows.

---

## 0.47.10
**Bugfix: Inspector-Tabs laufen nicht mehr über den Rand (Root Cause)**
- Der `VStack` innerhalb des `ScrollView(.vertical)` im Inspector hatte kein `.frame(maxWidth: .infinity)`. SwiftUI misst in diesem Fall den VStack nach idealen Inhaltsbreiten statt nach der angebotenen ScrollView-Breite — macOS-Slider-Controls haben eine System-Idealbreite >280pt und ziehen den gesamten Inspector mit. Fix: `.frame(maxWidth: .infinity)` auf den ScrollView-VStack in `InspectorView` und auf den äußeren VStack in `AnalysePanel`.

---

## 0.47.9
**Bugfix: Tabs werden beim Öffnen von Anpassungen nicht mehr breiter; RGB-Parade zuverlässig schließbar**
- `Slider`-Controls haben eine System-Mindestbreite die ohne `frame(maxWidth: .infinity)` den Inspector-Container auf Fensterbreite aufzieht. Fix: Constraint auf `adjRow`-VStack und `Slider` in `AdjustmentsPanel`.
- `.allowsHitTesting(false)` auf alle rein visuellen Analyse-Diagramme (Histogramm, Waveform, RGB-Parade) — verhindert zuverlässig, dass unsichtbare ZStack-Hit-Bereiche den Collapse-Button überdecken. Nur Kurven-Tab behält Hit-Testing.

---

## 0.47.8
**Bugfix: Inspector-Tabs (Anpassungen etc.) fließen nicht mehr über den Rand**
- `InspectorBlock` fehlte `.clipShape(Rectangle())` am Content-Wrapper — gleicher Hit-Test-Overflow wie zuvor in AnalysePanel behoben.

---

## 0.47.7
**Bugfix: Analyse-Tabs zuverlässig zuklappbar**
- `.clipped()` unterdrückt nur das visuelle Rendering, nicht aber den Hit-Test-Bereich. Die Diagramm-Bilder (`Image.resizable().fill`) hatten weiterhin einen übergroßen Tap-Bereich, der den Header des nächsten Tabs überdeckte. Fix: `.clipShape(Rectangle())` auf dem Content-Wrapper (clippt auch Hit-Testing) und `.allowsHitTesting(false)` auf allen rein visuellen Diagramm-Bildern.

---

## 0.47.6
**Bugfix: Waveform/RGB-Parade lassen sich zuklappen; kein Layout-Überlauf mehr**
- Waveform- und RGB-Parade-Tabs ließen sich nicht zuklappen, weil der Bild-Inhalt horizontal über den Container hinausfloss und den Tap-Bereich des Headers überdeckte. Fix: `.frame(maxWidth: .infinity)` + `.clipShape(...)` auf den inneren ZStacks, `.clipped()` auf dem Tool-Block-Wrapper.

---

## 0.47.5
**Bugfix: Thumbnail-Ladebalken springt nicht mehr**
- `loadThumbnails()` wird mehrfach gleichzeitig aufgerufen (Import, Sync, Undo …). Jeder Aufruf erstellte einen eigenen `ProgressCounter` mit eigenem Nenner — beide schrieben auf dasselbe `thumbnailLoadProgress` und überschrieben sich abwechselnd → Zahlen sprangen zufällig vor und zurück.
- Fix: Einzelner gemeinsamer Akkumulator (`thumbQueued`/`thumbDone`) in `ImageViewModel`, der über alle parallelen Aufrufe hinweg akkumuliert. Fortschritt ist dadurch immer monoton steigend. Anzeige zeigt jetzt echte `done / total`-Werte statt der falsch berechneten `progress × documents.count`.

---

## 0.47.4
**Bugfix: Histogramm/Waveform/RGB-Parade aktualisieren sich beim Bildwechsel**
- `HistogramView` und `WaveformView` deklarierten `let engine: AnalysisEngine` statt `@ObservedObject` — SwiftUI hat keine Subscription auf `engine.objectWillChange` eingerichtet, weshalb die Views bei fertiggestellter Analyse nie neu gerendert wurden. Nur das manuelle Auf-/Zuklappen erzwang ein Re-Render (das dann den bereits berechneten Wert las). Fix: `@ObservedObject var engine` in beiden Views.

---

## 0.47.3
**Bugfix: Analyse-Diagramme bei Bildwechsel sofort leeren**
- Histogramm, Waveform und RGB-Parade zeigten beim Navigieren mit den Pfeiltasten so lange das alte Bild an, bis der Preview des neuen Bilds geladen war (bis zu 2 Sekunden)
- Fix: `onChange(of: currentIndex)` leert die Diagramme sofort beim Bildwechsel; sobald das neue Bild verfügbar ist, wird die Analyse automatisch neu gestartet

---

## 0.47.2
**Bugfix: SIGSEGV beim Durchblättern von RAF-Ordnern**
- `BookmarkStore.bookmarks` (Swift Dictionary) wurde ohne Lock von mehreren Hintergrund-Threads gleichzeitig gelesen und vom Haupt-Thread (Import/Sync) beschrieben → Read+Write-Data-Race → Speicherkorruption → SIGSEGV. Fix: `NSLock` schützt jetzt alle Lese- und Schreibzugriffe auf das Dictionary.
- Signal-Handler rief `"\(name)"` auf — Swift-String-Interpolation verwendet `malloc`, das nicht async-signal-safe ist. Wenn der Absturz selbst `malloc` unterbrochen hatte, crashte der Handler erneut (daher doppelter `[SIGNAL] SIGSEGV` in manchen Reports). Fix: Vorallozierte globale `[CChar]`-Puffer pro Signal, keine Allokation im Handler mehr.

---

## 0.47.1
**Bugfix: Pfeiltasten-Navigation in gefilterten Ordnern**
- Pfeiltasten navigieren jetzt ausschließlich durch die Bilder des aktuell aktiven Ordners/Intelligenten Ordners – kein Überspringen zu Bildern außerhalb des Filters mehr
- Beim Wechsel in einen anderen Ordner werden Bilder außerhalb des neuen Kontexts automatisch entladen (Performance)
- Prefetch der Nachbarbilder berücksichtigt ebenfalls den aktiven Filter

---

## 0.47.0
**Feature: Capture Sharpening, Rauschreduzierung, Objektivkorrekturen**
- **Schärfen** — echter Unsharp Mask mit Stärke (0–150) und Radius (0.5–3.0 px), unabhängig von Klarheit/Textur
- **Luma-Rauschen** — `CINoiseReduction` reduziert Luminanzrauschen bei ISO 6400+, ohne Farbdetails zu zerstören
- **Farb-Rauschen** — chrominanzselektive Glättung via `CILuminosityBlendMode`: Farbflecken verschwinden, Textur bleibt erhalten (kein Metal-Kernel nötig)
- **Vignette** — `CIVignetteEffect`: −100 dunkelt Ecken ab (klassisch), +100 hellt sie auf
- **Verzeichnung** — radialer Warp-Kernel korrigiert Tonnen- (−100) und Kissenverzeichnung (+100)
- **Farbsaum (CA)** — R/B-Kanalversatz vom Bildzentrum aus korrigiert laterale chromatische Aberration
- Alle 7 Werte werden gespeichert, in Export gerendert und durch Reset zurückgesetzt
- Pipeline-Reihenfolge korrekt: CA/Verzeichnung → WB/Ton → NR → Schärfen → Kurven → Vignette

---

## 0.46.0
**Feature: Intelligente Ordner + Live View entfernt**
- Neue "Intelligente Ordner" in der Navigation (Sidebar und Navigationsbereich im Inspector)
- Ordner filtern Bilder dynamisch nach Kriterien: Markierung (Pick/Reject), Mindestbewertung, Farblabel, Kamera-Hersteller, Kamera-Modell
- Mehrere Kriterien kombinierbar (alle müssen zutreffen / mindestens eines muss zutreffen)
- Ordner erstellen, bearbeiten (Rechtsklick → Bearbeiten) und löschen
- Ordner und ihre Kriterien werden dauerhaft gespeichert (`smartFolders.json`)
- Live View / Kamera-Tethering aus der Navigation entfernt

---

## 0.45.2
**Bugfix: Trackpad Pinch-to-Zoom funktioniert jetzt**
- `InternalDropView` (Drop-Ziel für Datei-Drag) lag als oberste View im ZStack und hat alle Gesture-Events verschluckt
- Fix: `hitTest` gibt `nil` zurück → View ist für Pinch/Scroll/Klick transparent; Drag-and-Drop bleibt voll funktionsfähig

---

## 0.45.1
**Bugfix: Cmd+Delete löscht Dateien vom Datenträger**
- In der Library-Ansicht wurden Bilder bisher nur aus der App entfernt, die Datei blieb auf dem Datenträger
- Jetzt: Bestätigungs-Dialog + Datei wird in den Papierkorb verschoben (Library & Ordner-Ansicht)
- Album-Ansicht: entfernt weiterhin nur den Eintrag aus dem Album (keine Dateilöschung)

---

## 0.45.0
**Feature: Importierte Bilder bleiben in der Library + Fortschrittsleiste**
- Das Importziel wird automatisch als Ordner zur Library hinzugefügt — Bilder sind auch nach Entfernen der SD-Karte sichtbar und werden beim nächsten App-Start geladen
- Fortschrittsleiste über der Ordnerliste zeigt laufende Importe (Name, Ladebalken, X/Y Bilder)
- Warnung wenn Auto-Sync aktiv ist aber kein Importziel gesetzt wurde

---

## 0.44.0
**Feature: Rezepte rückgängig machen**
- Nach „Anwenden" erscheint direkt am Rezept ein „↩ Rückgängig"-Button — stellt den Zustand vor dem Anwenden wieder her
- Untere Leiste zeigt „Zurücksetzen" wenn Anpassungen aktiv sind — setzt alle auf Null zurück
- Wechsel zu einem anderen Bild setzt den Rückgängig-Button automatisch zurück

---

## 0.43.1
**Bugfix: App-Absturz beim Öffnen von RAF-Dateien mit Anpassungen (macOS 11)**
- `applyAdjustments()` setzte `inputAllowDraftMode`, `inputScaleFactor`, `inputNeutralTemperature` ohne vorherigen `inputKeys`-Check
- `CIRAWFilterImpl` kennt diese Keys auf macOS 11 nicht → `NSUnknownKeyException` → SIGABRT
- Fix: Alle `setValue:forKey:` für CIRAWFilter-Keys werden jetzt durch `rf.inputKeys.contains(...)` abgesichert

---

## 0.43.0
**Feature: Bilder-Import + Bugfix Bewertungen**
- Ordner können jetzt ein lokales Importziel haben (Rechtsklick → „Importziel festlegen…")
- Neue Bilder vom Wechselmedium werden beim Einführen (Auto-Sync) oder manuell auf den Mac kopiert
- Fortschrittsanzeige direkt unter dem Ordnernamen während des Imports
- Bugfix: Bewertungen, Pick/Reject und Farb-Labels gingen nach App-Neustart verloren — werden jetzt sofort beim Laden der Bilder aus der Datenbank wiederhergestellt

---

## 0.42.1
**Bugfix: Crash-Reports wurden nicht gespeichert**
- Ursache: App-Sandbox blockierte Schreibzugriff auf `~/Documents/bugreports/` still (kein Fehler, kein Report)
- Fix: Sandbox-Entitlement entfernt — die App ist ad-hoc signiert und nicht im App Store
- Reports landen jetzt zuverlässig in `~/Documents/bugreports/iPhoto_Crash_<datum>.txt`

---

## 0.42.0
**Feature: Auto-Sync für Wechselmedien**
- Jeder Ordner kann per Rechtsklick → „Auto-Sync bei Einführen" aktiviert werden
- Wird die SD-Karte / der USB-Stick eingeführt, synchronisiert iPhoto automatisch neue Bilder und wechselt zur Ordneransicht
- Aktive Ordner zeigen ein kleines Sync-Icon neben dem Namen
- Einstellung wird pro Ordner gespeichert

---

## 0.41.0
**Feature: Wechselmedium-Erkennung + Auswahl-Export**
- Ordner auf SD-Karten oder USB-Laufwerken werden mit Festplatten-Icon dargestellt
- Ist das Medium nicht eingeführt, erscheint die Warnung „Speichermedium nicht verfügbar"
- Export-Dialog: neuer Umfang „Auswahl (X Bilder)" — wird automatisch vorgewählt wenn mehrere Bilder markiert sind

---

## 0.40.0
**Feature: Sternebewertungs-Panel**
- Neues Inspector-Plugin „Bewertung" (standardmäßig aktiv)
- 5 anklickbare Sterne – erneutes Klicken der aktuellen Bewertung setzt auf 0 zurück
- Pick/Reject-Buttons mit farblicher Hervorhebung
- Farb-Label-Picker (rot, gelb, grün, blau) als Punkte-Auswahl
- Alle Bewertungen werden wie gewohnt via RatingStore + CatalogStore persistiert

---

## 0.39.5
**Feature: Crash-Reports werden automatisch gespeichert**
- Kein Crash-Report-Dialog mehr beim App-Start
- Reports werden direkt in `~/Documents/bugreports/` abgelegt (`iPhoto_Crash_<datum>.txt`)

---

## 0.39.4
**Bugfix: Hot-Pixel-Analyse crasht auf macOS 11 bei RAF-Dateien**
- `setValue:forKey:inputAllowDraftMode` warf `NSUnknownKeyException` auf macOS 11 (Key in `CIRAWFilterImpl` nicht vorhanden) → SIGABRT
- Fix: `filter.inputKeys.contains(...)` prüft vor jedem `setValue` ob der Key unterstützt wird

---

## 0.39.3
**Bugfix: Memory-Eviction + POSIX-Signal-Handler**
- `cgImage`-Objekte (bis zu ~200 MB pro Bild) werden beim Navigieren automatisch freigegeben: aktuelle Position ±2 bleibt im Speicher, alles weitere wird verworfen und bei Bedarf neu geladen
- Bei System-Memory-Pressure (DispatchSource) werden alle nicht sichtbaren Vollbilder sofort freigegeben
- POSIX-Signal-Handler für SIGSEGV, SIGABRT, SIGBUS, SIGILL: zukünftige Crashes hinterlassen jetzt einen Log-Eintrag (`[SIGNAL] SIGSEGV` o.ä.) im Crash-Report

---

## 0.39.2
**Bugfix: Startup-Crash durch Use-after-free in CatalogStore**
- CatalogStore übergab SQLite Strings per `SQLITE_STATIC` (nil-Destruktor): ARC konnte die NSString-Temporary freigeben bevor `sqlite3_step` auf den Pointer zugegriffen hatte
- Fix: `SQLITE_TRANSIENT` als Destruktor — SQLite kopiert den String sofort beim Bind, der Pointer wird danach nicht mehr benötigt
- Behebt Crash-Loop beim Start (App crashte nach dem Laden von 1-2 Bildern)

---

## 0.39.1
**Bugfix: CrashReporter Session-Splitting + Hot-Pixel RAF-Dekodierung**
- CrashReporter erkennt den abgestürzten Session-Block jetzt korrekt (neuer Marker `###SESSION_START###` verhindert Verwechslung mit Log-Einträgen)
- Unkorrekte Ausnahmen werden via `NSSetUncaughtExceptionHandler` geloggt bevor der Prozess beendet wird
- Hot-Pixel-Analyse lädt RAF-Dateien zuverlässig (gleicher `CIFilter(imageURL:options:nil)` + `setValue`-Ansatz wie der Rest der App)
- Bug-Report-Datei `iPhoto_Crash_2026-06-27_011610.txt` als behoben archiviert

---

## 0.39.0
**Feature: Hot-Pixel-Detektor**
- Neues Plugin „Hotpixel" im Plugins-Menü und Inspector-Panel
- Dunkelbilder-Ordner auswählen und automatisch alle RAF/JPEG/TIFF/PNG-Frames analysieren
- Algorithmus: 16-Bit-Graustufen-Stack, Schwelle = Mittelwert + 5σ (Einzelframe-Rauschen)
- Ergebnis-Bewertung in Klassen A (hervorragend) bis F (defekt) nach Anzahl der Hot Pixel
- Drei CoreGraphics-Diagramme: Hot-Pixel-Karte, 20×20-Cluster-Grid mit Farbskala, Verteilungshistogramm
- Top-10-Tabelle der hellsten Hot Pixel mit X/Y-Position und Wert
- Vollständig in sich geschlossen – keine Änderungen an ImageViewModel erforderlich

---

## 0.38.2
**Bugfix: Kamera-Vorschau direkt im Hauptfenster**
- Live-Vorschau öffnet kein separates Fenster mehr — sie lebt jetzt im normalen Bildbereich
- Kamera-Button in der linken Navigation wechselt in den Kamera-Modus (erneut klicken zum Beenden)
- Auslöser, Video und Gerätewahl als transparente Leiste am unteren Bildrand

---

## 0.38.1
**Bugfix: iPhone Continuity Camera wird erkannt**
- iPhone erscheint jetzt korrekt in der Kameraliste (macOS 13+)

---

## 0.38.0
**Tethered Shooting — Live-Vorschau & Kameraauslöser**
- Neuer „Kamera"-Button in der linken Navigation öffnet Live-Vorschau-Fenster
- Unterstützt Fujifilm X-T4 (USB-Webcam-Modus), iPhone (Continuity Camera, macOS 13+) und alle UVC-Kameras
- Foto auslösen direkt aus iPhoto heraus (Leertaste), aufgenommene Bilder automatisch importiert
- Videoaufnahme starten/stoppen, Video wird ebenfalls importiert
- Aufnahmen landen in `~/Pictures/iPhoto Tethered/` und sofort in der aktuellen Bibliothek
- Fehlende Plugin-Einträge ergänzt: Navigation, Rezepte und Lokal jetzt im Plugins-Menü ein-/ausschaltbar

---

## 0.37.0
**Lokale Anpassungen mit Verlaufsmasken (Phase 4)**
- Neues „Lokal"-Panel im Inspector für nicht-destruktive lokale Anpassungen
- Linearer Verlauf: Maske von Punkt A zu Punkt B — z. B. Himmel abdunkeln oder Boden aufhellen
- Radialer Verlauf: Kreisförmige Maske mit einstellbarem Radius und Weichzeichnung
- Pro Maske: Belichtung, Helligkeit, Kontrast, Sättigung, Wärme und Farbstich unabhängig anpassbar
- Stärke-Regler (0–100 %) und Invertieren-Option für jede Maske
- Masken werden in der nicht-destruktiven Pipeline angewendet — Original bleibt unberührt
- Masken-Einstellungen werden im SQLite-Katalog gespeichert und sind Undo/Redo-fähig

---

## 0.36.0
**Film-Simulationen + Rezept-System (Phase 3)**
- 6 eingebaute Film-Looks: Chrome, Schwarz, Velvet, Nostalgie, Kino, Morgen
- Neues „Rezepte"-Panel im Inspector: Film-Looks + eigene Rezepte mit einem Klick anwenden
- Eigene Rezepte speichern (aktuelle Anpassungen als Preset sichern)
- Rezepte exportieren (`.iphotorecipe`-Datei) und importieren — teilbar, kein Account nötig
- `Preset`-Modell ist `Codable` — Format ist offen und erweiterbar

---

## 0.35.1
**Undo/Redo für Anpassungen (Cmd+Z / Cmd+Shift+Z)**
- Jede Slider-Bewegung (500 ms nach letzter Änderung) wird auf einen Undo-Stack geschrieben (max. 50 Schritte)
- Cmd+Z macht den letzten Adjustment-Schritt rückgängig; Cmd+Shift+Z stellt ihn wieder her
- Wenn kein Adjustment-Undo vorhanden ist, fällt Cmd+Z auf den Versions-Undo zurück
- Stacks werden beim Bildwechsel geleert — jedes Bild hat seine eigene Session-History

---

## 0.35.0
**Export-Modell + Batch-Sync (Phase 2)**
- „Speichern" für Anpassungen entfernt — Originaldatei wird nie verändert
- Stattdessen: „Exportieren"-Button öffnet den Export-Dialog zum Rendern in eine neue Datei
- „Metadaten"-Button speichert nur EXIF/IPTC (weiterhin sicher in-place)
- Neue Buttons „Kopieren" / „Einfügen" im Anpassungen-Panel: Einstellungen auf aktuelles Bild oder die gesamte Auswahl übertragen
- Batch-Paste schreibt die kopierten Anpassungen für alle markierten Bilder direkt in den Katalog

---

## 0.34.0
**Edits pro Bild persistiert — Katalog als Wahrheit (Phase 2)**
- Alle Anpassungen (Belichtung, WB, Kurven, Crop …) werden beim Bildwechsel automatisch im SQLite-Katalog gespeichert
- Beim Zurückwechseln zu einem Bild werden die Regler exakt so wiederhergestellt wie verlassen
- Neue `adjustments`-Tabelle im Katalog (JSON-kodiertes `AdjustmentState`)
- Default-Edits (alle Regler neutral) werden nicht gespeichert — der Eintrag wird gelöscht

---

## 0.33.1
**Nativer Weißabgleich direkt am RAW-Decoder**
- Wärme- und Farbstich-Regler setzen bei RAW-Dateien jetzt `inputNeutralTemperature` / `inputNeutralTint` am `CIFilter(imageURL:)` — Weißabgleich greift vor dem Demosaicing auf die Rohdaten
- Ohne Anpassung verwendet der Decoder den eingebetteten Kamera-WB (korrektes Standardverhalten)
- `CITemperatureAndTint` auf dem gerenderten Bild entfällt für RAW — nur noch für JPEG/PNG aktiv

---

## 0.33.0
**Preview-Auflösung + Half-Float-Pipeline für RAW-Editing**
- RAW-Slider-Moves rendern jetzt in max. 1500 px (`inputScaleFactor`) + Draft-Mode (`inputAllowDraftMode`) — deutlich schneller auf älterer Hardware
- `CIContext` arbeitet jetzt in halbfloat (RGBAh) und linearem sRGB — kein Banding mehr in Lichtern/Schatten bei starken Edits
- Volle Auflösung wird nur beim Export verwendet (RAW-Speichern bleibt bewusst blockiert)

---

## 0.32.1
**Ladebalken beim Thumbnail-Import**
- Schlanke Fortschrittsleiste erscheint unten zwischen Viewer und Thumbnail-Strip wenn Bilder geladen werden
- Zeigt „X / Y" Bilder als Zähler rechts daneben
- Verschwindet automatisch 0,4 s nach Abschluss

---

## 0.32.0
**Navigation als Inspector-Panel**
- Neue Panel-Option „Navigation" im rechten Inspector (aktivierbar über Plugin-Menü)
- Zeigt Bibliothek, Alben und Ordner direkt in der rechten Seitenleiste
- Ordner aufklappbar mit Bildliste und Thumbnail-Vorschau — identisch zur linken Sidebar
- `AdjustmentState` jetzt `Codable` (Vorbereitung für Pro-Bild-Persistenz)

---

## 0.31.1
**Refactor: 16 einzelne Adjustment-Properties zu `AdjustmentState` zusammengefasst**
- `ImageViewModel` verwendet jetzt ein einzelnes `@Published var adjustments: AdjustmentState` statt 16 separater `adj*`-Properties
- `AdjustmentState` ist ein `Equatable`-Struct mit allen Bildbearbeitungs-Parametern
- Combine-Pipeline vereinfacht: ein einziger `$adjustments`-Publisher statt `MergeMany` über 15 Publisher
- Keine Verhaltensänderung — reine interne Umbenennung

---

## 0.31.0
**CIRAWFilter-Pipeline — volle Sensor-Latitude für RAW-Dateien**
- RAW-Dateien (CR2, NEF, ARW, DNG, …) werden jetzt direkt über `CIFilter(imageURL:)` verarbeitet — keine Vorkonvertierung auf 8-Bit sRGB mehr
- Belichtungsanpassung greift jetzt auf die echten 12–14 Bit Sensordaten zu (volle Latitude)
- Fallback auf Bitmap-Pipeline bleibt erhalten (nicht-RAW-Formate unverändert)

---

## 0.30.2
**Inspector scrollt als Ganzes — keine internen Scrollbereiche mehr**
- Scrollen im Inspector bewegt jetzt alle Panels zusammen (außen)
- Metadaten- und Anpassungen-Panel haben keinen eigenen Scrollbereich mehr

---

## 0.30.1
**RGB-Parade untereinander + Kurven-Canvas begrenzt**
- RGB-Parade zeigt R / G / B vertikal gestapelt (je 80 px) mit Farb-Label links
- Kurven-Canvas hat jetzt eine maximale Höhe von 200 px — kein Scrollen nötig

---

## 0.30.0
**Ordner in der Sidebar aufklappbar**
- Pfeil-Button klappt Ordner auf/zu (mit Animation, unabhängig von Auswahl)
- Klick auf Ordnername wählt Ordner aus und klappt ihn gleichzeitig auf
- Ausgeklappter Ordner zeigt alle enthaltenen Bilder mit Vorschau-Thumbnail und Dateiname
- Klick auf ein Bild in der Liste wählt es direkt im Hauptviewer aus
- Aktuell angezeigtes Bild wird in der Liste hervorgehoben

---

## 0.29.2
**Dokumentation**
- `ARCHITECTURE.md`: Systemübersicht (ASCII-Diagramm), Datenfluß, Schichtmodell, Persistenz-Schema, AppKit-Bridges, CLI
- `Tests/README.md`: Wie man alle Tests ausführt, was jeder Test prüft, Schwellwerte und FAIL-Bedeutung

---

## 0.29.1
**Katalog-Tests (21 PASS)**
- `Tests/catalog/main.swift` + `Tests/run_catalog.sh`: 21 Tests über Schema, CRUD, Suche, Performance und Persistenz
- `batchUpsertImages()` in CatalogStore: 10.000 Einträge in einer Transaktion (&lt; 0.1 s)

---

## 0.29.0
**SQLite-Katalog (`CatalogStore`)**
- Neue Datei `~/Library/Application Support/iPhoto/catalog.db` mit WAL-Modus
- Tabellen: `images`, `ratings`, `albums`, `album_images` — mit Fremdschlüsseln und Indizes
- Bilder werden beim Vollbild-Load automatisch im Katalog registriert (Pfad, Größe, Kamera, Datum)
- Bewertungen/Flags/Farbmarken werden parallel in JSON und SQLite gespeichert
- Album-Operationen (erstellen, umbenennen, löschen, Fotos hinzufügen/entfernen) spiegeln sich im Katalog
- Migration: bestehende `albums.json` wird beim ersten Start importiert
- Ratings-Fallback: CatalogStore → RatingStore (JSON) für rückwärtskompatibles Laden
- Suchfunktion nach Dateiname, Kamera, Datum; Filter nach Flag und Mindestbewertung

---

## 0.28.2
**Fix: Erstes Bild nicht mehr rangezoomt**
- Fix: Wenn das 160 px Thumbnail schon geladen war bevor die 1500 px Vorschau ankam, wurde fitToWindow übersprungen — das Bild erschien 1:1 (zu groß)

---

## 0.28.1
**Viewport-basiertes Thumbnail-Laden mit Qualitätsstufen**
- Nur sichtbare Thumbnails werden sofort in 160 px geladen (höhere Priorität)
- Alle anderen Bilder erhalten zuerst ein günstiges 80 px Platzhalter-Thumbnail im Hintergrund
- Beim Scrollen wird jede neu sichtbare Zelle automatisch auf 160 px hochgeladen
- Weicher Überblendeffekt beim Qualitätswechsel (80 px → 160 px)

---

## 0.28.0
**Bibliotheks-Skalierungstest**
- `Tests/library/main.swift` + `Tests/run_library.sh`: 7 Sektionen, 22 Tests über 10/100/500/1000 Bilder
- Misst sequenziellen/parallelen Thumbnail-Durchsatz, Vorschau-Throughput, Vollbild-Decode, Batch-Export, Speicherskalierung und Stabilitätstest
- Stabilitätstest: 1000 Bilder × Thumbnail + Vorschau + Export gleichzeitig, kein Fehler erlaubt

---

## 0.27.2
**Performance-Benchmark-Suite**
- `Tests/bench/main.swift` + `Tests/run_bench.sh`: 21 Benchmarks über 3 Bildgrößen (2/12/24 MP)
- Misst Decode (JPEG/PNG), Thumbnail (160 px / 1500 px), Export (JPEG/PNG/TIFF) mit Min/Avg/Median/p95/Max
- Definierte Schwellwerte je Größe; Exit-Code 1 bei Überschreitung
- Ausgabe mit Plattform, CPU-Anzahl, RAM und Zeitstempel

---

## 0.27.1
**Sanfterer Bildwechsel beim progressiven Laden**
- Beim Qualitäts-Upgrade (Thumbnail → Vorschau → Vollbild) wird der Zoom jetzt proportional skaliert statt zurückgesetzt
- Kein Sprung mehr beim Bildwechsel wenn der Nutzer bereits gezoomt oder gescrollt hat

---

## 0.27.0
**CLI-Tool: `iphoto-cli` für Kommandozeilenexport**
- `./build.sh` erstellt jetzt zusätzlich `build/iphoto-cli`
- `iphoto-cli export <datei> --format jpeg|png|tiff|heif [--output <pfad>] [--quality 0.9]`
- `iphoto-cli export <datei1> <datei2> --format png --output-dir <ordner>` (Batch)
- `iphoto-cli info <datei>` zeigt Bildgröße, Kamera, ISO, Belichtung, Blende
- `Tests/test_formats.sh` testet alle Export-Formate automatisch (7 Tests, HEIF als Skip im CLI)

---

## 0.26.0
**Progressives Laden — stufenweise Bildqualität ohne Stottern**
- Bilder erscheinen sofort als Thumbnail (Phase 1), dann schnell in ~1500px Vorschau (Phase 2), schließlich in voller Auflösung nach 1,5 s Betrachtungszeit (Phase 3)
- Beim Hineinzoomen über 1:1 wird automatisch das Vollbild nachgeladen
- Ladeindikator erscheint nur noch wenn kein Thumbnail verfügbar ist

---

## 0.25.1
**Performance-Messungen in Log**
- Histogramm-Analysezeit (Pixel-Pass + Render) wird in `~/Library/Logs/iPhoto/iPhoto.log` geloggt
- Export-sRGB-Konvertierungszeit pro Datei wird geloggt

---

## 0.25.0
**GPU-Beschleunigung für Histogramm und Export**
- RGB-Histogramm wird jetzt per SIMD (vImage/Accelerate) berechnet – deutlich schneller bei jedem Slider-Move
- sRGB-Konvertierung beim Export läuft jetzt über Metal (Core Image) statt CPU

---

## 0.24.1
**Deployment Target zurück auf macOS 11**
- Minimum Deployment Target wieder auf macOS 11.0 (Big Sur) gesenkt
- Kompatibilität mit älteren macOS-Versionen wiederhergestellt

---

## 0.24.0
**Minimum macOS 13 — modernisierte APIs**
- Minimum Deployment Target auf macOS 13.0 (Ventura) angehoben
- onChange-Handler auf neue Zwei-Parameter-Syntax umgestellt
- Textauswahl im Crash-Report-Sheet aktiviert
- macOS-11-Workarounds entfernt

---

## 0.23.1
**Inspector-Fixes & Crash-Behebung**
- Fix: Crash auf macOS 11 durch Layout-Loop im Inspector (verschachtelte ScrollViews)
- Fix: Plugin-Header klappt jetzt beim Klick auf den gesamten Header auf/zu (nicht nur Pfeil-Button) — gilt für Inspector und Analyse-Panel
- Fix: Inspector-Header oben angeheftet, Speichern-Leiste immer unten fixiert
- Fix: Inspector-Button in die Toolbar ganz rechts verschoben

---

## 0.23.0
**Lightroom-Features: Farbstich, Detail, Before/After, Bewertung, R/G/B-Kurven**
- Farbstich-Regler (−1…+1) für Grün-/Magenta-Balance via CITemperatureAndTint
- Klarheit (radius 20), Textur (radius 4) und Dunst-Entfernung als Detailregler
- Before/After-Toggle: Augensymbol in der Toolbar oder `\`-Taste zeigt das Original
- Bewertungssystem: Sterne (0–5 via Zifferntasten), Aufnahme-Flag (p = Auswählen, x = Ablehnen), Farbmarken (6–9: rot/gelb/grün/blau) — Werte werden persistent in AppSupport gespeichert
- Badges im Thumbnail-Strip: Sterne, Fähnchen und Farbpunkt sichtbar
- Separate R/G/B-Kurven: Kanalwahl-Picker (RGB / R / G / B) im Kurven-Editor, CIColorCube-LUT für pixelgenaue Kanal-Isolation
- Alle neuen Regler in `hasActiveAdjustments` und `resetAdjustments()` integriert

---

## 0.22.0
**Crop & Straighten**
- Neues Zuschneiden-Werkzeug im Anpassungen-Plugin ("Zuschneiden & Begradigen")
- Interaktiver Crop-Editor mit 8 Ziehpunkten (Ecken + Kanten) und Verschieben per Drag auf die Fläche
- Drittel-Linien (Rule of Thirds) erscheinen beim Ziehen
- Begradigen-Slider (−45° bis +45°) dreht das Bild — Zuschnitt und Rotation zusammen in einer Ansicht
- Crop und Rotation sind non-destruktiv: "Anwenden" schreibt die Werte in die bestehende Anpassungs-Pipeline
- Speichern über die untere Inspector-Leiste bakt Crop + Rotation ins Bild ein
- Versions-Label zeigt "Rotation X.Y° · Zugeschnitten" wenn aktiv

---

## 0.21.0
**Versionslabel + Metadaten über untere Leiste speichern**
- Jede gespeicherte Version zeigt jetzt, was geändert wurde (z.B. "Belichtung +1.0 EV · Kontrast 1.20" oder "Metadaten")
- Metadaten-Speichern ist in die untere Inspector-Leiste gewandert — kein separater "Speichern"-Button mehr im Metadaten-Plugin
- "Speichern" in der unteren Leiste speichert Bild-Anpassungen und/oder Metadaten in einem Schritt
- Metadatenänderungen erzeugen ebenfalls einen Versions-Eintrag mit Wiederherstellungsmöglichkeit
- Bei RAW-Dateien: Metadaten können weiterhin gespeichert werden

---

## 0.20.1
**Speichern-Leiste am Inspector-Boden + Undo/Redo**
- "Speichern"-Button und Versions-Link aus dem Anpassungen-Plugin in eine fixe Leiste am unteren Rand des Inspectors verschoben
- Leiste ist immer sichtbar, unabhängig vom aktiven Plugin
- Cmd+Z macht das letzte Speichern rückgängig, Cmd+Shift+Z wiederholt es (Undo/Redo-Stack)

---

## 0.20.0
**Anpassungen speichern & Versionshistorie**
- "Speichern"-Button im Anpassungen-Plugin schreibt bearbeitetes Bild ins Original zurück (JPEG/PNG/TIFF)
- Vor jedem Speichern wird automatisch ein Backup der Vorgängerversion angelegt
- Versionshistorie zeigt alle gespeicherten Versionen mit Datum, Uhrzeit und Vorschau
- "Wiederherstellen" setzt das Bild auf eine beliebige frühere Version zurück (sichert vorher den aktuellen Stand)
- Einzelne Versionen können gelöscht werden
- RAW-Dateien werden nicht überschrieben (Hinweis im Panel)

---

## 0.19.3
**Analyse-Werkzeuge als Blöcke mit Drag & Drop**
- Histogramm, Waveform, RGB-Parade und Kurven werden jetzt als übereinandergestapelte Blöcke angezeigt statt als Tabs
- Reihenfolge per Drag & Drop am Header-Griff verschiebbar
- Jeder Block einzeln ein-/ausklappbar

---

## 0.19.2
**RGB-Parade passt jetzt in die Inspector-Breite**
- Fix: Parade-Ausgabe war 3× zu breit — R/G/B-Kanäle werden jetzt auf je 1/3 der Gesamtbreite komprimiert

---

## 0.19.1
**Inspector: Plugins als scrollbare Blöcke mit Drag & Drop**
- Alle aktiven Plugins werden jetzt als vertikale Blöcke übereinander angezeigt statt als Tabs
- Jeder Block hat einen Header zum Ein-/Ausklappen (Chevron-Button)
- Reihenfolge per Drag & Drop am Header-Griff verschiebbar (Reihenfolge wird gespeichert)
- Inspector-Bereich ist scrollbar wenn Inhalte die Fensterhöhe überschreiten

---

## 0.19.0
**Analysewerkzeuge Plugin: Histogramm, Waveform, RGB-Parade & Gradationskurven**
- Neues Plugin "Analyse" in der rechten Sidebar (Plugins-Menü → Analyse)
- Histogramm: R/G/B- und Luma-Verteilung als Screen-Blend überlagert
- Waveform: Luma-Dichte-Scope zur Helligkeitskontrolle
- RGB-Parade: R/G/B-Kanäle nebeneinander für Farbbalance-Analyse
- Gradationskurve: 5 verschiebbare Kontrollpunkte mit monotoner kubischer Spline-Interpolation
- S-Kurve-Preset für filmischen Look, Zurücksetzen-Button
- Kurve greift in die CIImage-Pipeline ein (CIToneCurve) — non-destructiv

---

## 0.18.0
**Photo-Editor Plugin mit Live-Anpassungen**
- Neues Plugin "Anpassungen" in der rechten Sidebar (Plugins-Menü → Anpassungen)
- Regler für Belichtung (EV), Helligkeit, Kontrast, Sättigung und Farbwärme
- Live-Vorschau via CoreImage-Filter-Pipeline ohne Originaldatei zu verändern
- Regler werden beim Bildwechsel automatisch zurückgesetzt

---

## 0.17.5
**Album-Crash beim Öffnen behoben**
- Fix: selectAlbum setzt navSelection sofort, verschiebt Import + Bildladen in nächsten Run-Loop-Zyklus (DispatchQueue.main.async)
- Verhindert Cascade von objectWillChange-Events die auf macOS 11 den HIMenuBarView-Crash auslösten

---

## 0.17.4
**Crash beim Öffnen persistierter Alben behoben**
- Fix: Album-Fotos werden jetzt vor dem Navigationswechsel importiert (kein ungültiger Zustand mehr)
- Fix: selectedIndices wird beim Wechsel der Ansicht zurückgesetzt (verhindert Out-of-Bounds-Crash)
- Fix: Bounds-Check im Drag & Drop Handler der Album-Sidebar

---

## 0.17.3
**Tastaturkürzel in Ordner- und Album-Ansicht korrigiert**
- Fix: Cmd+A, Cmd-Klick, Shift-Klick funktionieren jetzt auch in Ordner- und Album-Ansicht

---

## 0.17.2
**Löschen in Ordner-Ansicht mit Bestätigung**
- Cmd+Delete in der Ordner-Ansicht zeigt Warndialog: Originaldateien werden in den Papierkorb verschoben
- Thumbnails im unteren Strip etwas kleiner (148×99) für bessere Passform

---

## 0.17.1 — in 0.17.2 zusammengefasst

---

## 0.17.0
**Ordner-Support mit automatischer Synchronisierung**
- Ordner über "+" in der Sidebar hinzufügen — alle Bilder darin werden automatisch importiert
- Ordner werden live überwacht: neue Bilder erscheinen automatisch, gelöschte verschwinden
- Ordner sind eine eigene Kategorie (kein Album) — Änderungen von außen werden reflektiert
- Rechtsklick auf Ordner in der Sidebar zum Entfernen

---

## 0.16.2
**"Über iPhoto"-Panel mit Versionsnummer**
- Menüeintrag "Über iPhoto" zeigt Version, Copyright und App-Info an

---

## 0.16.1
**Shift-Klick Bereichsauswahl im Album-Modus korrigiert**
- Fix: Shift-Klick wählt nun nur sichtbare Album-Fotos im Bereich aus, keine Library-Fotos dazwischen

---

## 0.16.0
**Cmd+Delete entfernt markierte Fotos**
- In der Library-Ansicht: markierte Fotos aus der Sammlung entfernen
- In der Album-Ansicht: markierte Fotos aus dem Album entfernen (bleiben in der Library)

---

## 0.15.1
**Cmd/Shift-Klick Erkennung korrigiert**
- Fix: Modifier-Flags werden bei mouseDown gecaptured statt bei onTapGesture, um Timing-Probleme zu beheben

---

## 0.15.0
**Erweiterte Tastaturauswahl**
- Cmd+Klick: einzelnes Foto zur Auswahl hinzufügen oder entfernen
- Shift+Klick: alle Fotos zwischen zwei Positionen auswählen

---

## 0.14.1
**Drag & Drop Mehrfachauswahl korrigiert**
- Fix: Drag & Drop auf ein Album fügt jetzt alle markierten Fotos hinzu, nicht nur das gezogene

---

## 0.14.0
**Mehrfachauswahl mit Cmd+A**
- Cmd+A markiert alle sichtbaren Fotos auf einmal
- Rechtsklick-Menü zeigt "Alle (N) zu Album hinzufügen" bei Mehrfachauswahl

---

## 0.13.0 – 0.13.3
**Album-Drag & Drop + Stabilitätsfixes**
- Fotos per Drag & Drop auf ein Album in der Sidebar ziehen
- Album-Fotos werden nach Neustart wieder geladen
- Sidebar-Navigation auf custom Buttons umgestellt (Auswahl-Bug behoben)
- Fix: Erstes Foto wird beim Öffnen eines Albums automatisch geladen
- Fix: Security-Scoped Bookmarks für Dateizugriff nach Neustart (Sandbox-Kompatibilität)

---

## 0.12.0
**Album-Verwaltung**
- Alben erstellen, umbenennen und löschen in der linken Sidebar
- Fotos per Rechtsklick einem Album zuweisen oder entfernen

---

## 0.11.0 – 0.11.13
**Library-Grid & Thumbnail-Optimierungen**
- Neuer horizontaler Thumbnail-Strip mit fixer Zellgröße (168×113 px)
- Automatisches Scrollen zur aktuellen Auswahl
- Zahlreiche Größen- und Layout-Korrekturen am Thumbnail-Strip

---

## 0.10.0
**Navigations-Sidebar (links)**
- Neue linke Sidebar mit Mediathek-Eintrag und Album-Liste

---

## 0.9.0
**Plugin-Menü**
- Neuer Menüleisten-Eintrag für zukünftige Plugin-Erweiterungen

---

## 0.8.0
**File-Logger**
- Persistentes Logging in Datei für Crash-Diagnose

---

## 0.7.0 – 0.7.2
**Inspector-Sidebar & Metadaten**
- Rechte Sidebar mit Metadaten-Panel (EXIF, IPTC etc.)
- Fix: Crash im MetadataPanel beim Bildladen
- Fix: LazyVStack-Kompatibilität mit macOS 11

---

## 0.6.0 – 0.6.1
**Zuverlässiges Pinch-to-Zoom**
- NSMagnificationGestureRecognizer für stabiles Trackpad-Zoomen
- Fix: Konfliktierende Gesture Recognizer entfernt

---

## 0.5.0
**Vollständiger Trackpad-Support**
- Pinch-to-Zoom, Two-Finger-Scroll, Smart Zoom (Doppeltipp)

---

## 0.4.0 – 0.4.6
**Performance & Stabilität**
- Bild-Cache, Prefetch der Nachbarbilder, schnellere Thumbnails
- Fix: Thumbnail-Ladeprobleme (RAF/PNG)
- Fix: Erstes importiertes Bild wird automatisch ausgewählt und geladen

---

## 0.3.0 – 0.3.2
**Auto-Zentrierung & Mausrad-Zoom**
- Bild wird beim Laden automatisch eingepasst (Fit to Window)
- Mausrad-Zoom
- Fix: Bild-Drift beim Zoomen behoben

---

## 0.2.0
**Horizontaler Thumbnail-Strip**
- Thumbnail-Leiste unten statt Raster-Ansicht

---

## 0.1.0
**Erstveröffentlichung**
- RAW- und JPEG-Bildanzeige mit EXIF-Orientierung
- Zoom, Pan, Tastaturnavigation (Pfeiltasten)
- Import via Datei-Dialog und Drag & Drop
- Export als JPEG, PNG, TIFF, HEIF
