import XCTest
@testable import Lichtung

final class ExpiryParserTests: XCTestCase {
    private var cal: Calendar = { var c = Calendar(identifier: .gregorian); c.timeZone = TimeZone(identifier: "Europe/Vienna")!; return c }()
    private func day(_ y: Int, _ m: Int, _ d: Int) -> Date { cal.date(from: DateComponents(year: y, month: m, day: d))! }

    func testBoardingPassGerman() {
        let f = ExpiryParser.evaluate(text: "Bordkarte · Flug OS 231 · VIE → BER · 03.11.2026 · Gate C36 · Sitz 14A",
                                      captured: day(2026, 11, 2), calendar: cal)
        XCTAssertEqual(f?.kind, .boardingPass)
        XCTAssertEqual(f?.expiresOn, day(2026, 11, 3))
        XCTAssertTrue(f!.isExpired(now: day(2026, 12, 14), calendar: cal))
        XCTAssertFalse(f!.isExpired(now: day(2026, 11, 3), calendar: cal))
    }

    func testConcertTicketMonthName() {
        let f = ExpiryParser.evaluate(text: "Eintrittskarte Konzert Stadthalle – Einlass 19:00 – 12. Mai 2026",
                                      captured: day(2026, 3, 1), calendar: cal)
        XCTAssertEqual(f?.kind, .ticket)
        XCTAssertEqual(f?.expiresOn, day(2026, 5, 12))
        XCTAssertTrue(f?.dateFromText ?? false)
    }

    func testEnglishUSDate() {
        let f = ExpiryParser.evaluate(text: "Admission ticket · May 12, 2025 · Seat 22", captured: day(2025, 4, 1), calendar: cal)
        XCTAssertEqual(f?.expiresOn, day(2025, 5, 12))
    }

    func testParcelCodeGetsBuffer() {
        let f = ExpiryParser.evaluate(text: "Abholcode 418-22 · Paketshop Kirchengasse · abholbereit ab 20.11.",
                                      captured: day(2026, 11, 20), calendar: cal)
        XCTAssertEqual(f?.kind, .parcelCode)
        XCTAssertEqual(f?.expiresOn, day(2026, 11, 27))
    }

    func testOneTimeCodeExpiresNextDay() {
        let f = ExpiryParser.evaluate(text: "Ihr Bestätigungscode lautet 482913", captured: day(2026, 12, 1), calendar: cal)
        XCTAssertEqual(f?.kind, .oneTimeCode)
        XCTAssertEqual(f?.expiresOn, day(2026, 12, 2))
    }

    func testPlainScreenshotGivesNoSuggestion() {
        XCTAssertNil(ExpiryParser.evaluate(text: "Rezept Linsensuppe: 200 g Linsen, 1 Zwiebel", captured: day(2026, 1, 1), calendar: cal))
    }

    func testValidUntilWithoutKnownKind() {
        let f = ExpiryParser.evaluate(text: "Aktion gültig bis 31.01.2026", captured: day(2026, 1, 2), calendar: cal)
        XCTAssertEqual(f?.expiresOn, day(2026, 1, 31))
    }

    func testYearlessDateRollsOver() {
        let d = ExpiryParser.dates(in: "Reservierung am 5.1.", captured: day(2026, 12, 20), calendar: cal)
        XCTAssertEqual(d.first, day(2027, 1, 5))
    }

    func testTimeIsNotADate() {
        XCTAssertTrue(ExpiryParser.dates(in: "Einlass 19:30", captured: day(2026, 1, 1), calendar: cal).isEmpty)
    }

    func testOtherLanguages() {
        XCTAssertEqual(ExpiryParser.classify("Carte d'embarquement vol AF 1234"), .boardingPass)
        XCTAssertEqual(ExpiryParser.classify("Kod odbioru paczkomat 123456"), .parcelCode)
        XCTAssertEqual(ExpiryParser.dates(in: "3 de noviembre de 2026", captured: day(2026, 1, 1), calendar: cal).first, day(2026, 11, 3))
    }
}
