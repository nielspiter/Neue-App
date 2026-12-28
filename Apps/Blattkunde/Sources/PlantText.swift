import Foundation

/// Feste Prüfung der KI-Sätze auf dem Gerät, zusätzlich zur Anweisung an die KI. Sie gilt immer für alle acht Sprachen, egal welche
/// gewählt ist. Zwei Regeln:
/// 1. „Essbar“ und Heilwirkung zeigt die App nie, auch nicht bei sicherer Bestimmung.
/// 2. „Ungiftig“, „unbedenklich“ und Ähnliches zeigt sie nicht, solange die Bestimmung unsicher ist oder die Angaben sich widersprechen.
/// Warnungen („nicht essbar“, „giftig für Katzen“) bleiben stehen. Im Zweifel fällt ein Satz zu viel weg, nie einer zu wenig.
enum PlantText {
    enum Rule {
        /// Nur Essbarkeit und Heilwirkung.
        case always
        /// Zusätzlich jede Entwarnung zur Giftigkeit („ungiftig“). Für den Doktor: „harmlose Alterung“ darf er sagen.
        case hidesNonToxic
        /// Zusätzlich auch „harmlos“, „unbedenklich“, „safe“: solange die Bestimmung unsicher ist.
        case hidesReassurance
    }

    /// Der Text ohne die Sätze, die die Regel verbietet; leer, wenn nichts übrig bleibt.
    static func shown(_ text: String, _ rule: Rule) -> String {
        sentences(text).filter { !isBlocked($0, rule) }.joined().trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func isBlocked(_ text: String, _ rule: Rule) -> Bool {
        if claimsFoodOrHealing(text) { return true }
        switch rule {
        case .always: return false
        case .hidesNonToxic: return saysNonToxic(text)
        case .hidesReassurance: return isReassuring(text)
        }
    }

    /// „essbar“, „schmackhaft“, „Heilpflanze“, „als Tee“. „Nicht essbar“ ist eine Warnung und zählt nicht.
    static func claimsFoodOrHealing(_ text: String) -> Bool {
        matches(claims, in: replace(deniedFood, in: plain(text)))
    }

    /// „ungiftig“, „nicht giftig“, „keine giftigen Stoffe“.
    static func saysNonToxic(_ text: String) -> Bool {
        matches(nonToxic, in: replace(deniedSafety, in: plain(text)))
    }

    /// Jede Form der Entwarnung.
    static func isReassuring(_ text: String) -> Bool {
        let rest = replace(deniedSafety, in: plain(text))
        return matches(nonToxic, in: rest) || matches(harmless, in: rest)
    }

    /// Sagt der Satz ausdrücklich „giftig“? Verneinungen zählen nicht.
    static func warnsOfPoison(_ text: String) -> Bool {
        matches(poison, in: replace(nonToxic, in: replace(deniedSafety, in: plain(text))))
    }

    // MARK: Sätze

    /// Zerlegt am Satzende; das Zeichen und der Abstand danach bleiben am Satz. „z. B.“ und Zahlen trennen nicht.
    static func sentences(_ text: String) -> [String] {
        var result: [String] = []
        var current = ""
        let characters = Array(text)
        for (index, character) in characters.enumerated() {
            current.append(character)
            guard character.isWhitespace, index + 1 < characters.count, !characters[index + 1].isWhitespace else { continue }
            let body = current.trimmingCharacters(in: .whitespacesAndNewlines)
            guard let end = body.last else { continue }
            let next = characters[index + 1]
            let word = body.dropLast().split(whereSeparator: { $0.isWhitespace }).last.map(String.init) ?? ""
            let isBreak = character.isNewline || end == ";" || end == "!" || end == "?" || end == "…"
                || (end == "." && word.count > 2 && !next.isLowercase)
            if isBreak {
                result.append(current)
                current = ""
            }
        }
        if !current.isEmpty { result.append(current) }
        return result
    }

    // MARK: Wörter

    /// Klein, ohne Akzente: „Nietrująca“ → „nietrujaca“, „genießbar“ → „geniessbar“, „não tóxica“ → „nao toxica“.
    static func plain(_ text: String) -> String {
        text.lowercased().replacingOccurrences(of: "ß", with: "ss").replacingOccurrences(of: "ł", with: "l")
            .replacingOccurrences(of: "ä", with: "a").replacingOccurrences(of: "ö", with: "o").replacingOccurrences(of: "ü", with: "u")
            .folding(options: [.diacriticInsensitive], locale: Locale(identifier: "en"))
    }

    private static let gap = "[\\s\\-\u{2010}\u{2011}\u{2013}]+"
    private static let not = "(?:nicht|kein\\w*|ohne|weder|not|non|no|never|without|pas|aucun\\w*|sans|sin|ningun\\w*|nessun\\w*|senza|nao|sem|nenhum\\w*|niet|geen|zonder|nie|bez|zadn\\w*|brak|frei von|free of|free from|priv[oaei] di|libres? de|livres? de|exempte?s? de|vrij van|woln[aey] od)"
    private static let toxicWord = "(?:gift\\w*|toxi\\w*|toxique\\w*|tossic\\w*|tossin\\w*|poison\\w*|venen\\w*|venimeu\\w*|velen\\w*|truj\\w*|truc\\w*|toksy\\w*)"
    private static let foodWord = "(?:essbar\\w*|geniessbar\\w*|edible|comestible\\w*|commestibil\\w*|comestive\\w*|eetbaar|eetbare|jadaln(?:y|a|e|ych|ym|ymi|ego|ej|o)|zum verzehr)"
    private static let harmlessWord = "(?:harmlos\\w*|unbedenklich\\w*|ungefahrlich\\w*|unschadlich\\w*|harmless|safe|inoffensi\\w*|inofensiv\\w*|innocu\\w*|inocu\\w*|segur[oa]s?|sicur[oaie]|veilig\\w*|onschadelijk\\w*|ongevaarlijk\\w*|onschuldig\\w*|nieszkodliw\\w*|bezpieczn\\w*|niegrozn\\w*)"
    private static let copula = "(?:(?:is|are|est|sont|es|son|e|sono|sao|jest|sa)" + "\\s+)?"

    /// „nicht essbar“, „not edible“, „n'est pas comestible“, „nie jest jadalna“: Warnungen, die stehen bleiben.
    private static let deniedFood = regex("\\b\(not)\\s+\(copula)\(foodWord)\\b"
        + "|\\b(?:nicht|nie|niemals)\\s+(?:\\w+\\s+){0,2}(?:gegessen|verzehrt|essen)\\b|\\bnot (?:be )?(?:eaten raw|safe to eat|good to eat)\\b"
        + "|\\bne se mange\\w* pas\\b|\\bno se puede\\w* comer\\b|\\bnon si (?:mangia\\w*|puo mangiare)\\b|\\bnao pode\\w* ser comid\\w*"
        + "|\\bniet (?:worden )?gegeten\\b|\\bnie (?:\\w+ ){0,2}(?:do|mozna) (?:jedzenia|jesc|spozycia)\\b")
    /// „nicht harmlos“, „not safe“, „nicht ungiftig“.
    private static let deniedSafety = regex("\\b\(not)\\s+\(copula)(?:\(harmlessWord)|\(foodWord)|ungiftig\\w*|ongiftig\\w*|nietruj\\w*|nietoksy\\w*|nontoxic)\\b")

    private static let nonToxic = regex(
        "\\b(?:ungiftig\\w*|ongiftig\\w*|untoxisch\\w*|giftfrei\\w*|gifvrij\\w*|nontoxic\\w*|nonpoison\\w*|atoxi\\w*|atossic\\w*|nietruj\\w*|nietoksy\\w*)\\b"
            + "|\\b\(not)\(gap)(?:\\w+\(gap)){0,3}\(toxicWord)\\b"
            + "|\\bgiftig (?:ist|sind|wirkt|wirken) (?:\\w+ ){0,3}nicht\\b")
    private static let harmless = regex(
        "\\b\(harmlessWord)\\b|\\b\(foodWord)\\b"
            + "|\\b\(not)\(gap)(?:\\w+\(gap)){0,2}(?:gefahr\\w*|gefahrlich\\w*|schadlich\\w*|risiko|danger\\w*|harmful|risk\\w*|risque\\w*|nocif\\w*|nociv\\w*|peligro\\w*|riesgo\\w*|pericol\\w*|rischi\\w*|perig\\w*|risco\\w*|gevaar\\w*|schadelijk\\w*|szkodliw\\w*|niebezpiecz\\w*|grozn\\w*|zagrozen\\w*)\\b"
            + "|\\b(?:pet|child|cat|dog)[\\s\\-]+(?:friendly|proof)\\b|\\b(?:haustier|tier|kinder|katzen|hunde)(?:freundlich|sicher)\\w*|\\bdiervriendelijk\\w*|\\bprzyjazn\\w* dla\\b|\\brisikofrei\\w*"
            + "|\\b(?:gut|bien|well) (?:vertraglich|tolere\\w*|tolerated)\\b")
    private static let poison = regex("\\b\(toxicWord)\\b")

    private static let claims = regex("\\b(?:"
        // Essen und Trinken
        + "\(foodWord)|(?:kann|konnen|darf|lasst sich|lassen sich)\\s+(?:\\w+\\s+){0,3}(?:gegessen|verzehrt|essen)|roh essen|schmackhaft\\w*|zum (?:kochen|wurzen)|kuchenkraut\\w*|gewurzpflanze\\w*|(?:als|im) (?:tee|salat|gewurz)"
        + "|tasty|delicious|(?:can|may) be eaten|eaten raw|safe to eat|good to eat|culinary|for cooking|in cooking|as (?:a |an )?(?:herbal )?tea|in salads?"
        + "|se mange\\w*|delicieu\\w*|savoureu\\w*|culinaire\\w*|en (?:tisane|infusion|salade)"
        + "|se puede\\w* comer|delicioso\\w*|(?<!monstera )(?<!m\\. )deliciosas?|sabros\\w*|culinari\\w*|en (?:ensalada|infusion|te)"
        + "|edul[ei]|si mangia\\w*|si puo mangiare|gustos\\w*|in (?:insalata|cucina come)|per (?:tisane|infusi)"
        + "|pode\\w* ser comid\\w*|saboros\\w*|em (?:salada\\w*|cha)|para cha"
        + "|(?:kan|kunnen|mag) (?:\\w+ ){0,2}(?:worden )?gegeten|smaakt lekker|culinair\\w*|als thee|in salades?|kruidenthee"
        + "|(?:do|mozna) (?:jedzenia|jesc|spozycia)|smaczn\\w*|kulinarn\\w*|na herbat\\w*|do salatek|napar\\w*"
        // Heilwirkung
        + "|heilpflanze\\w*|heilkraut\\w*|heilkraft\\w*|heilkrafte\\w*|heilwirk\\w*|heilmittel\\w*|heilende\\w* (?:wirk\\w*|kraft\\w*|eigenschaft\\w*)|hausmittel\\w*|arznei\\w*|medizinisch\\w*|(?:hilft|wirkt) (?:gegen|bei) (?:husten|fieber|schmerz\\w*|erkaltung\\w*|entzundung\\w*)"
        + "|medicinal\\w*|healing (?:propert\\w*|power\\w*|effect\\w*|herb\\w*)|(?:herbal|home|folk|natural) remed\\w*|health benefit\\w*"
        + "|medicinale?s?|vertus|remedes? (?:naturel\\w*|maison|traditionnel\\w*|contre la)|(?:proprietes|propiedades|proprieta|propriedades) curati\\w*|remedios? (?:natural\\w*|caser\\w*)|rimedi\\w* (?:natural\\w*|della nonna)|(?:pianta|proprieta|erba) officinal\\w*|terapeuti\\w*"
        + "|geneeskrachtig\\w*|geneesmiddel\\w*|medicina(?:al|le)|lecznicz\\w*|prozdrowotn\\w*"
        + ")\\b")

    private static func regex(_ pattern: String) -> NSRegularExpression? { try? NSRegularExpression(pattern: pattern) }

    /// Ließe sich ein Muster nicht lesen, gilt jeder Satz als verboten: lieber kein Satz als ein falscher.
    private static func matches(_ regex: NSRegularExpression?, in text: String) -> Bool {
        guard let regex else { return true }
        return regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)) != nil
    }

    private static func replace(_ regex: NSRegularExpression?, in text: String) -> String {
        guard let regex else { return text }
        return regex.stringByReplacingMatches(in: text, range: NSRange(text.startIndex..., in: text), withTemplate: "\u{2022}")
    }
}

extension Toxicity {
    /// Widersprechen sich Stufen, Satz und Quelle? Entweder sagt der Text „ungiftig“, obwohl keine Stufe das tut, oder der Satz warnt vor
    /// Gift, obwohl keine Stufe warnt.
    var contradictsItself: Bool {
        let levels = [humans, dogs, cats]
        let isSafeSomewhere = levels.contains(.safe)
        if !isSafeSomewhere { return PlantText.isReassuring(note) || PlantText.saysNonToxic(source) }
        return !levels.contains { $0.isHarmful } && PlantText.warnsOfPoison(note)
    }
}

extension PlantID {
    /// Unsicher bestimmt oder widersprüchlich: Dann steht nirgends „ungiftig“, weder in den Feldern noch in einem Satz der KI.
    var hidesReassurance: Bool { confidence != "high" || toxicity.contradictsItself }

    /// Die Antwort der KI, wie die App sie zeigt. Gespeichert bleibt das Original, damit strengere Regeln auch für alte Belege gelten.
    var shown: PlantID {
        let rule: PlantText.Rule = hidesReassurance ? .hidesReassurance : .always
        func clean(_ text: String) -> String { PlantText.shown(text, rule) }
        var copy = self
        copy.toxicity = shownToxicity
        copy.tip = clean(tip)
        copy.care.water = clean(care.water)
        copy.care.light = clean(care.light)
        copy.care.soil = clean(care.soil)
        copy.care.temperature = clean(care.temperature)
        copy.care.fertilize = clean(care.fertilize)
        copy.features = features.map(clean).filter { !$0.isEmpty }
        copy.lookalikes = lookalikes.map { item in
            var item = item
            item.difference = clean(item.difference)
            return item
        }
        return copy
    }
}

extension Diagnosis {
    /// Wie `PlantID.shown`. Der Pflanzenname ist hier immer nur geschätzt, darum sagt der Doktor nie „ungiftig“.
    var shown: Diagnosis {
        func clean(_ text: String) -> String { PlantText.shown(text, .hidesNonToxic) }
        var copy = self
        copy.problem = clean(problem)
        copy.quickFix = clean(quickFix)
        copy.causes = causes.map { Cause(title: clean($0.title), likelihood: $0.likelihood, check: clean($0.check)) }.filter { !$0.title.isEmpty }
        copy.tip = clean(tip)
        // Verbotene Schritte bleiben leer an ihrem Platz: Abgehakte Schritte werden nach ihrer Nummer gemerkt.
        copy.steps = steps.map(clean)
        return copy
    }
}
