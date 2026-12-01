import XCTest
@testable import Strand

@MainActor
final class CoachBriefSlotTests: XCTestCase {

    private func slot(at hour: Int, _ minute: Int = 0,
                      times: [CoachBriefSlot: Int] = [:]) -> CoachBriefSlot? {
        CoachBriefScheduler.latestPassedSlot(nowMinutes: hour * 60 + minute) {
            times[$0] ?? $0.defaultTimeMinutes
        }
    }

    func testNoSlotHasPassedBeforeTheMorningTime() {
        XCTAssertNil(slot(at: 6, 59))
    }

    func testEachSlotStartsAtItsOwnTime() {
        XCTAssertEqual(slot(at: 7), .morning)
        XCTAssertEqual(slot(at: 12, 59), .morning)
        XCTAssertEqual(slot(at: 13), .afternoon)
        XCTAssertEqual(slot(at: 21, 29), .afternoon)
        XCTAssertEqual(slot(at: 21, 30), .evening)
        XCTAssertEqual(slot(at: 23, 59), .evening)
    }

    /// A phone that slept through the afternoon gets the evening brief at night, not a stale afternoon one.
    func testOnlyTheLatestPassedSlotIsOffered() {
        XCTAssertEqual(slot(at: 22), .evening)
    }

    /// "Before sleeping" set after midnight makes the evening slot the earliest of the day.
    func testSlotsSetOutOfOrderResolveByTimeNotByCaseOrder() {
        let times: [CoachBriefSlot: Int] = [.evening: 30]   // 00:30
        XCTAssertEqual(slot(at: 1, times: times), .evening)
        XCTAssertEqual(slot(at: 8, times: times), .morning)
        XCTAssertEqual(slot(at: 23, times: times), .afternoon)
    }

    func testEachSlotAsksForADifferentBrief() {
        let asked = Set(CoachBriefSlot.allCases.map { AICoachEngine.briefInstruction(for: $0) })
        XCTAssertEqual(asked.count, CoachBriefSlot.allCases.count)
    }

    func testPlainTextDropsTheHeadingAndTheMarkdownMarks() {
        let brief = "### **Today's Coaching Brief**\n\n**1. Readiness:** charge `67`, HRV low\n- Train *hard*"
        XCTAssertEqual(CoachBriefScheduler.plainText(brief),
                       "1. Readiness: charge 67, HRV low\n- Train hard")
        XCTAssertEqual(CoachBriefScheduler.oneLineSummary(from: brief), "1. Readiness: charge 67, HRV low")
    }

    func testPlainTextKeepsAHeadingWhenItIsAllThereIs() {
        XCTAssertEqual(CoachBriefScheduler.plainText("## Rest today"), "Rest today")
    }
}
