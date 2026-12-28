import Foundation

/// Gang im Supermarkt. Zuordnung über Stichwörter im Namen (mehrsprachig, häufigste Zutaten);
/// was nicht passt, steht unter „Sonstiges“ und kann von Hand verschoben werden.
enum Aisle: String, CaseIterable, Codable, Sendable, Identifiable {
    case produce, dairy, meat, bakery, pantry, spices, frozen, drinks, other

    var id: String { rawValue }
    var title: String { T("aisle.\(rawValue)") }
    var symbol: String {
        switch self {
        case .produce: return "carrot"
        case .dairy: return "refrigerator"
        case .meat: return "fish"
        case .bakery: return "birthday.cake"
        case .pantry: return "takeoutbag.and.cup.and.straw"
        case .spices: return "leaf"
        case .frozen: return "snowflake"
        case .drinks: return "waterbottle"
        case .other: return "basket"
        }
    }

    /// Reihenfolge der Gänge (eigene Reihenfolge im Profil, sonst Standard).
    static var ordered: [Aisle] {
        let saved = UserDefaults.standard.string(forKey: "aisle.order")?.split(separator: ",").compactMap { Aisle(rawValue: String($0)) } ?? []
        let rest = allCases.filter { !saved.contains($0) }
        return saved + rest
    }

    static func saveOrder(_ list: [Aisle]) {
        UserDefaults.standard.set(list.map(\.rawValue).joined(separator: ","), forKey: "aisle.order")
    }

    /// Reihenfolge der Prüfung: spezifischere Gänge zuerst (z. B. „Tomaten aus der Dose“ → Vorrat, nicht Gemüse).
    private static let checkOrder: [Aisle] = [.frozen, .pantry, .spices, .dairy, .meat, .bakery, .drinks, .produce]

    static let keywords: [Aisle: [String]] = [
        .frozen: ["tiefkühl", "tk-", "gefroren", "frozen", "surgelé", "congelad", "surgelat", "diepvries", "mrożon", "congelad"],
        .pantry: ["dose", "konserv", "aus der dose", "canned", "tinned", "passata", "mehl", "flour", "farine", "harina", "farina", "bloem", "mąka",
                  "zucker", "sugar", "sucre", "azúcar", "zucchero", "suiker", "cukier", "açúcar", "reis", "rice", "riz", "arroz", "riso", "rijst", "ryż",
                  "olivenöl", "rapsöl", "sonnenblumenöl", "sesamöl", "kokosöl", "speiseöl", "pflanzenöl",
                  "nudel", "pasta", "spaghetti", "penne", "fusilli", "linguine", "lasagne", "makaron", "öl", "oil", "huile", "aceite", "olio", "olie",
                  "olej", "azeite", "essig", "vinegar", "vinaigre", "vinagre", "aceto", "azijn", "ocet", "brühe", "stock", "broth", "bouillon", "caldo",
                  "brodo", "linsen", "lentil", "lentille", "lenteja", "lenticchi", "kichererbs", "chickpea", "pois chiche", "garbanzo", "ceci",
                  "bohnen aus", "haferflocken", "oats", "flocons", "avena", "honig", "honey", "miel ", "miele", "senf", "mustard", "moutarde",
                  "ketchup", "sojasoße", "sojasauce", "soy sauce", "tomatenmark", "tomato paste", "backpulver", "baking powder", "natron",
                  "baking soda", "hefe", "yeast", "levure", "levadura", "lievito", "vanill", "kakao", "cocoa", "schokolade", "chocolate", "chocolat",
                  "nüsse", "nuss", "nuts", "noix", "nueces", "noci", "mandel", "almond", "amande", "almendra", "mandorl", "rosinen", "raisin",
                  "kokosmilch", "coconut milk", "lait de coco", "couscous", "bulgur", "quinoa", "polenta", "paniermehl", "breadcrumbs", "stärke", "starch",
                  // Aus der Dose, in allen Sprachen
                  "en conserv", "en lata", "em lata", "in scatola", "pelati", "uit blik", "in blik", "z puszki", "w puszce", "puszk",
                  // Gebeugte und fehlende Formen
                  "espagueti", "esparguete", "farinha", "fermento", "bakpoeder", "mąki", "mąkę", "cukru", "ryżu", "ryżow", "bulion", "oliwa",
                  "oliwy", "oliwę", "proszek do pieczenia", "proszku do pieczenia"],
        .spices: ["salz", "salt", "sel", "sal", "sale", "zout", "sól", "pfeffer", "pepper", "poivre", "pimienta", "pepe", "peper", "pieprz",
                  "paprikapulver", "paprika edelsüß", "paprika rosenscharf", "smoked paprika", "kreuzkümmel", "cumin", "comino", "cumino", "komijn",
                  "zimt", "cinnamon", "cannelle", "canela", "cannella", "kaneel", "cynamon", "curry", "kurkuma", "turmeric", "curcuma", "oregano",
                  "thymian getrocknet", "chiliflocken", "chili flakes", "muskat", "nutmeg", "muscade", "nuez moscada", "noce moscata", "lorbeer",
                  "bay leaf", "laurier", "gewürz", "spice", "épice", "especia", "spezi", "kruid", "przypraw", "garam masala", "ras el hanout",
                  "origan", "orégan", "orégão", "cominho", "kumin", "kmin", "pimentón", "colorau", "paprikapoeder", "papryka w proszku",
                  "papryki w proszku", "pimenta", " soli "],
        .dairy: ["milch", "milk", "lait", "leche", "latte", "melk", "mleko", "leite", "butter", "beurre", "mantequilla", "burro", "boter",
                 "masło", "manteiga", "sahne", "cream", "crème", " nata ", "panna", "slagroom", "kookroom", "śmietan", "natas", "joghurt", "jogurt", "yogurt", "yaourt",
                 "yogur", "yoghurt", "iogurte", "quark", "käse", "cheese", "fromage", "queso", "formaggio", "kaas", "ser ", "queijo", "feta", "mozzarella",
                 "parmesan", "parmigiano", "gouda", "ricotta", "mascarpone", "frischkäse", "cream cheese", "schmand", "crème fraîche", "creme fraiche",
                 "ei", "eier", "eigelb", "eiweiß", "egg", "œuf", "oeuf", "huevo", "uovo", "uova", "jaja", "jajk", "ovo", "tofu", "hummus", "skyr", "halloumi", "burrata",
                 "eggs", "œufs", "oeufs", "ovos", "jajek", "masła", "mleka", "parmez", "parmesão", "sera "],
        .meat: ["fleisch", "meat", "viande", "carne", "vlees", "mięs", "hähnchen", "huhn", "chicken", "poulet", "pollo", "kip", "kurczak", "frango",
                "rind", "beef", "bœuf", "boeuf", "ternera", "manzo", "rundvlees", "wołow", "schwein", "pork", "porc", "cerdo", "maiale", "varkens",
                "wieprz", "porco", "hack", "mince", "ground beef", "haché", "picada", "macinato", "gehakt", "mielon", "speck", "bacon", "lardons",
                "panceta", "pancetta", "schinken", "ham", "jambon", "jamón", "prosciutto", "wurst", "sausage", "saucisse", "salchicha", "salsiccia",
                "chorizo", "salami", "lamm", "lamb", "agneau", "cordero", "agnello", "pute", "turkey", "dinde", "pavo", "tacchino", "fisch", "fish",
                "poisson", "pescado", "pesce", "vis ", "ryba", "peixe", "lachs", "salmon", "saumon", "salmón", "salmone", "zalm", "łosoś", "salmão",
                "thunfisch", "tuna", "thon", "atún", "tonno", "tonijn", "tuńczyk", "atum", "garnele", "shrimp", "prawn", "crevette", "gamba", "gamber",
                "garnaal", "krewet", "camarão", "kabeljau", "cod", "cabillaud", "bacalao", "merluzzo", "dorsz", "bacalhau"],
        .bakery: ["brot", "bread", "pain", "pan ", "pane", "brood", "chleb", "pão", "brötchen", "roll", "baguette", "toast", "tortilla", "wrap",
                  "fladenbrot", "pita", "naan", "croissant", "blätterteig", "puff pastry", "pâte feuilletée", "hojaldre", "pasta sfoglia", "bladerdeeg",
                  "pizzateig", "pizza dough", "brioche", "bagel", "ciabatta", "focaccia"],
        .drinks: ["wein", "wine", "vin", "vino", "wijn", "wino ", "wina ", "vinho", "bier", "beer", "bière", "cerveza", "birra", "piwo", "cerveja", "saft",
                  "juice", "jus", "zumo", "succo", "sap", "sok", "sumo", "wasser", "water", "eau", "agua", "acqua", "woda", "água", "kaffee", "coffee",
                  "café", "caffè", "koffie", "kawa", "tee", "tea", "thé", "té", "herbata", "chá"],
        .produce: ["zitrone", "lemon", "citron", "limón", "limone", "citroen", "cytryn", "limão", "limette", "lime", "orange", "naranja", "arancia",
                   "sinaasappel", "pomarańcz", "laranja", "apfel", "äpfel", "apple", "pomme", "manzana", "mela", " mele ", "appel", "jabłk", "maçã", "banane",
                   "banana", "birne", "pear", "poire", "pera", "peer", "gruszk", "beere", "berry", "baie", "fresa", "erdbeer", "strawberr", "fraise",
                   "fragol", "aardbei", "truskaw", "morango", "tomate", "tomato", "pomodor", "tomaat", "pomidor", "zwiebel", "onion", "oignon", "cebolla",
                   "cipoll", "ui ", "uien", "cebul", "cebola", "knoblauch", "garlic", "ail", "ajo", "aglio", "knoflook", "czosnek", "czosnku", "alho", "paprika",
                   "bell pepper", "poivron", "pimiento", "peperon", "papryk", "pimento", "karotte", "möhre", "mohrrübe", "carrot", "carotte", "zanahoria",
                   "carota", "wortel", "marchew", "cenoura", "kartoffel", "potato", "pomme de terre", "patata", "aardappel", "ziemniak", "batata",
                   "süßkartoffel", "sweet potato", "zucchini", "courgette", "calabacín", "zucchina", "cukini", "curgete", "aubergine", "eggplant",
                   "berenjena", "melanzan", "bakłażan", "beringela", "gurke", "cucumber", "concombre", "pepino", "cetriolo", "komkommer", "ogórek",
                   "salat", "lettuce", "salade", "lechuga", "lattuga", "sla", "sałat", "alface", "spinat", "spinach", "épinard", "espinaca", "spinaci",
                   "spinazie", "szpinak", "espinafre", "brokkoli", "broccoli", "brócoli", "brokuł", "brócolos", "blumenkohl", "cauliflower", "chou-fleur",
                   "coliflor", "cavolfiore", "bloemkool", "kalafior", "couve-flor", "kohl", "cabbage", "chou", "col ", "cavolo", "kool", "kapust", "couve",
                   "pilz", "champignon", "mushroom", "seta", "fungh", "paddenstoel", "grzyb", "cogumelo", "lauch", "leek", "poireau", "puerro", "porro",
                   "prei", "por ", "alho-francês", "sellerie", "celery", "céleri", "apio", "sedano", "selderij", "seler", "aipo", "kürbis", "pumpkin",
                   "squash", "potiron", "calabaza", "zucca", "pompoen", "dynia", "abóbora", "avocado", "aguacate", "awokado", "abacate", "ingwer",
                   "ginger", "gingembre", "jengibre", "zenzero", "gember", "imbir", "gengibre", "chili", "chilli", "piment", "guindilla", "peperoncino",
                   "petersilie", "parsley", "persil", "perejil", "prezzemolo", "peterselie", "pietruszk", "salsa", "basilikum", "basil", "basilic",
                   "albahaca", "basilico", "bazylia", "manjericão", "koriander", "cilantro", "coriander", "coriandre", "coentro", "schnittlauch",
                   "chives", "ciboulette", "cebollino", "erba cipollina", "bieslook", "szczypior", "minze", "mint", "menthe", "menta", "munt", "mięta",
                   "rosmarin", "rosemary", "romarin", "romero", "rosmarino", "rozemarijn", "rozmaryn", "alecrim", "thymian", "thyme", "thym", "tomillo",
                   "timo", "tijm", "tymianek", "tomilho", "dill", "aneth", "eneldo", "aneto", "dille", "koperek", "endro", "frühlingszwiebel",
                   "spring onion", "scallion", "green onion", "mais", "corn", "maïs", "maíz", "erbsen", "peas", "petits pois", "guisantes", "piselli",
                   "erwten", "groszek", "ervilhas", "bohnen", "beans", "haricot", "judía", "fagiol", "bonen", "fasol", "feijão", "rucola", "rocket",
                   "arugula", "roquette", "rúcula", "radieschen", "radish", "radis", "rábano", "ravanell", "radijs", "rzodkiew", "rabanete", "mango",
                   "ananas", "pineapple", "piña", "trauben", "grapes", "raisin frais", "uva", "druif", "winogr", "pfirsich", "peach", "pêche", "melocotón",
                   "pesca", "perzik", "brzoskw", "pêssego", "kiwi", "rote bete", "beetroot", "betterave", "remolacha", "barbabietol", "rode biet", "burak",
                   "beterraba", "fenchel", "fennel", "fenouil", "hinojo", "finocchio", "venkel", "koper włoski", "funcho", "schalotte", "shallot",
                   "échalote", "chalota", "scalogn", "sjalot", "szalotk", "chalota"]
    ]

    static let overridesKey = "aisle.overrides"

    /// Zutat von Hand einem Gang zuordnen; gilt ab jetzt für alle Listen.
    static func assign(_ name: String, to aisle: Aisle, defaults: UserDefaults = .standard) {
        let key = IngredientParser.key(for: name)
        guard !key.isEmpty else { return }
        var all = defaults.dictionary(forKey: overridesKey) as? [String: String] ?? [:]
        all[key] = aisle.rawValue
        defaults.set(all, forKey: overridesKey)
    }

    static func classify(_ name: String, defaults: UserDefaults = .standard) -> Aisle {
        if let chosen = own(name, defaults: defaults) { return chosen }
        // „Kartoffeln, mehligkochend“ und „floury potatoes“ sind kein Mehl.
        let name = mealyWords.reduce(name.lowercased()) { $0.replacingOccurrences(of: $1, with: "") }
        let whole = " " + name + " "
        // „cebolla, picada fina“ ist die Zwiebel und kein Hackfleisch: Was nach dem Komma steht, zählt nur, wenn es sagt, dass die
        // Zutat aus Dose oder Tiefkühlfach kommt, oder wenn davor nichts Bekanntes steht.
        let beforeComma: String = name.components(separatedBy: ",").first ?? ""
        let head = " " + beforeComma.trimmingCharacters(in: .whitespaces) + " "
        for aisle in [Aisle.frozen, .pantry] where fits(whole, aisle) { return aisle }
        if freshPeppers.contains(where: { head.contains($0) }) { return .produce }
        for text in [head, whole] {
            if let aisle = checkOrder.first(where: { fits(text, $0) }) { return aisle }
        }
        return .other
    }

    private static let mealyWords = ["mehligkochend", "mehlig", "floury", "farineuses", "farineuse", "farinhentas", "harinosas"]

    /// Mit Einheit: „1 TL Paprika“ ist das Pulver aus dem Gewürzregal, „1 rote Paprika“ das Gemüse.
    static func classify(_ line: IngredientLine) -> Aisle {
        let found = classify(line.name)
        // Dose und Glas stehen im Vorratsregal, nicht beim frischen Gemüse oder Fisch.
        if line.unit == .can || line.unit == .jar, [.produce, .meat, .other].contains(found), own(line.name) == nil { return .pantry }
        guard found == .produce, let unit = line.unit, [.tsp, .tbsp, .pinch].contains(unit) else { return found }
        let name = line.name.lowercased()
        return groundPeppers.contains(where: { name.contains($0) }) && own(line.name) == nil ? .spices : found
    }

    /// Das Gemüse, obwohl „pepper“ und „pepe“ sonst Pfeffer heißen.
    private static let freshPeppers = ["bell pepper", "red pepper", "green pepper", "yellow pepper", "sweet pepper", "peperon"]
    /// Als Pulver ein Gewürz, sonst Gemüse.
    private static let groundPeppers = ["paprika", "papryk", "chili", "chilli", "peperoncin"]

    /// Von Hand gewählter Gang.
    private static func own(_ name: String, defaults: UserDefaults = .standard) -> Aisle? {
        guard let all = defaults.dictionary(forKey: overridesKey) as? [String: String], !all.isEmpty else { return nil }
        // Ältere Zuordnungen sind ohne Zusatz gemerkt („Mehl, glutenfrei“ unter „mehl“): Sie gelten weiter.
        return (all[IngredientParser.key(for: name)] ?? all[IngredientParser.baseKey(for: name)]).flatMap { Aisle(rawValue: $0) }
    }

    private static func fits(_ text: String, _ aisle: Aisle) -> Bool {
        guard let words = keywords[aisle] else { return false }
        return words.contains { matches(text, $0) }
    }

    /// Kurze Stichwörter (≤ 3 Zeichen, z. B. „ei“, „sel“) nur als ganzes Wort, längere als Wortteil.
    private static func matches(_ text: String, _ word: String) -> Bool {
        let w = word.trimmingCharacters(in: .whitespaces)
        if w.count <= 3 {
            let separators = CharacterSet.alphanumerics.inverted
            return text.components(separatedBy: separators).contains(w)
        }
        return text.contains(word)
    }
}
