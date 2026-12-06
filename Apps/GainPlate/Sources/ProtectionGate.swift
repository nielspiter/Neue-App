import Foundation

// Navigationskarte Fassung 4.1, Teil F „Schritt 0“ und F5: EINE zentrale Schutzprüfung „darf angezeigt / darf
// ausgelöst werden?“. Eingabe: die Ausgabe-Art (Zeile der Schutzmatrix V3) und der Zustand (normal, wenig Appetit,
// zahlenarm, Schutzfall, auch zusammen). Gebaut auf `Protection` (Schutzfälle aus dem Fragebogen) und `CareStatus`
// (Pause, Sperre, wenig Appetit). Seiten, Widgets, Uhr, Siri, Mitteilungen, Direktlinks, Suche, Export und
// Import-Vorschau fragen alle hier. Reine Regeln ohne Ansicht; die Tests sind die Zustandsmatrix aus E 5.
//
// Vorrangvertrag (V3): Zustände sind Bündel von Einschränkungen. Sind mehrere aktiv, gelten sie zusammen, bei
// Widerspruch die strengere. Der Schutzfall schaltet die zahlenarme Ansicht fest ein und schlägt Personalisierung,
// Suche, zugeschaltete Teile, Direktlinks und frühere (auch eingelesene) Einstellungen.

/// Zustand für die Schutzprüfung.
struct GateState: Hashable {
    /// Schutzfall (niedriger BMI oder Essstörung, `Protection`).
    var protection: Bool
    /// „Essen fällt mir schwer“ (Fragebogen, `PL-VORL`). Keine Essstörung, sperrt keine freiwillige Unterstützung.
    var littleAppetite: Bool
    /// Zahlenarme Ansicht selbst gewählt (`AD-ZAHL`).
    var fewNumbersChosen: Bool
    /// Pause des Abgleichs (Urlaub, Krankheit).
    var paused: Bool
    /// Ziel gesperrt (G-29): Ziel, Tagesziele und Zielberechnung nur lesen.
    var goalLocked: Bool

    init(protection: Bool = false, littleAppetite: Bool = false, fewNumbersChosen: Bool = false,
         paused: Bool = false, goalLocked: Bool = false) {
        self.protection = protection
        self.littleAppetite = littleAppetite
        self.fewNumbersChosen = fewNumbersChosen
        self.paused = paused
        self.goalLocked = goalLocked
    }

    init(status: CareStatus, fewNumbersChosen: Bool, planLocked: Bool = false) {
        self.init(protection: status.protection, littleAppetite: status.littleAppetite,
                  fewNumbersChosen: fewNumbersChosen, paused: status.paused,
                  goalLocked: status.goalLocked || planLocked)
    }

    /// Zahlenarm gilt: selbst gewählt oder fest durch den Schutzfall.
    var numberFree: Bool { protection || fewNumbersChosen }

    /// Die vier Zustände der Matrix (V3).
    static let normal = GateState()
    static let littleAppetiteOnly = GateState(littleAppetite: true)
    static let fewNumbersOnly = GateState(fewNumbersChosen: true)
    static let protectionCase = GateState(protection: true)
    static let fourStates: [GateState] = [normal, littleAppetiteOnly, fewNumbersOnly, protectionCase]

    /// Alle acht Verbindungen aus Schutzfall, wenig Appetit und zahlenarm (Kombinationen aus E 5).
    static var allCombinations: [GateState] {
        (0..<8).map { GateState(protection: $0 & 1 != 0, littleAppetite: $0 & 2 != 0, fewNumbersChosen: $0 & 4 != 0) }
    }

    /// Stand jetzt: Schutzfall und wenig Appetit aus dem Plan, Pause und Sperre aus dem Abgleich, zahlenarm aus `AD-ZAHL`.
    static func current(plan: GainPlan?, defaults: UserDefaults = .standard, now: Date = .now) -> GateState {
        let status: CareStatus = CareStatus.current(plan: plan, defaults: defaults, now: now)
        let chosen: Bool = defaults.bool(forKey: ProtectionDefaults.fewNumbersKey)
        return GateState(status: status, fewNumbersChosen: chosen, planLocked: plan?.isGoalLocked ?? false)
    }

    /// Kurzer Schlüssel für `.task(id:)` und `.onChange`: ändert sich, sobald ein Teil des Zustands wechselt.
    var refreshKey: String {
        [protection, littleAppetite, fewNumbersChosen, paused, goalLocked].map { $0 ? "1" : "0" }.joined()
    }
}

/// Zeilen der Schutzmatrix V3: jede Ausgabe, die etwas über Essen, Ziel, Gewicht oder Druck sagt.
enum GatedOutput: String, CaseIterable {
    case todayDayCard, todayStep, yesterdayQuestion, weighStep
    case diaryTotals, entryValues, calendarWeighDot
    case photoResult, upgradePlate, entryHits, timeSuggestions, highFilter
    case ideas, weekPlan
    case progressTrend, forecast, weeklyCheck, expenditure, balance, nutrients
    case bodyPhotos, bodyCompare, waterSteps, badges, streaks
    case planHeader, goalSlider, goalHistory, foodHistory
    case appMap, search, deepLink
    case homeWidget, lockWidget, siri, watch
    case notifyMeal, notifyWeigh, notifyCheck, notifyBadges
    case shareExport, importPreview, purchaseHints, help
    /// Definieren (Mini-Cut, Entscheidung 30.11.2026, Punkt 9): im Schutzfall gar nicht sichtbar.
    case defineMode
    /// Offene Funktion (A 3): nie sichtbar, in keinem Zustand.
    case openFunction
}

/// Antwort der Schutzprüfung für eine Ausgabe.
enum GateDisplay: Equatable {
    /// Wie gebaut, mit Zahlen.
    case full
    /// Wie gebaut, sanfter Wortlaut, ruhige Farben, kein Rot, keine Trinkaufforderung (wenig Appetit).
    case gentle
    /// Ohne Kalorien-, Nährstoff- und Gewichtszahlen, ohne Rest und Differenz (zahlenarm, Schutzfall).
    case noNumbers
    /// Gar nicht anzeigen; wo ein Platz leer bliebe, steht ein ruhiger Satz mit Hilfe-Verknüpfung.
    case hidden

    var showsNumbers: Bool { self == .full || self == .gentle }
    var isShown: Bool { self != .hidden }
}

/// Handlungen, die der Schutz sperren kann (V3 Nr. 3, „Gesperrtes Auslösen“ in E 5).
enum GateAction: String, CaseIterable {
    case acceptGoalSuggestion, paceAboveLimit, enableBalance, enableBodyPhotos, enableBeforeAfter
    case enableWaterGoal, enableStepGoal, enableBadges, upgradePlate, highFilter
    /// Schritte in der Verbrauchsrechnung (121, entschieden 30.11.2026): sichtbarer Schalter, ab Werk aus; im Schutzfall
    /// nie wirksam, auch wenn früher eingeschaltet.
    case stepsInExpenditure
    /// Definieren beginnen (Punkt 9): nie im Schutzfall.
    case startDefine
    /// Zahlenarme Ansicht ausschalten: im Schutzfall fest an.
    case endFewNumbers
    /// Ziel, Tagesziele und Zielberechnung ändern: bei Sperre nur lesen.
    case changeGoal
}

enum ProtectionGate {
    /// Im Schutzfall ausgeblendet (V3, Spalte Schutzfall).
    static let hiddenInProtection: Set<GatedOutput> = [
        .yesterdayQuestion, .weighStep, .calendarWeighDot, .upgradePlate, .timeSuggestions, .highFilter, .ideas,
        .progressTrend, .forecast, .weeklyCheck, .expenditure, .balance, .nutrients, .bodyPhotos, .bodyCompare,
        .waterSteps, .badges, .notifyWeigh, .notifyCheck, .notifyBadges, .purchaseHints, .defineMode
    ]

    /// Tragen keine Zahl oder bleiben in der zahlenarmen Ansicht „wie normal“ (V3, Spalte Zahlenarm).
    static let numberNeutral: Set<GatedOutput> = [
        .help, .calendarWeighDot, .purchaseHints, .highFilter, .yesterdayQuestion, .weighStep
    ]

    /// Bei wenig Appetit sanfter (V3, Spalte Wenig Appetit).
    static let gentleWithLittleAppetite: Set<GatedOutput> = [
        .todayDayCard, .todayStep, .photoResult, .upgradePlate, .ideas, .weekPlan, .waterSteps, .siri, .notifyMeal
    ]

    /// Darf angezeigt werden, und in welcher Form?
    static func display(_ output: GatedOutput, _ state: GateState) -> GateDisplay {
        // Offene Funktionen und Serien (153, offen): nie, in keinem Zustand (A 3).
        if output == .openFunction || output == .streaks { return .hidden }
        // Hilfe ist immer erreichbar, nicht hinter Kauf.
        if output == .help { return .full }
        if state.protection {
            if hiddenInProtection.contains(output) { return .hidden }
            return .noNumbers
        }
        if state.numberFree && !numberNeutral.contains(output) { return .noNumbers }
        if state.littleAppetite && gentleWithLittleAppetite.contains(output) { return .gentle }
        return .full
    }

    static func shows(_ output: GatedOutput, _ state: GateState) -> Bool { display(output, state).isShown }

    static func showsNumbers(_ output: GatedOutput, _ state: GateState) -> Bool { display(output, state).showsNumbers }

    /// Darf ausgelöst werden? Gesperrte Tasten erscheinen nicht; Suche und Direktlink lösen sie auch nicht aus.
    static func mayTrigger(_ action: GateAction, _ state: GateState) -> Bool {
        switch action {
        case .stepsInExpenditure, .startDefine: return !state.protection
        case .acceptGoalSuggestion: return !state.protection && !state.paused && !state.goalLocked
        case .changeGoal: return !state.goalLocked
        case .endFewNumbers: return !state.protection
        default: return !state.protection
        }
    }

    /// Wenig Appetit: eigene verträgliche Speisen zuerst. Gilt auch zusammen mit zahlenarm (Kombination aus E 5);
    /// im Schutzfall gibt es keine Ideen.
    static func tolerableFirst(_ state: GateState) -> Bool { state.littleAppetite && !state.protection }

    /// Keine Trinkaufforderung neben der nächsten Mahlzeit (wenig Appetit) und keine Aufforderungen im Schutzfall.
    static func allowsDrinkPrompts(_ state: GateState) -> Bool { !state.littleAppetite && !state.protection }

    // MARK: Gespeicherte Einstellungen gegen den Schutz (auch eingelesene)

    /// Bilanz-Modul: gespeicherte Wahl, im Schutzfall aus. Die Wahl bleibt gespeichert; nach dem Schutzende gilt sie
    /// wieder (nichts wird eingeschaltet, was nicht vorher an war).
    static func balanceOn(stored: Bool, _ state: GateState) -> Bool { stored && !state.protection }

    /// Abzeichen: gespeicherte Wahl (ab Werk an), im Schutzfall überall aus; gesammelte bleiben gespeichert.
    static func badgesOn(stored: Bool, _ state: GateState) -> Bool { stored && !state.protection }

    /// Sperrbildschirm-Widget mit Zahlen nur nach Wahl und nur, wenn der Zustand Zahlen erlaubt.
    static func lockScreenNumbers(stored: Bool, _ state: GateState) -> Bool { stored && !state.numberFree }

    /// Wiege-Erinnerung wirkt nicht im Schutzfall (die Wahl bleibt gespeichert).
    static func weighReminderActive(stored: Bool, _ state: GateState) -> Bool {
        stored && display(.notifyWeigh, state).isShown
    }

    /// Essens-Erinnerung nur, wenn ausdrücklich gewählt; im Schutzfall neutral (Text aus `CareRules`).
    static func mealReminderActive(stored: Bool, _ state: GateState) -> Bool { stored }
}

/// Werkseinstellungen V4. Gelten nur für Schlüssel, die noch nie gespeichert wurden: wer schon etwas gewählt hat,
/// behält es (Migration), außer der Schutzfall überschreibt es beim Lesen (`ProtectionGate.balanceOn` u. a.).
enum ProtectionDefaults {
    /// `AD-ZAHL`: zahlenarme Ansicht. Ab Werk aus; im Schutzfall fest an.
    static let fewNumbersKey = "gain.fewNumbers"
    /// `FS-VB`: Bilanz (Verbrauch gegen Aufnahme). Ab Werk aus.
    static let balanceKey = "gain.balance.on"
    /// `FS-ABZ#Einstellungen`: Abzeichen. Ab Werk an.
    static let badgesKey = "gain.badges.on"
    /// `AD-WIDG`: Sperrbildschirm-Widget mit Zahlen. Ab Werk aus. (Nicht unter „gain.widget.“, damit die Wahl mit
    /// der Sicherung mitkommt; `BackupSettings` lässt diese Ablage aus.)
    static let lockNumbersKey = "gain.lockScreen.numbers"
    /// `AD-ERI`: Erinnerungen an Essen und Wiegen. Ab Werk aus (verbindlich), im Fragebogen angeboten.
    static let mealRemindersKey = "gain.reminders.meals"
    static let weightReminderKey = "gain.reminders.weight"

    static let fewNumbers = false
    static let balance = false
    static let badges = true
    static let lockNumbers = false
    static let mealReminders = false
    static let weightReminder = false
    /// Wasser- und Schrittziel, Mitteilungen zu Abgleich und Abzeichen: ab Werk aus. Dafür gibt es noch keinen Schalter
    /// (E-33, E-34 fehlen); wer sie baut, nimmt diese Werte.
    static let waterGoal = false
    static let stepGoal = false
    static let checkNotifications = false
    static let badgeNotifications = false

    /// Wert eines Schalters: gespeichert, sonst Werkseinstellung.
    static func bool(_ key: String, default value: Bool, defaults: UserDefaults = .standard) -> Bool {
        guard defaults.object(forKey: key) != nil else { return value }
        return defaults.bool(forKey: key)
    }

    /// Alle Schlüssel für „Alle Daten löschen“.
    static let allKeys: [String] = [fewNumbersKey, balanceKey, badgesKey, lockNumbersKey]
}
