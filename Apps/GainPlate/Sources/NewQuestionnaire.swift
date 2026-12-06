import Foundation
import PhotoCore

/// Paket P6 des Neuaufbaus: kurzer Fragebogen der neuen Oberfläche, eine Frage je Seite.
/// Reihenfolge: Start, Ziel (Aufbauen, Halten, Körperumbau; mit Stufe 2 dazu Abnehmen, GP-0115), Mut-Seite (GP-0114),
/// Geschlecht, Geburtsjahr (ab 18), Größe, Gewicht, Zielgewicht (Aufbauen und Abnehmen), Alltag, Training, Tempo (nur
/// Aufbauen, mit Folge je Stufe), andere Apps und Hindernisse (GP-0114), Ernährungsform, Wünsche, Gesundheit (Körperumbau und Abnehmen), Essstörungs-Frage, Apple Health
/// (GP-0114, nur wenn Health da ist und kein Schutzfall gilt). Danach folgen wie bisher die Zustimmung zur KI-Auswertung und der fertige Plan (Kern, `CoreRoot`).
/// Der Kern bleibt unverändert; die Rechnung bleibt `GainPlan.make` (keine neue Mathematik).
/// Weggefallen (Standard, wenn nicht beantwortet): Appetit (Plan wie „mittel“), Trainingsart (Plan wie bisher),
/// Trainingserfahrung (Standard 1,8 g Eiweiß je kg, keine Änderung an Überschuss und Tempo), Eiweiß-Vorliebe (Standard).
enum NewQuestionnaire {
    /// Antwort „Aufbauen“ im neuen Fragebogen; wird vor der Planrechnung zu einem der drei Aufbau-Wege (`planAnswers`).
    static let buildRaw = "build"
    static let paceID = "pace"
    static let dietID = "diet"
    static let wishesID = "wishes"
    static let dietRaws: [String] = ["classic", "pescetarian", "vegetarian", "vegan"]
    static let wishRaws: [String] = ["healthier", "energy", "routine", "strength"]

    // MARK: GP-0114: Seiten wie beim ersten Start von Cal AI, nur mit vorhandenen Fragearten des Kerns.
    // Die Antworten liegen wie alle anderen nur in `OnboardingStore` auf dem iPhone und ändern den Plan nicht.
    // „Fragen neu beantworten“ und „Alles löschen“ setzen sie über `core.resetOnboarding()` mit zurück.
    static let motivationID = "motivation"
    static let otherAppsID = "otherApps"
    static let hurdlesID = "hurdles"
    static let healthID = "healthConnect"
    static let hurdleRaws: [String] = ["time", "complicated", "appetite", "whatToEat", "results"]
    /// Neue Antworten dieses Pakets (die Mut-Seite hat keine Antwort).
    static let gp0114AnswerIDs: [String] = [otherAppsID, hurdlesID, healthID]

    enum HealthChoice {
        static let connect = "connect"
        static let later = "later"
    }

    /// Seite „Apple Health verbinden“: dieselbe Regel wie das bisherige Angebot nach dem Fragebogen
    /// (`P8Start.offersHealth`): nur wenn Health auf dem Gerät da ist, noch nichts eingeschaltet ist und kein Schutzfall gilt
    /// (niedriger BMI aus Größe und Gewicht, Essstörungs-Antwort „ja“ oder „möchte ich nicht sagen“).
    static func showsHealthPage(_ answers: OnboardingAnswers, available: Bool, anyOn: Bool) -> Bool {
        guard available, !anyOn else { return false }
        return P8Start.offersHealth(plan: GainPlan.make(from: planAnswers(answers)), available: available, anyOn: anyOn)
    }

    /// Die Antwort steuert den vorhandenen Weg (`P8StartSteps`, `HealthStartOfferView`): „Verbinden“ zeigt nach den
    /// Grundlagen die Health-Seite, die gleich Apples Erlaubnis-Abfrage startet; „Später“ überspringt sie. Ohne Antwort
    /// (alte Oberfläche, Seite nicht gezeigt) bleibt alles wie bisher.
    static func applyHealthChoice(_ answers: OnboardingAnswers, defaults: UserDefaults = .standard) {
        switch answers[healthID] {
        case HealthChoice.connect: defaults.set(false, forKey: P8Start.healthAskedKey)
        case HealthChoice.later: defaults.set(true, forKey: P8Start.healthAskedKey)
        default: break
        }
    }

    /// Nach „Verbinden“ im Fragebogen startet die Health-Seite die Abfrage selbst (kein zweites Tippen auf „Verbinden“).
    static func connectsHealthRightAway(_ answers: OnboardingAnswers) -> Bool { answers[healthID] == HealthChoice.connect }

    static var motivationPage: OnboardingQuestion {
        OnboardingQuestion(
            id: motivationID, title: T("nq114.motivation.title"), subtitle: T("nq114.motivation.sub"),
            kind: .info(systemImage: "hand.thumbsup", bullets: [
                T("nq114.motivation.b1"), T("nq114.motivation.b2"), T("nq114.motivation.b3"), T("nq114.motivation.b4")
            ])
        )
    }

    static var otherAppsPage: OnboardingQuestion {
        OnboardingQuestion(
            id: otherAppsID, title: T("nq114.apps.title"), subtitle: T("nq114.apps.sub"),
            kind: .choice([
                OnboardingOption("yes", title: T("nq114.apps.yes"), systemImage: "checkmark"),
                OnboardingOption("no", title: T("nq114.apps.no"), systemImage: "xmark")
            ]),
            isSkippable: true
        )
    }

    static var hurdlesPage: OnboardingQuestion {
        OnboardingQuestion(
            id: hurdlesID, title: T("nq114.hurdles.title"), subtitle: T("nq114.hurdles.sub"),
            kind: .multiChoice([
                OnboardingOption("time", title: T("nq114.hurdles.time"), systemImage: "clock"),
                OnboardingOption("complicated", title: T("nq114.hurdles.complicated"), systemImage: "questionmark.circle"),
                OnboardingOption("appetite", title: T("nq114.hurdles.appetite"), systemImage: "fork.knife"),
                OnboardingOption("whatToEat", title: T("nq114.hurdles.whatToEat"), systemImage: "takeoutbag.and.cup.and.straw"),
                OnboardingOption("results", title: T("nq114.hurdles.results"), systemImage: "chart.line.flattrend.xyaxis")
            ]),
            isSkippable: true
        )
    }

    static func healthPage(available: @escaping () -> Bool = { HealthBridge.isAvailable },
                           anyOn: @escaping () -> Bool = { HealthSettings.anyOn }) -> OnboardingQuestion {
        OnboardingQuestion(
            id: healthID, title: T("p8.health.title"), subtitle: T("nq114.health.sub"),
            kind: .choice([
                OnboardingOption(HealthChoice.connect, title: T("p8.health.connect"), systemImage: "heart.text.square"),
                OnboardingOption(HealthChoice.later, title: T("p8.health.later"), systemImage: "clock.arrow.circlepath")
            ]),
            isVisible: { answers in showsHealthPage(answers, available: available(), anyOn: anyOn()) }
        )
    }

    static func dietTitle(_ raw: String) -> String {
        switch raw {
        case "pescetarian": return T("nq41.diet.pescetarian")
        case "vegetarian": return T("nq41.diet.vegetarian")
        case "vegan": return T("nq41.diet.vegan")
        default: return T("nq41.diet.classic")
        }
    }

    static func wishTitle(_ raw: String) -> String {
        switch raw {
        case "energy": return T("nq41.wish.energy")
        case "routine": return T("nq41.wish.routine")
        case "strength": return T("nq41.wish.strength")
        default: return T("nq41.wish.healthier")
        }
    }

    /// D44: Wunsch an- oder abwählen, gespeichert wie die Mehrfachwahl im Fragebogen (mit Komma, feste Reihenfolge).
    static func toggledWishes(_ current: [String], _ id: String) -> String? {
        var set: Set<String> = Set(current)
        if set.contains(id) { set.remove(id) } else { set.insert(id) }
        let ordered: [String] = wishRaws.filter { set.contains($0) }
        return ordered.isEmpty ? nil : ordered.joined(separator: ",")
    }

    enum Pace: String, CaseIterable {
        case slow, standard, fast

        /// Aufbau-Weg des bestehenden Plans mit demselben Überschuss und Tempo (`GainPlan.make`: 300 kcal und 0,25 kg,
        /// 375 kcal und 0,3 kg, 450 kcal und 0,4 kg je Woche).
        var planGoal: String {
            switch self {
            case .slow: return "muscle"
            case .standard: return "both"
            case .fast: return "gain"
            }
        }
    }

    /// Nicht gestellte Fragen mit ihrem Standard in der Rechnung. Wer sie ausdrücklich so beantwortet, bekommt denselben
    /// Plan (Test). Die Trainingserfahrung fehlt hier mit Absicht: ohne Antwort gilt `TrainingExperience.baseline`
    /// (gleich wie „1 bis 2 Jahre“), im Plan bleibt sie dann leer.
    static let droppedDefaults: [String: String] = [
        "appetite": "sometimes",
        P8Questionnaire.trainingTypeID: P8Questionnaire.TrainingType.strength.rawValue,
        P8Questionnaire.proteinPreferenceID: P8Questionnaire.ProteinPreference.standard.rawValue
    ]

    /// Antworten für `GainPlan.make`: „Aufbauen“ wird je nach Tempo zu einem Aufbau-Weg, alles andere bleibt, wie es ist.
    /// Ohne Tempo-Antwort gilt „standard“.
    static func planAnswers(_ answers: OnboardingAnswers) -> OnboardingAnswers {
        guard answers["goal"] == buildRaw else { return answers }
        var result: OnboardingAnswers = answers
        let pace: Pace = Pace(rawValue: answers[paceID] ?? "") ?? .standard
        result["goal"] = pace.planGoal
        return result
    }

    // MARK: GP-0115: Ziel „Abnehmen“ (Inhaber 6.12.2026, Cal-AI-Gleichstand)
    // Nur hier im Fragebogen der neuen Oberfläche mit Stufe 2. `LoseRules.released` bleibt aus: alte Oberfläche, Stufe 1,
    // Definieren und das von Hand gesetzte Ziel unter dem Verbrauch bleiben unverändert. Die Rechnung und alle Grenzen
    // sind die vorhandenen (`GainPlan.make`, `LoseRules`, `KcalFloor`, `TargetWeightGuard`): ab 18 (Altersgrenze des
    // Fragebogens), Start erst ab BMI 20, darunter und in jedem Schutzfall (Essstörungs-Antwort „ja“ oder „möchte ich
    // nicht sagen“, BMI unter 17,5) oder mit „Etwas davon trifft zu“ wird daraus Halten.
    static let loseRaw = "lose"

    /// Abnehmen im neuen Fragebogen anbieten: neue Oberfläche und Stufe 2 (nie den Schlüssel roh lesen).
    static func offersLose(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Zielgewicht beim Abnehmen: vorgeschlagen 5 kg unter dem Gewicht, nie unter BMI 18,5 (`LoseRules.clampTarget`).
    static func defaultTarget(_ answers: OnboardingAnswers) -> Double {
        let weight: Double = answers.double("weight") ?? 65
        guard answers["goal"] == loseRaw else { return weight + 5 }
        return LoseRules.clampTarget(weight - 5, weight: weight, heightCm: answers.double("height") ?? 175)
    }

    static var goalOptions: [OnboardingOption] { goalOptions(lose: offersLose()) }

    static func goalOptions(lose: Bool) -> [OnboardingOption] {
        var options: [OnboardingOption] = [
            OnboardingOption(buildRaw, title: T("nq6.goal.build"), subtitle: T("nq6.goal.build.sub"), systemImage: "arrow.up.right"),
            OnboardingOption("maintain", title: T("all1.q.goal.maintain"), subtitle: T("all1.q.goal.maintain.sub"),
                             systemImage: "equal"),
            OnboardingOption(RecompGoal.raw, title: T("recomp.q.title"), subtitle: T("recomp.q.sub"),
                             systemImage: "figure.strengthtraining.traditional")
        ]
        if lose {
            options.append(OnboardingOption(loseRaw, title: T("all1.q.goal.lose"), subtitle: T("all1.q.goal.lose.sub"),
                                            systemImage: "arrow.down.right"))
        }
        return options
    }

    static var questions: [OnboardingQuestion] { questions(lose: offersLose()) }

    static func questions(lose: Bool) -> [OnboardingQuestion] {
        let buildOnly: (OnboardingAnswers) -> Bool = { answers in answers["goal"] == buildRaw }
        // GP-0115: Zielgewicht auch beim Abnehmen; Tempo bleibt nur beim Aufbauen (Abnehmen: vorhandenes Standard-Tempo,
        // unter BMI 22 gedrosselt, `GainPlan.make`).
        let withTarget: (OnboardingAnswers) -> Bool = { answers in answers["goal"] == buildRaw || answers["goal"] == loseRaw }
        return [
            Recipe.questions[0],
            OnboardingQuestion(id: "goal", title: T("q.goal.title"), kind: .choice(goalOptions(lose: lose))),
            // GP-0114: Mut-Seite nach dem Ziel. Ohne Zahlen, ohne Versprechen, ohne Gewicht und Ziel: Die Essstörungs-Frage
            // kommt erst am Ende, die Seite muss darum auch im Schutzfall passen.
            motivationPage,
            OnboardingQuestion(
                id: "sex", title: T("q.sex.title"), subtitle: T("q.sex.sub"),
                kind: .choice([
                    OnboardingOption("male", title: T("q.sex.male")),
                    OnboardingOption("female", title: T("q.sex.female")),
                    OnboardingOption("other", title: T("q.sex.other"))
                ])
            ),
            OnboardingQuestion(id: "birthYear", title: T("q.birth.title"), subtitle: T("q.birth.sub"), kind: .birthYear),
            OnboardingQuestion(
                id: "height", title: T("q.height.title"),
                kind: .number(unit: "cm", range: 140...220, step: 1, defaultValue: { answers in
                    answers["sex"] == "female" ? 167 : answers["sex"] == "male" ? 180 : 173
                })
            ),
            OnboardingQuestion(
                id: "weight", title: T("q.weight.title"), subtitle: T("q.weight.sub"),
                kind: .number(unit: "kg", range: 35...180, step: 0.5, defaultValue: { answers in
                    answers["sex"] == "female" ? 55 : 68
                })
            ),
            OnboardingQuestion(
                id: "target", title: T("nq6.target.title"), subtitle: T("q.target.sub"),
                kind: .number(unit: "kg", range: 36...200, step: 0.5, defaultValue: { answers in defaultTarget(answers) }),
                isVisible: withTarget
            ),
            OnboardingQuestion(
                id: "activity", title: T("q.activity.title"), subtitle: T("p8.q.activity.sub"),
                kind: .choice([
                    OnboardingOption("low", title: T("q.activity.low"), subtitle: T("p8.q.activity.low.sub"), systemImage: "sofa.fill"),
                    OnboardingOption("medium", title: T("q.activity.medium"), subtitle: T("p8.q.activity.medium.sub"), systemImage: "figure.walk"),
                    OnboardingOption("high", title: T("q.activity.high"), subtitle: T("p8.q.activity.high.sub"), systemImage: "figure.run"),
                    OnboardingOption("veryHigh", title: T("q.activity.veryHigh"), subtitle: T("p8.q.activity.veryHigh.sub"), systemImage: "figure.strengthtraining.traditional")
                ])
            ),
            OnboardingQuestion(
                id: "trainingDays", title: T("q.training.title"),
                kind: .choice([
                    OnboardingOption("0", title: T("q.training.0")),
                    OnboardingOption("2", title: T("q.training.2")),
                    OnboardingOption("4", title: T("q.training.4")),
                    OnboardingOption("6", title: T("q.training.6"))
                ])
            ),
            // Tempo mit der Folge je Stufe gleich in der Zeile (Überschuss je Tag, ungefähre Zunahme je Monat).
            OnboardingQuestion(
                id: paceID, title: T("nq6.pace.title"), subtitle: T("nq6.pace.sub"),
                kind: .choice([
                    OnboardingOption(Pace.slow.rawValue, title: T("nq6.pace.slow"), subtitle: T("nq6.pace.slow.sub"), systemImage: "gauge.with.dots.needle.0percent"),
                    OnboardingOption(Pace.standard.rawValue, title: T("nq6.pace.standard"), subtitle: T("nq6.pace.standard.sub"), systemImage: "gauge.with.dots.needle.50percent"),
                    OnboardingOption(Pace.fast.rawValue, title: T("nq6.pace.fast"), subtitle: T("nq6.pace.fast.sub"), systemImage: "gauge.with.dots.needle.100percent")
                ]),
                isVisible: buildOnly
            ),
            // GP-0114: andere Apps und Hindernisse. Nur auf dem iPhone, ändern den Plan nicht, überspringbar.
            otherAppsPage,
            hurdlesPage,
            // D41 (Leitbild Nr. 19 und 20): Ernährungsform und Wünsche. Bleiben nur auf dem iPhone und ändern den Plan nicht.
            OnboardingQuestion(
                id: dietID, title: T("nq41.diet.title"), subtitle: T("nq41.diet.sub"),
                kind: .choice([
                    OnboardingOption("classic", title: T("nq41.diet.classic"), systemImage: "fork.knife"),
                    OnboardingOption("pescetarian", title: T("nq41.diet.pescetarian"), systemImage: "fish"),
                    OnboardingOption("vegetarian", title: T("nq41.diet.vegetarian"), systemImage: "carrot"),
                    OnboardingOption("vegan", title: T("nq41.diet.vegan"), systemImage: "leaf")
                ])
            ),
            OnboardingQuestion(
                id: wishesID, title: T("nq41.wish.title"), subtitle: T("nq41.wish.sub"),
                kind: .multiChoice([
                    OnboardingOption("healthier", title: T("nq41.wish.healthier"), systemImage: "heart"),
                    OnboardingOption("energy", title: T("nq41.wish.energy"), systemImage: "bolt"),
                    OnboardingOption("routine", title: T("nq41.wish.routine"), systemImage: "calendar"),
                    OnboardingOption("strength", title: T("nq41.wish.strength"), systemImage: "dumbbell")
                ])
            ),
            // Gesundheit und Schutz bleiben wie bisher (Eiweiß beim Körperumbau, Essstörungs-Hilfe). GP-0115: Die
            // Gesundheitsfrage kommt auch vor dem Abnehmen (G-A5); „Etwas davon trifft zu“ heißt Halten.
            OnboardingQuestion(
                id: "loseHealth", title: T("all1.q.health.title"), subtitle: T("all1.q.health.sub"),
                kind: .choice([
                    OnboardingOption(LoseHealthCheck.none, title: T("all1.q.health.none")),
                    OnboardingOption(LoseHealthCheck.applies, title: T("all1.q.health.applies"))
                ]),
                isVisible: { answers in answers["goal"] == RecompGoal.raw || answers["goal"] == loseRaw }
            ),
            OnboardingQuestion(
                id: "edHistory", title: T("q.ed.title"), subtitle: T("q.ed.sub"),
                kind: .choice([
                    OnboardingOption("no", title: T("q.ed.no")),
                    OnboardingOption("yes", title: T("q.ed.yes")),
                    OnboardingOption("skip", title: T("q.ed.skip"))
                ])
            ),
            // GP-0114: Apple Health mit „Später“, nach der Essstörungs-Frage, damit der Schutzfall die Seite ausblendet.
            // Die Mitteilungs-Frage kommt erst nach dem ersten Foto (D48), diese Seite steht also davor.
            healthPage(),
            // GP-0116 (D47): „Verbrannte Kalorien zum Tagesziel?“, Standard „Nein“; nur Stufe 2 mit Apple Health und ohne
            // Schutzfall (`Z2Activity.burnedPage`). Steht nach der Essstörungs-Frage, damit der Schutzfall sie ausblendet.
            Z2Activity.burnedPage()
        ]
    }
}

extension Recipe {
    /// Fragebogen der neuen Oberfläche (Paket P6); `questions` bleibt für die alte Oberfläche unverändert.
    static var questionsNewSurface: [OnboardingQuestion] { NewQuestionnaire.questions }

    /// Die Liste, die `GainPlateApp` zeigt.
    static var activeQuestions: [OnboardingQuestion] { NewSurface.isOn ? questionsNewSurface : questions }
}
