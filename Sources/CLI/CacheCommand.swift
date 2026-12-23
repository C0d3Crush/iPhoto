import Foundation
import CoreGraphics
import ImageIO
import CoreImage
import AppKit

// MARK: - Cache

func runCache(_ args: [String]) -> Int32 {
    let sub = args.first ?? ""
    let cache = ThumbnailDiskCache.shared
    switch sub {
    case "stats":
        let s = cache.stats
        let mb = Double(s.bytes) / 1_048_576
        if args.contains("--json") {
            let obj: [String: Any] = ["count": s.count, "bytes": s.bytes,
                                      "mb": String(format: "%.2f", mb)]
            if let d = try? JSONSerialization.data(withJSONObject: obj, options: .prettyPrinted),
               let str = String(data: d, encoding: .utf8) { print(str) }
        } else {
            print("\(s.count) Thumbnails · \(String(format: "%.2f", mb)) MB")
        }
        return 0
    case "clear":
        cache.clearAll()
        print("Thumbnail-Cache geleert.")
        return 0
    default:
        fputs("Verwendung: iphoto-cli cache stats|clear [--json]\n", stderr)
        return 1
    }
}
