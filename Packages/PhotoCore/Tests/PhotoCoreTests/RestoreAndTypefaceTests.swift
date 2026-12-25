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

    /// Variable Schrift (ein Name für alles): Das Gewicht darf nicht verloren gehen.
    func testVariableTypefaceKeepsTheWeight() {
        var theme = Theme.default
        theme.typeface = Theme.Typeface(regular: "V", strong: "V")
        XCTAssertEqual(theme.font(.title, weight: .bold), Font.custom("V", size: 28, relativeTo: .title).weight(.bold))
    }

    /// Die große Kennzahl (`TextRole.figure`) nutzt ebenfalls die eigene Schrift, bei variabler Schrift mit Gewicht.
    func testFixedSizeUsesTheStrongCut() {
        XCTAssertEqual(Theme.Typeface(regular: "A", strong: "B").fixed(32), .custom("B", fixedSize: 32))
        XCTAssertEqual(Theme.Typeface(regular: "V", strong: "V").fixed(32), Font.custom("V", fixedSize: 32).weight(.semibold))
    }

    /// „Käufe laden“ in den Einstellungen sagt immer, was herauskam; nur beim eigenen Abbruch bleibt es still.
    func testRestoreFeedbackInSettings() {
        XCTAssertEqual(RestoreFeedback.keys(for: .notFound)?.message, "paywall.restore.none.message")
        XCTAssertEqual(RestoreFeedback.keys(for: .unreachable)?.message, "paywall.restore.unreachable")
        XCTAssertNil(RestoreFeedback.keys(for: .cancelled))
        XCTAssertNil(RestoreFeedback.keys(for: .restored), "Zeile „aktiv“ und Haptik sind die Rückmeldung")
    }
}
