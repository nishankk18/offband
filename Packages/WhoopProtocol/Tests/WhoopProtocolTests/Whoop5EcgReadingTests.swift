import XCTest
@testable import WhoopProtocol

final class Whoop5EcgReadingTests: XCTestCase {

    private func packet(seq: UInt32, samples: [Int16], progress: UInt8 = 10, classifierState: UInt8 = 1,
                        flags: UInt8 = 0x08, averageHR: UInt8 = 0, liveHR: UInt8 = 62) -> LabradorR17 {
        LabradorR17(packetType: 43, headerSecondary: 0, sequence: seq, strapSeconds: 0, subseconds: 0,
                    signalQuality: .high, signalQualityRaw: 3, flags: EcgLabradorFlags(raw: flags),
                    arrhythmiaCheckResult: nil, arrhythmiaCheckResultRaw: 0,
                    classifierState: classifierState, progress: EcgHeartKeyProgress(raw: progress),
                    unreadable: EcgUnreadableMask(raw: 0), averageHR: averageHR, liveHR: liveHR,
                    variabilityRaw: nil, reserved: 0, sampleCount: UInt16(samples.count),
                    samples: samples, tail: [])
    }

    func testConsecutivePacketsAppendAndATerminalPacketCompletesTheReading() {
        var r = Whoop5EcgReading()
        r.append(packet(seq: 1, samples: [1, 2, 3]))
        r.append(packet(seq: 2, samples: [4, 5], progress: 100, averageHR: 60))
        XCTAssertEqual(r.samples, [1, 2, 3, 4, 5])
        XCTAssertEqual(r.sequenceBreaks, 0)
        XCTAssertTrue(r.isComplete)
        XCTAssertTrue(r.contact)
        XCTAssertEqual(r.liveHR, 62)
        XCTAssertEqual(r.averageHR, 60)
        XCTAssertEqual(r.progressPercent, 100)
        XCTAssertEqual(r.signalQuality, "high")
    }

    /// The strap repeats its terminal frame. One left over from the reading before must not end the next.
    func testATerminalOrInvalidPacketBeforeAnyLivePacketIsIgnored() {
        var r = Whoop5EcgReading()
        r.append(packet(seq: 900, samples: [7], progress: 100, averageHR: 60))
        r.append(packet(seq: 901, samples: [7], progress: 255))
        XCTAssertFalse(r.isComplete)
        XCTAssertFalse(r.isInvalid)
        XCTAssertTrue(r.samples.isEmpty)
        // A counter that restarts for the new reading is still taken.
        r.append(packet(seq: 1, samples: [1, 2]))
        r.append(packet(seq: 2, samples: [3], progress: 100, averageHR: 58))
        XCTAssertEqual(r.samples, [1, 2, 3])
        XCTAssertTrue(r.isComplete)
        XCTAssertEqual(r.averageHR, 58)
    }

    func testARetransmitIsIgnoredAndASkipIsCountedAsOneBreak() {
        var r = Whoop5EcgReading()
        r.append(packet(seq: 5, samples: [1]))
        r.append(packet(seq: 5, samples: [9]))      // retransmit
        r.append(packet(seq: 4, samples: [9]))      // stale
        r.append(packet(seq: 8, samples: [2]))      // skipped 6 and 7
        XCTAssertEqual(r.samples, [1, 2])
        XCTAssertEqual(r.sequenceBreaks, 1)
    }

    func testAverageHeartRateIsOnlyTakenFromATerminalPacket() {
        var r = Whoop5EcgReading()
        r.append(packet(seq: 1, samples: [0], averageHR: 71))
        XCTAssertNil(r.averageHR)
    }

    func testLostContactAndTheInvalidSentinelAreReported() {
        var r = Whoop5EcgReading()
        r.append(packet(seq: 1, samples: [0], liveHR: 0))
        r.append(packet(seq: 2, samples: [0], progress: 255, flags: 0x00, liveHR: 0))
        XCTAssertFalse(r.contact)
        XCTAssertTrue(r.isInvalid)
        XCTAssertNil(r.liveHR)
    }

    func testTheReadingIsCappedAtTheSessionLimit() {
        var r = Whoop5EcgReading()
        r.append(packet(seq: 1, samples: [Int16](repeating: 1, count: Whoop5EcgReading.maxSamples - 1)))
        r.append(packet(seq: 2, samples: [2, 2, 2]))
        XCTAssertEqual(r.samples.count, Whoop5EcgReading.maxSamples)
    }

    func testDisplayRangeIgnoresOneSpikeAndNeverCollapses() {
        var window = [Int16](repeating: 0, count: 200)
        for i in stride(from: 0, to: 200, by: 2) { window[i] = 100 }
        window[7] = 30_000
        let range = Whoop5EcgReading.displayRange(window[...])
        XCTAssertLessThan(range.upperBound, 1_000)
        XCTAssertLessThan(range.lowerBound, 0)

        let flat = Whoop5EcgReading.displayRange([Int16](repeating: 5, count: 50)[...])
        XCTAssertGreaterThan(flat.upperBound - flat.lowerBound, 1)
        XCTAssertEqual(Whoop5EcgReading.displayRange([]), -1...1)
    }

    func testAReadingSurvivesASaveAndLoad() throws {
        var r = Whoop5EcgReading()
        r.append(packet(seq: 1, samples: [3, -4]))
        r.append(packet(seq: 2, samples: [5], progress: 100, averageHR: 58))
        XCTAssertTrue(r.isComplete)
        let back = try JSONDecoder().decode(Whoop5EcgReading.self, from: JSONEncoder().encode(r))
        XCTAssertEqual(back, r)
    }
}
