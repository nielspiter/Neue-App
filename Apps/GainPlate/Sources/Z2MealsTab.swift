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

    /// Wie oft ein Gericht insgesamt eingetragen wurde (für die Zeile „3 ×“).
    static func count(of name: String, in meals: [Meal]) -> Int {
        let k: String = key(name)
        return meals.filter { key($0.name) == k }.count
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
    static func byTimeOfDay(_ recent: [Meal], calendar: Calendar = .current) -> [TodayTimeGroups.Group] {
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
    static func inKind(_ recent: [Meal], kind: TodayTimeGroups.Kind, calendar: Calendar = .current) -> [Meal] {
        recent.filter { TodayTimeGroups.kind(for: $0.date, calendar: calendar) == kind }
    }
}
