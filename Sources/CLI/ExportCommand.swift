import Foundation
import CoreGraphics
import ImageIO
import CoreImage
import AppKit

func runExport(_ args: CLIArgs) -> Int32 {
    guard !args.inputs.isEmpty else {
        fputs("Fehler: Keine Eingabedatei angegeben\n", stderr)
        return 1
    }

    let isBatch = args.inputs.count > 1 || args.outputDir != nil
    var jsonResults: [[String: Any]] = []

    if isBatch {
        guard let dir = args.outputDir else {
            fputs("Fehler: Bei mehreren Dateien --output-dir <ordner> angeben\n", stderr)
            return 1
        }
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        if let limit = args.cancelAfter {
            return runCancellableExport(args, to: dir, cancelAfter: limit)
        }
        let silent = args.jsonOutput
        var failed = 0
        for input in args.inputs {
            let stem = input.deletingPathExtension().lastPathComponent
            let outURL = dir.appendingPathComponent(stem).appendingPathExtension(args.format.fileExtension)
            let ok = exportOne(input: input, output: outURL, format: args.format, quality: args.quality, silent: silent)
            if !ok { failed += 1 }
            jsonResults.append(["input": input.lastPathComponent, "output": outURL.path, "ok": ok])
        }
        if args.jsonOutput,
           let data = try? JSONSerialization.data(withJSONObject: jsonResults, options: .prettyPrinted),
           let str = String(data: data, encoding: .utf8) { print(str) }
        return failed == 0 ? 0 : 1
    } else {
        let input = args.inputs[0]
        let outURL: URL
        if let explicit = args.outputURL {
            outURL = explicit
        } else {
            let stem = input.deletingPathExtension().lastPathComponent
            outURL = input.deletingLastPathComponent()
                .appendingPathComponent(stem)
                .appendingPathExtension(args.format.fileExtension)
        }
        let ok = exportOne(input: input, output: outURL, format: args.format, quality: args.quality, silent: args.jsonOutput)
        if args.jsonOutput {
            let obj: [String: Any] = ["input": input.lastPathComponent, "output": outURL.path, "ok": ok]
            if let data = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys]),
               let str = String(data: data, encoding: .utf8) { print(str) }
        }
        return ok ? 0 : 1
    }
}

// Batch-Export der App mit Abbruch nach N Dateien (seriell, damit die Zahl exakt ist).
private func runCancellableExport(_ args: CLIArgs, to dir: URL, cancelAfter: Int) -> Int32 {
    let cancellation = ExportCancellation()
    if cancelAfter == 0 { cancellation.cancel() }
    var result: ExportResult?
    let finished = DispatchSemaphore(value: 0)
    ImageExporter.exportBatch(
        documents: args.inputs.map { ImageDocument(url: $0) },
        to: dir, format: args.format, quality: args.quality,
        cancellation: cancellation, maxConcurrent: 1,
        progressHandler: { done, _ in if done >= cancelAfter { cancellation.cancel() } },
        completion: { result = $0; finished.signal() }
    )
    finished.wait()
    guard let r = result else { return 1 }
    if args.jsonOutput {
        let obj: [String: Any] = ["total": r.total, "written": r.succeeded, "failed": r.failed.count, "skipped": r.skipped]
        if let data = try? JSONSerialization.data(withJSONObject: obj, options: .sortedKeys),
           let str = String(data: data, encoding: .utf8) { print(str) }
    } else {
        print("\(r.succeeded) von \(r.total) Datei(en) geschrieben, \(r.skipped) übersprungen")
    }
    return r.failed.isEmpty ? 0 : 1
}

// RAWImageDecoder verbietet den RAF-Embedded-Decode auf dem Main-Thread (Bugs #43/#44,
// dispatchPrecondition). Die CLI läuft komplett auf Main und muss dafür ausweichen.
func offMain<T>(_ work: () throws -> T) throws -> T {
    try withoutActuallyEscaping(work) { work in
        var result: Result<T, Error>?
        let group = DispatchGroup()
        DispatchQueue.global(qos: .userInitiated).async(group: group) {
            result = Result(catching: work)
        }
        group.wait()
        return try result!.get()
    }
}

func decodeOffMain(url: URL, keepDepth: Bool = false) throws -> CGImage {
    try offMain { try RAWImageDecoder.decode(url: url, keepDepth: keepDepth) }
}

@discardableResult
private func exportOne(input: URL, output: URL, format: ExportFormat, quality: Double, silent: Bool = false) -> Bool {
    do {
        let image = try decodeOffMain(url: input, keepDepth: !format.supportsQuality)
        try ImageExporter.exportSingle(image: image, to: output, format: format, quality: quality, sourceURL: input)
        guard FileManager.default.fileExists(atPath: output.path),
              let attrs = try? FileManager.default.attributesOfItem(atPath: output.path),
              (attrs[.size] as? Int ?? 0) > 0 else {
            fputs("FAIL \(input.lastPathComponent): Ausgabedatei nicht geschrieben oder leer\n", stderr)
            return false
        }
        if !silent { print("OK  \(output.path)") }
        return true
    } catch {
        fputs("FAIL \(input.lastPathComponent): \(error.localizedDescription)\n", stderr)
        return false
    }
}
