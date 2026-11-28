import Foundation
import SwiftData
import PhotoCore

// MARK: - Antwort der KI (Format im Proxy unter recipes/menu.ts)

struct MenuAnalysis: Codable, Equatable {
    var isMenu: Bool
    var restaurant: RestaurantInfo
    var currency: String
    var top: [TopDish]
    var avoid: [AvoidDish]
    var allergenNote: String
    var tip: String

    enum CodingKeys: String, CodingKey {
        case isMenu = "is_menu", restaurant, currency, top, avoid, allergenNote = "allergen_note", tip
    }

    /// Brauchbar = eine Speisekarte mit mindestens einem Vorschlag. Sonst kostet das Foto keine Gratis-Analyse.
    var isUsable: Bool { isMenu && !top.isEmpty }

    /// Aufgeräumt: höchstens drei Vorschläge nach Rang, Werte in sinnvollen Grenzen.
    var cleaned: MenuAnalysis {
        var copy = self
        copy.top = top
            .sorted { $0.rank < $1.rank }
            .prefix(3)
            .enumerated()
            .map { index, dish in
                var dish = dish
                dish.rank = index + 1
                dish.fitScore = min(max(dish.fitScore, 0), 100)
                dish.price = max(dish.price, 0)
                let low = max(dish.kcalLow, 0), high = max(dish.kcalHigh, 0)
                dish.kcalLow = min(low, high)
                dish.kcalHigh = max(low, high)
                dish.orderTips = Array(dish.orderTips.filter { !$0.isEmpty }.prefix(3))
                dish.tags = Array(dish.tags.filter { !$0.isEmpty }.prefix(4))
                return dish
            }
        copy.avoid = Array(avoid.prefix(3))
        return copy
    }
}

struct RestaurantInfo: Codable, Equatable {
    var name: String
    var cuisine: String
    var menuLanguage: String

    enum CodingKeys: String, CodingKey {
        case name, cuisine, menuLanguage = "menu_language"
    }
}

struct TopDish: Codable, Equatable, Hashable, Identifiable {
    var id: Int { rank }
    var rank: Int
    var dish: String
    var originalName: String
    var price: Double
    var fitScore: Int
    var why: String
    var tags: [String]
    var kcalLow: Int
    var kcalHigh: Int
    var protein: String
    var orderTips: [String]
    var orderPhrase: String
    var orderPhraseTranslation: String
    var watchOut: [String]

    enum CodingKeys: String, CodingKey {
        case rank, dish, price, why, tags, protein
        case originalName = "original_name", fitScore = "fit_score", kcalLow = "kcal_low", kcalHigh = "kcal_high"
        case orderTips = "order_tips", orderPhrase = "order_phrase", orderPhraseTranslation = "order_phrase_translation"
        case watchOut = "watch_out"
    }

    /// Name auf der Karte anzeigen, wenn er sich von der Übersetzung unterscheidet.
    var showsOriginal: Bool {
        !originalName.isEmpty && originalName.caseInsensitiveCompare(dish) != .orderedSame
    }
}

struct AvoidDish: Codable, Equatable, Hashable {
    var dish: String
    var reason: String
}

// MARK: - Profil aus dem Fragebogen

enum DinerGoal: String, CaseIterable, Identifiable {
    case lighter, muscle, balanced
    var id: String { rawValue }

    var title: String { T("goal.\(rawValue)") }
    var subtitle: String { T("goal.\(rawValue).sub") }
    var symbol: String {
        switch self {
        case .lighter: return "leaf.fill"
        case .muscle: return "dumbbell.fill"
        case .balanced: return "scalemass.fill"
        }
    }
    /// Begriff für die KI.
    var promptValue: String { rawValue }
}

enum Restriction: String, CaseIterable, Identifiable {
    case vegetarian, vegan, gluten, lactose, nuts, seafood, pork
    var id: String { rawValue }

    var title: String { T("restriction.\(rawValue)") }
    var symbol: String {
        switch self {
        case .vegetarian: return "carrot.fill"
        case .vegan: return "leaf.circle.fill"
        case .gluten: return "laurel.leading"
        case .lactose: return "drop.fill"
        case .nuts: return "allergens"
        case .seafood: return "fish.fill"
        case .pork: return "nosign"
        }
    }
    var promptValue: String {
        switch self {
        case .vegetarian: return "vegetarian"
        case .vegan: return "vegan"
        case .gluten: return "gluten allergy/intolerance"
        case .lactose: return "lactose intolerance"
        case .nuts: return "nut allergy"
        case .seafood: return "no fish or seafood (allergy)"
        case .pork: return "no pork"
        }
    }
}

/// Wie hungrig man gerade ist (auf dem Startbildschirm vor dem Foto einstellbar).
enum Hunger: String, CaseIterable, Identifiable {
    case light, normal, big
    var id: String { rawValue }
    var title: String { T("hunger.\(rawValue)") }
    var symbol: String {
        switch self {
        case .light: return "cup.and.saucer.fill"
        case .normal: return "fork.knife"
        case .big: return "flame.fill"
        }
    }
    var promptValue: String {
        switch self {
        case .light: return "only a little hungry, a small dish or starter is fine"
        case .normal: return "normal"
        case .big: return "very hungry, wants a filling main dish"
        }
    }
    static let storageKey = "menuewahl.hunger"
}

struct DinerProfile: Equatable {
    var goal: DinerGoal
    var restrictions: [Restriction]

    init(goal: DinerGoal, restrictions: [Restriction]) {
        self.goal = goal
        self.restrictions = restrictions
    }

    init(answers: OnboardingAnswers) {
        goal = DinerGoal(rawValue: answers["goal"] ?? "") ?? .balanced
        restrictions = answers.list("restrictions").compactMap(Restriction.init(rawValue:))
    }

    /// Angaben für die KI. Vegan schließt vegetarisch ein, doppelte Angaben fallen weg.
    func context(hunger: Hunger) -> [String: String] {
        var context: [String: String] = ["goal": goal.promptValue]
        var list = restrictions
        if list.contains(.vegan) { list.removeAll { $0 == .vegetarian } }
        if !list.isEmpty { context["restrictions"] = list.map(\.promptValue).joined(separator: ", ") }
        if hunger != .normal { context["hunger"] = hunger.promptValue }
        return context
    }

    /// Zurück in die Antworten schreiben (Änderung im Profil).
    func apply(to answers: inout OnboardingAnswers) {
        answers["goal"] = goal.rawValue
        answers["restrictions"] = restrictions.isEmpty ? "none" : restrictions.map(\.rawValue).joined(separator: ",")
    }
}

// MARK: - Gespeicherter Besuch (nur auf dem iPhone)

@Model
final class Visit {
    var date: Date = Date()
    var restaurantName: String = ""
    var cuisine: String = ""
    var menuLanguage: String = ""
    var currency: String = "EUR"
    /// Rang des gewählten Gerichts (1 bis 3), `nil` = noch nichts gewählt.
    var chosenRank: Int?
    var chosenDish: String = ""
    var chosenFit: Int = 0
    var usedWaiterCard: Bool = false
    var goalRaw: String = DinerGoal.balanced.rawValue
    var analysisData: Data?
    @Attribute(.externalStorage) var photo: Data?

    init(analysis: MenuAnalysis, goal: DinerGoal, photo: Data?) {
        self.restaurantName = analysis.restaurant.name.trimmingCharacters(in: .whitespacesAndNewlines)
        self.cuisine = analysis.restaurant.cuisine
        self.menuLanguage = analysis.restaurant.menuLanguage.lowercased()
        self.currency = analysis.currency.isEmpty ? "EUR" : analysis.currency
        self.goalRaw = goal.rawValue
        self.analysisData = try? JSONEncoder().encode(analysis)
        self.photo = photo
    }

    var analysis: MenuAnalysis? {
        analysisData.flatMap { try? JSONDecoder().decode(MenuAnalysis.self, from: $0) }
    }

    var chosen: TopDish? {
        guard let chosenRank else { return nil }
        return analysis?.top.first { $0.rank == chosenRank }
    }

    func choose(_ dish: TopDish) {
        chosenRank = dish.rank
        chosenDish = dish.dish
        chosenFit = dish.fitScore
    }

    var displayName: String { restaurantName.isEmpty ? T("place.unknown") : restaurantName }
}

// MARK: - Auswertungen (reine Rechenlogik, getestet)

struct PlaceSummary: Identifiable, Equatable {
    var id: String { key }
    let key: String
    let name: String
    let cuisine: String
    let visits: Int
    let lastVisit: Date
    /// Am häufigsten gewähltes Gericht.
    let favourite: String?
}

enum MenuInsights {
    /// Ab dieser Passung gilt eine Wahl als "zielgerecht".
    static let goodFit = 70

    static func placeKey(_ name: String) -> String {
        name.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil)
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
    }

    /// Besuche nach Restaurant zusammengefasst, zuletzt besuchtes zuerst. Ohne Namen zählt jeder Besuch einzeln nicht mit.
    static func places(_ visits: [Visit]) -> [PlaceSummary] {
        let named = visits.filter { !placeKey($0.restaurantName).isEmpty }
        let groups = Dictionary(grouping: named) { placeKey($0.restaurantName) }
        return groups.map { key, group in
            let sorted = group.sorted { $0.date > $1.date }
            let dishes = group.compactMap { $0.chosenRank == nil ? nil : $0.chosenDish }.filter { !$0.isEmpty }
            let counts = Dictionary(dishes.map { ($0, 1) }, uniquingKeysWith: +)
            let favourite = counts.max { $0.value == $1.value ? $0.key > $1.key : $0.value < $1.value }?.key
            return PlaceSummary(key: key, name: sorted[0].restaurantName, cuisine: sorted[0].cuisine,
                                visits: group.count, lastVisit: sorted[0].date, favourite: favourite)
        }
        .sorted { $0.lastVisit > $1.lastVisit }
    }

    static func chosen(_ visits: [Visit]) -> [Visit] { visits.filter { $0.chosenRank != nil } }

    /// Durchschnittliche Passung der gewählten Gerichte (0 bis 100), `nil` ohne Wahl.
    static func averageFit(_ visits: [Visit]) -> Int? {
        let fits = chosen(visits).map(\.chosenFit)
        guard !fits.isEmpty else { return nil }
        return Int((Double(fits.reduce(0, +)) / Double(fits.count)).rounded())
    }

    static func goodChoices(_ visits: [Visit]) -> Int {
        chosen(visits).filter { $0.chosenFit >= goodFit }.count
    }

    /// Wie oft die Empfehlung Nummer 1 genommen wurde (Anteil 0 bis 1).
    static func topPickShare(_ visits: [Visit]) -> Double {
        let picks = chosen(visits)
        guard !picks.isEmpty else { return 0 }
        return Double(picks.filter { $0.chosenRank == 1 }.count) / Double(picks.count)
    }

    /// Speisekarte in einer anderen Sprache als der des iPhones.
    static func isForeign(_ visit: Visit, deviceLanguage: String = Locale.current.language.languageCode?.identifier ?? "de") -> Bool {
        let code = visit.menuLanguage.prefix(2)
        return !code.isEmpty && code != deviceLanguage.prefix(2)
    }

    /// Geschätzte Kalorien als Spanne, z. B. "ca. 450–600 kcal".
    static func kcalText(_ dish: TopDish) -> String {
        guard dish.kcalHigh > 0 else { return T("dish.kcal.unknown") }
        if dish.kcalLow == dish.kcalHigh || dish.kcalLow == 0 { return T("dish.kcal.one", dish.kcalHigh) }
        return T("dish.kcal.range", dish.kcalLow, dish.kcalHigh)
    }

    static func priceText(_ price: Double, currency: String) -> String? {
        guard price > 0 else { return nil }
        return price.formatted(.currency(code: currency.isEmpty ? "EUR" : currency))
    }

    /// Einordnung der Passung in Worte.
    static func fitWord(_ score: Int) -> String {
        switch score {
        case 85...: return T("fit.great")
        case goodFit..<85: return T("fit.good")
        case 50..<goodFit: return T("fit.ok")
        default: return T("fit.low")
        }
    }
}
