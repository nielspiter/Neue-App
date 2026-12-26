import Foundation
import PhotoCore

/// Abgleich auf dem iPhone: Die KI liest nur den Text der Zutatenliste, die App sucht darin nach den Allergenen
/// und ihren Decknamen. So ist das Ergebnis für denselben Text immer gleich, prüfbar, und das Allergenprofil
/// verlässt das Gerät nicht.
///
/// Quelle der 14 Allergene: Verordnung (EU) Nr. 1169/2011, Anhang II. Decknamen: eigene Zusammenstellung aus
/// üblichen Zutatenbezeichnungen (Deutsch und Englisch), Stand siehe `AllergenTable.stand`. Ohne Gewähr.
/// Etiketten in anderen Sprachen gleicht die App vor allem über die englische Fassung je Zutat ab (`Ingredient.matchEN`);
/// `AllergenTable.foreign` ist die zweite Sicherung, falls diese Fassung fehlt.
enum AllergenTable {
    static let stand = "26.12.2026"

    struct Entry {
        /// Treffer irgendwo im Wort (deutsche Zusammensetzungen wie "Vollmilchpulver").
        var anywhere: [String] = []
        /// Treffer nur am Wortanfang (englische Wörter, damit "oat" nicht in "coating" gefunden wird).
        var wordStart: [String] = []
        /// Treffer nur als ganzes Wort (z. B. "Ei", "nuts").
        var exact: [String] = []
        /// Herkunft offen: nur "möglich" (z. B. Lecithin kann aus Soja sein).
        var unsure: [String] = []
        /// Wird vorher entfernt, weil es trotz ähnlichem Namen nicht dazugehört (z. B. Kokosmilch, Buchweizen).
        var excluded: [String] = []

        func adding(_ other: Entry) -> Entry {
            Entry(anywhere: anywhere + other.anywhere, wordStart: wordStart + other.wordStart, exact: exact + other.exact,
                  unsure: unsure + other.unsure, excluded: excluded + other.excluded)
        }
    }

    static let entries: [Allergen: Entry] = [
        .gluten: Entry(
            anywhere: ["weizen", "roggen", "gerste", "hafer", "dinkel", "kamut", "emmer", "einkorn", "grünkern", "triticale",
                       "gluten", "grieß", "griess", "couscous", "bulgur", "malz", "seitan", "paniermehl", "semmelbrösel",
                       "graupen", "freekeh"],
            wordStart: ["wheat", "rye", "barley", "oats", "oatmeal", "oat flour", "oat flakes", "spelt", "semolina", "malt",
                        "durum", "farro", "bulgur", "couscous", "breadcrumb"],
            exact: ["oat"],
            // Grieß aus Mais, Reis oder Hirse ist glutenfrei; Emmentaler ist Käse, kein Emmer; Maltit ist ein Zuckeraustauschstoff.
            excluded: ["buchweizen", "buckwheat", "glutenfrei", "gluten free", "maltodextrin", "maltose", "malzzucker frei",
                       "maisgrieß", "maisgriess", "reisgrieß", "reisgriess", "hirsegrieß", "hirsegriess",
                       "emmentaler", "emmental", "maltitol", "maltit"]
        ),
        .crustaceans: Entry(
            anywhere: ["garnele", "krabbe", "krebs", "hummer", "languste", "scampi", "shrimp", "crevette", "flusskrebs", "krill",
                       "schalentier"],
            wordStart: ["prawn", "shrimp", "crab", "lobster", "crayfish", "langoustine", "krill", "crustacean", "shellfish"]
        ),
        .eggs: Entry(
            anywhere: ["eier", "eigelb", "eidotter", "eiklar", "eipulver", "vollei", "hühnerei", "ovalbumin", "lysozym", "mayonnaise",
                       "trockenei", "flüssigei", "frischei", "eischnee", "eiprodukt", "rührei", "baiser"],
            wordStart: ["egg", "albumen", "albumin", "ovalbumin", "lysozyme", "mayonnaise"],
            exact: ["ei"],
            // "Eiweiß" allein kann Hühnereiweiß oder allgemein Protein heißen.
            // Schweizer Schreibung mit ss.
            unsure: ["eiweiß", "eiweiss"],
            excluded: ["milcheiweiß", "molkeneiweiß", "sojaeiweiß", "weizeneiweiß", "erbseneiweiß", "pflanzeneiweiß",
                       "reiseiweiß", "milcheiweiss", "molkeneiweiss", "sojaeiweiss", "weizeneiweiss", "erbseneiweiss",
                       "pflanzeneiweiss", "reiseiweiss", "eggplant",
                       // Milcheiweiß, kein Hühnerei.
                       "lactalbumin", "laktalbumin", "milchalbumin"]
        ),
        .fish: Entry(
            anywhere: ["fisch", "lachs", "thunfisch", "sardelle", "sardine", "kabeljau", "dorsch", "hering", "makrele",
                       "forelle", "seelachs", "anchovis", "surimi", "fischsoße", "fischsauce",
                       "seehecht", "pangasius", "zander", "rotbarsch", "scholle", "tilapia"],
            // "cod" nur als ganzes Wort, damit "Codex" kein Fisch ist.
            wordStart: ["fish", "salmon", "tuna", "anchov", "sardine", "codfish", "haddock", "mackerel", "herring", "trout", "pollock"],
            exact: ["cod", "hake"],
            // Lachsschinken ist Schweinefleisch.
            excluded: ["tintenfisch", "fischfrei", "lachsschinken"]
        ),
        .peanuts: Entry(
            anywhere: ["erdnuss", "erdnüsse", "arachis"],
            wordStart: ["peanut", "groundnut", "ground nut", "arachis"]
        ),
        .soy: Entry(
            anywhere: ["soja", "tofu", "edamame", "tempeh", "sojalecithin"],
            wordStart: ["soy", "soya", "tofu", "edamame", "miso", "tempeh", "shoyu", "tamari"],
            exact: ["miso"],
            unsure: ["lecithin", "e322", "e 322"],
            excluded: ["sonnenblumenlecithin", "rapslecithin", "sunflower lecithin", "rapeseed lecithin", "soy free", "soya free"]
        ),
        .milk: Entry(
            anywhere: ["milch", "butter", "sahne", "rahm", "käse", "quark", "joghurt", "jogurt", "molke", "kasein", "casein",
                       "laktose", "lactose", "ghee", "schmand", "kefir", "mascarpone", "ricotta", "mozzarella", "parmesan",
                       "topfen", "schlagobers", "kaffeeobers", "emmentaler", "gouda", "edamer", "feta", "pecorino",
                       "grana padano", "cheddar", "crème fraîche", "skyr", "halloumi", "paneer", "lactalbumin", "laktalbumin"],
            wordStart: ["milk", "butter", "cream", "cheese", "yogurt", "yoghurt", "whey", "casein", "lactose", "ghee", "curd", "dairy"],
            exact: ["obers"],
            excluded: ["kokosmilch", "mandelmilch", "hafermilch", "sojamilch", "reismilch", "milchsäure", "kakaobutter",
                       "erdnussbutter", "sheabutter", "coconut milk", "almond milk", "oat milk", "soy milk", "rice milk",
                       "cocoa butter", "peanut butter", "shea butter", "cream of tartar", "bean curd", "butternut", "laktosefrei", "lactose free",
                       "milchfrei", "milk free", "dairy free",
                       // Pflanzliche Zutaten mit Milch-Wörtern im Namen; Leber- und Fleischkäse ist Brät, kein Käse.
                       "kokosnussmilch", "kokossahne", "hafersahne", "sojasahne", "sojajoghurt", "kokosjoghurt",
                       "butterbohne", "butter bean", "coconut cream", "leberkäse", "fleischkäse",
                       // Prüfrunde 26.12., Lauf 2 (F6): weitere pflanzliche Zutaten und Pilze.
                       "kokosnusssahne", "kokosnussjoghurt", "cashewmilch", "cashewjoghurt", "cashewsahne", "sojajogurt",
                       "kokosjogurt", "erbsenmilch", "dinkelmilch", "hanfmilch", "mangobutter", "butterpilz",
                       // Englische Fassung je Zutat (match_en): pflanzliche Drinks und Nussmuse.
                       "cashew milk", "hazelnut milk", "pea milk", "coconut yogurt", "coconut yoghurt", "soy yogurt",
                       "soy yoghurt", "oat cream", "soy cream", "almond butter", "cashew butter", "hazelnut butter",
                       "nut butter", "mango butter", "coconut butter", "creamed coconut"]
        ),
        .nuts: Entry(
            anywhere: ["haselnuss", "walnuss", "mandel", "cashew", "pekannuss", "paranuss", "pistazie", "macadamia", "nougat",
                       "nugat", "marzipan", "krokant", "praline", "schalenfrüchte", "nüsse", "nuss"],
            wordStart: ["almond", "hazelnut", "walnut", "cashew", "pecan", "brazil nut", "pistachio", "macadamia", "tree nut",
                        "praline", "marzipan", "nougat", "gianduja"],
            exact: ["nut", "nuts"],
            // Erdmandeln (Tigernüsse) sind Knollen, keine Schalenfrüchte; Nussschinken ist Schweinefleisch.
            excluded: ["erdnuss", "erdnüsse", "muskatnuss", "kokosnuss", "nussfrei", "peanut", "coconut", "nutmeg", "doughnut",
                       "butternut", "erdmandel", "tiger nut", "tigernuss", "tigernüsse", "nussschinken",
                       // Pinienkerne, Kolanüsse und Sheanüsse zählen nach EU-Recht nicht zu den Schalenfrüchten.
                       "pine nut", "kola nut", "shea nut", "ground nut"]
        ),
        .celery: Entry(
            anywhere: ["sellerie"],
            wordStart: ["celery", "celeriac"]
        ),
        .mustard: Entry(
            anywhere: ["senf"],
            wordStart: ["mustard"]
        ),
        .sesame: Entry(
            anywhere: ["sesam", "tahin", "gomasio"],
            wordStart: ["sesame", "tahini", "tahina"]
        ),
        .sulphites: Entry(
            anywhere: ["sulfit", "schwefeldioxid", "disulfit", "geschwefelt", "e220", "e221", "e222", "e223", "e224", "e225",
                       "e226", "e227", "e228"],
            wordStart: ["sulphite", "sulfite", "sulphur dioxide", "sulfur dioxide", "metabisulphite", "metabisulfite",
                        "bisulphite", "bisulfite"]
        ),
        .lupin: Entry(
            anywhere: ["lupine", "lupinen"],
            wordStart: ["lupin"]
        ),
        .molluscs: Entry(
            anywhere: ["muschel", "auster", "tintenfisch", "kalmar", "calamari", "oktopus", "krake", "schnecke", "sepia", "weichtier"],
            wordStart: ["mussel", "oyster", "squid", "octopus", "clam", "scallop", "snail", "cuttlefish", "calamari", "mollusc",
                        "abalone", "whelk"],
            // Austernpilze sind Pilze; Zimt- und Nussschnecken sind Gebäck, Schneckennudeln sind Nudeln. Austernsoße bleibt ein Treffer.
            excluded: ["austernpilz", "oyster mushroom", "zimtschnecke", "nussschnecke", "rosinenschnecke", "puddingschnecke",
                       "mohnschnecke", "schneckennudel", "nudelschnecke"]
        )
    ]

    /// Zweite Sicherung für Etiketten auf Französisch, Spanisch, Italienisch, Portugiesisch, Niederländisch und Polnisch:
    /// die Grundwörter der 14 Allergene. Greift auch, wenn die englische Fassung je Zutat fehlt (ältere Prüfungen,
    /// berichtigte Zeilen). Kurz gehalten und gegen Fehlalarme geprüft (Tests `testForeignWordList…`).
    /// Kurze Wörter nur als ganzes Wort oder am Wortanfang (z. B. "lait" nicht in "laitue", "œuf" nicht in "bœuf").
    static let foreign: [Allergen: Entry] = [
        .gluten: Entry(
            anywhere: ["froment", "épeautre", "avoine", "seigle", "semoule", "trigo", "centeno", "cebada", "espelta", "sémola",
                       "avena", "frumento", "segale", "semola", "glutine", "centeio", "cevada", "aveia", "tarwe", "rogge",
                       "gerst", "haver", "griesmeel", "pszen", "jęczmie", "orkisz", "owsian"],
            wordStart: ["orzo", "owies", "owsa", "żyt", "słodu", "słodow", "slodu", "slodow", "kuskus"],
            exact: ["blé", "orge", "grano", "słód", "slod"],
            // Buchweizen heißt in vielen Sprachen "schwarzer Weizen"; Maisgrieß ist glutenfrei; "ohne Gluten".
            excluded: ["sarrasin", "blé noir", "trigo sarraceno", "grano saraceno", "trigo mourisco", "boekweit", "gryka",
                       "gryczan", "granoturco", "granturco", "semoule de maïs", "sémola de maíz", "semola di mais",
                       "semola di riso", "semoule de riz", "sémola de arroz", "sans gluten", "sin gluten", "senza glutine",
                       "sem gluten", "glutenvrij", "bezglutenow", "bez glutenu"]
        ),
        .crustaceans: Entry(
            anywhere: ["crevette", "homar", "langoust", "écrevisse", "crustacé", "langost", "cangrejo", "bogavante", "gamber",
                       "granchi", "aragost", "crostace", "caranguej", "lagost", "garnal", "garnaal", "kreeft", "schaaldier",
                       "krewet", "skorupiak", "camarón", "camarão", "camarõe"],
            wordStart: ["gamba", "cigala", "astice", "krab"]
        ),
        .eggs: Entry(
            anywhere: ["tuorl", "eigeel", "eidooier", "eipoeder", "żółtk", "zoltk", "jajeczn", "ovoprodu"],
            wordStart: ["œuf", "oeuf", "huevo", "uovo", "uova", "albume", "jaj"],
            exact: ["ovo", "ovos", "yema", "gema"],
            // Niederländisch "eiwit" ist wie "Eiweiß" offen (Hühnerei oder Protein).
            unsure: ["eiwit"],
            excluded: ["melkeiwit", "weieiwit", "sojaeiwit", "erwteneiwit", "tarwe eiwit", "tarweeiwit", "rijsteiwit",
                       "aardappeleiwit", "plantaardig eiwit"]
        ),
        .fish: Entry(
            anywhere: ["poisson", "saumon", "cabillaud", "morue", "maquereau", "hareng", "truite", "pescad", "bacalao", "anchoa", "sardina",
                       "caballa", "arenque", "trucha", "pesce", "acciug", "sgombro", "peixe", "salmão", "bacalhau", "sardinha",
                       "zalm", "tonijn", "ansjovis", "makreel", "makrel", "dorsz", "śledź", "łosoś", "tuńczyk", "tunczyk",
                       "sardynk", "pstrąg", "mintaj", "visolie", "vissaus", "visbouillon", "visfond"],
            wordStart: ["thon", "atún", "atum", "tonno", "merlu", "anchois", "aringa", "trota", "truta", "cavala", "haring",
                        "losos", "ryb"],
            exact: ["vis", "colin", "alici"]
        ),
        .peanuts: Entry(
            anywhere: ["arachid", "cacahuète", "cacahuate", "amendoim", "pinda", "aardnoot", "apennoot", "nocciolin"],
            wordStart: ["orzeszki ziemn", "orzeszków ziemn", "orzeszkami ziemn", "orzechy ziemn", "orzechów ziemn"],
            exact: ["maní"]
        ),
        .soy: Entry(
            anywhere: ["soia"],
            wordStart: ["soj"],
            unsure: ["lecitin", "lecytyn"],
            excluded: ["lecitina di girasole", "lécithine de tournesol", "lecitina de girasol", "lecitina de girassol",
                       "zonnebloemlecithine", "lecytyna słonecznikowa", "lecytyny słonecznikowej", "lécithine de colza",
                       "lecitina di colza"]
        ),
        .milk: Entry(
            anywhere: ["laitier", "lactos", "lacté", "babeurre", "fromage", "beurre", "crème fraîche", "crème liquide",
                       "crème entière", "crème légère", "crème épaisse", "crème de lait", "yaourt", "leche", "lácteo", "lactea",
                       "mantequilla", "queso", "requesón", "formaggio", "burrata", "parmigiano", "latticin", "lattier", "lattos",
                       "manteiga", "queijo", "iogurt", "laticín", "lacticín", "melk", "boter", "slagroom", "kaas", "zuivel",
                       "weipoeder", "weiprote", "śmietan", "twaróg", "kazein", "laktoz", "serwatk", "maślank"],
            wordStart: ["latte", "burro", "leite", "suero", "siero", "panna", "yogur", "mlek", "mlecz", "masł", "masl"],
            exact: ["lait", "nata", "natas", "wei", "room", "ser", "sera", "serem", "sery", "serek", "serki", "serka"],
            // Pflanzendrinks, Kakao-, Karité- und Erdnussbutter; Milchsäure ist keine Milch.
            excluded: ["lait de coco", "lait d amande", "lait de soja", "lait d avoine", "lait de riz", "beurre de cacao",
                       "beurre de karité", "beurre de cacahuète", "leche de coco", "leche de almendra", "leche de soja",
                       "leche de avena", "leche de arroz", "mantequilla de cacahuete", "mantequilla de cacao",
                       "mantequilla de maní", "latte di cocco", "latte di mandorla", "latte di soia", "latte di riso",
                       "latte d avena", "latte di avena", "burro di cacao", "burro di arachidi", "burro di karité",
                       "panna vegetale", "leite de coco", "leite de amêndoa", "leite de soja", "leite de aveia",
                       "leite de arroz", "manteiga de cacau", "manteiga de amendoim", "manteiga de karité", "kokosmelk",
                       "kokosnootmelk", "amandelmelk", "havermelk", "sojamelk", "rijstmelk", "melkzuur", "cacaoboter",
                       "pindaboter", "notenboter", "sheaboter", "amandelboter", "pindakaas", "mleko kokosowe",
                       "mleka kokosowego", "mleczko kokosowe", "mleczka kokosowego", "mleko migdałowe", "mleko sojowe",
                       "mleko owsiane", "mleko ryżowe", "kwas mlekowy", "kwasu mlekowego", "mleczan", "masło kakaowe",
                       "masło orzechowe", "masło shea", "masło z orzeszków"]
        ),
        .nuts: Entry(
            anywhere: ["noisette", "amande", "cajou", "fruits à coque", "avellana", "almendr", "anacard", "nocciol", "mandorl",
                       "frutta a guscio", "amêndoa", "frutos de cáscara", "frutos secos", "frutos de casca rija",
                       "castanha do pará", "castanha do brasil", "castanha de caju", "hazelno", "walno", "paranoot", "migdał",
                       "migdal", "nerkowc", "pistac", "pacana", "gianduia"],
            wordStart: ["noix", "nuez", "nueces", "avelã", "noten", "orzech", "orzeszk"],
            exact: ["noce", "noci", "noz", "nozes", "noot", "caju"],
            excluded: ["noix de coco", "noix de muscade", "noix de kola", "nuez moscada", "nuez de coco", "nuez de kola",
                       "noce moscata", "noce di cocco", "noci di cocco", "noz moscada", "noz de coco", "nozes de coco",
                       "kokosnoot", "kokosnoten", "muskaatnoot", "muskaatnoten", "aardnoot", "aardnoten", "apennoot",
                       "apennoten", "nocciolin", "beurre noisette", "orzech kokosow", "orzechy kokosowe",
                       "orzecha kokosowego", "orzechów kokosowych", "orzeszki piniowe", "orzeszków piniowych",
                       // Erdnüsse auf Polnisch heißen "Erd-Nüsschen".
                       "orzeszki ziemne", "orzeszków ziemnych", "orzeszkami ziemnymi", "orzechy ziemne", "orzechów ziemnych",
                       "orzechy arachidowe", "orzechów arachidowych", "orzeszki arachidowe", "masło z orzeszków ziemnych"]
        ),
        .celery: Entry(
            anywhere: ["sedano", "selder"],
            wordStart: ["celer", "seler"],
            exact: ["apio", "aipo"]
        ),
        .mustard: Entry(
            anywhere: ["moutard", "mostaz", "senape", "mostard", "mosterd", "gorczyc", "musztard"]
        ),
        .sesame: Entry(
            anywhere: ["sezam", "gergelim"]
        ),
        .sulphites: Entry(
            anywhere: ["solfit", "siarczyn", "sulfiet", "zwaveldioxide", "dwutlenek siarki", "dwutlenku siarki",
                       "anhydride sulfureux", "anhídrido sulfuroso", "anidride solforosa", "dioxyde de soufre",
                       "dióxido de azufre", "dióxido de enxofre", "biossido di zolfo"]
        ),
        .lupin: Entry(
            anywhere: ["altramuz", "altramuc", "tremoço"],
            wordStart: ["łubin"],
            exact: ["lubin"]
        ),
        .molluscs: Entry(
            anywhere: ["huître", "poulpe", "seiche", "escargot", "mollusq", "mejillón", "almeja", "caracol", "vieira", "molusc",
                       "mollusch", "ostric", "vongol", "capesant", "mexilh", "amêijoa", "mossel", "inktvis", "weekdier",
                       "jakobsschelp", "ostryg", "ośmiornic", "ślimak", "przegrzeb", "mięczak", "kałamarnic", "kalamarnic", "małż"],
            wordStart: ["calamar", "cozz", "seppi", "lumac", "oester"],
            exact: ["pulpo", "polpo", "lula", "lulas", "moule", "moules", "ostras", "slak", "slakken", "malze"],
            excluded: ["oesterzwam", "oesterreich", "lumaconi"]
        )
    ]

    /// Beide Listen zusammen; danach sucht `Detector.find`.
    static let combined: [Allergen: Entry] = Dictionary(uniqueKeysWithValues: Allergen.allCases.map { allergen -> (Allergen, Entry) in
        (allergen, (entries[allergen] ?? Entry()).adding(foreign[allergen] ?? Entry()))
    })
}

/// Fertige Gruppen für Unverträglichkeiten (keine EU-Hauptallergene). Gespeichert wird die Kennung (`group:lactose`),
/// nicht der Titel, damit ein Wechsel der App-Sprache nichts verliert; ältere Einträge mit Titel (in allen acht Sprachen)
/// werden beim Laden umgestellt (`AllergyProfile.cleanedCustom`). Stand siehe `AllergenTable.stand`.
struct IntoleranceGroup: Identifiable {
    let id: String
    /// Namen, unter denen der Eintrag früher gespeichert sein kann (Titel in allen acht App-Sprachen).
    let names: [String]
    let terms: [String]
    let excluded: [String]

    static let storagePrefix = "group:"

    var title: String { T("group.\(id)") }
    var examples: String { T("group.\(id).ex") }
    /// So steht die Gruppe im Profil.
    var storageKey: String { IntoleranceGroup.storagePrefix + id }

    /// Titel in einer bestimmten Sprache der App (z. B. für die Allergie-Karte), sonst in der Sprache der App.
    func localizedTitle(language code: String) -> String {
        guard let path = Bundle.main.path(forResource: String(code.prefix(2)).lowercased(), ofType: "lproj"),
              let bundle = Bundle(path: path) else { return title }
        let text = bundle.localizedString(forKey: "group.\(id)", value: nil, table: nil)
        return text == "group.\(id)" || text.isEmpty ? title : text
    }

    static let all: [IntoleranceGroup] = [
        IntoleranceGroup(
            id: "lactose", names: ["Laktose", "Lactose", "Lactosa", "Lattosio", "Laktoza"],
            terms: ["laktose", "lactose", "milchzucker", "milch", "molke", "sahne", "rahm", "joghurt", "jogurt", "quark",
                    "kefir", "schmand", "milk", "whey", "cream", "yogurt", "yoghurt"],
            excluded: ["laktosefrei", "lactose free", "lactosefrei", "kokosmilch", "mandelmilch", "hafermilch", "sojamilch",
                       "reismilch", "milchsäure", "coconut milk", "almond milk", "oat milk", "soy milk", "rice milk",
                       "cream of tartar", "kokosnussmilch", "kokossahne", "kokosnusssahne", "hafersahne", "sojasahne",
                       "sojajoghurt", "kokosjoghurt", "cashewmilch", "cashewjoghurt", "coconut cream"]
        ),
        IntoleranceGroup(
            id: "fructose", names: ["Fruktose", "Fructose", "Fructosa", "Fruttosio", "Frutose", "Fruktoza"],
            terms: ["fruktose", "fructose", "fruchtzucker", "invertzucker", "honig", "agavendicksaft", "agavensirup",
                    "apfeldicksaft", "birnendicksaft", "sorbit", "e420", "honey", "invert sugar", "agave"],
            excluded: []
        ),
        IntoleranceGroup(
            id: "sorbitol", names: ["Sorbit", "Sorbitol", "Sorbitolo"],
            terms: ["sorbit", "sorbitol", "e420"],
            excluded: []
        ),
        IntoleranceGroup(
            // Histamin steht nie auf der Packung; die Liste nennt Zutaten, die oft viel Histamin enthalten (nur Hinweis).
            id: "histamine",
            names: ["Histamin", "Histamine", "Histamina", "Istamina", "Histamin (Hinweis)", "Histamine (hint)",
                    "Histamine (indication)", "Histamina (orientativo)", "Istamina (indicazione)", "Histamina (indicação)",
                    "Histamina (wskazówka)"],
            terms: ["hefeextrakt", "yeast extract", "rotwein", "red wine", "weinessig", "wine vinegar", "sauerkraut",
                    "salami", "rohschinken", "thunfisch", "tuna", "sardelle", "anchov", "parmesan", "emmentaler",
                    "tomatenmark", "tomato paste", "sojasauce", "soy sauce", "sojasoße", "miso", "spinat", "spinach",
                    "aubergine", "eggplant", "avocado", "kakao", "cocoa", "erdbeer", "strawberr"],
            excluded: ["kakaobutter", "cocoa butter"]
        ),
        IntoleranceGroup(
            id: "glutamate", names: ["Glutamat", "Glutamate", "Glutamato", "Glutammato", "Glutamaat", "Glutaminian"],
            terms: ["glutamat", "glutamate", "e620", "e621", "e622", "e623", "e624", "e625", "hefeextrakt", "yeast extract"],
            excluded: []
        )
    ]

    /// Gruppe zu einem Profil-Eintrag: gespeicherte Kennung (`group:lactose`) oder ein Titel in einer der acht Sprachen.
    static func group(for entry: String) -> IntoleranceGroup? {
        let trimmed = entry.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.hasPrefix(storagePrefix) {
            let id = String(trimmed.dropFirst(storagePrefix.count))
            return all.first { $0.id == id }
        }
        let key = Matching.key(trimmed)
        return all.first { $0.names.contains { Matching.key($0) == key } }
    }
}

/// Ein Fund im gelesenen Text.
struct TextMatch: Equatable {
    let status: FindingStatus
    /// Das gefundene Wort, z. B. "Molke".
    let term: String
    /// Die Zutat, in der es steht (oder der Spuren-Satz).
    let source: String
}

enum Detector {
    private static let eNumber = try? NSRegularExpression(pattern: "\\be (\\d{3})\\b")

    /// Text für den Abgleich: klein, ohne Akzente, Satzzeichen als Leerzeichen, "E 322" wird "e322".
    static func normalize(_ text: String) -> String {
        let key = Matching.key(text)
        guard let regex = eNumber else { return key }
        let range = NSRange(key.startIndex..., in: key)
        return regex.stringByReplacingMatches(in: key, range: range, withTemplate: "e$1")
    }

    /// Ein Suchwort, wie es gezeigt wird, und in Abgleich-Schreibung.
    struct Term {
        let shown: String
        let key: String
    }

    /// Die Listen eines Allergens in Abgleich-Schreibung, einmal vorbereitet (spart das Umrechnen bei jeder Zutat).
    struct Prepared {
        let anywhere: [Term]
        let wordStart: [Term]
        let exact: [Term]
        let unsure: [Term]
        /// Ausnahmen in Abgleich-Schreibung.
        let excluded: [String]

        init(_ entry: AllergenTable.Entry) {
            func terms(_ list: [String]) -> [Term] {
                list.map { Term(shown: $0, key: Detector.normalize($0)) }.filter { !$0.key.isEmpty }
            }
            anywhere = terms(entry.anywhere)
            wordStart = terms(entry.wordStart)
            exact = terms(entry.exact)
            unsure = terms(entry.unsure)
            excluded = Detector.keys(entry.excluded)
        }
    }

    static let prepared: [Allergen: Prepared] = AllergenTable.combined.mapValues { Prepared($0) }

    /// Umschrift ohne Umlaute ("Kaese", "Haselnuesse"): ae, oe, ue werden wie ä, ö, ü gelesen (nach `normalize` also a, o, u).
    static func foldedUmlauts(_ normalized: String) -> String {
        normalized.replacingOccurrences(of: "ae", with: "a")
            .replacingOccurrences(of: "oe", with: "o")
            .replacingOccurrences(of: "ue", with: "u")
    }

    /// Wörter in Abgleich-Schreibung, leere entfernt.
    static func keys(_ list: [String]) -> [String] {
        list.map(normalize).filter { !$0.isEmpty }
    }

    /// Fassungen des Texts, in denen gesucht wird: wie gelesen und, falls anders, in Umlaut-Umschrift.
    /// Ausnahmen (`excluded`, schon in Abgleich-Schreibung) werden in jeder Fassung vorher entfernt, auch wenn sie mit
    /// Bindestrich geschrieben sind ("Kokos-Milch").
    static func haystacks(_ text: String, excluded: [String]) -> [String] {
        let joined = joiningHyphenated(text, excluded: excluded)
        let plain = " " + normalize(joined) + " "
        var out = [plain]
        let folded = foldedUmlauts(plain)
        if folded != plain { out.append(folded) }
        return out.map { original -> String in
            var hay = original
            for ex in excluded {
                hay = hay.replacingOccurrences(of: ex, with: " ")
                let foldedEx = foldedUmlauts(ex)
                if foldedEx != ex { hay = hay.replacingOccurrences(of: foldedEx, with: " ") }
            }
            return hay
        }
    }

    /// Zwei Wörter, die nur ein Bindestrich trennt und die zusammen eine Ausnahme bilden ("Kokos-Milch", "Butter-Pilze"),
    /// werden zusammengeschrieben. Nur wenn die Ausnahme das zweite Wort (bis auf eine Endung) ganz abdeckt:
    /// "Haselnuss-Milchschokolade" bleibt getrennt und damit Milch. Komma, Klammer oder Leerzeichen trennen immer.
    static func joiningHyphenated(_ text: String, excluded: [String]) -> String {
        let hyphens: Set<Character> = ["-", "\u{2010}", "\u{2011}", "\u{2013}", "\u{00AD}"]
        guard text.contains(where: { hyphens.contains($0) }) else { return text }
        // Text in Wörter und Trenner zerlegen.
        var words: [String] = []
        var separators: [String] = []
        var lead = ""
        var word = ""
        var separator = ""
        for character in text {
            if character.isLetter || character.isNumber {
                if !separator.isEmpty {
                    words.append(word)
                    separators.append(separator)
                    word = ""
                    separator = ""
                }
                word.append(character)
            } else if word.isEmpty && words.isEmpty {
                lead.append(character)
            } else {
                separator.append(character)
            }
        }
        if !word.isEmpty {
            words.append(word)
            separators.append(separator)
        }
        let keys = excluded.filter { !$0.contains(" ") }
        var out = lead
        var index = 0
        while index < words.count {
            var current = words[index]
            while index + 1 < words.count,
                  separators[index].allSatisfy({ hyphens.contains($0) || $0 == " " }),
                  separators[index].contains(where: { hyphens.contains($0) }),
                  joinsIntoExclusion(left: normalize(current), right: normalize(words[index + 1]), keys: keys) {
                current += words[index + 1]
                index += 1
            }
            out += current + separators[index]
            index += 1
        }
        return out
    }

    /// Liegt eine Ausnahme über der Wortgrenze und deckt das rechte Wort bis auf höchstens zwei Buchstaben ab?
    static func joinsIntoExclusion(left: String, right: String, keys: [String]) -> Bool {
        guard !left.isEmpty, !right.isEmpty, !left.contains(" "), !right.contains(" ") else { return false }
        let joined = left + right
        let boundary = left.count
        for key in keys where joined.contains(key) {
            var searchStart = joined.startIndex
            while let range = joined.range(of: key, range: searchStart..<joined.endIndex) {
                let start = joined.distance(from: joined.startIndex, to: range.lowerBound)
                let end = joined.distance(from: joined.startIndex, to: range.upperBound)
                if start < boundary && end > boundary && joined.count - end <= 2 { return true }
                searchStart = joined.index(after: range.lowerBound)
            }
        }
        return false
    }

    /// Sucht ein Allergen in einem Text. `nil` = nicht gefunden. Sichere Treffer zuerst, sonst unsichere.
    static func find(_ allergen: Allergen, in text: String) -> (term: String, sure: Bool)? {
        guard let entry = prepared[allergen] else { return nil }
        let hays = haystacks(text, excluded: entry.excluded)
        for hay in hays {
            if let term = entry.anywhere.first(where: { hay.contains($0.key) }) { return (term.shown, true) }
            if let term = entry.wordStart.first(where: { hay.contains(" " + $0.key) }) { return (term.shown, true) }
            if let term = entry.exact.first(where: { hay.contains(" " + $0.key + " ") }) { return (term.shown, true) }
        }
        for hay in hays {
            if let term = entry.unsure.first(where: { hay.contains($0.key) }) { return (term.shown, false) }
        }
        return nil
    }

    /// Eigener Eintrag (z. B. "Kiwi") als ganzes Wort oder Wortanfang im Text.
    static func findCustom(_ entry: String, in text: String) -> Bool {
        if let group = IntoleranceGroup.group(for: entry) {
            return haystacks(text, excluded: keys(group.excluded)).contains { hay in
                group.terms.contains { hay.contains(normalize($0)) }
            }
        }
        let key = normalize(entry)
        guard !key.isEmpty else { return false }
        return haystacks(text, excluded: []).contains { hay in
            hay.contains(" " + key) || hay.contains(" " + foldedUmlauts(key))
        }
    }

    /// Alle Texte, die gelesen wurden: Original, Übersetzung und englische Fassung je Zutat.
    static func texts(of ingredient: Ingredient) -> String {
        ingredient.text + " | " + ingredient.translation + " | " + (ingredient.matchEN ?? "")
    }

    /// Der Spuren-Satz in allen Fassungen.
    static func traces(of analysis: AllergenAnalysis) -> String {
        analysis.tracesOriginal + " | " + analysis.tracesStatement + " | " + (analysis.tracesEN ?? "")
    }

    /// Funde im gelesenen Text für ein Hauptallergen: enthält (Zutat), möglich (unsichere Herkunft) oder Spuren (Spuren-Satz).
    static func match(_ allergen: Allergen, in analysis: AllergenAnalysis) -> TextMatch? {
        var unsure: TextMatch?
        for ingredient in analysis.ingredients {
            guard let found = find(allergen, in: texts(of: ingredient)) else { continue }
            if found.sure { return TextMatch(status: .contains, term: found.term, source: ingredient.text) }
            if unsure == nil { unsure = TextMatch(status: .possible, term: found.term, source: ingredient.text) }
        }
        if let found = find(allergen, in: traces(of: analysis)), found.sure {
            return TextMatch(status: .traces, term: found.term, source: analysis.tracesStatement.isEmpty ? analysis.tracesOriginal : analysis.tracesStatement)
        }
        return unsure
    }

    /// Funde für einen eigenen Eintrag.
    static func matchCustom(_ entry: String, in analysis: AllergenAnalysis) -> TextMatch? {
        let name = AllergyProfile.displayName(entry)
        for ingredient in analysis.ingredients where findCustom(entry, in: texts(of: ingredient)) {
            return TextMatch(status: .contains, term: name, source: ingredient.text)
        }
        if findCustom(entry, in: traces(of: analysis)) {
            return TextMatch(status: .traces, term: name, source: analysis.tracesStatement.isEmpty ? analysis.tracesOriginal : analysis.tracesStatement)
        }
        return nil
    }

    /// Enthält diese Zutat ein Allergen (sicher erkannt)?
    static func allergens(in ingredient: Ingredient) -> [Allergen] {
        Allergen.allCases.filter { find($0, in: texts(of: ingredient))?.sure == true }
    }
}
