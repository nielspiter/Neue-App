import XCTest
@testable import GainPlate

/// GP-0081 (D251): VoiceOver-Beschriftungen der Stufe-2-Elemente. Alle neuen Schlüssel existieren in Deutsch und Englisch
/// und sind nicht leer; Platzhalter tragen ihre Werte; Schätzungen werden mit „ca.“ vorgelesen, feste Zahlen nicht.
final class Z2Gp0081VoiceTests: XCTestCase {
    private func text(_ key: String, _ lang: String) throws -> String {
        let bundle = Bundle(for: PlanStore.self)
        let path = try XCTUnwrap(bundle.path(forResource: lang, ofType: "lproj"), lang)
        let table = try XCTUnwrap(Bundle(path: path), lang)
        let value = table.localizedString(forKey: key, value: "__fehlt__", table: nil)
        XCTAssertNotEqual(value, "__fehlt__", "\(key) fehlt in \(lang)")
        return value
    }

    func testAllNewKeysExistAndAreNotEmpty() throws {
        XCTAssertFalse(Z2Voice.keys.isEmpty)
        for lang in ["de", "en"] {
            for key in Z2Voice.keys {
                XCTAssertFalse(try text(key, lang).trimmingCharacters(in: .whitespaces).isEmpty, "\(key) \(lang)")
            }
        }
    }

    func testPlaceholdersCarryValues() throws {
        for lang in ["de", "en"] {
            let pace = String(format: try text("s2.voice.pace.hint", lang), "0,25", "0,50")
            XCTAssertTrue(pace.contains("0,25") && pace.contains("0,50"), lang)
            let water = String(format: try text("s2.voice.water.summary", lang), 750, 3)
            XCTAssertTrue(water.contains("750") && water.contains("3"), lang)
        }
    }

    func testEstimatesAreSpokenWithApprox() {
        XCTAssertTrue(Z2Voice.number("40", estimate: true).contains("40"))
        XCTAssertNotEqual(Z2Voice.number("40", estimate: true), "40")
        XCTAssertEqual(Z2Voice.number("40", estimate: false), "40")
        let est = Z2Voice.ringValue(eatenKcal: 640, targetKcal: 2000, estimate: true)
        let fix = Z2Voice.ringValue(eatenKcal: 640, targetKcal: 2000, estimate: false)
        XCTAssertNotEqual(est, fix)
        XCTAssertTrue(est.contains(2000.0.whole) && fix.contains(640.0.whole), "\(est) | \(fix)")
    }

    func testStage2SwitchUsesSharedQuery() throws {
        let suite = "Z2Gp0081.\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        XCTAssertEqual(Z2Voice.isOn(defaults: defaults, fallback: true),
                       NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults, fallback: true))
        XCTAssertFalse(Z2Voice.isOn(defaults: defaults, fallback: false))
    }
}
