import XCTest
@testable import Wiederwert

/// WW-0203: „Versandart im Inserat“ im Profil als eigene Auswahlseite (ganze Zeile antippbar, Wert ohne Abschneiden).
final class WW0203ProfilVersandartTests: XCTestCase {
    func testAuswahlAlsEigeneSeite() throws {
        let file = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/OtherViews.swift")
        guard let source = try? String(contentsOf: file, encoding: .utf8) else { throw XCTSkip("Quelltext nicht lesbar") }
        let picker = try XCTUnwrap(source.range(of: "Picker(T(\"profile.shipping\")"))
        let tail = source[picker.upperBound...].prefix(700)
        XCTAssertTrue(tail.contains(".pickerStyle(.navigationLink)"))
        XCTAssertEqual(ShippingChoice.allCases.count, 4, "alle Versandarten wählbar")
    }
}
