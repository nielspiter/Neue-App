import Foundation

/// Feste Prüfung der KI-Sätze auf dem Gerät, zusätzlich zur Anweisung an die KI. Entscheidend ist das THEMA eines Satzes, nicht, ob er
/// wie eine Entwarnung klingt (Umschreibungen gibt es zu viele). Die Listen gelten immer für alle acht Sprachen zugleich.
/// - Bestimmung unsicher: Gift-Satz, Quelle und Tipp der KI entfallen ganz, die App zeigt ihren eigenen festen Satz. Aus Pflege und
///   Merkmalen und Unterschied zum Doppelgänger fällt jeder Satz heraus, der Kinder, Tiere, Gift, Essen oder Heilwirkung berührt.
/// - Bestimmung sicher: Sätze über Essen und Heilwirkung entfallen; nur echte Warnungen bleiben („Nicht als Tee trinken, giftig“).
///   Warnt eine Stufe oder ist sie unbekannt, bleiben über Kinder, Tiere und Gift ebenfalls nur Warnungen.
/// - Wo ein Satz ganz frei ist, zählt nicht nur, was verboten ist, sondern was hingehört: Der Tipp muss von Pflege handeln, der Gift-Satz
///   muss eine Warnung sein (oder „ungiftig“, wenn alle Stufen das sagen). „Aus den Beeren wird Marmelade“ fällt so weg, ohne dass
///   „Marmelade“ in einer Liste stehen muss.
/// Im Zweifel fällt ein Satz zu viel weg.
enum PlantText {
    enum Rule: Equatable {
        /// Merkmale und Doppelgänger einer unsicher bestimmten Pflanze: kein Satz zu diesen Themen. Auch „Der Doppelgänger ist giftig“
        /// entfällt: Der Umkehrschluss wäre eine Entwarnung für diese Pflanze.
        case uncertain
        /// Pflege einer unsicher bestimmten Pflanze: nur Sätze, die von Pflege handeln, und keiner zu diesen Themen.
        case uncertainCare
        /// Gift-Satz einer sicher bestimmten Pflanze.
        case note(allSafe: Bool)
        /// Tipp einer sicher bestimmten Pflanze.
        case tip(allSafe: Bool)
        /// Sicher bestimmt; `allSafe` = alle drei Stufen sagen „ungiftig“.
        case certain(allSafe: Bool)
        /// Quellenangabe einer sicher bestimmten Pflanze.
        case source(allSafe: Bool)
        /// Pflanzen-Doktor: Der Pflanzenname ist nur geschätzt. „Harmlose Alterung“ und „Tierchen auf den Blättern“ darf er sagen.
        case doctor
    }

    /// Der Text ohne die Sätze, die die Regel verbietet; leer, wenn nichts übrig bleibt.
    static func shown(_ text: String, _ rule: Rule) -> String {
        // „Luftwurzeln nicht abschneiden; besser an den Stab leiten“ ist ein Gedanke: Wo Pflege verlangt ist, zählt er als Ganzes.
        let isCare: Bool
        switch rule {
        case .tip, .uncertainCare: isCare = true
        default: isCare = false
        }
        return sentences(text, splitsAtSemicolon: !isCare).filter { isAllowed($0, rule) }.joined().trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Unterschied zum Doppelgänger, unsicher bestimmt: Ab dem ersten verbotenen Satz ist Schluss. Ein Rest wie „diese hier nicht“ bezöge
    /// sich sonst auf den Gift-Satz davor.
    static func shownUntilBlocked(_ text: String, _ rule: Rule) -> String {
        sentences(text).prefix { isAllowed($0, rule) }.joined().trimmingCharacters(in: CharacterSet.whitespacesAndNewlines.union(CharacterSet(charactersIn: ";")))
    }

    static func isAllowed(_ text: String, _ rule: Rule) -> Bool {
        let words = plain(text)
        // „Nicht essbar“ ist kein Satz über Essen, sondern eine Warnung.
        let base = replace(deniedFood, in: words)
        // Was nach „nicht als Tee“, „bei Verzehr“, „Verwechslung mit essbarem …“ noch über Essen übrig ist, wäre eine Freigabe.
        let rest = replace(foodInWarning, in: base)
        let reassures = matches(nonToxic, in: replace(deniedSafety, in: rest)) || matches(harmless, in: replace(deniedSafety, in: rest))
        let isCare = matches(care, in: words) || matches(careDetail, in: words)
        let aboutFood = mentionsFood(base, isCare: isCare)
        let aboutBeings = matches(beings, in: words)
        // „Not safe for cats.“ warnt, auch ohne das Wort „giftig“.
        let warns = isWarning(words) || (aboutBeings && !aboutFood && matches(deniedSafety, in: words))
        let foodIsWarning = warns && !matches(contrast, in: words) && !mentionsFood(rest, isCare: isCare)
        // „Keine Vergiftungen bekannt“, „Reizt die Haut nicht“; „Kurze Trockenheit verursacht keine Probleme“ ist dagegen Pflege.
        let aboutPoison = matches(poison, in: words) || matches(nonToxic, in: words) || matches(harmless, in: rest) || matches(contact, in: words)
            || (!isCare && (matches(tolerated, in: words) || matches(deniedHarm, in: words)))
        switch rule {
        case .uncertain:
            return !aboutFood && !aboutBeings && !aboutPoison
        case .uncertainCare:
            return isAllowed(text, .uncertain) && isCare
        case .note(let allSafe):
            guard isAllowed(text, .certain(allSafe: allSafe)) else { return false }
            return warns || base != words || matches(keepAway, in: words) || (allSafe && reassures)
        case .tip(let allSafe):
            return isAllowed(text, .certain(allSafe: allSafe)) && (warns || base != words || matches(keepAway, in: words) || matches(care, in: words))
        case .certain(let allSafe):
            if aboutFood && !foodIsWarning { return false }
            if allSafe || !(aboutBeings || aboutPoison) { return true }
            return (warns || matches(keepAway, in: words)) && !reassures
        case .source(let allSafe):
            if aboutFood && !foodIsWarning { return false }
            return allSafe || !matches(nonToxic, in: replace(listTitle, in: words)) && !matches(harmless, in: rest)
        case .doctor:
            if (matches(claims, in: base) || suggestsUse(rest)) && !foodIsWarning { return false }
            guard isAboutToxicity(words) else { return true }
            return (warns || matches(keepAway, in: words)) && !reassures
        }
    }

    /// Berührt ein Text des Doktors Gift, Haustiere, Kinder oder Essen? Dann steht der feste Satz der App dabei.
    static func needsCaution(_ text: String) -> Bool {
        let words = plain(text)
        // „Zu viel Dünger ist giftig für die Wurzeln“ betrifft nur die Pflanze selbst.
        return isAboutToxicity(replace(harmsPlant, in: words)) || matches(claims, in: words) || suggestsUse(words)
    }

    /// „Haushaltsspiritus“ und „Bissspuren von einer Katze“ gehören zur Diagnose, nicht zu diesem Thema.
    private static func isAboutToxicity(_ words: String) -> Bool {
        if matches(poison, in: words) || matches(nonToxic, in: words) || matches(contact, in: words) { return true }
        return matches(household, in: replace(householdThing, in: words)) && (!matches(biteMark, in: words) || matches(harmless, in: words))
    }

    /// Essen, Trinken, Heilen in jeder Form. Süß ist ein Duft oder eine Frucht: Nur die Frucht zählt.
    private static func mentionsFood(_ words: String, isCare: Bool) -> Bool {
        matches(claims, in: words) || matches(foodOrHealing, in: words) || kitchenUse(words) || suggestsProcessing(words)
            || (!isCare && matches(sweet, in: words) && !matches(scent, in: words))
    }

    /// Verarbeiten, Würzen, Ernten, Haut oder Husten lindern.
    private static func suggestsProcessing(_ words: String) -> Bool {
        matches(culinary, in: words) || matches(soothing, in: words) || matches(harvesting, in: replace(deniedHarvest, in: words))
    }

    private static func suggestsUse(_ words: String) -> Bool { suggestsEating(words) || suggestsProcessing(words) }

    /// „You can still eat the healthy leaves“; „Raupen essen die Blätter“ meint Schädlinge.
    private static func suggestsEating(_ words: String) -> Bool {
        (matches(eating, in: words) || (matches(consuming, in: words) && matches(harvest, in: words))) && !matches(pestAnimal, in: words)
    }

    /// Sagt der Satz ausdrücklich „giftig“? Verneinungen zählen nicht.
    static func warnsOfPoison(_ text: String) -> Bool { warnsOfPoison(plain: plain(text)) }

    private static func warnsOfPoison(plain words: String) -> Bool {
        matches(poison, in: replace(nonToxic, in: replace(deniedSafety, in: words)))
    }

    /// „giftig“ oder eine Folge wie Erbrechen und Reizung, nicht verneint.
    private static func isWarning(_ words: String) -> Bool {
        if warnsOfPoison(plain: words) { return true }
        let undenied = replace(deniedHarm, in: replace(deniedSafety, in: replace(deniedFood, in: words)))
        return matches(harm, in: replace(harmless, in: undenied))
    }

    /// „In der Küche beliebt“ meint Essen, „hell in Küche oder Bad“ den Platz.
    private static func kitchenUse(_ words: String) -> Bool { matches(kitchen, in: words) && !matches(room, in: words) }

    // MARK: Sätze

    /// Zerlegt am Satzende; das Zeichen und der Abstand danach bleiben am Satz. „z. B.“ und Zahlen trennen nicht.
    static func sentences(_ text: String, splitsAtSemicolon: Bool = true) -> [String] {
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
            let isBreak = character.isNewline || (end == ";" && splitsAtSemicolon) || end == "!" || end == "?" || end == "…"
                || (end == "." && (word.count > 2 || word.hasPrefix("°")) && !next.isLowercase)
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
        + "|\\b(?:nicht|nie|niemals)\\s+(?!roh)(?:\\w+\\s+){0,2}?(?:gegessen|verzehrt|essen)\\b|\\b(?:do not|dont|never) (?:eat|ingest|consume)\\b(?! raw)|\\bno (?:comer|consumir|ingerir)\\b|\\bne (?:pas|jamais) (?:manger|consommer|ingerer)\\b|\\bnon (?:mangiare|consumare|ingerire)\\b|\\bnao (?:comer|consumir|ingerir)\\b|\\bniet (?:eten|opeten)\\b|\\bnie (?:jesc|spozywac)\\b"
        + "|\\bnot (?:be eaten|safe to eat|good to eat)\\b(?! raw)"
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

    // MARK: Themen

    /// Kinder und Haustiere, mit und ohne Verniedlichung. Bewusst ohne „tier“ und „animal“, die auch Schädlinge meinen (`beings`).
    private static let householdWords = "kinder\\w*|kleinkind\\w*|bab(?:y|ys|ies)|kids|child\\w*|toddler\\w*|enfant\\w*|bebes?|nin[oa]s?|bambin\\w*|crianca\\w*|kindje\\w*|peuter\\w*|dziec\\w*|niemowl\\w*"
        + "|haushalt\\w*|households?|foyers?|hogar\\w*|huishoud\\w*|vierbeiner\\w*|stubentiger\\w*|haustier\\w*|tierhalter\\w*|tierfreund\\w*|pets?|huisdier\\w*|mascotas?|zwierz\\w*|pupil\\w*"
        + "|katzen?|kater|kitten\\w*|cats?|feline\\w*|chats?|chatons?|gat[oa]s?|gatt[oi]|kat|katten|kot|kot[aoy]\\w*"
        + "|hunde?|hunden|hundes|welpen?|dogs?|pupp(?:y|ies)|canine\\w*|chiens?|perr[oa]s?|cani|al cane|il cane|cao|caes|cachorr\\w*|hond|honden|pies|ps(?:y|a|ow|om|em|ami)"
        + "|nager|kaninchen\\w*|meerschwein\\w*|rabbits?|lapins?|conejos?|conigli\\w*|coelhos?|konijn\\w*|krolik\\w*|pferden?|horses?|chevaux|caballos?|cavalli|cavalos?|paarden|konie|koni"
    private static let household = regex("\\b(?:\(householdWords))\\b")
    private static let beings = regex("\\b(?:\(householdWords)|tiere?n?|animals?|animaux|animales?|animali|animais|dieren|mensch\\w*|humans?|people)\\b")

    /// Essen, Trinken, Heilen, soweit es nicht schon in `claims` steht.
    private static let foodOrHealing = regex("\\b(?:"
        + "ess(?:en|t|bar\\w*)|gegessen|verzehr\\w*|spinat|salat\\w*|(?:krauter)?tees?|kochen|gewurz\\w*|wurzen|schmeck\\w*|geschmack\\w*|zubereit\\w*|knabber\\w*|naschen|snacks?|suppen?|smoothies?"
        + "|eat|eats|eaten|eating|cook(?:ed|ing)?|spinach|teas?|spices?|flavou?r\\w*|tast(?:e|es|y)|seasoning|soups?|nibbl\\w*|culinary"
        + "|manger|mangees?|mangent|se mange\\w*|epinards?|salades?|tisanes?|epices?|savour\\w*|gout|goute\\w*|assaisonn\\w*|consommables?|se consomm\\w*|soupes?"
        + "|comer|comen|se come|comid[oa]s?|ensaladas?|espinacas?|condiment\\w*|especias|sabor\\w*|infusion\\w*|consumir(?:se)?|sopas?"
        + "|mangi\\w*|insalat\\w*|tisan[ae]|infusi|sapor\\w*|spezi[ae]|spinaci|zupp[ae]|minestr\\w*"
        + "|cozinh\\w*|saladas?|chas?|temper[oa]s?|espinafres?"
        + "|eten|eet|gegeten|koken|thee|kruidenthee|spinazie|salade|smaak\\w*|smaakt|smaken|smakelijk\\w*|specerij\\w*|soep"
        + "|jesc|jedz\\w*|jada(?:na|ne|ny|c)|spozy\\w*|gotowan\\w*|salat\\w*|herbat\\w*|przypraw\\w*|smak\\w*|smaczn\\w*|napar\\w*|szpinak\\w*|zup(?:a|y|e|ie|om|ach)"
        + "|heilt|heilen|heil(?:kund|pflanz|kraut|kraft|wirk|mittel)\\w*|medizin\\w*|linder\\w*|husten|fieber|\\w*schmerz\\w*|erkaltung\\w*|wunden|wundheil\\w*|verdau\\w*|naturheil\\w*|volksmedizin\\w*|hilft (?:gegen|bei)"
        + "|heals?|healing|medicin\\w*|sooth\\w*|wounds?|coughs?|fever|headaches?|digesti\\w*|therap\\w*|helps? (?:with|against)"
        + "|apais\\w*|toux|fievre|digesti\\w*|douleurs?|gueri\\w*|plaies?|tos|fiebre|dolor\\w*|alivia\\w*|calma\\w*|heridas?|curativ\\w*"
        + "|tosse|febbre|lenisc\\w*|allevia\\w*|ferit[ae]|febre|feridas?|dores|geneeskr\\w*|genez\\w*|hoest|koorts|verzacht\\w*|wondjes|wonden"
        + "|lecznic\\w*|leczy|leczen\\w*|kaszel|kaszl\\w*|goraczk\\w*|lagodz\\w*|rany|zielarst\\w*|ziololecz\\w*"
        + ")\\b")
    private static let culinary = regex("\\b(?:marmelad\\w*|konfitur\\w*|sirup\\w*|likor\\w*|pesto\\w*|garnier\\w*|gewurz\\w*|wurzen|schmeck\\w*|geschmack\\w*|suppen?"
        + "|jams?|syrups?|liqueurs?|garnish\\w*|tast(?:e|es|y)|flavou?r\\w*|spices?|seasoning|soups?|confitures?|sirops?|garnir|garniture\\w*|cuisin(?:er|ent|ees?)|gout|goutent|epices?|desserts?"
        + "|mermelad\\w*|jarabes?|guarnicion\\w*|postres?|guisos?|sabor\\w*|especias|marmellat\\w*|sciropp\\w*|guarni\\w*|sapor\\w*|minestr\\w*|zupp[ae]|compotas?|geleias?|xarop\\w*|temperos?|sopas?"
        + "|stroop|garner\\w*|smaak\\w*|smaken|specerij\\w*|soep\\w*|dzem\\w*|konfitury|syrop\\w*|przypraw\\w*|smak\\w*|zup(?:a|y|e|ie|om|ach))\\b")
    private static let sweet = regex("\\b(?:suss(?:e|er|es|en|lich\\w*)?|sweet|sucree?s?|dulces?|dolc[ei]|doces?|zoete?|slodk\\w*)\\b")
    private static let scent = regex("\\b(?:\\w*duft\\w*|\\w*geruch\\w*|riech\\w*|scent\\w*|smell\\w*|fragran\\w*|parfum\\w*|odeurs?|odorant\\w*|aroma\\w*|olor\\w*|fragancia\\w*|profum\\w*|odore|perfum\\w*|cheir\\w*|geur\\w*|ruik\\w*|zapach\\w*|pachn\\w*)\\b")
    /// „Beruhigt gereizte Haut“, „Soothes burns“: Heilwirkung am Menschen.
    private static let soothing = regex("\\b(?:beruhig\\w*|linder\\w*|sooth\\w*|reliev\\w*|apais\\w*|soulag\\w*|alivia\\w*|calma\\w*|lenisc\\w*|allevia\\w*|verzacht\\w*|kalmeert|lagodz\\w*)\\b.*\\b(?:\\w*haut|husten|brandwund\\w*|verbrennung\\w*|sonnenbrand|insektenstich\\w*|\\w*schmerz\\w*|skin|burns?|bites?|coughs?|pain|brulures?|peau|toux|douleurs?|quemadur\\w*|piel|tos|dolor\\w*|scottatur\\w*|pelle|tosse|dolori|queimadur\\w*|pele|dores|brandwond\\w*|huid|hoest|pijn|oparzeni\\w*|skor[aey]|kaszel|bol)\\b")
    private static let harvestVerb = "(?:geerntet|ernten|harvest(?:ed|ing)?|recolter|recoltees?|cosechar\\w*|cosechad\\w*|raccogli\\w*|colher|colhid\\w*|oogsten|geoogst|zbierac|zebrac)"
    private static let harvesting = regex("\\b\(harvestVerb)\\b")
    /// „Zwei Wochen nach dem Spritzen nicht ernten“ bleibt.
    private static let deniedHarvest = regex("\\b\(not)\\s+(?:be\\s+)?\(harvestVerb)\\b")
    private static let kitchen = regex("\\b(?:kuche\\w*|kitchens?|cuisine\\w*|cocina\\w*|cucina\\w*|cozinha\\w*|keuken\\w*|kuchni\\w*)\\b")
    private static let room = regex("\\b(?:hell\\w*|fenster\\w*|bad|badezimmer|licht\\w*|bright|windows?|bathrooms?|light|lumi\\w*|fenetres?|salle|salon|luz|ventanas?|bano|luce|luminos\\w*|finestr\\w*|bagno|janelas?|banheiro|raam|badkamer|jasn\\w*|okn\\w*|lazien\\w*)\\b")

    /// Stellen, an denen Essen in einer Warnung vorkommt: verneint, als Bedingung oder als Verwechslung.
    private static let eaten = "(?:gegessen|essen|verzehr\\w*|tee|salat|gewurz|heilpflanze|eat\\w*|tea|salads?|food|remedy|mang\\w*|tisane|salade|com(?:er|ida)|ensalada|infusion|insalata|tisana|infuso|salada|cha|eten|gegeten|thee|jesc|jedzenia|spozycia|herbat\\w*|medicin\\w*)"
    private static let foodInWarning = regex(
        "\\b(?:nicht|nie|niemals|keinesfalls|not|never|dont|ne|pas|jamais|no|nunca|non|mai|nao|niet|nooit|nigdy)\\s+(?!roh|raw|cru)(?:\\w+\\s+){0,3}?\(eaten)\\b"
            + "|\\b(?:bei|beim|nach|nach dem) (?:verzehr|essen)\\b|\\bverzehr (?:kann|fuhrt|verursacht|lost)\\b|\\b(?:if|when) eaten\\b|\\beating (?:it |the \\w+ )?(?:can|may|causes)\\b|\\b(?:si|se) (?:se come|mangees?|mangiat\\w*|comid\\w*)\\b|\\bbij (?:het )?eten\\b|\\bpo (?:spozyciu|zjedzeniu)\\b"
            + "|\\b(?:verwechs\\w*|mistak\\w*|confus\\w*|confond\\w*|confund\\w*|scambi\\w*|verwar\\w*|pomyl\\w*|pomyli\\w*)\\s+(?:\\w+\\s+){0,2}?(?:mit|with|for|avec|con|com|met|z|ze)\\s+(?:\\w+\\s+){0,2}?\(foodWord)\\b"
            + "|\\b(?:mit|met)\\s+(?:\\w+\\s+){0,2}?\(foodWord)\\s+(?:\\w+\\s+){0,2}?(?:verwechs\\w*|verwar\\w*)\\b")
    private static let contrast = regex("\\b(?:aber|jedoch|but|however|mais|pero|ma|mas|maar|ale|gekocht\\w*|cooked|cuit\\w*|cocid\\w*|cott[oaie]|cozid\\w*|gekookt\\w*|ugotowan\\w*)\\b")
    private static let harmWord = "(?:nierenversagen|lebensgefahr\\w*|todlich\\w*|krampf\\w*|vergiftung\\w*|auslosen|verursach\\w*|deadly|fatal\\w*|lethal|drool\\w*|kidney|causes?|mortel\\w*|provoqu\\w*|insuffisance|mortal\\w*|letal\\w*|provoca\\w*|causa\\w*|dodelijk\\w*|veroorza\\w*|smierteln\\w*|powoduj\\w*|erbrechen|ubelkeit|durchfall|reiz\\w*|schadlich\\w*|gefahrlich\\w*|atemnot|kolik\\w*|vomit\\w*|nausea|irritat\\w*|irrit(?:e|es|ent|ant|a|ano|ante)|diarr\\w*|harmful|dangerous|vomiss\\w*|nausees?|dangereu\\w*|nociv\\w*|nocif\\w*|nauseas?|peligros\\w*|pericolos\\w*|perigos\\w*|braken|misselijk\\w*|irriteert|irriterend|gevaarlijk|schadelijk\\w*|wymiot\\w*|nudnosc\\w*|podrazni\\w*|szkodliw\\w*|niebezpieczn\\w*)"
    private static let harm = regex("\\b\(harmWord)\\b")
    /// „Reizt die Haut nicht“, „Keine Vergiftungen bekannt“, „does not irritate“. „Nicht nur“ und „Ohne Handschuhe reizt …“ verneinen nicht.
    private static let deniedHarm: NSRegularExpression? = {
        let word = "(?:(?!(?:wenn|falls|und|oder|aber|sondern|if|and|or|but|si|se|y|o|et|ou|e|en|of|als|i|lub|jesli|pero|mais|ma|mas|maar|ale)\\b)\\w+\\s+)"
        let only = "(?!(?:nur|only|just|solo|seulement|soltanto|apenas|somente|alleen|tylko)\\b)"
        let more = "(?:\\s+\(word){0,2}?\(harmWord))*"
        return regex("\\b(?:nicht|kein\\w*|not|no|never|\\w+n['\u{2019}]t|aucun\\w*|ningun\\w*|non|nessun\\w*|nao|nenhum\\w*|niet|geen|nie|zadn\\w*)\\s+\(only)\(word){0,3}?\(harmWord)\(more)\\b"
            + "|\\b(?:ohne|without|sans|sin|senza|sem|zonder|bez)\\s+\(harmWord)\\b"
            + "|\\b\(harmWord)\\s+\(word){0,3}?(?:nicht|kein\\w*|not|no|pas|aucun\\w*|ningun\\w*|nessun\\w*|nenhum\\w*|niet|geen|zadn\\w*)\\b(?!\\s+(?:nur|only|seulement|alleen)\\b)\(more)")
    }()
    /// Reizung und Vergiftung, bejaht oder verneint. „Reizvoll“ zählt nicht.
    private static let contact = regex("\\b(?:(?:haut|schleimhaut)?reiz(?:t|end\\w*|ung\\w*|los|frei|arm)|haut(?:freundlich|vertraglich)\\w*|\\w*vergift\\w*|irrit\\w*|skin friendly|poisonings?|intoxi\\w*|intoss\\w*|avvelen\\w*|envenen\\w*|empoison\\w*|huidvriendelijk\\w*|podrazni\\w*|zatru(?:c|t|w)\\w*)\\b")
    private static let tolerated = regex("\\b(?:vertraglich\\w*|vertragen|well tolerated|bien tolere\\w*)\\b")

    // Pflanzen-Doktor
    private static let householdThing = regex("\\bhaushalts\\w+|\\b(?:(?:schwarz\\w*|dunkl\\w*|klein\\w*|fein\\w*|etwas|und|der|den) kot|kot(?= (?:auf|von|der|des|an|unter|in|am)\\b))\\b|\\b(?:household|huishoud\\w*) (?:soap|scissors|bleach|detergent|vinegar|alcohol|spirit|cleaner|paper|zeep|azijn)\\b")
    private static let biteMark = regex("\\b(?:(?:biss|frass|kratz|nage)spur\\w*|angefressen\\w*|angeknabbert\\w*|(?:bite|chew|scratch) marks?|chewed (?:by|on by)|(?:traces?|marques?) de (?:morsure|griffe|dent)\\w*|marcas? de (?:mord\\w*|dient\\w*|dent\\w*|aran\\w*|arranh\\w*)|segni di (?:mors\\w*|graffi\\w*)|(?:bijt|krab|vraat)spor\\w*|slady (?:ugryz\\w*|pogryz\\w*|zebow|pazurow))\\b")
    /// Schaden an der Pflanze selbst: „giftig für die Wurzeln“, „fluoride toxicity“.
    private static let harmsPlant = regex("\\b\(toxicWord)\\s+(?:fur|to|for|pour|para|per|voor|dla|aux?|alle?|as|a)\\s+(?:(?:die|den|das|the|its|your|les|la|las|los|le|il|i|de|het)\\s+)?(?:\\w*wurzeln?|pflanzen?|roots?|plants?|racines?|plantes?|raices|raizes|plantas?|radici|piant[ae]|wortels?|planten|korzeni\\w*|roslin\\w*)\\b"
        + "|\\b(?:fluorid\\w*|salt|salz|nutrient|fertili[sz]er|boron|iron|copper|manganese|ammonium)[ \\-]?(?:toxicity|vergiftung)\\b")
    private static let eating = regex("\\b(?:essen|verzehr\\w*|eat|eating|manger|comer|comerse|mangiare|mangiarl[aeio]|eten|opeten|jesc|zjesc|spozyw\\w*|spozyc\\w*|jedzeni\\w*)\\b")
    private static let consuming = regex("\\b(?:consum\\w*|consomm\\w*|geniess\\w*)\\b")
    private static let harvest = regex("\\b(?:blatt\\w*|frucht\\w*|ernte\\w*|krauter\\w*|leaves|fruits?|harvest\\w*|feuilles?|recolte\\w*|hojas?|frutos?|frutas?|cosecha\\w*|foglie|frutt[aio]|raccolt\\w*|folhas?|colheita\\w*|bladeren|vrucht\\w*|oogst\\w*|lisci\\w*|owoc\\w*|zbior\\w*)\\b")
    private static let pestAnimal = regex("\\b(?:(?:something|whatever|what) (?:is|was|has been|may be|seems to be) eating|schneck\\w*|raupe\\w*|kafer\\w*|larve\\w*|insekt\\w*|milbe\\w*|slugs?|snails?|caterpillars?|beetles?|larvae?|insects?|mites?|limaces?|escargots?|chenilles?|insectes?|babosas?|caracol\\w*|orugas?|insectos?|lumac\\w*|bruc\\w*|insett\\w*|lesmas?|lagartas?|insetos?|slakken|slak|rups\\w*|insecten|slimak\\w*|gasienic\\w*|owad\\w*)\\b")

    private static let keepAway = regex("ausser reichweite|fernhalten|fern halten|unzuganglich|\\bout of reach|\\baway from|hors de (?:la )?portee|\\beloign\\w*|tenir a distance|fuera del alcance|\\balej\\w*|fuori dalla portata|lontan[oaie] d\\w*|fora do alcance|longe d\\w*|\\bafast\\w*|buiten bereik|uit de buurt|poza zasieg\\w*|z dala od|\\b\(not) (?:\\w+ ){0,3}(?:geeignet|suitable|recommended|adapte\\w*|apt[ao]s?|adatt[ao]|adequad[ao]|geschikt|nadaje)\\b")
    /// Woran ein Satz über Pflege zu erkennen ist: Wasser, Licht, Erde, Topf, Dünger, Wärme, Luft, Schnitt.
    private static let care = regex("\\b(?:"
        + "gie(?:ss|sst)\\w*|gegossen|wasser\\w*|feucht\\w*|trocken\\w*|trockn\\w*|nass\\w*|staunass\\w*|spruh\\w*|besprueh\\w*|hell\\w*|licht\\w*|sonn\\w*|schatt\\w*|halbschatt\\w*|fenster\\w*|erde\\w*|substrat\\w*|topf\\w*|umtopf\\w*|umgetopft|dung\\w*|gedungt|temperatur\\w*|grad|warm\\w*|kalt\\w*|kuhl\\w*|frost\\w*|winter\\w*|sommer\\w*|zugluft|heizung\\w*|luft\\w*|schneid\\w*|schnitt\\w*|ruckschnitt\\w*|abwisch\\w*|staub\\w*|dreh\\w*|stutz\\w*|standort\\w*|platz\\w*|\\w*wurzel\\w*|steckling\\w*|vermehr\\w*|schadling\\w*"
        + "|water\\w*|moist\\w*|dry|wet|mist\\w*|humid\\w*|light|bright|sun\\w*|shade\\w*|windows?|soil|compost|pot|pots|repot\\w*|potting|feed\\w*|fertili\\w*|temperature\\w*|degrees|cool|cold|frost|draughts?|drafts?|prun\\w*|trim\\w*|roots?|cuttings?|wipe|dust|rotate|turn|drain\\w*|pests?"
        + "|arros\\w*|eau|humide\\w*|sech\\w*|sec|brumis\\w*|lumi\\w*|soleil|ombre\\w*|fenetre\\w*|terre|terreau|rempot\\w*|engrais|froid\\w*|gel|taill\\w*|racines?|drain\\w*"
        + "|regar|riego|riegu\\w*|agua|humed\\w*|seca|seco|sol|sombra|ventana\\w*|tierra|sustrato|maceta\\w*|trasplant\\w*|abon\\w*|frio|helad\\w*|poda\\w*|raic\\w*|drena\\w*"
        + "|annaffi\\w*|acqua|umid\\w*|asciutt\\w*|secc\\w*|sole|finestra|terreno|terriccio|vaso|rinvas\\w*|concim\\w*|freddo|gelo|potar\\w*|radici|termosifon\\w*"
        + "|rega\\w*|agua\\w*|humid\\w*|janela\\w*|terra|solo|vasos?|adub\\w*|geada\\w*|raiz\\w*|luz"
        + "|giet\\w*|gieten|vochtig\\w*|droog|droge|nat|raam|zon|zonlicht|schaduw|aarde|potgrond|verpot\\w*|voed\\w*|mest\\w*|kou\\w*|vorst|tocht|snoei\\w*|\\w*wortel\\w*"
        + "|podlew\\w*|wod[aeyu]|wilgot\\w*|such\\w*|przesusz\\w*|jasn\\w*|swiatl\\w*|slonc\\w*|slonec\\w*|cien\\w*|okn\\w*|ziemi\\w*|podloz\\w*|donic\\w*|przesadz\\w*|nawoz\\w*|mroz\\w*|przeciag\\w*|przycin\\w*|korzeni\\w*"
        + ")\\b")
    /// Kurze Pflegeangaben ohne eines dieser Wörter: „18 bis 24 °C“, „Every two weeks from March to September“, „Durchlässig, mit Perlit“.
    private static let careDetail = regex("\\d\\s*(?:°|\u{00BA}|\u{02DA}|%|(?:cm|ml|c|f)\\b)|\\b(?:"
        + "\\w*temperat\\w*|\\w*warm|\\w*schatt\\w*|\\w*sonnig\\w*|\\w*schaduw\\w*|zonnig\\w*|polcien\\w*|polslon\\w*|\\w*sombra|ombra|mezzombra|penombr[ae]|soleggiat\\w*|ensoleill\\w*|solead\\w*|ensolarad\\w*|indirekt\\w*|indirect\\w*|indiret\\w*|diffus\\w*|rozproszon\\w*|filtered"
        // Abstände und Mengen
        + "|\\w*woch(?:e|en|entlich|ig)|\\w*monat\\w*|tage?n?|taglich|jahrlich|weeks?|weekly|months?|monthly|days?|daily|yearly|semaines?|mois|jours?|semanas?|mes|meses|dias?|settiman[ae]|mesi|mese|giorn[io]|weken|wekelijks\\w*|maand\\w*|dagen|tydzien|tygod\\w*|miesia\\w*|dni"
        + "|regelmass\\w*|selten\\w*|sparsam\\w*|massig\\w*|wenig\\w*|regularly|sparingly|moderate\\w*|rarely|regulierement|moderement|rarement|regularmente|moderad\\w*|raramente|regolarmente|moderat\\w*|regelmatig|matig|zelden|spaarzaam|regularnie|umiarkowan\\w*|rzadko|oszczedn\\w*"
        // Monate und Jahreszeiten
        + "|januar|februar|marz|april|mai|juni|juli|august|september|oktober|november|dezember|january|february|march|may|june|july|october|december|janvier|fevrier|mars|avril|juin|juillet|aout|septembre|octobre|novembre|decembre|enero|febrero|marzo|abril|mayo|junio|julio|agosto|septiembre|octubre|noviembre|diciembre"
        + "|gennaio|febbraio|aprile|maggio|giugno|luglio|settembre|ottobre|dicembre|janeiro|fevereiro|marco|maio|junho|julho|setembro|outubro|novembro|dezembro|januari|februari|maart|mei|augustus|styczn\\w*|lut(?:y|ego)|marca|marzec|kwiet\\w*|maj|maja|czerw\\w*|lip(?:iec|ca)|sierpn\\w*|wrzes\\w*|wrzesn\\w*|pazdzier\\w*|listopad\\w*|grud\\w*"
        + "|fruhling\\w*|fruhjahr\\w*|herbst\\w*|spring|autumn|summer|printemps|ete|automne|hiver|primavera|verano|otono|invierno|estate|autunno|inverno|verao|outono|voorjaar|lente|zomer|herfst|wiosn\\w*|latem|jesien\\w*|zim(?:a|e|y|owy\\w*)|wachstum\\w*|ruhezeit|growing season|croissance|crecimiento|crescita|crescimento|groei\\w*|wzrost\\w*"
        // Erde und Dünger
        + "|durchlassig\\w*|locker\\w*|loose|perlit\\w*|vermiculit\\w*|sand|sandig\\w*|sandy|sable|arena|sabbia|areia|zand|pias(?:ek|k\\w*)|humos\\w*|humus\\w*|torf\\w*|peat|tourbe|turba|torba|kies|lehmig\\w*|loam\\w*|rinde\\w*|bark|ecorces?|corteza|corteccia|schors|kora|kokos\\w*|coir|bims\\w*|pumice|kakte\\w*|kaktus\\w*|cactus|cactees|orchid\\w*|permeab\\w*|przepuszczaln\\w*|doorlatend\\w*|dren\\w*|\\w*dung\\w*|nahrstoff\\w*|nutrients?|kalk\\w*"
        + ")\\b")
    /// Titel der ASPCA-Liste: nennt beides und entwarnt nicht.
    private static let listTitle = regex("\\btoxic (?:and|&|or) non[ \\-]?toxic\\b|\\bgiftige und ungiftige\\b")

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
    /// Keine Stufe warnt, mindestens eine sagt „ungiftig“, aber der Satz warnt vor Gift.
    var contradictsItself: Bool {
        let levels = [humans, dogs, cats]
        return levels.contains(.safe) && !levels.contains { $0.isHarmful } && PlantText.warnsOfPoison(note)
    }

    var isAllSafe: Bool { [humans, dogs, cats].allSatisfy { $0 == .safe } }
}

extension PlantID {
    var isCertain: Bool { confidence == "high" }

    /// Unsicher bestimmt oder widersprüchlich: Dann steht nirgends „ungiftig“.
    var hidesReassurance: Bool { !isCertain || toxicity.contradictsItself }

    /// Der feste Satz der App dazu (Textschlüssel); `nil` = nicht nötig.
    var cautionKey: String? {
        if !isCertain { return "tox.unsure" }
        return toxicity.contradictsItself ? "tox.conflict" : nil
    }

    /// Die Antwort der KI, wie die App sie zeigt. Gespeichert bleibt das Original, damit strengere Regeln auch für alte Belege gelten.
    var shown: PlantID {
        let toxicity = shownToxicity
        let rule: PlantText.Rule = isCertain ? .certain(allSafe: toxicity.isAllSafe) : .uncertain
        func clean(_ text: String) -> String { PlantText.shown(text, rule) }
        var copy = self
        copy.toxicity = toxicity
        // Der Tipp ist ganz frei formuliert: bei unsicherer Bestimmung entfällt er.
        copy.tip = isCertain ? PlantText.shown(tip, .tip(allSafe: toxicity.isAllSafe)) : ""
        func cleanCare(_ text: String) -> String { PlantText.shown(text, isCertain ? rule : .uncertainCare) }
        copy.care.water = cleanCare(care.water)
        copy.care.light = cleanCare(care.light)
        copy.care.soil = cleanCare(care.soil)
        copy.care.temperature = cleanCare(care.temperature)
        copy.care.fertilize = cleanCare(care.fertilize)
        copy.features = features.map(clean).filter { !$0.isEmpty }
        copy.lookalikes = lookalikes.map { item in
            var item = item
            item.difference = isCertain ? clean(item.difference) : PlantText.shownUntilBlocked(item.difference, rule)
            return item
        }
        return copy
    }
}

extension Diagnosis {
    /// Kommt in der Antwort Gift, ein Haustier, ein Kind oder Essen vor, steht der feste Satz der App dabei: Der Name ist nur geschätzt.
    var cautionKey: String? {
        let texts = [problem, quickFix, tip] + steps + causes.flatMap { [$0.title, $0.check] }
        return texts.contains(where: PlantText.needsCaution) ? "tox.unsure" : nil
    }

    /// Wie `PlantID.shown`. Der Pflanzenname ist hier immer nur geschätzt: Über Kinder, Haustiere und Gift bleiben nur Warnungen.
    var shown: Diagnosis {
        func clean(_ text: String) -> String { PlantText.shown(text, .doctor) }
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

/// Kunstpflanze erkennen: Die KI meldet sie nur in ihrem freien Satz. Die App zeigt dann ihren eigenen festen Hinweis und nie eine
/// Gesundmeldung.
enum ArtificialPlant {
    /// Eindeutige Wendungen, auch bei einer erkannten Pflanze.
    static let phrases = [
        "kunstpflanz", "kunstblum", "plastikpflanz", "plastikblum", "seidenblum", "künstliche pflanz", "pflanze ist künstlich",
        "artificial plant", "artificial flower", "fake plant", "plastic plant", "silk plant", "silk flower", "plant is artificial",
        "plante artificielle", "fausse plante", "plante est artificielle",
        "planta artificial", "planta es artificial", "planta é artificial", "planta de plástico",
        "pianta artificiale", "pianta finta", "pianta di plastica", "pianta è artificiale",
        "kunstplant", "kunstbloem", "nepplant", "plant is kunstmatig",
        "sztuczna roślina", "sztuczny kwiat", "roślina jest sztuczna"
    ]
    /// Nur wenn ohnehin keine Pflanze erkannt wurde.
    static let loose = ["künstlich", "artificial", "artificiel", "artificiale", "sztuczn"]

    static func isNamed(in texts: [String], noPlant: Bool) -> Bool {
        let words = noPlant ? phrases + loose : phrases
        return texts.contains { text in
            let lower = text.lowercased()
            return words.contains { lower.contains($0) }
        }
    }
}

extension PlantID {
    var isArtificial: Bool { ArtificialPlant.isNamed(in: [tip], noPlant: !isPlant) }

    /// Bei unsicherer Bestimmung die weiteren Kandidaten (Namen der Doppelgänger), sonst leer.
    var otherCandidates: [String] {
        guard confidence == "low" else { return [] }
        return lookalikes.map(\.commonName).filter { !$0.isEmpty && $0 != commonName }
    }
}

extension Diagnosis {
    var isArtificial: Bool {
        ArtificialPlant.isNamed(in: [plantName, problem, quickFix, tip], noPlant: !isPlant)
    }
}
