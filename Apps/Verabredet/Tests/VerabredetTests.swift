import XCTest
import Observation
import UIKit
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
        // Anfrage aus der Vorwoche (Sonntag) zählt nicht.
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

    /// Was zwischen zwei Strichen steht, ist in der Akzentfarbe; die Striche selbst erscheinen nie.
    func testProposalSentenceMarksTheChoice() {
        let parts = ProposalSentence.segments(template: "%1$@ – |am %2$@ um %3$@, %5$@, %4$@.| Wer?", what: "Park", day: "Sonntag",
                                              time: "14:00", district: "Wieden", duration: "90 Min.")
        XCTAssertEqual(parts.filter(\.accent).map(\.text).joined(), "am Sonntag um 14:00, 90 Min., Wieden.")
        XCTAssertEqual(parts.map(\.text).joined(), "Park – am Sonntag um 14:00, 90 Min., Wieden. Wer?")
    }

    func testEveryLanguageBuildsAWholeSentence() throws {
        for code in AppLang.codes {
            let template = try XCTUnwrap(CoreWording.strings(in: .main, language: code)["propose.sentence"], code)
            let text = ProposalSentence.plain(template: template, what: "WAS", day: "TAG", time: "ZEIT", district: "ORT", duration: "DAUER")
            for part in ["WAS", "TAG", "ZEIT", "ORT", "DAUER"] { XCTAssertTrue(text.contains(part), "\(code): \(text)") }
            XCTAssertFalse(text.contains("%") || text.contains("|") || text.contains("$"), "\(code): \(text)")
            XCTAssertTrue(ProposalSentence.segments(template: template, what: "", day: "", time: "", district: "").contains(where: \.accent), code)
        }
    }

    func testPlanTextSplitsAtTheFirstComma() {
        XCTAssertEqual(PlanText.title("Lesung im Literaturhaus, danach ein Glas"), "Lesung im Literaturhaus")
        XCTAssertEqual(PlanText.parts("Lesung, danach ein Glas, dann heim").rest, "danach ein Glas, dann heim")
        XCTAssertNil(PlanText.parts("Eislaufen").rest)
        XCTAssertNil(PlanText.parts("Kino,").rest)
        XCTAssertEqual(PlanText.title(", Kino"), ", Kino", "Ohne Text vor dem Komma bleibt alles stehen")
    }

    /// Der Wochentag allein steht nur, wenn er eindeutig ist: heute bis in sechs Tagen.
    func testWeekdayAloneIsUnambiguous() {
        let cal = Fixed.calendar, now = Fixed.date(2026, 12, 22, 23)
        XCTAssertTrue(PlanText.isThisWeek(Fixed.date(2026, 12, 22, 23, 30), now: now, calendar: cal))
        XCTAssertTrue(PlanText.isThisWeek(Fixed.date(2026, 12, 28, 1), now: now, calendar: cal))
        XCTAssertFalse(PlanText.isThisWeek(Fixed.date(2026, 12, 29, 1), now: now, calendar: cal))
        XCTAssertFalse(PlanText.isThisWeek(Fixed.date(2026, 12, 21), now: now, calendar: cal))
    }
}

/// Tagesleiste der Woche.
final class DayStripTests: XCTestCase {
    func testAWeekRunsFromMondayToSunday() {
        let days = DayStrip.days(containing: Fixed.date(2027, 1, 28), calendar: Fixed.calendar)
        XCTAssertEqual(days.count, 7)
        XCTAssertEqual(days.first, Fixed.date(2027, 1, 25, 0))
        XCTAssertEqual(days.last, Fixed.date(2027, 1, 31, 0))
    }

    func testNextWeekAppearsOnlyWithAPlan() {
        let cal = Fixed.calendar, now = Fixed.date(2027, 1, 28)
        XCTAssertEqual(DayStrip.weeks(now: now, plans: [], calendar: cal).count, 1)
        XCTAssertEqual(DayStrip.weeks(now: now, plans: [Fixed.date(2027, 1, 31, 23)], calendar: cal).count, 1)
        let two = DayStrip.weeks(now: now, plans: [Fixed.date(2027, 2, 1, 0)], calendar: cal)
        XCTAssertEqual(two.count, 2)
        XCTAssertEqual(two.last?.first, Fixed.date(2027, 2, 1, 0))
    }

    /// Je Plan ein Kreis, bis zu drei; darüber zwei und eine Zahl. Nie fällt ein Plan unter den Tisch.
    func testNoPlanIsHiddenInTheStrip() {
        for count in 0...9 {
            let shown = DayStrip.shown(count)
            XCTAssertEqual(shown.circles + shown.more, count)
            XCTAssertLessThanOrEqual(shown.circles, 3)
            XCTAssertNotEqual(shown.more, 1, "Statt „+1“ passt der Kreis selbst hin")
        }
        XCTAssertEqual(DayStrip.shown(3).circles, 3)
        XCTAssertEqual(DayStrip.shown(4).more, 2)
        XCTAssertEqual(DayStrip.shown(-1).circles, 0)
    }

    /// Neue Gestaltung: „2 frei“ zählt nur freie Pläne anderer. Zusage, Anfrage und eigener Plan haben je ein Zeichen, Vergebenes keins.
    func testTheTallyCountsFreePlansAndMarksMine() {
        let saturday = DayStrip.tally([(state: .agreed, mine: false), (state: .free, mine: false), (state: .free, mine: false)])
        XCTAssertEqual(saturday, DayStrip.Tally(free: 2, marks: [.agreed]))
        let sunday = DayStrip.tally([(state: .free, mine: true), (state: .applied, mine: false)])
        XCTAssertEqual(sunday, DayStrip.Tally(free: 0, marks: [.applied, .mine]))
        XCTAssertEqual(DayStrip.tally([(state: .closed, mine: false), (state: .withdrawn, mine: false)]), DayStrip.Tally())
        XCTAssertEqual(PlanMark.of(.agreed, mine: true), .agreed)
        XCTAssertEqual(PlanMark.of(.applied, mine: true), .mine)
        XCTAssertNil(PlanMark.of(.free, mine: false))
    }
}

/// Einstieg: eine eigene Seite vor den Fragen, genau einmal.
final class WelcomeTests: XCTestCase {
    func testShowsOnlyBeforeTheFirstQuestion() {
        XCTAssertTrue(Welcome.shows(stage: 0, seen: false))
        XCTAssertFalse(Welcome.shows(stage: 0, seen: true))
        XCTAssertFalse(Welcome.shows(stage: 1, seen: false))
        XCTAssertFalse(Welcome.shows(stage: 2, seen: false), "Wer die App schon nutzt, sieht sie nicht")
        XCTAssertFalse(Welcome.shows(stage: 0, seen: false, shotQuestion: 2))
    }

    /// Nach einem Update mitten im Fragebogen beginnt er vorn: Sonst könnte die gemerkte Stelle das Geburtsjahr überspringen.
    func testAfterwardsTheQuestionsStartWithTheYearOfBirth() throws {
        let name = "WelcomeTests." + UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        defaults.set(3, forKey: "core.onboarding.index")
        Welcome.finish(defaults)
        XCTAssertNil(defaults.object(forKey: "core.onboarding.index"))
        XCTAssertTrue(defaults.bool(forKey: Prefs.welcomeKey))
        Welcome.again(defaults)
        XCTAssertFalse(defaults.bool(forKey: Prefs.welcomeKey))
        XCTAssertEqual(AppRecipe.questions.map(\.id), ["birthYear", "city", "seeking"])
    }

    /// Name, Partnersuche und „alles Beispiele“ stehen in jeder Sprache da.
    func testThePageSaysWhatTheAppIs() {
        for code in AppLang.codes {
            let table = CoreWording.strings(in: .main, language: code)
            XCTAssertTrue(table["welcome.kicker"]?.contains(table["app.name"] ?? "§") ?? false, code)
            for key in ["welcome.title", "welcome.lead", "welcome.foot"] { XCTAssertFalse(table[key]?.isEmpty ?? true, "\(code) \(key)") }
        }
    }
}

/// Zwei Kreise: vorn die andere Person, daneben der Platz in genau drei Arten.
@MainActor
final class DuoTests: XCTestCase {
    func testTheOtherPersonIsAlwaysInFront() throws {
        let now = Date()
        let service = readyService(now: now)
        for plan in service.weekPlans(now: now, cityID: "wien") {
            XCTAssertEqual(service.seats(for: plan).left, service.person(plan.ownerID).map(Seat.person))
            XCTAssertEqual(service.seats(for: plan).right, .me)
        }
        let mine = try service.propose(what: "Museum", start: now.addingTimeInterval(86_400), district: "Neubau", plus: false, now: now)
        XCTAssertEqual(service.seats(for: mine).left, .me)
        XCTAssertEqual(service.seats(for: mine).right, .nobody)
        service.addSampleApplications(planID: mine.id, now: now)
        XCTAssertEqual(service.waitingApplicants(for: mine.id).count, 2)
        let first = try XCTUnwrap(service.incoming(for: mine.id).first)
        try service.accept(applicationID: first.id, now: now)
        XCTAssertEqual(service.seats(for: mine).left, service.person(first.applicantID).map(Seat.person))
        XCTAssertEqual(service.seats(for: mine).right, .me)
        XCTAssertTrue(service.waitingApplicants(for: mine.id).isEmpty)
    }

    /// Vergeben oder abgesagt: kein vierter Zustand, der Platz ist einfach weg.
    func testAClosedPlanHasNoSecondCircle() {
        XCTAssertEqual(DuoCircles.width(100, state: .closed), 100)
        XCTAssertGreaterThan(DuoCircles.width(100, state: .free), DuoCircles.width(100, state: .agreed))
        XCTAssertLessThan(SeatCircle.appliedFill, 0.5, "Angefragt ist deutlich weniger als zugesagt")
    }

    /// Mein Plan steht in der Woche, auch wenn der Filter alles andere wegnimmt; vergangene und abgesagte nicht.
    func testMyPlanIsPartOfTheWeek() throws {
        let now = Date()
        let service = readyService(now: now)
        let mine = try service.propose(what: "Museum", start: now.addingTimeInterval(86_400), district: "Neubau", plus: false, now: now)
        service.setFilter(PlanFilter(minAge: 79))
        XCTAssertTrue(service.weekPlans(now: now, cityID: "wien").isEmpty)
        XCTAssertEqual(service.ownWeekPlans(now: now, cityID: "wien").map(\.id), [mine.id])
        XCTAssertTrue(service.ownWeekPlans(now: now, cityID: "berlin").isEmpty)
        XCTAssertTrue(service.ownWeekPlans(now: now.addingTimeInterval(2 * 86_400), cityID: "wien").isEmpty)
        service.withdraw(planID: mine.id)
        XCTAssertTrue(service.ownWeekPlans(now: now, cityID: "wien").isEmpty)
    }

    func testTheConfirmationNamesWhoGetsANo() {
        let one = ConfirmYes.Question(applicationID: UUID(), name: "Nina", others: ["Lukas"])
        XCTAssertTrue(one.text.contains("Lukas"))
        XCTAssertFalse(one.text.contains("Nina"))
        let many = ConfirmYes.Question(applicationID: UUID(), name: "Nina", others: ["Lukas", "Jonas"])
        XCTAssertTrue(many.text.contains("2"))
        XCTAssertEqual(Joining.line([]), T("week.mine.none"))
    }

    func testShowingAMeetingLeavesEverythingElse() {
        let nav = AppNav()
        let id = UUID()
        nav.agreed = AppNav.Agreed(id: id)
        nav.weekPath = [.all, .plan(UUID())]
        nav.write(to: id)
        XCTAssertNil(nav.agreed)
        XCTAssertTrue(nav.weekPath.isEmpty)
        XCTAssertEqual(nav.tab, .meetings)
        XCTAssertEqual(nav.shownMeeting, id)
        XCTAssertEqual(nav.meetPath, [id])
    }

    #if DEBUG
    /// Bildschirmfotos: Am Sonntag steht nur mein Plan, und von zwei Anfragen dieser Woche ist noch eine frei.
    func testTheScreenshotWeekHasMyPlanOnSunday() throws {
        let now = SampleContent.screenshotNow
        let service = SampleDatingService(storeURL: nil, now: now)
        service.seedForScreenshots(now: now)
        let calendar = Calendar.current
        let others = service.weekPlans(now: now, cityID: "wien")
        XCTAssertEqual(others.count, 5)
        XCTAssertFalse(others.contains { calendar.component(.weekday, from: $0.start) == 1 })
        let own = service.ownWeekPlans(now: now, cityID: "wien")
        XCTAssertEqual(own.map { calendar.component(.weekday, from: $0.start) }, [1])
        XCTAssertEqual(service.waitingApplicants(for: try XCTUnwrap(own.first).id).count, 2)
        XCTAssertEqual(service.applicationsLeft(plus: false, now: now), 1)
        XCTAssertTrue(service.sentRequests().isEmpty)
        service.seedForScreenshots(now: now, withApplication: true)
        XCTAssertEqual(service.sentRequests().count, 1)
    }
    #endif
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

/// Steckbrief, mit dem man vorschlagen und anfragen darf.
private func readyProfile(photos: [String] = []) -> MyProfile {
    var p = MyProfile()
    p.firstName = "Alex"
    p.birthDate = Date(timeIntervalSince1970: 500_000_000)
    p.photoFiles = photos
    p.intent = .serious
    return p
}

@MainActor
private func readyService(now: Date) -> SampleDatingService {
    let service = SampleDatingService(storeURL: nil, now: now)
    service.saveProfile(readyProfile())
    return service
}

private func checkOutput(status: String = "confirmed", usable: Bool = true, matches: [String] = ["same_person"],
                         advice: [CheckOutput.Advice] = []) -> CheckOutput {
    CheckOutput(mode: "verify", usable: usable,
                verification: .init(status: status, confidence: .high,
                                    compared: matches.enumerated().map { .init(photo: $0.offset + 1, match: $0.element, reason: "") },
                                    strongFilter: false, lightOk: true, retakeTip: ""),
                photoAdvice: advice, note: "")
}

/// Was ist echt, was ist Beispiel?
@MainActor
final class SampleHonestyTests: XCTestCase {
    func testFirstStartHasNothingOfMyOwn() {
        let now = Date()
        let service = SampleDatingService(storeURL: nil, now: now)
        XCTAssertTrue(service.applications.isEmpty)
        XCTAssertTrue(service.meetings.isEmpty)
        XCTAssertTrue(service.myPlans.isEmpty)
        XCTAssertEqual(service.me, MyProfile())
        XCTAssertEqual(service.applicationsLeft(plus: false, now: now), Quota.freeApplications)
        XCTAssertEqual(service.plansLeft(plus: false, now: now), Quota.freePlans)
        XCTAssertFalse(service.weekPlans(now: now, cityID: "wien").isEmpty)
        XCTAssertFalse(service.weekPlans(now: now, cityID: "berlin").isEmpty)
    }

    func testEveryPersonIsMarkedAsSampleAndNeverVerified() {
        let service = SampleDatingService(storeURL: nil)
        XCTAssertFalse(service.people.isEmpty)
        for person in service.people {
            XCTAssertTrue(person.isSample, person.firstName)
            XCTAssertNil(person.verifiedAt, person.firstName)
        }
        for plan in service.plans { XCTAssertNotNil(service.person(plan.ownerID)) }
    }

    func testApplicationStaysWithoutAnswerUntilSampleIsRequested() throws {
        let now = Date()
        let service = readyService(now: now)
        let plan = try XCTUnwrap(service.weekPlans(now: now, cityID: "wien").first)
        try service.apply(to: plan.id, sentence: "Ich bin gern dabei.", plus: false, now: now)
        service.refresh(now: now.addingTimeInterval(60))
        let application = try XCTUnwrap(service.myApplication(for: plan.id))
        XCTAssertEqual(application.status, .pending)
        XCTAssertEqual(service.state(of: plan), .applied)

        let meeting = try service.addSampleAcceptance(applicationID: application.id, now: now)
        XCTAssertEqual(service.plan(plan.id).map(service.state(of:)), .agreed)
        XCTAssertTrue(meeting.messages.isEmpty)
        XCTAssertTrue(ChatRule.isOpen(meeting, now: now))
        service.addSampleReply(meetingID: meeting.id, now: now)
        service.addSampleReply(meetingID: meeting.id, now: now)
        XCTAssertEqual(service.meetings.first?.messages.count, 1)
    }

    func testSampleApplicationsAcceptAndCancel() throws {
        let now = Date()
        let service = readyService(now: now)
        let mine = try service.propose(what: "Museum", start: now.addingTimeInterval(86_400), district: "Neubau", plus: false, now: now)
        XCTAssertTrue(service.incoming(for: mine.id).isEmpty)
        service.addSampleApplications(planID: mine.id, now: now)
        service.addSampleApplications(planID: mine.id, now: now)
        let incoming = service.incoming(for: mine.id)
        XCTAssertEqual(incoming.count, 2)
        XCTAssertTrue(incoming.allSatisfy { service.person($0.applicantID)?.isSample == true })

        let meeting = try service.accept(applicationID: incoming[0].id, now: now)
        XCTAssertEqual(service.plan(mine.id)?.status, .agreed)
        XCTAssertEqual(service.incoming(for: mine.id).filter { $0.status == .declined }.count, 1)
        try service.send("Bis morgen!", in: meeting.id, now: now)
        XCTAssertEqual(service.meetings.first?.messages.last?.text, "Bis morgen!")
        service.cancel(meetingID: meeting.id, now: now)
        XCTAssertThrowsError(try service.send("Hallo", in: meeting.id, now: now))
        XCTAssertEqual(service.plansLeft(plus: false, now: now), 1)
    }

    func testSharedTextSaysItIsASample() throws {
        let service = SampleDatingService(storeURL: nil)
        let plan = try XCTUnwrap(service.plans.first)
        let meeting = Meeting(id: UUID(), planID: plan.id, partnerID: plan.ownerID, start: plan.start, status: .agreed, cancelledAt: nil,
                              extensionByMe: false, extensionByPartner: false, messages: [])
        let person = try XCTUnwrap(service.person(plan.ownerID))
        XCTAssertTrue(Companion.shareText(meeting: meeting, plan: plan, partner: person).hasPrefix(T("share.sample")))
        var real = person
        real.isSample = false
        let text = Companion.shareText(meeting: meeting, plan: plan, partner: real)
        XCTAssertFalse(text.contains(T("share.sample")))
        XCTAssertTrue(text.contains(plan.district))
    }

    func testSamplePlansFallOnTheirWeekday() {
        // Dienstag, 22.12.2026, 20:00
        let now = Fixed.date(2026, 12, 22, 20)
        let cal = Fixed.calendar
        XCTAssertEqual(SampleContent.next(weekday: 7, hour: 15, minute: 0, after: now, calendar: cal), Fixed.date(2026, 12, 26, 15))
        XCTAssertEqual(SampleContent.next(weekday: 3, hour: 21, minute: 0, after: now, calendar: cal), Fixed.date(2026, 12, 22, 21))
        XCTAssertEqual(SampleContent.next(weekday: 3, hour: 19, minute: 0, after: now, calendar: cal), Fixed.date(2026, 12, 29, 19))
    }

    func testRefreshAddsANewWeekWhenTheOldOneIsOver() {
        let now = Date()
        let service = SampleDatingService(storeURL: nil, now: now)
        let later = now.addingTimeInterval(15 * 86_400)
        XCTAssertTrue(service.weekPlans(now: later, cityID: "wien").isEmpty)
        service.refresh(now: later)
        XCTAssertFalse(service.weekPlans(now: later, cityID: "wien").isEmpty)
    }

    /// Die erste Fassung legte dem Nutzer Anfragen, einen Plan und ein Treffen in den Mund: beim Update weg, Eigenes bleibt.
    func testUpdateRemovesInventedEntriesButKeepsMine() {
        let now = Date()
        let me = SampleDatingService.myID
        var old = SampleDatingService.Snapshot()
        old.version = 1
        old.me = readyProfile()
        let theirs = DatePlan(id: UUID(), ownerID: SampleContent.mara, what: "Flohmarkt", start: now.addingTimeInterval(86_400), cityID: "wien",
                              district: "Wieden", durationMinutes: 120, createdAt: now, status: .agreed)
        let invented = DatePlan(id: UUID(), ownerID: me, what: SampleContent.inventedPlan, start: now.addingTimeInterval(86_400), cityID: "wien",
                                district: "Leopoldstadt", durationMinutes: 90, createdAt: now, status: .open)
        let mine = DatePlan(id: UUID(), ownerID: me, what: "Kino", start: now.addingTimeInterval(86_400), cityID: "wien",
                            district: "Neubau", durationMinutes: 120, createdAt: now, status: .open)
        old.plans = [theirs, invented, mine]
        old.applications = [PlanApplication(id: UUID(), planID: theirs.id, applicantID: me, sentence: SampleContent.inventedSentences[0],
                                            sentAt: now, status: .accepted)]
        old.meetings = [Meeting(id: UUID(), planID: theirs.id, partnerID: SampleContent.mara, start: theirs.start, status: .agreed,
                                cancelledAt: nil, extensionByMe: false, extensionByPartner: false, messages: [])]
        SampleContent.prepare(&old, meID: me, now: now)
        XCTAssertTrue(old.applications.isEmpty)
        XCTAssertTrue(old.meetings.isEmpty)
        XCTAssertEqual(old.plans.filter { $0.ownerID == me }.map(\.what), ["Kino"])
        XCTAssertEqual(old.me.firstName, "Alex")
        XCTAssertEqual(old.version, SampleDatingService.Snapshot.currentVersion)
    }
}

/// Echtheits-Prüfung: Ein Beispiel vergibt nichts, eine echte gilt nur für die geprüften Fotos.
@MainActor
final class VerificationTests: XCTestCase {
    func testDemoResultGivesNothing() throws {
        XCTAssertNil(Verification.make(from: DemoCheck.output, isDemo: true, checked: ["a"], allPhotos: ["a"], now: .now))
        // Der Kern bekommt dasselbe Beispiel als Daten; es muss sich lesen lassen.
        let output = try JSONDecoder().decode(CheckOutput.self, from: XCTUnwrap(DemoCheck.data()))
        XCTAssertEqual(output, DemoCheck.output)
        XCTAssertFalse(output.photoAdvice.isEmpty)
        // Gespeicherte Beispiele älterer Fassungen zählen nie.
        var profile = readyProfile(photos: ["a"])
        profile.verification = Verification(checkedAt: .now, validUntil: .distantFuture, confirmed: true, isDemo: true, photos: ["a"], matched: ["a"])
        XCTAssertFalse(profile.isVerified())
    }

    func testVerificationIsBoundToCheckedPhotos() throws {
        let service = SampleDatingService(storeURL: nil)
        service.saveProfile(readyProfile(photos: ["a", "b"]))
        service.record(checkOutput(matches: ["same_person", "not_compared"]), mode: .verify, checked: ["a", "b"], now: .now)
        XCTAssertTrue(service.me.isVerified())
        var swapped = service.me
        swapped.photoFiles = ["b", "a"]
        XCTAssertFalse(swapped.isVerified(), "b wurde nicht bestätigt")
        var added = service.me
        added.photoFiles.append("neu")
        XCTAssertFalse(added.isVerified())
        var removed = service.me
        removed.photoFiles = ["a"]
        XCTAssertTrue(removed.isVerified())
        XCTAssertFalse(service.me.isVerified(at: Date().addingTimeInterval(200 * 86_400)))
    }

    func testNotConfirmedResults() {
        let service = SampleDatingService(storeURL: nil)
        service.saveProfile(readyProfile(photos: ["a"]))
        for output in [checkOutput(status: "not_confirmed"), checkOutput(usable: false), checkOutput(matches: ["not_compared"])] {
            service.record(output, mode: .verify, checked: ["a"], now: .now)
            XCTAssertFalse(service.me.isVerified())
        }
    }

    /// A6: Ergebnisseite, Speicherung und Zeichen folgen derselben Regel.
    func testFirstPhotoNotComparedNeverSaysVerified() throws {
        let service = SampleDatingService(storeURL: nil)
        service.saveProfile(readyProfile(photos: ["a", "b"]))
        let output = checkOutput(matches: ["not_compared", "same_person"])
        let job = CheckJob(mode: .verify, photos: [], photoFiles: ["a", "b"], profilePhotos: ["a", "b"])
        XCTAssertEqual(job.standing(of: output, isDemo: false, now: .now), .moveToFront(2))
        service.record(output, mode: .verify, checked: ["a", "b"], now: .now)
        XCTAssertFalse(service.me.isVerified())
        XCTAssertEqual(service.me.verification?.standing(at: .now, photoFiles: service.me.photoFiles), .moveToFront(2))
        // Der Rat stimmt: Mit Foto 2 vorn gilt die Prüfung.
        var moved = service.me
        moved.photoFiles = ["b", "a"]
        XCTAssertTrue(moved.isVerified())

        XCTAssertEqual(job.standing(of: checkOutput(matches: ["same_person", "not_compared"]), isDemo: false, now: .now), .valid)
        XCTAssertEqual(job.standing(of: checkOutput(matches: ["same_person", "different_person"]), isDemo: false, now: .now), .notConfirmed)
        XCTAssertEqual(job.standing(of: checkOutput(usable: false), isDemo: false, now: .now), .notConfirmed)
        XCTAssertEqual(job.standing(of: DemoCheck.output, isDemo: true, now: .now), .valid)
    }

    /// A7: Ein unbrauchbares Selfie sagt nichts über die Person und nimmt nichts weg.
    func testUnusableSelfieKeepsAValidConfirmation() {
        let service = SampleDatingService(storeURL: nil)
        service.saveProfile(readyProfile(photos: ["a"]))
        service.record(checkOutput(), mode: .verify, checked: ["a"], now: .now)
        XCTAssertTrue(service.me.isVerified())
        service.record(checkOutput(usable: false), mode: .verify, checked: ["a"], now: .now)
        service.record(checkOutput(status: "not_checked", matches: ["not_compared"]), mode: .verify, checked: ["a"], now: .now)
        XCTAssertTrue(service.me.isVerified())
        service.record(checkOutput(status: "not_confirmed", matches: ["different_person"]), mode: .verify, checked: ["a"], now: .now)
        XCTAssertFalse(service.me.isVerified(), "Ein brauchbares, nicht bestätigtes Ergebnis zählt")
    }

    func testAdviceIsCountedOnlyWhenThereIsAdvice() {
        let service = SampleDatingService(storeURL: nil)
        service.saveProfile(readyProfile(photos: ["a", "b"]))
        service.record(checkOutput(usable: false), mode: .advice, checked: ["a", "b"], now: .now)
        XCTAssertTrue(service.adviceUses.isEmpty)
        let advice = CheckOutput.Advice(photo: 2, kind: "group", advice: "x", because: "y")
        service.record(checkOutput(advice: [advice]), mode: .advice, checked: ["a", "b"], now: .now)
        XCTAssertEqual(service.adviceUses.count, 1)
        XCTAssertEqual(service.me.advice.map(\.photoFile), ["b"])
    }

    func testResultOfOtherPicturesDoesNotBelongToJob() {
        let selfie = UIImage(), photo = UIImage()
        let job = CheckJob(mode: .verify, selfie: selfie, photos: [photo], photoFiles: ["a"])
        XCTAssertTrue(job.matches([selfie, photo]))
        XCTAssertFalse(job.matches([selfie]))
        XCTAssertFalse(job.matches([UIImage(), photo]))
    }
}

@MainActor
final class ServiceTests: XCTestCase {
    func testApplyRespectsQuotaAndSentence() throws {
        let now = Date()
        let service = readyService(now: now)
        let open = service.weekPlans(now: now, cityID: "wien")
        XCTAssertGreaterThan(open.count, Quota.freeApplications)
        XCTAssertThrowsError(try service.apply(to: open[0].id, sentence: String(repeating: "x", count: 201), plus: false, now: now))
        XCTAssertThrowsError(try service.apply(to: open[0].id, sentence: T("apply.start1") + " ", plus: false, now: now)) { error in
            XCTAssertEqual(error as? DatingError, .invalidSentence)
        }
        for plan in open.prefix(Quota.freeApplications) {
            try service.apply(to: plan.id, sentence: "Ich bin gern dabei.", plus: false, now: now)
        }
        XCTAssertThrowsError(try service.apply(to: open[Quota.freeApplications].id, sentence: "Ich auch.", plus: false, now: now)) { error in
            XCTAssertEqual(error as? DatingError, .quotaReached)
        }
    }

    func testWithdrawnApplicationStillCountsAndStaysClosed() throws {
        let now = Date()
        let service = readyService(now: now)
        let plan = try XCTUnwrap(service.weekPlans(now: now, cityID: "wien").first)
        try service.apply(to: plan.id, sentence: "Ich bin gern dabei.", plus: false, now: now)
        let id = try XCTUnwrap(service.myApplication(for: plan.id)?.id)
        service.withdrawApplication(id)
        XCTAssertEqual(service.myApplication(for: plan.id)?.status, .withdrawn)
        XCTAssertTrue(service.myPendingApplications.isEmpty)
        XCTAssertEqual(service.applicationsLeft(plus: false, now: now), Quota.freeApplications - 1)
        XCTAssertThrowsError(try service.addSampleAcceptance(applicationID: id, now: now))
        XCTAssertThrowsError(try service.apply(to: plan.id, sentence: "Doch.", plus: false, now: now))
    }

    func testNameAndAgeAreRequiredFirst() throws {
        let now = Date()
        let service = SampleDatingService(storeURL: nil, now: now)
        let plan = try XCTUnwrap(service.weekPlans(now: now, cityID: "wien").first)
        XCTAssertThrowsError(try service.apply(to: plan.id, sentence: "Ich bin gern dabei.", plus: false, now: now)) { error in
            XCTAssertEqual(error as? DatingError, .profileIncomplete)
        }
        var young = readyProfile()
        young.birthDate = Calendar.current.date(byAdding: .year, value: -17, to: now)
        service.saveProfile(young)
        XCTAssertThrowsError(try service.propose(what: "Museum", start: now.addingTimeInterval(86_400), district: "Neubau", plus: false, now: now)) { error in
            XCTAssertEqual(error as? DatingError, .notAdult)
        }
        XCTAssertTrue(service.applications.isEmpty)
        XCTAssertTrue(service.myPlans.isEmpty)
    }

    func testPauseStopsProposingAndApplying() throws {
        let now = Date()
        let service = readyService(now: now)
        let plan = try XCTUnwrap(service.weekPlans(now: now, cityID: "wien").first)
        service.setPaused(true)
        XCTAssertThrowsError(try service.apply(to: plan.id, sentence: "Ich bin gern dabei.", plus: true, now: now)) { error in
            XCTAssertEqual(error as? DatingError, .paused)
        }
        XCTAssertThrowsError(try service.propose(what: "Museum", start: now.addingTimeInterval(86_400), district: "Neubau", plus: true, now: now))
        service.setPaused(false)
        XCTAssertNoThrow(try service.apply(to: plan.id, sentence: "Ich bin gern dabei.", plus: true, now: now))
    }

    func testFreeUserCanProposeOnePlanOnly() throws {
        let now = Date()
        let service = readyService(now: now)
        let start = now.addingTimeInterval(86_400)
        let plan = try service.propose(what: "Museum", start: start, district: "Neubau", durationMinutes: 90, plus: false, now: now)
        XCTAssertEqual(plan.durationMinutes, 90)
        XCTAssertThrowsError(try service.propose(what: "Kino", start: start, district: "Neubau", plus: false, now: now)) { error in
            XCTAssertEqual(error as? DatingError, .quotaReached)
        }
        try service.propose(what: "Kino", start: start, district: "Neubau", plus: true, now: now)
        XCTAssertEqual(service.openPlanCount(now: now), 2)
        XCTAssertThrowsError(try service.propose(what: "Gestern", start: now.addingTimeInterval(-60), district: "Neubau", plus: true, now: now))
    }

    func testBlockHidesPersonEverywhereAndEndsMeeting() throws {
        let now = Date()
        let service = readyService(now: now)
        let plan = try XCTUnwrap(service.weekPlans(now: now, cityID: "wien").first)
        try service.apply(to: plan.id, sentence: "Ich bin gern dabei.", plus: false, now: now)
        let meeting = try service.addSampleAcceptance(applicationID: XCTUnwrap(service.myApplication(for: plan.id)).id, now: now)
        service.report(personID: plan.ownerID, reason: .harassment, now: now)
        XCTAssertFalse(service.weekPlans(now: now, cityID: "wien").contains { $0.ownerID == plan.ownerID })
        XCTAssertTrue(service.visibleMeetings(now: now).isEmpty)
        XCTAssertEqual(service.meetings.first { $0.id == meeting.id }?.status, .cancelled)
        XCTAssertEqual(service.reports.count, 1)
        service.unblock(personID: plan.ownerID)
        XCTAssertTrue(service.blocked.isEmpty)
    }

    func testFilterConditionsWorkTogether() throws {
        let now = Date()
        let service = SampleDatingService(storeURL: nil, now: now)
        let all = service.weekPlans(now: now, cityID: "wien")
        func owners() -> [Person] { service.weekPlans(now: now, cityID: "wien").compactMap { service.person($0.ownerID) } }

        service.setFilter(PlanFilter(seeking: .women))
        XCTAssertFalse(owners().isEmpty)
        XCTAssertTrue(owners().allSatisfy { $0.gender == .woman })
        service.setFilter(PlanFilter(seeking: .women, minAge: 30, intent: .serious))
        XCTAssertTrue(owners().allSatisfy { $0.gender == .woman && $0.age >= 30 && $0.intent == .serious })
        XCTAssertLessThan(owners().count, all.count)
        service.setFilter(PlanFilter(districts: ["Wieden"]))
        XCTAssertTrue(service.weekPlans(now: now, cityID: "wien").allSatisfy { $0.district == "Wieden" })
        XCTAssertFalse(service.weekPlans(now: now, cityID: "berlin").isEmpty, "Stadtteile einer anderen Stadt zählen nicht")
        XCTAssertEqual(service.filter.activeCount(cityID: "wien"), 1)
        XCTAssertEqual(service.filter.activeCount(cityID: "berlin"), 0)
        service.setFilter(PlanFilter(minAge: 79))
        XCTAssertTrue(service.weekPlans(now: now, cityID: "wien").isEmpty)
        XCTAssertEqual(service.weekPlans(now: now, cityID: "wien", filtered: false).count, all.count)
    }

    /// Leere Seite: Jede Bedingung steht einzeln da und lässt sich einzeln wegnehmen.
    func testFilterPartsCanBeRemovedOneByOne() {
        let filter = PlanFilter(seeking: .women, minAge: 30, maxAge: 40, districts: ["Wieden", "Neubau", "Mitte"], intent: .serious)
        let parts = filter.parts(cityID: "wien")
        XCTAssertEqual(parts, [.seeking(.women), .district("Wieden"), .district("Neubau"), .ages(30, 40), .intent(.serious)])
        XCTAssertEqual(filter.removing(.district("Wieden")).districts, ["Neubau", "Mitte"])
        XCTAssertEqual(filter.removing(.ages(30, 40)).minAge, PlanFilter.ages.lowerBound)
        XCTAssertEqual(filter.removing(.ages(30, 40)).maxAge, PlanFilter.ages.upperBound)
        XCTAssertTrue(parts.reduce(filter) { $0.removing($1) }.parts(cityID: "wien").isEmpty)
        XCTAssertTrue(PlanFilter().parts(cityID: "wien").isEmpty)
    }

    func testOnboardingAnswersAreApplied() {
        let service = SampleDatingService(storeURL: nil)
        service.applyOnboarding(cityID: "berlin", seeking: "men")
        XCTAssertEqual(service.me.cityID, "berlin")
        XCTAssertNil(service.me.intent, "Nicht gefragt, also nichts behauptet")
        XCTAssertEqual(service.filter.seeking, .men)
        XCTAssertNil(service.me.birthDate, "Aus dem Jahr allein entsteht kein Geburtsdatum")
    }

    func testStorageSurvivesRestartAndDamage() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".json")
        let backup = SampleDatingService.backupURL(for: url)
        defer { for u in [url, backup] { try? FileManager.default.removeItem(at: u) } }
        let first = SampleDatingService(storeURL: url)
        first.saveProfile(readyProfile())
        first.setFilter(PlanFilter(seeking: .men))
        let second = SampleDatingService(storeURL: url)
        XCTAssertEqual(second.me.firstName, "Alex")
        XCTAssertEqual(second.filter.seeking, .men)
        XCTAssertFalse(second.recoveredFromDamage)

        try Data("kaputt".utf8).write(to: url)
        let third = SampleDatingService(storeURL: url)
        XCTAssertTrue(third.recoveredFromDamage)
        XCTAssertEqual(try String(contentsOf: backup, encoding: .utf8), "kaputt")
        third.deleteAll(now: .now)
        XCTAssertFalse(FileManager.default.fileExists(atPath: backup.path))
        XCTAssertFalse(third.recoveredFromDamage)
    }

    func testDeleteAllLeavesOnlyTheSampleWeek() throws {
        let now = Date()
        let service = readyService(now: now)
        let plan = try XCTUnwrap(service.weekPlans(now: now, cityID: "wien").first)
        try service.apply(to: plan.id, sentence: "Ich bin gern dabei.", plus: false, now: now)
        service.block(personID: SampleContent.nina)
        service.setPaused(true)
        service.setFilter(PlanFilter(seeking: .men))
        service.deleteAll(now: now)
        XCTAssertEqual(service.me, MyProfile())
        XCTAssertTrue(service.applications.isEmpty && service.blocked.isEmpty && !service.paused)
        XCTAssertEqual(service.filter, PlanFilter())
        XCTAssertFalse(service.weekPlans(now: now, cityID: "wien").isEmpty)
    }

    func testOwnTextWinsOnceTheFieldIsOpen() {
        XCTAssertEqual(ProposeView.title(suggestion: "Museum", custom: " Kino am See ", usesOwn: true), "Kino am See")
        XCTAssertEqual(ProposeView.title(suggestion: "Museum", custom: "Kino", usesOwn: false), "Museum")
        XCTAssertEqual(ProposeView.title(suggestion: "Museum", custom: "  ", usesOwn: true), "")
        let now = Fixed.date(2026, 12, 22)
        let slots = ProposeView.quickSlots(now: now, calendar: Fixed.calendar)
        XCTAssertEqual(slots, [Fixed.date(2026, 12, 25, 18), Fixed.date(2026, 12, 26, 11, 30), Fixed.date(2026, 12, 26, 15)])
        XCTAssertTrue(slots.allSatisfy { ProposeView.range(now: now).contains($0) })
        // Vorausgewählt ist Tageslicht, nicht der Freitagabend.
        XCTAssertEqual(ProposeView.firstChoice(slots, calendar: Fixed.calendar), Fixed.date(2026, 12, 26, 11, 30))
        XCTAssertEqual(ProposeView.firstChoice([slots[0]], calendar: Fixed.calendar), slots[0])
    }
}

final class CompanionTests: XCTestCase {
    func testSwitchIsOnlyOnWhenSomethingIsScheduled() {
        let start = Fixed.date(2026, 12, 26, 15)
        let m = Meeting(id: UUID(), planID: UUID(), partnerID: UUID(), start: start, status: .agreed, cancelledAt: nil,
                        extensionByMe: false, extensionByPartner: false, messages: [])
        XCTAssertEqual(Companion.outcome(wantsOn: true, meeting: m, now: Fixed.date(2026, 12, 22), allowed: true), .on)
        XCTAssertEqual(Companion.outcome(wantsOn: true, meeting: m, now: Fixed.date(2026, 12, 22), allowed: false), .denied)
        XCTAssertEqual(Companion.outcome(wantsOn: true, meeting: m, now: Fixed.date(2026, 12, 26, 18), allowed: true), .tooLate)
        XCTAssertEqual(Companion.outcome(wantsOn: false, meeting: m, now: Fixed.date(2026, 12, 22), allowed: true), .off)
    }
}

final class TextGuardTests: XCTestCase {
    func testEverydaySentencesPass() {
        for text in [
            "Ich bringe am 24.12.2026 um 15:30 Uhr Kekse mit.", "Treffpunkt ist Hausnummer 12, dritter Stock.",
            "Pute und Klöße, dann Kino von 18:00-20:30.", "Ich esse keine Pute, aber gern Maroni.", "Bruegel-Saal, 1 Stunde, 12 Euro",
            "Vamos a ver la zorra del zoo.", "La guerra di Troia al cinema", "Rendez-vous le 26/12 à 11 h 30", "Sa., 26. Dez. 2026, 15:00"
        ] { XCTAssertNil(TextGuard.problem(in: text), text) }
    }

    func testContactDataIsStoppedBeforeAnAgreementOnly() {
        for text in ["Ruf mich an: 0664 123 45 67", "+43 664 1234567", "Appelle-moi au 06.76.12.34.56", "mail an a.b@example.org",
                     "siehe www.example.org", "https://example.org/x"] {
            XCTAssertEqual(TextGuard.problem(in: text), .contact, text)
            XCTAssertNil(TextGuard.problem(in: text, allowsContact: true), text)
        }
    }

    func testInsultsAreStoppedEverywhere() {
        XCTAssertEqual(TextGuard.problem(in: "Du Arschloch!", allowsContact: true), .offensive)
        XCTAssertEqual(TextGuard.problem(in: "Espèce d’enculé"), .offensive)
    }

    /// „Anfrage senden“ ist gesperrt, bis es einen Satz zum Senden gibt.
    func testTheButtonWaitsForTheSentence() {
        XCTAssertFalse(ApplicationText.isValid("  "))
        XCTAssertFalse(ApplicationText.isValid(T("apply.start1") + " "))
        XCTAssertTrue(ApplicationText.isValid("Ich komme gern mit."))
    }

    /// Über der Leiste endet immer eine ganze Zeile: Danach liegt genau eine Unterkante auf dem Rand.
    func testTheWeekEndsWithAWholeRow() {
        let rows: [CGFloat] = [506, 593, 680, 767, 854]
        for viewport in stride(from: CGFloat(510), through: 853, by: 1) {
            let stretch = PageFit.stretch(bottoms: rows, viewport: viewport)
            XCTAssertTrue(rows.contains { abs($0 + stretch - viewport) < 0.001 }, "\(viewport)")
            XCTAssertGreaterThanOrEqual(stretch, -PageFit.shrink)
            XCTAssertLessThanOrEqual(stretch, PageFit.grow)
        }
        XCTAssertEqual(PageFit.stretch(bottoms: rows, viewport: 854), 0, "alles passt")
        XCTAssertEqual(PageFit.stretch(bottoms: rows, viewport: 400), 0, "nicht einmal der erste Plan passt")
        XCTAssertEqual(PageFit.stretch(bottoms: [], viewport: 700), 0)
        XCTAssertEqual(PageFit.stretch(bottoms: rows, viewport: 0), 0, "noch nicht gemessen")
    }

    /// Messen mit Anpassung ergibt dieselbe Anpassung: Die Seite kommt nach einem Schritt zur Ruhe.
    func testTheWeekSettlesAfterOneStep() {
        let rows: [CGFloat] = [506.0 + 1.0 / 3, 593.5, 680 + 2.0 / 3, 767]
        let first = PageFit.stretch(bottoms: rows.map(PageFit.snapped), viewport: PageFit.snapped(720 + 1.0 / 3))
        let again = PageFit.stretch(bottoms: rows.map { PageFit.snapped(($0 + first) - first) }, viewport: PageFit.snapped(720 + 1.0 / 3))
        XCTAssertEqual(first, again)
    }

    @MainActor func testStartAgainClosesTheAgreedMoment() {
        let nav = AppNav()
        nav.agreed = AppNav.Agreed(id: UUID())
        nav.shownMeeting = UUID()
        nav.reset()
        XCTAssertNil(nav.agreed)
        XCTAssertNil(nav.shownMeeting)
    }

    func testDayAndMonthStayInOneLine() {
        XCTAssertEqual(Dates.glued("Samstag, 30. Januar"), "Samstag, 30.\u{00A0}Januar")
        XCTAssertEqual(Dates.glued("Saturday, January 30"), "Saturday, January\u{00A0}30")
        XCTAssertEqual(Dates.glued("Sa., 30. Jan."), "Sa., 30.\u{00A0}Jan.")
    }

    func testStarterAloneIsNotASentence() {
        XCTAssertFalse(ApplicationText.isValid(T("apply.start2") + " "))
        XCTAssertTrue(ApplicationText.isValid(T("apply.start2") + " ein gutes Café."))
    }

    /// A11: Adressen ohne „www“ und Benutzernamen; fehlende Leerzeichen nach dem Punkt bleiben erlaubt.
    func testAddressesAndUserNamesAreStopped() {
        for text in ["planduo.com", "Schau auf PLANDUO.COM!", "t.me/mara", "Insta: @mara_k", "insta: mara_k", "@mara_k", "mara-kunst.de"] {
            XCTAssertEqual(TextGuard.problem(in: text), .contact, text)
        }
        for text in ["Kaffee.Es wird schön", "p.es. al cinema", "z.B. Museum u.a. Bilder", "Frühstück @ Café Sperl", "Fr./Sa. passt mir",
                     "Kino um 20.15 Uhr, d.h. Programmkino/Café"] {
            XCTAssertNil(TextGuard.problem(in: text), text)
        }
        for person in SampleContent.people {
            for sentence in person.sentences { XCTAssertNil(TextGuard.problem(in: sentence), sentence) }
        }
    }
}

/// A1: Wer 17 ist, bekommt nie ein erwachsenes Geburtsdatum vorgeschlagen und kann sein echtes wählen.
@MainActor
final class BirthDateTests: XCTestCase {
    private let now = Fixed.date(2026, 12, 24)
    private let cal = Fixed.calendar

    func testSuggestionNeverMakesSomeoneAnAdult() {
        XCTAssertEqual(AgeRule.suggestedBirthDate(year: 1989, now: now, calendar: cal), Fixed.date(1989, 7, 1, 0))
        let border = AgeRule.suggestedBirthDate(year: 2008, now: now, calendar: cal)
        XCTAssertEqual(border, Fixed.date(2008, 12, 31, 0))
        XCTAssertFalse(AgeRule.isAdult(birthDate: border, now: now, calendar: cal))
        XCTAssertFalse(AgeRule.isAdult(birthDate: AgeRule.suggestedBirthDate(year: 2015, now: now, calendar: cal), now: now, calendar: cal))
        XCTAssertLessThanOrEqual(AgeRule.suggestedBirthDate(year: 2026, now: Fixed.date(2026, 3, 1), calendar: cal), Fixed.date(2026, 3, 1))
        // Ohne Jahr: weit weg von der Grenze, und nur nach Rückfrage gültig.
        let unknown = AgeRule.suggestedBirthDate(year: nil, now: now, calendar: cal)
        XCTAssertEqual(AgeRule.check(birthDate: unknown, untouched: true, toldYear: nil, now: now, calendar: cal), .confirmDate)
    }

    func testSavingAsksOrRefuses() {
        XCTAssertEqual(AgeRule.check(birthDate: Fixed.date(2008, 12, 31, 0), untouched: false, toldYear: 2008, now: now, calendar: cal), .minor)
        XCTAssertEqual(AgeRule.check(birthDate: Fixed.date(1989, 7, 1, 0), untouched: true, toldYear: 1989, now: now, calendar: cal), .confirmDate)
        XCTAssertEqual(AgeRule.check(birthDate: Fixed.date(2007, 3, 1, 0), untouched: false, toldYear: 2008, now: now, calendar: cal),
                       .confirmYear(told: 2008, now: 2007))
        XCTAssertEqual(AgeRule.check(birthDate: Fixed.date(1989, 3, 1, 0), untouched: false, toldYear: 1989, now: now, calendar: cal), .ok)
    }

    func testSeventeenCannotProposeOrApply() throws {
        let service = SampleDatingService(storeURL: nil, now: now)
        var profile = readyProfile()
        profile.birthDate = Fixed.date(2008, 12, 31, 0)
        service.saveProfile(profile)
        XCTAssertThrowsError(try service.propose(what: "Museum", start: now.addingTimeInterval(86_400), district: "Neubau", plus: false, now: now)) {
            XCTAssertEqual($0 as? DatingError, .notAdult)
        }
        let plan = try XCTUnwrap(service.weekPlans(now: now, cityID: "wien").first)
        XCTAssertThrowsError(try service.apply(to: plan.id, sentence: "Ich bin gern dabei.", plus: false, now: now)) {
            XCTAssertEqual($0 as? DatingError, .notAdult)
        }
    }
}

/// A4, A5: Tageswechsel bei offener App und vergangene Pläne.
@MainActor
final class DayChangeTests: XCTestCase {
    /// In der Zeitzone des Geräts, weil Woche und Beispiel-Pläne damit rechnen.
    private func local(_ day: Int, _ hour: Int, _ minute: Int = 0) throws -> Date {
        try XCTUnwrap(Quota.calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute)))
    }

    func testMidnightFreesTheWeekWithoutRestart() throws {
        let friday = try local(18, 12), sunday = try local(20, 23, 59), monday = try local(21, 0, 1)
        let service = readyService(now: friday)
        let nav = AppNav()
        nav.clock = { sunday }
        nav.tick()
        for plan in service.weekPlans(now: friday, cityID: "wien").suffix(2) {
            try service.apply(to: plan.id, sentence: "Ich bin gern dabei.", plus: false, now: friday)
        }
        XCTAssertEqual(service.applicationsLeft(plus: false, now: nav.now), 0)

        let redraw = expectation(description: "Ansichten rechnen neu")
        withObservationTracking { _ = nav.now } onChange: { redraw.fulfill() }
        nav.clock = { monday }
        nav.tick()
        service.refresh(now: nav.now)
        wait(for: [redraw], timeout: 1)
        XCTAssertEqual(nav.now, monday)
        XCTAssertEqual(service.applicationsLeft(plus: false, now: nav.now), Quota.freeApplications)
        let plans = service.weekPlans(now: nav.now, cityID: "wien")
        XCTAssertFalse(plans.isEmpty)
        XCTAssertTrue(plans.allSatisfy { $0.start > monday })
    }

    /// Einstellungen öffnen und schließen läuft über den Pfad der Seite „Ich“.
    func testSettingsOpenAsPath() {
        let nav = AppNav()
        XCTAssertFalse(nav.showSettings)
        nav.showSettings = true
        nav.showSettings = true
        XCTAssertEqual(nav.mePath, [.settings])
        nav.mePath = []
        XCTAssertFalse(nav.showSettings, "Zurück-Geste schließt auch den Merker")
        nav.showSettings = true
        nav.reset()
        XCTAssertTrue(nav.mePath.isEmpty)
    }

    func testPastPlanStopsCountingAndCanBeRemoved() throws {
        let now = Date(), later = now.addingTimeInterval(2 * 86_400)
        let service = readyService(now: now)
        let old = try service.propose(what: "Museum", start: now.addingTimeInterval(86_400), district: "Neubau", plus: false, now: now)
        XCTAssertTrue(service.addSampleApplications(planID: old.id, now: now))
        XCTAssertEqual(service.waitingApplicationCount(now: now), 2)
        XCTAssertEqual(service.state(of: old, now: now), .applied)
        XCTAssertEqual(service.waitingApplicationCount(now: later), 0)
        XCTAssertEqual(service.state(of: old, now: later), .closed)

        try service.propose(what: "Kino", start: later.addingTimeInterval(86_400), district: "Neubau", plus: false, now: later)
        XCTAssertEqual(service.myPlans(now: later).map(\.what), ["Kino", "Museum"], "Kommende zuerst")
        service.removePastPlan(old.id, now: now)
        XCTAssertNotNil(service.plan(old.id), "Kommende Pläne zieht man zurück, statt sie zu entfernen")
        service.removePastPlan(old.id, now: later)
        XCTAssertNil(service.plan(old.id))
        XCTAssertTrue(service.incoming(for: old.id).isEmpty)
        XCTAssertEqual(service.myPlans(now: later).map(\.what), ["Kino"])
    }

    func testRemovingAPastPlanKeepsItsMeetingReadable() throws {
        let now = Date(), later = now.addingTimeInterval(2 * 86_400)
        let service = readyService(now: now)
        let plan = try service.propose(what: "Museum", start: now.addingTimeInterval(86_400), district: "Neubau", plus: false, now: now)
        service.addSampleApplications(planID: plan.id, now: now)
        try service.accept(applicationID: XCTUnwrap(service.incoming(for: plan.id).first).id, now: now)
        service.removePastPlan(plan.id, now: later)
        XCTAssertTrue(service.myPlans(now: later).isEmpty)
        XCTAssertEqual(service.plan(plan.id)?.what, "Museum")
        XCTAssertEqual(service.meetings.count, 1)
    }

    func testPastApplicationNoLongerWaits() throws {
        let now = Date()
        let service = readyService(now: now)
        let plan = try XCTUnwrap(service.weekPlans(now: now, cityID: "wien").first)
        try service.apply(to: plan.id, sentence: "Ich bin gern dabei.", plus: false, now: now)
        XCTAssertEqual(service.myPendingApplications(now: now).count, 1)
        XCTAssertTrue(service.myPendingApplications(now: plan.start.addingTimeInterval(60)).isEmpty)
        XCTAssertEqual(service.state(of: plan, now: plan.start.addingTimeInterval(60)), .closed)
    }
}

/// A3, A8, A13, A15, A16 und Aussehen: was gespeichert, übernommen und gesagt wird.
@MainActor
final class DataAndTextTests: XCTestCase {
    func testAnswersAreGoneAfterReset() {
        let before = OnboardingStore.load()
        defer { OnboardingStore.save(before) }
        OnboardingStore.save(OnboardingAnswers(values: ["birthYear": "1989", "city": "wien", "seeking": "women", "intent": "serious"]))
        OnboardingStore.reset()
        XCTAssertEqual(OnboardingStore.load(), OnboardingAnswers())
        // Danach schreibt auch die App nichts zurück.
        XCTAssertNil(OnboardingSync.updated(OnboardingStore.load(), with: OnboardingSync.values(me: MyProfile(), filter: PlanFilter())))
    }

    func testRestartedIntroShowsTodaysValues() throws {
        let first = OnboardingAnswers(values: ["birthYear": "1989", "city": "wien", "seeking": "women", "intent": "serious", "welcome": "x"])
        var me = readyProfile()
        me.cityID = "berlin"
        me.intent = .open
        me.birthDate = Fixed.date(1990, 6, 15)
        let values = OnboardingSync.values(me: me, filter: PlanFilter(seeking: .men), calendar: Fixed.calendar)
        let new = try XCTUnwrap(OnboardingSync.updated(first, with: values))
        XCTAssertEqual(new.values, ["birthYear": "1990", "city": "berlin", "seeking": "men", "welcome": "x"], "Die Absicht steht nur im Steckbrief")
        XCTAssertEqual(me.intent, .open)
        XCTAssertNil(OnboardingSync.updated(new, with: values), "Nichts geändert, nichts zu sichern")
        XCTAssertNil(OnboardingSync.updated(OnboardingAnswers(values: ["city": "berlin"]), with: values), "Fragebogen noch nicht fertig")
    }

    /// Fotos, die während des Bearbeitens fertig laden, bleiben.
    func testEditingKeepsPhotosThatArrivedMeanwhile() {
        let service = SampleDatingService(storeURL: nil)
        service.saveProfile(readyProfile())
        var edited = service.me
        edited.firstName = "Kim"
        edited.job = "Köchin"
        edited.cityID = "berlin"
        var loaded = service.me
        loaded.photoFiles = ["neu"]
        service.saveProfile(loaded)
        service.saveBasics(edited)
        XCTAssertEqual(service.me.photoFiles, ["neu"])
        XCTAssertEqual([service.me.firstName, service.me.job, service.me.cityID], ["Kim", "Köchin", "berlin"])
    }

    /// Ein Satz mit Kontaktdaten wird nicht gesichert, der letzte passende Stand bleibt.
    func testSentenceWithContactDataIsNotSaved() {
        let service = SampleDatingService(storeURL: nil)
        var profile = readyProfile()
        profile.sentences = ["Ich mag Märkte.", "", ""]
        service.saveProfile(profile)
        profile.sentences = ["Insta: @mara_k", "www.example.org", "Ich suche etwas Ernstes."]
        service.saveProfile(profile)
        XCTAssertEqual(service.me.sentences, ["Ich mag Märkte.", "", "Ich suche etwas Ernstes."])
    }

    /// Berlin, „Frauen“: Lena und Paula blockiert, also bleibt niemand; ohne Filter rücken andere nach.
    func testSampleApplicantsSkipBlockedPeopleFirst() throws {
        let now = Date()
        let service = readyService(now: now)
        service.applyOnboarding(cityID: "berlin", seeking: "women")
        service.block(personID: SampleContent.lena)
        service.block(personID: SampleContent.paula)
        let plan = try service.propose(what: "Museum", start: now.addingTimeInterval(86_400), district: "Mitte", plus: false, now: now)
        XCTAssertFalse(service.addSampleApplications(planID: plan.id, now: now))
        XCTAssertTrue(service.incoming(for: plan.id).isEmpty)
        service.setFilter(PlanFilter())
        XCTAssertTrue(service.addSampleApplications(planID: plan.id, now: now))
        XCTAssertEqual(service.incoming(for: plan.id).map(\.applicantID), [SampleContent.tarek, SampleContent.jan])
    }

    func testRemindersAreRewrittenAfterALanguageChange() {
        let now = Fixed.date(2026, 12, 22)
        func meeting(_ start: Date) -> Meeting {
            Meeting(id: UUID(), planID: UUID(), partnerID: UUID(), start: start, status: .agreed, cancelledAt: nil,
                    extensionByMe: false, extensionByPartner: false, messages: [])
        }
        let planned = meeting(Fixed.date(2026, 12, 26)), off = meeting(Fixed.date(2026, 12, 26)), past = meeting(Fixed.date(2026, 12, 20))
        let ids = Set([planned, past].map(CheckIn.id(for:)))
        let all = [planned, off, past]
        XCTAssertEqual(Companion.toRewrite(all, scheduled: ids, savedLanguage: "de", language: "pl", now: now), [planned])
        XCTAssertTrue(Companion.toRewrite(all, scheduled: ids, savedLanguage: "pl", language: "pl", now: now).isEmpty)

        let before = UserDefaults.standard.string(forKey: AppLang.key)
        defer { UserDefaults.standard.set(before, forKey: AppLang.key) }
        UserDefaults.standard.set("de", forKey: AppLang.key)
        let german = T("checkin.body")
        UserDefaults.standard.set("pl", forKey: AppLang.key)
        XCTAssertNotEqual(T("checkin.body"), german)
    }

    /// Die Texte nennen die Stunden, nach denen das Gespräch wirklich schließt.
    func testChatTextsFollowTheExtension() {
        var m = Meeting(id: UUID(), planID: UUID(), partnerID: UUID(), start: .now, status: .agreed, cancelledAt: nil,
                        extensionByMe: false, extensionByPartner: false, messages: [])
        XCTAssertEqual(ChatRule.hours(m), 48)
        m.extensionByMe = true
        XCTAssertEqual(ChatRule.hours(m), 48)
        m.extensionByPartner = true
        XCTAssertEqual(ChatRule.hours(m), 96)
        for code in AppLang.codes {
            let table = CoreWording.strings(in: .main, language: code)
            for key in ["chat.note", "chat.closed.body"] { XCTAssertFalse(table[key]?.contains("48") ?? true, "\(code) \(key)") }
        }
    }

    /// Einwilligung und Datenblatt nennen Geräte-Kennung und Land; kein pauschales „nicht gespeichert“ zum Selfie.
    func testPrivacyTextsNameWhatIsSent() throws {
        let id = ["de": "Kennung", "en": "device ID", "fr": "identifiant", "es": "identificador", "it": "identificativo", "pt": "identificador",
                  "nl": "apparaat-ID", "pl": "identyfikator"]
        let country = ["de": "Land", "en": "country", "fr": "pays", "es": "país", "it": "Paese", "pt": "país", "nl": "land", "pl": "kraj"]
        for code in AppLang.codes {
            let table = CoreWording.strings(in: .main, language: code)
            for key in ["core.consent.details.text", "sheet.ai.4"] {
                let text = try XCTUnwrap(table[key], "\(code) \(key)")
                XCTAssertTrue(text.contains(try XCTUnwrap(id[code])), "\(code) \(key)")
                XCTAssertTrue(text.contains(try XCTUnwrap(country[code])), "\(code) \(key)")
            }
        }
        XCTAssertFalse(CoreWording.strings(in: .main, language: "de")["verify.intro.sent"]?.contains("wird nicht gespeichert") ?? true)
    }

    func testCoreScreensUseTheFontAndPageOfTheApp() {
        XCTAssertEqual(AppRecipe.theme.typeface, Theme.Typeface(regular: "Inter", strong: "Inter"))
        XCTAssertNotNil(AppRecipe.theme.page)
        XCTAssertNotNil(UIFont(name: "Inter", size: 17) ?? UIFont.fontNames(forFamilyName: "Inter").first.flatMap { UIFont(name: $0, size: 17) })
    }
}

/// Texte: alle Sprachen vollständig, Kern-Seiten in der App-Sprache, auf Deutsch durchgehend „Sie“.
final class WordingTests: XCTestCase {
    private func table(_ code: String) -> [String: String] { CoreWording.strings(in: .main, language: code) }

    private func placeholders(_ text: String) -> [String] {
        let regex = try? NSRegularExpression(pattern: #"%(\d\$)?[@d]"#)
        let ns = text as NSString
        return (regex?.matches(in: text, range: NSRange(location: 0, length: ns.length)) ?? []).map { ns.substring(with: $0.range) }.sorted()
    }

    func testAllLanguagesHaveTheSameKeysAndPlaceholders() {
        let german = table("de")
        XCTAssertGreaterThan(german.count, 300)
        for code in AppLang.codes {
            let other = table(code)
            XCTAssertEqual(Set(other.keys), Set(german.keys), code)
            for (key, text) in german { XCTAssertEqual(placeholders(other[key] ?? ""), placeholders(text), "\(code) \(key)") }
        }
    }

    func testPlusPageSaysThePriceIsTheSameForEveryone() {
        for code in AppLang.codes {
            XCTAssertFalse(table(code)["plus.samePrice"]?.isEmpty ?? true, code)
        }
        XCTAssertTrue(table("de")["plus.samePrice"]?.contains("für alle gleich") ?? false)
    }

    func testGermanAddressesPeopleFormallyEverywhere() {
        let informal: Set<String> = ["du", "dich", "dir", "dein", "deine", "deinen", "deinem", "deiner", "deines", "euch", "euer", "eure"]
        let core = CoreWording.table("de")
        XCTAssertGreaterThan(core.count, 100, "Kern-Texte nicht gefunden")
        for (key, text) in table("de").merging(core, uniquingKeysWith: { a, _ in a }) {
            let words = Set(text.lowercased().split { !$0.isLetter }.map(String.init))
            XCTAssertTrue(words.isDisjoint(with: informal), "\(key): \(text)")
        }
    }

    func testCoreTextsFollowTheChosenLanguage() {
        XCTAssertEqual(CoreWording.table("pl")["consent.agree"], table("pl")["core.consent.agree"])
        XCTAssertNotEqual(CoreWording.table("fr")["paywall.restore"], CoreWording.table("de")["paywall.restore"])
        for code in AppLang.codes {
            for (key, text) in CoreWording.table(code) { XCTAssertFalse(text.contains("Premium"), "\(code) \(key): \(text)") }
        }
    }

    func testPluralForms() {
        XCTAssertEqual([0, 1, 2, 5].map { Plural.form($0, language: "de") }, ["other", "one", "other", "other"])
        XCTAssertEqual([0, 1, 2].map { Plural.form($0, language: "fr") }, ["one", "one", "other"])
        XCTAssertEqual([1, 2, 4, 5, 12, 14, 21, 22, 112].map { Plural.form($0, language: "pl") },
                       ["one", "few", "few", "other", "other", "other", "other", "few", "other"])
    }

    /// Wer eine Mehrzahl hat, hat alle drei Formen: Sonst stünde auf Polnisch der Schlüssel da.
    func testPluralTextsAreComplete() {
        for code in AppLang.codes {
            let keys = Set(table(code).keys)
            for key in keys where key.hasSuffix(".one") {
                let base = String(key.dropLast(".one".count))
                XCTAssertTrue(keys.contains(base + ".other") && keys.contains(base + ".few"), "\(code) \(base)")
            }
        }
    }

    /// Solange es keine echten Mitglieder gibt, ist nichts zu kaufen, auch nicht in der Begrüßung. Wer den Schalter umlegt,
    /// soll hier bewusst vorbeikommen (Hürde H2 in SOLL.md).
    func testPlusIsNotForSaleYet() {
        XCTAssertFalse(AppRecipe.plusIsForSale)
        XCTAssertFalse(AppRecipe.sellsPlus)
        for code in AppLang.codes {
            XCTAssertFalse(table(code)["plus.locked"]?.isEmpty ?? true, code)
            let core = CoreWording.table(code)
            for key in ["onboarding.price.nofree", "onboarding.price.nofree.trial", "onboarding.price.nofree.unknown"] {
                XCTAssertEqual(core[key], table(code)["core.onboarding.price.locked"], "\(code) \(key)")
            }
        }
        // Nur das iPhone SE bekommt flachere Bilder und die Preise weiter oben.
        XCTAssertTrue(PlusFit.isShort(screen: 667))
        XCTAssertFalse(PlusFit.isShort(screen: 844))
        XCTAssertLessThan(PlusFit.stripHeight(screen: 667), PlusFit.stripHeight(screen: 844))
        let planned = PlusOffer.planned(AppRecipe.config.subscriptions)
        XCTAssertEqual(planned.map(\.isYear), [true, false])
        XCTAssertTrue(planned.allSatisfy { $0.product == nil }, "Geplante Preise lassen sich nicht kaufen")
    }

    func testPaywallSaysThatThereAreNoRealMembersYet() {
        XCTAssertEqual(AppRecipe.paywall(largeText: false).subheadline, T("paywall.preview"))
        XCTAssertTrue(AppRecipe.paywall(largeText: true).freeNote?.contains(T("paywall.preview")) == true)
        XCTAssertNil(AppRecipe.config.subscriptions.weeklyID)
    }
}

/// Ortsbilder: Sie dürfen nie fehlen und müssen zum Text des Plans passen.
@MainActor
final class PlaceTests: XCTestCase {
    func testEverySuggestionHasItsPictureInEveryLanguage() {
        let expected: [PlaceMotif] = [.market, .museum, .park, .cafe, .reading, .ice]
        for code in AppLang.codes {
            let table = CoreWording.strings(in: .main, language: code)
            for (key, motif) in zip(ProposeView.suggestionKeys, expected) {
                XCTAssertEqual(PlaceMotif.of(table[key] ?? ""), motif, "\(code) \(key): \(table[key] ?? "")")
            }
        }
    }

    /// Auch die Beispiel-Pläne: Text vorhanden und in jeder Sprache dasselbe Bild wie auf Deutsch.
    func testEverySamplePlanHasItsPictureInEveryLanguage() throws {
        let german = CoreWording.strings(in: .main, language: "de")
        for key in SampleContent.planKeys + ["demo.plan"] {
            let motif = PlaceMotif.of(try XCTUnwrap(german[key], key))
            XCTAssertNotEqual(motif, .street, key)
            for code in AppLang.codes {
                let text = try XCTUnwrap(CoreWording.strings(in: .main, language: code)[key], "\(code) \(key)")
                XCTAssertEqual(PlaceMotif.of(text), motif, "\(code) \(key): \(text)")
            }
        }
    }

    func testSamplePeopleSpeakEveryLanguage() {
        for code in AppLang.codes {
            let table = CoreWording.strings(in: .main, language: code)
            for person in SampleContent.people {
                let name = person.firstName.lowercased()
                for key in ["person.\(name).job", "person.\(name).1", "person.\(name).2", "person.\(name).3", "ask.\(name)"] {
                    XCTAssertFalse(table[key]?.isEmpty ?? true, "\(code) \(key)")
                }
            }
        }
    }

    func testWhatStandsBeforeTheCommaDecides() {
        XCTAssertEqual(PlaceMotif.of("Lesung im Literaturhaus, danach ein Glas"), .reading)
        XCTAssertEqual(PlaceMotif.of("Eislaufen am Rathausplatz"), .ice)
        XCTAssertEqual(PlaceMotif.of("Mauerpark-Flohmarkt, danach Currywurst"), .market)
        XCTAssertEqual(PlaceMotif.of("Erst treffen, dann Kaffee"), .cafe)
        XCTAssertEqual(PlaceMotif.of("Etwas ganz anderes"), .street)
        XCTAssertEqual(PlaceMotif.of(""), .street)
    }

    /// Jeder Ausschnitt füllt seinen Rahmen ohne Lücke und zeigt die Mitte seines Fensters, auf kleinen wie auf großen iPhones.
    func testEveryCropFillsItsFrame() {
        for width in [320, 393, 440] as [CGFloat] {
            let frames: [PlaceCrop: [CGSize]] = [
                .tall: [CGSize(width: width, height: 424), CGSize(width: width, height: 300)], .head: [CGSize(width: width, height: min(300, width * 0.7))],
                .wide: [CGSize(width: width - 40, height: 162), CGSize(width: width - 40, height: 266)],
                .small: [CGSize(width: 112, height: 72), CGSize(width: 104, height: 76)],
                .strip: [CGSize(width: (width - 64) / 5, height: 120)]
            ]
            for crop in PlaceCrop.allCases {
                for frame in frames[crop] ?? [] {
                    for motif in PlaceMotif.allCases {
                        let place = crop.placed(motif, in: frame)
                        let name = "\(motif) \(crop) \(frame)"
                        XCTAssertLessThanOrEqual(place.minX, 0.01, name)
                        XCTAssertLessThanOrEqual(place.minY, 0.01, name)
                        XCTAssertGreaterThanOrEqual(place.maxX, frame.width - 0.01, name)
                        XCTAssertGreaterThanOrEqual(place.maxY, frame.height - 0.01, name)
                        XCTAssertEqual(place.width / place.height, PlaceCrop.drawing.width / PlaceCrop.drawing.height, accuracy: 0.001, name)
                    }
                }
            }
        }
    }

    /// Wächst das Bild der Woche, bleibt der freie Platz rechts im Bild; weg fällt nur Kulisse links.
    func testTheWideCropAlwaysKeepsTheFreeSeat() {
        for width in [375, 393, 440] as [CGFloat] {
            for height in [162, 186, 266] as [CGFloat] {
                let frame = CGSize(width: width - 2 * Palette.margin, height: height)
                for motif in PlaceMotif.allCases {
                    let place = PlaceCrop.wide.placed(motif, in: frame)
                    let scale = place.width / PlaceCrop.drawing.width
                    XCTAssertEqual(place.maxX, frame.width, accuracy: 0.01, "\(motif) \(frame)")
                    // Der linke Rand liegt höchstens dort, wo der hohe Ausschnitt mit beiden Dingen beginnt.
                    XCTAssertLessThanOrEqual(-place.minX / scale, 395, "\(motif) \(frame)")
                }
            }
        }
    }

    /// Zurück und Menü liegen im Kopf auf Himmel: Das Bild hängt an der Oberkante seines Fensters.
    func testTheHeadKeepsItsSkyForTheButtons() {
        for width in [375, 393, 440] as [CGFloat] {
            let frame = CGSize(width: width, height: min(300, width * 0.7))
            for motif in PlaceMotif.allCases {
                let place = PlaceCrop.head.placed(motif, in: frame)
                let scale = place.width / PlaceCrop.drawing.width
                XCTAssertEqual(-place.minY / scale, PlaceCrop.head.window(motif).minY, accuracy: 0.5, "\(motif) \(width)")
            }
        }
    }

    func testEveryWindowLiesInTheDrawing() {
        let drawing = CGRect(origin: .zero, size: PlaceCrop.drawing)
        for crop in PlaceCrop.allCases {
            for motif in PlaceMotif.allCases { XCTAssertTrue(drawing.contains(crop.window(motif)), "\(motif) \(crop)") }
        }
    }

    func testEveryPictureExistsAndHasTheSizeOfTheDrawing() throws {
        for motif in PlaceMotif.allCases {
            for light in DayLight.allCases {
                for full in [false, true] {
                    let name = motif.imageName(light, full: full)
                    let image = try XCTUnwrap(UIImage(named: name), name)
                    XCTAssertEqual(image.size.width / image.size.height, PlaceCrop.drawing.width / PlaceCrop.drawing.height, accuracy: 0.01, name)
                }
            }
        }
    }

    /// Die Plus-Seite schreibt die Zahlen als Wort. Ändert sich das Kontingent, müssen die Sätze mit.
    func testPlusTextsMatchTheQuota() {
        XCTAssertEqual([Quota.plusApplications, Quota.freeApplications], [5, 2])
        XCTAssertEqual([Quota.plusPlans, Quota.freePlans], [3, 1])
        XCTAssertEqual(Quota.freeAdvicePerMonth, 1)
    }

    #if DEBUG
    /// Die Zustimmung zeigt auf den Bildschirmfotos drei verschiedene Bilder.
    func testScreenshotPhotosAreThreeDifferentPictures() {
        let names = [SampleContent.selfieName] + SampleContent.photoNames
        XCTAssertEqual(Set(names).count, 3)
        for name in names { XCTAssertNotNil(UIImage(named: name), name) }
    }
    #endif

    func testTheSkyFollowsTheClock() {
        let cal = Fixed.calendar
        XCTAssertEqual(DayLight.of(Fixed.date(2026, 12, 19, 11, 30), calendar: cal), .day)
        XCTAssertEqual(DayLight.of(Fixed.date(2026, 12, 19, 16, 0), calendar: cal), .dusk)
        XCTAssertEqual(DayLight.of(Fixed.date(2026, 12, 19, 19, 0), calendar: cal), .night)
        XCTAssertEqual(DayLight.of(Fixed.date(2026, 12, 19, 5, 59), calendar: cal), .night)
    }

    func testEverySamplePersonHasAPortrait() throws {
        for var person in SampleContent.people {
            let name = try XCTUnwrap(person.portrait, person.firstName)
            XCTAssertNotNil(UIImage(named: name), name)
            // Ein gezeichnetes Porträt steht nur für erfundene Personen, nie für ein echtes Mitglied.
            person.isSample = false
            XCTAssertNil(person.portrait)
        }
    }

    /// Im Dunkeln steht überall die Nachtfassung, im Hellen folgt das Licht der Uhrzeit.
    func testDarkAppearanceShowsTheNightPictures() {
        for light in DayLight.allCases {
            XCTAssertEqual(light.shown(inDark: true), .night)
            XCTAssertEqual(light.shown(inDark: false), light)
        }
    }

    func testEmptyFilterPageCountsTheHiddenPlans() {
        let now = Date()
        let service = SampleDatingService(storeURL: nil, now: now)
        XCTAssertEqual(service.hiddenByFilter(now: now, cityID: "wien"), 0)
        let all = service.weekPlans(now: now, cityID: "wien").count
        service.setFilter(PlanFilter(seeking: .everyone, minAge: 70, maxAge: 80))
        XCTAssertEqual(service.hiddenByFilter(now: now, cityID: "wien"), all)
    }

    func testRestoreSaysWhatHappenedOnlyWhenNeeded() {
        XCTAssertNil(RestoreText.of(.restored))
        XCTAssertNil(RestoreText.of(.cancelled))
        XCTAssertNotEqual(RestoreText.of(.notFound)?.title, RestoreText.of(.unreachable)?.title)
    }
}
