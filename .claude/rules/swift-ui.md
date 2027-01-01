---
paths:
  - "Sources/Views/**/*.swift"
  - "Sources/ViewModels/**/*.swift"
---
# Views und ViewModels

- `@Published`-Arrays nie in einer Schleife per Subscript ändern: Jeder Schreibzugriff kopiert das ganze Array (Bug #33). Lokale Kopie ändern, einmal zurückschreiben.
- Dokumente über `documentIndexByURL` oder `documentIndexByID` finden, nicht per `firstIndex(where:)`.
- Nichts pro Frame oder pro Datei veröffentlichen. Fortschritt läuft über `BackgroundActivityState.update` (gedrosselt).
- Fast alle Views beobachten `ImageViewModel`. Zellen bekommen schlanke Werte und sind `Equatable` (Vorbild: `ThumbnailCell`).
- Hintergrundergebnisse vor dem Anwenden gegen Token oder URL prüfen: Der Nutzer kann längst weitergeblättert haben.
- Viele ausstehende Aufgaben gehören in eine `OperationQueue` mit Limit, nicht in je einen GCD-Block mit Semaphore (Bug #35).
