import XCTest
import PhotoCore
@testable import Pendelplan

/// Am Kaufknopf stehen Betrag, Zeitraum und Verlängerung, passend zum gewählten Abo.
@MainActor
final class VerlaengerungTests: XCTestCase {
    func testZeileNenntBetragZeitraumUndVerlaengerung() {
        let jahr = PlusPlan(id: "jahr", isYearly: true, price: "29,99 €", perMonth: nil, trialDays: 7, product: nil)
        let monat = PlusPlan(id: "monat", isYearly: false, price: "4,99 €", perMonth: nil, trialDays: 0, product: nil)
        for (zeile, preis, zeitraum) in [(jahr.renewalLine, "29,99 €", CoreText.current("period.year")), (monat.renewalLine, "4,99 €", CoreText.current("period.month"))] {
            XCTAssertTrue(zeile.contains(preis), zeile)
            XCTAssertTrue(zeile.contains(zeitraum), zeile)
            XCTAssertNotEqual(zeile, preis)
        }
        let ohneZeile: String = T("paywall.renewsLine", "X")
        XCTAssertTrue(ohneZeile.hasPrefix("X, "), ohneZeile)
    }
}
