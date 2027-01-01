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

    /// Ohne Netz ist offen, ob es ein Abo gibt: Dann steht nie „kein aktives Abo“ da, und nach „Abbrechen“ gar nichts.
    func testWiederherstellenOhneNetzBehauptetNichts() {
        let offen = RestoreNote.failed(.unreachable)
        XCTAssertNotNil(offen)
        XCTAssertNotEqual(offen?.title, T("pay.restore.none.title"))
        XCTAssertNotEqual(offen?.text, T("pay.restore.none.message"))
        XCTAssertNotEqual(offen?.text, "paywall.restore.unreachable", "Text fehlt")
        XCTAssertEqual(RestoreNote.failed(.notFound)?.text, T("pay.restore.none.message"))
        XCTAssertNil(RestoreNote.failed(.cancelled))
        XCTAssertNil(RestoreNote.failed(.restored))
    }
}
