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

    /// Ohne Komma daneben: Zwei Zutaten bleiben zwei, nur ein echter Pflanzenersatz fragt nicht.
    func testPlantWordsNextToAnimalFoodsDoNotHideThem() {
        let asked: [String: [String]] = [
            "de": ["Haferflocken Milch", "Reis Hähnchen", "Lachs Reis", "Joghurt Mandeln", "Reis Käse", "Tofu Hähnchen", "Sojamilch Käse",
                   "Hähnchen vegane Mayo", "Milch Haferflocken", "Lachs Soja"],
            "en": ["chicken rice", "oats milk", "yogurt almonds", "rice chicken", "salmon rice", "chicken vegan cheese", "rice cheese"],
            "fr": ["riz poulet", "poulet riz", "yaourt amandes", "yaourt aux amandes", "avoine lait", "poulet au soja", "beurre végétal fromage"],
            "es": ["arroz pollo", "pollo arroz", "yogur almendras", "avena leche", "pollo vegetales"],
            "it": ["riso pollo", "pollo riso", "yogurt mandorle", "avena latte", "yogurt al cocco"],
            "pt": ["arroz frango", "frango arroz", "iogurte amêndoas", "aveia leite", "carne vegetais"],
            "nl": ["rijst kip", "zalm rijst", "yoghurt amandelen", "havermout melk"],
            "pl": ["ryż kurczak", "łosoś ryż", "owsianka mleko", "mleko owsianka", "płatki owsiane mleko", "wafle ryżowe mleko"]
        ]
        let plant: [String: [String]] = [
            "de": ["Hafer Milch", "Mandel Milch", "Reis Milch", "Cashew Käse", "Soja Wurst", "veganes Hähnchen", "Hähnchen vegan", "Kokos Milch", "pflanzliche Milch"],
            "en": ["oat milk", "soy yogurt", "rice milk", "coconut milk", "vegan chicken", "cocoa butter", "soy sausage"],
            "fr": ["lait soja", "lait de coco", "lait d'avoine", "lait de riz", "poulet végétal", "steak de soja", "beurre de cacao"],
            "es": ["leche de coco", "leche de arroz", "pollo vegano", "salchichas de soja"],
            "it": ["latte di cocco", "latte di riso", "pollo vegano", "burro di cacao"],
            "pt": ["leite de coco", "leite de arroz", "frango vegano"],
            "nl": ["kokos melk", "rijst melk", "vegan kip", "plantaardige kaas"],
            "pl": ["mleko kokosowe", "mleko ryżowe", "mlekiem kokosowym", "kawa z kokosowym mlekiem", "wegański ser", "mleko z nerkowców"]
        ]
        for language in Self.all {
            for sentence in asked[language] ?? [] {
                XCTAssertFalse(QuickFoods.read(sentence, language: language).animals.isEmpty, "\(language): \(sentence)")
            }
            for sentence in plant[language] ?? [] {
                XCTAssertEqual(QuickFoods.read(sentence, language: language).animals, [], "\(language): \(sentence)")
            }
        }
    }

    func testCompoundAnimalWordsAreAskedAbout() {
        for word in ["Bergkäse", "Leberwurst", "Ziegenkäse", "Hühnerbrühe", "Leberkäse", "Kräuterbutter", "Räucherlachs", "Erdbeerjoghurt"] {
            XCTAssertEqual(QuickFoods.read(word, language: "de").animals, [word])
        }
        for word in ["Kokosmilch", "Hafermilch", "Fruchtfleisch", "Sojawurst", "Reismilch", "Erdnussbutter", "Kakaobutter", "Cashewkäse", "veganer Bergkäse"] {
            XCTAssertEqual(QuickFoods.read(word, language: "de").animals, [], word)
        }
        XCTAssertEqual(QuickFoods.read("leverworst", language: "nl").animals, ["leverworst"])
        XCTAssertEqual(QuickFoods.read("kokosmelk, pindakaas, vruchtvlees", language: "nl").animals, [])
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

    /// N2: Ein Zusatz neben einem Drink zählt; einer ohne Drink wird genannt.
    func testDrinkExtrasAreReadInEveryLanguage() {
        // Hafer mit Calcium und B12, Soja mit Calcium, Mandel mit B12.
        let sentences: [String: [String]] = [
            "de": ["Hafermilch mit Calcium und B12", "Sojadrink mit Calcium", "Mandelmilch mit Vitamin B12"],
            "en": ["oat milk with calcium and B12", "soy milk with calcium", "almond milk with vitamin B12"],
            "fr": ["lait d’avoine au calcium et à la B12", "lait de soja enrichi en calcium", "lait d’amande avec vitamine B12"],
            "es": ["leche de avena con calcio y B12", "leche de soja con calcio", "leche de almendra con vitamina B12"],
            "it": ["latte d’avena con calcio e B12", "latte di soia con calcio", "latte di mandorla con vitamina B12"],
            "pt": ["leite de aveia com cálcio e B12", "leite de soja com cálcio", "leite de amêndoa com vitamina B12"],
            "nl": ["havermelk met calcium en B12", "sojamelk met calcium", "amandelmelk met vitamine B12"],
            "pl": ["mleko owsiane z wapniem i B12", "mleko sojowe z wapniem", "mleko migdałowe z witaminą B12"]
        ]
        for language in Self.all {
            for (sentence, id) in zip(sentences[language] ?? [], ["oatfortified", "calciumplain", "almondb12"]) {
                let reading = QuickFoods.read(sentence, language: language)
                XCTAssertEqual(reading.foods.map(\.id), [id], "\(language): \(sentence)")
                XCTAssertTrue(reading.unknown.isEmpty && reading.animals.isEmpty, "\(language): \(sentence) \(reading)")
            }
        }
        let more: [(String, String, [String], [String])] = [
            ("soy milk with B12", "en", ["b12plain"], []), ("fortified oat milk", "en", ["oatcalcium"], []),
            ("calcium-fortified soy milk", "en", ["calciumplain"], []), ("Hafermilch mit B-12 und Calcium", "de", ["oatfortified"], []),
            ("Pflanzendrink mit Calcium, Vitamin D und B12", "de", ["calciumplain"], ["B12"]),
            ("Sojadrink und Hafermilch mit Calcium", "de", ["soydrink", "oatcalcium"], []),
            ("Hafermilch mit Calcium und Banane", "de", ["oatcalcium", "banana"], []),
            // P5: Nur B12 genannt, nur B12 gerechnet.
            ("Hafermilch mit B12", "de", ["oatb12"], []), ("Pflanzendrink mit B12", "de", ["b12plain"], []),
            ("Pflanzendrink mit B12 und Calcium", "de", ["calciumdrink"], []), ("lait de soja enrichi en B12", "fr", ["b12plain"], []),
            // P3, P4: Tofu, Tablette und Spray sind nicht der Drink.
            ("Hafermilch mit Calciumtofu", "de", ["oatdrink"], ["Calciumtofu"]),
            ("Hafermilch mit Calciumtablette", "de", ["oatdrink"], ["Calciumtablette"]),
            ("Hafermilch mit B12-Spray", "de", ["oatdrink"], ["B12", "Spray"]), ("oat milk with B12 spray", "en", ["oatdrink"], ["B12", "spray"]),
            // Nicht der Drink: wird genannt, nicht gerechnet.
            ("Hafermilch und B12-Tablette", "de", ["oatdrink"], ["B12", "Tablette"]),
            ("Hafermilch, Calcium", "de", ["oatdrink"], ["Calcium"]), ("Tofu mit Calcium", "de", ["tofu"], ["Calcium"]),
            ("Hafermilch ohne Calcium", "de", ["oatdrink"], []), ("Hafermilch", "de", ["oatdrink"], [])
        ]
        for (sentence, language, foods, unknown) in more {
            let reading = QuickFoods.read(sentence, language: language)
            XCTAssertEqual(reading.foods.map(\.id), foods, sentence)
            XCTAssertEqual(reading.unknown, unknown, sentence)
        }
        for (plain, rich) in [("soydrink", "b12plain"), ("oatdrink", "oatb12"), ("almonddrink", "almondb12")] {
            XCTAssertEqual(QuickFoods.food(plain)?.amounts.calcium, QuickFoods.food(rich)?.amounts.calcium)
            XCTAssertEqual(QuickFoods.food(rich)?.amounts.b12, QuickFoods.food("calciumdrink")?.amounts.b12)
        }
        // Hafer und Mandel bekommen nicht das Protein von Soja.
        for (plain, rich) in [("oatdrink", "oatfortified"), ("almonddrink", "almondfortified")] {
            XCTAssertEqual(QuickFoods.food(plain)?.amounts.protein, QuickFoods.food(rich)?.amounts.protein)
            XCTAssertEqual(QuickFoods.food(rich)?.amounts.calcium, QuickFoods.food("calciumdrink")?.amounts.calcium)
        }
    }

    /// N3: Grüne Bohnen sind in keiner Form Kidneybohnen.
    func testGreenBeansAreNeverKidneyBeans() {
        for sentence in ["grüne Bohnen", "Teller grüner Bohnen", "mit grünen Bohnen", "Grüne Bohne", "Eintopf mit grünem Bohnengemüse"] {
            let reading = QuickFoods.read(sentence, language: "de")
            XCTAssertEqual(reading.foods.map(\.id), [], sentence)
            XCTAssertFalse(reading.unknown.isEmpty, sentence)
        }
        for (sentence, language) in [("green bean stew", "en"), ("groene bonen", "nl"), ("zielona fasolka", "pl"), ("feijões verdes", "pt")] {
            XCTAssertEqual(QuickFoods.match(sentence, language: language).map(\.id), [], sentence)
        }
        XCTAssertEqual(QuickFoods.match("Bohnen mit Reis", language: "de").map(\.id), ["beans", "rice"])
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
