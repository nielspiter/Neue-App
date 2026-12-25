import Foundation

/// Gezeichnete Gerichte (Bildwelt Runde 2, entwuerfe/v3/theme-werte.md §7): eine feste Bibliothek flacher Draufsicht-Motive.
/// Hier nur die reine Zuordnung (Titel/Zutaten → Motiv, Farbvariante, Zufallswert für die „von Hand“-Ränder).
/// Seit 25.12.2026 zeigt die App je Rezept ein Schichtglas aus den echten Zutaten (Logic/JarLayers.swift, Views/JarView.swift);
/// das Motiv bleibt als gespeichertes Merkmal des Rezepts erhalten. `fold`, `matches`, `stableHash` und `SplitMix64` nutzt auch das Glas.
enum DishMotif: String, CaseIterable, Sendable {
    /// Pfanne mit Eiern in Tomatensauce (Shakshuka, Omelett, Rührei).
    case skillet
    /// Risotto mit Zitronenscheibe (auch andere Reisgerichte).
    case risotto
    /// Dal, Curry, Linsen.
    case dal
    /// Ofengemüse auf dem Blech (Auflauf, Gratin, Ofenfeta).
    case traybake
    /// Salat.
    case salad
    /// Pasta.
    case pasta
    /// Suppe, Eintopf.
    case soup
    /// Kuchen, Torte, Gebäck.
    case cake
    /// Brot, Pizza, Flammkuchen.
    case bread
    /// Bowl, Porridge, Müsli.
    case bowl
    /// Leerer Teller mit Besteck: Rezepte, zu denen kein Motiv passt (keine erfundene Speise).
    case plain
}

/// Wie ein Gericht gezeichnet wird: Motiv, Farbvariante und fester Zufallswert (gleich bei jedem Start).
struct DishStyle: Equatable, Hashable, Sendable {
    var motif: DishMotif
    /// 0 ..< DishArt.variantCount: leicht andere Farben desselben Motivs.
    var variant: Int
    /// Fester Zufallswert für die leicht unregelmäßigen Ränder und die Drehung.
    var seed: UInt64
}

enum DishArt {
    /// Farbvarianten je Motiv.
    static let variantCount = 3

    /// Stichwörter im Titel, 8 Sprachen (DE, EN, FR, ES, IT, PT, NL, PL), klein und ohne Akzente.
    /// Bis 3 Zeichen: nur als ganzes Wort; 4 Zeichen: als Wort, Wortanfang oder Wortende; ab 5 Zeichen: irgendwo im Wort
    /// (deutsche Zusammensetzungen wie „Zitronenrisotto“). Bei mehreren Treffern gewinnt das längste Stichwort.
    static let titleWords: [DishMotif: [String]] = [
        .skillet: ["shakshuka", "shakshouka", "spiegelei", "ruhrei", "omelett", "omelette", "frittata", "tortilla", "pfanne",
                   "skillet", "fried egg", "scrambled", "eggs", "oeufs", "huevos", "uova", "ovos", "eieren", "jajecznica",
                   "jajka", "patelnia", "poele", "sarten", "padella", "frigideira", "koekenpan", "uitsmijter", "omelet",
                   "stir fry", "stir-fry", "wok", "bratkartoffeln", "menemen"],
        .risotto: ["risotto", "orzotto", "paella", "pilaw", "pilaf", "arroz", "milchreis", "reis", "rice", "riz", "riso",
                   "rijst", "ryz", "risoni", "jambalaya", "biryani"],
        .dal: ["dal", "dhal", "daal", "curry", "linsen", "lentil", "lentils", "lentille", "lentilles", "lentejas",
               "lenticchie", "lentilhas", "linzen", "soczewica", "chili", "masala", "korma", "tikka", "kichererbsen",
               "chickpea", "chana", "garbanzos", "ceci", "grao"],
        .traybake: ["ofengemuse", "ofen", "blech", "auflauf", "gratin", "lasagne", "lasagna", "roasted", "roast", "sheet pan",
                    "traybake", "tray bake", "au four", "al horno", "horno", "al forno", "forno", "assado",
                    "assados", "oven", "ovenschotel", "geroosterd", "pieczone", "pieczony", "zapiekanka", "casserole",
                    "moussaka", "ofenfeta", "bakschotel"],
        .salad: ["salat", "salad", "salade", "ensalada", "insalata", "salada", "salatka", "slaw", "coleslaw", "tabouleh",
                 "taboule", "caprese", "rohkost", "sla"],
        .pasta: ["pasta", "spaghetti", "nudel", "nudeln", "noodle", "noodles", "penne", "linguine", "tagliatelle", "fusilli",
                 "rigatoni", "gnocchi", "macaroni", "makkaroni", "pates", "fideos", "macarrao", "makaron", "spatzle",
                 "ramen", "udon", "carbonara", "bolognese", "pesto", "orecchiette", "farfalle", "ravioli", "tortellini",
                 "maultaschen", "kluski", "tagliolini", "pappardelle"],
        .soup: ["suppe", "soup", "soupe", "sopa", "zuppa", "minestrone", "soep", "zupa", "eintopf", "veloute", "gazpacho",
                "borscht", "barszcz", "pho", "chowder", "bouillon", "potage", "stew", "guiso", "stufato", "ensopado",
                "stoof", "stoofpot", "gulasch", "goulash", "gulasz", "rosol", "caldo", "brodo", "pottage"],
        .cake: ["kuchen", "torte", "cake", "gateau", "tarte", "tarta", "torta", "bolo", "taart", "ciasto", "muffin",
                "brownie", "cheesecake", "pie", "quiche", "crumble", "strudel", "platzchen", "kekse", "cookies", "biscotti",
                "galletas", "koekjes", "ciasteczka", "tiramisu", "dessert", "pudding", "clafoutis", "biscuits", "sernik",
                "szarlotka", "weihnachtsbackerei", "backerei", "gebaeck", "geback"],
        .bread: ["brot", "brotchen", "bread", "pain", "pane", "pao", "brood", "broodje", "chleb", "baguette", "focaccia",
                 "ciabatta", "toast", "sandwich", "bagel", "pizza", "flammkuchen", "tarte flambee", "zopf", "fladenbrot",
                 "naan", "bruschetta", "bulka", "bulki", "pan de", "brioche"],
        .bowl: ["bowl", "buddha", "poke", "bol", "cuenco", "ciotola", "tigela", "kom", "miska", "porridge", "oatmeal",
                "haferbrei", "muesli", "musli", "granola", "acai", "overnight oats", "owsianka", "havermout", "avena",
                "fruhstuck", "breakfast", "petit dejeuner"]
    ]

    /// Stichwörter in den Zutaten (nur, wenn der Titel nichts verrät): Hauptzutaten mit klarem Bild.
    static let ingredientWords: [DishMotif: [String]] = [
        .pasta: ["spaghetti", "nudeln", "nudel", "pasta", "penne", "noodles", "linguine", "tagliatelle", "fusilli",
                 "rigatoni", "gnocchi", "macaroni", "fideos", "macarrao", "makaron", "spatzle"],
        .risotto: ["risottoreis", "arborio", "carnaroli", "basmati", "reis", "rice", "riz", "arroz", "riso", "rijst", "ryz"],
        .dal: ["linsen", "lentils", "lentil", "lentilles", "lentejas", "lenticchie", "lentilhas", "linzen", "soczewica",
               "kichererbsen", "chickpeas", "currypaste"],
        .cake: ["backpulver", "baking powder", "levure chimique", "levadura quimica", "lievito per dolci",
                "fermento em po", "bakpoeder", "proszek do pieczenia", "puderzucker", "icing sugar"],
        .bread: ["trockenhefe", "yeast", "levure de boulanger", "levadura de panadero", "lievito di birra",
                 "fermento biologico", "drozdze"],
        .soup: ["gemusebruhe", "bruhe", "broth", "stock", "bouillon", "caldo", "brodo", "bulion"],
        .skillet: ["eier", "eggs", "oeufs", "huevos", "uova", "ovos", "eieren", "jajka"]
    ]

    /// Gericht-Motiv aus Titel (vorrangig) und Zutaten; nil, wenn nichts passt.
    static func motif(title: String, ingredients: [String] = []) -> DishMotif? {
        if let hit = bestMatch(in: fold(title), table: titleWords) { return hit }
        let text = ingredients.map(fold).joined(separator: " | ")
        return bestMatch(in: text, table: ingredientWords)
    }

    /// Stil eines Gerichts: Motiv aus Titel/Zutaten, sonst der neutrale Teller; Farbe und Ränder aus der Kennung.
    static func style(key: String, title: String, ingredients: [String] = []) -> DishStyle {
        let seed = stableHash(key)
        let chosen = motif(title: title, ingredients: ingredients) ?? .plain
        return DishStyle(motif: chosen, variant: Int((seed >> 8) % UInt64(variantCount)), seed: seed)
    }

    /// Stil mit beim Prüfen festgelegtem Motiv (`fixed` = `DishMotif.rawValue`). Farbe und Ränder kommen wie immer aus der
    /// Kennung; ist nichts (Gültiges) festgelegt, wie `style(key:title:ingredients:)`.
    static func style(key: String, fixed: String, title: String, ingredients: [String] = []) -> DishStyle {
        guard let chosen = DishMotif(rawValue: fixed) else { return style(key: key, title: title, ingredients: ingredients) }
        let seed = stableHash(key)
        return DishStyle(motif: chosen, variant: Int((seed >> 8) % UInt64(variantCount)), seed: seed)
    }

    /// Nebeneinander stehende Gerichte (Listen, Kochbuch-Stapel): gleicht ein Gericht seinem Vorgänger, bekommt es die nächste
    /// Farbvariante. So sehen keine zwei benachbarten Zeichnungen gleich aus.
    static func avoidingRepeats(_ styles: [DishStyle]) -> [DishStyle] {
        var out = styles
        guard out.count > 1 else { return out }
        for i in 1..<out.count where out[i].motif == out[i - 1].motif && out[i].variant == out[i - 1].variant {
            out[i].variant = (out[i].variant + 1) % variantCount
        }
        return out
    }

    /// Stabiler Zahlenwert aus einem Text (FNV-1a, 64 Bit): gleich bei jedem Start (anders als `hashValue`).
    static func stableHash(_ text: String) -> UInt64 {
        var hash: UInt64 = 0xcbf29ce484222325
        for byte in text.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 0x100000001b3
        }
        return hash
    }

    /// Klein, ohne Akzente („Ofengemüse“ → „ofengemuse“, „Sałatka“ → „salatka“, „Ryż“ → „ryz“).
    static func fold(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "en_US_POSIX"))
            .replacingOccurrences(of: "ß", with: "ss")
            .replacingOccurrences(of: "ł", with: "l")
            .lowercased()
    }

    private static func bestMatch(in text: String, table: [DishMotif: [String]]) -> DishMotif? {
        guard !text.isEmpty else { return nil }
        let words = text.split(whereSeparator: { !$0.isLetter }).map(String.init)
        var best: (motif: DishMotif, length: Int)?
        // Feste Reihenfolge (allCases), damit Gleichstände immer gleich ausgehen.
        for motif in DishMotif.allCases {
            for keyword in table[motif] ?? [] where matches(keyword, text: text, words: words) {
                if keyword.count > (best?.length ?? 0) { best = (motif, keyword.count) }
            }
        }
        return best?.motif
    }

    static func matches(_ keyword: String, text: String, words: [String]) -> Bool {
        if keyword.contains(" ") || keyword.contains("-") { return text.contains(keyword) }
        if keyword.count <= 3 { return words.contains(keyword) }
        if keyword.count == 4 { return words.contains { $0 == keyword || $0.hasPrefix(keyword) || $0.hasSuffix(keyword) } }
        return text.contains(keyword)
    }
}

/// Kleiner, fester Zufallsgenerator (SplitMix64): gleiche Zahl → gleiche Zeichnung.
struct SplitMix64: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) { state = seed }

    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }

    /// Zahl zwischen 0 und 1.
    mutating func unit() -> Double {
        Double(next() >> 11) / 9_007_199_254_740_992.0
    }

    /// Zahl zwischen `a` und `b`.
    mutating func between(_ a: Double, _ b: Double) -> Double {
        a + (b - a) * unit()
    }
}
