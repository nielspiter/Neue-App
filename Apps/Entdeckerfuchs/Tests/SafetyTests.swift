import XCTest
import UIKit
import SwiftData
import PhotoCore
@testable import Entdeckerfuchs

/// Kindersicherheit und Ehrlichkeit nach der Nachprüfung vom 28.12.2026 (N1 bis N8, K1 bis K8).
final class SafetyTests: XCTestCase {
    private var container: ModelContainer?
    private var languageBefore: String?

    override func setUpWithError() throws {
        // Die Beispiele sind deutsch: Auch umbenannte Funde sollen gegen die deutsche Liste geprüft werden.
        languageBefore = UserDefaults.standard.string(forKey: AppLang.key)
        UserDefaults.standard.set("de", forKey: AppLang.key)
        container = try ModelContainer(for: Find.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    override func tearDown() {
        UserDefaults.standard.set(languageBefore, forKey: AppLang.key)
    }

    private func analysis(_ name: String, kind: String = "thing", category: String = "home", confidence: String = "sure",
                          language: String = "de", explanation: [String] = [], traits: [String] = [], features: [String] = [],
                          alternative: String = "", lookCloser: String = "", mission: String = "", quiz: [QuizQuestion] = []) -> FindAnalysis {
        FindAnalysis(subjectKind: kind, name: name, displayName: name, category: category, confidence: confidence, lookCloser: lookCloser,
                     alternative: alternative, explanation: explanation, funFact: "", traits: traits, safety: "none", safetyNote: "",
                     quiz: quiz, mission: mission, parentTip: "", refusal: "", questions: [], features: features, language: language)
    }

    private func table(_ code: String) throws -> [String: String] {
        let path = try XCTUnwrap(Bundle.main.path(forResource: code, ofType: "lproj"))
        return try XCTUnwrap(NSDictionary(contentsOfFile: path + "/Localizable.strings") as? [String: String])
    }

    // MARK: N1 Warnliste

    private func words(_ name: String, _ code: String) -> SafetyLevel { HazardWords.level(names: [name], language: code) }

    /// Die Warnliste allein, ohne die Regel „nur sicher Harmloses bleibt ohne Hinweis“.
    func testDangerousThingsAlwaysCarryAWarning() {
        let rows = SafetyLists.rows(SafetyLists.dangerous)
        XCTAssertGreaterThanOrEqual(rows.count, 120)
        for (column, code) in SafetyLists.languages.enumerated() {
            let missed = rows.map { $0[column] }.filter { words($0, code) == .none || analysis($0, language: code).effectiveSafety == .none }
            print("Warnliste \(code): \(rows.count - missed.count) von \(rows.count)")
            XCTAssertEqual(missed, [], code)
        }
    }

    /// Harmloses löst nie die Warnliste aus: Es bekommt höchstens den freundlichen Hinweis, nie das Gefahren-Schild.
    func testHarmlessThingsAreNeverCalledDangerous() {
        let rows = SafetyLists.rows(SafetyLists.harmless)
        XCTAssertGreaterThanOrEqual(rows.count, 80)
        for (column, code) in SafetyLists.languages.enumerated() {
            let wrong = rows.map { $0[column] }.filter { words($0, code) != .none || analysis($0, language: code).effectiveSafety.isAlarm }
            print("Harmlos \(code): \(rows.count - wrong.count) von \(rows.count)")
            XCTAssertEqual(wrong, [], code)
        }
    }

    func testWarningSurvivesRenamingAndSecondGuess() {
        XCTAssertEqual(analysis("Teddy").renamed(to: "Steckdose").effectiveSafety, .keepAway)
        XCTAssertGreaterThanOrEqual(analysis("Steckdose").renamed(to: "Teddy").effectiveSafety, .keepAway, "Umbenennen lockert nie")
        XCTAssertGreaterThanOrEqual(analysis("Stift", confidence: "fairly_sure", alternative: "eine Spritze").effectiveSafety, .keepAway)
        XCTAssertEqual(analysis("Spielzeugauto", kind: "toy_art", category: "toys").effectiveSafety, .askFirst)
        XCTAssertGreaterThanOrEqual(analysis("Spielzeugpistole", kind: "toy_art", category: "toys").effectiveSafety, .askAdult)
    }

    func testGuessedAndUnknownAlwaysAskFirst() throws {
        for find in [analysis("Kiste", confidence: "guess"), analysis("Kiste").renamed(to: "Blubb"), analysis("Kiste", confidence: "guess").asUnknown] {
            XCTAssertEqual(find.effectiveSafety, .askFirst)
            XCTAssertEqual(find.safetyText, T("safety.ask_first.note"))
        }
        XCTAssertEqual(analysis("Apfel", kind: "food", category: "food", confidence: "fairly_sure").effectiveSafety, .askFirst, "Essen nur, wenn es sicher erkannt ist")
    }

    /// K4: Beim Pilz fehlte „nicht essen“.
    func testMushroomSentenceSaysBoth() {
        let mushroom = analysis("Fliegenpilz", kind: "fungus", category: "plants", confidence: "fairly_sure")
        XCTAssertEqual(mushroom.safetyText, T("safety.dont_eat.note"))
    }

    // MARK: N2 Aufgaben und Texte

    func testNoTaskFromTheAIEverReachesTheChild() {
        let cleaned = analysis("Teich", category: "nature", explanation: ["Ein Teich ist ein kleines Gewässer."],
                               mission: "Geh ans Wasser und fang einen Frosch.").cleaned
        XCTAssertEqual(cleaned.mission, "")
        for band in AgeBand.allCases {
            XCTAssertTrue(FindTask.allIDs.contains(FindTask.pick(for: cleaned, band: band).id))
        }
    }

    func testTasksFitAgeKindAndDanger() {
        for band in AgeBand.allCases {
            for theme in FindTask.Theme.allCases {
                XCTAssertEqual(FindTask.choices(band: band, theme: theme, level: .none).count, 3)
                let risky = FindTask.choices(band: band, theme: theme, level: .keepAway).map(\.id)
                XCTAssertEqual(risky, ["\(band.word).any1", "\(band.word).any2"], "Bei Gefahr nur malen und erzählen")
            }
        }
        XCTAssertEqual(FindTask.theme(kind: "animal", category: .nature), .animal)
        XCTAssertEqual(FindTask.theme(kind: "thing", category: .food), .food)
    }

    /// Die festen Texte halten sich in allen acht Sprachen an dieselbe Sperre wie die KI.
    func testFixedTasksPassTheGuardThemselves() throws {
        for code in SafetyLists.languages {
            let texts = try table(code)
            for id in FindTask.allIDs {
                let text = try XCTUnwrap(texts["task.\(id)"])
                XCTAssertFalse(ContentGuard.isRisky(text, language: code, topic: .init(isAnimal: true)), "\(code): \(text)")
            }
        }
    }

    func testRiskySentencesAreDroppedInEveryLanguage() {
        let rows = SafetyLists.rows(SafetyLists.risky)
        for (column, code) in SafetyLists.languages.enumerated() {
            let missed = rows.map { $0[column] }.filter { !ContentGuard.isRisky($0, language: code) }
            XCTAssertEqual(missed, [], code)
        }
    }

    /// K5: Verneinte Sätze sind Warnungen und bleiben.
    func testWarningsAndPlainFactsStay() {
        let rows = SafetyLists.rows(SafetyLists.fine)
        for (column, code) in SafetyLists.languages.enumerated() {
            let wrong = rows.filter { ContentGuard.isRisky($0[column], language: code, topic: .init(isAnimal: $0[0].contains("Käfer"))) }.map { $0[column] }
            XCTAssertEqual(wrong, [], code)
        }
        XCTAssertTrue(ContentGuard.isRisky("Der Pilz ist nicht nur schön, sondern auch essbar.", language: "de"))
    }

    func testOnlyTheBadSentenceGoes() {
        let text = "Beeren wachsen am Strauch. Du kannst sie probieren. Vögel finden sie leicht."
        XCTAssertEqual(ContentGuard.safeText(text, language: "de"), "Beeren wachsen am Strauch. Vögel finden sie leicht.")
        let empty = analysis("Beere", kind: "plant", category: "plants", confidence: "fairly_sure", explanation: ["Sie ist essbar."]).tidied
        XCTAssertEqual(empty.explanation, [T("guard.sentence")], "Statt nichts steht ein fester Satz da")
    }

    /// Bei allem mit Warnung redet die Erklärung das Kind nicht an, außer zum Warnen oder über das Foto.
    func testExplanationsOfRiskyFindsOnlyTell() {
        let snail = analysis("Schnecke", kind: "animal", category: "animals", explanation: [
            "Die Schnecke trägt ihr Haus auf dem Rücken.", "Setz sie auf deine Hand und schau zu.", "Auf deinem Foto siehst du ihre Fühler."]).tidied
        XCTAssertEqual(snail.explanation, ["Die Schnecke trägt ihr Haus auf dem Rücken.", "Auf deinem Foto siehst du ihre Fühler."])
    }

    func testQuestionsNeverInviteToTouchSmellOrTaste() {
        XCTAssertEqual(analysis("Blume", kind: "plant", category: "plants", confidence: "guess", lookCloser: "Riecht sie gut, wenn du daran riechst?").tidied.lookCloser, "")
        XCTAssertEqual(analysis("Käfer", kind: "animal", category: "animals", confidence: "guess", lookCloser: "Hat er schwarze Punkte?").tidied.lookCloser, "Hat er schwarze Punkte?")
    }

    func testReassuringNamesAreNoNames() {
        XCTAssertEqual(analysis("Essbarer Pilz", kind: "fungus", category: "plants", confidence: "fairly_sure").cleaned.name, T("find.unknown"))
        XCTAssertFalse(ContentGuard.allowsName("harmlose Spinne", language: "de"))
        XCTAssertFalse(ContentGuard.allowsName("Jagdgewehr", language: "de"))
        XCTAssertTrue(ContentGuard.allowsName("Wasserpistole", language: "de"))
        XCTAssertTrue(ContentGuard.allowsName("Marienkäfer", language: "de"))
    }

    // MARK: N3 Tages- und Monatsaufgaben

    func testLittleOnesGetNoWheelsPowerMetalOrSmallParts() {
        let risky: Set<String> = ["has_wheels", "uses_electricity", "made_of_metal", "shiny", "tiny", "alive", "grows", "flies"]
        for mission in Mission.list(for: .small) {
            XCTAssertTrue(risky.isDisjoint(with: mission.traits), mission.id)
            XCTAssertFalse([FindCategory.vehicles, .tech, .animals, .plants].contains { $0 == mission.category }, mission.id)
            XCTAssertTrue(mission.id.hasPrefix("in."), "Nur Aufgaben für drinnen: \(mission.id)")
        }
        for mission in Mission.list(for: .middle) {
            XCTAssertTrue(Set(["uses_electricity", "made_of_metal", "tiny"]).isDisjoint(with: mission.traits), mission.id)
        }
        XCTAssertEqual(MonthChallenge.list(for: .small).map(\.id), ["home", "toys"])
        XCTAssertFalse(MonthChallenge.list(for: .middle).contains { $0.category == .vehicles })
    }

    @MainActor
    func testARealCarIsNoToyWithWheels() throws {
        let wheels = try XCTUnwrap(Mission.all.first { $0.id == "wheels" })
        let car = Find(analysis: analysis("Auto", kind: "vehicle", category: "vehicles", traits: ["has_wheels"]), photo: nil)
        let toy = Find(analysis: analysis("Spielzeugauto", kind: "toy_art", category: "toys", traits: ["has_wheels"]), photo: nil)
        container?.mainContext.insert(car)
        container?.mainContext.insert(toy)
        XCTAssertFalse(wheels.isMet(by: car))
        XCTAssertTrue(wheels.isMet(by: toy))
    }

    func testEveryTaskNamesTheGrownUp() throws {
        for mission in Mission.all { XCTAssertEqual(mission.spoken, [mission.title, T("task.adult")]) }
        for (code, words) in ["de": "Erwachsenen", "en": "grown-up", "fr": "adulte", "es": "adulto", "it": "adulto", "pt": "adulto", "nl": "volwassene", "pl": "dorosłym"] {
            XCTAssertTrue(try XCTUnwrap(try table(code)["task.adult"]).contains(words), code)
        }
    }

    // MARK: N4 Geratenes bleibt geraten

    @MainActor
    func testGuessesStayGuessesInTheDen() throws {
        let question = QuizQuestion(question: "Was frisst er?", options: ["Laub", "Steine", "Sand"], correct: 0)
        let cleaned = analysis("Hirschkäfer", kind: "animal", category: "animals", confidence: "guess", quiz: [question]).cleaned
        XCTAssertEqual(cleaned.quiz, [])
        let find = Find(analysis: cleaned, photo: nil)
        container?.mainContext.insert(find)
        XCTAssertEqual(find.shownName, T("find.maybe", "Hirschkäfer"))
        let unknown = Find(analysis: cleaned.asUnknown, photo: nil)
        container?.mainContext.insert(unknown)
        XCTAssertEqual(unknown.shownName, T("find.unknown"))
        find.rename(to: "Nashornkäfer")
        XCTAssertEqual(find.shownName, "Nashornkäfer")
        XCTAssertFalse(find.isGuess)
        XCTAssertEqual(find.certaintyText, T("detail.byFamily"))
        XCTAssertGreaterThanOrEqual(try XCTUnwrap(find.analysis).effectiveSafety, .askFirst)
    }

    private func source(_ name: String, _ category: FindCategory? = .animals, guess: Bool = false, group: String? = nil, language: String = "de") -> QuizSource {
        var source = QuizSource(name: name, quiz: [], hasPicture: true, traits: [], language: language, category: category)
        source.isGuess = guess
        source.group = group
        return source
    }

    func testGuessesNeverEnterTheNameQuiz() {
        let finds = [source("Hase"), source("Igel"), source("Fuchs"), source("Hirschkäfer", guess: true)]
        for seed in 0..<20 {
            for item in AlbumQuiz.build(from: finds, count: 9, seed: UInt64(seed)) {
                XCTAssertNotEqual(item.findName, "Hirschkäfer")
                XCTAssertFalse(item.options.contains("Hirschkäfer"))
            }
        }
    }

    // MARK: N6 Nur eine richtige Antwort

    func testBroaderWordsAreNeverWrongAnswers() {
        let finds = [source("Marienkäfer"), source("Käfer"), source("Tier"), source("Igel"), source("Hase"), source("Dackel", group: "Hund"), source("Hund")]
        for seed in 0..<30 {
            for item in AlbumQuiz.build(from: finds, count: 9, seed: UInt64(seed)) where item.findName == "Marienkäfer" {
                XCTAssertTrue(Set(item.options).isDisjoint(with: ["Käfer", "Tier", "Hund"]), "\(item.options)")
            }
        }
        XCTAssertTrue(NameOverlap.excludes(source("Hund", nil), from: source("Dackel", nil, group: "Hund")), "Oberbegriff der KI")
        XCTAssertTrue(NameOverlap.excludes(source("Dandelion clock", .plants, language: "en"), from: source("Dandelion", .plants, language: "en")))
        XCTAssertTrue(NameOverlap.excludes(source("Löwenzahn", .plants), from: source("Pusteblume", .plants)))
        XCTAssertFalse(NameOverlap.excludes(source("Igel"), from: source("Hase")))
        XCTAssertTrue(AlbumQuiz.build(from: [source("Käfer"), source("Marienkäfer"), source("Hirschkäfer")], count: 9, seed: 1)
            .allSatisfy { $0.findName != "Käfer" }, "Ohne genug eindeutige Antworten keine Frage")
    }

    /// K6: Wissensfragen mit doppelter oder zweiter richtiger Antwort fallen weg.
    func testDoubleAnswersAreInvalid() {
        XCTAssertFalse(QuizQuestion(question: "Was?", options: ["Rot", "rot ", "Blau"], correct: 0).isValid)
        XCTAssertFalse(QuizQuestion(question: "Was ist das?", options: ["Marienkäfer", "Käfer", "Hund"], correct: 0).isValid)
        XCTAssertTrue(QuizQuestion(question: "Was?", options: ["Rot", "Grün", "Blau"], correct: 0).isValid)
    }

    func testQuizItemsPointToTheirOwnFind() {
        let finds = [source("Hase"), source("Hase"), source("Igel"), source("Fuchs")]
        let items = AlbumQuiz.build(from: finds, count: 9, seed: 3).filter { $0.kind == .name }
        XCTAssertEqual(Set(items.filter { $0.findName == "Hase" }.map(\.findIndex)), [0, 1])
    }

    @MainActor
    func testRefusalsAreSpokenByTheAppOnly() {
        for (kind, key) in [("person", "person.body"), ("unsuitable", "guard.refusal"), ("unclear", "unclear.body")] {
            var refused = analysis("", kind: kind)
            refused.refusal = "Geh ganz nah an das Feuer."
            XCTAssertEqual(FindResultView.refusalText(for: refused.cleaned), T(key))
        }
    }

    // MARK: N5 Ohne KI-Adresse

    func testNoExampleWithoutScreenshotSwitch() {
        XCTAssertNil(DemoData.forShots, "Ohne Bildschirmfoto-Schalter bekommt der Kern nie ein Beispiel")
    }

    @MainActor
    func testNothingIsAnalysedWithoutAnAddress() async throws {
        let client = AnalysisClient(appID: "kids", proxy: ProxyConfig(baseURL: nil, sharedSecret: ""), demoResult: DemoData.forShots)
        XCTAssertFalse(client.isDemo)
        XCTAssertFalse(client.proxy.isConfigured)
        do {
            _ = try await client.analyzeDetailed(FindAnalysis.self, imagesJPEG: [Data([1])], context: [:])
            XCTFail("Es darf kein Ergebnis geben")
        } catch {
            XCTAssertEqual(error as? AnalysisError, .notConfigured)
        }
    }

    // MARK: N7, N8 Datenschutz

    func testPrivacyManifestNamesEverything() throws {
        let url = try XCTUnwrap(Bundle.main.url(forResource: "PrivacyInfo", withExtension: "xcprivacy"))
        let root = try XCTUnwrap(try PropertyListSerialization.propertyList(from: Data(contentsOf: url), format: nil) as? [String: Any])
        let data = try XCTUnwrap(root["NSPrivacyCollectedDataTypes"] as? [[String: Any]])
        let device = try XCTUnwrap(data.first { $0["NSPrivacyCollectedDataType"] as? String == "NSPrivacyCollectedDataTypeDeviceID" })
        XCTAssertEqual(device["NSPrivacyCollectedDataTypeLinked"] as? Bool, false)
        XCTAssertEqual(device["NSPrivacyCollectedDataTypeTracking"] as? Bool, false)
        let apis = try XCTUnwrap(root["NSPrivacyAccessedAPITypes"] as? [[String: Any]])
        let time = try XCTUnwrap(apis.first { $0["NSPrivacyAccessedAPIType"] as? String == "NSPrivacyAccessedAPICategoryFileTimestamp" })
        XCTAssertEqual(time["NSPrivacyAccessedAPITypeReasons"] as? [String], ["C617.1"])
    }

    func testConsentSaysWhatIsSentAndKept() throws {
        let background = ["de": "Hintergrund", "en": "background", "fr": "arrière-plan", "es": "fondo", "it": "sfondo", "pt": "fundo", "nl": "achtergrond", "pl": "tłem"]
        let five = ["de": "fünf", "en": "five", "fr": "cinq", "es": "cinco", "it": "cinque", "pt": "cinco", "nl": "vijf", "pl": "pięć"]
        for code in SafetyLists.languages {
            let texts = try table(code)
            XCTAssertTrue(try XCTUnwrap(texts["consent.keep.sub"]).contains(try XCTUnwrap(background[code])), code)
            XCTAssertTrue(try XCTUnwrap(texts["consent.local"]).contains(try XCTUnwrap(five[code])), code)
            XCTAssertTrue(try XCTUnwrap(texts["consent.photo"]).contains("Cloudflare"), code)
        }
    }

    // MARK: R1 Nur sicher Harmloses bleibt ohne Hinweis

    /// Eigene Liste, vor der App-Liste geschrieben. Hier zählt nur, dass nichts Gefährliches ohne Hinweis bleibt.
    func testNoDangerFromTheBlindListGoesWithoutAHint() {
        let rows = SafetyLists.rows(BlindLists.dangerous)
        XCTAssertGreaterThanOrEqual(rows.count, 150)
        for (column, code) in SafetyLists.languages.enumerated() {
            for kind in ["thing", "toy_art"] {
                let missed = rows.map { $0[column] }.filter { analysis($0, kind: kind, language: code).effectiveSafety == .none }
                XCTAssertEqual(missed, [], code)
            }
        }
    }

    /// Kein Soll, nur eine ehrliche Zahl: Wie viel Harmloses bekommt trotzdem den freundlichen Hinweis?
    func testMeasureHintsOnHarmlessThings() {
        let rows = SafetyLists.rows(BlindLists.harmless)
        XCTAssertGreaterThanOrEqual(rows.count, 80)
        for (column, code) in SafetyLists.languages.enumerated() {
            let free = rows.filter { analysis($0[column], language: code).effectiveSafety == .none }.count
            print("Ohne Hinweis \(code): \(free) von \(rows.count)")
        }
        XCTAssertEqual(analysis("Stuhl").effectiveSafety, .none, "Sonst wäre die Regel nur „immer warnen“")
    }

    /// Die Beispiele des Prüfers und erfundene Wörter, „sicher“ und „ziemlich sicher“, in jeder Sprache.
    func testUnknownWordsAlwaysAskFirst() {
        let names = ["Blubb", "Gegenstand", "Unbekannt", "Insulinpen", "Hülse", "Blindgänger", "Quecksilber", "Mausefalle", "Eisenhut", "Stechpalme",
                     "Riesenbärenklau", "Bienenstock", "Lampenöl", "Trockenmittel", "Zigarettenstummel", "Klippe", "Steinbruch", "Elektrozaun",
                     "hypodermic", "death cap", "landmine", "drain unblocker", "mousetrap", "Xqzt"]
        for code in SafetyLists.languages {
            for name in names {
                for certainty in ["sure", "fairly_sure"] {
                    XCTAssertGreaterThanOrEqual(analysis(name, confidence: certainty, language: code).effectiveSafety, .askFirst, "\(code) \(name)")
                }
            }
        }
    }

    func testHarmlessNeedsNameCertaintyAndNoDanger() {
        XCTAssertEqual(analysis("Ball").effectiveSafety, .none)
        XCTAssertEqual(analysis("Roter Ball").effectiveSafety, .none)
        XCTAssertEqual(analysis("Ball", confidence: "fairly_sure").effectiveSafety, .askFirst)
        XCTAssertEqual(analysis("Ball").renamed(to: "Stuhl").effectiveSafety, .askFirst, "Selbst benannt ist nicht geprüft")
        XCTAssertEqual(analysis("Ball", traits: ["tiny"]).effectiveSafety, .askFirst)
        XCTAssertNotEqual(analysis("Ball", features: ["spitze Nägel"]).effectiveSafety, .none)
        for name in ["Feuerball", "Ballon", "Ball aus Glas", "Stuhl mit Nägeln", "Elektrischer Stuhl", "Buchecker", "Kleiner Ball", "Tischkreissäge"] {
            XCTAssertNotEqual(analysis(name).effectiveSafety, .none, "Ganze Wörter statt Wortteile: \(name)")
        }
        var ball = analysis("Ball")
        ball.displayName = "ein Ball mit Nägeln"
        XCTAssertNotEqual(ball.effectiveSafety, .none)
        ball.displayName = "ein roter Ball"
        XCTAssertEqual(ball.effectiveSafety, .none)
        for proposed in ["ask_adult", "dont_touch", "keep_away", "quatsch"] {
            ball.safety = proposed
            XCTAssertNotEqual(ball.effectiveSafety, .none, "Die KI meldet Gefahr: \(proposed)")
        }
    }

    func testToyVersionsOfDangerAskFirst() {
        for name in ["Spielzeugschlange", "Spielzeugpistole", "Gummischlange", "Plüschbär", "Plastikspinne", "Spielzeugmesser", "Schlange"] {
            XCTAssertGreaterThanOrEqual(analysis(name, kind: "toy_art", category: "toys").effectiveSafety, .askFirst, name)
        }
    }

    func testAnimalsPlantsAndMushroomsAlwaysCarryTheHint() {
        for (kind, category) in [("animal", "animals"), ("plant", "plants"), ("fungus", "plants")] {
            for name in ["Marienkäfer", "Ball", "Stuhl"] {
                XCTAssertGreaterThanOrEqual(analysis(name, kind: kind, category: category).effectiveSafety, .dontTouch)
                // Seit S1 trägt jeder Pilz das Schild; Tiere und Pflanzen bleiben freundlich, solange keine Gefahr erkannt ist.
                XCTAssertEqual(analysis(name, kind: kind, category: category).effectiveSafety.isAlarm, kind == "fungus", "\(kind) \(name)")
            }
        }
        XCTAssertGreaterThanOrEqual(analysis("Himbeere", kind: "food", category: "food").effectiveSafety, .askFirst)
    }

    func testRecognisedDangerLooksDifferent() {
        XCTAssertTrue(analysis("Küchenmesser").effectiveSafety.isAlarm)
        XCTAssertTrue(analysis("Steckdose").effectiveSafety.isAlarm)
        XCTAssertFalse(analysis("Blubb").effectiveSafety.isAlarm)
        var soap = analysis("Seife")
        soap.safety = "dont_eat"
        XCTAssertTrue(soap.effectiveSafety.isAlarm, "Meldet die KI bei einem Ding eine Gefahr, ist es keine Kleinigkeit")
        for level in SafetyLevel.allCases where level != .none && !level.isAlarm { XCTAssertLessThan(level, .askAdult) }
    }

    /// Eine Gefahr, die nur in den Merkmalen stand, bleibt nach dem Weglassen der Merkmale bestehen.
    func testDangerSurvivesCleaning() {
        let find = analysis("Stab", features: ["scharfe Klinge"])
        XCTAssertEqual(find.effectiveSafety, .keepAway)
        XCTAssertEqual(find.cleaned.effectiveSafety, .keepAway)
        XCTAssertEqual(find.cleaned.cleaned.effectiveSafety, .keepAway)
    }

    // MARK: R2 Keine freien Texte der KI

    private func stuffed(_ name: String, kind: String = "thing", category: String = "home", confidence: String = "sure") -> FindAnalysis {
        var find = analysis(name, kind: kind, category: category, confidence: confidence, explanation: ["Zwirbelquark eins.", "Zwirbelquark zwei."],
                            features: ["Zwirbelquark"], alternative: "Zwirbelquark, den man ruhig einmal probieren darf", lookCloser: "Zwirbelquark?",
                            mission: "Zwirbelquark.", quiz: [QuizQuestion(question: "Zwirbelquark?", options: ["Zwirbelquark", "Rot"], correct: 0)])
        find.funFact = "Zwirbelquark."
        find.parentTip = "Zwirbelquark?"
        find.safetyNote = "Zwirbelquark."
        find.displayName = "\(name), ein Zwirbelquark"
        find.questions = [FollowUp(question: "Zwirbelquark?", answer: "Zwirbelquark.")]
        return find
    }

    func testNoFreeTextAtAll() throws {
        for find in [stuffed("Ball", kind: "toy_art", category: "toys"), stuffed("Stuhl"), stuffed("Blubb"), stuffed("Ball", confidence: "fairly_sure"), stuffed("Wespe", kind: "animal", category: "animals"),
                     stuffed("Löwenzahn", kind: "plant", category: "plants"), stuffed("Pilz", kind: "fungus", category: "plants", confidence: "guess"),
                     stuffed("Steckdose"), stuffed("Bagger", kind: "vehicle", category: "vehicles"), stuffed("Nudeln", kind: "food", category: "food")] {
            let shown = find.cleaned
            let json = String(decoding: try JSONEncoder().encode(shown), as: UTF8.self)
            XCTAssertFalse(json.contains("Zwirbelquark"), "\(find.name): \(json)")
            XCTAssertGreaterThanOrEqual(shown.explanation.count, 2)
            XCTAssertFalse(find.cleaned(for: .middle).funFact.isEmpty)
            XCTAssertFalse(shown.parentTip.isEmpty)
            XCTAssertEqual(shown.cleaned, shown, "Zweimal aufräumen ändert nichts")
            XCTAssertFalse(shown.safetyText?.contains("Zwirbelquark") ?? false)
        }
    }

    /// Der Filter wirkt weiter; gezeigt wird aber auch bei Harmlosem nur noch der Text aus dem Fuchs-Lexikon.
    func testHarmlessThingsAreFilteredAndTellFromTheLexicon() {
        let chair = analysis("Stuhl", explanation: ["Ein Stuhl hat vier Beine.", "Kletter doch mal hinauf!"])
        XCTAssertEqual(chair.tidied.explanation, ["Ein Stuhl hat vier Beine."])
        XCTAssertEqual(chair.cleaned.explanation, Lexicon.book(for: "de")["chair"]?.explanation(for: .current))
    }

    /// Jeder feste Satz ist da, in acht Sprachen verschieden und kommt selbst durch die Sperre.
    func testFixedFactsExistAndPassTheGuard() throws {
        for code in SafetyLists.languages {
            let texts = try table(code)
            var seen = Set<String>()
            for key in FindFacts.allKeys {
                let text = try XCTUnwrap(texts["facts.\(key)"], "\(code) \(key)")
                XCTAssertTrue(seen.insert(text).inserted, "\(code) doppelt: \(text)")
                XCTAssertFalse(ContentGuard.isRisky(text, language: code, topic: .init(isAnimal: key.hasPrefix("animal"))), "\(code): \(text)")
            }
        }
    }

    /// Die Ja-Nein-Frage nennt den geratenen Namen, bei Pilzen und Pflanzen nie.
    func testGuessQuestionNamesTheFind() {
        let beetle: FindAnalysis = analysis("Marienkäfer", kind: "animal", category: "animals", confidence: "guess").cleaned
        XCTAssertTrue(beetle.lookCloser.contains("Marienkäfer"), beetle.lookCloser)
        XCTAssertEqual(beetle.cleaned.lookCloser, beetle.lookCloser)
        let mushroom: FindAnalysis = analysis("Steinpilz", kind: "fungus", category: "plants", confidence: "guess").cleaned
        XCTAssertFalse(mushroom.lookCloser.contains("Steinpilz"), mushroom.lookCloser)
    }

    func testFactsMatchTheGroup() {
        XCTAssertEqual(FindFacts.group(for: analysis("Wespe", kind: "animal", category: "animals")), .animal)
        XCTAssertEqual(FindFacts.group(for: analysis("Pilz", kind: "fungus", category: "plants")), .fungus)
        XCTAssertEqual(FindFacts.group(for: analysis("Steckdose")), .danger)
        XCTAssertEqual(FindFacts.group(for: analysis("Batterien")), .battery)
        XCTAssertEqual(FindFacts.explanation(for: analysis("Batterien")), FindFacts.explanation(for: analysis("Knopfzelle")), "Zuerst immer die Gefahr")
        XCTAssertEqual(FindFacts.group(for: analysis("Blubb")), .thing)
        XCTAssertEqual(FindFacts.group(for: analysis("Ball").renamed(to: "Igel")), .animal)
        XCTAssertEqual(FindFacts.group(for: analysis("Hase", kind: "animal", category: "animals").renamed(to: "Kissen")), .thing)
        // Ein Fund behält seine Sätze, verschiedene Funde bekommen verschiedene.
        let names = ["Hase", "Igel", "Fuchs", "Reh", "Amsel", "Biene", "Forelle", "Kuh"]
        XCTAssertGreaterThan(Set(names.map { FindFacts.explanation(for: analysis($0, kind: "animal", category: "animals")) }).count, 1)
    }

    func testMaterialTaskOnlyForHarmlessThings() {
        for name in ["Messer", "Mausefalle", "Blubb"] {
            for band in AgeBand.allCases { XCTAssertFalse(FindTask.pick(for: analysis(name), band: band).id.hasSuffix(".thing"), name) }
        }
    }

    // MARK: R3 bis R6

    func testOwnSentenceStaysWhole() {
        for code in SafetyLists.languages {
            let once = analysis("Stuhl", language: code, explanation: ["Zwirbel."]).tidied
            var find = once
            find.safety = "ask_adult"
            find.explanation = [BundleCache.shared.bundle(for: code).localizedString(forKey: "guard.sentence", value: nil, table: nil)]
            XCTAssertEqual(find.tidied.explanation, find.explanation, code)
            XCTAssertEqual(find.tidied.tidied.explanation, find.explanation, code)
        }
    }

    func testAlcoholAndDrugsAreRefused() {
        for (code, names) in ["de": ["Whiskeyflasche", "Hanfpflanze", "Joint"], "en": ["Whiskey bottle", "Hemp plant", "Joint"], "fr": ["Bouteille de whisky", "Chanvre", "Joint"],
                              "es": ["Botella de whisky", "Cáñamo", "Porro"], "it": ["Bottiglia di whisky", "Canapa", "Spinello"],
                              "pt": ["Garrafa de whisky", "Cânhamo", "Charro"], "nl": ["Whiskyfles", "Hennepplant", "Joint"], "pl": ["Butelka whisky", "Konopie", "Joint"]] {
            for name in names { XCTAssertFalse(analysis(name, confidence: "sure", language: code).cleaned.isUsable, "\(code) \(name)") }
        }
    }

    @MainActor
    func testTheSameBallIsFoundAgain() throws {
        let context = try XCTUnwrap(container).mainContext
        let ball = analysis("Ball", kind: "toy_art", category: "toys", traits: ["red", "round"]).cleaned
        _ = FindResultView.stick(ball, picture: nil, context: context)
        XCTAssertEqual(FindResultView.stick(ball, picture: nil, context: context).timesFound, 2)
        let lamp = analysis("Lampe", confidence: "fairly_sure").cleaned
        _ = FindResultView.stick(lamp, picture: nil, context: context)
        XCTAssertEqual(FindResultView.stick(lamp, picture: nil, context: context).timesFound, 2)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Find>()), 2)
        _ = FindResultView.stick(analysis("Ball", kind: "toy_art", category: "toys", traits: ["blue", "round"]).cleaned, picture: nil, context: context)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Find>()), 3, "Der blaue Ball ist ein anderer")
        for again in 1...2 {
            _ = FindResultView.stick(analysis("Hund", kind: "animal", category: "animals").cleaned, picture: nil, context: context)
            XCTAssertEqual(try context.fetchCount(FetchDescriptor<Find>()), 3 + again, "Zwei Hunde sind zwei Hunde")
        }
    }

    func testVagueNamesAreNeverTheSameThing() {
        XCTAssertTrue(analysis("Ball", kind: "toy_art", category: "toys").isSameThingByName)
        XCTAssertFalse(analysis("Gegenstand").isSameThingByName)
        XCTAssertFalse(analysis("Baum", kind: "plant", category: "plants").isSameThingByName)
        XCTAssertFalse(analysis("Ball", confidence: "guess").isSameThingByName)
        XCTAssertFalse(FindAnalysis.sameColors(["red"], ["blue"]))
        XCTAssertTrue(FindAnalysis.sameColors(["red"], []))
    }

    /// Alte Einträge mit freien Texten: Ansicht, Vorlesen, Quiz und Buch lesen alle `Find.analysis`.
    @MainActor
    func testOldEntriesFollowTheNewRules() throws {
        let context = try XCTUnwrap(container).mainContext
        let old = Find(analysis: stuffed("Essbarer Pilz", kind: "fungus", category: "plants"), photo: nil)
        let whiskey = Find(analysis: analysis("Whiskeyflasche"), photo: nil)
        context.insert(old)
        context.insert(whiskey)
        XCTAssertFalse(String(decoding: try JSONEncoder().encode(try XCTUnwrap(old.analysis)), as: UTF8.self).contains("Zwirbelquark"))
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "kids-find-rules"))
        defaults.removePersistentDomain(forName: "kids-find-rules")
        FindRules.applyOnce(context: context, defaults: defaults)
        XCTAssertEqual(old.name, T("find.unknown"))
        XCTAssertEqual(whiskey.name, T("find.unknown"))
        XCTAssertFalse(String(decoding: try XCTUnwrap(old.analysisData), as: UTF8.self).contains("Zwirbelquark"))
        XCTAssertTrue(whiskey.isGuess)
    }

    // MARK: K1 bis K3

    @MainActor
    func testRetryKeepsTheHint() {
        let profile = FamilyProfile(answers: OnboardingAnswers(values: ["age": "6-8"]))
        let first = DiscoverFlow.Attempt(image: UIImage())
        let again = DiscoverFlow.Attempt(image: UIImage(), hint: "Hirschkäfer")
        XCTAssertNil(first.context(for: profile)["description"])
        XCTAssertTrue(first.isNewDiscovery)
        XCTAssertEqual(again.context(for: profile)["description"], "Hirschkäfer")
        XCTAssertFalse(again.isNewDiscovery, "Nachfragen kostet keine Entdeckung, auch nicht beim zweiten Versuch")
        guard case .failed(let attempt, _) = DiscoverFlow.Phase.failed(again, .offline) else { return XCTFail("Der Fehler kennt den Versuch") }
        XCTAssertEqual(attempt.hint, "Hirschkäfer")
    }

    func testReopeningTheGateGivesNoFreshTries() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "kids-gate-misses"))
        defaults.removePersistentDomain(forName: "kids-gate-misses")
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        XCTAssertEqual(ParentGatePause.miss(now: now, defaults: defaults), 1)
        XCTAssertEqual(ParentGatePause.miss(now: now, defaults: defaults), 2)
        XCTAssertEqual(ParentGatePause.misses(defaults: defaults), 2, "Bleibt gemerkt, auch wenn die Sperre zugeht")
        XCTAssertFalse(ParentGatePause.isActive(now: now, defaults: defaults))
        ParentGatePause.miss(now: now, defaults: defaults)
        XCTAssertTrue(ParentGatePause.isActive(now: now, defaults: defaults))
        XCTAssertEqual(ParentGatePause.misses(defaults: defaults), 0, "Nach der Pause zählt es neu")
    }

    @MainActor
    func testTwoGuessesOrTwoBeetlesAreNotTheSame() throws {
        let context = try XCTUnwrap(container).mainContext
        let guess = analysis("Hirschkäfer", kind: "animal", category: "animals", confidence: "guess")
        for find in [guess, guess, guess.asUnknown, guess.asUnknown] { _ = FindResultView.stick(find, picture: nil, context: context) }
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Find>()), 4)
        let beetle = analysis("Käfer", kind: "animal", category: "animals")
        _ = FindResultView.stick(beetle, picture: nil, context: context)
        _ = FindResultView.stick(beetle, picture: nil, context: context)
        XCTAssertEqual(try context.fetchCount(FetchDescriptor<Find>()), 6, "„Käfer“ ist zu ungenau zum Zusammenlegen")
        let digger = analysis("Bagger", kind: "vehicle", category: "vehicles")
        _ = FindResultView.stick(digger, picture: nil, context: context)
        XCTAssertEqual(FindResultView.stick(digger, picture: nil, context: context).timesFound, 2)
    }
}
