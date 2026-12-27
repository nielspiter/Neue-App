import AVFoundation
import XCTest
@testable import Restitu

/// Nachprüfung 27.12.2026 („Funktion nach Umbau“): N1 bis N6 und die kleineren Punkte K2 bis K11.
@MainActor
final class NachpruefungTests: XCTestCase {
    private func local(_ y: Int, _ m: Int, _ d: Int, _ hour: Int = 12) -> Date {
        Calendar.current.date(from: DateComponents(year: y, month: m, day: d, hour: hour))!
    }

    private func key(_ d: Date?) -> String? { d.map { DayKey.string($0) } }

    private func inLanguage(_ lang: String, _ body: () throws -> Void) rethrows {
        let old = UserDefaults.standard.string(forKey: AppLang.key)
        UserDefaults.standard.set(lang, forKey: AppLang.key)
        defer { if let old { UserDefaults.standard.set(old, forKey: AppLang.key) } else { UserDefaults.standard.removeObject(forKey: AppLang.key) } }
        try body()
    }

    private func pass(day: Int) -> BoardingPass {
        BoardingPass(passengerName: "Erika Mustermann", bookingCode: "X7KQ2P", from: "FRA", to: "LIS", carrier: "LH", flightNumber: "1172", dayOfYear: day)
    }

    private func flightInput(_ day: Date, delay: Int? = 220) -> CheckInput {
        var i = CheckInput()
        i.carrier = "LH"; i.flightNumber = "1172"; i.from = "FRA"; i.to = "LIS"; i.date = day
        i.delayMinutes = delay; i.cause = .airlineFault
        i.passengerName = "Erika Mustermann"
        return i
    }

    private func ground(_ mode: TransportMode, _ from: String, _ to: String, _ day: Date) -> CheckInput {
        var i = CheckInput()
        i.mode = mode; i.carrier = mode == .rail ? "Deutsche Bahn" : "FlixBus"; i.flightNumber = "N42"
        i.from = "A"; i.to = "B"; i.fromCountry = from; i.toCountry = to; i.date = day
        i.ticketPrice = 80; i.delayMinutes = 130; i.busLong = .yes; i.choiceOffered = .no
        return i
    }

    private func newCase(_ i: CheckInput, now: Date) throws -> CaseFile {
        let c = i.makeCase(try XCTUnwrap(i.assess(now: now)), now: now)
        c.passengerName = "Erika Mustermann"; c.address = "Musterweg 1\n60311 Frankfurt"
        return c
    }

    // MARK: N1 Jahr der Bordkarte, abgesagte Reisen im Voraus

    func testPassYearIsNeverSetSilently() throws {
        let now = local(2026, 12, 27)
        XCTAssertEqual(key(pass(day: 3).date(now: now)), "2027-01-03", "der Flug in einer Woche, nicht der vor einem Jahr")
        var i = CheckInput()
        i.apply(pass(day: 3), now: now)
        XCTAssertEqual(i.yearChoices.first, "2027-01-03")
        XCTAssertTrue(i.yearChoices.contains("2026-01-03"))
        i.delayMinutes = 220; i.date = local(2026, 1, 3)
        XCTAssertTrue(i.missing(now: now).contains(.year))
        XCTAssertNil(i.assess(now: now), "ohne bestätigtes Jahr kein Ergebnis")
        i.yearChoices = []
        XCTAssertEqual(i.assess(now: now)?.high, 400)
        // Vor wenigen Tagen geflogen: Das Jahr ist klar, niemand wird gefragt.
        var clear = CheckInput()
        clear.apply(pass(day: 355), now: now)
        XCTAssertTrue(clear.yearChoices.isEmpty)
        XCTAssertEqual(key(clear.date), "2026-12-21")
        // Im selben Jahr, aber Monate her: Es könnte auch ein anderes Jahr sein.
        XCTAssertTrue(pass(day: 100).yearIsOpen(now: now))
    }

    func testCancelledInAdvance() throws {
        let now = local(2026, 12, 27)
        var i = flightInput(local(2027, 2, 20), delay: nil)
        XCTAssertTrue(i.missing(now: now).contains(.future), "eine Verspätung liegt nie in der Zukunft")
        i.disruption = .cancellation
        XCTAssertGreaterThan(i.latestDay(now: now), i.date)
        XCTAssertEqual(i.noticeChoices(now: now), [.days14])
        let early = try XCTUnwrap(i.assess(now: now))
        XCTAssertEqual(early.high, 0); XCTAssertTrue(early.reasonKeys.contains("why.flight.notice14"))
        // Zehn Tage vorher: „weniger als 7 Tage“ ist unmöglich, die Antwort zählt nicht.
        i.date = local(2027, 1, 6); i.notice = .under7
        XCTAssertFalse(i.noticeChoices(now: now).contains(.under7))
        XCTAssertTrue(i.missing(now: now).contains(.notice))
        i.notice = .days7to13; i.rerouteOffered = .no
        XCTAssertEqual(i.assess(now: now)?.high, 400)
        // Drei Tage vorher.
        i.date = local(2026, 12, 30); i.notice = .under7
        XCTAssertEqual(i.assess(now: now)?.high, 400)
        // Ist der Vorfall doch keine Absage, gilt der künftige Tag nicht weiter.
        i.choose(.delay, passDays: [], now: now)
        XCTAssertFalse(i.isAhead(now: now))
        i.disruption = .cancellation; i.date = local(2027, 1, 3)
        i.choose(.delay, passDays: ["2027-01-03", "2026-01-03"], now: now)
        XCTAssertTrue(i.missing(now: now).contains(.year))
    }

    func testRailCancelledInAdvanceNamesTheRefund() throws {
        let now = local(2026, 12, 27)
        var i = ground(.rail, "DE", "DE", local(2027, 1, 20))
        i.disruption = .cancellation; i.delayMinutes = nil
        XCTAssertFalse(i.asksDelay(now: now))
        let r = try XCTUnwrap(i.assess(now: now))
        XCTAssertEqual(r.reasonKeys, ["why.rail.advance"]); XCTAssertFalse(r.canClaim)
    }

    // MARK: N2 Länder

    func testCountriesDecideTheRule() throws {
        let now = local(2026, 12, 27), day = local(2026, 12, 10)
        var open = ground(.rail, "DE", "DE", day)
        open.toCountry = nil
        XCTAssertEqual(open.missing(now: now), [.toCountry], "das Land wird gefragt, nie angenommen")
        XCTAssertNil(open.assess(now: now))
        for (from, to) in [("GB", "GB"), ("DE", "CH"), ("CH", "DE"), ("NO", "SE"), ("DE", Countries.elsewhere)] {
            let r = try XCTUnwrap(ground(.rail, from, to, day).assess(now: now))
            XCTAssertEqual(r.reasonKeys, ["why.ground.noRule"], "\(from)-\(to)")
            XCTAssertEqual(r.high, 0); XCTAssertFalse(r.canClaim); XCTAssertTrue(r.hasNoRule)
            XCTAssertEqual(CheckView.headline(r), T("verdict.noRule"))
        }
        XCTAssertEqual(ground(.rail, "DE", "DE", day).assess(now: now)?.high, 40)
        let abroad = try XCTUnwrap(ground(.rail, "FR", "ES", day).assess(now: now))
        XCTAssertEqual(abroad.high, 40); XCTAssertTrue(abroad.reasonKeys.contains("why.rail.national"))
        XCTAssertNotEqual(abroad.certainty, .high)
        XCTAssertEqual(ground(.bus, "GB", "FR", day).assess(now: now)?.high, 40, "Fernbus: Ankunft in der EU genügt")
        XCTAssertEqual(ground(.bus, "GB", "GB", day).assess(now: now)?.reasonKeys, ["why.ground.noRule"])
        var season = ground(.rail, "FR", "FR", day)
        season.ticket = .season; season.seasonRate = .long2
        XCTAssertEqual(season.assess(now: now)?.reasonKeys, ["why.rail.seasonAbroad"])
    }

    func testCountryListIsComplete() {
        XCTAssertEqual(Countries.eu.count, 27)
        XCTAssertTrue(Countries.eu.isDisjoint(with: Set(Countries.others)))
        for lang in AppLang.codes {
            inLanguage(lang) {
                XCTAssertEqual(Countries.choices.last?.code, Countries.elsewhere, lang)
                for c in Countries.choices { XCTAssertTrue(c.name.count > 2, "\(lang) \(c)") }
            }
        }
    }

    // MARK: N3 Ändern rechnet neu, verschickte Briefe bleiben

    func testEveryChangeRecalculates() throws {
        let now = local(2026, 12, 27)
        let c = try newCase(flightInput(local(2026, 12, 10)), now: now)
        XCTAssertEqual(c.claimAmount, 400)
        var i = c.storedInput()
        i.to = "HAM"; i.date = local(2024, 12, 10)
        XCTAssertTrue(c.update(from: i, now: now))
        XCTAssertEqual(c.claimAmount, 250)
        XCTAssertEqual(key(c.limit()?.date), "2027-12-31")
        XCTAssertTrue(LetterBuilder.full(c, now: now).contains(250.0.money()))
        i.delayMinutes = 60
        c.update(from: i, now: now)
        XCTAssertEqual(c.claimAmount, 0); XCTAssertTrue(c.hasNoClaim)
        XCTAssertTrue(LetterBuilder.gaps(c).contains(.claim), "ohne Anspruch kein Brief")
        XCTAssertTrue(CaseFlow.actions(c, now: now).isEmpty)
        i.delayMinutes = nil
        XCTAssertFalse(c.update(from: i, now: now), "fehlt etwas, ändert sich nichts")
    }

    func testSentLetterStaysAndIsMarkedOutdated() throws {
        let now = local(2026, 12, 27)
        let c = try newCase(flightInput(local(2026, 12, 10)), now: local(2026, 12, 11))
        StepDateSheet.apply(.markSent, to: c, on: local(2026, 12, 12))
        let sent = c.letterText
        XCTAssertFalse(c.letterIsOutdated)
        c.iban = "DE89370400440532013000"
        XCTAssertFalse(c.letterIsOutdated, "die IBAN ändert den Anspruch nicht")
        var i = c.storedInput()
        i.to = "HAM"
        c.update(from: i, now: now)
        XCTAssertEqual(c.letterText, sent, "der Beleg bleibt Wort für Wort")
        XCTAssertTrue(c.letterIsOutdated)
        let actions = CaseFlow.actions(c, now: now)
        XCTAssertEqual(actions.first, .letterAgain); XCTAssertFalse(actions.contains(.remind))
        StepDateSheet.apply(.markSent, to: c, on: local(2026, 12, 27))
        XCTAssertFalse(c.letterIsOutdated)
        XCTAssertNotEqual(c.letterText, sent)
        XCTAssertEqual(c.oldLetters.map(\.letterText), [sent])
        XCTAssertEqual(key(c.sentAt), "2026-12-27")
        c.stepBack()
        XCTAssertEqual(c.letterText, sent); XCTAssertEqual(key(c.sentAt), "2026-12-12"); XCTAssertTrue(c.oldLetters.isEmpty)
        XCTAssertEqual(c.stage, .waitingFirst)
    }

    func testOlderCaseKeepsItsProof() {
        let c = CaseFile(kind: .flight, counterparty: "Lufthansa", reference: "LH 1172")
        c.origin = "FRA"; c.destination = "LIS"; c.travel = local(2026, 11, 14); c.disruptionRaw = Disruption.delay.rawValue; c.delayMinutes = 220
        c.amountLow = 400; c.amountHigh = 400; c.reasonKeys = ["why.flight.over3h", "why.cause.airline"]
        c.letterText = "Alter Brief"; c.markSent(local(2026, 11, 20))
        XCTAssertFalse(c.letterIsOutdated)
        var i = c.storedInput()
        XCTAssertEqual(i.carrier, "LH"); XCTAssertEqual(i.flightNumber, "1172"); XCTAssertEqual(i.cause, .airlineFault)
        i.to = "HAM"
        XCTAssertTrue(c.update(from: i, now: local(2026, 12, 27)))
        XCTAssertTrue(c.letterIsOutdated); XCTAssertEqual(c.letterText, "Alter Brief")
    }

    func testBackupKeepsTheNewFields() throws {
        let c = try newCase(flightInput(local(2026, 12, 10)), now: local(2026, 12, 11))
        c.companyAddress = "Musterallee 2"; c.letterLang = "en"
        StepDateSheet.apply(.markSent, to: c, on: local(2026, 12, 12))
        var i = c.storedInput(); i.to = "HAM"
        c.update(from: i, now: local(2026, 12, 27))
        StepDateSheet.apply(.markSent, to: c, on: local(2026, 12, 27))
        let data = try JSONEncoder().encode(CaseRecord(c))
        let back = try JSONDecoder().decode(CaseRecord.self, from: data).makeCase()
        XCTAssertEqual(back.inputRaw, c.inputRaw); XCTAssertEqual(back.oldLetters.count, 1); XCTAssertEqual(back.letterStamp, c.letterStamp)
        XCTAssertEqual(back.companyAddress, "Musterallee 2"); XCTAssertEqual(back.letterLang, "en"); XCTAssertNotNil(back.changedAt)
    }

    // MARK: N4 Der Brief behauptet nur Angegebenes

    func testLetterClaimsOnlyWhatWasSaid() throws {
        let now = local(2026, 12, 27), day = local(2026, 12, 10)
        for lang in AppLang.codes {
            try inLanguage(lang) {
                var i = ground(.bus, "DE", "CZ", day)
                for d in CheckInput.disruptions(for: .bus) {
                    i.disruption = d
                    i.choiceOffered = .no
                    XCTAssertTrue(LetterBuilder.full(try newCase(i, now: now), now: now).contains(T("letter.bus.noChoice")), "\(lang) \(d)")
                    i.choiceOffered = .unknown
                    XCTAssertFalse(LetterBuilder.full(try newCase(i, now: now), now: now).contains(T("letter.bus.noChoice")), "\(lang) \(d)")
                }
                // Bahn ausgefallen, nicht gefahren: keine Ankunft und keine „0 Std.“ behaupten.
                var rail = ground(.rail, "DE", "DE", day)
                rail.disruption = .cancellation; rail.delayMinutes = 0
                XCTAssertEqual(LetterBuilder.groundWhat(try newCase(rail, now: now)), T("letter.rail.what.cancel"), lang)
                rail.delayMinutes = 130
                XCTAssertTrue(LetterBuilder.groundWhat(try newCase(rail, now: now)).contains(LetterBuilder.duration(130)), lang)
                // Nicht geflogen: Buchung statt „ich war Fluggast“.
                var flight = flightInput(day)
                for d in [Disruption.cancellation, .deniedBoarding, .delay] {
                    flight.disruption = d; flight.notice = .under7; flight.rerouteOffered = .no
                    let text = LetterBuilder.full(try newCase(flight, now: now), now: now)
                    let booked = String(T("letter.flight.booked").prefix(12))
                    XCTAssertEqual(text.contains(booked), d != .delay, "\(lang) \(d): \(text)")
                }
            }
        }
    }

    func testDelayWithoutTimeIsAGap() {
        let c = CaseFile(kind: .bus, counterparty: "FlixBus", reference: "N42")
        c.origin = "A"; c.destination = "B"; c.travel = local(2026, 12, 1); c.disruptionRaw = Disruption.delay.rawValue
        XCTAssertTrue(LetterBuilder.gaps(c).contains(.what))
        c.delayMinutes = 130
        XCTAssertFalse(LetterBuilder.gaps(c).contains(.what))
    }

    // MARK: N5, K3, K4 Mitteilungen

    func testLimitReminderSurvivesARejection() throws {
        let c = try newCase(flightInput(local(2026, 12, 10)), now: local(2026, 12, 11))
        c.markSent(local(2026, 12, 12)); c.markRejected(local(2026, 12, 20))
        XCTAssertEqual(ReminderPlanner.plans(cases: [c]).map(\.id), ["restitu.lim." + c.uuid.uuidString])
        c.markPaid(amount: 400, local(2026, 12, 21))
        XCTAssertTrue(ReminderPlanner.plans(cases: [c]).isEmpty)
    }

    func testMissedReminderComesTheNextMorning() throws {
        // Bahnfahrt vor 80 Tagen: Der übliche Tag ist vorbei, die 3 Monate laufen noch.
        let created = local(2026, 12, 27)
        let c = CaseFile(kind: .rail, counterparty: "Deutsche Bahn", reference: "ICE 597", createdAt: created)
        c.travel = Calendar.current.date(byAdding: .day, value: -80, to: created)
        let plan = try XCTUnwrap(ReminderPlanner.plans(cases: [c]).first { $0.id.hasPrefix("restitu.lim.") })
        XCTAssertEqual(key(plan.date), "2026-12-28")
        XCTAssertLessThanOrEqual(plan.date, try XCTUnwrap(c.limit()).date.addingTimeInterval(86_400))
        c.travel = Calendar.current.date(byAdding: .day, value: -120, to: created)
        XCTAssertTrue(ReminderPlanner.plans(cases: [c]).isEmpty, "nach Ablauf keine Mitteilung mehr")
    }

    func testSettledNotificationsAreRemoved() {
        let now = local(2026, 12, 27)
        let due = ReminderPlanner.Plan(id: "restitu.due.a", date: local(2026, 12, 26), title: "", body: "")
        let later = ReminderPlanner.Plan(id: "restitu.due.b", date: local(2027, 1, 5), title: "", body: "")
        XCTAssertEqual(ReminderPlanner.settled(["restitu.due.a", "restitu.due.b", "restitu.due.c", "trial"], plans: [due, later], now: now),
                       ["restitu.due.b", "restitu.due.c"])
    }

    // MARK: N6 Datenschutz-Angaben

    func testPrivacyManifestNamesFileTimestamps() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let plist = try XCTUnwrap(PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        let types = try XCTUnwrap(plist["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        let stamps = types.first { $0["NSPrivacyAccessedAPIType"] as? String == "NSPrivacyAccessedAPICategoryFileTimestamp" }
        XCTAssertEqual(stamps?["NSPrivacyAccessedAPITypeReasons"] as? [String], ["C617.1"])
    }

    // MARK: K2, K5 bis K7, K9 bis K11

    func testSmallSeasonAmountIsCollectedAlsoWithForceMajeure() {
        let r = RailRules.assess(RailCase(ticketPrice: 0, arrivalDelayMinutes: 70, forceMajeure: true, ticket: .season))
        XCTAssertTrue(r.reasonKeys.contains("why.rail.collect")); XCTAssertFalse(r.canClaim)
    }

    func testCameraStates() {
        XCTAssertEqual(PassScanner.access(supported: false, available: false, camera: .authorized), .unsupported)
        XCTAssertEqual(PassScanner.access(supported: true, available: false, camera: .notDetermined), .ask)
        XCTAssertEqual(PassScanner.access(supported: true, available: false, camera: .denied), .denied)
        XCTAssertEqual(PassScanner.access(supported: true, available: false, camera: .restricted), .denied)
        XCTAssertEqual(PassScanner.access(supported: true, available: true, camera: .authorized), .ready)
    }

    func testCarrierCodeIsNotDoubled() throws {
        for (carrier, number) in [("LH", "LH1172"), ("LH", "lh 1172"), ("lh", "1172")] {
            var i = flightInput(local(2026, 12, 10))
            i.carrier = carrier; i.flightNumber = number
            XCTAssertEqual(try newCase(i, now: local(2026, 12, 27)).reference, "LH 1172")
            XCTAssertEqual(CheckView.reference(i), "LH\u{00A0}1172")
        }
        XCTAssertEqual(Carriers.number("LHX", carrier: "LH"), "LHX", "ohne Ziffer bleibt der Text")
    }

    func testListIsLoadedAgainAfterAFailure() async throws {
        let bundled = try Data(contentsOf: XCTUnwrap(Bundle.main.url(forResource: "verfahren", withExtension: "json")))
        final class Calls { var count = 0 }
        let calls = Calls()
        let store = CatalogStore(cacheURL: nil) { calls.count += 1; return calls.count == 1 ? nil : bundled }
        await store.refreshIfNeeded()
        await store.refreshIfNeeded()
        XCTAssertEqual(calls.count, 2, "ohne Netz zählt der erste Versuch nicht")
        await store.refreshIfNeeded()
        XCTAssertEqual(calls.count, 2, "nach einem Erfolg genügt einmal")
    }

    func testLetterLanguageAndCompanyAddress() throws {
        try inLanguage("de") {
            let now = local(2026, 12, 27)
            let c = try newCase(flightInput(local(2026, 12, 10)), now: now)
            c.companyAddress = "Musterallee 2, 1000 Musterstadt"
            c.letterLang = "en"
            let parts = LetterBuilder.parts(c, now: now)
            XCTAssertTrue(parts.text.contains("I was a passenger on flight LH 1172"), parts.text)
            XCTAssertTrue(parts.placeAndDate.contains("December") && !parts.text.contains("Dezember"), parts.text)
            XCTAssertEqual(parts.recipient, "Lufthansa\nMusterallee 2\n1000 Musterstadt")
            XCTAssertEqual(AppLang.current, "de", "die App bleibt in ihrer Sprache")
            StepDateSheet.apply(.markSent, to: c, on: now)
            XCTAssertNotNil(LetterBuilder.sentParts(c, reminder: false))
        }
    }

    func testTheSharedTextIsTheProof() throws {
        let c = try newCase(flightInput(local(2026, 12, 10)), now: local(2026, 12, 11))
        let text = LetterBuilder.full(c, now: local(2026, 12, 20))
        c.rememberShared(text, reminder: false, day: local(2026, 12, 20))
        c.address = "Neuer Weg 9\n10115 Berlin"
        StepDateSheet.apply(.markSent, to: c, on: local(2026, 12, 23))
        XCTAssertEqual(c.letterText, text, "genau der geteilte Wortlaut mit seinem Datum")
        XCTAssertEqual(key(c.sentAt), "2026-12-23"); XCTAssertTrue(c.sharedRaw.isEmpty)
    }

    func testRegisteredClaimsLeaveTheFreePlace() {
        let claim = CaseFile(kind: .proceeding, counterparty: "X"), flight = CaseFile(kind: .flight, counterparty: "LH")
        XCTAssertEqual(Ledger.occupied([claim]), 1)
        claim.markRegistered(local(2026, 12, 20))
        XCTAssertEqual(Ledger.occupied([claim]), 0)
        XCTAssertEqual(Ledger.occupied([claim, flight]), 1)
    }
}
