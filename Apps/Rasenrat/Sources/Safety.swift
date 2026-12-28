import Foundation

/// Wie die App vor einer Pflanze warnt. „Harmlos“ oder „essbar“ gibt es bewusst nicht.
enum PlantWarning: Equatable {
    case toxic, possible, fungus
    /// Die App weiß nicht, ob sie giftig ist. Auch das steht da, dazu immer „Nie essen oder verfüttern“.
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
        ("hedera", [" efeu", " ivy ", "lierre", "hiedra", " edera ", " hera ", "klimop", "bluszcz"]),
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

    static func warning(name: String, botanical: String, toxic: String?) -> PlantWarning {
        if isMushroom(name) || isMushroom(botanical) { return .fungus }
        // Kennt die App die Pflanze, gilt ihr eigener botanischer Name, auch wenn die KI keinen nennt.
        let guide = PlantGuide.find(name: name, botanical: botanical)
        let plain = PlantWords.plain(name), latin = ([botanical] + (guide?.latin ?? [])).map(PlantWords.plain).joined()
        if toxic == "yes" || toxicPlants.contains(where: { latin.contains(" " + $0.botanical) || plain.contains(" " + $0.botanical + " ") || has(plain, $0.names) }) {
            return .toxic
        }
        return toxic == "possible" || (guide?.mayHarm ?? PlantGuide.mayHarm(name: name, botanical: botanical)) ? .possible : .unknown
    }

    /// Der Teil des Namens, der in der Warnliste steht: „Hundefreundlicher Hahnenfuß“ wird „Hahnenfuß“. `nil` = steht nicht darin.
    static func listedName(_ name: String) -> String? {
        let words = name.split { " ,;:()/".contains($0) }.map(String.init)
        for length in 1...5 where length <= words.count {
            for start in 0...(words.count - length) {
                let part = words[start..<(start + length)].joined(separator: " ")
                if has(PlantWords.plain(part), toxicNames) { return part.capitalizedFirst }
            }
        }
        return nil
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
        var worst: PlantWords.Verdict? = warning == .toxic ? .toxic : (warning == .possible ? .possible : nil)
        for text in [indicator] + solutions.map(\.step) { worst = PlantWords.stronger(worst, PlantWords.cleaned(text, in: .plant).warning) }
        let title = PlantWords.cleanedName(name)
        worst = PlantWords.stronger(worst, PlantWords.stronger(title.warning, PlantWords.cleanedName(botanical).warning))
        weed.toxic = PlantWords.raised(toxic, by: worst)
        weed.botanical = PlantWords.botanicalName(botanical)
        // Den Namen der KI zeigt die App nur, wenn er in ihren eigenen Listen steht. Sonst der botanische, sonst „Unbekannte Pflanze“.
        weed.name = PlantGuide.find(name: title.text, botanical: weed.botanical)?.name ?? PlantSafety.listedName(title.text)
            ?? (weed.botanical.isEmpty ? T("plant.unnamed") : weed.botanical)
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
    static let rules = 4

    /// Alle freien Texte der KI außer denen zu einzelnen Pflanzen.
    private var freeTexts: [String] {
        [headline, note] + notFromPhoto + traits.all.map(\.trait.reason) + problems.flatMap { [$0.title] + $0.causes.flatMap { [$0.name, $0.seen, $0.check] } }
    }

    /// Was der Nutzer lesen darf: jeder Satz aus der App. Die KI wählt nur Kennungen, mit und ohne Pflanze im Befund.
    /// Warnungen in ihren freien Sätzen heben das Feld `toxic` an, Entwarnungen senken nichts.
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
            let named = weeds.indices.filter { index in [weeds[index].name, copy.weeds[index].name].contains { plain.contains(PlantWords.plain($0)) } }
            for index in named.isEmpty ? Array(copy.weeds.indices) : named {
                copy.weeds[index].toxic = PlantWords.raised(copy.weeds[index].toxic, by: verdict)
            }
            if copy.weeds.isEmpty { general = PlantWords.stronger(general, verdict) }
        }
        if general != nil { copy.mayBePoisonous = true }
        copy.weeds = copy.weeds.mergedByName
        return copy.withFixedTexts
    }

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
        // Was ein Foto nicht zeigen kann, ergibt sich aus den möglichen Ursachen.
        var asked = Set<String>()
        copy.notFromPhoto = problems.flatMap(\.causes).compactMap(\.kind).filter { Cause.unseen.contains($0) && asked.insert($0).inserted }.map { T("open.\($0)") }
        copy.traits = traits.withReasons { key, trait in trait.fixedReason(key) }
        copy.place = place.flatMap { LawnPlace(rawValue: $0)?.rawValue }
        copy.headline = copy.fixedHeadline
        return copy
    }

    /// Überschrift aus Ort, Problem und Namen: „Am Zaun: Moos, kahle Stellen, dazu Weißklee“. Höchstens drei Funde.
    private var fixedHeadline: String {
        // Das Wort „Unkraut“ steht nur, wenn kein Name da ist.
        let shown = isWeedPhoto ? [] : Array(problems.filter { weeds.isEmpty || $0.kind != "weeds" }.prefix(2))
        let names = weeds.map(\.name).prefix(shown.count == 2 ? 1 : 2).joined(separator: ", ")
        let titles = LawnProblem.list(shown)
        guard !titles.isEmpty else {
            if !names.isEmpty { return names.capitalizedFirst }
            if showsFungus { return T("mark.fungus") }
            return isWeedPhoto ? T("mark.weeds") : traits.headline
        }
        let found = names.isEmpty ? titles : T("finding.plants", titles, names)
        return place.flatMap(LawnPlace.init(rawValue:)).map { T("finding.place", $0.text, found) } ?? found
    }
}

extension [Weed] {
    /// Zwei Einträge mit demselben Namen („Unbekannte Pflanze“) sind für den Nutzer einer; die stärkere Warnung gilt.
    var mergedByName: [Weed] {
        var result: [Weed] = []
        for weed in self {
            guard let index = result.firstIndex(where: { $0.name.lowercased() == weed.name.lowercased() }) else {
                result.append(weed)
                continue
            }
            result[index].toxic = PlantWords.raised(result[index].toxic, by: weed.toxic == "yes" ? .toxic : (weed.toxic == "possible" ? .possible : nil))
            if weed.confidence == "unsure" { result[index].confidence = "unsure" }
        }
        return result
    }
}

extension LawnTraits {
    /// Überschrift ohne Problem und ohne Pflanze: das schwächste Merkmal, sonst dass der Rasen gut steht.
    var headline: String {
        let worst = all.filter { [.weak, .fair].contains($0.trait.level) }.min { $0.trait.level.rank < $1.trait.level.rank }
        guard let worst else { return T(all.contains { $0.trait.level == .good } ? "headline.good" : "home.history.untitled") }
        return worst.trait.fixedReason(worst.key).trimmingCharacters(in: CharacterSet(charactersIn: "."))
    }
}

extension LawnProblem {
    var fixedTitle: String {
        if isLawnDisease { return T("problem.disease") }
        return isMushroom ? T("mark.fungus") : T("problem.\(problemKind.rawValue)")
    }

    /// „Moos, kahle Stellen“: In der Aufzählung beginnt nur ein deutsches Hauptwort groß.
    static func list(_ problems: [LawnProblem]) -> String {
        let isGerman = AppLocale.current.identifier.hasPrefix("de")
        return problems.enumerated().map { index, problem in
            let isNoun = isGerman && ![ProblemKind.barePatches, .yellowing, .brownPatches, .compaction, .tooMuchShade, .other].contains(problem.problemKind)
            return index == 0 || isNoun ? problem.title : problem.title.prefix(1).lowercased() + problem.title.dropFirst()
        }.joined(separator: ", ")
    }
}

extension Cause {
    static let kinds: Set<String> = ["light", "compaction", "wet", "acid_soil", "nutrients", "drought", "heat", "mowing", "wear", "animals", "pests", "disease", "age", "other"]

    /// Diese Ursachen kann kein Foto zeigen („open.<Art>“).
    static let unseen: Set<String> = ["acid_soil", "nutrients", "pests", "disease"]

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
