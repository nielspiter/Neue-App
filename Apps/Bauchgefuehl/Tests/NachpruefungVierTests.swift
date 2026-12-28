import XCTest
@testable import Bauchgefuehl

/// Vierte Nachprüfung vom 28.12.2026 (U7, U8, Rest von U5, K18 bis K21). Angenommen ist überall: Die KI meldet „ok“.
@MainActor
final class NachpruefungVierTests: XCTestCase {
    private func item(_ name: String) -> FoodItem {
        FoodItem(name: name, status: "ok", risk: "none", reason: "Passt gut.", saferOption: "", question: "", ifYes: "ok", ifNo: "ok")
    }

    private func check(_ name: String, _ items: [String], kind: String = "dish", label: String = "") -> FoodCheckAnalysis {
        FoodCheckAnalysis(isFood: true, photoKind: kind, photoQuality: "good", dishName: name, verdict: "ok", verdictReason: "Passt gut.",
                          confidence: "high", labelText: label, items: items.map(item), caffeineMg: 0, containsAlcohol: false,
                          makeItSafe: [], checkYourself: [], goodForYou: [], note: "")
    }

    private func questions(_ analysis: FoodCheckAnalysis) -> [FoodQuestion] { SafetyRules.effectiveItems(analysis).flatMap { SafetyRules.questions($0) } }
    private func ids(_ analysis: FoodCheckAnalysis) -> Set<String> { Set(questions(analysis).compactMap(\.entryID)) }
    /// Zu jeder Frage die Antwort, die am ehesten „Passt“ ergibt.
    private func good(_ analysis: FoodCheckAnalysis) -> SafetyRules.Answers {
        questions(analysis).reduce(into: [:]) { $0[$1.key] = $1.yes <= $1.no }
    }

    // MARK: U7

    /// Salat, Obst und Rohkost mal „to go“, Beutel, Buffet, Theke, Salatbar in acht Sprachen: ohne Antwort nie „Passt“.
    func testShopSaladAndFruitNeverFitWithoutAnAnswer() {
        var count = 0
        for language in FoodListsFour.shop {
            for base in language.bases {
                for way in language.ways {
                    let name = way.replacingOccurrences(of: "%@", with: base)
                    count += 1
                    XCTAssertNotEqual(SafetyRules.baseVerdict(item(name)), .ok, name)
                }
                // Als Gericht mit harmlosen Zutaten, je Grundwort einmal: Die ganze Liste rechnet nur der Vergleich unter Linux.
                let way = language.ways[count % language.ways.count]
                XCTAssertNotEqual(SafetyRules.finalVerdict(check(way.replacingOccurrences(of: "%@", with: base), ["Reis", "Tomaten"])), .ok, "\(way) \(base)")
            }
        }
        XCTAssertGreaterThan(count, 400)
        for name in FoodListsFour.shopNames { XCTAssertNotEqual(SafetyRules.baseVerdict(item(name)), .ok, name) }
        // Auch neben Zutaten, die nichts vom Salat verraten.
        for name in FoodListsFour.shopNames { XCTAssertNotEqual(SafetyRules.finalVerdict(check(name, ["Reis", "Tomaten"])), .ok, name) }
        for plate in FoodListsFour.shopPlates { XCTAssertNotEqual(SafetyRules.finalVerdict(check(plate.name, plate.items)), .ok, plate.name) }
    }

    /// Es kommt die vorhandene Frage oder Rot, nicht nur „Nicht sicher“, und „Nein“ ist Rot.
    func testShopSaladAndFruitAskTheExistingQuestion() {
        let expected = ["Salat to go": "salad", "Salat vom Buffet": "salad", "Salad bar": "salad", "Salade à emporter": "salad", "Ensalada para llevar": "salad", "Insalata dal banco": "salad", "Salat vom Frühstücksbuffet": "salad", "Geschnittener Salat": "salad", "Salat vom Imbiss": "salad", "Salada do bufete": "salad", "Sałatka na wynos": "salad",
                        "Obst to go": "cutfruit", "Obst vom Buffet": "cutfruit", "Rohkost to go": "cutfruit", "Fruta para llevar": "cutfruit", "Fruit van het buffet": "cutfruit", "Obstspieß": "cutfruit", "Melonenbällchen": "cutfruit", "Fruit platter": "cutfruit",
                        "Brochette de fruits": "cutfruit", "Spiedini di frutta": "cutfruit"]
        for (name, id) in expected {
            let dish = check(name, ["Kopfsalat", "Tomaten"])
            guard let question = questions(dish).first(where: { $0.entryID == id }) else { XCTFail("\(name): keine Frage \(id)"); continue }
            XCTAssertEqual(SafetyRules.finalVerdict(dish, answers: [question.key: false]), .avoid, name)
            XCTAssertEqual(SafetyRules.finalVerdict(dish, answers: good(dish)), .ok, "\(name): nach guten Antworten")
        }
        for name in ["Beutelsalat", "Salat aus dem Beutel", "Salade en sachet", "Insalata in busta", "Ensalada de bolsa", "Bagged salad", "Salade uit een zak", "Sałatka z torebki", "Salat aus der Packung", "Rucola aus dem Beutel"] {
            XCTAssertEqual(SafetyRules.finalVerdict(check(name, ["Kopfsalat", "Tomaten"])), .avoid, name)
        }
        // Wo keine Frage dazu passt, bleibt das Wort unbekannt.
        for name in ["Brot vom Buffet", "Obstkuchen vom Buffet", "Joghurt to go"] { XCTAssertNotEqual(SafetyRules.finalVerdict(check(name, [name]), answers: good(check(name, [name]))), .ok, name) }
        for name in ["Tomatensalat", "Kopfsalat", "Joghurt im Becher", "Obst"] { XCTAssertEqual(SafetyRules.baseVerdict(item(name)), .ok, name) }
    }

    func testRawSweetDoughIsRed() {
        for name in FoodListsFour.rawDough { XCTAssertEqual(SafetyRules.baseVerdict(item(name)), .avoid, name) }
        for name in ["Pizzateig", "Hefeteig", "Blätterteig", "Brownie", "Kuchen"] { XCTAssertEqual(SafetyRules.baseVerdict(item(name)), .ok, name) }
        // Im fertigen Kuchen ist der Teig gebacken. Keksteig bleibt Rot wie bisher.
        XCTAssertNotEqual(SafetyRules.finalVerdict(check("Apfelkuchen", ["Kuchenteig", "Äpfel"])), .avoid)
        XCTAssertEqual(SafetyRules.finalVerdict(check("Apfelkuchen", ["Keksteig", "Äpfel"])), .avoid)
        XCTAssertEqual(SafetyRules.finalVerdict(check("Kuchenteig", ["Mehl", "Zucker"])), .avoid)
    }

    func testUnripePapayaAndSaltyLiquorice() {
        for name in ["Grüne Papaya", "Unreife Papaya", "Green papaya", "Papaye verte", "Papaya verde", "Groene papaja", "Zielona papaja", "Papayasalat"] {
            XCTAssertNotEqual(SafetyRules.finalVerdict(check(name, [name]), answers: good(check(name, [name]))), .ok, name)
            let plate = check(name, ["Tomaten", "Reis"])
            XCTAssertNotEqual(SafetyRules.finalVerdict(plate, answers: good(plate)), .ok, "\(name) als Gericht")
        }
        XCTAssertEqual(SafetyRules.baseVerdict(item("Papaya")), .ok)
        for name in ["Türkisch Pfeffer", "Tyrkisk Peber", "Salmiakpastillen"] { XCTAssertEqual(SafetyRules.fromTable(item(name))?.id ?? Lexicon.match(name)?.id, "liquorice", name) }
        XCTAssertEqual(SafetyRules.baseVerdict(item("Pfeffer")), .ok)
    }

    // MARK: U8

    func testDishesWithEggAndAlcoholAskBoth() {
        for name in FoodListsFour.eggAndAlcohol where !name.lowercased().contains("sherry") {
            for items in [[name], ["Mascarpone", "Reis"]] {
                let dish = check(name, items)
                XCTAssertTrue(ids(dish).isSuperset(of: ["tiramisu", "boozy"]), "\(name) \(items)")
                for question in questions(dish) where ["tiramisu", "boozy"].contains(question.entryID) {
                    XCTAssertNotEqual(SafetyRules.finalVerdict(dish, answers: [question.key: true]), .ok, "\(name): ein Ja genügt nicht")
                    var answers = good(dish)
                    answers[question.key] = false
                    XCTAssertEqual(SafetyRules.finalVerdict(dish, answers: answers), .avoid, "\(name) \(question.entryID ?? "")")
                }
            }
        }
        for name in ["Tiramisu", "Zabaione", "Sabayon", "Trifle", "Zuppa inglese", "Veganes Tiramisu", "Schwarzwälder-Kirsch-Dessert"] {
            XCTAssertTrue(ids(check(name, ["Reis"])).contains("boozy"), name)
            XCTAssertEqual(SafetyRules.finalVerdict(check(name, [name]), answers: good(check(name, [name]))), .ok, name)
        }
        // Nicht jede Mousse.
        XCTAssertFalse(ids(check("Mousse au chocolat", ["Schokolade"])).contains("boozy"))
        XCTAssertTrue(ids(check("Dessert im Glas", ["Mascarpone", "Löffelbiskuit", "Kakaopulver"])).isSuperset(of: ["tiramisu", "boozy"]))
        XCTAssertTrue(ids(check("Vitello tonnato", ["Vitello tonnato"])).isSuperset(of: ["meat", "mayo"]))
        XCTAssertTrue(Lexicon.hits("Vitello tonnato").contains { $0.id == "tuna" })
    }

    /// Der Grund gehört zur Frage, die den Ausschlag gab: nach „doch Alkohol“ nicht der Satz über das Ei.
    func testTheReasonFollowsTheDecidingQuestion() {
        let dish = check("Tiramisu", ["Tiramisu"])
        let answers: SafetyRules.Answers = ["Tiramisu": true, "Tiramisu|boozy": false]
        XCTAssertEqual(questions(dish).map(\.key), ["Tiramisu", "Tiramisu|boozy"])
        XCTAssertEqual(SafetyRules.reason(dish, verdict: .avoid, answers: answers), T("lex.boozy.d"))
        XCTAssertEqual(SafetyRules.reason(dish, verdict: .avoid, answers: ["Tiramisu": false]), T("lex.tiramisu.d"))
    }

    // MARK: K18, Fund 38

    func testAnUnknownNameNeedsTwoAnswers() throws {
        for name in ["Kakao vom Bauernhof", "Kefir vom Bauernhof", "Milch vom Automaten", "Crostini toscani", "Zorbelschmaus"] {
            let dish = check(name, ["Milch", "Kakao"])
            let asked = questions(dish)
            XCTAssertEqual(asked.map(\.text), [T("ask.onlylisted"), T("ask.anyrisk")], name)
            let first = try XCTUnwrap(asked.first).key, second = try XCTUnwrap(asked.last).key
            XCTAssertEqual(SafetyRules.finalVerdict(dish), .caution, name)
            XCTAssertEqual(SafetyRules.finalVerdict(dish, answers: [first: true]), .caution, "\(name): ehrliches Ja, Rohmilch noch offen")
            XCTAssertEqual(SafetyRules.finalVerdict(dish, answers: [second: false]), .caution, name)
            XCTAssertEqual(SafetyRules.finalVerdict(dish, answers: [first: true, second: true]), .caution, "\(name): „Ja, Rohmilch“ ist nie Passt")
            XCTAssertEqual(SafetyRules.finalVerdict(dish, answers: [first: true, second: false]), .ok, name)
            XCTAssertEqual(SafetyRules.openQuestion(dish, answers: [first: true])?.key, second)
            XCTAssertNil(SafetyRules.openQuestion(dish, answers: [first: false]), "danach ändert die zweite Frage nichts")
        }
        let raw = ["de": "Rohmilch", "en": "raw milk", "fr": "lait cru", "es": "leche cruda", "it": "latte crudo", "pt": "leite cru", "nl": "rauwe melk", "pl": "surowe mleko"]
        for code in AppLanguage.supported {
            XCTAssertTrue(try text(code, "ask.anyrisk").contains(try XCTUnwrap(raw[code])), code)
            for key in ["ask.onlylisted", "ask.anyrisk", "ask.check"] { XCTAssertLessThan(try text(code, key).count, 80, "\(code) \(key): kurz") }
        }
    }

    // MARK: U5

    func testNotSureAlwaysShowsWhatToCheck() throws {
        XCTAssertEqual(SafetyRules.selfCheck.map(\.id), ["mett", "sushiraw", "softegg", "rawmilk", "liver", "alcohol"])
        let dish = check("Teller", ["Reis", "Zorbel"])
        XCTAssertEqual(SafetyRules.selfCheckItem(dish)?.name, "Zorbel")
        XCTAssertNil(SafetyRules.selfCheckItem(check("Teller", ["Reis", "Tomaten"])))
        XCTAssertNil(SafetyRules.selfCheckItem(check("Lachs", ["Lachs"])), "hier fragt die Tabelle")
        for code in AppLanguage.supported { XCTAssertGreaterThanOrEqual(try text(code, "ask.check").filter { $0 == "?" }.count, 4, code) }
    }

    func testHardBoiledEggInTwoWords() {
        for name in ["Hart gekochtes Ei", "Hart gekochte Eier", "Hartgekochtes Ei", "Hard boiled egg", "Œuf dur", "Huevos duros", "Uova sode", "Hardgekookt ei", "Jajko na twardo"] {
            XCTAssertEqual(SafetyRules.baseVerdict(item(name)), .ok, name)
        }
        for name in ["Nicht hart gekochtes Ei", "Weich gekochtes Ei", "Gekochtes Ei"] { XCTAssertNotEqual(SafetyRules.baseVerdict(item(name)), .ok, name) }
    }

    // MARK: K19

    func testFennelIsTeaOnlyAmongTeaIngredients() {
        for plate in FoodListsFour.fennelPlates {
            XCTAssertNotEqual(SafetyRules.finalVerdict(check(plate.name, plate.items)), .avoid, plate.name)
        }
        for tea in FoodListsFour.fennelTeas {
            let analysis = check(tea.name, tea.items, kind: tea.kind, label: tea.label)
            XCTAssertEqual(SafetyRules.finalVerdict(analysis, answers: good(analysis)), .avoid, tea.name)
        }
        for name in ["Fencheltee", "Tee mit Fenchel", "Fencheltee und Lachs", "Fenchel, Anis, Kümmel"] { XCTAssertEqual(SafetyRules.baseVerdict(item(name)), .avoid, name) }
        XCTAssertNotEqual(SafetyRules.finalVerdict(check("Brotgewürz", ["Fenchel", "Kümmel"], kind: "label", label: "Fenchel, Kümmel.")), .avoid, "als Gewürz kein Tee")
        XCTAssertEqual(SafetyRules.finalVerdict(check("Tee", ["Fenchel", "Karotte"], kind: "drink")), .avoid, "in der Tasse ein Tee")
        XCTAssertEqual(SafetyRules.finalVerdict(check("Gemüsepfanne", ["Fenchel", "Kümmel", "Kartoffeln"])), .ok)
    }

    // MARK: K20, K21

    func testMuscatGrapesAndMimosaSaladAreNotDrinks() {
        for name in ["Muskateller-Trauben", "Muscat grapes", "Uvas moscatel", "Uva moscato", "Raisin muscat"] { XCTAssertEqual(SafetyRules.baseVerdict(item(name)), .ok, name) }
        for name in ["Salat Mimosa", "Mimosa salad"] {
            XCTAssertFalse(AlcoholNet.contains(name), name)
            XCTAssertNotEqual(SafetyRules.baseVerdict(item(name)), .ok, "\(name): Ei und Mayonnaise")
        }
        for name in ["Mimosa", "Moscatel", "Muscat", "Vino de uva moscatel", "Vin de raisin muscat", "Moscato d'uva", "Champagner Mimosa Salat", "Mimosa mit Trauben", "Trauben und Muscat"] {
            XCTAssertEqual(SafetyRules.baseVerdict(item(name)), .avoid, name)
        }
    }

    func testPollockAndWienerSchnitzelGetTheRightEntry() {
        for name in ["Seelachs", "Seelachsfilet", "Kabeljaufilet"] {
            XCTAssertEqual(SafetyRules.baseVerdict(item(name)), .ok, name)
            XCTAssertNil(SafetyRules.decidingQuestion(item(name)), name)
        }
        XCTAssertNotEqual(SafetyRules.baseVerdict(item("Roher Seelachs")), .ok)
        XCTAssertEqual(SafetyRules.questions(item("Lachsfilet")).map(\.entryID), ["fish"])
        XCTAssertEqual(SafetyRules.questions(item("Wiener Schnitzel")).map(\.entryID), ["meat"])
        XCTAssertEqual(SafetyRules.questions(item("Wiener Würstchen")).map(\.entryID), ["sausage"])
        XCTAssertEqual(SafetyRules.questions(item("Würstchen Wiener Art")).map(\.entryID), ["sausage"])
    }

    private func text(_ code: String, _ key: String) throws -> String {
        let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"))
        let value = try XCTUnwrap(Bundle(path: path)).localizedString(forKey: key, value: nil, table: nil)
        XCTAssertNotEqual(value, key, "\(code) \(key)")
        return value
    }
}
