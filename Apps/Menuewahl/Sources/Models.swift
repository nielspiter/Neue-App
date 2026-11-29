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
    /// Alle Gerichte, die die KI auf der Karte gelesen hat (so kann man prüfen, ob sie richtig gelesen hat).
    var dishesRead: [String]
    /// Passung jedes gelesenen Gerichts (gleiche Reihenfolge); leer bei älteren Auswertungen.
    var dishFits: [DishFit]
    /// Nachfrage zu den eigenen Allergien in der Sprache der Karte, dazu die Übersetzung. Leer ohne Allergie.
    var allergyQuestion: String
    var allergyQuestionTranslation: String
    /// Was auf dem Foto ist: "menu", "drinks_menu" oder "not_menu" (Fahrplan, Kassenbon, Rechnung …). Fehlt bei älteren.
    var documentType: String

    enum CodingKeys: String, CodingKey {
        case isMenu = "is_menu", restaurant, currency, top, avoid, allergenNote = "allergen_note", tip
        case dishesRead = "dishes_read", dishFits = "dish_fits", allergyQuestion = "allergy_question"
        case allergyQuestionTranslation = "allergy_question_translation", documentType = "document_type"
    }

    init(isMenu: Bool, restaurant: RestaurantInfo, currency: String, top: [TopDish], avoid: [AvoidDish],
         allergenNote: String, tip: String, dishesRead: [String] = [], allergyQuestion: String = "",
         allergyQuestionTranslation: String = "", documentType: String = "menu", dishFits: [DishFit] = []) {
        self.isMenu = isMenu
        self.restaurant = restaurant
        self.currency = currency
        self.top = top
        self.avoid = avoid
        self.allergenNote = allergenNote
        self.tip = tip
        self.dishesRead = dishesRead
        self.dishFits = dishFits
        self.allergyQuestion = allergyQuestion
        self.allergyQuestionTranslation = allergyQuestionTranslation
        self.documentType = documentType
    }

    /// Neue Felder sind freiwillig, damit gespeicherte Besuche aus älteren Versionen weiter lesbar bleiben.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        isMenu = try c.decode(Bool.self, forKey: .isMenu)
        restaurant = try c.decode(RestaurantInfo.self, forKey: .restaurant)
        currency = try c.decodeIfPresent(String.self, forKey: .currency) ?? "EUR"
        top = try c.decodeIfPresent([TopDish].self, forKey: .top) ?? []
        avoid = try c.decodeIfPresent([AvoidDish].self, forKey: .avoid) ?? []
        allergenNote = try c.decodeIfPresent(String.self, forKey: .allergenNote) ?? ""
        tip = try c.decodeIfPresent(String.self, forKey: .tip) ?? ""
        dishesRead = try c.decodeIfPresent([String].self, forKey: .dishesRead) ?? []
        dishFits = try c.decodeIfPresent([DishFit].self, forKey: .dishFits) ?? []
        allergyQuestion = try c.decodeIfPresent(String.self, forKey: .allergyQuestion) ?? ""
        allergyQuestionTranslation = try c.decodeIfPresent(String.self, forKey: .allergyQuestionTranslation) ?? ""
        documentType = try c.decodeIfPresent(String.self, forKey: .documentType) ?? "menu"
    }

    /// Brauchbar = eine Speisekarte mit mindestens einem Vorschlag. Sonst kostet das Foto keine Gratis-Analyse.
    var isUsable: Bool { isMenu && documentType != "not_menu" && !top.isEmpty }

    /// Zweite Prüfung auf dem Gerät: Ein Vorschlag, dessen erkannte Bestandteile einer Einschränkung widersprechen
    /// (z. B. Wurst bei "vegetarisch"), fliegt aus den Top 3 und landet unter "Lieber nicht". Die KI kann sich irren,
    /// diese Regel nicht. Was nicht auf der Karte steht, kann auch sie nicht sehen: deshalb bleibt "nachfragen".
    func respecting(_ profile: DinerProfile) -> MenuAnalysis {
        let forbidden = Set(profile.restrictions.flatMap(\.forbiddenContents))
        guard !forbidden.isEmpty else { return self }
        var copy = self
        var kept: [TopDish] = []
        for dish in top {
            let clash = dish.contains.filter { forbidden.contains($0) }
            if clash.isEmpty {
                kept.append(dish)
            } else if copy.avoid.count < 5 {
                copy.avoid.insert(AvoidDish(dish: dish.dish, reason: T("avoid.restriction")), at: 0)
            }
        }
        copy.top = kept.enumerated().map { index, dish in
            var dish = dish
            dish.rank = index + 1
            return dish
        }
        return copy
    }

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
        var seen = Set<String>()
        copy.dishesRead = dishesRead
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty && seen.insert($0.lowercased()).inserted }
        // Die drei Vorschläge stehen immer in der Liste, auch wenn die KI sie dort vergessen hat.
        for dish in copy.top where !seen.contains((dish.showsOriginal ? dish.originalName : dish.dish).lowercased()) {
            let name = dish.showsOriginal ? dish.originalName : dish.dish
            seen.insert(name.lowercased())
            copy.dishesRead.append(name)
        }
        var fitSeen = Set<String>()
        copy.dishFits = dishFits
            .map { DishFit(name: $0.name.trimmingCharacters(in: .whitespacesAndNewlines), fit: $0.fit) }
            .filter { !$0.name.isEmpty && fitSeen.insert($0.name.lowercased()).inserted }
        copy.allergyQuestion = allergyQuestion.trimmingCharacters(in: .whitespacesAndNewlines)
        copy.allergyQuestionTranslation = allergyQuestionTranslation.trimmingCharacters(in: .whitespacesAndNewlines)
        return copy
    }
}

/// Wie gut ein gelesenes Gericht passt („alle Gerichte nach Passung“).
struct DishFit: Codable, Equatable, Hashable {
    var name: String
    var fit: String

    enum Group: String, CaseIterable {
        case top, good, ok, poor, clash
        var title: String { T("allDishes.\(rawValue)") }
    }
}

extension MenuAnalysis {
    /// Alle gelesenen Gerichte, gruppiert nach Passung. Die Top 3 stehen immer oben, Gerichte,
    /// die auf dem iPhone gegen die Einschränkungen verstoßen, immer unten.
    func groupedDishes(clashing: Set<String> = []) -> [DishGroup] {
        guard !dishFits.isEmpty else { return [] }
        let topNames = Set(top.flatMap { [$0.dish.lowercased(), $0.originalName.lowercased()] })
        let avoidNames = Set(avoid.map { $0.dish.lowercased() }).union(clashing)
        var groups: [DishFit.Group: [String]] = [:]
        for item in dishFits {
            let lower = item.name.lowercased()
            let group: DishFit.Group
            if topNames.contains(lower) { group = .top }
            else if avoidNames.contains(lower) || item.fit == "clash" { group = .clash }
            else { group = DishFit.Group(rawValue: item.fit) ?? .ok }
            groups[group, default: []].append(item.name)
        }
        return DishFit.Group.allCases.compactMap { group in
            guard let names = groups[group], !names.isEmpty else { return nil }
            return DishGroup(group: group, names: names)
        }
    }
}

struct DishGroup: Identifiable, Equatable {
    var group: DishFit.Group
    var names: [String]
    var id: String { group.rawValue }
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
    /// Wie sicher die Einschätzung ist: "high", "medium" oder "low" (z. B. bei unbekannter Soße).
    var certainty: String
    /// Messlatte Nr. 37: eine Stufe für Ergebnis, Verlauf und Bilanz; Unbekanntes gilt als unsicher.
    var certaintyLevel: Confidence { Confidence(certainty) }
    var certaintyReason: String
    /// Erkennbare Bestandteile laut Karte und Gerichtsname (z. B. "meat", "pork", "dairy"); leer = unbekannt.
    var contains: [String]

    enum CodingKeys: String, CodingKey {
        case rank, dish, price, why, tags, protein, certainty, contains
        case originalName = "original_name", fitScore = "fit_score", kcalLow = "kcal_low", kcalHigh = "kcal_high"
        case orderTips = "order_tips", orderPhrase = "order_phrase", orderPhraseTranslation = "order_phrase_translation"
        case watchOut = "watch_out", certaintyReason = "certainty_reason"
    }

    init(rank: Int, dish: String, originalName: String, price: Double, fitScore: Int, why: String, tags: [String],
         kcalLow: Int, kcalHigh: Int, protein: String, orderTips: [String], orderPhrase: String,
         orderPhraseTranslation: String, watchOut: [String], certainty: String = "medium", certaintyReason: String = "",
         contains: [String] = []) {
        self.rank = rank
        self.dish = dish
        self.originalName = originalName
        self.price = price
        self.fitScore = fitScore
        self.why = why
        self.tags = tags
        self.kcalLow = kcalLow
        self.kcalHigh = kcalHigh
        self.protein = protein
        self.orderTips = orderTips
        self.orderPhrase = orderPhrase
        self.orderPhraseTranslation = orderPhraseTranslation
        self.watchOut = watchOut
        self.certainty = certainty
        self.certaintyReason = certaintyReason
        self.contains = contains
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        rank = try c.decode(Int.self, forKey: .rank)
        dish = try c.decode(String.self, forKey: .dish)
        originalName = try c.decodeIfPresent(String.self, forKey: .originalName) ?? ""
        price = try c.decodeIfPresent(Double.self, forKey: .price) ?? 0
        fitScore = try c.decodeIfPresent(Int.self, forKey: .fitScore) ?? 0
        why = try c.decodeIfPresent(String.self, forKey: .why) ?? ""
        tags = try c.decodeIfPresent([String].self, forKey: .tags) ?? []
        kcalLow = try c.decodeIfPresent(Int.self, forKey: .kcalLow) ?? 0
        kcalHigh = try c.decodeIfPresent(Int.self, forKey: .kcalHigh) ?? 0
        protein = try c.decodeIfPresent(String.self, forKey: .protein) ?? "medium"
        orderTips = try c.decodeIfPresent([String].self, forKey: .orderTips) ?? []
        orderPhrase = try c.decodeIfPresent(String.self, forKey: .orderPhrase) ?? ""
        orderPhraseTranslation = try c.decodeIfPresent(String.self, forKey: .orderPhraseTranslation) ?? ""
        watchOut = try c.decodeIfPresent([String].self, forKey: .watchOut) ?? []
        certainty = try c.decodeIfPresent(String.self, forKey: .certainty) ?? "low"
        certaintyReason = try c.decodeIfPresent(String.self, forKey: .certaintyReason) ?? ""
        contains = try c.decodeIfPresent([String].self, forKey: .contains) ?? []
    }

    /// Grobe Stufe statt Scheinzahl: leicht, mittel oder schwer (aus der Mitte der Spanne).
    var heaviness: Heaviness? {
        guard kcalHigh > 0 else { return nil }
        let middle = kcalLow > 0 ? (kcalLow + kcalHigh) / 2 : kcalHigh
        switch middle {
        case ..<500: return .light
        case ..<850: return .medium
        default: return .heavy
        }
    }

    /// Name auf der Karte anzeigen, wenn er sich von der Übersetzung unterscheidet.
    var showsOriginal: Bool {
        !originalName.isEmpty && originalName.caseInsensitiveCompare(dish) != .orderedSame
    }
}

enum Heaviness: String {
    case light, medium, heavy
    var title: String { T("heaviness.\(rawValue)") }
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
    case vegetarian, vegan, gluten, lactose, nuts, peanuts, seafood, egg, soy, sesame, celery, mustard, lupin, sulphites, pork
    var id: String { rawValue }

    /// Bestandteile (Kennungen aus `menu.ts`, Feld `contains`), die bei dieser Einschränkung nie in die Top 3 dürfen.
    var forbiddenContents: [String] {
        switch self {
        case .vegetarian: return ["meat", "pork", "poultry", "fish", "seafood"]
        case .vegan: return ["meat", "pork", "poultry", "fish", "seafood", "dairy", "egg", "honey"]
        case .gluten: return ["gluten"]
        case .lactose: return ["dairy"]
        case .nuts: return ["tree_nuts"]
        case .peanuts: return ["peanuts"]
        case .seafood: return ["fish", "seafood"]
        case .egg: return ["egg"]
        case .soy: return ["soy"]
        case .sesame: return ["sesame"]
        case .celery: return ["celery"]
        case .mustard: return ["mustard"]
        case .lupin: return ["lupin"]
        case .sulphites: return ["sulphites"]
        case .pork: return ["pork"]
        }
    }

    /// Echte Allergie oder Unverträglichkeit: dann fragt der Satz für das Personal immer nach.
    var isAllergy: Bool {
        switch self {
        case .vegetarian, .vegan, .pork: return false
        default: return true
        }
    }

    var title: String { T("restriction.\(rawValue)") }
    var symbol: String {
        switch self {
        case .vegetarian: return "carrot.fill"
        case .vegan: return "leaf.circle.fill"
        case .gluten: return "laurel.leading"
        case .lactose: return "drop.fill"
        case .nuts: return "allergens"
        case .peanuts: return "allergens.fill"
        case .seafood: return "fish.fill"
        case .egg: return "oval.portrait.fill"
        case .soy: return "leaf.arrow.triangle.circlepath"
        case .sesame: return "circle.grid.3x3.fill"
        case .celery: return "camera.macro"
        case .mustard: return "drop.halffull"
        case .lupin: return "camera.macro.circle"
        case .sulphites: return "wineglass"
        case .pork: return "nosign"
        }
    }
    var promptValue: String {
        switch self {
        case .vegetarian: return "vegetarian"
        case .vegan: return "vegan"
        case .gluten: return "gluten allergy/intolerance"
        case .lactose: return "lactose intolerance"
        case .nuts: return "tree nut allergy"
        case .peanuts: return "peanut allergy"
        case .seafood: return "no fish or seafood (allergy)"
        case .egg: return "egg allergy"
        case .soy: return "soy allergy"
        case .sesame: return "sesame allergy"
        case .celery: return "celery allergy"
        case .mustard: return "mustard allergy"
        case .lupin: return "lupin allergy"
        case .sulphites: return "sulphite intolerance (wine, dried fruit, some sauces)"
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
    /// Freie Einträge, was man nicht mag oder nicht verträgt (z. B. "Koriander", "Pilze").
    var dislikes: [String]

    init(goal: DinerGoal, restrictions: [Restriction], dislikes: [String] = []) {
        self.goal = goal
        self.restrictions = restrictions
        self.dislikes = dislikes
    }

    init(answers: OnboardingAnswers) {
        goal = DinerGoal(rawValue: answers["goal"] ?? "") ?? .balanced
        restrictions = answers.list("restrictions").compactMap(Restriction.init(rawValue:))
        dislikes = DinerProfile.parseDislikes(answers["dislikes"] ?? "")
    }

    var allergies: [Restriction] { restrictions.filter(\.isAllergy) }

    /// Kommagetrennte Eingabe in saubere Einträge zerlegen (höchstens zehn, je höchstens 40 Zeichen).
    static func parseDislikes(_ text: String) -> [String] {
        var seen = Set<String>()
        return text.components(separatedBy: CharacterSet(charactersIn: ",;\n"))
            .map { String($0.trimmingCharacters(in: .whitespacesAndNewlines).prefix(40)) }
            .filter { !$0.isEmpty && seen.insert($0.lowercased()).inserted }
            .prefix(10)
            .map { $0 }
    }

    /// Angaben für die KI. Vegan schließt vegetarisch ein, doppelte Angaben fallen weg.
    func context(hunger: Hunger) -> [String: String] {
        var context: [String: String] = ["goal": goal.promptValue]
        var list = restrictions
        if list.contains(.vegan) { list.removeAll { $0 == .vegetarian } }
        if !list.isEmpty { context["restrictions"] = list.map(\.promptValue).joined(separator: ", ") }
        let allergies = list.filter(\.isAllergy)
        if !allergies.isEmpty { context["allergies"] = allergies.map(\.promptValue).joined(separator: ", ") }
        if !dislikes.isEmpty { context["dislikes"] = dislikes.joined(separator: ", ") }
        if hunger != .normal { context["hunger"] = hunger.promptValue }
        return context
    }

    /// Zurück in die Antworten schreiben (Änderung im Profil).
    func apply(to answers: inout OnboardingAnswers) {
        answers["goal"] = goal.rawValue
        answers["restrictions"] = restrictions.isEmpty ? "none" : restrictions.map(\.rawValue).joined(separator: ",")
        answers["dislikes"] = dislikes.joined(separator: ", ")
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
    /// „liked“ oder „disliked“ nach dem Essen; leer = nicht bewertet. Fließt in die nächste Empfehlung.
    var tasteRaw: String = ""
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

    /// Wie sicher die Passung des gewählten Gerichts war (dieselbe Stufe wie im Ergebnis).
    /// Ohne gespeicherte Auswertung oder ohne Wahl: unsicher.
    var chosenCertainty: Confidence {
        guard let rank = chosenRank, let dish = analysis?.top.first(where: { $0.rank == rank }) else { return .low }
        return dish.certaintyLevel
    }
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

    /// Gewählte Gerichte, deren Passung sich einschätzen ließ. Nur sie zählen in Durchschnitt, Balken
    /// und "gute Wahl" (Messlatte Nr. 37: Unsicheres erscheint in der Bilanz nicht als sicher).
    static func ratedChoices(_ visits: [Visit]) -> [Visit] { chosen(visits).filter { $0.chosenCertainty != .low } }

    /// Gewählte Gerichte mit schwer einschätzbarer Passung (werden in der Bilanz genannt, nicht mitgerechnet).
    static func uncertainChoices(_ visits: [Visit]) -> Int { chosen(visits).count - ratedChoices(visits).count }

    /// Durchschnittliche Passung der gewählten Gerichte (0 bis 100), `nil` ohne einschätzbare Wahl.
    static func averageFit(_ visits: [Visit]) -> Int? {
        let fits = ratedChoices(visits).map(\.chosenFit)
        guard !fits.isEmpty else { return nil }
        return Int((Double(fits.reduce(0, +)) / Double(fits.count)).rounded())
    }

    static func goodChoices(_ visits: [Visit]) -> Int {
        ratedChoices(visits).filter { $0.chosenFit >= goodFit }.count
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

    /// Geschätzte Kalorien immer als Spanne, z. B. "ca. 450–600 kcal". Nie eine einzelne Zahl:
    /// fehlt die Untergrenze oder ist sie gleich, wird die Spanne um etwa ein Viertel aufgemacht.
    static func kcalText(_ dish: TopDish) -> String {
        guard dish.kcalHigh > 0 else { return T("dish.kcal.unknown") }
        var low = dish.kcalLow, high = dish.kcalHigh
        if low <= 0 || high - low < high / 8 {
            let middle = low > 0 ? (low + high) / 2 : high
            low = roundTen(Double(middle) * 0.85)
            high = roundTen(Double(middle) * 1.15)
        }
        return T("dish.kcal.range", low, high)
    }

    private static func roundTen(_ value: Double) -> Int { Int((value / 10).rounded()) * 10 }

    /// Grobe Stufe mit Wort, z. B. "Eher leicht".
    static func heavinessText(_ dish: TopDish) -> String {
        dish.heaviness?.title ?? T("dish.kcal.unknown")
    }

    /// Anteil der Passung als Stufe 1 bis 4 (für Balken ohne Zahl).
    static func fitLevel(_ score: Int) -> Int {
        switch score {
        case 85...: return 4
        case goodFit..<85: return 3
        case 50..<goodFit: return 2
        default: return 1
        }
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


/// Was geschmeckt hat (und was nicht), als kurze Liste für die nächste Empfehlung. Bleibt auf dem iPhone,
/// nur die Gerichtnamen gehen mit der nächsten Auswertung an den KI-Dienst.
enum TasteMemory {
    static func context(visits: [Visit], limit: Int = 6) -> [String: String] {
        let rated = visits.sorted { $0.date > $1.date }.filter { !$0.chosenDish.isEmpty }
        let liked = names(rated.filter { $0.tasteRaw == "liked" }, limit: limit)
        let disliked = names(rated.filter { $0.tasteRaw == "disliked" }, limit: limit)
        var context: [String: String] = [:]
        if !liked.isEmpty { context["liked_before"] = liked.joined(separator: "; ") }
        if !disliked.isEmpty { context["not_liked_before"] = disliked.joined(separator: "; ") }
        return context
    }

    private static func names(_ visits: [Visit], limit: Int) -> [String] {
        var seen = Set<String>()
        return visits.map(\.chosenDish).filter { seen.insert($0.lowercased()).inserted }.prefix(limit).map { $0 }
    }
}
