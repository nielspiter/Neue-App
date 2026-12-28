import XCTest
import PhotoCore
@testable import Ketoblick

/// Nachprüfung vom 28.12.2026, Teil am gebauten Programm: Texte, Anfragen, Dateien. Die Rechnung steht in `LogicTests`.
@MainActor
final class NachpruefungTests: XCTestCase {
    private static let languages = ["de", "en", "fr", "es", "it", "pt", "nl", "pl"]

    private func strings(_ language: String, _ table: String = "Localizable") throws -> [String: String] {
        let path = try XCTUnwrap(Bundle.main.path(forResource: table, ofType: "strings", inDirectory: nil, forLocalization: language), language)
        return try XCTUnwrap(NSDictionary(contentsOfFile: path) as? [String: String], language)
    }

    private func plan(_ extra: [String: String] = [:]) -> KetoPlan {
        let base = ["goal": "lose", "style": "strict", "sex": "female", "birthYear": "1985", "height": "168", "weight": "80",
                    "activity": "medium", "meds": "no", "sglt2": "no", "kidney": "no", "pregnant": "no", "edHistory": "no"]
        return KetoPlan.make(from: OnboardingAnswers(values: base.merging(extra) { $1 }))
    }

    // MARK: N1 Ohne Adresse kein Ergebnis

    func testWithoutAddressThereIsNoResult() async {
        XCTAssertNil(Availability.demoResult(isShot: false, load: DemoResult.data), "Das Beispiel gibt es nur für Bildschirmfotos")
        XCTAssertNotNil(Availability.demoResult(isShot: true, load: DemoResult.data))
        let client = AnalysisClient(appID: "keto", proxy: ProxyConfig(baseURL: nil, sharedSecret: ""),
                                    demoResult: Availability.demoResult(isShot: false, load: DemoResult.data))
        XCTAssertFalse(Availability.canAnalyze(hasAddress: client.proxy.isConfigured, isDemo: client.isDemo), "Statt der Kamera kommt der Hinweis")
        do {
            _ = try await client.analyze(KetoAnalysis.self, imageJPEG: Data([1]), context: [:])
            XCTFail("Ergebnis ohne Auswertung")
        } catch {}
    }

    func testUnusableAnswersDoNotCount() throws {
        var analysis = try JSONDecoder().decode(KetoAnalysis.self, from: XCTUnwrap(DemoResult.sample()))
        XCTAssertTrue(analysis.checked().isUsable)
        analysis.isFood = false
        XCTAssertFalse(analysis.checked().isUsable)
    }

    // MARK: N2 Neues Foto ohne den alten Satz

    func testNewPhotoAfterDescribingCarriesNoText() {
        var session = EntrySession()
        session.describe("Auflauf")
        XCTAssertEqual(Recipe.scanConfig(remainingNetCarbs: 20, plan: plan(), mealText: session.text).context()["meal_text"], "Auflauf")
        session.startPhoto()
        XCTAssertNil(Recipe.scanConfig(remainingNetCarbs: 20, plan: plan(), mealText: session.text).context()["meal_text"])
    }

    // MARK: N6 SGLT2-Hemmer und Nieren

    func testQuestionnaireAsksForSGLT2AndKidneys() throws {
        let ids = Recipe.questions.map(\.id)
        XCTAssertTrue(ids.contains("sglt2"))
        XCTAssertTrue(ids.contains("kidney"))
        for language in Self.languages {
            let texts = try strings(language)
            let question = try XCTUnwrap(texts["q.sglt2.sub"]).lowercased()
            // Die Beispiele heißen in jeder Sprache fast gleich (pl: „kanagliflozyna“).
            for name in ["dapaglifloz", "empaglifloz"] { XCTAssertTrue(question.contains(name), "\(language): \(name)") }
            XCTAssertTrue(try XCTUnwrap(texts["care.sglt2"]).contains("SGLT2"), language)
            XCTAssertNotEqual(texts["care.sglt2"], texts["care.meds"], language)
        }
        let german = try strings("de")
        XCTAssertTrue(try XCTUnwrap(german["care.sglt2"]).contains("Ketoazidose"))
        XCTAssertTrue(try XCTUnwrap(german["care.sglt2"]).contains("Notfall"))
        XCTAssertTrue(try XCTUnwrap(german["care.meds"]).contains("Unterzucker"))
    }

    // MARK: N7 Schwangerschaft und Stillzeit

    func testPregnancySendsNoLimit() {
        let sent = Recipe.scanConfig(remainingNetCarbs: 0, plan: plan(["pregnant": "yes"])).context()
        XCTAssertNil(sent["style"])
        XCTAssertNil(sent["remaining_net_carbs"])
        let usual = Recipe.scanConfig(remainingNetCarbs: 12, plan: plan()).context()
        XCTAssertEqual(usual["style"], "strict")
        XCTAssertEqual(usual["remaining_net_carbs"], "12")
    }

    // MARK: N8 Kein Verzicht, keine Belohnung

    func testNoTextAsksToSkipFood() throws {
        let german = try strings("de")
        for word in ["kein Platz mehr", "heb es dir", "kleinste Portion"] {
            XCTAssertFalse(german.values.contains { $0.contains(word) }, word)
        }
        let english = try strings("en")
        for word in ["save it for tomorrow", "smallest portion", "no room left"] {
            XCTAssertFalse(english.values.contains { $0.lowercased().contains(word) }, word)
        }
        XCTAssertFalse(plan(["edHistory": "yes"]).showsRewards)
        XCTAssertFalse(plan(["pregnant": "yes"]).showsRewards)
        XCTAssertTrue(plan().showsRewards)
    }

    // MARK: N10 Datenschutz-Datei

    func testPrivacyManifestIsComplete() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let plist = try XCTUnwrap(try PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        let access = try XCTUnwrap(plist["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        let reasons = access.flatMap { $0["NSPrivacyAccessedAPITypeReasons"] as? [String] ?? [] }
        XCTAssertEqual(Set(reasons), ["C617.1", "CA92.1"])
        let collected = try XCTUnwrap(plist["NSPrivacyCollectedDataTypes"] as? [[String: Any]])
        XCTAssertEqual(Set(collected.compactMap { $0["NSPrivacyCollectedDataType"] as? String }),
                       ["NSPrivacyCollectedDataTypePhotosorVideos", "NSPrivacyCollectedDataTypeDeviceID", "NSPrivacyCollectedDataTypeOtherUserContent"])
    }

    // MARK: N11 Acht Sprachen

    func testEightLanguagesAreComplete() throws {
        XCTAssertEqual(Set(Bundle.main.localizations).subtracting(["Base"]), Set(Self.languages))
        let german = try strings("de")
        for language in Self.languages {
            let texts = try strings(language)
            XCTAssertEqual(Set(texts.keys), Set(german.keys), language)
            XCTAssertFalse(texts.values.contains { $0.trimmingCharacters(in: .whitespaces).isEmpty }, language)
            XCTAssertNotNil(try strings(language, "InfoPlist")["NSCameraUsageDescription"], language)
            if language != "de" {
                for key in ["result.open", "care.sglt2", "care.pregnant", "care.ed", "off.body", "welcome.title"] {
                    XCTAssertNotEqual(texts[key], german[key], "\(language): \(key)")
                }
            }
        }
    }

    func testExampleExistsInEveryLanguage() throws {
        var names = Set<String>()
        for language in Self.languages {
            let analysis = try JSONDecoder().decode(KetoAnalysis.self, from: XCTUnwrap(DemoResult.sample(language: language)))
            XCTAssertEqual(analysis.adjustedTotal(applying: [], portion: 1).netCarbs, 46, accuracy: 0.01, language)
            XCTAssertEqual(analysis.adjustedTotal(applying: [0], portion: 1).netCarbs, 9, accuracy: 0.01, language)
            names.insert(analysis.swaps[0].swapTo)
        }
        XCTAssertEqual(names.count, Self.languages.count)
    }

    /// Farbe und Zeichen eines Lebensmittels folgen dem Namen in jeder Sprache.
    func testFoodWordsInEveryLanguage() {
        let salad = ["Gurke", "cucumber", "concombre", "pepino", "cetriolo", "alface", "komkommer", "ogórek"]
        let meat = ["Hähnchen", "chicken", "poulet", "pollo", "manzo", "frango", "gehakt", "kurczak"]
        let cheese = ["Käse", "cheese", "fromage", "queso", "formaggio", "queijo", "kaas", "jajko"]
        for (name, same) in [(salad, "Salat"), (meat, "Huhn"), (cheese, "Halloumi")] {
            for word in name { XCTAssertEqual(Food.hex(for: word), Food.hex(for: same), word) }
        }
        for fish in ["Lachs", "salmon", "saumon", "salmón", "tonno", "salmão", "zalm", "łosoś"] {
            XCTAssertEqual(Food.symbol(for: fish), "fish.fill", fish)
        }
    }

    // MARK: K5 Was mitgeschickt wird, steht da

    func testWelcomeNamesEverythingThatIsSent() throws {
        for word in ["Sprache", "Land", "Geräte", "selbst"] {
            XCTAssertTrue(try XCTUnwrap(strings("de")["welcome.privacy"]).contains(word), word)
        }
        for word in ["language", "country", "device"] {
            XCTAssertTrue(try XCTUnwrap(strings("en")["welcome.privacy"]).contains(word), word)
        }
    }

    // MARK: K8 Neue Auswahl

    func testVegetarianVeganAndGlutenCanBeChosen() {
        XCTAssertTrue(Set(["vegetarian", "vegan", "gluten"]).isSubset(of: AvoidFilter.options))
        XCTAssertTrue(Recipe.questions.contains { $0.id == "avoid" })
    }

    // MARK: Rechenweg in Worten

    func testStepsShowTheHalfRule() {
        let values = LabelValues(kind: .available, carbs: 26, sugarAlcohols: 23)
        let text = values.steps(name: "Maltit")
        for part in ["26", "23 : 2", "Maltit", 14.5.fine] { XCTAssertTrue(text.contains(part), "\(part) fehlt in \(text)") }
    }
}
