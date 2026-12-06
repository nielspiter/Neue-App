import Foundation

// Navigationskarte Fassung 4.1, Teil F Schritt 9 „Erster Start und Sicherung“ (181, G-26, G-30, E-42):
// `S-START` mit „Vorhandene Sicherung einlesen“ und der eine Import `AD-SICH-EIN` (Vorschau, Fehler, Ersetzen oder
// Abbrechen, Schutzfilter vor der ersten Anzeige). Hier nur Regeln ohne Ansicht, damit Tests sie prüfen.

/// Willkommen (`S-START`) vor dem Fragebogen des Kerns. Der Kern bleibt unverändert: GainPlate zeigt die Seite selbst,
/// solange der Kern noch beim Fragebogen steht, niemand ihn begonnen hat und noch keine Wahl getroffen ist.
enum FirstStart {
    /// Ablage des Kerns für den Einstiegs-Stand (`CoreRootStage`: 0 Fragebogen, 1 Plan, 2 fertig).
    static let coreStageKey = "core.stage"
    static let coreStageDone = 2
    /// Ablage des Kerns: bei welcher Frage der Fragebogen steht.
    static let coreIndexKey = "core.onboarding.index"
    /// „Neu starten“ oder „Vorhandene Sicherung einlesen“ schon gewählt.
    static let chosenKey = "gain.start.chosen"

    /// Willkommen zeigen? Nur ganz am Anfang: Fragebogen nicht begonnen, keine Wahl getroffen.
    /// `forced`: nur für Bildschirmfotos (`-shotWelcome YES`). `screenshotRun`: Bildschirmfotos mit `-shotStage`, aber
    /// ohne `-shotWelcome`, zeigen wie bisher gleich den Fragebogen (Bild 1-fragebogen).
    static func showsWelcome(stage: Int, chosen: Bool, onboardingIndex: Int, forced: Bool = false,
                             screenshotRun: Bool = false) -> Bool {
        if forced { return stage == 0 }
        if screenshotRun { return false }
        return stage == 0 && !chosen && onboardingIndex == 0
    }
}

/// Woher der eine Import geöffnet wurde (`AD-SICH-EIN`, Kontext „Modus“).
enum BackupImportMode: String, Equatable {
    /// `S-START`: neues iPhone, noch kein Plan.
    case firstStart
    /// `AD-SICH` „Sicherung einlesen“ in der laufenden App.
    case running
}

/// Vorschau vor dem Wiederherstellen (`AD-SICH-EIN`): Zeitraum, Einträge, Tage, Wiegungen, eigene Gerichte, Ziel.
/// Die Schutzprüfung gilt vor der ersten Anzeige (V3 Nr. 4): Im Schutzfall nennt die Vorschau nur Mengen (Einträge,
/// Tage), keine Gewichte und keine Kalorien; zahlenarm ohne Zielgewicht als Zahl.
struct BackupPreview: Equatable {
    var created: Date
    /// Erster und letzter Tag mit Einträgen (`nil`: keine Einträge).
    var firstDay: Date?
    var lastDay: Date?
    var entries: Int
    var days: Int
    /// Anzahl Wiegungen; `nil`, wenn der Schutz sie nicht zeigt.
    var weighIns: Int?
    /// Eigene Lebensmittel, Gerichte und Favoriten zusammen.
    var ownItems: Int
    /// Ist ein Ziel (Plan) in der Sicherung?
    var hasGoal: Bool
    /// Zielgewicht in kg, nur wenn der Zustand Zahlen erlaubt.
    var goalKg: Double?
    /// Schutzfall nach dem Einlesen (aus der Sicherung oder schon jetzt aktiv).
    var protection: Bool

    /// Zustand für die Vorschau: Einschränkungen des jetzigen Zustands und des Plans aus der Sicherung gelten zusammen
    /// (Vorrangvertrag V3 Nr. 1, die strengere gewinnt).
    static func gate(current: GateState, restoredPlan: GainPlan?) -> GateState {
        var merged = current
        if Protection(plan: restoredPlan).isActive { merged.protection = true }
        if restoredPlan?.appetite == "hard" { merged.littleAppetite = true }
        return merged
    }

    /// Plan aus den mitgesicherten Einstellungen (Ablage `gain.plan`), ohne etwas zu ändern.
    static func plan(in settings: Data) -> GainPlan? {
        guard !settings.isEmpty,
              let values = (try? PropertyListSerialization.propertyList(from: settings, options: [], format: nil)) as? [String: Any],
              let data = values["gain.plan"] as? Data else { return nil }
        return try? JSONDecoder().decode(GainPlan.self, from: data)
    }

    static func make(_ payload: BackupPayload, current: GateState, calendar: Calendar = .current) -> BackupPreview {
        let restoredPlan: GainPlan? = plan(in: payload.settings)
        let state: GateState = gate(current: current, restoredPlan: restoredPlan)
        let dates: [Date] = payload.meals.compactMap(\.date).sorted()
        var dayKeys: Set<Date> = []
        for date in dates { dayKeys.insert(calendar.startOfDay(for: date)) }
        let numbers: Bool = ProtectionGate.showsNumbers(.importPreview, state)
        let own: Int = payload.ownDishes.count + payload.ownFoods.count + payload.favorites.count
        return BackupPreview(
            created: payload.created,
            firstDay: dates.first.map { calendar.startOfDay(for: $0) },
            lastDay: dates.last.map { calendar.startOfDay(for: $0) },
            entries: payload.meals.count,
            days: dayKeys.count,
            weighIns: state.protection ? nil : payload.weights.count,
            ownItems: own,
            hasGoal: restoredPlan != nil,
            goalKg: numbers ? restoredPlan?.targetWeight : nil,
            protection: state.protection
        )
    }

    /// Zeilen der Vorschau in fester Reihenfolge (Titel, Wert).
    var lines: [(title: String, value: String)] {
        var out: [(title: String, value: String)] = []
        if let firstDay, let lastDay {
            let from: String = firstDay.formatted(date: .abbreviated, time: .omitted)
            let to: String = lastDay.formatted(date: .abbreviated, time: .omitted)
            out.append((T("own4.restore.p.period"), T("own4.restore.p.periodValue", from, to)))
        } else {
            out.append((T("own4.restore.p.period"), T("own4.restore.p.noEntries")))
        }
        out.append((T("own4.restore.p.entries"), T("own4.restore.p.entriesValue", entries, days)))
        if let weighIns { out.append((T("own4.restore.p.weighIns"), "\(weighIns)")) }
        out.append((T("own4.restore.p.own"), "\(ownItems)"))
        let goal: String
        if let goalKg {
            goal = Units.massText(goalKg)
        } else {
            goal = hasGoal ? T("own4.restore.p.goalYes") : T("own4.restore.p.goalNo")
        }
        out.append((T("own4.restore.p.goal"), goal))
        return out
    }
}

/// Was nach dem Einlesen auf „Heute“ steht: „Eingelesen: Tagebuch bis …“ (C0 `S-START`, Aufgabe e).
enum RestoreNotice {
    /// Letzter Tag mit Einträgen als Zeitstempel; 0 = nichts zu zeigen. Nicht unter „gain.“: kommt nicht in die Sicherung.
    static let storageKey = "gainplate.restore.notice"
    /// Merker, dass ein Einlesen fertig ist und noch keine Meldung gezeigt wurde (auch ohne Einträge).
    static let doneKey = "gainplate.restore.done"

    static func save(lastDay: Date?, defaults: UserDefaults = .standard) {
        defaults.set(lastDay?.timeIntervalSince1970 ?? 0, forKey: storageKey)
        defaults.set(true, forKey: doneKey)
    }

    static func clear(defaults: UserDefaults = .standard) {
        defaults.removeObject(forKey: storageKey)
        defaults.removeObject(forKey: doneKey)
    }

    /// Text der Meldung; `nil`, wenn nichts eingelesen wurde.
    static func text(done: Bool, lastDay: Double) -> String? {
        guard done else { return nil }
        guard lastDay > 0 else { return T("own4.restore.notice.empty") }
        let day: String = Date(timeIntervalSince1970: lastDay).formatted(date: .abbreviated, time: .omitted)
        return T("own4.restore.notice", day)
    }
}
