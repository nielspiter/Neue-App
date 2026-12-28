import Foundation

/// Liest, was die KI in freien Sätzen über Gift, Essbarkeit, Kinder und Tiere sagt. Kein solcher Satz erreicht den Nutzer:
/// Zu Pflanzen und Pilzen zeigt die App gar keine freien Sätze, hier werden sie nur nach Warnungen durchsucht. Eine Warnung im Satz hebt `toxic` an,
/// eine Entwarnung fällt ersatzlos weg. Im Zweifel gilt ein Satz als Warnung.
/// Alle Muster: klein, ohne Akzente, Satzzeichen als Leerzeichen; ein Leerzeichen im Muster heißt Wortgrenze.
enum PlantWords {
    enum Verdict: Equatable { case clear, possible, toxic }

    /// Wo der Satz steht: Im Text zum Rasen gehören Hund und Kinder zum Thema (Urin, Spielen), im Text zu einer Pflanze nicht.
    enum Place { case lawn, plant }

    // MARK: Wörter

    private static let poison = [
        "giftig", "giftpflanz", "giftstoff", "vergift", "poisonous", "poisoning", "toxi", "toksy", "tossi", "veneneu", "venenosa", "venenoso", "envenen",
        "velenos", "avvelen", "empoisonn", "vergiftig", "trujac", "zatru"
    ]
    private static let danger = ["gefahrlich", "dangerous", "dangereu", "peligros", "pericolos", "perigos", "gevaarlijk", "niebezpieczn"]
    private static let harmless = [
        "harmlos", "ungefahrlich", "unbedenklich", "ungiftig", "unschadlich", "harmless", "nontoxic", "non toxi", "inoffensi", "sans danger",
        "sans risque", "atoxi", "inofensiv", "innocu", "inocuo", "inocua", "non tossi", "onschadelijk", "ongevaarlijk", "nieszkodliw",
        "niegrozn", "nietoksy", "nietruj", " is safe ", " ist sicher ", " is veilig ", " es segura ", " es seguro ", " e sicura ", " e sicuro ",
        " e segura ", " e seguro ", " est sure ", "jest bezpieczn", "safe to eat", "safe to touch", "bedenkenlos", "ohne bedenken", "onschuldig",
        " keine gefahr ", " no danger ", " aucun danger ", " ningun peligro ", " nessun pericolo ", " nenhum perigo ", " geen gevaar "
    ]
    private static let edible = [
        "essbar", "geniessbar", "verzehr", "edible", "comestib", "comestiv", "commestib", " edul", "mangiabil", "eetbar", "eetbaar", "jadaln",
        "spozyw", "spozyc", "schmeck", " lecker", " tasty", "delicious", "delicieu", "delicios", " smaczn", " lekker", "smakelijk", " sabros",
        " im salat", " in salad", " en salade", " en ensalada", " in insalata", " em salada", " in de sla", " do salatek ", " w salatce ", " als tee ", " as a tea ", "heilpflanz", "heilkraut", "medicinal", "wildgemuse", "fur die kuche", "in der kuche"
    ]
    private static let eating = [
        " essen ", " isst ", " iss ", " gegessen ", "fressen ", " frisst ", "futtern ", " verfuttert ", " eat ", " eaten ", " eating ", " feed it to ",
        " feed to ", " manger ", " mange ", " mangee ", " mangent ", " consommer ", " comer ", " comerla ", " comerlo ", " comerse ", " se come ",
        " se comen ", " comas ", " comida ", " mangiar", " mangi ", " mangia ", " eten ", " opeten ", " gegeten ", " jesc ", " zjesc ",
        " jedz ", " zjadac ", " probieren ", " naschen ", " knabbern ", " forage ", " fodder ", " fourrage ", " forraje ", " foraggio ", " forragem ", " veevoer ", " pasz"
    ]
    /// Larven und Vögel fressen auch, das ist kein Satz über Essbarkeit.
    private static let pests = [
        "larv", "larw", "grub", "engerling", "chafer", "maikafer", " bird", " vogel", "insect", "insekt", "ver blanc", "vers blanc", "gusano",
        "emelt", "pedrak", " ptak", "oiseau", "pajaro", "uccell", "passaro", " owad", "hanneton", "maulwurf", " mole"
    ]
    private static let creatures = [
        "kinder", " baby", " babys", "kleinkind", " child", " kids ", " kid ", "toddler", "enfant", " bebe", " nino", " nina", "bambin", "crianc",
        " dzieci", " dzieck", " hund ", " hunde ", " hunden ", " dog ", " dogs ", " chien ", " chiens ", " perro", " cane ", " cani ", " cao ", " caes ",
        " cachorro", " hond ", " honden ", " pies ", " psa ", " psow ", " psom ", " psy ", " katze ", " katzen ", " cat ", " cats ", " chat ", " chats ",
        " gato", " gatt", " kat ", " katten ", " kota ", " koty ", " kotow ", "haustier", " tier ", " tiere", "weidetier", "vierbeiner", " pet ", " pets ",
        " animal", " animaux", " animai", " mascota", " dier", "huisdier", "zwierz", " pferd ", " pferde ", " pferden ", " horse ", " horses ", " cheval", " chevaux", " caball",
        " cavall", " cavalo", " paard ", " paarden ", " koni ", " koniom ", " rinder", " vieh", "weidevieh", " cattle", "livestock", " betail", " ganado",
        "bestiame", " gado ", " vee ", " bydl", "kaninchen", " rabbit", " lapin", " conejo", " conigli", " coelho", " konijn", " krolik",
        " mensch", " human", " people ", " humain", " umani", " mensen ", " ludzi", " die haut ", " der haut ", " skin ", " peau ", " piel ", " pelle ", " pele ",
        " huid ", " skor"
    ]
    /// Entwarnend, aber nur zusammen mit Kind, Tier oder Haut.
    private static let fine = [
        " sicher", " safe", " segur", " sicur", " sure pour", " sures pour", "veilig", "bezpiecz", " ok ", " okay ", " fine ", "geeignet", "friendly",
        "freundlich", " suitable", " adapte", " apto", " apta", " convient ", " recommended", " empfohlen", " adatt", " adequad", " geschikt", " odpowiedni", "vertrag", "problemlos"
    ]
    /// Warnend, aber nur zusammen mit Kind, Tier oder Haut. Verneint eine Entwarnung („keine Gefahr“).
    private static let bad = [
        "gefahr", " danger", "peligr", "pericol", " perig", "gevaar", "niebezpiec", "zagroz", "zagraza", "risik", " risk", " risque", " riesgo",
        " rischi", " risco", "ryzyk", " hazard", " harm", "schad", " szkod", " nocif", " nociv", " dano", " dann", " problem", "bedenk", " irrit",
        "reiz", "allerg", " burn", "verbrenn", " brul", " quema", " queima", " ustion", " oparz", "podrazn", "fernhalt", "fernzuhalt", " away",
        "eloign", " alejad", " lejos", "lontan", " afastad", "weghoud", " uit de buurt", " z dala", "vorsicht", "achtung", "caution", " careful",
        "prudence", " attention", " cuidado", "precauc", "attenzion", "cautel", "voorzichtig", "ostrozn", " uwazaj", " uwaga", " longe ", " z daleka ",
        "todlich", " fatal", " lethal", " letal", " mortal", " mortel", "dodelijk", "smierteln", "ubelkeit", "nausea", "erbrech", " vomit", "blister", " atzend", " caustic"
    ]
    /// Hundeurin im Rasen schadet dem Gras, nicht dem Hund.
    private static let urine = ["urin", "pipi", " pis ", " pee ", " orina", " mocz", "plas", " kot ", " feces", " dejection"]
    private static let negations: Set<String> = [
        "nicht", "kein", "keine", "keinen", "keiner", "keinerlei", "keinem", "weder", "ohne", "nie", "niemals", "keinesfalls", "not", "no", "non", "never", "without", "isn",
        "aren", "don", "pas", "sans", "jamais", "aucun", "aucune", "ni", "sin", "nunca", "tampoco", "ningun", "ninguna", "senza", "mai", "nessun",
        "nessuna", "nao", "sem", "nem", "nenhum", "nenhuma", "niet", "geen", "nooit", "zonder", "bez", "ani", "zadnego", "zadnych", "nor", "neither"
    ]
    private static let notOnly = [" nicht nur ", " not only ", " pas seulement ", " no solo ", " non solo ", " nao so ", " nao apenas ", " niet alleen ", " nie tylko "]
    private static let doubt = [
        " ob ", " if ", " whether ", " unless ", " si ", " se ", " czy ", " sure if ", " kann ", " konnte", " konnen ", " may ", " might ", " could ",
        " peut ", " puede", " puo ", " pode", " kan ", " moze", "vielleicht", " moglich", " possibl", " perhaps ", " maybe ", " wenn ", " roh "
    ]

    /// „Hat jemand davon gegessen: Notruf“ ist nie eine Entwarnung.
    private static let emergency = ["notruf", "giftzentr", "giftnot", "emergenc", "emergenz", "poison cent", "antipoison", "antiven", "antigif", "urgenc", "pogotow"]

    /// Spielen und Laufen erklären den Boden, sie warnen nicht.
    private static let playing = [
        "spiel", " play", " laufen ", " betret", " tritt ", " trittfest", "trample", " walk", " jou", " pietin", " jug", " jueg", " pis", " gioc", " calpest", " brinc",
        " spel", " lop", " baw", " chodz", "verdicht", "compact", " tass"
    ]

    // MARK: Lesen

    /// Klein, ohne Akzente, Satzzeichen und Bindestriche als Leerzeichen, außen ein Leerzeichen.
    static func plain(_ text: String) -> String {
        let folded = text.lowercased().replacingOccurrences(of: "ß", with: "ss").replacingOccurrences(of: "ł", with: "l")
            .folding(options: .diacriticInsensitive, locale: Locale(identifier: "en_US"))
        return " " + folded.split { !$0.isLetter && !$0.isNumber }.joined(separator: " ") + " "
    }

    /// Kommt eines der Wörter vor? Beide Seiten sind schon vereinfacht (`plain`), deshalb genügt der schnelle Vergleich der Bytes.
    static func has(_ text: String, _ words: [String]) -> Bool {
        var text = text
        return text.withUTF8 { bytes in
            guard let start = bytes.baseAddress else { return false }
            return words.contains { word in
                var word = word
                return word.withUTF8 { part in
                    guard let first = part.baseAddress, !part.isEmpty else { return false }
                    return memmem(start, bytes.count, first, part.count) != nil
                }
            }
        }
    }

    /// `nil` = der Satz sagt nichts über Gift, Essen, Kinder oder Tiere und bleibt stehen.
    static func verdict(_ sentence: String, in place: Place) -> Verdict? {
        let text = plain(sentence)
        let eats = has(text, eating) && !has(text, pests)
        let strong = has(text, poison) || has(text, danger) || has(text, harmless) || has(text, edible) || eats || isShortSafe(text)
        let living = has(text, creatures) && !(place == .lawn && has(text, urine))
        let paired = living && (has(text, fine) || has(text, bad))
        guard strong || paired else {
            // Zu einer Pflanze steht auch kein loser Satz über Kinder oder Tiere („Hunde dürfen daran knabbern“).
            // Ohne bekanntes Wort im Zweifel als Warnung.
            guard living, place == .plant else { return nil }
            return has(text, playing) ? .clear : .possible
        }
        if has(text, emergency) { return .possible }
        let verdicts = clauses(sentence).compactMap(clause)
        if verdicts.contains(.toxic) { return .toxic }
        return verdicts.contains(.possible) || verdicts.isEmpty ? .possible : .clear
    }

    /// „Völlig sicher.“ als eigener kurzer Satz; „verdrängt es sicher, wenn du höher mähst“ gehört nicht dazu.
    private static func isShortSafe(_ text: String) -> Bool {
        guard text.split(separator: " ").count <= 4 else { return false }
        return text.hasSuffix(" sicher ") || has(text, [" safe ", " segura ", " seguro ", " sicura ", " sicuro ", " veilig ", " bezpieczna ", " bezpieczny "])
    }

    private static func clauses(_ sentence: String) -> [String] {
        var text = sentence
        for word in [" aber ", " but ", " mais ", " pero ", " però ", " mas ", " maar ", " ale "] {
            text = text.replacingOccurrences(of: word, with: ",", options: .caseInsensitive)
        }
        return text.split { ",;:.!?–—()".contains($0) }.map { plain(String($0)) }
    }

    private static func clause(_ given: String) -> Verdict? {
        var text = given
        for word in notOnly { text = text.replacingOccurrences(of: word, with: " ") }
        let good = has(text, harmless) || has(text, edible) || has(text, fine) || (has(text, eating) && !has(text, pests))
        // „ungiftig“ enthält „giftig“: Entwarnungen erst herausnehmen, dann nach Warnungen suchen.
        var rest = text
        for word in harmless { rest = rest.replacingOccurrences(of: word, with: " ") }
        let isPoison = has(rest, poison), isBad = isPoison || has(rest, danger) || has(rest, bad)
        guard good || isBad else { return nil }
        if good && isBad { return isPoison && !isNegated(rest, poison) && !has(rest, doubt) ? .toxic : .possible }
        if good {
            let left = text.split(separator: " ").map(String.init)
            // „sans danger“, „non toxique“ und „nietrująca“ sind schon als Ganzes eine Entwarnung.
            let whole = harmless.filter(text.contains).flatMap { $0.split(separator: " ").map(String.init) }
            return left.contains { negations.contains($0) && !whole.contains($0) } || has(text, doubt.filter { [" ob ", " if ", " whether ", " czy ", " roh "].contains($0) })
                ? .possible : .clear
        }
        let isDenied = isNegated(rest, isPoison ? poison : danger + bad)
        if isDenied { return has(rest, [" ob ", " if ", " whether ", " czy "]) ? .possible : .clear }
        return isPoison && !has(rest, doubt) ? .toxic : .possible
    }

    /// Die Verneinung steht höchstens fünf Wörter vor dem Wort. „Giftig, wenn nicht gekocht“ bleibt eine Warnung.
    private static func isNegated(_ text: String, _ words: [String]) -> Bool {
        let list = text.split(separator: " ").map(String.init)
        guard let place = list.firstIndex(where: { has(" \($0) ", words) }) else { return false }
        if list[..<place].contains(where: ["weder", "neither"].contains) { return true }
        return list[max(place - 5, 0)..<place].contains(where: negations.contains)
    }

    // MARK: Was stehen bleiben darf

    /// Wörter für Gras, Boden, Licht und Wasser in den acht Sprachen. Ein freier Satz bleibt nur stehen, wenn er davon handelt.
    private static let lawn = [
        "rasen", " gras", "halm", "boden", " erde ", "moos", "schatt", "licht", "sonne", "fleck", " stell", " luck", "filz", "wurzel", "wasser", "trocken",
        "feucht", "larven", " kalk", "unkraut", " grun", "sattgrun",
        "lawn", "grass", " blade", " soil", " moss", " shade", " sun", " patch", " spot", " gap", "thatch", " root", " water", " dry", " moist", " weed", " grub", " green", " lime ",
        " gazon", " herbe", " brin", " sol ", " terre ", " mousse", " ombre", " soleil", " lumiere", " tache", " zone", " trou", " feutre", " racine", " eau ", " vert", " chaul",
        " cesped", " hierba", " suelo", " tierra", " musgo", " sombra", " luz ", " mancha", " zona", " hueco", " raices", " raiz", " agua", " verde", " cal ",
        " prato", " erba", " terreno", " terra ", " muschio", " luce", " macchi", " vuot", " radic", " acqua", " sole ", " calce ",
        " relva", " solo ", " falha", " humid",
        " grond", " bodem", " aarde", " mos ", " schaduw", " zon ", " vlek", " plek", " gat", " wortel", " groen", " onkruid", " vilt",
        " traw", " zdzbl", " gleb", " ziemi", " mech ", " mchu ", " cien", " slon", " swiatl", " plam", " miejsc", " luk", " korzen", " wod", " zielon", " wapn"
    ]

    /// Nur Sätze über Gras und Boden; keiner über Gift, Essbarkeit, Pilzarten, Kinder, Tiere oder Menschen.
    static func lawnOnly(_ text: String) -> String {
        let all = Sentences.split(text)
        let kept = all.filter { isAboutLawn(plain($0)) && isQuiet($0, in: .lawn) }
        return kept.count == all.count ? text : kept.joined(separator: " ")
    }

    private static func isAboutLawn(_ text: String) -> Bool { has(text, lawn) }

    private static func isQuiet(_ text: String, in place: Place) -> Bool {
        verdict(text, in: place) == nil && !has(plain(text), creatures) && !PlantSafety.namesMushroom(text)
    }

    /// Ein Name statt eines Satzes: kurz, ohne Satzende. Im Zweifel nimmt die App ihren eigenen.
    static func isLabel(_ text: String, in place: Place) -> Bool {
        let words = plain(text).split(separator: " ").count
        guard (1...5).contains(words), text.count <= 45, !text.contains(where: { ".!?\n".contains($0) }) else { return false }
        guard isQuiet(text, in: place) else { return false }
        return place == .plant ? text.split(separator: " ").count <= 3 : words <= 3 || isAboutLawn(plain(text))
    }

    /// „Stellaria media“, „Ranunculus spec.“, „Festuca rubra subsp. commutata“: zwei Wörter, mehr nur mit einem Kürzel.
    static func isBotanical(_ text: String) -> Bool {
        let words = text.split(separator: " ")
        guard (1...5).contains(words.count), text.count <= 60, !text.contains(where: { "!?,;:\n".contains($0) }) else { return false }
        guard words.count <= 2 || words.contains(where: { ["subsp.", "ssp.", "var.", "×", "x", "L.", "agg.", "f."].contains(String($0)) }) else { return false }
        return verdict(text, in: .plant) == nil
    }

    // MARK: Aufräumen

    /// Der Text ohne solche Sätze und die stärkste Warnung daraus.
    static func cleaned(_ text: String, in place: Place) -> (text: String, warning: Verdict?) {
        var warning: Verdict?
        let kept = Sentences.split(text).filter { sentence in
            guard let verdict = verdict(sentence, in: place) else { return true }
            warning = stronger(warning, verdict)
            return false
        }
        return warning == nil ? (text, nil) : (kept.joined(separator: " "), warning)
    }

    /// „Vogelmiere (essbar)“ wird „Vogelmiere“, „Giftiger Hahnenfuß“ wird „Hahnenfuß“ mit Warnung.
    static func cleanedName(_ name: String) -> (text: String, warning: Verdict?) {
        func talks(_ text: String) -> Bool { has(plain(text), poison + danger + harmless + edible) }
        guard talks(name) else { return (name, nil) }
        let kept = name.split { "(),;:–—/".contains($0) }.map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty && !talks($0) }
        let words = kept.isEmpty
            ? name.split(separator: " ").filter { !talks(String($0)) && !negations.contains(plain(String($0)).trimmingCharacters(in: .whitespaces)) }.joined(separator: " ")
            : kept.joined(separator: ", ")
        return (words.trimmingCharacters(in: CharacterSet.letters.inverted), verdict(name, in: .plant))
    }

    static func stronger(_ first: Verdict?, _ second: Verdict?) -> Verdict? {
        let rank: [Verdict?] = [nil, .clear, .possible, .toxic]
        return (rank.firstIndex(of: first) ?? 0) >= (rank.firstIndex(of: second) ?? 0) ? first : second
    }

    /// Wert für das Feld `toxic`; eine Entwarnung senkt ihn nie.
    static func raised(_ toxic: String?, by verdict: Verdict?) -> String? {
        switch verdict {
        case .toxic?: return "yes"
        case .possible?: return toxic == "yes" ? "yes" : "possible"
        default: return toxic
        }
    }
}
