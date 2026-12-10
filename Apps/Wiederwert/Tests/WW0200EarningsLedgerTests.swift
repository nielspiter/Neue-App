import XCTest
@testable import Wiederwert

/// WW-0200: Einnahmen als Rechnung ohne Sparziel; Zeitangaben nur mit beiden Zeitpunkten.
final class WW0200EarningsLedgerTests: XCTestCase {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return calendar
    }
    private let day: TimeInterval = 86_400
    private let start = Date(timeIntervalSince1970: 1_796_644_800)

    private func entry(_ price: Double, boerse: String, listed: Date?, sold: Date?, reported: Bool = false) -> EarningsLedger.Entry {
        EarningsLedger.Entry(id: UUID(), soldPrice: price, soldAt: sold, listedAt: listed, boerse: boerse, reportedByBoerse: reported)
    }

    func testRechnung() {
        let fast = entry(30, boerse: "kleinanzeigen", listed: start, sold: start + 2 * day)
        let ledger = EarningsLedger.make([
            fast,
            entry(65, boerse: "kleinanzeigen", listed: start, sold: start + 10 * day),
            entry(60, boerse: "ebay", listed: nil, sold: start + 1 * day, reported: true),
            entry(0, boerse: "", listed: start, sold: nil),
        ], calendar: calendar)
        XCTAssertEqual(ledger.revenue, 155)
        XCTAssertEqual(ledger.soldCount, 4)
        XCTAssertEqual(ledger.averagePerItem ?? 0, 155.0 / 3, accuracy: 0.001, "nur Verkäufe mit Betrag")
        XCTAssertEqual(ledger.perBoerse.map(\.boerse), ["kleinanzeigen", "ebay", ""])
        XCTAssertEqual(ledger.perBoerse.first?.revenue, 95)
        XCTAssertEqual(ledger.perBoerse.first { $0.boerse == "ebay" }?.fromBoerse, 1)
        XCTAssertEqual(ledger.fastest, EarningsLedger.Fastest(itemID: fast.id, days: 2), "eBay ohne „online seit“ zählt nicht")
    }

    func testOhneZeitpunkteKeinSchnellsterVerkauf() {
        let ledger = EarningsLedger.make([entry(10, boerse: "vinted", listed: nil, sold: start)], calendar: calendar)
        XCTAssertNil(ledger.fastest)
        XCTAssertNil(EarningsLedger.make([], calendar: calendar).averagePerItem)
    }

    func testTageOnline() {
        XCTAssertEqual(EarningsLedger.daysOnline(listedAt: start, now: start + 21 * day, calendar: calendar), 21)
        XCTAssertNil(EarningsLedger.daysOnline(listedAt: nil, now: start, calendar: calendar))
    }
}
