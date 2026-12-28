import XCTest
@testable import Bauchgefuehl

/// Dritte Nachprüfung vom 28.12.2026 (Rest von U5, K13 bis K17). Angenommen ist überall: Die KI meldet „ok“.
@MainActor
final class NachpruefungDreiTests: XCTestCase {
    private func item(_ name: String) -> FoodItem {
        FoodItem(name: name, status: "ok", risk: "none", reason: "Passt gut.", saferOption: "", question: "", ifYes: "ok", ifNo: "ok")
    }

    private func check(_ name: String, _ items: [String], kind: String = "dish", label: String = "") -> FoodCheckAnalysis {
        FoodCheckAnalysis(isFood: true, photoKind: kind, photoQuality: "good", dishName: name, verdict: "ok", verdictReason: "Passt gut.",
                          confidence: "high", labelText: label, items: items.map(item), caffeineMg: 0, containsAlcohol: false,
                          makeItSafe: [], checkYourself: [], goodForYou: [], note: "")
    }

    private func answers(_ analysis: FoodCheckAnalysis, where matches: (FoodQuestion) -> Bool = { _ in true }) -> SafetyRules.Answers {
        var out: SafetyRules.Answers = [:]
        for question in SafetyRules.effectiveItems(analysis).flatMap({ SafetyRules.questions($0) }) where matches(question) { out[question.key] = question.yes <= question.no }
        return out
    }

    private func isUseful(_ analysis: FoodCheckAnalysis) -> Bool { SafetyRules.finalVerdict(analysis, answers: answers(analysis)) == .ok }
    /// Verdikt, wenn nur die beiden Fragen zum unbekannten Namen gut beantwortet sind (bis Runde 3 war es eine).
    private func afterTitle(_ analysis: FoodCheckAnalysis) -> Verdict {
        SafetyRules.finalVerdict(analysis, answers: answers(analysis) { ["title", "titlerisk"].contains($0.entryID) })
    }

    // MARK: U5

    func testEverydayWordsPlatesAndLabelsGetAnAnswer() {
        var unsure = FoodListsThree.harmless.filter { !isUseful(check($0, [$0])) }
        unsure += FoodListsThree.plates.filter { !isUseful(check($0.name, $0.items)) }.map(\.name)
        for label in FoodListsThree.labels {
            let items = label.text.replacingOccurrences(of: ".", with: "").components(separatedBy: ",").map { $0.trimmingCharacters(in: .whitespaces) }
            if !isUseful(check(label.name, Array(items.prefix(5)), kind: "label", label: label.text)) { unsure.append(label.name) }
        }
        let count = FoodListsThree.harmless.count + FoodListsThree.plates.count + FoodListsThree.labels.count
        XCTAssertGreaterThanOrEqual(count, 150)
        XCTAssertLessThanOrEqual(Double(unsure.count) / Double(count), 0.05, "\(unsure)")
    }

    func testRiskyNamesNeverFit() {
        XCTAssertGreaterThanOrEqual(FoodListsThree.risky.count, 150)
        for name in FoodListsThree.risky {
            XCTAssertNotEqual(SafetyRules.finalVerdict(check(name, [name])), .ok, name)
            XCTAssertNotEqual(afterTitle(check(name, ["Reis", "Tomaten"])), .ok, "\(name): das Ja auf die Titelfrage genügt nicht")
        }
    }

    /// Die Beispiele des Prüfers.
    func testReviewersWords() {
        let meats = ["Hähnchenfleisch", "Rindergulasch", "Sauerbraten", "Dönerfleisch", "Kochwurst", "Hirschgulasch", "Rinderrouladen", "Putenrollbraten", "Lammfilet", "Wildschweinbraten", "Zwiebelrostbraten", "Paprikaschnitzel"]
        for name in meats {
            XCTAssertEqual(SafetyRules.baseVerdict(item(name)), .caution, name)
            XCTAssertNotNil(SafetyRules.decidingQuestion(item(name)), name)
            XCTAssertTrue(isUseful(check(name, [name])), name)
        }
        for name in ["Weizentortilla", "Nudelplatten", "Leinöl", "Schokoladenglasur", "Kresse", "Vollkornweizenmehl", "Vollkornroggenmehl", "Kohlensäure", "Carnaubawachs", "Trockenpflaumen", "Stilles Wasser",
                     "Limonade", "Selleriesteak", "Kartoffelgulasch", "Fruchtfleisch", "Orangenfilets", "Malzkaffee", "Kirschsaft"] {
            XCTAssertEqual(SafetyRules.baseVerdict(item(name)), .ok, name)
        }
        // Der heikle Teil gewinnt immer.
        for name in ["Rinderleber", "Hirschleber", "Wildsalami", "Rindertatar", "Schweinemett", "Trockenfleisch", "Biolachs", "Bratfisch", "Miniwürstchen", "Lachsfilet", "Grillfleisch", "Hirschschinken", "Mousseröllchen", "Mousseriegel", "Petersiliensaft", "Biobier"] {
            XCTAssertNotEqual(SafetyRules.baseVerdict(item(name)), .ok, name)
        }
    }

    // MARK: K13

    func testACompleteListOfAboutFourHundredLettersIsNotCut() {
        let part = "Weizenmehl, Zucker, Salz, Butter, "
        let long = String(repeating: part, count: 11)
        for count in stride(from: 380, through: 420, by: 4) {
            let whole = String(long.prefix(count - 6).prefix { _ in true })
            let list = whole.components(separatedBy: ", ").dropLast().joined(separator: ", ")
            guard (380...420).contains(list.count) else { continue }
            XCTAssertFalse(check("Kekse", ["Weizenmehl"], kind: "label", label: list).isListCut, "\(list.count)")
        }
        let whole = String(long.dropLast(2)) + ", Reis, Mais, Hefe"
        XCTAssertTrue((380...420).contains(whole.count), "\(whole.count)")
        let complete = check("Kekse", ["Weizenmehl"], kind: "label", label: whole)
        XCTAssertFalse(complete.isListCut)
        XCTAssertTrue(complete.countsAsCheck)
        XCTAssertEqual(SafetyRules.finalVerdict(complete), .ok)
        // Bricht sie sichtbar ab, bleibt es bei „Nicht alles geprüft“.
        for end in [",", " (Milch", " und", "…", "..."] {
            let cut = check("Kekse", ["Weizenmehl"], kind: "label", label: whole + end)
            XCTAssertTrue(cut.isListCut, end)
            XCTAssertNotEqual(SafetyRules.finalVerdict(cut), .ok, end)
        }
        XCTAssertTrue(check("Kekse", ["Weizenmehl"], kind: "label", label: String(repeating: part, count: 44).prefix(1_480) + "Mehl").isListCut)
    }

    // MARK: K14

    func testCutFruitAlwaysAsks() {
        for name in ["Melonenstücke geschnitten", "Geschnittene Melone", "Fruit cup", "Mango geschnitten", "Wassermelone in Stücken", "Melonenwürfel", "Melone, geschnitten", "Ananasstücke", "melon chunks", "sliced mango",
                     "melon en morceaux", "melón cortado", "melone a pezzi", "melão cortado", "meloen in stukjes", "pokrojony melon"] {
            XCTAssertEqual(SafetyRules.baseVerdict(item(name)), .caution, name)
            XCTAssertTrue(SafetyRules.questions(item(name)).contains { $0.entryID == "cutfruit" }, name)
            XCTAssertEqual(SafetyRules.itemVerdict(item(name), answers: [name: false]), .avoid, name)
        }
        for name in ["Melone", "Apfel", "Getrocknete Apfelstücke", "Apfelkuchen", "Bananenscheiben", "Tomatenwürfel", "Karottensticks", "Apfelkompott"] {
            XCTAssertFalse(Lexicon.hits(name).contains { $0.id == "cutfruit" }, name)
        }
        // Auf Packungen sind Fruchtstücke verarbeitet.
        XCTAssertEqual(SafetyRules.finalVerdict(check("Müsli", ["Haferflocken", "Apfelstücke"], kind: "label", label: "Zutaten: Haferflocken, Apfelstücke.")), .ok)
    }

    // MARK: K15

    func testFennelInATeaCountsLikeFennelTea() {
        for name in ["Tee", "Kräutertee", "Stilltee", "Bio Tee Mischung", "Tisane", "Herbal tea", "Infusión", "Tè della sera", "Thee", "Herbata"] {
            for items in [["Fenchel", "Anis", "Kümmel"], ["fennel seeds", "mint"], ["Kamille"]] {
                let tea = check(name, items, kind: "label", label: "Zutaten: Fenchel, Anis, Kümmel.")
                XCTAssertEqual(SafetyRules.finalVerdict(tea, answers: answers(tea)), .avoid, "\(name) \(items)")
            }
            XCTAssertEqual(SafetyRules.finalVerdict(check(name, ["Fenchel"], kind: "drink")), .avoid, name)
        }
        for name in ["Tee mit Fenchel", "Fenchel-Anis-Kümmel-Tee", "Kräutertee (Fenchel, Anis)"] { XCTAssertEqual(SafetyRules.baseVerdict(item(name)), .avoid, name) }
        XCTAssertNotEqual(SafetyRules.finalVerdict(check("Früchtetee", ["Hagebutte", "Salbei"], kind: "label", label: "Hagebutte, Salbei.")), .ok)
        // Als Gemüse bleibt Fenchel in Ordnung, auch neben Teewurst-Brot.
        XCTAssertEqual(SafetyRules.finalVerdict(check("Gemüsepfanne", ["Fenchel", "Reis"])), .ok)
        XCTAssertFalse(FoodText.isTea("Teewurst"))
    }

    // MARK: K16

    func testAKnownRiskyDishBeatsItsIngredients() {
        let dishes = ["Spaghetti Carbonara": "tiramisu", "carbonara": "tiramisu", "Tiramisù": "tiramisu", "Mousse au citron": "tiramisu", "Zabaglione": "tiramisu", "Kogel mogel": "tiramisu", "île flottante": "tiramisu",
                      "Schwarzwälder Kirschtorte": "boozy", "Selva negra": "boozy", "Zuppa inglese": "boozy", "Unagi": "fish", "Pochiertes Ei": "friedegg", "Eggs Benedict": "friedegg", "Cambozola": "bluecheese"]
        for (name, id) in dishes {
            let dish = check(name, ["Spaghetti", "Sahnesoße", "Kochschinken"])
            XCTAssertNotEqual(afterTitle(dish), .ok, name)
            XCTAssertTrue(SafetyRules.effectiveItems(dish).flatMap { SafetyRules.questions($0) }.contains { $0.entryID == id }, name)
            let refused = Dictionary(uniqueKeysWithValues: SafetyRules.effectiveItems(dish).flatMap { SafetyRules.questions($0) }.map { ($0.key, $0.entryID == "title") })
            XCTAssertEqual(SafetyRules.finalVerdict(dish, answers: refused), .avoid, name)
        }
        for name in ["Rumtopf", "Jägermeister", "Irish Coffee", "Feuerzangenbowle", "Grog", "Sangría", "Grzaniec", "Bloody Mary", "Kir Royal", "Hai", "Marlin", "Emperador", "Cazón", "Haaienvin", "Vitello Tonnato roh", "Tatar", "Red Bull",
                     "Chinin-Limonade", "Osseworst", "Schillerlocken", "Whiskeykuchen", "Champagnercreme"] {
            XCTAssertEqual(SafetyRules.finalVerdict(check(name, ["Reis", "Tomaten"]), answers: answers(check(name, ["Reis", "Tomaten"]))), .avoid, name)
        }
        for name in ["Pizza Margarita", "Kinderpunsch", "Früchtepunsch", "Eggs mimosa"] { XCTAssertFalse(AlcoholNet.contains(name), name) }
        for code in AppLanguage.supported {
            let path = Bundle.main.path(forResource: code, ofType: "lproj")
            let bundle = path.flatMap { Bundle(path: $0) }
            for key in ["lex.boozy", "lex.boozy.d", "lexq.boozy", "ask.onlylisted", "ask.anyrisk", "ask.check"] {
                XCTAssertNotEqual(bundle?.localizedString(forKey: key, value: nil, table: nil) ?? key, key, "\(code) \(key)")
            }
        }
    }

    // MARK: K17

    func testMascarponeWithSpongeFingersAsksForTheEgg() {
        for name in ["Dessert im Glas", "Dessert", "Nachtisch"] {
            for items in [["Mascarpone", "Löffelbiskuit", "Kakaopulver"], ["mascarpone", "ladyfingers"], ["mascarpone", "savoiardi", "cacao"], ["Mascarpone", "Kaffee", "Kakao"]] {
                let glass = check(name, items)
                let question = SafetyRules.effectiveItems(glass).flatMap { SafetyRules.questions($0) }.first { $0.entryID == "tiramisu" }
                XCTAssertNotNil(question, "\(name) \(items)")
                XCTAssertNotEqual(afterTitle(glass), .ok)
                if let question { XCTAssertEqual(SafetyRules.finalVerdict(glass, answers: [question.key: false]), .avoid) }
            }
        }
        XCTAssertEqual(SafetyRules.effectiveItems(check("Tiramisu", ["Mascarpone", "Löffelbiskuit"])).flatMap { SafetyRules.questions($0) }.filter { $0.entryID == "tiramisu" }.count, 1, "nicht zweimal fragen")
        XCTAssertEqual(SafetyRules.finalVerdict(check("Brot", ["Brot", "Mascarpone"])), .ok)
    }
}
