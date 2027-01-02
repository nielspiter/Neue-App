import Foundation
import PhotoCore

/// Design-Prüfung D8 (Markenzeichen): eigene Linienzeichnungen der Lebensmittel statt fünf allgemeiner SF-Symbole.
/// Die Bilder liegen als Vektor-Vorlagen in `Resources/Assets.xcassets/Food` (erzeugt mit `food_icons.py`, 28-pt-Raster,
/// 1,5 pt Strich). Welches Bild ein Lebensmittel bekommt, entscheidet sein Name über Schlüsselwörter in allen 8 Sprachen;
/// passt keines, zeigt `FoodPicture` die Kiste der Gruppe (`GroupCrate`). Lauf 5: In der App erscheinen die
/// warmen Farbbilder (`warmAssetName`, `warm_art.py`); die Linienzeichnungen bleiben im Katalog.
enum FoodArt: String, CaseIterable {
    case egg, tomato, zucchini, pepper, potato, carrot, broccoli, greens, rice, cheese, feta, yogurt, milk
    case pasta, bread, oats, apple, lemon, onion, garlic, chicken, fish, sausage, herbs, jar

    /// Name im Asset-Katalog (`food_egg` usw.).
    var assetName: String { "food_\(rawValue)" }

    /// Lauf 5 „Küchentisch“: warme, flache Zeichnung in Farbe (`warm_egg` usw., erzeugt mit `warm_art.py`).
    var warmAssetName: String { "warm_\(rawValue)" }

    /// Freigestelltes Foto für die neue Gestaltung (`photo_egg` usw., PNG mit Transparenz). Fehlt es, zeigt `FoodPhoto` die Zeichnung.
    var photoAssetName: String { "photo_\(rawValue)" }

    /// Schlüsselwörter klein und ohne Akzente (de, en, fr, es, it, pt, nl, pl gemischt).
    /// `=` vorn: nur als ganzes Wort. Wörter unter 4 Buchstaben gelten immer nur als ganzes Wort.
    /// Mit Leerzeichen: feste Wendung („pommes de terre“), zählt vor einzelnen Wörtern.
    var keys: [String] {
        switch self {
        case .egg:
            return ["=ei", "eier", "egg", "eggs", "oeuf", "oeufs", "huevo", "=uovo", "=uova", "ovo", "=ovos", "eieren",
                    "jajko", "jajka", "=jaja", "spiegelei", "ruhrei"]
        case .tomato:
            return ["tomate", "tomat", "tomaat", "tomato", "jitomate", "pomodor", "pomidor"]
        case .zucchini:
            return ["zucchin", "courgette", "calabacin", "abobrinha", "curgete", "cukini"]
        case .pepper:
            return ["paprika", "papryka", "pepper", "poivron", "pimiento", "pimento", "pimentao", "peperon"]
        case .potato:
            return ["kartoffel", "erdapfel", "potato", "patata", "patate", "batata", "aardappel", "ziemniak",
                    "pomme de terre", "pommes de terre", "pommes frites", "frites", "=fries", "=patat"]
        case .carrot:
            return ["mohre", "mohrrube", "karotte", "carrot", "zanahoria", "carotte", "carota", "carote", "carot",
                    "wortel", "marchew", "cenoura", "ruebli"]
        case .broccoli:
            return ["brokkoli", "broccoli", "brocoli", "brocolo", "brokul"]
        case .greens:
            return ["spinat", "spinach", "espinaca", "epinard", "spinaci", "espinafre", "spinazie", "szpinak",
                    "salat", "salad", "salade", "lettuce", "lechuga", "laitue", "lattuga", "insalata", "alface", "=sla",
                    "salata", "kale", "grunkohl", "mangold", "chard", "rucola", "rukola", "arugula", "roquette", "rucula"]
        case .rice:
            return ["reis", "rice", "=riz", "arroz", "=riso", "risotto", "rijst", "=ryz", "=ryzu", "riz au lait", "arroz con leche"]
        case .cheese:
            return ["kase", "cheese", "queso", "fromage", "formaggio", "queijo", "kaas", "=ser", "=sera", "feta",
                    "mozzarella", "parmesan", "parmigiano", "gouda", "cheddar", "camembert", "=brie", "ricotta",
                    "mascarpone", "halloumi", "emmental", "pecorino", "=comte", "gruyere"]
        case .feta:
            // Entscheidet `match`: Käse in Salzlake, bei dem eines der Wörter aus `brined` steht.
            return []
        case .yogurt:
            return ["joghurt", "jogurt", "yogurt", "yoghurt", "yaourt", "yogur", "iogurte", "skyr", "quark", "kefir"]
        case .milk:
            return ["milch", "=milk", "leche", "=lait", "latte", "leite", "=melk", "mleko", "sahne", "cream", "=nata",
                    "=natas", "creme", "panna", "=room", "smietana", "buttermilk"]
        case .pasta:
            return ["nudel", "pasta", "noodle", "spaghetti", "penne", "fusilli", "farfalle", "makkaroni", "macaroni",
                    "maccheroni", "tagliatelle", "lasagne", "lasagna", "=pates", "fideo", "=massa", "macarrao",
                    "makaron", "gnocchi", "ramen", "=udon"]
        case .bread:
            return ["brot", "brotchen", "bread", "toast", "baguette", "=pan", "=pain", "=pane", "=pao", "brood",
                    "chleb", "bulka", "tortilla", "semmel", "garlic bread"]
        case .oats:
            return ["hafer", "=oat", "oats", "oatmeal", "porridge", "avena", "avoine", "aveia", "haver", "owsian",
                    "musli", "muesli", "granola"]
        case .apple:
            return ["apfel", "apple", "manzana", "=pomme", "=pommes", "=mela", "=mele", "appel", "jablk", "=maca",
                    "=macas"]
        case .lemon:
            return ["zitrone", "limette", "lemon", "=lime", "=limes", "limon", "citron", "limone", "limao", "citroen",
                    "cytryn", "orange", "naranja", "arancia", "laranja", "sinaasappel", "appelsien", "pomarancz",
                    "mandarin", "clementin", "apfelsin"]
        case .onion:
            return ["zwiebel", "onion", "cebolla", "oignon", "cipolla", "cipolle", "cebola", "=ui", "=uien", "cebul", "schalotte",
                    "shallot", "echalote", "scalogn"]
        case .garlic:
            return ["knoblauch", "garlic", "=ajo", "=ail", "aglio", "=alho", "knoflook", "czosnek"]
        case .chicken:
            return ["hahnchen", "huhnchen", "=huhn", "hendl", "poulet", "chicken", "pollo", "frango", "=kip",
                    "kurczak", "pute", "truthahn", "turkey", "=pavo", "dinde", "tacchino", "=peru", "=indyk"]
        case .fish:
            return ["fisch", "=fish", "pescado", "=pez", "poisson", "pesce", "peixe", "=vis", "ryba", "lachs",
                    "salmon", "saumon", "salmone", "salmao", "=zalm", "losos", "tuna", "=atun", "=thon", "tonno",
                    "=atum", "tonijn", "tunczyk", "kabeljau", "=cod", "forelle", "trout", "hering", "makrele"]
        case .sausage:
            return ["wurst", "sausage", "salchicha", "saucisse", "salsiccia", "salsicha", "=worst", "kielbas",
                    "speck", "bacon", "schinken", "=ham", "jamon", "jambon", "prosciutto", "presunto", "chorizo",
                    "salami", "pepperoni", "honey ham", "wiener", "frankfurter"]
        case .herbs:
            return ["krauter", "petersilie", "basil", "schnittlauch", "=dill", "koriander", "minze", "thymian",
                    "rosmarin", "salbei", "oregano", "=herb", "=herbs", "parsley", "chives", "cilantro", "coriander",
                    "=mint", "thyme", "rosemary", "perejil", "albahaca", "=menta", "herbes", "persil", "ciboulette",
                    "aneth", "menthe", "=thym", "romarin", "=erbe", "prezzemolo", "ervas", "manjericao", "coentro",
                    "hortela", "kruiden", "peterselie", "bieslook", "=munt", "ziola", "pietruszk", "bazyli",
                    "koperek", "mieta", "peppermint", "pfefferminz", "zitronenmelisse", "melisse"]
        case .jar:
            return ["=glas", "=jar", "tarro", "bocal", "barattolo", "frasco", "=pot", "sloik", "pesto", "marmelade",
                    "konfiture", "=jam", "mermelada", "confiture", "marmellata", "honig", "honey", "=miel", "miele",
                    "=mel", "honing", "=miod", "senf", "mustard", "mostaza", "moutarde", "senape", "mostarda",
                    "mosterd", "musztard", "sauce", "sosse", "=salsa", "=sugo", "mayonnaise", "=mayo", "ketchup", "tomatenmark", "tomato paste",
                    "passata", "doce de leite", "apfelmus", "appelmoes"]
        }
    }

    /// Bild zu einem Namen, oder `nil`, wenn keines passt. Bei mehreren Treffern gewinnt die feste Wendung, dann das
    /// ganze Wort, dann das Wortende (im Deutschen und Niederländischen der Kern: „Kochschinken“ ist Schinken),
    /// dann der Wortanfang; bei Gleichstand das längere Schlüsselwort.
    static func match(_ name: String, language: String = AppLanguage.current) -> FoodArt? {
        let text = normalized(name)
        let all: [String] = text.split(separator: " ").map { String($0) }
        // Ein Wort, das in dieser Sprache etwas anderes heißt (pt „salsa“ ist Petersilie, es „salsa“ eine Soße).
        if let local = languageWords[language] {
            for word in all { if let art = local[word] { return art } }
        }
        if isOtherFood(text, words: all) { return nil }
        // Andere Früchte, die nur so aussehen: „Granatapfel“, „pineapple“ sind keine Äpfel.
        let words: [String] = all.filter { word in !otherFruits.contains { word.hasPrefix($0) } }
        guard !words.isEmpty else { return nil }
        var best: FoodArt?
        var bestScore = 0
        var bestLength = 0
        for art in FoodArt.allCases {
            for key in art.keys {
                let value = score(key, words: words, text: text)
                guard value > 0 else { continue }
                let length = key.count
                if value > bestScore || (value == bestScore && length > bestLength) {
                    best = art
                    bestScore = value
                    bestLength = length
                }
            }
        }
        if best == .cheese && words.contains(where: { word in brined.contains { word.hasPrefix($0) } }) { return .feta }
        return best
    }

    /// Weißer Käse aus der Salzlake, in jeder der 8 Sprachen („Feta-Käse“, „queso feta“, „ser feta“): kein gelber Lochkäse.
    static let brined: [String] = ["feta", "hirtenkase", "schafskase"]

    /// Ist es etwas anderes als sein Schlüsselwort („Salatgurke“ ist kein Salat, „Käsekuchen“ kein Käse)? Dann lieber die Kiste
    /// der Gruppe als ein falsches Bild.
    static func isOtherFood(_ text: String, words: [String]) -> Bool {
        let padded: String = " " + text + " "
        for entry in otherFoods {
            if entry.contains(" ") {
                if padded.contains(" " + entry + " ") { return true }
                continue
            }
            let wholeOnly: Bool = entry.hasPrefix("=")
            let stem: String = wholeOnly ? String(entry.dropFirst()) : entry
            for word in words {
                if word == stem { return true }
                if wholeOnly { continue }
                guard let range = word.range(of: stem, options: .backwards) else { continue }
                if word.distance(from: range.upperBound, to: word.endIndex) <= 2 { return true }
            }
        }
        return false
    }

    /// Wörter, die den Kern des Namens ändern: als Ende eines Wortes (bis 2 Buchstaben Mehrzahl), mit `=` nur ganz, mit
    /// Leerzeichen als feste Wendung. Klein und ohne Akzente, 8 Sprachen.
    static let otherFoods: [String] = [
        // Gemüse und Obst, das ein anderes im Namen trägt
        "gurke", "melon", "honeydew", "zitronengras", "lemongrass", "lemon grass", "butternut",
        // Gebäck, Süßes, Teig
        "kuchen", "torte", "=tarte", "taart", "cake", "=pie", "blatterteig", "schokolade", "chocolate", "chocolat", "cioccolato",
        "czekolada", "gingerbread", "shortbread", "pain d epices", "crackers", "ice cream", "creme glacee", "panna cotta",
        "waffel", "rice cakes", "custard",
        // Getränke
        "saft", "juice", "=jus", "sinaasappelsap", "appelsap", "=succo", "=zumo", "=sumo", "=suco", "=sok", "lemonade",
        "limonade", "limonada", "limonata", "limonad", "eistee", "minztee", "krautertee", "=tea",
        // Essig, Mehl, Gewürz, Brotaufstrich
        "essig", "vinegar", "vinaigre", "azijn", "vinagre", "=aceto", "=ocet", "mehl", "=flour", "pulver", "=powder",
        "black pepper", "white pepper", "ground pepper", "peppercorn", "pindakaas", "krauterbutter", "dressing",
        // Suppen, Brühen, gemischte Salate, Fertiges
        "suppe", "=soup", "=soupe", "=soep", "=zuppa", "=zupa", "=sopa", "bruhe", "=broth", "=stock", "bouillon",
        "kartoffelsalat", "nudelsalat", "reissalat", "eiersalat", "fleischsalat", "wurstsalat", "potato salad", "pasta salad",
        "egg salad", "rice salad", "egg rolls", "chips", "crisps", "schnitzel",
        // Klingt nur ähnlich
        "=boeuf", "=breaded", "alho frances"
    ]

    /// Wortanfänge anderer Früchte, die ein Schlüsselwort enthalten (Granatapfel, Ananas auf Englisch). Bekommen den Korb.
    static let otherFruits: [String] = ["granatapfel", "granaatappel", "pineapple"]

    /// Ganze Wörter, die nur in einer Sprache ein bestimmtes Bild bekommen.
    static let languageWords: [String: [String: FoodArt]] = ["pt": ["salsa": .herbs]]

    /// Klein, ohne Akzente, Satzzeichen und Bindestriche als Leerzeichen („Flocons d'avoine“ → „flocons d avoine“).
    static func normalized(_ text: String) -> String {
        var lower = text.lowercased()
        let special: [(String, String)] = [("ß", "ss"), ("ł", "l"), ("ø", "o"), ("æ", "ae"), ("œ", "oe")]
        for (from, to) in special {
            lower = lower.replacingOccurrences(of: from, with: to)
        }
        let folded = lower.folding(options: [.diacriticInsensitive], locale: Locale(identifier: "en_US_POSIX"))
        let chars: [Character] = folded.unicodeScalars.map { scalar -> Character in
            CharacterSet.letters.contains(scalar) ? Character(scalar) : " "
        }
        let parts: [Substring] = String(chars).split(separator: " ")
        return parts.joined(separator: " ")
    }

    /// 5 feste Wendung, 4 ganzes Wort (auch mit Mehrzahl bis 2 Buchstaben), 3 Wortende, 2 Wortanfang, 1 im Wort.
    private static func score(_ key: String, words: [String], text: String) -> Int {
        if key.contains(" ") {
            return " \(text) ".contains(" \(key) ") ? 5 : 0
        }
        let wholeOnly = key.hasPrefix("=") || key.count < 4
        let stem = key.hasPrefix("=") ? String(key.dropFirst()) : key
        var best = 0
        for word in words {
            if word == stem { return 4 }
            if wholeOnly { continue }
            if word.hasPrefix(stem) && word.count - stem.count <= 2 { best = max(best, 4); continue }
            if let range = word.range(of: stem, options: .backwards) {
                let rest = word.distance(from: range.upperBound, to: word.endIndex)
                if rest <= 2 && range.lowerBound != word.startIndex {
                    best = max(best, 3)
                } else if range.lowerBound == word.startIndex || word.hasPrefix(stem) {
                    best = max(best, 2)
                } else if stem.count >= 5 {
                    best = max(best, 1)
                }
            }
        }
        return best
    }
}
