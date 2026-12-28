import Foundation

/// Womit eine Notiz als reiner Wunsch gilt („Heute Lust auf Fisch“). Umgekehrt gedacht: Nur was hier als ganzes Wort steht, ist verstanden,
/// und alle Wörter müssen aus derselben Sprache sein. Wortteile, Zusammensetzungen („Milchersatz“, „notenvrij“) und Bildzeichen fragen immer.
/// Schreibweise klein und ohne Akzente, wie `Allergenpruefung.woerter`. Nie Wörter aufnehmen, die etwas verneinen, abschwächen oder ersetzen.
enum Wunschwoerter {
    struct Sprache {
        /// Muss vor dem Essen stehen, mit Leerzeichen davor und danach.
        let wunsch: [String]
        let rahmen: Set<String>
        let essen: Set<String>
    }

    private static func menge(_ text: String) -> Set<String> { Set(text.split(whereSeparator: { $0 == " " || $0 == "\n" }).map(String.init)) }
    private static func eine(_ wunsch: String, _ rahmen: String, _ essen: String) -> Sprache {
        let formen = wunsch.components(separatedBy: ", ")
        return Sprache(wunsch: formen.map { " " + $0 + " " }, rahmen: menge(rahmen).union(menge(formen.joined(separator: " "))), essen: menge(essen))
    }

    /// In allen Sprachen dieselben Gerichte.
    private static let ueberall = " pizza pasta risotto sushi burger curry falafel hummus tofu ravioli lasagne lasagna gnocchi spaghetti tacos paella ramen steak tapas mozzarella parmesan feta "

    static let alle: [Sprache] = [
        eine("lust auf, liebe, lieben, mag, mogen, mochte, mochten", "ich wir heute abend mittag bitte essen gern gerne und etwas ein eine einen den die das der habe haben", ueberall + """
        fisch fische lachs thunfisch forelle garnele garnelen krabben muscheln meeresfruchte tintenfisch hummer kase milch joghurt sahne eis quark nuss nusse walnusse mandeln haselnusse erdnusse ei eier ruhrei omelett nudeln brot kuchen
        pfannkuchen schnitzel fleisch rindfleisch huhn hahnchen ente lamm schweinefleisch wurst schinken speck suppe salat gemuse kartoffeln pommes reis pilze tomaten obst schokolade maultaschen spatzle knodel sesam senf sellerie
        """),
        eine("craving, love, like, mood for", "i we m am d in the a an some to eat today tonight please and something for dinner lunch", ueberall + """
        fish salmon tuna trout prawn prawns shrimp shrimps mussels oysters seafood squid lobster crab cheese milk yogurt yoghurt cream nut nuts walnuts almonds hazelnuts peanuts egg eggs omelette noodles bread cake pancakes meat beef
        chicken duck lamb pork sausage ham bacon soup salad vegetables potatoes fries chips rice mushrooms tomatoes fruit chocolate burgers dumplings
        """),
        eine("envie de, envie d, adore, adorons, aime, aimons", "j je nous ai avons ce soir midi aujourd hui le la les l un une de des du d et manger", ueberall + """
        poisson poissons saumon thon truite crevette crevettes gambas moules huitres homard crabe fromage fromages lait yaourt creme glace noix noisettes amandes cacahuetes oeuf oeufs omelette pates nouilles pain gateau crepes viande
        boeuf poulet canard agneau porc saucisse jambon soupe salade legumes frites riz champignons tomates fruits chocolat fruits mer
        """),
        eine("apetece, apetecen, encanta, encantan, gusta, gustan, quiero, queremos, adoro", "me nos hoy esta noche el la los las un una y yo comer cenar por favor", ueberall + """
        pescado pescados salmon atun trucha gamba gambas camarones mejillones ostras marisco mariscos calamares pulpo langosta queso quesos leche yogur nata helado nuez nueces almendras avellanas cacahuetes huevo huevos tortilla
        fideos pan tarta carne ternera pollo pato cordero cerdo salchicha jamon sopa ensalada verduras patatas arroz setas champinones tomates fruta chocolate
        """),
        eine("voglia di, piace, piacciono, vorrei, vorremmo, amo, amiamo, adoro", "io noi mi ci ho abbiamo oggi stasera il lo la i gli le l un una e mangiare", ueberall + """
        pesce salmone tonno trota gamberi gamberetti cozze vongole ostriche calamari polpo aragosta formaggio formaggi latte yogurt panna gelato noce noci mandorle nocciole arachidi uovo uova frittata pane torta carne manzo pollo
        anatra agnello maiale salsiccia prosciutto pancetta zuppa insalata verdure patate patatine riso funghi pomodori frutti mare frutta cioccolato
        """),
        eine("apetece me, apetecem me, adoro, adoramos, quero, queremos, gosto de, gostamos de", "eu nos hoje esta noite o a os as um uma e comer jantar", ueberall + """
        peixe peixes salmao atum truta bacalhau camarao camaroes gambas mexilhoes ameijoas ostras marisco mariscos lulas polvo lagosta queijo queijos leite iogurte natas gelado noz nozes amendoas avelas amendoins ovo ovos omelete massa pao
        bolo carne vaca frango pato borrego porco salsicha presunto sopa salada legumes batatas arroz cogumelos tomates frutos mar fruta chocolate
        """),
        eine("zin in, hou van, houd van, houden van, wil", "ik wij we heb hebben vandaag vanavond graag een de het en eten iets", ueberall + """
        vis zalm tonijn forel garnaal garnalen mosselen oesters zeevruchten inktvis kreeft krab kaas melk yoghurt room ijs noten walnoten amandelen hazelnoten pinda pindas ei eieren omelet noedels brood taart pannenkoeken vlees
        rundvlees kip eend lam varkensvlees worst ham spek soep salade groenten aardappelen friet rijst champignons tomaten fruit chocolade
        """),
        eine("ochote na, lubie, lubimy, uwielbiam, uwielbiamy", "mam mamy ja my dzis dzisiaj wieczorem i zjesc jesc cos", ueberall + """
        ryba rybe ryby losos lososia tunczyk tunczyka pstrag pstraga krewetki krewetke malze malza ostrygi homara owoce morza kalmary ser sery mleko jogurt smietane lody orzechy orzech migdaly jajko jajka omlet makaron kluski chleb ciasto
        nalesniki pierogi mieso wolowine kurczaka kaczke jagniecine wieprzowine kielbase szynke boczek zupe zupa salatke warzywa ziemniaki frytki ryz grzyby pomidory owoce czekolade
        """)
    ]

    /// Zeichen, die in einem Wunsch stehen dürfen. „?“, Klammern, Ziffern und Bildzeichen gehören nicht dazu.
    private static let zeichen: Set<Unicode.Scalar> = [",", ".", "!", "'", "’"]
    /// In jeder anderen harmlosen Notiz sind auch diese erlaubt.
    private static let mehrZeichen: Set<Unicode.Scalar> = [";", ":", "?", "(", ")", "/", "-", "–", "&", "+", "\"", "„", "“", "”", "€", "%"]

    private static func istBuchstabe(_ zeichen: Unicode.Scalar) -> Bool {
        switch zeichen.properties.generalCategory {
        case .uppercaseLetter, .lowercaseLetter, .titlecaseLetter, .otherLetter: return true
        default: return false
        }
    }

    /// Steht nur Lesbares da? Ein Bildzeichen, ein Emoticon wie „:(“ oder durchgestrichene Buchstaben können das Gegenteil heißen.
    static func istNurText(_ notiz: String, alsWunsch: Bool = false) -> Bool {
        let gesichter = [":(", ":-(", ":/", ":-/", ";("]
        guard alsWunsch || !gesichter.contains(where: { notiz.contains($0) }) else { return false }
        // „Apetece-me“ schreibt sich mit Strich; jeder andere Strich („Käse-los“) fragt.
        let text = !alsWunsch ? notiz : notiz.replacingOccurrences(of: "apetece-me ", with: " ", options: .caseInsensitive).replacingOccurrences(of: "apetecem-me ", with: " ", options: .caseInsensitive)
        return text.precomposedStringWithCanonicalMapping.unicodeScalars.allSatisfy { eines in
            istBuchstabe(eines) || eines.properties.isWhitespace || zeichen.contains(eines)
                || (!alsWunsch && (mehrZeichen.contains(eines) || ("0"..."9").contains(eines)))
        }
    }

    /// Damit darf ein Wunsch außer mit dem Essen enden. „Lust auf Käse und“ ist nicht fertig gesagt.
    private static let schluss = menge("essen heute abend mittag bitte eat today tonight please dinner lunch soir midi hui manger hoy noche comer cenar favor oggi stasera mangiare hoje noite jantar vandaag vanavond eten dzis dzisiaj wieczorem zjesc jesc")
    private static let bindung: Set<String> = ["de", "di", "d", "du", "des", "del", "do", "da", "van", "von"]
    private static let feste: Set<String> = ["fruits mer", "frutti mare", "owoce morza", "frutos mar"]
    /// „Latte di riso“, „rice milk“: Zwei Lebensmittel, die zusammengehören, sind oft ein Ersatz. Mit „und“ dazwischen sind es zwei Wünsche.
    private static func hatZusammensetzung(_ worte: [String], _ sprache: Sprache) -> Bool {
        let rest = worte.filter { !bindung.contains($0) }
        return zip(rest, rest.dropFirst()).contains { sprache.essen.contains($0) && sprache.essen.contains($1) && !feste.contains($0 + " " + $1) }
    }

    /// Jedes Wort steht als ganzes Wort in der Liste einer einzigen Sprache, und in jedem Gedanken steht das Wunschwort vor dem Essen.
    static func istWunsch(_ gedanken: [[String]], notiz: String) -> Bool {
        guard !gedanken.isEmpty, istNurText(notiz, alsWunsch: true) else { return false }
        // Die Zerlegung in Gedanken lässt „aber“ und „but“ weg: „I'd love fish but…“ ist nicht fertig gesagt. Deshalb zählt hier jedes Wort der Notiz.
        let jedes = Allergenpruefung.woerter(notiz)
        return alle.contains { sprache in
            jedes.allSatisfy { sprache.essen.contains($0) || sprache.rahmen.contains($0) } && gedanken.allSatisfy { worte in
                guard !hatZusammensetzung(worte, sprache), let letztes = worte.last, sprache.essen.contains(letztes) || schluss.contains(letztes) else { return false }
                guard let essen = worte.firstIndex(where: { sprache.essen.contains($0) }), worte.allSatisfy({ sprache.essen.contains($0) || sprache.rahmen.contains($0) }) else { return false }
                let davor = " " + worte[..<essen].joined(separator: " ") + " "
                return sprache.wunsch.contains { davor.contains($0) }
            }
        }
    }

    static func istEssen(_ wort: String) -> Bool { alle.contains { $0.essen.contains(wort) } }

    // MARK: „Kein Problem mit Milch“

    /// Sagt, dass es geht. Das beruhigt nie, es verhindert nur, dass die Zutat aussortiert wird: Gefragt wird trotzdem.
    private static let geht = [
        "kein problem", "keine probleme", "macht mir nichts aus", "macht mir nichts", "machen mir nichts aus", "machen mir nichts", "bringt mich nicht um", "bringen mich nicht um", "macht mich nicht krank", "nicht scharf",
        "no problem", "no problems", "don t have a problem", "don t have any problems", "no issue", "no issues", "doesn t kill me", "don t kill me", "won t kill me", "does not kill me", "doesn t make me sick", "don t make me sick", "not spicy",
        "aucun probleme", "pas de probleme", "n ai pas de probleme", "ne me tue pas", "ne me rend pas malade", "pas epice", "qui ne pique pas", "ningun problema", "sin problema", "sin problemas", "no tengo problema", "no tengo problemas",
        "no me mata", "no me sienta mal", "que no pica", "que no pique", "no picante", "nessun problema", "senza problemi", "non ho problemi", "non mi uccide", "non mi fa male", "non piccante", "sem problema", "sem problemas", "nenhum problema",
        "nao tenho problemas", "nao me mata", "nao me faz mal", "nao picante", "geen probleem", "geen problemen", "zonder problemen", "maakt me niet ziek", "niet pittig", "zaden problem", "zadnego problemu", "bez problemu", "nie mam problemu",
        "nie mam problemow", "nie szkodzi mi", "mi nie szkodzi"
    ].map { " " + $0 + " " }
    private static let gut = menge("gut problemlos super bestens well fine bien bene bem goed prima dobrze")
    private static let vertrage = menge("vertrage vertragen vertragt tolerate tolerates supporte supportons tolero toleramos tollero tolleriamo verdraag verdragen toleruje tolerujemy znosze")
    private static let daneben = menge("""
    mit habe haben hab ich wir fur mich uns ist sind with i we have for me are is avec je nous ai pour moi con para mi por com para mim met heb voor mij z ze dla mnie sa jest the le la les l el los las il lo gli i o a os as de het milchprodukte
    eiern nussen fischen garnelen muscheln que
    """)
    private static let stoffe = menge("gluten glutine glutenu laktose lactose lactosa lattosio laktoza laktoze laktoza weizen wheat ble trigo grano tarwe pszenica soja soy soya sesam sesame sezam mlekiem ryba rybami jajkami orzechami serem nussen eiern milchprodukten")
    private static let essen = alle.reduce(into: stoffe) { $0.formUnion($1.essen) }
    private static let rahmen = alle.reduce(into: daneben) { $0.formUnion($1.rahmen) }

    /// „Kein Problem mit Milch“, „Nüsse vertrage ich gut“, „Fischallergie habe ich nicht“. Ein fremdes Wort daneben, und es gilt wie bisher als Allergie.
    static func sagtEsGeht(_ worte: [String]) -> Bool {
        func bekannt(_ liste: [String]) -> Bool { liste.contains { essen.contains($0) } && liste.allSatisfy { essen.contains($0) || rahmen.contains($0) } }
        let satz = " " + worte.joined(separator: " ") + " "
        for spruch in geht where satz.contains(spruch) {
            if bekannt(satz.replacingOccurrences(of: spruch, with: " ").split(separator: " ").map(String.init)) { return true }
        }
        if worte.contains(where: { vertrage.contains($0) }), worte.contains(where: { gut.contains($0) }), bekannt(worte.filter { !vertrage.contains($0) && !gut.contains($0) }) { return true }
        let haben = menge("habe hab haben ich wir"), nein = menge("nicht keine")
        guard let erstes = worte.first, erstes.hasSuffix("allergie"), essen.contains(String(erstes.dropLast(8))), let letztes = worte.last, nein.contains(letztes) else { return false }
        let mitte = worte.dropFirst().dropLast()
        return mitte.contains { $0.hasPrefix("hab") } && mitte.allSatisfy { haben.contains($0) }
    }
}
