import Foundation

/// Ordnet einem Kochschritt die Zutaten zu, die darin vorkommen („Eier unterrühren“ → „2 Eier“).
enum StepIngredients {
    /// Wörter, die allein keine Zutat benennen: Zubereitung, Farbe, Größe, Verpackung, Bindewörter (alle ohne Akzente).
    private static let fillers: Set<String> = [
        "aus", "der", "die", "das", "dem", "den", "mit", "und", "von", "vom", "oder", "fur", "zum", "dose", "dosen", "glas", "pack", "packung",
        "frisch", "frische", "frischer", "frisches", "rote", "roter", "rotes", "rot", "grune", "gruner", "grunes", "gelbe", "gelber", "weisse",
        "weisser", "grosse", "grosser", "grosses", "kleine", "kleiner", "kleines", "fein", "feine", "gehackt", "gehackte", "gerieben", "geriebener",
        "getrocknet", "getrocknete", "heiss", "kalt", "warm", "weich", "reife", "reifer", "stuck",
        "the", "and", "with", "from", "for", "can", "cans", "tin", "fresh", "red", "green", "yellow", "white", "black", "large", "small", "medium",
        "chopped", "dried", "ground", "grated", "ripe", "warm", "cold", "soft", "canned", "tinned",
        "les", "des", "une", "avec", "boite", "frais", "fraiche", "rouge", "vert", "verte", "blanc", "blanche", "grand", "petit", "petite", "hache",
        "del", "las", "los", "con", "lata", "fresco", "fresca", "rojo", "roja", "verde", "blanco", "blanca", "grande", "pequeno", "picado",
        "della", "dei", "delle", "rosso", "rossa", "bianco", "bianca", "piccolo", "piccola", "tritato", "barattolo",
        "com", "dos", "das", "vermelho", "vermelha", "branco", "pequena", "picada",
        "uit", "het", "van", "een", "met", "blik", "verse", "rode", "groene", "witte", "gele", "grote", "gehakte",
        "puszki", "swieze", "swieza", "czerwona", "czerwony", "zielona", "biala", "duza", "duzy", "maly", "mala"
    ]

    static func find(_ lines: [IngredientLine], in step: String) -> [IngredientLine] {
        let text = words(step)
        let direct = lines.map { mentions($0.key, in: text) }
        // „Brühe angießen“ meint die Gemüsebrühe, „Reis zugeben“ den Risottoreis – außer eine andere Zutat heißt genau so.
        let bases = text.filter { word in
            baseNouns.contains(word) && !zip(lines, direct).contains { line, hit in hit && words(line.key).contains(word) }
        }
        return zip(lines, direct).filter { line, hit in
            hit || words(line.key).contains { noun in bases.contains { noun.count >= $0.count + 3 && noun.hasSuffix($0) } }
        }.map { $0.0 }
    }

    /// Grundwörter, mit denen ein Schritt eine zusammengesetzte Zutat meint (Deutsch, Niederländisch; ohne Akzente).
    private static let baseNouns: Set<String> = [
        "reis", "mehl", "bruhe", "ol", "zucker", "kase", "milch", "butter", "sahne", "fleisch", "sauce", "sosse", "wein", "essig", "nudeln",
        "brot", "saft", "tomaten", "zwiebeln", "rijst", "bloem", "melk", "olie", "suiker", "kaas", "bouillon", "azijn", "brood"
    ]

    /// Kommt eines der tragenden Wörter der Zutat im Schritt vor? Kurze Wörter („Ei“, „Öl“) nur ganz oder in der Mehrzahl.
    static func mentions(_ key: String, in text: [String]) -> Bool {
        let nouns = words(key).filter { $0.count >= 2 && !fillers.contains($0) }
        return nouns.contains { noun in text.contains { matches(noun, $0) } }
    }

    static func matches(_ noun: String, _ word: String) -> Bool {
        if noun == word { return true }
        guard word.hasPrefix(noun) else { return false }
        if noun.count >= 4 { return true }
        let ending = String(word.dropFirst(noun.count))
        return noun.count == 2 ? ["er", "ern"].contains(ending) : ["s", "es", "e", "er", "ern", "en"].contains(ending)
    }

    static func words(_ text: String) -> [String] {
        text.lowercased()
            .replacingOccurrences(of: "ß", with: "ss")
            .replacingOccurrences(of: "ł", with: "l")
            .replacingOccurrences(of: "œ", with: "oe")
            .folding(options: .diacriticInsensitive, locale: Locale(identifier: "en"))
            .components(separatedBy: CharacterSet.letters.inverted)
            .filter { !$0.isEmpty }
    }
}

/// Mengen im Schritt-Text („in 10 g Butter“) gelten für die Portionen des Rezepts, nicht für die gerade gewählten.
enum StepAmounts {
    private static let pattern = try? NSRegularExpression(
        pattern: "(?:\\d+(?:[.,/]\\d+)?|[½¼¾⅓⅔])\\s?(?:kg|g|mg|ml|cl|dl|l|EL|TL|Prisen?|cups?|tbsp|tsp|oz|lb|c\\.|łyżk\\p{L}*|cucchiai\\p{L}*|eetlepels?|theelepels?|cucharad\\p{L}*|colher\\p{L}*|cuill\\p{L}*)(?![\\p{L}])",
        options: []
    )

    static func contains(_ text: String) -> Bool {
        guard let pattern else { return false }
        return pattern.firstMatch(in: text, options: [], range: NSRange(text.startIndex..<text.endIndex, in: text)) != nil
    }
}
