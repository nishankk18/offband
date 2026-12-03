import SwiftUI
import StrandDesign
import WhoopProtocol

// MARK: - ECG reading (WHOOP MG)
//
// An on-demand ECG reading: starts the strap's ECG subsystem through the EXISTING gated commands
// (`AppModel.ecgStartCapture` / `ecgStopCapture`, MG-only, opt-in, bonded link), draws the filtered
// trace as it streams, and keeps finished readings as files in the app's Documents folder.
//
// It shows the signal and the strap's own heart rate. It reads no rhythm classification and makes no
// statement about the wearer's heart (docs/SCOPE.md, #752). The flow has not been validated on
// hardware by this project; the screen says so.

/// Finished readings, one JSON file each in `Documents/ECG`, so they show in the Files app, travel
/// with an iPhone backup, and can be shared without an export step.
enum EcgReadingStore {
    struct Saved: Codable, Equatable {
        let takenAt: Date
        let sampleRateHz: Int
        let reading: Whoop5EcgReading
    }

    static var directory: URL? {
        guard let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else { return nil }
        let dir = docs.appendingPathComponent("ECG", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    /// Newest first. File names sort by time because they start with an ISO 8601 stamp.
    static func list(in dir: URL? = directory) -> [URL] {
        guard let dir,
              let urls = try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil)
        else { return [] }
        return urls.filter { $0.pathExtension == "json" }
            .sorted { $0.lastPathComponent > $1.lastPathComponent }
    }

    static func save(_ reading: Whoop5EcgReading, takenAt: Date, in dir: URL? = directory) throws {
        guard let dir else { throw CocoaError(.fileNoSuchFile) }
        let stamp = ISO8601DateFormatter().string(from: takenAt).replacingOccurrences(of: ":", with: "-")
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(Saved(takenAt: takenAt, sampleRateHz: Whoop5EcgReading.sampleRateHz,
                                            reading: reading))
        try data.write(to: dir.appendingPathComponent("\(stamp) ecg.json"), options: .atomic)
    }

    /// When a saved reading was taken, from its file name, so the list need not open every file.
    static func takenAt(_ url: URL) -> Date? {
        let stamp = url.deletingPathExtension().lastPathComponent.replacingOccurrences(of: " ecg", with: "")
        let parser = DateFormatter()
        parser.locale = Locale(identifier: "en_US_POSIX")
        parser.timeZone = TimeZone(identifier: "UTC")
        parser.dateFormat = "yyyy-MM-dd'T'HH-mm-ss'Z'"
        return parser.date(from: stamp)
    }

    static func load(_ url: URL) -> Saved? {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return (try? Data(contentsOf: url)).flatMap { try? decoder.decode(Saved.self, from: $0) }
    }
}

struct EcgReadingView: View {
    @EnvironmentObject private var model: AppModel
    @EnvironmentObject private var live: LiveState
    @AppStorage(PuffinExperiment.ecgKey) private var ecgEnabled = false
    var onClose: (() -> Void)? = nil

    @State private var reading = Whoop5EcgReading()
    @State private var running = false
    @State private var startedAt: Date?
    /// The reading on screen came from a saved file, so it offers no Save.
    @State private var showingSaved: Date?
    @State private var saved = EcgReadingStore.list()
    @State private var pendingWrist: Whoop5Ecg.WristSelection?
    @State private var saveError: String?
    /// The Bluetooth layer's own account of a capture that produced no trace: what the strap answered.
    @State private var strapReport: String?
    @State private var confirmingEnable = false
    /// A finished reading that is neither saved nor discarded. Nothing may replace it until one is chosen.
    private var hasUnsaved: Bool { !running && !reading.samples.isEmpty && showingSaved == nil }

    /// The capture window the BLE layer listens for, plus its terminal grace. Past it no packet reaches
    /// this screen, so a reading still open then is ended rather than left spinning.
    private static let giveUpSeconds = Double(Whoop5EcgProbe.Window.capture + Whoop5EcgProbe.Window.terminalGrace)
    /// Points per second of trace: a finished reading scrolls sideways at this scale.
    private static let pointsPerSecond: CGFloat = 100

    /// Why a reading cannot start, or nil when it can. One resolver for the button and the hint.
    private var blocker: LocalizedStringKey? {
        if !live.connected { return "Connect your WHOOP MG first." }
        if !model.isWhoop5MG { return "This needs a WHOOP MG. The connected strap has not identified itself as one." }
        if !live.encryptedBond { return "The strap is on the live-heart-rate link only. ECG needs the full bonded connection." }
        if !ecgEnabled { return "Turn on ECG commands below to start." }
        // Starting a capture stops a history sync in flight, with nothing on screen to say so.
        if live.backfilling { return "The strap is syncing its history. Wait for that to finish." }
        if hasUnsaved { return "Save or discard this reading first." }
        return nil
    }

    var body: some View {
        ScreenScaffold(title: "ECG", subtitle: "A short reading from the MG's clasp contacts",
                       trailing: { closeButton }) {
            traceCard
            if running || !reading.samples.isEmpty { statusCard }
            if let strapReport, reading.samples.isEmpty, !running {
                NoopCard {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("No trace arrived. This is what the strap answered:")
                            .font(StrandFont.caption).foregroundStyle(StrandPalette.textSecondary)
                        Text(verbatim: strapReport)
                            .font(.system(.caption, design: .monospaced))
                            .foregroundStyle(StrandPalette.textPrimary)
                            .textSelection(.enabled)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            controls
            setupCard
            if !saved.isEmpty { savedCard }
            noticeCard
        }
        .onReceive(live.ecgPackets) { packet in
            guard running else { return }
            reading.append(packet)
            if reading.isComplete || reading.isInvalid { stop() }
        }
        // The capture also raises the Devices probe report; this screen is the report here.
        .onChangeCompat(of: live.ecgProbe) { text in
            guard let text else { return }
            model.clearEcgProbe()
            // The report arrives when the listen window closes. With no trace by then, it is the only
            // account of why, so it is shown rather than leaving "Waiting for the strap" until the give-up.
            if running, reading.samples.isEmpty, text != BLEManager.ecgProbeWaiting {
                stop()
                strapReport = text
            }
        }
        .onChangeCompat(of: live.connected) { connected in
            if !connected && running { stop() }
        }
        .onChangeCompat(of: ecgEnabled) { on in
            if !on && running { stop() }
        }
        .task(id: startedAt) {
            guard startedAt != nil else { return }
            try? await Task.sleep(nanoseconds: UInt64(Self.giveUpSeconds * 1_000_000_000))
            if !Task.isCancelled && running { stop() }
        }
        .onDisappear { if running { stop() } }
        .confirmationDialog("Turn on ECG commands?", isPresented: $confirmingEnable, titleVisibility: .visible) {
            Button("Turn on") { ecgEnabled = true }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Offband will send the strap its ECG start and stop commands when you tap Start reading or Stop. This is experimental and has not been checked on hardware by this project.")
        }
        .confirmationDialog("Write this wrist to the strap?", isPresented: Binding(
            get: { pendingWrist != nil }, set: { if !$0 { pendingWrist = nil } }), titleVisibility: .visible) {
            Button("Write to strap") {
                if let wrist = pendingWrist { model.ecgSelectWrist(wrist) }
                pendingWrist = nil
            }
            Button("Cancel", role: .cancel) { pendingWrist = nil }
        } message: {
            Text("This setting is stored on the strap and stays there after you disconnect, until you change it again.")
        }
    }

    @ViewBuilder private var closeButton: some View {
        if let onClose {
            Button(action: onClose) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 18))
                    .foregroundStyle(StrandPalette.textTertiary)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Close ECG")
        }
    }

    // MARK: Trace

    private var traceCard: some View {
        NoopCard(padding: 0) {
            Group {
                if reading.samples.isEmpty {
                    Text(running ? "Waiting for the strap…" : "No reading yet")
                        .font(StrandFont.subhead)
                        .foregroundStyle(StrandPalette.textTertiary)
                        .frame(maxWidth: .infinity)
                } else if running {
                    // Live: the last six seconds, so the newest beat is always at the trailing edge.
                    EcgTrace(samples: reading.samples.suffix(Whoop5EcgReading.sampleRateHz * 6))
                } else {
                    ScrollView(.horizontal) {
                        EcgTrace(samples: reading.samples[...])
                            .frame(width: max(1, CGFloat(reading.durationSeconds) * Self.pointsPerSecond))
                    }
                }
            }
            .frame(height: 180)
        }
        .accessibilityLabel(Text("ECG trace"))
        .accessibilityValue(Text(reading.samples.isEmpty
                                 ? "No reading yet"
                                 : "\(Int(reading.durationSeconds.rounded())) seconds recorded"))
    }

    private var statusCard: some View {
        NoopCard {
            HStack(alignment: .top, spacing: NoopMetrics.space4) {
                stat("Contact", reading.contact ? "On" : "Off")
                stat("Signal", LocalizedStringKey(reading.signalQuality.capitalized))
                stat("Heart rate", reading.liveHR.map { "\($0) bpm" } ?? "–")
                stat("Progress", reading.progressPercent.map { "\($0)%" } ?? "–")
            }
            if !running {
                VStack(alignment: .leading, spacing: 4) {
                    Text(summaryLine)
                        .font(StrandFont.subhead)
                        .foregroundStyle(StrandPalette.textSecondary)
                    if !reading.unreadableReasons.isEmpty {
                        Text("The strap marked this reading: \(reading.unreadableReasons.joined(separator: ", ").replacingOccurrences(of: "_", with: " ")).")
                            .font(StrandFont.caption)
                            .foregroundStyle(StrandPalette.statusWarning)
                    }
                }
                .padding(.top, NoopMetrics.space3)
            }
        }
    }

    private var summaryLine: String {
        var parts = ["\(Int(reading.durationSeconds.rounded())) s recorded"]
        if let hr = reading.averageHR { parts.append("strap average \(hr) bpm") }
        if reading.sequenceBreaks > 0 { parts.append("\(reading.sequenceBreaks) break(s) in the trace") }
        if !reading.isComplete { parts.append("ended before the strap finished") }
        return parts.joined(separator: " · ")
    }

    private func stat(_ label: LocalizedStringKey, _ value: LocalizedStringKey) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).font(StrandFont.caption).foregroundStyle(StrandPalette.textSecondary)
            Text(value).font(StrandFont.headline).foregroundStyle(StrandPalette.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Controls

    private var controls: some View {
        VStack(alignment: .leading, spacing: NoopMetrics.space3) {
            if running {
                NoopButton("Stop", systemImage: "stop.fill", kind: .secondary, fullWidth: true) { stop() }
            } else {
                NoopButton("Start reading", systemImage: "waveform.path.ecg", fullWidth: true) { start() }
                    .disabled(blocker != nil)
                if let blocker {
                    Text(blocker).font(StrandFont.caption).foregroundStyle(StrandPalette.textSecondary)
                } else {
                    Text("Rest your arm on a table. Tap Start, then straight away touch the two contacts on the clasp with the thumb and index finger of your other hand. Hold still until Progress reaches 100%, about 40 seconds.")
                        .font(StrandFont.caption)
                        .foregroundStyle(StrandPalette.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            if !running, !reading.samples.isEmpty, showingSaved == nil {
                HStack(spacing: NoopMetrics.space3) {
                    NoopButton("Save", systemImage: "square.and.arrow.down", kind: .secondary, fullWidth: true) { save() }
                    NoopButton("Discard", systemImage: "trash", kind: .secondary, fullWidth: true) {
                        reading = Whoop5EcgReading()
                    }
                }
            }
            if let saveError {
                Text(saveError).font(StrandFont.caption).foregroundStyle(StrandPalette.statusWarning)
            }
        }
    }

    private var setupCard: some View {
        NoopCard {
            VStack(alignment: .leading, spacing: NoopMetrics.space3) {
                Toggle(isOn: Binding(get: { ecgEnabled },
                                     set: { if $0 { confirmingEnable = true } else { ecgEnabled = false } })) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("ECG commands").font(StrandFont.body).foregroundStyle(StrandPalette.textPrimary)
                        Text("Lets Offband send the strap its ECG start and stop commands. Experimental.")
                            .font(StrandFont.caption).foregroundStyle(StrandPalette.textSecondary)
                    }
                }
                .tint(StrandPalette.accent)
                if blocker == nil && !running {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("If the strap refuses to start, set the wrist it is worn on.")
                            .font(StrandFont.caption).foregroundStyle(StrandPalette.textSecondary)
                        HStack(spacing: NoopMetrics.space3) {
                            NoopButton("Left wrist", kind: .secondary, fullWidth: true) { pendingWrist = .left }
                            NoopButton("Right wrist", kind: .secondary, fullWidth: true) { pendingWrist = .right }
                        }
                    }
                }
            }
        }
    }

    private var savedCard: some View {
        NoopCard(padding: 0) {
            VStack(spacing: 0) {
                ForEach(saved, id: \.self) { url in
                    HStack(spacing: NoopMetrics.space3) {
                        Button { open(url) } label: {
                            Text(verbatim: EcgReadingStore.takenAt(url)?.formatted(date: .abbreviated, time: .shortened)
                                 ?? url.deletingPathExtension().lastPathComponent)
                                .font(StrandFont.body)
                                .foregroundStyle(StrandPalette.textPrimary)
                                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .disabled(running || hasUnsaved)
                        ShareLink(item: url) {
                            Image(systemName: "square.and.arrow.up").frame(width: 44, height: 44)
                        }
                        .accessibilityLabel("Share reading")
                        Button(role: .destructive) {
                            do { try FileManager.default.removeItem(at: url) }
                            catch { saveError = "Could not delete the reading: \(error.localizedDescription)" }
                            saved = EcgReadingStore.list()
                        } label: {
                            Image(systemName: "trash").frame(width: 44, height: 44)
                        }
                        .accessibilityLabel("Delete reading")
                    }
                    .foregroundStyle(StrandPalette.textSecondary)
                    .padding(.leading, NoopMetrics.cardPadding)
                }
            }
        }
    }

    private var noticeCard: some View {
        Text("Experimental, and not a medical device. This shows the strap's electrical trace and its own heart-rate figure only. It does not check your heart rhythm and cannot detect or rule out any condition. Offband has not validated this flow on hardware; the trace is in the strap's unscaled units.")
            .font(StrandFont.caption)
            .foregroundStyle(StrandPalette.textTertiary)
            .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Actions

    private func start() {
        guard blocker == nil else { return }
        reading = Whoop5EcgReading()
        showingSaved = nil
        saveError = nil
        strapReport = nil
        running = true
        startedAt = Date()
        ScreenIdle.keepAwake(true)
        model.ecgStartCapture()
    }

    private func stop() {
        running = false
        ScreenIdle.keepAwake(false)
        model.ecgStopCapture(reportsResult: false)
        model.clearEcgProbe()
    }

    private func save() {
        do {
            try EcgReadingStore.save(reading, takenAt: startedAt ?? Date())
            saved = EcgReadingStore.list()
            showingSaved = startedAt ?? Date()
            saveError = nil
        } catch {
            saveError = "Could not save the reading: \(error.localizedDescription)"
        }
    }

    private func open(_ url: URL) {
        guard !running, !hasUnsaved else { return }
        guard let file = EcgReadingStore.load(url) else {
            saveError = "Could not open that reading. The file may be damaged."
            return
        }
        saveError = nil
        reading = file.reading
        showingSaved = file.takenAt
    }
}

/// The trace itself: one polyline through the samples, scaled to the range that fits them.
private struct EcgTrace: View {
    let samples: ArraySlice<Int16>

    var body: some View {
        Canvas { context, size in
            guard samples.count > 1 else { return }
            let range = Whoop5EcgReading.displayRange(samples)
            let span = range.upperBound - range.lowerBound
            let dx = size.width / CGFloat(samples.count - 1)
            var path = Path()
            for (i, sample) in samples.enumerated() {
                let unit = min(1, max(0, (Double(sample) - range.lowerBound) / span))
                let point = CGPoint(x: CGFloat(i) * dx, y: size.height * CGFloat(1 - unit))
                if i == 0 { path.move(to: point) } else { path.addLine(to: point) }
            }
            context.stroke(path, with: .color(StrandPalette.textPrimary),
                           style: StrokeStyle(lineWidth: 1.5, lineCap: .round, lineJoin: .round))
        }
        .padding(.vertical, NoopMetrics.space3)
    }
}
