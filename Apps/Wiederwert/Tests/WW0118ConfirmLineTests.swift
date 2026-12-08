import XCTest
import PhotoCore
@testable import Wiederwert

/// WW-0118: Der vorgewählte Preis wird nie still bestätigt; offen zählt er in keiner Ansicht.
final class WW0118ConfirmLineTests: XCTestCase {
    private func demo() throws -> ResaleAnalysis {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "DemoItem", withExtension: "json"))
        return try JSONDecoder().decode(ResaleAnalysis.self, from: Data(contentsOf: url))
    }

    func testZeileNenntDenBetrag() {
        let decision = PriceDecision(askingPrice: 30, origin: .chosen)
        let line = ResultPreselect.confirmLine(preselected: true, surfaceOn: true, decision: decision, currency: "EUR")
        XCTAssertNotNil(line)
        XCTAssertTrue(line?.contains(Money.format(30, currency: "EUR")) ?? false, line ?? "")
        XCTAssertNil(ResultPreselect.confirmLine(preselected: false, surfaceOn: true, decision: decision, currency: "EUR"),
                     "selbst gewählt: keine Zeile")
        XCTAssertNil(ResultPreselect.confirmLine(preselected: true, surfaceOn: false, decision: decision, currency: "EUR"))
        XCTAssertNil(ResultPreselect.confirmLine(preselected: true, surfaceOn: true,
                                                 decision: PriceDecision(askingPrice: 0, origin: .none), currency: "EUR"))
    }

    /// Abnahme-Test nach Nr. 37 über alle Ansichten: Ein nur vorgewählter Preis steht nirgends als bestätigt.
    func testOffenInAllenAnsichten() throws {
        let analysis = try demo()
        let picked = try XCTUnwrap(ResultPreselect.price(decision: nil, analysis: analysis, showPrice: true, surfaceOn: true))
        let item = ClosetItem(analysis: analysis, photo: nil, strategy: .fair)
        PriceStep.apply(ResultPreselect.stored(picked, preselected: true), to: item)
        XCTAssertNil(Selling.stackPrice(of: item), "Stapel und Summen")
        XCTAssertTrue(Selling.priceUnconfirmed(item), "„Preis offen“")
        XCTAssertNil(Selling.inseratPrice(of: item, showPrice: true), "Inserat und Übergabe ohne Einzelpreis")
        let row = try XCTUnwrap(Selling.csv([item]).split(separator: "\n").dropFirst().first)
        XCTAssertFalse(row.contains(String(format: "%.2f", picked.askingPrice)), "CSV ohne den offenen Preis: \(row)")

        PriceStep.apply(ResultPreselect.stored(picked, preselected: false), to: item)
        XCTAssertEqual(Selling.stackPrice(of: item)?.price, picked.askingPrice, "nach dem eigenen Schritt überall")
        XCTAssertEqual(Selling.inseratPrice(of: item, showPrice: true), picked.askingPrice)
    }

    func testZeileStehtAuchBeiGroessterSchrift() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Sources/Views/ItemResultView.swift")
        let text = try String(contentsOf: url, encoding: .utf8)
        let line = try XCTUnwrap(text.range(of: "ResultPreselect.confirmLine("))
        let before = text[..<line.lowerBound].suffix(400)
        XCTAssertTrue(before.contains("handoverNotes(compact: true) }"), "steht außerhalb der Bedingung für kleine Schrift")
    }

    func testTexteZweisprachig() throws {
        for lang in ["de", "en"] {
            let path = try XCTUnwrap(Bundle.main.path(forResource: lang, ofType: "lproj"))
            XCTAssertNotEqual(Bundle(path: path)!.localizedString(forKey: "result.price.confirmOnHandover", value: "__fehlt__", table: nil), "__fehlt__")
        }
    }
}
