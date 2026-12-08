import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0189 (Masterplan Nr. 1, E12, F7): Kachel-Varianten A, B, C für „Heute“, vorgebaut.
final class Z2Gp0189TileVariantTests: XCTestCase {

    func testOnlyStage2OfNewSurface() {
        let d = UserDefaults(suiteName: "z2gp0189-" + UUID().uuidString)!
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertTrue(Z2TileVariant.isOn(defaults: d))
        d.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(Z2TileVariant.isOn(defaults: d))
    }

    func testNoVariantWithoutStage2OrWithoutChoice() {
        XCTAssertNil(Z2TileVariant.current(chosen: .a, on: false))
        XCTAssertNil(Z2TileVariant.current(chosen: nil, on: true))
        XCTAssertEqual(Z2TileVariant.current(chosen: .b, on: true), .b)
    }

    func testVariantRulesMatchTheDraft() {
        // A: kein Wischen, nichts darunter, Ballaststoffe/Zucker in der Tagesübersicht, Wasser als Zeile.
        XCTAssertFalse(Z2TileVariant.a.swipes)
        XCTAssertFalse(Z2TileVariant.a.showsMicroLine)
        XCTAssertTrue(Z2TileVariant.a.showsMicrosInDaySheet)
        XCTAssertTrue(Z2TileVariant.a.showsWaterRow(waterShown: true))
        // B: wie A plus dünne Zeile.
        XCTAssertFalse(Z2TileVariant.b.swipes)
        XCTAssertTrue(Z2TileVariant.b.showsMicroLine)
        XCTAssertFalse(Z2TileVariant.b.showsMicrosInDaySheet)
        XCTAssertTrue(Z2TileVariant.b.showsWaterRow(waterShown: true))
        // C: zwei Seiten, kein Wasser.
        XCTAssertTrue(Z2TileVariant.c.swipes)
        XCTAssertFalse(Z2TileVariant.c.showsMicroLine)
        XCTAssertFalse(Z2TileVariant.c.showsWaterRow(waterShown: true))
        for v in Z2TileVariant.allCases {
            XCTAssertFalse(v.showsActivity, "Bewegung steht in keiner Variante auf Heute (\(v))")
            XCTAssertFalse(v.showsWaterRow(waterShown: false), "Wasser nur, wenn eingeschaltet und erlaubt (\(v))")
        }
    }

    func testSlimMicrosAreFiberAndSugarWithoutSodium() {
        let meal = Meal(date: Date(timeIntervalSince1970: 1_800_000_000), name: "Test", kcal: 500, protein: 20, carbs: 60,
                        fat: 10, confidence: "manual")
        let micros = NewTodayMicros(values: NewTodayMicros.keys.map {
            NewTodayMicros.Value(key: $0.key, titleKey: $0.titleKey, amount: 10, unit: $0.unit, missing: 0)
        })
        XCTAssertEqual(Z2TileVariant.slimMicros(micros).map(\.key), ["fiber", "sugars"])
        XCTAssertEqual(Z2TileVariant.slimMicros(NewTodayMicros.make(meals: [meal])).count, 2)
        XCTAssertEqual(Z2TileVariant.microText(micros.values[0]), T("gp189.micro.value", T("ns.micro.fiber"), "10 g"))
    }

    func testTextsExistInBothLanguages() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        for lang in ["de", "en"] {
            let text = try String(contentsOf: root.appendingPathComponent("Resources/\(lang).lproj/Localizable.strings"),
                                  encoding: .utf8)
            for key in Z2TileVariant.keys {
                XCTAssertTrue(text.contains("\"\(key)\" = "), "\(key) fehlt in \(lang)")
            }
        }
    }
}

/// F7-B: Niels hat Variante B gewählt.
final class Z2Gp0189ChosenVariantTests: XCTestCase {
    func testChosenIsB() { XCTAssertEqual(Z2TileVariant.chosen, .b) }
}
