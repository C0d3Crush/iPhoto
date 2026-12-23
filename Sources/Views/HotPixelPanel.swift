import SwiftUI
import AppKit
import CoreGraphics

// MARK: - Phase

enum HotPixelPhase {
    case idle
    case analyzing(String, Double)
    case result(HotPixelResult, HotPixelCharts.Images)
}

// MARK: - Main Panel

struct HotPixelPanel: View {

    @EnvironmentObject var viewModel: ImageViewModel

    private var phase: HotPixelPhase { viewModel.hotPixelPhase }

    var body: some View {
        switch phase {
        case .idle:
            idleView
        case .analyzing(let status, let pct):
            analyzingView(status: status, pct: pct)
        case .result(let result, let charts):
            resultView(result, charts: charts)
        }
    }

    // MARK: Idle

    private var idleView: some View {
        VStack(spacing: 14) {
            Text("Lege Dunkelbilder (Dark Frames) in einen Ordner und wähle diesen aus. Deckel-zu, ISO wie beim Shooting, gleiche Belichtungszeit.")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)

            Button("Dunkelbilder-Ordner wählen") {
                pickFolder()
            }
            .buttonStyle(BorderedButtonStyle())
        }
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity)
    }

    // MARK: Analyzing

    private func analyzingView(status: String, pct: Double) -> some View {
        VStack(spacing: 12) {
            ProgressView(value: pct)
                .padding(.horizontal, 16)
            Text(status)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity)
    }

    // MARK: Result

    private func resultView(_ result: HotPixelResult, charts: HotPixelCharts.Images) -> some View {
        ScrollView(.vertical, showsIndicators: true) {
            VStack(spacing: 12) {
                // --- Grade Badge ---
                gradeBadge(result)

                // --- Stats ---
                statsGrid(result)

                Divider()

                chartSection(title: "Hot-Pixel-Karte") { chart(charts.map) }
                chartSection(title: "Cluster-Karte (20×20)") { chart(charts.cluster) }
                chartSection(title: "Verteilung") { chart(charts.distribution) }

                Divider()

                // --- Top-10 Table ---
                top10Table(result)

                // --- Reset ---
                Button("Neue Analyse") {
                    viewModel.hotPixelPhase = .idle
                }
                .buttonStyle(BorderedButtonStyle())
                .padding(.bottom, 12)
            }
            .padding(.horizontal, 10)
            .padding(.top, 12)
        }
    }

    // MARK: Sub-views

    private func gradeBadge(_ r: HotPixelResult) -> some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(Color(r.gradeColor))
                    .frame(width: 56, height: 56)
                Text(r.grade)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
            }
            Text(r.gradeLabel)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(Color(r.gradeColor))
            Text("\(r.hotCount) Hot Pixel")
                .font(.caption2)
                .foregroundColor(.secondary)
        }
    }

    private func statsGrid(_ r: HotPixelResult) -> some View {
        let sensorPct = r.sensorWidth > 0 && r.sensorHeight > 0
            ? Double(r.hotCount) / Double(r.sensorWidth * r.sensorHeight) * 100.0
            : 0.0
        let brightest = r.hotPixels.first?.value ?? 0

        return VStack(spacing: 4) {
            statRow("Sensor",     "\(r.sensorWidth)×\(r.sensorHeight)")
            statRow("Anteil",     String(format: "%.4f%%", sensorPct))
            statRow("Dunkel-Ø",  String(format: "%.1f ± %.1f", r.darkMean, r.darkStd))
            statRow("Schwelle",   String(format: "%.0f", r.threshold))
            statRow("Frames",     "\(r.frameCount)")
            statRow("Hellstes",   String(format: "%.0f", brightest))
        }
        .padding(.horizontal, 4)
    }

    private func statRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .font(.caption.monospacedDigit())
        }
    }

    @ViewBuilder
    private func chart(_ image: CGImage?) -> some View {
        if let image = image {
            Image(decorative: image, scale: 2)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity)
        }
    }

    @ViewBuilder
    private func chartSection<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.secondary)
            content()
        }
    }

    private func top10Table(_ r: HotPixelResult) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Top 10 Hot Pixel")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.secondary)

            VStack(spacing: 2) {
                HStack {
                    Text("#").frame(width: 22, alignment: .trailing)
                    Text("X").frame(width: 44, alignment: .trailing)
                    Text("Y").frame(width: 44, alignment: .trailing)
                    Spacer()
                    Text("Wert").frame(width: 60, alignment: .trailing)
                }
                .font(.caption2)
                .foregroundColor(.secondary)

                ForEach(Array(r.hotPixels.prefix(10).enumerated()), id: \.offset) { idx, hp in
                    HStack {
                        Text("\(idx + 1)").frame(width: 22, alignment: .trailing)
                        Text("\(hp.x)").frame(width: 44, alignment: .trailing)
                        Text("\(hp.y)").frame(width: 44, alignment: .trailing)
                        Spacer()
                        Text(String(format: "%.0f", hp.value)).frame(width: 60, alignment: .trailing)
                    }
                    .font(.caption2.monospacedDigit())
                }
            }
        }
    }

    // MARK: - Folder picker

    private func pickFolder() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.title = "Dunkelbilder-Ordner wählen"
        panel.prompt = "Analysieren"

        guard panel.runModal() == .OK, let folder = panel.url else { return }

        let supportedExts: Set<String> = [
            "raf","cr2","cr3","nef","arw","dng","orf","rw2","nrw","pef","srw","erf","kdc","dcr",
            "raw","rwl","mrw","3fr","mef","iiq","x3f","srf","sr2","jpg","jpeg","tiff","tif","png","heic","heif"
        ]

        let fm = FileManager.default
        let contents = (try? fm.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
        let urls = contents.filter { supportedExts.contains($0.pathExtension.lowercased()) }.sorted { $0.lastPathComponent < $1.lastPathComponent }

        guard !urls.isEmpty else {
            viewModel.hotPixelPhase = .analyzing("Keine Bilddateien gefunden.", 0)
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                self.viewModel.hotPixelPhase = .idle
            }
            return
        }

        viewModel.hotPixelPhase = .analyzing("Starte …", 0.0)

        DispatchQueue.global(qos: .userInitiated).async {
            // HotPixelAnalyzer.analyze already dispatches progress to main — no inner async needed.
            let result = HotPixelAnalyzer.analyze(urls: urls) { status, pct in
                self.viewModel.hotPixelPhase = .analyzing(status, pct)
            }
            let charts = result.map { HotPixelCharts.render($0) }
            DispatchQueue.main.async {
                if let r = result, let charts = charts {
                    self.viewModel.hotPixelPhase = .result(r, charts)
                } else {
                    self.viewModel.hotPixelPhase = .analyzing("Keine Bilder dekodierbar.", 0)
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                        self.viewModel.hotPixelPhase = .idle
                    }
                }
            }
        }
    }
}
