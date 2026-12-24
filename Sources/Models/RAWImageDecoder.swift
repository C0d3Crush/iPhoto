import ImageIO
import CoreGraphics
import CoreImage
import Foundation

// Breadcrumb: last RAF decode operation. BG threads update via strlcpy before each risky call.
// Signal handler (CrashReporter.swift) reads this to show which step crashed.
// Writes are lock-serialised so parallel decodes can't interleave bytes; the signal
// handler reads lock-free (async-signal-safe), a torn read there is acceptable.
var iphotoLastOpBuf = [CChar](repeating: 0, count: 512)
private let breadcrumbLock = NSLock()

func iphotoBreadcrumb(_ message: String) {
    breadcrumbLock.lock()
    message.withCString { strlcpy(&iphotoLastOpBuf, $0, iphotoLastOpBuf.count) }
    breadcrumbLock.unlock()
}

// Geteilter CIContext — laut Apple-Dokumentation thread-safe für Rendering.
// Einen Context pro App statt einen pro Thread: Metal/GPU erschöpft sich nicht mehr
// wenn 20+ Thumbnails gleichzeitig dekodiert werden. Auch von ImageExporter genutzt.
let sharedSRGBCIContext = CIContext(options: [.useSoftwareRenderer: false])

// Begrenzt gleichzeitige CIContext-Renders auf 2 (GPU-Schutz bei Vollbild-Decodes).
private let ciSemaphore = DispatchSemaphore(value: 2)

// Begrenzt gleichzeitige ImageIO-Thumbnail-Decodes.
// CGImageSourceCreateThumbnailAtIndex UND CIContext.createCGImage sind auf macOS 11
// nicht sicher bei parallelem RAF-Zugriff — SIGSEGV/SIGILL/SIGABRT wenn ≥2 Decodes
// gleichzeitig laufen (auch 160px-Thumbnails vs. 1500px-Previews vs. Vollbild-CIContext).
// Da imageIOSemaphore via defer bis zum Ende von decodeEmbeddedJPEG gehalten wird
// (inklusive applyExifOrientation), serialisiert value=1 auf macOS 11 alle RAF-Ops.
// macOS 12+ hat diesen Fehler nicht — dort sind 3 parallele Decodes sicher.
private let imageIOSemaphore: DispatchSemaphore = {
    if #available(macOS 12.0, *) { return DispatchSemaphore(value: 3) }
    return DispatchSemaphore(value: 1)
}()

private func makeCIContext() -> CIContext { sharedSRGBCIContext }

enum DecoderError: LocalizedError {
    case cannotCreateSource
    case cannotDecodeImage

    var errorDescription: String? {
        switch self {
        case .cannotCreateSource: return "Datei konnte nicht geöffnet werden."
        case .cannotDecodeImage:  return "Bild konnte nicht dekodiert werden."
        }
    }
}

struct RAWImageDecoder {
    // true, wenn decode() ohnehin nur das eingebettete JPEG liefert (RAF auf macOS 11) —
    // eine separate Preview-Phase mit Dwell bringt dann nichts.
    static func fullDecodeIsCheap(url: URL) -> Bool {
        guard url.pathExtension.lowercased() == "raf" else { return false }
        if #available(macOS 12.0, *) { return false }
        return true
    }

    // keepDepth is for export only: the display stays at 8 bit to save memory.
    static func decode(url: URL, keepDepth: Bool = false) throws -> CGImage {
        // macOS 11: Der System-RAW-Decoder für RAF crasht mit SIGSEGV — ImageIO überspringen.
        if url.pathExtension.lowercased() == "raf" {
            if #available(macOS 12.0, *) {
                // macOS 12+: ImageIO unterstützt RAF nativ — weiter wie üblich
            } else {
                Log.trace("decode macOS11-RAF-Pfad: \(url.lastPathComponent)")
                if let image = decodeEmbeddedJPEG(url: url) { return image }
                throw DecoderError.cannotDecodeImage
            }
        }

        // Versuch 1: ImageIO (funktioniert für alle Standard-Formate + RAW auf macOS 12+)
        if let image = decodeViaImageIO(url: url, keepDepth: keepDepth) {
            return image
        }

        // Versuch 2: Eingebetteten JPEG-Preview extrahieren (Fallback für RAF auf macOS 11)
        if let image = decodeEmbeddedJPEG(url: url) {
            return image
        }

        throw DecoderError.cannotDecodeImage
    }

    static func thumbnail(url: URL, maxDimension: Int = 160) throws -> CGImage {
        // macOS 11: Der System-RAW-Decoder für RAF crasht mit SIGSEGV — ImageIO überspringen.
        if url.pathExtension.lowercased() == "raf" {
            if #available(macOS 12.0, *) {
                // macOS 12+: ImageIO unterstützt RAF nativ — weiter wie üblich
            } else {
                Log.trace("thumbnail(\(maxDimension)px) macOS11-RAF-Pfad: \(url.lastPathComponent)")
                if let thumb = decodeEmbeddedJPEG(url: url, maxDimension: maxDimension) { return thumb }
                throw DecoderError.cannotDecodeImage
            }
        }

        // Versuch 1: RAF – eingebettetes JPEG-Preview direkt aus dem Container lesen (schnell, kleine Bitmap)
        if let thumb = decodeEmbeddedJPEG(url: url, maxDimension: maxDimension) {
            return thumb
        }

        // Versuch 2: ImageIO-Thumbnail für JPEG/PNG/HEIC/TIFF und RAW auf macOS 12+
        if let source = CGImageSourceCreateWithURL(url as CFURL, nil) {
            // Dimensionen vorab lesen (nur Header/EXIF — kein Full-Decode) und
            // SubsampleFactor berechnen: 24 MP JPEG → ×4 → 1500 px ≈ 200 ms statt 2500 ms.
            var subsampleFactor = 1
            let propOpts = [kCGImageSourceShouldCacheImmediately: false] as CFDictionary
            if let props = CGImageSourceCopyPropertiesAtIndex(source, 0, propOpts) as? [CFString: Any],
               let pw = props[kCGImagePropertyPixelWidth] as? Int,
               let ph = props[kCGImagePropertyPixelHeight] as? Int {
                let maxSide = max(pw, ph)
                if      maxSide >= maxDimension * 8 { subsampleFactor = 8 }
                else if maxSide >= maxDimension * 4 { subsampleFactor = 4 }
                else if maxSide >= maxDimension * 2 { subsampleFactor = 2 }
            }
            var opts: [CFString: Any] = [
                kCGImageSourceCreateThumbnailFromImageAlways: true,
                kCGImageSourceCreateThumbnailWithTransform: true,
                kCGImageSourceThumbnailMaxPixelSize: maxDimension
            ]
            if subsampleFactor > 1 { opts[kCGImageSourceSubsampleFactor] = subsampleFactor as CFNumber }
            // materialize: Bug #40/#41 — CGImageSourceCreateThumbnailAtIndex liefert
            // ein lazy CGImage das nach Source-Freigabe auf freien Speicher zeigt →
            // SIGILL beim SwiftUI-Render. Fallback auf thumb ist verboten (dangling).
            if let thumb = CGImageSourceCreateThumbnailAtIndex(source, 0, opts as CFDictionary),
               let m = materialize(thumb) {
                return m
            }
        }

        Log.error("ERROR decoder thumbnail-all-paths-failed ext=\(url.pathExtension.lowercased()) detail=\(url.lastPathComponent)")
        throw DecoderError.cannotDecodeImage
    }

    // MARK: - Private

    private static func decodeViaImageIO(url: URL, keepDepth: Bool) -> CGImage? {
        let sourceOptions: [CFString: Any] = [kCGImageSourceShouldCache: false]
        guard let source = CGImageSourceCreateWithURL(url as CFURL, sourceOptions as CFDictionary) else {
            Log.error("ERROR decoder imageio-source-failed ext=\(url.pathExtension.lowercased()) detail=\(url.lastPathComponent)")
            return nil
        }
        let decodeOptions: [CFString: Any] = [kCGImageSourceShouldCacheImmediately: true]
        guard let image = CGImageSourceCreateImageAtIndex(source, 0, decodeOptions as CFDictionary) else {
            Log.error("ERROR decoder imageio-decode-failed ext=\(url.pathExtension.lowercased()) detail=\(url.lastPathComponent)")
            return nil
        }
        // applyExifOrientation gibt bei .up-Rotation das Original-CGImage zurück,
        // das intern noch auf ImageIOs Source-Cache zeigt. Nach source-Freigabe
        // → SIGILL bei SwiftUI-Render (Bug #40/#41, Vollbild-Pfad).
        // materialize erzwingt eigenständigen Buffer — kein ?? oriented Fallback,
        // da oriented auch das dangling lazy CGImage sein kann.
        let oriented = applyExifOrientation(image, source: source, keepDepth: keepDepth)
        return materialize(oriented, keepDepth: keepDepth)
    }

    // Liest den JPEG-Preview der im RAF-Dateiheader referenziert ist.
    // RAF v0200/v0201 (Fujifilm X-T1 bis X-T5 u.a.) speichert Offset+Länge
    // des embedded JPEG als Big-Endian UInt32 bei Byte 0x54 / 0x58.
    //
    // maxDimension != nil → Thumbnail-Pfad: CGImageSourceCreateThumbnailAtIndex mit
    // kCGImageSourceThumbnailMaxPixelSize + kCGImageSourceCreateThumbnailWithTransform.
    // Dekodiert direkt auf Zielgröße (≤ 1 MB), kein volles 37-MB-Zwischenbild, kein CIImage.
    // Verhindert den OOM/SIGABRT bei parallelem Batch-Laden großer RAF-Alben.
    //
    // maxDimension == nil → Vollbild-Pfad: CGImageSourceCreateImageAtIndex + applyExifOrientation
    // (nur für decode() genutzt).
    private static func decodeEmbeddedJPEG(url: URL, maxDimension: Int? = nil) -> CGImage? {
        // Guard: decodeEmbeddedJPEG must NEVER run on the main thread.
        // CGImageSourceCreateThumbnailAtIndex and CIContext.createCGImage SIGILL on macOS 11
        // when called from main (Bugs #43, #44). Fail fast here rather than in ImageIO internals.
        // Erst nach dem RAF-Check: thumbnail() ruft diese Funktion für jedes Format auf.
        guard url.pathExtension.lowercased() == "raf" else { return nil }
        dispatchPrecondition(condition: .notOnQueue(.main))

        let name = url.lastPathComponent
        iphotoBreadcrumb("decodeEmbeddedJPEG: FileHandle öffnen (\(name))")
        Log.trace("FileHandle öffnen: \(name)")
        let handle: FileHandle
        do { handle = try FileHandle(forReadingFrom: url) } catch {
            Log.error("RAF: FileHandle konnte nicht geöffnet werden (\(name)): \(error.localizedDescription)")
            return nil
        }
        defer { try? handle.close() }

        // Header lesen (mindestens 96 Bytes) — werfende API verhindert ObjC-Exception → SIGABRT
        iphotoBreadcrumb("decodeEmbeddedJPEG: Header lesen (\(name))")
        guard let header = try? handle.read(upToCount: 96), header.count >= 96 else {
            Log.error("RAF: Header unvollständig oder nicht lesbar (\(name))")
            return nil
        }

        // RAF-Signatur prüfen
        let sig = String(bytes: header.prefix(16), encoding: .ascii) ?? ""
        guard sig.hasPrefix("FUJIFILMCCD-RAW") else {
            Log.error("RAF: Signatur ungültig (\(name)): '\(sig)'")
            return nil
        }

        // JPEG-Offset und -Länge aus dem Verzeichnis lesen (Big-Endian)
        let jpegOffset = header.readUInt32BE(at: 0x54)
        let jpegLength = header.readUInt32BE(at: 0x58)
        guard jpegOffset >= 96, jpegLength >= 100, jpegLength <= 30_000_000 else {
            Log.error("RAF: JPEG-Offset/Länge unrealistisch (\(name)): offset=\(jpegOffset) length=\(jpegLength)")
            return nil
        }

        // Sicherstellen, dass der JPEG-Block innerhalb der Datei liegt
        let fileSize = handle.seekToEndOfFile()
        guard fileSize >= UInt64(jpegOffset) + UInt64(jpegLength) else {
            Log.error("RAF: JPEG-Block übersteigt Dateigröße (\(name)): offset=\(jpegOffset)+\(jpegLength) > \(fileSize)")
            return nil
        }

        // JPEG-Bytes extrahieren
        iphotoBreadcrumb("decodeEmbeddedJPEG: JPEG-Bytes lesen @\(jpegOffset)+\(jpegLength) (\(name))")
        Log.trace("JPEG-Bytes lesen: offset=\(jpegOffset) length=\(jpegLength) fileSize=\(fileSize) \(name)")
        guard (try? handle.seek(toOffset: UInt64(jpegOffset))) != nil else {
            Log.error("RAF: Seek auf JPEG-Offset \(jpegOffset) fehlgeschlagen (\(name))")
            return nil
        }
        guard let jpegData = try? handle.read(upToCount: Int(jpegLength)),
              jpegData.count == Int(jpegLength),
              jpegData.count >= 4,
              jpegData[0] == 0xFF, jpegData[1] == 0xD8 else {
            Log.error("RAF: eingebettetes JPEG unlesbar, abgeschnitten oder ohne JPEG-Magic (\(name))")
            return nil
        }

        imageIOSemaphore.wait()
        defer { imageIOSemaphore.signal() }

        iphotoBreadcrumb("decodeEmbeddedJPEG: CGImageSourceCreateWithData (\(name))")
        Log.trace("CGImageSourceCreateWithData: \(jpegData.count)B \(name)")
        // kCGImageSourceShouldCache: false — verhindert dass ImageIO die dekodierten Pixel
        // (~52 MB pro RAF-JPEG) in seinem globalen Cache hält. materialize() erstellt ohnehin
        // eine eigenständige Bitmap-Kopie, daher ist der Cache wertlos und kostet nur RAM.
        let srcOpts = [kCGImageSourceShouldCache: false] as CFDictionary
        guard let source = CGImageSourceCreateWithData(jpegData as CFData, srcOpts) else { return nil }

        if let maxDim = maxDimension {
            iphotoBreadcrumb("decodeEmbeddedJPEG: CGImageSourceCreateThumbnailAtIndex (\(name))")
            Log.trace("CGImageSourceCreateThumbnailAtIndex: \(maxDim)px \(name)")
            let t0 = Date()
            // Step 1: use IFD1 thumbnail if present (fast, never crashes).
            // Skip for large embedded JPEGs (> 4 MB, e.g. GFX 102 MP sensor): those files have no
            // IFD1 thumbnail, so IfAbsent falls back to full DCT decode — identical to IfAlways —
            // which SIGILL on macOS 11 in ImageIO's DCT path (Bug #44). Go straight to SubsampleFactor.
            // Step 2 (fallback): CGImageSourceCreateThumbnailFromImageAlways crashes on macOS 11
            // for Fujifilm RAFs with offset=148 (newer compact bodies, 3–6 MB embedded JPEG) —
            // SIGILL in ImageIO's DCT path. Use kCGImageSourceSubsampleFactor:8 instead:
            // decodes at 1/8 resolution (~780×520 for 26 MP), no OOM, no SIGILL.
            if jpegLength <= 4_000_000 {
                let optsIfAbsent: [CFString: Any] = [
                    kCGImageSourceCreateThumbnailFromImageIfAbsent: true,
                    kCGImageSourceCreateThumbnailWithTransform: true,
                    kCGImageSourceThumbnailMaxPixelSize: maxDim
                ]
                if let thumb = CGImageSourceCreateThumbnailAtIndex(source, 0, optsIfAbsent as CFDictionary) {
                    Log.trace("CreateThumbnailAtIndex (IfAbsent) fertig: \(Int(Date().timeIntervalSince(t0) * 1000)) ms \(name)")
                    return materialize(thumb)
                }
            }
            // No IFD1 thumbnail — fall back to 1/8-subsampled full decode.
            Log.trace("CreateThumbnailAtIndex fehlgeschlagen, Fallback Subsample+Scale: \(name)")
            let subsampleOpts: [CFString: Any] = [kCGImageSourceSubsampleFactor: 8 as CFNumber]
            guard let subsampled = CGImageSourceCreateImageAtIndex(source, 0, subsampleOpts as CFDictionary) else { return nil }
            let scaled = scaledDown(subsampled, maxDimension: maxDim)
            Log.trace("CreateThumbnailAtIndex fertig (Subsample+Scale): \(Int(Date().timeIntervalSince(t0) * 1000)) ms \(name)")
            return materialize(scaled)
        }

        // Vollbild-Pfad: volle Auflösung + manuelle EXIF-Rotation (für decode())
        iphotoBreadcrumb("decodeEmbeddedJPEG: CGImageSourceCreateImageAtIndex (\(name))")
        Log.trace("CGImageSourceCreateImageAtIndex: \(name)")
        guard let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else { return nil }

        iphotoBreadcrumb("decodeEmbeddedJPEG: applyExifOrientation (\(name)) \(image.width)x\(image.height)")
        Log.trace("applyExifOrientation: \(image.width)×\(image.height) \(name)")
        return applyExifOrientation(image, source: source)
    }

    // Zwingt ein lazy CGImage (das intern noch auf den ImageIO-Datenpuffer zeigt)
    // in einen eigenständigen Bitmap-Buffer. Verhindert SIGILL wenn der Quelldatei-
    // Puffer freigegeben wird bevor SwiftUI das Bild rendert (Bug #40, #41).
    // Gibt nil zurück wenn der Kontext nicht erstellt werden kann — Caller DARF
    // NICHT auf das Original-CGImage als Fallback zurückfallen, da es dangling ist.
    private static func materialize(_ image: CGImage, keepDepth: Bool = false) -> CGImage? {
        let w = image.width, h = image.height
        guard w > 0, h > 0 else { return image }
        let bitmapInfo = CGImageAlphaInfo.premultipliedLast.rawValue
        let depth = keepDepth && image.bitsPerComponent > 8 ? 16 : 8
        func context(_ space: CGColorSpace) -> CGContext? {
            CGContext(data: nil, width: w, height: h, bitsPerComponent: depth, bytesPerRow: 0,
                      space: space, bitmapInfo: bitmapInfo)
        }
        // keepDepth decodes also keep their profile; some spaces cannot back a context.
        let own = keepDepth ? image.colorSpace.flatMap { $0.model == .rgb ? context($0) : nil } : nil
        guard let ctx = own ?? context(CGColorSpaceCreateDeviceRGB()) else {
            Log.error("ERROR decoder materialize-ctx-failed size=\(w)x\(h)")
            return nil
        }
        ctx.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
        return ctx.makeImage()
    }

    private static func applyExifOrientation(_ image: CGImage, source: CGImageSource, keepDepth: Bool = false) -> CGImage {
        guard let props = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let raw = props[kCGImagePropertyOrientation] as? UInt32,
              let orientation = CGImagePropertyOrientation(rawValue: raw),
              orientation != .up else {
            // .up rotation: return image as-is, but materialize first so the caller gets an
            // independent CGImage that survives after jpegData/source are freed (Bug #43).
            return materialize(image, keepDepth: keepDepth) ?? image
        }
        ciSemaphore.wait()
        defer { ciSemaphore.signal() }
        iphotoBreadcrumb("applyExifOrientation: CIImage.oriented (raw=\(raw))")
        Log.trace("CIImage.oriented: raw=\(raw) \(image.width)×\(image.height)")
        let ci = CIImage(cgImage: image).oriented(orientation)
        iphotoBreadcrumb("applyExifOrientation: CIContext.createCGImage")
        Log.trace("CIContext.createCGImage: \(Int(ci.extent.width))×\(Int(ci.extent.height))")
        let deep = keepDepth && image.bitsPerComponent > 8
        let result = sharedSRGBCIContext.createCGImage(ci, from: ci.extent, format: deep ? .RGBA16 : .RGBA8,
                                                       colorSpace: (keepDepth ? image.colorSpace : nil)
                                                           ?? CGColorSpace(name: CGColorSpace.sRGB))
        iphotoBreadcrumb("applyExifOrientation: done")
        // CIContext can return nil on macOS 11 under memory pressure. Fall back to materializing
        // the lazy CGImage (source still alive here) rather than returning the dangling original
        // (Bug #43: dangling lazy CGImage → SIGILL on main thread when SwiftUI renders).
        return result ?? materialize(image, keepDepth: keepDepth) ?? image
    }

    private static func scaledDown(_ image: CGImage, maxDimension: Int) -> CGImage {
        let w = image.width, h = image.height
        let scale = min(CGFloat(maxDimension) / CGFloat(max(w, h)), 1.0)
        let newW = Int(CGFloat(w) * scale)
        let newH = Int(CGFloat(h) * scale)
        guard let ctx = CGContext(
            data: nil, width: newW, height: newH,
            bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
        ) else { return image }
        ctx.draw(image, in: CGRect(x: 0, y: 0, width: newW, height: newH))
        return ctx.makeImage() ?? image
    }
}

