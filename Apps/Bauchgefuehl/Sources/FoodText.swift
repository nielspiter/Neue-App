import Foundation

/// Liest Namen von Zutaten und Gerichten genauer als eine reine Wortsuche: zerlegt sie in Teile („Bier und Rum“),
/// erkennt „alkoholfrei“, „0,0 %“ und Essig und weiß, wann ein Reizwort etwas anderes meint (Cocktailtomate, Rote-Bete-Carpaccio).
/// Eine Ausnahme gilt immer nur für den Teil, in dem sie steht: „Alkoholfreies Bier und Rum“ bleibt Alkohol.
enum FoodText {
    static func has(_ text: String, _ pattern: String) -> Bool {
        text.range(of: pattern, options: [.regularExpression, .caseInsensitive]) != nil
    }

    static func words(_ text: String) -> [String] {
        text.lowercased().components(separatedBy: CharacterSet.letters.inverted).filter { !$0.isEmpty }
    }

    private static let marks = [", ", ";", "/", "+", "&", "(", ")", "[", "]", " - ", " – ", ": "]
    private static let joiners = [" und ", " mit ", " and ", " with ", " et ", " avec ", " y ", " con ", " e ", " com ", " en ", " met ", " i "]

    /// Teile eines Namens, klein geschrieben. Steht „alkoholfrei“ oder „0,0 %“ allein in einem Teil, gehört es zum Nachbarn
    /// („Bier (alkoholfrei)“, „Bier, 0,0 %“).
    static func parts(_ text: String) -> [String] {
        let segments = split([text.lowercased()], marks)
        var merged: [String] = []
        var waiting = ""
        for segment in segments {
            if isOnlyMarker(segment) {
                if merged.isEmpty { waiting += segment + " " } else { merged[merged.count - 1] += " " + segment }
            } else {
                merged.append(waiting + segment)
                waiting = ""
            }
        }
        if !waiting.isEmpty { merged.append(waiting) }
        return split(merged, joiners)
    }

    private static func split(_ texts: [String], _ separators: [String]) -> [String] {
        var out = texts
        for separator in separators { out = out.flatMap { $0.components(separatedBy: separator) } }
        return out.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
    }

    // MARK: Alkoholfrei

    private static let freePattern = "alkoholfrei|alcohol[- ]?free|non[- ]?alcoholic|ohne alkohol|without alcohol|sans alcool|sin alcohol"
        + "|analcolic|senza alcol|sem álcool|alcoholvrij|zonder alcohol|bezalkoholow|bez alkoholu"
    private static let notFreePattern = "(?<!\\p{L})(nicht|not|pas|no es|non è|não é|niet|nie jest)\\s+(\(freePattern))"
    /// „0,0 %“, „0.0“, „0,00 % vol“, aber nicht „0,05 %“ und nicht „0,0 g Zucker“.
    private static let zeroPattern = "(?<![0-9.,])0[.,]0+(?![0-9.,]*[1-9])(?!\\s*(g|mg|ml|kcal|kj)(?!\\p{L}))"
    /// „0,0 % Zucker“ sagt nichts über Alkohol.
    private static let otherZero = "zucker|sugar|sucre|azúcar|zuccher|açúcar|suiker|cukr|fett|grasa|gordura|grass[io]|matière|tłuszcz|(?<!\\p{L})(fat|vet)(?!\\p{L})"

    static func saysAlcoholFree(_ part: String) -> Bool { has(part, freePattern) && !has(part, notFreePattern) }
    static func saysZeroPercent(_ part: String) -> Bool { has(part, zeroPattern) && !has(part, otherZero) }

    private static func isOnlyMarker(_ segment: String) -> Bool {
        guard saysAlcoholFree(segment) || saysZeroPercent(segment) else { return false }
        let rest = segment.replacingOccurrences(of: freePattern, with: " ", options: .regularExpression)
        return words(rest).allSatisfy { ["alk", "alc", "vol", "er", "es", "e", "en", "a", "o", "e", "te", "we", "ca", "co"].contains($0) }
    }

    // MARK: Roh

    private static let rawWord = "(?<!\\p{L})(roh(e[nrsm]?)?|raw|uncooked|crus?|crues?|crud[oaie]s?|cruas?|rauwe?|surow(y|a|e|ą|ego|ych))(?!\\p{L})"
    static func saysRaw(_ part: String) -> Bool { has(part, rawWord) }

    // MARK: Ausnahmen je Eintrag der Tabelle

    private static let start = "(?<!\\p{L})"
    private static let vegan = "\(start)(vegan|vegán|végan|végétalien|wegań)"
    private static let vegetarian = "\(start)(vegetar|végétar|wegetar|veggie)"
    private static let negated = "\(start)(nicht|not|non|no|pas|não|niet|nie)\\s+(vegan|vegán|végan|végétalien|wegań|vegetar|végétar|wegetar)"

    /// Pflanzen, aus denen man Tatar und Carpaccio macht (Wortstämme, alle Sprachen der App).
    private static let plants = "bete|beete|rande|beet|betterave|remolacha|barbabietol|beterraba|bieten|biet|burak"
        + "|zucchini|zucchin|courgette|calabac|cukini|tomat|pomodor|pomidor|avocado|avocat|aguacate|abacate|awokado|ananas|piña|pineapple|abacaxi"
        + "|gurke|cucumber|concombre|pepino|cetriol|komkommer|ogór|kohlrabi|kalarep|sellerie|celeri|céleri|selder|champignon|pilz|mushroom|funghi|setas"
        + "|cogumel|karotte|möhre|carrot|carotte|zanahoria|carot|cenoura|wortel|marchew|orange|naranja|aranci|laranja|sinaasappel|pomarańcz|melon|sandía"
        + "|anguria|mango|erdbeer|strawberr|fraise|fresa|fragol|morango|aardbei|truskawk|apfel|äpfel|apple|pomme|manzana|maçã|jabłk|birne|pear|poire"
        + "|aubergine|eggplant|melanzan|berenjena|berinjela|bakłażan|kürbis|pumpkin|calabaza|zucca|abóbora|pompoen|dyni|fenchel|fennel|fenouil|hinojo"
        + "|finocchi|funcho|venkel|radieschen|rettich|radish|gemüse|vegetable|légume|verdura|groente|warzyw|tofu|seitan|linse|lentil|obst|frucht|frücht|fruit|frut|owoc"
    /// Fleisch, Fisch, Ei: Dann ist es keine reine Pflanzen-Speise.
    private static let animals = "rind|beef|bœuf|boeuf|buey|ternera|manzo|bovin|vaca|rund|wołow|kalb|veal|veau|vitell|vitela|kalf|cielęc|schwein|pork|porc|cerdo|maiale"
        + "|varken|wieprz|fleisch|meat|viande|carne|vlees|mięs|filet|fisch|fish|poisson|pescad|pesce|peixe|(?<!\\p{L})vis|ryb|lachs|salmon|saumon|salmón|salmão|zalm"
        + "|łosoś|thun|tuna|thon|atún|tonno|atum|tonijn|tuńczyk|garnel|shrimp|jakobsmuschel|scallop|hirsch|reh|venison|(?<!\\p{L})ei(er|gelb)?(?!\\p{L})|egg"
    private static let rawStyle = "(tatar|tartare?|carpaccio)"
    private static let of = "(?:\\s+(?:de|di|da|do|of|van|von|vom|aus|z|ze|la|el|al|alla|à|del|della)|\\s+d['’])*"

    /// Sauce tartare und Tatar oder Carpaccio aus Gemüse und Obst sind kein rohes Fleisch.
    private static func isPlantTartare(_ part: String, in whole: String) -> Bool {
        if has(part, "sauce\\s+tartare|tartare?\\s+sauce|salsa\\s+tartar|tatarensauce|tartarsau") { return true }
        // „Avocado-Tatar mit Lachs“: Der Fisch daneben ist wahrscheinlich roh.
        guard !has(whole, animals) else { return false }
        return has(part, "(\(plants))\\p{L}*[\\s-]*\(rawStyle)") || has(part, "\(rawStyle)\(of)[\\s-]*(rote[nr]?\\s+)?(\(plants))")
    }

    private static let exceptions: [String: String] = [
        "oysters": "austernpilz|austernseitling|austernsau|austernso|oyster (mushroom|sauce)|oesterzwam|sauce d['’]huître|salsa de ostras|salsa di ostriche",
        // „Poudre à lever“ ist Backpulver.
        "liver": "à lever",
        "sprouts": "brussels?[- ]sprout",
        "sushi": "vegetar|veggie|vegan|végétar|wegetar",
        "meat": "(?<!\\p{L})(beefsteaktomat|beef tomato|carne de membrillo)",
        "rawham": "serrano[- ](chil|pepper)|(chile|chili|pimiento|jalape\\p{L}*) serrano|(jamón|prosciutto|presunto) (cocido|cotto|cozido)",
        "coffee": "\(decaf)|kaffeekuchen|coffee cake",
        "greentea": decaf
    ]
    private static let decaf = "entkoffein|koffeinfrei|decaf|caffeine[- ]free|décaféin|sans caféine|descafein|sin cafeína|decaffein|senza caffeina|sem cafeína|cafeïnevrij|bezkofein"

    /// Meint das Reizwort hier etwas Harmloses?
    static func isExempt(_ entry: LexiconEntry, _ part: String, in whole: String) -> Bool {
        if !has(part, negated) {
            let isVegan = has(part, vegan)
            if [.meat, .fish].contains(entry.category), isVegan || has(part, vegetarian) { return true }
            // Rohes Mehl, Lakritz und Keime aus dem Automaten bleiben auch vegan ein Thema.
            if isVegan, [.dairy, .eggs].contains(entry.category), !["dough", "liquorice", "softice"].contains(entry.id) { return true }
        }
        if entry.id == "mett" {
            let clear = entry.keywords.contains { !["tatar", "tartare", "carpaccio"].contains($0) && Lexicon.has(part, $0) }
            return !clear && isPlantTartare(part, in: whole)
        }
        return exceptions[entry.id].map { has(part, $0) } ?? false
    }

    /// Cocktailtomaten, Cocktailsoße und Garnelencocktail sind keine Getränke.
    static func isDrinkCocktail(_ part: String) -> Bool {
        guard has(part, "\(start)cocktails?(?!\\p{L})") else { return false }
        return !has(part, "tomat|pomodor|pomidor|soße|sosse|sauce|salsa|molho|saus|\(start)sos(?!\\p{L})|garnel|krabb|krebs|shrimp|prawn|crevette|gamb|camar|langostin|marisco"
                    + "|garnaal|garnalen|krewet|seafood|crab|würst|wurst|sausage|saucisse|salchich|zwiebel|onion|fruit cocktail|cocktail de fru|cocktail di frutta")
    }
}
