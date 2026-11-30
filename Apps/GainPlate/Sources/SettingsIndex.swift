import Foundation

// Bereiche, Reiter und Suche der Einstellungen. Die Funktionen selbst (je Funktions-ID ein Editor und ein Anker) und die
// Bildschirm-IDs stehen in `RouteMap.swift` (Navigationskarte Fassung 4.1, Teil F Schritt 0); hier wird nur abgeleitet.

/// Für wen gerade angezeigt wird (Auszug aus `CareStatus` plus zahlenarme Ansicht).
struct SettingsAudience: Equatable {
    var protection: Bool = false
    var littleAppetite: Bool = false
    var fewNumbers: Bool = false

    init(protection: Bool = false, littleAppetite: Bool = false, fewNumbers: Bool = false) {
        self.protection = protection
        self.littleAppetite = littleAppetite
        self.fewNumbers = fewNumbers
    }

    init(status: CareStatus) {
        self.init(protection: status.protection, littleAppetite: status.littleAppetite)
    }

    /// Aus der zentralen Schutzprüfung (Schritt 0): Schutzfall schaltet die zahlenarme Ansicht fest ein.
    init(gate: GateState) {
        self.init(protection: gate.protection, littleAppetite: gate.littleAppetite, fewNumbers: gate.numberFree)
    }

    var gate: GateState {
        GateState(protection: protection, littleAppetite: littleAppetite, fewNumbersChosen: fewNumbers)
    }

    static func current(plan: GainPlan?) -> SettingsAudience {
        SettingsAudience(gate: GateState.current(plan: plan))
    }
}

/// Bereiche, Reiter und Suche, abgeleitet aus `FunctionRoute.all`.
enum SettingsIndex {
    /// Die fünf Reiter der Menüleiste, von links nach rechts (Teil A der Karte).
    enum Tab: String, CaseIterable, Identifiable {
        case today, diary, photo, progress, plan

        var id: String { rawValue }

        var title: String {
            switch self {
            case .today: return T("tab.today")
            case .diary: return T("tab.diary")
            case .photo: return T("plan3.map.photo.title")
            case .progress: return T("tab.progress")
            case .plan: return T("tab.profile")
            }
        }

        /// Zweck-Zeile („wozu“) des Reiters.
        var purpose: String {
            switch self {
            case .today: return T("help3.map.today")
            case .diary: return T("help3.map.diary")
            case .photo: return T("plan3.map.photo")
            case .progress: return T("help3.map.progress")
            case .plan: return T("plan3.map.plan")
            }
        }

        var symbol: String {
            switch self {
            case .today: return "house"
            case .diary: return "book.closed"
            case .photo: return "camera"
            case .progress: return "chart.line.uptrend.xyaxis"
            case .plan: return "scope"
            }
        }
    }

    /// Benannte Bereiche (Ebene 2), in denen Bearbeitungsorte liegen. Jeder gehört zu genau einem Reiter.
    enum Area: String, CaseIterable, Identifiable {
        case help, subscription, reminders, connections, display, data
        case myGoal, goalFine, myFood, foodFine
        case body, diaryDisplay
        /// Tagebuch › Tag und Erfassungsstand (`TB-STAND`, `TB-SUM`; F7, Suchprobe „Fastentag“).
        case diaryDay
        /// Fortschritt › Gewicht (`FS-GEW`), Stammplatz des einen Gewichtseditors `FS-WIEG`.
        case weight
        /// App und Daten › Eintragen (`AD-EIN`, B5 Gruppe 6): Eintrage-Einstellungen (Alkohol, 33).
        case logging

        var id: String { rawValue }

        var tab: Tab {
            switch self {
            case .body, .weight: return .progress
            case .diaryDisplay, .diaryDay: return .diary
            default: return .plan
            }
        }

        /// Liegt in „App und Daten“ (Plan, oben rechts).
        var isAppData: Bool {
            switch self {
            case .help, .subscription, .reminders, .connections, .display, .logging, .data: return true
            default: return false
            }
        }

        var title: String {
            switch self {
            case .help: return T("plan3.data.g.help")
            case .subscription: return T("plan3.data.g.sub")
            case .reminders: return T("plan3.data.g.rem")
            case .connections: return T("plan3.data.g.conn")
            case .display: return T("plan3.data.g.display")
            case .data: return T("plan3.data.g.data")
            case .myGoal: return T("plan3.goal.group")
            case .goalFine: return T("plan3.fine.title")
            case .myFood: return T("plan3.food.group")
            case .foodFine: return T("plan3.foodFine.title")
            case .body: return T("plan3.body.area")
            case .diaryDisplay: return T("plan3.diary.area")
            case .diaryDay: return T("own4.area.diaryDay")
            case .weight: return T("casc3.area.weight")
            case .logging: return T("dec5.area.logging")
            }
        }

        /// Pfad bis zu diesem Bereich, einheitlich mit Gruppen, z. B. „Plan › App und Daten › Verbindungen“.
        var path: String {
            var parts: [String] = [tab.title]
            if isAppData { parts.append(T("plan3.data.title")) }
            if self == .goalFine { parts.append(Area.myGoal.title) }
            if self == .foodFine { parts.append(Area.myFood.title) }
            parts.append(title)
            return parts.joined(separator: " › ")
        }
    }

    /// Funktionen eines Bereichs, die diese Person sehen darf.
    static func routes(in area: Area, for audience: SettingsAudience = SettingsAudience()) -> [FunctionRoute] {
        FunctionRoute.all.filter { $0.area == area && $0.isShown(for: audience) }
    }

    /// Bearbeitungsorte eines Bereichs, je Ort einmal, in der Reihenfolge der ersten Funktion (Zeilen von „App und Daten“).
    static func pages(in area: Area, for audience: SettingsAudience = SettingsAudience()) -> [SettingsPage] {
        var out: [SettingsPage] = []
        for route in routes(in: area, for: audience) where !out.contains(route.editor) {
            out.append(route.editor)
        }
        return out
    }

    /// Bereiche eines Reiters, in fester Reihenfolge.
    static func areas(of tab: Tab) -> [Area] { Area.allCases.filter { $0.tab == tab } }

    /// Suche ohne Rücksicht auf Groß-/Kleinschreibung und Umlaute; jedes Wort muss in Titel, Suchwörtern oder Pfad
    /// vorkommen, Treffer im Titel zuerst (gleiche Regel wie das Hilfe-Center). Leere Suche: keine Treffer.
    /// Was der Schutz verbirgt, wird nicht gefunden (Abnahmeregel: Schutz schlägt Suche).
    static func search(_ query: String, for audience: SettingsAudience = SettingsAudience()) -> [FunctionRoute] {
        let trimmed: String = query.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return [] }
        // Nur Funktionen aus dem Routenvertrag, die gebaut und sichtbar sind; offene Funktionen stehen gar nicht in `all`
        // (`FunctionRoute.openFunctions`). Vor dem Anzeigen die Schutzprüfung (V3).
        let visible: [FunctionRoute] = FunctionRoute.all.filter { $0.isShown(for: audience) }
        let items: [(id: String, title: String, body: String)] = visible.map { route in
            (id: route.key, title: route.title, body: route.keywords + " " + route.path)
        }
        let keys: [String] = HelpCenter.search(trimmed, in: items)
        return keys.compactMap { key in visible.first { $0.key == key } }
    }
}

/// Bearbeitungsort, den ein Treffer oder eine Zeile öffnet. `appData`: steht direkt auf „App und Daten“ (Abo,
/// Datenblatt, Zustimmung, Sprache, Löschen aus dem Kern), dann schließt der Treffer nur die Suche.
enum SettingsPage: String, CaseIterable, Identifiable, Hashable {
    case appData
    case helpCenter, edHelp, sources
    case reminders, health, watch, widgets, siri
    case todayLayout, units, export, backup
    case goalEditor, dailyTargets, program, training, goalMode, goalHistory, goalFine
    case weekPlan, recipes, shopping, exclusions, myFoods, foodFine
    case trackedMeasures, bodySettings, diaryDisplay
    /// `AD-ZAHL` Zahlenarme Ansicht (E-31) und `FS-WIEG` Wiegung, der eine Gewichtseditor (F5, Suchprobe „früher wiegen“).
    case fewNumbers, weighIn
    /// F7–F9: `PL-FEST` Feste Mahlzeiten, `PL-PLAN` Mahlzeit einplanen (Suchprobe „Restaurant“), `TB-STAND`
    /// Erfassungsstand (Suchprobe „Fastentag“ → „Nichts gegessen“), `TB-SUM` Tagessumme, `AD-DATEN` Datenblatt und
    /// `AD-SICH-EIN` der eine Import (Suchprobe „umziehen“, „Backup“).
    case fixedMeals, planMeal, diaryState, diarySum, dataSheet, restore
    /// Entschieden 30.11.2026: `AD-NAME` Profilname (34) und `AD-EIN` Eintrage-Einstellungen (Alkohol, 33).
    case profileName, logSettings

    /// Seiten mit Texten unter `own4.page.` (F8/F9).
    private var isOwn4: Bool {
        switch self {
        case .fixedMeals, .planMeal, .diaryState, .diarySum, .dataSheet, .restore, .myFoods: return true
        default: return false
        }
    }

    var id: String { rawValue }

    /// Name und Zweck-Zeile der Seite (für Zeilen in „App und Daten“).
    var title: String {
        switch self {
        case .fewNumbers: return T("prot4.page.fewNumbers")
        case .weighIn: return T("prot4.page.weighIn")
        case .profileName: return T("dec5.page.profileName")
        case .logSettings: return T("dec5.page.logSettings")
        default: return isOwn4 ? T("own4.page.\(rawValue)") : T("plan3.page.\(rawValue)")
        }
    }

    var purpose: String {
        switch self {
        case .fewNumbers: return T("prot4.page.fewNumbers.d")
        case .weighIn: return T("prot4.page.weighIn.d")
        case .profileName: return T("dec5.page.profileName.d")
        case .logSettings: return T("dec5.page.logSettings.d")
        default: return isOwn4 ? T("own4.page.\(rawValue).d") : T("plan3.page.\(rawValue).d")
        }
    }

    var symbol: String {
        switch self {
        case .appData: return "gearshape"
        case .helpCenter: return "questionmark.circle"
        case .edHelp: return "heart.text.square"
        case .sources: return "text.book.closed"
        case .reminders: return "bell"
        case .health: return "heart"
        case .watch: return "applewatch"
        case .widgets: return "square.grid.2x2"
        case .siri: return "mic"
        case .todayLayout: return "rectangle.3.group"
        case .units: return "ruler"
        case .export: return "tablecells"
        case .backup: return "lock.doc"
        case .goalEditor: return "scope"
        case .dailyTargets: return "chart.bar.xaxis"
        case .program: return "person.2"
        case .training: return "figure.strengthtraining.traditional"
        case .goalMode: return "lock"
        case .goalHistory: return "clock.arrow.circlepath"
        case .goalFine: return "slider.horizontal.3"
        case .weekPlan: return "calendar"
        case .recipes: return "book"
        case .shopping: return "cart"
        case .exclusions: return "nosign"
        case .myFoods: return "books.vertical"
        case .foodFine: return "slider.horizontal.3"
        case .trackedMeasures: return "ruler"
        case .bodySettings: return "figure.arms.open"
        case .diaryDisplay: return "list.bullet.rectangle"
        case .fewNumbers: return "textformat.123"
        case .weighIn: return "scalemass"
        case .fixedMeals: return "calendar.badge.clock"
        case .planMeal: return "calendar.badge.plus"
        case .diaryState: return "checklist"
        case .diarySum: return "sum"
        case .dataSheet: return "hand.raised"
        case .restore: return "arrow.down.doc"
        case .profileName: return "person.text.rectangle"
        case .logSettings: return "square.and.pencil"
        }
    }

    /// Diese Seiten bringen eine eigene Navigation mit und öffnen sich deshalb als Blatt statt als Unterseite.
    var opensAsSheet: Bool {
        switch self {
        case .diaryDisplay, .weighIn, .planMeal, .diaryState, .diarySum, .restore: return true
        default: return false
        }
    }
}
