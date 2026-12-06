import XCTest
@testable import Zutatenklar

/// Paket ZK-0006: Wann steht oben im Ergebnis die Zeile „nach deinen Einstellungen“ (reine Funktion).
final class SettingsImpactTests: XCTestCase {
    private let lexicon: Lexicon = {
        let shellac = LexiconEntry(id: "shellac", e: "E904", keys: ["schellack"], de: "Schellack", en: "Shellac",
                                   origins: [.insect], halal: .okStrictUnclear, kosher: .ok, vegetarian: .ok, vegan: .no,
                                   whyDe: "Grund", whyEn: "Reason", askDe: "", askEn: "", group: "g")
        return Lexicon(file: LexiconFile(version: "test", validUntil: "2099-12", entries: [shellac]))
    }()

    private func item(_ printed: String, source: Source = .plant, stated: Bool = true, alcohol: Bool = false) -> ReadIngredient {
        ReadIngredient(printed: printed, name: printed, eNumber: "", source: source, sourceStated: stated, alcohol: alcohol, note: "")
    }

    private func reading(_ items: [ReadIngredient]) -> LabelReading {
        LabelReading(isIngredientList: true, readable: .full, product: ProductInfo(name: "Test", brand: "", labelLanguage: "de"),
                     rawText: "", ingredients: items, seals: [], mayContain: [], photoTip: "")
    }

    private func show(_ items: [ReadIngredient], overrides: [String: Override] = [:], _ profile: DietProfile) -> Bool {
        SettingsImpact.shouldShow(reading: reading(items), overrides: overrides, profile: profile, lexicon: lexicon)
    }

    func testUsualReadingWithoutOwnChoiceShowsNoLine() {
        let items = [item("Zucker"), item("Schellack", source: .unknown, stated: false)]
        XCTAssertFalse(show(items, DietProfile(diets: [.halal], strictness: .normal)))
    }

    func testChoicesThatChangeNothingShowNoLine() {
        // Streng und eigene Wahl gesetzt, aber keine betroffene Zutat: nur Pflanzliches.
        let profile = DietProfile(diets: [.halal], strictness: .strict, topics: [.insect: .avoid, .alcoholCarrier: .avoid])
        XCTAssertFalse(show([item("Zucker"), item("Salz")], profile))
    }

    func testStrictWithAffectedIngredientShowsLine() {
        let items = [item("Schellack", source: .unknown, stated: false)]
        XCTAssertTrue(show(items, DietProfile(diets: [.halal], strictness: .strict)))
        let reasons = SettingsImpact.reasons(reading: reading(items), overrides: [:],
                                             profile: DietProfile(diets: [.halal], strictness: .strict), lexicon: lexicon)
        XCTAssertTrue(reasons.contains(.strictness))
        XCTAssertFalse(reasons.contains(.topicChoice))
    }

    func testAvoidAlcoholCarrierShowsLine() {
        let items = [item("Aroma", source: .plant, stated: true, alcohol: true)]
        XCTAssertFalse(show(items, DietProfile(diets: [.halal], strictness: .normal)))
        let profile = DietProfile(diets: [.halal], strictness: .normal, topics: [.alcoholCarrier: .avoid])
        XCTAssertTrue(show(items, profile))
        XCTAssertTrue(SettingsImpact.reasons(reading: reading(items), overrides: [:], profile: profile, lexicon: lexicon).contains(.topicChoice))
    }

    func testTopicChoiceShowsLineOnlyIfVerdictChanges() {
        // Normal: Schellack passt. „Für mich in Ordnung“ ändert nichts, „Meide ich“ schon.
        let items = [item("Schellack", source: .unknown, stated: false)]
        XCTAssertFalse(show(items, DietProfile(diets: [.halal], strictness: .normal, topics: [.insect: .acceptable])))
        XCTAssertTrue(show(items, DietProfile(diets: [.halal], strictness: .normal, topics: [.insect: .avoid])))
    }

    func testOwnIngredientChoiceShowsLine() {
        let unknown = item("Gelatine", source: .unknown, stated: false)
        let overrides = [Rules.key(unknown): Override(source: .plant, alcoholFree: true)]
        let profile = DietProfile(diets: [.halal], strictness: .normal)
        XCTAssertFalse(show([unknown], profile))
        XCTAssertTrue(show([unknown], overrides: overrides, profile: profile))
    }

    func testBehindSwitchOnlyWhenOn() {
        let items = [item("Aroma", source: .plant, stated: true, alcohol: true)]
        let profile = DietProfile(diets: [.halal], strictness: .normal, topics: [.alcoholCarrier: .avoid])
        XCTAssertFalse(SettingsImpact.shouldShowBehindSwitch(reading: reading(items), overrides: [:], profile: profile,
                                                             switchOn: false, lexicon: lexicon))
        XCTAssertTrue(SettingsImpact.shouldShowBehindSwitch(reading: reading(items), overrides: [:], profile: profile,
                                                            switchOn: true, lexicon: lexicon))
    }

    func testLineTextsExistInBothLanguagesWithoutRuling() throws {
        for lang in ["de", "en"] {
            let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings", subdirectory: nil, localization: lang))
            let table = try XCTUnwrap(try PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: String])
            for key in ["topic.applied.line", "topic.applied.line.open"] {
                let text = try XCTUnwrap(table[key], "\(lang) \(key)").lowercased()
                XCTAssertFalse(text.contains("halal") || text.contains("haram"))
            }
        }
    }
}
