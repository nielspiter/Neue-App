import XCTest
@testable import Wiederwert

/// WW-0191 (Bewertung 11:07, 5b): Die Häkchen-Tafel öffnet Börsen der Reihe nach, ohne die „zuletzt benutzte“ Börse zu
/// verändern; nur eine selbst geöffnete Einstell-Hilfe merkt sich ihre Börse.
final class WW0191RemembersChoiceTests: XCTestCase {
    private let suite = "WW0191RemembersChoiceTests"

    func testTafelAendertZuletztBenutzteNicht() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        BoerseDirect.helperShown(.kleinanzeigen, remembersChoice: true, defaults: defaults)
        XCTAssertEqual(BoerseDirect.last(defaults: defaults), .kleinanzeigen, "selbst gewählt: gemerkt")
        // Tafel: Vinted und eBay nacheinander.
        BoerseDirect.helperShown(.vinted, remembersChoice: false, defaults: defaults)
        BoerseDirect.helperShown(.ebay, remembersChoice: false, defaults: defaults)
        XCTAssertEqual(BoerseDirect.last(defaults: defaults), .kleinanzeigen, "Tafel lässt die eigene Wahl stehen")
        // Das nächste „Inserat weitergeben“ öffnet also weiter Kleinanzeigen direkt.
        XCTAssertEqual(BoerseDirect.target(chosen: [.kleinanzeigen, .vinted, .ebay], last: BoerseDirect.last(defaults: defaults),
                                           surfaceOn: true), .kleinanzeigen)
        defaults.removePersistentDomain(forName: suite)
    }

    func testTafelOhneFruehereWahlMerktNichts() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defaults.removePersistentDomain(forName: suite)
        BoerseDirect.helperShown(.vinted, remembersChoice: false, defaults: defaults)
        XCTAssertNil(BoerseDirect.last(defaults: defaults), "ohne eigene Wahl bleibt es bei der Karte")
        defaults.removePersistentDomain(forName: suite)
    }

    func testTafelFuehrtNichtMehrInDieEinstellHilfe() throws {
        // Quelltext-Prüfung (Runde 6, H1): Die Tafel öffnet dieselbe Reihe wie überall, nicht mehr die Einstell-Hilfe; die eigene Wahl
        // der Börse bleibt so auf jeden Fall unberührt.
        let file = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/BoerseBoardSheet.swift")
        guard let source = try? String(contentsOf: file, encoding: .utf8) else { throw XCTSkip("Quelltext nicht lesbar") }
        XCTAssertFalse(source.contains("BoerseAssistantView("))
        XCTAssertTrue(source.contains("OfferPublishSheet(queue:"))
    }
}
