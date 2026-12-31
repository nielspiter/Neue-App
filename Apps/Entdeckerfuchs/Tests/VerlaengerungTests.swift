import XCTest
import PhotoCore
@testable import Entdeckerfuchs

/// Am Kaufknopf stehen Betrag, Zeitraum und Verlängerung, passend zum gewählten Abo.
@MainActor
final class VerlaengerungTests: XCTestCase {
    func testZeileNenntBetragZeitraumUndVerlaengerung() {
        let jahr = FamilyPlanView.Offer(id: "jahr", title: "", price: "29,99 €", period: C("period.year"), trialDays: 7, note: "")
        let monat = FamilyPlanView.Offer(id: "monat", title: "", price: "4,99 €", period: C("period.month"), trialDays: 0, note: "")
        for (zeile, preis, zeitraum) in [(jahr.renewalLine, "29,99 €", C("period.year")), (monat.renewalLine, "4,99 €", C("period.month"))] {
            XCTAssertTrue(zeile.contains(preis), zeile)
            XCTAssertTrue(zeile.contains(zeitraum), zeile)
            XCTAssertNotEqual(zeile, preis)
        }
        let ohneZeile: String = T("paywall.renewsLine", "X")
        XCTAssertTrue(ohneZeile.hasPrefix("X, "), ohneZeile)
    }
}
