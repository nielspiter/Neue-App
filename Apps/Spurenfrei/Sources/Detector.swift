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
    static let stand = "29.12.2026"

    /// Milchschokolade bleibt Milch, auch hinter einem Pflanzendrink ("Reismilchschokolade", "coconut milk chocolate").
    static let milkChocolate = ["Milchschokolade", "Milchschoko", "milk chocolate", "milk choc"]

    /// Lauf 7 (Q3): Meeresfrüchte in den acht Sprachen. Ob Krebstiere, Weichtiere oder beides dabei sind, sagt das Wort
    /// nicht: Für beide Allergene ist es "möglich".
    static let seafood: [String] = ["meeresfrucht", "seafood", "sea food", "fruits de mer", "marisco", "frutti di mare",
                                    "frutos do mar", "frutos del mar", "frutos de mar", "zeevrucht", "owoce morza",
                                    "owoców morza", "owocow morza", "owocami morza"]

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
        /// Gilt trotz Ausnahme, innerhalb einer Zutat bis zum nächsten Komma oder zur nächsten Klammer: In
        /// "Kokosmilchschokolade" deckt die Ausnahme "Kokosmilch" die Milchschokolade nicht ab (Lauf 3, G2).
        var overrides: [String] = []
        /// Lauf 13 (Z4): "möglich", obwohl eine Ausnahme das Wort sonst entfernt ("Buchweizennudeln" sind oft mit
        /// Weizen gemischt). Gesucht wird ohne die Ausnahmen, die in einem dieser Wörter stecken ("buchweizen",
        /// "buchweizennudel"); längere Ausnahmen wie "glutenfreie Buchweizennudeln" gelten weiter.
        var unsureDespite: [String] = []
        /// Lauf 13 (Z4): "möglich" nur als ganzes Wort ("Soba", nicht "sobald").
        var unsureExact: [String] = []

        func adding(_ other: Entry) -> Entry {
            Entry(anywhere: anywhere + other.anywhere, wordStart: wordStart + other.wordStart, exact: exact + other.exact,
                  unsure: unsure + other.unsure, excluded: excluded + other.excluded, overrides: overrides + other.overrides,
                  unsureDespite: unsureDespite + other.unsureDespite, unsureExact: unsureExact + other.unsureExact)
        }
    }

    static let entries: [Allergen: Entry] = [
        .gluten: Entry(
            anywhere: ["weizen", "roggen", "gerste", "hafer", "dinkel", "kamut", "emmer", "einkorn", "grünkern", "triticale",
                       "gluten", "grieß", "griess", "couscous", "bulgur", "malz", "seitan", "paniermehl", "semmelbrösel",
                       "graupen", "freekeh",
                       // Lauf 3 (G3): Brot nur als ganzes Wort oder in sicheren Zusammensetzungen, nicht "Brotaufstrich".
                       "zwieback", "crouton", "weißbrot", "weissbrot", "toastbrot", "fladenbrot", "knäckebrot", "brötchen",
                       "brotkrume", "brotbrösel", "brotwürfel", "vollkornbrot", "mischbrot", "sauerteigbrot", "bauernbrot",
                       "graubrot", "schwarzbrot",
                       // Lauf 4 (N4): Nudeln nur, wenn sie nicht aus Reis, Glas, Hülsenfrüchten oder Gemüse sind (Ausnahmen unten).
                       "panko", "teigwaren", "nudel", "spätzle", "gnocchi", "brezel", "lebkuchen",
                       // Lauf 5 (K4).
                       "pumpernickel",
                       // Lauf 6 (M5): Bier (auch alkoholfrei), Pils, Kekse, Oblaten, Waffeln. Reis- und Maiswaffeln unten.
                       "bier", "pilsner", "keks", "oblate", "waffel",
                       // Lauf 7 (Q7): Teige und Gebäck.
                       "blätterteig", "mürbeteig", "hefeteig", "pizzateig", "strudelteig", "sauerteig", "biskuit",
                       "spekulatius", "baguette", "croissant", "semmel", "ciabatta", "makkaroni", "maccheroni", "macaroni",
                       "tortellini", "ravioli", "lasagne", "lasagna",
                       // Lauf 8 (R6): weiteres Gebäck und Nudeln.
                       "brioche", "grissini", "tagliatelle", "fusilli",
                       // Lauf 9 (T8): Laugengebäck.
                       "laugengebäck", "laugenstange"],
            wordStart: ["wheat", "rye", "barley", "oats", "oatmeal", "oat flour", "oat flakes", "spelt", "semolina", "malt",
                        "durum", "farro", "bulgur", "couscous", "breadcrumb",
                        // Lauf 5 (K4): Nudeln wie "Nudel" oben, mit Ausnahmen für Reis-, Glas- und Gemüsenudeln.
                        "graham", "farina", "noodle", "udon", "matzo", "matzah", "matza",
                        // Lauf 6 (M5).
                        "waffle", "wafer",
                        // Lauf 7 (Q7): "dough" auch in "doughnut" (Gebäck aus Weizen).
                        "biscuit", "biscott", "cracker", "cookie", "pastry", "pie crust", "dough", "spaghetti", "bagel",
                        "sponge cake", "sponge finger", "crispbread",
                        // Lauf 8 (R6): Brot, Gebäck und Mehl aus Weizen ("self-raising" wird zu "self raising").
                        "donut", "sourdough", "flatbread", "shortbread", "gingerbread", "breadstick", "wholemeal flour",
                        "plain flour", "self raising",
                        // Lauf 9 (T4): in einem Wort ("wholewheat flour", "oatmilk", "oatcakes"); T8: Brezel.
                        "wholewheat", "oatmilk", "oatcake", "oatdrink", "pretzel",
                        // Lauf 12 (Randfall): Ramen sind Weizennudeln (auch "Ramen-Nudeln", "Instant-Ramen"); Reis-,
                        // Konjak- und glutenfreie Ramen stehen unten bei den Ausnahmen.
                        "ramen"],
            // "beer" nur als ganzes Wort, damit "Beeren" kein Bier ist; "Pils" nur ganz ("Pilsen" ist eine Stadt).
            // Lauf 7 (Q7): "pasta" nur ganz und nicht als "Paste" (italienisch, spanisch, polnisch "pasta di/de/z …", unten).
            exact: ["oat", "brot", "brote", "bread", "beer", "beers", "pils", "pasta", "pastas", "pita", "pitta", "rusk", "rusks",
                    // Lauf 8 (R6): "penne" und "naan" nur ganz.
                    "penne", "naan", "naans",
                    // Lauf 9 (T8): Biersorten (Ingwer-Ale unten; polnisch "ale" heißt "aber", unten).
                    "lager", "lagers", "ale", "ales", "stout", "stouts"],
            // Grieß aus Mais, Reis oder Hirse ist glutenfrei; Emmentaler ist Käse, kein Emmer; Maltit ist ein Zuckeraustauschstoff.
            // Reihenfolge zählt: "glutenfreies Brot" muss vor "glutenfrei" entfernt werden, "Buchweizennudeln" vor "Buchweizen".
            excluded: ["rice noodle", "glass noodle", "cellophane noodle", "mung bean noodle", "bean noodle", "konjac noodle",
                       "shirataki noodle", "kelp noodle", "zucchini noodle", "vegetable noodle", "sweet potato noodle",
                       // Lauf 13 (Z4): ausdrücklich glutenfreie Buchweizennudeln und Soba bleiben ohne Befund (vor
                       // "glutenfrei"); sonst sind Buchweizennudeln und Soba "möglich" (`unsureDespite`, `unsure`).
                       "glutenfreie buchweizennudel", "glutenfreien buchweizennudel", "gluten free buckwheat noodle",
                       "glutenfreie soba", "glutenfreien soba", "gluten free soba",
                       "buckwheat noodle", "tofu noodle", "gluten free noodle",
                       // Lauf 12 (Randfall): Ramen aus Reis, Konjak oder ausdrücklich glutenfrei (vor "glutenfrei").
                       "rice ramen", "reis ramen", "reisramen", "konjac ramen", "konjak ramen", "shirataki ramen",
                       "gluten free ramen", "glutenfreie ramen", "glutenfreien ramen",
                       // Italienisch "farina" heißt Mehl allgemein: nur Mehl aus Weizen zählt.
                       "farina di riso", "farina di mais", "farina di ceci", "farina di castagne", "farina di mandorle",
                       "farina di cocco", "farina di grano saraceno", "farina di soia", "farina di lupini", "farina di patate",
                       "farina di lenticchie", "farina di piselli", "farina di quinoa", "farina di miglio", "farina di sorgo",
                       "farina di tapioca", "farina di semi", "farina di carrube", "farina di nocciole", "farina di canapa",
                       "farina di amaranto", "farina di teff", "farina di manioca", "farina di fave",
                       "reisnudel", "reisbandnudel", "glasnudel", "maisnudel", "linsennudel", "kichererbsennudel", "erbsennudel",
                       "bohnennudel", "mungbohnennudel", "konjaknudel", "shiratakinudel", "zucchininudel", "gemüsenudel",
                       "buchweizennudel", "hirsenudel", "quinoanudel", "kelpnudel", "glutenfreie nudel", "glutenfreien nudel",
                       // Ingwer- und Wurzelbier sind Limonaden; Maltol (E 636) ist ein Aromastoff, kein Malz.
                       "ginger beer", "root beer", "maltol",
                       "glutenfreies brot", "glutenfreiem brot", "glutenfreie brote", "gluten free bread", "brotgewürz",
                       "bread spice", "breadfruit", "bread spread",
                       "buchweizen", "buckwheat", "glutenfrei", "maltodextrin", "maltose", "malzzucker frei",
                       "maisgrieß", "maisgriess", "reisgrieß", "reisgriess", "hirsegrieß", "hirsegriess",
                       "emmentaler", "emmental", "maltitol", "maltit",
                       // Lauf 3 (G4): Schmalz ist Fett, kein Malz; "feinkörnig" enthält kein Einkorn.
                       "schmalz", "feinkörnig", "feinkoernig",
                       // Lauf 6 (M5): Ingwerbier ist Limonade; Bierschinken und Bierwurst sind Wurst (ohne Bier);
                       // Reis-, Mais- und Hirsewaffeln, Reiskekse und Reisoblaten sind aus Reis, Mais oder Hirse.
                       "ingwerbier", "bierschinken", "bierwurst", "reiswaffel", "maiswaffel", "hirsewaffel",
                       "rice waffle", "corn waffle", "reiskeks", "reisoblate", "rice wafer",
                       // Lauf 7 (Q7): "pasta" heißt in mehreren Sprachen auch "Paste" (Kakaomasse, Nuss-, Tomatenmark);
                       // das Getreide dahinter ("pasta di semola di grano duro", "pasta z mąki pszennej") prüft weiter.
                       // Lauf 8 (R6): "pasta d'…" nur vor einem Vokal ("pasta d'arachidi"), sonst fiel "pasta dough" weg.
                       "pasta di", "pasta de", "pasta d a", "pasta d e", "pasta d i", "pasta d o", "pasta z", "pasta van",
                       "pasta pomidorow", "pasta sezamow",
                       // Lauf 8 (R8): polnische Aufstriche und Pasten ("pasta jajeczna" ist Eiaufstrich).
                       "pasta jajeczn", "pasta warzywn", "pasta wasabi", "pasta harissa", "pasta tahini", "pasta paprykow",
                       "pasta rybn", "pasta kanapkow", "pasta chili",
                       // Lauf 8 (R8): Wild auf Französisch ("fond de gibier"), kein Bier; glutenfreies Mehl.
                       "gibier", "gluten free plain flour", "gluten free self raising",
                       "pasta kakaow", "pasta orzechow", "pasta curry", "pasta miso", "pasta sauce", "pasta seasoning",
                       "rice pasta", "corn pasta", "lentil pasta", "chickpea pasta", "pea pasta", "bean pasta",
                       "quinoa pasta", "konjac pasta", "gluten free pasta", "gluten free cookie", "gluten free biscuit",
                       "gluten free cracker", "gluten free pastry", "gluten free dough", "rice cracker", "corn cracker",
                       // Lauf 9 (T8): Ginger Ale ist Limonade; polnisch "ale może", "ale nie" … heißt "aber".
                       "ginger ale", "ale moze", "ale moga", "ale nie", "ale bez", "ale tez", "ale takze", "ale rowniez",
                       // Lauf 13 (Z4): polnisch "sobą" ("mit sich") ist kein Soba.
                       "ze soba", "przed soba", "miedzy soba", "za soba", "pod soba", "nad soba"],
            unsureDespite: ["buchweizennudel", "buchweizen nudel", "buckwheat noodle"],
            // Lauf 13 (Z4): Soba sind meist Buchweizen mit Weizenmehl; nur als ganzes Wort.
            unsureExact: ["soba"]
        ),
        .crustaceans: Entry(
            anywhere: ["garnele", "krabbe", "krebs", "hummer", "languste", "scampi", "shrimp", "crevette", "flusskrebs", "krill",
                       "schalentier", "kaisergranat",
                       // Lauf 7 (Q5): auch "Langustinen" und "Krustentierextrakt".
                       "krustentier", "langust"],
            wordStart: ["prawn", "shrimp", "crab", "lobster", "crayfish", "langoustine", "krill", "crustacean", "shellfish",
                        // Lauf 5 (K4).
                        "crawfish"],
            // Lauf 7 (Q3): Meeresfrüchte können Krebs- und Weichtiere sein, darum "möglich".
            unsure: AllergenTable.seafood,
            // Lauf 3 (G4): Zierapfel.
            excluded: ["crab apple", "crabapple"]
        ),
        .eggs: Entry(
            anywhere: ["eier", "eigelb", "eidotter", "eiklar", "eipulver", "vollei", "hühnerei", "ovalbumin", "lysozym", "mayonnaise",
                       "trockenei", "flüssigei", "frischei", "eischnee", "eiprodukt", "e1105", "rührei", "baiser", "eischaum", "aioli",
                       // Lauf 4 (N4).
                       "spiegelei", "eiprotein", "ovoalbumin",
                       // Lauf 7 (Q6): einzeln, nicht "-ei" allgemein (sonst "Brei", "Bäckerei", "Partei").
                       "freilandei", "bodenhaltungsei", "wachtelei", "gänseei", "entenei", "eibestandteil", "eimasse"],
            wordStart: ["egg", "albumen", "albumin", "ovalbumin", "lysozyme", "mayonnaise", "meringue",
                        // Lauf 7: Eigelb-Soßen.
                        "yolk", "hollandaise", "béarnaise"],
            exact: ["ei", "mayo"],
            // "Eiweiß" allein kann Hühnereiweiß oder allgemein Protein heißen.
            // Schweizer Schreibung mit ss.
            unsure: ["eiweiß", "eiweiss"],
            excluded: ["milcheiweiß", "molkeneiweiß", "sojaeiweiß", "weizeneiweiß", "erbseneiweiß", "pflanzeneiweiß",
                       "reiseiweiß", "milcheiweiss", "molkeneiweiss", "sojaeiweiss", "weizeneiweiss", "erbseneiweiss",
                       "pflanzeneiweiss", "reiseiweiss", "eggplant",
                       // Milcheiweiß, kein Hühnerei.
                       "lactalbumin", "laktalbumin", "milchalbumin",
                       // Lauf 3 (G4): Eierschwammerl und Eierschwämme sind Pfifferlinge; vegane Mayo ist ohne Ei.
                       "eierschwamm", "vegan mayo", "vegane mayo", "mayo vegan",
                       // Lauf 4 (N5): "aus freier Haltung" enthält "eier" (Wörter auf "-frei" und "egg free" fallen über
                       // `Detector.withoutNegations` weg).
                       "freier", "eggfree", "vegane mayonnaise", "vegan mayonnaise",
                       // Lauf 5 (K5): pflanzlicher Ei-Ersatz. "egg substitute" bleibt ein Treffer (oft aus Eiklar).
                       "eiersatz", "egg replacer",
                       // Lauf 6 (M6): weiteres pflanzliches Eiweiß (Lupine prüft das Hauptallergen Lupinen).
                       "lupineneiweiß", "lupineneiweiss", "kartoffeleiweiß", "kartoffeleiweiss",
                       "hanfeiweiß", "hanfeiweiss", "hafereiweiß", "hafereiweiss", "bohneneiweiß", "bohneneiweiss",
                       "linseneiweiß", "linseneiweiss", "ackerbohneneiweiß", "ackerbohneneiweiss",
                       // Lauf 8 (R8): Aubergine (Eierfrucht) und eine Pflaumensorte.
                       "eierfrucht", "eierpflaume"]
        ),
        .fish: Entry(
            anywhere: ["fisch", "lachs", "thunfisch", "sardelle", "sardine", "kabeljau", "dorsch", "hering", "makrele",
                       "forelle", "seelachs", "anchovis", "surimi", "fischsoße", "fischsauce",
                       "seehecht", "pangasius", "zander", "rotbarsch", "scholle", "tilapia",
                       // Lauf 3 (G3).
                       "matjes", "heilbutt", "karpfen", "barsch", "dorade", "sprotte", "kaviar", "welsfilet",
                       // Lauf 4 (N4). "Aal" und "Rogen" nur als ganzes Wort (unten), "Räucheraal" auch zusammengesetzt.
                       "hecht", "saibling", "steinbutt", "seeteufel", "brasse", "katsuobushi", "räucheraal", "seehasenrogen",
                       // Lauf 7 (Q9).
                       "seezunge", "pollack", "wittling", "rotzunge", "bückling", "taramasalata"],
            // "cod" nur als ganzes Wort, damit "Codex" kein Fisch ist.
            wordStart: ["fish", "salmon", "tuna", "anchov", "sardine", "codfish", "haddock", "mackerel", "herring", "trout", "pollock",
                        "bonito", "halibut", "sea bass", "seabass", "plaice", "catfish", "caviar", "dover sole", "lemon sole",
                        "sole fillet", "fillet of sole", "fillets of sole",
                        // Lauf 5 (K4): Worcestershiresauce enthält Sardellen.
                        "swordfish", "monkfish", "whitefish", "worcestershire", "worcester sauce",
                        // Lauf 6 (M5): Breitlinge und Sprotten.
                        "whitebait", "sprat",
                        // Lauf 7 (Q9). "Köhler" nur am Wortanfang ("Köhlerfilet").
                        "köhler", "pilchard", "whiting", "snapper", "sea bream", "bream", "turbot", "shark", "dashi",
                        "caesar dressing", "caesar sauce", "tarama",
                        // Lauf 8 (R6): in einem Wort.
                        "worcestersauce", "worcestersoße",
                        // Lauf 9 (T8): Räucherhering.
                        "kipper"],
            // "Wels" und "carp" nur als ganzes Wort ("Carpaccio"); "sole" allein nicht (italienisch "Sonne").
            // Lauf 7 (Q9): kurze Wörter nur ganz ("perch" nicht in "perchance", "roe" nicht in "Roemer").
            exact: ["cod", "hake", "wels", "welse", "carp", "aal", "aale", "rogen",
                    "eel", "eels", "coley", "perch", "pike", "skate", "mullet", "mullets", "roe",
                    // Lauf 9 (T8): Pangasius.
                    "basa"],
            // Lachsschinken ist Schweinefleisch; Auberginen- und Linsen-"Kaviar" und Kaviarlinsen sind Gemüse.
            excluded: ["tintenfisch", "fischfrei", "lachsschinken", "auberginenkaviar", "auberginen kaviar", "linsenkaviar",
                       "kaviarlinse", "eggplant caviar", "aubergine caviar", "lentil caviar", "caviar lentil",
                       // Lauf 7 (Q9): Dashi aus Kombu oder Shiitake ist ohne Fisch.
                       "kombu dashi", "shiitake dashi", "vegan dashi", "kelp dashi",
                       // Lauf 7 (Q9): Kaffeesorte, kein Hecht.
                       "pike place",
                       // Lauf 8 (R8): Reh, kein Rogen.
                       "roe deer"]
        ),
        .peanuts: Entry(
            anywhere: ["erdnuss", "erdnüsse", "arachis"],
            wordStart: ["peanut", "groundnut", "ground nut", "arachis", "monkey nut"],
            // Lauf 4 (N5): Arachidonsäure ist eine Fettsäure, keine Erdnuss.
            excluded: ["arachidon"]
        ),
        .soy: Entry(
            anywhere: ["soja", "tofu", "edamame", "tempeh", "sojalecithin",
                       // Lauf 7 (Q10).
                       "okara", "bohnenquark"],
            wordStart: ["soy", "soya", "tofu", "edamame", "miso", "tempeh", "shoyu", "tamari", "natto",
                        // Lauf 7 (Q10): texturiertes Pflanzenprotein ist fast immer Soja.
                        "bean curd", "textured vegetable protein", "texturized vegetable protein", "textured soy"],
            exact: ["miso", "natto", "yuba", "tvp"],
            unsure: ["lecithin", "e322", "e 322"],
            // Lauf 3 (G4): Tamarinde ist eine Frucht, kein Tamari.
            excluded: ["sonnenblumenlecithin", "rapslecithin", "sunflower lecithin", "rapeseed lecithin",
                       "tamarind",
                       // Lauf 8 (R8): Baumtomate.
                       "tamarillo"]
        ),
        .milk: Entry(
            anywhere: ["milch", "butter", "sahne", "rahm", "käse", "quark", "joghurt", "jogurt", "molke", "kasein", "casein",
                       "laktose", "lactose", "ghee", "schmand", "kefir", "mascarpone", "ricotta", "mozzarella", "parmesan",
                       "topfen", "schlagobers", "kaffeeobers", "emmentaler", "gouda", "edamer", "feta", "pecorino",
                       "grana padano", "cheddar", "crème fraîche", "skyr", "halloumi", "paneer", "lactalbumin", "laktalbumin",
                       // Lauf 3 (G3).
                       "camembert", "raclette",
                       // Lauf 5 (K4): Molkenprotein.
                       "laktoglobulin", "lactoglobulin",
                       // Lauf 4 (N4).
                       "gorgonzola", "roquefort", "provolone", "manchego", "gruyère", "appenzeller", "tilsiter", "harzer",
                       "eiscreme", "béchamel",
                       // Lauf 7 (Q8): weiße Schokolade in den acht Sprachen, Stracciatella, Labneh.
                       "weiße schokolade", "weißer schokolade", "weisse schokolade", "weisser schokolade",
                       "white chocolate", "white choc", "cioccolato bianco", "chocolat blanc", "chocolate blanco",
                       "chocolate branco", "witte chocolade", "witte chocola", "biała czekolada", "białej czekolady",
                       "biala czekolada", "bialej czekolady", "stracciatella", "labneh", "labne",
                       // Lauf 8 (R6): Käsesorten.
                       "leerdammer", "maasdam", "limburger",
                       // Lauf 18 (G4): englische Wörter in einem Wort ("wholemilk powder", "goatmilk"); "milk" und "cream"
                       // suchen sonst nur am Wortanfang. Pflanzendrinks ("oatmilk", "coconutmilk") enthalten keins davon.
                       "wholemilk", "skimmilk", "skimmedmilk", "goatmilk", "goatsmilk", "cowmilk", "cowsmilk", "sheepmilk",
                       "sheepsmilk", "buffalomilk", "fullcreammilk", "nonfatmilk", "drymilk", "powderedmilk", "condensedmilk",
                       "evaporatedmilk", "icecream", "sourcream", "goatcheese", "goatscheese", "cottagecheese"],
            wordStart: ["milk", "butter", "cream", "cheese", "yogurt", "yoghurt", "whey", "casein", "lactose", "ghee", "curd", "dairy",
                        "custard", "emmental",
                        // Lauf 7 (Q8): "lassi" nur am Wortanfang ("classic").
                        "ayran", "lassi",
                        // Lauf 9 (T8): englische Käsesorten ("Leicester", "Gloucester" allein sind Städte).
                        "stilton", "wensleydale", "red leicester", "double gloucester"],
            // Lauf 9 (T8): "Edam" nur ganz ("Edamame" ist Soja).
            exact: ["obers", "brie", "edam"],
            excluded: ["kokosmilch", "mandelmilch", "hafermilch", "sojamilch", "reismilch", "milchsäure", "kakaobutter",
                       "erdnussbutter", "sheabutter", "coconut milk", "almond milk", "oat milk", "soy milk", "rice milk",
                       "cocoa butter", "peanut butter", "shea butter", "cream of tartar", "bean curd", "butternut", "laktosefrei",
                       // Lauf 5 (K1): "milk free", "dairy free", "lactose free" stehen nicht mehr hier, sie fallen über
                       // `Detector.withoutNegations` je Abschnitt weg; als Ausnahme schluckten sie "milk free of additives".
                       "milchfrei",
                       // Pflanzliche Zutaten mit Milch-Wörtern im Namen; Leber- und Fleischkäse ist Brät, kein Käse.
                       "kokosnussmilch", "kokossahne", "hafersahne", "sojasahne", "sojajoghurt", "kokosjoghurt",
                       "butterbohne", "butter bean", "coconut cream", "leberkäse", "fleischkäse",
                       // Prüfrunde 26.12., Lauf 2 (F6): weitere pflanzliche Zutaten und Pilze.
                       "kokosnusssahne", "kokosnussjoghurt", "cashewmilch", "cashewjoghurt", "cashewsahne", "sojajogurt",
                       "kokosjogurt", "erbsenmilch", "dinkelmilch", "hanfmilch", "mangobutter", "butterpilz",
                       // Englische Fassung je Zutat (match_en): pflanzliche Drinks und Nussmuse.
                       "cashew milk", "hazelnut milk", "pea milk", "coconut yogurt", "coconut yoghurt", "soy yogurt",
                       "soy yoghurt", "oat cream", "soy cream", "almond butter", "cashew butter", "hazelnut butter",
                       "nut butter", "mango butter", "coconut butter", "creamed coconut",
                       // Lauf 3 (G4): Wasserkefir ist Zuckerwasser, Schmetterlingserbse eine Blüte; Puddingpulver und
                       // Custard-Apfel enthalten keine Milch.
                       "wasserkefir", "water kefir", "butterfly", "custard powder", "custard apple",
                       // Lauf 4 (N5): Galaktose ist ein Zucker, kein Milchbestandteil im Sinn der Liste. "non-dairy" fällt über
                       // `Detector.withoutNegations` weg; ein "non-dairy creamer" bleibt über "creamer" Milch (oft mit Caseinat).
                       "galactos", "galaktos", "nondairy",
                       // Lauf 5 (K5): Butternuss- und Buttercup-Kürbis.
                       "butternuss", "buttercup",
                       // Lauf 6 (M6): Mariendistel; Butterscotch-Aroma ist ein Aroma (Butterscotch allein bleibt Milch).
                       "milk thistle", "butterscotch aroma", "butterscotch flavour", "butterscotch flavor",
                       "butterscotch flavouring", "butterscotch flavoring",
                       // Lauf 7 (P2): Buttersalat (Kopfsalat) ist Salat.
                       "butterhead", "buttersalat", "butterkopfsalat",
                       // Lauf 8 (R8): Bohnenquark ist Tofu (Soja prüft das eigene Allergen); Butterbirne ist eine Birne.
                       "bohnenquark", "sojaquark", "butterbirne"],
            overrides: AllergenTable.milkChocolate
        ),
        .nuts: Entry(
            anywhere: ["haselnuss", "walnuss", "mandel", "cashew", "pekannuss", "paranuss", "pistazie", "macadamia", "nougat",
                       "nugat", "marzipan", "krokant", "praline", "schalenfrüchte", "nüsse", "nuss",
                       // Lauf 7 (Q10): Mandelcreme, Mandelgebäck.
                       "frangipane", "florentiner",
                       // Lauf 8 (R4): "Pekankerne".
                       "pekan"],
            wordStart: ["almond", "hazelnut", "walnut", "cashew", "pecan", "brazil nut", "pistachio", "macadamia", "tree nut",
                        "praline", "marzipan", "nougat", "gianduja",
                        // Lauf 5 (K4): Haselnüsse.
                        "filbert",
                        // Lauf 7 (Q10). Englisch "florentine" nicht: "eggs florentine" ist Spinat.
                        "amaretti"],
            exact: ["nut", "nuts"],
            // Lauf 12 (Randfall): Pesto enthält oft Cashewkerne statt (oder neben) Pinienkernen: "möglich".
            unsure: ["pesto"],
            // Erdmandeln (Tigernüsse) sind Knollen, keine Schalenfrüchte; Nussschinken ist Schweinefleisch.
            excluded: ["erdnuss", "erdnüsse", "muskatnuss", "kokosnuss", "nussfrei", "peanut", "coconut", "nutmeg", "doughnut",
                       "butternut", "erdmandel", "tiger nut", "tigernuss", "tigernüsse", "nussschinken",
                       // Pinienkerne, Kolanüsse und Sheanüsse zählen nach EU-Recht nicht zu den Schalenfrüchten.
                       "pine nut", "kola nut", "shea nut", "ground nut",
                       // Lauf 5: "monkey nuts" sind Erdnüsse, Butternusskürbis ist ein Kürbis (K4, K5).
                       "monkey nut", "butternuss"]
        ),
        .celery: Entry(
            anywhere: ["sellerie"],
            wordStart: ["celery", "celeriac"],
            // Lauf 12 (Randfall): Gemüsebrühe und Suppengrün enthalten meist Sellerie, ohne dass er dasteht: "möglich".
            unsure: ["gemüsebrüh", "gemüsefond", "gemüsebouillon", "suppengrün", "vegetable stock", "vegetable broth",
                     "vegetable bouillon",
                     // Lauf 13 (Z5): Suppengemüse, Fleisch- und Hühnerbrühe, Mirepoix enthalten meist Sellerie.
                     "suppengemüse", "hühnerbrüh", "fleischbrüh", "rinderbrüh", "mirepoix", "chicken stock",
                     "chicken broth", "beef stock", "beef broth",
                     // Lauf 14 (AB3): Fonds aus Fleisch und Geflügel, Knochen- und Kraftbrühe, Hühnersuppe. Bewusst nicht
                     // "fond" allein (Fondant, Fondue, "fondente") und nicht Fischfond.
                     "hühnerfond", "geflügelfond", "rinderfond", "kalbsfond", "wildfond", "lammfond", "entenfond",
                     "bratenfond", "knochenbrüh", "kraftbrüh", "hühnersuppe", "chicken bouillon", "beef bouillon",
                     "bone broth", "chicken soup"]
        ),
        .mustard: Entry(
            anywhere: ["senf"],
            // Lauf 12 (Randfall): "Dijon" allein steht in Zutatenlisten für Dijon-Senf.
            wordStart: ["mustard", "dijon"]
        ),
        .sesame: Entry(
            anywhere: ["sesam", "tahin", "gomasio"],
            // Lauf 5 (K4): Hummus und Halva werden mit Tahin gemacht.
            // Lauf 7 (Q10): Gewürzmischungen mit Sesam ("Za'atar" wird zu "za atar").
            // Lauf 8 (R8): "Halwa" ist oft aus Karotten oder Grieß ("carrot halwa"), darum nur "möglich".
            wordStart: ["sesame", "tahini", "tahina", "hummus", "houmous", "halva", "halvah", "helva",
                        "za atar", "zaatar", "zatar", "zahtar", "dukka", "duqqa", "furikake",
                        // Lauf 9 (T8): Sesam im Süden der USA.
                        "benne seed"],
            unsure: ["halwa"]
        ),
        .sulphites: Entry(
            anywhere: ["sulfit", "schwefeldioxid", "disulfit", "geschwefelt", "e220", "e221", "e222", "e223", "e224", "e225",
                       "e226", "e227", "e228", "schweflig"],
            wordStart: ["sulphite", "sulfite", "sulphur dioxide", "sulfur dioxide", "metabisulphite", "metabisulfite",
                        "bisulphite", "bisulfite"],
            // Lauf 9 (T8): Schwefeldioxid als Formel.
            exact: ["so2"],
            // Lauf 3 (G4): "ungeschwefelt" heißt ohne Sulfit.
            excluded: ["ungeschwefelt", "nicht geschwefelt"]
        ),
        .lupin: Entry(
            anywhere: ["lupine", "lupinen"],
            wordStart: ["lupin"]
        ),
        .molluscs: Entry(
            anywhere: ["muschel", "auster", "tintenfisch", "kalmar", "calamari", "oktopus", "krake", "schnecke", "sepia", "weichtier"],
            wordStart: ["mussel", "oyster", "squid", "octopus", "clam", "scallop", "snail", "cuttlefish", "calamari", "mollusc",
                        "mollusk", "abalone", "whelk",
                        // Lauf 5 (K4).
                        "cockle",
                        // Lauf 9 (T8): Strandschnecken.
                        "winkle"],
            // Lauf 7 (Q3): Meeresfrüchte und Schalentiere (umgangssprachlich auch Muscheln) können Weichtiere sein.
            unsure: AllergenTable.seafood + ["schalentier", "shellfish"],
            // Austernpilze sind Pilze; Zimt- und Nussschnecken sind Gebäck, Schneckennudeln sind Nudeln. Austernsoße bleibt ein Treffer.
            excluded: ["austernpilz", "oyster mushroom", "zimtschnecke", "nussschnecke", "rosinenschnecke", "puddingschnecke",
                       "mohnschnecke", "schneckennudel", "nudelschnecke",
                       // Lauf 3 (G4): weiteres Gebäck.
                       "schokoschnecke", "schokoladenschnecke", "quarkschnecke", "vanilleschnecke", "kirschschnecke",
                       "apfelschnecke", "marzipanschnecke", "zuckerschnecke", "hefeschnecke", "blätterteigschnecke",
                       "pizzaschnecke", "käseschnecke", "schinkenschnecke", "kardamomschnecke", "nougatschnecke",
                       // Lauf 7 (P2): Austernseitlinge sind Pilze.
                       "austernseitling"]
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
                       "gerst", "haver", "griesmeel", "pszen", "jęczmie", "orkisz", "owsian",
                       // Lauf 4: Paniermehl auf Französisch, Spanisch, Italienisch, Niederländisch, Polnisch.
                       "chapelure", "pan rallado", "pane grattugiato", "bułka tarta", "bułki tartej",
                       // Lauf 5: Semmelbrösel auf Italienisch.
                       "pangrattato",
                       // Lauf 9 (T5): Paniermehl auf Niederländisch richtig geschrieben (vorher "paniermeel") und auf
                       // Portugiesisch; Malz auf Niederländisch ("mout" allein nur ganz, sonst steckt es in "moutarde").
                       "paneermeel", "pão ralado", "moutextract", "moutmeel", "moutazijn", "moutsiroop", "moutstroop"],
            wordStart: ["orzo", "owies", "owsa", "żyt", "słodu", "słodow", "slodu", "slodow", "kuskus", "kasza manna", "kaszy mannej",
                        "kaszka manna", "kaszki manny", "cuscús"],
            exact: ["blé", "orge", "grano", "słód", "slod", "mout"],
            // Buchweizen heißt in vielen Sprachen "schwarzer Weizen"; Maisgrieß ist glutenfrei; "ohne Gluten".
            // Spanisch "en grano" / "grano de café" heißt "ganze Körner, Bohnen" (Kaffee, Mais), kein Weizen (Lauf 3, G4).
            // Nur die spanischen Wendungen, nicht "grano de…" allgemein: sonst fiel auch italienisch "grano del/dell'…"
            // (Weizen) weg (Lauf 4, N4).
            excluded: ["en grano", "grano de cafe", "grano de maiz", "grano de cacao", "grano de soja", "grano de pimienta",
                       "grano de arroz", "grano de mostaza", "sarrasin", "blé noir", "trigo sarraceno", "grano saraceno", "trigo mourisco",
                       "boekweit", "gryka",
                       "gryczan", "granoturco", "granturco", "semoule de maïs", "sémola de maíz", "semola di mais",
                       "semola di riso", "semoule de riz", "sémola de arroz", "sans gluten", "sin gluten", "senza glutine",
                       "sem gluten", "glutenvrij", "bezglutenow", "bez glutenu"]
        ),
        .crustaceans: Entry(
            anywhere: ["crevette", "homar", "langoust", "écrevisse", "crustacé", "langost", "cangrejo", "bogavante", "gamber",
                       "granchi", "aragost", "crostace", "caranguej", "lagost", "garnal", "garnaal", "kreeft", "schaaldier",
                       "krewet", "skorupiak", "camarón", "camarão", "camarõe",
                       // Lauf 7 (Q11).
                       "mazzancolle", "canocchi", "cannocchi", "percebe", "centolla", "santola",
                       // Lauf 9 (T5): Garnelen auf Spanisch.
                       "quisquilla"],
            wordStart: ["gamba", "cigala", "astice", "krab"],
            // Lauf 7 (Q11): polnisch "rak" (Krebs) nur ganz ("Rakia", "Rakete").
            exact: ["rak", "raki", "raka", "raków", "rakow"]
        ),
        .eggs: Entry(
            anywhere: ["tuorl", "eigeel", "eidooier", "eipoeder", "żółtk", "zoltk", "jajeczn", "ovoprodu",
                       // Lauf 4 (N4): Eiklar-Eiweiß und Mayonnaise auf Portugiesisch, Italienisch, Spanisch, Polnisch.
                       "ovoalbumin", "maionese", "mayonesa", "mahonesa", "majonez", "kippenei", "lisozim",
                       // Lauf 9 (T5): Mayonnaise auf Niederländisch.
                       "mayonaise"],
            wordStart: ["œuf", "oeuf", "huevo", "uovo", "uova", "albume", "jaj"],
            exact: ["ovo", "ovos", "yema", "gema"],
            // Niederländisch "eiwit" ist wie "Eiweiß" offen (Hühnerei oder Protein).
            unsure: ["eiwit"],
            excluded: ["melkeiwit", "weieiwit", "sojaeiwit", "erwteneiwit", "tarwe eiwit", "tarweeiwit", "rijsteiwit",
                       "aardappeleiwit", "plantaardig eiwit", "maionese vegana", "mayonesa vegana", "majonez wegański",
                       "vegan mayonaise", "veganistische mayonaise", "plantaardige mayonaise"]
        ),
        .fish: Entry(
            anywhere: ["poisson", "saumon", "cabillaud", "morue", "maquereau", "hareng", "truite", "pescad", "bacalao", "anchoa", "sardina",
                       "caballa", "arenque", "trucha", "pesce", "acciug", "sgombro", "peixe", "salmão", "bacalhau", "sardinha",
                       "zalm", "tonijn", "ansjovis", "makreel", "makrel", "dorsz", "śledź", "łosoś", "tuńczyk", "tunczyk",
                       "sardynk", "pstrąg", "mintaj", "visolie", "vissaus", "visbouillon", "visfond",
                       // Lauf 4.
                       "caviale", "kaviaar", "koolvis", "lieu noir", "platija",
                       // Lauf 7 (Q9).
                       "boquerón", "nasello", "baccalà", "bottarga", "lubina", "branzino", "robalo", "zeebaars",
                       "lenguado", "linguado", "sogliol", "stoccafisso", "stokvis", "lieu jaune",
                       // Lauf 9 (T5): Pollack auf Spanisch.
                       "abadejo"],
            wordStart: ["thon", "atún", "atum", "tonno", "merlu", "anchois", "aringa", "trota", "truta", "cavala", "haring",
                        "losos", "ryb",
                        // Lauf 7 (Q9): "sole", "sola" und "bar" nur in Verbindungen ("Solanum", "Barbecue").
                        "filet de sole", "filets de sole", "filete de sola", "filetes de sola", "filet de bar",
                        "filets de bar", "bar de ligne", "filet de lieu", "filets de lieu", "tongfilet"],
            // "orata", "dorada", "dourada" nur ganz ("decorata"; "cebolla dorada" unten).
            exact: ["vis", "colin", "alici", "forel", "forellen", "heek",
                    // Lauf 7 (Q9): "lieu" nicht in "milieu"; "au lieu de", "lieu de fabrication" unten.
                    "lieu", "orata", "orate", "dorada", "dourada", "tong", "raie", "raya"],
            excluded: ["cebolla dorada", "cebollas doradas", "cebola dourada", "cebolas douradas", "au lieu", "lieu de fabrication",
                       "lieu de production", "lieu d origine", "lieu de conditionnement", "lieu d emballage",
                       // Lauf 8 (R8): Herkunftsangaben bei Fleisch; "dorada" heißt auch "golden" (Rosinen, Leinsamen).
                       "lieu d abattage", "lieu de naissance", "lieu d elevage", "lieu de transformation", "lieu de vente",
                       "patata dorada", "patatas doradas", "corteza dorada", "costra dorada", "miel dorada", "pasa dorada",
                       "pasas doradas", "manzana dorada", "manzanas doradas", "linaza dorada", "linhaça dourada",
                       "passas douradas", "batata dourada", "batatas douradas"]
        ),
        .peanuts: Entry(
            anywhere: ["arachid", "cacahuète", "cacahuate", "amendoim", "amendoin", "pinda", "aardnoot", "apennoot", "nocciolin",
                       // Lauf 4 (N4): Mehrzahl auf Niederländisch; "masło orzechowe" heißt auf Polnisch meist Erdnussbutter.
                       "aardnoten", "apennoten", "masło orzechowe", "masła orzechowego"],
            wordStart: ["orzeszki ziemn", "orzeszków ziemn", "orzeszkami ziemn", "orzechy ziemn", "orzechów ziemn"],
            // Arachidonsäure in allen Sprachen fällt über die Ausnahme "arachidon" der ersten Liste weg (Lauf 4, N5).
            exact: ["maní"]
        ),
        .soy: Entry(
            anywhere: ["soia"],
            wordStart: ["soj"],
            // Lauf 9 (T5): polnisch "soi" ("śladowe ilości soi", "lecytyna z soi").
            exact: ["soi"],
            unsure: ["lecitin", "lecytyn"],
            excluded: ["lecitina di girasole", "lécithine de tournesol", "lecitina de girasol", "lecitina de girassol",
                       "zonnebloemlecithine", "lecytyna słonecznikowa", "lecytyny słonecznikowej", "lécithine de colza",
                       "lecitina di colza"]
        ),
        .milk: Entry(
            anywhere: ["laitier", "lactos", "lacté", "babeurre", "fromage", "beurre", "crème fraîche", "crème liquide",
                       "crème entière", "crème légère", "crème épaisse", "crème de lait", "yaourt", "leche", "lácteo", "lactea",
                       "mantequilla", "queso", "requesón", "formaggio", "burrata", "parmigiano", "latticin", "lattier", "lattos",
                       "manteiga", "queijo", "iogurt", "laticín", "lacticín", "boter", "slagroom", "kaas", "zuivel",
                       // Lauf 8 (R7): "melk" nur am Wortanfang (unten), sonst steckt es in "Kümmelkörner", "Semmelknödel";
                       // niederländische Zusammensetzungen einzeln.
                       "magermelk", "volmelk", "karnemelk", "koemelk", "geitenmelk", "schapenmelk", "melkpoeder",
                       "melkchocola", "melkeiwit", "melkvet", "melksuiker", "melkbestand",
                       "weipoeder", "weiprote", "śmietan", "twaróg", "kazein", "laktoz", "serwatk", "maślank", "latticell",
                       // Lauf 4.
                       "requeij", "petit suisse",
                       // Lauf 9 (T5): italienische Mehrzahl ("formaggi").
                       "formaggi",
                       // Lauf 5: Quark auf Niederländisch.
                       "kwark"],
            wordStart: ["latte", "burro", "leite", "suero", "siero", "panna", "yogur", "mlek", "mlecz", "masł", "masl", "melk"],
            exact: ["lait", "nata", "natas", "wei", "room", "ser", "sera", "serem", "sery", "serek", "serki", "serka",
                    // Lauf 3 (G3): Sahne und Käse auf Französisch.
                    "crème", "crèmes", "comté"],
            // Pflanzendrinks, Kakao-, Karité- und Erdnussbutter; Milchsäure ist keine Milch.
            // "Crème" ohne Milch: Maronen-, Kokos-, Reis-, Soja- und Mandelcreme, Cassislikör, Pflanzencreme (Lauf 3).
            excluded: ["crème de marron", "crème de châtaigne", "crème de cassis", "crème de coco", "crème de riz", "crème de soja",
                       "crème d amande", "crème d avoine", "crème végétal", "crème de balsamique",
                       "lait de coco", "lait d amande", "lait de soja", "lait d avoine", "lait de riz", "beurre de cacao",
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
                       "masło orzechowe", "masło shea", "masło z orzeszków",
                       // Lauf 8 (R8): spanisch und portugiesisch "ser" heißt "sein" ("puede ser"), nur polnisch Käse.
                       "puede ser", "pueden ser", "pode ser", "podem ser", "debe ser", "deben ser", "deve ser", "devem ser",
                       // Lauf 9 (T5): Paniermehl auf Niederländisch, kein Paneer.
                       "paneermeel"]
        ),
        .nuts: Entry(
            anywhere: ["noisette", "amande", "cajou", "fruits à coque", "avellana", "almendr", "anacard", "nocciol", "mandorl",
                       "frutta a guscio", "amêndoa", "frutos de cáscara", "frutos secos", "frutos de casca rija",
                       "castanha do pará", "castanha do brasil", "castanha de caju", "hazelno", "walno", "paranoot", "migdał",
                       "migdal", "nerkowc", "pistac", "pacana", "gianduia",
                       // Lauf 4 (N4): Marzipan und Nougat aus Mandeln.
                       "marzapane", "mazapán", "marsepein", "marcepan", "massepain", "torrone", "turrón",
                       // Lauf 7 (Q10). "torrão de açúcar" ist ein Zuckerwürfel (unten).
                       "pralinat", "maçapão", "torrão", "torrões", "paranoten",
                       // Lauf 9 (T5): Schalenfrüchte auf Niederländisch (zwei Schreibweisen).
                       "schalenvrucht", "schaalvrucht"],
            wordStart: ["noix", "nuez", "nueces", "avelã", "noten", "orzech", "orzeszk"],
            exact: ["noce", "noci", "noz", "nozes", "noot", "caju"],
            excluded: ["noix de coco", "noix de muscade", "noix de kola", "nuez moscada", "nuez de coco", "nuez de kola",
                       "noce moscata", "noce di cocco", "noci di cocco", "noz moscada", "noz de coco", "nozes de coco",
                       "kokosnoot", "kokosnoten", "muskaatnoot", "muskaatnoten", "aardnoot", "aardnoten", "apennoot",
                       "apennoten", "nocciolin", "beurre noisette", "orzech kokosow", "orzechy kokosowe",
                       "orzecha kokosowego", "orzechów kokosowych", "orzeszki piniowe", "orzeszków piniowych",
                       // Erdnüsse auf Polnisch heißen "Erd-Nüsschen".
                       "orzeszki ziemne", "orzeszków ziemnych", "orzeszkami ziemnymi", "orzechy ziemne", "orzechów ziemnych",
                       "orzechy arachidowe", "orzechów arachidowych", "orzeszki arachidowe", "masło z orzeszków ziemnych",
                       "torrão de açúcar", "torrões de açúcar"]
        ),
        .celery: Entry(
            anywhere: ["sedano", "selder"],
            wordStart: ["celer", "seler"],
            exact: ["apio", "aipo"],
            // Lauf 14 (AB3): Hühner- und Fleischbrühen enthalten meist Sellerie: "möglich".
            unsure: ["bouillon de poulet", "bouillon de volaille", "fond de volaille", "fond de veau", "brodo di pollo",
                     "brodo di carne", "caldo de pollo", "caldo de carne", "caldo de galinha", "kippenbouillon",
                     "runderbouillon"],
            // Polnisch "rosół" (Brühe) nur als ganzes Wort, mit und ohne "ł" geschrieben.
            unsureExact: ["rosół", "rosol", "rosołu", "rosolu", "rosołowa", "rosolowa", "rosołowy", "rosolowy",
                          "rosołowe", "rosolowe"]
        ),
        .mustard: Entry(
            anywhere: ["moutard", "mostaz", "senape", "mostard", "mosterd", "gorczyc", "musztard"]
        ),
        .sesame: Entry(
            // Lauf 7 (Q10): spanisch "ajonjolí".
            anywhere: ["sezam", "gergelim", "ajonjol"]
        ),
        .sulphites: Entry(
            anywhere: ["solfit", "siarczyn", "sulfiet", "zwaveldioxide", "dwutlenek siarki", "dwutlenku siarki",
                       "anhydride sulfureux", "anhídrido sulfuroso", "anidride solforosa", "dioxyde de soufre",
                       "dióxido de azufre", "dióxido de enxofre", "biossido di zolfo",
                       // Lauf 9 (T5): Portugiesisch.
                       "anidrido sulfuroso"]
        ),
        .lupin: Entry(
            anywhere: ["altramuz", "altramuc", "tremoço"],
            wordStart: ["łubin"],
            exact: ["lubin"]
        ),
        .molluscs: Entry(
            anywhere: ["huître", "poulpe", "seiche", "escargot", "mollusq", "mejillón", "almeja", "caracol", "vieira", "molusc",
                       "mollusch", "ostric", "vongol", "capesant", "mexilh", "amêijoa", "mossel", "inktvis", "weekdier",
                       "jakobsschelp", "ostryg", "ośmiornic", "ślimak", "przegrzeb", "mięczak", "kałamarnic", "kalamarnic", "małż",
                       // Lauf 4.
                       "caracóis", "saint jacques",
                       // Lauf 7 (Q11).
                       "berberecho", "chipiron", "moscardin", "kokkel", "zeekat", "molho de ostra",
                       // Lauf 9 (T5): Portugiesisch und Französisch.
                       "berbigão", "berbigõe", "encornet", "pétoncle"],
            wordStart: ["calamar", "calmar", "cozz", "seppi", "lumac", "oester",
                        // Lauf 7 (Q11).
                        "palourde", "bulot", "navaja", "totan", "mątw"],
            // Lauf 5 (N4): portugiesisch "polvo" (Krake) als ganzes Wort; spanisch "en polvo", "polvo de/para" ist Pulver.
            // Lauf 9 (T5): "chocos" (Sepia, nicht "choco" = Schokolade), "coques" (Herzmuscheln; "fruits à coques" sind
            // Schalenfrüchte).
            exact: ["pulpo", "polpo", "lula", "lulas", "moule", "moules", "ostras", "slak", "slakken", "malze", "polvo",
                    "chocos", "coques"],
            excluded: ["oesterzwam", "oesterreich", "lumaconi", "en polvo", "polvo de", "polvo para",
                       "fruits à coques", "coques de cacao"]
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
    /// Wie `AllergenTable.Entry.overrides`: gilt trotz Ausnahme ("Kokosmilchschokolade").
    var overrides: [String] = []
    /// Alle sicheren Treffer dieses Hauptallergens zählen mit (Laktose: Käse, Butter, Mozzarella … – Lauf 4, N2).
    var allergen: Allergen? = nil
    /// Lauf 18 (G2): Wörter, hinter denen die Gruppe oft steckt, ohne dass es sicher ist (Fruchtsaft, Trockenfrüchte):
    /// nur "möglich", also "unklar – prüfen", nie eine Entwarnung.
    var unsure: [String] = []

    static let storagePrefix = "group:"

    /// Steckt die Gruppe sicher im Text?
    func matches(_ text: String) -> Bool {
        let hays = Detector.haystacks(text, excluded: Detector.keys(excluded))
        let keys = Detector.keys(terms)
        if hays.contains(where: { hay in keys.contains { hay.contains($0) } }) { return true }
        if Detector.containsOverride(Detector.keys(overrides), in: text) { return true }
        if let main = allergen, Detector.find(main, in: text)?.sure == true { return true }
        return false
    }

    /// Lauf 18 (G2): sicher (`.contains`), möglich (`.possible`, Wörter aus `unsure`) oder nicht gefunden (`nil`).
    /// Lauf 18 (G1): Ohne Fund wird wie bei `Detector.find` die Fassung ohne Trennstriche im Wort durchsucht ("Frucht-zucker").
    func status(in text: String) -> FindingStatus? {
        if let found = plainStatus(in: text) { return found }
        guard let joined = Detector.joinedWords(text) else { return nil }
        return plainStatus(in: joined)
    }

    private func plainStatus(in text: String) -> FindingStatus? {
        if matches(text) { return .contains }
        guard !unsure.isEmpty else { return nil }
        let hays = Detector.haystacks(text, excluded: Detector.keys(excluded))
        let keys = Detector.keys(unsure)
        return hays.contains(where: { hay in keys.contains { hay.contains($0) } }) ? .possible : nil
    }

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
            excluded: ["laktosefrei", "lactosefrei", "kokosmilch", "mandelmilch", "hafermilch", "sojamilch",
                       "reismilch", "milchsäure", "coconut milk", "almond milk", "oat milk", "soy milk", "rice milk",
                       "cream of tartar", "kokosnussmilch", "kokossahne", "kokosnusssahne", "hafersahne", "sojasahne",
                       "sojajoghurt", "kokosjoghurt", "cashewmilch", "cashewjoghurt", "coconut cream",
                       // Lauf 4 (N5): Galaktose enthält das Wort "lactose", ist aber keine.
                       "galactose", "galaktose"],
            overrides: AllergenTable.milkChocolate,
            // Lauf 4 (N2): Käse, Butter, Frischkäse, Mozzarella und alle anderen Milch-Decknamen (auch fremdsprachig)
            // enthalten Laktose. Ghee und Butterschmalz enthalten nur sehr wenig, zählen aber mit (lieber Treffer als Entwarnung).
            allergen: .milk
        ),
        IntoleranceGroup(
            id: "fructose", names: ["Fruktose", "Fructose", "Fructosa", "Fruttosio", "Frutose", "Fruktoza"],
            terms: ["fruktose", "fructose", "fruchtzucker", "invertzucker", "honig", "agavendicksaft", "agavensirup",
                    "apfeldicksaft", "birnendicksaft", "sorbit", "e420", "honey", "invert sugar", "agave",
                    // Lauf 18 (G2): Isoglukose ist Glukose-Fruktose-Sirup ("Glukose-Fruktose-Sirup" trifft schon "fruktose").
                    "isoglukose", "isoglucose", "fruit sugar"],
            // Lauf 18 (G2): "raising agent" (Backtriebmittel) enthält "raisin".
            excluded: ["raising"],
            // Lauf 18 (G2): Fruchtsüße, Obstsäfte, Dattelsirup und Trockenfrüchte enthalten oft viel Fruktose, die Menge
            // steht nicht da: "möglich" (Fach-Gegenlesen nötig, siehe UEBERGABE.md).
            unsure: ["fruchtsüße", "fruchtsüsse", "apfelsüße", "apfelsüsse", "fruchtsaft", "apfelsaft", "birnensaft",
                     "dattelsirup", "dattel", "trockenfrücht", "trockenobst", "dörrobst", "rosine", "sultanine",
                     "fruit juice", "apple juice", "pear juice", "fruit concentrate", "fruit sweetener", "date syrup",
                     "dried fruit", "raisin", "sultana"]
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
                    "Histamina (wskazówka)", "Histamine (aanwijzing)"],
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
    private static let eNumber = try? NSRegularExpression(pattern: "\\be (\\d{3,4}[a-z]?)\\b")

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
        let overrides: [Term]
        /// Ausnahmen in Abgleich-Schreibung.
        let excluded: [String]
        /// Lauf 13 (Z4): "möglich" trotz Ausnahme, und die Ausnahmen, die dafür weiter gelten.
        let unsureDespite: [Term]
        let despiteExcluded: [String]
        let unsureExact: [Term]

        init(_ entry: AllergenTable.Entry) {
            func terms(_ list: [String]) -> [Term] {
                list.map { Term(shown: $0, key: Detector.normalize($0)) }.filter { !$0.key.isEmpty }
            }
            anywhere = terms(entry.anywhere)
            wordStart = terms(entry.wordStart)
            exact = terms(entry.exact)
            unsure = terms(entry.unsure)
            overrides = terms(entry.overrides)
            let excludedKeys: [String] = Detector.keys(entry.excluded)
            excluded = excludedKeys
            let despite: [Term] = terms(entry.unsureDespite)
            unsureDespite = despite
            despiteExcluded = excludedKeys.filter { ex in !despite.contains { $0.key.contains(ex) } }
            unsureExact = terms(entry.unsureExact)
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
    /// Lauf 5 (K1): Ausnahmen und Verneinungen gelten nur innerhalb eines Abschnitts (`sections`: Komma, Klammer,
    /// Strichpunkt, Doppelpunkt …). Vorher lief die Verneinung über den ganzen Text, in dem Komma und Klammer schon
    /// Leerzeichen waren: In "Seasoning (salt, whey, free-flowing agent)" fiel "whey free" weg, eine falsche Entwarnung.
    static func haystacks(_ text: String, excluded: [String]) -> [String] {
        let joined = markingFreeCompounds(joiningHyphenated(expandingSuspendedHyphens(text), excluded: excluded))
        var plain = negationSections(joined)
        if plain.isEmpty { plain = ["  "] }
        var out = [plain]
        let folded = plain.map(foldedUmlauts)
        if folded != plain { out.append(folded) }
        return out.map { parts -> String in
            parts.map { original -> String in
                var hay = original
                for ex in excluded {
                    hay = hay.replacingOccurrences(of: ex, with: " ")
                    let foldedEx = foldedUmlauts(ex)
                    if foldedEx != ex { hay = hay.replacingOccurrences(of: foldedEx, with: " ") }
                }
                // Erst nach den Ausnahmen, damit "glutenfreies Brot" als Ganzes wegfällt und nicht "Brot" übrig bleibt.
                return withoutNegations(hay)
            }.joined()
        }
    }

    /// Lauf 7 (Q4): Ergänzungsstrich ("Erd- und Haselnüsse", "Erd-, Hasel- und Walnüsse", "Weich- und Krebstiere"):
    /// Jedes Wort mit Strich bekommt den Wortteil des letzten Worts ("Erdnüsse und Haselnüsse"). Der Wortteil kommt aus
    /// `compoundHeads` (längster passender); ohne bekannten Wortteil bleibt der Text, wie er ist.
    /// "Erd-" steht fast immer für Erdnüsse, auch vor einem anderen Wortteil ("Spuren von Erd- und Schalenfrüchten",
    /// "Erd- und anderen Schalenfrüchten").
    private static let suspendedChain = try? NSRegularExpression(
        pattern: #"((?:\p{L}+[\-\u2010\u2011\u2013]\s*(?:,\s*|\s*(?:und|oder|sowie|bzw\.?|and|or|&)\s+))+)"#
            + #"(?:(?:anderen|andere|weiteren|weitere|sonstigen|sonstige)\s+)?(\p{L}+)"#,
        options: [.caseInsensitive])
    private static let suspendedPart = try? NSRegularExpression(pattern: #"(\p{L}+)[\-\u2010\u2011\u2013]"#)

    /// Häufige Grundwörter am Ende deutscher Zusammensetzungen (klein geschrieben).
    static let compoundHeads: [String] = [
        "nüssen", "nüsse", "nuss", "nüsschen", "kernen", "kerne", "kern", "tieren", "tiere", "tier",
        "bestandteilen", "bestandteile", "bestandteil", "eiweiß", "eiweiss", "proteinen", "proteine", "protein",
        "mehlen", "mehle", "mehl", "milch", "pulver", "ölen", "öle", "öl", "fette", "fett", "zucker", "stärke",
        "extrakte", "extrakt", "erzeugnissen", "erzeugnisse", "erzeugnis", "produkten", "produkte", "produkt",
        "früchten", "früchte", "frucht", "samen", "saaten", "saat", "sirup", "käse", "butter", "sahne", "creme",
        "flocken", "grieß", "griess", "schrot", "kleie", "keime", "sprossen", "soße", "sauce", "paste", "mark", "muse",
        "mus", "aroma", "aromen", "schokolade", "stücke", "stücken", "splitter", "krokant", "püree", "saft", "brot",
        "brösel", "teig", "filet", "filets", "fleisch",
        // Lauf 8 (R1): "Erd- und Himbeeren", "Sauer- und Süßkirschen".
        "beeren", "beere", "kirschen", "kirsche"
    ]

    /// Lauf 8 (R1): Vor diesen Grundwörtern ist "Erd-" keine Erdnuss ("Erd- und Himbeeren" sind Erdbeeren).
    static let berryHeads: Set<String> = ["beeren", "beere", "kirschen", "kirsche"]

    /// Lauf 8 (R4): Wortteile, die vor "nuss" stehen ("Hasel- und Erdnusskerne" sind Haselnusskerne, nicht "Haselkerne").
    static let nutPrefixes: Set<String> = ["erd", "hasel", "wal", "pekan", "para", "baum", "macadamia", "cashew"]

    /// Lauf 9 (T2): Wortteile, die ohne bekanntes Grundwort für eine Nuss stehen ("Hasel- und Macadamiastückchen").
    static let nutOnlyPrefixes: Set<String> = ["hasel", "wal", "para"]

    /// Lauf 9 (T2): Grundwörter innerhalb des letzten Worts einer Ergänzungsstrich-Reihe (klein geschrieben).
    static let innerHeads: [String] = ["beer", "berr", "kirsch", "nuss", "nüss", "nuß", "tier"]

    /// Erstes inneres Grundwort im Wort (nicht am Anfang, mindestens zwei Buchstaben davor) und der Rest des Worts ab dort
    /// ("Himbeerstücke" → "beer", "beerstücke"); sonst `nil`.
    static func innerHead(of word: String) -> (head: String, rest: String)? {
        let lower = word.lowercased()
        guard lower.count == word.count else { return nil }
        var best: (head: String, rest: String, index: Int)? = nil
        for head in innerHeads {
            guard let range = lower.range(of: head) else { continue }
            let index = lower.distance(from: lower.startIndex, to: range.lowerBound)
            guard index >= 2 else { continue }
            if let current = best, current.index <= index { continue }
            best = (head: head, rest: String(word.dropFirst(index)), index: index)
        }
        return best.map { (head: $0.head, rest: $0.rest) }
    }

    static func expandingSuspendedHyphens(_ text: String) -> String {
        let hyphens: Set<Character> = ["-", "\u{2010}", "\u{2011}", "\u{2013}"]
        guard text.contains(where: { hyphens.contains($0) }), let chain = suspendedChain, let part = suspendedPart else { return text }
        let source = text as NSString
        let out = NSMutableString(string: text)
        let matches = chain.matches(in: text, range: NSRange(location: 0, length: source.length))
        for match in matches.reversed() {
            let last = source.substring(with: match.range(at: 2))
            let lower = last.lowercased()
            let fitting = compoundHeads.filter { lower.hasSuffix($0) && lower.count >= $0.count + 2 }
            let tail: String? = fitting.max(by: { $0.count < $1.count }).map { String(last.suffix($0.count)) }
            // Lauf 8 (R4), Lauf 9 (T2): Steht im letzten Wort ein inneres Grundwort (beere, kirsch, nuss, tier), bekommt
            // jedes Wort mit Strich den Rest ab dort ("Erd- und Himbeerstücke" → "Erdbeerstücke", "Sauer- und
            // Süßkirschsaft" → "Sauerkirschsaft", "Weich- und Krebstierextrakt" → "Weichtierextrakt"). Bei "nuss" nur
            // Nuss-Wortteile ("Hasel- und Erdnussgranulat" → "Haselnussgranulat"; "Pinien- und Erdnusskerne" bleiben
            // Pinienkerne).
            let inner = innerHead(of: last)
            let innerIsNut = inner.map { ["nuss", "nüss", "nuß"].contains($0.head) } ?? false
            let fragments = NSMutableString(string: source.substring(with: match.range(at: 1)))
            let pieces = part.matches(in: fragments as String, range: NSRange(location: 0, length: fragments.length))
            var changed = false
            for piece in pieces.reversed() {
                let word = fragments.substring(with: piece.range(at: 1))
                let lowerWord = word.lowercased()
                let peanut = lowerWord == "erd"
                let ending: String
                if let inner, innerIsNut, nutPrefixes.contains(lowerWord) {
                    ending = inner.rest
                } else if let inner, !innerIsNut {
                    ending = inner.rest
                } else if let tail, peanut, berryHeads.contains(tail.lowercased()) {
                    ending = tail
                } else if let tail, !peanut || tail.lowercased().hasPrefix("n") {
                    ending = tail
                } else if peanut {
                    ending = "nüsse"
                } else if nutOnlyPrefixes.contains(lowerWord) {
                    // Lauf 9 (T2): "Hasel-", "Wal-", "Para-" ohne bekanntes Grundwort sind Nüsse.
                    ending = "nuss"
                } else {
                    continue
                }
                fragments.replaceCharacters(in: piece.range, with: word + ending)
                changed = true
            }
            if changed { out.replaceCharacters(in: match.range(at: 1), with: fragments as String) }
        }
        return out as String
    }

    /// "free-…" als Wortverbindung ("free-flowing", "free-range", "free-roaming", "free-caught") ist keine Verneinung
    /// des Worts davor (Lauf 5, K1). Der Bindestrich ist nach `normalize` weg, darum wird "free-" vorher zu "free0 ":
    /// Das Wort danach bleibt ein eigenes Wort und wird weiter geprüft, "… free0" passt auf keine Verneinung.
    private static let freeCompound = try? NSRegularExpression(
        pattern: "\\bfree\\s*[\\-\\u2010\\u2011\\u2013\\u00AD]+\\s*(?=\\w)", options: [.caseInsensitive])

    static func markingFreeCompounds(_ text: String) -> String {
        guard let regex = freeCompound else { return text }
        let range = NSRange(text.startIndex..., in: text)
        return regex.stringByReplacingMatches(in: text, range: range, withTemplate: "free0 ")
    }

    /// Wörter nach "free", mit denen "free" keine Verneinung ist ("eggs free range", "milk free of additives",
    /// "salmon free swimming"). Im Zweifel bleibt das Wort davor ein Treffer (lieber ein Fehlalarm als eine Entwarnung).
    static let freeContinuations = ["range", "ranging", "run", "from", "of", "flowing", "flow", "roaming", "roam", "caught",
                                    "swimming", "living", "grazing", "standing", "farmed", "fed", "grown", "foraged",
                                    "raised", "fatty", "amino",
                                    // Lauf 7 (K1): "Skipjack tuna free school caught" (Thunfisch aus freien Schwärmen).
                                    "school", "schools"]

    /// Verneinungen in Abgleich-Schreibung (Lauf 4, N5): deutsche Wörter auf "-frei" ("glutenfreier", "eifrei",
    /// "Sardellenfreie"), englisch "… free" ("egg free", "nut free", nicht "free range") und "non …" ("non dairy").
    /// Nur das verneinte Wort zählt nicht; die übrigen Wörter der Zutat werden weiter geprüft ("zuckerfreie Milchschokolade"
    /// bleibt Milch, ein "non-dairy creamer" bleibt über "creamer" Milch). Läuft je Abschnitt (`haystacks`).
    private static let negations: [NSRegularExpression] = {
        let continuations: String = freeContinuations.joined(separator: "|")
        let english: String = "\\b\\w+ free\\b(?! (?:" + continuations + ")\\b)"
        // Lauf 8 (R5): auch "Glutenfreiheit".
        let patterns: [String] = ["\\b\\w+frei(?:heit|e|er|es|em|en)?\\b", english, "\\bnon \\w+"]
        return patterns.compactMap { try? NSRegularExpression(pattern: $0) }
    }()

    /// Lauf 6 (M2): Zweifel vor einer Verneinung ("Cannot guarantee nut free", "May not be nut free", "Nicht glutenfrei",
    /// "not milk free"). Danach ist "… frei" keine Entwarnung, sondern ein Hinweis auf das Allergen.
    /// Lauf 7 (M2-Rest): auch "Unable / Impossible to guarantee nut free", "unmöglich".
    private static let doubtWords: String = "not|cannot|cant|\\w+n t|no guarantee|nicht|kein\\w*|ohne garantie|ohne gewahr|never"
        + "|nie|unable|impossible|unmoglich"
    private static let doubt = try? NSRegularExpression(pattern: "\\b(?:" + doubtWords + ")\\b")

    /// Lauf 7 (M2-Rest): Zweifel hinter der Verneinung ("Nut free cannot be guaranteed", "Peanut free is not guaranteed",
    /// "Glutenfrei kann nicht garantiert werden"): Ein Wort für "zusichern" zusammen mit einem Zweifel hebt alle
    /// Verneinungen des Satzes auf. Ohne Zweifel ("guaranteed nut free") bleibt die Verneinung.
    /// Lauf 8 (R10): Der Zweifel muss bei der Zusicherung stehen (höchstens drei Wörter davor oder zwei danach), sonst
    /// hob "Guaranteed gluten free and not from concentrate" die Verneinung auf.
    /// Lauf 8 (R5): auch in den anderen Sprachen ("No se puede garantizar sin gluten", "Ne peut garantir sans gluten",
    /// "Glutenvrij kan niet worden gegarandeerd"); die kurzen Zweifel-Wörter ("no", "ne") nur bei einer Zusicherung.
    private static let guaranteeWords: String = "guarante\\w*|garant\\w*|\\w*garand\\w*|\\w*gwarant\\w*|gewahrleist\\w*"
        + "|zugesichert|zusichern|assured|ensured|warranted|promised|sichergestellt|ausgeschlossen|excluded|ruled out"
    private static let doubtedGuarantee: [NSRegularExpression] = {
        let doubts: String = "(?:" + doubtWords + "|no|non|ne|nao|niet|geen)"
        let guarantees: String = "(?:" + guaranteeWords + ")"
        let patterns: [String] = ["\\b" + doubts + "(?: \\w+){0,3} " + guarantees + "\\b",
                                  "\\b" + guarantees + "(?: \\w+){0,2} " + doubts + "\\b"]
        return patterns.compactMap { try? NSRegularExpression(pattern: $0) }
    }()

    /// Verneinungen hinter einem Zweifel: Das Allergen-Wort bleibt stehen ("nut free" → "nut", "glutenfreie" → "gluten").
    /// Lauf 8 (R5): auch "Nussfreiheit", "sin/sans/senza/sem/bez …", "glutenvrij", "bezglutenowy".
    private static let doubtedNegations: [NSRegularExpression] = {
        let patterns: [String] = ["\\b(\\w+?)frei(?:heit|e|er|es|em|en)?\\b", "\\b(\\w+) free\\b", "\\b(\\w+?)free\\b",
                                  "\\bnon (\\w+)", "\\b(?:sin|sans|senza|sem|bez) (\\w+)", "\\b(\\w+?)vrij\\b",
                                  "\\bbez(\\w{3,})"]
        return patterns.compactMap { try? NSRegularExpression(pattern: $0) }
    }()

    /// Hebt die Verneinungen hinter einem Zweifel auf (Text in Abgleich-Schreibung, ein Satz eines Abschnitts).
    static func undoingDoubtedNegations(_ normalized: String) -> String {
        let whole = NSRange(normalized.startIndex..., in: normalized)
        // Zweifel an der Zusicherung gilt für den ganzen Satz, auch vor dem Zweifel-Wort.
        if hasDoubtedGuarantee(normalized) {
            return undoingNegations(normalized)
        }
        guard let doubt,
              let first = doubt.firstMatch(in: normalized, range: whole),
              let range = Range(first.range, in: normalized) else { return normalized }
        let head = String(normalized[..<range.upperBound])
        return head + undoingNegations(String(normalized[range.upperBound...]))
    }

    /// Steht ein Zweifel bei einer Zusicherung ("nicht garantieren", "cannot guarantee")? Text in Abgleich-Schreibung.
    static func hasDoubtedGuarantee(_ normalized: String) -> Bool {
        let whole = NSRange(normalized.startIndex..., in: normalized)
        return doubtedGuarantee.contains(where: { $0.firstMatch(in: normalized, range: whole) != nil })
    }

    /// Lässt in einem Text das Allergen-Wort jeder Verneinung stehen ("nut free" → "nut").
    static func undoingNegations(_ text: String) -> String {
        var out = text
        for regex in doubtedNegations {
            out = regex.stringByReplacingMatches(in: out, range: NSRange(out.startIndex..., in: out), withTemplate: "$1")
        }
        return out
    }

    /// Satzende innerhalb eines Abschnitts ("Kein Zuckerzusatz. Glutenfrei." sind zwei Sätze): Ein Zweifel gilt nur im
    /// eigenen Satz. Punkt nur vor Leerzeichen oder am Ende, damit "1.5 %" ein Satz bleibt.
    private static let sentenceEnd = try? NSRegularExpression(pattern: "[.!?](?=\\s|$)")

    /// Wie `sections`, aber mit aufgehobenen Verneinungen hinter einem Zweifel (je Satz, Lauf 6, M2).
    /// Lauf 9 (T1): Erst in Sätze, dann in Abschnitte teilen. Ein Zweifel an der Zusicherung gilt im ganzen Satz, auch
    /// über ein Komma hinweg ("Wir können nicht garantieren, dass das Produkt glutenfrei ist"). Zweifel und Zusicherung
    /// müssen dafür im selben Abschnitt stehen ("Kein Zuckerzusatz, garantiert glutenfrei" bleibt eine Entwarnung).
    /// Satzgrenzen sind Punkt, Ausrufe- und Fragezeichen vor Leerzeichen oder am Ende, Zeilenumbruch und "|" (zwischen
    /// Original, Übersetzung und englischer Fassung).
    static func negationSections(_ text: String) -> [String] {
        let marks: Set<Character> = [",", ";", ":", "(", ")", "[", "]", "{", "}", "|", "/", "\u{2022}"]
        let marked = sentenceEnd?.stringByReplacingMatches(in: text, range: NSRange(text.startIndex..., in: text),
                                                           withTemplate: "\u{2029}") ?? text
        let sentences = marked.split(whereSeparator: { $0 == "\u{2029}" || $0 == "|" || $0.isNewline })
        var out: [String] = []
        for sentence in sentences {
            let parts: [String] = sentence.split(whereSeparator: { marks.contains($0) }).map { String($0) }
            let doubted = parts.contains { hasDoubtedGuarantee(normalize($0)) }
            for part in parts {
                var piece = undoingDoubtedNegations(normalize(part))
                if doubted { piece = undoingNegations(piece) }
                out.append(" " + normalize(piece) + " ")
            }
        }
        return out
    }

    /// Lauf 6 (M6): Herkunft in eigener Klammer direkt hinter Lecithin oder E 322 ("Lecithine (Sonnenblume)",
    /// "E 322 (Raps)"): Dann ist es nicht aus Soja. Nur wenn die Klammer allein diese Herkunft nennt;
    /// "Lecithine (Soja, Sonnenblume)" bleibt, ebenso ein Wort mit Soja ("Sojalecithin (Sonnenblume)").
    private static let settledLecithin = try? NSRegularExpression(
        pattern: "(e\\s?322|\\p{L}*l[eé]c[iy]th?[iy]n\\p{L}*)\\s*\\(\\s*(?:aus |from |de |di |van |z |of )?"
            + "(?:sonnenblume|sunflower|raps|rapeseed|canola|tournesol|colza|girasol|girassol|zonnebloem|słonecznik|slonecznik|rzepak)"
            + "\\p{L}*(?:\\s+l[eé]c\\p{L}*)?\\s*\\)",
        options: [.caseInsensitive])

    static func withoutSettledLecithin(_ text: String) -> String {
        guard let regex = settledLecithin else { return text }
        let source = text as NSString
        let out = NSMutableString(string: text)
        for match in regex.matches(in: text, range: NSRange(location: 0, length: source.length)).reversed() {
            let word = normalize(source.substring(with: match.range(at: 1)))
            if ["soj", "soy", "soia"].contains(where: { word.contains($0) }) { continue }
            out.replaceCharacters(in: match.range, with: " ")
        }
        return out as String
    }

    /// Entfernt die Verneinungen aus einem Text in Abgleich-Schreibung.
    static func withoutNegations(_ normalized: String) -> String {
        var text = normalized
        for regex in negations {
            let range = NSRange(text.startIndex..., in: text)
            text = regex.stringByReplacingMatches(in: text, range: range, withTemplate: " ")
        }
        return text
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

    /// Abschnitte einer Zutat zwischen Komma, Klammer, Strichpunkt, Doppelpunkt und Schrägstrich, in Abgleich-Schreibung:
    /// "Füllung (Kokosmilch, Schokolade)" sind drei Abschnitte, "coconut milk chocolate" einer.
    static func sections(_ text: String) -> [String] {
        let marks: Set<Character> = [",", ";", ":", "(", ")", "[", "]", "{", "}", "|", "/", "\u{2022}"]
        return text.split(whereSeparator: { marks.contains($0) }).map { " " + normalize(String($0)) + " " }
    }

    /// Bindestriche zwischen Wortteilen entfernt: "Reis-Milch-Schokolade" → "ReisMilchSchokolade" (Lauf 4, N6).
    static func dehyphenated(_ text: String) -> String {
        let hyphens: Set<Character> = ["-", "\u{2010}", "\u{2011}", "\u{2013}", "\u{00AD}"]
        return String(text.filter { !hyphens.contains($0) })
    }

    /// Abschnitte für die Wortverbindungen, die trotz Ausnahme gelten: wie gelesen und ohne Bindestriche, damit
    /// "Reis-Milch-Schokolade" und "Mandelmilch-Schokolade" wie "Reismilchschokolade" Milchschokolade sind (Lauf 4, N6).
    static func overrideSections(_ text: String) -> [String] {
        let plain = sections(text)
        let joined = dehyphenated(text)
        return joined == text ? plain : plain + sections(joined)
    }

    /// Steht eine der Wortverbindungen (schon in Abgleich-Schreibung) in einem Abschnitt?
    static func containsOverride(_ keys: [String], in text: String) -> Bool {
        let keys = keys.filter { !$0.isEmpty }
        guard !keys.isEmpty else { return false }
        let parts = overrideSections(text)
        return keys.contains { key in parts.contains { $0.contains(key) } }
    }

    /// Lauf 18 (G1): Trennstrich mitten im Wort, auch mit Zeilenumbruch ("Wei-zenmehl", "Sel-\nlerie", "Erd-Nüsse").
    /// Nur zwischen zwei Buchstaben und ohne Leerzeichen davor oder danach, damit der Ergänzungsstrich ("Erd- und
    /// Haselnüsse") bleibt. Nicht vor "free", "frei", "vrij" und nicht nach "non": "gluten-free" bleibt eine Verneinung.
    private static let wordHyphen = try? NSRegularExpression(
        pattern: #"(?<!\bnon)(?<=\p{L})[\-\u2010\u2011\u2013\u00AD](?:[ \t]*[\n\r\u2028][ \t]*)?(?=\p{L})(?!(?:fre[ei]|vrij))"#,
        options: [.caseInsensitive])

    /// Lauf 18 (G1): Text ohne Trennstriche im Wort ("Weizenmehl", "Sellerie", "ErdNüsse"); `nil`, wenn es keine gibt.
    static func joinedWords(_ text: String) -> String? {
        guard let regex = wordHyphen else { return nil }
        let joined = regex.stringByReplacingMatches(in: text, range: NSRange(text.startIndex..., in: text), withTemplate: "")
        return joined == text ? nil : joined
    }

    /// Sucht ein Allergen in einem Text. `nil` = nicht gefunden. Sichere Treffer zuerst, sonst unsichere.
    /// Lauf 18 (G1): Findet der Text wie gelesen nichts, wird die Fassung ohne Trennstriche im Wort durchsucht. Sie kommt
    /// nur dazu: Ein Ergebnis der ersten Fassung bleibt genau so ("buckwheat-noodles" bleibt "möglich").
    static func find(_ allergen: Allergen, in text: String) -> (term: String, sure: Bool)? {
        guard let entry = prepared[allergen] else { return nil }
        let text = allergen == .soy ? withoutSettledLecithin(text) : text
        if let found = search(entry, in: text) { return found }
        guard let joined = joinedWords(text) else { return nil }
        return search(entry, in: joined)
    }

    /// Die Suche selbst (eine Fassung des Texts).
    private static func search(_ entry: Prepared, in text: String) -> (term: String, sure: Bool)? {
        let hays = haystacks(text, excluded: entry.excluded)
        for hay in hays {
            if let term = entry.anywhere.first(where: { hay.contains($0.key) }) { return (term.shown, true) }
            if let term = entry.wordStart.first(where: { hay.contains(" " + $0.key) }) { return (term.shown, true) }
            if let term = entry.exact.first(where: { hay.contains(" " + $0.key + " ") }) { return (term.shown, true) }
        }
        if !entry.overrides.isEmpty {
            let parts = overrideSections(text)
            if let term = entry.overrides.first(where: { term in parts.contains { $0.contains(term.key) } }) { return (term.shown, true) }
        }
        for hay in hays {
            if let term = entry.unsure.first(where: { hay.contains($0.key) }) { return (term.shown, false) }
            if let term = entry.unsureExact.first(where: { hay.contains(" " + $0.key + " ") }) { return (term.shown, false) }
        }
        // Lauf 13 (Z4): "Buchweizennudeln" fallen sonst unter die Ausnahme "Buchweizen".
        if !entry.unsureDespite.isEmpty {
            for hay in haystacks(text, excluded: entry.despiteExcluded) {
                if let term = entry.unsureDespite.first(where: { hay.contains($0.key) }) { return (term.shown, false) }
            }
        }
        return nil
    }

    /// Grundform eines eigenen Eintrags ohne Mehrzahl- und Beugungsendung (Prüfrunde 26.12., Lauf 3, G1):
    /// "Zwiebeln" → "zwiebel", "Erdbeeren" → "erdbeer", "Kiwis" → "kiwi", "Tomatoes" → "tomato", "Strawberries" → "strawberr".
    /// Bleibt mindestens vier Buchstaben lang ("Mais" bleibt "mais"). Einträge aus mehreren Wörtern bleiben, wie sie sind.
    /// Lauf 4 (N1): Ist eine Endung zu lang für eine Grundform mit vier Buchstaben, wird die nächste versucht
    /// ("Rüben" → "rube", nicht "rub"); "Senfkörner" → "senfkorn".
    static func customStem(_ key: String) -> String {
        // "Chicken" ist keine Mehrzahl (und "Schnecken" wird auch ohne Kürzen gefunden).
        guard !key.contains(" "), !key.hasSuffix("cken") else { return key }
        if key.hasSuffix("ies") && key.count - 3 >= 5 { return String(key.dropLast(3)) }
        // Deutsche Mehrzahl mit Umlaut: "Körner" → "korn" (ohne Akzente geschrieben).
        if key.hasSuffix("korner") && key.count - 2 >= 4 { return String(key.dropLast(2)) }
        for ending in ["en", "es", "n", "e", "s"] where key.hasSuffix(ending) {
            let stem = String(key.dropLast(ending.count))
            // Englisch "-es" nur nach o, s, x, ch, sh ("tomatoes", "peaches"); sonst ist nur das "s" die Endung ("grapes").
            if ending == "es" && !["o", "s", "x", "ch", "sh"].contains(where: { stem.hasSuffix($0) }) { continue }
            // Deutsch "-n" nur nach e, l, r ("Zwiebeln", "Bananen").
            if ending == "n" && !["e", "l", "r"].contains(where: { stem.hasSuffix($0) }) { continue }
            if stem.count >= 4 { return stem }
        }
        if key.hasSuffix("y") && key.count - 1 >= 5 { return String(key.dropLast()) }
        return key
    }

    /// Lauf 7 (Q1, Q2): weitere Formen eines eigenen Eintrags (ein Wort, in Abgleich-Schreibung) in den anderen Sprachen
    /// der App. `stems` (ab fünf Buchstaben) zählen wie die Grundform auch in Zusammensetzungen, `words` (kürzer) nur als
    /// ganzes Wort. Beispiele: "pomodori" → "pomodoro", "pesche" → "pesca", "funghi" → "fungo", "mele" → "mela",
    /// "melocotones" → "melocoton", "limoes" → "limao", "tomaten" → "tomaat", "tomaat" → "tomat", "uien" → "ui",
    /// "truskawki" → "truskawek", "peas" → "pea".
    static func customForms(_ key: String) -> (stems: [String], words: [String]) {
        guard !key.contains(" "), key.count >= 3, key.allSatisfy({ $0.isLetter }) else { return ([], []) }
        var forms: [String] = []
        let chars: [Character] = Array(key)
        let count = chars.count
        let last = chars[count - 1]
        let body = String(chars.dropLast())
        func ends(_ suffix: String) -> Bool { key.hasSuffix(suffix) }
        func cut(_ n: Int) -> String { String(chars.dropLast(n)) }
        // Italienisch, Spanisch, Portugiesisch: Endvokal der Einzahl und Mehrzahl ("cipolla" / "cipolle", "pomodoro" / "pomodori").
        if count >= 4 {
            let swaps: [Character: [String]] = ["a": ["e"], "e": ["a", "i"], "o": ["i"], "i": ["o", "e"]]
            for vowel in swaps[last] ?? [] { forms.append(body + vowel) }
            // Polnisch auch "y" ("truskawki" / "truskawkowy" über den Stamm).
            if "aeioy".contains(last) && body.count >= 5 { forms.append(body) }
        } else if last == "a" {
            // Lauf 8 (R9): drei Buchstaben nur "-a" zu "-e" ("uva" / "uve"), als ganzes Wort.
            forms.append(body + "e")
        }
        // Lauf 9 (R9-Rest): italienische Verkleinerung kurzer Wörter ("uva" / "uvetta", "mela" / "meletta").
        if count <= 4 && (last == "a" || last == "o") { forms.append(body + "ett") }
        // Lauf 8 (R9): Italienisch "-cia/-gia" zu "-ce/-ge" und zurück ("arancia" / "arance").
        let palatals: [(String, String)] = [("cia", "ce"), ("gia", "ge")]
        for (singular, plural) in palatals {
            if ends(singular) && count >= 6 { forms.append(cut(3) + plural) }
            if ends(plural) && count >= 5 { forms.append(cut(2) + singular) }
        }
        // Lauf 8 (R9): Niederländisch "-f" zu "-ven" ("druif" / "druiven") und zurück.
        if last == "f" && count >= 4 { forms.append(body + "ven") }
        if ends("ven") && count >= 6 { forms.append(cut(3) + "f") }
        // Lauf 8 (R9): Polnisch "-ko" zu "-ek/-ka" ("jabłko" / "jabłek", "jabłka"), "-ew" zu "-wi" ("marchew" / "marchwi").
        if ends("ko") && count >= 5 { forms.append(contentsOf: [cut(2) + "ek", cut(2) + "ka"]) }
        if ends("ew") && count >= 5 { forms.append(cut(2) + "wi") }
        // Italienisch "-che/-chi" zu "-ca/-co" und zurück ("pesche" / "pesca", "funghi" / "fungo").
        let velars: [(String, String)] = [("che", "ca"), ("chi", "co"), ("ghe", "ga"), ("ghi", "go")]
        for (plural, singular) in velars {
            if ends(plural) && count >= 5 { forms.append(cut(3) + singular) }
            if ends(singular) && count >= 4 { forms.append(cut(2) + plural) }
        }
        // Mehrzahl aus der Einzahl nur als ganzes Wort ("wein" + "es" steckt sonst in "Rotweinessig").
        var wholeWords: [String] = []
        // Spanisch "-es" ("melocotones" / "melocotón", "nueces" / "nuez") und zurück.
        if ends("ces") && count >= 5 { forms.append(cut(3) + "z") }
        if ends("es") && count >= 6 { forms.append(cut(2)) }
        if "nlrd".contains(last) && count >= 4 { wholeWords.append(key + "es") }
        if last == "z" && count >= 4 { wholeWords.append(body + "ces") }
        // Portugiesisch "-ões/-ães/-ãos" zu "-ão" ("limões" / "limão") und "-ais/-éis" zu "-al/-el".
        for plural in ["oes", "aes", "aos"] where ends(plural) && count >= 5 { forms.append(cut(3) + "ao") }
        if ends("ao") && count >= 4 { wholeWords.append(contentsOf: ["oes", "aes", "aos"].map { cut(2) + $0 }) }
        let lateral: [(String, String)] = [("ais", "al"), ("eis", "el"), ("ois", "ol")]
        for (plural, singular) in lateral {
            if ends(plural) && count >= 5 { forms.append(cut(3) + singular) }
            if ends(singular) && count >= 4 { wholeWords.append(cut(2) + plural) }
        }
        // Niederländisch "-en" mit verdoppeltem Vokal ("tomaten" / "tomaat", "bananen" / "banaan", "uien" / "ui").
        let vowels: Set<Character> = ["a", "e", "i", "o", "u"]
        if ends("en") && count >= 4 {
            let stem: [Character] = Array(chars.dropLast(2))
            forms.append(String(stem))
            if stem.count >= 3, !vowels.contains(stem[stem.count - 1]), "aeou".contains(stem[stem.count - 2]),
               !vowels.contains(stem[stem.count - 3]) {
                forms.append(String(stem.dropLast()) + String(stem[stem.count - 2]) + String(stem[stem.count - 1]))
            }
        }
        if count >= 4, !vowels.contains(last), chars[count - 2] == chars[count - 3], "aeou".contains(chars[count - 2]) {
            let single = String(chars.dropLast(2)) + String(last)
            forms.append(single)
            wholeWords.append(single + "en")
        }
        // Polnisch "-ka/-ki" zu "-ek" ("truskawki" / "truskawek", "jabłka" / "jabłek").
        if (ends("ka") || ends("ki")) && count >= 5 { forms.append(cut(2) + "ek") }
        // Englisch kurze Grundform ("peas" → "pea", "figs" → "fig"), nicht "Reis", "Mais", "Haus".
        if count == 4 && last == "s" && !ends("ss") && !ends("is") && !ends("us") { forms.append(body) }
        var stems: [String] = []
        var words: [String] = []
        for form in forms where form != key && form.count >= 2 {
            if form.count >= 5 {
                if !stems.contains(form) { stems.append(form) }
            } else if !words.contains(form) {
                words.append(form)
            }
        }
        for form in wholeWords where form != key && !words.contains(form) { words.append(form) }
        return (stems, words)
    }

    /// Lauf 7 (Q1, hilfsweise): gleiche Grundform ab vier Buchstaben, danach im Eintrag und im Wort höchstens drei andere
    /// Buchstaben ("truskawki" / "truskawek"). Nur "möglich". Das Wort im Text hat mindestens fünf Buchstaben
    /// ("Cocoa" ist nicht spanisch "coco").
    static func sharesBase(_ key: String, in hay: String) -> Bool {
        guard !key.contains(" "), key.count >= 4 else { return false }
        let mine: [Character] = Array(key)
        for word in hay.split(separator: " ") where word.count >= 5 {
            let other: [Character] = Array(word)
            var common = 0
            while common < min(mine.count, other.count) && mine[common] == other[common] { common += 1 }
            if common >= 4 && mine.count - common <= 3 && other.count - common <= 3 { return true }
        }
        return false
    }

    /// Endungen, die ein eigener Eintrag am Wortende haben darf ("Goldkiwis", "Cocktailtomaten").
    static let customEndings = ["", "n", "en", "e", "s", "es", "er", "ern"]

    /// Alltagswörter, in denen die Grundform eines eigenen Eintrags steckt, ohne dass er gemeint ist
    /// ("Ananas" in "bananas", "Apfel" in "Granatapfel", "Wein" in "Wildschwein"). Werden vor der Suche entfernt.
    static let customClashes: [String: [String]] = [
        "anana": ["banana"], "apfel": ["granatapfel"], "appl": ["pineappl"], "reis": ["wassereis", "preis"],
        // Lauf 5 (K5): Kichererbsen sind keine Erbsen, Muskatnuss ist keine Nuss (die Schalenfrüchte prüft das Hauptallergen).
        "erbs": ["herbs", "kichererbs"], "nuss": ["muskatnuss"], "wein": ["schwein", "branntwein"], "hirs": ["hirsch"],
        // Lauf 6 (M1): nur die Rinden selbst, nicht "rinde" allgemein (das schluckte "Rinderbrühe", "Rinderhack").
        "rind": ["zimtrinde", "baumrinde", "kaserinde", "brotrinde", "eichenrinde", "weidenrinde", "orangenrinde",
                 "zitronenrinde", "chinarinde", "tamarind"],
        "huhner": ["huhnerei"],
        "lamm": ["flamm"], "peas": ["chickpea"],
        // Lauf 4 (N1): Fehlfreunde der kurzen Grundformen.
        "ente": ["rente", "mente", "lente", "tente", "zente", "nente", "al dente", "enteric", "gentechnik", "student"],
        "mango": ["mangold"], "honig": ["honigmelone"], "malz": ["schmalz"],
        "kohl": ["kohlensaure", "kohlenhydrat", "kohlendioxid"],
        "corn": ["acorn", "unicorn", "peppercorn", "tricorn", "capricorn", "cornichon"],
        "rice": ["licorice", "liquorice", "price", "avarice", "caprice"],
        // Lauf 7 (Q1): auch "lima beans" (Form "lima").
        "lime": ["sublime", "slime", "aliment", "lima bean", "limabohne"],
        "gin": ["ginger", "ginseng", "ginkgo", "gingko", "virgin", "vergin", "origin", "aubergin", "engine", "imagin", "begin",
                "margin"],
        "ham": ["hamburger", "hamburg", "champignon", "champin", "champagne", "schampus", "shampoo", "graham", "abraham",
                "chamomile", "hammel"],
        "tee": ["steel", "steep", "guarantee", "committee", "settee"],
        "rum": ["rumpsteak", "krume", "crum", "drum", "serum"],
        "nut": ["coconut", "butternut", "doughnut", "nutmeg"], "oat": ["coat", "boat", "goat", "float", "bloat"],
        "pea": ["chickpea", "spearmint", "peach", "peanut", "pear"], "pear": ["spearmint"],
        // Einträge in den anderen Sprachen der App (Honig, Salz, Tee, Birne, Knoblauch).
        "mel": ["caramel", "karamel", "melisse", "melone", "melon"], "sel": ["preisel"], "cha": ["sacchar", "rauch"],
        "pera": ["tempera"], "ajo": ["sojajog", "ajonjol"],
        // Lauf 8 (R9): Fehlfreunde am Wortanfang in anderen Sprachen (Apfel / Aubergine, Knoblauch / Sesam und
        // Hähnchenflügel, Pfirsich / Fisch).
        "mela": ["melanzan", "melagran", "melass", "melaz"], "ail": ["aile"],
        "pesca": ["pescad", "pescat", "zona de pesca", "pesca sostenible", "pesca extractiva", "metodo de pesca",
                  "arte de pesca", "de pesca"],
        // Lauf 7 (Q1): Fehlfreunde der Formen in anderen Sprachen ("Pesche" / "pesce", "Lime" / "lima beans",
        // "Chili" / "aus Chile") und der gleichen Grundform ("Schwein" / "Schweizer", "Chicken" / "chickpeas").
        "pesch": ["pesce", "pesci", "pescad", "pescat", "zona de pesca", "pesca sostenible", "pesca extractiva",
                  "metodo de pesca", "arte de pesca", "de pesca"],
        "chili": ["aus chile", "from chile", "in chile", "product of chile", "origen chile", "herkunft chile"],
        "schwein": ["schweiz"], "chicken": ["chickpea", "chicor", "chiche"], "zwiebel": ["zwieback"],
        "zucchini": ["zucchero"], "kaffe": ["kaffir"], "cocoa": ["coconut"], "coconut": ["cocoa"],
        // Lauf 9: Backtriebmittel ("raising agent"), keine Rosinen; Räucherhering und Kipferl, kein Huhn ("kip").
        "raisin": ["raising"], "kip": ["kipper", "kipferl"]
    ]

    /// Wie sicher steckt die Grundform im Text? `.contains`: ab fünf Buchstaben irgendwo im Wort ("Röstzwiebeln"), sonst
    /// am Wortanfang oder (ab vier Buchstaben) am Wortende mit Endung ("Zuckermais", "Bierhefe"). `.possible`: Grundform
    /// mit drei oder vier Buchstaben mitten in einer Zusammensetzung, nach mindestens drei Buchstaben ("Bierhefeextrakt",
    /// "Rotweinessig"); bei drei Buchstaben auch mit mindestens drei Buchstaben danach ("Grünteeextrakt", nicht
    /// "Kreuzkümmel" für "Mel") (Lauf 4, N1). Lieber "möglich" als eine Entwarnung; die offensichtlichen Fehlfreunde
    /// stehen in `customClashes`.
    static func customLevel(_ hay: String, stem: String) -> FindingStatus? {
        guard !stem.isEmpty else { return nil }
        let oneWord = !stem.contains(" ")
        if oneWord && stem.count >= 5 { return hay.contains(stem) ? .contains : nil }
        if hay.contains(" " + stem) { return .contains }
        guard oneWord, stem.count >= 3 else { return nil }
        if stem.count >= 4 && customEndings.contains(where: { hay.contains(stem + $0 + " ") }) { return .contains }
        let minAfter = stem.count == 3 ? 3 : 0
        let inside = wordContexts(of: stem, in: hay).contains { $0.before >= 3 && $0.after >= minAfter }
        return inside ? .possible : nil
    }

    /// Je Vorkommen von `part`: wie viele Buchstaben im selben Wort davor und danach stehen.
    static func wordContexts(of part: String, in hay: String) -> [(before: Int, after: Int)] {
        var out: [(before: Int, after: Int)] = []
        var start = hay.startIndex
        while start < hay.endIndex, let range = hay.range(of: part, range: start..<hay.endIndex) {
            let before = hay[hay.startIndex..<range.lowerBound].reversed().prefix(while: { $0 != " " }).count
            let after = hay[range.upperBound..<hay.endIndex].prefix(while: { $0 != " " }).count
            out.append((before: before, after: after))
            start = hay.index(after: range.lowerBound)
        }
        return out
    }

    /// Eigener Eintrag (z. B. "Kiwi") im Text: auch in Zusammensetzungen und in der Mehrzahl (Lauf 3, G1).
    /// `.contains` = sicher, `.possible` = Grundform mitten in einem Wort, `nil` = nicht gefunden.
    static func customStatus(_ entry: String, in text: String) -> FindingStatus? {
        if let group = IntoleranceGroup.group(for: entry) {
            // Lauf 18 (G2): Gruppen kennen auch "möglich" (Fruktose: Fruchtsaft, Trockenfrüchte).
            return group.status(in: text)
        }
        let key = normalize(entry)
        guard !key.isEmpty else { return nil }
        let stem = customStem(key)
        let clashes = customClashes[stem] ?? []
        let forms = customForms(key)
        var best: FindingStatus? = nil
        for original in haystacks(text, excluded: []) {
            var hay = original
            for word in clashes { hay = hay.replacingOccurrences(of: word, with: " ") }
            if hay.contains(" " + key) || hay.contains(" " + foldedUmlauts(key)) { return .contains }
            for candidate in [stem, foldedUmlauts(stem)] {
                guard let level = customLevel(hay, stem: candidate) else { continue }
                if level == .contains { return .contains }
                best = .possible
            }
            // Lauf 7 (Q1, Q2): Formen in den anderen Sprachen, sonst die gleiche Grundform ("möglich").
            if forms.stems.contains(where: { hay.contains($0) }) { return .contains }
            if forms.words.contains(where: { hay.contains(" " + $0 + " ") }) { return .contains }
            if sharesBase(key, in: hay) { best = .possible }
        }
        // Lauf 6 (M1): "Rindfleisch" trifft auch "Rinderhackfleisch" und "Rinderbrühe": Fleisch-Einträge suchen
        // zusätzlich nach der Tierart davor ("Rind", "Schwein", "Lamm").
        if let animal = customMeatBase(key), let level = customStatus(animal, in: text) {
            if level == .contains { return .contains }
            best = .possible
        }
        // Lauf 9 (T6, T3): andere Namen des Eintrags in den acht Sprachen ("Möhren" für "Karotte", "strawberries" in der
        // englischen Fassung je Zutat für "Erdbeere").
        if let group = synonyms(for: key), let level = synonymStatus(group, in: text) {
            if level == .contains { return .contains }
            best = .possible
        }
        // Lauf 8 (R2): "Kokosnuss" trifft "Kokosraspeln", "Kiwifrucht" trifft "Kiwi (12 %)", "Sonnenblumenkerne" trifft
        // "Sonnenblumenöl": nur "möglich" (Öl oder Lecithin kann der Eintrag meinen oder nicht).
        if best == nil, let base = customCompoundBase(key), customBaseFound(base, in: text) {
            best = .possible
        }
        // Lauf 9 (T7): Nur verneint gefunden ("alkoholfreies Bier" für "Alkohol", "non-alcoholic"): "möglich", denn
        // "-frei" heißt oft nur "fast ohne" (alkoholfreies Bier bis 0,5 %).
        if best == nil && customFoundNegated(key, stem: stem, clashes: clashes, in: text) {
            best = .possible
        }
        return best
    }

    /// Steht der Eintrag im Text, bevor die Verneinungen entfernt werden ("alkoholfreies", "alcohol free", "non alcoholic")?
    static func customFoundNegated(_ key: String, stem: String, clashes: [String], in text: String) -> Bool {
        let raw = sections(expandingSuspendedHyphens(text)).joined()
        for original in [raw, foldedUmlauts(raw)] {
            var hay = original
            for word in clashes { hay = hay.replacingOccurrences(of: word, with: " ") }
            if hay.contains(" " + key) || hay.contains(" " + foldedUmlauts(key)) { return true }
            if [stem, foldedUmlauts(stem)].contains(where: { customLevel(hay, stem: $0) != nil }) { return true }
        }
        return false
    }

    /// Lauf 9 (T6, T3): andere Namen häufiger eigener Einträge.
    struct CustomSynonyms {
        /// Andere Namen in den acht Sprachen der App (auch Englisch, damit die englische Fassung je Zutat zählt): "enthält".
        /// Ein Eintrag gehört zur Gruppe, wenn er (oder seine Grundform) einem dieser Namen gleicht.
        /// Ein Leerzeichen am Anfang oder Ende heißt Wortgrenze (" kip " nur als ganzes Wort, " corn " nicht in "acorn").
        let words: [String]
        /// Kann den Eintrag meinen ("Geflügel" für "Huhn"): nur "möglich".
        var maybe: [String] = []
        /// Fehlfreunde, vorher entfernt (in Abgleich-Schreibung): "pollock" ist Fisch, kein "pollo".
        var clashes: [String] = []
    }

    static let customSynonyms: [CustomSynonyms] = [
        // Niederländisch "wortel" heißt auch Wurzel ("zoethoutwortel"), darum nur am Wortanfang.
        CustomSynonyms(words: ["karotte", "möhre", "mohrrübe", "gelbe rübe", "carrot", "carotte", "zanahoria", "carota",
                               " carote ", "cenoura", " wortel", "marchew", "marchwi"],
                       clashes: ["wortelpeterselie"]),
        // "Huhn" nur ganz oder am Wortende ("Suppenhuhn"), "Hühner…" nur als Fleisch oder Brühe: "Hühnervollei" ist Ei.
        CustomSynonyms(words: [" huhn ", "huhn ", "hühnchen", "hähnchen", "hühnerfleisch", "hühnerbrust", "hühnerbrühe",
                               "hühnerfond", "hühnerfett", "hühnerkeule", "hühnerschenkel", "hühnerleber", "hühnerextrakt",
                               "hühnerhaut", "hähnchenfleisch", "hendl", "chicken", "poulet", "pollo", "frango", " kip ", "kippen",
                               "kurczak", "kurczec"],
                       maybe: ["geflügel", "poultry", "volaille", "pollame", "pluimvee", " drob ", " drobiu ", "drobiow"],
                       clashes: ["pollock", "kippenei", "huhnerei"]),
        CustomSynonyms(words: ["palmöl", "palmfett", "palmkernöl", "palmkernfett", "palmkern", "palm oil", "palm fat",
                               "palm kernel", "palmolein", "palmstearin", "palm stearin", "huile de palme", "graisse de palme",
                               "palmiste", "aceite de palma", "grasa de palma", "olio di palma", "grasso di palma",
                               "óleo de palma", "gordura de palma", "palmolie", "palmvet", "palmpit", "olej palmowy",
                               "tłuszcz palmowy", "palmow"],
                       maybe: [" palm ", " palme ", " palma "]),
        CustomSynonyms(words: ["rosine", "sultanine", "korinthe", "raisin", "sultana", " currant", "pasas", " pasa ", "uvetta",
                               "uva passa", "uva sultanina", "passas", "rozijn", "krent", "rodzynk"],
                       // "raising agent" (Backtriebmittel) enthält "raisin".
                       clashes: ["black currant", "red currant", "white currant", "raising"]),
        CustomSynonyms(words: [" mais", "mais ", "maize", " corn ", " corns ", "cornflake", "cornflour", "cornstarch", "cornmeal",
                               "cornbread", "popcorn", "sweetcorn", " maiz ", "maizena", " milho", "kukurydz"],
                       // "milho-painço" und "milho-miúdo" sind Hirse; "milhojas" ist Blätterteiggebäck.
                       maybe: ["polenta"], clashes: ["milhoja", "milho painco", "milho miudo"]),
        CustomSynonyms(words: ["paprika", "papryk", "poivron", "pimiento", "pimenton", "pimentao", "pimento", "peperone",
                               "peperoni", "bell pepper", "sweet pepper", "red pepper", "green pepper", "yellow pepper",
                               "capsicum"],
                       // Französisch "piment" nur ganz (portugiesisch "pimenta" ist meist Pfeffer).
                       maybe: ["chili", "chilli", "cayenne", "jalapeno", "peperoncin", " piment ", " piments "],
                       // Pfefferkörner ("red peppercorns") sind kein Paprika.
                       clashes: ["peppercorn"]),
        CustomSynonyms(words: ["erdbeer", "strawberr", "fraise", "fresa", "fragol", "morango", "aardbei", "truskaw"])
    ]

    /// Muster in Abgleich-Schreibung, Wortgrenzen bleiben.
    static func synonymPattern(_ word: String) -> String {
        (word.hasPrefix(" ") ? " " : "") + normalize(word) + (word.hasSuffix(" ") ? " " : "")
    }

    /// Die Gruppen mit fertigen Mustern.
    private static let preparedSynonyms: [CustomSynonyms] = customSynonyms.map { group -> CustomSynonyms in
        CustomSynonyms(words: group.words.map { synonymPattern($0) }, maybe: group.maybe.map { synonymPattern($0) },
                       clashes: group.clashes)
    }

    /// Gruppe je Name und Grundform eines Namens (in Abgleich-Schreibung).
    private static let synonymIndex: [String: Int] = {
        var index: [String: Int] = [:]
        for (number, group) in customSynonyms.enumerated() {
            for word in group.words {
                let key = normalize(word)
                for name in [key, customStem(key)] where !name.isEmpty && index[name] == nil { index[name] = number }
            }
        }
        return index
    }()

    /// Gruppe eines eigenen Eintrags (in Abgleich-Schreibung), sonst `nil`.
    static func synonyms(for key: String) -> CustomSynonyms? {
        let folded = foldedUmlauts(key)
        for name in [key, customStem(key), folded, customStem(folded)] {
            if let number = synonymIndex[name] { return preparedSynonyms[number] }
        }
        return nil
    }

    /// Andere Namen im Text: "enthält", nur ein möglicher Name "möglich", sonst `nil`.
    static func synonymStatus(_ group: CustomSynonyms, in text: String) -> FindingStatus? {
        var best: FindingStatus? = nil
        for original in haystacks(text, excluded: []) {
            var hay = original
            for word in group.clashes { hay = hay.replacingOccurrences(of: word, with: " ") }
            if group.words.contains(where: { hay.contains($0) }) { return .contains }
            if group.maybe.contains(where: { hay.contains($0) }) { best = .possible }
        }
        return best
    }

    /// Grundwörter, die ein eigener Eintrag am Ende haben kann (in Abgleich-Schreibung, längste zuerst).
    static let customCompoundHeads: [String] = ["fruchte", "frucht", "fruits", "fruit", "kernen", "kerne", "kern",
                                                 "nusse", "nuss", "samen", "beeren", "beere"]

    /// Fehlfreunde der Wortteile vor dem Grundwort ("Johannisbeere" / "Johannisbrotkernmehl", "Traubenkerne" /
    /// "Traubenzucker", "Sternfrucht" / "Sternanis", "Paranuss" / spanisch "para"). Ein Eintrag mit dem ganzen Wortteil
    /// schaltet den Abgleich über den Wortteil ab ("Brotfrucht" ist kein Brot).
    static let customBaseClashes: [String: [String]] = [
        "johannis": ["johannisbrot"], "trauben": ["traubenzucker"], "stern": ["sternanis"], "star": ["star anis"],
        "para": [" para "], "brot": ["brot"], "bread": ["bread"], "eier": ["eier"], "grape": ["grape"]
    ]

    /// Wortteil vor dem Grundwort ("kokosnuss" → "kokos", "kiwifrucht" → "kiwi"), mindestens vier Buchstaben; sonst `nil`.
    static func customCompoundBase(_ key: String) -> String? {
        guard !key.contains(" ") else { return nil }
        for head in customCompoundHeads where key.hasSuffix(head) && key.count >= head.count + 4 {
            return String(key.dropLast(head.count))
        }
        return nil
    }

    /// Steckt der Wortteil im Text? Ab fünf Buchstaben am Wortanfang ("Kokosraspeln") oder am Ende einer Zusammensetzung
    /// mit höchstens drei Buchstaben Endung ("Weintrauben", nicht "Austern" für "Stern"); mit vier Buchstaben nur als
    /// Wortende mit Endung ("Kiwi", "Goldkiwis", nicht "Kiwano").
    static func customBaseFound(_ base: String, in text: String) -> Bool {
        let clashes = customBaseClashes[base] ?? []
        for original in haystacks(text, excluded: []) {
            var hay = original
            for word in clashes { hay = hay.replacingOccurrences(of: word, with: " ") }
            if base.count >= 5 {
                if wordContexts(of: base, in: hay).contains(where: { $0.before == 0 || ($0.before >= 3 && $0.after <= 3) }) {
                    return true
                }
            } else if customEndings.contains(where: { hay.contains(base + $0 + " ") }) {
                return true
            }
        }
        return false
    }

    /// Tierart eines Fleisch-Eintrags ("rindfleisch" → "rind", "schweinefleisch" → "schweine"); sonst `nil`.
    static func customMeatBase(_ key: String) -> String? {
        let suffix = "fleisch"
        guard !key.contains(" "), key.hasSuffix(suffix), key.count >= suffix.count + 4 else { return nil }
        return String(key.dropLast(suffix.count))
    }

    /// Steckt der eigene Eintrag im Text (sicher oder möglich)?
    static func findCustom(_ entry: String, in text: String) -> Bool {
        customStatus(entry, in: text) != nil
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
    /// Lauf 8 (R3): Ein unsicherer Fund in einer Zutat ("Emulgator: Lecithin") geht einem sicheren Spuren-Fund ("Kann
    /// Spuren von Soja enthalten") vor: Das Allergen kann als Zutat drin sein, "nur Spuren" wäre zu beruhigend. Bei
    /// schwerer Allergie (`tracesMatter`) bleibt die Spur, sie heißt dort schon "meiden".
    static func match(_ allergen: Allergen, in analysis: AllergenAnalysis, tracesMatter: Bool = false) -> TextMatch? {
        var unsure: TextMatch?
        for ingredient in analysis.ingredients {
            guard let found = find(allergen, in: texts(of: ingredient)) else { continue }
            if found.sure { return TextMatch(status: .contains, term: found.term, source: ingredient.text) }
            if unsure == nil { unsure = TextMatch(status: .possible, term: found.term, source: ingredient.text) }
        }
        let tracesSource = analysis.tracesStatement.isEmpty ? analysis.tracesOriginal : analysis.tracesStatement
        let inTraces = find(allergen, in: traces(of: analysis))
        if let found = inTraces, found.sure {
            if let unsure, !tracesMatter { return unsure }
            return TextMatch(status: .traces, term: found.term, source: tracesSource)
        }
        // Lauf 7 (Q3): Ein offenes Wort im Spuren-Satz ("Kann Spuren von Meeresfrüchten enthalten") ist keine Entwarnung.
        if unsure == nil, let found = inTraces {
            return TextMatch(status: .traces, term: found.term, source: tracesSource)
        }
        return unsure
    }

    /// Funde für einen eigenen Eintrag: enthält (sicher in einer Zutat), Spuren (sicher im Spuren-Satz), sonst möglich
    /// (Grundform mitten in einem Wort, Lauf 4, N1).
    /// Lauf 8 (R3): wie `match` geht ein möglicher Fund in einer Zutat dem Spuren-Satz vor (außer bei schwerer Allergie).
    static func matchCustom(_ entry: String, in analysis: AllergenAnalysis, tracesMatter: Bool = false) -> TextMatch? {
        let name = AllergyProfile.displayName(entry)
        var unsure: TextMatch? = nil
        for ingredient in analysis.ingredients {
            guard let level = customStatus(entry, in: texts(of: ingredient)) else { continue }
            if level == .contains { return TextMatch(status: .contains, term: name, source: ingredient.text) }
            if unsure == nil { unsure = TextMatch(status: .possible, term: name, source: ingredient.text) }
        }
        let tracesSource = analysis.tracesStatement.isEmpty ? analysis.tracesOriginal : analysis.tracesStatement
        if let level = customStatus(entry, in: traces(of: analysis)) {
            if level == .contains && (unsure == nil || tracesMatter) {
                return TextMatch(status: .traces, term: name, source: tracesSource)
            }
            if unsure == nil { unsure = TextMatch(status: .possible, term: name, source: tracesSource) }
        }
        return unsure
    }

    /// Enthält diese Zutat ein Allergen (sicher erkannt)?
    static func allergens(in ingredient: Ingredient) -> [Allergen] {
        Allergen.allCases.filter { find($0, in: texts(of: ingredient))?.sure == true }
    }
}
