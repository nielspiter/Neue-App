import Foundation

// Routenvertrag (Navigationskarte Fassung 3, E-40, Teil F Schritt 2, mit dem Urteil zur Karte, Punkt 1 und 10):
// Jede Funktion hat GENAU EINEN Bearbeitungsort (`editor`), dazu benannte Verknüpfungen, den Eingabezusammenhang und
// eine Schutz-Sichtbarkeit. Die Suche oben in „App und Daten“, die Zeilen von „App und Daten“ und die App-Karte im
// Hilfe-Center werden daraus abgeleitet; es gibt kein zweites, getrennt gepflegtes Pfadverzeichnis.
// Neue Funktion = eine Zeile in `FunctionRoute.all`, Titel und Suchwörter in den Übersetzungen
// (`plan3.idx.<key>` und `plan3.idx.<key>.k`).

/// Eine Funktion und ihr verantwortlicher Ort.
struct FunctionRoute: Identifiable, Equatable {
    /// Woher die Eingabe ihren Zusammenhang bekommt (Tag, Mahlzeitenplatz). Einstellungen brauchen keinen.
    enum InputContext: String, Equatable {
        case none, day, daySlot
    }

    /// Wer den Eintrag sehen darf (Schutzmatrix: Normalfall, wenig Appetit, zahlenarm, Schutzfall).
    /// Der Schutz wirkt vor dem Anzeigen: was hier verborgen ist, findet auch die Suche nicht.
    enum Visibility: String, Equatable {
        case always
        /// Nicht im Schutzfall (z. B. Essens-Ideen, Wochenbudget).
        case notInProtection
        /// Nicht im Schutzfall und nicht bei wenig Appetit (Druck durch Optimierung vermeiden).
        case notInProtectionOrLittleAppetite
        /// Nicht in der zahlenarmen Ansicht und nicht im Schutzfall.
        case notWithFewNumbers

        func allows(_ audience: SettingsAudience) -> Bool {
            switch self {
            case .always: return true
            case .notInProtection: return !audience.protection
            case .notInProtectionOrLittleAppetite: return !audience.protection && !audience.littleAppetite
            case .notWithFewNumbers: return !audience.protection && !audience.fewNumbers
            }
        }
    }

    /// Stelle außerhalb des Stammplatzes, die nur verknüpft (kein zweiter Bearbeitungsort).
    enum LinkPlace: String, CaseIterable, Equatable {
        case progressWeekly, progressBody, progressEnergy, logSheet, today, weekPlan

        var title: String { T("plan3.link.\(rawValue)") }
    }

    /// Funktionsnummer aus der Karte (MacroFactor 1–211, E- für eigene Funktionen), damit Karte und Code zusammenpassen.
    let id: String
    /// Schlüssel der Texte.
    let key: String
    /// Bereich, in dem der Bearbeitungsort liegt.
    let area: SettingsIndex.Area
    /// Der eine Bearbeitungsort.
    let editor: SettingsPage
    /// Fester Anker im Bearbeitungsort (Abschnitt), zu dem ein Treffer springt; `nil` = Seitenanfang.
    var anchor: String? = nil
    var links: [LinkPlace] = []
    var context: InputContext = .none
    var visibility: Visibility = .always

    var title: String { T("plan3.idx.\(key)") }
    var keywords: String { T("plan3.idx.\(key).k") }
    var path: String { area.path }

    static func == (lhs: FunctionRoute, rhs: FunctionRoute) -> Bool { lhs.id == rhs.id && lhs.key == rhs.key }

    /// Alle Funktionen mit Bearbeitungsort in Plan, App und Daten, Fortschritt › Körper und Tagebuch › Darstellung,
    /// in der Reihenfolge der Karte (Teil B5, B4, B2). Noch nicht gebaute Funktionen stehen hier nicht (keine Treffer
    /// auf Fehlendes).
    static let all: [FunctionRoute] = [
        // App und Daten › Hilfe
        FunctionRoute(id: "E-39", key: "helpCenter", area: .help, editor: .helpCenter),
        FunctionRoute(id: "E-08", key: "edHelp", area: .help, editor: .edHelp),
        FunctionRoute(id: "199", key: "contact", area: .help, editor: .helpCenter, anchor: "contact"),
        FunctionRoute(id: "E-25", key: "sources", area: .help, editor: .sources),
        // Abo (Kern-Abschnitt auf „App und Daten“)
        FunctionRoute(id: "196", key: "subscription", area: .subscription, editor: .appData),
        // Erinnerungen
        FunctionRoute(id: "E-16", key: "remMeals", area: .reminders, editor: .reminders),
        FunctionRoute(id: "E-16b", key: "remWeight", area: .reminders, editor: .reminders),
        // Verbindungen
        FunctionRoute(id: "168", key: "health", area: .connections, editor: .health),
        FunctionRoute(id: "169", key: "healthBodyFat", area: .connections, editor: .health, links: [.progressBody]),
        FunctionRoute(id: "169b", key: "healthWeight", area: .connections, editor: .health),
        FunctionRoute(id: "169c", key: "healthSteps", area: .connections, editor: .health),
        FunctionRoute(id: "168b", key: "healthWrite", area: .connections, editor: .health),
        FunctionRoute(id: "188", key: "watch", area: .connections, editor: .watch),
        FunctionRoute(id: "E-35", key: "widgets", area: .connections, editor: .widgets),
        FunctionRoute(id: "E-18", key: "siri", area: .connections, editor: .siri),
        // Darstellung
        FunctionRoute(id: "24", key: "todayLayout", area: .display, editor: .todayLayout, links: [.today]),
        FunctionRoute(id: "174", key: "units", area: .display, editor: .units),
        FunctionRoute(id: "175", key: "language", area: .display, editor: .appData),
        // Deine Daten
        FunctionRoute(id: "E-42", key: "dataSheet", area: .data, editor: .appData),
        FunctionRoute(id: "G-26", key: "consent", area: .data, editor: .appData),
        FunctionRoute(id: "181", key: "backup", area: .data, editor: .backup),
        FunctionRoute(id: "178", key: "export", area: .data, editor: .export),
        FunctionRoute(id: "180", key: "deleteAll", area: .data, editor: .appData),
        // Plan › Mein Ziel
        FunctionRoute(id: "10", key: "goal", area: .myGoal, editor: .goalEditor),
        FunctionRoute(id: "133", key: "targets", area: .myGoal, editor: .dailyTargets),
        FunctionRoute(id: "127", key: "program", area: .myGoal, editor: .program),
        FunctionRoute(id: "E-41", key: "training", area: .myGoal, editor: .training),
        FunctionRoute(id: "E-28", key: "goalMode", area: .myGoal, editor: .goalMode),
        FunctionRoute(id: "131", key: "goalHistory", area: .myGoal, editor: .goalHistory),
        // Plan › Mein Ziel › Feineinstellungen zum Ziel
        FunctionRoute(id: "129", key: "budget", area: .goalFine, editor: .goalFine, anchor: "budget",
                      visibility: .notInProtection),
        FunctionRoute(id: "138", key: "checkDay", area: .goalFine, editor: .goalFine, anchor: "check",
                      links: [.progressWeekly]),
        FunctionRoute(id: "144", key: "checkParts", area: .goalFine, editor: .goalFine, anchor: "check",
                      links: [.progressWeekly]),
        FunctionRoute(id: "142", key: "checkPause", area: .goalFine, editor: .goalFine, anchor: "check"),
        FunctionRoute(id: "123", key: "expStart", area: .goalFine, editor: .goalFine, anchor: "expenditure",
                      links: [.progressEnergy]),
        FunctionRoute(id: "124", key: "expFixed", area: .goalFine, editor: .goalFine, anchor: "expenditure",
                      links: [.progressEnergy]),
        FunctionRoute(id: "119", key: "expSince", area: .goalFine, editor: .goalFine, anchor: "expenditure"),
        FunctionRoute(id: "3", key: "redo", area: .goalFine, editor: .goalFine, anchor: "redo"),
        // Plan › Mein Essen
        FunctionRoute(id: "E-09", key: "weekPlan", area: .myFood, editor: .weekPlan),
        FunctionRoute(id: "E-10", key: "recipes", area: .myFood, editor: .recipes),
        FunctionRoute(id: "E-11", key: "shopping", area: .myFood, editor: .shopping),
        FunctionRoute(id: "E-12", key: "exclusions", area: .myFood, editor: .exclusions, links: [.weekPlan]),
        FunctionRoute(id: "77", key: "myFoods", area: .myFood, editor: .myFoods, links: [.logSheet]),
        // Plan › Mein Essen › Feineinstellungen zum Essen
        FunctionRoute(id: "E-07", key: "ideas", area: .foodFine, editor: .foodFine, links: [.today],
                      visibility: .notInProtection),
        FunctionRoute(id: "E-09b", key: "planPrefs", area: .foodFine, editor: .foodFine, links: [.weekPlan]),
        // Fortschritt › Körper
        FunctionRoute(id: "158", key: "measures", area: .body, editor: .trackedMeasures),
        FunctionRoute(id: "166", key: "cycle", area: .body, editor: .bodySettings),
        // Tagebuch › Darstellung
        FunctionRoute(id: "99", key: "diaryView", area: .diaryDisplay, editor: .diaryDisplay),
        FunctionRoute(id: "100", key: "diaryHours", area: .diaryDisplay, editor: .diaryDisplay),
        FunctionRoute(id: "101", key: "diaryHand", area: .diaryDisplay, editor: .diaryDisplay),
        FunctionRoute(id: "104", key: "diaryStrip", area: .diaryDisplay, editor: .diaryDisplay),
        FunctionRoute(id: "106", key: "diarySums", area: .diaryDisplay, editor: .diaryDisplay)
    ]
}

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

    static func current(plan: GainPlan?) -> SettingsAudience {
        SettingsAudience(status: CareStatus(plan: plan))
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

        var id: String { rawValue }

        var tab: Tab {
            switch self {
            case .body: return .progress
            case .diaryDisplay: return .diary
            default: return .plan
            }
        }

        /// Liegt in „App und Daten“ (Plan, oben rechts).
        var isAppData: Bool {
            switch self {
            case .help, .subscription, .reminders, .connections, .display, .data: return true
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
        FunctionRoute.all.filter { $0.area == area && $0.visibility.allows(audience) }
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
        let visible: [FunctionRoute] = FunctionRoute.all.filter { $0.visibility.allows(audience) }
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

    var id: String { rawValue }

    /// Name und Zweck-Zeile der Seite (für Zeilen in „App und Daten“).
    var title: String { T("plan3.page.\(rawValue)") }
    var purpose: String { T("plan3.page.\(rawValue).d") }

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
        }
    }

    /// Diese Seiten bringen eine eigene Navigation mit und öffnen sich deshalb als Blatt statt als Unterseite.
    var opensAsSheet: Bool {
        switch self {
        case .todayLayout, .diaryDisplay: return true
        default: return false
        }
    }
}
