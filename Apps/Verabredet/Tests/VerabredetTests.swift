import XCTest
import PhotoCore
@testable import Verabredet

/// Fester Kalender und feste Zeitpunkte, damit die Tests überall gleich laufen.
private enum Fixed {
    static var calendar: Calendar {
        var cal = Calendar(identifier: .gregorian)
        cal.firstWeekday = 2
        cal.minimumDaysInFirstWeek = 4
        cal.timeZone = TimeZone(identifier: "Europe/Vienna")!
        return cal
    }

    static func date(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 12, _ min: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: y, month: m, day: d, hour: h, minute: min))!
    }
}

final class QuotaTests: XCTestCase {
    func testWeekRunsMondayToMonday() {
        // Mittwoch, 16.12.2026
        let week = Quota.week(containing: Fixed.date(2026, 12, 16), calendar: Fixed.calendar)
        XCTAssertEqual(week.start, Fixed.date(2026, 12, 14, 0))
        XCTAssertEqual(week.end, Fixed.date(2026, 12, 21, 0))
    }

    func testFreeApplicationsPerWeek() {
        let now = Fixed.date(2026, 12, 16)
        let cal = Fixed.calendar
        XCTAssertEqual(Quota.applicationsLeft(sent: [], now: now, plus: false, calendar: cal), 2)
        XCTAssertEqual(Quota.applicationsLeft(sent: [Fixed.date(2026, 12, 14, 9)], now: now, plus: false, calendar: cal), 1)
        XCTAssertEqual(Quota.applicationsLeft(sent: [Fixed.date(2026, 12, 14, 9), Fixed.date(2026, 12, 15, 9)],
                                              now: now, plus: false, calendar: cal), 0)
        // Bewerbung aus der Vorwoche (Sonntag) zählt nicht.
        XCTAssertEqual(Quota.applicationsLeft(sent: [Fixed.date(2026, 12, 13, 23)], now: now, plus: false, calendar: cal), 2)
        // Nie unter null.
        let many = (0..<9).map { Fixed.date(2026, 12, 15, $0) }
        XCTAssertEqual(Quota.applicationsLeft(sent: many, now: now, plus: false, calendar: cal), 0)
    }

    func testPlusApplicationsAndPlans() {
        let now = Fixed.date(2026, 12, 16)
        XCTAssertEqual(Quota.applicationsLeft(sent: [Fixed.date(2026, 12, 15)], now: now, plus: true, calendar: Fixed.calendar), 4)
        XCTAssertEqual(Quota.plansLeft(openPlans: 0, plus: false), 1)
        XCTAssertEqual(Quota.plansLeft(openPlans: 1, plus: false), 0)
        XCTAssertEqual(Quota.plansLeft(openPlans: 1, plus: true), 2)
        XCTAssertEqual(Quota.plansLeft(openPlans: 5, plus: true), 0)
    }

    func testAdviceOncePerMonthFree() {
        let now = Fixed.date(2026, 12, 16)
        let cal = Fixed.calendar
        XCTAssertEqual(Quota.adviceLeft(used: [], now: now, plus: false, calendar: cal), 1)
        XCTAssertEqual(Quota.adviceLeft(used: [Fixed.date(2026, 12, 2)], now: now, plus: false, calendar: cal), 0)
        XCTAssertEqual(Quota.adviceLeft(used: [Fixed.date(2026, 11, 30)], now: now, plus: false, calendar: cal), 1)
        XCTAssertNil(Quota.adviceLeft(used: [Fixed.date(2026, 12, 2)], now: now, plus: true, calendar: cal))
    }
}

final class ChatRuleTests: XCTestCase {
    private func meeting(start: Date, status: MeetingStatus = .agreed) -> Meeting {
        Meeting(id: UUID(), planID: UUID(), partnerID: UUID(), start: start, status: status, cancelledAt: nil,
                extensionByMe: false, extensionByPartner: false, messages: [])
    }

    func testChatClosesFortyEightHoursAfterMeeting() {
        let start = Fixed.date(2026, 12, 19, 15)
        let m = meeting(start: start)
        XCTAssertEqual(ChatRule.closesAt(m), Fixed.date(2026, 12, 21, 15))
        XCTAssertTrue(ChatRule.isOpen(m, now: Fixed.date(2026, 12, 17)))
        XCTAssertTrue(ChatRule.isOpen(m, now: Fixed.date(2026, 12, 21, 14, 59)))
        XCTAssertFalse(ChatRule.isOpen(m, now: Fixed.date(2026, 12, 21, 15)))
    }

    func testCancelledMeetingHasNoChat() {
        let m = meeting(start: Fixed.date(2026, 12, 19, 15), status: .cancelled)
        XCTAssertFalse(ChatRule.isOpen(m, now: Fixed.date(2026, 12, 17)))
    }

    func testExtensionNeedsBoth() {
        var m = meeting(start: Fixed.date(2026, 12, 19, 15))
        m.extensionByMe = true
        XCTAssertEqual(ChatRule.closesAt(m), Fixed.date(2026, 12, 21, 15))
        m.extensionByPartner = true
        XCTAssertEqual(ChatRule.closesAt(m), Fixed.date(2026, 12, 23, 15))
    }

    func testPendingApplicationNeverOpensChat() {
        let a = PlanApplication(id: UUID(), planID: UUID(), applicantID: UUID(), sentence: "Ich komme gern.",
                                sentAt: Fixed.date(2026, 12, 15), status: .pending)
        XCTAssertFalse(ChatRule.isOpen(application: a, meeting: nil, now: Fixed.date(2026, 12, 16)))
        XCTAssertFalse(ChatRule.isOpen(application: a, meeting: meeting(start: Fixed.date(2026, 12, 19)), now: Fixed.date(2026, 12, 16)))
    }

    func testCheckInTwoHoursAfterStart() {
        let m = meeting(start: Fixed.date(2026, 12, 19, 15))
        XCTAssertEqual(CheckIn.date(for: m), Fixed.date(2026, 12, 19, 17))
        XCTAssertTrue(CheckIn.shouldSchedule(m, now: Fixed.date(2026, 12, 18)))
        XCTAssertFalse(CheckIn.shouldSchedule(m, now: Fixed.date(2026, 12, 19, 18)))
    }
}

final class AgeAndTextTests: XCTestCase {
    func testAdultFromEighteenthBirthday() {
        let cal = Fixed.calendar
        let birth = Fixed.date(2008, 12, 20, 0)
        XCTAssertFalse(AgeRule.isAdult(birthDate: birth, now: Fixed.date(2026, 12, 19), calendar: cal))
        XCTAssertTrue(AgeRule.isAdult(birthDate: birth, now: Fixed.date(2026, 12, 20, 1), calendar: cal))
        XCTAssertEqual(AgeRule.age(birthDate: Fixed.date(1989, 6, 1), now: Fixed.date(2026, 12, 16), calendar: cal), 37)
        XCTAssertEqual(AgeRule.minimum, 18)
        XCTAssertEqual(AppRecipe.config.minimumAge, 18)
    }

    func testProfileFlagsMinor() {
        var p = MyProfile()
        p.birthDate = Fixed.date(2010, 1, 1)
        XCTAssertTrue(p.missing(now: Fixed.date(2026, 12, 16), calendar: Fixed.calendar).contains("profile.missing.adult"))
    }

    func testApplicationIsOneSentenceUpTo200() {
        XCTAssertTrue(ApplicationText.isValid("Ich kenne dort den besten Stand."))
        XCTAssertFalse(ApplicationText.isValid("   "))
        XCTAssertFalse(ApplicationText.isValid(String(repeating: "a", count: 201)))
        XCTAssertTrue(ApplicationText.isValid(String(repeating: "a", count: 200)))
        XCTAssertEqual(ApplicationText.limited(String(repeating: "b", count: 250)).count, 200)
        XCTAssertEqual(ApplicationText.clean("Hallo\nWelt "), "Hallo Welt")
    }

    func testProposalSentenceKeepsPlaceholderOrder() {
        let parts = ProposalSentence.segments(template: "Mon projet : %1$@ – %2$@ à %3$@, quartier %4$@. Qui vient ?",
                                              what: "musée", day: "samedi", time: "15:00", district: "Wieden")
        XCTAssertEqual(parts.compactMap(\.part), [.what, .day, .time, .district])
        XCTAssertEqual(ProposalSentence.plain(template: "%4$@ / %1$@", what: "A", day: "B", time: "C", district: "D"), "D / A")
    }
}

final class LanguageTests: XCTestCase {
    func testLanguageKeyAndChoice() {
        XCTAssertEqual(AppLang.key, "app.language")
        XCTAssertEqual(AppLang.codes, ["de", "en", "fr", "es", "it", "pt", "nl", "pl"])
        XCTAssertEqual(AppLang.resolve(choice: "pl", preferred: ["de-AT"]), "pl")
        XCTAssertEqual(AppLang.resolve(choice: "", preferred: ["fr-CH", "de"]), "fr")
        XCTAssertEqual(AppLang.resolve(choice: "", preferred: ["ja-JP"]), "en")
        XCTAssertEqual(AppLang.resolve(choice: "xx", preferred: ["nl-NL"]), "nl")
    }

    func testEveryLanguageHasItsTable() {
        for code in AppLang.codes {
            let path = Bundle.main.path(forResource: code, ofType: "lproj")
            XCTAssertNotNil(path, code)
            if let path, let bundle = Bundle(path: path) {
                let text = bundle.localizedString(forKey: "tab.propose", value: "§", table: nil)
                XCTAssertNotEqual(text, "§", code)
                XCTAssertFalse(bundle.localizedString(forKey: "app.name", value: "", table: nil).isEmpty, code)
            }
        }
    }
}

@MainActor
final class SampleServiceTests: XCTestCase {
    func testSeededWeekAndFlows() throws {
        let now = Date()
        let service = SampleDatingService(storeURL: nil, now: now)
        XCTAssertFalse(service.weekPlans(now: now, cityID: "wien").isEmpty)
        XCTAssertFalse(service.weekPlans(now: now, cityID: "berlin").isEmpty)
        // Zugesagtes Treffen mit offenem Gespräch.
        let meeting = try XCTUnwrap(service.meetings.first)
        XCTAssertTrue(ChatRule.isOpen(meeting, now: now))
        try service.send("Bis Samstag!", in: meeting.id, now: now)
        XCTAssertEqual(service.meetings.first?.messages.last?.text, "Bis Samstag!")

        // Eigener Plan mit zwei Bewerbungen: Annehmen macht ein Treffen, die andere wird abgelehnt.
        let mine = try XCTUnwrap(service.myPlans.first { $0.status == .open })
        let incoming = service.incoming(for: mine.id)
        XCTAssertEqual(incoming.count, 2)
        let newMeeting = try service.accept(applicationID: incoming[0].id, now: now)
        XCTAssertEqual(service.plan(mine.id)?.status, .agreed)
        XCTAssertEqual(service.incoming(for: mine.id).filter { $0.status == .declined }.count, 1)
        XCTAssertTrue(ChatRule.isOpen(newMeeting, now: now))

        // Absagen schließt das Gespräch.
        service.cancel(meetingID: newMeeting.id, now: now)
        XCTAssertThrowsError(try service.send("Hallo", in: newMeeting.id, now: now))
    }

    func testApplyRespectsQuotaAndSentence() throws {
        let now = Date()
        let service = SampleDatingService(storeURL: nil, now: now)
        let open = service.weekPlans(now: now, cityID: "wien").filter { service.myApplication(for: $0.id) == nil }
        XCTAssertGreaterThanOrEqual(open.count, 2)
        XCTAssertThrowsError(try service.apply(to: open[0].id, sentence: String(repeating: "x", count: 201), plus: false, now: now))
        let left = service.applicationsLeft(plus: false, now: now)
        for plan in open.prefix(left) {
            try service.apply(to: plan.id, sentence: "Ich bin gern dabei.", plus: false, now: now)
        }
        XCTAssertEqual(service.applicationsLeft(plus: false, now: now), 0)
        if open.count > left {
            XCTAssertThrowsError(try service.apply(to: open[left].id, sentence: "Ich auch.", plus: false, now: now)) { error in
                XCTAssertEqual(error as? DatingError, .quotaReached)
            }
        }
    }

    func testBlockHidesPersonEverywhere() throws {
        let now = Date()
        let service = SampleDatingService(storeURL: nil, now: now)
        let plan = try XCTUnwrap(service.weekPlans(now: now, cityID: "wien").first)
        service.report(personID: plan.ownerID, reason: .harassment, now: now)
        XCTAssertFalse(service.weekPlans(now: now, cityID: "wien").contains { $0.ownerID == plan.ownerID })
        XCTAssertEqual(service.reports.count, 1)
    }

    func testFreeUserCanProposeOnePlanOnly() throws {
        let now = Date()
        let service = SampleDatingService(storeURL: nil, now: now)
        // Das Beispiel hat schon einen offenen eigenen Plan: gratis ist damit voll.
        XCTAssertThrowsError(try service.propose(what: "Museum", start: now.addingTimeInterval(86_400), district: "Neubau",
                                                 plus: false, now: now))
        try service.propose(what: "Museum", start: now.addingTimeInterval(86_400), district: "Neubau", plus: true, now: now)
        XCTAssertEqual(service.openPlanCount(now: now), 2)
    }

    func testDemoResultDecodes() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoCheck", withExtension: "json"))
        let output = try JSONDecoder().decode(CheckOutput.self, from: Data(contentsOf: url))
        XCTAssertTrue(output.verification.isConfirmed)
        XCTAssertEqual(output.verification.confidence, .high)
        XCTAssertFalse(output.photoAdvice.isEmpty)
    }
}
