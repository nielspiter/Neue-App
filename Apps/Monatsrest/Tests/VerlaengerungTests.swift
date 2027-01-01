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

    /// Ohne Netz ist offen, ob es ein Abo gibt: Dann steht nie „kein aktives Abo“ da, und nach „Abbrechen“ gar nichts.
    func testWiederherstellenOhneNetzBehauptetNichts() {
        let offen = RestoreNote.failed(.unreachable)
        XCTAssertNotNil(offen)
        XCTAssertNotEqual(offen?.text, T("pay.restore.none.message"))
        XCTAssertNotEqual(offen?.text, "paywall.restore.unreachable", "Text fehlt")
        XCTAssertEqual(RestoreNote.failed(.notFound)?.text, T("pay.restore.none.message"))
        XCTAssertNil(RestoreNote.failed(.cancelled))
        XCTAssertNil(RestoreNote.failed(.restored))
    }
}
