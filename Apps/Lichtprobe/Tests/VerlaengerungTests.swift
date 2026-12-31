import XCTest
import PhotoCore
@testable import Lichtprobe

/// Am Kaufknopf stehen Betrag, Zeitraum und Verlängerung, passend zum gewählten Abo.
@MainActor
final class VerlaengerungTests: XCTestCase {
    func testZeileNenntBetragZeitraumUndVerlaengerung() {
        let jahr = Tarif(art: .jahr, preis: "24,99 €", testTage: 7).verlaengerung ?? ""
        let monat = Tarif(art: .monat, preis: "3,99 €").verlaengerung ?? ""
        for (zeile, preis, zeitraum) in [(jahr, "24,99 €", CoreText.current("period.year")), (monat, "3,99 €", CoreText.current("period.month"))] {
            XCTAssertTrue(zeile.contains(preis), zeile)
            XCTAssertTrue(zeile.contains(zeitraum), zeile)
        }
        XCTAssertNil(Tarif(art: .immer, preis: "49,99 €").verlaengerung, "der Einmalkauf verlängert sich nicht")
    }
}
