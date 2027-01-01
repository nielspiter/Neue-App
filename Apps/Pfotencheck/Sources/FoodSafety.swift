import Foundation
import PhotoCore

/// Feste Gift-Liste auf dem iPhone. Sie schlägt an, auch wenn die KI etwas übersieht, und funktioniert ohne Netz.
/// Quellen, Stand 24.12.2026: ASPCA Animal Poison Control „People foods to avoid feeding your pets“, AVMA „Household hazards“
/// (Lilien, Frostschutz, Köder, Schmerzmittel, Tabak), FDA zu Lilien. Ergänzt am 28.12.2026: PDSA und International Cat Care (Permethrin bei Katzen),
/// AVMA „Household hazards“ (Cannabis, ätherische Öle, Reiniger, Batterien, Schimmel), Merck Veterinary Manual und ASPCA (Pflanzen, Pilze).
/// Welche Quelle gelesen und welche nur als Suchauszug gesehen wurde, steht je Stoff in APP.md. Tierärztliche Durchsicht steht aus.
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
        Toxin(id: "nicotine", species: all),
        Toxin(id: "permethrin", species: [.cat, .other]),
        Toxin(id: "medicine", species: all),
        Toxin(id: "gum", species: [.dog, .cat, .small_pet, .other]),
        Toxin(id: "plant", species: all),
        Toxin(id: "cannabis", species: all),
        Toxin(id: "essential_oil", species: all),
        Toxin(id: "mushroom", species: all),
        Toxin(id: "cleaner", species: all),
        Toxin(id: "fertilizer", species: all),
        Toxin(id: "mold", species: all)
    ]

    /// Kleingeschriebene Suchwörter in den acht Sprachen der App. Ab 5 Zeichen genügt ein Teilwort, kürzere müssen ganz passen;
    /// mit Leerzeichen wird die ganze Zeile durchsucht. Ein Leerzeichen am Ende heißt: nur als ganzes Wort („weine“ steckt in „Schweinefleisch“).
    static let keywords: [String: [String]] = [
        "xylitol": ["xylit", "xilit", "ksylit", "birkenzucker", "birch sugar", "sucre de bouleau", "azúcar de abedul", "zucchero di betulla",
                    "açúcar de bétula", "berkensuiker", "cukier brzozowy", "e967", "e 967"],
        "grapes": ["traube", "rosine", "rosien", "trockenfrücht", "trockenobst", "dried fruit", "sultanin", "korinth", "grape", "raisin", "sultana", "currant", "pasas", "uva", "uvas", "uvetta",
                   "passas", "druif", "druiven", "rozijn", "krenten", "winogron", "rodzyn", "sułtan", "weintraube", "studentenfutter", "trail mix", "studentenhaver", "mieszanka studenck", "mélange étudiant", "christmas pudding", "mince pie", "fruit cake", "fruitcake", "panettone", "stollen", "früchtebrot", "hot cross bun", "uve", "weinbeere", "zibeben"],
        "chocolate": ["schoko", "kakao", "chocol", "cioccol", "czekolad", "cocoa", "cacao", "cacau", "theobromin", "teobromin", "théobromin", "schoki", "schokki", "nutella", "brownie", "milka", "choclate", "chocolat", "rumkugel", "zartbitter", "m m", "m ms", "hershey", "snickers", "twix", "kitkat", "kit kat", "oreo", "toblerone", "ferrero", "lindt", "pralin", "kinderriegel", "kinder bueno", "mars riegel", "mars bar", "cadbury", "ritter sport", "mon chéri", "after eight", "kinderschok", "halloween candy", "hagelslag"],
        "onion": ["zwiebel", "knoblauch", "knobi", "guacamole", "lauch", "porree", "onion", "garlic", "leek", "leeks", "chive", "shallot", "schalotte", "oignon",
                  "ail", "ails", "poireau", "ciboulette", "échalote", "cebolla", "ajo", "ajos", "puerro", "cebollino", "cipoll", "aglio",
                  "porro", "porri", "cebola", "alho", "cebolinho", "uien", "knoflook", "prei", "bieslook", "cebul", "czosn", "szczypior", "uiensoep", "ajuin",
                  "scallion", "scalogn", "sjalot", "szalotk", "chalota", "ciboule", "cébette", "bosui", "dymka"],
        "macadamia": ["macadamia", "makadamia", "macadâmia"],
        "lily": ["lilie", "lily", "lilies", "lys", "lirio", "azucena", "giglio", "gigli", "lírio", "lelie", "lilia", "lilium", "hemerocallis", "lilii"],
        "avocado": ["avocado", "guacamole", "avocat", "aguacate", "abacate", "awokado", "persin"],
        "caffeine": ["kaffee", "koffein", "espresso", "tee", "tees", "schwarztee", "grüntee", "coffee", "caffein", "tea", "café", "caféine", "thé",
                     "cafeín", "té", "caffè", "caffe", "tè", "cafeí", "chá", "koffie", "cafeïne", "thee", "kawa", "kawy", "kawę", "kofein",
                     "herbat", "guarana", "guaraná", "energydrink", "energy drink", "cola", "redbull", "red bull", "monster energy", "rockstar energy", "matcha", "club mate", "pre workout",
                     "teas", "cafés", "thés", "tés", "chás", "cappuccino", "latte macchiato", "eistee"],
        "alcohol": ["alkohol", "alcohol", "alcool", "álcool", "alcol", "ethanol", "bier", "weizenbier", "starkbier", "bockbier", "glühbier", "malzbier", "altbier", "craftbier", "bierchen", "radler", "wein", "rotwein", "weißwein", "weisswein", "sekt", "beer", "wine",
                     "likör", "liqueur", "schnaps", "vodka", "wodka", "wódka", "whisky", "whiskey", "vin", "bière", "vino", "cerveza",
                    "birra", "vinho", "cerveja", "wijn", "wino", "piwo", "champagn", "hefeteig", "yeast dough", "bread dough", "pâte à pain",
                    "pâte levée", "masa de pan", "pasta lievitata", "impasto lievitato", "massa de pão", "gistdeeg", "ciasto drożdżowe", "glühwein", "punsch", "cocktail", "aperol", "prosecco", "jägermeister", "desinfektion", "sanitizer", "sanitiser", "vin chaud", "licor", "liquore", "rum", "gin",
                     "beers", "wines", "weine ", "vins", "vinos ", "birre", "vini", "wijnen ", "biertje", "piwa", "wina", "pizzateig", "raw dough", "pizza dough"],
        "painkiller": ["schmerzmittel", "painkiller", "antidouleur", "analgésico", "antidolorific", "pijnstiller", "przeciwbólow", "paracetamol", "paracétamol", "ibuprof", "acetaminophen", "diclofenac", "diklofenak", "naprox", "aspirin", "aspiryn",
                       "acetylsal", "tachipirin", "doliprane", "schmerztablette", "schmerzgel", "schmerzsalbe", "pain killer", "ibu", "ibus", "ibuflam", "nurofen", "voltaren", "voltarol", "thomapyrin", "ben u ron", "benuron", "apap", "advil", "motrin", "aleve", "tylenol", "panadol", "calpol", "lemsip", "efferalgan", "dafalgan", "algifor", "dolormin", "novalgin", "metamizol", "nolotil", "dalsy", "espidifen", "enantyum", "gelocatil", "brufen", "momendol", "aulin", "nimesulid", "buscofen", "ketoprofen", "codein", "codeina", "codéine", "tramadol", "tilidin", "pyralgin", "ketonal", "grippostad", "wick medinait", "wick daymed", "gripex", "neuralgin", "diclo", "diklo", "ibuprom", "mefenam"],
        "bait": ["schneckengift", "slug poison", "gift gegen", "poison contre", "veleno per", "gif tegen", "rattengift", "mäusegift", "giftköder", "rodentizid", "rat poison", "mouse poison", "rodenticide", "mort aux rats", "raticid",
                 "veneno para ratas", "matarratas", "topicid", "veneno para ratos", "rattengif", "muizengif", "trutka", "trutkę", "schneckenkorn",
                 "slug pellet", "slug bait", "anti limaces", "antilimaces", "lumachicida", "slakkenkorrel", "metaldehyd", "métaldéhyde", "metaldeide", "metaldeído", "köder", "rat bait", "mouse bait", "bait", "giftweizen", "veneno", "veleno", "poison", "vergift", "vergif", "trutk", "na szczury", "insektizid", "insecticid", "pesticid", "ameisengift", "esche per topi", "esca per topi", "esche avvelenat", "esca avvelenat"],
        "antifreeze": ["frostschutz", "antifreeze", "antigel", "anticongelant", "antigelo", "antivries", "płyn chłodnic", "przeciw zamarzaniu", "borygo",
                       "ethylenglyk", "ethylene glyc", "éthylène glyc", "etilenglic", "glikol etylenowy", "kühlerflüssig", "kühlflüssig", "kühlmittel", "coolant", "liquide de refroidissement", "liquido refrigerante", "líquido refrigerante", "líquido de arrefecimento", "koelvloeistof", "płyn do chłodnic", "scheibenfrost"],
        "nicotine": ["nikotin", "nicotin", "nikotyn", "tabak", "tobacco", "tabac", "tabaco", "tabacco", "tytoń", "zigarette", "cigar", "sigarett",
                     "papieros", "snus", "vape", "vapes", "e zigarette", "ezigarette", "e liquid", "eliquid", "iqos", "shisha", "cigaret", "papierosa", "mégot", "colilla", "mozzicon", "peuk", "niedopał", "e cigarette"],
        "permethrin": ["permethrin", "permetrin", "perméthrin", "advantix", "exspot", "vectra 3d", "effitix", "frontline tri act", "frontline triact", "flohmittel für hund", "zeckenmittel für hund",
                       "hunde spot on", "spot on vom hund", "spot on für hund", "dog flea", "flea treatment for dogs"],
        "medicine": ["tablette", "tabletten", "tablets", "blutdruckt", "antidepress", "schlafmittel", "beruhigungsmittel", "herzmittel", "betablocker", "beta blocker", "pille", "pillen",
                     "medikament", "medicament", "médicament", "medicina", "medicijn", "medication", "medicine", "medicamento", "medicinal", "farmaco", "pill", "pills", "pilule", "comprimé",
                     "pastillas", "comprimid", "compresse", "tabletk", "lekarstw", "ritalin", "adderall", "viagra", "thyrox", "insulin", "metformin", "sertralin", "antibiotik", "antibiotic", "hustensaft", "hustenblock", "nasenspray", "cough syrup", "cough medicine", "sirop pour la toux", "jarabe para la tos", "sciroppo per la tosse", "xarope para a tosse", "hoestdrank", "syrop na kaszel"],
        "gum": ["kaugummi", "chewing gum", "chewinggum", "gum", "chicle", "chicles", "gomma da masticare", "pastilha elástica", "pastilhas elásticas", "kauwgom", "guma bez cukru", "guma do żucia", "zuckerfreie bonbon"],
        "plant": ["maiglöck", "lily of the valley", "muguet", "lirio de los valles", "mughett", "lírio do vale", "lelietje van dalen", "konwali", "oleander", "oleandr", "laurier rose", "adelfa",
                  "loendro", "espirradeira", "eibe", "eiben", "yew", "taxus", "teixo", "fingerhut", "digitalis", "foxglove", "digitale", "dedalera", "dedaleira", "vingerhoed", "naparstnic",
                  "sago palm", "sagopalm", "palmfarn", "cycas", "herbstzeitlos", "autumn crocus", "colchic", "herfsttijloos", "zimowit", "engelstrompet", "brugmansia", "stechapfel", "datura",
                  "rizinus", "ricinus", "castor bean", "eisenhut", "aconit", "monkshood", "goldregen", "laburnum", "kirschlorbeer", "cherry laurel", "rhododendron", "azalee", "azalea", "narziss",
                  "osterglocke", "daffodil", "narciss", "tulpenzwiebel", "hyazinth", "hyacinth", "dieffenbach", "kalancho", "alpenveilchen", "cyclamen", "philodendr", "poisonous plant", "giftpflanz", "hopfen", "hops", "houblon", "weihnachtsstern", "poinsettia", "kartoffelkraut"],
        "cannabis": ["cannabis", "cannabi", "hasch", "haschisch", "haschkeks", "hachich", "haschich", "hachís", "hashish", "marihuana", "marijuana", "weed", "wiet", "ganja", "thc", "edible", "space cake", "canapa", "maconha", "konopi", "indyjsk"],
        "essential_oil": ["teebaum", "tea tree", "ätherisch", "essential oil", "huile essentielle", "huiles essentielles", "arbre à thé", "aceite esencial", "aceites esenciales", "árbol del té", "olio essenziale", "oli essenziali",
                          "óleo essencial", "óleos essenciais", "etherische olie", "theeboom", "tea treeolie", "olejek", "olejki", "duftöl", "eukalyptusöl"],
        "mushroom": ["pilze", "pilz", "waldpilz", "fliegenpilz", "knollenblätter", "mushroom", "toadstool", "amanit", "champignon des bois", "champignon sauvage", "champignons sauvages", "setas", "seta venenosa", "cogumelo", "funghi", "paddenstoel", "paddestoel", "grzyb", "muchomor"],
        "cleaner": ["abflussreinig", "rohrreinig", "geschirrspült", "spülmaschinentab", "spültab", "entkalker", "bleichmittel", "bleach", "chlorreinig", "eau de javel", "javel", "lejía", "candeggina", "lixívia",
                    "bleekmiddel", "wybielacz", "drain cleaner", "déboucheur", "desatascador", "ontstopper", "dishwasher", "waschmittel", "detergent", "lessive", "detersivo", "wasmiddel", "proszek do prania",
                    "reinigungsmittel", "putzmittel", "batterie", "battery", "batteries", "batteria", "batterij", "bateri"],
        "fertilizer": ["blaukorn", "dünger", "fertiliser", "fertilizer", "engrais", "abono", "fertilizante", "concime", "adubo", "kunstmest", "meststof", "nawóz", "nawoz", "kompost", "compost"],
        "mold": ["schimmel", "schimml", "mouldy", "moldy", "moisi", "mohoso", "ammuffit", "muffa", "bolorent", "beschimmeld", "spleśni", "pleśń"]
    ]

    /// Wörter, die nur in einer Sprache giftig sind und in einer anderen etwas Harmloses heißen („por“, „look“).
    private static let localKeywords: [String: [String: [String]]] = [
        "de": ["painkiller": ["ass"], "bait": ["gift"], "nicotine": ["kippe", "kippen"], "cannabis": ["joint", "joints"]],
        "en": ["mushroom": ["fungus"]],
        "pl": ["onion": ["por", "pory", "pora"], "plant": ["cis", "cisu"], "medicine": ["lek", "leki", "leków"]],
        "nl": ["onion": ["ui", "look"], "grapes": ["krent"], "bait": ["gif"], "medicine": ["pil"]],
        "es": ["mushroom": ["hongo", "hongos"], "grapes": ["pasa"], "plant": ["tejo"], "cannabis": ["porro", "porros"], "cleaner": ["pila", "pilas"], "medicine": ["pastilla"]],
        "it": ["mushroom": ["fungo"], "grapes": ["uva passa"], "painkiller": ["moment", "oki"], "plant": ["tasso"], "medicine": ["compressa"]],
        "pt": ["mushroom": ["fungo", "fungos"], "plant": ["tejo"]],
        "fr": ["mushroom": ["champignon", "champignons"], "plant": ["if"], "lily": ["lis"]]
    ]

    /// Wörter, die ein Suchwort enthalten, aber etwas anderes meinen (Traubenzucker ist Glukose, ein Gartenschlauch kein Lauch). Nur dieser Teil
    /// fällt weg: In „Traubenzuckerschokolade“ bleibt die Schokolade stehen.
    private static let exceptions = ["grapefruit", "grapeseed", "traubenkern", "zwiebelmuster", "schlauch", "archive", "traubenzucker", "druivensuiker", "blackcurrant", "redcurrant", "koffeinfrei",
                                     "schokobraun", "schokofarb", "schokoladenbraun", "wurmtablette", "hautpilz", "champignonfrei", "haschee"]
    /// Farbe und Rasse, kein Futter.
    private static let harmlessPhrases = ["chocolate lab", "chocolate brown", "chocolate labs", "chocolate labrador", "chocolate labradors", "couleur chocolat", "color chocolate", "color cioccolato", "cor chocolate", "composta di "]
    /// Liegen einen Buchstaben neben einem Alltagswort („current“, „Kompott“, „Champignon“).
    private static let exactOnly: Set<String> = ["currant", "bateri", "kompost", "compost", "champagn"]

    private static let startOnly: Set<String> = ["cacao", "cacau", "bière"]

    /// Alle Gifte aus der festen Liste, die in den Texten vorkommen, das gefährlichste zuerst.
    static func matches(in texts: [String], species: Species, language: String = AppLang.current) -> [Toxin] {
        var joined = texts.joined(separator: " ").lowercased()
        for phrase in harmlessPhrases where joined.contains(phrase) {
            // Nur als ganze Wörter: „chocolate brownie“ beginnt wie „chocolate brown“ und ist Schokolade.
            let pattern = NSRegularExpression.escapedPattern(for: phrase) + (phrase.hasSuffix(" ") ? "" : "(?!\\p{L})")
            joined = joined.replacingOccurrences(of: pattern, with: " ", options: .regularExpression)
        }
        let tokens = joined
            .components(separatedBy: CharacterSet.letters.union(.decimalDigits).inverted)
            .map { token in exceptions.reduce(token) { $0.replacingOccurrences(of: $1, with: "") } }
            .filter { !$0.isEmpty }
        let folded = tokens.map(Fold.text)
        // „E 967“ und „E-967“ stehen oft getrennt: für Suchwörter mit Leerzeichen die ganze Zeile mit einfachen Leerzeichen.
        let line = " " + tokens.joined(separator: " ") + " "
        let foldedLine = " " + folded.joined(separator: " ") + " "
        let local = localKeywords[language] ?? [:]
        return toxins.filter { toxin in
            guard toxin.species.contains(species) else { return false }
            let words = (keywords[toxin.id] ?? []) + (local[toxin.id] ?? [])
            return words.contains { word in
                if word.contains(" ") { return line.contains(" " + word) || foldedLine.contains(" " + Fold.text(word)) }
                guard word.count >= 5 else { return tokens.contains(word) }
                // „medicação“, „ausprobieren“: Kakao und Bier stehen am Wortanfang.
                if startOnly.contains(word) { return folded.contains { $0.hasPrefix(Fold.text(word)) } }
                if tokens.contains(where: { $0.contains(word) }) { return true }
                let plain = Fold.text(word)
                if folded.contains(where: { $0.contains(plain) }) { return true }
                // Tippfehler nur bei langen Wörtern, sonst träfen sich zu viele fremde.
                return plain.count >= 7 && !exactOnly.contains(plain) && folded.contains { Fold.startsClose($0, plain) }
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

    /// Dinge, die kein Futter sind (`item_type` im Rezept).
    static let neverFine: Set<String> = ["medication", "household", "plant"]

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
            // Unsicher heißt nie grün: Mittel, Haushaltsstoffe und Pflanzen nur nach Foto nie als „nichts gefunden“ zeigen.
            if level == .fine, !result.isReadable || FoodVerdict.neverFine.contains(result.itemType) { level = .unclear }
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
        // Mittel, Haushaltsstoff oder Pflanze schon gefressen und nicht einzuordnen: jetzt anrufen.
        if level == .unclear, let result, neverFine.contains(result.itemType) { urgency = .emergency }
        if level == .dangerous, urgency == nil || urgency == .watch { urgency = .today }
        return FoodVerdict(level: level, urgency: urgency, listHits: hits)
    }
}

enum FoodChecker {
    static let recipeID = "petfood"

    /// Beispiel-Antwort, nur für die automatischen Bildschirmfotos.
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
