import XCTest
import PhotoCore
@testable import Gruenteller

/// Acht Sprachen: Texte, Beispiel und Wortlisten.
final class LanguageTests: XCTestCase {
    static let all = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    static func bundle(_ language: String) throws -> Bundle {
        let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"), language)
        return try XCTUnwrap(Bundle(path: path), language)
    }

    static func text(_ key: String, _ language: String) throws -> String {
        try bundle(language).localizedString(forKey: key, value: nil, table: nil)
    }

    private func table(_ language: String, _ name: String = "Localizable") throws -> [String: String] {
        let url = try XCTUnwrap(try Self.bundle(language).url(forResource: name, withExtension: "strings"), language)
        return try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String], language)
    }

    func testEveryLanguageHasEveryText() throws {
        XCTAssertEqual(Set(Bundle.main.localizations).intersection(Self.all), Set(Self.all))
        let german = try table("de")
        for language in Self.all {
            let own = try table(language)
            XCTAssertEqual(Set(own.keys), Set(german.keys), language)
            XCTAssertFalse(own.values.contains(""), language)
            XCTAssertFalse(try table(language, "InfoPlist")["NSCameraUsageDescription"]?.isEmpty ?? true, language)
            if language != "de" { XCTAssertNotEqual(own["disclaimer"], german["disclaimer"], language) }
            // Vorsicht zu Algen, B12-Frage und Rat in der Schwangerschaft gibt es überall.
            for key in ["care.seaweed", "care.pregnant", "extra.b12", "error.notConfigured"] { XCTAssertNotEqual(own[key], key, language) }
        }
    }

    func testExampleIsThereInEveryLanguage() throws {
        for language in Self.all {
            let data = try XCTUnwrap(AppRecipe.demoData(language: language), language)
            let plate = try JSONDecoder().decode(PlateAnalysis.self, from: data)
            XCTAssertEqual(plate.items.count, 5, language)
            if language != "de" { XCTAssertNotNil(Bundle.main.url(forResource: "DemoPlate.\(language)", withExtension: "json"), language) }
        }
    }

    func testEveryFoodIsFoundByItsOwnWords() {
        for language in Self.all {
            for food in QuickFoods.all {
                let words = (FoodLexicon.foods[language]?[food.id] ?? "").split(separator: ",")
                XCTAssertFalse(words.isEmpty, "\(language) \(food.id)")
                for word in words {
                    let text = word.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: "*", with: "")
                    XCTAssertEqual(QuickFoods.read(text, language: language).foods.map(\.id), [food.id], "\(language): \(text)")
                }
            }
        }
    }

    /// Das Beispiel der Seite „Ohne Foto“ findet in jeder Sprache dieselben vier Lebensmittel.
    func testExampleSentenceWorksInEveryLanguage() throws {
        for language in Self.all {
            let sentence = try Self.text("quick.sentence.example", language)
            let reading = QuickFoods.read(sentence, language: language)
            XCTAssertEqual(reading.foods.map(\.id), ["oats", "soydrink", "walnuts", "linseeds"], "\(language): \(sentence)")
            XCTAssertTrue(reading.animals.isEmpty && reading.unknown.isEmpty, "\(language): \(reading)")
        }
    }

    func testAnimalFoodsAreAskedAboutInEveryLanguage() {
        let sentences = ["de": "Brot mit Butter und Käse", "en": "bread with butter and cheese", "fr": "pain avec beurre et fromage",
                         "es": "pan con mantequilla y queso", "it": "pane con burro e formaggio", "pt": "pão com manteiga e queijo",
                         "nl": "brood met boter en kaas", "pl": "chleb z masłem i serem"]
        for language in Self.all {
            let reading = QuickFoods.read(sentences[language] ?? "", language: language)
            XCTAssertEqual(reading.foods.map(\.id), ["bread"], language)
            XCTAssertEqual(reading.animals.count, 2, "\(language): \(reading.animals)")
        }
        XCTAssertTrue(QuickFoods.read("Brot mit veganer Butter", language: "de").animals.isEmpty)
        XCTAssertTrue(QuickFoods.read("Nudeln ohne Käse", language: "de").animals.isEmpty)
        XCTAssertTrue(QuickFoods.read("peanut butter toast", language: "en").animals.isEmpty)
        XCTAssertTrue(QuickFoods.read("pain au beurre de cacahuète", language: "fr").animals.isEmpty)
    }

    func testSeaweedIsRecognisedInEveryLanguage() {
        let words = ["de": "Algensalat", "en": "seaweed salad", "fr": "salade d’algues", "es": "ensalada de algas", "it": "insalata di alghe",
                     "pt": "salada de algas", "nl": "zeewiersalade", "pl": "sałatka z alg"]
        let oil = ["de": "Algenöl", "en": "algae oil", "fr": "huile d’algues", "es": "aceite de algas", "it": "olio di alghe",
                   "pt": "óleo de algas", "nl": "algenolie", "pl": "olej z alg"]
        for language in Self.all {
            XCTAssertTrue(FoodWords.hasSeaweed(words[language] ?? "", language: language), language)
            XCTAssertTrue(FoodWords.hasSeaweed("Sushi", language: language), language)
            XCTAssertFalse(FoodWords.hasSeaweed(oil[language] ?? "", language: language), "\(language): Öl liefert Omega-3, kaum Jod")
        }
    }

    /// Ganze Wörter statt Wortteile.
    func testWordPartsDoNotCount() {
        XCTAssertEqual(QuickFoods.match("Preiselbeeren", language: "de").map(\.id), [])
        XCTAssertEqual(QuickFoods.match("Kaffeebohnen", language: "de").map(\.id), [])
        XCTAssertEqual(QuickFoods.match("Mandelmilch", language: "de").map(\.id), ["almonddrink"])
        XCTAssertEqual(QuickFoods.match("Suppe ohne Brot", language: "de").map(\.id), [])
        XCTAssertEqual(QuickFoods.read("Reis mit Champignons", language: "de").unknown, ["Champignons"])
    }

    /// Im Blatt des Nährstoffs steht sein Name nicht doppelt.
    func testShortDetailsDropTheNutrientName() throws {
        for language in Self.all {
            let name = try Self.text("nut.iron.in", language)
            let small = name.lowercased()
            let detail = try Self.text("food.oats.d", language)
            XCTAssertTrue(detail.lowercased().contains(small), "\(language): \(detail)")
            XCTAssertFalse(GapFoods.Food.short(detail, without: name).lowercased().contains(small), "\(language): \(detail)")
        }
        XCTAssertEqual(PlateStory.number(2, language: "pl"), "2")
    }
}
