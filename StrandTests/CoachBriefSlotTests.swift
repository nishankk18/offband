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

    /// The brief request states today's figures outright, so a small model does not quote a workout's
    /// effort or an average as the day's, and names what is missing instead of leaving a dash.
    func testTodayFiguresNoteStatesWhatExistsAndNamesWhatIsMissing() {
        let full = AICoachEngine.todayFiguresNote(charge: 57.8, effort: 59.94, sleepMin: 409, hrv: 111.2)
        XCTAssertTrue(full.contains("charge 58, effort 59.9, sleep 6.8h, HRV 111 ms"), full)
        XCTAssertFalse(full.contains("Not measured"), full)

        let partial = AICoachEngine.todayFiguresNote(charge: nil, effort: 12, sleepMin: nil, hrv: nil)
        XCTAssertTrue(partial.contains("Today's figures are: effort 12.0."), partial)
        XCTAssertTrue(partial.contains("Not measured yet today: charge, rest, HRV."), partial)

        let none = AICoachEngine.todayFiguresNote(charge: nil, effort: nil, sleepMin: nil, hrv: nil)
        XCTAssertFalse(none.contains("Today's figures"), none)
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
