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
    static func options(slot: PlanDish.Slot, appetite: String?) -> [PlanDish] {
        var options = PlanDish.all.filter { $0.slot == slot }
        if appetite == "hard" {
            let easy = options.filter(\.easy)
            if !easy.isEmpty { options = easy }
        }
        return options
    }

    /// Nächstes Gericht für denselben Platz (ein Tipper „anderes Gericht“).
    static func alternative(to id: String, slot: PlanDish.Slot, appetite: String?) -> PlanDish? {
        let options = options(slot: slot, appetite: appetite)
        guard options.count > 1 else { return nil }
        let i = options.firstIndex { $0.id == id } ?? -1
        return options[(i + 1) % options.count]
    }

    /// Schlüssel eines getauschten Platzes: „Tag-Platz“, z. B. „2-1“ für Mittwoch Mittag.
    static func swapKey(day: Int, slot: PlanDish.Slot) -> String { "\(day)-\(slot.rawValue)" }

    /// `swaps`: vom Nutzer getauschte Gerichte (Schlüssel `swapKey`, Wert Gericht-Kennung); der Faktor rechnet neu.
    static func make(kcalTarget: Double, appetite: String?, start: Date = .now, swaps: [String: String] = [:],
                     targetOn: ((Date) -> Double)? = nil,
                     calendar: Calendar = Calendar(identifier: .iso8601)) -> WeekPlan {
        let monday = calendar.dateInterval(of: .weekOfYear, for: start)?.start ?? calendar.startOfDay(for: start)
        let week = calendar.component(.weekOfYear, from: monday)
        let small = appetite == "hard"
        let days: [Day] = (0..<7).map { i in
            let date = calendar.date(byAdding: .day, value: i, to: monday) ?? monday
            let dishes = PlanDish.Slot.allCases.map { slot -> PlanDish in
                if let id = swaps[swapKey(day: i, slot: slot)], let swapped = PlanDish.all.first(where: { $0.id == id && $0.slot == slot }) {
                    return swapped
                }
                let options = options(slot: slot, appetite: small ? "hard" : appetite)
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
