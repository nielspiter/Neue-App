import XCTest
import PhotoCore
@testable import GainPlate

/// Prüfer-Auflage a (Entscheidung des Inhabers 4.12.2026): Start ohne Abnehm-Werbung. Abnehmen bleibt in der App als Ziel
/// wählbar (Zielwahl und Abnehm-Ansichten dürfen das Wort tragen), aber die Werbeflächen nennen es nicht:
/// Store-Standard-Eintrag (Deutsch und English in STORE.md, ohne „Variante Abnehmen“), Bezahlseite, Willkommen und
/// erster Start, Mitteilungen.
///
/// Wortliste (ohne Groß- und Kleinschreibung):
/// - Deutsch: „abnehm“ (Abnehmen, abnehmen), „Gewichtsverlust“, „Gewicht verlieren“, „Fett verlieren“, „schlank“, „Diät“.
/// - English: „lose weight“, „losing weight“, „weight loss“, „fat loss“, „slim…“ (Wortanfang), „diet“/„diets“ als
///   ganzes Wort. Bewusst nicht „dietary“ (etwa „dietary fiber“ ist eine sachliche Nährwert-Angabe, keine Abnehm-Werbung)
///   und nicht „diary“ (food diary).
final class NoLoseAdvertisingTests: XCTestCase {
    static let loseWords: NSRegularExpression = {
        let pattern: String = [
            "abnehm", "gewichtsverlust", "gewicht\\s+verlier", "fett\\s+verlier", "schlank", "diät",
            "lose\\s+weight", "losing\\s+weight", "weight\\s+loss", "fat\\s+loss", "\\bslim", "\\bdiets?\\b"
        ].joined(separator: "|")
        // swiftlint:disable:next force_try
        return try! NSRegularExpression(pattern: pattern, options: [.caseInsensitive])
    }()

    static func loseHits(_ text: String) -> [String] {
        let range = NSRange(text.startIndex..., in: text)
        return loseWords.matches(in: text, range: range).compactMap { match in
            Range(match.range, in: text).map { String(text[$0]) }
        }
    }

    /// Text-Schlüssel der Werbeflächen in der App (Präfixe).
    /// - Bezahlseite: `Recipe.paywall()` nutzt `pay5.*` und `paywall.*`.
    /// - Willkommen: Fragebogen-Anfang `q.welcome.*`, Beispielzeile `gp2.welcome.*` (`WelcomeExample`), erster Start
    ///   `own4.start.*` (`FirstStartViews`).
    /// - Mitteilungen: Erinnerungen `rem.*` und `care9.rem.*` (`CareRules.reminderKey`), Wochenbericht `p5.report.*`.
    static let marketingPrefixes: [String] = [
        "pay5.", "paywall.", "q.welcome.", "gp2.welcome.", "own4.start.", "rem.", "care9.rem.", "p5.report."
    ]

    func testPatternFindsLoseWordsButNotNeutralOnes() {
        for text in ["Abnehmen", "jetzt abnehmen", "Gewichtsverlust", "Gewicht verlieren", "Fett verlieren", "schlank",
                     "Diät", "Lose weight", "losing weight", "Weight loss", "fat loss", "slim", "Slimming", "diet",
                     "Diets"] {
            XCTAssertFalse(Self.loseHits(text).isEmpty, text)
        }
        for text in ["dietary fiber", "food diary", "Gewicht halten", "keep your weight", "Tagebuch", "Ernährung"] {
            XCTAssertTrue(Self.loseHits(text).isEmpty, text)
        }
    }

    func testStoreStandardEntryHasNoLoseWords() throws {
        // STORE.md liegt neben dem Ordner `Tests` (gleicher Weg wie `testAppStoreTextsMakeNoAccuracyPromise`).
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("STORE.md")
        let text = try String(contentsOf: url, encoding: .utf8)
        let afterGerman = try XCTUnwrap(text.components(separatedBy: "## Deutsch").dropFirst().first)
        // Bis zu den Stichwörtern des englischen Standard-Eintrags; die Variante Abnehmen ist ausgenommen.
        let standard = try XCTUnwrap(afterGerman.components(separatedBy: "## Variante Abnehmen").first)
        XCTAssertTrue(standard.contains("## English"))
        XCTAssertTrue(standard.contains("**Keywords"))
        XCTAssertEqual(Self.loseHits(standard), [])
    }

    func testMarketingTextsInTheAppHaveNoLoseWords() throws {
        for language in ["de", "en"] {
            let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                    subdirectory: nil, localization: language), language)
            let strings = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
            var checked = 0
            for (key, value) in strings where Self.marketingPrefixes.contains(where: { key.hasPrefix($0) }) {
                checked += 1
                XCTAssertEqual(Self.loseHits(value), [], "\(language): \(key)")
            }
            XCTAssertGreaterThan(checked, 10, language)
            // Alle Erinnerungs-Texte, die `CareRules` wählen kann, liegen in den geprüften Präfixen.
            for reminder in Protection.Reminder.allCases {
                for state in CareState.allCases {
                    let key: String = CareRules.reminderKey(reminder, state: state)
                    let value = try XCTUnwrap(strings[key], "\(language): \(key)")
                    XCTAssertEqual(Self.loseHits(value), [], "\(language): \(key)")
                }
            }
        }
    }
}
