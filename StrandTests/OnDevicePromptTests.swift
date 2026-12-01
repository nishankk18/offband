import XCTest
@testable import Strand

/// Pins how a chat is cut down to fit the on-device model's small window. Pure logic, no model.
final class OnDevicePromptTests: XCTestCase {

    func testAShortChatPassesThroughUntouched() {
        let fitted = OnDevicePrompt.fit(system: "Be brief.",
                                        messages: [(.user, "DATA\n\n---\n\nQuestion: How did I sleep?")],
                                        budget: 9000)
        XCTAssertEqual(fitted.instructions, "Be brief.")
        XCTAssertEqual(fitted.prompt, "DATA\n\n---\n\nQuestion: How did I sleep?")
    }

    func testAnOversizedFirstTurnKeepsItsDataHeadAndItsQuestionTail() {
        let turn = "SUMMARY-START " + String(repeating: "x", count: 20_000) + " Question: How did I sleep?"
        let fitted = OnDevicePrompt.fit(system: String(repeating: "s", count: 5_000),
                                        messages: [(.user, turn)], budget: 3000)
        XCTAssertLessThanOrEqual(fitted.instructions.count + fitted.prompt.count, 3000)
        XCTAssertTrue(fitted.prompt.hasPrefix("SUMMARY-START"))
        XCTAssertTrue(fitted.prompt.hasSuffix("Question: How did I sleep?"))
    }

    func testALongChatKeepsTheFirstTurnAndTheNewestOnesAndDropsTheMiddle() {
        var messages: [(role: ChatMessage.Role, content: String)] = [(.user, "FIRST with the data summary")]
        for i in 1...30 {
            messages.append((i.isMultiple(of: 2) ? .user : .assistant,
                             "turn-\(i) " + String(repeating: "y", count: 200)))
        }
        messages.append((.user, "NEWEST question"))
        let fitted = OnDevicePrompt.fit(system: "Be brief.", messages: messages, budget: 2000)

        XCTAssertLessThanOrEqual(fitted.instructions.count + fitted.prompt.count, 2000)
        XCTAssertEqual(fitted.prompt, "NEWEST question")
        XCTAssertTrue(fitted.instructions.contains("User: FIRST with the data summary"))
        XCTAssertTrue(fitted.instructions.contains("turn-30 "))
        XCTAssertFalse(fitted.instructions.contains("turn-1 "))
        // Kept turns stay in the order they were said.
        let first = try! XCTUnwrap(fitted.instructions.range(of: "FIRST"))
        let newest = try! XCTUnwrap(fitted.instructions.range(of: "turn-30 "))
        XCTAssertLessThan(first.lowerBound, newest.lowerBound)
    }

    func testTheBudgetLeavesRoomForTheReply() {
        XCTAssertEqual(OnDevicePrompt.characterBudget(contextTokens: 4096), (4096 - 900) * 3)
        XCTAssertEqual(OnDevicePrompt.characterBudget(contextTokens: 0), 1500)
    }
}
