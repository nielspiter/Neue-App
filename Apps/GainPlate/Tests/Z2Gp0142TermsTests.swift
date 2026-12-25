import XCTest
@testable import GainPlate

/// GP-0142 (D296): Die Texte der neuen Oberfläche (z2.*, ns.*, gp1xx.*) nutzen je Begriff nur eine Benennung.
/// Je Begriff: erlaubte Form und verbotene Varianten (ganze Wörter, Groß-/Kleinschreibung egal).
/// Ausnahmen stehen mit Begründung in `exceptions` (Schlüssel, Variante).
final class Z2Gp0142TermsTests: XCTestCase {
    struct Term { let name: String; let language: String; let allowed: String; let forbidden: [String] }

    static let terms: [Term] = [
        Term(name: "Eiweiß", language: "de", allowed: "Eiweiß", forbidden: ["Protein", "Proteine", "Proteins"]),
        Term(name: "Kohlenhydrate", language: "de", allowed: "Kohlenhydrate", forbidden: ["KH", "Carbs", "Carbo", "Carbohydrate"]),
        Term(name: "Mahlzeit", language: "de", allowed: "Mahlzeit", forbidden: ["Gericht", "Gerichte", "Gerichts", "Gerichten", "Mahl"]),
        Term(name: "Training", language: "de", allowed: "Training", forbidden: ["Workout", "Workouts", "Sporteinheit"]),
        Term(name: "Lebensmittel", language: "de", allowed: "Lebensmittel", forbidden: ["Nahrungsmittel", "Food", "Foods"]),
        Term(name: "Tagebuch", language: "de", allowed: "Tagebuch", forbidden: ["Journal", "Logbuch", "Diary"]),
        Term(name: "Ziel", language: "de", allowed: "Ziel", forbidden: ["Target", "Targets", "Zielvorgabe"]),
        Term(name: "Eintrag", language: "de", allowed: "Eintrag", forbidden: ["Logeintrag", "Log"]),
        Term(name: "protein", language: "en", allowed: "protein", forbidden: ["proteins"]),
        Term(name: "carbs", language: "en", allowed: "carbs", forbidden: ["carbohydrates", "carbohydrate", "carb"]),
        Term(name: "meal", language: "en", allowed: "meal", forbidden: ["dish", "dishes", "recipe", "recipes"]),
        Term(name: "workout", language: "en", allowed: "workout", forbidden: ["exercise session", "training session", "training"]),
        Term(name: "goal", language: "en", allowed: "goal", forbidden: ["target", "targets", "objective"]),
        Term(name: "serving", language: "en", allowed: "serving", forbidden: ["portion", "portions"]),
        Term(name: "food", language: "en", allowed: "food", forbidden: ["groceries", "foodstuff", "foodstuffs"]),
        Term(name: "diary", language: "en", allowed: "diary", forbidden: ["journal"]),
        Term(name: "calories", language: "en", allowed: "calories", forbidden: ["kilocalories"]),
        Term(name: "weigh-in", language: "en", allowed: "weigh-in", forbidden: ["weighing"]),
    ]

    /// Begründete Ausnahmen: „Schlüssel|verbotene Variante“.
    static let exceptions: Set<String> = [
        // Einheit „Kilokalorien“ ausgeschrieben: Name der Einheit in der Einheiten-Auswahl bzw. Vorlesetext.
        "gp111.unit.kcal|kilocalories",
        "z2.profile.head.spoken|kilocalories",
    ]

    static func isTermKey(_ key: String) -> Bool {
        key.hasPrefix("ns.") || key.hasPrefix("z2.") || key.range(of: "^gp1[0-9]{2}\\.", options: .regularExpression) != nil
    }

    static func contains(_ text: String, word: String) -> Bool {
        let pattern = "(?<![\\p{L}\\p{N}])" + NSRegularExpression.escapedPattern(for: word) + "(?![\\p{L}\\p{N}])"
        return text.range(of: pattern, options: [.regularExpression, .caseInsensitive]) != nil
    }

    static func violations(_ strings: [String: String], language: String) -> [String] {
        var out: [String] = []
        for key in strings.keys.sorted() where isTermKey(key) {
            let value = strings[key] ?? ""
            for term in terms where term.language == language {
                for bad in term.forbidden where contains(value, word: bad) && !exceptions.contains("\(key)|\(bad)") {
                    out.append("\(language) \(key): „\(bad)“ statt „\(term.allowed)“")
                }
            }
        }
        return out
    }

    private func table(_ language: String) throws -> [String: String] {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                subdirectory: nil, localization: language), language)
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
    }

    func testCheckerFindsVariants() {
        let de = ["ns.a": "Eiweiß und Protein", "z2.b": "Gericht gelöscht", "app.x": "Protein", "ns.c": "Mahlzeit"]
        XCTAssertEqual(Self.violations(de, language: "de").count, 2)
        let en = ["ns.a": "Your daily target", "gp131.b": "Logs the usual portion", "ns.c": "goal and meal"]
        XCTAssertEqual(Self.violations(en, language: "en").count, 2)
        XCTAssertTrue(Self.isTermKey("gp116.q.title"))
        XCTAssertFalse(Self.isTermKey("gpx.q"))
    }

    func testStage2TextsUseOneNamePerTerm() throws {
        let de = try table("de"), en = try table("en")
        XCTAssertGreaterThan(de.keys.filter(Self.isTermKey).count, 400)
        let found = Self.violations(de, language: "de") + Self.violations(en, language: "en")
        XCTAssertTrue(found.isEmpty, found.joined(separator: "\n"))
    }
}
