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

    // MARK: K26

    func testPackedCroutonsDoNotMakeTheSaladABaggedSalad() {
        for name in ["Salat mit Croutons aus der Packung", "Salat mit abgepackten Croutons", "Salad with croutons from a bag", "Salat mit Kernen aus der Tüte"] {
            XCTAssertNotEqual(SafetyRules.baseVerdict(item(name)), .avoid, name)
            XCTAssertFalse(SafetyRules.questions(item(name)).map(\.entryID).contains("baggedsalad"), name)
        }
        for name in ["Salat aus der Packung mit Croutons", "Salat mit Croutons, aus der Packung", "Beutelsalat mit Croutons aus der Packung", "Salat aus dem Beutel", "Nusssalat aus der Packung"] {
            XCTAssertNotNil(FoodText.shop(name), name)
        }
        for name in ["Salat aus der Packung mit Croutons", "Beutelsalat mit Croutons aus der Packung"] {
            XCTAssertEqual(SafetyRules.baseVerdict(item(name)), .avoid, name)
        }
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
