---
paths:
  - "Sources/Models/AdjustmentRenderer.swift"
  - "Sources/Models/RAWImageDecoder.swift"
  - "Sources/Models/HDRMerger.swift"
  - "Sources/Utilities/ImageExporter*.swift"
  - "Sources/Utilities/LensFilters.swift"
  - "Sources/Utilities/ThumbnailDiskCache.swift"
---
# Dekodieren, Rendern, Export

- Ein CGImage aus ImageIO ist lazy und zeigt auf den Quellpuffer. Vor der Rückgabe `materialize` aufrufen und nie auf das Original zurückfallen (Bugs #40, #41, #43).
- `decodeEmbeddedJPEG` nie auf dem Main-Thread. Die CLI dekodiert über `offMain`.
- Der `CIContext` arbeitet in linearem Licht. LUTs, die mit sRGB-Werten indiziert sind, brauchen `CIColorCubeWithColorSpace`.
- Filterradien sind Pixelwerte: Die Vorschau rechnet mit höchstens 1500 px, der Export mit voller Größe.
- Neue Bildmathematik mit konkreten Farbwerten testen, nicht nur „Datei existiert“ (Vorbild: `lut_check` in `Tests/run_plugins.sh`).
- Neuer heißer Pfad: eigene `SWITCH`- oder `PERF`-Zeile. Bestehende Messzeilen nicht entfernen.
