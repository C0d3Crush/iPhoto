---
paths:
  - "Rust/**"
---
# Rust-Kern

- Nach Rust gehört nur CPU-Arbeit ohne Apple-Frameworks: Pixel-Schleifen und O(N²) auf großen Daten.
- Ein Panic über die C-Grenze beendet die App. Null-Zeiger und Kantenlänge 0 am Anfang jeder `extern "C"`-Funktion abfangen und im Fuzz-Test in `lib.rs` abdecken.
- Neue FFI-Funktion auch in `Rust/include/iphoto_rs.h` deklarieren.
- pHash-Werte liegen im Katalog der Nutzer. Golden-Vektoren nur ändern, wenn ein Rescan eingeplant ist.
- Keine `rust-toolchain.toml` anlegen: Cloud-Agents können keine Toolchain nachladen. Die CI pinnt die Version in `build.yml`.
