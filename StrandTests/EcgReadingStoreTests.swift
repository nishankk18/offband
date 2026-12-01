import XCTest
import WhoopProtocol
@testable import Strand

/// A saved ECG reading is the only copy of it: the strap keeps none NOOP can fetch again. So what is
/// written must read back the same, and the list must put the newest first.
final class EcgReadingStoreTests: XCTestCase {

    private var dir: URL!

    override func setUpWithError() throws {
        dir = FileManager.default.temporaryDirectory
            .appendingPathComponent("ecg-tests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try? FileManager.default.removeItem(at: dir)
    }

    private func packet(_ seq: UInt32, _ samples: [Int16], progress: UInt8) -> LabradorR17 {
        LabradorR17(packetType: 43, headerSecondary: 0, sequence: seq, strapSeconds: 0, subseconds: 0,
                    signalQuality: .high, signalQualityRaw: 3, flags: EcgLabradorFlags(raw: 0x08),
                    arrhythmiaCheckResult: nil, arrhythmiaCheckResultRaw: 0, classifierState: 1,
                    progress: EcgHeartKeyProgress(raw: progress),
                    unreadable: EcgUnreadableMask(raw: 0), averageHR: 61, liveHR: 63,
                    variabilityRaw: nil, reserved: 0, sampleCount: UInt16(samples.count),
                    samples: samples, tail: [])
    }

    /// A finished reading: live packets, then the strap's terminal one.
    private func reading(samples: [Int16]) -> Whoop5EcgReading {
        var r = Whoop5EcgReading()
        r.append(packet(1, samples, progress: 50))
        r.append(packet(2, [], progress: 100))
        return r
    }

    func testASavedReadingReadsBackTheSame() throws {
        let taken = Date(timeIntervalSince1970: 1_800_000_000)
        let original = reading(samples: [-120, 0, 340, Int16.max, Int16.min])
        try EcgReadingStore.save(original, takenAt: taken, in: dir)

        let urls = EcgReadingStore.list(in: dir)
        XCTAssertEqual(urls.count, 1)
        let saved = try XCTUnwrap(EcgReadingStore.load(try XCTUnwrap(urls.first)))
        XCTAssertEqual(saved.reading, original)
        XCTAssertTrue(saved.reading.isComplete)
        XCTAssertEqual(saved.reading.averageHR, 61)
        // The list titles a row from the file name alone, and must name the same moment.
        XCTAssertEqual(EcgReadingStore.takenAt(try XCTUnwrap(urls.first)), taken)
        XCTAssertEqual(saved.takenAt, taken)
        XCTAssertEqual(saved.sampleRateHz, Whoop5EcgReading.sampleRateHz)
    }

    func testTheListIsNewestFirstAndSkipsOtherFiles() throws {
        let base = Date(timeIntervalSince1970: 1_800_000_000)
        // Saved out of order, and across a day boundary, so the order cannot come from the write order.
        for offset in [3600.0, 0, 90_000] {
            try EcgReadingStore.save(reading(samples: [1]), takenAt: base.addingTimeInterval(offset), in: dir)
        }
        try Data("not a reading".utf8).write(to: dir.appendingPathComponent("notes.txt"))

        let taken = EcgReadingStore.list(in: dir).compactMap { EcgReadingStore.load($0)?.takenAt }
        XCTAssertEqual(taken, [90_000, 3600, 0].map { base.addingTimeInterval($0) })
    }

    func testADamagedFileLoadsAsNothingRatherThanCrashing() throws {
        let url = dir.appendingPathComponent("2027-01-15T10-00-00Z ecg.json")
        try Data("{ \"takenAt\": ".utf8).write(to: url)
        XCTAssertEqual(EcgReadingStore.list(in: dir).map(\.lastPathComponent), [url.lastPathComponent])
        XCTAssertNil(EcgReadingStore.load(url))
    }
}
