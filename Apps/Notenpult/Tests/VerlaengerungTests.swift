import XCTest
import PhotoCore
@testable import Notenpult

/// Am Kaufknopf stehen Betrag, Zeitraum und Verlängerung, passend zum gewählten Abo.
@MainActor
final class VerlaengerungTests: XCTestCase {
    func testZeileNenntBetragZeitraumUndVerlaengerung() {
        let jahr = Tarif(id: "jahr", title: "", price: "29,99 €", period: T("pay.period.year"), trialDays: 7, product: nil)
        let monat = Tarif(id: "monat", title: "", price: "4,99 €", period: T("pay.period.month"), trialDays: 0, product: nil)
        for (zeile, preis, zeitraum) in [(jahr.renewalLine, "29,99 €", T("pay.period.year")), (monat.renewalLine, "4,99 €", T("pay.period.month"))] {
            XCTAssertTrue(zeile.contains(preis), zeile)
            XCTAssertTrue(zeile.contains(zeitraum), zeile)
            XCTAssertNotEqual(zeile, preis)
        }
        let ohneZeile: String = T("paywall.renewsLine", "X")
        XCTAssertTrue(ohneZeile.hasPrefix("X, "), ohneZeile)
    }
}
