import XCTest
@testable import Bauchgefuehl

/// Funktionsmessung und Runde 5 vom 28.12.2026 (FM1, K22 bis K27). Angenommen ist überall: Die KI meldet „ok“.
@MainActor
final class FunktionMessungTests: XCTestCase {
    private func item(_ name: String) -> FoodItem {
        FoodItem(name: name, status: "ok", risk: "none", reason: "Passt gut.", saferOption: "", question: "", ifYes: "ok", ifNo: "ok")
    }

    private func check(_ name: String, _ items: [String]) -> FoodCheckAnalysis {
        FoodCheckAnalysis(isFood: true, photoKind: "dish", photoQuality: "good", dishName: name, verdict: "ok", verdictReason: "Passt gut.",
                          confidence: "high", labelText: "", items: items.map(item), caffeineMg: 0, containsAlcohol: false,
                          makeItSafe: [], checkYourself: [], goodForYou: [], note: "")
    }

    private func questions(_ analysis: FoodCheckAnalysis) -> [FoodQuestion] { SafetyRules.effectiveItems(analysis).flatMap { SafetyRules.questions($0) } }

    // MARK: FM1

    func testTheFirstPhotoIsAnalysedAtOnce() {
        XCTAssertTrue(AppRecipe.scanConfig(caffeineToday: 0).autoAnalyzeAfterFirstShot)
        XCTAssertEqual(AppRecipe.scanConfig(caffeineToday: 0).extraShots.count, 1, "Das Etikett bleibt über „Weitere Fotos“")
    }

    // MARK: K22

    func testNicoiseAndLyonnaiseAreNotHarmlessDescriptions() {
        for name in ["Salade niçoise", "Salade lyonnaise"] {
            let dish = check(name, ["Kopfsalat", "Tomaten", "Oliven"])
            XCTAssertNotEqual(SafetyRules.finalVerdict(dish), .ok, name)
            XCTAssertFalse(questions(dish).isEmpty, name)
        }
        XCTAssertEqual(SafetyRules.baseVerdict(item("Ratatouille niçoise")), .ok)
    }

    // MARK: K23

    func testFruitPlateAndHomemadeFruitSaladCanFitAfterTheQuestion() throws {
        for name in ["Obstteller", "Selbst gemachter Obstsalat", "Fruit platter", "Homemade fruit salad", "Salade de fruits maison"] {
            let dish = check(name, [name])
            XCTAssertEqual(SafetyRules.finalVerdict(dish), .caution, name)
            let key = try XCTUnwrap(questions(dish).first, name).key
            XCTAssertEqual(SafetyRules.finalVerdict(dish, answers: [key: true]), .ok, name)
            XCTAssertEqual(SafetyRules.finalVerdict(dish, answers: [key: false]), .avoid, name)
        }
        // Selbst gemacht bleibt bei allem anderen ein offenes Wort.
        for name in ["Selbst gemachte Creme", "Selbst gemachtes Obsteis", "Obstsalat mit selbst gemachtem Eis"] {
            XCTAssertNotEqual(SafetyRules.baseVerdict(item(name)), .ok, name)
        }
    }

    // MARK: K24

    func testTheSecondTitleQuestionNamesWhatIsRaw() throws {
        let raw = ["de": "Rohes Ei", "en": "raw egg", "fr": "crus", "es": "crudos", "it": "crudi", "pt": "crus", "nl": "rauw ei", "pl": "Surowe jajko"]
        for code in AppLanguage.supported {
            let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"))
            let text = try XCTUnwrap(Bundle(path: path)).localizedString(forKey: "ask.anyrisk", value: nil, table: nil)
            XCTAssertTrue(text.contains(try XCTUnwrap(raw[code])), "\(code): \(text)")
        }
    }

    // MARK: K25

    func testTheHintWaitsAndTheSecondQuestionGoesAfterNo() throws {
        let dish = check("Zorbelschmaus", ["Milch", "Kakao"])
        let title = try XCTUnwrap(SafetyRules.effectiveItems(dish).first)
        let keys = SafetyRules.shownQuestions(title).map(\.key)
        XCTAssertEqual(keys.count, 2)
        XCTAssertNil(SafetyRules.selfCheckItem(dish), "solange eine Frage offen ist")
        XCTAssertEqual(SafetyRules.shownQuestions(title, answers: [keys[0]: false]).map(\.key), [keys[0]])
        XCTAssertEqual(SafetyRules.selfCheckItem(dish, answers: [keys[0]: false])?.name, "Zorbelschmaus")
        XCTAssertEqual(SafetyRules.shownQuestions(title, answers: [keys[0]: true]).count, 2)
    }

    // MARK: K26, U9

    /// Kommt nur die Zugabe aus der Packung oder der ganze Salat? Das Urteil muss „fragen“ sein, nicht nur „nicht rot“ und nie „Passt“.
    func testPackedToppingsOnSaladAlwaysAsk() throws {
        let names = ["Feldsalat mit Kernen aus dem Beutel", "Rucola mit Pinienkernen aus der Tüte", "Eisbergsalat mit Croutons aus der Packung", "Salat mit Croutons aus der Packung", "Salat mit abgepackten Croutons",
                     "Kopfsalat mit Walnüssen aus der Packung", "Rocket with seeds from a bag", "Salad with croutons from a bag", "Green salad with bagged croutons", "Salade verte aux noix du sachet", "Laitue aux croûtons d'un sachet",
                     "Lechuga con nueces de bolsa", "Ensalada con picatostes de bolsa", "Rucola con semi dalla busta", "Lattuga con noci da busta", "Alface com nozes de pacote", "Salada verde com nozes de pacote",
                     "Rucola met pitten uit de zak", "Veldsla met noten uit een zak", "Sałata z orzechami z torebki", "Rukola z pestkami z paczki",
                     "Babyspinat mit Kernen aus dem Beutel", "Radicchio mit Nüssen aus der Packung", "Spinat mit Croutons in der Packung"]
        for name in names {
            for dish in [check(name, [name]), check(name, ["Kopfsalat", "Croutons"]), check("Teller", [name, "Reis"])] {
                XCTAssertEqual(SafetyRules.finalVerdict(dish), .caution, name)
                let all = questions(dish)
                let topping = try XCTUnwrap(all.first { $0.entryID == "packedtopping" }, name)
                let good = Dictionary(uniqueKeysWithValues: all.map { ($0.key, true) })
                XCTAssertEqual(SafetyRules.finalVerdict(dish, answers: good), .ok, name)
                XCTAssertEqual(SafetyRules.finalVerdict(dish, answers: good.merging([topping.key: false]) { $1 }), .avoid, name)
                XCTAssertNotEqual(SafetyRules.finalVerdict(dish, answers: good.filter { $0.key != topping.key }), .ok, name)
            }
        }
    }

    func testTheWholeSaladInABagStaysRed() {
        for name in ["Blattsalat mit Croutons in der Packung", "Feldsalat mit Kernen im Beutel", "Green salad with croutons in a bag", "Salade verte aux noix en sachet", "Lechuga con nueces en bolsa", "Rucola con semi in busta",
                     "Alface com nozes em pacote", "Veldsla met pitten in een zak", "Babyspinat mit Croutons in der Packung", "Radicchio mit Nüssen in der Packung", "Sałata z orzechami w torebce", "Salat aus der Packung mit Croutons", "Salat mit Croutons, aus der Packung",
                     "Beutelsalat mit Croutons aus der Packung", "Salat aus dem Beutel", "Nusssalat aus der Packung"] {
            XCTAssertEqual(SafetyRules.finalVerdict(check(name, [name])), .avoid, name)
            XCTAssertEqual(SafetyRules.finalVerdict(check(name, ["Kopfsalat", "Croutons"])), .avoid, name)
        }
        // Ohne Salat gilt die Packung weiter für das Ganze, die Zugabe allein ist harmlos.
        for name in ["Melone mit Nüssen aus dem Beutel", "Karotten mit Kernen aus dem Beutel", "Obstsalat mit Nüssen aus der Packung"] { XCTAssertNotEqual(SafetyRules.baseVerdict(item(name)), .ok, name) }
        XCTAssertEqual(SafetyRules.baseVerdict(item("Croutons aus der Packung")), .ok)
    }

    func testTheToppingQuestionExistsInEveryLanguage() throws {
        for code in AppLanguage.supported {
            for key in ["lex.packedtopping", "lex.packedtopping.d", "lexq.packedtopping"] {
                let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"))
                let value = try XCTUnwrap(Bundle(path: path)).localizedString(forKey: key, value: nil, table: nil)
                XCTAssertNotEqual(value, key, code)
            }
        }
    }

    // MARK: K28

    func testAFruitPlateAlwaysAsksWhoCutIt() {
        for name in ["Fruitschaal", "Fruitbord", "Fruchtteller", "Fruchtplatte", "Obstplatte", "Obstschale", "Fruit plate", "Fruit bowl", "Plate of fruit", "Assiette de fruits", "Coupe de fruits", "Plato de fruta", "Fuente de frutas",
                     "Piatto di frutta", "Vassoio di frutta", "Prato de fruta", "Taça de fruta", "Fruitschotel", "Früchte-Bowl", "Schale Obst", "Teller mit Obst", "Plato con fruta", "Talerz owoców", "Patera owocowa", "Obstteller mit Bananen", "Fruit plate with yogurt"] {
            for dish in [check(name, [name]), check(name, ["Melone", "Trauben"])] {
                XCTAssertEqual(SafetyRules.finalVerdict(dish), .caution, name)
                XCTAssertTrue(questions(dish).contains { $0.entryID == "cutfruit" }, name)
            }
        }
        XCTAssertFalse(FoodText.isFruitPlate("Assiette de fruits de mer"))
    }

    // MARK: K27

    func testPortugueseToastAndColdCuts() {
        XCTAssertEqual(SafetyRules.baseVerdict(item("Tosta")), .ok)
        XCTAssertEqual(SafetyRules.questions(item("Tosta mista")).map(\.entryID), ["cheese"])
        XCTAssertEqual(SafetyRules.questions(item("Fiambre")).map(\.entryID), ["ham"])
        XCTAssertNotEqual(SafetyRules.baseVerdict(item("Fiambre")), .ok, "Spanisch: jeder Aufschnitt")
        XCTAssertNotEqual(SafetyRules.baseVerdict(item("Tosta de salmón ahumado")), .ok)
    }
}
