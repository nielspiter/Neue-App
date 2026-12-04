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
///
/// Erweiterung (Prüfer, 4.12.2026), weitere Abnehm- und Körperziel-Werbung:
/// - Deutsch: „Defizit“ (auch Kaloriendefizit), „Kilo(s) runter/weniger/verlieren“, „Pfunde“, „Figur“ nur als ganzes Wort
///   (`\bfigur\b`, also nicht „Figuren“ und nicht „Konfiguration“; „Traumfigur“ steht extra), „Bikini“,
///   „Traumgewicht“, „Wunschgewicht“, „Fett weg“, „fettverbrenn…“.
/// - English: „deficit“, „fat burn…“, „shred…“ (Wortanfang), „cutting“ als ganzes Wort (ein Kochtext dürfte es tragen,
///   geprüft werden aber nur Werbeflächen, Widget und Abo-Namen), „lose <Zahl> kg/lb/lbs/pounds“, „drop pounds“, „get lean“.
/// Erweiterung (Prüfer, 4.12.2026, Definieren am selben Schalter wie Abnehmen):
/// - Deutsch: „definier…“ (Wortanfang: Definieren, definierst; nicht „undefiniert“ und nicht „Definition“), „Definitionsphase“.
/// - English: „defining phase“ („cutting“ steht schon oben).
/// Geprüft werden außerdem die Widget-Texte (alle Werte) und Name und Beschreibung der Abos in `Config/Store.storekit`.
final class NoLoseAdvertisingTests: XCTestCase {
    static let loseWords: NSRegularExpression = {
        let pattern: String = [
            "abnehm", "gewichtsverlust", "gewicht\\s+verlier", "fett\\s+verlier", "schlank", "diät",
            "lose\\s+weight", "losing\\s+weight", "weight\\s+loss", "fat\\s+loss", "\\bslim", "\\bdiets?\\b",
            // Erweiterung 4.12.2026
            "defizit", "\\bkilos?\\s+(runter|weniger|verlieren)", "pfunde", "\\bfigur\\b", "traumfigur", "bikini",
            "traumgewicht", "wunschgewicht", "fett\\s+weg", "fettverbrenn",
            "deficit", "fat\\s+burn", "\\bshred", "\\bcutting\\b", "\\blose\\s+\\d+(\\.\\d+)?\\s*(kg|lbs?|pounds)\\b",
            "drop\\s+pounds", "get\\s+lean",
            // Erweiterung 4.12.2026: Definieren
            "\\bdefinier", "definitionsphase", "defining\\s+phase"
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
                     "Diets", "Defizit", "Kaloriendefizit", "5 Kilo runter", "Kilos weniger", "Kilo verlieren", "Pfunde",
                     "Deine Figur", "Traumfigur", "Bikini", "Traumgewicht", "Wunschgewicht", "Fett weg", "Fettverbrennung",
                     "calorie deficit", "Fat burn", "fat burning", "Shred", "shredded", "Cutting", "lose 5 kg",
                     "Lose 2.5 lbs", "lose 10 pounds", "drop pounds", "Get lean",
                     "Definieren", "kurz definieren", "Definitionsphase", "defining phase", "Defining Phase"] {
            XCTAssertFalse(Self.loseHits(text).isEmpty, text)
        }
        for text in ["dietary fiber", "food diary", "Gewicht halten", "keep your weight", "Tagebuch", "Ernährung",
                     "Figuren", "Konfiguration", "configure", "Kilogramm", "Kilo Haferflocken", "lose track",
                     "lose 5 minutes", "cuttings", "deficiency", "Eiweiß: noch 40 g",
                     "Definition", "undefiniert", "defined", "define your goal"] {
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

    /// Prüfer 4.12.2026: Bei ausgeschaltetem Schalter nennen die immer sichtbaren Texte der Einstellungen und alle
    /// Texte der Plan-Suche weder Definieren noch Abnehmen. Eingeschaltet bleiben die Fassungen mit Definieren.
    func testSettingsAndSearchTextsHideDefineWhenSwitchIsOff() throws {
        let hidden = try NSRegularExpression(pattern: "definier|defining|abnehm|\\blos(e|ing)\\b|weight\\s+loss",
                                             options: [.caseInsensitive])
        func hits(_ text: String) -> Int {
            hidden.numberOfMatches(in: text, range: NSRange(text.startIndex..., in: text))
        }
        for language in ["de", "en"] {
            let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                    subdirectory: nil, localization: language), language)
            let strings = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
            for key in LoseRules.defineMentioningKeys {
                XCTAssertEqual(LoseRules.visibleKey(key, released: true), key)
                let offKey = LoseRules.visibleKey(key, released: false)
                XCTAssertNotEqual(offKey, key)
                let value = try XCTUnwrap(strings[offKey], "\(language): \(offKey)")
                XCTAssertEqual(hits(value), 0, "\(language): \(offKey)")
            }
            var searched = 0
            for (key, value) in strings where key.hasPrefix("plan3.idx.") || key.hasPrefix("own4.idx.") {
                searched += 1
                XCTAssertEqual(hits(value), 0, "\(language): \(key)")
            }
            XCTAssertGreaterThan(searched, 10, language)
        }
        // Andere Schlüssel bleiben unverändert.
        XCTAssertEqual(LoseRules.visibleKey("dec5.floor.title", released: false), "dec5.floor.title")
    }

    /// Widget-Texte (alle Werte), Deutsch und English. Die Dateien liegen unter `Widget/<Sprache>.lproj` neben `Tests`.
    func testWidgetTextsHaveNoLoseWords() throws {
        let appFolder = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        for language in ["de", "en"] {
            let url = appFolder.appendingPathComponent("Widget").appendingPathComponent("\(language).lproj")
                .appendingPathComponent("Localizable.strings")
            let strings = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
            XCTAssertGreaterThan(strings.count, 20, language)
            for (key, value) in strings {
                XCTAssertEqual(Self.loseHits(value), [], "\(language): \(key)")
            }
        }
    }

    /// Namen und Beschreibungen der Abos (Anzeigename, Beschreibung, Gruppenname) aus der StoreKit-Datei.
    func testSubscriptionNamesAndDescriptionsHaveNoLoseWords() throws {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("Config").appendingPathComponent("Store.storekit")
        let data = try Data(contentsOf: url)
        let root = try JSONSerialization.jsonObject(with: data)
        var texts: [String] = []
        func collect(_ node: Any) {
            if let dict = node as? [String: Any] {
                for (key, value) in dict {
                    if let text = value as? String, ["name", "displayName", "description"].contains(key) {
                        texts.append(text)
                    } else {
                        collect(value)
                    }
                }
            } else if let list = node as? [Any] {
                for item in list { collect(item) }
            }
        }
        collect(root)
        // Gruppe, zwei Abos je zwei Sprachen mit Name und Beschreibung.
        XCTAssertGreaterThanOrEqual(texts.count, 8)
        for text in texts {
            XCTAssertEqual(Self.loseHits(text), [], text)
        }
    }
}
