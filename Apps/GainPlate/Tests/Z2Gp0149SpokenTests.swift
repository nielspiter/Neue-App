import XCTest
@testable import GainPlate

/// GP-0149 (D302): VoiceOver-Beschriftungen der neuen Seiten (Einstieg-Extras, Plus-Menü-Kacheln, Kalender,
/// Gewichtsverlauf, Vorschläge). Alle Schlüssel in Deutsch und Englisch vorhanden, Platzhalter tragen ihre Werte,
/// keine „≈“-Zeichen und kein doppeltes „ca.“ im Vorlesetext. Stufe 2 nur über `SurfaceStyle.isStage2` (D237).
final class Z2Gp0149SpokenTests: XCTestCase {
    private func text(_ key: String, _ lang: String) throws -> String {
        let bundle = Bundle(for: PlanStore.self)
        let path = try XCTUnwrap(bundle.path(forResource: lang, ofType: "lproj"), lang)
        let table = try XCTUnwrap(Bundle(path: path), lang)
        let value = table.localizedString(forKey: key, value: "__fehlt__", table: nil)
        XCTAssertNotEqual(value, "__fehlt__", "\(key) fehlt in \(lang)")
        return value
    }

    func testStartExtrasKeysExist() throws {
        let keys = ["gp120.lang.title", "gp120.lang.sub", "gp120.lang.keep", "gp120.lang.change", "gp120.lang.change.sub",
                    "gp120.source.title", "gp120.source.sub"] + Z2StartExtras.sourceRaws.map { "gp120.source.\($0)" }
        for lang in ["de", "en"] {
            for key in keys { XCTAssertFalse(try text(key, lang).isEmpty, "\(key) \(lang)") }
        }
    }

    func testPlusTilesHaveLabelAndHint() throws {
        for lang in ["de", "en"] {
            for choice in Z2PlusSheet.tileOrder {
                for base in [choice.titleKey, choice.detailKey] {
                    XCTAssertFalse(try text(Stage2Wording.key(base, on: true), lang).isEmpty, "\(base) \(lang)")
                }
            }
            for key in ["s2.np45.recent.title", "s2.np45.recent.hint"] {
                XCTAssertFalse(try text(key, lang).isEmpty, "\(key) \(lang)")
            }
        }
    }

    func testCalendarDayLabelsAndHint() throws {
        for lang in ["de", "en"] {
            for key in ["z2.month.day.has", "z2.month.day.none", "z2.month.legend", "gp149.month.hint"] {
                XCTAssertFalse(try text(key, lang).isEmpty, "\(key) \(lang)")
            }
            let has = String(format: try text("z2.month.day.has", lang), "3. Dezember")
            let none = String(format: try text("z2.month.day.none", lang), "3. Dezember")
            XCTAssertTrue(has.contains("3. Dezember") && none.contains("3. Dezember"), lang)
            XCTAssertNotEqual(has, none, lang)
        }
    }

    func testIdeaLabelCarriesNumbersWithoutApproxSigns() throws {
        for lang in ["de", "en"] {
            let withNumbers = String(format: try text("gp149.idea.a11y", lang), "Skyr", "250", "20")
            XCTAssertTrue(withNumbers.contains("Skyr") && withNumbers.contains("250") && withNumbers.contains("20"), lang)
            XCTAssertFalse(withNumbers.contains("≈") || withNumbers.contains("ca."), lang)
            XCTAssertFalse(withNumbers.contains("kcal") || withNumbers.contains(" g "), "Einheiten ausgeschrieben: \(lang)")
            let own = String(format: try text("gp149.idea.own.a11y", lang), "Haferbrei")
            XCTAssertTrue(own.contains("Haferbrei"), lang)
        }
        // Ohne Zahlen (zahlenarme Ansicht) kommt keine Zahl in den Vorlesetext.
        let quiet = Z2Spoken.idea(name: "Skyr", kcal: 250, protein: 20, isOwn: false, showsNumbers: false)
        XCTAssertEqual(quiet, "Skyr")
        XCTAssertFalse(Z2Spoken.idea(name: "Skyr", kcal: 250, protein: 20, isOwn: true, showsNumbers: false).contains("250"))
    }

    func testWeightChartSpokenSummary() throws {
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        let weights: [(date: Date, kg: Double)] = (0..<4).map { (date: now.addingTimeInterval(-Double(4 - $0) * 86_400), kg: 70 + Double($0)) }
        let model = Z2WeightHistory.make(weights: weights, range: .month, goalKg: 75, showsGoal: true, now: now)
        let spoken = try XCTUnwrap(Z2Spoken.weightChart(model: model, rangeTitle: "Monat"))
        XCTAssertTrue(spoken.contains("Monat") && spoken.contains("4"), spoken)
        XCTAssertFalse(spoken.contains("≈") || spoken.contains("ca."), spoken)
        // Ziel nur, wenn es im Modell steht (Schutzfall: kein Ziel, keine Prognose).
        let noGoal = Z2WeightHistory.make(weights: weights, range: .month, goalKg: 75, showsGoal: false, now: now)
        let quiet = try XCTUnwrap(Z2Spoken.weightChart(model: noGoal, rangeTitle: "Monat"))
        XCTAssertNotEqual(spoken, quiet)
        // Mit nur einer Wiegung gibt es kein Diagramm und keinen Text.
        let one = Z2WeightHistory.make(weights: [weights[0]], range: .month, goalKg: nil, showsGoal: false, now: now)
        XCTAssertNil(Z2Spoken.weightChart(model: one, rangeTitle: "Monat"))
        for lang in ["de", "en"] {
            for key in ["gp149.weight.range.a11y", "gp149.weight.chart.a11y", "gp149.weight.chart.goal"] {
                XCTAssertFalse(try text(key, lang).isEmpty, "\(key) \(lang)")
            }
            for range in Z2WeightHistory.Range.allCases {
                XCTAssertFalse(try text(range.titleKey, lang).isEmpty, "\(range) \(lang)")
            }
        }
    }

    func testStage2OnlyThroughSurfaceStyle() {
        let on = UserDefaults(suiteName: "gp0149-" + UUID().uuidString)!
        on.set(true, forKey: NewSurface.defaultsKey)
        on.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertTrue(Z2StartExtras.isActive(defaults: on))
        XCTAssertTrue(Z2MonthDots.isStage2(defaults: on))
        let off = UserDefaults(suiteName: "gp0149-" + UUID().uuidString)!
        off.set(true, forKey: NewSurface.defaultsKey)
        off.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(Z2MonthDots.isStage2(defaults: off))
    }
}
