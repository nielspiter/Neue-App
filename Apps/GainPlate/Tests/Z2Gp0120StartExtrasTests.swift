import XCTest
import PhotoCore
@testable import GainPlate

/// GP-0120: Seiten „Sprache“ (nach dem Willkommen) und „Wie bist du auf GainPlate gekommen?“ im Fragebogen der neuen
/// Oberfläche, nur Stufe 2. Antworten nur auf dem iPhone, nie an den Vermittler, Plan unverändert, Rücksetzen mit dem
/// Fragebogen.
final class Z2Gp0120StartExtrasTests: XCTestCase {
    private let now = Date(timeIntervalSince1970: 1_800_000_000)
    private var defaults: UserDefaults!
    private var suite: String!

    override func setUp() {
        super.setUp()
        suite = "gp0120.start.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suite)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suite)
        defaults = nil
        super.tearDown()
    }

    private func base(goal: String = NewQuestionnaire.buildRaw, ed: String = "no") -> OnboardingAnswers {
        var values: [String: String] = [
            "goal": goal, "sex": "male", "birthYear": "1990", "height": "180", "weight": "70",
            "activity": "medium", "trainingDays": "4", "edHistory": ed
        ]
        if goal == NewQuestionnaire.buildRaw { values["target"] = "75" }
        if goal == RecompGoal.raw { values["loseHealth"] = LoseHealthCheck.none }
        return OnboardingAnswers(values: values)
    }

    private func withNewAnswers(_ answers: OnboardingAnswers, source: String = "friends") -> OnboardingAnswers {
        var result = answers
        result[Z2StartExtras.languageID] = Z2StartExtras.LanguageChoice.settings
        result[Z2StartExtras.sourceID] = source
        return result
    }

    private func plan(_ input: OnboardingAnswers) -> GainPlan {
        P8Questionnaire.adjust(GainPlan.make(from: NewQuestionnaire.planAnswers(input), now: now), answers: input)
    }

    private func optionIDs(_ question: OnboardingQuestion) -> [String] {
        if case .choice(let list) = question.kind { return list.map(\.id) }
        return []
    }

    private func data(_ answers: OnboardingAnswers) -> Data {
        (try? JSONEncoder().encode(answers)) ?? Data()
    }

    // MARK: Reihenfolge und Art

    func testOrder() {
        let ids: [String] = Recipe.questionsNewSurface.map(\.id)
        func at(_ id: String) -> Int { ids.firstIndex(of: id) ?? -1 }
        // Sprache direkt nach dem Willkommen.
        XCTAssertEqual(ids.first, "welcome")
        XCTAssertEqual(at(Z2StartExtras.languageID), 1)
        // Woher direkt vor der Frage nach anderen Apps.
        XCTAssertEqual(at(Z2StartExtras.sourceID), at(NewQuestionnaire.otherAppsID) - 1)
        // Alte Oberfläche bleibt unverändert.
        let old: [String] = Recipe.questions.map(\.id)
        for id in Z2StartExtras.answerIDs { XCTAssertFalse(old.contains(id), id) }
    }

    func testPagesUseExistingChoiceKind() {
        let language: OnboardingQuestion = Z2StartExtras.languagePage(active: { true }, languageName: "Deutsch")
        XCTAssertEqual(optionIDs(language), [Z2StartExtras.LanguageChoice.keep, Z2StartExtras.LanguageChoice.settings])
        XCTAssertFalse(language.isSkippable)
        let source: OnboardingQuestion = Z2StartExtras.sourcePage(active: { true })
        XCTAssertEqual(optionIDs(source), Z2StartExtras.sourceRaws)
        XCTAssertTrue(source.isSkippable, "Woher ist freiwillig")
        if case .choice(let list) = language.kind {
            XCTAssertTrue(list[0].title.contains("Deutsch"), "Knopf nennt die aktuelle Sprache")
        } else {
            XCTFail("Sprache ist keine Auswahl")
        }
    }

    // MARK: Sichtbarkeit nur Stufe 2

    func testVisibleOnlyOnNewSurfaceStage2() {
        defaults.set(true, forKey: NewSurface.defaultsKey)
        defaults.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertTrue(Z2StartExtras.isActive(defaults: defaults))
        defaults.set(false, forKey: SurfaceStyle.stage2DefaultsKey)
        XCTAssertFalse(Z2StartExtras.isActive(defaults: defaults), "Stufe 1 bleibt ohne die Seiten")
        defaults.set(true, forKey: SurfaceStyle.stage2DefaultsKey)
        defaults.set(false, forKey: NewSurface.defaultsKey)
        XCTAssertFalse(Z2StartExtras.isActive(defaults: defaults))

        for goal in [NewQuestionnaire.buildRaw, "maintain", RecompGoal.raw] {
            for ed in ["no", "yes", "skip"] {
                let answers: OnboardingAnswers = base(goal: goal, ed: ed)
                XCTAssertTrue(Z2StartExtras.languagePage(active: { true }).isVisible(answers))
                XCTAssertTrue(Z2StartExtras.sourcePage(active: { true }, trimmed: { false }).isVisible(answers))
                XCTAssertFalse(Z2StartExtras.sourcePage(active: { true }, trimmed: { true }).isVisible(answers), "GP-0196")
                XCTAssertFalse(Z2StartExtras.languagePage(active: { false }).isVisible(answers))
                XCTAssertFalse(Z2StartExtras.sourcePage(active: { false }).isVisible(answers))
            }
        }
    }

    // MARK: Knopf zu den iPhone-Einstellungen

    func testSettingsOpenOnlyWhenAnswerSwitchesToChange() {
        let empty = Data()
        let keep: OnboardingAnswers = OnboardingAnswers(values: [Z2StartExtras.languageID: Z2StartExtras.LanguageChoice.keep])
        let change: OnboardingAnswers = OnboardingAnswers(values: [Z2StartExtras.languageID: Z2StartExtras.LanguageChoice.settings])
        XCTAssertTrue(Z2StartExtras.opensSettings(old: empty, new: data(change), active: true))
        XCTAssertTrue(Z2StartExtras.opensSettings(old: data(keep), new: data(change), active: true))
        // Weitere Antworten danach öffnen die Einstellungen nicht noch einmal.
        var later: OnboardingAnswers = change
        later["goal"] = NewQuestionnaire.buildRaw
        XCTAssertFalse(Z2StartExtras.opensSettings(old: data(change), new: data(later), active: true))
        XCTAssertFalse(Z2StartExtras.opensSettings(old: empty, new: data(keep), active: true))
        XCTAssertFalse(Z2StartExtras.opensSettings(old: data(change), new: empty, active: true), "Rücksetzen öffnet nichts")
        XCTAssertFalse(Z2StartExtras.opensSettings(old: empty, new: data(change), active: false), "Stufe 1: nie")
    }

    func testOpenerReadsTheCoreStorage() throws {
        let saved: OnboardingAnswers = OnboardingStore.load()
        defer { OnboardingStore.save(saved) }
        let answers: OnboardingAnswers = withNewAnswers(base())
        OnboardingStore.save(answers)
        let stored: Data = try XCTUnwrap(UserDefaults.standard.data(forKey: Z2StartExtras.coreAnswersKey))
        XCTAssertEqual(Z2StartExtras.decode(stored), answers)
    }

    // MARK: Nur auf dem iPhone, Plan unverändert

    func testNewAnswersDoNotChangeThePlan() {
        for goal in [NewQuestionnaire.buildRaw, "maintain", RecompGoal.raw] {
            let without: OnboardingAnswers = base(goal: goal)
            for source in Z2StartExtras.sourceRaws {
                XCTAssertEqual(plan(withNewAnswers(without, source: source)), plan(without), "Ziel \(goal)")
            }
        }
    }

    func testNoRequestToTheProxyCarriesTheAnswers() {
        // Alles, was die App neben Foto oder Text an den Vermittler gibt (Datenblatt in APP.md).
        var contexts: [[String: String]] = [
            Recipe.analysisContext(remainingKcal: 900, remainingProtein: 60),
            Recipe.analysisContext(remainingKcal: 900, remainingProtein: 60, isText: true),
            OwnFoodPhoto.analysisContext(),
            RecipeLink.analysisContext(),
            LeftoverPhoto.context
        ]
        for mode in PhotoMode.allCases {
            contexts.append(Recipe.analysisContext(mode: mode))
            contexts.append(Recipe.analysisContext(mode: mode, isText: true))
        }
        let answerValues: Set<String> = Set(Z2StartExtras.sourceRaws + [Z2StartExtras.LanguageChoice.keep,
                                                                         Z2StartExtras.LanguageChoice.settings])
        for context in contexts {
            for id in Z2StartExtras.answerIDs { XCTAssertNil(context[id], id) }
            for value in context.values { XCTAssertFalse(answerValues.contains(value), value) }
        }
    }

    func testHonestAboutTheOwnBackup() throws {
        // Der Text nennt die eigene Sicherung (sie nimmt alle Fragebogen-Antworten mit) und die iPhone-Sicherung
        // (UserDefaults sind darin enthalten); keine Aussage „nur auf dem iPhone“.
        XCTAssertTrue(BackupSettings.includes(Z2StartExtras.coreAnswersKey))
        for language in ["de", "en"] {
            let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                     subdirectory: nil, localization: language))
            let table = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String])
            let sub: String = table["gp120.source.sub"] ?? ""
            XCTAssertTrue(sub.contains(language == "de" ? "Sicherung" : "backup"), sub)
            XCTAssertTrue(sub.contains(language == "de" ? "nie gesendet" : "never sent"), sub)
            XCTAssertTrue(sub.contains(language == "de" ? "iCloud- oder Computer-Sicherung" : "iCloud or computer backups"), sub)
            XCTAssertFalse(sub.contains(language == "de" ? "nur in einer Sicherung" : "only included"), sub)
        }
    }

    // MARK: Rücksetzen

    func testResetClearsNewAnswers() {
        let saved: OnboardingAnswers = OnboardingStore.load()
        let stageKeys: [String] = ["core.stage", "core.onboarding.index"]
        let savedStage: [String: Any] = Dictionary(uniqueKeysWithValues: stageKeys.compactMap { key in
            UserDefaults.standard.object(forKey: key).map { (key, $0) }
        })
        defer {
            OnboardingStore.save(saved)
            for (key, value) in savedStage { UserDefaults.standard.set(value, forKey: key) }
        }
        OnboardingStore.save(withNewAnswers(base()))
        for id in Z2StartExtras.answerIDs { XCTAssertNotNil(OnboardingStore.load()[id], id) }
        // „Fragen neu beantworten“ und „Alles löschen“ rufen `core.resetOnboarding()`, das `OnboardingStore.reset()` nutzt.
        OnboardingStore.reset()
        for id in Z2StartExtras.answerIDs { XCTAssertNil(OnboardingStore.load()[id], id) }
        XCTAssertNil(UserDefaults.standard.data(forKey: Z2StartExtras.coreAnswersKey))
    }

    // MARK: Texte

    func testTextsInBothLanguagesHonestWithoutNumbers() throws {
        let keys: [String] = ["gp120.lang.title", "gp120.lang.sub", "gp120.lang.keep", "gp120.lang.change",
                              "gp120.lang.change.sub", "gp120.source.title", "gp120.source.sub"]
            + Z2StartExtras.sourceRaws.map { "gp120.source.\($0)" }
        for language in ["de", "en"] {
            let url = try XCTUnwrap(Bundle.main.url(forResource: "Localizable", withExtension: "strings",
                                                     subdirectory: nil, localization: language))
            let table = try XCTUnwrap(NSDictionary(contentsOf: url) as? [String: String])
            for key in keys {
                let text: String = table[key] ?? ""
                XCTAssertFalse(text.isEmpty, "\(language) fehlt: \(key)")
                XCTAssertNil(text.rangeOfCharacter(from: .decimalDigits), text)
                XCTAssertFalse(text.contains("ca."), text)
                XCTAssertTrue(NoLoseAdvertisingTests.loseHits(text).isEmpty, text)
            }
        }
    }
}
