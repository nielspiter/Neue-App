import XCTest
import PhotoCore
@testable import Paketlotse

/// Am Kaufknopf stehen Betrag, Zeitraum und Verlängerung, passend zum gewählten Abo.
@MainActor
final class VerlaengerungTests: XCTestCase {
    func testZeileNenntBetragZeitraumUndVerlaengerung() {
        let jahr = Tarif(id: "jahr", titel: "", preis: "29,99 €", zeitraum: T("pay.period.year"), testTage: 7, guenstiger: false, product: nil)
        let monat = Tarif(id: "monat", titel: "", preis: "4,99 €", zeitraum: T("pay.period.month"), testTage: 0, guenstiger: false, product: nil)
        for (zeile, preis, zeitraum) in [(jahr.verlaengerung, "29,99 €", T("pay.period.year")), (monat.verlaengerung, "4,99 €", T("pay.period.month"))] {
            XCTAssertTrue(zeile.contains(preis), zeile)
            XCTAssertTrue(zeile.contains(zeitraum), zeile)
            XCTAssertNotEqual(zeile, preis)
        }
        let ohneZeile: String = T("paywall.renewsLine", "X")
        XCTAssertTrue(ohneZeile.hasPrefix("X, "), ohneZeile)
    }
}
