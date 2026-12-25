import Foundation

/// Ideen auf „Heute“ (G-19): höchstens zwei, zuerst eigene Speisen (Favoriten, „Oft gegessen“), dann die feste Liste.
/// „Heute nichts vorschlagen“ gilt bis morgen, „Pause“ bis sie im Profil wieder eingeschaltet wird.
/// In jedem Schutzfall nie (G-14, `Protection.allowsFoodSuggestions`).
enum TodayIdeas {
    /// Höchstens so viele Ideen; „Andere Idee“ wechselt nur zwischen diesen.
    static let limit = 2
    /// Pause der Ideen (Profil schaltet sie wieder ein).
    static let pausedKey = "gain.ideas.paused"
    /// Tag, an dem „Heute nichts vorschlagen“ gewählt wurde (`dayKey`).
    static let skipDayKey = "gain.ideas.skipDay"

    /// Eine eigene Speise als Kandidat: Favorit oder oft gegessen.
    struct Own: Equatable {
        let id: String
        let name: String
        let kcal: Double
        let protein: Double
    }

    /// Eine Idee, wie sie auf der Karte steht.
    struct Idea: Equatable, Identifiable {
        enum Source: Equatable {
            /// Eigene Speise (Kennung aus `Own.id`).
            case own(String)
            /// Feste Liste (`FillUpFood.id`).
            case list(String)
        }

        let source: Source
        let name: String
        let kcal: Double
        let protein: Double
        let drinkable: Bool

        var id: String {
            switch source {
            case .own(let key): return "own:" + key
            case .list(let key): return "list:" + key
            }
        }

        var isOwn: Bool {
            if case .own = source { return true }
            return false
        }
    }

    /// Idee an Stelle `index`; „Andere Idee“ wechselt und fängt am Ende wieder vorn an.
    static func current(_ ideas: [Idea], index: Int) -> Idea? {
        guard !ideas.isEmpty else { return nil }
        return ideas[((index % ideas.count) + ideas.count) % ideas.count]
    }

    static func dayKey(_ date: Date, calendar: Calendar = .current) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    /// Ob die Karte heute überhaupt eine Idee zeigt.
    static func shows(paused: Bool, skippedDay: String, now: Date = .now, protection: Protection,
                      calendar: Calendar = .current) -> Bool {
        guard !protection.isActive, !paused else { return false }
        return skippedDay != dayKey(now, calendar: calendar)
    }

    /// Höchstens `limit` Ideen: eigene Speisen zuerst (in ihrer Reihenfolge), wenn sie in die Lücke passen,
    /// danach die feste Liste (schon nach Appetit und Ausschlüssen sortiert, `FillUpFood.ranked`).
    /// Gleiche Namen erscheinen nur einmal. Ohne offene Lücke keine Idee.
    /// `withinBudget` (Halten, Definieren, Abnehmen): nur, was noch ganz ins Tagesziel passt, eiweißreiche zuerst.
    /// Dann ist es „Was passt heute noch?“ als Budget, nie eine Aufforderung, mehr zu essen.
    static func pick(own: [Own], list: [FillUpFood], remainingKcal: Double, limit: Int = TodayIdeas.limit,
                     withinBudget: Bool = false) -> [Idea] {
        guard remainingKcal >= 80, limit > 0 else { return [] }
        var picked: [Idea] = []
        var names: Set<String> = []
        func add(_ idea: Idea) {
            let key = Favorites.key(idea.name)
            guard picked.count < limit, !key.isEmpty, !names.contains(key) else { return }
            names.insert(key)
            picked.append(idea)
        }
        let tolerance: Double = withinBudget ? 0 : 150
        for item in own where item.kcal >= 50 && item.kcal <= remainingKcal + tolerance {
            add(Idea(source: .own(item.id), name: item.name, kcal: item.kcal, protein: item.protein, drinkable: false))
        }
        let foods: [FillUpFood] = withinBudget
            ? list.filter { $0.kcal <= remainingKcal && $0.protein / max($0.kcal, 1) >= 0.05 }
                .sorted { a, b in
                    let da = a.protein / max(a.kcal, 1), db = b.protein / max(b.kcal, 1)
                    return da == db ? a.id < b.id : da > db
                }
            : list
        for food in foods {
            add(Idea(source: .list(food.id), name: food.name, kcal: food.kcal, protein: food.protein, drinkable: food.drinkable))
        }
        return picked
    }
}
