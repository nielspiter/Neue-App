import XCTest
@testable import GainPlate

/// GP-0134: Zahlfeld im Wasser-Blatt (Inventar Nr. 48) und Seite „So rechnet GainPlate“ (Nr. 43). Nur Stufe 2,
/// Schutzfall ohne Zahlen, Texte DE + EN, und die Aussagen der Seite passen zur Rechnung im Code.
final class Z2Gp0134Tests: XCTestCase {
    private func suite() throws -> UserDefaults {
        try XCTUnwrap(UserDefaults(suiteName: "test.gp0134.\(UUID().uuidString)"))
    }

    private func table(_ lang: String) throws -> Bundle {
        let bundle = Bundle(for: PlanStore.self)
        let path: String = try XCTUnwrap(bundle.path(forResource: lang, ofType: "lproj"), lang)
        return try XCTUnwrap(Bundle(path: path), lang)
    }

    private func text(_ bundle: Bundle, _ key: String) -> String {
        bundle.localizedString(forKey: key, value: "__fehlt__", table: nil)
    }

    // MARK: Wasser-Zahlfeld (Nr. 48)

    func testTypedMlAcceptsOnlyDigitsInRange() {
        XCTAssertEqual(Z2WaterSheet.typedMl("400"), 400)
        XCTAssertEqual(Z2WaterSheet.typedMl(" 1.000 "), 1000, "Tausenderpunkt und Leerzeichen werden übergangen")
        XCTAssertNil(Z2WaterSheet.typedMl(""))
        XCTAssertNil(Z2WaterSheet.typedMl("0"))
        XCTAssertNil(Z2WaterSheet.typedMl("abc"))
        XCTAssertNil(Z2WaterSheet.typedMl("\(Z2WaterSheet.maxTypedMl + 1)"))
        XCTAssertEqual(Z2WaterSheet.typedMl("\(Z2WaterSheet.maxTypedMl)"), Z2WaterSheet.maxTypedMl)
    }

    func testTypedAmountBecomesWholeGlasses() {
        XCTAssertEqual(Z2WaterSheet.count(forMl: 500, glassMl: 250), 2)
        XCTAssertEqual(Z2WaterSheet.count(forMl: 400, glassMl: 250), 2, "1,6 Gläser rundet auf 2")
        XCTAssertEqual(Z2WaterSheet.count(forMl: 300, glassMl: 250), 1, "1,2 Gläser rundet auf 1")
        XCTAssertEqual(Z2WaterSheet.count(forMl: 50, glassMl: 250), 1, "mindestens ein Glas")
        XCTAssertEqual(Z2WaterSheet.count(forMl: 1000, glassMl: 5000), 2, "Glasgröße wird wie überall auf 500 begrenzt")
    }

    func testSheetSaysWhenRoundedAmountDiffers() {
        XCTAssertFalse(Z2WaterSheet.differs(typedMl: 500, count: 2, glassMl: 250))
        XCTAssertTrue(Z2WaterSheet.differs(typedMl: 400, count: 2, glassMl: 250))
    }

    func testTypedCountStaysInsideTodaysRoom() {
        let near: Int = EverydaySettings.maxGlasses - 1
        let wanted: Int = Z2WaterSheet.count(forMl: Z2WaterSheet.maxTypedMl, glassMl: 100)
        XCTAssertEqual(Z2WaterSheet.clampedCount(wanted, currentGlasses: near), 1)
    }

    func testWaterFieldTextsInGermanAndEnglish() throws {
        let keys = ["z2.water.sheet.typed", "z2.water.sheet.typed.placeholder", "z2.water.sheet.typed.unit",
                    "z2.water.sheet.typed.a11y", "z2.water.sheet.typed.rounded", "z2.water.sheet.typed.invalid"]
        for lang in ["de", "en"] {
            let b = try table(lang)
            for key in keys {
                XCTAssertNotEqual(text(b, key), "__fehlt__", "\(lang): \(key)")
            }
            XCTAssertEqual(text(b, "z2.water.sheet.typed.rounded").components(separatedBy: "%d").count - 1, 3, lang)
        }
    }

    // MARK: „So rechnet GainPlate“ (Nr. 43)

    func testScienceOnlyStage2OfNewSurface() throws {
        let d = try suite()
        d.set(true, forKey: NewSurface.defaultsKey)
        d.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(Z2Science.isOn(defaults: d, fallback: false), "Stufe 1: aus")
        d.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertTrue(Z2Science.isOn(defaults: d, fallback: false), "Stufe 2: an")
        d.set(false, forKey: NewSurface.defaultsKey)
        XCTAssertFalse(Z2Science.isOn(defaults: d, fallback: false), "alte Oberfläche: aus")
    }

    func testProtectionHasNoNumbersAndNoBmi() {
        XCTAssertTrue(Z2Science.showsNumbers(.normal))
        for state in GateState.allCombinations where state.protection {
            XCTAssertFalse(Z2Science.showsNumbers(state), state.refreshKey)
        }
        XCTAssertFalse(Z2Science.showsNumbers(.fewNumbersOnly))
        XCTAssertFalse(Z2Science.topics(showsNumbers: false).contains(.bmi))
        XCTAssertTrue(Z2Science.topics(showsNumbers: true).contains(.bmi))
        for topic in Z2Science.Topic.allCases {
            XCTAssertNil(Z2Science.source(topic, showsNumbers: false), topic.rawValue)
        }
    }

    func testProtectedTextsContainNoDigits() throws {
        for lang in ["de", "en"] {
            let b = try table(lang)
            for topic in Z2Science.topics(showsNumbers: false) {
                let value = text(b, Z2Science.textKey(topic, showsNumbers: false))
                XCTAssertNil(value.rangeOfCharacter(from: .decimalDigits), "\(lang): \(topic.rawValue) nennt eine Zahl")
            }
        }
    }

    func testScienceTextsInGermanAndEnglishWithoutApproxOrPromises() throws {
        let banned = ["ca.", "garantiert", "wissenschaftlich bewiesen", "Studie", "guaranteed", "proven", "study"]
        for lang in ["de", "en"] {
            let b = try table(lang)
            for key in Z2Science.textKeys {
                let value = text(b, key)
                XCTAssertNotEqual(value, "__fehlt__", "\(lang): \(key)")
                XCTAssertFalse(value.isEmpty, "\(lang): \(key)")
                for word in banned {
                    XCTAssertFalse(value.localizedCaseInsensitiveContains(word), "\(lang): \(key) enthält „\(word)“")
                }
            }
        }
    }

    /// Die Seite sagt, was der Code rechnet: Mifflin-St Jeor, Richtwerte 30 g / 2.400 mg, kein Richtwert für Zucker, BMI.
    func testStatementsMatchTheCode() throws {
        // Mifflin-St Jeor: 10 × kg + 6,25 × cm − 5 × Alter + 5 (Männer) bzw. − 161 (Frauen).
        XCTAssertEqual(GainPlan.bmr(sex: .male, weight: 70, heightCm: 175, age: 30), 1648.75, accuracy: 0.001)
        XCTAssertEqual(GainPlan.bmr(sex: .female, weight: 60, heightCm: 165, age: 30), 1320.25, accuracy: 0.001)
        XCTAssertEqual(Z2MicroRings.reference(for: "fiber"), 30)
        XCTAssertEqual(Z2MicroRings.reference(for: "sodium"), 2400)
        XCTAssertNil(Z2MicroRings.reference(for: "sugars"))
        XCTAssertEqual(GainPlan.bmi(weight: 81, heightCm: 180), 25, accuracy: 0.001)
        let de = try table("de"), en = try table("en")
        XCTAssertTrue(text(de, "ns.help3.science.energy").contains("Mifflin-St-Jeor"))
        XCTAssertTrue(text(en, "ns.help3.science.energy").contains("Mifflin-St Jeor"))
        XCTAssertTrue(text(de, "ns.help3.science.micros").contains("30 g"))
        XCTAssertTrue(text(de, "ns.help3.science.micros").contains("2.400 mg"))
        XCTAssertTrue(text(de, "ns.help3.science.macros").contains("28 %"))
        XCTAssertTrue(text(de, "ns.help3.science.limits").contains("keine Diagnose"))
    }
}
