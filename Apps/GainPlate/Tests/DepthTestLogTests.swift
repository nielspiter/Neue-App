import XCTest
import PhotoCore
@testable import GainPlate

/// Entscheidung des Inhabers 2.12.2026 (16:16 UTC): Tiefensensor „ab Werk an für Geräte mit Tiefensensor“ als
/// Einstellung, Testprotokoll je Foto, und ein zweiter KI-Dienst soll sich leicht als Empfänger ergänzen lassen.
final class DepthTestLogTests: XCTestCase {
    private let suite = "DepthTestLogTests"
    private var defaults: UserDefaults!
    private var file: URL!

    override func setUp() {
        super.setUp()
        defaults = UserDefaults(suiteName: suite)
        defaults.removePersistentDomain(forName: suite)
        file = FileManager.default.temporaryDirectory.appendingPathComponent("depth-log-\(UUID().uuidString).json")
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suite)
        try? FileManager.default.removeItem(at: file)
        super.tearDown()
    }

    func testFactoryDefaultIsOffTodayAndOnlyForDepthDevicesWhenSwitched() {
        XCTAssertFalse(DepthSetting.defaultOnForDepthDevices)
        XCTAssertFalse(DepthSetting.isEnabled(defaults, defaultOn: false, hasDepth: true))
        XCTAssertTrue(DepthSetting.isEnabled(defaults, defaultOn: true, hasDepth: true))
        XCTAssertFalse(DepthSetting.isEnabled(defaults, defaultOn: true, hasDepth: false))
        // Die eigene Wahl zählt immer.
        defaults.set(false, forKey: DepthSetting.storageKey)
        XCTAssertFalse(DepthSetting.isEnabled(defaults, defaultOn: true, hasDepth: true))
        defaults.set(true, forKey: DepthSetting.storageKey)
        XCTAssertTrue(DepthSetting.isEnabled(defaults, defaultOn: false, hasDepth: false))
    }

    private func analysis() -> MealAnalysis {
        MealAnalysis(isFood: true, mealName: "Reis mit \"Hähnchen\"",
                     items: [MealItem(name: "Reis", grams: 180, kcal: 230, protein: 5, carbs: 50, fat: 1),
                             MealItem(name: "Hähnchen", grams: 150, kcal: 250, protein: 45, carbs: 0, fat: 7)],
                     total: Nutrients(kcal: 480, protein: 50, carbs: 50, fat: 8), confidence: "medium",
                     gainTip: "", note: "", mixedDish: false, hiddenFat: "none")
    }

    func testRunRowsAndMissingRuns() {
        let row = DepthTestLog.run(analysis(), withDepth: true, repetition: 1, depthText: "Bild zeigt ca. 38 × 29 cm")
        XCTAssertEqual(row.grams, 330)
        XCTAssertEqual(row.kcalRaw, 480)
        XCTAssertEqual(row.kcalShown, 500)
        XCTAssertEqual(row.depthText, "Bild zeigt ca. 38 × 29 cm")
        XCTAssertEqual(DepthTestLog.run(analysis(), withDepth: false, repetition: 2, depthText: "x").depthText, "")
        // Gezeigt mit Tiefe: noch einmal mit, zweimal ohne. Ohne Tiefe (kein LiDAR): nur einmal ohne.
        let withDepth = DepthTestLog.missingRuns(shownWithDepth: true).map { "\($0.withDepth)\($0.repetition)" }
        XCTAssertEqual(withDepth, ["true2", "false1", "false2"])
        let without = DepthTestLog.missingRuns(shownWithDepth: false).map { "\($0.withDepth)\($0.repetition)" }
        XCTAssertEqual(without, ["false2"])
    }

    func testExtraEstimatesAreFreshAndOnlyWithDepthCarrySceneSize() {
        let base = ["scene_size": "alt", "description": "mit Butter"]
        let d2 = DepthTestLog.context(base: base, withDepth: true, depthText: "neu", repetition: 2)
        XCTAssertEqual(d2["scene_size"], "neu")
        XCTAssertEqual(d2["test_run"], "d2")
        let n1 = DepthTestLog.context(base: base, withDepth: false, depthText: "neu", repetition: 1)
        XCTAssertNil(n1["scene_size"])
        XCTAssertEqual(n1["test_run"], "n1")
        XCTAssertNotEqual(n1, DepthTestLog.context(base: base, withDepth: false, depthText: "neu", repetition: 2))
    }

    func testReadingIsTakenOnce() {
        DepthTestLog.noteReading(sent: "x", reliable: true)
        XCTAssertEqual(DepthTestLog.takeReading()?.sent, "x")
        XCTAssertNil(DepthTestLog.takeReading())
    }

    func testStoreAndCsvExport() {
        var motif = DepthTestLog.newMotif(date: Date(timeIntervalSince1970: 0), in: file)
        XCTAssertEqual(motif.number, 1)
        var shown = DepthTestLog.run(analysis(), withDepth: true, repetition: 1, depthText: "Bild zeigt ca. 38 × 29 cm")
        shown.shown = true
        motif.runs = [shown]
        DepthTestLog.upsert(motif, in: file)
        XCTAssertEqual(DepthTestLog.newMotif(in: file).number, 2)
        DepthTestLog.update(motif.id, in: file) {
            $0.runs.append(DepthTestLog.run(self.analysis(), withDepth: false, repetition: 1, depthText: ""))
            $0.weighedGrams = 312
            $0.plateCm = 26
            $0.runs[0].answer = "little"
        }
        let loaded = DepthTestLog.load(from: file)
        XCTAssertEqual(loaded.count, 1)
        XCTAssertEqual(loaded.first?.runs.count, 2)
        let lines = DepthTestLog.csv(loaded).split(separator: "\n").map(String.init)
        XCTAssertEqual(lines.first, DepthTestLog.csvHeader)
        XCTAssertEqual(lines.count, 3)
        XCTAssertTrue(lines[1].hasPrefix("1;mit;1;1;\"Bild zeigt ca. 38 × 29 cm\";;330;480;500;"), lines[1])
        XCTAssertTrue(lines[1].contains(";\"little\";312;\"\";26;"), lines[1])
        XCTAssertTrue(lines[2].hasPrefix("1;ohne;1;0;\"\";"), lines[2])
        for column in ["motiv", "variante", "tiefen_text", "modell_rezept", "gramm_geschaetzt", "kcal_roh", "kcal_angezeigt",
                       "rueckfrage", "antwort", "gewogen_g", "bestandteile_gewogen", "teller_cm", "iphone"] {
            XCTAssertTrue(DepthTestLog.csvColumns.contains(column), column)
        }
        DepthTestLog.clear(file)
        XCTAssertTrue(DepthTestLog.load(from: file).isEmpty)
    }

    func testModeIsOffByDefault() {
        XCTAssertFalse(DepthTestLog.isRecording(defaults))
    }

    func testLogAndFactoryTextsExist() {
        for key in ["dlog.title", "dlog.footer", "dlog.mode", "dlog.mode.d", "depth6.default.on", "depth6.default.off"] {
            XCTAssertNotEqual(T(key), key)
        }
    }

    // MARK: Zweiter KI-Dienst

    private static func table(_ language: String) -> [String: String] {
        guard let url = Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                        subdirectory: nil, localization: language),
              let dict = NSDictionary(contentsOf: url) as? [String: String] else { return [:] }
        return dict
    }

    func testTextsNameExactlyTheListedAIServices() {
        for language in ["de", "en"] {
            let table = Self.table(language)
            for key in GainPrivacy.keysNamingAIService {
                let text: String = table[key] ?? ""
                for service in GainPrivacy.aiServices {
                    XCTAssertTrue(text.contains(service), "\(language) \(key): \(service)")
                }
                for other in GainPrivacy.knownAIServices where !GainPrivacy.aiServices.contains(other) {
                    XCTAssertFalse(text.contains(other), "\(language) \(key): \(other)")
                }
            }
        }
    }
}
