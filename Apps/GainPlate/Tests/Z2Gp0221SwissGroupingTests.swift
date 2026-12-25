import XCTest
@testable import GainPlate

/// GP-0221 (Prüfung Robustheit 8.12., Befund 2): Mit Region Schweiz (Tausendertrenner Hochkomma) und kJ wurde
/// „2’450 kcal“ zu „2’1’883 kJ“, weil nur „450“ erkannt wurde. Jetzt wird die ganze Zahl umgerechnet.
final class Z2Gp0221SwissGroupingTests: XCTestCase {
    private let ch = Locale(identifier: "de_CH")

    private func expectedKJ(_ kcal: Double) -> String {
        Units.number(kcal * Units.kJPerKcal, decimals: 0, signed: false, locale: ch) + " kJ"
    }

    func testSwissFormattedThousandsConvertAsOneNumber() {
        let input = Units.number(2450, decimals: 0, signed: false, locale: ch) + " kcal"
        XCTAssertEqual(Units.localize(input, mass: .kg, length: .cm, energy: .kJ, locale: ch), expectedKJ(2450), input)
    }

    func testBothApostropheSpellings() {
        for text in ["2\u{2019}450 kcal", "2'450 kcal"] {
            XCTAssertEqual(Units.localize(text, mass: .kg, length: .cm, energy: .kJ, locale: ch), expectedKJ(2450), text)
        }
        XCTAssertEqual(Units.parse("2'450", locale: ch), 2450)
        XCTAssertEqual(Units.parse("2\u{2019}450", locale: ch), 2450)
    }

    func testGermanAndEnglishUnchanged() {
        let de = Locale(identifier: "de_DE")
        XCTAssertEqual(Units.parse("2.450", locale: de), 2450)
        XCTAssertEqual(Units.parse("72,5", locale: de), 72.5)
        XCTAssertEqual(Units.parse("2,450", locale: Locale(identifier: "en_US")), 2450)
    }
}
