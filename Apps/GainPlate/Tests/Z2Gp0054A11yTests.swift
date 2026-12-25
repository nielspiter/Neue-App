import XCTest
@testable import GainPlate

/// GP-0054 (D224): Beschriftungs-Schlüssel der fünf Stufe-2-Elemente für VoiceOver. Prüft in Deutsch und Englisch,
/// dass jeder Schlüssel existiert, nicht leer ist und seine Platzhalter richtig trägt. Ergänzt Z2Da0027A11yTests.
final class Z2Gp0054A11yTests: XCTestCase {
    private func format(_ key: String, _ lang: String) throws -> String {
        let bundle = Bundle(for: PlanStore.self)
        let path = try XCTUnwrap(bundle.path(forResource: lang, ofType: "lproj"), lang)
        let table = try XCTUnwrap(Bundle(path: path), lang)
        let text = table.localizedString(forKey: key, value: "__fehlt__", table: nil)
        XCTAssertNotEqual(text, "__fehlt__", "\(key) fehlt in \(lang)")
        return text
    }

    /// Alle Schlüssel, die die fünf Elemente vorlesen: vorhanden und nicht leer.
    func testAllLabelKeysExistAndAreNotEmpty() throws {
        let keys = ["z2.origin.basic", "z2.origin.package", "z2.origin.own", "z2.origin.estimated", "z2.origin.a11y",
                    "s2.days.title", "s2.days.note",
                    "p5.report.title", "s2.weekReview.average", "s2.weekReview.days", "s2.weekReview.daysValue",
                    "s2.weekReview.weight", "s2.weekReview.approxSpoken",
                    "ns.day.title", "ns.day.of", "ns.day.reached", "ns.day.open",
                    "gp26.dataCard.title", "gp26.dataCard.body"]
        for lang in ["de", "en"] {
            for key in keys {
                XCTAssertFalse(try format(key, lang).trimmingCharacters(in: .whitespaces).isEmpty, "\(key) \(lang)")
            }
        }
    }

    /// Platzhalter tragen ihre Werte.
    func testPlaceholdersCarryValues() throws {
        for lang in ["de", "en"] {
            for origin in Z2SearchOrigin.allCases {
                let label = String(format: try format("z2.origin.a11y", lang), try format(origin.textKey, lang))
                XCTAssertTrue(label.contains(try format(origin.textKey, lang)), "\(origin) \(lang)")
                XCTAssertNotEqual(label, try format(origin.textKey, lang), "Kontext fehlt: \(origin) \(lang)")
            }
            let approx = String(format: try format("s2.weekReview.approxSpoken", lang), "2.100 kcal")
            XCTAssertTrue(approx.contains("2.100 kcal"), lang)
            XCTAssertFalse(approx.contains("≈"), lang)
            let days = String(format: try format("s2.days.title", lang), 5, 7)
            XCTAssertTrue(days.contains("5") && days.contains("7"), lang)
            let of = String(format: try format("ns.day.of", lang), "1200", "2000", "kcal")
            XCTAssertTrue(of.contains("1200") && of.contains("2000") && of.contains("kcal"), lang)
        }
    }

    /// Gruppen im Profil: Überschrift, Name und Zweck jeder Zeile sind in beiden Sprachen vorhanden.
    func testProfileGroupAndRowLabels() throws {
        for lang in ["de", "en"] {
            for entry in NewProfileRows.grouped(NewProfileRows.rows(gate: .normal), protection: false) {
                XCTAssertFalse(try format(entry.group.titleKey, lang).isEmpty, "\(entry.group) \(lang)")
                for row in entry.rows {
                    XCTAssertFalse(try format(row.titleKey, lang).isEmpty, "\(row) \(lang)")
                    XCTAssertFalse(try format(row.purposeKey, lang).isEmpty, "\(row) purpose \(lang)")
                }
            }
        }
    }
}
