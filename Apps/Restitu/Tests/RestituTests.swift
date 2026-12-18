import XCTest
@testable import Restitu

/// Bordkarte, Prüfung, Akten-Schritte, Katalog, Erinnerungen und Anschreiben.
final class RestituTests: XCTestCase {
    private func pad(_ s: String, _ n: Int) -> String { s.padding(toLength: n, withPad: " ", startingAt: 0) }

    private var samplePass: String {
        "M1" + pad("MUSTERMANN/ERIKA MS", 20) + "E" + pad("X7KQ2P", 7) + "FRA" + "LIS" + pad("LH", 3) + "01172" + "318" + "Y" + "012A" + pad("0042", 5) + "1" + "00"
    }

    private var cal: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return c
    }

    private func date(_ y: Int, _ m: Int, _ d: Int) -> Date { cal.date(from: DateComponents(year: y, month: m, day: d))! }

    // MARK: Bordkarte

    func testParsesBoardingPass() throws {
        XCTAssertEqual(samplePass.count, 60)
        let p = try XCTUnwrap(BoardingPassParser.parse(samplePass))
        XCTAssertEqual(p.passengerName, "Erika Mustermann")
        XCTAssertEqual(p.bookingCode, "X7KQ2P")
        XCTAssertEqual(p.from, "FRA")
        XCTAssertEqual(p.to, "LIS")
        XCTAssertEqual(p.carrier, "LH")
        XCTAssertEqual(p.flightNumber, "1172")
        XCTAssertEqual(p.flight, "LH 1172")
        XCTAssertEqual(p.dayOfYear, 318)
    }

    func testBoardingPassDateIsNotInFuture() throws {
        let p = try XCTUnwrap(BoardingPassParser.parse(samplePass))
        // Tag 318 = 14. Nov. (2026); am 10. Jan. 2027 ist das jüngste passende Datum im Vorjahr.
        let d = try XCTUnwrap(p.date(now: date(2027, 1, 10), calendar: cal))
        XCTAssertEqual(cal.component(.year, from: d), 2026)
        XCTAssertEqual(cal.component(.month, from: d), 11)
        XCTAssertEqual(cal.component(.day, from: d), 14)
    }

    func testRejectsOtherBarcodes() {
        XCTAssertNil(BoardingPassParser.parse("https://example.com"))
        XCTAssertNil(BoardingPassParser.parse(String(repeating: "X", count: 60)))
    }

    func testDisplayName() {
        XCTAssertEqual(BoardingPassParser.displayName("MUELLER/HANS PETER MR"), "Hans Peter Mueller")
        XCTAssertEqual(BoardingPassParser.displayName("SOLO"), "Solo")
    }

    // MARK: Prüfung

    func testCheckFromBoardingPassGives400ForFrankfurtLisbon() throws {
        var input = CheckInput()
        input.apply(try XCTUnwrap(BoardingPassParser.parse(samplePass)), now: date(2026, 12, 14))
        input.disruption = .delay
        input.delayMinutes = 220
        input.cause = .airlineFault
        let a = try XCTUnwrap(input.assess())
        XCTAssertEqual(a.low, 400)
        XCTAssertEqual(a.high, 400)
        let c = input.makeCase(a)
        XCTAssertEqual(c.counterparty, "Lufthansa")
        XCTAssertEqual(c.reference, "LH 1172")
        XCTAssertEqual(c.kind, .flight)
        XCTAssertEqual(c.claimAmount, 400)
        XCTAssertEqual(c.stage, .draft)
    }

    func testCheckNeedsDistanceForUnknownAirports() {
        var input = CheckInput()
        input.from = "XXX"; input.to = "YYY"; input.carrier = "LH"; input.delayMinutes = 240
        XCTAssertNil(input.assess())
        input.distanceKm = 1000
        XCTAssertEqual(input.assess()?.high, 250)
    }

    func testRailCheckNeedsPrice() {
        var input = CheckInput()
        input.mode = .rail
        input.delayMinutes = 130
        XCTAssertNil(input.assess())
        input.ticketPrice = 89.90
        XCTAssertEqual(input.assess()?.high ?? 0, 44.95, accuracy: 0.001)
    }

    func testEUCarrierList() {
        XCTAssertTrue(Carriers.isEU("lh"))
        XCTAssertTrue(Carriers.isEU("FR"))
        XCTAssertFalse(Carriers.isEU("EK"))
        XCTAssertEqual(Carriers.name("AF"), "Air France")
        XCTAssertEqual(Carriers.name("zz"), "ZZ")
    }

    // MARK: Akte und Fristen

    func testCaseStepsAndDeadlines() {
        // Die Akte rechnet mit dem Kalender des iPhones; deshalb hier derselbe Kalender (sonst Zeitzonen-Versatz auf dem Prüfrechner).
        let cur = Calendar.current
        func day(_ y: Int, _ m: Int, _ d: Int) -> Date { cur.date(from: DateComponents(year: y, month: m, day: d))! }
        let c = CaseFile(kind: .flight, counterparty: "Lufthansa")
        XCTAssertNil(c.activeDeadline)
        c.markSent(day(2026, 11, 14))
        XCTAssertEqual(c.stage, .waitingFirst)
        XCTAssertEqual(Deadlines.daysLeft(until: c.activeDeadline!, now: day(2026, 12, 10), calendar: cur), 4)
        c.markReminded(day(2026, 12, 15))
        XCTAssertEqual(c.stage, .waitingSecond)
        XCTAssertEqual(Deadlines.daysLeft(until: c.activeDeadline!, now: day(2026, 12, 15), calendar: cur), 14)
        c.markPaid(amount: 400, day(2026, 12, 20))
        XCTAssertFalse(c.isOpen)
        XCTAssertNil(c.activeDeadline)
    }

    func testLedgerRecoveredAndStaircase() {
        let a = CaseFile(kind: .rail, counterparty: "DB"); a.markPaid(amount: 22.48, date(2026, 3, 5))
        let b = CaseFile(kind: .flight, counterparty: "FR"); b.markPaid(amount: 400, date(2026, 6, 1))
        let old = CaseFile(kind: .flight, counterparty: "X"); old.markPaid(amount: 250, date(2025, 6, 1))
        let open = CaseFile(kind: .flight, counterparty: "LH"); open.markSent(date(2026, 11, 14))
        let all = [a, b, old, open]
        XCTAssertEqual(Ledger.recovered(all, year: 2026, calendar: cal), 422.48, accuracy: 0.001)
        let stairs = Ledger.staircase(all, year: 2026, calendar: cal)
        XCTAssertEqual(stairs.count, 12)
        XCTAssertEqual(stairs[1], 0)
        XCTAssertEqual(stairs[2], 22.48, accuracy: 0.001)
        XCTAssertEqual(stairs[11], 422.48, accuracy: 0.001)
        XCTAssertEqual(Ledger.byDeadline(all).first?.counterparty, "LH")
    }

    func testFreeLimit() {
        XCTAssertTrue(Ledger.canAdd(openCount: 0, hasAccess: false))
        XCTAssertFalse(Ledger.canAdd(openCount: 1, hasAccess: false))
        XCTAssertTrue(Ledger.canAdd(openCount: 5, hasAccess: true))
    }

    // MARK: Katalog

    func testCatalogDecodesAndGroups() throws {
        let json = """
        [{"id":"a","kind":"energy","title":"T","plaintiff":"vzbv","defendant":"X","affected":"…","court":null,
          "source":"https://www.vzbv.de","verified":false,"remedy":true},
         {"id":"b","kind":"data","title":"U","plaintiff":"vzbv","defendant":"Y","affected":"…","court":"OLG",
          "source":"https://www.vzbv.de","verified":true,"remedy":false}]
        """
        let list = ProceedingCatalog.decode(Data(json.utf8))
        XCTAssertEqual(list.count, 2)
        let groups = ProceedingCatalog.grouped(list)
        XCTAssertEqual(groups.map(\.0), [.data, .energy])
    }

    func testCatalogCountryFilterAndOrder() {
        let json = """
        [{"id":"c","kind":"telecom","title":"C","plaintiff":"vzbv","defendant":"Z","affected":"…","court":null,
          "source":"https://www.vzbv.de","verified":false,"remedy":true,"registration":"closed"},
         {"id":"a","kind":"energy","title":"A","plaintiff":"vzbv","defendant":"X","affected":"…","court":null,
          "source":"https://www.vzbv.de","verified":false,"remedy":true,"country":"at","registration":"soon"},
         {"id":"b","kind":"data","title":"B","plaintiff":"vzbv","defendant":"Y","affected":"…","court":"OLG","caseNumber":"3 VKl 1/25",
          "source":"https://www.vzbv.de","verified":false,"remedy":false,"country":"DE","registration":"open","asOf":"2026-12-17"}]
        """
        let list = ProceedingCatalog.decode(Data(json.utf8))
        XCTAssertEqual(list.count, 3)
        XCTAssertEqual(ProceedingCatalog.countries(list), ["AT", "DE"])
        XCTAssertEqual(ProceedingCatalog.filtered(list, country: nil).map(\.id), ["b", "a", "c"])
        XCTAssertEqual(ProceedingCatalog.filtered(list, country: "DE").map(\.id), ["b", "c"])
        XCTAssertEqual(list.first { $0.id == "c" }?.countryCode, "DE")
        XCTAssertEqual(list.first { $0.id == "b" }?.caseNumber, "3 VKl 1/25")
    }

    func testBundledCatalogHasSourceForEveryEntry() {
        let list = ProceedingCatalog.load(bundle: Bundle(for: CaseFile.self))
        XCTAssertFalse(list.isEmpty)
        XCTAssertGreaterThanOrEqual(list.count, 7)
        XCTAssertEqual(Set(list.map(\.id)).count, list.count)
        for p in list {
            XCTAssertTrue(p.source.absoluteString.hasPrefix("https://"), p.id)
            XCTAssertNotNil(p.registration, p.id)
            XCTAssertNotNil(p.asOf, p.id)
        }
    }

    // MARK: Erinnerungen und Anschreiben

    func testReminderPlans() {
        let c = CaseFile(kind: .flight, counterparty: "LH", reference: "LH 1172")
        c.markSent(date(2026, 11, 14))
        let draft = CaseFile(kind: .flight, counterparty: "FR")
        draft.travelDate = date(2026, 5, 1)
        let plans = ReminderPlanner.plans(cases: [c, draft], calendar: cal)
        XCTAssertEqual(plans.count, 2)
        XCTAssertTrue(plans.contains { $0.id.hasPrefix("restitu.due.") })
        XCTAssertTrue(plans.contains { $0.id.hasPrefix("restitu.lim.") })
    }

    func testLetterContainsFactsAndAmount() {
        let c = CaseFile(kind: .flight, counterparty: "Lufthansa", reference: "LH 1172")
        c.origin = "FRA"; c.destination = "LIS"; c.amountLow = 400; c.amountHigh = 400
        c.travelDate = date(2026, 11, 14); c.passengerName = "Erika Mustermann"
        let text = LetterBuilder.full(c)
        XCTAssertTrue(text.contains("LH 1172"))
        XCTAssertTrue(text.contains("FRA"))
        XCTAssertTrue(text.contains("Erika Mustermann"))
        XCTAssertTrue(text.contains("400"))
        XCTAssertEqual(LetterBuilder.fields(c).count, 4)
    }

    func testLetterNamesTheDisruptionPrecisely() {
        let c = CaseFile(kind: .flight, counterparty: "Lufthansa", reference: "LH 1172")
        c.reasonKeys = ["why.flight.scope", "why.flight.over3h"]
        XCTAssertEqual(LetterBuilder.flightWhatKey(c), "letter.flight.what.delay")
        c.reasonKeys = ["why.flight.scope", "why.flight.cancelShortNotice"]
        XCTAssertEqual(LetterBuilder.flightWhatKey(c), "letter.flight.what.cancel")
        c.reasonKeys = ["why.flight.denied"]
        XCTAssertEqual(LetterBuilder.flightWhatKey(c), "letter.flight.what.denied")
    }
}
