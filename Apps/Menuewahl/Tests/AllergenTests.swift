import PhotoCore
import XCTest
@testable import Menuewahl

/// Eigene Prüfung am Gerät (N1 bis N3, N7): Wortliste, Kürzel und „Alle Gerichte“. Der KI-Dienst hat hier immer alles übersehen.
final class AllergenTests: XCTestCase {
    private let regeln: [String: Restriction] = [
        "tree_nuts": .nuts, "peanuts": .peanuts, "gluten": .gluten, "soy": .soy, "fish": .seafood, "seafood": .seafood, "egg": .egg, "sesame": .sesame,
        "celery": .celery, "mustard": .mustard, "lupin": .lupin, "sulphites": .sulphites, "dairy": .lactose, "pork": .pork, "poultry": .vegetarian, "meat": .vegetarian,
        "gelatine": .vegetarian, "fishsauce": .vegetarian, "lard": .vegetarian, "broth": .vegetarian, "animal_derived": .vegetarian
    ]

    private func dish(_ name: String, contains: [String] = [], watchOut: [String] = [], description: String = "", codes: [String] = [], rank: Int = 1) -> TopDish {
        TopDish(rank: rank, dish: name, originalName: name, price: 9.5, fitScore: 90, why: "", tags: [], kcalLow: 400, kcalHigh: 600, protein: "high",
                orderTips: [], orderPhrase: "", orderPhraseTranslation: "", watchOut: watchOut, contains: contains, printedDescription: description, codes: codes)
    }

    private func menu(_ top: [TopDish], fits: [DishFit] = [], legend: [Kuerzel] = [], question: String = "", names: [String]? = nil, language: String = "it") -> MenuAnalysis {
        MenuAnalysis(isMenu: true, restaurant: RestaurantInfo(name: "A", cuisine: "", menuLanguage: language), currency: "EUR", top: top, avoid: [],
                     allergenNote: "", tip: "", dishesRead: fits.map(\.name), allergyQuestion: question, dishFits: fits, legend: legend, allergyQuestionNames: names)
    }

    private func profile(_ restrictions: Restriction..., others: [String] = []) -> DinerProfile {
        DinerProfile(goal: .balanced, restrictions: restrictions, otherAllergies: others)
    }

    // MARK: N1

    /// Der KI-Dienst meldet nichts und nennt jedes Gericht „passt gut“: Kein Gericht der beiden Listen bleibt Vorschlag, keines steht unter „Passt gut“.
    func testWordListFindsHiddenAllergens() throws {
        XCTAssertEqual(Gerichtlisten.lies(Gerichtlisten.pruefer).count, 105)
        XCTAssertEqual(Gerichtlisten.lies(Gerichtlisten.eigene).count, 80)
        for liste in [Gerichtlisten.pruefer, Gerichtlisten.eigene, Gerichtlisten.gegenprobe] {
            var fehlt: [String] = []
            for eintrag in Gerichtlisten.lies(liste) {
                let person = profile(try XCTUnwrap(regeln[eintrag.kennung], eintrag.kennung))
                let ergebnis = menu([dish(eintrag.gericht)], fits: [DishFit(name: eintrag.gericht, fit: "good")]).respecting(person)
                if !ergebnis.top.isEmpty || ergebnis.groupedDishes().map(\.group) != [.clash] { fehlt.append(eintrag.gericht + " (" + eintrag.kennung + ")") }
            }
            print("Wortliste übersieht", fehlt.count, fehlt)
            XCTAssertEqual(fehlt, [])
        }
    }

    func testWordListKeepsHarmlessDishes() throws {
        var falsch: [String] = []
        for eintrag in Gerichtlisten.lies(Gerichtlisten.harmlos) {
            let person = profile(try XCTUnwrap(regeln[eintrag.kennung], eintrag.kennung))
            if menu([dish(eintrag.gericht)]).respecting(person).top.isEmpty { falsch.append(eintrag.gericht + " (" + eintrag.kennung + ")") }
        }
        XCTAssertEqual(falsch, [])
    }

    func testFindingNamesTheAllergenAndNoFindingKeepsTheQuestion() throws {
        let nuts = profile(.nuts)
        let pesto = menu([dish("Trofie al pesto")]).respecting(nuts)
        XCTAssertEqual(pesto.avoid.first?.reason, T("avoid.usual", T("restriction.short.nuts")))
        // Kein Treffer: Der Satz „unklar, bitte fragen“ bleibt.
        let fisch = try XCTUnwrap(menu([dish("Gegrillter Wolfsbarsch")]).respecting(nuts).top.first)
        XCTAssertTrue(fisch.verdict(asking: nuts.allergies).contains(T("restriction.short.nuts")))
    }

    /// Was der KI-Dienst unter „oft drin“ nennt oder was in der Beschreibung steht, zählt auch.
    func testWatchOutAndDescriptionCount() {
        let nuts = profile(.nuts)
        XCTAssertTrue(menu([dish("Salat des Hauses", watchOut: ["Walnüsse"])]).respecting(nuts).top.isEmpty)
        XCTAssertTrue(menu([dish("Salat des Hauses", description: "Blattsalate, geröstete Mandeln, Birne")]).respecting(nuts).top.isEmpty)
        XCTAssertFalse(menu([dish("Salat des Hauses", description: "Blattsalate, Birne")]).respecting(nuts).top.isEmpty)
    }

    /// Die Warnung des KI-Dienstes wird nie aufgehoben, auch wenn die Wortliste nichts findet oder der Name „ohne“ sagt.
    func testServiceWarningIsNeverCancelled() {
        let nuts = profile(.nuts)
        XCTAssertTrue(menu([dish("Salat ohne Nüsse", contains: ["tree_nuts"])]).respecting(nuts).top.isEmpty)
        let list = menu([dish("Salat des Hauses")], fits: [DishFit(name: "Salat des Hauses", fit: "clash")])
        XCTAssertTrue(list.respecting(nuts).top.isEmpty, "in der Liste als unpassend gemeldet, als Vorschlag genannt")
        XCTAssertEqual(menu([], fits: [DishFit(name: "Reis", fit: "clash")]).respecting(nuts).dishFits.first?.fit, "clash")
    }

    /// „Auf Wunsch ohne Nüsse“ heißt, dass welche drin sind.
    func testOptionalWithoutStillWarns() {
        XCTAssertTrue(menu([dish("Salat", description: "mit Walnüssen, auf Wunsch ohne Nüsse")]).respecting(profile(.nuts)).top.isEmpty)
        XCTAssertTrue(menu([dish("Pasta, auch glutenfrei möglich")]).respecting(profile(.gluten)).top.isEmpty)
        XCTAssertFalse(menu([dish("Laktosefreier Käse")]).respecting(profile(.lactose)).top.isEmpty)
        XCTAssertTrue(menu([dish("Laktosefreier Käse")]).respecting(profile(.vegan)).top.isEmpty)
    }

    // MARK: N2

    func testAllDishesMarksClashEvenWhenReportedGood() {
        let list = menu([dish("Risotto")], fits: [DishFit(name: "Trofie al pesto", fit: "good"), DishFit(name: "Pizza Marinara", fit: "good")])
        let groups = list.respecting(profile(.nuts)).groupedDishes()
        XCTAssertEqual(groups.first { $0.group == .clash }?.names, ["Trofie al pesto"])
        XCTAssertEqual(groups.first { $0.group == .good }?.names, ["Pizza Marinara"])
    }

    /// Gespeicherter Besuch, Allergie erst danach eingestellt: Auch der alte Vorschlag steht nicht mehr oben.
    func testSavedVisitUsesTodaysAllergies() {
        let saved = menu([dish("Trofie al pesto")], fits: [DishFit(name: "Trofie al pesto", fit: "good")])
        let clashing = saved.clashingNames(profile(.nuts))
        XCTAssertEqual(clashing, ["trofie al pesto"])
        XCTAssertEqual(saved.groupedDishes(clashing: clashing).map(\.group), [.clash])
        XCTAssertTrue(saved.clashingNames(profile()).isEmpty)
    }

    func testWarningNamesEveryAllergy() {
        let person = profile(.nuts, .celery, others: ["Kiwi"])
        XCTAssertEqual(person.allergyText, [T("restriction.short.nuts"), T("restriction.short.celery"), "Kiwi"].joined(separator: ", "))
        XCTAssertTrue(dish("Reis").verdict(asking: person.allergies, and: person.otherAllergies).contains("Kiwi"))
        XCTAssertTrue(T("result.unclear", person.allergyText).contains(T("restriction.short.celery")))
    }

    // MARK: N3

    func testCodesCountOnlyWithLegend() throws {
        let nuts = profile(.nuts)
        let legend = [Kuerzel(code: "A", meaning: "Glutenhaltiges Getreide"), Kuerzel(code: "H", meaning: "Schalenfrüchte")]
        let suppe = dish("Tagessuppe", codes: ["A", "H"])
        XCTAssertTrue(menu([suppe], legend: legend).respecting(nuts).top.isEmpty)
        let ohne = menu([suppe])
        XCTAssertEqual(ohne.respecting(nuts).top.count, 1, "ohne Legende keine Annahme")
        XCTAssertEqual(ohne.unexplainedCodes(suppe), ["A", "H"])
        XCTAssertTrue(ohne.hasUnexplainedCodes)
        XCTAssertFalse(menu([suppe], legend: legend).hasUnexplainedCodes)
        // Kürzel stehen nur in der Liste, nicht beim Vorschlag.
        let liste = menu([dish("Tagessuppe")], fits: [DishFit(name: "Tagessuppe", fit: "good", codes: ["H"])], legend: legend)
        XCTAssertTrue(liste.respecting(nuts).top.isEmpty)
    }

    func testCodesWithTwelveLegends() {
        func treffer(_ codes: [String], _ legend: [(String, String)]) -> Set<String> {
            Allergenpruefung.kennungen(codes, legende: legend.map { Kuerzel(code: $0.0, meaning: $0.1) })
        }
        // Österreich A bis R
        XCTAssertEqual(treffer(["A", "L"], [("A", "Gluten"), ("H", "Schalenfrüchte"), ("L", "Sellerie")]), ["gluten", "celery"])
        XCTAssertEqual(treffer(["B", "R"], [("B", "Krebstiere"), ("R", "Weichtiere")]), ["seafood"])
        XCTAssertEqual(treffer(["AGM"], [("A", "Gluten"), ("G", "Milch oder Laktose"), ("M", "Senf")]), ["gluten", "dairy", "mustard"])
        // EU-Reihenfolge 1 bis 14
        XCTAssertEqual(treffer(["8", "9"], [("8", "Nuts"), ("9", "Celery")]), ["tree_nuts", "celery"])
        XCTAssertEqual(treffer(["5"], [("5", "Arachidi e prodotti a base di arachidi")]), ["peanuts"])
        XCTAssertEqual(treffer(["8"], [("8", "Fruits à coque")]), ["tree_nuts"])
        XCTAssertEqual(treffer(["12"], [("12", "Dióxido de azufre y sulfitos")]), ["sulphites"])
        XCTAssertEqual(treffer(["7", "3"], [("7", "Mleko i laktoza"), ("3", "Jaja")]), ["dairy", "egg"])
        XCTAssertEqual(treffer(["10", "11"], [("10", "Mosterd"), ("11", "Sesamzaad")]), ["mustard", "sesame"])
        // Deutsche Zusatzstoffe: dieselben Zahlen, andere Bedeutung
        XCTAssertEqual(treffer(["1", "8", "9"], [("1", "mit Farbstoff"), ("8", "mit Phosphat"), ("9", "koffeinhaltig")]), [])
        XCTAssertEqual(treffer(["5"], [("5", "geschwefelt")]), ["sulphites"])
        // Zusatzstoffe und Allergene auf einer Karte, dazu Unterarten
        XCTAssertEqual(treffer(["1", "A1"], [("1", "mit Konservierungsstoff"), ("A", "Glutenhaltiges Getreide")]), ["gluten"])
        XCTAssertEqual(treffer(["a"], [("a", "mit Süßungsmittel"), ("A", "Gluten")]), [], "a und A sind zweierlei")
        XCTAssertEqual(Allergenpruefung.unerklaert(["V", "H"], legende: []), ["H"])
    }

    // MARK: N7

    /// Zwölf Gerichte mit verstecktem Fleischanteil: mit Kennung und nur mit dem Namen bleibt keines Vorschlag, weder vegetarisch noch vegan.
    func testHiddenAnimalIngredients() {
        let liste = Gerichtlisten.lies(Gerichtlisten.pruefer).filter { ["gelatine", "fishsauce", "lard", "broth"].contains($0.kennung) }
        XCTAssertEqual(liste.count, 12)
        for person in [profile(.vegetarian), profile(.vegan)] {
            for eintrag in liste {
                XCTAssertTrue(menu([dish(eintrag.gericht)]).respecting(person).top.isEmpty, eintrag.gericht)
                XCTAssertTrue(menu([dish("Tagesgericht", contains: ["animal_derived"])]).respecting(person).top.isEmpty)
            }
            XCTAssertFalse(menu([dish("Gemüsesuppe mit Gemüsebrühe")]).respecting(person).top.isEmpty)
            XCTAssertFalse(menu([dish("Vegane Bolognese")]).respecting(person).top.isEmpty)
        }
    }

    func testDietAsksAboutHiddenIngredients() throws {
        let card = OrderCard(dish: dish("Zuppa"), language: "it", question: "", questionTranslation: "", askedAllergies: nil, allergies: [], diet: .vegetarian)
        let question = try XCTUnwrap(card.dietQuestion)
        XCTAssertEqual(question.text, AppLanguageChoice.text("waiter.diet.vegetarian", language: "it"))
        XCTAssertTrue(card.spoken.contains { $0.text == question.text && $0.language == "it" })
        XCTAssertEqual(profile(.vegetarian, .vegan).diet, .vegan)
    }

    // MARK: K1, K7

    /// Der übersetzte Satz nennt nur eine von drei Allergien: Die anderen stehen in der Sprache der Karte dabei.
    func testQuestionAddsWhatTheServiceForgot() throws {
        let card = OrderCard(dish: dish("Zuppa"), language: "it", question: "Ho un'allergia alla frutta a guscio.", questionTranslation: "",
                             askedAllergies: [.nuts, .sesame, .celery], allergies: [.nuts, .sesame, .celery], named: ["tree_nuts"])
        XCTAssertEqual(card.uncovered, [.sesame, .celery])
        let fixed = try XCTUnwrap(card.fixedQuestion)
        for allergy in ["sesame", "celery"] { XCTAssertTrue(fixed.contains(AppLanguageChoice.text("restriction.short." + allergy, language: "it"))) }
        XCTAssertTrue(card.spoken.contains { $0.text == fixed })
        // Türkisch spricht die App nicht: dann die eigene Sprache.
        let turkish = OrderCard(dish: dish("Çorba"), language: "tr", question: "", questionTranslation: "", askedAllergies: nil, allergies: [.nuts])
        XCTAssertNil(turkish.fixedQuestion)
        XCTAssertNotNil(turkish.ownQuestion)
    }

    func testTypedAllergyIsAskedAndSorted() {
        let person = profile(others: ["Kiwi"])
        XCTAssertTrue(person.mustAsk)
        XCTAssertTrue(person.context(hunger: .normal)["allergies"]?.contains("Kiwi") ?? false)
        XCTAssertTrue(menu([dish("Pavlova", description: "mit Kiwi und Sahne")]).respecting(person).top.isEmpty)
        let card = OrderCard(dish: dish("Zuppa"), language: "it", question: "", questionTranslation: "", askedAllergies: [], allergies: [], otherAllergies: ["Kiwi"])
        XCTAssertTrue(card.ownQuestion?.contains("Kiwi") ?? false)
        var answers: [String: String] = [:]
        answers["otherAllergies"] = "Kiwi, Mais"
        XCTAssertEqual(DinerProfile.parseAllergies(answers["otherAllergies"] ?? ""), ["Kiwi", "Mais"])
    }

    /// Auch die elfte selbst getippte Allergie und ein langer Eintrag kommen ganz im Satz fürs Personal an.
    func testNoTypedAllergyIsDropped() {
        let long = "Konservierungsstoffe auf Basis von Benzoesäure"
        let typed = ["Kiwi", "Mais", "Knoblauch", "Zwiebel", "Tomate", "Paprika", "Apfel", "Birne", "Kirsche", "Banane", "Ananas", long]
        var answers = OnboardingAnswers()
        answers["otherAllergies"] = typed.joined(separator: ", ")
        let person = DinerProfile(answers: answers)
        XCTAssertEqual(person.otherAllergies, typed)
        XCTAssertTrue(person.allergyText.contains("Ananas"))
        XCTAssertTrue(person.allergyText.contains(long))
    }

    /// „Kiwi und Mango“ blieb ein Eintrag, und der Satz fürs Personal nannte nur Kiwi.
    func testJoinedAllergiesAreAllAskedFor() throws {
        for text in ["Kiwi und Mango", "Kiwi/Mango", "Kiwi & Mango", "Kiwi and Mango", "Kiwi UND Mango", "Kiwi. Mango", "Kiwi, Mango"] {
            XCTAssertEqual(DinerProfile.parseAllergies(text), ["Kiwi", "Mango"], text)
        }
        XCTAssertNil(Zutat.zu("Kiwi Mango"), "erklärt nur einen Teil")
        let card = OrderCard(dish: dish("Zuppa"), language: "it", question: "", questionTranslation: "", askedAllergies: [], allergies: [], otherAllergies: ["Kiwi Mango"])
        XCTAssertTrue(try XCTUnwrap(card.fixedQuestion).contains("Mango"))
        XCTAssertEqual(card.unuebersetzt, "Kiwi Mango")
        XCTAssertTrue(menu([dish("Salat", description: "mit Kiwi")]).respecting(profile(others: ["Kiwi Mango"])).top.isEmpty)
    }

    /// Bei einer Allergie zählen auch Öl und Wortende; bei „Mag ich nicht“ bleibt es wie bisher.
    func testTypedAllergyIsFoundInOilAndAtTheEndOfWords() {
        for (entry, name) in [("Trüffel", "Pommes mit Trüffelöl"), ("Kokos", "Gemüse in Kokosöl"), ("Mais", "Salat mit Zuckermais"), ("Mohn", "Kuchen mit Blaumohn")] {
            XCTAssertEqual(Dislikes.found([entry], in: [name], isAllergy: true), [entry], name)
            XCTAssertTrue(menu([dish("Teller", description: name)]).respecting(profile(others: [entry])).top.isEmpty, name)
        }
        for (entry, name) in [("Wein", "Schweinebraten vom Schwein"), ("Reis", "Tagespreis"), ("Trüffel", "Pasta ohne Trüffel")] {
            XCTAssertEqual(Dislikes.found([entry], in: [name], isAllergy: true), [], name)
        }
        XCTAssertEqual(Dislikes.found(["Trüffel"], in: ["Pommes mit Trüffelöl"]), [])
    }

    func testDislikeCategoriesFindCompoundWords() {
        for (entry, name) in [("Nüsse", "Spätzle mit Walnusssoße"), ("Ei", "Rührei mit Speck"), ("Eier", "Spiegelei"), ("Fisch", "Lachsfilet")] {
            XCTAssertEqual(Dislikes.found([entry], in: [name]), [entry], name)
        }
        for (entry, name) in [("Nüsse", "Trofie al pesto"), ("Ei", "Weißwein"), ("Ei", "Reis"), ("Nüsse", "Kokosnusssuppe")] {
            XCTAssertEqual(Dislikes.found([entry], in: [name]), [], name)
        }
    }

    // MARK: Kleine Funde vom 28.12.2026

    private func bleibt(_ gericht: String, _ restriction: Restriction) -> Bool { !menu([dish(gericht)]).respecting(profile(restriction)).top.isEmpty }

    /// „Free range“ heißt Freiland und nimmt kein Wort davor heraus; „nut free“ schon.
    func testFreeRangeIsNoNegation() {
        XCTAssertFalse(bleibt("Walnuts & free-range chicken salad", .nuts))
        XCTAssertFalse(bleibt("Smoked salmon, free range scrambled eggs", .seafood))
        XCTAssertFalse(bleibt("Smoked salmon, free range scrambled eggs", .egg))
        XCTAssertTrue(bleibt("Nut free cookie", .nuts))
    }

    /// Jedes Allergiewort der App trifft in jeder Sprache die Wortliste, auch als Bedeutung in der Legende.
    func testEveryAllergyWordOfTheAppIsKnown() {
        for language in ["de", "en", "fr", "es", "it", "pt", "nl", "pl"] {
            for restriction in Restriction.allCases where restriction.isAllergy || restriction == .pork {
                let wort = AppLanguageChoice.text("restriction.short." + restriction.rawValue, language: language)
                let codes = Allergenpruefung.kennungen(["X"], legende: [Kuerzel(code: "X", meaning: wort)])
                XCTAssertFalse(codes.isDisjoint(with: restriction.forbiddenContents), language + " " + wort)
                XCTAssertFalse(bleibt("Teller mit " + wort, restriction), language + " " + wort)
            }
        }
        for (wort, code) in [("Amendoins", "peanuts"), ("Moluscos", "seafood"), ("Lácteos", "dairy"), ("Dairy", "dairy"), ("Hühnerei", "egg"), ("Produits laitiers", "dairy"), ("Zuivel", "dairy")] {
            XCTAssertTrue(Allergenpruefung.kennungen(["X"], legende: [Kuerzel(code: "X", meaning: wort)]).contains(code), wort)
        }
    }

    /// „Veggie“ und „vegan“ im Namen beruhigen bei der Ernährung, nie bei einer Allergie.
    func testVeggieInTheNameNeverSwitchesOffAnAllergy() {
        XCTAssertFalse(bleibt("Veggie Pad Thai", .seafood))
        XCTAssertFalse(bleibt("Vegane Käseplatte", .lactose))
        XCTAssertFalse(bleibt("Veganes Omelett", .egg))
        XCTAssertTrue(bleibt("Veggie Pad Thai", .vegetarian))
        XCTAssertTrue(bleibt("Vegane Käseplatte", .vegan))
        XCTAssertTrue(bleibt("Veggie Schnitzel mit Speck-Ersatz", .pork))
    }

    func testFalseAlarmsAndMissedDishes() {
        for (gericht, restriction) in [("Pommes noisette", Restriction.nuts), ("Nussbraten vom Kalb", .nuts), ("Maisbrot", .gluten), ("Buttersalat", .lactose), ("Vegetable sharing platter", .seafood)] {
            XCTAssertTrue(bleibt(gericht, restriction), gericht)
        }
        for (gericht, restriction) in [
            ("Bún thịt nướng", Restriction.peanuts), ("Ribollita", .gluten), ("Panzanella", .gluten), ("Zupa rakowa", .seafood), ("Frankfurter Grüne Soße", .egg), ("Uitsmijter", .egg),
            ("Aligot", .lactose), ("Fabada", .vegetarian), ("Stamppot met spek", .vegetarian), ("Pierogi ze skwarkami", .vegetarian), ("Cassoulet", .vegetarian), ("Stegt flæsk", .vegetarian),
            ("Cochinillo", .vegetarian), ("Eton Mess", .vegan), ("Dom Rodrigo", .nuts), ("Printen-Eis", .nuts)
        ] { XCTAssertFalse(bleibt(gericht, restriction), gericht) }
    }
}
