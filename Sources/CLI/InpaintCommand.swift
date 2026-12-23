import Foundation
import CoreGraphics
import ImageIO
import CoreImage
import AppKit

// MARK: - Inpaint Command

func runInpaint(_ args: CLIArgs) -> Int32 {
    guard let input = args.inputs.first else {
        fputs("Fehler: Eingabedatei angeben — iphoto-cli inpaint <datei> --output <ziel>\n", stderr)
        return 1
    }
    guard let outputDir = args.outputURL ?? args.outputDir else {
        fputs("Fehler: --output <ziel> ist erforderlich\n", stderr)
        return 1
    }
    guard FileManager.default.fileExists(atPath: input.path) else {
        fputs("Fehler: Datei nicht gefunden: \(input.path)\n", stderr)
        return 1
    }

    guard let maskPath = args.maskPath else {
        fputs("Fehler: --mask <png> ist erforderlich (weiß = Bereich inpainten)\n", stderr)
        return 1
    }
    let cg: CGImage
    let mask: CGImage
    do {
        cg = try decodeOffMain(url: input)
        let raw = try decodeOffMain(url: URL(fileURLWithPath: maskPath))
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
        cmtDirectory:   args.cmtPath,
        checkpointPath: args.checkpointPath,
        python3Path:    args.pythonPath,
        timeout:        args.inpaintTimeout
    )

    do {
        try InpaintProcessor.validateSetup(config: config)
    } catch {
        fputs("Fehler: Inpaint-Setup ungültig — \(error.localizedDescription)\n", stderr)
        fputs("Tipp: CMT installieren unter https://github.com/vt-vl-lab/3d-photo-inpainting\n", stderr)
        return 1
    }

    do {
        let result = try InpaintProcessor.run(image: cg, mask: mask, config: config)
        let outURL = outputDir.appendingPathExtension("png")
        try? FileManager.default.createDirectory(
            at: outputDir.deletingLastPathComponent(),
            withIntermediateDirectories: true
        )
        guard let dest = CGImageDestinationCreateWithURL(outURL as CFURL, "public.png" as CFString, 1, nil) else {
            fputs("Fehler: Ausgabedatei konnte nicht erstellt werden\n", stderr)
            return 1
        }
        CGImageDestinationAddImage(dest, result, nil)
        guard CGImageDestinationFinalize(dest) else {
            fputs("Fehler: Schreiben fehlgeschlagen\n", stderr)
            return 1
        }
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
