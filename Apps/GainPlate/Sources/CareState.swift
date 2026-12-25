import Foundation

// Ein Schutz-Zustand für alles (Pflichtpunkt G-31): App, Widget und Sperrbildschirm, Apple Watch, Siri und Kurzbefehle,
// Mitteilungen, Abzeichen, Serien und Schnellaktionen fragen dieselbe Stelle, statt jeweils selbst zu entscheiden.
// Die feinen Regeln für die App selbst stehen weiter in `Protection`; hier steht, was jede Fläche außerhalb der
// Hauptansichten zeigen darf. Reine Regeln ohne Ansicht, damit Tests jede Fläche je Zustand prüfen.

/// Was gerade gilt. Schutzfall, Pause, wenig Appetit und Zielsperre können GLEICHZEITIG gelten (Fassung 2 der
/// Stellungnahme, G-32): Keiner hebt einen anderen auf, jede Regel unten nimmt die strengere Antwort.
struct CareStatus: Equatable {
    /// Schutzfall (`Protection`: niedriger BMI oder Essstörung).
    var protection: Bool = false
    /// Pause (Urlaub, Krankheit; `WeeklyCheckSettings.pausedUntil`).
    var paused: Bool = false
    /// Antwort „Essen fällt mir schwer“ im Fragebogen.
    var littleAppetite: Bool = false
    /// Ziel gesperrt: ändert sich nie von selbst (`WeeklyCheckSettings.adjustsTarget` aus).
    var goalLocked: Bool = false

    init(protection: Bool = false, paused: Bool = false, littleAppetite: Bool = false, goalLocked: Bool = false) {
        self.protection = protection
        self.paused = paused
        self.littleAppetite = littleAppetite
        self.goalLocked = goalLocked
    }

    init(plan: GainPlan?, paused: Bool = false, goalLocked: Bool = false) {
        self.init(protection: Protection(plan: plan).isActive, paused: paused,
                  littleAppetite: plan?.appetite == "hard", goalLocked: goalLocked)
    }

    /// Stand jetzt, mit Pause und Sperre aus den Einstellungen des Wochen-Abgleichs.
    static func current(plan: GainPlan?, defaults: UserDefaults = .standard, now: Date = .now) -> CareStatus {
        let settings = WeeklyCheckSettings.load(defaults: defaults)
        return CareStatus(plan: plan, paused: settings.isPaused(now: now), goalLocked: !settings.adjustsTarget)
    }

    /// Alle 16 Verbindungen, für Tests.
    static var allCombinations: [CareStatus] {
        (0..<16).map { CareStatus(protection: $0 & 1 != 0, paused: $0 & 2 != 0, littleAppetite: $0 & 4 != 0, goalLocked: $0 & 8 != 0) }
    }

    /// Strengster Zustand für Texte und Tonlage: Schutzfall vor Pause vor wenig Appetit.
    var strictest: CareState {
        if protection { return .protection }
        if paused { return .pause }
        if littleAppetite { return .littleAppetite }
        return .normal
    }
}

/// Der jeweils strengste Zustand (`CareStatus.strictest`), für Texte.
enum CareState: String, CaseIterable {
    case normal, littleAppetite, pause, protection

    init(plan: GainPlan?, paused: Bool = false) { self = CareStatus(plan: plan, paused: paused).strictest }

    static func current(plan: GainPlan?, defaults: UserDefaults = .standard, now: Date = .now) -> CareState {
        CareStatus.current(plan: plan, defaults: defaults, now: now).strictest
    }
}

/// Jede Fläche, die außerhalb der Hauptansichten etwas über Essen, Ziel oder Gewicht sagt.
enum CareSurface: String, CaseIterable {
    /// „Heute“: Umschalter „Noch offen“, Bilanz, Serie (die Feinregeln stehen in `Protection`).
    case app
    /// Widgets auf Home- und Sperrbildschirm.
    case widget
    /// Apple Watch (App und Komplikationen).
    case watch
    /// Antworten von Siri und Kurzbefehlen.
    case siri
    /// Mitteilungen (Erinnerungen).
    case notifications
    /// Abzeichen.
    case badges
    /// Serien („N Tage in Folge“), überall.
    case streaks
    /// Schnellaktionen auf dem App-Symbol.
    case quickActions
}

enum CareRules {
    /// Ziel, Restzahl („noch X kcal“) oder „Ziel erreicht“ auf dieser Fläche. Nur ohne Schutzfall.
    static func showsTargets(on surface: CareSurface, state: CareState) -> Bool {
        state != .protection
    }

    static func showsTargets(on surface: CareSurface, status: CareStatus) -> Bool {
        showsTargets(on: surface, state: status.strictest)
    }

    /// Zähl-Druck auf dieser Fläche: Serien, Folgen, Abzeichen für Kalorien, Eiweiß oder Gewicht, Aufforderung zu mehr.
    /// Im Schutzfall nirgends; in einer Pause auch nicht (eine Pause soll keine Serie brechen oder einfordern).
    static func allowsPressure(on surface: CareSurface, state: CareState) -> Bool {
        state == .normal || state == .littleAppetite
    }

    static func allowsPressure(on surface: CareSurface, status: CareStatus) -> Bool {
        allowsPressure(on: surface, state: status.strictest)
    }

    /// Darf GainPlate das Ziel von sich aus ändern (Wochen-Abgleich, Programm)? Nie bei gesperrtem Ziel, nie in der
    /// Pause, nie im Schutzfall. Eine Pause oder ein neuer Programmstil hebt Schutz und Sperre nicht auf.
    static func allowsAutomaticGoalChange(_ status: CareStatus) -> Bool {
        !status.goalLocked && !status.paused && !status.protection
    }

    /// Tonlage der Mitteilungen.
    enum Tone: Equatable { case standard, gentle, calm }

    static func tone(_ state: CareState) -> Tone {
        switch state {
        case .normal: return .standard
        case .littleAppetite: return .gentle
        case .pause, .protection: return .calm
        }
    }

    /// Text-Schlüssel einer Erinnerung je Zustand. Abends ohne „was dir noch fehlt“, sobald der Zustand nicht normal ist.
    static func reminderKey(_ reminder: Protection.Reminder, state: CareState) -> String {
        switch (reminder, tone(state)) {
        case (.lunch, .calm): return "rem.lunch.calm"
        case (.dinner, .calm): return "rem.dinner.calm"
        case (.weight, .calm): return "rem.weight.calm"
        case (.dinner, .gentle): return "care9.rem.dinner.gentle"
        case (.lunch, _): return "rem.lunch"
        case (.dinner, _): return "rem.dinner"
        case (.weight, _): return "rem.weight"
        }
    }

    /// Abzeichen ohne Zähl-Druck und ohne Bezug zu Ziel oder Waage: bleiben in jedem Zustand.
    static let neutralBadges: Set<String> = ["first_scan", "meals_10", "meals_50"]

    /// Abzeichen für Folgen und Ziele. In der Pause nicht vergeben (Gewicht eintragen bleibt dort erlaubt);
    /// im Schutzfall nur die neutralen Abzeichen.
    static let pressureBadges: Set<String> = ["streak_3", "streak_7", "streak_30", "kcal_goal", "protein_goal",
                                              "gained_1", "goal_reached"]

    static func allowsBadge(_ id: String, state: CareState) -> Bool {
        if state == .protection { return neutralBadges.contains(id) }
        if pressureBadges.contains(id) { return allowsPressure(on: .badges, state: state) }
        return true
    }

    /// Serie zeigen („N Tage in Folge“), überall gleich.
    static func showsStreak(state: CareState) -> Bool { allowsPressure(on: .streaks, state: state) }

    /// Widget und Uhr: nur „gegessen“, ohne Ziel und Restzahl.
    static func widgetCalm(state: CareState) -> Bool { !showsTargets(on: .widget, state: state) }

    /// Antwort für Siri („Wie steht mein Tag?“) aus den Tageswerten, die auch das Widget zeigt. Im Schutzfall nur, was
    /// gegessen ist, ohne Ziel und ohne „noch offen“; Schätzungen als eine Zahl mit „etwa“ (Entscheidung Niels 2.12.2026).
    /// Seit F5 mit der Antwort der zentralen Schutzprüfung (`ProtectionGate.display(.siri, …)`): zahlenarm und Schutzfall
    /// nennen nur, wie viele Mahlzeiten eingetragen sind; wenig Appetit sanfter, ohne „noch offen“.
    static func siriAnswer(values: GainWidgetValues?, state: CareState, display: GateDisplay = .full,
                           mealCount: Int = 0) -> String {
        if !display.showsNumbers {
            if mealCount == 0 { return T("prot4.siri.none") }
            return mealCount == 1 ? T("prot4.siri.one") : T("prot4.siri.meals", mealCount)
        }
        guard let values else { return T("care9.siri.empty") }
        let eaten = values.hasEstimates && values.high > values.low
            ? T("one.siri", ApproxDisplay.kcal(values.eaten).whole)
            : T("care9.siri.exact", values.eaten.whole)
        guard showsTargets(on: .siri, state: state) else { return T("care9.siri.calm", eaten) }
        if display == .gentle { return T("prot4.siri.gentle", eaten) }
        if values.reached { return T("care9.siri.reached", eaten) }
        return T("care9.siri.open", eaten, values.target.whole)
    }
}
