import Foundation

/// Woher die Ideen auf „Heute“ kommen und was ein Tipp darauf einträgt (G-19). Eine Wahrheit für die alte Tageskarte
/// (`TodayNextStepCard`) und die Karte der neuen Oberfläche (`NewTodayIdeasCard`, GP-0119).
extension TodayIdeas {
    /// Feste Liste für die Lücke: Halten, Definieren, Abnehmen leichte Ideen im Budget, sonst Auffüll-Ideen nach Appetit.
    /// „Das esse ich nicht“ (G-A19) fällt immer heraus.
    static func list(remainingKcal: Double, remainingProtein: Double, appetite: String?,
                     excluding: Set<FoodExclusion>, withinBudget: Bool) -> [FillUpFood] {
        withinBudget
            ? FillUpFood.budgetRanked(remainingKcal: remainingKcal, excluding: excluding)
            : FillUpFood.ranked(remainingKcal: remainingKcal, remainingProtein: remainingProtein,
                                appetite: appetite, excluding: excluding)
    }

    /// Eigene Speisen: Favoriten zuerst, dann „Oft gegessen“ (Zahlen wie gespeichert).
    /// Wenig Appetit (E-08, V3): verträglich markierte eigene Lebensmittel und Gerichte zuerst.
    static func ownCandidates(favorites: [FavoriteMeal], meals: [Meal], ownFoods: [OwnFood], ownDishes: [OwnDish],
                              tolerableFirst: Bool) -> [Own] {
        let favs: [Own] = favorites.map {
            Own(id: "fav:" + $0.key, name: $0.name, kcal: $0.kcal, protein: $0.protein)
        }
        let frequent: [Own] = meals.frequent.map {
            Own(id: "meal:" + $0.id.uuidString, name: $0.name, kcal: $0.kcal, protein: $0.protein)
        }
        guard tolerableFirst else { return favs + frequent }
        var tolerable: Set<String> = Set(favorites.filter(\.tolerable).map { "fav:" + $0.key })
        var extra: [Own] = []
        for food in ownFoods where food.tolerable {
            let values: Nutrients = food.values(grams: food.defaultGrams)
            let id: String = "food:" + food.name
            tolerable.insert(id)
            extra.append(Own(id: id, name: food.defaultMealName, kcal: values.kcal, protein: values.protein))
        }
        for dish in ownDishes where dish.tolerable {
            let portion: Nutrients = dish.perPortion
            let id: String = "dish:" + dish.name
            tolerable.insert(id)
            extra.append(Own(id: id, name: dish.name, kcal: portion.kcal, protein: portion.protein))
        }
        return OwnLibrary.ordered(favs + extra + frequent, tolerable: tolerable, tolerableFirst: true)
    }

    /// Der Eintrag zu einer Idee: eigene Speise wie gespeichert (Herkunft und Spanne wandern mit), sonst aus der Liste.
    static func booking(for idea: Idea, favorites: [FavoriteMeal], meals: [Meal], ownFoods: [OwnFood],
                        ownDishes: [OwnDish]) -> Meal? {
        switch idea.source {
        case .own(let id):
            if id.hasPrefix("food:") {
                let name = String(id.dropFirst(5))
                guard let food = ownFoods.first(where: { $0.name == name }) else { return nil }
                return food.meal(grams: food.defaultGrams)
            }
            if id.hasPrefix("dish:") {
                let name = String(id.dropFirst(5))
                return ownDishes.first { $0.name == name }?.portionMeal()
            }
            if id.hasPrefix("fav:") {
                let key = String(id.dropFirst(4))
                return favorites.first { $0.key == key }?.booking()
            }
            let uuid = String(id.dropFirst(5))
            return meals.first { $0.id.uuidString == uuid }?.repeated()
        case .list(let id):
            guard let food = FillUpFood.find(id) else { return nil }
            return Meal(name: food.name, kcal: food.kcal, protein: food.protein, origin: .list)
        }
    }
}

/// GP-0119: Ideen-Karte auf „Heute“ der neuen Oberfläche (Stufe 2), unter der Eintragsliste. Reine Regel ohne Ansicht.
/// Dieselbe Auswahl wie die alte Tageskarte (`TodayIdeas.shows`, `TodayIdeas.pick`): höchstens zwei, eigene Speisen zuerst,
/// „Heute nichts vorschlagen“ bis morgen, Pause bis sie wieder eingeschaltet wird, im Schutzfall nie.
enum NewTodayIdeas {
    enum State: Equatable {
        /// Keine Karte: Stufe 1, anderer Tag, Schutzfall oder keine offene Lücke.
        case hidden
        /// Bis zu zwei Ideen.
        case ideas([TodayIdeas.Idea])
        /// „Heute nichts vorschlagen“ gewählt: eine ruhige Zeile mit „Doch zeigen“.
        case skipped
        /// Pausiert: eine ruhige Zeile mit „Wieder einschalten“ (die Feineinstellungen stehen auf der neuen Oberfläche nicht).
        case paused
    }

    static func state(stage2: Bool, isToday: Bool, own: [TodayIdeas.Own], list: [FillUpFood], remainingKcal: Double,
                      withinBudget: Bool, paused: Bool, skippedDay: String, now: Date = .now, protection: Protection,
                      calendar: Calendar = .current) -> State {
        // Schutz geht vor (G-14, `Protection.allowsFoodSuggestions`): dann gar keine Karte, auch keine Pause-Zeile.
        guard stage2, isToday, !protection.isActive else { return .hidden }
        if paused { return .paused }
        guard TodayIdeas.shows(paused: paused, skippedDay: skippedDay, now: now, protection: protection,
                               calendar: calendar) else { return .skipped }
        let ideas: [TodayIdeas.Idea] = TodayIdeas.pick(own: own, list: list, remainingKcal: remainingKcal,
                                                       withinBudget: withinBudget)
        return ideas.isEmpty ? .hidden : .ideas(ideas)
    }
}
