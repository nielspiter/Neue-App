import Foundation

/// Paket P8 (Nr. 42, 44): was nach dem Fragebogen und vor dem Plan kommt. Der Kern-Fragebogen bleibt unverändert;
/// GainPlate zeigt die Seiten selbst im Plan-Schritt des Kerns (`P8StartSteps` in `Views/BasicsLessonsView.swift`):
/// 1. kurze Lernseiten „Grundlagen“ (überspringbar, später unter Hilfe wieder zu öffnen),
/// 2. einmal das Angebot, Apple Health zu verbinden (nur mit Tippen, nur ohne Schutzfall),
/// 3. der Plan wie bisher.
enum P8Start {
    /// Grundlagen gesehen oder übersprungen. Nicht unter „gain.“: gehört nicht in die Sicherung.
    static let basicsSeenKey = "gainplate.p8.basicsSeen"
    /// Angebot „Apple Health verbinden“ nach dem Fragebogen gezeigt (verbunden oder „Später“).
    static let healthAskedKey = "gainplate.p8.healthAsked"

    /// Für „Alles löschen“ (`AppDataScreen`).
    static var allKeys: [String] { [basicsSeenKey, healthAskedKey] }

    enum Step: Equatable { case basics, health, plan }

    /// Welche Seite im Plan-Schritt gerade dran ist.
    /// - `screenshotRun`: Bildschirmfotos mit `-shotStage` zeigen wie bisher gleich den Plan (Bild 2-plan),
    ///   außer `shot` verlangt eine der neuen Seiten (`-shotP8 lessons|health`).
    static func step(basicsSeen: Bool, healthAsked: Bool, healthOffered: Bool,
                     screenshotRun: Bool = false, shot: String? = nil, basicsLater: Bool = false) -> Step {
        switch shot {
        case "lessons": return .basics
        case "health": return .health
        default: break
        }
        if screenshotRun { return .plan }
        if !basicsSeen, !basicsLater { return .basics }
        if !healthAsked, healthOffered { return .health }
        return .plan
    }

    /// FM1: Die Grundlagen stehen nicht mehr vor dem ersten Ergebnis. Nach der ersten Mahlzeit bietet „Heute“ sie einmal an.
    static func offersBasicsLater(on: Bool, basicsSeen: Bool, hasMeal: Bool) -> Bool {
        Z2StartTrim.hides(stage2: on) && !basicsSeen && hasMeal
    }

    /// Angebot nur, wenn Health da ist, noch nichts eingeschaltet ist und kein Schutzfall gilt (wie `HealthOfferCard`).
    static func offersHealth(plan: GainPlan?, available: Bool, anyOn: Bool) -> Bool {
        available && !anyOn && Protection.offersHealthImport(plan: plan)
    }

    // MARK: Bildschirmfotos

    static var shot: String? { UserDefaults.standard.string(forKey: "shotP8") }
    static var screenshotRun: Bool { UserDefaults.standard.string(forKey: "shotStage") != nil }
    static var helpQueryShot: String? { UserDefaults.standard.string(forKey: "p8HelpQuery") }
}

/// Eine Lernseite „Grundlagen“. Kurz, ehrlich, ohne Erfolgsversprechen; Zahlen nur mit Quelle.
/// Im Schutzfall nur zwei ruhige Seiten ohne Zahlen (Schätzung, Zahlen im Hintergrund).
enum BasicsLesson: String, CaseIterable, Identifiable {
    case energy, protein, trend, estimate, goal, calm

    var id: String { rawValue }

    /// Seiten für diesen Plan, in fester Reihenfolge.
    static func pages(plan: GainPlan?) -> [BasicsLesson] {
        if Protection(plan: plan).isActive { return [.estimate, .calm] }
        return [.energy, .protein, .trend, .estimate, .goal]
    }

    /// Welcher Zieltext auf der Seite „Dein Ziel“ steht. Abnehmen nur, wenn der Plan abnimmt.
    enum GoalText: String { case gain, maintain, define, lose }

    static func goalText(plan: GainPlan?) -> GoalText {
        guard let plan else { return .gain }
        if plan.isLosing { return .lose }
        if plan.isMaintaining { return .maintain }
        if plan.isDefining { return .define }
        return .gain
    }

    var symbol: String {
        switch self {
        case .energy: return "bolt"
        case .protein: return "dumbbell"
        case .trend: return "waveform.path.ecg"
        case .estimate: return "camera.viewfinder"
        case .goal: return "scope"
        case .calm: return "heart.text.square"
        }
    }

    var title: String {
        switch self {
        case .energy: return T("p8.basics.energy.title")
        case .protein: return T("p8.basics.protein.title")
        case .trend: return T("p8.basics.trend.title")
        case .estimate: return T("p8.basics.estimate.title")
        case .goal: return T("p8.basics.goal.title")
        case .calm: return T("p8.basics.calm.title")
        }
    }

    func body(plan: GainPlan?) -> String {
        switch self {
        case .energy: return T("p8.basics.energy.body")
        case .protein: return T("p8.basics.protein.body")
        case .trend: return T("p8.basics.trend.body")
        case .estimate: return T("p8.basics.estimate.body")
        case .calm: return NewSurface.isOn ? T("ns.p8.basics.calm.body") : T("p8.basics.calm.body")
        case .goal:
            switch BasicsLesson.goalText(plan: plan) {
            case .gain: return T("p8.basics.goal.gain")
            case .maintain: return T("p8.basics.goal.maintain")
            case .define: return T("p8.basics.goal.define")
            case .lose: return T("p8.basics.goal.lose")
            }
        }
    }

    /// Quelle unter der Seite, wo eine Zahl steht.
    var source: String? {
        switch self {
        case .energy: return T("p8.basics.energy.source")
        case .protein: return T("p8.basics.protein.source")
        default: return nil
        }
    }
}
