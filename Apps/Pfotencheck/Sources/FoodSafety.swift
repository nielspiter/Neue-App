import Foundation
import PhotoCore

/// Feste Gift-Liste auf dem iPhone. Sie schlägt an, auch wenn die KI etwas übersieht, und funktioniert ohne Netz.
/// Quellen, Stand 24.12.2026: ASPCA Animal Poison Control „People foods to avoid feeding your pets“, AVMA „Household hazards“
/// (Lilien, Frostschutz, Köder, Schmerzmittel, Tabak), FDA zu Lilien. Tierärztliche Durchsicht steht aus.
struct Toxin: Identifiable, Equatable {
    let id: String
    let species: Set<Species>
    /// Dringlichkeit, wenn das Tier davon gefressen hat. AVMA und ASPCA raten bei Verdacht auf Vergiftung immer: sofort anrufen.
    var urgency: Urgency { .emergency }

    var title: String { T("toxin.\(id)") }
    var why: String { T("toxin.\(id).why") }
}

enum FoodSafety {
    static let sourceURL = URL(string: "https://www.aspca.org/pet-care/aspca-poison-control/people-foods-avoid-feeding-your-pets")!

    private static let all: Set<Species> = Set(Species.allCases)

    static let toxins: [Toxin] = [
        Toxin(id: "xylitol", species: [.dog, .cat, .small_pet, .other]),
        Toxin(id: "grapes", species: [.dog, .cat, .other]),
        Toxin(id: "chocolate", species: all),
        Toxin(id: "onion", species: all),
        Toxin(id: "macadamia", species: [.dog, .other]),
        Toxin(id: "lily", species: [.cat, .other]),
        Toxin(id: "avocado", species: [.bird, .rabbit, .small_pet, .other]),
        Toxin(id: "caffeine", species: all),
        Toxin(id: "alcohol", species: all),
        Toxin(id: "painkiller", species: all),
        Toxin(id: "bait", species: all),
        Toxin(id: "antifreeze", species: all),
        Toxin(id: "nicotine", species: all)
    ]

    /// Kleingeschriebene Suchwörter in den acht Sprachen der App. Ab 5 Zeichen genügt ein Teilwort, kürzere müssen ganz passen;
    /// mit Leerzeichen wird die ganze Zeile durchsucht.
    static let keywords: [String: [String]] = [
        "xylitol": ["xylit", "xilit", "ksylit", "birkenzucker", "birch sugar", "sucre de bouleau", "azúcar de abedul", "zucchero di betulla",
                    "açúcar de bétula", "berkensuiker", "cukier brzozowy", "e967", "e 967"],
        "grapes": ["traube", "rosine", "sultanin", "korinth", "grape", "raisin", "sultana", "currant", "pasas", "uva", "uvas", "uvetta",
                   "passas", "druif", "druiven", "rozijn", "krenten", "winogron", "rodzyn", "sułtan"],
        "chocolate": ["schoko", "kakao", "chocol", "cioccol", "czekolad", "cocoa", "cacao", "cacau", "theobromin", "teobromin", "théobromin"],
        "onion": ["zwiebel", "knoblauch", "lauch", "porree", "onion", "garlic", "leek", "leeks", "chive", "shallot", "schalotte", "oignon",
                  "ail", "ails", "poireau", "ciboulette", "échalote", "cebolla", "ajo", "ajos", "puerro", "cebollino", "cipoll", "aglio",
                  "porro", "porri", "cebola", "alho", "cebolinho", "uien", "knoflook", "prei", "bieslook", "cebul", "czosn", "szczypior"],
        "macadamia": ["macadamia", "makadamia", "macadâmia"],
        "lily": ["lilie", "lily", "lilies", "lys", "lirio", "azucena", "giglio", "gigli", "lírio", "lelie", "lilia", "lilium", "hemerocallis"],
        "avocado": ["avocado", "avocat", "aguacate", "abacate", "awokado", "persin"],
        "caffeine": ["kaffee", "koffein", "espresso", "tee", "tees", "schwarztee", "grüntee", "coffee", "caffein", "tea", "café", "caféine", "thé",
                     "cafeín", "té", "caffè", "caffe", "tè", "cafeí", "chá", "koffie", "cafeïne", "thee", "kawa", "kawy", "kawę", "kofein",
                     "herbat", "guarana", "guaraná", "energydrink", "energy drink", "cola"],
        "alcohol": ["alkohol", "alcohol", "alcool", "álcool", "alcol", "ethanol", "bier", "wein", "rotwein", "weißwein", "weisswein", "sekt", "beer", "wine",
                    "rum", "likör", "liqueur", "schnaps", "vodka", "wodka", "wódka", "whisky", "whiskey", "vin", "bière", "vino", "cerveza",
                    "birra", "vinho", "cerveja", "wijn", "wino", "piwo", "champagn", "hefeteig", "yeast dough", "bread dough", "pâte à pain",
                    "pâte levée", "masa de pan", "pasta lievitata", "impasto lievitato", "massa de pão", "gistdeeg", "ciasto drożdżowe"],
        "painkiller": ["schmerzmittel", "painkiller", "antidouleur", "analgésico", "antidolorific", "pijnstiller", "przeciwbólow", "paracetamol", "paracétamol", "ibuprof", "acetaminophen", "diclofenac", "diklofenak", "naprox", "aspirin", "aspiryn",
                       "acetylsal", "tachipirin", "doliprane"],
        "bait": ["schneckengift", "slug poison", "gift gegen", "poison contre", "veleno per", "gif tegen", "rattengift", "mäusegift", "giftköder", "rodentizid", "rat poison", "mouse poison", "rodenticide", "mort aux rats", "raticid",
                 "veneno para ratas", "matarratas", "topicid", "veneno para ratos", "rattengif", "muizengif", "trutka", "trutkę", "schneckenkorn",
                 "slug pellet", "slug bait", "anti limaces", "antilimaces", "lumachicida", "slakkenkorrel", "metaldehyd", "métaldéhyde", "metaldeide", "metaldeído"],
        "antifreeze": ["frostschutz", "antifreeze", "antigel", "anticongelant", "antigelo", "antivries", "płyn chłodnic", "przeciw zamarzaniu", "borygo",
                       "ethylenglyk", "ethylene glyc", "éthylène glyc", "etilenglic", "glikol etylenowy"],
        "nicotine": ["nikotin", "nicotin", "nikotyn", "tabak", "tobacco", "tabac", "tabaco", "tabacco", "tytoń", "zigarette", "cigar", "sigarett",
                     "papieros"]
    ]

    /// Wörter, die nur in einer Sprache giftig sind und in einer anderen etwas Harmloses heißen („por“, „look“).
    private static let localKeywords: [String: [String: [String]]] = [
        "pl": ["onion": ["por", "pory", "pora"]],
        "nl": ["onion": ["ui", "look"], "grapes": ["krent"]],
        "es": ["grapes": ["pasa"]],
        "it": ["grapes": ["uva passa"]]
    ]

    /// Wortanfänge, die ein Suchwort enthalten, aber etwas anderes meinen (Traubenzucker ist Glukose).
    private static let exceptions = ["grapefruit", "grapeseed", "traubenkern", "zwiebelmuster", "schlauch", "archive", "traubenzucker", "druivensuiker", "blackcurrant", "redcurrant", "koffeinfrei"]

    /// Alle Gifte aus der festen Liste, die in den Texten vorkommen, das gefährlichste zuerst.
    static func matches(in texts: [String], species: Species, language: String = AppLang.current) -> [Toxin] {
        let joined = texts.joined(separator: " ").lowercased()
        let tokens = joined
            .components(separatedBy: CharacterSet.letters.union(.decimalDigits).inverted)
            .filter { token in !token.isEmpty && !exceptions.contains { token.hasPrefix($0) } }
        // „E 967“ und „E-967“ stehen oft getrennt: für Suchwörter mit Leerzeichen die ganze Zeile mit einfachen Leerzeichen.
        let line = " " + tokens.joined(separator: " ") + " "
        let local = localKeywords[language] ?? [:]
        return toxins.filter { toxin in
            guard toxin.species.contains(species) else { return false }
            let words = (keywords[toxin.id] ?? []) + (local[toxin.id] ?? [])
            return words.contains { word in
                if word.contains(" ") { return line.contains(" " + word) }
                if word.count >= 5 { return tokens.contains { $0.contains(word) } }
                return tokens.contains(word)
            }
        }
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
        /// Auch als Text-Schlüssel benutzt.
        var name: String {
            switch self {
            case .fine: return "fine"
            case .unclear: return "unclear"
            case .caution: return "caution"
            case .dangerous: return "dangerous"
            }
        }
        static func < (lhs: Level, rhs: Level) -> Bool { lhs.rawValue < rhs.rawValue }
        var title: String { T("food.verdict.\(name)") }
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
            // Nennt die Antwort eine Gefahr, kann das Urteil nicht „nichts gefunden“ heißen; unbekannte Stufen gelten als „heute“.
            if !result.dangers.isEmpty { level = max(level, .caution) }
            urgency = result.dangers.map { Urgency(rawValue: $0.urgency) ?? .today }.max()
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
    static let recipeID = "petfood"

    /// Beispiel-Antwort, solange die Auswertung nicht eingerichtet ist (Demo-Modus und Bildschirmfotos).
    static func demo() -> FoodCheckResult? {
        guard let url = AppLang.bundle.url(forResource: "DemoFood", withExtension: "json"), let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(FoodCheckResult.self, from: data)
    }

    static func context(species: Species, weightKg: Double, ateAlready: Bool, description: String) -> [String: String] {
        var context: [String: String] = ["species": species.rawValue, "ate_already": ateAlready ? "yes" : "no"]
        if weightKg > 0 { context["weight_kg"] = Weight.plain(weightKg) }
        let text = description.trimmingCharacters(in: .whitespacesAndNewlines)
        if !text.isEmpty { context["description"] = text }
        return context
    }
}
