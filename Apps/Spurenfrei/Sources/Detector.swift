import Foundation
import PhotoCore

/// Abgleich auf dem iPhone: Die KI liest nur den Text der Zutatenliste, die App sucht darin nach den Allergenen
/// und ihren Decknamen. So ist das Ergebnis für denselben Text immer gleich, prüfbar, und das Allergenprofil
/// verlässt das Gerät nicht.
///
/// Quelle der 14 Allergene: Verordnung (EU) Nr. 1169/2011, Anhang II. Decknamen: eigene Zusammenstellung aus
/// üblichen Zutatenbezeichnungen (Deutsch und Englisch), Stand siehe `AllergenTable.stand`. Ohne Gewähr.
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
    }

    static let entries: [Allergen: Entry] = [
        .gluten: Entry(
            anywhere: ["weizen", "roggen", "gerste", "hafer", "dinkel", "kamut", "emmer", "einkorn", "grünkern", "triticale",
                       "gluten", "grieß", "griess", "couscous", "bulgur", "malz", "seitan", "paniermehl", "semmelbrösel"],
            wordStart: ["wheat", "rye", "barley", "oats", "oatmeal", "oat flour", "oat flakes", "spelt", "semolina", "malt",
                        "durum", "farro", "bulgur", "couscous", "breadcrumb"],
            exact: ["oat"],
            // Grieß aus Mais, Reis oder Hirse ist glutenfrei; Emmentaler ist Käse, kein Emmer; Maltit ist ein Zuckeraustauschstoff.
            excluded: ["buchweizen", "buckwheat", "glutenfrei", "gluten free", "maltodextrin", "maltose", "malzzucker frei",
                       "maisgrieß", "maisgriess", "reisgrieß", "reisgriess", "hirsegrieß", "hirsegriess",
                       "emmentaler", "emmental", "maltitol", "maltit"]
        ),
        .crustaceans: Entry(
            anywhere: ["garnele", "krabbe", "krebs", "hummer", "languste", "scampi", "shrimp", "crevette", "flusskrebs", "krill"],
            wordStart: ["prawn", "shrimp", "crab", "lobster", "crayfish", "langoustine", "krill", "crustacean"]
        ),
        .eggs: Entry(
            anywhere: ["eier", "eigelb", "eidotter", "eiklar", "eipulver", "vollei", "hühnerei", "ovalbumin", "lysozym", "mayonnaise"],
            wordStart: ["egg", "albumen", "ovalbumin", "lysozyme", "mayonnaise"],
            exact: ["ei"],
            // "Eiweiß" allein kann Hühnereiweiß oder allgemein Protein heißen.
            // Schweizer Schreibung mit ss.
            unsure: ["eiweiß", "eiweiss"],
            excluded: ["milcheiweiß", "molkeneiweiß", "sojaeiweiß", "weizeneiweiß", "erbseneiweiß", "pflanzeneiweiß",
                       "reiseiweiß", "milcheiweiss", "molkeneiweiss", "sojaeiweiss", "weizeneiweiss", "erbseneiweiss",
                       "pflanzeneiweiss", "reiseiweiss", "eggplant"]
        ),
        .fish: Entry(
            anywhere: ["fisch", "lachs", "thunfisch", "sardelle", "sardine", "kabeljau", "dorsch", "hering", "makrele",
                       "forelle", "seelachs", "anchovis", "surimi", "fischsoße", "fischsauce"],
            wordStart: ["fish", "salmon", "tuna", "anchov", "sardine", "cod", "haddock", "mackerel", "herring", "trout", "pollock"],
            // Lachsschinken ist Schweinefleisch.
            excluded: ["tintenfisch", "fischfrei", "lachsschinken"]
        ),
        .peanuts: Entry(
            anywhere: ["erdnuss", "erdnüsse", "arachis"],
            wordStart: ["peanut", "groundnut", "arachis"]
        ),
        .soy: Entry(
            anywhere: ["soja", "tofu", "edamame", "tempeh", "sojalecithin"],
            wordStart: ["soy", "soya", "tofu", "edamame", "miso", "tempeh", "shoyu", "tamari"],
            exact: ["miso"],
            unsure: ["lecithin", "e322", "e 322"],
            excluded: ["sonnenblumenlecithin", "rapslecithin", "sunflower lecithin", "rapeseed lecithin"]
        ),
        .milk: Entry(
            anywhere: ["milch", "butter", "sahne", "rahm", "käse", "quark", "joghurt", "jogurt", "molke", "kasein", "casein",
                       "laktose", "lactose", "ghee", "schmand", "kefir", "mascarpone", "ricotta", "mozzarella", "parmesan"],
            wordStart: ["milk", "butter", "cream", "cheese", "yogurt", "yoghurt", "whey", "casein", "lactose", "ghee", "curd"],
            excluded: ["kokosmilch", "mandelmilch", "hafermilch", "sojamilch", "reismilch", "milchsäure", "kakaobutter",
                       "erdnussbutter", "sheabutter", "coconut milk", "almond milk", "oat milk", "soy milk", "rice milk",
                       "cocoa butter", "peanut butter", "shea butter", "cream of tartar", "bean curd", "butternut", "laktosefrei", "lactose free",
                       "milchfrei", "milk free", "dairy free",
                       // Pflanzliche Zutaten mit Milch-Wörtern im Namen; Leber- und Fleischkäse ist Brät, kein Käse.
                       "kokosnussmilch", "kokossahne", "hafersahne", "sojasahne", "sojajoghurt", "kokosjoghurt",
                       "butterbohne", "butter bean", "coconut cream", "leberkäse", "fleischkäse"]
        ),
        .nuts: Entry(
            anywhere: ["haselnuss", "walnuss", "mandel", "cashew", "pekannuss", "paranuss", "pistazie", "macadamia", "nougat",
                       "nugat", "marzipan", "krokant", "praline", "schalenfrüchte", "nüsse", "nuss"],
            wordStart: ["almond", "hazelnut", "walnut", "cashew", "pecan", "brazil nut", "pistachio", "macadamia", "tree nut",
                        "praline", "marzipan", "nougat", "gianduja"],
            exact: ["nut", "nuts"],
            // Erdmandeln (Tigernüsse) sind Knollen, keine Schalenfrüchte.
            excluded: ["erdnuss", "erdnüsse", "muskatnuss", "kokosnuss", "nussfrei", "peanut", "coconut", "nutmeg", "doughnut",
                       "butternut", "erdmandel", "tiger nut", "tigernuss", "tigernüsse"]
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
            wordStart: ["sulphite", "sulfite", "sulphur dioxide", "sulfur dioxide", "metabisulphite", "metabisulfite"]
        ),
        .lupin: Entry(
            anywhere: ["lupine", "lupinen"],
            wordStart: ["lupin"]
        ),
        .molluscs: Entry(
            anywhere: ["muschel", "auster", "tintenfisch", "kalmar", "calamari", "oktopus", "krake", "schnecke", "sepia"],
            wordStart: ["mussel", "oyster", "squid", "octopus", "clam", "scallop", "snail", "cuttlefish", "calamari", "mollusc"],
            // Austernpilze sind Pilze; Zimt- und Nussschnecken sind Gebäck. Austernsoße bleibt ein Treffer.
            excluded: ["austernpilz", "oyster mushroom", "zimtschnecke", "nussschnecke", "rosinenschnecke", "puddingschnecke",
                       "mohnschnecke"]
        )
    ]
}

/// Fertige Gruppen für Unverträglichkeiten (keine EU-Hauptallergene). Sie werden als eigener Eintrag gespeichert
/// (z. B. "Fruktose") und mit ihrer Begriffsliste abgeglichen. Stand siehe `AllergenTable.stand`.
struct IntoleranceGroup: Identifiable {
    let id: String
    /// Namen, unter denen der Eintrag gespeichert sein kann (Deutsch und Englisch).
    let names: [String]
    let terms: [String]
    let excluded: [String]

    var title: String { T("group.\(id)") }
    var examples: String { T("group.\(id).ex") }

    static let all: [IntoleranceGroup] = [
        IntoleranceGroup(
            id: "lactose", names: ["Laktose", "Lactose"],
            terms: ["laktose", "lactose", "milchzucker", "milch", "molke", "sahne", "rahm", "joghurt", "jogurt", "quark",
                    "kefir", "schmand", "milk", "whey", "cream", "yogurt", "yoghurt"],
            excluded: ["laktosefrei", "lactose free", "lactosefrei", "kokosmilch", "mandelmilch", "hafermilch", "sojamilch",
                       "reismilch", "milchsäure", "coconut milk", "almond milk", "oat milk", "soy milk", "rice milk",
                       "cream of tartar"]
        ),
        IntoleranceGroup(
            id: "fructose", names: ["Fruktose", "Fructose"],
            terms: ["fruktose", "fructose", "fruchtzucker", "invertzucker", "honig", "agavendicksaft", "agavensirup",
                    "apfeldicksaft", "birnendicksaft", "sorbit", "e420", "honey", "invert sugar", "agave"],
            excluded: []
        ),
        IntoleranceGroup(
            id: "sorbitol", names: ["Sorbit", "Sorbitol"],
            terms: ["sorbit", "sorbitol", "e420"],
            excluded: []
        ),
        IntoleranceGroup(
            // Histamin steht nie auf der Packung; die Liste nennt Zutaten, die oft viel Histamin enthalten (nur Hinweis).
            id: "histamine", names: ["Histamin", "Histamine", "Histamin (Hinweis)", "Histamine (hint)"],
            terms: ["hefeextrakt", "yeast extract", "rotwein", "red wine", "weinessig", "wine vinegar", "sauerkraut",
                    "salami", "rohschinken", "thunfisch", "tuna", "sardelle", "anchov", "parmesan", "emmentaler",
                    "tomatenmark", "tomato paste", "sojasauce", "soy sauce", "sojasoße", "miso", "spinat", "spinach",
                    "aubergine", "eggplant", "avocado", "kakao", "cocoa", "erdbeer", "strawberr"],
            excluded: ["kakaobutter", "cocoa butter"]
        ),
        IntoleranceGroup(
            id: "glutamate", names: ["Glutamat", "Glutamate"],
            terms: ["glutamat", "glutamate", "e620", "e621", "e622", "e623", "e624", "e625", "hefeextrakt", "yeast extract"],
            excluded: []
        )
    ]

    static func group(for entry: String) -> IntoleranceGroup? {
        let key = Matching.key(entry)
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
    /// Text für den Abgleich: klein, ohne Akzente, Satzzeichen als Leerzeichen, "E 322" wird "e322".
    static func normalize(_ text: String) -> String {
        let key = Matching.key(text)
        guard let regex = try? NSRegularExpression(pattern: "\\be (\\d{3})\\b") else { return key }
        let range = NSRange(key.startIndex..., in: key)
        return regex.stringByReplacingMatches(in: key, range: range, withTemplate: "e$1")
    }

    /// Sucht ein Allergen in einem Text. `nil` = nicht gefunden. Sichere Treffer zuerst, sonst unsichere.
    static func find(_ allergen: Allergen, in text: String) -> (term: String, sure: Bool)? {
        guard let entry = AllergenTable.entries[allergen] else { return nil }
        var hay = " " + normalize(text) + " "
        for excluded in entry.excluded {
            hay = hay.replacingOccurrences(of: normalize(excluded), with: " ")
        }
        for term in entry.anywhere {
            let t = normalize(term)
            if !t.isEmpty && hay.contains(t) { return (term, true) }
        }
        for term in entry.wordStart {
            let t = normalize(term)
            if !t.isEmpty && hay.contains(" " + t) { return (term, true) }
        }
        for term in entry.exact {
            let t = normalize(term)
            if !t.isEmpty && hay.contains(" " + t + " ") { return (term, true) }
        }
        for term in entry.unsure {
            let t = normalize(term)
            if !t.isEmpty && hay.contains(t) { return (term, false) }
        }
        return nil
    }

    /// Eigener Eintrag (z. B. "Kiwi") als ganzes Wort oder Wortanfang im Text.
    static func findCustom(_ entry: String, in text: String) -> Bool {
        if let group = IntoleranceGroup.group(for: entry) {
            var hay = " " + normalize(text) + " "
            for excluded in group.excluded { hay = hay.replacingOccurrences(of: normalize(excluded), with: " ") }
            return group.terms.contains { hay.contains(normalize($0)) }
        }
        let key = normalize(entry)
        guard !key.isEmpty else { return false }
        return (" " + normalize(text) + " ").contains(" " + key)
    }

    /// Alle Texte, die gelesen wurden: Original und Übersetzung je Zutat.
    static func texts(of ingredient: Ingredient) -> String {
        ingredient.text + " | " + ingredient.translation
    }

    /// Funde im gelesenen Text für ein Hauptallergen: enthält (Zutat), möglich (unsichere Herkunft) oder Spuren (Spuren-Satz).
    static func match(_ allergen: Allergen, in analysis: AllergenAnalysis) -> TextMatch? {
        var unsure: TextMatch?
        for ingredient in analysis.ingredients {
            guard let found = find(allergen, in: texts(of: ingredient)) else { continue }
            if found.sure { return TextMatch(status: .contains, term: found.term, source: ingredient.text) }
            if unsure == nil { unsure = TextMatch(status: .possible, term: found.term, source: ingredient.text) }
        }
        let traces = analysis.tracesOriginal + " | " + analysis.tracesStatement
        if let found = find(allergen, in: traces), found.sure {
            return TextMatch(status: .traces, term: found.term, source: analysis.tracesStatement.isEmpty ? analysis.tracesOriginal : analysis.tracesStatement)
        }
        return unsure
    }

    /// Funde für einen eigenen Eintrag.
    static func matchCustom(_ entry: String, in analysis: AllergenAnalysis) -> TextMatch? {
        for ingredient in analysis.ingredients where findCustom(entry, in: texts(of: ingredient)) {
            return TextMatch(status: .contains, term: entry, source: ingredient.text)
        }
        let traces = analysis.tracesOriginal + " | " + analysis.tracesStatement
        if findCustom(entry, in: traces) {
            return TextMatch(status: .traces, term: entry, source: analysis.tracesStatement.isEmpty ? analysis.tracesOriginal : analysis.tracesStatement)
        }
        return nil
    }

    /// Enthält diese Zutat ein Allergen (sicher erkannt)?
    static func allergens(in ingredient: Ingredient) -> [Allergen] {
        Allergen.allCases.filter { find($0, in: texts(of: ingredient))?.sure == true }
    }
}
