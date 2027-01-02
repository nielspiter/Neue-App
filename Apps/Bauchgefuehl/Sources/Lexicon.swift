import Foundation

/// Geprüfte Tabelle auf dem Gerät: Lebensmittel mit Einstufung, Grund, Entscheidungsfrage und Quelle.
/// Sie dient zum Nachschlagen (ohne Foto, ohne Internet) und als Grund-Einstufung für erkannte Zutaten.
/// Texte unter `lex.<id>`, `lex.<id>.d` und, falls es eine Frage gibt, `lexq.<id>`.
struct LexiconEntry: Identifiable, Hashable {
    let id: String
    let verdict: Verdict
    let category: Category
    /// Suchwörter (klein geschrieben). Kurze Wörter zählen nur als ganzes Wort, lange auch als Wortteil.
    let keywords: [String]
    /// Bei Gelb: Antwort "ja" bzw. "nein" auf die Frage `lexq.<id>` ergibt diese Stufe. `nil` = keine Frage.
    let ifYes: Verdict?
    let ifNo: Verdict?
    let source: Source

    enum Category: String, CaseIterable, Identifiable {
        case dairy, meat, fish, eggs, drinks, plants
        var id: String { rawValue }

    }

    /// Quelle mit Stand. Texte unter `source.<rawValue>`.
    enum Source: String, CaseIterable {
        /// Netzwerk Gesund ins Leben (BZfE): Handlungsempfehlungen Ernährung in der Schwangerschaft, Stand 2018.
        case gil
        /// EFSA: Gutachten zur Sicherheit von Koffein, 2015 (höchstens 200 mg am Tag in der Schwangerschaft).
        case efsa
        /// BfR: Fragen und Antworten zu Cumarin in Zimt und anderen Lebensmitteln.
        case bfr
        /// Verbraucherzentrale: Fencheltee (Stand 14. Dezember 2026).
        case vz
        /// gesund.bund.de, Bundesministerium für Gesundheit: Ernährung in der Schwangerschaft.
        case bund
        /// Bundeszentrum für Ernährung und BfR: Listeriose und Toxoplasmose in der Schwangerschaft (Dezember 2026).
        case bzfe
        /// Santé publique France: Listerien-Ausbruch durch veganen Käse 2022.
        case spf
    }

    init(_ id: String, _ verdict: Verdict, _ category: Category, _ keywords: [String],
         yes: Verdict? = nil, no: Verdict? = nil, source: Source = .gil) {
        self.id = id
        self.verdict = verdict
        self.category = category
        self.keywords = keywords + (LexiconWords.extra[id] ?? [])
        self.ifYes = yes
        self.ifNo = no
        self.source = source
    }

    var name: String { T("lex.\(id)") }
    var detail: String { T("lex.\(id).d") }
    var question: String? { ifYes == nil ? nil : T("lexq.\(id)") }
    var sourceText: String { T("source.\(source.rawValue)") }
    /// Ohne den Vermerk, bis wann die Tabelle neu geprüft wird; der steht bei den ganzen Quellen.
    var sourceShort: String { Self.short(sourceText) }

    static func short(_ text: String) -> String {
        for note in [T("source.review"), T("source.review.alt")] {
            guard let range = text.range(of: note, options: .backwards) else { continue }
            return String(text[..<range.lowerBound])
        }
        return text
    }
}

enum Lexicon {
    /// Bis dahin muss die Tabelle mit den Quellen neu abgeglichen sein (Messlatte 3.0, Tabellen mit Ablaufdatum).
    static let reviewBy: Date = DateComponents(calendar: Calendar(identifier: .gregorian), year: 2027, month: 12, day: 31).date ?? .distantFuture
    static func isExpired(now: Date = .now) -> Bool { now > reviewBy }

    static let entries: [LexiconEntry] = [
        // Milch und Käse
        LexiconEntry("rawmilk", .avoid, .dairy, ["rohmilch", "vorzugsmilch", "raw milk", "nicht pasteurisiert", "unpasteurised", "unpasteurized"]),
        LexiconEntry("rawmilkcheese", .avoid, .dairy, ["rohmilchkäse", "raw-milk cheese", "raw milk cheese", "au lait cru"]),
        LexiconEntry("softcheese", .caution, .dairy, ["obatzda", "obazda", "spundekäs", "brie", "camembert", "weichkäse", "soft cheese"], yes: .ok, no: .avoid),
        // Käse mit klebriger Rinde und Sauermilchkäse: auch aus pasteurisierter Milch nicht zu empfehlen (BZfE, BfR).
        LexiconEntry("rindcheese", .avoid, .dairy, ["vacherin", "mont d'or", "harzer", "handkäse", "mainzer käse", "korbkäse", "stangenkäse", "sauermilchkäse", "olmützer", "quargel", "limburger", "romadur",
                                                    "esrom", "munster", "münster", "münsterkäse", "tilsiter", "tilsit", "rotschmier", "gelbschmier", "weinkäse", "bierkäse",
                                                    "smear-ripened", "washed-rind", "washed rind"], source: .bzfe),
        LexiconEntry("bluecheese", .caution, .dairy, ["cambozola", "stilton", "bavaria blu", "danablu", "gorgonzola", "roquefort", "blauschimmel", "blue cheese"], yes: .ok, no: .avoid),
        LexiconEntry("hardcheese", .ok, .dairy, ["gouda", "emmentaler", "parmesan", "bergkäse", "cheddar", "hartkäse"]),
        LexiconEntry("mozzarella", .ok, .dairy, ["mozzarella", "frischkäse", "quark", "cream cheese", "ricotta"]),
        LexiconEntry("feta", .caution, .dairy, ["feta", "schafskäse", "hirtenkäse"], yes: .ok, no: .avoid),
        // Käse ohne Sorte: die eine Frage, die entscheidet.
        LexiconEntry("cheese", .caution, .dairy, ["käse", "cheese"], yes: .ok, no: .avoid),
        // Veganer Käse aus rohem Nuss-Ansatz: Listerien-Ausbruch 2022 in Frankreich (NEJM, siehe QUELLEN.md).
        LexiconEntry("vegancheese", .caution, .dairy, ["veganer käse", "vegan cheese", "cashewkäse", "mandelkäse", "cashew cheese"], yes: .ok, no: .caution, source: .spf),
        LexiconEntry("yogurt", .ok, .dairy, ["joghurt", "yogurt", "yoghurt"]),
        LexiconEntry("softice", .caution, .dairy, ["softeis", "soft serve"], yes: .ok, no: .caution),
        // Fleisch und Wurst
        LexiconEntry("mett", .avoid, .meat, ["mett", "tatar", "tartare", "carpaccio", "hackepeter", "rindertatar", "mettbrötchen", "mettigel", "rohes fleisch", "raw meat", "kibbeh nayyeh", "kibbeh nayeh", "yukhoe", "yukke", "kitfo", "beef tataki"]),
        LexiconEntry("salami", .caution, .meat, ["pfefferbeißer", "pfefferbeisser", "trockenfleisch", "dörrfleisch", "beef jerky", "jerky", "biltong", "salami", "teewurst", "rohwurst", "chorizo", "pepperoni", "mettwurst", "landjäger", "cabanossi", "kaminwurz", "cervelatwurst", "ahle wurst", "dry sausage"], yes: .ok, no: .avoid),
        LexiconEntry("rawham", .avoid, .meat, ["coppa", "lardo", "katenschinken", "knochenschinken", "landschinken", "parmaschinken", "serrano", "prosciutto", "rohschinken", "schwarzwälder schinken", "cured ham",
                                               "räucherschinken", "nussschinken", "lachsschinken", "südtiroler speck", "bündnerfleisch", "bresaola", "coppa stagionata", "dry-cured", "parma ham"]),
        LexiconEntry("ham", .caution, .meat, ["schinken", "schinkenwürfel", "ham"], yes: .ok, no: .avoid),
        LexiconEntry("cookedham", .ok, .meat, ["kochschinken", "putenbrust", "cooked ham"]),
        LexiconEntry("steakrare", .avoid, .meat, ["medium rare", "blutig", "rosa gebraten", "rare steak"]),
        // Fleisch ohne Angabe der Garstufe: die eine Frage, die entscheidet.
        LexiconEntry("meat", .caution, .meat, ["kasseler", "sauerbraten", "rouladen", "tafelspitz", "hacksoße", "hackfleischsoße", "maultaschen", "maultasche", "wild geschmort", "wildbraten", "wildgulasch", "rehrücken", "lamm", "rinds", "schwein", "kalb", "ente", "entenbrust", "gans", "gänsebraten", "kaninchen", "duck", "rabbit", "hackfleisch", "gehacktes", "rinderhackfleisch", "schweinehackfleisch", "rinderhack", "hacksteak", "rindfleisch", "schweinefleisch", "lammfleisch", "kalbfleisch", "wildfleisch", "steak", "rumpsteak", "rindersteak",
                                               "rinderfilet", "schweinefilet", "schweinebraten", "rinderbraten", "roastbeef", "schnitzel", "kotelett", "hackbällchen", "hackfleischbällchen", "fleischbällchen", "frikadelle", "buletten", "bulette", "meatballs", "meatball", "hamburger", "cheeseburger", "beefburger", "patty", "burger patty", "beef", "pork", "lamb", "veal", "venison",
                                               "minced meat", "ground beef", "ground meat"], yes: .ok, no: .avoid),
        LexiconEntry("steakdone", .ok, .meat, ["durchgebraten", "well done"]),
        LexiconEntry("liver", .avoid, .meat, ["leber", "liver", "leberwurst", "leberpastete", "pâté", "kalbsleber", "rinderleber", "schweineleber", "hühnerleber", "hähnchenleber",
                                             "geflügelleber", "gänseleber", "putenleber", "lammleber", "leberknödel", "leberspätzle", "leberspieß", "leberklöße", "liverwurst", "haggis"]),
        LexiconEntry("doener", .caution, .meat, ["döner", "doener", "gyros", "kebab"], yes: .ok, no: .avoid),
        // Fisch
        LexiconEntry("sushiraw", .avoid, .fish, ["sashimi", "roher fisch", "raw fish", "ceviche", "poke mit lachs", "lachstatar", "thunfischtatar", "fischtatar", "tataki", "tiradito", "aguachile", "kinilaw", "crudo di pesce"]),
        LexiconEntry("sushi", .caution, .fish, ["sushiplatte", "california roll", "sushi", "nigiri", "maki", "temaki", "hosomaki", "uramaki", "poke"], yes: .ok, no: .avoid),
        LexiconEntry("sushiveg", .ok, .fish, ["maki gurke", "gurken-maki", "avocado maki", "avocado-maki", "kappa maki", "inside out vegetarisch"]),
        LexiconEntry("smokedsalmon", .caution, .fish, ["räucherlachs", "raeucherlachs", "smoked salmon", "graved", "gravlax"], yes: .ok, no: .avoid),
        LexiconEntry("hotsmoked", .caution, .fish, ["räucherforelle", "makrele geräuchert", "stremellachs", "hot-smoked", "smoked mackerel"], yes: .ok, no: .avoid),
        LexiconEntry("tuna", .caution, .fish, ["tonnato", "tonnata", "vitel toné", "thunfisch", "tuna"]),
        LexiconEntry("salmoncooked", .ok, .fish, ["lachsfilet gebraten", "fischstäbchen", "fish fingers"]),
        // Fisch ohne Angabe der Garstufe: die eine Frage, die entscheidet.
        LexiconEntry("fish", .caution, .fish, ["hecht", "barsch", "saibling", "felchen", "sardellen", "anchovies", "anchovy", "stockfisch", "seezunge", "steinbutt", "wels", "sea bream", "perch", "pike", "snapper", "unagi", "räucheraal", "conger", "fisch", "lachs", "lachsfilet", "fischfilet", "forelle", "hering", "makrele", "scholle", "rotbarsch", "aal", "karpfen", "tintenfisch", "oktopus", "squid", "dorade", "wolfsbarsch", "fish", "eel", "sea bass", "salmon", "salmon fillet",
                                               "trout", "herring", "mackerel", "haddock", "fishcake"], yes: .ok, no: .avoid),
        LexiconEntry("oysters", .avoid, .fish, ["austern", "auster", "oyster", "oysters"]),
        LexiconEntry("swordfish", .avoid, .fish, ["hai", "haisteak", "marlin", "schillerlocke", "schillerlocken", "shark fin", "schwertfisch", "swordfish", "haifisch", "shark", "königsmakrele", "king mackerel",
                                              "heilbutt", "halibut", "seeteufel", "monkfish"], source: .bfr),
        // Eier und Süßes
        LexiconEntry("softegg", .avoid, .eggs, ["runny egg", "runny scrambled", "eierflip", "egg flip", "weiches ei", "wachsweich", "soft-boiled", "runny yolk", "spiegelei flüssig", "rohes ei", "raw egg"]),
        // Ei ohne Angabe der Garstufe.
        LexiconEntry("egg", .caution, .eggs, ["ei", "eier", "eigelb", "omelett", "omelette", "egg", "eggs", "egg yolk", "omelet"], yes: .ok, no: .avoid),
        LexiconEntry("friedegg", .caution, .eggs, ["pochiertes ei", "pochierte eier", "verlorene eier", "poached egg", "poached eggs", "eggs benedict", "egg benedict", "eier benedict", "sunny side up", "over easy", "shakshuka", "shakshouka", "onsen ei", "onsen egg", "spiegelei", "spiegeleier", "fried egg", "fried eggs"], yes: .ok, no: .avoid),
        LexiconEntry("hardegg", .ok, .eggs, ["hartgekocht", "hart gekocht", "hart gekochtes ei", "hart gekochte eier", "hart gekochtem ei", "hart gekochten ei", "hart gekochten eiern", "hart gekochter eier", "hard-boiled", "rührei"]),
        LexiconEntry("homemayo", .avoid, .eggs, ["hausgemachte mayonnaise", "selbst gemachte mayo", "aioli", "homemade mayo"]),
        // Mayonnaise, Remoulade und Sauce tartare ohne Angabe: aus dem Glas erhitzt, selbst gemacht oft mit rohem Eigelb.
        LexiconEntry("mayo", .caution, .eggs, ["salat mimosa", "mimosa salat", "mimosa-salat", "mimosasalat", "mimosa salad", "salade mimosa", "ensalada mimosa", "insalata mimosa", "salada mimosa", "sałatka mimosa", "eier mimosa", "eggs mimosa", "œufs mimosa", "oeufs mimosa", "huevos mimosa", "uova mimosa", "ovos mimosa", "jajka mimosa",
                                           "tonnato", "tonnata", "vitel toné", "mayonnaise", "mayo", "remoulade", "sauce tartare", "sauce tartar", "tartar sauce", "tartare sauce", "tatarensoße", "tatarensauce", "tatarsoße", "tatarsauce", "tartarsauce", "tartarsoße"],
                     yes: .ok, no: .avoid),
        LexiconEntry("dressing", .caution, .eggs, ["caesar salad", "caesar-salat", "caesar salat", "dressing", "salatdressing", "salatsoße", "salatsauce", "caesar dressing", "ranch dressing"], yes: .ok, no: .caution),
        LexiconEntry("jarmayo", .ok, .eggs, ["mayonnaise aus dem glas", "jar mayo"]),
        LexiconEntry("tiramisu", .caution, .eggs, ["lava cake", "flüssiger kern", "halbflüssiger", "key lime pie", "royal icing", "molten cake", "mousse", "carbonara", "zabaglione", "sabayon", "weinschaumcreme", "zabajone", "trifle", "zuppa inglese", "schwarzwälder kirsch", "schwarzwälderkirsch", "black forest cake", "black forest gateau", "malakofftorte", "russische creme", "russisch creme", "welfenspeise", "bayerische creme", "bayrisch creme", "bavarian cream", "floating island", "mascarponecreme", "mascarpone cream", "halbgefrorenes", "tiramisu", "mousse au chocolat", "zabaione", "chocolate mousse"], yes: .ok, no: .avoid),
        LexiconEntry("dough", .avoid, .eggs, ["keksteig", "kuchenteig roh", "cookie dough", "roher teig"]),
        LexiconEntry("liquorice", .caution, .eggs, ["lakritz", "liquorice", "licorice", "salmiak", "türkisch pfeffer", "türkischer pfeffer", "tyrkisk peber", "salzige heringe"]),
        // Torten, Desserts und Soßen, in denen oft Alkohol steckt. Bereich „Pflanzen“, damit auch vegane Fassungen die Frage behalten.
        LexiconEntry("boozy", .caution, .plants, ["tiramisu", "zabaione", "zabajone", "zabaglione", "sabayon", "malakofftorte", "russische creme", "russisch creme", "welfenspeise", "schwarzwälder kirschtorte", "schwarzwälder kirsch", "schwarzwälderkirsch", "herrencreme", "herrentorte", "pralinen", "käsefondue", "burgunderbraten", "burgundersoße", "black forest gateau",
                                                  "black forest cake", "sherry trifle", "trifle", "cheese fondue"], yes: .ok, no: .avoid),
        // Getränke
        LexiconEntry("alcohol", .avoid, .drinks, ["wein", "wine", "bier", "beer", "sekt", "prosecco", "cocktail", "likör", "schnaps"]),
        LexiconEntry("alcfreebeer", .caution, .drinks, ["alkoholfreies bier", "alcohol-free beer", "non-alcoholic beer"], yes: .ok, no: .avoid),
        LexiconEntry("coffee", .caution, .drinks, ["kaffee", "coffee", "espresso", "cappuccino", "latte macchiato", "schwarztee", "black tea"], source: .efsa),
        LexiconEntry("energy", .avoid, .drinks, ["red bull", "monster energy", "rockstar energy", "energy shot", "energydrink", "energy drink", "energy-drink"], source: .efsa),
        LexiconEntry("tonic", .avoid, .drinks, ["chinin", "quinine", "tonic", "bitter lemon"]),
        LexiconEntry("herbaltea", .caution, .drinks, ["salbeitee", "pfefferminztee", "himbeerblättertee", "kräutertee", "herbal tea"]),
        LexiconEntry("fenneltea", .avoid, .drinks, ["fencheltee", "fenchel-anis", "fennel tea"], source: .vz),
        LexiconEntry("water", .ok, .drinks, ["wasser", "water", "saftschorle"]),
        // Obst, Gemüse, Sonstiges
        LexiconEntry("baggedsalad", .avoid, .plants, ["abgepackter salat", "salatmischung", "bagged salad", "pre-cut salad"]),
        LexiconEntry("salad", .caution, .plants, ["salat", "salad"], yes: .ok, no: .avoid),
        // Stichwörter nur für die Suche: Alle Sorten („Feldsalat mit Kernen aus dem Beutel“) erkennt `FoodText.asksAboutTopping`.
        LexiconEntry("packedtopping", .caution, .plants, ["salat mit abgepackten croutons", "salat mit abgepackten kernen", "salad with bagged croutons"], yes: .ok, no: .avoid),
        LexiconEntry("sprouts", .caution, .plants, ["sprossen", "keimlinge", "sprouts", "alfalfa"], yes: .ok, no: .avoid),
        LexiconEntry("frozenberries", .caution, .plants, ["tiefkühlbeeren", "tk-beeren", "frozen berries"], yes: .ok, no: .avoid),
        LexiconEntry("fruit", .ok, .plants, ["obst", "gemüse", "fruit", "vegetables", "ingwer", "ginger"]),
        LexiconEntry("delisalad", .caution, .plants, ["nudelsalat", "kartoffelsalat", "fleischsalat", "eiersalat", "pasta salad", "potato salad"], yes: .ok, no: .caution),
        LexiconEntry("honey", .ok, .plants, ["honig", "honey"]),
        // Runde 3: Grundnahrungsmittel und häufige Fragen (Ziel: Liste wie bei den Vorlagen)
        LexiconEntry("milk", .ok, .dairy, ["h-milch", "vollmilch", "frischmilch", "pasteurisierte milch", "pasteurised milk"]),
        LexiconEntry("butter", .ok, .dairy, ["butter", "sahne", "schlagsahne", "schmand", "crème fraîche", "cream"]),
        LexiconEntry("kefir", .ok, .dairy, ["kefir", "buttermilch", "dickmilch", "skyr", "buttermilk"]),
        LexiconEntry("processedcheese", .ok, .dairy, ["schmelzkäse", "scheiblettenkäse", "processed cheese"]),
        LexiconEntry("bakedcheese", .ok, .dairy, ["überbackener käse", "käse überbacken", "gratiniert", "baked cheese", "melted cheese"]),
        LexiconEntry("chicken", .caution, .meat, ["hähnchen", "haehnchen", "hühnchen", "hühnerfleisch", "hühnerbrust", "geflügel", "chicken", "poultry", "pute", "putenfleisch", "putenschnitzel", "truthahn", "turkey"], yes: .ok, no: .avoid),
        LexiconEntry("mince", .ok, .meat, ["bolognese", "hackbraten", "chili con carne"]),
        LexiconEntry("sausage", .caution, .meat, ["kochwurst", "bockwurst", "wiener", "brühwurst", "wiener würstchen", "frankfurter würstchen", "fleischwurst", "würstchen", "hot dog"], yes: .ok, no: .caution),
        LexiconEntry("bratwurst", .ok, .meat, ["bratwurst", "grillwurst", "currywurst"]),
        LexiconEntry("cannedfish", .ok, .fish, ["sardinen", "fisch aus der dose", "makrele in der dose", "canned sardines", "canned fish"]),
        LexiconEntry("shrimp", .caution, .fish, ["garnelen", "garnele", "shrimps", "krabben", "scampi", "hummer", "flusskrebs", "prawns", "prawn", "shrimp", "crab", "lobster", "meeresfrüchte", "seafood"], yes: .ok, no: .avoid),
        LexiconEntry("mussels", .caution, .fish, ["muscheln", "muschel", "jakobsmuschel", "miesmuscheln", "venusmuscheln", "mussels", "clams"], yes: .ok, no: .avoid),
        LexiconEntry("pickledfish", .avoid, .fish, ["matjes", "bismarckhering", "rollmops", "pickled herring"]),
        LexiconEntry("hollandaise", .caution, .eggs, ["eggs benedict", "egg benedict", "eier benedict", "hollandaise", "sauce hollandaise", "béarnaise", "bearnaise"], yes: .ok, no: .avoid),
        LexiconEntry("baked", .ok, .eggs, ["kuchen", "pfannkuchen", "pancakes", "waffeln", "muffins", "gebäck", "cake"]),
        LexiconEntry("chocolate", .ok, .eggs, ["schokolade", "chocolate", "marzipan", "gummibärchen"]),
        LexiconEntry("greentea", .caution, .drinks, ["grüner tee", "grüntee", "green tea", "matcha", "mate", "cola"]),
        LexiconEntry("fruittea", .ok, .drinks, ["früchtetee", "rooibos", "rotbuschtee", "fruit tea", "rooibos tea"]),
        LexiconEntry("juice", .ok, .drinks, ["orangensaft", "apfelsaft", "fruchtsaft", "orange juice", "apple juice"]),
        LexiconEntry("cutfruit", .caution, .plants, ["obstbecher", "fruit cup", "fruit cups", "geschnittenes obst", "obstsalat", "melone geschnitten", "fruit salad", "cut fruit", "pre-cut fruit"], yes: .ok, no: .avoid),
        LexiconEntry("legumes", .ok, .plants, ["linsen", "bohnen", "kichererbsen", "erbsen", "hummus", "lentils", "chickpeas", "beans"]),
        LexiconEntry("grains", .ok, .plants, ["brot", "vollkornbrot", "haferflocken", "müsli", "reis", "nudeln", "kartoffeln", "bread", "oats", "rice", "pasta", "potatoes"]),
        LexiconEntry("nuts", .ok, .plants, ["nüsse", "mandeln", "walnüsse", "haselnüsse", "erdnüsse", "nuts", "almonds", "walnuts", "peanuts"]),
        LexiconEntry("tofu", .ok, .plants, ["tofu", "tempeh", "sojadrink", "soy milk", "haferdrink", "oat milk"]),
        // Runde 4: weitere häufige Fragen
        LexiconEntry("mascarpone", .ok, .dairy, ["mascarpone", "hüttenkäse", "körniger frischkäse", "cottage cheese"]),
        LexiconEntry("halloumi", .ok, .dairy, ["halloumi", "grillkäse", "paneer"]),
        LexiconEntry("goatcheese", .caution, .dairy, ["ziegenkäse", "ziegenfrischkäse", "chèvre", "goat cheese", "goat's cheese"], yes: .ok, no: .avoid),
        LexiconEntry("packedice", .ok, .dairy, ["eis aus der packung", "speiseeis", "eiscreme", "ice cream", "milchshake", "milkshake"]),
        LexiconEntry("leberkaese", .caution, .meat, ["leberkäse", "leberkäs", "fleischkäse", "meat loaf"], yes: .ok, no: .caution),
        LexiconEntry("bacon", .caution, .meat, ["bacon", "frühstücksspeck", "bauchspeck", "speck", "speckwürfel"], yes: .ok, no: .avoid),
        LexiconEntry("broth", .ok, .meat, ["brühe", "hühnersuppe", "gulasch", "eintopf", "broth", "stew", "soup"]),
        LexiconEntry("roe", .avoid, .fish, ["taramosalata", "tarama", "kaviar", "fischrogen", "lachskaviar", "forellenkaviar", "caviar", "fish roe", "ikura", "tobiko"]),
        LexiconEntry("surimi", .ok, .fish, ["surimi", "crab sticks", "krebsfleisch-sticks"]),
        LexiconEntry("whitefish", .ok, .fish, ["seelachs", "forelle gebraten", "kabeljau", "dorsch", "zander", "pangasius", "cod", "pollock"]),
        LexiconEntry("eggliqueur", .avoid, .drinks, ["eierlikör", "eggnog", "advocaat"]),
        LexiconEntry("alcfreewine", .caution, .drinks, ["alkoholfreier wein", "alkoholfreier sekt", "alcohol-free wine", "non-alcoholic wine"], yes: .ok, no: .avoid),
        LexiconEntry("cocoa", .ok, .drinks, ["kakao", "heiße schokolade", "hot chocolate", "cocoa"]),
        LexiconEntry("smoothie", .ok, .drinks, ["smoothie", "frisch gepresster saft", "fresh juice"]),
        LexiconEntry("seaweed", .caution, .plants, ["algen", "seetang", "algensalat", "kombu", "wakame", "seaweed"], source: .bund),
        // Bereich „Pflanzen“, damit auch der vegane Mohnkuchen den Hinweis behält.
        LexiconEntry("poppy", .caution, .plants, ["mohnkuchen", "mohnstrudel", "mohnstriezel", "mohnschnecke", "poppy seed cake", "poppy seed roll"], source: .bund),
        // Als Gewürz in üblicher Menge passt Zimt; Kapseln enthalten oft viel davon (BfR).
        LexiconEntry("cinnamon", .ok, .plants, ["zimt", "zimtschnecke", "cinnamon"]),
        LexiconEntry("cinnamoncaps", .caution, .plants, ["zimtkapsel", "zimt-kapsel", "zimtpräparat", "cinnamon capsule", "cinnamon supplement"], source: .bfr),
        LexiconEntry("sweetener", .caution, .plants, ["süßstoff", "aspartam", "sucralose", "saccharin", "sweetener"]),
        LexiconEntry("mushrooms", .ok, .plants, ["champignons", "pilze gebraten", "pfifferlinge", "mushrooms"]),
        LexiconEntry("avocado", .ok, .plants, ["avocado", "guacamole", "oliven", "olives", "pesto aus dem glas"], source: .bfr),
        LexiconEntry("pantry", .ok, .plants, ["salz", "zucker", "pfeffer", "essig", "speiseöl", "salt", "sugar", "vinegar"]),
        LexiconEntry("seeds", .ok, .plants, ["leinsamen", "chiasamen", "sonnenblumenkerne", "kürbiskerne", "flaxseed", "chia seeds"])
    ]

    static func search(_ query: String, in category: LexiconEntry.Category? = nil) -> [LexiconEntry] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return entries.filter { entry in
            (category == nil || entry.category == category)
                && (trimmed.isEmpty || entry.name.lowercased().contains(trimmed) || entry.detail.lowercased().contains(trimmed)
                    || entry.keywords.contains { $0.contains(trimmed) } || (trimmed.count >= 3 && KnownFoods.words[entry.id]?.contains(trimmed) == true))
        }
    }

    /// Kurze Wörter nur ganz ("Mett" nicht in "Mettwurst-frei"), lange auch als Wortteil.
    static func has(_ part: String, _ keyword: String) -> Bool {
        keyword.count < 6 && !keyword.contains(" ") ? FoodText.words(part).contains(keyword) : part.contains(keyword)
    }

    /// Alle Einträge zu einer erkannten Zutat, ohne die Fälle, in denen das Wort etwas anderes meint (`FoodText`).
    static func hits(_ text: String) -> [LexiconEntry] {
        if let known = cache.object(forKey: text as NSString) { return known.entries }
        let found = search(hitsFor: text)
        cache.setObject(Found(found), forKey: text as NSString)
        return found
    }

    /// Dieselben Namen werden beim Zeichnen und Sortieren oft gefragt.
    private final class Found {
        let entries: [LexiconEntry]
        init(_ entries: [LexiconEntry]) { self.entries = entries }
    }
    private static let cache = NSCache<NSString, Found>()

    private static func search(hitsFor text: String) -> [LexiconEntry] {
        let parts = FoodText.parts(text)
        let whole = text.lowercased()
        let shop = shopEntry(whole)
        return entries.filter { entry in
            if parts.contains(where: { hit(entry, part: $0, in: whole) && !isSettled(entry, part: $0, in: whole) }) { return true }
            if isRaw(entry, parts, in: whole) { return true }
            // „Kräutertee (Fenchel, Anis)“, „Melone, geschnitten“
            if entry.id == "fenneltea", isFennelTea(parts, in: whole) { return true }
            // „Salat to go“, „Obst vom Buffet“, „Insalata in busta“
            if entry.id == shop { return true }
            if entry.id == "cutfruit", FoodText.isCutFruit(whole) || FoodText.isFruitPlate(whole) { return true }
            // Stichwörter, die über ein Bindewort gehen („poke mit lachs“).
            return entry.keywords.contains { keyword in
                keyword.contains(" ") && whole.contains(keyword) && !parts.contains { $0.contains(keyword) }
            } && !FoodText.isExempt(entry, whole, in: whole)
        }
    }

    /// Eintrag, der nach fertig gekauftem Salat oder Obst fragt. Feinkostsalate haben ihre eigene Frage.
    static func shopEntry(_ text: String) -> String? {
        let shop = FoodText.shop(text)
        guard shop != nil || FoodText.asksAboutTopping(text) else { return nil }
        if shop == .fruit { return "cutfruit" }
        let part = text.lowercased()
        if entries.contains(where: { $0.id == "delisalad" && hit($0, part: part, in: part) }) { return "delisalad" }
        guard let shop else { return "packedtopping" }
        return shop == .bag ? "baggedsalad" : "salad"
    }

    /// Fenchel zählt nur als Tee, wenn er im selben Teil steht wie das Wort Tee, sonst nichts auf eine Mahlzeit deutet
    /// („Fenchelsalat mit Eistee“) oder wenn Fenchel mit Anis oder Kümmel die ganze Liste ist.
    private static func isFennelTea(_ parts: [String], in whole: String) -> Bool {
        let named = parts.filter { FoodText.namesFennel($0) && !FoodText.isFennelDish($0) }
        guard !named.isEmpty else { return false }
        if named.contains(where: FoodText.isTea) || (FoodText.isTea(whole) && !isMeal(whole)) { return true }
        return FoodText.isFennelMix(parts) && !FoodText.isSpiceMix(whole)
    }

    /// Nennt der Text etwas, das man zu einer Mahlzeit isst und nie in einen Tee gibt?
    static func isMeal(_ text: String) -> Bool {
        let parts = FoodText.parts(text)
        return parts.contains { part in
            FoodText.isFennelDish(part) || FoodText.has(part, mealWords) || entries.contains { [.meat, .fish].contains($0.category) && hit($0, part: part, in: part) }
        }
    }
    private static let mealWords = "(?<!\\p{L})(reis|rice|riz|arroz|riso|risotto|rijst|ryż|nudel|pasta|spaghetti|noodle|nouille|fideos|makaron|kartoffel|potato|pommes? de terre|patat|batata|aardappel|ziemniak|couscous|brot|bread|pain|pane|pão|brood|chleb"
        + "|karotte|möhre|carrot|carotte|zanahoria|carota|cenoura|wortel|marchew|tomat|pomodor|pomidor|zwiebel|onion|oignon|cebolla|cipoll|cebola|cebul|käse|cheese|fromage|queso|formaggio|queijo|kaas)"

    /// Allgemeine Einträge („Fisch“, „Fleisch“, „Ei“, „Käse“) fragen nur, wenn kein genauerer Eintrag denselben Teil schon kennt.
    static let general: Set<String> = ["meat", "chicken", "fish", "egg", "sushi", "cheese", "ham", "salad"]
    /// Sorten, die „Käse“ genauer beschreiben (Milch und Butter tun das nicht).
    static let cheeses: Set<String> = ["rawmilkcheese", "softcheese", "rindcheese", "bluecheese", "hardcheese", "mozzarella", "feta", "goatcheese", "processedcheese", "bakedcheese",
                                       "halloumi", "mascarpone", "vegancheese"]
    private static func isSettled(_ entry: LexiconEntry, part: String, in whole: String) -> Bool {
        guard general.contains(entry.id) || entry.id == "dressing" else { return false }
        if KnownFoods.isExact(part) { return true }
        switch entry.id {
        case "dressing":
            return false
        case "cheese":
            // „Käsebrot mit Gouda“: Die Sorte darf daneben stehen.
            return entries.contains { cheeses.contains($0.id) && (hit($0, part: whole, in: whole) || KnownFoods.names(whole, as: $0.id)) }
        case "salad":
            return !KnownFoods.isOnlySalad(part)
        case "chicken":
            return isStew(part) || entries.contains { ["liver", "doener", "cookedham", "sausage", "bratwurst", "leberkaese", "steakdone"].contains($0.id) && (hit($0, part: part, in: whole) || KnownFoods.names(part, as: $0.id)) }
        case "egg":
            // Mayonnaise und Dressing fragen nach dem Glas, nicht nach dem Ei daneben.
            return FoodText.has(part, "eierlikör|eggplant")
                || entries.contains { $0.category == .eggs && !["egg", "mayo", "dressing"].contains($0.id) && hit($0, part: part, in: whole) }
        default:
            return entries.contains { $0.category == entry.category && !general.contains($0.id) && $0.id != "broth" && (hit($0, part: part, in: whole) || ($0.id == "cookedham" && KnownFoods.names(part, as: $0.id))) }
                || (entry.category == .meat && isStew(part))
                || (entry.id == "meat" && entries.contains { $0.id == "chicken" && hit($0, part: part, in: whole) })
                // Fischfrikadelle, Lachsburger: Fisch, kein Hackfleisch.
                || (entry.id == "meat" && FoodText.has(part, "(fisch|lachs|fish|salmon)[\\s-]*(frikadelle|bällchen|burger|patty|balls?)"))
        }
    }

    /// Lange Gekochtes als eigenes Wort („beef stew“, „Hühnerbrühe“). „Schinkeneintopf“ fragt weiter nach dem Schinken.
    private static func isStew(_ part: String) -> Bool {
        KnownFoods.names(part, as: "broth") || FoodText.words(part).contains { ["brühe", "hühnersuppe", "gulasch", "eintopf", "broth", "stew", "soup"].contains($0) }
    }

    /// „Roher Lachs“, „surowe mięso“, „œuf cru“: Das Wort für roh macht aus der Frage eine Antwort.
    private static let rawTargets = ["mett": "meat", "sushiraw": "fish", "softegg": "egg", "rawmilk": "milk"]
    private static func isRaw(_ entry: LexiconEntry, _ parts: [String], in whole: String) -> Bool {
        guard let target = rawTargets[entry.id], let general = entries.first(where: { $0.id == target }) else { return false }
        return parts.contains { part in FoodText.saysRaw(part) && (hit(general, part: part, in: whole) || KnownFoods.names(part, as: target)) }
    }

    /// Ausdrücklich Keksteig oder roh, nicht nur „Kuchenteig“.
    static func namesDough(_ name: String) -> Bool {
        FoodText.saysRaw(name) || entries.contains { $0.id == "dough" && $0.keywords.contains { has(name.lowercased(), $0) } }
    }

    private static func hit(_ entry: LexiconEntry, part: String, in whole: String) -> Bool {
        switch entry.id {
        case "alcohol":
            if AlcoholNet.isAlcoholic(part: part) { return true }
            return !AlcoholNet.isHarmless(part) && !AlcoholNet.isAlcoholFree(part)
                && entry.keywords.contains { $0 != "cocktail" && has(part, $0) }
        case "alcfreebeer", "alcfreewine":
            return AlcoholNet.alcoholFreeEntry(part: part) == entry.id
        case "cutfruit":
            return entry.keywords.contains { has(part, $0) } || FoodText.isCutFruit(part)
        case "mayo":
            return (entry.keywords.contains { has(part, $0) } || FoodText.isTartareSauce(part) || FoodText.words(part).contains { KnownFoods.risks(in: $0).contains("mayo") })
                && !FoodText.isExempt(entry, part, in: whole)
        case "dough":
            return entry.keywords.contains { has(part, $0) } || FoodText.isSweetDough(part)
        case "vegancheese":
            return entry.keywords.contains { has(part, $0) } || FoodText.isVeganCheese(part)
        default:
            // „Lachsbrötchen“, „Leberpfanne“: Steckt ein heikler Bestandteil im Wort, gilt dessen Eintrag.
            let isInside = entry.verdict != .ok && FoodText.words(part).contains { KnownFoods.risks(in: $0).contains(entry.id) }
            // „Schwarzwälder-Kirsch-Dessert“: Der Bindestrich versteckt kein heikles Stichwort.
            let isHyphenated = entry.verdict != .ok && part.contains("-") && entry.keywords.contains { $0.contains(" ") && has(part.replacingOccurrences(of: "-", with: " "), $0) }
            return (isInside || isHyphenated || entry.keywords.contains { has(part, $0) }) && !FoodText.isExempt(entry, part, in: whole)
        }
    }

    /// Kräuter, die als Tee eine andere Stufe haben als im Essen: Fenchelgemüse passt, Fenchel im Mischtee nicht.
    static func teaEntries(_ name: String) -> Set<String> {
        var out: Set<String> = []
        if FoodText.has(name, "fenchel|fennel|fenouil|hinojo|finocchi|funcho|erva[- ]doce|venkel|kop(er|ru|rem) włosk|fenku[łl]") { out.insert("fenneltea") }
        if FoodText.has(name, "salbei|(?<!\\p{L})sage(?!\\p{L})|sauge|salvia|sálvia|salie(?!\\p{L})|szałwi|pfefferminz|peppermint|menthe poivrée|menta piperita|hierbabuena|hortelã|pepermunt|mięt|süßholz|liquorice|licorice|réglisse|regaliz|liquirizia|alcaçuz|zoethout|lukrecj") {
            out.insert("herbaltea")
        }
        return out
    }

    /// Strengster Eintrag zu einer erkannten Zutat, oder `nil`.
    static func match(_ text: String) -> LexiconEntry? { hits(text).max { $0.verdict < $1.verdict } }
}

/// Nach welchen Risiken die Frage eines Eintrags wirklich fragt. Meint die KI ein anderes Risiko, bleibt es offen
/// (Döner: „heiß abgeschnitten?“ sagt nichts über Listerien im Salat).
enum LexiconRisks {
    static let asked: [String: Set<String>] = [
        "softcheese": ["listeria"], "bluecheese": ["listeria"], "feta": ["listeria"], "meat": ["toxoplasma", "salmonella", "listeria"], "fish": ["listeria"], "sushi": ["listeria"], "egg": ["raw_egg", "salmonella"], "chicken": ["toxoplasma", "salmonella", "listeria"], "ham": ["toxoplasma", "listeria", "salmonella"], "cheese": ["listeria"],
        "vegancheese": ["listeria", "salmonella"], "mayo": ["raw_egg", "salmonella"], "dressing": ["raw_egg", "salmonella"], "salad": ["listeria", "toxoplasma", "salmonella"], "goatcheese": ["listeria"],
        "softice": ["listeria", "salmonella"], "salami": ["toxoplasma", "listeria", "salmonella"], "doener": ["toxoplasma", "salmonella"],
        "smokedsalmon": ["listeria"], "hotsmoked": ["listeria"], "tiramisu": ["raw_egg", "salmonella"], "boozy": ["alcohol"], "friedegg": ["raw_egg", "salmonella"], "hollandaise": ["raw_egg", "salmonella"],
        "sprouts": ["listeria", "salmonella"], "frozenberries": ["listeria", "salmonella"], "delisalad": ["listeria"], "packedtopping": ["listeria", "toxoplasma"], "cutfruit": ["listeria", "salmonella"],
        "sausage": ["listeria", "salmonella"], "leberkaese": ["listeria", "salmonella"], "bacon": ["toxoplasma", "listeria", "salmonella"],
        "shrimp": ["listeria", "salmonella"], "mussels": ["listeria", "salmonella"], "alcfreebeer": ["alcohol"], "alcfreewine": ["alcohol"]
    ]
}
