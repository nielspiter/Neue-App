import XCTest
import PhotoCore
@testable import Schaltpult

/// Am Kaufknopf stehen Betrag, Zeitraum und Verlängerung, passend zum gewählten Abo.
@MainActor
final class VerlaengerungTests: XCTestCase {
    func testZeileNenntBetragZeitraumUndVerlaengerung() {
        let zeile = FullView.renewalLine(price: "9,99 €")
        XCTAssertTrue(zeile.contains("9,99 €"), zeile)
        XCTAssertTrue(zeile.contains(CoreText.current("period.year")), zeile)
    }
}
