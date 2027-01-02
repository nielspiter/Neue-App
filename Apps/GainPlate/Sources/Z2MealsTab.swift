import Foundation

/// GP-0294 (Soll-Video 9.12.2026, Paket 4): vierter Reiter „Mahlzeiten“, damit der Foto-Knopf in der Mitte der Menüleiste
/// steht (Heute | Mahlzeiten | Foto | Fortschritt | Profil; der Kern setzt den Knopf nach der Hälfte der Reiter).
/// Inhalt mit eigenem Nutzen statt einer leeren Seite: frühere Mahlzeiten suchen, Gemerktes und zuletzt Gegessenes mit
/// einem Tipp wieder eintragen. Der Kalender bleibt auf „Heute“ (Paket 2), hier gibt es keinen zweiten.
enum Z2MealsTab {
    static let tabID = "meals"

    /// Nur neue Oberfläche mit Stufe 2 (nie den Schlüssel roh lesen, Test D237).
    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Höchstens so viele verschiedene Gerichte unter „Zuletzt gegessen“ (eine Bildschirmlänge plus etwas Scrollen).
    static let recentLimit = 30

    /// Vergleichsschreibweise: klein, ohne Akzente, ohne Leerzeichen am Rand.
    static func key(_ name: String) -> String {
        name.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "en_US_POSIX"))
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Passt der Name zur Suche? Leere Suche passt immer.
    static func matches(_ name: String, query: String) -> Bool {
        let q: String = key(query)
        return q.isEmpty || key(name).contains(q)
    }

    /// Verschiedene Gerichte, das jüngste zuerst; jedes Gericht nur einmal (der jüngste Eintrag zählt). Ohne Namen nicht.
    static func recent(_ meals: [Meal], query: String = "", limit: Int = recentLimit) -> [Meal] {
        var seen = Set<String>()
        var out: [Meal] = []
        for meal in meals.sorted(by: { $0.date > $1.date }) {
            let k: String = key(meal.name)
            guard !k.isEmpty, !seen.contains(k), matches(meal.name, query: query) else { continue }
            seen.insert(k)
            out.append(meal)
            if out.count >= limit { break }
        }
        return out
    }

    /// Frühere Gerichte ohne die, die heute schon zu dieser Tageszeit eingetragen sind (gleicher Name zählt als dasselbe).
    static func notEaten(_ recent: [Meal], today: [Meal]) -> [Meal] {
        let eaten: Set<String> = Set(today.map { key($0.name) })
        return recent.filter { !eaten.contains(key($0.name)) }
    }

    /// Wie oft ein Gericht insgesamt eingetragen wurde (für die Zeile „3 ×“).
    static func count(of name: String, in meals: [Meal]) -> Int {
        let k: String = key(name)
        return meals.filter { key($0.name) == k }.count
    }
}

// MARK: GP-0370 Planen

extension Z2MealsTab {
    /// Wege zum Vorplanen unten auf „Mahlzeiten“.
    static let planPages: [SettingsPage] = [.weekPlan, .shopping, .fixedMeals]

    static func planTitleKey(_ page: SettingsPage) -> String {
        switch page {
        case .shopping: return "plan3.page.shopping"
        case .fixedMeals: return "gp370.plan.fixed"
        default: return "gp370.plan.week"
        }
    }
}

// MARK: GP-0300 (Rückmeldung Niels 9.12., Teil 2): Verbund „Passt noch in deinen Tag“ + „Nach Tageszeit“

extension Z2MealsTab {
    /// Höchstens so viele Vorschläge unter „Passt noch in deinen Tag“.
    static let fittingLimit = 5

    /// Obergrenze des Tages: obere Grenze des Sollbereichs (falls eingeschaltet), sonst das Tagesziel des Plans.
    static func dayTop(range: Z2TargetRange.Range?, planTarget: Double?) -> Double? {
        if let range { return range.high }
        guard let target = planTarget, target > 0 else { return nil }
        return target
    }

    /// Was heute noch frei ist (nie unter 0); nil ohne Ziel.
    static func room(eatenToday: Double, top: Double?) -> Double? {
        top.map { max($0 - eatenToday, 0) }
    }

    /// Frühere Gerichte, die noch in den Tag passen (kcal > 0 und höchstens der Rest), jüngste zuerst.
    static func fitting(_ recent: [Meal], room: Double?, limit: Int = fittingLimit) -> [Meal] {
        guard let room, room > 0 else { return [] }
        return Array(recent.filter { $0.kcal > 0 && $0.kcal <= room }.prefix(limit))
    }

    /// Frühere Gerichte nach Tageszeit des letzten Eintrags (Frühstück, Mittag, Abend, Zwischendurch).
    static func byTimeOfDay(_ recent: [Meal], calendar: Calendar = .app) -> [TodayTimeGroups.Group] {
        TodayTimeGroups.groups(of: recent, calendar: calendar)
    }

    /// GP-0335: kurze Reiter-Namen (Früh, Mittag, Abend, Snack), damit vier Reiter nebeneinander passen.
    static func tabKey(_ kind: TodayTimeGroups.Kind) -> String {
        switch kind {
        case .breakfast: return "gp335.tab.breakfast"
        case .lunch: return "gp335.tab.lunch"
        case .dinner: return "gp335.tab.dinner"
        case .snack: return "gp335.tab.snack"
        }
    }

    /// GP-0335 (Vorschau „Mahlzeiten Platz 3“, Reiter nach Tageszeit): frühere Gerichte aus einer Tageszeit.
    static func inKind(_ recent: [Meal], kind: TodayTimeGroups.Kind, calendar: Calendar = .app) -> [Meal] {
        recent.filter { TodayTimeGroups.kind(for: $0.date, calendar: calendar) == kind }
    }
}

// MARK: GP-0356 (Auswahl des Inhabers 13.12., Punkt 4): Mahlzeiten = Platz 4 oben, Platz 1 unten

/// Oben wie Platz 4: Suchfeld „Mahlzeit suchen“, darunter die Reiter in der Reihenfolge Alle, Zuletzt, Gemerkt, je Zeile
/// ein Plus zum Eintragen. Darunter wie Platz 1 die Gruppen Frühstück, Mittag, Abend, sonstige Mahlzeit. „Passt noch in
/// deinen Tag“ fällt weg (nur noch über das Archiv).
extension Z2MealsTab {
    enum ListTab: String, CaseIterable, Hashable {
        case all, recent, saved

        var titleKey: String {
            switch self {
            case .all: return "gp356.meals.tab.all"
            case .recent: return "gp356.meals.tab.recent"
            case .saved: return "gp356.meals.tab.saved"
            }
        }

        var emptyKey: String {
            switch self {
            case .all, .recent: return "gp356.meals.empty.recent"
            case .saved: return "gp356.meals.empty.saved"
            }
        }
    }

    /// Reihenfolge wie vom Inhaber genannt.
    static let listTabs: [ListTab] = [.all, .recent, .saved]

    enum Source: Equatable { case recent, saved }

    /// Eine Zeile eines Reiters; `id` ist der gefaltete Name (gleicher Name = dieselbe Mahlzeit).
    struct Entry: Identifiable, Equatable {
        let id: String
        let source: Source
    }

    /// Zeilen je Reiter. „Zuletzt“: frühere Mahlzeiten, neueste zuerst (schon ohne Doppelte, `recent`). „Gemerkt“: gemerkte
    /// Mahlzeiten. „Alle“: zuerst die früheren, dann Gemerktes, das noch nicht darunter steht; kein Name zweimal.
    static func entries(for tab: ListTab, recent: [String], saved: [String]) -> [Entry] {
        let recentEntries: [Entry] = unique(recent).map { Entry(id: $0, source: .recent) }
        let savedEntries: [Entry] = unique(saved).map { Entry(id: $0, source: .saved) }
        switch tab {
        case .recent: return recentEntries
        case .saved: return savedEntries
        case .all:
            let seen: Set<String> = Set(recentEntries.map(\.id))
            return recentEntries + savedEntries.filter { !seen.contains($0.id) }
        }
    }

    /// Gefaltete Namen ohne Leere und Doppelte, Reihenfolge bleibt.
    static func unique(_ names: [String]) -> [String] {
        var seen = Set<String>()
        var out: [String] = []
        for name in names {
            let k: String = key(name)
            guard !k.isEmpty, !seen.contains(k) else { continue }
            seen.insert(k)
            out.append(k)
        }
        return out
    }

    /// Überschrift der Gruppe in der Übersicht; die vierte heißt nach der Wahl vom 13.12. „Sonstige Mahlzeit“.
    static func overviewTitleKey(_ kind: TodayTimeGroups.Kind) -> String {
        kind == .snack ? "gp356.meals.group.other" : kind.titleKey
    }

    static let keys: [String] = ["gp356.meals.search", "gp356.meals.tabs", "gp356.meals.tab.all", "gp356.meals.tab.recent",
                                 "gp356.meals.tab.saved", "gp356.meals.empty.recent", "gp356.meals.empty.saved",
                                 "gp356.meals.group.other"]
}
