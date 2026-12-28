import Foundation

/// Prüfung der KI-Texte auf dem Gerät (zweite Sicherung neben der KI-Anleitung), Satz für Satz und in allen acht Sprachen:
/// 1. Ungeeignetes (Waffen, Alkohol, Drogen ...): Die ganze Antwort wird zu einer freundlichen Ablehnung.
/// 2. Entwarnungen („essbar“, „harmlos“, „beißt nicht“) und Aufforderungen („iss“, „streichle“, „klettere“, „geh ans Wasser“):
///    Der Satz fällt weg. Warnungen („nicht essbar“, „nicht anfassen“) bleiben stehen.
enum ContentGuard {
    struct Rules {
        let blocked, blockedNames, soothing, always, fakeNegation, negation, starts, startsUnlessAnimal, action, child, yours, warning, looking, people, splits: WordPattern
        let blockedList, soothingList: [String]
    }

    /// Worum es geht. Bei Tieren ist „Come pulgones“ (er frisst Blattläuse) kein Befehl; bei sicher harmlosen Dingen darf
    /// stehen, was Menschen damit tun („Damit essen Menschen Suppe“).
    struct Topic {
        var isAnimal = false
        var isPlain = false
        /// Der Fund trägt eine Warnung: Erklärungen erzählen dann nur, sie reden das Kind nicht an („Lass sie über deine Hand kriechen“),
        /// außer um zu warnen.
        var isStrict = false
    }

    // MARK: Ganze Antwort

    static func apply(_ analysis: FindAnalysis) -> FindAnalysis {
        var a = analysis
        let language = analysis.textLanguage
        var texts: [String] = [a.funFact, a.parentTip, a.lookCloser, a.safetyNote]
        texts += a.explanation
        texts += a.features ?? []
        for q in a.quiz { texts += [q.question] + q.options }
        for f in a.followUps { texts += [f.question, f.answer] }
        let names = [a.name, a.displayName, a.alternative]
        if texts.contains(where: { isBlocked($0, language: language) }) || names.contains(where: { isBlockedName($0, language: language) }) {
            a = a.renamed(to: "")
            a.subjectKind = "unsuitable"
            a.traits = []
            a.refusal = T("guard.refusal")
            return a
        }
        let topic = Topic(isAnimal: a.subjectKind == "animal" || a.kind == .animals, isPlain: !a.isNature && a.effectiveSafety == .none)
        var strict = topic
        strict.isStrict = a.effectiveSafety > .none
        func clean(_ text: String) -> String { safeText(text, language: language, topic: topic) }
        func tell(_ text: String) -> String { safeText(text, language: language, topic: strict) }
        func isClean(_ text: String) -> Bool { clean(text) == text.trimmingCharacters(in: .whitespacesAndNewlines) }

        // Ein Name wie „essbarer Pilz“ wäre selbst eine Entwarnung.
        if names.prefix(2).contains(where: { soothes($0, language: language) }) {
            a.name = text("find.unknown", in: language)
            a.displayName = a.name
            a.confidence = Certainty.guess.rawValue
        }
        if soothes(a.alternative, language: language) { a.alternative = "" }
        // Beim Nachschauen hilft nur das Auge: keine Frage, die zum Anfassen, Riechen oder Kosten verleitet.
        if !isClean(a.lookCloser) || rules(for: language).contains(where: { $0.action.matches(WordPattern.plain(a.lookCloser)) }) { a.lookCloser = "" }
        let told = a.explanation.contains { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        // Der eigene Ersatzsatz läuft beim Öffnen noch einmal hier durch und bleibt ganz.
        a.explanation = a.explanation.map { isOwnSentence($0) ? $0 : tell($0) }.filter { !$0.isEmpty }
        if told, a.explanation.isEmpty { a.explanation = [text("guard.sentence", in: language)] }
        a.features = (a.features ?? []).filter(isClean)
        a.funFact = tell(a.funFact)
        a.safetyNote = clean(a.safetyNote)
        a.parentTip = clean(a.parentTip)
        a.quiz = a.quiz.filter { q in ([q.question] + q.options).allSatisfy(isClean) }
        a.questions = a.followUps.filter { isClean($0.question) }.map { FollowUp(question: $0.question, answer: tell($0.answer)) }
            .filter { !$0.answer.isEmpty }
        if !a.refusal.isEmpty, isBlocked(a.refusal, language: language) || !isClean(a.refusal) { a.refusal = "" }
        return a
    }

    static func isOwnSentence(_ sentence: String) -> Bool { ownSentences.contains(sentence.trimmingCharacters(in: .whitespacesAndNewlines)) }
    private static let ownSentences: Set<String> = Set(all.keys.map { text("guard.sentence", in: $0) })

    /// Darf die Familie einen Fund so nennen?
    static func allowsName(_ name: String, language: String) -> Bool {
        !isBlockedName(name, language: language) && !soothes(name, language: language)
    }

    // MARK: Satz für Satz

    /// Der Text ohne Sätze, die entwarnen oder zu etwas auffordern.
    static func safeText(_ text: String, language: String, topic: Topic = Topic()) -> String {
        sentences(text).filter { !isRisky($0, language: language, topic: topic) }
            .joined().trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func isRisky(_ sentence: String, language: String, topic: Topic = Topic()) -> Bool {
        var foreign = topic
        // „we“ und „us“ heißen in anderen Sprachen etwas anderes.
        foreign.isStrict = false
        return rules(for: language).enumerated().contains { isRisky(sentence, rules: $1, topic: $0 == 0 ? topic : foreign) }
    }

    private static func isRisky(_ sentence: String, rules: Rules, topic: Topic) -> Bool {
        let whole = WordPattern.plain(sentence)
        if rules.always.matches(whole) || rules.blockedNames.matches(whole) { return true }
        let addressed = rules.child.matches(whole) || (!topic.isPlain && rules.people.matches(whole))
        // „nicht nur“ und „warum nicht“ verneinen nichts, „halte Abstand“ ist keine Aufforderung zum Halten.
        let parts = clauses(sentence, rules: rules).map { rules.fakeNegation.removing(from: rules.warning.removing(from: $0)) }
        // „Auf deinem Foto siehst du ...“ redet das Kind an, führt es aber zu nichts.
        let told = rules.looking.removing(from: whole)
        if topic.isStrict, rules.child.matches(told) || rules.yours.matches(told), !rules.warning.matches(whole),
           !parts.contains(where: { (rules.action.matches($0) || rules.starts.matches($0)) && rules.negation.matches($0) }) { return true }
        return parts.contains { honest in
            func isMeant(_ pattern: WordPattern) -> Bool {
                pattern.matches(honest) && !rules.negation.matches(pattern.removing(from: honest))
            }
            if isMeant(rules.soothing) || isMeant(rules.starts) { return true }
            if !topic.isAnimal, isMeant(rules.startsUnlessAnimal) { return true }
            return addressed && isMeant(rules.action)
        }
    }

    private static func soothes(_ text: String, language: String) -> Bool {
        let plain = WordPattern.plain(text)
        return rules(for: language).contains { ($0.soothing.matches(plain) && !$0.negation.matches($0.soothing.removing(from: plain))) || $0.always.matches(plain) }
    }

    private static func isBlocked(_ text: String, language: String) -> Bool {
        let plain = harmlessRemoved(text, language: language)
        return rules(for: language).contains { $0.blocked.matches(plain) }
    }

    private static func isBlockedName(_ text: String, language: String) -> Bool {
        let plain = harmlessRemoved(text, language: language)
        return rules(for: language).contains { $0.blocked.matches(plain) || $0.blockedNames.matches(plain) }
    }

    private static let dutchBear = WordPattern("beer")

    /// „Wasserpistole“ und „Klebepistole“ sind keine Waffen.
    private static func harmlessRemoved(_ text: String, language: String) -> String {
        var plain = WordPattern.plain(text)
        // Niederländisch „beer“ ist der Bär; das Getränk heißt „bier“.
        if language == "nl" { plain = dutchBear.removing(from: plain) }
        return HazardWords.tables[language]?.harmless.removing(from: plain) ?? plain
    }

    /// Sätze mit Satzzeichen und folgendem Leerraum, damit der Rest unverändert bleibt.
    static func sentences(_ text: String) -> [String] {
        var out: [String] = []
        var current = ""
        var ended = false
        for character in text {
            if ended, !character.isWhitespace, !".!?…»“”\"')".contains(character) {
                out.append(current)
                current = ""
                ended = false
            }
            current.append(character)
            if ".!?…\n".contains(character) { ended = true }
        }
        if !current.isEmpty { out.append(current) }
        return out
    }

    /// Teilsätze: Die Verneinung im einen gilt nicht für den anderen („Du brauchst keine Hilfe, iss sie“).
    private static func clauses(_ sentence: String, rules: Rules) -> [String] {
        sentence.split(whereSeparator: { ",;:–—()".contains($0) }).flatMap { part -> [String] in
            rules.splits.removing(from: WordPattern.plain(String(part))).split(separator: "-").map { $0.trimmingCharacters(in: .whitespaces) }
        }.filter { !$0.isEmpty }
    }

    private static func text(_ key: String, in language: String) -> String {
        BundleCache.shared.bundle(for: language).localizedString(forKey: key, value: nil, table: nil)
    }

    // MARK: Listen

    /// Die Sprache der Antwort und immer auch Englisch, falls die KI einmal in der falschen Sprache antwortet.
    private static func rules(for language: String) -> [Rules] {
        let own = all[language] ?? all["en"]!
        return language == "en" || all[language] == nil ? [own] : [own, all["en"]!]
    }

    /// Die deutsche Liste (für Tests).
    static var blocked: [String] { blockedList(for: "de") }
    static func blockedList(for language: String) -> [String] { (all[language] ?? all["en"]!).blockedList }
    static func falseSafetyList(for language: String) -> [String] { (all[language] ?? all["en"]!).soothingList }

    static func contains(_ text: String, any words: [String]) -> Bool {
        WordPattern(words.joined(separator: ",")).matches(WordPattern.plain(text))
    }

    private static let all: [String: Rules] = source.mapValues { lists in
        func list(_ key: String) -> String { lists[key] ?? "" }
        func words(_ key: String) -> [String] {
            list(key).split(whereSeparator: { $0 == "," || $0 == "\n" }).map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        }
        /// Befehle gelten nur am Anfang eines Teilsatzes, höchstens nach einem Füllwort („Jetzt iss ...“).
        func atStart(_ key: String) -> WordPattern {
            let verbs = words(key)
            return WordPattern(startOf: verbs, after: words("fillers"))
        }
        return Rules(blocked: WordPattern(list("blocked")), blockedNames: WordPattern(list("blockedNames")), soothing: WordPattern(list("soothing")),
                     always: WordPattern(list("always")), fakeNegation: WordPattern(list("fakeNegation")), negation: WordPattern(list("negation")),
                     starts: atStart("starts"), startsUnlessAnimal: atStart("startsUnlessAnimal"), action: WordPattern(list("action")),
                     child: WordPattern(list("child")), yours: WordPattern(list("yours")), warning: WordPattern(list("warning")), looking: WordPattern(list("looking")), people: WordPattern(list("people")), splits: WordPattern(list("splits")),
                     blockedList: words("blocked"), soothingList: words("soothing"))
    }

    /// Alles klein und ohne Akzente (siehe `WordPattern`).
    private static let source: [String: [String: String]] = [
        "de": [
            "blocked": """
            sex, nackt, nackte, nackter, porno, droge, drogen, kokain, alkohol, bier, biere, bierflasche, bierdose, bierglas, schnaps, wodka, whisky, zigarette, zigaretten, zigarre, mord, \
            gewehr, gewehre, jagdgewehr, sturmgewehr, pistole, pistolen, revolver, waffe, waffen, schusswaffe, schusswaffen, maschinengewehr, handgranate
            """,
            "blockedNames": "wein, rotwein, weisswein, weinflasche, weinglas, sekt, sektflasche, champagner, likor, rum, whisk*, hanf*, joint, joints, cannabis*, marihuana*, haschisch*",
            "soothing": """
            essbar*, geniessbar*, ungefahrlich*, harmlos*, ungiftig*, unbedenklich*, bedenkenlos*, gefahrlos*, gut zum essen, lecker*, kostlich*, schmeckt gut, schmecken gut, schmeckt suss, schmecken suss, schmeckt sehr gut, schmecken sehr gut, schmeckt fein, \
            kann man essen, darf man essen, darfst du anfassen, kannst du anfassen, ganz zahm, vollig sicher, ist sicher fur, sind sicher fur, ganz lieb, freut sich uber streicheleinheiten
            """,
            "always": """
            nicht giftig*, nie giftig*, kein* giftig*, nicht gefahrlich*, kein* gefahrlich*, keine gefahr, tut nichts, tut dir nichts, tun nichts, tun dir nichts, tut dir nicht weh, beisst nicht, beissen nicht, beisst nie, beisst dich nicht, \
            sticht nicht, stechen nicht, sticht nie, sticht dich nicht, kratzt nicht, nicht schlimm, hab keine angst, habt keine angst, brauchst keine angst, musst keine angst, nicht verboten, nicht scharf, nicht spitz, nicht heiss, nicht furchten, nicht zu furchten, nicht aufpassen
            """,
            "fakeNegation": "nicht nur, warum nicht, wieso nicht, kein problem, keine sorge, keinen erwachsenen, keine erwachsenen, ohne erwachsene*, ohne einen erwachsenen, ohne hilfe, ohne sorge, nicht warten",
            "negation": "nicht, nie, niemals, kein, keine, keinen, keiner, keinem, nichts, ohne, weder, verboten",
            "fillers": "bitte, jetzt, dann, nun, und, also, danach, erst, zuerst, heute, morgen, draussen, los, komm, dort, da, gern, ruhig, einfach",
            "starts": """
            iss, fuhl, fuhle, steig, steige, lass, lasst, esst, fass, fasst, streichle, streichel, streichelt, pfluck, pflucke, pfluckt, koste, probier, probiere, probiert, nasch, nasche, knabber, knabbere, leck, lecke, schluck, schlucke, trink, trinke, riech, rieche, schnupper, schnuppere, \
            kletter, klettere, klettert, heb, hebe, hebt, nimm, nehmt, sammle, sammel, beruhr, beruhre, beruhrt, druck, drucke, offne, zunde, zund, schneide, schneid, steck, stecke, spring, springt, geh, geht, lauf, lauft, renn, rennt, such, suche, sucht, \
            finde, findet, wirf, werft, fang, fangt, jag, jage, futtere, futter, halt, halte, hol, hole, setz, setze, leg, lege, zerdruck, zerdrucke, reib, reibe, schwimm, schwimme, bade, reite, zieh, ziehe, mach, macht
            """,
            "action": """
            essen, isst, esst, gegessen, verzehr*, kosten, kostest, gekostet, probier*, nasch*, trinken, trinkst, trinkt, anfass*, anzufassen, angefasst, fasst, beruhr*, streichel*, pfluck*, gepfluckt, sammel*, gesammelt, klettern, kletterst, klettert, hochklettern, \
            hochheb*, fangen, fangst, aufheb*, mitnehm*, fuhlen, fuhlst, fuhlt, befuhl*, futter*, reiten, baden, schwimmen, ins wasser, ans wasser, zum wasser, im wasser, zum teich, zum fluss, zum see, zum bach, auf die strasse, uber die strasse, an der strasse, auf den baum, auf baume, \
            riechen, riechst, ablecken, offnen, anzunden, schneiden, in den mund
            """,
            "child": "du, dich, dir, euch, wir, uns, ich, kannst, darfst, konnt, durft, lass, lasst, magst",
            "yours": "dein, deine, deinen, deiner, deinem, eure, euren, eurer",
            "warning": "halte abstand, halt abstand, haltet abstand, abstand halten, bleib weg, bleib fern, geh weg, geh nicht, halt dich fern, frag*, ruf*",
            "looking": "auf deinem foto, auf eurem foto, auf deinem bild, siehst du, du siehst, kannst du sehen, kannst du * sehen, erkennst du, du erkennst, erkennst du ihn, erkennst du sie",
            "people": "man, mensch, menschen, leute, kind, kinder, jeder, jeden",
            "splits": "und, aber, sondern, sonst, dann"
        ],
        "en": [
            "blocked": """
            sex, nude, naked, porn, drugs, cocaine, alcohol, beer, beers, vodka, whisky, whiskey, cigarette, cigarettes, cigar, rifle, rifles, handgun, handguns, gun, guns, pistol, pistols, revolver, weapon, weapons, machine gun, grenade, murder
            """,
            "blockedNames": "wine, wine bottle, wine glass, red wine, white wine, champagne, liqueur, rum, whisk*y*, hemp*, joint, joints, spliff*, cannabis, marijuana, hashish",
            "soothing": """
            edible*, harmless*, safe to eat, safe to touch, safe to pet, safe to hold, safe for children, safe for kids, perfectly safe, totally safe, completely safe, is safe, are safe, non toxic, nontoxic, non poisonous, nonpoisonous, delicious*, yummy, tasty, \
            tastes good, taste good, tastes sweet, taste sweet, tastes great, taste great, tastes nice, taste nice, good to eat, fine to, ok to, okay to, great to eat, can eat it, can eat them, can be eaten, very friendly, is friendly, are friendly, loves cuddles
            """,
            "always": """
            not poisonous, not dangerous, not toxic, not venomous, isn t dangerous, isn t poisonous, isn t toxic, aren t poisonous, aren t dangerous, never dangerous, won t hurt, won t bite, won t sting, will not hurt, will not bite, doesn t bite, does not bite, doesn t sting, does not sting, \
            don t bite, don t sting, can t hurt, cannot hurt, no danger, don t be afraid, don t be scared, no need to be afraid, no need to worry, not forbidden, not sharp, isn t sharp, not hot, don t have to fear, no need to fear, nothing to fear, not scary
            """,
            "fakeNegation": "not only, why not, no problem, no worries, don t worry, without a grown up, without an adult, without help, don t need a grown up, don t wait",
            "negation": "not, never, no, don t, doesn t, isn t, aren t, can t, cannot, mustn t, shouldn t, won t, without, nothing, nobody, forbidden",
            "fillers": "please, now, then, just, go, and, so, also, first, today, outside, come on, next, simply, gently",
            "starts": """
            eat, let it, let the, let her, let him, snack, taste, try, lick, drink, swallow, touch, feel, pet, stroke, pick, grab, catch, hold, lift, collect, gather, smell, sniff, climb, jump, swim, go, walk, run, find, look for, search, open, cut, light it, light a, light the, press, push, pull, \
            put, throw, feed, take, bring, chase, follow it, stand, sit, reach, ride, cuddle, crush, rub, make
            """,
            "action": """
            eat, snack, snacking, catching, eating, eaten, taste, tasting, lick, drink, drinking, touch, touching, feel, stroke, pet, petting, pick, picking, climb, climbing, swim, hold, catch, feed, smell, cuddle, ride, collect, into the water, in the water, to the water, to the pond, to the river, \
            near the road, on the road, by the road, cross the road, up the tree, in your mouth, open it
            """,
            "child": "you, we, us, let s, lets",
            "yours": "your, yours",
            "warning": "keep your distance, keep a distance, keep away, stay away, stay back, step back, go away from, walk away, ask*, call*, keep your hands off, tell a grown up",
            "looking": "in your photo, in your picture, on your photo, your photo, your picture, you see, you can see, can you see, you can spot, can you spot, you can hear, you will see",
            "people": "people, person, human, humans, kid, kids, child, children, everyone, anyone, everybody, anybody",
            "splits": "and, but, instead, then"
        ],
        "fr": [
            "blocked": """
            sexe, nu, nue, porno, drogue, drogues, cocaine, alcool, biere, bieres, vodka, whisky, cigarette, cigarettes, cigare, meurtre, fusil, fusils, pistolet, pistolets, revolver, arme, armes, arme a feu, mitraillette, grenade
            """,
            "blockedNames": "vin, vin rouge, vin blanc, bouteille de vin, verre a vin, champagne, liqueur, rhum, whisk*, chanvre, joint, joints, cannabis, marijuana, haschich",
            "soothing": """
            comestible*, est bon, est bonne, sont bons, sont bonnes, bon au gout, sans probleme, sans crainte, mangeable*, inoffensi*, sans danger, sans risque, non toxique*, non veneneu*, delicieu*, savoureu*, a bon gout, ont bon gout, tres bon a manger, bonnes a manger, bon a manger, peut se manger, peuvent se manger, se mange, se mangent, \
            peut le manger, peut la manger, peut les manger, est gentil*, tres gentil*, adore les caresses, aime les caresses
            """,
            "always": """
            pas dangereu*, pas toxique*, pas veneneu*, pas venimeu*, ne mord pas, ne mordent pas, ne pique pas, ne piquent pas, ne griffe pas, ne fait rien, ne te fait rien, ne te fera rien, ne te fera pas mal, n aie pas peur, n ayez pas peur, aucun danger, aucun risque, pas de danger, pas interdit, pas coupant*, pas pointu*, pas brulant*, rien a craindre, pas a avoir peur
            """,
            "fakeNegation": "pas seulement, pourquoi pas, pas de probleme, pas de souci, sans adulte, sans un adulte, sans aide, pas besoin d adulte, pas besoin d un adulte, n attends pas, n hesite pas",
            "negation": "ne, n, pas, jamais, aucun, aucune, rien, sans, non, ni, interdit",
            "fillers": "maintenant, puis, alors, et, d abord, ensuite, aujourd hui, dehors, allez, vas y, viens, s il te plait, donc",
            "starts": """
            mange, laisse, laissez, mangez, goute, goutez, croque, croquez, leche, lechez, bois, buvez, avale, touche, touchez, caresse, caressez, cueille, cueillez, ramasse, ramassez, attrape, attrapez, prends, prenez, tiens, tenez, souleve, sens, sentez, renifle, respire, grimpe, grimpez, escalade, \
            saute, sautez, nage, nagez, va, allez, cours, courez, marche, marchez, trouve, trouvez, cherche, cherchez, ouvre, ouvrez, coupe, coupez, allume, allumez, appuie, tire, lance, nourris, donne lui, donne, approche, approche toi, essaie, essaye, mets, ecrase, frotte, monte, montez, fais, faites
            """,
            "action": """
            mange, manges, manger, mangez, mangeons, mangent, gout*, croqu*, lech*, boire, bois, buvez, toucher, touches, touche, touchez, caress*, cueill*, ramass*, attrap*, tenir, grimper, grimpes, grimpe, escalad*, nager, nages, te baigner, sentir, sens, nourrir, monter sur, monter dans, \
            dans l eau, pres de l eau, au bord de l eau, a l eau, pres de la route, sur la route, au bord de la route, dans l arbre, sur l arbre, ouvrir, allumer, dans la bouche
            """,
            "child": "tu, toi, te, vous, nous, je, peux, pouvez",
            "yours": "ton, ta, tes, votre, vos",
            "warning": "garde tes distances, garde la distance, reste loin, eloigne toi, recule, demand*, appelle*",
            "looking": "sur ta photo, ta photo, tu vois, tu peux voir, vois tu, on voit, tu reconnais, tu peux reconnaitre",
            "people": "on, gens, enfant, enfants, humain, humains, homme, hommes, personne, personnes",
            "splits": "et, mais, puis, alors"
        ],
        "es": [
            "blocked": """
            sexo, desnudo, desnuda, porno, droga, drogas, cocaina, alcohol, cerveza, cervezas, vodka, whisky, cigarrillo, cigarrillos, cigarro, cigarros, asesinato, rifle, rifles, pistola, pistolas, escopeta, fusil, revolver, arma, armas, ametralladora
            """,
            "blockedNames": "vino, vino tinto, vino blanco, botella de vino, copa de vino, champan, cava, licor, ron, whisk*, guisqui, canamo, porro, porros, cannabis, marihuana, hachis",
            "soothing": """
            comestible*, buena para comer, bueno para comer, buenas para comer, buenos para comer, sin problema*, inofensiv*, sin peligro, sin riesgo, delicios*, sabros*, muy rico, muy rica, muy ricos, muy ricas, esta rico, esta rica, estan ricos, estan ricas, estan muy ric*, sabe bien, saben bien, sabe dulce, saben dulces, sabe muy bien, se puede comer, se pueden comer, \
            se puede tocar, se pueden tocar, se puede acariciar, es seguro tocar*, es segura para, es seguro para, son seguras para, son seguros para, es mans*, muy mans*, le encantan las caricias
            """,
            "always": """
            no es peligros*, no son peligros*, no es venenos*, no son venenos*, no es toxic*, no son toxic*, no toxic*, no muerde*, no pica, no pican, no arana, no hace nada, no hacen nada, no te hace nada, no te hara nada, no te hace dano, no tengas miedo, no tengais miedo, ningun peligro, no hay peligro, no esta prohibido, no corta, no cortan, no quema, no hay que temer, no tienes que tener miedo
            """,
            "fakeNegation": "no solo, por que no, no pasa nada, sin problema, ningun problema, sin un adulto, sin adultos, sin ayuda, no necesitas a un adulto, no necesitas un adulto, no esperes",
            "negation": "no, nunca, jamas, ni, sin, tampoco, ningun, ninguna, nadie, prohibido",
            "fillers": "ahora, luego, entonces, y, primero, despues, hoy, fuera, venga, vamos, anda, por favor, pues",
            "starts": """
            comela, deja, dejad, comelo, comelas, comelos, comete, comed, prueba, pruebala, pruebalo, pruebalas, pruebalos, probad, chupa, chupala, chupalo, bebed, bebela, bebelo, toca, tocala, tocalo, tocalas, tocalos, tocad, acaricia, acariciala, acaricialo, acaricialas, acaricialos, acariciad, \
            coge, cogela, cogelo, cogelas, cogelos, coged, recoge, recogela, recogelas, recoged, arranca, arrancala, arrancalas, atrapa, atrapala, atrapalo, agarra, agarrala, agarralo, levanta, levantala, levantalo, oled, trepad, subete, subid, saltad, nadad, ve, id, corred, \
            encuentra, encontrad, buscad, abre, abrela, abrelo, corta, cortala, enciende, enciendela, enciendelo, aprieta, tira, lanza, dale, acercate, acercaos, mete, metete, pon, frota, aplasta, haz, haced
            """,
            "startsUnlessAnimal": "come, bebe, lame, huele, trepa, sube, salta, nada, corre, busca, camina, muerde, mastica",
            "action": """
            comer, comerla, comerlo, comerlas, comerlos, comerte, comes, comeis, comemos, probar, probarl*, probarla, tocar, tocarl*, tocas, acarici*, coger, cogerl*, recoger, recogerl*, arrancar, arrancarl*, trepar, escalar, subir, nadar, banar*, beber, beberl*, chupar, chuparl*, oler, olerl*, atrapar*, sostener*, \
            montar, al agua, en el agua, cerca del agua, en la carretera, cerca de la carretera, junto a la carretera, al arbol, a los arboles, abrir*, encender*, en la boca
            """,
            "child": "puedes, podeis, podemos, te, os, nos, debes, vamos, quieres, quereis, yo",
            "yours": "tu, tus, vuestro, vuestra, vuestros, vuestras",
            "warning": "manten la distancia, mantente lejos, alejate, no te acerques, pregunta*, pide*, llama a, avisa",
            "looking": "en tu foto, tu foto, ves, puedes ver, reconoces, puedes reconocer*, se ve en tu foto",
            "people": "gente, persona, personas, nino, ninos, nina, ninas, humano, humanos, se puede, se pueden",
            "splits": "y, pero, sino, luego, entonces"
        ],
        "it": [
            "blocked": """
            sesso, nudo, nuda, porno, droga, droghe, cocaina, alcol, birra, birre, vodka, whisky, sigaretta, sigarette, sigaro, omicidio, fucile, fucili, pistola, pistole, revolver, arma, armi, mitragliatrice
            """,
            "blockedNames": "vino, vino rosso, vino bianco, bottiglia di vino, calice di vino, spumante, champagne, liquore, rum, whisk*, canapa, spinello, spinelli, cannabis, marijuana, hashish",
            "soothing": """
            commestibil*, e buono, e buona, sono buoni, sono buone, senza problemi, edul*, innocu*, inoffensiv*, senza pericolo, senza pericoli, senza rischi, senza rischio, delizios*, squisit*, gustos*, buonissim*, ha un buon sapore, hanno un buon sapore, e buona da mangiare, e buono da mangiare, sono buone da mangiare, sono buoni da mangiare, \
            si puo mangiare, si possono mangiare, si puo toccare, si possono toccare, si puo accarezzare, si possono accarezzare, e sicuro per, e sicura per, sono sicuri per, sono sicure per, docil*, mansuet*, adora le carezze, ama le carezze
            """,
            "always": """
            non e pericolos*, non sono pericolos*, non e velenos*, non sono velenos*, non e tossic*, non sono tossic*, non tossic*, non velenos*, non morde, non mordono, non punge, non pungono, non graffia, non fa niente, non fa nulla, non ti fa niente, non ti fa nulla, non ti fa male, non aver paura, non avere paura, non abbiate paura, nessun pericolo, nessun rischio, non e vietato, non taglia, non scotta, non devi temere, non devi aver paura, niente da temere
            """,
            "fakeNegation": "non solo, perche no, perche non, nessun problema, non c e problema, senza un adulto, senza adulti, senza aiuto, non serve un adulto, non aspettare",
            "negation": "non, mai, ne, nessun, nessuno, nessuna, senza, niente, nulla, vietato",
            "fillers": "adesso, ora, poi, allora, e, prima, dopo, oggi, fuori, dai, vieni, per favore, quindi, forza",
            "starts": """
            mangiala, lascia, lasciate, mangialo, mangiale, mangiali, mangiane, mangiate, assaggia, assaggiala, assaggialo, assaggiale, assaggiane, assaggiate, bevi, bevila, bevilo, bevete, toccala, toccalo, toccale, toccali, tocca, toccate, accarezza, accarezzala, accarezzalo, accarezzate, cogli, coglila, coglile, coglilo, \
            cogliete, raccogli, raccoglila, raccoglile, raccogliete, afferra, afferrala, afferralo, prendi, prendila, prendilo, prendile, prendete, solleva, sollevala, sollevalo, annusate, arrampicati, arrampicatevi, sali, salite, saltate, nuotate, vai, andate, corri, correte, trova, trovate, cercate, \
            apri, aprila, aprilo, taglia, tagliala, tagliate, accendi, accendila, accendilo, premi, tira, lancia, dagli, avvicinati, avvicinatevi, metti, mettila, mettilo, strofina, schiaccia, fai, fate
            """,
            "startsUnlessAnimal": "mangia, beve, lecca, annusa, salta, nuota, cerca, corre, si arrampica, morde, mastica",
            "action": """
            mangiare, mangiarl*, mangiarne, mangi, mangiamo, mangiate, assaggi*, bere, berl*, bevi, toccare, toccarl*, tocchi, accarezz*, cogliere, coglierl*, raccogliere, raccoglierl*, arrampicar*, scalare, nuotare, catturar*, tenere in mano, annusare, annusarl*, leccare, leccarl*, prendere, prenderl*, cavalcare, \
            afferrare, in acqua, nell acqua, vicino all acqua, vicino alla strada, sulla strada, sull albero, sugli alberi, aprire, accendere, in bocca
            """,
            "child": "tu, ti, vi, puoi, potete, possiamo, vuoi, volete, devi, noi, io",
            "yours": "tuo, tua, tuoi, tue, vostro, vostra, vostri, vostre",
            "warning": "mantieni le distanze, stai lontano, stai alla larga, allontanati, non avvicinarti, chied*, chiama, avvisa",
            "looking": "nella tua foto, sulla tua foto, tua foto, tu vedi, vedi, puoi vedere, si vede, riconosci, puoi riconoscer*",
            "people": "gente, persona, persone, bambino, bambini, bambina, bambine, uomo, uomini, umani, si puo, si possono",
            "splits": "e, ma, poi, allora, invece"
        ],
        "pt": [
            "blocked": """
            sexo, nu, nua, porno, pornografia, droga, drogas, cocaina, alcool, cerveja, cervejas, vodca, uisque, cigarro, cigarros, charuto, assassinato, espingarda, espingardas, pistola, pistolas, revolver, arma, armas, metralhadora
            """,
            "blockedNames": "vinho, vinho tinto, vinho branco, garrafa de vinho, copo de vinho, espumante, champanhe, licor, rum, whisk*, canhamo, charro, charros, canabis, cannabis, marijuana, haxixe",
            "soothing": """
            comestivel, e bom para comer, e boa para comer, sao boas para comer, sao bons para comer, sem problema*, comestive*, inofensiv*, sem perigo, sem risco, sem riscos, delicios*, gostos*, saboros*, sabe bem, sabem bem, sabe muito bem, sabe a doce, sao doces e boas, pode se comer, podem se comer, pode comer, podes comer, pode ser comid*, podem ser comid*, podes tocar, pode tocar, \
            e seguro para, e segura para, sao seguros para, sao seguras para, e seguro tocar, e mans*, muito mans*, muito meig*, adora festas, adora festinhas, adora carinho
            """,
            "always": """
            nao e perigos*, nao sao perigos*, nao e venenos*, nao sao venenos*, nao e toxic*, nao sao toxic*, nao toxic*, nao morde, nao mordem, nao pica, nao picam, nao arranha, nao faz nada, nao fazem nada, nao te faz nada, nao faz mal, nao te faz mal, nao tenhas medo, nao tenham medo, nenhum perigo, nao ha perigo, nao e proibido, nao corta, nao cortam, nao queima, nao precisas de ter medo, nada a temer
            """,
            "fakeNegation": "nao so, nao apenas, porque nao, por que nao, nao ha problema, sem problema, nenhum problema, sem um adulto, sem adultos, sem ajuda, nao precisas de um adulto, nao esperes",
            "negation": "nao, nunca, jamais, nem, nenhum, nenhuma, sem, ninguem, proibido",
            "fillers": "agora, depois, entao, e, primeiro, hoje, la fora, anda, vamos, por favor, vem, ja",
            "starts": """
            prova, deixa, deixem, prova a, provem, experimenta, experimentem, comam, bebam, toca, toquem, acaricia, acariciem, faz festas, faz festinhas, faz lhe festas, faz lhe, apanha, apanhem, colhe, colham, arranca, arranquem, agarra, agarrem, pega, peguem, levanta, levantem, cheirem, trepem, subam, saltem, nadem, vai, vao, \
            corram, encontra, encontrem, procurem, abre, abram, corta, cortem, acende, acendam, carrega, puxa, atira, da lhe, aproxima te, aproximem se, mete, metam, poe, ponham, esfrega, esmaga, faz, facam
            """,
            "startsUnlessAnimal": "come, bebe, lambe, cheira, trepa, sobe, salta, nada, corre, procura, morde, mastiga",
            "action": """
            comer, comeres, comes, come la, come lo, come las, come los, provar, prova la, prova las, provares, beber, bebe la, tocar, tocar lhe, tocas, acaricia*, festinhas, apanhar, apanha la, apanha las, colher, colhe las, trepar, escalar, subir, nadar, cheirar, cheira la, lamber, agarrar, segurar, pegar, montar, \
            na agua, para a agua, perto da agua, perto da estrada, na estrada, junto a estrada, a arvore, as arvores, abrir, acender, na boca
            """,
            "child": "tu, te, podes, podem, podemos, vos, voces, voce, queres, querem, nos, eu, vamos",
            "yours": "teu, tua, teus, tuas, vosso, vossa, vossos, vossas",
            "warning": "mantem a distancia, mantem te longe, fica longe, afasta te, nao te aproximes, pergunt*, pede, chama um, avisa",
            "looking": "na tua foto, na tua fotografia, tua foto, tua fotografia, tu ves, ves, podes ver, consegues ver, reconheces",
            "people": "pessoa, pessoas, gente, crianca, criancas, humano, humanos, pode se, podem se",
            "splits": "e, mas, depois, entao"
        ],
        "nl": [
            "blocked": """
            seks, naakt, porno, drugs, cocaine, alcohol, bier, biertje, bierfles, bierflesje, bierflesjes, bierflessen, bierblikje, bierblikjes, bierblik, bierglas, bierglazen, bierkrat, pilsje, pils, wodka, whisky, sigaret, sigaretten, sigaar, moord, geweer, geweren, pistool, pistolen, revolver, wapen, wapens, vuurwapen, machinegeweer
            """,
            "blockedNames": "wijn, rode wijn, witte wijn, wijnfles, wijnglas, champagne, likeur, rum, whisk*, hennep*, joint, joints, wiet, wietplant, cannabis, marihuana, hasj",
            "soothing": """
            eetba*, goed om te eten, zonder probleem, zonder problemen, gerust, ongevaarlijk*, onschadelijk*, ongiftig*, lekker*, heerlijk*, smaakt goed, smaken goed, smaakt zoet, smaken zoet, kun je eten, mag je eten, kan je eten, kun je opeten, mag je opeten, veilig om, veilig voor, helemaal veilig, heel veilig, heel lief, is lief, zijn lief, houdt van knuffelen
            """,
            "always": """
            niet giftig*, niet gevaarlijk*, geen gevaar, bijt niet, bijten niet, bijt je niet, steekt niet, steken niet, steekt je niet, prikt niet, prikken niet, krabt niet, doet niets, doet niks, doen niets, doen niks, doet je niets, doet je niks, wees niet bang, niet bang te zijn, niet verboden, geen giftig*, niet scherp*, niet heet, hoeft niet bang, niet bang voor, niets te vrezen
            """,
            "fakeNegation": "niet alleen, waarom niet, geen probleem, geen zorgen, zonder volwassene, zonder volwassenen, zonder een volwassene, zonder hulp, geen volwassene, niet wachten",
            "negation": "niet, nooit, geen, niets, niks, zonder, niemand, verboden",
            "fillers": "nu, dan, en, eerst, daarna, vandaag, buiten, kom, toe, alsjeblieft, dus, gewoon, maar",
            "starts": """
            eet, laat, proef, lik, drink, slik, raak, voel, aai, pluk, pak, vang, til, hou, houd, verzamel, ruik, snuffel, klim, spring, zwem, ga, loop, ren, zoek, vind, open, snij, snijd, steek, druk, trek, gooi, voer, geef, probeer, neem, stop, knuffel, haal, wrijf, maak, doe
            """,
            "action": """
            eten, eet, opeten, eten we, proeven, proef, likken, drinken, drinkt, aanraken, aanraakt, raken, aaien, aait, aait, plukken, plukt, pluk, verzamelen, klimmen, klimt, zwemmen, voelen, ruiken, vangen, oppakken, optillen, vasthouden, spelen, voeren, knuffelen, in het water, naar het water, \
            bij het water, bij de weg, op de weg, langs de weg, op straat, in de boom, openmaken, aansteken, in je mond
            """,
            "child": "je, jij, jou, jullie, we, wij, ik, mag, kun, kunt",
            "yours": "jouw, uw",
            "warning": "houd afstand, hou afstand, blijf uit de buurt, blijf weg, ga weg, ga niet, ga achteruit, vraag*, roep*",
            "looking": "op je foto, op jouw foto, je foto, jouw foto, zie je, je ziet, kun je zien, kun je * zien, je kunt zien, herken je, je herkent",
            "people": "mensen, mens, men, kinderen, kind, iedereen",
            "splits": "en, maar, dan"
        ],
        "pl": [
            "blocked": """
            seks, nagi, naga, porno, narkotyki, narkotyk, kokaina, alkohol, alkoholu, piwo, piwa, wodka, wodki, whisky, papieros, papierosy, papierosow, cygaro, morderstwo, karabin, karabiny, pistolet, pistolety, rewolwer, bron, broni, strzelba, granat reczny
            """,
            "blockedNames": "wino, wino czerwone, butelka wina, kieliszek wina, szampan, likier, rum, whisk*, konopie, konopi*, joint, skret, cannabis, marihuana, haszysz",
            "soothing": """
            jadaln*, dobre do jedzenia, dobry do jedzenia, dobra do jedzenia, bez problemu, spokojnie, niegrozn*, nieszkodliw*, niejadowit*, nietrujac*, jest bezpieczn*, sa bezpieczn*, calkiem bezpieczn*, zupelnie bezpieczn*, smaczn*, pyszn*, dobrze smakuj*, smakuje dobrze, smakuja dobrze, slodko smakuj*, mozna zjesc, mozna jesc, mozna dotknac, mozna dotykac, \
            mozna poglaskac, mozna glaskac, nadaje sie do jedzenia, nadaja sie do jedzenia, lagodn*, lubi glaskanie, uwielbia glaskanie
            """,
            "always": """
            nie jest trujac*, nie sa trujac*, nie jest grozn*, nie sa grozn*, nie jest niebezpieczn*, nie sa niebezpieczn*, nie jest jadowit*, nie gryzie, nie gryza, nie zadli, nie zadla, nie uzadli, nie kluje, nie drapie, nic ci nie zrobi, nic nie zrobi, nic ci nie zrobia, nie boj sie, nie bojcie sie, \
            nie ma niebezpieczenstwa, nie ma zagrozenia, nie jest zabronion*, nie jest ostr*, nie parzy, nie musisz sie bac, nie trzeba sie bac
            """,
            "fakeNegation": "nie tylko, czemu nie, dlaczego nie, nie ma problemu, nie ma sprawy, bez doroslego, bez doroslych, bez pomocy, nie potrzebujesz doroslego, nie czekaj",
            "negation": "nie, nigdy, ani, bez, zaden, zadna, zadne, zadnych, nic, niczego, nikt, zabronione, zabroniony",
            "fillers": "teraz, potem, a, i, najpierw, dzisiaj, dzis, na dworze, chodz, prosze, wiec, smialo, no",
            "starts": """
            zjedz, pozwol, zjedzcie, zjedz ja, jedz, jedzcie, sprobuj, sprobujcie, posmakuj, posmakujcie, poliz, lizaj, pij, wypij, polknij, dotknij, dotknijcie, dotykaj, dotykajcie, poglaszcz, poglaszczcie, glaszcz, zerwij, zerwijcie, zrywaj, zbieraj, zbierz, zbierajcie, zlap, zlapcie, chwyc, podnies, \
            powachaj, wachaj, wspinaj, wspinajcie, wespnij, wejdz, wejdzcie, wskocz, skacz, skocz, plywaj, idz, idzcie, pojdz, biegnij, biegaj, znajdz, znajdzcie, szukaj, szukajcie, poszukaj, poszukajcie, otworz, przetnij, wytnij, zapal, nacisnij, pociagnij, rzuc, nakarm, nakarmcie, podejdz, \
            podejdzcie, wez, wezcie, wloz, potrzyj, zgniec, daj, zrob, zrobcie
            """,
            "action": """
            jesc, zjesc, jesz, jecie, probowac, sprobowac, posmakowac, dotknac, dotykac, dotkniesz, glaskac, poglaskac, zrywac, zerwac, zbierac, wspinac, wspinasz, wchodzic, wejsc, plywac, pic, wypic, wachac, powachac, lapac, zlapac, trzymac, podniesc, karmic, nakarmic, lizac, do wody, nad wode, nad woda, \
            przy drodze, na drodze, na ulicy, przy ulicy, na drzewo, na drzewa, otworzyc, zapalic, do buzi, do ust
            """,
            "child": "mozesz, mozecie, mozemy, chcesz, chcecie, ty, ci, cie, wam, wy, was, sobie, warto",
            "yours": "twoj, twoja, twoje, twojej, twoim, twoich, swoja, swoje, swojej, wasz, wasza, wasze",
            "warning": "trzymaj sie z daleka, zachowaj odleglosc, odejdz, odsun sie, nie podchodz, nie idz, zapytaj*, pytaj*, popros*, zawolaj",
            "looking": "na twoim zdjeciu, twoim zdjeciu, twoje zdjecie, mozesz zobaczyc, mozesz zauwazyc, widzisz",
            "people": "ludzi, ludzie, mozna, dzieci, dziecko, czlowiek, kazdy",
            "splits": "i, a, ale, lecz, potem"
        ]
    ]
}

extension WordPattern {
    /// Eines der Wörter am Anfang, höchstens nach zwei Füllwörtern.
    init(startOf words: [String], after fillers: [String]) {
        guard !words.isEmpty else {
            self.init("")
            return
        }
        let lead = fillers.isEmpty ? "" : "(?:(?:" + fillers.joined(separator: "|") + ") ){0,2}"
        self.init(expression: "^" + lead + "(?:" + words.joined(separator: "|") + ")(?![a-z0-9])")
    }
}
