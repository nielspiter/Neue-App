import Foundation

/// Wochenplan mit Einkaufsliste (Vorlage BULKR „Meal Plan“, Yazio „Rezepte und Einkaufsliste“), ganz ohne KI und auf dem Gerät.
/// Reine Rechenteile ohne Ansicht, damit sie später in den Familien-Baustein wandern können (APP.md).
struct PlanIngredient: Hashable {
    let id: String
    let grams: Double
}

struct PlanDish: Identifiable, Hashable {
    enum Slot: Int, CaseIterable { case breakfast, lunch, dinner, snack }
    let id: String
    let slot: Slot
    let kcal: Double
    let protein: Double
    let ingredients: [PlanIngredient]
    /// Leicht zu essen bei kleinem Appetit (flüssig, weich, wenig kauen).
    let easy: Bool

    /// Feste Liste mit üblichen Nährwerten (BLS/USDA, gerundet) für eine Portion.
    static let all: [PlanDish] = [
        PlanDish(id: "oatbowl", slot: .breakfast, kcal: 850, protein: 32, ingredients: [
            .init(id: "oats", grams: 100), .init(id: "milk", grams: 300), .init(id: "banana", grams: 120), .init(id: "peanutbutter", grams: 30)], easy: true),
        PlanDish(id: "eggtoast", slot: .breakfast, kcal: 790, protein: 41, ingredients: [
            .init(id: "eggs", grams: 165), .init(id: "bread", grams: 120), .init(id: "cheese", grams: 40), .init(id: "oil", grams: 10)], easy: false),
        PlanDish(id: "skyrbowl", slot: .breakfast, kcal: 670, protein: 42, ingredients: [
            .init(id: "skyr", grams: 250), .init(id: "oats", grams: 60), .init(id: "berries", grams: 100), .init(id: "honey", grams: 20), .init(id: "nuts", grams: 30)], easy: true),
        PlanDish(id: "chickenrice", slot: .lunch, kcal: 735, protein: 51, ingredients: [
            .init(id: "chicken", grams: 180), .init(id: "rice", grams: 100), .init(id: "broccoli", grams: 150), .init(id: "oil", grams: 15)], easy: false),
        PlanDish(id: "bolognese", slot: .lunch, kcal: 965, protein: 53, ingredients: [
            .init(id: "pasta", grams: 125), .init(id: "beef", grams: 150), .init(id: "tomatosauce", grams: 150), .init(id: "cheese", grams: 20)], easy: true),
        PlanDish(id: "beanwrap", slot: .lunch, kcal: 910, protein: 36, ingredients: [
            .init(id: "wraps", grams: 120), .init(id: "beans", grams: 150), .init(id: "cheese", grams: 40), .init(id: "rice", grams: 60)], easy: false),
        PlanDish(id: "salmonpotato", slot: .dinner, kcal: 780, protein: 47, ingredients: [
            .init(id: "salmon", grams: 180), .init(id: "potatoes", grams: 350), .init(id: "broccoli", grams: 150), .init(id: "oil", grams: 10)], easy: false),
        PlanDish(id: "chickenpasta", slot: .dinner, kcal: 765, protein: 52, ingredients: [
            .init(id: "pasta", grams: 125), .init(id: "chicken", grams: 150), .init(id: "tomatosauce", grams: 150), .init(id: "oil", grams: 10)], easy: true),
        PlanDish(id: "potatoeggpan", slot: .dinner, kcal: 805, protein: 38, ingredients: [
            .init(id: "potatoes", grams: 350), .init(id: "eggs", grams: 165), .init(id: "cheese", grams: 40), .init(id: "oil", grams: 15)], easy: true),
        PlanDish(id: "shake", slot: .snack, kcal: 730, protein: 29, ingredients: [
            .init(id: "milk", grams: 400), .init(id: "banana", grams: 120), .init(id: "oats", grams: 50), .init(id: "peanutbutter", grams: 30)], easy: true),
        PlanDish(id: "yoghurtnuts", slot: .snack, kcal: 490, protein: 17, ingredients: [
            .init(id: "yoghurt", grams: 250), .init(id: "nuts", grams: 40), .init(id: "honey", grams: 20)], easy: true),
        PlanDish(id: "cheesebread", slot: .snack, kcal: 450, protein: 21, ingredients: [
            .init(id: "bread", grams: 100), .init(id: "cheese", grams: 50)], easy: false),
        // Frühstück
        PlanDish(id: "semolinapudding", slot: .breakfast, kcal: 710, protein: 22, ingredients: [
            .init(id: "milk", grams: 400), .init(id: "semolina", grams: 80), .init(id: "butter", grams: 10), .init(id: "honey", grams: 20), .init(id: "berries", grams: 100)], easy: true),
        PlanDish(id: "pancakes", slot: .breakfast, kcal: 865, protein: 31, ingredients: [
            .init(id: "flour", grams: 100), .init(id: "milk", grams: 200), .init(id: "eggs", grams: 110), .init(id: "oil", grams: 15), .init(id: "honey", grams: 30)], easy: false),
        PlanDish(id: "quarkbowl", slot: .breakfast, kcal: 830, protein: 38, ingredients: [
            .init(id: "quark", grams: 250), .init(id: "banana", grams: 120), .init(id: "oats", grams: 40), .init(id: "nuts", grams: 20), .init(id: "honey", grams: 15)], easy: true),
        PlanDish(id: "avocadotoast", slot: .breakfast, kcal: 705, protein: 26, ingredients: [
            .init(id: "bread", grams: 120), .init(id: "avocado", grams: 100), .init(id: "eggs", grams: 110), .init(id: "butter", grams: 10)], easy: false),
        // Mittag
        PlanDish(id: "lentilstew", slot: .lunch, kcal: 850, protein: 36, ingredients: [
            .init(id: "lentils", grams: 100), .init(id: "potatoes", grams: 250), .init(id: "carrots", grams: 100), .init(id: "oil", grams: 15), .init(id: "bread", grams: 60)], easy: true),
        PlanDish(id: "cheesespaetzle", slot: .lunch, kcal: 810, protein: 34, ingredients: [
            .init(id: "spaetzle", grams: 125), .init(id: "cheese", grams: 70), .init(id: "butter", grams: 15)], easy: true),
        PlanDish(id: "chiliconcarne", slot: .lunch, kcal: 950, protein: 48, ingredients: [
            .init(id: "beef", grams: 150), .init(id: "beans", grams: 150), .init(id: "rice", grams: 70), .init(id: "tomatosauce", grams: 150), .init(id: "oil", grams: 10)], easy: false),
        PlanDish(id: "tunapasta", slot: .lunch, kcal: 870, protein: 48, ingredients: [
            .init(id: "pasta", grams: 125), .init(id: "tuna", grams: 100), .init(id: "tomatosauce", grams: 150), .init(id: "oil", grams: 10), .init(id: "cheese", grams: 20)], easy: true),
        // Abend
        PlanDish(id: "fishmash", slot: .dinner, kcal: 825, protein: 27, ingredients: [
            .init(id: "fishfingers", grams: 150), .init(id: "potatoes", grams: 300), .init(id: "milk", grams: 100), .init(id: "butter", grams: 20), .init(id: "oil", grams: 10)], easy: true),
        PlanDish(id: "spinachpotato", slot: .dinner, kcal: 790, protein: 28, ingredients: [
            .init(id: "potatoes", grams: 350), .init(id: "spinach", grams: 200), .init(id: "cream", grams: 50), .init(id: "eggs", grams: 110), .init(id: "butter", grams: 10), .init(id: "oil", grams: 10)], easy: true),
        PlanDish(id: "chickpeacurry", slot: .dinner, kcal: 910, protein: 26, ingredients: [
            .init(id: "chickpeas", grams: 200), .init(id: "coconutmilk", grams: 150), .init(id: "rice", grams: 80), .init(id: "spinach", grams: 100), .init(id: "oil", grams: 10)], easy: false),
        PlanDish(id: "creamchicken", slot: .dinner, kcal: 860, protein: 43, ingredients: [
            .init(id: "chicken", grams: 150), .init(id: "cream", grams: 100), .init(id: "rice", grams: 90), .init(id: "oil", grams: 10)], easy: true),
        // Zwischendurch
        PlanDish(id: "ricepudding", slot: .snack, kcal: 605, protein: 17, ingredients: [
            .init(id: "puddingrice", grams: 70), .init(id: "milk", grams: 350), .init(id: "honey", grams: 20), .init(id: "butter", grams: 10)], easy: true),
        PlanDish(id: "cocoashake", slot: .snack, kcal: 600, protein: 35, ingredients: [
            .init(id: "milk", grams: 300), .init(id: "skyr", grams: 150), .init(id: "banana", grams: 120), .init(id: "cocoa", grams: 10), .init(id: "peanutbutter", grams: 20), .init(id: "honey", grams: 15)], easy: true),
        PlanDish(id: "smoothie", slot: .snack, kcal: 555, protein: 19, ingredients: [
            .init(id: "yoghurt", grams: 250), .init(id: "berries", grams: 125), .init(id: "oats", grams: 40), .init(id: "nuts", grams: 20), .init(id: "honey", grams: 20)], easy: true),
        PlanDish(id: "tunabread", slot: .snack, kcal: 515, protein: 30, ingredients: [
            .init(id: "bread", grams: 100), .init(id: "tuna", grams: 80), .init(id: "creamcheese", grams: 40)], easy: false)
    ]
}

struct WeekPlan: Equatable {
    struct Day: Equatable {
        let date: Date
        let dishes: [PlanDish]
        /// Portionsfaktor für den Tag (0,75 bis 1,5 in Zehntel-Schritten), damit der Tag zum Ziel passt.
        let factor: Double
        /// Tagesziel (an Trainingstagen höher).
        var target: Double = 0
        var kcal: Double { dishes.reduce(0) { $0 + $1.kcal } * factor }
        var protein: Double { dishes.reduce(0) { $0 + $1.protein } * factor }
    }

    struct ShoppingItem: Identifiable, Equatable {
        let id: String
        let grams: Double
    }

    let weekStart: Date
    let days: [Day]

    /// Kennung der Woche für gespeicherte Häkchen der Einkaufsliste.
    var key: String {
        let c = Calendar(identifier: .iso8601).dateComponents([.yearForWeekOfYear, .weekOfYear], from: weekStart)
        return "\(c.yearForWeekOfYear ?? 0)-\(c.weekOfYear ?? 0)"
    }

    /// Plan für die Woche ab `start` (Montag). Gerichte wechseln sich ab, jede Woche anders begonnen.
    /// Kleiner Appetit: leicht zu essende Gerichte bevorzugt.
    /// Gerichte zur Auswahl für einen Platz (bei kleinem Appetit nur leicht zu essende, solange es welche gibt).
    /// Ausgeschlossenes (G-A19, „Das esse ich nicht“ im Profil) fehlt immer; bleibt nichts übrig, ist die Liste leer
    /// und der Platz fällt an dem Tag weg. Standard ist die gespeicherte Auswahl, damit jeder Aufruf sie beachtet.
    static func options(slot: PlanDish.Slot, appetite: String?,
                        excluding: Set<FoodExclusion> = FoodExclusion.saved) -> [PlanDish] {
        var options = PlanDish.all.filter { $0.slot == slot && !$0.isExcluded(by: excluding) }
        if appetite == "hard" {
            let easy = options.filter(\.easy)
            if !easy.isEmpty { options = easy }
        }
        return options
    }

    /// Nächstes Gericht für denselben Platz (ein Tipper „anderes Gericht“).
    static func alternative(to id: String, slot: PlanDish.Slot, appetite: String?,
                            excluding: Set<FoodExclusion> = FoodExclusion.saved) -> PlanDish? {
        let options = options(slot: slot, appetite: appetite, excluding: excluding)
        guard options.count > 1 else { return nil }
        let i = options.firstIndex { $0.id == id } ?? -1
        return options[(i + 1) % options.count]
    }

    /// Schlüssel eines getauschten Platzes: „Tag-Platz“, z. B. „2-1“ für Mittwoch Mittag.
    static func swapKey(day: Int, slot: PlanDish.Slot) -> String { "\(day)-\(slot.rawValue)" }

    /// `swaps`: vom Nutzer getauschte Gerichte (Schlüssel `swapKey`, Wert Gericht-Kennung); der Faktor rechnet neu.
    static func make(kcalTarget: Double, appetite: String?, start: Date = .now, swaps: [String: String] = [:],
                     targetOn: ((Date) -> Double)? = nil,
                     excluding: Set<FoodExclusion> = FoodExclusion.saved,
                     calendar: Calendar = Calendar(identifier: .iso8601)) -> WeekPlan {
        let monday = calendar.dateInterval(of: .weekOfYear, for: start)?.start ?? calendar.startOfDay(for: start)
        let week = calendar.component(.weekOfYear, from: monday)
        let small = appetite == "hard"
        let days: [Day] = (0..<7).map { i in
            let date = calendar.date(byAdding: .day, value: i, to: monday) ?? monday
            let dishes = PlanDish.Slot.allCases.compactMap { slot -> PlanDish? in
                // Ein früher getauschtes Gericht gilt nur, solange es nicht ausgeschlossen ist.
                if let id = swaps[swapKey(day: i, slot: slot)],
                   let swapped = PlanDish.all.first(where: { $0.id == id && $0.slot == slot }),
                   !swapped.isExcluded(by: excluding) {
                    return swapped
                }
                let options = options(slot: slot, appetite: small ? "hard" : appetite, excluding: excluding)
                guard !options.isEmpty else { return nil }
                return options[(i + week + slot.rawValue) % options.count]
            }
            let base = dishes.reduce(0) { $0 + $1.kcal }
            let target = targetOn?(date) ?? kcalTarget
            return Day(date: date, dishes: dishes, factor: factor(target: target, base: base), target: target)
        }
        return WeekPlan(weekStart: monday, days: days)
    }

    static func factor(target: Double, base: Double) -> Double {
        guard base > 0, target > 0 else { return 1 }
        let raw = min(max(target / base, 0.75), 1.5)
        return (raw * 10).rounded() / 10
    }

    /// Einkaufsliste für die ganzen 7 Tage: Mengen addiert, auf 50 g aufgerundet, größte zuerst.
    var shopping: [ShoppingItem] {
        var sum: [String: Double] = [:]
        for day in days {
            for dish in day.dishes {
                for ing in dish.ingredients { sum[ing.id, default: 0] += ing.grams * day.factor }
            }
        }
        return sum.map { ShoppingItem(id: $0.key, grams: (($0.value / 50).rounded(.up)) * 50) }
            .sorted { $0.grams != $1.grams ? $0.grams > $1.grams : $0.id < $1.id }
    }
}

// MARK: Rezept-Angaben und Ladenbereiche (Vorlage BULKR: Dauer und Etiketten je Rezept, Einkaufswagen)

/// Hinweise je Gericht, aus den Zutaten abgeleitet (keine Allergie-Garantie, nur übliche Zutaten).
enum DishTag: String, CaseIterable {
    case vegetarian, lactose, gluten, nuts, eggs, fish

    var title: String { T("tag.\(rawValue)") }

    static let ingredients: [DishTag: Set<String>] = [
        .lactose: ["milk", "cheese", "skyr", "yoghurt", "quark", "butter", "cream", "creamcheese"],
        .gluten: ["oats", "bread", "pasta", "wraps", "semolina", "flour", "spaetzle", "fishfingers"],
        .nuts: ["nuts", "peanutbutter"],
        .eggs: ["eggs", "spaetzle"],
        .fish: ["salmon", "tuna", "fishfingers"]
    ]
    static let meatAndFish: Set<String> = ["chicken", "beef", "salmon", "tuna", "fishfingers"]
}

extension PlanDish {
    /// Ungefähre Zubereitungszeit in Minuten.
    var minutes: Int { Self.minutesByID[id] ?? 15 }

    /// „Vegetarisch“ zuerst, dann enthaltene Hauptallergene.
    var tags: [DishTag] {
        let ids = Set(ingredients.map(\.id))
        var result: [DishTag] = ids.isDisjoint(with: DishTag.meatAndFish) ? [.vegetarian] : []
        for tag in [DishTag.fish, .lactose, .gluten, .eggs, .nuts] where !ids.isDisjoint(with: DishTag.ingredients[tag] ?? []) {
            result.append(tag)
        }
        return result
    }

    static let minutesByID: [String: Int] = [
        "oatbowl": 5, "eggtoast": 10, "skyrbowl": 3, "chickenrice": 25, "bolognese": 25, "beanwrap": 15,
        "salmonpotato": 30, "chickenpasta": 20, "potatoeggpan": 25, "shake": 3, "yoghurtnuts": 2, "cheesebread": 3,
        "semolinapudding": 10, "pancakes": 20, "quarkbowl": 3, "avocadotoast": 10, "lentilstew": 30, "cheesespaetzle": 20,
        "chiliconcarne": 30, "tunapasta": 15, "fishmash": 25, "spinachpotato": 30, "chickpeacurry": 25, "creamchicken": 25,
        "ricepudding": 30, "cocoashake": 3, "smoothie": 5, "tunabread": 5
    ]
}

/// Einkauf nach Ladenbereichen, in der üblichen Reihenfolge eines Supermarkts.
enum ShopArea: Int, CaseIterable {
    case produce, bakery, dairy, meatFish, frozen, pantry

    var title: String {
        switch self {
        case .produce: return T("area.produce")
        case .bakery: return T("area.bakery")
        case .dairy: return T("area.dairy")
        case .meatFish: return T("area.meatFish")
        case .frozen: return T("area.frozen")
        case .pantry: return T("area.pantry")
        }
    }

    static func of(_ ingredient: String) -> ShopArea {
        switch ingredient {
        case "banana", "berries", "broccoli", "potatoes", "avocado", "carrots": return .produce
        case "bread", "wraps": return .bakery
        case "milk", "cheese", "skyr", "yoghurt", "quark", "butter", "cream", "creamcheese", "eggs": return .dairy
        case "chicken", "beef", "salmon": return .meatFish
        case "fishfingers", "spinach": return .frozen
        default: return .pantry
        }
    }
}

extension WeekPlan {
    /// Einkaufsliste gruppiert nach Ladenbereich; leere Bereiche fehlen.
    var shoppingByArea: [(area: ShopArea, items: [ShoppingItem])] {
        let all = shopping
        var groups: [(area: ShopArea, items: [ShoppingItem])] = []
        for area in ShopArea.allCases {
            let items = all.filter { ShopArea.of($0.id) == area }
            if !items.isEmpty { groups.append((area: area, items: items)) }
        }
        return groups
    }
}
