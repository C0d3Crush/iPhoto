import Foundation
import CoreGraphics
import ImageIO
import Accelerate

struct InpaintProcessor {

    // Shared by app and CLI so both find the same installation.
    static let defaultCMTDirectory = "~/.iPhoto/CMT"
    static let defaultCheckpointPath = "~/.iPhoto/CMT/checkpoints/places2.pth"
    static let defaultPython3Path = "/usr/local/bin/python3.10"

    struct Config {
        var cmtDirectory: String
        var checkpointPath: String
        var python3Path: String
        var timeout: TimeInterval = 300
    }

    enum InpaintError: LocalizedError {
        case python3NotFound(String)
        case cmtNotFound(String)
        case wrapperNotExecutable(String)
        case checkpointNotFound(String)
        case writeFailed
        case processExited(Int32, String)
        case resultNotFound
        case timedOut(TimeInterval)
        case imageConversionFailed

        var errorDescription: String? {
            switch self {
            case .python3NotFound(let p):  return "Python 3 nicht gefunden: \(p)"
            case .cmtNotFound(let p):      return "CMT demo.py nicht gefunden: \(p)"
            case .wrapperNotExecutable(let p):
                return "Startskript fehlt oder ist nicht ausführbar: \(p)\nAnlegen mit Inhalt '#!/bin/sh' + 'exec python3 demo.py \"$@\"', dann: chmod +x run_inpaint.sh"
            case .checkpointNotFound(let p): return "Checkpoint nicht gefunden: \(p)"
            case .writeFailed:             return "Temporäre Dateien konnten nicht geschrieben werden"
            case .processExited(let c, let e): return "CMT beendet (Code \(c)): \(e.isEmpty ? "kein Output" : e)"
            case .timedOut(let s):         return "CMT nach \(Int(s)) s ohne Ergebnis abgebrochen"
            case .resultNotFound:          return "Kein Ergebnis-Bild im Output-Verzeichnis"
            case .imageConversionFailed:   return "Ergebnis-Bild konnte nicht geladen werden"
            }
        }
    }

    static func validateSetup(config: Config) throws {
        let fm = FileManager.default
        let python = expand(config.python3Path)
        guard fm.fileExists(atPath: python) else { throw InpaintError.python3NotFound(python) }

        let cmtDir = expand(config.cmtDirectory)
        let demo = (cmtDir as NSString).appendingPathComponent("demo.py")
        guard fm.fileExists(atPath: demo) else { throw InpaintError.cmtNotFound(demo) }

        let script = (cmtDir as NSString).appendingPathComponent("run_inpaint.sh")
        guard fm.isExecutableFile(atPath: script) else { throw InpaintError.wrapperNotExecutable(script) }

        let ckpt = expand(config.checkpointPath)
        guard fm.fileExists(atPath: ckpt) else { throw InpaintError.checkpointNotFound(ckpt) }
    }

    // Synchronous — must be called on a background queue.
    static func run(image: CGImage, mask: CGImage, config: Config,
                    taskStarted: ((Process) -> Void)? = nil) throws -> CGImage {
        try validateSetup(config: config)

        var phaseStart = DispatchTime.now()
        func logPhase(_ name: String) {
            let now = DispatchTime.now()
            let ms = Double(now.uptimeNanoseconds - phaseStart.uptimeNanoseconds) / 1_000_000
            Log.info(String(format: "INPAINT %@ %.1f ms: %d×%d", name, ms, image.width, image.height))
            phaseStart = now
        }

        let fm = FileManager.default
        let tmp = URL(fileURLWithPath: NSTemporaryDirectory())
            .appendingPathComponent("iPhoto_inpaint_\(UUID().uuidString)")
        try fm.createDirectory(at: tmp, withIntermediateDirectories: true)
        defer { try? fm.removeItem(at: tmp) }

        // demo.py matches image and mask by filename — both must share the same name.
        let imgDir  = tmp.appendingPathComponent("img")
        let maskDir = tmp.appendingPathComponent("mask")
        let outDir  = tmp.appendingPathComponent("out")
        try fm.createDirectory(at: imgDir,  withIntermediateDirectories: true)
        try fm.createDirectory(at: maskDir, withIntermediateDirectories: true)
        try fm.createDirectory(at: outDir,  withIntermediateDirectories: true)

        let grayMask = binaryMask(mask)?.image ?? mask
        guard let prepared = prepare(mask: grayMask, width: image.width, height: image.height)
        else { throw InpaintError.imageConversionFailed }
        guard let crop = prepared.crop else { return image }   // nothing painted
        guard let imageCrop = image.cropping(to: crop),
              let maskCrop = prepared.modelMask.cropping(to: crop),
              savePNG(eightBit(imageCrop), to: imgDir.appendingPathComponent("inpaint.png")),
              savePNG(maskCrop, to: maskDir.appendingPathComponent("inpaint.png"))
        else { throw InpaintError.writeFailed }

        let cmtDir = expand(config.cmtDirectory)
        let python = expand(config.python3Path)
        let ckpt   = expand(config.checkpointPath)

        let wrapperScript = (cmtDir as NSString).appendingPathComponent("run_inpaint.sh")

        let task = Process()
        task.executableURL = URL(fileURLWithPath: wrapperScript)
        task.currentDirectoryURL = URL(fileURLWithPath: cmtDir)
        task.arguments = [
            "--ckpt",        ckpt,
            "--img_path",    imgDir.path,
            "--mask_path",   maskDir.path,
            "--output_path", outDir.path
        ]

        // A file instead of pipes: nothing can block, even if a grandchild keeps the handle open.
        let logURL = tmp.appendingPathComponent("cmt.log")
        guard fm.createFile(atPath: logURL.path, contents: nil) else { throw InpaintError.writeFailed }
        let log = try FileHandle(forWritingTo: logURL)
        task.standardError  = log
        task.standardOutput = log

        let exited = DispatchSemaphore(value: 0)
        task.terminationHandler = { _ in exited.signal() }
        logPhase("prepare")
        try task.run()
        taskStarted?(task)
        if exited.wait(timeout: .now() + config.timeout) == .timedOut {
            task.terminate()
            if exited.wait(timeout: .now() + 5) == .timedOut { kill(task.processIdentifier, SIGKILL) }
            task.waitUntilExit()
            logPhase("process")
            throw InpaintError.timedOut(config.timeout)
        }
        task.waitUntilExit()
        logPhase("process")
        guard task.terminationStatus == 0 else {
            let output = String(decoding: (try? Data(contentsOf: logURL)) ?? Data(), as: UTF8.self)
            throw InpaintError.processExited(task.terminationStatus, tail(output))
        }

        let files = (try? fm.contentsOfDirectory(at: outDir, includingPropertiesForKeys: nil)) ?? []
        guard let resultURL = files.first else { throw InpaintError.resultNotFound }

        // Load into memory: CGImage decodes lazily, but `tmp` is deleted when we return.
        guard let data = try? Data(contentsOf: resultURL),
              let src = CGImageSourceCreateWithData(data as CFData, nil),
              let result = CGImageSourceCreateImageAtIndex(src, 0, nil)
        else { throw InpaintError.imageConversionFailed }

        // CMT works at 256×256, so only its masked pixels may replace the original.
        guard let composed = composite(result, at: crop, onto: image, mask: prepared.mask)
        else { throw InpaintError.imageConversionFailed }
        logPhase("composite")
        return composed
    }

    // MARK: - Helpers

    /// Next free `<name>_inpaint[_n]` beside the source. TIFF and PNG keep their format, the rest becomes JPEG.
    static func saveTarget(for source: URL) -> (url: URL, format: ExportFormat) {
        let format: ExportFormat
        switch source.pathExtension.lowercased() {
        case "tif", "tiff": format = .tiff
        case "png":         format = .png
        default:            format = .jpeg
        }
        let folder = source.deletingLastPathComponent()
        let stem = source.deletingPathExtension().lastPathComponent + "_inpaint"
        var url = folder.appendingPathComponent("\(stem).\(format.fileExtension)")
        var n = 2
        while FileManager.default.fileExists(atPath: url.path) {
            url = folder.appendingPathComponent("\(stem)_\(n).\(format.fileExtension)")
            n += 1
        }
        return (url, format)
    }

    /// Mask at image size, the widened mask for the model, and the square region CMT gets to see.
    private static func prepare(mask: CGImage, width w: Int, height h: Int)
        -> (mask: CGImage, modelMask: CGImage, crop: CGRect?)? {
        let gray = CGColorSpaceCreateDeviceGray()
        func context() -> CGContext? {
            CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w,
                      space: gray, bitmapInfo: CGImageAlphaInfo.none.rawValue)
        }
        guard let full = context(), let wide = context() else { return nil }
        full.interpolationQuality = .none
        full.draw(mask, in: CGRect(x: 0, y: 0, width: w, height: h))
        guard let src = full.data, let dst = wide.data, let fullImage = full.makeImage() else { return nil }

        let pixels = src.bindMemory(to: UInt8.self, capacity: w * h)
        var minX = w, minY = h, maxX = -1, maxY = -1
        for y in 0 ..< h {
            for x in 0 ..< w where pixels[y * w + x] > 127 {
                minX = min(minX, x); maxX = max(maxX, x)
                minY = min(minY, y); maxY = max(maxY, y)
            }
        }
        guard maxX >= 0 else { return (fullImage, fullImage, nil) }

        // At least twice the painted area as context; small spots keep native resolution.
        let side = max(2 * max(maxX - minX + 1, maxY - minY + 1), 256)
        let cw = min(side, w), ch = min(side, h)
        let x = min(max((minX + maxX + 1 - cw) / 2, 0), w - cw)
        let y = min(max((minY + maxY + 1 - ch) / 2, 0), h - ch)

        // demo.py shrinks by nearest neighbour; without widening, thin strokes lose pixels.
        let longest = max(cw, ch)
        let radius: Int = longest > 256 ? (2 * longest + 255) / 256 : 0
        let kernel = vImagePixelCount(2 * radius + 1)
        var inBuf = vImage_Buffer(data: src, height: vImagePixelCount(h), width: vImagePixelCount(w), rowBytes: w)
        var outBuf = vImage_Buffer(data: dst, height: vImagePixelCount(h), width: vImagePixelCount(w), rowBytes: w)
        guard vImageMax_Planar8(&inBuf, &outBuf, nil, 0, 0, kernel, kernel,
                                vImage_Flags(kvImageNoFlags)) == kvImageNoError,
              let wideImage = wide.makeImage() else { return nil }
        return (fullImage, wideImage, CGRect(x: x, y: y, width: cw, height: ch))
    }

    private static func composite(_ fill: CGImage, at crop: CGRect, onto original: CGImage,
                                  mask: CGImage) -> CGImage? {
        let rect = CGRect(x: 0, y: 0, width: original.width, height: original.height)
        let space = original.colorSpace.flatMap { $0.model == .rgb ? $0 : nil }
            ?? CGColorSpaceCreateDeviceRGB()
        // Deep sources stay deep, otherwise TIFF/PNG lose precision even outside the mask.
        guard let ctx = CGContext(data: nil, width: original.width, height: original.height,
                                  bitsPerComponent: original.bitsPerComponent > 8 ? 16 : 8,
                                  bytesPerRow: 0, space: space,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        else { return nil }
        ctx.draw(original, in: rect)
        ctx.clip(to: rect, mask: mask)
        // demo.py ignores color profiles: its values are still in the original's space.
        // cropping(to:) counts from the top, the context from the bottom.
        let target = CGRect(x: crop.minX, y: rect.height - crop.maxY,
                            width: crop.width, height: crop.height)
        ctx.draw(fill.copy(colorSpace: space) ?? fill, in: target)
        return ctx.makeImage()
    }

    // The panel shows only four lines, and the cause is at the end of a Python traceback.
    private static func tail(_ output: String) -> String {
        output.components(separatedBy: .newlines)
            .filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
            .suffix(3).joined(separator: "\n")
    }

    private static func expand(_ path: String) -> String {
        NSString(string: path).expandingTildeInPath
    }

    // CMT only ever saw 8-bit input.
    private static func eightBit(_ image: CGImage) -> CGImage {
        guard image.bitsPerComponent > 8, let space = image.colorSpace, space.model == .rgb,
              let ctx = CGContext(data: nil, width: image.width, height: image.height, bitsPerComponent: 8,
                                  bytesPerRow: 0, space: space,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        else { return image }
        ctx.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
        return ctx.makeImage() ?? image
    }

    private static func savePNG(_ image: CGImage, to url: URL) -> Bool {
        guard let dst = CGImageDestinationCreateWithURL(url as CFURL, "public.png" as CFString, 1, nil) else { return false }
        CGImageDestinationAddImage(dst, image, nil)
        return CGImageDestinationFinalize(dst)
    }

    // Binary grayscale mask (white = inpaint). Masks with alpha (GUI brush: red on transparent)
    // use alpha > 0; opaque mask files use brightness > 50 %.
    static func binaryMask(_ image: CGImage) -> (image: CGImage, isEmpty: Bool)? {
        let w = image.width, h = image.height
        let bytesPerRow = w * 4
        guard let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8,
                                  bytesPerRow: bytesPerRow,
                                  space: CGColorSpaceCreateDeviceRGB(),
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let ptr = ctx.data else { return nil }
        ctx.clear(CGRect(x: 0, y: 0, width: w, height: h))
        ctx.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))

        let rgba = ptr.bindMemory(to: UInt8.self, capacity: w * h * 4)
        // Decoders add an alpha channel to opaque files, so inspect the pixels, not alphaInfo.
        var opaque = true
        for i in 0 ..< w * h where rgba[i * 4 + 3] != 255 { opaque = false; break }
        var gray = [UInt8](repeating: 0, count: w * h)
        for i in 0 ..< w * h {
            let white = opaque
                ? max(rgba[i * 4], rgba[i * 4 + 1], rgba[i * 4 + 2]) > 127
                : rgba[i * 4 + 3] > 0
            gray[i] = white ? 255 : 0
        }
        let isEmpty = !gray.contains(255)
        return gray.withUnsafeMutableBytes { buf in
            guard let grayCtx = CGContext(data: buf.baseAddress, width: w, height: h,
                                          bitsPerComponent: 8, bytesPerRow: w,
                                          space: CGColorSpaceCreateDeviceGray(),
                                          bitmapInfo: CGImageAlphaInfo.none.rawValue)
            else { return nil }
            return grayCtx.makeImage().map { ($0, isEmpty) }
        }
    }
}
