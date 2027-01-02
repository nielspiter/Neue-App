import XCTest
import SwiftData
import UIKit
@testable import Restitu

/// Prüfbericht 24.12.2026 (M1–M25): je geänderter Funktion ein Test.
@MainActor
final class RechtTests: XCTestCase {
    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return c
    }
    private func day(_ y: Int, _ m: Int, _ d: Int) -> Date { cal.date(from: DateComponents(year: y, month: m, day: d, hour: 12))! }
    private func local(_ y: Int, _ m: Int, _ d: Int) -> Date { Calendar.current.date(from: DateComponents(year: y, month: m, day: d, hour: 12))! }
    private func pad(_ s: String, _ n: Int) -> String { s.padding(toLength: n, withPad: " ", startingAt: 0) }

    private func inLanguage(_ lang: String, _ body: () throws -> Void) rethrows {
        let defaults = UserDefaults.standard
        let previous = defaults.string(forKey: AppLang.key)
        defaults.set(lang, forKey: AppLang.key)
        defer { defaults.set(previous, forKey: AppLang.key) }
        try body()
    }

    /// Ein Flugabschnitt (37 Zeichen) mit freien Angaben der Länge `extra`.
    private func leg(_ from: String, _ to: String, _ carrier: String, _ number: String, day: String = "318", extra: String = "") -> String {
        pad("X7KQ2P", 7) + from + to + pad(carrier, 3) + pad(number, 5) + day + "Y" + "012A" + pad("0042", 5) + "1"
            + String(format: "%02X", extra.count) + extra
    }

    private func pass(_ legs: [String]) -> String { "M\(legs.count)" + pad("MUSTERMANN/ERIKA MS", 20) + "E" + legs.joined() }

    private func flight(_ d: Disruption, notice: Int? = nil, reroute: Reroute = .notOffered, cause: Cause = .airlineFault,
                        km: Double = 1880, delay: Int = 0, law: FlightLaw = .eu2004) -> Assessment {
        FlightRules.assess(FlightCase(distanceKm: km, departsInScope: true, arrivesInScope: true, carrierInScope: true, disruption: d,
                                      arrivalDelayMinutes: delay, noticeDays: notice, cause: cause, reroute: reroute, law: law))
    }

    // MARK: M1, M5 Bordkarte

    /// Der Satz zu Konto und Werbung (Begrüßung, Bezahlseite) steht in der Sprachdatei.
    func testPrivacyLineExists() {
        XCTAssertNotEqual(T("privacy.line"), "privacy.line")
    }

    func testNoVerdictRightAfterScan() throws {
        var input = CheckInput()
        input.delayMinutes = 10; input.cause = .extraordinary
        input.apply(try XCTUnwrap(BoardingPassParser.parse(pass([leg("FRA", "LIS", "LH", "01172")]))), now: day(2026, 12, 14))
        XCTAssertNil(input.assess())
        XCTAssertEqual(input.missing, [.delay])
        XCTAssertEqual(input.cause, .unknown, "Angaben des vorigen Falls sind weg")
        input.delayMinutes = 220
        XCTAssertEqual(input.assess(now: day(2026, 12, 14))?.high, 400)
    }

    func testConnectingFlightUsesFinalDestination() throws {
        let p = try XCTUnwrap(BoardingPassParser.parse(pass([leg("FRA", "MUC", "LH", "00100", extra: ">318 MORE DATA"), leg("MUC", "JFK", "LH", "00410")])))
        XCTAssertEqual(p.from, "FRA"); XCTAssertEqual(p.to, "JFK"); XCTAssertEqual(p.via, ["MUC"])
        var input = CheckInput()
        input.apply(p, now: day(2026, 12, 14))
        input.delayMinutes = 300
        XCTAssertEqual(input.assess(now: day(2026, 12, 14))?.high, 600)
    }

    func testReturnTripOnOnePassIsNotJoined() throws {
        let p = try XCTUnwrap(BoardingPassParser.parse(pass([leg("FRA", "LIS", "LH", "01172"), leg("LIS", "FRA", "LH", "01173", day: "325")])))
        XCTAssertEqual(p.to, "LIS"); XCTAssertTrue(p.via.isEmpty)
    }

    // MARK: M2 Klagen

    private func proceeding(until: String?) throws -> Proceeding {
        let field = until.map { ",\"registrationUntil\":\"\($0)\"" } ?? ""
        let json = "[{\"id\":\"h\",\"kind\":\"energy\",\"title\":\"T\",\"plaintiff\":\"vzbv\",\"defendant\":\"X\",\"affected\":\"…\",\"source\":\"https://www.vzbv.de\",\"verified\":true,\"remedy\":false,\"registration\":\"open\"\(field)}]"
        return try XCTUnwrap(ProceedingCatalog.decode(Data(json.utf8)).first)
    }

    func testRegistrationEndsAfterLastDay() throws {
        let p = try proceeding(until: "2027-01-07")
        XCTAssertEqual(p.daysLeft(now: day(2026, 12, 24)), 14)
        XCTAssertEqual(p.state(now: day(2027, 1, 7)), .open)
        XCTAssertEqual(p.state(now: day(2027, 1, 8)), .closed)
        XCTAssertTrue(p.endsSoon(now: day(2026, 12, 24)))
        XCTAssertFalse(p.endsSoon(now: day(2026, 11, 1)))
        XCTAssertFalse(p.endsSoon(now: day(2027, 1, 8)))
        XCTAssertNil(try proceeding(until: nil).daysLeft())
        XCTAssertEqual(ProceedingCatalog.endingSoon([p], now: day(2026, 12, 24)).count, 1)
    }

    func testBundledHanseWerkShowsItsLastDay() throws {
        let list = ProceedingCatalog.load(bundle: Bundle(for: CaseFile.self))
        let p = try XCTUnwrap(list.first { $0.id == "vzbv-hansewerk-fernwaerme" })
        XCTAssertEqual(p.registrationUntil, "2027-01-07")
        inLanguage("de") {
            let c = CaseFile(kind: .proceeding, counterparty: "HanseWerk")
            c.proceedingID = p.id
            XCTAssertTrue(CaseStatus.text(c, p, now: day(2026, 12, 24)).hasSuffix("7.\u{00A0}Jan."))
            XCTAssertEqual(CaseStatus.daysValue(c, p, now: day(2026, 12, 25)), "13\u{00A0}Tage")
            XCTAssertTrue(RegistrationFields.stepText(c, p, now: day(2026, 12, 24)).contains("7.\u{00A0}Januar 2027"))
            XCTAssertEqual(CaseStatus.text(c, p, now: day(2027, 1, 9)), T("proc.reg.closed"))
            XCTAssertEqual(RegistrationFields.stepText(c, p, now: day(2027, 1, 9)), T("reg.step.closed"))
        }
    }

    func testRegistrationReminders() {
        let c = CaseFile(kind: .proceeding, counterparty: "HanseWerk")
        c.proceedingID = "h"
        let plans = ReminderPlanner.plans(cases: [c], calendar: cal, deadlines: ["h": "2027-01-07"])
        XCTAssertEqual(plans.map { DayKey.string($0.date, calendar: cal) }, ["2026-12-31", "2027-01-06"])
        c.markRegistered(day(2026, 12, 28))
        XCTAssertTrue(ReminderPlanner.plans(cases: [c], calendar: cal, deadlines: ["h": "2027-01-07"]).isEmpty)
    }

    func testRegistrationDaysText() {
        inLanguage("de") {
            XCTAssertEqual(RegistrationDeadline.daysText(0), "heute ist der letzte Tag")
            XCTAssertEqual(RegistrationDeadline.daysText(1), "noch bis morgen")
            XCTAssertTrue(RegistrationDeadline.daysText(14).contains("14"))
        }
    }

    // MARK: M3 Fristen

    func testLimitsPerTransport() throws {
        let bus = CaseFile(kind: .bus, counterparty: "FlixBus"); bus.travel = local(2026, 12, 1)
        XCTAssertEqual(DayKey.string(try XCTUnwrap(bus.limit()).date), "2027-03-01")
        let rail = CaseFile(kind: .rail, counterparty: "Deutsche Bahn"); rail.travel = local(2026, 12, 1)
        XCTAssertEqual(try XCTUnwrap(rail.limit()).kind, .rail)
        XCTAssertEqual(DayKey.string(try XCTUnwrap(rail.limit()).date), "2027-03-01")
        let de = CaseFile(kind: .flight, counterparty: "Ryanair"); de.origin = "BER"; de.destination = "BCN"; de.travel = local(2026, 11, 8)
        XCTAssertEqual(try XCTUnwrap(de.limit()).kind, .german)
        XCTAssertEqual(DayKey.string(try XCTUnwrap(de.limit()).date), "2029-12-31")
        let pl = CaseFile(kind: .flight, counterparty: "LOT"); pl.origin = "WAW"; pl.destination = "LIS"; pl.travel = local(2026, 11, 8)
        let abroad = try XCTUnwrap(pl.limit())
        XCTAssertEqual(abroad.kind, .abroad)
        XCTAssertLessThan(abroad.remindAt, local(2027, 11, 8), "Erinnerung vor Ablauf eines Jahres")
        let new = CaseFile(kind: .flight, counterparty: "Lufthansa"); new.travel = local(2027, 10, 23)
        XCTAssertEqual(try XCTUnwrap(new.limit()).kind, .ninemonths)
        XCTAssertEqual(DayKey.string(try XCTUnwrap(new.limit()).date), "2028-07-23")
        XCTAssertNil(CaseFile(kind: .proceeding, counterparty: "X").limit())
    }

    func testOldFlightIsMarkedAsProbablyExpired() throws {
        var input = CheckInput()
        input.carrier = "LH"; input.from = "FRA"; input.to = "LIS"; input.date = day(2020, 6, 1); input.delayMinutes = 300; input.cause = .airlineFault
        let r = try XCTUnwrap(input.assess(now: day(2026, 12, 24), calendar: cal))
        XCTAssertEqual(r.verdict, .uncertain)
        XCTAssertEqual(r.reasonKeys.first, "why.flight.expired")
        input.date = day(2026, 6, 1)
        XCTAssertEqual(input.assess(now: day(2026, 12, 24), calendar: cal)?.verdict, .likely)
    }

    func testLimitationReminderAlsoAfterLetterWasSent() {
        let c = CaseFile(kind: .flight, counterparty: "Lufthansa"); c.origin = "FRA"; c.destination = "LIS"
        c.travel = day(2026, 11, 8)
        c.markSent(day(2026, 11, 14))
        XCTAssertTrue(ReminderPlanner.plans(cases: [c], calendar: cal).contains { $0.id.hasPrefix("restitu.lim.") })
        let rail = CaseFile(kind: .rail, counterparty: "DB"); rail.travel = day(2026, 11, 8)
        XCTAssertEqual(ReminderPlanner.plans(cases: [rail], calendar: cal).count, 1)
        rail.markSent(day(2026, 11, 10))
        XCTAssertFalse(ReminderPlanner.plans(cases: [rail], calendar: cal).contains { $0.id.hasPrefix("restitu.lim.") })
    }

    // MARK: M4 Annullierung und Nichtbeförderung

    func testReroutedCancellation() {
        XCTAssertEqual(flight(.cancellation, notice: 0, reroute: .offered(earlier: 0, later: 60)).reasonKeys, ["why.flight.rerouteClose"])
        // Unter 7 Tagen, 2:30 h später: Anspruch, aber halbiert (bis 3 Stunden bei 400 €).
        XCTAssertEqual(flight(.cancellation, notice: 0, reroute: .offered(earlier: 0, later: 150)).high, 200)
        XCTAssertEqual(flight(.cancellation, notice: 0, reroute: .offered(earlier: 0, later: 300)).high, 400)
        XCTAssertEqual(flight(.cancellation, notice: 7, reroute: .offered(earlier: 120, later: 239)).verdict, .unlikely)
        XCTAssertEqual(flight(.cancellation, notice: 7, reroute: .offered(earlier: 121, later: 60)).verdict, .likely)
        XCTAssertEqual(flight(.cancellation, notice: 7).high, 400)
        XCTAssertEqual(flight(.cancellation, notice: 14, reroute: .offered(earlier: 0, later: 600)).verdict, .unlikely)
        let open = flight(.cancellation, notice: 0, reroute: .unknown)
        XCTAssertEqual(open.verdict, .uncertain); XCTAssertEqual(open.high, 400)
    }

    func testDeniedBoardingIgnoresCause() {
        for cause in Cause.allCases {
            let r = flight(.deniedBoarding, cause: cause)
            XCTAssertEqual(r.verdict, .likely, cause.rawValue); XCTAssertEqual(r.low, 400, cause.rawValue)
        }
    }

    func testCertaintyTextNeverSaysMetForUnlikely() {
        XCTAssertEqual(flight(.delay, delay: 60).certaintyKey, "certainty.notMet")
        XCTAssertEqual(flight(.delay, delay: 220).certaintyKey, "certainty.high")
    }

    // MARK: M18 Neues Recht

    func testLawChangesOnTravelDay() throws {
        XCTAssertEqual(FlightLaw.on("2027-10-22"), .eu2004)
        XCTAssertEqual(FlightLaw.on("2027-10-23"), .eu2026)
        var input = CheckInput()
        input.carrier = "LH"; input.from = "FRA"; input.to = "LIS"; input.delayMinutes = 220; input.cause = .airlineFault
        input.date = day(2027, 10, 22)
        let old = try XCTUnwrap(input.assess(now: day(2027, 11, 1), calendar: cal))
        XCTAssertEqual(old.high, 400); XCTAssertEqual(old.sourceKey, "src.eu261")
        input.date = day(2027, 10, 23)
        let new = try XCTUnwrap(input.assess(now: day(2027, 11, 1), calendar: cal))
        // Die Einzelwerte des neuen Rechts sind nicht am Verordnungstext geprüft: kein Betrag, der als geltend erscheint.
        XCTAssertEqual(new.high, 0); XCTAssertFalse(new.canClaim); XCTAssertEqual(new.sourceKey, "src.eu2026")
        XCTAssertEqual(new.reasonKeys, ["why.flight.newLaw"])
        XCTAssertEqual(flight(.delay, delay: 180, law: .eu2026).verdict, .unlikely, "neu: mehr als drei Stunden")
    }

    // MARK: M6 Flughäfen und Gesellschaften

    func testAirportListIsComplete() throws {
        XCTAssertGreaterThan(Airports.all.count, 3500)
        for code in ["SIN", "EWR", "DTM", "FMM", "IBZ", "KGS"] { XCTAssertNotNil(Airports.find(code), code) }
        XCTAssertFalse(try XCTUnwrap(Airports.find("LHR")).inScope)
        XCTAssertTrue(try XCTUnwrap(Airports.find("ZRH")).inScope)
        XCTAssertTrue(try XCTUnwrap(Airports.find("RUN")).inScope)
        XCTAssertEqual(Airports.search("münchen").first?.code, "MUC")
        XCTAssertEqual(Airports.search("Munich").first?.code, "MUC")
        XCTAssertEqual(Airports.search("sin").first?.code, "SIN")
        XCTAssertTrue(Airports.search("x").isEmpty)
        var input = CheckInput()
        input.carrier = "SQ"; input.from = "FRA"; input.to = "SIN"; input.delayMinutes = 300
        XCTAssertEqual(input.assess()?.high, 600)
    }

    func testUnknownCarrierIsAskedNotRejected() throws {
        XCTAssertEqual(Carriers.scope("QS"), true)
        XCTAssertEqual(Carriers.scope("Transavia"), true)
        XCTAssertEqual(Carriers.scope("Volotea"), true)
        XCTAssertEqual(Carriers.scope("RK"), false)
        XCTAssertNil(Carriers.scope("JU"))
        XCTAssertNil(Carriers.scope("easyJet"))
        var input = CheckInput()
        input.carrier = "Unbekannt Air"; input.from = "HRG"; input.to = "PRG"; input.delayMinutes = 300
        XCTAssertEqual(input.missing, [.carrierEU])
        input.carrierEU = .unknown
        let open = try XCTUnwrap(input.assess())
        XCTAssertEqual(open.verdict, .uncertain); XCTAssertEqual(open.high, 400)
        input.carrierEU = .yes
        XCTAssertEqual(input.assess()?.verdict, .likely)
        input.carrierEU = .no
        XCTAssertEqual(input.assess()?.reasonKeys, ["why.flight.outOfScope"])
    }

    func testUnknownPlaceGivesRange() {
        let r = FlightRules.assess(FlightCase(distanceKm: 5000, departsInScope: true, arrivesInScope: nil, carrierInScope: true, disruption: .delay,
                                              arrivalDelayMinutes: 300, noticeDays: nil, cause: .airlineFault))
        XCTAssertEqual(r.low, 400); XCTAssertEqual(r.high, 600)
    }

    // MARK: M7, M20 Bahn und Bus

    func testRailTicketKinds() {
        let back = RailRules.assess(RailCase(ticketPrice: 100, arrivalDelayMinutes: 70, ticket: .returnTrip))
        XCTAssertEqual(back.high, 12.5)
        XCTAssertTrue(back.reasonKeys.contains("why.rail.return"))
        let season = RailRules.assess(RailCase(ticketPrice: 63, arrivalDelayMinutes: 70, ticket: .season))
        XCTAssertEqual(season.high, 1.5)
        XCTAssertTrue(season.reasonKeys.contains("why.rail.collect"))
        XCTAssertFalse(season.canClaim, "unter 4 € erst sammeln")
        XCTAssertTrue(RailRules.assess(RailCase(ticketPrice: 0, arrivalDelayMinutes: 70, ticket: .season, seasonRate: .long2)).canClaim)
        XCTAssertEqual(RailRules.assess(RailCase(ticketPrice: 0, arrivalDelayMinutes: 30, ticket: .season)).verdict, .uncertain)
        let cancelled = RailRules.assess(RailCase(ticketPrice: 50, arrivalDelayMinutes: 0, cancelled: true))
        XCTAssertNotEqual(cancelled.verdict, .unlikely)
        XCTAssertTrue(cancelled.reasonKeys.contains("why.rail.refund"))
    }

    func testBusOverbookingAndOpenAnswers() throws {
        var input = CheckInput()
        input.mode = .bus; input.ticketPrice = 40; input.disruption = .deniedBoarding
        input.fromCountry = "DE"; input.toCountry = "CZ"
        XCTAssertEqual(input.missing, [.busLong, .choice])
        input.busLong = .yes; input.choiceOffered = .no
        XCTAssertEqual(input.assess()?.low, 20)
        input.choiceOffered = .unknown
        XCTAssertEqual(input.assess()?.verdict, .uncertain)
        input.busLong = .no
        XCTAssertEqual(input.assess()?.reasonKeys, ["why.bus.under250"])
        XCTAssertEqual(CheckInput.disruptions(for: .rail), [.delay, .cancellation])
    }

    func testLateGroundClaimStaysOpen() {
        var input = CheckInput()
        input.fromCountry = "DE"; input.toCountry = "DE"
        input.mode = .rail; input.ticketPrice = 80; input.delayMinutes = 130; input.date = day(2026, 6, 1)
        XCTAssertEqual(input.assess(now: day(2026, 12, 24), calendar: cal)?.reasonKeys.first, "why.ground.late")
    }

    // MARK: M8 Brief

    private func completeCase(_ kind: CaseKind) -> CaseFile {
        let c = CaseFile(kind: kind, counterparty: kind == .flight ? "Lufthansa" : "FlixBus", reference: kind == .flight ? "LH 1172" : "N42")
        c.origin = kind == .flight ? "FRA" : "Berlin"; c.destination = kind == .flight ? "LIS" : "Prag"
        c.travel = local(2026, 11, 14); c.amountHigh = 400; c.amountLow = 400
        c.passengerName = "Erika Mustermann"; c.address = "Musterweg 1\n60311 Frankfurt"; c.iban = "DE89370400440532013000"
        c.disruptionRaw = Disruption.delay.rawValue; c.delayMinutes = 220
        return c
    }

    func testCompleteLetterHasNoPlaceholdersInAnyLanguage() {
        for lang in AppLang.codes {
            inLanguage(lang) {
                for kind in [CaseKind.flight, .rail, .bus] {
                    let c = completeCase(kind)
                    XCTAssertTrue(LetterBuilder.gaps(c).isEmpty)
                    let text = LetterBuilder.full(c)
                    for bad in ["[", "%@", "$@", "letter.", "src."] { XCTAssertFalse(text.contains(bad), "\(lang) \(kind): \(text)") }
                    XCTAssertTrue(text.contains("DE89 3704 0044 0532 0130 00"), lang)
                    XCTAssertTrue(text.contains("Erika Mustermann"), lang)
                }
            }
        }
    }

    func testLetterGaps() {
        let c = CaseFile(kind: .flight, counterparty: "Lufthansa", reference: "LH")
        XCTAssertEqual(LetterBuilder.gaps(c), [.name, .address, .number, .date, .route, .what])
        let full = completeCase(.flight)
        full.iban = "DE00123"
        XCTAssertEqual(LetterBuilder.gaps(full), [.iban])
        full.iban = ""
        XCTAssertTrue(LetterBuilder.gaps(full).isEmpty, "ohne IBAN geht es auch")
        full.persons = 2
        XCTAssertEqual(LetterBuilder.gaps(full), [.companions])
    }

    func testBusLetterNamesWhatHappened() {
        inLanguage("de") {
            let c = completeCase(.bus)
            c.disruptionRaw = Disruption.cancellation.rawValue
            XCTAssertTrue(LetterBuilder.full(c).contains("Die Fahrt fiel aus."))
            XCTAssertFalse(LetterBuilder.full(c).contains("Ankunft"))
            c.disruptionRaw = Disruption.deniedBoarding.rawValue
            XCTAssertTrue(LetterBuilder.full(c).contains("überbucht"))
        }
    }

    func testAmountCountsAllTravellers() {
        let c = completeCase(.flight)
        c.persons = 3; c.coTravellers = "Max Mustermann\nMia Mustermann"
        XCTAssertEqual(c.claimAmount, 1200)
        XCTAssertTrue(LetterBuilder.full(c).contains("Max Mustermann, Mia Mustermann"))
        let rail = completeCase(.rail); rail.persons = 3
        XCTAssertEqual(rail.claimAmount, 400, "bei der Bahn zählt der Fahrpreis")
    }

    func testIBANChecksum() {
        XCTAssertTrue(IBAN.isValid("de89 3704 0044 0532 0130 00"))
        XCTAssertFalse(IBAN.isValid("DE89370400440532013001"))
        XCTAssertFalse(IBAN.isValid("DE8937040044053201300"))
        XCTAssertTrue(IBAN.isValid("NL91ABNA0417164300"))
        XCTAssertEqual(IBAN.grouped("NL91ABNA0417164300"), "NL91 ABNA 0417 1643 00")
    }

    func testSentLetterIsKept() {
        let c = completeCase(.flight)
        StepDateSheet.apply(.markSent, to: c, on: local(2026, 12, 1))
        XCTAssertEqual(c.stage, .waitingFirst)
        let sent = c.letterText
        XCTAssertTrue(sent.contains("Erika Mustermann"))
        c.passengerName = "Anders"
        XCTAssertEqual(c.letterText, sent)
    }

    func testPrefillOnlyForTheSamePerson() {
        let old = completeCase(.flight)
        let empty = CaseFile(kind: .rail, counterparty: "DB")
        Ledger.prefill(empty, from: [old])
        XCTAssertEqual(empty.passengerName, "Erika Mustermann"); XCTAssertEqual(empty.iban, old.iban)
        let other = CaseFile(kind: .flight, counterparty: "LH"); other.passengerName = "Max Muster"
        Ledger.prefill(other, from: [old])
        XCTAssertTrue(other.iban.isEmpty); XCTAssertTrue(other.address.isEmpty)
    }

    // MARK: M9 Schlichtung

    func testConciliationOnlyAfterTwoMonths() {
        XCTAssertEqual(DayKey.string(Deadlines.conciliationEarliest(sent: day(2026, 12, 24), calendar: cal), calendar: cal), "2027-02-25")
        let c = CaseFile(kind: .flight, counterparty: "Lufthansa")
        c.markSent(local(2026, 12, 24)); c.markReminded(local(2027, 1, 24))
        XCTAssertEqual(CaseFlow.actions(c, now: local(2027, 2, 24)), [.paid, .rejected])
        XCTAssertEqual(CaseFlow.actions(c, now: local(2027, 2, 25)).first, .conciliation)
        c.markRejected(local(2027, 1, 28))
        XCTAssertTrue(CaseFlow.canConciliate(c, now: local(2027, 1, 28)), "nach einer Absage sofort")
        XCTAssertEqual(CaseFlow.actions(c), [.conciliation, .conciliationLink, .paid])
        let abroad = CaseFile(kind: .flight, counterparty: "LOT"); abroad.origin = "WAW"; abroad.destination = "LIS"
        abroad.markRejected()
        XCTAssertTrue(CaseFlow.actions(abroad).contains(.conciliationAbroad))
    }

    func testSecondReminderWaitsForConciliation() throws {
        let c = CaseFile(kind: .flight, counterparty: "Lufthansa")
        c.markSent(day(2026, 12, 24)); c.markReminded(day(2027, 1, 24))
        let plan = try XCTUnwrap(ReminderPlanner.plans(cases: [c], calendar: cal).first { $0.id.hasPrefix("restitu.due.") })
        XCTAssertEqual(DayKey.string(plan.date, calendar: cal), "2027-02-25")
    }

    // MARK: M10 Löschen

    func testDeleteRemovesOwnNotificationsAndSettings() throws {
        XCTAssertEqual(ReminderPlanner.own(["restitu.due.1", "core.trial", "restitu.lim.2"]), ["restitu.due.1", "restitu.lim.2"])
        let suite = try XCTUnwrap(UserDefaults(suiteName: "restitu.test.reset"))
        for key in [Prefs.focusKey, Prefs.remindersKey, Prefs.appearanceKey, AppLang.key] { suite.set("x", forKey: key) }
        Prefs.reset(suite)
        for key in [Prefs.focusKey, Prefs.remindersKey, Prefs.appearanceKey, AppLang.key] { XCTAssertNil(suite.object(forKey: key), key) }
    }

    // MARK: M11, M12, M25, M26

    func testTravelDayIsTheSameInEveryTimeZone() {
        var ny = Calendar(identifier: .gregorian); ny.timeZone = TimeZone(identifier: "America/New_York")!
        let berlinDay = DayKey.string(cal.date(from: DateComponents(year: 2027, month: 1, day: 1))!, calendar: cal)
        XCTAssertEqual(berlinDay, "2027-01-01")
        let there = DayKey.date(berlinDay, calendar: ny)!
        XCTAssertEqual(ny.component(.year, from: there), 2027)
        XCTAssertEqual(ny.component(.year, from: Deadlines.limitation(travel: there, calendar: ny)), 2030)
        XCTAssertNil(DayKey.date(""))
    }

    func testEveryStepCanBeUndone() {
        let c = CaseFile(kind: .flight, counterparty: "Lufthansa")
        XCTAssertNil(c.previousStage)
        c.markSent(); c.markReminded(); c.markConciliation(); c.markPaid(amount: 400)
        for expected in [Deadlines.Stage.conciliation, .waitingSecond, .waitingFirst, .draft] {
            c.stepBack()
            XCTAssertEqual(c.stage, expected)
        }
        XCTAssertNil(c.paidAt); XCTAssertNil(c.sentAt); XCTAssertEqual(c.paidAmount, 0)
        c.markSent(); c.markRejected(); c.stepBack()
        XCTAssertEqual(c.stage, .waitingFirst); XCTAssertNil(c.rejectedAt)
        let p = CaseFile(kind: .proceeding, counterparty: "X")
        p.markRegistered(); p.markRejected(); p.stepBack()
        XCTAssertEqual(p.stage, .registered)
        p.stepBack()
        XCTAssertEqual(p.stage, .draft)
    }

    func testBackupRoundTrip() throws {
        let c = completeCase(.flight)
        c.markSent(local(2026, 12, 1)); c.letterText = "Text"
        let records = try XCTUnwrap(BackupDocument.read(BackupDocument(cases: [c]).data))
        let copy = try XCTUnwrap(records.first).makeCase()
        XCTAssertEqual(copy.uuid, c.uuid); XCTAssertEqual(copy.stage, .waitingFirst); XCTAssertEqual(copy.travelDay, "2026-11-14")
        XCTAssertEqual(copy.iban, c.iban); XCTAssertEqual(copy.letterText, "Text"); XCTAssertEqual(copy.delayMinutes, 220)
        XCTAssertNil(BackupDocument.read(Data("{\"app\":\"Andere\",\"version\":1,\"cases\":[]}".utf8)))
    }

    func testYearsForTheFilesScreen() {
        let a = CaseFile(kind: .rail, counterparty: "DB"); a.markPaid(amount: 20, day(2025, 6, 1))
        XCTAssertEqual(Ledger.years([a], now: day(2027, 1, 2), calendar: cal), [2027, 2025])
    }

    // MARK: Eingabe, Texte, Bezahlseite

    func testAmountAndDurationParsing() {
        let de = Locale(identifier: "de"), en = Locale(identifier: "en")
        XCTAssertEqual(AmountField.parse("89,90 €", locale: de), 89.9, accuracy: 0.001)
        XCTAssertEqual(AmountField.parse("1.250,50", locale: de), 1250.5, accuracy: 0.001)
        XCTAssertEqual(AmountField.parse("1.250", locale: de), 1250, accuracy: 0.001)
        XCTAssertEqual(AmountField.parse("89.90", locale: en), 89.9, accuracy: 0.001)
        XCTAssertEqual(AmountField.parse("", locale: de), 0)
        XCTAssertEqual(DurationField.total(hours: "2", minutes: "59"), 179)
        XCTAssertEqual(DurationField.total(hours: "", minutes: "75"), 75)
        XCTAssertNil(DurationField.total(hours: "", minutes: ""))
    }

    func testTurnLineFollowsTheDeadline() {
        let c = CaseFile(kind: .flight, counterparty: "Lufthansa")
        XCTAssertTrue(TurnLine.isYours(c))
        c.markSent(local(2026, 12, 1))
        XCTAssertFalse(TurnLine.isYours(c, now: local(2026, 12, 10)))
        XCTAssertTrue(TurnLine.isYours(c, now: local(2027, 1, 5)))
    }

    func testTrialNotificationNamesTheWayOut() {
        for lang in ["de", "es", "it", "nl", "pl"] {
            let text = CoreTextsFormal.texts(for: lang)["trial.notification"] ?? ""
            XCTAssertTrue(text.contains("24") && text.contains("iPhone"), "\(lang): \(text)")
            for word in ["morgen", "mañana", "domani", "jutro"] { XCTAssertFalse(text.contains(word), "\(lang): \(text)") }
        }
    }

    func testPaywallShowsOnlyRealBenefits() {
        inLanguage("de") {
            let content = AppRecipe.paywall
            XCTAssertEqual(content.bars.count, 2)
            XCTAssertEqual(content.bars[0].fraction, 0.7, accuracy: 0.001)
            XCTAssertFalse(content.benefits.contains { $0.text.contains("Erinnerung") }, "Erinnerungen sind gratis")
            XCTAssertTrue((content.freeNote ?? "").contains("Erinnerungen"))
        }
        XCTAssertFalse(AppRecipe.config.usesAI)
    }

    func testProceedingsNameGermanyInAllLanguages() {
        let names = ["de": "Deutschland", "en": "German", "fr": "Allemagne", "es": "Alemania", "it": "Germania", "pt": "Alemanha", "nl": "Duitsland", "pl": "Niemiec"]
        for (lang, name) in names { inLanguage(lang) { XCTAssertTrue(T("proc.intro").contains(name), lang) } }
    }

    // MARK: Gestaltung „Band“ (25.12.2026)

    /// Art. 7 Abs. 2 c VO 261/2004: über 3.500 km (nicht nur innerhalb der EU) und unter 4 Stunden später höchstens die Hälfte.
    func testReductionTo300Euro() {
        func flight(_ km: Double, _ minutes: Int, arrivesInEU: Bool = false) -> Assessment {
            FlightRules.assess(FlightCase(distanceKm: km, departsInScope: true, arrivesInScope: arrivesInEU, carrierInScope: true, disruption: .delay,
                                          arrivalDelayMinutes: minutes, noticeDays: nil, cause: .airlineFault, reroute: .notOffered, law: .eu2004))
        }
        for minutes in [180, 239] {
            XCTAssertEqual(flight(3501, minutes).low, 300, "\(minutes)")
            XCTAssertEqual(flight(3501, minutes).high, 300, "\(minutes)")
            XCTAssertTrue(flight(3501, minutes).reasonKeys.contains("why.flight.longhaulHalf"))
        }
        XCTAssertEqual(flight(3501, 240).low, 600)
        XCTAssertFalse(flight(3501, 240).reasonKeys.contains("why.flight.longhaulHalf"))
        XCTAssertEqual(flight(3500, 200).low, 400, "bis 3.500 km keine Kürzung")
        XCTAssertEqual(flight(5000, 200, arrivesInEU: true).low, 400, "innerhalb der EU 400 €, keine Kürzung")
        for lang in AppLang.codes {
            inLanguage(lang) {
                let note = CheckView.reductionNote(on: day(2026, 12, 25))
                XCTAssertTrue(note.contains("300") && note.contains("500") && note.contains("4"), "\(lang): \(note)")
            }
        }
    }

    /// Der Hinweis, wohin man den Brief schickt, gilt den Nutzern und steht nie im Brief selbst.
    func testLetterNeverContainsTheChannelHint() {
        for lang in AppLang.codes {
            inLanguage(lang) {
                let c = completeCase(.flight)
                let hint = T("letter.channel"), text = LetterBuilder.full(c, now: local(2026, 12, 25))
                XCTAssertNotEqual(hint, "letter.channel", lang)
                XCTAssertFalse(text.contains(hint), lang)
                XCTAssertFalse(text.contains(T("letter.hint")), lang)
                for word in ["E-Mail", "e-mail", "email", "correo"] { XCTAssertFalse(text.contains(word), "\(lang): \(word)") }
            }
        }
    }

    /// Erstellen und Teilen starten keine Frist; erst die Antwort „gesendet“ tut es, mit dem genannten Tag.
    func testDeadlineStartsOnlyWhenSentIsConfirmed() {
        let c = completeCase(.flight)
        _ = LetterBuilder.full(c)
        XCTAssertEqual(c.stage, .draft)
        XCTAssertNil(c.activeDeadline)
        XCTAssertEqual(MiniLane.look(c, proceeding: nil, now: local(2026, 12, 25)), .draft)
        StepDateSheet.apply(.markSent, to: c, on: local(2026, 12, 24))
        XCTAssertEqual(c.stage, .waitingFirst)
        XCTAssertEqual(c.activeDeadline.map { DayKey.string($0) }, "2027-01-23")
        XCTAssertFalse(c.letterText.isEmpty)
    }

    /// Eine Regel für jedes Band: 30 Tage sind die ganze Länge, die Spitze ist der letzte Tag, ein Tag ist überall gleich lang.
    func testBandRuleIsOneScale() {
        XCTAssertEqual([-5, -1, 0, 1, 4, 13, 30, 90].map { BandRule.openDays(left: $0) }, [0, 0, 1, 1, 4, 13, 30, 30])
        let lengths = (0...30).map { BandRule.openLength($0, total: 353, tip: 24) }
        XCTAssertEqual(lengths[0], 0)
        XCTAssertEqual(lengths[1], 24, accuracy: 0.001)
        XCTAssertEqual(lengths[30], 353, accuracy: 0.001)
        for n in 2...30 { XCTAssertEqual(lengths[n] - lengths[n - 1], 329.0 / 29, accuracy: 0.001, "\(n)") }
        XCTAssertLessThan(lengths[4], lengths[13], "4 Tage sehen nach weniger aus als 13")
        XCTAssertEqual(BandRule.doneShare(left: 30), 0)
        XCTAssertEqual(BandRule.doneShare(left: -1), 1)
    }

    /// Dieselbe Akte zeigt überall dieselbe Restlänge, gleich ob Frist 1, Frist 2 oder das Ende einer Anmeldung.
    func testEveryBandUsesTheRule() throws {
        let now = local(2026, 12, 25)
        let first = completeCase(.flight), second = completeCase(.rail)
        first.markSent(local(2026, 11, 29))
        second.markSent(local(2026, 11, 10)); second.markReminded(local(2026, 12, 15))
        let p = try proceeding(until: "2027-01-07"), claim = ProceedingDetail.newCase(p)
        for (c, left) in [(first, 4), (second, 4), (claim, 13)] {
            XCTAssertEqual(FileBand.of(c, proceeding: p, now: now), .days(left))
            XCTAssertEqual(CaseStatus.daysLeft(c, p, now: now), left)
        }
        XCTAssertEqual(DeadlineSpan(file: first, now: now)?.left, 4)
        XCTAssertEqual(MiniLane.look(first, proceeding: nil, now: now), .running(26.0 / 30))
        XCTAssertEqual(MiniLane.look(claim, proceeding: p, now: now), .claim(1 - 13.0 / 30))
        XCTAssertEqual(FileBand.of(first, proceeding: nil, now: local(2027, 1, 2)), .days(0), "Frist um: nichts mehr hell")
        XCTAssertEqual(FileBand.of(completeCase(.flight), proceeding: nil, now: now), .ahead)
        first.markPaid(amount: 400, now)
        XCTAssertEqual(FileBand.of(first, proceeding: nil, now: now), .paid)
    }

    /// „Heute“ läuft hinten nach rechts, durch die Biegung und vorn zurück bis an die Pfeilspitze.
    func testTodayMarkRunsAroundTheBand() {
        for m in [BandMetrics.deadline, .deadlineTight, .result, .low, .large] {
            for width in [375.0, 393, 440] as [CGFloat] {
                let marks = (1...30).reversed().map { m.slice(open: $0, width: width) }
                XCTAssertEqual(marks[0].x, 0, accuracy: 0.01)
                XCTAssertFalse(marks[0].isFront)
                XCTAssertEqual(marks[29].x, m.neck, accuracy: 0.01)
                XCTAssertTrue(marks[29].isFront)
                XCTAssertEqual(marks.map(\.isFront).filter { $0 }.count, marks.count - (marks.firstIndex { $0.isFront } ?? 0), "einmal vorn, immer vorn")
                for s in marks { XCTAssertLessThanOrEqual(s.x, width - BandMetrics.edge + 0.01) }
                XCTAssertGreaterThan(m.clearance, 0, "Spitze und hinterer Schenkel berühren sich nicht")
            }
        }
    }

    /// Das Wort „Heute“ steht bei wenigen Tagen zwischen den Schenkeln, sonst daneben; ab 14 offenen Tagen liegt der Strich auf jedem
    /// iPhone hinten.
    func testTodayWordFindsRoom() {
        for m in [BandMetrics.deadline, .deadlineTight] { for width in [375.0, 393, 440] as [CGFloat] {
            XCTAssertEqual(BandView.todayPlace(m.slice(open: 4, width: width), metrics: m, width: width, word: 45), .gap)
            for open in 1...29 {
                let place = BandView.todayPlace(m.slice(open: open, width: width), metrics: m, width: width, word: 45)
                XCTAssertEqual(place == .above, !m.slice(open: open, width: width).isFront, "\(open)")
                if place == .above { XCTAssertGreaterThanOrEqual(open, 14, "\(width)") }
            }
        } }
        XCTAssertEqual(BandView.todayPlace(BandMetrics.low.slice(open: 4, width: 375), metrics: .low, width: 375, word: 45), .inside)
    }

    /// „26 Tage um“ steht an jedem Tag im dunklen Teil des Bandes und berührt weder „heute“ noch den Tag des Briefs.
    func testDayLabelsStayInTheirPart() {
        let text = DayPlan.Widths(back: 165, past: 84)
        for m in [BandMetrics.deadline, .deadlineTight] {
            for width in [375.0, 393, 440] as [CGFloat] {
                for open in 1...29 {
                    let plan = DayPlan(metrics: m, open: open, width: width, text: text), s = m.mark(open: open, width: width)
                    switch plan.past {
                    case .front: XCTAssertTrue(s.isFront, "\(open)")
                    case .back: XCTAssertTrue(s.isFront || s.x > m.tip + (plan.isStacked ? text.past : text.back), "\(open)")
                    case .above: XCTAssertTrue(plan.isStacked, "\(open)")
                    case .none: XCTFail("\(open): Vergangenes fehlt am Band")
                    }
                }
                XCTAssertEqual(DayPlan(metrics: m, open: 4, width: width, text: text).past, .front)
                XCTAssertEqual(DayPlan(metrics: m, open: 20, width: width, text: text).past, .back)
                XCTAssertTrue(DayPlan(metrics: m, open: 29, width: width, text: text).isStacked)
                let sentToday = DayPlan(metrics: m, open: 30, width: width, text: text)
                XCTAssertEqual(sentToday.past, DayPlan.Past.none)
                XCTAssertFalse(sentToday.isStacked)
            }
        }
    }

    /// Dieselben Tage in Worten: Vergangenes und Verbleibendes ergeben zusammen die Frist.
    func testDayLabelTexts() throws {
        let c = completeCase(.flight)
        c.markSent(local(2026, 11, 29))
        try inLanguage("de") {
            let span = try XCTUnwrap(DeadlineSpan(file: c, now: local(2026, 12, 25)))
            XCTAssertEqual(span.labels, DayLabels(past: "26\u{00A0}Tage um"))
            XCTAssertEqual(try XCTUnwrap(DeadlineSpan(file: c, now: local(2026, 11, 29))).labels.past, "")
            XCTAssertEqual(try XCTUnwrap(DeadlineSpan(file: c, now: local(2027, 1, 2))).labels, DayLabels())
        }
    }

    /// Unter der Spitze steht an jedem Tag die volle Angabe mit Einheit: einstellig, zweistellig, ein Tag, letzter Tag.
    func testLineBelowTheBandNamesTheDaysInFull() throws {
        let c = completeCase(.flight)
        c.markSent(local(2026, 11, 29))
        try inLanguage("de") {
            func line(_ month: Int, _ day: Int, past: DayPlan.Past = .front, saysToday: Bool = true) throws -> String {
                try XCTUnwrap(DeadlineSpan(file: c, now: local(month == 1 ? 2027 : 2026, month, day)))
                    .caption(past: past, saysToday: saysToday).replacingOccurrences(of: "\u{00A0}", with: " ")
            }
            XCTAssertTrue(try line(12, 25).hasPrefix("Noch 4 Tage · Frist: "), try line(12, 25))
            XCTAssertTrue(try line(12, 28).hasPrefix("Noch 1 Tag · Frist: "), try line(12, 28))
            XCTAssertTrue(try line(12, 9, past: .back).hasPrefix("Noch 20 Tage · Frist: "), try line(12, 9))
            XCTAssertTrue(try line(12, 29).hasPrefix("Heute ist der letzte Tag · Frist: "), try line(12, 29))
            XCTAssertTrue(try line(12, 29, saysToday: false).hasPrefix("Frist: "), "„heute“ steht dort schon groß")
            XCTAssertTrue(try line(12, 25, past: .none).hasSuffix(" · 26 Tage um"), "was im Band keinen Platz fand")
            XCTAssertFalse(try line(1, 2).contains("Noch"))
        }
    }

    /// Bei 12 bis 16 Tagen läge der Strich genau auf der Kante der Biegung: Er bleibt sichtbar innerhalb des Bandes, sonst steht er am Tag.
    func testTodayMarkKeepsOffTheEdge() {
        for m in [BandMetrics.deadline, .deadlineTight, .low] {
            for width in [375.0, 393, 440] as [CGFloat] {
                for open in 1...29 {
                    let day = m.slice(open: open, width: width), mark = m.mark(open: open, width: width)
                    XCTAssertLessThanOrEqual(mark.x, m.bendX(width) + 0.8 * m.radius + 0.01, "\(open)")
                    XCTAssertEqual(mark.isFront, day.isFront, "\(open)")
                    if day.x <= m.bendX(width) + 0.8 * m.radius { XCTAssertEqual(mark, day, "\(open)") }
                }
            }
        }
        XCTAssertGreaterThan(BandMetrics.step.clearance, 0)
    }

    /// Beim Eintippen trägt jedes Stück des Bandes die Antwort seines Schritts und gilt erst dann als fertig.
    func testCheckBandFollowsTheAnswers() {
        inLanguage("de") {
            var input = DemoData.newCheck()
            for step in [EditorStep.route, .what, .details] { XCTAssertTrue(CheckEditor.isAnswered(step, input)) }
            XCTAssertEqual(CheckEditor.answer(.route, input), "HAM → PMI")
            XCTAssertEqual(CheckEditor.answer(.what, input), LetterBuilder.duration(220))
            XCTAssertEqual(CheckEditor.answer(.details, input), "EW\u{00A0}7582")
            input.delayMinutes = nil
            XCTAssertFalse(CheckEditor.isAnswered(.what, input))
            XCTAssertFalse(CheckEditor.isAnswered(.route, CheckInput()))
        }
    }

    /// Das Ergebnis nennt in einem Satz den Vorfall; nur ein klares Ergebnis versteckt die Prüfpunkte hinter einem Tipp.
    func testShortResultNamesTheIncident() throws {
        let clear = try XCTUnwrap(DemoData.newCheck().assess())
        XCTAssertTrue(CheckView.isClear(clear))
        XCTAssertEqual(CheckView.why(clear.reasonKeys), "why.flight.over3h")
        var open = clear
        open.markLate("why.flight.expired")
        XCTAssertFalse(CheckView.isClear(open))
        XCTAssertNil(CheckView.why(["why.cause.unknown"]))
    }

    func testAnswersShareOneRow() throws {
        let widths = try XCTUnwrap(EvenRow.widths([90, 80, 110], total: 353, spacing: 8))
        XCTAssertEqual(widths.reduce(0, +) + 16, 353, accuracy: 0.001)
        XCTAssertEqual(widths[0] - 90, widths[2] - 110, accuracy: 0.001)
        XCTAssertNil(EvenRow.widths([200, 200], total: 353, spacing: 8), "passt nicht: untereinander")
    }

    /// „Restitu erinnert Sie am …“ nennt genau den geplanten Tag, den Tag nach Fristende, und nie einen vergangenen.
    func testPromisedReminderIsThePlannedOne() throws {
        let c = completeCase(.flight)
        XCTAssertNil(ReminderPlanner.dueDay(c, now: local(2026, 12, 25)))
        c.markSent(local(2026, 11, 29))
        let day = try XCTUnwrap(ReminderPlanner.dueDay(c, now: local(2026, 12, 25)))
        XCTAssertEqual(DayKey.string(day), "2026-12-30")
        XCTAssertTrue(ReminderPlanner.plans(cases: [c]).contains { $0.date == day })
        XCTAssertNil(ReminderPlanner.dueDay(c, now: local(2027, 1, 2)))
    }

    /// Der Kopf von „Fristen“ in jeder Lage und Sprache: Name genau einmal hervorgehoben, Betrag genannt, nichts unformatiert.
    func testLeadIsCompleteInAllLanguages() {
        for lang in AppLang.codes {
            inLanguage(lang) {
                for key in ["lead.left", "lead.today", "lead.overdue"] {
                    XCTAssertEqual(Sentence.parts(T(key, "Lufthansa")).filter(\.strong).map(\.text), ["Lufthansa"], "\(lang) \(key)")
                }
                for days in [-3, 0, 1, 4] {
                    let text = LeadSentence.spoken(party: "Lufthansa", days: days, amount: 400)
                    XCTAssertTrue(text.contains("Lufthansa") && text.contains("400"), "\(lang): \(text)")
                    for word in ["*", "%", "lead."] { XCTAssertFalse(text.contains(word), "\(lang): \(text)") }
                }
            }
        }
        inLanguage("de") {
            XCTAssertTrue(LeadSentence.spoken(party: "Lufthansa", days: 4, amount: 400).hasPrefix("Lufthansa hat noch 4\u{00A0}Tage für die Antwort."))
        }
    }

    func testClaimBandAndShortTexts() throws {
        let list = ProceedingCatalog.load(bundle: Bundle(for: CaseFile.self))
        let p = try XCTUnwrap(list.first { $0.id == "vzbv-hansewerk-fernwaerme" })
        XCTAssertEqual(p.daysLeft(now: day(2026, 12, 25)), 13)
        XCTAssertTrue(ClaimBand.fits(p, now: day(2027, 1, 7)))
        XCTAssertFalse(ClaimBand.fits(p, now: day(2027, 2, 1)))
        for lang in AppLang.codes {
            inLanguage(lang) {
                for p in list { XCTAssertNotEqual(T("proc.short." + p.id), "proc.short." + p.id, "\(lang) \(p.id)") }
            }
        }
    }

    /// Ganz oben auf „Verfahren“ steht eine Klage nur, solange ihre Anmeldung bald endet und man nicht angemeldet ist.
    func testFeaturedClaim() throws {
        let list = ProceedingCatalog.load(bundle: Bundle(for: CaseFile.self))
        let now = day(2026, 12, 25)
        XCTAssertEqual(ProceedingsView.featured(list, cases: [], now: now)?.id, "vzbv-hansewerk-fernwaerme")
        let c = ProceedingDetail.newCase(try XCTUnwrap(ProceedingsView.featured(list, cases: [], now: now)))
        // Vorbereitet, aber noch nicht angemeldet: Die Klage steht nur noch bei den eigenen Akten, dort mit ihrer Frist ganz oben.
        XCTAssertNil(ProceedingsView.featured(list, cases: [c], now: now))
        let agenda = Agenda([c], now: now) { id in list.first { $0.id == id } }
        XCTAssertEqual(agenda.leadProceeding?.id, c.proceedingID)
        c.markRegistered(now)
        XCTAssertNil(ProceedingsView.featured(list, cases: [c], now: now))
        XCTAssertEqual(MiniLane.look(c, proceeding: nil, now: now), .claimRegistered)
        XCTAssertNil(ProceedingsView.featured(list, cases: [], now: day(2027, 1, 9)))
    }

    func testMiniLaneShowsTheStage() {
        let c = completeCase(.flight), now = Date.now
        c.markSent(Calendar.current.date(byAdding: .day, value: -15, to: now)!)
        XCTAssertEqual(MiniLane.look(c, proceeding: nil, now: now), .running(0.5))
        c.markRejected(); XCTAssertEqual(MiniLane.look(c, proceeding: nil, now: now), .rejected)
        c.markConciliation(); XCTAssertEqual(MiniLane.look(c, proceeding: nil, now: now), .conciliation)
        c.markPaid(amount: 400); XCTAssertEqual(MiniLane.look(c, proceeding: nil, now: now), .paid)
    }

    /// Jeder Grund hat in jeder Sprache eine Kurzform.
    func testEveryReasonHasAShortForm() throws {
        for lang in AppLang.codes {
            try inLanguage(lang) {
                let url = try XCTUnwrap(AppLang.bundle.url(forResource: "Localizable", withExtension: "strings"))
                let table = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String])
                let keys = table.keys.filter { $0.hasPrefix("why.") && !$0.hasSuffix(".short") }
                XCTAssertGreaterThan(keys.count, 30)
                for key in keys {
                    let short = table[key + ".short"] ?? ""
                    XCTAssertFalse(short.isEmpty, "\(lang) \(key)")
                    XCTAssertLessThanOrEqual(short.count, 70, "\(lang) \(key)")
                }
            }
        }
    }

    func testMarkedSentenceAndTripLines() {
        XCTAssertEqual(Sentence.parts("Ab **3 Stunden** gilt").map(\.text), ["Ab ", "3 Stunden", " gilt"])
        XCTAssertEqual(Sentence.parts("Ab **3 Stunden** gilt").map(\.strong), [false, true, false])
        inLanguage("de") {
            for mode in TransportMode.allCases {
                XCTAssertFalse(T("check.sentence.\(mode.rawValue)").contains("*"), mode.rawValue)
                XCTAssertFalse(ClaimRates.rows(mode).isEmpty)
            }
            var input = DemoData.newCheck()
            XCTAssertTrue(CheckView.tripLines(input).route.hasPrefix("Hamburg →\u{00A0}"), CheckView.tripLines(input).route)
            XCTAssertGreaterThan(CheckView.tripLines(input).route.count, "Hamburg → ".count)
            XCTAssertEqual(CheckView.tripLines(input).detail, "3\u{00A0}Std.\u{00A0}40\u{00A0}Min. später als geplant")
            XCTAssertEqual(CheckView.places(input).from, "Hamburg")
            input.disruption = .cancellation
            XCTAssertEqual(CheckView.tripLines(input).detail, T("disruption.cancellation"))
            input.to = ""
            XCTAssertEqual(CheckView.tripLines(input).route, "Hamburg")
            // Beim Fernbus zählt die Abfahrt: keine Verspätung am Ziel behaupten.
            input.mode = .bus; input.disruption = .delay
            XCTAssertEqual(CheckView.tripLines(input).detail, "")
        }
    }

    /// Der Satz auf „Prüfen“ nennt dieselben Grenzen, die `Rules.swift` rechnet; „So wird gerechnet“ nennt je Betrag die Bedingung,
    /// 400 € innerhalb der EU direkt beim höchsten Betrag und die Kürzung in einem ganzen Satz.
    func testLimitsOnTheStartAreAlwaysNamed() {
        let now = day(2026, 12, 25)
        for lang in AppLang.codes {
            inLanguage(lang) {
                let flight = T("check.sentence.flight"), rail = T("check.sentence.rail")
                for part in ["3", "250", "600"] { XCTAssertTrue(flight.contains(part), "\(lang): \(flight)") }
                for part in ["60", "25", "50"] { XCTAssertTrue(rail.contains(part), "\(lang): \(rail)") }
                let rows = ClaimRates.rows(.flight)
                XCTAssertEqual(rows.count, 3, lang)
                XCTAssertTrue(rows[0].amount.contains("250"), lang)
                XCTAssertTrue(rows[2].amount.contains("600") && rows[2].note.contains("400") && rows[2].note.count > 8, "\(lang): \(rows[2])")
                XCTAssertTrue(rows[0].note.isEmpty && rows[1].note.isEmpty, lang)
                for (date, part) in [(now, "300"), (day(2027, 11, 1), "2026/2202")] {
                    let note = CheckView.reductionNote(on: date)
                    XCTAssertTrue(note.contains(part) && CheckView.exceptions(.flight, on: date).contains(note), "\(lang): \(note)")
                }
                XCTAssertEqual(CheckView.exceptions(.bus, on: now), [T("check.note.bus")], lang)
            }
        }
    }

    /// Das Muster des Beispielcodes ist vollständig: neun gleich lange Zeilen aus Hexziffern.
    func testSampleCodeIsWellFormed() {
        XCTAssertEqual(SampleCode.rows.count, 9)
        for row in SampleCode.rows {
            XCTAssertEqual(row.count, (SampleCode.columns + 3) / 4)
            XCTAssertTrue(row.allSatisfy(\.isHexDigit))
        }
    }

    /// Ein Vorfall, den es beim Verkehrsmittel nicht gibt, wird beim Eintippen zur Verspätung.
    func testEditorStartsWithAPossibleDisruption() {
        var input = CheckInput()
        input.mode = .rail; input.disruption = .deniedBoarding
        XCTAssertEqual(CheckEditor.start(input).disruption, .delay)
        input.mode = .flight
        XCTAssertEqual(CheckEditor.start(input).disruption, .deniedBoarding)
    }

    /// Die drei Schritte stehen nur da, solange man sich anmelden kann.
    func testRegistrationSteps() throws {
        let p = try proceeding(until: "2027-01-07")
        let c = ProceedingDetail.newCase(p)
        XCTAssertTrue(RegistrationFields.showsSteps(c, p, now: day(2026, 12, 25)))
        XCTAssertFalse(RegistrationFields.showsSteps(c, p, now: day(2027, 1, 9)))
        c.markRegistered(day(2026, 12, 25))
        XCTAssertFalse(RegistrationFields.showsSteps(c, p, now: day(2026, 12, 25)))
        for lang in AppLang.codes {
            inLanguage(lang) {
                XCTAssertEqual(RegistrationFields.steps.count, 3)
                XCTAssertTrue(RegistrationFields.steps[2].contains(T("reg.markRegistered")), lang)
            }
        }
    }

    /// „13 Tage“ steht ohne Lücke hinter der „1“ (keine tabellarischen Ziffern) und beginnt an der Textkante.
    func testLeadingOneIsFlush() {
        for text in ["13 Tage", "400,00 €"] { XCTAssertLessThan(Typo.leadingGap(text, size: 52), 8, text) }
        XCTAssertEqual(Typo.leadingGap("", size: 52), 0)
        let plain = UIFont.systemFont(ofSize: 52), tabular = UIFont.monospacedDigitSystemFont(ofSize: 52, weight: .regular)
        XCTAssertLessThan(Typo.width("13", plain), Typo.width("13", tabular))
    }

    /// Der Verlauf einer Akte: Vergangenes, heute, was aussteht; je Stand der passende nächste Schritt.
    func testCaseTimeline() {
        inLanguage("de") {
            let c = completeCase(.flight)
            XCTAssertEqual(CaseTimeline.steps(c, now: local(2026, 12, 25)).map(\.state), [.open, .open])
            c.markSent(local(2026, 11, 29))
            let running = CaseTimeline.steps(c, now: local(2026, 12, 25))
            XCTAssertEqual(running.map(\.state), [.done, .today, .open, .open])
            XCTAssertEqual(running.map(\.title), [T("case.tl.sent"), T("band.today"), T("case.tl.end"), T("deadlines.remind")])
            XCTAssertTrue(running[1].value.contains("4\u{00A0}Tage"), running[1].value)
            // Am letzten Tag steht das Fristende bei „Heute“ und nicht noch einmal darunter.
            let last = CaseTimeline.steps(c, now: local(2026, 12, 29))
            XCTAssertEqual(last.map(\.state), [.done, .today, .open])
            XCTAssertEqual(last[1].value, T("case.tl.end"))
            // Frist um: Das Letzte ist heute, der nächste Schritt ist der Hauptknopf.
            let over = CaseTimeline.steps(c, now: local(2027, 1, 2))
            XCTAssertEqual(over.map(\.state), [.done, .done, .today])
            XCTAssertEqual(over[2].value, "Sie sind am Zug")
            c.markRejected(local(2026, 12, 24))
            XCTAssertEqual(CaseTimeline.steps(c, now: local(2026, 12, 25)).map(\.state), [.done, .done, .open])
            c.markConciliation(local(2026, 12, 25))
            let applied = CaseTimeline.steps(c, now: local(2026, 12, 25))
            XCTAssertEqual(applied.map(\.title), [T("case.tl.sent"), T("case.rejected"), T("case.tl.applied"), T("case.tl.result")])
            c.markPaid(amount: 400, local(2026, 12, 25))
            XCTAssertTrue(CaseTimeline.steps(c, now: local(2026, 12, 25)).allSatisfy { $0.state == .done })
        }
        XCTAssertTrue(CaseTimeline.steps(CaseFile(kind: .proceeding, counterparty: "HanseWerk")).isEmpty)
    }

    /// Das Blatt „gesendet am“ zeigt dieselbe Frist, die danach in der Akte läuft.
    @MainActor func testStepDatePreviewMatchesCase() {
        let day = local(2026, 12, 20)
        let c = CaseFile(kind: .flight, counterparty: "Lufthansa")
        c.markSent(day)
        XCTAssertEqual(StepDateSheet.deadline(.markSent, on: day), c.activeDeadline)
        c.markReminded(day)
        XCTAssertEqual(StepDateSheet.deadline(.markReminded, on: day), c.activeDeadline)
        XCTAssertNil(StepDateSheet.deadline(.rejected, on: day))
    }

    /// Eintippen in drei Schritten; jede fehlende Angabe hat genau einen Schritt, und wer ergänzt, landet dort.
    func testEditorSteps() {
        let empty = CheckInput()
        XCTAssertEqual(EditorStep.all(empty, afterScan: false), [.route, .what, .details])
        XCTAssertEqual(EditorStep.all(empty, afterScan: true), [.what, .route, .details])
        var input = DemoData.newCheck()
        XCTAssertEqual(EditorStep.all(input, afterScan: true), [.what, .details])
        let steps = EditorStep.all(input, afterScan: false)
        XCTAssertEqual(EditorStep.start(input, steps: steps, hasInput: true, afterScan: false), 0)
        input.delayMinutes = nil
        XCTAssertEqual(EditorStep.start(input, steps: steps, hasInput: true, afterScan: false), 1)
        XCTAssertEqual(EditorStep.start(input, steps: steps, hasInput: false, afterScan: false), 0)
        for need in CheckInput.Need.allCases { XCTAssertTrue(steps.contains(EditorStep.of(need)), need.rawValue) }
    }

    /// „Weiter“ geht erst, wenn Start und Ziel genannt sind; Leerzeichen zählen nicht.
    func testRouteNeedsBothEnds() {
        var input = CheckInput()
        XCTAssertFalse(CheckEditor.hasRoute(input))
        input.from = "HAM"
        XCTAssertFalse(CheckEditor.hasRoute(input))
        input.to = "  "
        XCTAssertFalse(CheckEditor.hasRoute(input))
        input.to = "PMI"
        XCTAssertTrue(CheckEditor.hasRoute(input))
    }

    /// Schaft und Spitze sind ein Umriss: Genau am Übergang ist der Pfeil gefüllt, und die Länge folgt dem Anteil.
    func testStraightArrowsHaveNoSeam() {
        let rect = CGRect(x: 0, y: 0, width: 200, height: 24)
        let back = BackArrow(share: 0.7).path(in: rect), lane = DayArrowShape(band: 30).path(in: CGRect(x: 0, y: 0, width: 200, height: 44))
        for x in stride(from: 22.0, through: 26, by: 0.25) { XCTAssertTrue(lane.contains(CGPoint(x: x, y: 22)), "\(x)") }
        for x in stride(from: 21.0, through: 23, by: 0.25) { XCTAssertTrue(back.contains(CGPoint(x: x, y: 12)), "\(x)") }
        XCTAssertEqual(back.boundingRect.maxX, 140, accuracy: 0.01)
        XCTAssertEqual(lane.boundingRect.width, 200, accuracy: 0.01)
    }

    /// Auf „Ich“ steht genau der Absender, den der nächste Brief bekommt.
    func testSenderIsTheOneTheNextLetterGets() {
        XCTAssertNil(Ledger.sender([CaseFile(kind: .flight, counterparty: "Lufthansa")]))
        let old = completeCase(.flight), next = CaseFile(kind: .rail, counterparty: "Deutsche Bahn")
        Ledger.prefill(next, from: [old])
        XCTAssertEqual(Ledger.sender([old])?.passengerName, next.passengerName)
        XCTAssertEqual(Ledger.sender([old])?.address, next.address)
    }

    func testMarksOnTheProfileStayFew() {
        XCTAssertTrue(ProfileView.marks(open: 2, done: 2) == (2, 2, 0))
        XCTAssertTrue(ProfileView.marks(open: 9, done: 3) == (4, 1, 7))
        XCTAssertTrue(ProfileView.marks(open: 0, done: 8) == (0, 5, 3))
    }

    /// Der Zeitraum steht in jeder Sprache beim Preis, die Verlängerung in der Zeile unter dem Knopf.
    func testPricesNameTheirPeriod() {
        let year = PlusPlan(id: "y", isYearly: true, price: "19,99 €", trialDays: 7), month = PlusPlan(id: "m", isYearly: false, price: "2,99 €")
        for lang in AppLang.codes {
            inLanguage(lang) {
                XCTAssertGreaterThan(year.priceLine.count, year.price.count + 3, lang)
                XCTAssertGreaterThan(month.priceLine.count, month.price.count + 3, lang)
                XCTAssertTrue(month.chargeLine().contains(". "), lang)
            }
        }
        inLanguage("de") {
            XCTAssertEqual(year.priceLine, "19,99 € im\u{00A0}Jahr")
            XCTAssertTrue(year.chargeLine().contains("Verlängert sich automatisch"))
        }
    }
}
