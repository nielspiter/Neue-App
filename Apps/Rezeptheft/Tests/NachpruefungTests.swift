import XCTest
@testable import Rezeptheft

/// Zeilen aus der Nachprüfung vom 28.12. und eigene, die vor der Änderung geschrieben wurden. Jede falsche Zeile zählt.
final class NachpruefungTests: XCTestCase {
    /// Zeile | Menge (Spanne „2-3“) | Einheit („-“ = keine) | Name
    static let pruefer = """
        2 tazas y media de harina | 2.5 | cup | harina
        1 xícara e meia de açúcar | 1.5 | cup | açúcar
        1 kg e mezzo di patate | 1.5 | kg | patate
        1 tasse et demie de lait | 1.5 | cup | lait
        1 litre et demi d’eau | 1.5 | l | eau
        1 szklanka i pół mąki | 1.5 | cup | mąki
        1 kg 500 de farine | 1.5 | kg | farine
        1 Eßlöffel Zucker | 1 | tbsp | Zucker
        2 Pfd. Kartoffeln | 1000 | g | Kartoffeln
        2 Tas. Mehl | 2 | cup | Mehl
        1 Pr. Salz | 1 | pinch | Salz
        1 T sugar | 1 | tbsp | sugar
        1 t salt | 1 | tsp | salt
        2 c. flour | 2 | - | c. flour
        2 C flour | 2 | cup | flour
        2 tblsp. oil | 2 | tbsp | oil
        2 łyż. oliwy | 2 | tbsp | oliwy
        1 szkl. mleka | 1 | cup | mleka
        2 etti di prosciutto | 200 | g | prosciutto
        1 pond gehakt | 500 | g | gehakt
        250 gMehl | 250 | g | Mehl
        2 cuill. à soupe de miel | 2 | tbsp | miel
        le jus d’un citron | 1 | - | citron
        """

    static let eigene = """
        1 Tasse und eine halbe Milch | 1.5 | cup | Milch
        2 Tassen und eine halbe Mehl | 2.5 | cup | Mehl
        1 cup and a half of milk | 1.5 | cup | milk
        2 cups and a half flour | 2.5 | cup | flour
        3 cucharadas y media de aceite | 3.5 | tbsp | aceite
        1 kilo y medio de tomates | 1.5 | kg | tomates
        1 litro y medio de caldo | 1.5 | l | caldo
        1 cucharadita y media de sal | 1.5 | tsp | sal
        2 colheres de sopa e meia de azeite | 2.5 | tbsp | azeite
        1 quilo e meio de batatas | 1.5 | kg | batatas
        1 litro e meio de leite | 1.5 | l | leite
        1 cucchiaio e mezzo di zucchero | 1.5 | tbsp | zucchero
        2 tazze e mezza di farina | 2.5 | cup | farina
        1 litro e mezzo di brodo | 1.5 | l | brodo
        2 cuillères à soupe et demie de sucre | 2.5 | tbsp | sucre
        1 kilo et demi de pommes de terre | 1.5 | kg | pommes de terre
        2 kopjes en een half bloem | 2.5 | cup | bloem
        1 liter en een half melk | 1.5 | l | melk
        1 kilo i pół ziemniaków | 1.5 | kg | ziemniaków
        2 łyżki i pół cukru | 2.5 | tbsp | cukru
        1 łyżeczka i pół soli | 1.5 | tsp | soli
        une tasse et demie de riz | 1.5 | cup | riz
        una taza y media de arroz | 1.5 | cup | arroz
        un kilo e mezzo di pomodori | 1.5 | kg | pomodori
        1 l 500 de lait | 1.5 | l | lait
        1/2 TL Zimt | 0.5 | tsp | Zimt
        3/4 l Brühe | 0.75 | l | Brühe
        1/3 cup oats | 0.333 | cup | oats
        2/3 cup rice | 0.667 | cup | rice
        3/8 l Milch | 0.375 | l | Milch
        5/8 cup water | 0.625 | cup | water
        7/8 cup flour | 0.875 | cup | flour
        1 7/8 cups flour | 1.875 | cup | flour
        1/6 l Sahne | 0.167 | l | Sahne
        2 Eßl. Öl | 2 | tbsp | Öl
        3 Pfd. Mehl | 1500 | g | Mehl
        1/2 Pfd. Butter | 250 | g | Butter
        1 pond aardappelen | 500 | g | aardappelen
        un etto di burro | 100 | g | burro
        100 gZucker | 100 | g | Zucker
        2 cuill. à café de sel | 2 | tsp | sel
        1 łyż. masła | 1 | tbsp | masła
        le jus de 2 oranges | 2 | - | oranges
        le zeste d’un citron | 1 | - | citron
        il succo di 1 limone | 1 | - | limone
        el zumo de 2 limones | 2 | - | limones
        den Saft von 1 Zitrone | 1 | - | Zitrone
        o sumo de 1 limão | 1 | - | limão
        """

    /// Text | Sekunden, bei mehreren Timern mit Komma, „-“ = keiner
    static let zeiten = """
        Lessare 8/10 minuti | 480
        5/10 min | 300
        2/3 minuti | 120
        1/2 minuto | 30
        3/4 minutes de cuisson | 180
        cocer 4/5 minutos | 240
        10/12 minuti | 600
        20/25 min | 1200
        1/2 heure | 1800
        3/4 Stunde | 2700
        2/3 Stunde | 2400
        2 1/2 Minuten | 150
        1/2 Min. | 30
        ½ minute | 30
        three-quarters of an hour | 2700
        three quarters of an hour | 2700
        un’ora e tre quarti | 6300
        une heure un quart | 4500
        une heure et quart | 4500
        une heure trois quarts | 6300
        1 Stunde 30 | 5400
        1 heure 30 | 5400
        1 hora 15 | 4500
        3 Minuten 30 Sekunden | 210
        2 minutes 30 seconds | 150
        1 minuto e 30 secondi | 90
        hora y media | 5400
        ora e mezza | 5400
        una hora y cuarto | 4500
        20' | 1200
        eine knappe Stunde | 3600
        eine gute Stunde | 3600
        eine gute halbe Stunde | 1800
        przez godzinę | 3600
        gotować godzinę | 3600
        5/7 minuten koken | 300
        10 Minuten, dann 5 Minuten | 600,300
        6/8 ore in frigo | 21600
        1 hour 5 minutes | 3900
        an hour and three quarters | 6300
        """

    /// Keine Zutaten: nie umrechnen, nie einkaufen.
    static let keineZutat = """
        180 °C 60 Min.
        350°F 25 min
        Gasstufe 4
        45 Min. bei 180 °C
        200 Grad Umluft
        Umluft 160 °C
        180° Ober-/Unterhitze
        Ofen 180 °C
        Gas Mark 6
        gas mark 4
        thermostat 6
        Th. 7
        Stufe 3
        375 F for 40 minutes
        400 F
        180 graden
        180 stopni
        180 gradi per 40 minuti
        180 grados 30 min
        180 graus
        40 Minuten backen
        25 min
        1 Stunde
        1 1/2 Stunden
        30 minuti a 200 °C
        bei 175 °C 50 Minuten backen
        180 C fan
        gas 5
        170–180 °C
        ca. 180 °C
        """

    /// Zutaten, die Grad oder Minuten nur im Namen tragen oder ähnlich klingen: bleiben Zutaten.
    static let dochZutat = """
        1 Packung 10-Minuten-Reis
        200 ml Wasser (40 °C)
        2 C sugar
        250 ml lauwarmes Wasser, 37 °C
        500 g Minutensteaks
        1 Stange Lauch
        2 Gasthof-Brötchen
        250 g Grade-A-Butter
        """

    static let nieSicher = """
        l EL Senf
        l TL Salz
        I EL Öl
        O EL Mehl
        2 tazas y tres de harina
        1 kg e qualcosa 5 di patate
        9/8 Tomaten
        4/5 cucchiai di olio
        5/6 Tomaten
        6/8 pomodorini
        8/10 olive nere
        5/6 cucharadas de aceite
        4/5 pommes de terre
        3/5 Kartoffeln
        3/2 l Milch
        """

    static let getrennt = """
        200 g Mehl | 300 g Mehl, für Allergiker glutenfrei
        200 g Mehl | 300 g Mehl (bei Zöliakie glutenfrei)
        200 ml Milch | 200 ml Milch, nach Wunsch laktosefrei
        100 g Butter | 100 g Butter oder vegan
        200 g flour | 300 g flour, for coeliacs gluten-free
        200 ml milk | 200 ml milk, optionally lactose-free
        200 g de farine | 300 g de farine, pour cœliaques sans gluten
        200 g de harina | 300 g de harina, para celíacos sin gluten
        200 g di farina | 300 g di farina, per celiaci senza glutine
        200 g de farinha | 300 g de farinha, para celíacos sem glúten
        200 g bloem | 300 g bloem, voor coeliakie glutenvrij
        200 g mąki | 300 g mąki, dla alergików bezglutenowej
        200 g Schokolade | 200 g Schokolade, zum Backen ohne Nüsse
        """

    static func rows(_ text: String) -> [String] { ZeilenTests.rows(text) }

    static func falschGelesen(_ list: String) -> [String] {
        rows(list).filter { row in
            let part = row.components(separatedBy: " | ")
            let line = IngredientParser.parse(part[0])
            let bounds = part[1].split(separator: "-").compactMap { Double($0) }
            func same(_ a: Double?, _ b: Double?) -> Bool { a == nil ? b == nil : b.map { abs($0 - a!) < 0.001 } ?? false }
            return !(same(line.quantity, bounds.last) && same(line.lower, bounds.count == 2 ? bounds.first : nil)
                && (line.unit?.rawValue ?? "-") == part[2] && line.name == part[3] && line.confident)
        }
    }

    static func falscheZeiten() -> [String] {
        rows(zeiten).filter { row in
            let part = row.components(separatedBy: " | ")
            return StepTimes.find(in: part[0]).map { "\($0.seconds)" }.joined(separator: ",") != (part[1] == "-" ? "" : part[1])
        }
    }

    static func zusammengezaehlt() -> [String] {
        rows(getrennt).filter { row in
            ShoppingMerger.merge(row.components(separatedBy: " | ").map { .init(line: IngredientParser.parse($0), recipe: $0) }).count != 2
        }
    }

    /// Zeilen mit Temperatur oder Zeit, die ein Rezept als Zutat behielte.
    static func alsZutat() -> [String] {
        rows(keineZutat).filter { row in
            let line = IngredientParser.parse(row)
            return line.quantity != nil || !RecipeReader.parseText("Kuchen\n200 g Mehl\n2 Eier\n" + row).ingredients.filter { $0 == row }.isEmpty
        }
    }

    func testLinesOfTheReviewer() { XCTAssertEqual(Self.falschGelesen(Self.pruefer), []) }
    func testOwnLines() { XCTAssertEqual(Self.falschGelesen(Self.eigene), []) }
    func testTimes() { XCTAssertEqual(Self.falscheZeiten(), []) }
    func testNeverSure() { XCTAssertEqual(Self.rows(Self.nieSicher).filter { IngredientParser.parse($0).confident }, []) }
    func testAllergyWordsAlwaysSeparate() { XCTAssertEqual(Self.zusammengezaehlt(), []) }
    func testTemperatureIsNoIngredient() { XCTAssertEqual(Self.alsZutat(), []) }

    /// Doppelt so viele Personen: genau das Doppelte, nichts bleibt im Namen hängen.
    func testHalvesDouble() {
        for row in Self.rows(Self.pruefer + "\n" + Self.eigene) {
            let part = row.components(separatedBy: " | ")
            XCTAssertEqual(IngredientParser.parse(part[0]).scaled(by: 2).quantity ?? 0, (Double(part[1]) ?? 0) * 2, accuracy: 0.002, row)
        }
        XCTAssertFalse(IngredientParser.parse("1 vaso y medio de agua").confident)
        XCTAssertFalse(IngredientParser.parse("500 g Tomaten und eine halbe Zwiebel").confident)
        XCTAssertTrue(IngredientParser.parse("200 ml half and half").confident)
    }

    func testYieldWithWordsDecides() {
        let cases: [([String], Int?)] = [
            (["1", "1 Springform"], nil), (["12", "12 Muffins"], nil), (["1", "1 loaf"], nil), (["1 Kuchen", "12"], nil), (["4", "4 Portionen"], 4),
            (["4 Portionen", "4"], 4), (["8", "8 personnes"], 8), (["24 cookies", "6 servings"], 6), (["6"], 6)
        ]
        for (yield, servings) in cases {
            let d = RecipeReader.draft(from: ["name": "Kuchen", "recipeYield": yield, "recipeIngredient": ["200 g Mehl"]])
            XCTAssertEqual(d.servingsKnown ? d.servings : nil, servings, "\(yield)")
            if servings == nil { XCTAssertEqual(d.yieldText?.contains(where: \.isLetter), true, "\(yield)") }
        }
    }

    func testYieldWithNumberWord() {
        for line in ["Für eine Springform (26 cm)", "Für ein Blech", "Pour un moule de 26 cm", "Per una tortiera"] { XCTAssertTrue(RecipeReader.isYield(line), line) }
        for line in ["Für die Soße", "Für 1 Stunde kalt stellen", "per un’ora", "Für den Teig"] { XCTAssertFalse(RecipeReader.isYield(line), line) }
    }

    func testAllergyNoteIsNoIngredient() {
        for line in ["Allergiehinweis: enthält Nüsse und Ei", "Contains: gluten, egg, milk", "Kann Spuren von Nüssen enthalten", "Allergènes : gluten, œufs", "Alérgenos: gluten"] {
            let parsed = IngredientParser.parse(line)
            XCTAssertFalse(parsed.isFood, line)
            XCTAssertEqual(parsed.name, line)
            XCTAssertNil(ReviewQuestion.make(for: parsed), line)
        }
    }

    func testFewerNeedlessQuestions() {
        let can = IngredientParser.parse("1 Dose passierte Tomaten 400 g")
        XCTAssertEqual(can.size, PackSize(value: 400, unit: .g))
        XCTAssertEqual(can.name, "passierte Tomaten")
        XCTAssertFalse(IngredientParser.parse("2 Dosen Tomaten 400 g").confident)
        for line in ["2 Dosen Kichererbsen à 240 g Abtropfgewicht", "Farina 00 250 g", "evtl. 1 EL Honig"] { XCTAssertTrue(IngredientParser.parse(line).confident, line) }
        XCTAssertEqual(IngredientFormat.full(IngredientParser.parse("evtl. 1 EL Honig").scaled(by: 2)), "evtl. 2 EL Honig")
        XCTAssertEqual(IngredientFormat.full(IngredientParser.parse("1 Msp. Zimt")), "1 Msp. Zimt")
    }

    func testFlouryPotatoesAreVegetables() {
        for name in ["Kartoffeln, mehligkochend", "mehligkochende Kartoffeln", "floury potatoes"] { XCTAssertEqual(Aisle.classify(name), .produce, name) }
        XCTAssertEqual(Aisle.classify("Mehl"), .pantry)
    }

    func testRealIngredientsStay() {
        XCTAssertEqual(Self.rows(Self.dochZutat).filter { row in
            IngredientParser.isHeatOrTime(row) || !RecipeReader.parseText("Kuchen\n200 g Mehl\n" + row).ingredients.contains(row)
        }, [])
    }
}

/// Einheiten und Mehrzahl folgen dem Rezept, nicht der App: Jeder Test läuft mit jeder App-Sprache.
final class RezeptSpracheTests: XCTestCase {
    /// Ein kleines Rezept je Sprache und dieselben Zeilen für doppelt so viele Personen.
    static let rezepte: [String: [String: String]] = [
        "de": ["1 EL Honig": "2 EL Honig", "1 TL Salz": "2 TL Salz", "1 Tasse Mehl": "2 Tassen Mehl", "1 Dose Tomaten (400 g)": "2 Dosen Tomaten (je 400 g)",
               "1 Zwiebel": "2 Zwiebeln", "1 Zehe Knoblauch": "2 Zehen Knoblauch", "200 g Mehl": "400 g Mehl"],
        "en": ["1 tbsp honey": "2 tbsp honey", "1 tsp salt": "2 tsp salt", "1 can tomatoes (400 g)": "2 cans tomatoes (400 g each)", "1 onion": "2 onions",
               "1 clove garlic": "2 cloves garlic"],
        "fr": ["1 cuillère à soupe de miel": "2 c. à s. miel", "1 tasse de farine": "2 tasses farine", "1 gousse d’ail": "2 gousses ail", "1 oignon": "2 oignons"],
        "es": ["1 cucharada de miel": "2 cdas miel", "1 taza de harina": "2 tazas harina", "1 diente de ajo": "2 dientes ajo", "1 cebolla": "2 cebollas"],
        "it": ["1 cucchiaio di miele": "2 cucchiai miele", "1 tazza di farina": "2 tazze farina", "1 spicchio di aglio": "2 spicchi aglio", "1 cipolla": "2 cipolle"],
        "pt": ["1 colher de sopa de mel": "2 c. sopa mel", "1 lata de feijão": "2 latas feijão", "1 dente de alho": "2 dentes alho", "1 cebola": "2 cebolas"],
        "nl": ["1 eetlepel honing": "2 el honing", "1 kopje bloem": "2 kopjes bloem", "1 teentje knoflook": "2 teentjes knoflook", "1 ui": "2 uien"],
        "pl": ["1 łyżka miodu": "2 łyżki miodu", "1 szklanka mąki": "2 szklanki mąki", "1 ząbek czosnku": "2 ząbki czosnku", "1 cebula": "2 cebule"]
    ]

    private func inEveryAppLanguage(_ check: (String) throws -> Void) rethrows {
        let before = UserDefaults.standard.string(forKey: AppLanguage.key)
        defer { UserDefaults.standard.set(before, forKey: AppLanguage.key) }
        for app in AppLanguage.codes {
            UserDefaults.standard.set(app, forKey: AppLanguage.key)
            try check(app)
        }
    }

    func testRecipeKeepsItsLanguage() {
        inEveryAppLanguage { app in
            for (language, lines) in Self.rezepte {
                let texts = lines.keys.sorted()
                for (text, line) in zip(texts, IngredientParser.parseAll(texts)) {
                    XCTAssertEqual(line.language, language, "\(app): \(text)")
                    XCTAssertEqual(IngredientFormat.full(line.scaled(by: 2)), lines[text] ?? "", app)
                }
            }
        }
    }

    /// Auch eine einzelne Zeile („evtl. 1 EL Honig“) bleibt in ihrer Sprache.
    func testSingleLineKeepsItsLanguage() {
        inEveryAppLanguage { app in
            XCTAssertEqual(IngredientFormat.full(IngredientParser.parse("evtl. 1 EL Honig").scaled(by: 2)), "evtl. 2 EL Honig", app)
            XCTAssertEqual(IngredientFormat.full(IngredientParser.parse("1 tbsp honey").scaled(by: 2)), "2 tbsp honey", app)
        }
    }

    func testConvertedUnitsKeepTheLanguage() {
        inEveryAppLanguage { app in
            let milk = IngredientParser.parseAll(["500 ml Milch", "1 EL Zucker"])[0]
            XCTAssertTrue(IngredientFormat.full(UnitSystem.convert(milk, to: .us)).contains("Tassen Milch"), app)
        }
    }

    func testShoppingListAndQuestionKeepTheLanguage() {
        inEveryAppLanguage { app in
            let lines = ShoppingMerger.merge(["1 EL Honig", "2 EL Honig"].map { .init(line: IngredientParser.parse($0), recipe: $0) })
            XCTAssertEqual(lines.map(ShoppingMerger.formatted), ["3 EL Honig"], app)
            let options = ReviewQuestion.make(for: IngredientParser.parse("2 Dosen Tomaten"))?.options.map(\.replacement) ?? []
            XCTAssertEqual(options.first, "2 Dosen Tomaten (je 400 g)", app)
        }
    }

    /// Ohne Hinweis im Text gilt die Sprache der App.
    func testNoHintFollowsTheApp() {
        XCTAssertNil(IngredientParser.parse("200 g Tofu").language)
    }
}

/// Gespeicherte Rezepte nach der Nachprüfung vom 28.12.
@MainActor
final class NachpruefungSpeicherTests: XCTestCase {
    private func recipe(_ ingredients: [String], servings: Int = 2, origin: String = "web") -> SavedRecipe {
        var d = RecipeDraft()
        d.title = "Kuchen"
        d.origin = origin
        d.servings = servings
        d.ingredients = ingredients
        return SavedRecipe(draft: d)
    }

    func testHeatAndAllergyAreNeverBoughtOrScaled() {
        let cake = recipe(["200 g Mehl", "180 °C 60 Min.", "Gasstufe 4", "Allergiehinweis: enthält Nüsse und Ei"])
        let entry = PlanEntry(day: .now, meal: .dinner, recipeID: cake.id, servings: 4)
        XCTAssertEqual(ShoppingBuilder.lines(entries: [entry], recipes: [cake], staples: []).map(\.name), ["Mehl"])
        let text = RecipeText.text(cake, servings: 4, units: .metric)
        XCTAssertTrue(text.contains("400 g Mehl"))
        XCTAssertTrue(text.contains("180 °C 60 Min."))
        XCTAssertTrue(text.contains("Gasstufe 4"))
        XCTAssertEqual(cake.zutaten.count, cake.parsedIngredients.count)
    }

    /// Rezepte von früher haben das Feld nicht: Hinweis statt stiller Annahme, bis einmal gesichert wurde.
    func testOldGuessedServingsAreMentioned() {
        let old = recipe(["200 g Mehl"])
        XCTAssertFalse(old.servingsMaybeGuessed)
        old.servingsChecked = false
        XCTAssertTrue(old.servingsMaybeGuessed)
        XCTAssertEqual(old.servings, 2)
        old.apply(old.draft)
        XCTAssertFalse(old.servingsMaybeGuessed)
        for other in [recipe([], servings: 4), recipe([], origin: "manual")] {
            other.servingsChecked = false
            XCTAssertFalse(other.servingsMaybeGuessed)
        }
    }

    func testBackupFileIsRemoved() throws {
        let url = try RecipeBackup.file([recipe(["200 g Mehl"])])
        XCTAssertTrue(FileManager.default.fileExists(atPath: url.path))
        RecipeBackup.removeFiles()
        XCTAssertFalse(FileManager.default.fileExists(atPath: url.path))
    }

    /// Der Satz unter „Alle Rezepte sichern“ sagt in jeder Sprache, was fehlt.
    func testBackupSentenceNamesWhatIsMissing() throws {
        let photo = ["de": "Fotos", "en": "photos", "fr": "photos", "es": "fotos", "it": "foto", "pt": "fotos", "nl": "foto’s", "pl": "zdjęć"]
        for language in AppLanguage.codes {
            let path = try XCTUnwrap(Bundle.main.path(forResource: language, ofType: "lproj"))
            let text = try XCTUnwrap(Bundle(path: path)).localizedString(forKey: "profile.export.sub", value: nil, table: nil)
            XCTAssertTrue(text.contains(photo[language] ?? "?"), language)
        }
    }
}
