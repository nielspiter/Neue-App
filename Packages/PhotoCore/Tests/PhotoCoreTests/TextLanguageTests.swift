import XCTest
@testable import PhotoCore

/// Zahlen, Preise und Datum folgen der Sprache der Texte. Sprache und Region sind überall vorgegeben: Der Mac der Prüfläufe ist englisch (USA).
final class TextLanguageTests: XCTestCase {
    override func tearDown() {
        TextLanguage.chosen = nil
        super.tearDown()
    }

    private func plain(_ text: String) -> String { String(text.map { $0.isWhitespace ? " " : $0 }) }

    private func numbers(_ language: String, _ device: String) -> Locale {
        TextLanguage.numbers(language: language, device: Locale(identifier: device))
    }

    func testPricesFollowTheTextsNotTheRegion() {
        func price(_ language: String, _ device: String) -> String {
            plain(Money.format(1234.5, currency: "EUR", cents: true, locale: numbers(language, device)))
        }
        for device in ["en_US", "de_US", "de_DE", "en_GB", "ja_JP", "sv_SE", "en"] { XCTAssertEqual(price("de", device), "1.234,50 €", device) }
        for device in ["de_DE", "en_US", "en_DE", "fr_FR", "sv_SE"] { XCTAssertEqual(price("en", device), "€1,234.50", device) }
        for (language, expected) in [("fr", "1 234,50 €"), ("es", "1234,50 €"), ("it", "1234,50 €"), ("pt", "1234,50 €"), ("nl", "€ 1.234,50"), ("pl", "1234,50 €")] {
            // Tausenderpunkt je nach Fassung des Systems; geprüft werden Komma und Platz des Zeichens.
            let text = price(language, "ja_JP")
            XCTAssertTrue(text.contains("234,50"), "\(language): \(text)")
            XCTAssertEqual(text.hasPrefix("€"), expected.hasPrefix("€"), "\(language): \(text)")
        }
    }

    func testRangesFollowTheTexts() {
        let estimate = PriceEstimate(low: 1250, typical: 2000, high: 12500)
        XCTAssertEqual(plain(Money.range(estimate, locale: numbers("de", "en_US"))), "1.250–12.500 €")
        XCTAssertEqual(plain(Money.range(estimate, locale: numbers("en", "de_DE"))), "€1,250–12,500")
        // Ohne Angabe gilt die Sprache der Texte.
        TextLanguage.chosen = "de"
        XCTAssertEqual(plain(Money.format(12500)).filter(\.isNumber), "12500")
        XCTAssertEqual(Money.range(estimate), Money.range(estimate, locale: TextLanguage.numbers))
        XCTAssertEqual(TextLanguage.numbers.language.languageCode?.identifier, "de")
    }

    /// Wo man die Sprache spricht, bleibt die Schreibweise des Landes.
    func testCountriesThatSpeakTheLanguageKeepTheirs() {
        XCTAssertEqual(numbers("de", "de_CH"), Locale(identifier: "de_CH"))
        XCTAssertEqual(numbers("de", "en_AT").identifier, "de_AT")
        XCTAssertEqual(numbers("en", "en_GB"), Locale(identifier: "en_GB"))
        XCTAssertEqual(numbers("de", "de_US").identifier, "de")
        XCTAssertEqual(numbers("pt", "en_US").identifier, "pt_PT")
    }

    /// Betrag und Währung kommen immer von Apple.
    func testStorePriceKeepsAmountAndCurrency() throws {
        func text(_ amount: String, _ code: String, _ style: String, _ apple: String?, in language: String, _ device: String = "en_US") throws -> String {
            plain(Money.store(try XCTUnwrap(Decimal(string: amount)), style: Decimal.FormatStyle.Currency(code: code, locale: Locale(identifier: style)),
                              apple: apple, locale: numbers(language, device)))
        }
        XCTAssertEqual(try text("34.99", "EUR", "de_DE", "Apples Text", in: "de"), "Apples Text", "passt schon, bleibt unverändert")
        XCTAssertEqual(try text("34.99", "USD", "en_US", "$34.99", in: "en", "de_DE"), "$34.99")
        XCTAssertEqual(try text("34.99", "USD", "en_US", "$34.99", in: "de"), "34,99 $")
        XCTAssertEqual(try text("34.99", "USD", "de_US", "34.99 $", in: "de"), "34,99 $")
        XCTAssertEqual(try text("34.99", "EUR", "en_US", nil, in: "de"), "34,99 €")
        XCTAssertEqual(try text("34.99", "EUR", "de_DE", "34,99 €", in: "en", "de_DE"), "€34.99")
        XCTAssertEqual(try text("29.99", "GBP", "en_GB", "£29.99", in: "de", "en_GB"), "29,99 £")
        XCTAssertEqual(try text("5000", "JPY", "ja_JP", "¥5,000", in: "de", "ja_JP").filter(\.isNumber), "5000")
        XCTAssertEqual(try text("990", "TWD", "zh_TW", "$990", in: "de", "zh_TW").filter(\.isNumber), "990", "keine erfundenen Nachkommastellen")
    }

    func testDatesFollowTheTexts() {
        for device in ["ja_JP", "de_DE", "sv_SE", "en_US"] {
            for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
                let locale = TextLanguage.dates(language: language, device: Locale(identifier: device))
                XCTAssertEqual(locale.language.languageCode?.identifier, language, device)
                XCTAssertEqual(locale.region, Locale(identifier: device).region, "die Region bleibt: \(device)")
            }
        }
        XCTAssertEqual(TextLanguage.dates(language: "de", device: Locale(identifier: "de_AT")), Locale(identifier: "de_AT"))
        let day = Date(timeIntervalSince1970: 1_798_459_200)
        TextLanguage.chosen = "de"
        XCTAssertTrue(day.inTextLanguage().contains("Dezember"), day.inTextLanguage())
        TextLanguage.chosen = "en"
        XCTAssertTrue(day.inTextLanguage().contains("December"), day.inTextLanguage())
    }

    /// Die Sprachwahl des Kerns gilt auch für Preise und Datum.
    func testLanguageChoiceOfTheCoreCounts() {
        defer { CoreText.apply(language: nil) }
        for language in ["de", "en", "pl"] {
            CoreText.apply(language: language)
            XCTAssertEqual(TextLanguage.code, language)
            XCTAssertEqual(CoreText.locale.language.languageCode?.identifier, language)
        }
        CoreText.apply(language: "de")
        XCTAssertTrue(CoreText.longDate(Date(timeIntervalSince1970: 1_798_459_200)).contains("Dezember"))
        CoreText.apply(language: nil)
        XCTAssertNil(TextLanguage.chosen)
    }

    func testChosenLanguage() {
        TextLanguage.chosen = "de-AT"
        XCTAssertEqual(TextLanguage.code, "de")
        // Unbekannt oder keine Wahl: die Sprache, in der iOS die Texte des Kerns zeigt.
        TextLanguage.chosen = nil
        let system = TextLanguage.code
        XCTAssertTrue(CoreText.bundle.preferredLocalizations.first?.hasPrefix(system) == true, system)
        TextLanguage.chosen = "sv"
        XCTAssertEqual(TextLanguage.code, system)
    }

    func testDatesCountInTheGregorianCalendar() {
        var device = Calendar(identifier: .islamicUmmAlQura)
        device.timeZone = TimeZone(identifier: "Asia/Riyadh")!
        device.firstWeekday = 1
        let shown = TextLanguage.calendar(device: device)
        XCTAssertEqual(shown.identifier, .gregorian)
        XCTAssertEqual(shown.timeZone, device.timeZone)
        XCTAssertEqual(shown.firstWeekday, 1)
        let own = Calendar(identifier: .gregorian)
        XCTAssertEqual(TextLanguage.calendar(device: own), own)
    }
}
