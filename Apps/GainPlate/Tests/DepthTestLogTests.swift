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

    func testEntryKnowsWithOrWithoutDepth() {
        let withDepth = DepthTestLog.entry(for: analysis(), reading: (sent: "Bild zeigt ca. 38 × 29 cm, Kamera 41 cm entfernt", reliable: true))
        XCTAssertTrue(withDepth.withDepth)
        XCTAssertEqual(withDepth.estimateGrams, 330)
        XCTAssertEqual(withDepth.items, "Reis 180 g; Hähnchen 150 g")
        let unreliable = DepthTestLog.entry(for: analysis(), reading: (sent: nil, reliable: false))
        XCTAssertFalse(unreliable.withDepth)
        XCTAssertFalse(DepthTestLog.entry(for: analysis(), reading: nil).withDepth)
    }

    func testReadingIsTakenOnce() {
        DepthTestLog.noteReading(sent: "x", reliable: true)
        XCTAssertEqual(DepthTestLog.takeReading()?.sent, "x")
        XCTAssertNil(DepthTestLog.takeReading())
    }

    func testStoreAndCsvExport() {
        var entry = DepthTestLog.entry(for: analysis(), reading: (sent: "Bild zeigt ca. 38 × 29 cm", reliable: true),
                                       date: Date(timeIntervalSince1970: 0))
        DepthTestLog.append(entry, to: file)
        entry.weighedGrams = 312
        DepthTestLog.save([entry], to: file)
        let loaded = DepthTestLog.load(from: file)
        XCTAssertEqual(loaded.count, 1)
        XCTAssertEqual(loaded.first?.weighedGrams, 312)
        let lines = DepthTestLog.csv(loaded).split(separator: "\n").map(String.init)
        XCTAssertEqual(lines.first, DepthTestLog.csvHeader)
        XCTAssertEqual(lines.count, 2)
        XCTAssertTrue(lines[1].contains(";1;"), lines[1])
        XCTAssertTrue(lines[1].contains(";480;50;330;312;"), lines[1])
        XCTAssertTrue(lines[1].contains("\"Reis mit \"\"Hähnchen\"\"\""), lines[1])
    }

    func testLogAndFactoryTextsExist() {
        for key in ["dlog.title", "dlog.footer", "depth6.default.on", "depth6.default.off"] {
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
