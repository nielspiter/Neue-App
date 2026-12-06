import XCTest
import PhotoCore
@testable import GainPlate

/// Messlatte Nr. 38 (keine erfundenen Zahlen): feste Vorschläge und Haushaltsmaße aus `Resources/Ingredients.json`
/// (erzeugt von `tools/basic_foods.py`, USDA FoodData Central, SR Legacy 2018-04, Lauf 47184051124).
final class USDATablesTests: XCTestCase {

    private func loadFile() throws -> USDATables.File {
        try XCTUnwrap(USDATables.file, "Ingredients.json fehlt im App-Bündel oder ist nicht lesbar")
    }

    func testFileIsGeneratedFromUSDA() throws {
        let file = try loadFile()
        XCTAssertEqual(file.source, "USDA FoodData Central, SR Legacy 2018-04")
        XCTAssertEqual(Set(file.suggestions.map(\.id)).count, file.suggestions.count, "Kennungen doppelt")
        for suggestion in file.suggestions {
            XCTAssertFalse(suggestion.parts.isEmpty, suggestion.id)
            XCTAssertGreaterThan(suggestion.kcal, 0, suggestion.id)
            XCTAssertGreaterThanOrEqual(suggestion.protein, 0, suggestion.id)
            for part in suggestion.parts {
                XCTAssertNotNil(part.fdcId, "\(suggestion.id): \(part.usda)")
                XCTAssertGreaterThan(part.grams, 0, suggestion.id)
            }
        }
    }

    /// „Was passt heute noch?“ zeigt genau die Werte aus der Datei.
    func testLightIdeasReadKcalAndProteinFromTheFile() throws {
        XCTAssertFalse(FillUpFood.light.isEmpty)
        for food in FillUpFood.light {
            let usda = try XCTUnwrap(USDATables.suggestion(food.id), food.id)
            XCTAssertEqual(usda.list, "FillUpFood.light", food.id)
            XCTAssertEqual(food.kcal, usda.kcal, accuracy: 0.001, food.id)
            XCTAssertEqual(food.protein, usda.protein, accuracy: 0.001, food.id)
        }
    }

    /// Häufige Extras in „Schnell eintragen“: dieselben Zahlen wie die Ideen auf „Heute“ (ein Shake ist überall 600 kcal).
    func testQuickPresetsUseTheSameNumbersAsTheTodayIdeas() throws {
        XCTAssertEqual(QuickPresets.all.count, QuickPresets.ids.count)
        for (entry, preset) in zip(QuickPresets.ids, QuickPresets.all) {
            let food = try XCTUnwrap(FillUpFood.all.first { $0.id == entry.fillID }, entry.fillID)
            XCTAssertEqual(preset.0, T(entry.textKey))
            XCTAssertNotEqual(preset.0, entry.textKey, "Text fehlt")
            XCTAssertEqual(preset.1, food.kcal, accuracy: 0.001, entry.id)
            XCTAssertEqual(preset.2, food.protein, accuracy: 0.001, entry.id)
        }
        XCTAssertEqual(QuickPresets.all.first?.1, 600)
    }

    /// Texte, die eine Menge nennen, passen zu den Gramm in der Datei.
    func testLabelsThatNameAnAmountMatchTheGrams() throws {
        let stated: [String: Double] = ["light.skyr": 150, "light.cottage": 200, "light.edamame": 150, "light.eggs": 120]
        for (id, grams) in stated {
            let usda = try XCTUnwrap(USDATables.suggestion(id), id)
            XCTAssertEqual(usda.grams, grams, accuracy: 0.001, id)
            for lang in ["de", "en"] {
                let path = try XCTUnwrap(Bundle(for: PlanStore.self).path(forResource: lang, ofType: "lproj"), lang)
                let text = try XCTUnwrap(Bundle(path: path)).localizedString(forKey: id, value: nil, table: nil)
                XCTAssertTrue(text.contains("\(Int(grams)) g"), "\(lang) \(id): \(text)")
            }
        }
    }

    /// `FillUpFood.all` und `PlateBoost.all` stehen in `Estimate.swift` und bleiben dort unverändert (Teller-Satz und
    /// Schätzung hängen daran). Dieser Test vergleicht sie nur mit den USDA-Werten aus `Ingredients.json` und berichtet
    /// die Abstände; er schlägt deswegen nicht fehl. Stand 3.12.2026 (App → USDA):
    ///
    /// FillUpFood.all
    ///   shake 600/35 → 591/21,6 (Eiweiß −38 %), milk 130/7 → 122/6,3, nuts 180/6 → 182/5,8, oil 90/0 → 88/0,
    ///   pbtoast 290/11 → 282/10, skyr 190/20 → 207/20, trail 240/6 → 231/6,9 (Eiweiß +15 %),
    ///   cheesebread 330/16 → 344/17,5, eggs 220/18 → 207/15,1 (Eiweiß −16 %), banana 110/1 → 107/1,3 (Eiweiß +30 %),
    ///   cocoa 210/9 → 214/9,8, ricepudding 220/7 → 194/5,8 (Eiweiß −17 %), avocadobread 235/5 → 238/7,6 (Eiweiß +52 %),
    ///   datespb 200/5 → 193/3,1 (Eiweiß −38 %), cheesecubes 180/13 → 178/12,5, cream 145/1 → 136/1,1,
    ///   smoothie 380/14 → 373/13,1.
    /// PlateBoost.all
    ///   oil 90/0 → 88/0, parmesan 80/7 → 78/7,2, butter 75/0 → 72/0,1, cheese 110/7 → 107/7,5, pb 95/4 → 96/3,6,
    ///   milk 130/7 → 122/6,3, nuts 180/6 → 182/5,8, avocado 160/2 → 112/1,4 (kcal −30 %), egg 90/7 → 90/6,3,
    ///   sauce 100/1 → 129/0,4 (kcal +29 %), honey 65/0 → 21/0 (kcal −68 %; 1 TL = 7 g).
    func testEstimateListsAgainstUSDAReportOnly() throws {
        let file = try loadFile()
        var lines: [String] = []
        func compare(list: String, prefix: String, entries: [(id: String, kcal: Double, protein: Double)]) {
            for entry in entries.sorted(by: { $0.id < $1.id }) {
                guard let usda = file.suggestions.first(where: { $0.id == prefix + entry.id && $0.list == list }) else {
                    lines.append("\(list) \(entry.id): kein USDA-Vorschlag")
                    continue
                }
                let dk = entry.kcal > 0 ? (usda.kcal - entry.kcal) / entry.kcal * 100 : 0
                lines.append("\(list) \(entry.id): \(Int(entry.kcal)) kcal / \(entry.protein) g → USDA \(Int(usda.kcal)) kcal"
                             + " / \(usda.protein) g (kcal \(Int(dk.rounded())) %)")
            }
        }
        compare(list: "FillUpFood.all", prefix: "fill.",
                entries: FillUpFood.all.map { (id: $0.id, kcal: $0.kcal, protein: $0.protein) })
        compare(list: "PlateBoost.all", prefix: "boost.",
                entries: PlateBoost.all.values.map { (id: $0.id, kcal: $0.kcal, protein: $0.protein) })
        let report = lines.joined(separator: "\n")
        print("USDA-Vergleich (nur Bericht):\n" + report)
        let attachment = XCTAttachment(string: report)
        attachment.name = "USDA-Vergleich FillUpFood.all und PlateBoost.all"
        attachment.lifetime = .keepAlways
        add(attachment)
        // Bericht, kein Fehler: nur dass beide Listen überhaupt verglichen wurden.
        XCTAssertEqual(lines.count, FillUpFood.all.count + PlateBoost.all.count)
    }
}
