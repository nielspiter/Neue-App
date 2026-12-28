import XCTest
@testable import Bauchgefuehl

/// Zweite Nachprüfung vom 28.12.2026 (U1 bis U6, K10 bis K12): je Fund mindestens ein Test, der ohne die Korrektur scheitert.
@MainActor
final class NachpruefungZweiTests: XCTestCase {
    private func item(_ name: String, _ status: String = "ok", risk: String = "none") -> FoodItem {
        FoodItem(name: name, status: status, risk: risk, reason: "Passt gut.", saferOption: "", question: "", ifYes: "ok", ifNo: "ok")
    }

    private func analysis(_ items: [FoodItem], dish: String = "Teller", kind: String = "dish", confidence: String = "high", label: String = "",
                          verdict: String = "ok") -> FoodCheckAnalysis {
        FoodCheckAnalysis(isFood: true, photoKind: kind, photoQuality: "good", dishName: dish, verdict: verdict, verdictReason: "Passt gut.",
                          confidence: confidence, labelText: label, items: items, caffeineMg: 0, containsAlcohol: false,
                          makeItSafe: [], checkYourself: [], goodForYou: [], note: "")
    }

    private func plate(_ name: String, _ items: [String]) -> FoodCheckAnalysis { analysis(items.map { item($0) }, dish: name) }

    /// Alle offenen Fragen so beantwortet, dass es am günstigsten ausgeht.
    private func best(_ analysis: FoodCheckAnalysis) -> SafetyRules.Answers {
        var out: SafetyRules.Answers = [:]
        for question in SafetyRules.effectiveItems(analysis).flatMap({ SafetyRules.questions($0) }) { out[question.key] = question.yes <= question.no }
        return out
    }

    /// „Passt“, oder eine klare Frage, nach deren Antwort es passt.
    private func isUseful(_ analysis: FoodCheckAnalysis) -> Bool { SafetyRules.finalVerdict(analysis, answers: best(analysis)) == .ok }

    private func text(_ code: String, _ key: String) throws -> String {
        let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"), code)
        let value = try XCTUnwrap(Bundle(path: path)).localizedString(forKey: key, value: nil, table: nil)
        XCTAssertNotEqual(value, key, "\(code): \(key) fehlt")
        return value
    }

    // MARK: U1 Zusammengesetzte Wörter

    func testRiskInsideACompoundWordKeepsItsRule() {
        let words = ["Lachsbrötchen": "fish", "Fischbrötchen": "fish", "Fischsuppe": "fish", "Lachswürfel": "fish", "Lachsscheiben": "fish", "Mettbrot": "mett", "Tatarbrot": "mett",
                     "Leberpfanne": "liver", "Leberscheiben": "liver", "Steakstreifen": "meat", "Briescheiben": "softcheese", "Fetawürfel": "feta", "Speckpfanne": "bacon",
                     "Sushipfanne": "sushi", "zalmsaus": "fish", "vissoep": "fish", "Zwiebelmett": "mett", "Putenspieß": "chicken", "Eibrot": "egg", "Käsebrot": "cheese"]
        for (word, id) in words {
            XCTAssertNotEqual(SafetyRules.baseVerdict(item(word)), .ok, word)
            XCTAssertTrue(Lexicon.hits(word).contains { $0.id == id }, "\(word): \(Lexicon.hits(word).map(\.id))")
        }
        for word in ["Fischstäbchen", "Seelachs", "Schalotte", "Wasser", "Tomate", "Rucola", "Reis", "Eisbergsalat", "Weizenkleber", "Palatschinken", "Kartoffelbrei"] {
            XCTAssertFalse(Lexicon.hits(word).contains { $0.verdict != .ok }, "\(word): \(Lexicon.hits(word).map(\.id))")
        }
    }

    /// Jedes Stichwort jedes gelben und roten Eintrags mit jeder Endung, einzeln und als Gericht mit harmlosen Zutaten.
    func testNoCompoundOfARiskIsEverGreen() {
        XCTAssertGreaterThan(KnownFoods.forms.count, 100)
        // In der CI jede dreizehnte Kombination und immer die Endungen mit eigener Regel; mit ALLE_ENDUNGEN=1 alle (rund 100.000).
        let checksAll = ProcessInfo.processInfo.environment["ALLE_ENDUNGEN"] != nil
        let always: Set<String> = ["soße", "sauce", "suppe", "salat", "brot", "brötchen"]
        var index = 0
        for entry in Lexicon.entries where entry.verdict != .ok {
            for keyword in entry.keywords where !keyword.contains(" ") && !keyword.contains("-") {
                for form in KnownFoods.forms {
                    index += 1
                    guard checksAll || index % 13 == 0 || always.contains(form) else { continue }
                    let word = keyword + form
                    // Ausdrücklich geprüfte Wörter („Käsekuchen“, „Eiernudeln“) stehen im Wortschatz.
                    guard !KnownFoods.isExact(word), KnownFoods.isListed(word) else { continue }
                    if SafetyRules.baseVerdict(item(word)) == .ok, !Self.harmlessCompounds.contains(word), !Self.isBakedEgg(entry.id, form) { XCTFail("\(entry.id): \(word)") }
                }
            }
        }
    }
    /// Von Hand geprüft: Das zusammengesetzte Wort meint etwas anderes als das Stichwort.
    private static let harmlessCompounds: Set<String> = ["cheesecakes", "austernsauce", "austernsoße", "austernsosse", "austernsaus", "austernsoep", "muschelnudel", "kaffeekuchen", "crabsticks"]
    /// Eierkuchen, Eierwaffeln: durchgebacken.
    private static func isBakedEgg(_ id: String, _ form: String) -> Bool { id == "egg" && ["pfannkuchen", "waffeln", "muffins", "kuchen"].contains(form) }

    // MARK: U2 Sauce tartare, veganer Käse

    func testTartarSauceAsksForTheJar() {
        for name in ["Sauce tartare", "Tatarensoße", "Tatarsoße", "Tartar sauce", "salsa tártara", "salsa tartara", "molho tártaro", "tartaarsaus", "sos tatarski", "Remoulade", "Mayonnaise"] {
            XCTAssertEqual(SafetyRules.baseVerdict(item(name)), .caution, name)
            XCTAssertEqual(SafetyRules.decidingQuestion(item(name))?.entryID, "mayo", name)
            XCTAssertEqual(SafetyRules.itemVerdict(item(name), answers: [name: true]), .ok, name)
            XCTAssertEqual(SafetyRules.itemVerdict(item(name), answers: [name: false]), .avoid, name)
        }
        for name in ["Steak tartare", "Tatar", "tatar wołowy"] { XCTAssertEqual(SafetyRules.baseVerdict(item(name)), .avoid, name) }
    }

    func testVeganCheeseIsNeverSimplyFine() {
        for name in ["Veganer Camembert", "Veganer Harzer", "Veganer Feta", "Vegan camembert", "Camembert végétal", "Fromage végétal", "Queso vegano", "Formaggio vegano", "Queijo vegano",
                     "Veganistische kaas", "Wegański ser", "Vegan mozzarella", "Cashewkäse"] {
            XCTAssertEqual(SafetyRules.baseVerdict(item(name)), .caution, name)
            XCTAssertTrue(Lexicon.hits(name).contains { $0.id == "vegancheese" }, name)
        }
        for name in ["Vegane Wurst", "Vegane Butter"] { XCTAssertFalse(Lexicon.hits(name).contains { $0.id == "vegancheese" }, name) }
    }

    func testAStrictEntryIsNeverTheSourceOfAGreen() {
        let names = FoodLists.harmless + FoodLists.freshHarmless + ["Rote-Bete-Carpaccio", "Tomaten-Tatar", "Vegane Salami", "Austernpilze", "Cocktailtomaten", "Entkoffeinierter Kaffee"]
        for name in names where SafetyRules.baseVerdict(item(name)) == .ok {
            XCTAssertNotEqual(SafetyRules.fromTable(item(name)).map(\.verdict) ?? .ok, .avoid, name)
            XCTAssertNotEqual(SafetyRules.fromTable(item(name)).map(\.verdict) ?? .ok, .caution, name)
        }
    }

    // MARK: U3 Lebensmittel geht vor

    func testVitaminsNeverHideARedIngredient() {
        let can = analysis([item("Koffein", "avoid", risk: "caffeine"), item("Taurin"), item("Vitamine (B6, B12)")], dish: "Energydrink", kind: "label",
                           label: "Wasser, Zucker, Kohlensäure, Taurin (0,4 %), Koffein (0,03 %), Vitamine (Niacin, B6, B12).", verdict: "avoid")
        for kind in ["label", "packaged", "drink", "dish"] {
            var check = can
            check.photoKind = kind
            XCTAssertFalse(check.isRemedy, kind)
            XCTAssertEqual(SafetyRules.finalVerdict(check), .avoid, kind)
        }
        XCTAssertEqual(SafetyRules.finalVerdict(analysis([item("Schweineleber"), item("Vitamin A")], dish: "Leberwurst", kind: "label", label: "Schweineleber, Vitamin A.")), .avoid)
        let flakes = analysis([item("Mais"), item("Eisen"), item("Folsäure")], dish: "Cornflakes", kind: "label", label: "Zutaten: Mais, Zucker, Salz, Eisen, Folsäure, Vitamin B12.")
        XCTAssertFalse(flakes.isRemedy)
        XCTAssertEqual(SafetyRules.finalVerdict(flakes), .ok)
        // Das Mittel selbst bleibt ohne Urteil, auch wenn Alkohol oder Leber darin steckt.
        for name in ["Vitamin A", "Lebertran", "Johanniskraut-Tropfen mit Alkohol", "Folsäure"] {
            XCTAssertEqual(SafetyRules.finalVerdict(analysis([item(name, "avoid")], dish: name, kind: "label", label: "Alkohol.")), .unclear, name)
        }
    }

    func testRandomRedWithAnyRemedyStaysRed() {
        let red = Lexicon.entries.filter { $0.verdict == .avoid }.compactMap(\.keywords.first)
        for name in red {
            for extra in ["Vitamin A", "Vitamine (B6, B12)", "Eisen", "Folsäure", "Magnesium", "Zink", "Ginseng", "Ginkgo", "Spirulina", "Omega-3"] {
                for kind in ["label", "packaged", "dish", "drink"] {
                    let check = analysis([item(extra), item("Zucker"), item(name)], dish: "Zorbel", kind: kind, label: "Zutaten: Zucker.")
                    XCTAssertEqual(SafetyRules.finalVerdict(check, answers: best(check)), .avoid, "\(name) + \(extra) \(kind)")
                }
            }
        }
    }

    // MARK: U4 Lange Zutatenliste

    func testACutListSaysSoAndCostsNothing() throws {
        let start = "Zutaten: " + String(repeating: "Weizenmehl, Zucker, Salz, ", count: 15)
        let cut = [start + "Butter…", start + "Butter...", "Zutaten: Weizenmehl, Zucker…", String(start.prefix(392)), String((start + start + start + start + start).prefix(1_480))]
        // Der dritte bricht mit Komma ab. Bis K13 (28.12.2026) galt jede Liste um 400 Zeichen ohne Punkt als gekürzt, auch eine vollständige.
        for label in cut {
            let check = analysis([item("Weizenmehl")], dish: "Kekse", kind: "label", label: label)
            XCTAssertTrue(check.isListCut, "\(label.count)")
            XCTAssertFalse(check.isListIncomplete, "nicht „nicht zu lesen“")
            XCTAssertEqual(SafetyRules.finalVerdict(check), .caution)
            XCTAssertEqual(ResultHeadline.key(check, verdict: .caution), "act.part")
            XCTAssertEqual(SafetyRules.reason(check, verdict: .caution), T("result.cut"))
            XCTAssertTrue(check.isUsable, "Das Ergebnis wird gezeigt")
            XCTAssertFalse(check.countsAsCheck, "verbraucht keine Gratis-Prüfung")
        }
        // Rot bleibt Rot, eine Frage bleibt eine Frage, und nach der Antwort steht wieder „Nicht alles geprüft“.
        XCTAssertEqual(SafetyRules.finalVerdict(analysis([item("Rohmilch")], kind: "label", label: cut[0])), .avoid)
        let salami = analysis([item("Salami")], dish: "Pizza", kind: "label", label: cut[0])
        XCTAssertEqual(ResultHeadline.key(salami, verdict: .caution), "act.wait")
        XCTAssertEqual(SafetyRules.finalVerdict(salami, answers: best(salami)), .caution)
        XCTAssertEqual(ResultHeadline.key(salami, verdict: .caution, answers: best(salami)), "act.part")
        // Ganz gelesen, auch lang: normal. Nicht lesbar: weiter der alte Satz.
        XCTAssertFalse(analysis([item("Weizenmehl")], kind: "label", label: String(start.dropLast(2)) + ".").isListCut)
        XCTAssertTrue(analysis([item("Weizenmehl")], kind: "label", confidence: "medium", label: "Zutaten: Weizenmehl").isListIncomplete)
        XCTAssertTrue(analysis([item("Weizenmehl")], kind: "label", label: "Zutaten: Weizenmehl.").countsAsCheck)
        for code in AppLanguage.supported { for key in ["result.cut", "act.part"] { _ = try text(code, key) } }
        XCTAssertEqual(try text("de", "act.part"), "Nicht alles geprüft")
    }

    // MARK: U5 Nützlich bleiben

    func testOrdinaryNamesPlatesAndLabelsGetAnAnswer() {
        for names in [FoodLists.harmless, FoodLists.freshHarmless] {
            let unsure = names.filter { !isUseful(plate($0, [$0])) }
            XCTAssertLessThanOrEqual(Double(unsure.count) / Double(names.count), 0.05, "\(unsure)")
        }
        for plates in [FoodLists.plates, FoodLists.freshPlates] {
            let unsure = plates.filter { !isUseful(plate($0.name, $0.items)) }.map(\.name)
            XCTAssertLessThanOrEqual(Double(unsure.count) / Double(plates.count), 0.05, "\(unsure)")
        }
        for label in FoodLists.labels + FoodLists.freshLabels {
            XCTAssertTrue(isUseful(analysis(label.items.map { item($0) }, dish: label.name, kind: "label", label: label.text)), label.name)
        }
    }

    func testRiskyNamesNeverFitWithoutAnAnswer() {
        for name in FoodLists.risky + FoodLists.freshRisky {
            XCTAssertNotEqual(SafetyRules.finalVerdict(plate(name, [name])), .ok, name)
            // Auch wenn die KI im Teller nur Harmloses nennt.
            XCTAssertNotEqual(SafetyRules.finalVerdict(plate(name, ["Reis", "Tomaten"])), .ok, "\(name) nur im Namen")
        }
    }

    func testAPlateAnswersPerIngredient() throws {
        let bread = plate("Käsebrot", ["Brot", "Käse", "Butter"])
        XCTAssertEqual(SafetyRules.finalVerdict(bread), .caution)
        XCTAssertEqual(SafetyRules.sortedItems(bread).filter { SafetyRules.itemVerdict($0) == .ok }.map(\.name), ["Brot", "Butter"])
        let cheese = try XCTUnwrap(SafetyRules.sortedItems(bread).first)
        XCTAssertTrue(SafetyRules.reason(cheese, level: .caution).hasPrefix("Passt, wenn der Käse aus pasteurisierter Milch ist"))
        XCTAssertEqual(SafetyRules.effectiveItems(bread).filter { !SafetyRules.questions($0).isEmpty }.count, 1, "eine Frage, nicht zwei")
        XCTAssertEqual(SafetyRules.finalVerdict(bread, answers: best(bread)), .ok)
        XCTAssertEqual(SafetyRules.finalVerdict(plate("Käsebrot", ["Brot", "Gouda", "Butter"])), .ok, "Die Sorte ist genannt")
        for code in AppLanguage.supported {
            for id in ["cheese", "vegancheese", "ham", "mayo", "dressing", "salad"] { for key in ["lex.\(id)", "lex.\(id).d", "lexq.\(id)"] { _ = try text(code, key) } }
            _ = try text(code, "lexq.chicken")
            _ = try text(code, "ask.onlylisted")
            _ = try text(code, "ask.anyrisk")
        }
    }

    /// Ein unbekannter Name allein stört nur, wenn die Zutaten nicht für ihn sprechen.
    func testUnknownTitleNeedsKnownIngredients() {
        XCTAssertEqual(SafetyRules.finalVerdict(plate("Zorbelschmaus", ["Reis", "Tomaten"])), .caution, "nie ohne Antwort")
        let dish = plate("Zorbelschmaus", ["Reis", "Tomaten"])
        XCTAssertEqual(SafetyRules.openQuestion(dish)?.text, T("ask.onlylisted"))
        // Seit Runde 4 zwei kurze Fragen: Erst beide gut beantwortet ergeben „Passt“.
        XCTAssertEqual(SafetyRules.finalVerdict(dish, answers: ["Zorbelschmaus": true]), .caution)
        let both = ["Zorbelschmaus": true, "Zorbelschmaus|titlerisk": false]
        XCTAssertEqual(SafetyRules.finalVerdict(dish, answers: both), .ok)
        XCTAssertEqual(SafetyRules.finalVerdict(dish, answers: ["Zorbelschmaus": false]), .caution)
        XCTAssertEqual(ResultHeadline.key(dish, verdict: .caution, answers: ["Zorbelschmaus": false]), "act.ask")
        // Heikle Namen, die die App nicht kennt, und eine KI, die nur Harmloses nennt.
        for name in ["Lardo", "Coppa", "Obatzda", "Schillerlocken", "Weinschaumcreme", "Rosette de Lyon", "Spundekäs"] {
            XCTAssertNotEqual(SafetyRules.finalVerdict(plate(name, ["Reis", "Tomaten"])), .ok, name)
        }
        XCTAssertEqual(SafetyRules.finalVerdict(plate("Zorbelschmaus", ["Reis"]), answers: both), .caution, "eine Zutat genügt nicht")
        XCTAssertEqual(SafetyRules.finalVerdict(plate("Zorbelschmaus", ["Reis", "Zorbel"]), answers: both), .caution)
        XCTAssertEqual(SafetyRules.finalVerdict(plate("Zorbelschmaus", ["Reis", "Soße"]), answers: both), .caution, "Soße sagt nicht, was darin ist")
        for name in ["Reis mit Zorbel", "Roher Zorbelteller", "Geräucherter Zorbel", "Zorbel maison", "Zorbel Tee", "Kibbeh nayyeh", "Haggis"] {
            XCTAssertFalse(isUseful(plate(name, ["Reis", "Tomaten"])), name)
        }
    }

    // MARK: U6 Packungen

    func testPackagesDoNotAskForTheYolk() {
        let packs = [("Butterkekse", ["Weizenmehl", "Eier"], "Zutaten: Weizenmehl, Zucker, Butter, Eier, Salz."),
                     ("Eiernudeln", ["Hartweizengrieß", "Eier"], "Zutaten: Hartweizengrieß, 20 % Eier."),
                     ("Mayonnaise", ["Rapsöl", "Eigelb"], "Zutaten: Rapsöl, Wasser, Eigelb, Essig, Salz, Senf."),
                     ("Delikatess-Mayonnaise", ["Rapsöl", "pasteurisiertes Eigelb"], "Zutaten: Rapsöl, Wasser, pasteurisiertes Eigelb, Essig.")]
        for (name, items, label) in packs {
            let check = analysis(items.map { item($0) }, dish: name, kind: "label", label: label)
            XCTAssertNil(SafetyRules.openQuestion(check), name)
            XCTAssertEqual(SafetyRules.finalVerdict(check), .ok, "\(name) \(check.unknownOnLabel)")
        }
        // Roh, das Ei selbst und rohes Fleisch: Die Vorsicht bleibt.
        XCTAssertEqual(SafetyRules.finalVerdict(analysis([item("Zucker")], dish: "Dessert", kind: "label", label: "Zutaten: Zucker, rohes Eigelb.")), .avoid)
        XCTAssertNotNil(SafetyRules.openQuestion(analysis([item("Eier")], dish: "Frische Eier", kind: "packaged", label: "Zutaten: Eier.")))
        XCTAssertNotNil(SafetyRules.openQuestion(analysis([item("Rindfleisch")], dish: "Burger Patties", kind: "packaged", label: "Zutaten: Rindfleisch, Salz.")))
        XCTAssertNil(SafetyRules.openQuestion(analysis([item("Rindfleisch"), item("Nudeln")], dish: "Ravioli aus der Dose", kind: "packaged", label: "Zutaten: Nudeln, Rindfleisch, Salz.")))
        // Für Gerichte bleibt die Frage.
        XCTAssertNotNil(SafetyRules.openQuestion(plate("Teller", ["Brot", "Ei"])))
    }

    // MARK: K10 bis K12

    func testMoreRemediesAreKnown() {
        for name in ["Vomex", "Vomex A", "L-Thyroxin 75", "Metformin", "Penicillin", "Dulcolax", "Floradix", "Orthomol Natal", "Bepanthen", "Nivea Creme", "Ibuprofin"] {
            XCTAssertTrue(Remedies.isRemedy(name), name)
        }
    }

    func testPoultryAndMeatballsAskWhetherTheyAreDone() {
        for name in ["Hähnchen", "Brathähnchen", "Putenschnitzel", "Hackbällchen", "Frikadelle", "chicken", "poulet", "pollo", "frango", "kip", "kurczak", "meatballs"] {
            XCTAssertEqual(SafetyRules.baseVerdict(item(name)), .caution, name)
            let key = SafetyRules.decidingQuestion(item(name))?.key
            XCTAssertEqual(key, name)
            XCTAssertEqual(SafetyRules.itemVerdict(item(name), answers: [name: false]), .avoid, name)
        }
        XCTAssertEqual(SafetyRules.baseVerdict(item("Hähnchen, durchgegart")), .ok)
        XCTAssertEqual(SafetyRules.baseVerdict(item("Hähnchen, nicht durchgegart")), .caution)
        XCTAssertEqual(SafetyRules.baseVerdict(item("Hühnersuppe")), .ok)
    }

    func testDeliSaladQuestionFitsAPackToo() throws {
        XCTAssertTrue(try text("de", "lexq.delisalad").contains("Packung"))
        for code in AppLanguage.supported { XCTAssertLessThan(try text(code, "lexq.delisalad").count, 110, code) }
    }
}
