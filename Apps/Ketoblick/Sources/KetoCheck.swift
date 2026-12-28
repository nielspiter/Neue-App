import Foundation

extension KetoAnalysis {
    var kind: LabelCarbs.Kind { labelKind == "total" ? .total : .available }

    /// Antwort der KI, auf dem iPhone nachgerechnet:
    /// - Was als „gelesen“ kommt, braucht einen gedruckten Wert und eine Menge, sonst gilt das Etikett als nicht lesbar.
    /// - Widersprechen sich die gelesenen Werte (mehr Zuckeralkohole oder Ballaststoffe als Kohlenhydrate), gilt keiner von ihnen.
    /// - Der Netto-Wert folgt immer der Regel in `LabelValues`, auch wenn der Vermittler noch eine ältere Fassung hat.
    /// - Tausche mit etwas, das der Nutzer nicht isst, fallen weg; ohne Grenze und mit Insulin alle.
    func checked(avoiding avoid: [String] = [], allowsSwaps: Bool = true) -> KetoAnalysis {
        var result = self
        result.items = items.map { item in
            var item = item
            item.netCarbs = max(item.netCarbs, 0)
            if item.label == nil { item.label = fromLabel ? "read" : "none" }
            guard item.label == "read" else { return item }
            guard item.grams > 0, let carbs = item.labelCarbs, carbs > 0 || item.netCarbs <= 0 else {
                item.label = "unreadable"
                return item
            }
            if let values = item.labelValues(kind: kind) {
                guard values.isPlausible() else {
                    item.label = "conflict"
                    return item
                }
                item.netCarbs = values.net
            }
            return item
        }
        if !result.items.isEmpty { result.fromLabel = result.items.allSatisfy { $0.label == "read" } }
        result.swaps = !allowsSwaps ? [] : swaps.filter { AvoidFilter.allows($0, avoid: avoid) }
        return result
    }

    /// Nur Packungen, und keine Zahl ist lesbar: kein Ergebnis, zählt nicht als Auswertung.
    var isUnreadable: Bool { isFood && !items.isEmpty && items.allSatisfy { $0.label == "unreadable" } }

    /// Essen erkannt, aber kein einziger Bestandteil: keine Angabe, nicht 0 g.
    var isEmpty: Bool { isFood && items.isEmpty }

    /// Kein Bestandteil hat einen brauchbaren Wert, und mindestens ein Etikett widerspricht sich: „Bitte prüfen“.
    var isContradictory: Bool { isFood && !items.isEmpty && !isUnreadable && items.allSatisfy(\.hasNoValue) }

    /// Es gibt etwas zu zeigen; nur dann zählt der Versuch als Auswertung.
    var isUsable: Bool { isFood && !items.allSatisfy(\.hasNoValue) }

    /// Dasselbe Lebensmittel in der Menge, die der Nutzer nennt; auch der Tausch dazu wird umgerechnet.
    func with(grams: Double, at index: Int) -> KetoAnalysis {
        guard items.indices.contains(index), items[index].grams > 0, grams >= 0 else { return self }
        var result = self
        let factor = grams / items[index].grams
        for swap in swaps.indices where itemIndex(for: swaps[swap]) == index { result.swaps[swap].newNetCarbs *= factor }
        result.items[index] = items[index].scaled(by: factor)
        result.items[index].portionFrom = "stated"
        return result
    }
}

extension KetoItem {
    /// Etikett nicht lesbar oder in sich widersprüchlich: Es gibt keinen Wert, auch nicht 0.
    var hasNoValue: Bool { label == "unreadable" || label == "conflict" }

    /// „0 g“ gelesen, aber die Energie ist mit Eiweiß, Fett und Ballaststoffen nicht erklärt. Meist fehlt dann der Wert.
    var isDoubtfulZero: Bool {
        guard label == "read", (labelCarbs ?? 0) <= 0, !Alcohol.explains(kcal: kcal, grams: grams, name: name) else { return false }
        return kcal - protein * 4 - fat * 9 - fiber * 2 > max(kcal * 0.2, 20)
    }
}

/// Schnaps und trockener Wein haben Kalorien aus Alkohol; 0 g Kohlenhydrate sind dort normal.
enum Alcohol {
    private static let spirits: Set<String> = [
        "wodka", "vodka", "gin", "whisky", "whiskey", "rum", "rhum", "ron", "tequila", "mezcal", "cognac", "brandy", "schnaps", "obstler", "korn",
        "grappa", "raki", "jenever", "bourbon", "scotch", "aguardente", "aguardiente"
    ]
    private static let wine = ["wein ", "wine ", " vin ", " vino ", " vinho ", "wijn ", " wino "]
    private static let dry = [" trocken", " dry ", " sec ", " seco ", " secco ", " droge ", " wytrawn"]
    private static let halfDry = [" halb", " demi", " semi", " medium ", " off ", " half", " pol"]

    /// „London Dry Gin“, nicht „Gin Tonic“: Das Getränk heißt am Ende so und hat die Energie von reinem Schnaps.
    static func explains(kcal: Double, grams: Double, name: String) -> Bool {
        guard grams > 0 else { return false }
        let text = AvoidFilter.plain(name)
        let density = kcal / grams
        let words = text.split(separator: " ").map(String.init).filter { !["ml", "cl", "g", "vol"].contains($0) }
        if (1.8...3).contains(density), let last = words.last, spirits.contains(last) { return true }
        return (0.5...1).contains(density) && wine.contains { text.contains($0) } && dry.contains { text.contains($0) }
            && !halfDry.contains { text.contains($0) }
    }
}

/// Überschrift auf „Heute“. Ohne Grenze kein Urteil, nur das Tagebuch.
enum DayHeadline {
    static func key(net: Double, limit: Double?, isEmpty: Bool, isLarge: Bool = false) -> String {
        if isEmpty { return "box.empty" }
        guard let limit else { return "box.diary" }
        switch CarbLight.forDay(netCarbs: net, budget: limit) {
        case .green: return limit - net < 0.5 ? "box.full" : isLarge ? "box.room.short" : "box.room"
        case .yellow: return "box.over"
        case .red: return "box.over.far"
        }
    }
}

/// Das Ergebnis einer Mahlzeit: was gerechnet ist, was noch offen ist und was daraus folgt. „Das passt rein“ gibt es nur,
/// wenn Zahl, Menge und Nachfragen geklärt sind.
struct KetoCheck {
    /// Was vor einem Urteil noch fehlt, in der Reihenfolge, in der gefragt wird.
    enum OpenPoint: Equatable {
        /// Kein Bestandteil da oder alle abgewählt.
        case nothing
        /// Zwei gelesene Werte dieses Bestandteils widersprechen sich.
        case conflict(Int)
        /// Etikett dieses Bestandteils nicht lesbar.
        case label(Int)
        /// Abgelesene Zahl unsicher.
        case number(Int)
        /// Die KI war sich beim Gericht unsicher.
        case dish
        /// Menge geraten.
        case grams(Int)
        /// Nachfrage zu Soße, Panade oder Getränk unbeantwortet.
        case hidden
    }

    enum Verdict: Equatable {
        case open
        /// Passt auch am oberen Ende der Schätzung.
        case fits
        case likely
        case tight
        case over
        /// Tagebuch ohne Grenze: nur der Wert, kein Urteil.
        case diary
    }

    /// Was ein Schritt ändern würde.
    struct Fix: Equatable {
        var applied: Set<Int>
        var excluded: Set<Int>
        var portion: Double
    }

    /// Portionen zur Auswahl.
    static let portions: [Double] = [0.5, 1, 1.5, 2]

    var analysis: KetoAnalysis
    /// Tagesgrenze; `nil` = Tagebuch ohne Grenze.
    var limit: Double?
    /// Rat zum Weglassen erlaubt (nicht bei Essstörung, Medikamenten, Schwangerschaft, niedrigem oder unbekanntem Gewicht).
    var allowsLess = true
    var before = 0.0
    var beforeRange: (low: Double, high: Double) = (0, 0)
    var portion = 1.0
    var applied: Set<Int> = []
    /// Bestandteile, die der Nutzer nicht isst.
    var excluded: Set<Int> = []
    /// Zuschlag für Soße, Panade, Dressing. `nil` = noch nicht beantwortet.
    var extra: Double?
    var confirmedNumbers: Set<Int> = []
    var confirmedDish = false

    init(_ analysis: KetoAnalysis, eaten: [KetoMeal] = [], limit: Double?, allowsLess: Bool = true) {
        self.analysis = analysis
        self.limit = limit
        self.allowsLess = allowsLess
        setEaten(eaten)
    }

    mutating func setEaten(_ meals: [KetoMeal]) {
        before = meals.totals.netCarbs
        beforeRange = meals.netRange
    }

    // MARK: Was ist offen?

    private func hasNoValue(_ index: Int) -> Bool { analysis.items[index].hasNoValue }
    private func isDoubtfulZero(_ index: Int) -> Bool {
        analysis.items[index].isDoubtfulZero && !isSwapped(index) && !confirmedNumbers.contains(index)
    }
    private func isRead(_ index: Int) -> Bool { analysis.items[index].label == "read" && !isSwapped(index) }
    private func isSwapped(_ index: Int) -> Bool {
        applied.contains { analysis.swaps.indices.contains($0) && analysis.itemIndex(for: analysis.swaps[$0]) == index }
    }
    private var eaten: [Int] { analysis.items.indices.filter { !excluded.contains($0) } }

    /// Der Tausch ersetzt die ganze Mahlzeit.
    var isWholeSwap: Bool { !applied.isEmpty && analysis.items.count == 1 }
    /// Alles Gegessene kommt vom Etikett.
    var isAllRead: Bool { !eaten.isEmpty && eaten.allSatisfy(isRead) }
    var asksHidden: Bool { !analysis.hiddenQuestion.isEmpty && !isAllRead && !isWholeSwap }

    var openPoint: OpenPoint? {
        if eaten.isEmpty { return .nothing }
        if let index = eaten.first(where: { hasNoValue($0) && !isSwapped($0) }) {
            return analysis.items[index].label == "conflict" ? .conflict(index) : .label(index)
        }
        if let index = eaten.first(where: isDoubtfulZero) { return .number(index) }
        let isSure = analysis.confidence == "high"
        if !isSure, let index = eaten.first(where: { isRead($0) && !confirmedNumbers.contains($0) }) { return .number(index) }
        let hasGuess = analysis.confidence == "low" && eaten.contains { !isRead($0) && !isSwapped($0) }
        if hasGuess, !confirmedDish { return .dish }
        if let index = openPortion { return .grams(index) }
        if asksHidden, extra == nil { return .hidden }
        return nil
    }

    /// Beim Etikett zählt jede geratene Menge, bei einer Schätzung nur die des kohlenhydratreichsten Bestandteils.
    private var openPortion: Int? {
        func isGuess(_ index: Int) -> Bool {
            let item = analysis.items[index]
            guard item.netCarbs > 0.5, item.grams > 0 else { return false }
            return item.portionFrom == "guess" || (item.portionFrom == nil && item.label == "read")
        }
        if let index = eaten.first(where: { isRead($0) && isGuess($0) }) { return index }
        guard let main = eaten.filter({ !isRead($0) }).max(by: { analysis.items[$0].netCarbs < analysis.items[$1].netCarbs }),
              isGuess(main) else { return nil }
        return main
    }

    // MARK: Rechnung

    /// Ein nicht lesbares oder widersprüchliches Etikett zählt nicht mit.
    private var left: Set<Int> { excluded.union(analysis.items.indices.filter { hasNoValue($0) && !isSwapped($0) }) }

    var total: KetoMacros {
        var sum = analysis.adjustedTotal(applying: applied, excluding: left, portion: portion)
        sum.netCarbs += extra ?? 0
        sum.kcal += (extra ?? 0) * 4
        return sum
    }
    /// Alle Bestandteile (gleiche Reihenfolge wie `analysis.items`), mit Tausch und Portion.
    var items: [KetoItem] { analysis.adjustedItems(applying: applied, portion: portion) }
    /// Was gespeichert wird.
    var eatenItems: [KetoItem] { analysis.adjustedItems(applying: applied, excluding: left, portion: portion) }
    var carbsSaved: Double { analysis.carbsSaved(applying: applied, excluding: left, portion: portion) }

    /// Sicherheit, mit der gerechnet und gespeichert wird. „label“ nur, wenn Zahl und Menge geklärt sind.
    var certainty: String {
        switch openPoint {
        case .nothing, .conflict, .label, .number, .dish, .grams: return "low"
        case .hidden, nil: break
        }
        if isAllRead { return "label" }
        if !applied.isEmpty, analysis.fromLabel { return "medium" }
        return ["low", "medium", "high"].contains(analysis.confidence) ? analysis.confidence : "medium"
    }

    var range: (low: Double, high: Double) {
        KetoAnalysis.range(netCarbs: total.netCarbs, confidence: certainty, itemCount: eatenItems.count, fromLabel: certainty == "label")
    }
    var dayLow: Double { beforeRange.low + range.low }
    var dayHigh: Double { beforeRange.high + range.high }

    // MARK: Urteil

    var isOver: Bool { limit.map { CarbLight.forDay(netCarbs: before + total.netCarbs, budget: $0) != .green } ?? false }

    var verdict: Verdict {
        let open = openPoint
        guard let limit else { return open == nil ? .diary : .open }
        // Eine offene Soßenfrage kann nur mehr bedeuten: „zu viel“ bleibt dann wahr, alles andere nicht.
        if let open, open != .hidden || !isOver { return .open }
        switch CarbLight.forDay(netCarbs: before + total.netCarbs, budget: limit) {
        case .green: return CarbLight.forDay(netCarbs: dayHigh, budget: limit) == .green ? .fits : .likely
        case .yellow: return .tight
        case .red: return .over
        }
    }

    var advice: KetoAdvice {
        guard let limit else { return .fits }
        return KetoAdvice.best(for: analysis, applied: applied, excluded: left, portion: portion, extra: extra ?? 0,
                               before: before, budget: limit, allowsLess: allowsLess)
    }

    /// Der eine Schritt, mit dem es passt; nur nach einem Urteil „zu viel“.
    var fix: Fix? {
        guard verdict == .tight || verdict == .over else { return nil }
        switch advice {
        case .swap(let index): return Fix(applied: applied.union([index]), excluded: excluded, portion: portion)
        case .leaveOut(let index): return Fix(applied: applied, excluded: excluded.union([index]), portion: portion)
        case .halfPortion: return Fix(applied: applied, excluded: excluded, portion: 0.5)
        case .fits, .over: return nil
        }
    }

    func doing(_ fix: Fix) -> KetoCheck {
        var next = self
        next.applied = fix.applied
        next.excluded = fix.excluded
        next.portion = fix.portion
        return next
    }

    /// Es gibt noch gar keinen Wert, den die App zeigen könnte: nie „0 g“.
    var hasNoTotal: Bool { openPoint != nil && !canLog && eatenItems.allSatisfy { $0.hasNoValue || $0.isDoubtfulZero } }

    /// Ohne lesbare Zahl gibt es nichts einzutragen.
    var canLog: Bool {
        switch openPoint {
        case .nothing, .conflict, .label: return false
        case .number(let index): return !isDoubtfulZero(index)
        case .dish, .grams, .hidden, nil: return true
        }
    }
}

/// Was der Nutzer nicht isst, gegen die Tausch-Ideen geprüft. Die KI kennt die Liste auch; hier fängt das iPhone auf, was sie übersieht.
/// Lieber eine Idee zu wenig: „Mandelmilch“ fällt auch bei Milchprodukten weg.
enum AvoidFilter {
    /// Auswahl im Fragebogen.
    static let options = ["none", "vegetarian", "vegan", "gluten", "pork", "dairy", "nuts", "fish", "eggs"]

    /// Wortteile in den acht Sprachen der App. Ein Leerzeichen vorn heißt „Wortanfang“, hinten „Wortende“; ohne gilt das Wort
    /// überall, denn deutsche und niederländische Zusammensetzungen tragen es hinten („Schafskäse“, „Walnuss“).
    private static let pork = ["gyros", "souvlaki", "serrano", "mortadella", "coppa", "iberico", "kassler", "carbonara", "salame", "salsiccia",
                                "schwein", "speck", "schinken", "salami", "mettwurst", "bratwurst", "pork", "bacon", "ham ", "chorizo", "prosciutto",
                               "porc", "jambon", "lardon", "saucisson", "cerdo", "jamon", "tocino", "panceta", "maiale", "pancetta", "porco",
                               "presunto", "toucinho", "varken", "spek", "wieprz", "szynk", "boczek", "boczk", "kabanos", "guanciale", "speck"]
    private static let meat = pork + [" doner ", "kebab", "kebap", "shawarma", "fleisch", "rind", "kalb", "lamm", "huhn", "huhner", "hahnchen", " pute", " ente ", "wurst", "hack", " steak",
                                      "meat", "beef", "veal", "lamb", "chicken", "turkey", "duck", "sausage", "mince", "burger",
                                      "viande", "boeuf", "veau", "agneau", "poulet", "dinde", "canard", "saucisse",
                                      "carne", "ternera", "pollo", "pavo", "cordero", " pato", "salchicha", "chuleta",
                                      "manzo", "vitello", "agnello", "tacchino", "anatra", "salsiccia", "bresaola",
                                      "vaca", "frango", " peru ", "borrego", "salsicha", "vitela",
                                      "vlees", " rund", " kip ", "kipfilet", "kippen", "kalkoen", " eend ", "worst", "gehakt",
                                      " mies", " wolow", "cielec", "kurcz", "indyk", "kaczk", "kielbas", "jagnie", " drob"]
    private static let fish = ["calamar", "kalamar", "kalmar", "sushi", "sashimi", "tintenfisch", "squid", "octopus", "oktopus", "pulpo", "polpo", " polvo ", "poulpe", "inktvis", "osmiornic", "seppia", "surimi", "kaviar", "caviar", "hummer", "lobster", "scampi", "auster", "oyster", "sardelle", "matjes",
                                "fisch", "lachs", "thunfisch", "hering", "forelle", "kabeljau", "garnele", "krabbe", "sardine", "makrele", "muschel",
                               "fish", "salmon", "tuna", " cod ", "trout", "shrimp", "prawn", "mackerel", "anchov", "seafood", "crab",
                               "poisson", "saumon", " thon ", "truite", "cabillaud", "crevette", "maquereau", "anchois",
                               "pescado", "salmon", "atun", "trucha", "bacalao", "gamba", "camaron", "anchoa", "marisco",
                               "pesce", "salmone", "tonno", "trota", "merluzzo", "gamber", "acciug", "sgombro",
                               "peixe", "salmao", " atum", "truta", "bacalhau", "camarao", "camaro", "sardinha",
                               " vis ", "zalm", "tonijn", "forel", "kabeljauw", "garnaal", "garnalen", "makreel",
                               " ryb", "losos", "tunczyk", "pstrag", "dorsz", "krewet", "makrel", "sledz"]
    private static let dairy = ["tzatziki", "zaziki", "tsatsiki", "emmental", " brie ", "raclette", "gruyer", "gorgonzola", "roquefort", "manchego", "edamer", "provolone", "bechamel", "ayran",
                                "milch", "kase", "joghurt", "sahne", "quark", "skyr", "butter", "mozzarella", "feta", "halloumi", "parmesan",
                                "ricotta", "mascarpone", "frischkas", "schmand", "creme fraiche", "gouda", "cheddar", "camembert", "burrata",
                                "milk", "cheese", "yogurt", "yoghurt", "cream", "whey", "kefir", "ghee",
                                "lait ", "fromage", "yaourt", "creme", "beurre", "leche", "queso", "yogur", " nata ", "mantequilla", "requeson",
                                "latte", "formaggio", "panna", "burro", "pecorino", "grana", "leite", "queijo", "iogurte", "natas", "manteiga",
                                "requeijao", "melk", "kaas", " room ", "slagroom", "boter", "kwark", "mlek", "mlecz", " ser ", " sera ", " serem ",
                                " serek", " serk", "jogurt", "smietan", "masl", "twarog"]
    private static let eggs = ["carbonara", "hollandaise", "aioli", "meringue", "baiser", "quiche",
                                " ei ", "eier", "ruhrei", "spiegelei", "omelett", "mayo", "egg ", "eggs ", "omelet", "frittata", "oeuf", "huevo",
                               "tortilla de huevo", "uovo", "uova", " ovo ", " ovos ", "eieren", "eitje", " jaj", "omlet", "shakshuka"]
    private static let nuts = ["satay", " sate ", "satesaus", "satesosse", "nutella", "frangipane",
                                "nuss", "nusse", "mandel", "cashew", "pistazie", "pekan", "macadamia", "marzipan", "nougat", "nut ", "nuts ", "almond",
                               "walnut", "hazelnut", "peanut", "pecan", "pistachio", "noix", "noisette", "amande", "cacahuet", "pistache",
                               "nuez", "nueces", "almendra", "avellana", "anacardo", "pistacho", " noce ", " noci", "nocciol", "mandorl",
                               "arachid", "pistacchi", "anacard", " noz ", " nozes", "amendoa", "avela", "amendoim", "pistacio", " caju ",
                               "noot", "noten", "amandel", "pinda", "orzech", "orzesz", "migdal", "nerkowc", "pistacj", "pesto"]
    private static let gluten = ["toast", "baguette", "bagietk", "pizza", "croissant", "ciabatta", "focaccia", "brioche", "spaghett", "lasagn", "penne ", "ramen", "udon", "gnocchi", "bagel", " pita ", "naan", "flammkuchen", "quiche",
                                "weizen", "dinkel", "roggen", "gerste", "brot", "nudel", "pasta", "seitan", "couscous", "bulgur", "panier",
                                 "wheat", "spelt", " rye ", "barley", "bread", "noodle", "tortilla", "wrap ", "cracker",
                                 " ble ", "epeautre", "seigle", " orge ", " pain ", "pates", "trigo", "espelta", "centeno", "cebada", " pan ",
                                 "frumento", "farro", "segale", "orzo", " pane ", "centeio", "cevada", " pao ", " massa ",
                                 "tarwe", "rogge", "gerst", "brood", "pszen", "orkisz", " zyt", "jeczm", "chleb", "makaron"]
    /// Diese Wörter sehen nur so aus.
    private static let harmless = ["butternut", "eggplant", "coconut", "nutmeg", "kokosnuss", "muskatnuss", "noix de coco", "noix de muscade",
                                   "noce moscata", "noce di cocco", "nuez moscada", "kokosnoot", "nootmuskaat", "eisberg", "glutenfrei",
                                   "gluten free", "sans gluten", "sin gluten", "senza glutine", "sem gluten", "glutenvrij", "bezgluten",
                                   "salatwrap", "lettuce wrap", "salat wrap",
                                   "austernpilz", "austernseitling", "oyster mushroom",
                                   "blumenkohlsteak", "blumenkohl steak", "cauliflower steak"]
    /// „Zucchininudeln“ sind keine Nudeln.
    private static let vegetableNoodles = ["zucchini", "zucchine", "courgette", "calabacin", "abobrinha", "curgete", "cukini", "konjak", "konjac", "shirataki"]
    private static let noodles = ["spaghett", "lasagn", "penne", "ramen", "udon", "nudel", "pasta", "noodle", "pates", "makaron", "massa"]

    private static func words(_ option: String) -> [String] {
        switch option {
        case "pork": return pork
        case "dairy": return dairy
        case "nuts": return nuts
        case "fish": return fish
        case "eggs": return eggs
        case "gluten": return gluten
        case "vegetarian": return meat + fish
        case "vegan": return meat + fish + dairy + eggs + ["honig", "honey", "miel", " mel ", "honing", "miod"]
        default: return []
        }
    }

    static func allows(_ swap: KetoSwap, avoid: [String]) -> Bool {
        allows(swap.swapTo + " " + (swap.swapShort ?? ""), avoid: avoid)
    }

    static func allows(_ name: String, avoid: [String]) -> Bool {
        var text = plain(name)
        for word in harmless { text = text.replacingOccurrences(of: plain(word).trimmingCharacters(in: .whitespaces), with: " ") }
        let isVegetable = vegetableNoodles.contains { text.contains($0) }
        return !avoid.contains { option in
            words(option).contains { word in
                !(isVegetable && noodles.contains(word.trimmingCharacters(in: .whitespaces))) && text.contains(word)
            }
        }
    }

    /// Kleinbuchstaben ohne Akzente, nur Wörter, mit Leerzeichen am Rand.
    static func plain(_ text: String) -> String {
        let folded = text.lowercased().replacingOccurrences(of: "ß", with: "ss").replacingOccurrences(of: "ł", with: "l")
            .replacingOccurrences(of: "œ", with: "oe").folding(options: .diacriticInsensitive, locale: nil)
        return " " + folded.map { $0.isLetter ? String($0) : " " }.joined().split(separator: " ").joined(separator: " ") + " "
    }

    /// So steht es in der Anfrage: verständlich für die KI, ohne Angaben über die Person.
    static func request(_ avoid: [String]) -> String {
        avoid.filter { $0 != "none" }.map { option in
            switch option {
            case "vegetarian": return "meat and fish"
            case "vegan": return "any animal product"
            case "gluten": return "gluten (wheat, rye, barley, spelt)"
            default: return option
            }
        }.joined(separator: ", ")
    }
}

/// Was gerade ausgewertet wird. Eine beschriebene Mahlzeit führt nie in die Kamera: Sonst käme das neue Foto mit dem alten Satz an.
struct EntrySession: Equatable {
    /// Gesetzt, solange eine beschriebene Mahlzeit ausgewertet wird.
    private(set) var text: String?
    /// Der letzte Satz, wenn das Blatt „Beschreiben“ wieder aufgehen soll.
    private(set) var draft: String?
    private(set) var problem: String?
    /// Die Auswertung läuft, noch ohne Ergebnis.
    var isWaiting = false

    var isDescribed: Bool { text != nil }
    var reopensSheet: Bool { draft != nil }

    mutating func startPhoto() { self = EntrySession() }
    mutating func startSheet() { self = EntrySession() }

    mutating func describe(_ sentence: String) {
        self = EntrySession()
        text = sentence
    }

    /// „Anders beschreiben“, Abbrechen oder Fehler: zurück zum Blatt, der Satz bleibt stehen.
    mutating func describeAgain(problem: String? = nil) {
        let sentence = text
        self = EntrySession()
        draft = sentence
        self.problem = sentence == nil ? nil : problem
    }
}

/// Speichern mit ehrlichem Ergebnis: Misslingt es, wird die Änderung zurückgenommen und die App sagt es.
enum Storage {
    static func commit(save: () throws -> Void, undo: () -> Void) -> Bool {
        do {
            try save()
            return true
        } catch {
            undo()
            return false
        }
    }
}
