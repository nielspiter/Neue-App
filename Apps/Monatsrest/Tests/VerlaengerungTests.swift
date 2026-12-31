import XCTest
import PhotoCore
@testable import Monatsrest

/// Am Kaufknopf stehen Betrag, Zeitraum und Verlängerung, passend zum gewählten Abo.
@MainActor
final class VerlaengerungTests: XCTestCase {
    func testGroessteSchriftNenntBetragUndVerlaengerung() {
        for tage in [0, 7] {
            let tarif = Tarif(id: "jahr", title: "", price: "29,99 €", period: T("pay.period.year"), trialDays: tage, product: nil)
            let zeile = tarif.chargeRenewing()
            XCTAssertTrue(zeile.contains("29,99 €"), zeile)
            XCTAssertTrue(zeile.contains(T("pay.period.year")), zeile)
            XCTAssertTrue(zeile.hasSuffix(T("pay.renews.short")), zeile)
        }
    }
}
