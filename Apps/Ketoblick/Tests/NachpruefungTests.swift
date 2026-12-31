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
                    "activity": "medium", "sglt2": "no", "insulin": "no", "pressure": "no", "kidney": "no", "pregnant": "no", "edHistory": "no"]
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
        XCTAssertTrue(ids.contains("insulin") && ids.contains("pressure"), "Drei getrennte Fragen")
        XCTAssertFalse(ids.contains("meds"), "Keine Sammelfrage mehr")
        XCTAssertTrue(ids.contains("kidney"))
        let sglt2 = Recipe.questions.first { $0.id == "sglt2" }
        XCTAssertTrue(sglt2?.subtitle?.contains("Jardiance") ?? false, "Namen, die auf der Packung stehen")
        XCTAssertTrue(Recipe.questions.first { $0.id == "insulin" }?.subtitle?.contains("Xultophy") ?? false, "Insulin mit GLP-1")
        for language in Self.languages {
            let texts = try strings(language)
            let question = try XCTUnwrap(texts["q.sglt2.sub"]).lowercased()
            // Die Beispiele heißen in jeder Sprache fast gleich (pl: „kanagliflozyna“).
            for name in ["dapaglifloz", "empaglifloz"] { XCTAssertTrue(question.contains(name), "\(language): \(name)") }
            XCTAssertTrue(try XCTUnwrap(texts["care.sglt2"]).contains("SGLT2"), language)
            XCTAssertNotEqual(texts["care.sglt2"], texts["care.insulin"], language)
            XCTAssertNotEqual(texts["care.insulin"], texts["care.pressure"], language)
            XCTAssertTrue(try XCTUnwrap(texts["q.insulin.sub"]).lowercased().contains("insulin"), language)
        }
        let german = try strings("de")
        XCTAssertTrue(try XCTUnwrap(german["care.sglt2"]).contains("Ketoazidose"))
        XCTAssertTrue(try XCTUnwrap(german["care.sglt2"]).contains("Notfall"))
        XCTAssertTrue(try XCTUnwrap(german["care.insulin"]).contains("Unterzucker"))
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

    // MARK: M1 Medikamente: was die KI bekommt, was die Mitteilungen sagen

    func testRiskyMedicationSendsNoLimit() {
        for changes in [["sglt2": "yes"], ["sglt2": "unsure"], ["insulin": "yes"], ["insulin": "unsure"]] {
            let sent = Recipe.scanConfig(remainingNetCarbs: 20, plan: plan(changes)).context()
            XCTAssertNil(sent["style"], "\(changes)")
            XCTAssertNil(sent["remaining_net_carbs"], "\(changes)")
        }
        var agreed = plan(["insulin": "yes"])
        agreed.practiceLimit = 120
        let sent = Recipe.scanConfig(remainingNetCarbs: 90, plan: agreed).context()
        XCTAssertEqual(sent["remaining_net_carbs"], "90")
        XCTAssertNil(sent["style"], "Kein „strict keto“ mit Insulin")
    }

    /// Mitteilungen sind für alle gleich: Sie dürfen deshalb nie eine Grenze, ein Urteil oder einen Tausch nennen.
    func testRemindersNameNoLimitAndNoVerdict() throws {
        let words = ["de": ["passt", "grenze", "budget", "tausch"], "en": ["fit", "limit", "budget", "swap"], "fr": ["limite", "budget", "échange"],
                     "es": ["límite", "cabe", "cambio"], "it": ["limite", "budget", "scambi"], "pt": ["limite", "cabe", "troca"],
                     "nl": ["grens", "past", "budget", "ruil"], "pl": ["limit", "mieści", "zamian"]]
        for language in Self.languages {
            let texts = try strings(language)
            for key in ["rem.lunch", "rem.dinner", "rem.week"] {
                let text = try XCTUnwrap(texts[key]).lowercased()
                XCTAssertFalse(text.contains(where: \.isNumber), "\(language) \(key)")
                for word in words[language] ?? [] { XCTAssertFalse(text.contains(word), "\(language) \(key): \(word)") }
            }
        }
    }

    func testStoredPlanFromTheOldQuestionIsStrictUntilAnswered() {
        let defaults = UserDefaults.standard
        let kept = (defaults.data(forKey: "keto.plan"), defaults.data(forKey: "keto.limits"))
        defer {
            defaults.set(kept.0, forKey: "keto.plan")
            defaults.set(kept.1, forKey: "keto.limits")
        }
        // Gestern galten 20 g; der gespeicherte Plan kennt nur die Sammelfrage.
        var old = plan()
        old.medsCaution = true
        old.insulin = nil
        old.pressure = nil
        var limits = BudgetHistory()
        limits.set(20, from: "2026-12-01")
        defaults.set(try? JSONEncoder().encode(old), forKey: "keto.plan")
        defaults.set(try? JSONEncoder().encode(limits), forKey: "keto.limits")
        let store = PlanStore()
        XCTAssertNil(store.limit)
        XCTAssertNil(store.limits.limit(on: DayKey.key(.now)))
        XCTAssertNil(store.shownLimits.limit(on: "2026-12-05"), "Auch frühere Tage ohne Urteil")
        XCTAssertFalse(store.allowsSwaps || store.showsRewards)
        store.plan = old.answering(["sglt2": "no", "insulin": "no", "pressure": "yes"], stored: OnboardingAnswers())
        XCTAssertEqual(store.limit, 20)
        XCTAssertEqual(store.limits.limit(on: "2026-12-05"), 20, "Die alten Tage behalten ihre Grenze")
    }

    // MARK: K16 Kein grauer Knopf ohne Erklärung

    func testEveryReasonHasAText() throws {
        for language in Self.languages {
            let texts = try strings(language)
            for reason in LabelEntry.Problem.allCases.map(\.rawValue) + ["name"] {
                XCTAssertNotNil(texts["manual.missing.\(reason)"], "\(language) \(reason)")
            }
        }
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
                       ["NSPrivacyCollectedDataTypePhotosorVideos", "NSPrivacyCollectedDataTypeDeviceID", "NSPrivacyCollectedDataTypeOtherUserContent",
                        // Keto-Stil, Rest-Budget und was jemand nicht isst (z. B. Gluten).
                        "NSPrivacyCollectedDataTypeHealth"])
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

    /// Der Satz zur ärztlichen Hilfe ist in jeder Sprache da und steht für sich, ohne die Beruhigung daneben.
    func testWarningIsItsOwnSentenceInEveryLanguage() throws {
        let words = ["de": "Erbrechen", "en": "vomit", "fr": "vomissements", "es": "vómitos", "it": "vomito", "pt": "vómitos", "nl": "braken", "pl": "wymiotach"]
        for language in Self.languages {
            let texts = try strings(language), word = try XCTUnwrap(words[language])
            XCTAssertTrue(try XCTUnwrap(texts[FirstDays.warning]).contains(word), language)
            for key in ["plan.first.1", "plan.first.common", "tip.start", "tip.start.common"] {
                XCTAssertFalse(try XCTUnwrap(texts[key], "\(language) \(key)").contains(word), "\(language) \(key)")
            }
        }
    }

    // MARK: FM1 und FM2 Kurzer Fragebogen

    /// Körperwerte nur beim Abnehmen, Schutzfragen immer, die letzte Frage ist eine echte Frage: Danach kommt der Plan.
    func testQuestionnaireIsShortAndKeepsEveryProtection() {
        for goal in KetoPlan.Goal.offered { for sex in [nil, "female", "male", "other"] as [String?] {
            var answers = OnboardingAnswers(values: ["goal": goal.rawValue])
            answers["sex"] = sex
            let shown = Recipe.questions.filter { $0.isVisible(answers) }
            let body = goal == .lose ? ["height", "weight"] : []
            XCTAssertEqual(shown.map(\.id), ["style", "goal", "birthYear"] + body + ["sglt2", "insulin", "pressure", "kidney", "pregnant", "edHistory", "avoid"])
        } }
        XCTAssertEqual(Recipe.config.minimumAge, 18)
    }

    /// Unter der letzten Frage steht der Preis: nie unter einer Schutzfrage, egal was geantwortet wurde.
    func testLastQuestionIsNeutralForEveryAnswer() {
        for goal in KetoPlan.Goal.offered { for changes in [[:], ["sglt2": "yes"], ["insulin": "unsure"], ["insulin": "other"], ["pressure": "yes"],
                                                          ["kidney": "yes"], ["pregnant": "yes"], ["edHistory": "yes"], ["edHistory": "skip"]] as [[String: String]] {
            var answers = OnboardingAnswers(values: ["goal": goal.rawValue, "style": "strict", "birthYear": "1985", "sglt2": "no", "insulin": "no",
                                                     "pressure": "no", "kidney": "no", "pregnant": "no", "edHistory": "no"])
            for (id, value) in changes { answers[id] = value }
            let shown = Recipe.questions.filter { $0.isVisible(answers) }
            XCTAssertEqual(shown.last?.id, "avoid", "\(changes)")
            XCTAssertEqual(shown.filter { $0.id == "avoid" }.count, 1, "\(changes)")
            XCTAssertFalse(Recipe.requiredQuestions.contains(shown.last?.id ?? ""))
            XCTAssertEqual(shown.last?.subtitle != nil, KetoPlan.make(from: answers).allowsSwaps, "Tausche nur versprechen, wenn es sie gibt: \(changes)")
        } }
    }

    /// Mitten im alten Fragebogen aktualisiert: Keine Schutzfrage fällt aus.
    func testResumingNeverSkipsAProtectionQuestion() {
        var answers = OnboardingAnswers(values: ["goal": "energy", "style": "strict", "birthYear": "1985", "sglt2": "no"])
        XCTAssertEqual(Recipe.resumeIndex(saved: 9, answers: answers), 4, "Weiter bei Insulin")
        XCTAssertEqual(Recipe.resumeIndex(saved: 2, answers: answers), 2, "Nie nach vorn")
        // Früher stand der Jahrgang eine Stelle später.
        XCTAssertEqual(Recipe.resumeIndex(saved: 3, answers: OnboardingAnswers(values: ["goal": "energy", "style": "strict", "avoid": "none"])), 2)
        for id in Recipe.requiredQuestions { answers[id] = answers[id] ?? "no" }
        XCTAssertEqual(Recipe.resumeIndex(saved: 9, answers: answers), 9)
    }

    // MARK: M2 Bezahlseite je Plan

    /// Jede Antwort-Kombination, jeder Satz der Seite, jede Sprache: Ohne Tausche steht nichts von Tauschen und nichts von „passt“.
    func testPaywallPromisesOnlyWhatThePlanGives() throws {
        let words = ["de": ["tausch", "passt", "statt"], "en": ["swap", "fit", "before you eat", "instead"], "fr": ["échang", "rentre", "au lieu"],
                     "es": ["cambi", "cabe", "en lugar"], "it": ["scambi", "ci sta", "entra", "al posto"], "pt": ["troca", "cabe", "em vez"],
                     "nl": ["wissel", "past", "in plaats"], "pl": ["zamian", "mieści", "przed jedzeniem", "zamiast"]]
        let steps = ["de": "tausch", "en": "swap", "fr": "échang", "es": "cambi", "it": "scambi", "pt": "troca", "nl": "wissel", "pl": "zamian"]
        let texts = try Dictionary(uniqueKeysWithValues: Self.languages.map { ($0, try strings($0)) })
        var pages: [(PaywallText, [String])] = []
        for sglt2 in ["no", "yes", "unsure"] { for insulin in ["no", "other", "yes", "unsure"] { for pressure in ["no", "yes", "unsure"] {
            for pregnant in ["no", "yes"] { for agreed in [nil, 120] as [Double?] {
                var plan = plan(["sglt2": sglt2, "insulin": insulin, "pressure": pressure, "pregnant": pregnant])
                plan.practiceLimit = agreed
                let swaps = sglt2 == "no" && pregnant == "no" && ["no", "other"].contains(insulin)
                XCTAssertEqual(PaywallText(plan: plan).showsSwapExample, swaps)
                if !swaps { pages.append((PaywallText(plan: plan), ScanSteps.keys(plan: plan))) }
            } }
        } } }
        var old = plan()
        old.sglt2 = nil
        pages.append((PaywallText(plan: old), ScanSteps.keys(plan: old)))
        for language in Self.languages {
            let table = try XCTUnwrap(texts[language])
            for (page, scan) in pages {
                for key in page.all {
                    let text = try XCTUnwrap(table[key], "\(language) \(key)").lowercased()
                    for word in try XCTUnwrap(words[language]) { XCTAssertFalse(text.contains(word), "\(language) \(key): \(word)") }
                }
                for key in scan { XCTAssertFalse(try XCTUnwrap(table[key]).lowercased().contains(XCTUnwrap(steps[language])), "\(language) \(key)") }
            }
            // Gegenprobe: Die Wortliste greift bei der vollen Seite.
            let full = try PaywallText(plan: plan()).all.map { try XCTUnwrap(table[$0]).lowercased() }.joined(separator: " ")
            for word in try XCTUnwrap(words[language]) { XCTAssertTrue(full.contains(word), "\(language): \(word)") }
        }
    }

    // MARK: M3, K19, K20

    /// K22: jeder Ort, an dem Werte stehen, zeigt den Dosis-Satz. Wann er gilt, prüft `LogicTests` für jede Antwort.
    func testEveryPlaceWithValuesShowsTheDoseSentence() throws {
        let views = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Sources/Views")
        func part(_ file: String, from start: String, to end: String) throws -> String {
            let text = try String(contentsOf: views.appendingPathComponent(file), encoding: .utf8)
            let from = try XCTUnwrap(text.range(of: start), "\(file): \(start)")
            let rest = text[from.upperBound...]
            return String(rest[..<(rest.range(of: end)?.lowerBound ?? rest.endIndex)])
        }
        let shown = "if planStore.showsDoseWarning { DoseWarning()"
        XCTAssertTrue(try part("KetoResultView.swift", from: "private var content", to: "private var isBlocked").contains(shown), "Ergebnis")
        XCTAssertTrue(try part("WeekView.swift", from: "private var filled", to: "// MARK").contains(shown), "Tagebuch")
        XCTAssertTrue(try part("WeekView.swift", from: "struct MonthView", to: "// MARK").contains(shown), "Monat")
        XCTAssertTrue(try part("WeekView.swift", from: "ShareLink(", to: "RoundGlyph").contains("plan: planStore.plan, doseText: T(\"care.dose\")"), "Teilen")
        XCTAssertTrue(try part("KetoComponents.swift", from: "private var carbSection", to: "footer:")
            .contains("if planStore.showsDoseWarning { Text(T(\"care.dose\"))"), "Selbst eintragen")
        let card = try part("KetoComponents.swift", from: "struct PlanCautions", to: "struct DoseWarning")
        XCTAssertEqual(card.components(separatedBy: "T(\"care.dose\")").count - 1, 2, "Karte zu Insulin und Karte zur offenen Frage")
        for file in ["TodayView.swift", "KetoPlanView.swift"] {
            XCTAssertTrue(try part(file, from: "var body", to: "// MARK").contains("PlanCautions(plan: plan)"), file)
        }
    }

    func testDoseSentenceAndMedicineNamesInEveryLanguage() throws {
        for language in Self.languages {
            let table = try strings(language)
            XCTAssertTrue(try XCTUnwrap(table["care.dose"]).lowercased().contains("insulin"), language)
            let question = try XCTUnwrap(table["q.insulin.sub"])
            XCTAssertTrue(question.contains("GLP-1") && question.lowercased().contains("metform"), language)
            XCTAssertTrue(question.contains(try XCTUnwrap(table["q.meds.other"])), "Die Frage nennt die Antwort wörtlich: \(language)")
            XCTAssertTrue(question.contains(try XCTUnwrap(table["q.meds.unsure"])), language)
            XCTAssertTrue(question.contains(try XCTUnwrap(table["q.meds.yes"])), language)
            XCTAssertEqual(question.components(separatedBy: "%@").count, 2, "Platz für Suliqua und Xultophy: \(language)")
            let brands = try XCTUnwrap(table["q.sglt2.brands"])
            XCTAssertEqual(brands.components(separatedBy: "%@").count, 3, language)
            XCTAssertTrue(brands.lowercased().contains("metform"), language)
        }
    }

    // MARK: Rechenweg in Worten

    func testStepsShowTheHalfRule() {
        let values = LabelValues(kind: .available, carbs: 26, sugarAlcohols: 23)
        let text = values.steps(name: "Maltit")
        for part in ["26", "23 : 2", "Maltit", 14.5.fine] { XCTAssertTrue(text.contains(part), "\(part) fehlt in \(text)") }
    }
}
