import Foundation

/// Kleinschreibung ohne Akzente und Vergleich mit Tippfehlern, für die Wortlisten auf dem iPhone.
enum Fold {
    static func text(_ raw: String) -> String {
        raw.lowercased()
            .replacingOccurrences(of: "ß", with: "ss").replacingOccurrences(of: "ł", with: "l").replacingOccurrences(of: "œ", with: "oe")
            // „can’t“ und „cant“ sind dasselbe Wort, „n’arrive“ sind zwei.
            .replacingOccurrences(of: "n’t", with: "nt").replacingOccurrences(of: "n't", with: "nt")
            .folding(options: .diacriticInsensitive, locale: Locale(identifier: "en_US_POSIX"))
    }

    static func words(_ folded: String) -> [String] {
        folded.components(separatedBy: CharacterSet.alphanumerics.inverted).filter { !$0.isEmpty }
    }

    /// Höchstens ein Buchstabe falsch, zu viel, zu wenig oder mit dem Nachbarn vertauscht.
    static func isClose(_ a: [Character], _ b: [Character]) -> Bool {
        if a == b { return true }
        let short = a.count <= b.count ? a : b, long = a.count <= b.count ? b : a
        guard long.count - short.count <= 1 else { return false }
        var i = 0
        while i < short.count, short[i] == long[i] { i += 1 }
        if short.count < long.count { return Array(short[i...]) == Array(long[(i + 1)...]) }
        if Array(a[(i + 1)...]) == Array(b[(i + 1)...]) { return true }
        return i + 1 < a.count && a[i] == b[i + 1] && a[i + 1] == b[i] && Array(a[(i + 2)...]) == Array(b[(i + 2)...])
    }

    /// Beginnt das Wort mit dem Stamm, höchstens ein Tippfehler?
    static func startsClose(_ word: String, _ stem: String) -> Bool {
        let letters = Array(word), wanted = Array(stem)
        // Der erste Buchstabe stimmt fast immer; ohne diese Regel träfen zu viele fremde Wörter.
        guard letters.first == wanted.first else { return false }
        return [wanted.count - 1, wanted.count, wanted.count + 1].contains { count in
            letters.count >= count && isClose(Array(letters.prefix(count)), wanted)
        }
    }
}

/// Liest die freie Notiz vor dem Foto auf dem iPhone, bevor irgendetwas verschickt wird: Notfälle und Gifte in acht Sprachen, auch umgangssprachlich
/// und mit Tippfehlern. Was klar ist, führt sofort zur Notfall-Seite; was unklar ist, wird nachgefragt. Nichts gefunden heißt nie „harmlos“.
enum NoteCheck {
    struct Reading: Equatable {
        /// Klare Notfälle (Kennungen wie in `Triage`).
        var alarms: [String] = []
        /// Könnte ein Notfall sein: Die App fragt nach.
        var questions: [String] = []
        /// Schmerzen, oder ein Hund frisst nicht: mindestens „heute“.
        var raisesToday = false
        /// Trinkt plötzlich viel mehr: mindestens „in den nächsten Tagen“.
        var raisesSoon = false
        /// Wort für Wort als alltäglich verstanden (`CalmNote`). Entscheidet nur noch, ob „Deine Notiz hat die App nicht bewertet“ dasteht.
        var isCalm = false
    }

    /// Länger schickt der Vermittler nichts weiter; die App zeigt die Grenze an, statt still abzuschneiden.
    static let limit = 300

    static func limited(_ text: String) -> String {
        var out = text
        while out.utf16.count > limit { out.removeLast() }
        return out
    }

    /// Merkt sich die letzten Notizen: Seite, Übergang zum Foto und Ergebnis fragen denselben Text oft hintereinander.
    static func read(_ note: String, species: Species, language: String = AppLang.current) -> Reading {
        cache.value(for: [language, species.rawValue, note]) { evaluate(note, species: species, language: language) }
    }

    private static let cache = Cache()

    private final class Cache: @unchecked Sendable {
        private let lock = NSLock()
        private var known: [[String]: Reading] = [:]

        func value(for key: [String], _ make: () -> Reading) -> Reading {
            lock.lock()
            let old = known[key]
            lock.unlock()
            if let old { return old }
            let new = make()
            lock.lock()
            if known.count >= 20 { known.removeAll() }
            known[key] = new
            lock.unlock()
            return new
        }
    }

    private static func evaluate(_ note: String, species: Species, language: String) -> Reading {
        var alarms: [String] = [], questions: [String] = [], today = false, soon = false, isFirm = false
        func add(_ id: String, _ isClear: Bool) {
            if isClear { if !alarms.contains(id) { alarms.append(id) } } else if !questions.contains(id) { questions.append(id) }
        }
        let isInMouthOrOutside = Fold.words(Fold.text(note)).contains { word in (ingest + past + outside).contains { hasStem(word, $0) } }
        for clause in clauses(note) {
            let words = Fold.words(clause)
            guard !words.isEmpty else { continue }
            let isPast = words.contains(where: longAgo.contains)
            let initials = words.map(initial)
            for rule in rules where rule.applies(to: species) && rule.matches(words, initials) {
                if neverCalm.contains(rule.flag) { isFirm = true }
                switch rule.flag {
                case "pain": today = true
                case "thirst": soon = true
                default: add(rule.reports, rule.isClear && !isPast)
                }
            }
            switch food(words) {
            case .none: break
            case .some(let isLong):
                switch species {
                case .rabbit, .small_pet, .bird: add("rabbit_food", true)
                case .cat: add("cat_food", isLong)
                case .dog, .other: today = true
                }
            }
            let toxins = FoodSafety.matches(in: [clause], species: species, language: language)
            if !toxins.isEmpty {
                let ate = words.contains { word in ingest.contains { hasStem(word, $0) } }
                // Nur „kein Gift gefressen“ verneint; „frisst nicht und hat Gift gefressen“ bleibt ein Notfall.
                let eating = words.indices.filter { i in ingest.contains { hasStem(words[i], $0) } }
                let poisons = words.indices.filter { !FoodSafety.matches(in: [words[$0]], species: species, language: language).isEmpty }
                let denied = [eating, poisons].contains { spots in !spots.isEmpty && spots.allSatisfy { isNegated(words, at: $0) } }
                let isSkin = isSkinFungus(words, toxins.map(\.id), isInMouthOrOutside: isInMouthOrOutside)
                if ate { add("poison", !denied) } else if !isSkin { add("poison", false) }
                // „Pilz im Maul“ bleibt eine Frage, auch wenn jedes Wort für sich alltäglich ist.
                if !isSkin, toxins.contains(where: { $0.id == "mushroom" }) { isFirm = true }
            } else if ateSomething(words) {
                // Etwas gefressen, das keine Liste kennt: nachfragen statt schweigen.
                add("poison", false)
            }
        }
        // „gelb“, „schwarzer Kot“, „sieht nichts“ und „nur ein Tropfen“ bleiben offen, auch wenn jedes Wort für sich alltäglich ist.
        let isCalm = alarms.isEmpty && !today && !soon && !isFirm && CalmNote.isUnderstood(note)
        return Reading(alarms: alarms, questions: isCalm ? [] : questions.filter { !alarms.contains($0) }, raisesToday: today, raisesSoon: soon, isCalm: isCalm)
    }

    /// Hautpilz ist gemeint, wenn im selben Teilsatz eine Körperstelle steht („Pilz am Ohr“, „Pilz oder trockene Haut“) und die ganze Notiz nichts von
    /// Maul, Fressen, Lecken, Garten oder Finden sagt. „Ist das ein Pilz?“ allein kann den Pilz im Garten meinen und fragt nach Gift.
    private static func isSkinFungus(_ words: [String], _ toxins: [String], isInMouthOrOutside: Bool) -> Bool {
        toxins == ["mushroom"] && !isInMouthOrOutside && words.contains(where: fungus.contains) && words.contains { word in onBody.contains { hasStem(word, $0) } }
    }

    private static let fungus: Set<String> = [
        "pilz", "pilze", "fungus", "champignon", "champignons", "hongo", "hongos", "fungo", "funghi", "fungos", "grzyb", "grzyba", "grzyby", "grzybica", "grzybice", "grzybicy"
    ]
    private static let onBody = split("""
        haut ohr ohren pfote pfoten fell kralle krallen zehe zehen bauch rucken skin ear ears paw paws fur coat claw claws peau oreille patte pelage poil griffe \
        piel oreja oido pata patas pelo pelle orecchi zampa zampe pele orelha ouvido huid oor oren poot poten vacht skora skorze ucho uchu uszach lapa lapie lapach siersc
        """)
    private static let outside = split("""
        maul mund schnauze zunge zahn zahne kaut kauen gebissen beisst spuck ausgespuckt apport gefund findet garten wald wiese gassi spaziergang draussen park gras gegraben ausgegraben \
        buddel gift giftig giftpilz geruch geschnuff schnuffel kuche mouth tongue teeth bite biting spat spit garden yard lawn grass woods forest walk park outside found find sniff poison toxic \
        gueule bouche langue dents grignot croqu recrach jardin foret bois promenade pelouse herbe parc dehors trouve boca lengua dientes muerd mordio escup bosque paseo cesped hierba \
        parque fuera encontr veneno bocca lingua denti morso sputa giardino bosco passeggiata prato erba parco fuori trovat veleno dentes morde cuspi jardim quintal mata passeio relva fora \
        bek mond tong tanden knabbel bijt uitgespuugd spuug tuin bos wandel buiten gevonden vond giftig pysk pyszcz jezyk zeby zebach zuje gryz wyplu ogrod las lesie lasu spacer trawa trawie \
        trawnik parku dworze znalaz trujac trucizn
        """)

    private static let neverCalm: Set<String> = ["foreign", "yellow", "black_stool", "blind", "urine", "discharge", "bruises", "drool", "pupils", "breath_odd", "gums_pale"]

    /// „hat … gefressen“, ohne dass es um den Appetit geht („hat gut gefressen“).
    private static func ateSomething(_ words: [String]) -> Bool {
        guard !words.contains(where: { word in negations.contains(word) || wellFed.contains { hasStem(word, $0) } }) else { return false }
        return words.indices.contains { i in
            if past.contains(where: { hasStem(words[i], $0) }) { return true }
            // „a mangé“, „ha comido“: ohne Hilfsverb ist es die Gegenwart.
            return i > 0 && ["mange", "avale", "comido", "mangiato", "mangiata"].contains(words[i]) && ["a", "ha", "tout", "tudo"].contains(words[i - 1])
        }
    }

    private static let past = split("gefress aufgefress verputz geklaut gemopst genascht geknabber angeknabber zerkaut ate eaten chewed devoured inhaled comeu opgegeten gegeten zjadl zjadla")
    private static let wellFed = split("gut normal viel wenig weniger brav alles well fine less more bien normalmente bene bem goed dobrze normalnie minder mniej menos meno moins")

    /// Teilsätze nach Satzzeichen. „aber“ trennt nicht: „will brechen aber es kommt nix“ gehört zusammen.
    static func clauses(_ note: String) -> [String] {
        var text = " " + Fold.text(note) + " "
        for phrase in unsure { text = text.replacingOccurrences(of: phrase, with: " ") }
        return text.components(separatedBy: CharacterSet(charactersIn: ".,;:!?\n()"))
    }

    // MARK: Regeln

    /// Alle Wörter müssen im selben Teilsatz stehen, egal in welcher Reihenfolge. „a/b“ = eins davon, „!a“ = darf nicht vorkommen, „#“ = eine Zahl ab 3.
    /// Bis drei Buchstaben zählt das ganze Wort, sonst der Wortanfang, ab sieben Buchstaben mit einem Tippfehler.
    private struct Rule {
        let flag: String
        let isClear: Bool
        let needs: [[String]]
        let excludes: [String]
        /// Anfangsbuchstaben je Bedingung: Die meisten Regeln fallen damit weg, ohne ein Wort zu vergleichen.
        let initials: [UInt64]

        init(flag: String, isClear: Bool, pattern: String) {
            self.flag = flag
            self.isClear = isClear
            let parts = pattern.split(separator: " ").map(String.init)
            needs = parts.filter { !$0.hasPrefix("!") }.map { $0.split(separator: "/").map(String.init) }
            excludes = parts.filter { $0.hasPrefix("!") }.map { String($0.dropFirst()) }
            initials = needs.map { $0.reduce(0) { $0 | NoteCheck.initial($1) } }
        }

        /// Einige Regeln gelten nur für bestimmte Tiere und melden ein bekanntes Warnzeichen.
        var reports: String {
            switch flag {
            case "permethrin", "foreign": return "poison"
            case "droppings", "refuses": return "rabbit_food"
            case "cat_pant", "breath_odd": return "breathing"
            case "gums_pale": return "gums"
            default: return flag
            }
        }

        func applies(to species: Species) -> Bool {
            switch flag {
            case "permethrin": return species == .cat
            case "droppings": return species == .rabbit || species == .small_pet
            case "bird_fluffed": return species == .bird
            case "cat_pant": return species == .cat
            case "refuses": return species == .rabbit || species == .small_pet
            default: return true
            }
        }

        func matches(_ words: [String], _ first: [UInt64]) -> Bool {
            let all = first.reduce(0, |)
            guard initials.allSatisfy({ $0 & all != 0 }) else { return false }
            var used: [Int] = []
            for (options, start) in zip(needs, initials) {
                // „kein Durchfall und erbricht dauernd“: Es zählt das Zeichen, das nicht verneint ist.
                let hits = words.indices.filter { i in first[i] & start != 0 && !used.contains(i) && options.contains { hasStem(words[i], $0) } }
                guard let index = hits.first(where: { !NoteCheck.isNegated(words, at: $0) }) ?? hits.first else { return false }
                used.append(index)
            }
            if words.indices.contains(where: { i in excludes.contains { hasStem(words[i], $0) } && !NoteCheck.isNegated(words, at: i) }) { return false }
            return !isDenied(words, used)
        }

        /// „kein Krampf“, „blutet nicht“; „krampft nicht mehr“ bleibt ein Notfall. Im Zweifel gilt der Notfall.
        private func isDenied(_ words: [String], _ used: [Int]) -> Bool {
            guard let first = used.min(), let last = used.max() else { return false }
            if NoteCheck.isNegated(words, at: first) { return true }
            guard last + 1 < words.count, afterVerb.contains(words[last + 1]) else { return false }
            // „reagiert nicht“ gehört zum Zeichen selbst.
            if needs.contains(where: { $0.contains(words[last + 1]) }) { return false }
            // Eine Blutung, die aufgehört hat, ist kein Notfall mehr; ein Krampf, der vorbei ist, schon.
            let next = last + 2 < words.count ? words[last + 2] : ""
            if flag == "bleeding", !isClear, ["mehr", "meer", "plus"].contains(next) { return true }
            return next.isEmpty || ["und", "aber", "oder", "en", "maar", "of", "et", "mais", "ou"].contains(next)
        }
    }

    // MARK: Verneinung

    /// Steht die Verneinung direkt vor diesem Wort? Sie gilt nur für das eigene Wort: In „frisst nicht und krampft“ und „es geht ihm nicht gut
    /// und er krampft“ bleibt der Krampf. Über eine Aufzählung reicht sie nur bei bekannten Zeichen („kein Fieber oder Erbrechen“).
    fileprivate static func isNegated(_ words: [String], at index: Int) -> Bool {
        var i = index - 1
        func skipArticles() { while i >= 0, articles.contains(words[i]) { i -= 1 } }
        skipArticles()
        while i >= 1, either.contains(words[i]), isSign(words[i - 1]) {
            i -= 2
            skipArticles()
        }
        guard i >= 0 else { return false }
        if i >= 1, having.contains(words[i]), beforeVerb.contains(words[i - 1]) { return true }
        let word = words[i]
        if beforeNoun.contains(word) || beforeVerb.contains(word) { return true }
        // „hat nicht gekrampft“ und „pas de sang“, aber nicht „frisst nicht krampft“.
        guard afterVerb.contains(word) else { return false }
        return ["de", "d"].contains(words[i + 1]) || (i >= 1 && helpers.contains(words[i - 1]))
    }

    /// Verneinte bekannte Zeichen ab `start` („kein Durchfall“, „no vomiting or diarrhea“, „blutet nicht“): Ende des Stücks, sonst `nil`.
    static func deniedSigns(_ words: [String], from start: Int) -> Int? {
        if isSign(words[start]), start + 1 < words.count, afterVerb.contains(words[start + 1]) {
            let more = start + 2 < words.count && ["mehr", "meer", "plus"].contains(words[start + 2])
            return start + (more ? 3 : 2)
        }
        guard negations.contains(words[start]) else { return nil }
        var i = start + 1
        while i < words.count, articles.contains(words[i]) || having.contains(words[i]) { i += 1 }
        guard i < words.count, isSign(words[i]) else { return nil }
        i += 1
        while i + 1 < words.count, either.contains(words[i]) || ["und", "and", "et", "y", "e", "en", "i"].contains(words[i]) {
            var next = i + 1
            while next < words.count, negations.contains(words[next]) || articles.contains(words[next]) { next += 1 }
            guard next < words.count, isSign(words[next]) else { break }
            i = next + 1
        }
        return i
    }

    private static func isSign(_ word: String) -> Bool { signs.contains { hasStem(word, $0) } }
    private static let signs = split("""
        fieber fever fievre fiebre febbre febre koorts goraczk durchfall diarr biegunk erbrech erbroch gebroch vomi wymiot wymiotuj braak braken overgegeven husten hustet cough toux tousse tos tosse \
        hoest kaszl kasze blut geblut blood bleed sang saign sangr sangui sangue bloed krew krwi krwaw schmerz pain douleur dolor dolori dolore dor dores pijn bolu krampf seizure convuls stuip drgaw
        """)
    private static let articles: Set<String> = ["ein", "eine", "einen", "any", "an", "de", "d", "des", "un", "une", "una", "uma", "les", "los", "las", "die", "den", "das"]
    private static let having: Set<String> = ["have", "having", "has", "had", "ha", "tiene", "ha", "tem", "hay", "ma", "mial", "miala", "bylo", "avuto"]
    private static let either: Set<String> = ["oder", "noch", "or", "nor", "ni", "ou", "of", "o", "lub", "ani"]
    /// Vor einem Hauptwort, vor dem Verb, hinter dem Verb.
    private static let beforeNoun: Set<String> = ["kein", "keine", "keinen", "keinerlei", "ohne", "without", "sans", "sin", "senza", "sem", "geen", "zonder", "bez", "brak", "ni", "nor", "ani"]
    private static let beforeVerb: Set<String> = ["no", "not", "never", "isnt", "hasnt", "doesnt", "didnt", "non", "nao", "nunca", "nie", "nigdy"]
    private static let afterVerb: Set<String> = ["nicht", "niet", "pas", "nooit", "jamais"]
    private static let helpers: Set<String> = ["hat", "habe", "haben", "ist", "war", "wurde", "wird", "hatte", "heeft", "is", "was", "werd", "a", "est", "avait"]

    /// Ein Bit je Anfangsbuchstabe; „#“ steht für jede Ziffer.
    fileprivate static func initial(_ word: String) -> UInt64 {
        guard let letter = word.utf8.first else { return 0 }
        switch letter {
        case 97...122: return 1 << UInt64(letter - 97)
        case 48...57, 35: return 1 << 26
        default: return 1 << 27
        }
    }

    fileprivate static func hasStem(_ word: String, _ stem: String) -> Bool {
        if stem == "#" { return (Int(word) ?? 0) >= 3 }
        // Der erste Buchstabe muss immer stimmen; das spart bei vielen Regeln fast alle Vergleiche.
        guard word.utf8.first == stem.utf8.first else { return false }
        if stem.utf8.count <= 3 { return word == stem }
        if word.hasPrefix(stem) { return true }
        // „schlaff“ ist fast „schlaf“, „mordida“ (gebissen) fast „morbida“ (weich).
        return stem.count >= 7 && stem != "schlaff" && !word.hasPrefix("morbid") && Fold.startsClose(word, stem)
    }

    fileprivate static let negations: Set<String> = [
        "kein", "keine", "keinen", "keinerlei", "nicht", "ohne", "nie", "no", "not", "without", "never", "isnt", "hasnt", "doesnt", "didnt", "pas", "sans",
        "jamais", "sin", "nunca", "non", "senza", "nao", "sem", "geen", "niet", "zonder", "nooit", "bez", "brak", "nigdy"
    ]
    /// „hatte früher mal epileptische Anfälle“: kein Alarm, aber eine Frage.
    private static let longAgo: Set<String> = ["fruher", "damals", "formerly", "previously", "autrefois", "passato", "antigamente", "vroeger", "kiedys", "dawniej"]

    /// „weiß nicht, ob“ ist keine Verneinung, sondern ein Verdacht.
    private static let unsure = [
        "weiss nicht", "keine ahnung", "nicht sicher", "not sure", "dont know", "no idea", "ne sais pas", "sais pas", "no se si", "no estoy segur", "non so", "non sono sicur",
        "nao sei", "nicht so gern", "not so keen", "weet niet", "niet zeker", "nie wiem", "nie jestem pewn"
    ]

    /// Kommen in harmlosen Notizen vor („Pilz im Ohr“, „Tablette vom Tierarzt“) und zählen nur, wenn davon gefressen wurde.
    private static let everyday: Set<String> = ["medicine", "mushroom", "caffeine", "alcohol", "gum", "cleaner", "fertilizer", "onion", "cannabis"]

    /// Gefressen, geleckt, geschluckt, getrunken.
    private static let ingest: [String] = split("""
        friss fress gefress auffress aufgefress gegess gefuttert verputz geklaut erwisch knabber geknabber angeknabber leckt geleckt aufgeleckt abgeleckt \
        genascht verschlung verschlingt verschluck geschluckt getrunken gesoffen gekaut zerkaut zerbissen vertilgt runtergeschl \
        ate eat eats eaten eating chew lick drank drunk swallow ingest stole nibbl gobbl into mange avale leche bu croqu machouill ingere devor \
        comio comido comi comer traga trago lamio lamid bebio bebid mordisqu mastic ingeri mangiat mangia ingoiat inghiott leccat bevut rosicchi \
        comeu engoli lambeu bebeu mastig roeu ingeriu gegeten opgegeten eet gelikt opgelikt gedronken gekauwd geknabbel ingeslikt doorgeslikt binnengekregen \
        zjadl zjada polkn poliz lizal wypil zul pogryzl nazar
        """)

    /// Tier frisst nicht. Ergebnis: `true` = seit einem Tag oder länger, `false` = ohne Angabe, `nil` = nichts davon.
    private static func food(_ words: [String]) -> Bool? {
        let pairs: [(String, String)] = [
            ("angeruhrt ruhrt mummelt mummeln friss frisst fressen gefressen fressn isst", "nicht nichts nix nichs kein keine kaum"), ("eat eats eating eaten ate", "not isnt hasnt wont doesnt didnt nothing stopped refus refuses refusing barely never"),
            ("mange manger mangé", "plus pas rien"), ("come comer comido comio", "no nada sin apenas ya"), ("mangia mangiare mangiato", "non niente nulla smesso"),
            ("come comer comeu", "nao nada sem"), ("eet eten gegeten", "niet niets niks geen"), ("je jesc jadl jadla zjadl", "nie nic"),
            ("appetit appetitlos fresslust appetite apetito appetito apetite eetlust apetyt apetytu", "kein keine no lost keinen perdu plus pas sin perdido non perso sem perdeu geen brak stracil appetitlos")
        ]
        let isOff = pairs.contains { verbs, off in
            let a = Set(split(verbs)), b = Set(split(off))
            guard let i = words.firstIndex(where: a.contains) else { return false }
            // „frisst nichts vom Boden“, „hat kein Gift gefressen“: nur, wenn die Verneinung beim Verb steht.
            return words.indices.contains { abs($0 - i) <= 5 && b.contains(words[$0]) }
        }
        guard isOff, !words.contains(where: { word in normal.contains { hasStem(word, $0) } }) else { return nil }
        return words.contains { word in long.contains { hasStem(word, $0) } }
    }

    private static let normal = split("gift poison veneno veleno boden floor")
    private static let long = split("""
        tag tage tagen tags woche wochen gestern vorgestern ganzen day days week yesterday jour jours semaine dia dias semana ayer ontem giorn ieri settimana \
        dag dagen gisteren week dni dnia dzien doby wczoraj tydzien 24 36 48
        """)

    private static func split(_ text: String) -> [String] { text.split(whereSeparator: \.isWhitespace).map(String.init) }

    private static let rules: [Rule] = {
        var out: [Rule] = []
        for line in table.split(separator: "\n") {
            let parts = line.split(separator: "|", maxSplits: 2).map { $0.trimmingCharacters(in: .whitespaces) }
            guard parts.count == 3 else { continue }
            for pattern in parts[2].split(separator: ";") {
                out.append(Rule(flag: parts[0], isClear: parts[1] == "klar", pattern: String(pattern)))
            }
        }
        return out
    }()

    /// Warnzeichen | klar oder frage | Muster; Muster … (gefaltet: ohne Akzente, klein). Quellen je Zeichen: APP.md.
    private static let table = """
    breathing | klar | kein/kaum/schnappt/japst/ringt luft; japst; erwurg; erdrossel; strangul; atemnot; atmet/atmung/atmen/atmed schwer/nicht/kaum/flach/pump/hechelnd/rasselnd/stossweise/probleme; rochel; erstick; zunge/lefzen blau/lila; atmet offen schnabel/maul
    breathing | frage | atmet schnell/komisch/laut; keuch; breathing fast/weird/funny; wheez; respire vite; respira rapido; respira veloce; ademt snel; oddycha szybko; husten/hustet/coughing/tousse; piept atmen
    breathing | klar | cant/cannot/hardly/barely/struggl/trouble/difficult/labored/laboured/heavy/heavily/stopped/hard breath; not breathing !normal; gasp; open mouth breath; boca aberta/abierta; bocca aperta; gueule ouverte; open bek; otwart pysk/pyszczek; chok !chocolate; suffocat; tongue/gums/lips blue/purple
    breathing | klar | respire/respirer plus/pas/mal/peine/difficil; etouff; suffoqu; langue bleu; respira/respirar no/mal/dificult/cuesta/apenas; ahoga; asfixi; lengua azul/morada; respira/respirare/respiro non/male/fatica/difficolt/affann; soffoc; lingua blu/viola
    breathing | klar | respira/respirar nao/mal/dificuld/custo/custa; sufoc; falta ar; lingua azul/roxa; geen/nauwelijks lucht; ademt/ademen/ademhaling/adem niet/moeilijk/zwaar/nauwelijks; ademt/ademen/ademhaling slecht; benauwd; stikt/stikken; gewurgd; tong blauw/paars
    breathing | klar | oddych/oddech nie/ciezko/trudno/ledwo/problem; dusi; dusznosc; jezyk siny/niebiesk/fiolet
    collapse | klar | krampft/krampfe/krampfend/krampfen/krampfanf; krampf !mager; epilep; anfall !hust; umgekippt; umgefallen; umgeklappt; zusammengebroch; zusammengesackt; zusammengeklappt; schaum maul/mund/schnauze/vorm; zuckt/zuckungen/zucken !schlaf ganz/ganzen/korper/unkontrolliert; zusammenbruch; kollabier; ohnmacht; bewusstlos; steht nicht auf; kommt/kann nicht aufstehen/hoch/stehen/laufen/hinterlaufe/beine; bewegt nicht/kaum; kalt bewegt/reagiert; steif ganz/ganzen/korper; seite strampelt/rudert; reagiert/ansprechbar nicht/kaum; taumel; torkel; schwankt; wankt; zittert ganz/ganzen/uberall/komplett; liegt nur/seite reagiert/apathisch; leblos
    collapse | frage | hecho polvo; steif; zuckt/zuckungen; zittert/zittern; apathisch; teilnahmslos; shaking/trembling/tremor; faint; lethargic; tremble; abattu; tiembla/temblando/temblores; ataque; trema/tremori; treme/tremer; trilt/rilt; sloom; drzy/drzenie; apatyczn; sehr schlapp; ganz schlapp
    collapse | klar | seizure/seizures/seizing/siezure; having fit/fits; convuls; konvuls; collaps; unconscious; passed out; fainted; unresponsive; eyes rolling/rolled; stiff legs/body; not/isnt/wont respond/responding/responsive; cant/cannot/unable stand/standing/walk; cant/cannot/wont/unable get up; stagger; wobbl; stumbling; shaking all/whole/uncontrollably; blackout; foam/foaming/frothing; twitching; ecume/bave mousse; espuma boca; schiuma bocca; schuim bek/mond; piana pysk/pyska; pian pysk
    collapse | klar | crise epilep/convuls; inconscient; evanoui; effondr; ecroul; tient plus debout; leve/lever/relever/relève plus/pas; titub; vacill; tremble tout/partout/corps; reagit/repond plus/pas; malaise
    collapse | klar | desmay; inconsciente; desplom; colaps; levanta/levantarse no; mantiene/tiene no pie/pies; tambale; reacciona/responde no; tiembla todo/entero; ataque epilep
    collapse | klar | svenut; privo sensi; incosciente; collass; crollat; alza/alzarsi/alzare non; regge non piedi/zampe; barcoll; reagisce/risponde non; trema tutto; crisi epilet/convuls
    collapse | klar | desmai; levanta/levantar nao; cambale; reage/responde nao; treme todo; caiu lado; ataque epilet
    collapse | klar | stuip; toeval/toevallen; flauwgevall; flauw gevallen; bewusteloos; ingestort; zakt/zakte elkaar; opstaan/staan niet; staat niet op; waggel; wankel; reageert niet; trilt hele/helemaal; in/door elkaar gezakt
    collapse | klar | drgawk; padaczk; atak padacz; zemdla; nieprzytomn; upadl; przewrocil; zaslabl; wstaje/wstac/wstanie nie; reaguje nie; zatacza; chwieje; trzesie caly/cala/cale; stracil przytomnosc
    heat | klar | hitzschlag; uberhitz; sonnenstich; heiss/heissen/hitze auto/wagen; overheat; heatstroke; heat stroke/exhaustion; hot car; coup chaleur; surchauff; voiture chaud/soleil/chaleur; golpe calor; insolacion; coche calor/sol
    heat | klar | colpo calore/sole; macchina caldo/calda/sole/calore; insolacao; carro quente/calor/sol; hitteslag; zonnesteek; oververhit; auto hete/warme/heet/hitte; udar slonecz/ciepln; udar; przegrz; samochod/samochodzie/aucie gorac/nagrzan/upal
    heat | klar | auto eingesperrt/eingeschlossen; hechelt irre/verruckt/wahnsinnig
    cat_pant | klar | hechelt/hecheln/panting/halete/jadea/ansima/ofega/hijgt/dyszy
    refuses | klar | will/mag nicht/kein/keine heu/petersilie/futter/leckerli/salat/mohre/karotte
    foreign | frage | hatte/hielt ihn/es/das/was/etwas/sowas maul/mund/schnauze; farbe/lack/shampoo/salbe/creme/spray/streusalz leckt/geleckt/schleckt/geschleckt/probiert; had it/this/that/something mouth
    foreign | frage | l avait gueule/bouche; avait quelque gueule/bouche; tenia lo/la/algo/esto boca; aveva lo/la/qualcosa/questo bocca; tinha isto/isso/algo/o/a boca; had het/hem/dit/iets bek/mond; mial/miala go/to/cos pysk/pyszcz
    foreign | frage | licked/licking paint/shampoo/cream/ointment; leche peinture/shampooing/shampoing/creme; lamido/lamio/lame pintura/champu/crema; leccato/lecca vernice/shampoo/crema; lambeu/lambe tinta/champo/creme
    foreign | frage | gelikt/likt verf/shampoo/zalf/creme; lizal/lizala/lize farbe/farba/szampon/masc/krem
    foreign | frage | salz leckt/geleckt/schleckt/geschleckt/gefressen; salt lick/licks/licked/licking; sel leche/lape; sal lame/lamio/lamido/lamiendo/lambe/lambeu/lamber; sale lecca/leccato/leccando/leccare; zout/strooizout/pekel likt/gelikt; sol/soli lizal/lizala/lize/zlizuje
    foreign | frage | shampoo getrunken/trinkt/gesoffen/sauft/schluckt/geschluckt/gefressen; shampoo drank/drunk/drink/swallow; shampoing/shampooing bu/boit/avale; champu bebio/bebido/bebe/trago; shampoo bevuto/beve/ingoiat/inghiott; champo bebeu/bebe/engoliu; shampoo gedronken/drinkt/dronk/ingeslikt; szampon wypil/wypila/pije/polknal
    foreign | frage | farbe/lack im maul/mund/schnauze !fell !haar; paint mouth/muzzle; peinture gueule/bouche; pintura boca; vernice bocca; tinta boca; verf bek/mond; farba/farbe/farby/lakier pysk/pyszcz
    maggots | klar | maden/fliegenmaden; maggot; flystrike; asticot; larves/vers plaie; gusanos/larvas herida/culo/piel; larve ferita/pelle; larvas ferida/pele; vliegenmaden; larwy; muszyc
    heat | frage | hechelt stark/extrem/standig/dauernd; panting heav/nonstop/lot; halete beaucoup; jadea mucho; ansima molto; ofega muito; hijgt erg/veel/hevig; dyszy mocno/bardzo
    bleeding | klar | blutet/blutung/bluten stark/viel/hort/heftig/stoppen/uberall/spritzt; blut viel/uberall/lache/spritzt/verliert; gebissen !zecke !floh !mucke; gebissn !zecke !floh !mucke; bisswunde; bissverletz; biss !zecke !floh !bisschen; beisserei; rauferei; abgerissen; tiefe/tiefer/klaffend/offene wunde/schnitt/fleischwunde; schlangenbiss; schlange !schlangenmuster; schnittwunde
    bleeding | frage | blutet; bluten; blut; bleeding; blood; saigne; sang; sangra; sangre; sanguina; sangue; bloedt; bloed; krwawi; krew/krwi
    bleeding | klar | wont/doesnt/not/cant stop bleeding; bleed heav/lot/badly/much/profus/everywhere; bitten !tick !flea !mosquito !nails; bite wound/wounds; snake/dog bite/bit/attack; snakebite; attacked; deep wound/cut; gash; lots blood
    bleeding | klar | saigne/sang beaucoup/arrete/abond/partout; hemorrag; mordu !tique !puce; morsure !tique !puce; serpent/vipere; plaie profonde/ouverte; coupure profonde
    bleeding | klar | sangra/sangrar/sangre mucho/mucha/para/abundante; mordido/mordida/mordio/mordedura !garrapata !pulga; serpiente/vibora; herida profunda/abierta; sangrado abundante
    bleeding | klar | sangue/sanguina molto/tanto/smette/fiotti/ferma; emorrag; morso/morsicato/morsa !zecca !pulce; serpente/vipera; ferita profonda/aperta
    bleeding | klar | sangra/sangue muito/para/bastante; mordido/mordida/mordeu !carraca !pulga; cobra; ferida profunda/aberta
    bleeding | klar | bloedt/bloeden/bloed hevig/veel/erg/stopt/stoppen/overal; gebeten !teek !vlo; beet !teek !vlo !beetje; slang; diepe/open wond/snee
    bleeding | klar | krwawi/krew/krwi/krwawienie bardzo/mocno/silnie/duzo/mnostwo/przesta; krwotok; pogryz; ugryz !kleszcz !pchl; zmija/waz; gleboka/otwarta rana
    blood | klar | blut/blutig/blutiger/blutigen/bluttropf kot/stuhl/urin/pipi/kacke/durchfall/haufen/kacka/hundehaufen/erbrochen/stuhlgang; bricht/erbricht/kotzt/spuckt/hustet/speit/gekotzt blut; blood/bloody stool/poop/poo/pee/urine/diarrhea/diarrhoea/vomit/vomiting/feces/faeces/cough/coughing/puke/throwing/nose; pissing/peeing blood
    blood | klar | sang selles/selle/urine/urines/vomi/vomit/vomis/crotte/crottes/pipi/diarrhee/tousse/caca; sangre heces/orina/vomita/vomito/vomitando/caca/pipi/pis/diarrea/tose; sangue feci/urina/urine/vomita/vomito/pipi/cacca/diarrea/tosse
    blood | klar | sangue fezes/urina/vomita/vomitou/vomito/coco/xixi/diarreia/tosse; bloed ontlasting/urine/plas/poep/braakt/spuugt/hoest/kotst/diarree/kots; krew/krwia/krwi/krwawa/krwawy kal/kale/kupa/kupie/mocz/moczu/wymiot/wymiotuje/siku/biegunk/kaszl/stolec/stolcu
    vomit | klar | erbrochen/erbricht/erbrechen/kotzt/gekotzt/bricht/ubergibt/ubergeben/kotzen/durchfall standig/dauernd/mehrmals/mehrfach/oft/hort/immer/#/ununterbrochen/stundlich/ganze
    vomit | frage | erbrochen; erbricht; erbrechen; kotzt; gekotzt; ubergeben; ubergibt; bricht; durchfall; dunnpfiff; vomit; threw up; throwing/throws up; puk; diarrh; vomi; diarre; vomita; diarrea; diarreia; braakt; overgegeven; gekotst; kotst; spuugt; gespuugd; diarree; wymiot; biegunk
    vomit | klar | vomit/vomiting/vomited/puking/diarrhea/diarrhoea/throwing keeps/nonstop/repeated/several/times/stop/constantly/#/all; vomit/vomi/vomis/diarrhee arrete/plusieurs/fois/cesse/#; vomit/vomita/diarrea veces/varias/para/parar/continu/#
    vomit | klar | vomita/vomitato/diarrea volte/continua/continuo/smette/#; vomita/vomitou/diarreia vezes/varias/sempre/para/#; braakt/overgegeven/gekotst/kotst/spuugt/diarree/braken steeds/keer/blijft/constant/#; wymiotuje/wymiotowal/wymiotowala/wymioty/biegunka razy/ciagle/caly/kilka/#
    urine | klar | kann/geht nicht pinkeln/urinieren/pipi/pieseln/strullern/pissen/urin/wasser; pinkelt/uriniert/pieselt/pisst nicht/nichts/nix/kaum/tropfen; presst klo/katzenklo/katzentoilette/pinkeln/urin; presst nichts/nix; kein urin; standig/dauernd/immer klo/katzenklo !buddel; kann nicht pullern; pullert nicht/nichts; versucht pinkeln/pipi/urinieren; urin/pipi tropfen/tropfchen
    urine | klar | cant/cannot/unable/not/wont/isnt/trouble/strain/trying pee/peeing/urinate/urinating; strain/keeps litter/litterbox; no urine/pee; blocked bladder/cat
    urine | klar | arrive/peut/fait pas/plus uriner/pipi/urine; force litiere; puede/consigue/logra/hace no orinar/mear/pis/pipi/orina; orina no; esfuerza arenero/orinar; riesce/fa non pipi/urinare/urina; urina non; sforza lettiera/urinare
    urine | klar | consegue/faz nao urinar/xixi/mijar; urina nao; forca areia/caixa; kan/lukt niet plassen/urineren/pissen; plast niet; perst kattenbak; probeert plassen; probuje sikac/siku/wysikac; prova/cerca urinare/pipi; tenta urinar; intenta orinar/mear; essaie uriner/pipi; moze nie wysikac/wysiusiac/sikac/siusiac/siku/mocz/moczu/zalatwic; sika nie; napina kuwec
    belly | klar | bauch/bauchlein/magen riesig/riesen/doppelt/explodier; belly/tummy/stomach blew/enormous/huge/balloon/doubled; ventre enorme/double/ballon; barriga/vientre/tripa/panza enorme/globo; pancia/addome enorme/pallone; barriga/ventre balao; buik enorm/ballon; brzuch/brzuszek ogromn/balon
    urine | frage | arena/areia seca; streu/katzenstreu/katzenklo trocken !streusalz; litter/litterbox dry; litiere seche; lettiera asciutta; kattenbak/grit droog; zwirek/kuweta suchy/sucha; oft/standig/dauernd garten/raus/gassi muss wieder/standig/dauernd
    urine | frage | nur/bloss tropfchen/tropfen; only/just drop/drops/dribble; juste/seulement/que goutte/gouttes; solo gota/gotas; solo goccia/gocce; so/apenas gota/gotas; maar/alleen druppel/druppels/druppeltje; tylko kropel/kropl
    black_stool | klar | teerstuhl; kot/haufen/stuhl/kacke/kacka teer/pechschwarz; poop/poo/stool/stools tar/tarry; selles/crottes/caca goudron; caca/heces/cacas alquitran; cacca/feci catrame; coco/fezes alcatrao; poep/ontlasting teer; kupa/kupy/kal/stolec smola/smolist
    black_stool | frage | kot/haufen/stuhl/kacke/kacka schwarz; poop/poo/stool/stools black; selles/crottes/caca noir; caca/heces negr; cacca/feci nera/nere; coco/fezes pret; poep/ontlasting zwart; kupa/kupy/kal/stolec czarn
    discharge | klar | eiter/eitrig scheide/vulva/scham/vagina; presst/presse/wehen welpe/kitten/baby/junge; pus vulva/vagina/private/privates; discharge vulva/vagina; straining/pushing puppies/puppy/kitten; pus vulve/vagin; pousse chiot/chaton; empuja cachorro; pus vulva/vagina; spinge cuccioli/cucciolo; pus vulva; etter/pus vulva/vagina; perst pup/pups/puppy; ropa/ropna pochw/srom; prze szczeni
    discharge | klar | scheide/scheidenausfluss/vulva/vagina/schamlippen grun; trachtig/tragend/trachtige ausfluss; vulva/vagina green; pregnant discharge; vulve/vagin vert; enceinte/gestante/pleine ecoulement/pertes; vulva/vagina verde; prenada/embarazada/gestante flujo/secrecion; incinta/gravida perdite/scolo
    discharge | klar | gravida/prenha/prenhe/gestante corrimento; vulva/vagina/schede groen; drachtig/zwanger afscheiding/uitvloeiing; pochw/srom ziel; ciaz/ciezarn/szczenn/kotn wydziel/wyciek
    discharge | frage | ausfluss grun !auge !augen !nase !ohr !ohren; discharge green !eye !eyes !nose !ear !ears; ecoulement/pertes vert !oeil !yeux !nez !oreille !oreilles; secrecion/flujo verd !ojo !ojos !nariz !oreja !orejas !oido; scolo/perdite/secrezione verd !occhi !occhio !naso !orecchi; corrimento/secrecao verd !olho !olhos !nariz !orelha !ouvido
    discharge | frage | afscheiding/uitvloeiing groen !oog !ogen !neus !oor !oren; wydziel/wyciek ziel !oko !oczy !oka !nos !nosa !ucho !uszy !ucha
    discharge | klar | trachtig/tragend grun; pregnant green/slime; vulve/gestante/enceinte verdatre/vert; prenada/embarazad/gestante verd; incinta/gravida verd; prenha/gravida/prenhe verd; drachtig groen; ciaz/ciezarn/szczenn ziel
    bruises | frage | black blue marks; macchie violace; bruise; blaue/blauer/blauen/blau/lila/violett fleck/flecken/flecke !fell !zunge; blauviolett; bluterguss; blutergusse; hamatom; bruis; purple/blue/black spot/spots/patch/patches/blotch !fur !coat !tongue; petechi; hematom; haematom; bleus !yeux; ecchymos; taches violet; moraton; moreton; manchas morad
    bruises | frage | livid; ematom; macchie viola; nodoas negras; pisadura; manchas roxas; blauwe/paarse plek/plekken/vlek/vlekken !tong; bloeduitstort; siniak; sine/fioletow plam; krwiak
    drool | frage | sabber/sabbert/sabbern/speichel/speichelt/geifert nass/nasses/plotzlich/einmal/stark/viel/ende/dauernd/standig/ununterbrochen/extrem/massiv/seit !futter !essen !leckerli !normal; drool/slobber/salivat suddenly/sudden/lot/lots/soak/soaking/nonstop/heavily/excessive/constantly/everywhere/wet/much !food !treat !treats !normal
    drool | frage | bave/baver/salive beaucoup/enormement/coup/soudain/partout/tremp/arret/plein !normal; babea/babear/saliva/salivando/babas mucho/mucha/repente/empapad/para/parar/exceso !normal; sbava/sbavare/saliva molto/tanto/improvviso/improvvisamente/continu/fradici !normal
    drool | frage | baba/babar/salivar/saliva muito/muita/repente/encharcad/para/parar !normal; kwijlt/kwijlen/speeksel ineens/opeens/plotseling/erg/veel/hevig/heel/nat/kletsnat !normaal; slini/slina/slinotok nagle/mocno/bardzo/caly/cala/mokr/ciagle !normaln
    drool | frage | babea/babear/babar no/nao para; sbava/sbavare non smette; baver arrete; slini/slinic nie przesta; drool wont/cant/doesnt/not stop; kwijlt/kwijlen tijd/voortdurend/steeds/constant/stopt; sabbert ganze zeit; drooling time
    thirst | klar | bebe/beber no/nao para; bere non smette; drinken stopt niet; pic nie przesta; drinking wont/cant/doesnt/not stop; dorst ineens/enorme/plotseling/altijd/voortdurend/grote; durst ganze/immer; sed todo/enorme/siempre/sempre; sete sempre/enorme/continua; pragnienie ciagle/nagle
    drool | frage | speichel/sabber lauft/fliesst/tropft maul/schnauze/mund; saliva/drool pouring/dripping/running; salive/bave coule; baba/babas/saliva cae/chorrea/escorre; saliva/bava cola/gocciola; speeksel loopt/druipt; slina leci/kapie/cieknie
    thirst | klar | sauft/trinkt napf/schussel leer; hangt/sitzt/klebt wassernapf/trinknapf; trinkt/sauft ganzen/doppelt; napf leer dauernd/standig/immer; drinks/drinking twice/double; boit deux/double; bebe/beve doble/doppio/dobro; drinkt twee/dubbel; pije dwa/podwojn
    pupils | frage | pupila/pupilas/pupilla/pupille maior/menor/piu; pupille/pupillen ungleich/unterschied/verschieden/gross/grosser/grosse/riesig/klein/weit/starr; auge grosser/kleiner andere/anderes/andern/rechte/linke; pupil/pupils different/big/bigger/large/larger/huge/uneven/unequal/small/smaller/tiny/dilated/size/sizes; eye bigger/larger/smaller other
    pupils | frage | pupille/pupilles enorme/petit/differen/grand/gross/inegal/dilat; oeil gros/grosse/grand/petit autre; pupila/pupilas enorme/grande/pequen/distint/desigual/dilatad/diferent; ojo grande/pequen otro; pupilla/pupille enorme/grande/grandi/piccol/divers/dilatat; occhio grande/piccol altro
    pupils | frage | olho maior/menor outro; pupil/pupillen groot/groter/klein/kleiner/verschillend/ongelijk/wijd; oog groter/kleiner ander/andere; zrenic ogromn/duz/wieksz/mniejsz/mala/male/rozn/nierown/szerok; oko wieksz/mniejsz drugi/drugie/drugiego
    thirst | klar | trinkt/trinken/sauft/saufen/gesoffen/getrunken viel sehr/plotzlich/extrem/unglaublich/ungewohnlich/einmal/mehr/pinkelt/seit !normal; trinkt/sauft mehr als/sonst/fruher; trinkt/sauft/leert napf/schussel nach/anderen; durst viel/grossen/standig/extrem/dauernd/plotzlich/riesen; durstig sehr/standig/dauernd; drink/drinks/drinking/drank lot/lots/loads/excessive/constantly/nonstop/gallons !normal
    thirst | klar | drinking/drinks more than/usual; bowl/bowls after water/bowl; thirsty very/always/so/constantly/extremely; boit/boire beaucoup/enormement/arrete/arret !normal; boit plus habitude/avant; gamelle eau vide; soif tout/beaucoup/enorme/toujours; bebe/beber mucho/muchisim/parar/muito/muitissimo !normal; bebe mas/mais normal/antes/costumbre/costume; bebe cuenco/taca/tigela tras/atras; sed/sede mucha/muita
    thirst | klar | beve/bere molto/moltissimo/tanto/tantissimo/continuo !normal; beve piu solito/prima; beve ciotola dopo; sete tanta/molta; drinkt/drinken veel/extreem/voortdurend !normaal; drinkt meer normaal/anders/gewoonlijk; drinkt bak na; dorst veel/erge; pije/pic duzo/ciagle/bardzo/mnostwo !normaln; pije wiecej niz/zwykle; pije miske/miska za; pragnienie duze/ogromne/ciagle/wzmozone
    breath_odd | frage | atmet/atmen/atmung/atemzug bauch/bauchatmung/schwanz/flanken/gerausch/gerausche/pfeif/hals/schnarch !normal; bauchatmung; pumpt flanken; luftholen/luft gerausch/gerausche/komisch/hals/bauch !normal; zunge dunkel/blass/weiss; breath/breathing/breathes/breathe belly/tummy/stomach/sides/flanks/neck/snor/noisy/noise/noises/sound/sounds/rattl/whistl/odd/strange !normal !normally !smells !stinks
    breath_odd | frage | neck air/breath stretch; tongue dark/pale; respire/respiration/respirer ventre/bruit/bruyant/siffl/cou/flancs/queue !normal; cou air tend; langue fonce/pale; respira/respirar/respiracion/respiracao barriga/vientre/ruido/barulho/cuello/pescoco/silb/assobi/cola/cauda !normal; cuello/pescoco aire/ar estira/estica; lengua/lingua oscura/escura/scura/palid/pallid
    breath_odd | frage | respira/respiro/respirare pancia/rumor/collo/fischi/coda !normal; collo aria allung; ademt/ademen/ademteug/ademhaling buik/geluid/nek/piept/fluit/staart/raar !normaal; nek lucht strekt/uitgestrekt; tong donker/bleek; oddycha/oddech/oddechu/oddychani brzuch/halas/swist/szyj/szyja/ogon/glosno/dziwnie !normaln; szyj/szyje powietrze wyciag; jezyk ciemn/blad
    gums_pale | frage | lefzen/lefze/lippe/lippen hell/heller/weiss/blass/grau !fell !haar !haare; zahnfleisch kreide; gums/gum chalk/light/lighter/washed; lip/lips white/pale/grey/gray !fur !hair; babine/babines/levres blanc/blanche/pale/pales/gris !poil !poils; labio/labios blanc/palid/gris/branc/cinzent !pelo; labbro/labbra bianc/pallid/grigi !pelo
    gums_pale | frage | lip/lippen wit/witte/bleek/grijs !haar !vacht; warg/wargi/fafle/fafl bial/blad/szar !siersc
    yellow | frage | gelb/gelbe/gelben/gelblich/gelblichen/gelbstich auge/augen/ohr/ohren/haut/zahnfleisch/augenweiss !schmalz !ausfluss !sekret !schleim; yellow/yellowish eye/eyes/ear/ears/skin/gums !wax !discharge !goo; jaune/jaunes/jaunatre oeil/yeux/oreille/oreilles/peau/gencive; amarill ojo/ojos/oreja/orejas/piel/encia; giall occhi/occhio/orecchi/pelle/gengiv
    yellow | frage | amarel olho/olhos/orelha/orelhas/pele/gengiv; geel/gele/gelig oog/ogen/oor/oren/huid/tandvlees; zolt oko/oczy/ucho/uszy/uszu/skor/dziasl; gelbsucht; jaundice; jaunisse; ictericia; ittero; geelzucht; zoltaczk
    blind | frage | blind; erblindet; sieht nichts/nix; bumping walls/furniture/into; voit plus/rien; aveugle; ciego/ciega; no ve; cieco/cieca; vede piu/niente/nulla; cego/cega; ve nada; ziet niets/niks/opeens; oslep; slepy/slepa; widzi nic/nie
    swallowed | klar | faden/schnur/band/string/thread po/after/popo/hintern/bum/butt/bottom; pfirsichkern/obstkern/kern geschluckt/verschluckt/gefressen
    fracture | klar | zieht hinterbein/hinterbeine/bein/beine/pfote nach
    eye_injury | frage | auge/augen weiss/weisse/grau/graue/blau/bluish !haar !fell; eye/eyes white/gray/grey/bluish !hair !fur; oeil/yeux blanc/blanche/gris/bleu !poil; ojo/ojos blanc/gris/azul !pelo; occhio/occhi bianc/grigi/azzurr !pelo !peli; olho/olhos branc/cinzent/azul !pelo; oog/ogen wit/witte/grijs/blauw !haar !haren; oko/oczy bial/siwe/szare/niebiesk !siers
    eye_injury | klar | auge/augen zugeschwoll/geschwoll/zu; eye/eyes swollen/shut
    belly | klar | bauch/magen/bauchlein dick/dicker/dicken/hart/harter/harten/prall/praller/aufgeblaht/geblaht/gespannt/aufgegast/geschwoll/ballon !knubbel !knoten !beule !etwas; brechen/erbrechen/kotzen kommt nichts/nix; blahbauch; magendreh; aufgegast; wurgt/wurgen nichts/nix/nicht/erfolg/standig/ganze/dauernd/immer
    belly | frage | bauch/magen dick/dicker/hart/harter; wurgt; wurgen; bauch weh; retches; gagging
    belly | klar | belly/stomach/abdomen/tummy swollen/bloated/hard/tight/distended/huge/swelling !lump !bump; bloat; retching; dry heav; throw/throwing/vomit nothing; gdv; twisted stomach
    belly | klar | ventre/estomac gonfl/dur/dure/ballonn/tendu/enfl; torsion; barriga/vientre/abdomen/panza/tripa hinchad/dura/duro/inflad/inflamad; torsion estomago/gastrica; arcadas; pancia/addome/ventre/stomaco gonfi/dura/duro/teso/tesa; torsione; conati
    belly | klar | barriga/abdomen/ventre/estomago inchad/dura/duro/inchac; torcao; buik/maag hard/harde/opgezet/opgeblazen/dikke/gezwollen/bol; maagdraai; maagtorsie; kokhalst; brzuch/brzuszek tward/wzdet/spuchn/napiet/duzy; skret zolad
    droppings | klar | macht kein/keine/keinen knodel/bohnen/kugel; kottelt/kotet/kot/kottel nicht/kein/keine/keinen/nichts/mehr !normal; poop/poops/droppings/pooping no/not/isnt/hasnt; crotte/crottes plus/pas; caga/heces/cacas no; cacca/feci non/niente; coco/fezes nao/sem; keutel/keutels/poept geen/niet; kupy/bobki/bobkow/robi nie/brak kupy/bobkow/bobki
    bird_fluffed | klar | aufgeplustert; plustert; kafigboden; fluffed; puffed; cage floor/bottom; gonfle/boule/ebouriff; embolad; erizad; plumas hinchad; gonfio/arruffat; ericad; opgebold; bolletje; bol zit; nastroszon; napuszon; dnie/dno klatki; schwanz wippt; tail bob/bobbing
    fracture | klar | bein/hinterbein/hinterbeine/vorderbein/pfote/beine gelahmt/gebrochen/belastet/bewegt/schleift/schlaff/hangt !gut !normal; hinterbein/hinterbeine/beine gehen/geht/funktionier nicht; gelahmt; lahmung; knochenbruch; leg/legs/paw broken/dangling/dragging/drags/limp/paralyzed/paralysed; paralys; paralyz; broken bone; not/wont/cant weight leg/paw
    fracture | klar | patte/pattes cass/pose/traine/pend; paralysee; fractur; pata/patas rota/roto/arrastra/cuelga/partid/partiu; paraliza; paralitic; apoya no; zampa/zampe rotta/rotte/trascina; paralizz; appoggia non; frattur; pata/patas partida/partiu/arrasta; apoia nao; fratur
    fracture | klar | poot/poten/achterpoten gebroken/sleept/slepen/hangt; verlamd; belast niet; lapa/lapy/lape/lapke zlaman/zlamal/wlecze/ciagnie; paraliz; staje nie
    accident | klar | angefahren; uberfahren; autounfall; auto erwischt/unfall; balkon/fenster/stock/etage/treppe/dach/kippfenster gefallen/gesturzt/gesprungen/runtergefallen/gesturtzt/eingeklemmt; gesturzt; abgesturzt; stromschlag; ertrunken; kabel gebissen/angeknabbert/durchgebissen
    accident | klar | hit/struck car/truck/bike/vehicle/van; run/ran over; fell balcony/window/stairs/roof/floor/story/storey; fallen window/balcony; electric shock; electrocut; drown; renverse voiture/velo/moto; ecrase; percute; tombe/chute balcon/fenetre/etage/escalier; electrocut; noye
    accident | klar | atropell; caido/cayo balcon/ventana/piso/terraza/escaleras; caida balcon/ventana; investit; caduto/caduta/precipitat balcone/finestra/piano/scale; folgorat; atropel; caiu/queda varanda/janela/andar/escadas; aangereden; overreden; gevallen balkon/raam/verdieping/trap/dak
    accident | klar | potracil/potracila/potracilo/potracony/potracona; przejecha; spadl/wypadl/spadla/wypadla/wyskoczyl balkon/balkonu/okna/pietr/schod/pietra
    swallowed | klar | verschluckt !wasser !trinken; geschluckt; runtergeschluckt; verschlungen; gefressen/erwischt batterie/knopfbatterie/faden/nadel/socke/socken/stein/ball/spielzeug/magnet/munze/schnur/plastik/kastanie/maiskolben/tampon/angelhaken; swallow !normal !fine !well !water
    swallowed | klar | avale !normal; ingere; tragado/trago; ingoiato/ingoiata; inghiottito/inghiottit; engoliu/engolid; ingeslikt; doorgeslikt; polkn; ate sock/battery/string/needle/toy/stone/rock/corncob/magnet; angelhaken; fish hook; fishhook
    allergy | klar | gesicht/schnauze/maul/hals/kopf/kehle/lefzen/gsicht schwillt/geschwoll/dick/dicke/angeschwoll/zugeschwoll/anschwell; biene/wespe/hornisse/bienenstich/wespenstich; gestochen !zecke !mucke; allergi schock/reaktion; allergischer/anaphyl
    allergy | klar | face/muzzle/throat/neck/snout/head swollen/swelling/swells/puffy; stung; bee/wasp/hornet; allergic reaction; museau/visage/face/gueule/gorge/tete gonfl/enfl; abeille/guepe/frelon; cara/hocico/cuello/garganta/morro hinchad/inflamad; abeja/avispa
    allergy | klar | muso/faccia/gola/testa gonfi; ape/vespa/calabrone; focinho/cara/garganta/pescoco inchad/inchou; abelha/vespa; snuit/gezicht/kop/keel/bek gezwollen/opgezwollen/dikke/zwelt; gestoken !mug; wesp/bij gestoken/steek; pysk/pyszczek/morda/gardlo/glowa spuch/opuch; uzadl; osa/pszczola/szerszen/pszczola
    gums | klar | zahnfleisch/schleimhaut/schleimhaute schneeweiss/kreideweiss/hell/weiss/blass/blau/grau/blasse; gums pale/white/blue/grey/gray; gencive/gencives pale/pales/blanch/bleu; encias/encia palid/blanc/azul; gengive/gengiva pallid/bianc/blu; gengivas/gengiva palid/branc/azul/roxa; tandvlees bleek/wit/blauw/grijs; dziasla/dziasel blade/bialy/biale/sine
    eye_injury | klar | auge/auges/augen/augapfel hangt/raus/trub/trube/milchig/verletzt/ausgelaufen/vorquell/rausgesprungen/herausgetreten/draussen; eye popped/bulging/cloudy/injured/punctured/hanging/scratched/prolapsed; oeil/yeux sorti/sortie/trouble/blesse/exorbit/opaque/creve
    eye_injury | klar | ojo/ojos salido/nublado/herido/turbio/saltado/fuera/opaco; occhio/occhi fuori/opaco/ferito/uscito/sporgent/torbido; olho/olhos fora/saltado/saltou/turvo/ferido/opaco; oog/ogen troebel/gewond/puilt/hangt/bolt; oko/oczy/oka wypad/metne/zranion/wyplyn
    poison | klar | gift/giftig/giftiges/giftige gefressen/geschluckt/geleckt/erwischt; vergiftet; vergiftung; poisoned; poisoning; something/anything toxic/poisonous; empoisonn; intoxiqu; envenenad; intoxicad; veneno comi/comido/comio/comeu; avvelenat; veleno mangiato; vergiftigd; vergif; zatru; otrut
    poison | frage | gift; giftkoder; poison; poisonous; toxic; veneno; veleno; trucizn
    pain | klar | schmerz; jault; schreit; winselt; yelp; scream; painful; pain; douleur; dolor; dolore; dolori; dores; dor; pijn; bolesn; cierpi; miaule douleur
    permethrin | klar | hund/hunde/hundes/hunden spot/flohmittel/zeckenmittel/halsband/flohhalsband/flohtropfen/zeckentropfen; dog/dogs flea/tick/spot/collar; chien/chiens antipuce/antipuces/puces/pipette/antiparasitaire/tiques; perro/perros pipeta/pulgas/antiparasitari/garrapatas; cane/cani antipulci/pulci/pipetta/antiparassitari; cao/caes pipeta/pulgas/desparasitante/carracas; hond/honden/hondenspul vlooien/vlooienmiddel/teken/pipet/vlooiendruppels; psa/psow/pies pchl/kleszcz/krople/obroza
    """
}
