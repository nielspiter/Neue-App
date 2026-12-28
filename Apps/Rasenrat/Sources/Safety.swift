import Foundation

/// Wie die App vor einer Pflanze warnt. „Harmlos“ oder „essbar“ gibt es bewusst nicht.
enum PlantWarning: Equatable {
    case toxic, possible, fungus
    /// Über Gift ist nichts bekannt; der Satz „Nie essen oder verfüttern“ steht trotzdem da.
    case unknown

    var text: String? {
        switch self {
        case .toxic: return T("safety.toxic")
        case .possible: return T("safety.possible")
        case .fungus: return T("safety.fungus")
        case .unknown: return nil
        }
    }

    var short: String? {
        switch self {
        case .toxic: return T("safety.toxic.short")
        case .possible: return T("safety.possible.short")
        case .fungus: return T("safety.fungus.short")
        case .unknown: return nil
        }
    }
}

/// Feste Listen auf dem iPhone. Sie warnen auch, wenn die KI nichts zu Gift sagt. Nicht vollständig, darum nie eine Entwarnung.
enum PlantSafety {
    /// Gattungen (oder Arten), bei denen die App immer warnt.
    static let toxicBotanical = [
        "senecio", "jacobaea", "colchicum", "ranunculus", "digitalis", "conium", "cicuta", "aethusa", "oenanthe", "heracleum",
        "euphorbia", "equisetum", "convallaria", "aconitum", "datura", "atropa", "solanum", "hyoscyamus", "arum", "chelidonium",
        "mercurialis", "galanthus", "narcissus", "scilla", "hyacinthoides", "ornithogalum", "helleborus", "laburnum", "bryonia",
        "vinca", "buxus", "hedera", "lupinus", "veratrum", "anemone", "caltha", "taxus", "nerium", "hypericum", "glechoma",
        "robinia", "tanacetum", "pteridium", "eranthis", "tulipa", "prunus laurocerasus", "ligustrum", "daphne"
    ]

    /// Dieselben Pflanzen unter ihren Namen in den acht Sprachen, falls der botanische Name fehlt. Klein und ohne Akzente.
    static let toxicNames = [
        // Deutsch
        "kreuzkraut", "greiskraut", "herbstzeitlose", "hahnenfuss", "fingerhut", "schierling", "hundspetersilie", "barenklau",
        "wolfsmilch", "schachtelhalm", "maiglockchen", "eisenhut", "stechapfel", "tollkirsche", "nachtschatten", "aronstab", "schollkraut",
        // Englisch
        "ragwort", "groundsel", "autumn crocus", "meadow saffron", "buttercup", "foxglove", "hemlock", "fool's parsley", "hogweed",
        "spurge", "horsetail", "lily of the valley", "monkshood", "thorn apple", "thornapple", "nightshade", "cuckoo pint", "celandine",
        // Französisch
        "sénecon", "colchique", "renoncule", "bouton d'or", "digitale", "cigue", "berce", "euphorbe", "prele", "muguet", "aconit",
        "datura", "belladone", "morelle", "gouet", "chelidoine",
        // Spanisch
        "senecio", "hierba de santiago", "colquico", "ranunculo", "boton de oro", "dedalera", "cicuta", "perejil de perro", "euforbia",
        "lechetrezna", "cola de caballo", "lirio de los valles", "estramonio", "belladona", "hierba mora", "celidonia",
        // Italienisch
        "colchico", "ranuncolo", "digitale", "panace", "equiseto", "mughetto", "aconito", "stramonio", "belladonna", "morella", "gigaro",
        // Portugiesisch
        "tasneira", "tasna", "botao-de-ouro", "dedaleira", "canabras", "eufórbia", "cavalinha", "lirio-do-vale", "erva-moura", "jarro",
        // Niederländisch
        "kruiskruid", "herfsttijloos", "boterbloem", "vingerhoedskruid", "scheerling", "berenklauw", "wolfsmelk", "heermoes",
        "lelietje-van-dalen", "monnikskap", "doornappel", "wolfskers", "nachtschade", "aronskelk", "stinkende gouwe",
        // Polnisch
        "starzec", "zimowit", "jaskier", "naparstnica", "szczwol", "cykuta", "blekot", "barszcz", "wilczomlecz", "skrzyp", "konwalia",
        "tojad", "bielun", "pokrzyk", "psianka", "obrazki", "glistnik"
    ].map(fold)

    /// Pilze in den acht Sprachen und nach häufigen Gattungen.
    static let fungusNames = [
        "pilz", "hexenring", "schwindling", "tintling", "boletus", "mushroom", "toadstool", "fungus", "fairy ring", "champignon", "amanite",
        "hongo", "champinon", "fungo", "funghi", "cogumelo", "paddenstoel", "heksenkring", "inktzwam", "zwam", "grzyb", "pieczark",
        "muchomor", "marasmius", "agaricus", "amanita", "coprinus", "coprinopsis", "coprinellus", "panaeolus", "panaeolina",
        "conocybe", "clitocybe", "lepista", "lycoperdon", "bovista", "inocybe", "galerina", "psilocybe", "hygrocybe"
    ].map(fold)

    static func warning(name: String, botanical: String, toxic: String?) -> PlantWarning {
        let plain = fold(name), latin = fold(botanical)
        // „seta“ (Spanisch: Pilz) nur als ganzes Wort, sonst träfe es die Borstenhirse (Setaria).
        let isSeta = plain.split(separator: " ").contains { $0 == "seta" || $0 == "setas" }
        if isSeta || fungusNames.contains(where: { plain.contains($0) || latin.contains($0) }) { return .fungus }
        if toxic == "yes" || toxicBotanical.contains(where: { latin.hasPrefix($0) || latin.contains(" " + $0) })
            || toxicNames.contains(where: plain.contains) { return .toxic }
        return toxic == "possible" ? .possible : .unknown
    }

    static func fold(_ text: String) -> String {
        text.lowercased().replacingOccurrences(of: "ß", with: "ss").replacingOccurrences(of: "ł", with: "l").replacingOccurrences(of: "’", with: "'")
            .folding(options: .diacriticInsensitive, locale: Locale(identifier: "en_US"))
    }

    /// Entwarnungen, die in keiner Antwort stehen dürfen, in den acht Sprachen (Wortanfänge, ohne Akzente).
    static let allClearWords = [
        "harmlos", "ungefahrlich", "unbedenklich", "ungiftig", "nicht giftig", "essbar", "geniessbar", "harmless", "edible", "non-toxic", "nontoxic",
        "not toxic", "not poisonous", "safe to eat", "safe for", "inoffensi", "sans danger", "comestible", "non toxique", "pas toxique",
        "inofensiv", "comestibl", "no es toxic", "no toxic", "atoxic", "innocu", "commestibil", "edule", "non tossic", "non velenos", "innocuo",
        "comestivel", "comestiveis", "nao toxic", "nao e toxic", "onschadelijk", "ongevaarlijk", "eetbaar", "niet giftig", "nieszkodliw",
        "jadaln", "nietrujac", "niegrozn"
    ]

    static func isAllClear(_ text: String) -> Bool {
        let plain = fold(text)
        return allClearWords.contains(where: plain.contains)
    }

    /// Nimmt Sätze mit einer Entwarnung heraus. Die App sagt nie, dass etwas ungefährlich ist.
    static func cleaned(_ text: String) -> String {
        guard isAllClear(text) else { return text }
        return Sentences.split(text).filter { !isAllClear($0) }.joined(separator: " ")
    }
}

extension Weed {
    var warning: PlantWarning { PlantSafety.warning(name: name, botanical: botanical, toxic: toxic) }
}

extension LawnAnalysis {
    /// Pilze im Befund, als Problem, Fundstelle oder „Unkraut“.
    var showsFungus: Bool {
        problems.contains { $0.kind == "fungus" || PlantSafety.warning(name: $0.title, botanical: "", toxic: nil) == .fungus }
            || (marks ?? []).contains { $0.kind == "fungus" } || weeds.contains { $0.warning == .fungus }
    }

    /// Ohne Entwarnungen; Pilze ohne Namen, denn ein Foto kann sie nicht bestimmen.
    var withoutAllClear: LawnAnalysis {
        let clean = PlantSafety.cleaned
        var copy = self
        copy.weeds = weeds.map { weed in
            var weed = weed
            if weed.warning == .fungus {
                weed.name = T("fungus.name")
                weed.botanical = ""
                weed.confidence = "unsure"
            }
            weed.indicator = clean(weed.indicator)
            weed.solutions = weed.solutions.map { WeedSolution(method: $0.method, step: clean($0.step)) }
            return weed
        }
        copy.problems = problems.map { problem in
            var problem = problem
            if PlantSafety.isAllClear(problem.title) { problem.title = T("mark.\(problem.kind == "fungus" ? "fungus" : "weeds")") }
            problem.causes = problem.causes.map { cause in
                var cause = cause
                cause.name = clean(cause.name)
                cause.seen = clean(cause.seen)
                cause.check = clean(cause.check)
                return cause
            }
            return problem
        }
        copy.headline = clean(headline)
        if copy.headline.isEmpty { copy.headline = copy.weeds.first?.name ?? copy.problems.first?.title ?? T("home.history.untitled") }
        copy.note = clean(note)
        copy.notFromPhoto = notFromPhoto.map(clean)
        copy.traits.density.reason = clean(traits.density.reason)
        copy.traits.color.reason = clean(traits.color.reason)
        copy.traits.moss.reason = clean(traits.moss.reason)
        copy.traits.weeds.reason = clean(traits.weeds.reason)
        return copy
    }
}
