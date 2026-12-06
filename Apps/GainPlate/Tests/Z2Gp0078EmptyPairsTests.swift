import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0078 (D248): die vier leeren Zustände der Stufe 2 (Heute, Suche, Fortschritt ohne Gewicht, Verlauf) haben je einen
/// ruhigen Satz und einen Knopf, in DE und EN.
final class Z2Gp0078EmptyPairsTests: XCTestCase {
    private func table(_ language: String) throws -> [String: String] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                subdirectory: nil, localization: language), language)
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
    }

    func testFourStatesHaveSentenceAndButtonInGermanAndEnglish() throws {
        XCTAssertEqual(Z2EmptyStates.pairs.map(\.name), ["today", "search", "progress", "history"])
        for language in ["de", "en"] {
            let t = try table(language)
            for pair in Z2EmptyStates.pairs {
                let sentence: String = try XCTUnwrap(t[pair.sentenceKey], "\(language): \(pair.name) Satz fehlt")
                let button: String = try XCTUnwrap(t[pair.buttonKey], "\(language): \(pair.name) Knopf fehlt")
                XCTAssertFalse(sentence.isEmpty, "\(language): \(pair.name)")
                XCTAssertFalse(button.isEmpty, "\(language): \(pair.name)")
                XCTAssertFalse(sentence.contains("!"), "\(language): \(pair.name) Satz mit Ausrufezeichen")
                XCTAssertFalse(button.contains("!"), "\(language): \(pair.name) Knopf mit Ausrufezeichen")
            }
        }
    }

    func testHistoryStage1UnchangedStage2Calm() {
        XCTAssertEqual(Z2EmptyStates.historyKey(stage2: false), "weight.list.empty")
        XCTAssertEqual(Z2EmptyStates.historyKey(stage2: true), "s2.weight.list.empty")
    }

    func testHistoryButtonHiddenWhereWeighingPromptIsHidden() {
        XCTAssertTrue(Z2EmptyStates.historyShowsButton(gate: .normal))
        XCTAssertFalse(Z2EmptyStates.historyShowsButton(gate: GateState(protection: true)))
        XCTAssertFalse(Z2EmptyStates.historyShowsButton(gate: GateState(fewNumbersChosen: true)))
    }
}
