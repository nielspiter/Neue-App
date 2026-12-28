import XCTest
@testable import PhotoCore

/// Hilfe-Nummern gelten nur im eigenen Land. Früher sahen Österreich und die Schweiz deutsche, alle übrigen US-Nummern.
final class HelpResourcesTests: XCTestCase {
    private func phones(_ region: String?) -> [String] { HelpResources.eatingDisorder(regionCode: region).compactMap(\.phone) }

    func testEachCountryGetsItsOwnNumbers() {
        XCTAssertEqual(phones("DE"), ["0221 892031", "0800 1110111"])
        XCTAssertEqual(phones("AT"), ["0800 201120", "142"])
        XCTAssertEqual(phones("CH"), ["143"])
        XCTAssertEqual(phones("FR"), ["09 69 325 900"])
        XCTAssertEqual(phones("IT"), ["800 180 969"])
        XCTAssertEqual(phones("BE"), ["106", "107"])
        XCTAssertEqual(phones("PL"), ["116 123"])
        XCTAssertEqual(phones("PT"), ["808 24 24 24"])
        XCTAssertEqual(phones("IE"), ["01 210 7906"])
        XCTAssertEqual(phones("GB"), ["0808 801 0677"])
        XCTAssertEqual(phones("US"), ["+1 888 375 7767", "988"])
    }

    func testCountriesWithoutADocumentedNumberOnlyGetTheDirectory() {
        for region in ["ES", "NL", "CA", "AU", "BR", nil] {
            let list = HelpResources.eatingDisorder(regionCode: region)
            XCTAssertEqual(list.map(\.id), ["directory"], region ?? "ohne Land")
            XCTAssertTrue(list.allSatisfy { $0.phone == nil && $0.url != nil })
        }
    }

    func testNoNumberAppearsInTwoCountriesAndEveryEntryHasAWay() {
        var seen: [String: String] = [:]
        for region in ["DE", "AT", "CH", "FR", "IT", "BE", "PL", "PT", "GB", "IE", "US"] {
            for entry in HelpResources.eatingDisorder(regionCode: region) {
                XCTAssertTrue(entry.phone != nil || entry.url != nil, entry.name)
                XCTAssertFalse(entry.detail.isEmpty || entry.detail.hasPrefix("help."), entry.detail)
                if let phone = entry.phone { XCTAssertNil(seen.updateValue(region, forKey: phone), "\(phone) steht in zwei Ländern") }
            }
        }
    }

    private let languages = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    /// Führt den Block mit den Kern-Texten jeder Sprache aus und stellt danach die Sprache des Geräts wieder her.
    private func inEveryLanguage(_ check: (String) -> Void) {
        let before = CoreText.language
        defer { CoreText.apply(language: before) }
        for language in languages {
            CoreText.apply(language: language)
            check(language)
        }
    }

    func testEmergencyNumberFollowsTheRegion() {
        let expected = ["US": ["911"], "CA": ["911"], "GB": ["999", "112"], "IE": ["112", "999"], "CH": ["144", "112"],
                        "NO": ["113", "112"]]
        for (region, numbers) in expected { XCTAssertEqual(EmergencyNumbers.numbers(regionCode: region), numbers, region) }
        XCTAssertEqual(EmergencyNumbers.numbers(regionCode: "us"), ["911"])
        let only112 = ["AT", "BE", "BG", "CY", "CZ", "DE", "DK", "EE", "ES", "FI", "FR", "GR", "HR", "HU", "IS", "IT", "LI", "LT", "LU",
                       "LV", "MT", "NL", "PL", "PT", "RO", "SE", "SI", "SK"]
        for region in only112 { XCTAssertEqual(EmergencyNumbers.numbers(regionCode: region), ["112"], region) }
        // Alle übrigen Regionen: keine Nummer raten.
        let known = Set(only112).union(expected.keys)
        for region in Locale.Region.isoRegions.map(\.identifier) where !known.contains(region) {
            XCTAssertEqual(EmergencyNumbers.numbers(regionCode: region), [], region)
        }
        XCTAssertEqual(EmergencyNumbers.numbers(regionCode: nil), [])
    }

    func testEmergencySentenceIsRightInEveryLanguage() {
        inEveryLanguage { language in
            let american = EmergencyNumbers.sentence(regionCode: "US")
            XCTAssertTrue(american.contains("911") && !american.contains("112"), "\(language): \(american)")
            for (region, first, second) in [("GB", "999", "112"), ("CH", "144", "112"), ("NO", "113", "112"), ("IE", "112", "999")] {
                let text = EmergencyNumbers.sentence(regionCode: region)
                XCTAssertTrue(text.contains(first) && text.contains(second), "\(language): \(text)")
            }
            XCTAssertTrue(EmergencyNumbers.sentence(regionCode: "DE").contains("112"), language)
            for region in ["AU", "BR", nil] {
                let text = EmergencyNumbers.sentence(regionCode: region)
                XCTAssertFalse(text.contains(where: \.isNumber) || text.contains("%") || text.hasPrefix("help."), "\(language): \(text)")
            }
        }
    }

    /// Allgemeine Krisentelefone sagen das; „kostenlos“ steht nur, wo es belegt ist.
    func testGeneralLinesSaySoAndOnlyDocumentedLinesAreFree() {
        let general = ["ts", "at-142", "ch-143", "be-106", "be-107", "pl-116123", "pt-sns24", "988"]
        let free = ["ts", "at-ed", "at-142", "it-sos", "be-106", "be-107", "pl-116123", "anad-us", "directory"]
        let notOnly = ["de": "nicht nur", "en": "not only", "fr": "pas seulement", "es": "no solo", "it": "non solo", "pt": "não só",
                       "nl": "niet alleen", "pl": "nie tylko"]
        let freeWord = ["de": "kostenlos", "en": "free", "fr": "gratuit", "es": "gratuit", "it": "gratuit", "pt": "gratuit", "nl": "gratis",
                        "pl": "bezpłatn"]
        inEveryLanguage { language in
            XCTAssertFalse(L("help.intro").lowercased().contains(freeWord[language]!), language)
            for region in ["DE", "AT", "CH", "FR", "IT", "BE", "PL", "PT", "GB", "IE", "US", "ES"] {
                for entry in HelpResources.eatingDisorder(regionCode: region) {
                    let detail = entry.detail.lowercased()
                    XCTAssertEqual(detail.contains(notOnly[language]!), general.contains(entry.id), "\(language) \(entry.id): \(detail)")
                    XCTAssertEqual(detail.contains(freeWord[language]!), free.contains(entry.id), "\(language) \(entry.id): \(detail)")
                }
            }
        }
    }
}
