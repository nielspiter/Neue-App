import XCTest
@testable import GainPlate

/// DA-Z2-0003: Tests für `Units.swift` (Einheiten umrechnen, Zahlen und Texte formatieren, Zahlen lesen).
/// Ohne Oberfläche und ohne Netz. Ortsabhängige Texte werden nur mit ausdrücklich gesetzter Sprache geprüft,
/// weil der Testlauf englisch ist.
final class Z2CoverageUnitsTests: XCTestCase {
    private let de = Locale(identifier: "de_DE")
    private let en = Locale(identifier: "en_US")

    // MARK: Umrechnen

    func testLengthAndEnergyConversionsAreExactAndInvertible() {
        XCTAssertEqual(Units.displayLength(254, .inch), 100, accuracy: 0.000_001)
        XCTAssertEqual(Units.displayLength(175, .cm), 175)
        XCTAssertEqual(Units.cm(fromDisplay: 100, .inch), 254, accuracy: 0.000_001)
        XCTAssertEqual(Units.cm(fromDisplay: 175, .cm), 175)
        XCTAssertEqual(Units.displayEnergy(1000, .kJ), 4184, accuracy: 0.000_001)
        XCTAssertEqual(Units.displayEnergy(1000, .kcal), 1000)
        XCTAssertEqual(Units.kcal(fromDisplay: 4184, .kJ), 1000, accuracy: 0.000_001)
        XCTAssertEqual(Units.kcal(fromDisplay: 2450, .kcal), 2450)
        for kcal in [0.0, 1.0, 1850.0, 2450.5] {
            XCTAssertEqual(Units.kcal(fromDisplay: Units.displayEnergy(kcal, .kJ), .kJ), kcal, accuracy: 0.000_001)
        }
    }

    func testMassConversionMatchesPoundConstant() {
        XCTAssertEqual(Units.displayMass(10, .kg), 10)
        XCTAssertEqual(Units.displayMass(1, .lb), Units.poundsPerKg, accuracy: 0.000_001)
        XCTAssertEqual(Units.displayMass(0, .lb), 0)
        XCTAssertEqual(Units.kg(fromDisplay: 70, .kg), 70)
    }

    func testStoredKgRoundsToOneDecimalInTheDisplayedUnit() {
        XCTAssertEqual(Units.storedKg(fromDisplay: 72.46, .kg), 72.5, accuracy: 0.000_001)
        XCTAssertEqual(Units.storedKg(fromDisplay: 72.44, .kg), 72.4, accuracy: 0.000_001)
        // 160,06 lb werden als 160,1 lb gespeichert und kommen als 160,1 lb zurück.
        let stored = Units.storedKg(fromDisplay: 160.06, .lb)
        XCTAssertEqual(Units.displayMass(stored, .lb), 160.1, accuracy: 0.000_001)
    }

    func testSymbolsAndKeys() {
        XCTAssertEqual(Units.symbol(Units.Mass.kg), "kg")
        XCTAssertEqual(Units.symbol(Units.Mass.lb), "lb")
        XCTAssertEqual(Units.symbol(Units.Length.cm), "cm")
        XCTAssertEqual(Units.symbol(Units.Length.inch), "in")
        XCTAssertEqual(Units.symbol(Units.Energy.kcal), "kcal")
        XCTAssertEqual(Units.symbol(Units.Energy.kJ), "kJ")
        XCTAssertEqual(Set(Units.allKeys).count, 3)
        XCTAssertTrue(Units.allKeys.allSatisfy { $0.hasPrefix("gain.units.") })
        XCTAssertEqual(Units.Mass.allCases.count, 2)
        XCTAssertEqual(Units.Length.allCases.count, 2)
        XCTAssertEqual(Units.Energy.allCases.count, 2)
    }

    // MARK: Zahlen formatieren

    func testNumberFollowsTheGivenLocale() {
        XCTAssertEqual(Units.number(72.5, decimals: 1, signed: false, locale: de), "72,5")
        XCTAssertEqual(Units.number(72.5, decimals: 1, signed: false, locale: en), "72.5")
        XCTAssertEqual(Units.number(2450, decimals: 0, signed: false, locale: de), "2.450")
        XCTAssertEqual(Units.number(2450, decimals: 0, signed: false, locale: en), "2,450")
    }

    func testNumberDropsEmptyDecimalsAndRoundsToTheAllowedCount() {
        XCTAssertEqual(Units.number(72, decimals: 1, signed: false, locale: en), "72")
        XCTAssertEqual(Units.number(72.04, decimals: 1, signed: false, locale: en), "72")
        XCTAssertEqual(Units.number(72.06, decimals: 1, signed: false, locale: en), "72.1")
        XCTAssertEqual(Units.number(2449.6, decimals: 0, signed: false, locale: en), "2,450")
    }

    func testNumberSignOnlyForNonNegativeValues() {
        XCTAssertEqual(Units.number(1.5, decimals: 1, signed: true, locale: en), "+1.5")
        XCTAssertEqual(Units.number(0, decimals: 1, signed: true, locale: en), "+0")
        let negative = Units.number(-1.5, decimals: 1, signed: true, locale: en)
        XCTAssertFalse(negative.hasPrefix("+"))
        XCTAssertTrue(negative.contains("1.5"))
        XCTAssertFalse(Units.number(1.5, decimals: 1, signed: false, locale: en).hasPrefix("+"))
    }

    // MARK: Zahlen lesen

    func testParseReadsLocaleSpecificNumbers() {
        XCTAssertEqual(Units.parse("2.450", locale: de), 2450)
        XCTAssertEqual(Units.parse("72,5", locale: de), 72.5)
        XCTAssertEqual(Units.parse("2,450", locale: en), 2450)
        XCTAssertEqual(Units.parse("72.5", locale: en), 72.5)
        XCTAssertEqual(Units.parse("7", locale: de), 7)
    }

    func testParseTreatsNoBreakSpacesAsGroupSeparators() {
        XCTAssertEqual(Units.parse("2\u{00A0}450", locale: de), 2450)
        XCTAssertEqual(Units.parse("2\u{202F}450", locale: en), 2450)
    }

    func testParseRejectsText() {
        XCTAssertNil(Units.parse("abc", locale: de))
        XCTAssertNil(Units.parse("", locale: en))
    }

    // MARK: Fertige Texte mit ausdrücklicher Einheit

    func testTextsWithExplicitUnitsAreLocaleNeutralForWholeNumbers() {
        XCTAssertEqual(Units.massText(70, .kg), "70 kg")
        XCTAssertEqual(Units.massText(70, signed: true, .kg), "+70 kg")
        XCTAssertEqual(Units.lengthText(175, .cm), "175 cm")
        XCTAssertEqual(Units.lengthText(254, .inch), "100 in")
        XCTAssertEqual(Units.energyText(450, .kcal), "450 kcal")
        XCTAssertEqual(Units.energyText(100, .kJ), "418 kJ")
    }

    func testMassTextInPoundsUsesPoundSymbol() {
        let text = Units.massText(10, .lb)
        XCTAssertTrue(text.hasSuffix(" lb"), text)
        XCTAssertTrue(text.hasPrefix("22"), text)
    }

    // MARK: Fertige Sätze

    func testSplitLeavesUnknownUnitsUntouched() {
        let result = Units.split(value: "2.400–2.700", unit: "ml")
        XCTAssertEqual(result.value, "2.400–2.700")
        XCTAssertEqual(result.unit, "ml")
    }

    func testLocalizeConvertsEveryNumberInASentence() {
        XCTAssertEqual(Units.localize("Das sind 2 kg und 4 kg", mass: .lb, length: .cm, energy: .kcal, locale: de),
                       "Das sind 4,4 lb und 8,8 lb")
        XCTAssertEqual(Units.localize("2–4 kg", mass: .lb, length: .cm, energy: .kcal, locale: en), "4.4–8.8 lb")
        XCTAssertEqual(Units.localize("Größe 175 cm", mass: .kg, length: .inch, energy: .kcal, locale: de), "Größe 68,9 in")
    }

    func testLocalizeIgnoresNumbersGluedToLettersAndWordsStartingWithTheUnit() {
        let glued = "abc12 kg"
        XCTAssertEqual(Units.localize(glued, mass: .lb, length: .cm, energy: .kcal, locale: de), glued)
        let longer = "5 kgs"
        XCTAssertEqual(Units.localize(longer, mass: .lb, length: .cm, energy: .kcal, locale: de), longer)
    }

    func testLocalizeOnlyTouchesTheChosenUnits() {
        // Nur Gewicht in lb: cm und kcal bleiben stehen.
        let text = "175 cm, 70 kg, 2.450 kcal"
        XCTAssertEqual(Units.localize(text, mass: .lb, length: .cm, energy: .kcal, locale: de),
                       "175 cm, 154,3 lb, 2.450 kcal")
    }
}
