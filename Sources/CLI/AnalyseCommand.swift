import Foundation
import CoreGraphics
import ImageIO
import CoreImage
import AppKit

// MARK: - Analyse Command

private let imageExtensions: Set<String> = [
    "raf","cr2","cr3","nef","arw","dng","orf","rw2","nrw","pef",
    "srw","erf","kdc","dcr","raw","rwl","mrw","3fr","mef","iiq",
    "x3f","srf","sr2","jpg","jpeg","tiff","tif","png","heic","heif"
]

func collectImageURLs(at url: URL) -> [URL] {
    var isDir: ObjCBool = false
    guard FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir) else { return [] }
    if isDir.boolValue {
        guard let enumerator = FileManager.default.enumerator(
            at: url, includingPropertiesForKeys: nil,
            options: [.skipsHiddenFiles]
        ) else { return [] }
        var results: [URL] = []
        for case let fileURL as URL in enumerator {
            if imageExtensions.contains(fileURL.pathExtension.lowercased()) {
                results.append(fileURL)
            }
        }
        return results.sorted { $0.lastPathComponent < $1.lastPathComponent }
    } else {
        return imageExtensions.contains(url.pathExtension.lowercased()) ? [url] : []
    }
}

private struct AnalyseResult {
    let path: String
    let filename: String
    let blurScore: Double
    let underRatio: Double
    let overRatio: Double
    let isBlurry: Bool
    let isUnder: Bool
    let isOver: Bool
}

func runAnalyse(_ args: CLIArgs) -> Int32 {
    guard let input = args.inputs.first else {
        fputs("Fehler: Datei oder Ordner angeben — iphoto-cli analyse <datei|ordner>\n", stderr)
        return 1
    }

    let urls = collectImageURLs(at: input)
    guard !urls.isEmpty else {
        fputs("Fehler: Keine Bilddateien gefunden in '\(input.path)'\n", stderr)
        return 1
    }

    let maxDim = 1600
    var results: [AnalyseResult] = []

    for url in urls {
        // Decode at reduced size for speed
        guard let src = CGImageSourceCreateWithURL(url as CFURL, nil) else { continue }
        let hint: [CFString: Any] = [
            kCGImageSourceThumbnailMaxPixelSize: maxDim,
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true
        ]
        guard let cg = CGImageSourceCreateThumbnailAtIndex(src, 0, hint as CFDictionary) else { continue }

        let blur  = BlurDetector.score(from: cg)
        let exp   = ExposureDetector.analyze(from: cg)

        let isBlurry = blur < args.blurThreshold
        let isUnder  = exp.underRatio > args.shadowThreshold
        let isOver   = exp.overRatio  > args.highlightThreshold

        results.append(AnalyseResult(
            path:      url.path,
            filename:  url.lastPathComponent,
            blurScore: blur,
            underRatio: exp.underRatio,
            overRatio:  exp.overRatio,
            isBlurry:  isBlurry,
            isUnder:   isUnder,
            isOver:    isOver
        ))
    }

    guard !results.isEmpty else {
        fputs("Fehler: Keine Bilder konnten geladen werden in '\(input.path)'\n", stderr)
        return 1
    }

    if args.jsonOutput {
        let dicts: [[String: Any]] = results.map { r in
            var flags: [String] = []
            if r.isBlurry { flags.append("UNSCHARF") }
            if r.isUnder  { flags.append("UNTER") }
            if r.isOver   { flags.append("ÜBER") }
            return [
                "path":       r.path,
                "filename":   r.filename,
                "blur_score": r.blurScore,
                "under_ratio": r.underRatio,
                "over_ratio":  r.overRatio,
                "flags":      flags
            ] as [String: Any]
        }
        if let data = try? JSONSerialization.data(withJSONObject: dicts, options: [.prettyPrinted]),
           let str = String(data: data, encoding: .utf8) {
            print(str)
        }
        return 0
    }

    // Table output
    let colName = 36
    func pad(_ s: String, _ w: Int) -> String {
        s.count >= w ? String(s.prefix(w - 1)) + "…" : s + String(repeating: " ", count: w - s.count)
    }
    let header = "\(pad("Dateiname", colName))  \(pad("Blur", 9))  \(pad("Belicht.", 9))  Flags"
    print(header)
    print(String(repeating: "─", count: header.count + 2))

    for r in results {
        var flags: [String] = []
        if r.isBlurry { flags.append("UNSCHARF") }
        if r.isUnder  { flags.append("UNTER") }
        if r.isOver   { flags.append("ÜBER") }
        let flagStr = flags.isEmpty ? "OK" : flags.joined(separator: " ")
        let blurStr = String(format: "%9.1f", r.blurScore)
        let expStr  = String(format: "%9.3f", r.underRatio)
        print("\(pad(r.filename, colName))  \(blurStr)  \(expStr)  \(flagStr)")
    }
    print("")
    print("Gesamt: \(results.count) Datei(en)  " +
          "Unscharf: \(results.filter { $0.isBlurry }.count)  " +
          "Unterbelichtet: \(results.filter { $0.isUnder }.count)  " +
          "Überbelichtet: \(results.filter { $0.isOver }.count)")
    return 0
}
