import XCTest
import SwiftUI
import StoreKit
@testable import PhotoCore

final class RestoreAndTypefaceTests: XCTestCase {
    /// „Kein Kauf gefunden“ nur, wenn Apple wirklich geantwortet hat.
    func testRestoreSaysNothingFoundOnlyAfterAnAnswer() {
        XCTAssertEqual(Purchases.restoreOutcome(isPremium: true, failure: StoreKitError.networkError(URLError(.notConnectedToInternet))), .restored)
        XCTAssertEqual(Purchases.restoreOutcome(isPremium: false, failure: nil), .notFound)
        XCTAssertEqual(Purchases.restoreOutcome(isPremium: false, failure: StoreKitError.userCancelled), .cancelled)
        XCTAssertEqual(Purchases.restoreOutcome(isPremium: false, failure: StoreKitError.networkError(URLError(.notConnectedToInternet))), .unreachable)
    }

    /// Ohne eigene Schrift bleibt jede App bei der Systemschrift.
    func testTypefaceIsOptional() {
        var theme = Theme.default
        XCTAssertNil(theme.typeface)
        XCTAssertEqual(theme.text(.caption), .system(.caption))
        theme.typeface = Theme.Typeface(regular: "A", strong: "B")
        XCTAssertEqual(theme.text(.body), .custom("A", size: 17, relativeTo: .body))
        XCTAssertEqual(theme.font(.title, weight: .bold), .custom("B", size: 28, relativeTo: .title))
    }
}
