import Foundation

/// Wie die App vor einer Pflanze warnt. „Harmlos“ oder „essbar“ gibt es bewusst nicht.
enum PlantWarning: Equatable {
    case toxic, possible, fungus
    /// Über Gift ist nichts bekannt. Auch das steht da, dazu immer „Nie essen oder verfüttern“.
    case unknown

    var text: String? {
        switch self {
        case .toxic: return T("safety.toxic")
        case .possible: return T("safety.possible")
        case .fungus: return T("safety.fungus")
        case .unknown: return T("safety.unknown")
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
    /// Gattung (oder Art) und ihre Namen in den acht Sprachen, falls der botanische fehlt. Klein, ohne Akzente und Bindestriche;
    /// ein Leerzeichen außen heißt ganzes Wort (sonst steckte „Eibe“ in „Scheibe“).
    static let toxicPlants: [(botanical: String, names: [String])] = [
        ("senecio", ["kreuzkraut", "greiskraut", "ragwort", "groundsel", "senecon", "senecio", "tasna", "kruiskruid", "starzec"]),
        ("jacobaea", ["jakobskraut", "hierba de santiago", "tasneira", "erba di san giacomo"]),
        ("colchicum", ["herbstzeitlose", "autumn crocus", "meadow saffron", "colchique", "colquico", "colchico", "herfsttijloos", "zimowit"]),
        ("ranunculus", ["hahnenfuss", "scharbockskraut", "buttercup", "renoncule", "bouton d or", "ranunculo", "boton de oro", "ranuncolo",
                        "botao de ouro", "boterbloem", "speenkruid", "jaskier"]),
        ("digitalis", ["fingerhut", "foxglove", "digitale", "dedalera", "dedaleira", "vingerhoedskruid", "naparstnica"]),
        ("conium", ["schierling", "hemlock", " cigue ", "scheerling", "szczwol"]),
        ("cicuta", ["cowbane", "cicuta", "cykuta", "szalej"]),
        ("aethusa", ["hundspetersilie", "fool s parsley", "petite cigue", "perejil de perro", "hondspeterselie", "salsa de cao", "blekot"]),
        ("oenanthe", ["rebendolde", "water dropwort", "oenanthe", "torkruid", "kropidlo"]),
        ("heracleum", ["barenklau", "hogweed", " berce ", "perejil gigante", " panace", "spondilio", "canabras", "berenklauw", "barszcz"]),
        ("euphorbia", ["wolfsmilch", "spurge", "euphorb", "euforbi", "lechetrezna", "maleiteira", "wolfsmelk", "wilczomlecz"]),
        ("equisetum", ["schachtelhalm", "zinnkraut", "horsetail", " prele", "cola de caballo", "equiseto", "coda cavallina", "cavalinha", "heermoes",
                       "paardenstaart", "skrzyp"]),
        ("convallaria", ["maiglockchen", "lily of the valley", "muguet", "lirio de los valles", "mughetto", "lirio do vale", "lelietje van dalen", "konwalia"]),
        ("aconitum", ["eisenhut", "monkshood", "wolfsbane", " aconit", "monnikskap", " tojad"]),
        ("datura", ["stechapfel", "thorn apple", "thornapple", "jimsonweed", "datura", "stramoine", "estramonio", "stramonio", "doornappel", "bielun"]),
        ("atropa", ["tollkirsche", "deadly nightshade", "belladon", "beladona", "wolfskers", "pokrzyk"]),
        ("solanum", ["nachtschatten", "nightshade", "morelle", "hierba mora", "morella", "erva moura", "nachtschade", "psianka"]),
        ("hyoscyamus", ["bilsenkraut", "henbane", "jusquiame", "beleno", "giusquiamo", "meimendro", "bilzekruid", "lulek"]),
        ("arum", ["aronstab", "cuckoo pint", "lords and ladies", " arum ", " gouet ", " aro ", "gigaro", " jarro", "aronskelk", "obrazki"]),
        ("chelidonium", ["schollkraut", "celandine", "chelidoine", "celidonia", "chelidonia", "quelidonia", "stinkende gouwe", "glistnik"]),
        ("mercurialis", ["bingelkraut", "dog s mercury", "annual mercury", "mercuriale", "mercurial", "mercorella", "bingelkruid", " szczyr"]),
        ("galanthus", ["schneeglockchen", "snowdrop", "perce neige", "campanilla de invierno", "galanto", "bucaneve", "sneeuwklokje", "sniezyczka",
                       "przebisnieg"]),
        ("narcissus", ["narzisse", "osterglocke", "daffodil", "narciss", "jonquil", "narcis", "zonkil"]),
        ("scilla", ["blaustern", "szilla", "squill", " scille", " scilla", " escila", " cila ", "sterhyacint", "cebulica"]),
        ("hyacinthoides", ["hasenglockchen", "hyazinthe", "bluebell", "jacinthe", " jacinto", "giacinto", "hyacint", "hiacynt"]),
        ("ornithogalum", ["milchstern", "star of bethlehem", "ornithogal", "ornitogal", "leche de gallina", "latte di gallina", "leite de galinha",
                          "vogelmelk", "sniedek"]),
        ("helleborus", ["nieswurz", "christrose", "lenzrose", "hellebore", "eleboro", "elleboro", "heleboro", "nieskruid", "kerstroos", "ciemiernik"]),
        ("laburnum", ["goldregen", "laburnum", "cytise", "lluvia de oro", "laburno", "maggiociondolo", "goudenregen", "gouden regen", "zlotokap"]),
        ("bryonia", ["zaunrube", "bryony", "bryone", "brionia", "nueza", " norca", "heggenrank", "przestep"]),
        ("vinca", ["immergrun", "periwinkle", "pervenche", "vincapervinca", "pervinca", "maagdenpalm", "barwinek"]),
        ("buxus", ["buchsbaum", " buchs ", "boxwood", "box tree", " buis ", " boj ", " bosso ", " buxo ", "buxus", "bukszpan"]),
        ("hedera", ["efeu", " ivy ", "lierre", "hiedra", " edera ", " hera ", "klimop", "bluszcz"]),
        ("lupinus", ["lupin", "altramuz", "tremoc", " lubin"]),
        ("veratrum", [" germer ", "false hellebore", "varaire", "veratre", "veratro", "nieswortel", "ciemiezyca"]),
        ("anemone", ["anemon", "windroschen", "anemoon", "zawilec"]),
        ("caltha", ["sumpfdotterblume", "marsh marigold", "populage", " calta ", "malmequer dos brejos", "dotterbloem", "kniec blotna"]),
        ("taxus", [" eibe ", " eiben ", " yew ", " if commun ", " if a baies ", " tejo ", " tasso ", " teixo ", "taxus", " cis "]),
        ("nerium", ["oleander", "laurier rose", "adelfa", "oleandro", "loendro"]),
        ("hypericum", ["johanniskraut", "hartheu", "st john s wort", "millepertuis", "hiperico", "iperico", "erva de sao joao", "janskruid", "dziurawiec"]),
        ("glechoma", ["gundermann", "gundelrebe", "ground ivy", "lierre terrestre", "hiedra terrestre", "edera terrestre", "hera terrestre", "hondsdraf",
                      "bluszczyk", "kurdybanek"]),
        ("robinia", ["robinie", "robinia", "black locust", "false acacia", "robinier", "falsa acacia", "grochodrzew"]),
        ("tanacetum", ["rainfarn", " tansy ", "tanaisie", "tanaceto", "boerenwormkruid", "wrotycz"]),
        ("pteridium", ["adlerfarn", "bracken", "fougere aigle", "helecho aguila", "helecho comun", "felce aquilina", "feto ordinario", "samambaia",
                       "adelaarsvaren", "orlica"]),
        ("eranthis", ["winterling", "winter aconite", "eranthe", "eranto", "winterakoniet", "rannik"]),
        ("tulipa", [" tulpe", "wildtulpe", " tulip", " tulp "]),
        ("prunus laurocerasus", ["kirschlorbeer", "lorbeerkirsche", "cherry laurel", "laurier cerise", "laurel cerezo", "lauroceraso", "louro cerejo",
                                 "laurierkers", "laurowisnia"]),
        ("ligustrum", ["ligust", " privet ", "troene", "aligustre", "alfeneiro"]),
        ("daphne", ["seidelbast", "daphne", " dafne ", "torvisco", "trovisco", "peperboompje", "wawrzynek"]),
        ("papaver", ["mohnblume", "mohn ", "poppy", "coquelicot", " pavot", "amapola", "papavero", "papoila", "klaproos", " papaver",
                     " mak "]),
        ("toxicodendron", ["giftefeu", "poison ivy", "poison oak", "sumac veneneux", "hiedra venenosa", "edera velenosa", "hera venenosa", "gifsumak"])
    ]

    static let toxicBotanical = toxicPlants.map(\.botanical)
    static let toxicNames = toxicPlants.flatMap(\.names)

    /// Allgemeine Wörter für Pilze in den acht Sprachen; mit einem Wort für Krankheit daneben ist eine Rasenkrankheit gemeint.
    private static let fungusWords = [
        "pilz", "fungus", "fungi", "fungal", " seta ", " setas ", "hongo", "champinon", "champignon", "fungo", "funghi", "fungic", "fungin", "schimmel",
        "zwam", "grzyb"
    ]
    /// Hüte, Ringe und Arten: immer ein Pilz zum Anfassen.
    private static let mushroomWords = [
        "hexenring", "schwindling", "tintling", "egerling", "wiesenchampignon", "wiesen champignon", "hutpilz", "boletus", "mushroom", "toadstool",
        "fairy ring", "rond de sorciere", "corro de bruja", "cerchio delle streghe", "anel de fada", "amanit", "cogumelo", "paddenstoel", "paddestoel",
        "heksenkring", "inktzwam", "czarcie kolo", "pieczark", "muchomor", "marasmius", "agaricus", "coprin", "panaeol", "conocybe", "clitocybe",
        "lepista", "lycoperdon", "bovista", " bovist", "inocybe", "galerina", "psilocybe", "hygrocybe"
    ]
    private static let diseaseWords = [
        "krankheit", "disease", "maladie", "enfermedad", "malattia", "doenca", "ziekte", "chorob", "rotspitz", "red thread", "fil rouge", "hilo rojo",
        "filo rosso", "fio vermelho", "rooddraad", "czerwona nitk", "czerwonej nitk", "schimmel", " mold", " mould", "moisissure",
        "plesn", "mehltau", "mildew", "oidium", " oidio", "meeldauw", "maczniak", "rostpilz", " rost ", " rust ", "roya", "ruggine", "ferrugem", " roest", " rdza ",
        "dollar spot", "dollarspot", "dollarfleck", "fusarium", "fusario", "laetisaria", "sclerotinia", "microdochium", "rhizoctonia", "infektion", "infection"
    ]

    private static func has(_ text: String, _ words: [String]) -> Bool { PlantWords.has(text, words) }

    /// Rotspitzigkeit, Schneeschimmel und Rost sitzen am Halm; der Hinweis zu Pilzen im Gras passt dort nicht.
    static func isLawnDisease(_ text: String) -> Bool {
        let plain = PlantWords.plain(text)
        return has(plain, diseaseWords) && !has(plain, mushroomWords)
    }

    static func isMushroom(_ text: String) -> Bool {
        let plain = PlantWords.plain(text)
        return has(plain, mushroomWords) || (has(plain, fungusWords) && !has(plain, diseaseWords))
    }

    /// Nennt eine Art; ein Foto kann sie nicht bestimmen.
    static func namesMushroom(_ text: String) -> Bool {
        has(PlantWords.plain(text), mushroomWords.filter { !["mushroom", "toadstool", "cogumelo", "paddenstoel", "paddestoel", "hexenring", "fairy ring", "rond de sorciere",
            "corro de bruja", "cerchio delle streghe", "anel de fada", "heksenkring", "czarcie kolo", "hutpilz"].contains($0) })
    }

    private static let lookalikes = ["daucus", "aegopodium"]

    static func warning(name: String, botanical: String, toxic: String?) -> PlantWarning {
        let plain = PlantWords.plain(name), latin = PlantWords.plain(botanical)
        if isMushroom(name) || isMushroom(botanical) { return .fungus }
        if toxic == "yes" || toxicPlants.contains(where: { latin.contains(" " + $0.botanical) || plain.contains(" " + $0.botanical + " ") || has(plain, $0.names) }) {
            return .toxic
        }
        // Leicht mit sehr giftigen Doldenblütlern zu verwechseln.
        return toxic == "possible" || lookalikes.contains(where: { latin.contains(" \($0) ") }) ? .possible : .unknown
    }

    /// Eine Entwarnung („harmlos“, „essbar“, „keine Gefahr für Hunde“)? Die App selbst sagt so etwas nie.
    static func isAllClear(_ text: String) -> Bool {
        Sentences.split(text).contains { PlantWords.verdict($0, in: .plant) == .clear && PlantWords.verdict($0, in: .lawn) == .clear }
    }

    /// Ohne jeden Satz der KI zu Gift, Essbarkeit, Kindern oder Tieren.
    static func cleaned(_ text: String) -> String { PlantWords.cleaned(text, in: .plant).text }
}

extension Weed {
    var warning: PlantWarning { PlantSafety.warning(name: name, botanical: botanical, toxic: toxic) }

    /// Giftig, vielleicht giftig oder nicht sicher bestimmt: Der Hinweis gehört an den Handlungsschritt.
    var needsCare: Bool { warning != .unknown || confidence == "unsure" }

    /// Kein freier Satz der KI bleibt übrig. Warnungen darin heben `toxic` an, Entwarnungen fallen weg; was der Nutzer liest, schreibt die
    /// App (`look`, `soil`, `steps`). Pilze ohne Namen.
    var checked: Weed {
        var weed = self
        var worst: PlantWords.Verdict? = warning == .toxic ? .toxic : nil
        for text in [indicator] + solutions.map(\.step) { worst = PlantWords.stronger(worst, PlantWords.cleaned(text, in: .plant).warning) }
        let title = PlantWords.cleanedName(name), latin = PlantWords.cleanedName(botanical)
        worst = PlantWords.stronger(worst, PlantWords.stronger(title.warning, latin.warning))
        weed.toxic = PlantWords.raised(toxic, by: worst)
        weed.botanical = PlantWords.isBotanical(latin.text) ? latin.text : ""
        // Kennt die App die Pflanze, schreibt sie auch den Namen selbst. Sonst gilt nur ein kurzer Name, kein Satz.
        let isLabel = PlantWords.isLabel(title.text, in: .plant)
        if let known = PlantGuide.find(name: isLabel ? title.text : "", botanical: weed.botanical) {
            weed.name = known.name
        } else if isLabel {
            weed.name = title.text
        } else {
            weed.name = weed.botanical.isEmpty ? T("mark.weeds") : weed.botanical
        }
        if (measures ?? []).isEmpty, !solutions.isEmpty { weed.measures = solutions.map { Measure.standard($0.kind).rawValue } }
        weed.signs = signs?.filter { PlantSign(rawValue: $0) != nil }
        weed.measures = weed.measures?.filter { Measure(rawValue: $0) != nil }
        weed.indicator = ""
        weed.solutions = []
        if !["sure", "likely"].contains(confidence) { weed.confidence = "unsure" }
        if !["single", "many"].contains(spread) { weed.spread = "some" }
        if warning == .fungus {
            weed.name = T("fungus.name")
            weed.botanical = ""
            weed.confidence = "unsure"
        }
        return weed
    }
}

extension LawnProblem {
    /// Eine Krankheit am Halm statt Pilzen im Gras.
    var isLawnDisease: Bool {
        guard kind == "fungus", !PlantSafety.isMushroom(title) else { return false }
        return PlantSafety.isLawnDisease(title) || (!causes.isEmpty && causes.allSatisfy { PlantSafety.isLawnDisease($0.name) })
    }

    var isMushroom: Bool { (kind == "fungus" && !isLawnDisease) || PlantSafety.isMushroom(title) }
}

extension LawnAnalysis {
    /// Pilze im Befund, als Problem, Fundstelle oder „Unkraut“. Eine Rasenkrankheit gehört nicht dazu.
    var showsFungus: Bool {
        problems.contains(where: \.isMushroom) || weeds.contains { $0.warning == .fungus }
            || ((marks ?? []).contains { $0.kind == "fungus" } && !problems.contains(where: \.isLawnDisease))
    }

    /// Fassung der Regeln unten; ältere gespeicherte Befunde werden neu aufgeräumt.
    static let rules = 3

    /// Alle freien Texte der KI außer denen zu einzelnen Pflanzen.
    private var freeTexts: [String] {
        [headline, note] + notFromPhoto + traits.all.map(\.trait.reason) + problems.flatMap { [$0.title] + $0.causes.flatMap { [$0.name, $0.seen, $0.check] } }
    }

    /// Was der Nutzer lesen darf. Ist eine Pflanze oder ein Pilz im Befund, schreibt die App jeden Satz selbst; die KI wählt nur Kennungen.
    /// Sonst bleiben Sätze der KI über Gras und Boden stehen, aber keiner über Gift, Essbarkeit, Kinder oder Tiere.
    /// Warnungen in weggelassenen Sätzen heben das Feld `toxic` an.
    var withoutAllClear: LawnAnalysis {
        guard checkedBy != Self.rules else { return self }
        var copy = self
        copy.checkedBy = Self.rules
        copy.weeds = weeds.map(\.checked)
        if !["small", "quarter", "half", "most"].contains(shareAffected) { copy.shareAffected = "none" }
        var general: PlantWords.Verdict?
        for sentence in freeTexts.flatMap(Sentences.split) {
            guard let verdict = PlantWords.verdict(sentence, in: .lawn), verdict != .clear, !PlantSafety.isMushroom(sentence) else { continue }
            let plain = PlantWords.plain(sentence)
            let named = copy.weeds.indices.filter { plain.contains(PlantWords.plain(copy.weeds[$0].name)) }
            for index in named.isEmpty ? Array(copy.weeds.indices) : named {
                copy.weeds[index].toxic = PlantWords.raised(copy.weeds[index].toxic, by: verdict)
            }
            if copy.weeds.isEmpty { general = PlantWords.stronger(general, verdict) }
        }
        if general != nil { copy.mayBePoisonous = true }
        let hasPlant = !weeds.isEmpty || isWeedPhoto || copy.mayBePoisonous == true || showsFungus || problems.contains { $0.kind == "weeds" }
            || freeTexts.contains(where: PlantSafety.isMushroom)
        return hasPlant ? copy.withFixedTexts : copy.withLawnTexts
    }

    /// Jeder Satz aus der App.
    private var withFixedTexts: LawnAnalysis {
        var copy = self
        copy.problems = problems.map { problem in
            var problem = problem
            problem.title = problem.fixedTitle
            var seen = Set<String>()
            problem.causes = problem.causes.map(\.withFixedTexts).filter { seen.insert($0.name).inserted }
            return problem
        }
        copy.note = ""
        copy.notFromPhoto = []
        copy.traits = traits.withReasons { key, trait in trait.fixedReason(key) }
        copy.headline = copy.fixedHeadline
        return copy
    }

    /// Sätze der KI nur über Gras und Boden; was wegfällt, ersetzt die App.
    private var withLawnTexts: LawnAnalysis {
        var copy = self
        copy.problems = problems.map { problem in
            var problem = problem
            if !PlantWords.isLabel(problem.title, in: .lawn) { problem.title = problem.fixedTitle }
            problem.causes = problem.causes.map { cause in
                let fixed = cause.withFixedTexts
                var cause = cause
                if !cause.name.isEmpty, !PlantWords.isLabel(cause.name, in: .lawn) { cause.name = fixed.name }
                cause.seen = PlantWords.lawnOnly(cause.seen)
                if cause.seen.isEmpty { cause.seen = fixed.seen }
                let check = PlantWords.lawnOnly(cause.check)
                cause.check = check.isEmpty && !cause.check.isEmpty ? fixed.check : check
                return cause
            }
            return problem
        }
        copy.note = PlantWords.lawnOnly(note)
        copy.notFromPhoto = notFromPhoto.map(PlantWords.lawnOnly)
        copy.traits = traits.withReasons { key, trait in
            let reason = PlantWords.lawnOnly(trait.reason)
            return reason.isEmpty && !trait.reason.isEmpty ? trait.fixedReason(key) : reason
        }
        copy.headline = PlantWords.lawnOnly(headline)
        if copy.headline.isEmpty { copy.headline = copy.fixedHeadline }
        return copy
    }

    /// Überschrift aus Problem und Namen: „Moos, dazu Weißklee, Löwenzahn“.
    private var fixedHeadline: String {
        var seen = Set<String>()
        let names = weeds.map(\.name).filter { seen.insert($0.lowercased()).inserted }.prefix(2).joined(separator: ", ")
        // Das Wort „Unkraut“ steht nur, wenn kein Name da ist.
        let titles = isWeedPhoto ? "" : problems.filter { names.isEmpty || $0.kind != "weeds" }.prefix(2).map(\.title).joined(separator: ", ").capitalizedFirst
        if names.isEmpty { return titles.isEmpty ? T(showsFungus ? "mark.fungus" : (isWeedPhoto ? "mark.weeds" : "home.history.untitled")) : titles }
        return titles.isEmpty ? names.capitalizedFirst : T("finding.plants", titles, names)
    }
}

extension LawnProblem {
    var fixedTitle: String {
        if isLawnDisease { return T("problem.disease") }
        return isMushroom ? T("mark.fungus") : T("problem.\(problemKind.rawValue)")
    }
}

extension Cause {
    static let kinds: Set<String> = ["light", "compaction", "wet", "acid_soil", "nutrients", "drought", "heat", "mowing", "wear", "animals", "pests", "disease", "age", "other"]

    /// Name, Merkmal und Probe aus der App; die KI wählt Art und Kennungen.
    var withFixedTexts: Cause {
        let known = kind.flatMap { Self.kinds.contains($0) ? $0 : nil } ?? "other"
        var cause = self
        cause.name = T("cause.\(known)")
        cause.seen = (evidence ?? []).compactMap(Evidence.init(rawValue:)).prefix(2).map(\.text).joined(separator: " ")
        cause.check = T("check.\(known)")
        return cause
    }
}

extension Trait {
    func fixedReason(_ key: String) -> String { level == .notVisible ? "" : T("reason.\(key).\(level.rawValue)") }
}

extension LawnTraits {
    func withReasons(_ reason: (String, Trait) -> String) -> LawnTraits {
        LawnTraits(density: Trait(level: density.level, reason: reason("density", density)), color: Trait(level: color.level, reason: reason("color", color)),
                   moss: Trait(level: moss.level, reason: reason("moss", moss)), weeds: Trait(level: weeds.level, reason: reason("weeds", weeds)))
    }
}

/// Was direkt am Handlungsschritt stehen muss. Eine Regel für Ergebnis, Anleitung, Startseite, Monatsliste, „Ich“, Mitteilung und geteilten Plan.
enum StepNotes {
    /// Handschuhe, Kinder und Tiere: beim Ausstechen immer, sonst sobald eine giftige oder unsichere Pflanze gefunden ist. Mit Namen, wenn bekannt.
    /// Weiß die App nichts über Giftigkeit, steht auch das da.
    static func plants(_ weeds: [Weed], digs: Bool) -> String? {
        guard digs || !weeds.isEmpty else { return nil }
        let groups: [(key: String, fits: (Weed) -> Bool)] = [
            ("safety.found.toxic", { $0.warning == .toxic }), ("safety.found.possible", { [.possible, .fungus].contains($0.warning) }),
            ("safety.found.unsure", { $0.warning == .unknown && $0.needsCare }), ("safety.found.unknown", { !$0.needsCare })
        ]
        let found = groups.compactMap { group -> String? in
            var seen = Set<String>()
            let names = weeds.filter(group.fits).map(\.name).filter { seen.insert($0.lowercased()).inserted }
            return names.isEmpty ? nil : T(group.key, names.prefix(3).joined(separator: ", "))
        }
        return (found + (digs || weeds.contains(where: \.needsCare) ? [T("safety.dig")] : [])).joined(separator: " ")
    }

    /// Beim Dünger: womit gerechnet ist und wann Kinder und Tiere wieder auf den Rasen dürfen.
    static func feed(_ dose: FeedDose?, showsAmount: Bool) -> [String] {
        (showsAmount && dose?.isAssumed == true ? [T("feed.assumed")] : []) + [T("safety.pets.short")]
    }
}
