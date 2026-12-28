import XCTest
@testable import PhotoCore

/// Preisspannen in der Schreibweise jeder Sprache, das Währungszeichen nur einmal.
final class MoneyRangeTests: XCTestCase {
    /// Das System mischt geschützte und schmale Leerzeichen.
    private func plain(_ text: String) -> String { String(text.map { $0.isWhitespace ? " " : $0 }) }

    private func range(_ low: Double, _ high: Double, _ currency: String, _ locale: String) -> String {
        plain(Money.range(PriceEstimate(low: low, typical: low, high: high, currency: currency), locale: Locale(identifier: locale)))
    }

    func testRangeInPlainSight() {
        for (locale, expected) in [("de", "150–400 €"), ("en", "€150–400"), ("fr", "150–400 €"), ("es", "150–400 €"), ("it", "150–400 €"),
                                   ("pt", "150–400 €"), ("pt_PT", "150–400 €"), ("nl", "€ 150–400"), ("pl", "150–400 €")] {
            XCTAssertEqual(range(150, 400, "EUR", locale), expected, locale)
        }
        XCTAssertEqual(range(420, 1090, "EUR", "en"), "€420–1,090")
        XCTAssertEqual(range(1250, 12500, "EUR", "de"), "1.250–12.500 €")
        XCTAssertEqual(range(150, 400, "USD", "en_US"), "$150–400")
        XCTAssertEqual(range(150, 400, "GBP", "en_GB"), "£150–400")
        XCTAssertEqual(range(150, 400, "PLN", "pl_PL"), "150–400 zł")
        XCTAssertEqual(range(150, 400, "CHF", "de_CH"), "CHF 150–400")
    }

    func testEqualAmountsStandOnce() {
        XCTAssertEqual(range(150, 150, "EUR", "de"), "150 €")
        XCTAssertEqual(range(150, 150, "EUR", "en"), "€150")
        XCTAssertEqual(range(149.8, 150.2, "EUR", "nl"), "€ 150")
        XCTAssertEqual(range(0, 0, "EUR", "pt"), "0 €")
    }

    /// Gegen das System geprüft: Zeichen, Abstand und Tausender wie bei `NumberFormatter`.
    func testRangeFollowsTheSystem() throws {
        for locale in ["de", "de_AT", "de_CH", "en", "en_US", "en_GB", "fr", "fr_CH", "es", "it", "pt", "nl", "pl"] {
            for currency in ["EUR", "USD", "GBP", "PLN", "CHF"] {
                let formatter = NumberFormatter()
                formatter.locale = Locale(identifier: locale == "pt" ? "pt_PT" : locale)
                formatter.numberStyle = .currency
                formatter.currencyCode = currency
                formatter.minimumFractionDigits = 0
                formatter.maximumFractionDigits = 0
                for (low, high) in [(18.0, 30.0), (150, 400), (420, 1090), (1250, 12500), (12500, 1_200_000)] {
                    let one = plain(try XCTUnwrap(formatter.string(from: NSNumber(value: low))))
                    let two = plain(try XCTUnwrap(formatter.string(from: NSNumber(value: high))))
                    let digits = CharacterSet.decimalDigits
                    let front = String(two.prefix { !$0.isNumber }), back = String(two.reversed().prefix { !$0.isNumber }.reversed())
                    let numbers = [one, two].map { $0.trimmingCharacters(in: digits.inverted) }
                    let result = range(low, high, currency, locale)
                    XCTAssertEqual(result, front + numbers[0] + "–" + numbers[1] + back, "\(locale) \(currency)")
                    XCTAssertTrue(front.isEmpty || back.isEmpty, "\(locale) \(currency)")
                }
            }
        }
    }
}
