import XCTest
import PhotoCore
@testable import Verabredet

/// Neue Gestaltung (`LookVariant.bold`): der Schalter, „Noch nicht bestätigt“ und das abgesagte Treffen.
final class LookVariantTests: XCTestCase {
    func testNewLookOnlyInTestBuilds() {
        XCTAssertTrue(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: true))
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "receipt", debug: false, enabled: true), "App Store")
        XCTAssertFalse(LookVariant.isTestBuild(receiptName: "sandboxReceipt", debug: false, enabled: false), "zweite Sperre")
        XCTAssertEqual(LookVariant.shown("bold", testBuild: true), .bold)
        XCTAssertEqual(LookVariant.shown("bold", testBuild: false), .classic)
        XCTAssertEqual(LookVariant.shown("quatsch", testBuild: true), .classic)
    }

    // MARK: Nicht bestätigt

    private func output(usable: Bool = true, matches: [String] = ["same_person"], filter: Bool = false, light: Bool = true,
                        tip: String = "", note: String = "") -> CheckOutput {
        let compared = matches.enumerated().map { CheckOutput.Compared(photo: $0.offset + 1, match: $0.element, reason: "Grund \($0.offset + 1)") }
        return CheckOutput(mode: "verify", usable: usable,
                           verification: .init(status: "not_confirmed", confidence: .low, compared: compared, strongFilter: filter,
                                               lightOk: light, retakeTip: tip),
                           photoAdvice: [], note: note)
    }

    func testTheCauseComesFromTheResult() {
        XCTAssertEqual(NotConfirmed.cause(of: output(filter: true, light: false)), .filter)
        XCTAssertEqual(NotConfirmed.cause(of: output(light: false)), .light)
        XCTAssertEqual(NotConfirmed.cause(of: output(matches: ["same_person", "different_person"])), .different([2]))
        XCTAssertEqual(NotConfirmed.cause(of: output(matches: ["not_compared"])), .unclear)
        for cause in [NotConfirmed.Cause.unusable("x"), .filter, .light, .different([1]), .unclear] {
            XCTAssertEqual(Set(NotConfirmed.steps(cause)), ["verify.tip1", "verify.tip2", "verify.tip3"])
        }
    }

    /// Der Hinweis der Foto-KI (z. B. „erst ab 18“) steht immer da: als Ursache oder darunter, nie doppelt.
    func testTheNoteIsNeverLost() {
        let adult = output(usable: false, filter: true, note: "Erst ab 18.")
        XCTAssertEqual(NotConfirmed.cause(of: adult), .unusable("Erst ab 18."))
        XCTAssertFalse(NotConfirmed.remarks(of: adult, unsent: []).contains("Erst ab 18."))
        let dark = output(light: false, tip: "Näher ran.", note: "Es war dunkel.")
        let remarks = NotConfirmed.remarks(of: dark, unsent: [4])
        XCTAssertTrue(remarks.contains("Es war dunkel.") && remarks.contains("Näher ran."))
        XCTAssertTrue(remarks.contains(T("verified.uncompared", "4")))
        XCTAssertFalse(remarks.contains { $0.contains("Grund 1") }, "passende Fotos brauchen keine Begründung")
    }

    func testAPhotoWithoutAnAnswerIsUnclear() {
        let result = output(matches: ["same_person", "different_person"])
        XCTAssertEqual(NotConfirmed.match(photo: 1, in: result), .same)
        XCTAssertEqual(NotConfirmed.match(photo: 2, in: result), .different)
        XCTAssertEqual(NotConfirmed.match(photo: 3, in: result), .unclear)
    }

    // MARK: Abgesagt

    func testTheCancelledMeetingSaysSoFirst() throws {
        XCTAssertEqual(MeetingText.cancelledTitle(name: "Mara"), T("meeting.off.title", "Mara"))
        XCTAssertEqual(MeetingText.cancelledTitle(name: nil), T("meeting.off.title.short"))
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try XCTUnwrap(TimeZone(identifier: "Europe/Vienna"))
        let start = try XCTUnwrap(calendar.date(from: DateComponents(year: 2027, month: 1, day: 30, hour: 11)))
        let meeting = Meeting(id: UUID(), planID: UUID(), partnerID: SampleContent.mara, start: start, status: .cancelled, cancelledAt: start,
                              extensionByMe: false, extensionByPartner: false, messages: [])
        let now = start.addingTimeInterval(-2 * 86_400)
        XCTAssertFalse(ChatRule.isOpen(meeting, now: now))
        let was = MeetingText.was(meeting, what: "Flohmarkt, danach Melange", now: now, calendar: calendar)
        XCTAssertTrue(was.contains("11:00") && was.hasSuffix(", Flohmarkt"), was)
        XCTAssertFalse(MeetingText.was(meeting, what: nil, now: now, calendar: calendar).contains(","))
        XCTAssertEqual(Companion.cancelText(meeting: meeting, plan: nil, partner: nil), T("share.cancelled.short", start.at(.current).shortDayTime))
    }
}
