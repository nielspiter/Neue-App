import XCTest
@testable import GainPlate

/// Entscheidung des Inhabers 28.12.2026: Das Foto-Ergebnis zeigt eine klare Zahl. Keine Spanne, keine Rückfrage, kein
/// „Sehr grobe Schätzung“; Menge, Zutaten und Öl ändert nur, wer will.
final class ClearNumberTests: XCTestCase {
    private var app: URL { URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent() }

    func testResultPageShowsNoRangeAndAsksNothing() throws {
        let page = try String(contentsOf: app.appendingPathComponent("Sources/Views/MealResultView.swift"), encoding: .utf8)
        for key in ["z2.range.", "one.rough\"", "q.portion.", "q.open.hint", "q.skipped.", "est6.plate.", "est6.q.", "fat.unknown",
                    "fat.hint", "rob.small.title", "rob.small.hint"] {
            XCTAssertFalse(page.contains(key), key)
        }
        // Freiwillig bleiben Öl, Menge und Zutaten.
        for key in ["fat.question", "astra1.result.eatenTitle", "gp386.details.oil"] { XCTAssertTrue(page.contains(key), key) }
    }

    func testVoluntaryRowsAreNoQuestions() throws {
        for language in ["de", "en", "es", "fr", "it", "nl", "pl", "pt"] {
            let url = app.appendingPathComponent("Resources/\(language).lproj/Localizable.strings")
            let table = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
            for key in ["fat.question", "fat.none", "astra1.result.eatenTitle", "help3.question.title", "paywall.b.range", "log.ai.tip3",
                        "gp376.items.title"] {
                let text: String = table[key] ?? ""
                XCTAssertFalse(text.isEmpty, "\(language) \(key)")
                XCTAssertFalse(text.contains("?") || text.contains("¿"), "\(language) \(key): \(text)")
            }
        }
    }

    /// Öl rechnet sofort dazu, ohne Auswahl bleibt die Zahl unverändert. Die Summe der Ergebnisseite ist nicht von außen
    /// aufrufbar, darum prüft der Test ihre Zeilen: angezeigte Zahl und gebuchter Öl-Posten.
    func testOilOnlyAddsWhenChosen() throws {
        XCTAssertEqual(HiddenFat.none.extraKcal, 0)
        XCTAssertEqual(HiddenFat.none.extraFat, 0)
        XCTAssertGreaterThan(HiddenFat.little.extraKcal, 0)
        XCTAssertGreaterThan(HiddenFat.lot.extraKcal, HiddenFat.little.extraKcal)

        let page = try String(contentsOf: app.appendingPathComponent("Sources/Views/MealResultView.swift"), encoding: .utf8)
        let lines = [
            "let extra = fat ?? HiddenFat.none",
            "kcal: base.kcal * portion + extra.extraKcal,",
            "fat: base.fat * portion + extra.extraFat",
            "return EatenShare.scale(served, by: eaten.factor)",
            "if let fat, fat != .none {",
            "kcal: fat.extraKcal * share,"
        ]
        for line in lines { XCTAssertTrue(page.contains(line), line) }
    }
}
