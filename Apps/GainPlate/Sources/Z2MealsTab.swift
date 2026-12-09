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
