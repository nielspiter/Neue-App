import XCTest
import UIKit
import PhotoCore
@testable import Verabredet

/// Nachprüfung vom 27.12.2026 (N1 bis N13): je Mangel ein Test, der ohne die Änderung scheitert.
private enum Clock {
    static func calendar(_ zone: String) -> Calendar {
        var cal = Calendar(identifier: .gregorian)
        cal.firstWeekday = 2
        cal.minimumDaysInFirstWeek = 4
        cal.timeZone = TimeZone(identifier: zone)!
        return cal
    }

    static let vienna = calendar("Europe/Vienna")
    static let london = calendar("Europe/London")

    static func date(_ y: Int, _ m: Int, _ d: Int, _ h: Int = 12, _ min: Int = 0, _ cal: Calendar = vienna) -> Date {
        cal.date(from: DateComponents(year: y, month: m, day: d, hour: h, minute: min))!
    }
}

/// Das iPhone steht während `body` in einer anderen Zeitzone.
private func traveling<R>(to zone: String, _ body: () throws -> R) rethrows -> R {
    let before = ProcessInfo.processInfo.environment["TZ"]
    setenv("TZ", zone, 1)
    NSTimeZone.resetSystemTimeZone()
    defer {
        if let before { setenv("TZ", before, 1) } else { unsetenv("TZ") }
        NSTimeZone.resetSystemTimeZone()
    }
    return try body()
}

private func adult(photos: [String] = []) -> MyProfile {
    var p = MyProfile()
    p.firstName = "Alex"
    p.birthDate = Clock.date(1990, 6, 15)
    p.photoFiles = photos
    p.intent = .serious
    return p
}

private func meeting(_ plan: DatePlan, with partner: UUID = SampleContent.mara) -> Meeting {
    Meeting(id: UUID(), planID: plan.id, partnerID: partner, start: plan.start, status: .agreed, cancelledAt: nil,
            extensionByMe: false, extensionByPartner: false, messages: [])
}

private func plan(_ start: Date, city: String = "wien", minutes: Int = 120) -> DatePlan {
    DatePlan(id: UUID(), ownerID: SampleContent.mara, what: "Flohmarkt, danach Kaffee", start: start, cityID: city, district: "Wieden",
             durationMinutes: minutes, createdAt: start.addingTimeInterval(-86_400), status: .open)
}

/// N1: Der Kern liest das Änderungsdatum gespeicherter Ergebnisse, die App ihre Einstellungen.
final class PrivacyFileTests: XCTestCase {
    func testPrivacyFileNamesBothReasons() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let file = try XCTUnwrap(PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        let types = try XCTUnwrap(file["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        func reasons(_ category: String) -> [String] {
            types.first { $0["NSPrivacyAccessedAPIType"] as? String == category }?["NSPrivacyAccessedAPITypeReasons"] as? [String] ?? []
        }
        XCTAssertEqual(reasons("NSPrivacyAccessedAPICategoryUserDefaults"), ["CA92.1", "1C8F.1"])
        XCTAssertEqual(reasons("NSPrivacyAccessedAPICategoryFileTimestamp"), ["C617.1"])
    }
}

/// N2: Termine gelten in der Zeitzone der Stadt.
@MainActor
final class CityTimeTests: XCTestCase {
    func testThreeInViennaStaysThreeInLondon() {
        let p = plan(Clock.date(2027, 1, 30, 15))
        for zone in ["Europe/Vienna", "Europe/London", "America/New_York", "Asia/Tokyo"] {
            traveling(to: zone) {
                XCTAssertEqual(p.local.timeText, "15:00", zone)
                XCTAssertEqual(p.local.dayPlain, "30", zone)
                XCTAssertTrue(PlanText.when(p, now: Clock.date(2027, 1, 28)).hasSuffix("15:00"), zone)
                XCTAssertTrue(Companion.shareText(meeting: meeting(p), plan: p, partner: nil).contains("15:00"), zone)
                XCTAssertTrue(Companion.shareText(meeting: meeting(p), plan: p, partner: nil).contains("17:00"), "Rückmeldung, \(zone)")
            }
        }
    }

    /// Sommerzeit beginnt am 28.3.2027 und endet am 31.10.2027.
    func testBothDaysOfTheClockChange() {
        for (month, day) in [(3, 27), (3, 28), (10, 30), (10, 31)] {
            let p = plan(Clock.date(2027, month, day, 15))
            traveling(to: "Europe/London") {
                XCTAssertEqual(p.local.timeText, "15:00", "\(day).\(month).")
                XCTAssertEqual(CheckIn.components(for: meeting(p), calendar: p.calendar).hour, 17, "\(day).\(month).")
            }
        }
        // Über die Umstellung hinweg: 25 Stunden an einem Tag, und der Plan steht trotzdem um 11:30 in der Auswahl.
        let slots = ProposeView.quickSlots(now: Clock.date(2027, 10, 28), calendar: Cities.vienna.calendar)
        XCTAssertEqual(slots.map { $0.at(Cities.vienna.calendar).timeText }, ["18:00", "11:30", "15:00"])
        let sunday = ProposeView.next(weekday: 1, hour: 14, minute: 0, now: Clock.date(2027, 10, 28), calendar: Cities.vienna.calendar)
        XCTAssertEqual(sunday, Clock.date(2027, 10, 31, 14))
    }

    /// Ohne Zeitzone meint die Mitteilung die Uhr des iPhones und käme in London eine Stunde zu spät.
    func testReminderCarriesTheZoneOfTheCity() throws {
        let p = plan(Clock.date(2027, 1, 30, 15))
        let parts = traveling(to: "Europe/London") { CheckIn.components(for: meeting(p), calendar: p.calendar) }
        XCTAssertEqual(parts.timeZone?.identifier, "Europe/Vienna")
        XCTAssertEqual([parts.year, parts.month, parts.day, parts.hour, parts.minute], [2027, 1, 30, 17, 0])
        XCTAssertEqual(parts.date, CheckIn.date(for: meeting(p)))
        XCTAssertEqual(Clock.london.component(.hour, from: try XCTUnwrap(parts.date)), 16)
    }

    func testProposingWhileTravelingMeansTheCity() {
        let service = SampleDatingService(storeURL: nil)
        service.saveProfile(adult())
        XCTAssertEqual(service.cityCalendar.timeZone.identifier, "Europe/Vienna")
        traveling(to: "Europe/London") {
            let slots = ProposeView.quickSlots(now: Clock.date(2027, 1, 28), calendar: service.cityCalendar)
            XCTAssertEqual(slots.last, Clock.date(2027, 1, 30, 15), "15:00 in Wien, nicht 15:00 in London")
        }
        // Auch die Beispiel-Woche hängt nicht daran, wo das iPhone gerade ist.
        let now = Clock.date(2027, 1, 28)
        let weeks = ["Europe/Vienna", "America/New_York"].map { zone in
            traveling(to: zone) { SampleDatingService(storeURL: nil, now: now).weekPlans(now: now, cityID: "wien").map(\.start) }
        }
        XCTAssertFalse(weeks[0].isEmpty)
        XCTAssertEqual(weeks[0], weeks[1])
    }

    func testAwayFromTheCityTheAppSaysWhoseTimeItIs() throws {
        let date = Clock.date(2027, 1, 30, 15)
        XCTAssertNil(try Cities.vienna.timeNote(at: date, device: XCTUnwrap(TimeZone(identifier: "Europe/Berlin"))))
        let note = try XCTUnwrap(Cities.vienna.timeNote(at: date, device: XCTUnwrap(TimeZone(identifier: "Europe/London"))))
        XCTAssertTrue(note.contains("Wien"), note)
    }
}

/// N5: Alter nach dem genauen Datum am heutigen Tag, kein Weg an der Sperre vorbei.
@MainActor
final class ExactAgeTests: XCTestCase {
    private let cal = Clock.vienna

    func testBirthdayTodayAndTomorrow() {
        let now = Clock.date(2026, 12, 27, 0, 1)
        XCTAssertTrue(AgeRule.isAdult(birthDate: Clock.date(2008, 12, 27, 23), now: now, calendar: cal), "heute 18")
        XCTAssertFalse(AgeRule.isAdult(birthDate: Clock.date(2008, 12, 28, 0), now: Clock.date(2026, 12, 27, 23, 59), calendar: cal), "morgen 18")
        XCTAssertTrue(AgeRule.isAdult(birthDate: Clock.date(2008, 12, 26), now: now, calendar: cal), "gestern 18")
    }

    func testBornOnTheTwentyNinthOfFebruary() {
        let birth = Clock.date(2008, 2, 29)
        XCTAssertFalse(AgeRule.isAdult(birthDate: birth, now: Clock.date(2026, 2, 28, 23, 59), calendar: cal))
        XCTAssertTrue(AgeRule.isAdult(birthDate: birth, now: Clock.date(2026, 3, 1, 0), calendar: cal))
        XCTAssertEqual(AgeRule.age(birthDate: birth, now: Clock.date(2028, 2, 28), calendar: cal), 19)
        XCTAssertEqual(AgeRule.age(birthDate: birth, now: Clock.date(2028, 2, 29), calendar: cal), 20)
    }

    /// Am Anfang wird nur das Jahr gefragt. Wer in diesem Jahr 18 wird, muss das genaue Datum nennen.
    func testTheYearAloneNeverOpensTheDoor() {
        let now = Clock.date(2026, 12, 27)
        XCTAssertEqual(AgeRule.door(toldYear: 2008, birthDate: nil, now: now, calendar: cal), .askDate)
        XCTAssertEqual(AgeRule.door(toldYear: 2015, birthDate: nil, now: now, calendar: cal), .askDate)
        XCTAssertEqual(AgeRule.door(toldYear: 2007, birthDate: nil, now: now, calendar: cal), .open)
        XCTAssertEqual(AgeRule.door(toldYear: 2008, birthDate: Clock.date(2008, 12, 27), now: now, calendar: cal), .open)
        XCTAssertEqual(AgeRule.door(toldYear: 2008, birthDate: Clock.date(2008, 12, 28), now: now, calendar: cal), .locked)
        XCTAssertEqual(AgeRule.door(toldYear: 1980, birthDate: Clock.date(2008, 12, 28), now: now, calendar: cal), .locked, "Das genaue Datum zählt")
        XCTAssertEqual(AgeRule.door(toldYear: 2008, birthDate: Clock.date(2008, 12, 28), now: Clock.date(2026, 12, 28, 0, 1), calendar: cal), .open)
    }

    func testNoPhotoCheckWithoutTheExactDate() {
        let now = Date()
        let job = CheckJob(mode: .verify, photos: [], photoFiles: ["a"], profilePhotos: ["a"])
        var me = adult(photos: ["a"])
        XCTAssertNotNil(job.allowed(for: me, now: now))
        me.birthDate = nil
        XCTAssertNil(job.allowed(for: me, now: now), "ohne Datum")
        me.birthDate = Calendar.current.date(byAdding: .year, value: -17, to: now)
        XCTAssertNil(job.allowed(for: me, now: now), "mit 17")
        me.birthDate = Calendar.current.date(byAdding: .day, value: 1, to: Calendar.current.date(byAdding: .year, value: -18, to: now)!)
        XCTAssertNil(job.allowed(for: me, now: now), "morgen 18")
    }

    /// Auch wer das Datum erst nach einer Anfrage ändert, kommt nicht weiter.
    func testAMinorCannotAcceptGetAcceptedOrBeVerified() throws {
        let now = Date()
        let service = SampleDatingService(storeURL: nil, now: now)
        service.saveProfile(adult(photos: ["a"]))
        let theirs = try XCTUnwrap(service.weekPlans(now: now, cityID: "wien").first)
        try service.apply(to: theirs.id, sentence: "Ich bin gern dabei.", plus: true, now: now)
        let mine = try service.propose(what: "Museum", start: now.addingTimeInterval(86_400), district: "Neubau", plus: true, now: now)
        XCTAssertTrue(service.addSampleApplications(planID: mine.id, now: now))
        var young = service.me
        young.birthDate = Calendar.current.date(byAdding: .year, value: -17, to: now)
        service.saveProfile(young)

        let incoming = try XCTUnwrap(service.incoming(for: mine.id).first)
        XCTAssertThrowsError(try service.accept(applicationID: incoming.id, now: now)) { XCTAssertEqual($0 as? DatingError, .notAdult) }
        let sent = try XCTUnwrap(service.myApplication(for: theirs.id))
        XCTAssertThrowsError(try service.addSampleAcceptance(applicationID: sent.id, now: now)) { XCTAssertEqual($0 as? DatingError, .notAdult) }
        XCTAssertTrue(service.meetings.isEmpty)
        let output = CheckOutput(mode: "verify", usable: true,
                                 verification: .init(status: "confirmed", confidence: .high, compared: [.init(photo: 1, match: "same_person", reason: "")],
                                                     strongFilter: false, lightOk: true, retakeTip: ""), photoAdvice: [], note: "")
        service.record(output, mode: .verify, checked: ["a"], now: now)
        XCTAssertNil(service.me.verification)
    }

    /// Der Geburtstag ist ein Tag: Eine Reise macht niemanden einen Tag älter.
    func testBirthdayKeepsItsDayWhenTraveling() throws {
        let service = SampleDatingService(storeURL: nil)
        var me = adult()
        let today = Calendar.current
        me.birthDate = today.date(from: DateComponents(year: 2008, month: 12, day: 28, hour: 0))
        service.saveProfile(me)
        let saved = try XCTUnwrap(service.me.birthDate)
        XCTAssertEqual(today.dateComponents([.month, .day, .hour], from: saved), DateComponents(month: 12, day: 28, hour: 12))
        var west = today
        west.timeZone = try XCTUnwrap(TimeZone(secondsFromGMT: today.timeZone.secondsFromGMT(for: saved) - 9 * 3_600))
        XCTAssertEqual(west.component(.day, from: saved), 28)
    }
}

/// N3: Nachnamen, Nummern und Adressen fallen auf, bevor andere sie sehen.
@MainActor
final class VisibleFieldTests: XCTestCase {
    func testLastNamesAreAskedAbout() {
        for name in ["Anna Müller", "Max Mustermann", "Anna Maria Huber", "Sofia García López", "Jan de Vries", "Anna Maria-Schmidt"] {
            XCTAssertTrue(NameGuard.mayHoldLastName(name), name)
        }
        for name in ["Anna", "Anna Maria", "Anne-Marie", "Jean-Luc", "Hans Peter", "José María", "Anna M.", "Małgorzata", "  Kim  ", ""] {
            XCTAssertFalse(NameGuard.mayHoldLastName(name), name)
        }
    }

    func testStreetAddressesAreStoppedBeforeAnAgreementOnly() {
        for text in ["Ich wohne in der Neubaugasse 12", "Karl-Marx-Allee 34a, 3. Stock", "Treffen wir uns Mariahilfer Straße 45", "Hauptstr. 7",
                     "12 rue Mouffetard", "rue de la Paix 5", "Calle Mayor 12", "Via Garibaldi 8", "Rua Augusta 24", "Keizersgracht 120",
                     "ul. Długa 5", "221 Baker Street", "1040 Wien", "10115 Berlin"] {
            XCTAssertEqual(TextGuard.problem(in: text), .address, text)
            XCTAssertNil(TextGuard.problem(in: text, allowsContact: true), text)
        }
        for text in ["Café am Karlsplatz", "Rathausplatz 18 Uhr", "Rathausplatz, 18:00", "Donauufer 5 km", "Spaziergang im Park um 14:00", "Museum, 2 Stunden",
                     "Rendez-vous rue Mouffetard", "Ich nehme 2 Karten für Reihe 12", "Naschmarkt, dann Kaffee um 3", "Heimweg 20 Minuten"] {
            XCTAssertNil(TextGuard.problem(in: text), text)
        }
    }

    func testShortPhoneNumbersAreStopped() {
        for text in ["Ruf an: 01 5871234", "+43 1 58712", "0664 12345"] { XCTAssertEqual(TextGuard.problem(in: text), .contact, text) }
        for text in ["Am 24.12.2026 um 18:30", "Zwischen 1900 und 2000", "Baujahr 1987 - 2003"] { XCTAssertNil(TextGuard.problem(in: text), text) }
    }

    /// Alles, was die App selbst vorschlägt oder zeigt, geht durch.
    func testOwnTextsPassInEveryLanguage() {
        for code in AppLang.codes {
            let table = CoreWording.strings(in: .main, language: code)
            for (key, text) in table where ["propose.s", "plan.sample.", "ask.", "demo.ask", "person.", "apply.start"].contains(where: key.hasPrefix) {
                XCTAssertNil(TextGuard.problem(in: text), "\(code) \(key): \(text)")
            }
            XCTAssertFalse(table["guard.address"]?.isEmpty ?? true, code)
        }
    }

    func testNameAndJobAreNeverSavedWithContactData() {
        let service = SampleDatingService(storeURL: nil)
        service.saveProfile(adult())
        var me = service.me
        me.firstName = "Alex 0664 1234567"
        me.job = "Koch, Neubaugasse 12"
        service.saveProfile(me)
        XCTAssertEqual([service.me.firstName, service.me.job], ["Alex", ""])
    }
}

/// N6, N12, N13: Stand, Speichern und doppelte Zeiten.
@MainActor
final class StateAndStorageTests: XCTestCase {
    func testAWithdrawnRequestDoesNotSayTaken() throws {
        let now = Date()
        let service = SampleDatingService(storeURL: nil, now: now)
        service.saveProfile(adult())
        let plan = try XCTUnwrap(service.weekPlans(now: now, cityID: "wien").first)
        try service.apply(to: plan.id, sentence: "Ich bin gern dabei.", plus: false, now: now)
        service.withdrawApplication(try XCTUnwrap(service.myApplication(for: plan.id)).id)
        let state = service.state(of: plan, now: now)
        XCTAssertEqual(state, .withdrawn)
        XCTAssertFalse(state.hasSeat)
        XCTAssertNotEqual(T(state.a11yKey), T(PlanState.closed.a11yKey))
        XCTAssertNotEqual(T(state.a11yKey), state.a11yKey, "Text fehlt")
    }

    private func folder() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    func testFailedSavingIsNoticedAndCanBeRepeated() throws {
        let dir = try folder().appendingPathComponent("fehlt", isDirectory: true)
        // An der Stelle des Ordners liegt eine Datei: Schreiben geht nicht.
        try Data().write(to: dir)
        let file = dir.appendingPathComponent("stand.json")
        let service = SampleDatingService(storeURL: file)
        service.saveProfile(adult())
        XCTAssertTrue(service.saveFailed)
        try FileManager.default.removeItem(at: dir)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        service.saveAgain()
        XCTAssertFalse(service.saveFailed)
        XCTAssertEqual(SampleDatingService(storeURL: file).me.firstName, "Alex")
    }

    /// Ist die Datei da, aber noch nicht lesbar, wird sie weder überschrieben noch als beschädigt weggelegt.
    func testLockedFileIsReadLater() throws {
        let file = try folder().appendingPathComponent("stand.json")
        SampleDatingService(storeURL: file).saveProfile(adult())
        let saved = try Data(contentsOf: file)
        try FileManager.default.removeItem(at: file)
        // Ein Ordner an der Stelle der Datei: vorhanden, aber nicht lesbar (wie bei gesperrtem iPhone).
        try FileManager.default.createDirectory(at: file, withIntermediateDirectories: true)
        let service = SampleDatingService(storeURL: file)
        XCTAssertFalse(service.recoveredFromDamage)
        XCTAssertFalse(service.saveFailed)
        service.setPaused(true)
        XCTAssertTrue(service.saveFailed, "nicht gesichert, also gesagt")
        try FileManager.default.removeItem(at: file)
        try saved.write(to: file)
        service.refresh(now: .now)
        XCTAssertFalse(service.saveFailed)
        XCTAssertEqual(service.me.firstName, "Alex")
        XCTAssertEqual(SampleDatingService(storeURL: file).me.firstName, "Alex")
    }

    /// N10: Was „nur auf diesem iPhone“ liegt, geht nicht in die iCloud-Sicherung.
    func testLocalDataStaysOutOfTheBackup() throws {
        func excluded(_ url: URL) throws -> Bool {
            var fresh = URL(fileURLWithPath: url.path)
            fresh.removeAllCachedResourceValues()
            return try fresh.resourceValues(forKeys: [.isExcludedFromBackupKey]).isExcludedFromBackup ?? false
        }
        let file = try folder().appendingPathComponent("stand.json")
        let service = SampleDatingService(storeURL: file)
        service.saveProfile(adult())
        XCTAssertTrue(try excluded(file))
        service.setPaused(true)
        XCTAssertTrue(try excluded(file), "auch nach dem zweiten Schreiben")
        XCTAssertTrue(try excluded(PhotoStore.folder))
        LocalOnly.excludeResults()
        let base = try XCTUnwrap(FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first)
        XCTAssertTrue(try excluded(base.appendingPathComponent("PhotoCoreResults")))
    }

    func testTwoMeetingsAtTheSameTimeAreAnnounced() throws {
        let now = Date()
        let service = SampleDatingService(storeURL: nil, now: now)
        service.saveProfile(adult())
        let start = now.addingTimeInterval(86_400)
        let first = try service.propose(what: "Museum", start: start, district: "Neubau", durationMinutes: 90, plus: true, now: now)
        XCTAssertTrue(service.addSampleApplications(planID: first.id, now: now))
        XCTAssertNil(service.clashNote(for: first, now: now))
        let accepted = try service.accept(applicationID: XCTUnwrap(service.incoming(for: first.id).first).id, now: now)
        XCTAssertNil(service.clashNote(for: first, now: now), "nicht mit sich selbst")

        let during = try service.propose(what: "Kino", start: start.addingTimeInterval(89 * 60), district: "Neubau", durationMinutes: 90, plus: true, now: now)
        let note = try XCTUnwrap(service.clashNote(for: during, now: now))
        XCTAssertTrue(note.contains("Museum"), note)
        XCTAssertTrue(note.contains(try XCTUnwrap(service.person(accepted.partnerID)).firstName), note)
        let after = try service.propose(what: "Kaffee", start: start.addingTimeInterval(90 * 60), district: "Neubau", durationMinutes: 90, plus: true, now: now)
        XCTAssertNil(service.clashNote(for: after, now: now), "direkt danach passt")

        service.cancel(meetingID: accepted.id, now: now)
        XCTAssertNil(service.clashNote(for: during, now: now), "abgesagt")
    }
}

/// N7, N8, N9: Foto-Prüfung.
@MainActor
final class PhotoCheckTests: XCTestCase {
    func testPhotosBeyondTheThirdAreNamedAsNotCompared() throws {
        let files = ["a", "b", "c", "d", "e"]
        let job = CheckJob(mode: .verify, photos: [], photoFiles: ["a", "b", "c"], profilePhotos: files)
        XCTAssertEqual(job.unsentNumbers, [4, 5])
        let output = CheckOutput(mode: "verify", usable: true,
                                 verification: .init(status: "confirmed", confidence: .high,
                                                     compared: (1...3).map { .init(photo: $0, match: "same_person", reason: "") },
                                                     strongFilter: false, lightOk: true, retakeTip: ""), photoAdvice: [], note: "")
        let service = SampleDatingService(storeURL: nil)
        service.saveProfile(adult(photos: files))
        service.record(output, mode: .verify, checked: job.photoFiles, now: .now)
        let check = try XCTUnwrap(service.me.verification)
        XCTAssertTrue(service.me.isVerified())
        XCTAssertEqual(check.comparedNumbers(in: files), [1, 2, 3])
        XCTAssertEqual(check.uncomparedNote(photoFiles: files), T("verified.uncompared", "4, 5"))
        XCTAssertNil(check.uncomparedNote(photoFiles: ["a", "b", "c"]))
    }

    /// Nach einem Fehler nie die Kamera des Kerns: nur dieselben Bilder oder die eigene Selfie-Kamera.
    func testAfterAFailureTheOwnCheckStartsAgain() {
        XCTAssertEqual(CheckRetry.choices(for: .offline, mode: .verify), [.again, .newSelfie])
        XCTAssertEqual(CheckRetry.choices(for: .offline, mode: .advice), [.again])
        XCTAssertEqual(CheckRetry.choices(for: .notConfigured, mode: .advice), [])
    }

    /// Das Beispiel-Ergebnis steht nur neben Musterfotos, und zu jedem genannten Foto gibt es eines.
    func testExampleUsesSamplePhotosOnly() {
        for mode in [AppRecipe.CheckMode.verify, .advice] {
            let job = SampleContent.checkJob(mode)
            XCTAssertEqual(job.photos.count, SampleContent.photoNames.count)
            XCTAssertEqual(job.photos.count, DemoCheck.output.photoAdvice.count)
            XCTAssertEqual(job.selfie == nil, mode == .advice)
            XCTAssertTrue(job.profilePhotos.isEmpty)
        }
        for code in AppLang.codes {
            let table = CoreWording.strings(in: .main, language: code)
            for key in ["advice.demo", "check.demo.photos"] { XCTAssertFalse(table[key]?.isEmpty ?? true, "\(code) \(key)") }
        }
    }
}

/// FM2: Der Einstieg fragt nur, was die erste Woche ändert. Was man sucht, steht im Steckbrief und ist vor Plan und Anfrage Pflicht.
@MainActor
final class IntentAfterStartTests: XCTestCase {
    func testStartAsksThreeQuestions() {
        XCTAssertEqual(AppRecipe.questions.map(\.id), ["birthYear", "city", "seeking"])
    }

    func testProfileClaimsNothingBeforeTheChoice() {
        var me = adult()
        me.intent = nil
        XCTAssertEqual(me.about, "Wien")
        XCTAssertTrue(me.missing(now: Clock.date(2026, 12, 28)).contains("profile.missing.intent"))
        me.intent = .open
        XCTAssertEqual(me.about, "Wien, " + T("intent.line.open"))
        XCTAssertFalse(me.missing(now: Clock.date(2026, 12, 28)).contains("profile.missing.intent"))
    }

    func testChoiceIsNeededBeforePlanAndRequestAndCanBeChanged() throws {
        let now = Date()
        let service = SampleDatingService(storeURL: nil, now: now)
        var me = adult()
        me.intent = nil
        service.saveProfile(me)
        let other = try XCTUnwrap(service.weekPlans(now: now, cityID: "wien").first)
        XCTAssertThrowsError(try service.apply(to: other.id, sentence: "Ich bin gern dabei.", plus: false, now: now)) {
            XCTAssertEqual($0 as? DatingError, .profileIncomplete)
        }
        XCTAssertThrowsError(try service.propose(what: "Museum", start: now.addingTimeInterval(86_400), district: "Wieden", plus: false, now: now)) {
            XCTAssertEqual($0 as? DatingError, .profileIncomplete)
        }
        XCTAssertTrue(service.applications.isEmpty && service.myPlans.isEmpty)
        // Über „Bearbeiten“ wählen, dann geht beides; später ist es dort änderbar.
        me.intent = .open
        service.saveBasics(me)
        try service.apply(to: other.id, sentence: "Ich bin gern dabei.", plus: false, now: now)
        try service.propose(what: "Museum", start: now.addingTimeInterval(86_400), district: "Wieden", plus: false, now: now)
        me.intent = .serious
        service.saveBasics(me)
        XCTAssertEqual(service.me.intent, .serious)
    }

    /// Gespeichertes aus früheren Fassungen lädt weiter: Eine gewählte Absicht bleibt, auch nach „Begrüßung neu starten“.
    func testStoredChoiceOfEarlierVersionsStays() throws {
        let old = Data(#"{"firstName":"Alex","cityID":"wien","job":"","sentences":["","",""],"intent":"open","photoFiles":[],"advice":[]}"#.utf8)
        let me = try JSONDecoder().decode(MyProfile.self, from: old)
        XCTAssertEqual(me.intent, .open)
        let service = SampleDatingService(storeURL: nil)
        service.saveProfile(me)
        service.applyOnboarding(cityID: "berlin", seeking: "women")
        XCTAssertEqual(service.me.intent, .open)
    }

    /// Selbst Gewähltes bleibt auch ohne Vornamen, wenn die Begrüßung neu läuft.
    func testChosenIntentSurvivesRestartedIntroWithoutName() {
        for choice in Intent.allCases {
            let service = SampleDatingService(storeURL: nil)
            var edited = service.me
            edited.intent = choice
            service.saveBasics(edited)
            service.applyOnboarding(cityID: "berlin", seeking: "women")
            XCTAssertEqual(service.me.intent, choice)
        }
    }

    /// „offen“ aus dem früheren Fragebogen war gewählt, auch wenn sonst nichts eingetragen ist.
    func testOpenFromEarlierVersionStaysInEmptyProfile() throws {
        let old = Data(#"{"firstName":"","cityID":"wien","job":"","sentences":["","",""],"intent":"open","photoFiles":[],"advice":[]}"#.utf8)
        let service = SampleDatingService(storeURL: nil)
        service.saveProfile(try JSONDecoder().decode(MyProfile.self, from: old))
        service.applyOnboarding(cityID: "berlin", seeking: "women")
        XCTAssertEqual(service.me.intent, .open)
    }

    /// Update mitten im Fragebogen: Dort stand „ernst gemeint“ schon gespeichert, obwohl niemand es gewählt hatte.
    func testOldPresetDoesNotCountAsChosen() throws {
        let old = Data(#"{"firstName":"","cityID":"wien","job":"","sentences":["","",""],"intent":"serious","photoFiles":[],"advice":[]}"#.utf8)
        let service = SampleDatingService(storeURL: nil)
        service.saveProfile(try JSONDecoder().decode(MyProfile.self, from: old))
        service.applyOnboarding(cityID: "berlin", seeking: "women")
        XCTAssertNil(service.me.intent)
        XCTAssertEqual(service.me.cityID, "berlin")
    }
}
