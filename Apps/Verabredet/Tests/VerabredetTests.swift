import XCTest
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

/// Steckbrief, mit dem man vorschlagen und sich bewerben darf.
private func readyProfile(photos: [String] = []) -> MyProfile {
    var p = MyProfile()
    p.firstName = "Alex"
    p.birthDate = Date(timeIntervalSince1970: 500_000_000)
    p.photoFiles = photos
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

    /// Die erste Fassung legte dem Nutzer Bewerbungen, einen Plan und ein Treffen in den Mund: beim Update weg, Eigenes bleibt.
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

    func testOnboardingAnswersAreApplied() {
        let service = SampleDatingService(storeURL: nil)
        service.applyOnboarding(cityID: "berlin", intent: "open", seeking: "men")
        XCTAssertEqual(service.me.cityID, "berlin")
        XCTAssertEqual(service.me.intent, .open)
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

    func testStarterAloneIsNotASentence() {
        XCTAssertFalse(ApplicationText.isValid(T("apply.start2") + " "))
        XCTAssertTrue(ApplicationText.isValid(T("apply.start2") + " ein gutes Café."))
    }

    func testBirthDateIsOnlySuggestedWithinTheAgeLimit() {
        let now = Fixed.date(2026, 12, 22), cal = Fixed.calendar
        XCTAssertEqual(AgeRule.suggestedBirthDate(year: 1989, now: now, calendar: cal), Fixed.date(1989, 7, 1, 0))
        XCTAssertTrue(AgeRule.isAdult(birthDate: AgeRule.suggestedBirthDate(year: 2015, now: now, calendar: cal), now: now, calendar: cal))
        XCTAssertTrue(AgeRule.isAdult(birthDate: AgeRule.suggestedBirthDate(year: nil, now: now, calendar: cal), now: now, calendar: cal))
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

    func testPaywallSaysThatThereAreNoRealMembersYet() {
        XCTAssertEqual(AppRecipe.paywall(largeText: false).subheadline, T("paywall.preview"))
        XCTAssertTrue(AppRecipe.paywall(largeText: true).freeNote?.contains(T("paywall.preview")) == true)
        XCTAssertNil(AppRecipe.config.subscriptions.weeklyID)
    }
}
