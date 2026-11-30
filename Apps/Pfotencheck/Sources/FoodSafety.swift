import Foundation
import PhotoCore

/// Feste Gift-Liste auf dem iPhone. Sie schlägt an, auch wenn die KI etwas übersieht, und funktioniert ohne Netz.
/// Quelle: allgemein anerkannte tiermedizinische Warnlisten (u. a. ASPCA Animal Poison Control, Giftnotruf-Merkblätter);
/// tierärztliche Prüfung steht aus (Soll, Punkt „Notfall-Liste prüfen lassen“).
struct Toxin: Identifiable, Equatable {
    let id: String
    /// Kleingeschriebene Suchwörter (Deutsch und Englisch). Ab 5 Zeichen genügt ein Teilwort, kürzere müssen ganz passen.
    let keywords: [String]
    let species: Set<Species>
    let urgency: Urgency

    var title: String { T("toxin.\(id)") }
    var why: String { T("toxin.\(id).why") }
}

enum FoodSafety {
    private static let mammals: Set<Species> = [.dog, .cat, .rabbit, .small_pet, .other]
    private static let all: Set<Species> = Set(Species.allCases)

    static let toxins: [Toxin] = [
        Toxin(id: "xylitol", keywords: ["xylit", "birkenzucker", "e967", "e 967"], species: [.dog, .other], urgency: .emergency),
        Toxin(id: "grapes", keywords: ["traube", "rosine", "sultanine", "korinthe", "grape", "raisin", "sultana", "currant"],
              species: [.dog, .cat, .other], urgency: .emergency),
        Toxin(id: "chocolate", keywords: ["schokolade", "kakao", "chocolate", "cocoa", "theobromin"], species: all, urgency: .today),
        Toxin(id: "onion", keywords: ["zwiebel", "knoblauch", "lauch", "porree", "bärlauch", "onion", "garlic", "leek", "chive"],
              species: all, urgency: .today),
        Toxin(id: "macadamia", keywords: ["macadamia"], species: [.dog, .other], urgency: .today),
        Toxin(id: "lily", keywords: ["lilie", "lily", "lilies", "taglilie"], species: [.cat], urgency: .emergency),
        Toxin(id: "avocado", keywords: ["avocado", "persin"], species: [.bird, .rabbit, .small_pet], urgency: .emergency),
        Toxin(id: "caffeine", keywords: ["kaffee", "koffein", "coffee", "caffeine", "guarana"], species: all, urgency: .today),
        Toxin(id: "alcohol", keywords: ["alkohol", "alcohol", "ethanol", "bier", "wein", "rotwein", "weißwein", "weisswein", "sekt", "beer", "wine", "rum", "likör", "liqueur", "schnaps"],
              species: all, urgency: .emergency),
        Toxin(id: "painkiller", keywords: ["paracetamol", "ibuprofen", "acetaminophen", "diclofenac", "aspirin", "acetylsalicyl"],
              species: mammals.union([.bird]), urgency: .emergency)
    ]

    /// Wortanfänge, die ein Suchwort enthalten, aber etwas anderes meinen (Traubenzucker ist Glukose).
    private static let exceptions = ["grapefruit", "zwiebelmuster", "traubenzucker", "traubenkern", "grapeseed"]

    /// Alle Gifte aus der festen Liste, die in den Texten vorkommen, das gefährlichste zuerst.
    static func matches(in texts: [String], species: Species) -> [Toxin] {
        let tokens = texts
            .joined(separator: " ")
            .lowercased()
            .components(separatedBy: CharacterSet.letters.union(.decimalDigits).inverted)
            .filter { token in !token.isEmpty && !exceptions.contains { token.hasPrefix($0) } }
        // „E 967“ steht oft getrennt; Zahlenfolgen zusätzlich zusammengesetzt prüfen.
        let joined = texts.joined(separator: " ").lowercased()
        return toxins
            .filter { $0.species.contains(species) }
            .filter { toxin in
                toxin.keywords.contains { keyword in
                    if keyword.contains(" ") { return joined.contains(keyword) }
                    if keyword.count >= 5 { return tokens.contains { $0.contains(keyword) } }
                    return tokens.contains(keyword)
                }
            }
            .sorted { $0.urgency > $1.urgency }
    }
}

/// Antwort des Vermittlers (Rezept `petfood`).
struct FoodCheckResult: Codable, Equatable {
    struct Danger: Codable, Equatable, Hashable {
        var ingredient: String
        var why: String
        var urgency: String
    }

    var isReadable: Bool
    var product: String
    var itemType: String
    var ingredientsRead: [String]
    var dangers: [Danger]
    var verdict: String
    var summary: String
    var note: String

    enum CodingKeys: String, CodingKey {
        case product, dangers, verdict, summary, note
        case isReadable = "is_readable", itemType = "item_type", ingredientsRead = "ingredients_read"
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        isReadable = try c.decodeIfPresent(Bool.self, forKey: .isReadable) ?? false
        product = try c.decodeIfPresent(String.self, forKey: .product) ?? ""
        itemType = try c.decodeIfPresent(String.self, forKey: .itemType) ?? "other"
        ingredientsRead = try c.decodeIfPresent([String].self, forKey: .ingredientsRead) ?? []
        dangers = try c.decodeIfPresent([Danger].self, forKey: .dangers) ?? []
        verdict = try c.decodeIfPresent(String.self, forKey: .verdict) ?? "unclear"
        summary = try c.decodeIfPresent(String.self, forKey: .summary) ?? ""
        note = try c.decodeIfPresent(String.self, forKey: .note) ?? ""
    }
}

/// Zusammengeführtes Urteil: die feste Liste kann die KI nur verschärfen, nie entschärfen.
struct FoodVerdict: Equatable {
    enum Level: Int, Comparable {
        case fine, unclear, caution, dangerous
        static func < (lhs: Level, rhs: Level) -> Bool { lhs.rawValue < rhs.rawValue }
        var title: String { T("food.verdict.\(self)") }
    }

    var level: Level
    /// Dringlichkeit, falls das Tier schon davon gefressen hat.
    var urgency: Urgency?
    var listHits: [Toxin]

    static func make(result: FoodCheckResult?, typed: String, species: Species) -> FoodVerdict {
        var texts = [typed]
        if let result { texts += [result.product] + result.ingredientsRead + result.dangers.map(\.ingredient) }
        let hits = FoodSafety.matches(in: texts, species: species)

        var level: Level = .unclear
        var urgency: Urgency?
        if let result {
            switch result.verdict {
            case "fine": level = .fine
            case "caution": level = .caution
            case "dangerous": level = .dangerous
            default: level = .unclear
            }
            urgency = result.dangers.map { Urgency(raw: $0.urgency) }.max()
            if urgency == .soon { urgency = .watch }
        } else if !typed.trimmingCharacters(in: .whitespaces).isEmpty {
            // Nur eingetippt, ohne KI: Die Liste kennt nur Gifte, nicht „unbedenklich“.
            level = .unclear
        }
        if let worst = hits.first {
            level = max(level, .dangerous)
            urgency = max(urgency ?? worst.urgency, worst.urgency)
        }
        if level == .dangerous, urgency == nil || urgency == .watch { urgency = .today }
        return FoodVerdict(level: level, urgency: urgency, listHits: hits)
    }
}

enum FoodChecker {
    static var client: AnalysisClient {
        AnalysisClient(appID: "petfood", proxy: AppRecipe.config.proxy,
                       demoResult: Bundle.main.url(forResource: "DemoFood", withExtension: "json").flatMap { try? Data(contentsOf: $0) })
    }

    static func context(species: Species, weightKg: Double, ateAlready: Bool, description: String) -> [String: String] {
        var context: [String: String] = ["species": species.rawValue, "ate_already": ateAlready ? "yes" : "no"]
        if weightKg > 0 { context["weight_kg"] = String(format: "%.1f", weightKg) }
        let text = description.trimmingCharacters(in: .whitespacesAndNewlines)
        if !text.isEmpty { context["description"] = text }
        return context
    }
}
