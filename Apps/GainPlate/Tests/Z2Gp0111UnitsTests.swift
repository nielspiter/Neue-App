import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0111 (D281): Einheiten in Stufe 2. Die Profil-Karte schreibt in dieselben Schlüssel wie die Einstellungen; Heute,
/// Gewicht, Fortschritt und Export-Karte folgen der Wahl. Alles über reine Funktionen mit festen Einheiten und Sprache,
/// ohne den gemeinsamen Speicher zu verändern.
final class Z2Gp0111UnitsTests: XCTestCase {
    private var defaults: UserDefaults!
    private var suite: String!
    private let en = Locale(identifier: "en_US")

    override func setUp() {
        super.setUp()
        suite = "gp0111.units.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suite)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suite)
        defaults = nil
        super.tearDown()
    }

    // MARK: Schalter

    func testShownOnlyOnNewSurfaceStage2() {
        defaults.set(true, forKey: NewSurface.defaultsKey)
        defaults.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertTrue(Z2Units.isOn(defaults: defaults))
        defaults.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(Z2Units.isOn(defaults: defaults, fallback: false), "Stufe 1 bleibt ohne Karte")
        defaults.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        defaults.set(false, forKey: NewSurface.defaultsKey)
        XCTAssertFalse(Z2Units.isOn(defaults: defaults), "alte Oberfläche bleibt ohne Karte")
    }

    // MARK: Wahl und Speicherung (keine zweite Wahrheit)

    func testOptionsMatchExistingUnits() {
        XCTAssertEqual(Z2Units.massOptions.map(\.id), Units.Mass.allCases.map(\.rawValue))
        XCTAssertEqual(Z2Units.lengthOptions.map(\.symbol), ["cm", "in"])
        XCTAssertEqual(Z2Units.energyOptions.map(\.symbol), ["kcal", "kJ"])
        XCTAssertEqual(Z2Units.massOptions.map(\.symbol), ["kg", "lb"])
    }

    func testSelectWritesTheKeysOfUnits() {
        XCTAssertTrue(Z2Units.select("lb", key: Units.massKey, defaults: defaults))
        XCTAssertTrue(Z2Units.select("inch", key: Units.lengthKey, defaults: defaults))
        XCTAssertTrue(Z2Units.select("kJ", key: Units.energyKey, defaults: defaults))
        XCTAssertEqual(defaults.string(forKey: Units.massKey), "lb")
        XCTAssertEqual(defaults.string(forKey: Units.lengthKey), "inch")
        XCTAssertEqual(defaults.string(forKey: Units.energyKey), "kJ")
    }

    func testSelectRejectsUnknownValuesAndKeys() {
        XCTAssertFalse(Z2Units.select("stone", key: Units.massKey, defaults: defaults))
        XCTAssertFalse(Z2Units.select("kg", key: Units.lengthKey, defaults: defaults))
        XCTAssertFalse(Z2Units.select("kg", key: "irgendwas", defaults: defaults))
        XCTAssertNil(defaults.string(forKey: Units.massKey))
        XCTAssertNil(defaults.string(forKey: Units.lengthKey))
    }

    // MARK: Heute

    func testTodayBigNumberFollowsEnergyUnit() {
        XCTAssertEqual(Z2Units.energyNumber(2100, unit: .kcal, locale: en), "2,100")
        XCTAssertEqual(Z2Units.energyNumber(2100, unit: .kJ, locale: en), "8,786")
        XCTAssertEqual(Z2Units.energyNumber(0, unit: .kJ, locale: en), "0")
    }

    func testTodayLabelsFollowEnergyUnit() {
        XCTAssertEqual(Z2Units.relabel("kcal übrig", unit: .kcal), "kcal übrig")
        XCTAssertEqual(Z2Units.relabel("kcal übrig", unit: .kJ), "kJ übrig")
        XCTAssertEqual(Z2Units.relabel("kcal eaten", unit: .kJ), "kJ eaten")
    }

    func testTodaySentencesAndBigNumberAgree() {
        // Satz „Ziel: 2.800 kcal“ wird von T() umgerechnet; die große Zahl kommt aus derselben Rechnung.
        let sentence = Units.localize("Goal: 2,800 kcal", mass: .kg, length: .cm, energy: .kJ, locale: en)
        XCTAssertEqual(sentence, "Goal: 11,715 kJ")
        XCTAssertEqual(Z2Units.energyNumber(2800, unit: .kJ, locale: en), "11,715")
    }

    // MARK: Gewicht

    func testWeightFollowsMassUnit() {
        XCTAssertEqual(Units.massText(72.5, .kg), "\(Units.number(72.5, decimals: 1, signed: false)) kg")
        XCTAssertEqual(Z2WeightEntry.fieldText(kg: 72.5, .lb, locale: en), "159.8")
        XCTAssertEqual(Z2WeightEntry.fieldText(kg: 72.5, .kg, locale: en), "72.5")
        // Hin und zurück: gespeichert wird metrisch, ohne Sprung.
        XCTAssertEqual(Z2WeightEntry.storedKg(kg: 72.5, .lb), Units.storedKg(fromDisplay: 159.8, .lb), accuracy: 0.0001)
    }

    // MARK: Fortschritt

    func testProgressChangeLinesFollowUnits() {
        XCTAssertEqual(Units.localize("+120 kcal", mass: .kg, length: .cm, energy: .kJ, locale: en), "+502 kJ")
        XCTAssertEqual(Units.localize("+0.5 kg", mass: .lb, length: .cm, energy: .kcal, locale: en), "+1.1 lb")
        XCTAssertEqual(Z2Units.chartEnergy(1000, unit: .kcal), 1000, accuracy: 0.0001)
        XCTAssertEqual(Z2Units.chartEnergy(1000, unit: .kJ), 4184, accuracy: 0.0001)
    }

    // MARK: Export-Karte

    func testExportNoteOnlyWithNonMetricChoice() {
        XCTAssertFalse(Z2Units.exportNoteShown(mass: .kg, length: .cm, energy: .kcal))
        XCTAssertTrue(Z2Units.exportNoteShown(mass: .lb, length: .cm, energy: .kcal))
        XCTAssertTrue(Z2Units.exportNoteShown(mass: .kg, length: .inch, energy: .kcal))
        XCTAssertTrue(Z2Units.exportNoteShown(mass: .kg, length: .cm, energy: .kJ))
    }

    func testExportColumnsStayMetricAsInTheFile() {
        // Die Datei ist immer metrisch (kg, kcal); die Karte nennt genau diese Spalten.
        XCTAssertTrue(Z2ExportCard.detailed.contains { $0.columns == ["kg"] })
        XCTAssertTrue(Z2ExportCard.quick.contains { $0.columns.first == "kcal" })
    }

    // MARK: Texte

    func testTextsExistInGermanAndEnglish() throws {
        let keys = ["gp111.units.hint", "gp111.units.export", "gp111.unit.kg", "gp111.unit.lb", "gp111.unit.cm",
                    "gp111.unit.inch", "gp111.unit.kcal", "gp111.unit.kJ", "bodyx.units.title", "bodyx.units.mass",
                    "bodyx.units.length", "bodyx.units.energy"]
        for language in ["de", "en"] {
            let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                    subdirectory: nil, localization: language))
            let table = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String])
            for key in keys { XCTAssertFalse((table[key] ?? "").isEmpty, "\(language) fehlt: \(key)") }
        }
        for option in Z2Units.massOptions + Z2Units.lengthOptions + Z2Units.energyOptions {
            XCTAssertNotEqual(T(option.spokenKey), option.spokenKey, "Vorlesetext fehlt: \(option.spokenKey)")
        }
    }
}
