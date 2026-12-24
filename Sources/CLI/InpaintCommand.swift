import Foundation
import CoreGraphics
import ImageIO
import CoreImage
import AppKit

// MARK: - Inpaint Command

func runInpaint(_ args: CLIArgs) -> Int32 {
    guard let input = args.inputs.first else {
        fputs("Fehler: Eingabedatei angeben — iphoto-cli inpaint <datei> --mask <png> [--output <ziel>]\n", stderr)
        return 1
    }
    guard FileManager.default.fileExists(atPath: input.path) else {
        fputs("Fehler: Datei nicht gefunden: \(input.path)\n", stderr)
        return 1
    }

    guard args.maskPath != nil || !args.strokes.isEmpty else {
        fputs("Fehler: --mask <png> oder --stroke radius:x,y ist erforderlich\n", stderr)
        return 1
    }
    let cg: CGImage
    let mask: CGImage
    do {
        if let exposure = args.exposure {
            var snap = AdjustmentState()
            snap.exposure = exposure
            cg = try offMain {
                try AdjustmentRenderer.renderForExport(document: ImageDocument(url: input),
                                                       adjustments: snap, keepDepth: true)
            }
        } else {
            cg = try decodeOffMain(url: input, keepDepth: true)
        }
        let raw: CGImage
        if let maskPath = args.maskPath {
            raw = try decodeOffMain(url: URL(fileURLWithPath: maskPath))
        } else {
            guard let drawn = strokeMask(args.strokes, width: cg.width, height: cg.height) else { return 1 }
            raw = drawn
        }
        guard raw.width == cg.width, raw.height == cg.height else {
            fputs("Fehler: Maske (\(raw.width)×\(raw.height)) passt nicht zur Bildgröße (\(cg.width)×\(cg.height))\n", stderr)
            return 1
        }
        guard let binary = InpaintProcessor.binaryMask(raw), !binary.isEmpty else {
            fputs("Fehler: Maske ist leer oder unlesbar — nichts zu inpainten\n", stderr)
            return 1
        }
        mask = binary.image
    } catch {
        fputs("Fehler: Bild oder Maske konnte nicht geladen werden — \(error.localizedDescription)\n", stderr)
        return 1
    }

    let config = InpaintProcessor.Config(
        engine:         args.engine,
        cmtDirectory:   args.cmtPath,
        checkpointPath: args.checkpointPath ?? args.engine.defaultCheckpoint,
        python3Path:    args.pythonPath,
        timeout:        args.inpaintTimeout
    )

    do {
        try InpaintProcessor.validateSetup(config: config)
    } catch {
        fputs("Fehler: Inpaint-Setup ungültig — \(error.localizedDescription)\n", stderr)
        if args.engine == .cmt { fputs("Tipp: CMT (Ko & Kim, ICCV 2023) mit demo.py, run_inpaint.sh und checkpoints/places2.pth nach ~/.iPhoto/CMT legen\n", stderr) }
        return 1
    }

    defer { Log.flush() }
    do {
        let result = try InpaintProcessor.run(image: cg, mask: mask, config: config)
        // Without --output the result is saved like in the app.
        let (outURL, format) = (args.outputURL ?? args.outputDir).map {
            inpaintTarget($0, requested: args.formatGiven ? args.format : nil)
        } ?? InpaintProcessor.saveTarget(for: input)
        try FileManager.default.createDirectory(
            at: outURL.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        try ImageExporter.exportSingle(image: result, to: outURL, format: format,
                                       quality: args.quality, sourceURL: input, keepProfile: true)
        if args.jsonOutput {
            let obj: [String: Any] = ["input": input.lastPathComponent, "output": outURL.path, "ok": true]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let s = String(data: d, encoding: .utf8) { print(s) }
        } else {
            print("OK  \(outURL.path)")
        }
        return 0
    } catch {
        fputs("FAIL \(input.lastPathComponent): \(error.localizedDescription)\n", stderr)
        return 1
    }
}

// --format wins over the extension; without either the result is a PNG.
private func inpaintTarget(_ url: URL, requested: ExportFormat?) -> (URL, ExportFormat) {
    let extensions: [String: ExportFormat] = [
        "png": .png, "jpg": .jpeg, "jpeg": .jpeg, "tif": .tiff, "tiff": .tiff, "heic": .heif, "heif": .heif
    ]
    let named = extensions[url.pathExtension.lowercased()]
    let format = requested ?? named ?? .png
    return (named == format ? url : url.appendingPathExtension(format.fileExtension), format)
}

/// Rasterizes `radius:x,y[;x,y…]` strokes given in top-left pixel coordinates.
private func strokeMask(_ specs: [String], width: Int, height: Int) -> CGImage? {
    var mask = MaskStrokes(size: CGSize(width: width, height: height))
    for spec in specs {
        let erase = spec.hasPrefix("-")
        let parts = spec.dropFirst(erase ? 1 : 0).split(separator: ":")
        let pairs = parts.count == 2
            ? parts[1].split(separator: ";").map { $0.split(separator: ",").compactMap { Double($0) } } : []
        guard let radius = parts.first.flatMap({ Double($0) }), radius > 0,
              !pairs.isEmpty, pairs.allSatisfy({ $0.count == 2 }) else {
            fputs("Fehler: ungültiger Strich „\(spec)“\n", stderr)
            return nil
        }
        mask.strokes.append(.init(radius: CGFloat(radius), points: pairs.map {
            CGPoint(x: $0[0], y: Double(height) - $0[1])
        }, erase: erase))
    }
    return mask.rasterize()
}
