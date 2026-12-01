import Foundation

/// One on-demand MG ECG reading, folded from the strap's live filtered (R17) packets as they arrive.
///
/// Holds the trace and the strap's own status fields for display. It carries NO rhythm interpretation:
/// the on-strap classifier byte is deliberately not read here (docs/SCOPE.md, #752). Sample values are
/// the wire's unscaled counts; no physical unit is attached because none is established for R17.
public struct Whoop5EcgReading: Equatable, Sendable, Codable {
    /// The filtered stream's rate, per the R17 layout.
    public static let sampleRateHz = 100
    /// Cap on what one reading holds: the strap's own session limit is ten minutes.
    public static let maxSamples = sampleRateHz * 600

    public private(set) var samples: [Int16] = []
    /// Places the packet sequence was not consecutive, so the trace is discontinuous there. A count of
    /// breaks, not of lost packets: the counter's step across a loss is not established.
    public private(set) var sequenceBreaks = 0
    public private(set) var lastSequence: UInt32?
    /// The strap's current heart rate, nil until it reports a non-zero one.
    public private(set) var liveHR: Int?
    /// The strap's stored heart rate for the reading. It populates on the terminal packet only.
    public private(set) var averageHR: Int?
    public private(set) var progressPercent: Int?
    public private(set) var signalQuality = EcgSignalQuality.unknown.label
    /// Electrode contact as the strap reports it.
    public private(set) var contact = false
    public private(set) var unreadableReasons: [String] = []
    public private(set) var isComplete = false
    public private(set) var isInvalid = false

    public init() {}

    public var durationSeconds: Double { Double(samples.count) / Double(Self.sampleRateHz) }

    /// Fold one packet. A packet whose sequence is not after the last one is ignored, so a retransmit
    /// cannot double a stretch of trace.
    public mutating func append(_ p: LabradorR17) {
        // The strap repeats its terminal frame, so one from the reading before can arrive first. Taking it
        // would end this reading before it began, and its sequence number would shut out the real packets.
        if lastSequence == nil, p.isTerminal || p.isInvalid { return }
        if let last = lastSequence {
            guard p.sequence > last else { return }
            if p.sequence != last + 1 { sequenceBreaks += 1 }
        }
        lastSequence = p.sequence
        samples.append(contentsOf: p.samples.prefix(max(0, Self.maxSamples - samples.count)))
        if p.liveHR > 0 { liveHR = Int(p.liveHR) }
        if p.isTerminal, p.averageHR > 0 { averageHR = Int(p.averageHR) }
        if let pct = p.progress.percentValue { progressPercent = Int(pct) }
        signalQuality = p.signalQuality.label
        contact = p.presence
        unreadableReasons = p.unreadable.reasons
        isComplete = isComplete || p.isTerminal
        isInvalid = p.isInvalid
    }

    /// The vertical range to draw `window` in: its 2nd to 98th percentile, padded, so one settling
    /// spike does not flatten the rest of the trace. Never degenerate, so a flat signal still draws.
    public static func displayRange(_ window: ArraySlice<Int16>) -> ClosedRange<Double> {
        guard !window.isEmpty else { return -1...1 }
        let sorted = window.sorted()
        let lo = Double(sorted[Int(Double(sorted.count - 1) * 0.02)])
        let hi = Double(sorted[Int(Double(sorted.count - 1) * 0.98)])
        let pad = max(1, (hi - lo) * 0.25)
        return (lo - pad)...(hi + pad)
    }
}
