import Foundation

/// Was die Notiz an der Kamera über Allergien, Unverträglichkeiten, Schwangerschaft und Ernährung sagt (acht Sprachen).
/// Zwei Quellen: diese Wortregeln am Gerät und die Meldung des KI-Dienstes (`note_check`). Der Dienst darf nur verschärfen, nie entwarnen: Was das
/// iPhone nicht selbst sicher versteht, gilt als „unklar“, auch wenn der Dienst „harmlos“ meldet. Dann wird gefragt, und die Notiz steht im Wortlaut auf der Bestellkarte.
enum Notiz {
    enum Lage: Equatable {
        /// Jedes Wort verstanden und nichts dabei, was eine Einschränkung sein kann („nur Vorspeisen“, „keine Allergien“).
        case harmlos
        case erkannt
        case unklar
    }

    struct Befund: Equatable {
        var lage: Lage = .harmlos
        var einschraenkungen: [Restriction] = []
        /// Bekannte Auslöser außerhalb der festen Liste, z. B. Kiwi.
        var andere: [Zutat] = []
        var schwanger = false
        /// Neben dem Erkannten steht etwas, das die Wortregeln nicht kennen („Nüsse und Kiwi“).
        var rest = false
    }

    // MARK: Wörter (klein, ohne Akzente)

    private static func menge(_ text: String) -> Set<String> { Set(text.split(whereSeparator: { $0 == " " || $0 == "\n" }).map(String.init)) }

    /// Allergie oder Unverträglichkeit, auch mitten im Wort („Nussallergie“).
    private static let allergie = [
        "allerg", "alerg", "alerj", "unvertrag", "intoler", "intoller", "nietoler", "uczul", "overgevoelig", "nadwrazliw", "anaphyla", "anafyla", "anafila", "epipen", "notfallset", "allergiepass",
        // „Reagiert auf Ei“, „bekommt Ausschlag von Nüssen“
        "reag", "react", "reakt", "reakc", "reacc", "reazion", "reacao", "reacoes", "ausschlag", "atemnot", "quaddel", "urtic", "orticari", "=rash", "=hives",
        "ronchas", "wysypk", "uitslag"
    ]
    /// „Verträgt keine Milch“: gilt auch neben „nicht“, außer jemand verträgt alles.
    private static let vertraegt = ["vertrag", "supporte", "tolera", "tollera", "verdraag", "verdrag", "toleruj", "znosi"]
    /// „Gluten makes me sick“, „il latte mi fa male“: zählt nur, wenn im selben Gedanken eine Zutat steht.
    private static let schadet = [
        "krank", " sick", " ill ", "malade", " ziek", "schwill", "schwell", "swell", "swollen", "gonfi", "hincha", "incha", "enfle", "gonfle", "opgezwollen", "opuch", "puchn", " kill", "bringt um", "umbring", "todlich", "deadly", "mortel", "mortal",
        " fa male", " fanno male", " fa stare male", "sienta mal", "sientan mal", "hace mal", "hacen mal", "hace dano", "fait mal", "font mal", "faz mal", "faz me mal", "fazem me mal", "fazem mal", "cai mal", "szkodz", "bauchschmerz", "bauchweh", "bauchkrampf", " upset", "stomach",
        "bringt mich um", "bringt ihn um", "bringt sie um", "lebensgefahr", "gefahrlich", "danger", "peligro", "pericol", "perigo", "gevaarlijk", "niebezpiecz", "durchfall", "diarr", "biegunk", "notaufnahme", "krankenhaus", "hospital", "hopital",
        "ospedal", "ziekenhuis", "szpital", "keine luft", "breath", "respir", "kribbel", "tingl", "jeuk", "comichao", "prurit", "picor", "gratte", "kratz", "swedz", " gift", "poison", "velen", "venen", "trucizn", " hurt", "krampf", "cramp", "calambre", " toten", " zabic", "throat closes", "throat swell", "notfallspritze", "epipen", "boutons", "digere mal", " pica ",
        "mal de ventre", "mal di pancia", "dolor de", "dor de", "buikpijn", "misselijk", "brzuch", "schlecht", " ubel", "nausea", "vomit", "erbrech", "erbrich", "juck", "itch", "duszn"
    ]
    /// Diese beschreiben auch jemanden, der gerade krank ist: Sie zählen nur im selben Gedanken wie die Zutat.
    private static let nurDaneben = ["krank", " sick", " ill ", "malade", " ziek", "krankenhaus", "hospital", "hopital", "ospedal", "ziekenhuis", "szpital"]
    /// „Finger weg von Erdnüssen“, „avoid eggs“: ein Verbot, auch ohne „kein“.
    private static let meiden = ["finger weg", "weglassen", "weg lassen", "vermeid", " meide", " avoid", "away from", "leave out", " evit", "eviter", "unika", "vermijd", "weglaten"]
    /// Feste Wunschwörter: „Lust auf Fisch“ heißt nur, dass man Fisch möchte. Zählt nur, wenn in der ganzen Notiz sonst nichts steht als `wunschRahmen`.
    private static let wunsch = [
        " lust auf ", " liebe ", " lieben ", " mag ", " mogen ", " mochte ", " mochten ", " craving ", " love ", " like ", " mood for ", " envie de ", " adore ", " aime ", " aimons ", " apetece ", " apetece me ", " encanta ", " gusta ", " quiero ",
        " voglia di ", " piace ", " vorrei ", " amo ", " adoro ", " gosto de ", " quero ", " zin in ", " hou van ", " ochote na ", " lubie ", " uwielbiam "
    ]
    private static let wunschRahmen = menge("""
    ich wir i we m am d j je nous me mi io yo eu ik wij heute abend today tonight ce soir aujourd hui hoy esta noche stasera oggi hoje vanavond vandaag dzis dzisiaj wieczorem bitte please essen eat to some something
    lust auf liebe lieben mag mogen mochte mochten craving love like in the mood for a an envie de adore aime aimons apetece encanta gusta quiero voglia di piace vorrei amo adoro gosto quero zin hou van mam ochote na lubie uwielbiam
    ai j le la les l du des el los las il lo gli o os as het een ho tengo den der die das
    """)
    private static let alles = menge("alles everything tout todo tutto tudo wszystko")
    private static let zoeliakie = ["zoliak", "zoeliak", "coeliac", "coeliak", "coeliaq", "celiac", "celiak", "celiach", "sprue"]
    private static let schwanger = ["schwanger", "pregnan", "enceinte", "grossesse", "embaraz", "incinta", "gravid", "zwanger", "ciaz", "ciezarn"]
    private static let vegetarisch = ["vegetari", "vegetar", "wegetaria", "fleischlos", "meatless", "vleesloos"]
    private static let vegan = ["vegan", "wegan", "vegetalien"]
    private static let ohneSchwein = ["halal", "kosher", "koscher", "kasher", "casher", "koszern"]

    private static let verneiner = menge("""
    nicht kein keine keinen keinem keiner keinerlei ohne nie niemals nein no not non none never without t nothing sans pas aucun aucune jamais sin ningun ninguna ninguno nunca
    senza nessun nessuna nessuno mai sem nenhum nenhuma nao geen niet zonder nooit nee bez nie zaden zadna zadne zadnej zadnych brak nic
    """)
    /// Dürfen zwischen „kein“ und „Allergie“ stehen, ohne den Sinn zu ändern.
    private static let zwischen = menge("""
    d de di a an e i of any the known food have has am is are bekannten bekannte lebensmittel habe hab hat haben bin ist sind einer einem tengo tiene tenemos soy es somos conocida conocidas
    ho ha abbiamo sono siamo ai as avons suis est tenho tem temos sou estou estoy mam ma mamy jestem jest heb heeft hebben ben bent zijn bekende znanych alimentaires alimentaire
    """)
    /// „Keine Allergien außer Nüsse“: Dann ist es doch eine.
    private static let ausnahme = menge("ausser bis except besides other apart sauf excepte excepto salvo tranne eccetto exceto behalve oprocz poza")
    /// Beginnen einen neuen Gedanken.
    private static let gegensatz = menge("aber sondern doch jedoch but however mais pero sino ma mas porem maar ale lecz")
    private static let gegen = menge("gegen against contre contro contra tegen przeciw")
    /// Das Allergiewort als Hauptwort: „no nut allergy“ verneint, „no nuts allergic“ nicht.
    private static let hauptwort = menge("allergy allergies intolerance intolerances")

    /// Wörter, die nichts über Verträglichkeit sagen. Bewusst knapp: Was fehlt, macht die Notiz nur „unklar“, nie falsch.
    private static let bekannt = menge("""
    ich wir du er sie es uns mir mich mein meine meiner meinem meinen unser unsere tochter sohn kind kinder kindern frau mann mama papa mutter vater oma opa bruder schwester freund freundin freunde
    partner partnerin baby jemand jemandem gast gaste habe hab haben hat hatte bin ist sind und oder auch nur heute abend mittag bitte gern gerne mochte mochten will wollen wurde lust auf zu zum zur
    der die das den dem ein eine einen einem einer mit fur von am im in an etwas was alles viel wenig mehr sehr nicht so ganz vorspeise vorspeisen hauptgericht hauptspeise hauptgerichte
    nachspeise nachtisch dessert teile teilen teilt leicht leichtes leichte klein kleine kleiner kleines gross grosse grosser hunger hungrig schnell zeit scharf scharfes warm warmes kalt kaltes
    essen esse isst gericht gerichte salat gemuse gunstig teuer euro unter hauptsache hochstens maximal bekannt bekannte bekannten lebensmittel schon zwei drei zweit dritt
    i we you he she it us me my our daughter son child kid kids children wife husband mom mum dad mother father grandma grandpa brother sister friend friends partner someone somebody guest
    have has had am is are and or also only just today tonight lunch dinner please like would want wants to the a an with for of on in some something everything much little more very so
    starter starters main mains course courses share sharing light small big large hungry quick time spicy hot cold eat eats eating dish dishes salad vegetables cheap under known food any don
    je nous tu il elle on moi mon ma mes notre nos fille fils enfant enfants femme mari maman papa mere pere frere soeur ami amie amis quelqu un une ai as avons a est suis sommes et ou aussi
    seulement juste aujourd hui ce soir midi s te vous plait voudrais voudrions veux envie le la les l d de des du avec pour en quelque chose tout beaucoup peu plus tres entree entrees plat plats
    principal principaux partage partager partageons leger legere petit petite grand grande faim rapide temps epice epicee pique chaud froid manger mange salade legumes connue connues alimentaire n ne
    yo nosotros el ella mi mis nuestra nuestro hija hijo hijos nino nina ninos mujer esposa marido esposo madre padre hermano hermana amigo amiga amigos alguien tengo tiene tenemos soy es estoy somos y o
    tambien solo hoy esta noche mediodia por favor quiero queremos quisiera ganas los las un una con para algo todo mucho poco mas muy entrante entrantes primero segundo comparto compartir compartimos ligero
    ligera pequeno pequena grande hambre rapido tiempo picante caliente frio comer como plato platos ensalada verduras conocida conocidas
    io noi lui lei mio mia miei nostra nostro figlia figlio figli bambino bambina bambini moglie marito mamma madre padre fratello sorella amico amica amici qualcuno ho ha abbiamo sono siamo e anche oggi
    stasera pranzo cena per favore vorrei vorremmo voglio voglia lo gli una con qualcosa tutto molto antipasto antipasti primo primi secondo secondi divido dividere dividiamo condivido condividere leggero
    leggera piccolo piccola fame veloce tempo piccante caldo freddo mangiare mangio piatto piatti insalata verdure solo soltanto di del della dei
    eu nos ele ela meu minha meus minhas nossa nosso filha filho filhos crianca criancas mulher marido mae pai irmao irma amigo amiga alguem tenho tem temos sou estou somos tambem so apenas hoje noite almoco
    jantar quero queremos queria vontade os as um uma com para algo tudo muito pouco mais entrada entradas prato pratos principais partilho partilhar dividir leve pequeno pequena fome rapido tempo
    quente frio comer salada legumes conhecida favor
    ik wij we jij hij zij ons mij me mijn onze zijn tweeen twee drieen drie maximaal dochter zoon kind kinderen vrouw man moeder vader broer zus vriend vriendin vrienden iemand heb heeft hebben ben bent is zijn en of ook alleen vandaag vanavond
    middag graag wil willen zin trek de het een met voor van iets alles veel weinig meer erg voorgerecht voorgerechten hoofdgerecht hoofdgerechten deel delen licht klein kleine groot grote honger snel tijd
    pittig heet warm koud eten eet gerecht gerechten salade groenten alstublieft bekende
    ja my on ona nas mi moja moj moje nasza nasz corka syn dziecko dzieci zona maz mama tata matka ojciec brat siostra przyjaciel przyjaciolka przyjaciele ktos mam ma mamy jestem jest i lub albo tez tylko dzis dzisiaj
    are too euros trop moins entre vamos cos lekkiego lichts geburtstag feiern feier hochzeitstag arbeit pause mittagspause stunde stunden minuten budget preis preiswert billig satt sattes lange spat zusammen beide person personen personne leute kollegen eltern grosseltern
    birthday celebrate celebrating anniversary work break hour hours minutes budget price cheap people persons together both colleagues parents max maximum half portion portions
    anniversaire feter travail pause heure heures minutes prix cher ensemble deux personnes collegues parents demi portions moins
    cumpleanos celebrar celebramos aniversario trabajo hora horas minutos precio barato juntos dos personas padres media racion menos
    compleanno festeggiare festeggiamo anniversario lavoro ora ore minuti prezzo economico insieme due persone colleghi genitori mezza porzione meno
    aniversario celebrar trabalho hora horas minutos preco barato juntos dois duas pessoas colegas pais meia dose menos
    verjaardag vieren werk uur minuten prijs goedkoop samen personen collega ouders halve portie minder
    urodziny swietujemy rocznica praca godzina minut cena tanio razem dwie dwa osoby osob rodzice pol porcji mniej
    wieczorem obiad kolacja prosze chce chcemy chcialbym chcialabym ochote ochota na z dla cos wszystko duzo malo wiecej bardzo przystawka przystawki danie dania glowne dziele dzielimy dzielic lekkie lekki
    maly mala male duzy duza duze glodny glodna szybko czas ostre ostry pikantne gorace zimne jesc jem salatka warzywa znanych od sie w
    """)

    /// Stehen neben einer erkannten Zutat oft da und ändern dann nichts; ohne erkannte Zutat bleibt die Notiz „unklar“.
    private static let rahmen = menge("""
    vertrage vertragt vertragen darf durfen kann konnen schwere schwerer starke leider wichtig achtung bei can cannot could must may tolerate severe serious strong careful important
    peut peux peuvent supporte supporter severe forte grave mettre au aux puede puedo pueden tomar fuerte grave al posso puo possono forte grave alle agli allo alla pode posso podem beber
    kan kunnen mag mogen tegen ernstige voor op moze moga silna silne wolno nietolerancje nietolerancja
    """)

    // MARK: Lesen

    /// Bestandteile, die einer Einschränkung der App entsprechen.
    private static let kennungen = ["gluten", "dairy", "tree_nuts", "peanuts", "fish", "seafood", "egg", "soy", "sesame", "celery", "mustard", "lupin", "sulphites", "pork"]

    /// Einschränkung zu einer Kennung aus `menu.ts` (auch „vegetarian“ und „vegan“); `nil` = kennt die App nicht.
    static func einschraenkung(_ kennung: String) -> Restriction? {
        switch kennung {
        case "vegetarian": return .vegetarian
        case "vegan": return .vegan
        case "pork": return .pork
        default: return Restriction.allCases.first { $0.isAllergy && $0.forbiddenContents.contains(kennung) }
        }
    }

    private static func treffer(_ worte: [String]) -> [Restriction] {
        var einzeln: [String] = []
        for (stelle, wort) in worte.enumerated() {
            // Spanisch „soy“ heißt „ich bin“, nicht Soja.
            let danach = stelle + 1 < worte.count ? worte[stelle + 1] : ""
            if wort == "soy", ["alerg", "celiac", "intolerante", "vegan", "vegetar"].contains(where: { danach.hasPrefix($0) }) { continue }
            // „Notenallergie“, „Eiallergie“: Die Zutat steht vor dem Allergiewort.
            if let stamm = allergie.compactMap({ wort.range(of: $0)?.lowerBound }).min(), stamm > wort.startIndex { einzeln.append(String(wort[..<stamm])) }
            einzeln.append(wort)
        }
        let text = [Allergenpruefung.roh(einzeln)]
        var liste: [Restriction] = []
        for kennung in kennungen where Allergenpruefung.trifft(kennung, in: text, nurOffen: true) {
            if let eine = einschraenkung(kennung), !liste.contains(eine) { liste.append(eine) }
        }
        return liste
    }

    private static func hat(_ wort: String, _ teile: [String]) -> Bool { teile.contains { $0.hasPrefix("=") ? wort == $0.dropFirst() : wort.contains($0) } }

    private static func istZutat(_ wort: String) -> Bool { !treffer([wort]).isEmpty || !Zutat.genannt([wort]).isEmpty }

    private static func istFrei(_ wort: String) -> Bool {
        wort == "free" || ["frei", "freie", "freies", "freien", "vrij", "vrije"].contains { wort.count > $0.count && wort.hasSuffix($0) } || ["bezglut", "bezlakt", "bezmlecz", "bezorzech"].contains { wort.hasPrefix($0) }
    }

    /// Gehört die Verneinung zu diesem Wort? „Keine Allergien“, „non ho allergie“, „Allergien habe ich keine“.
    private static func istVerneint(_ worte: [String], an stelle: Int) -> Bool {
        guard Set(worte).isDisjoint(with: ausnahme) else { return false }
        var index = stelle - 1
        while index >= 0 {
            let wort = worte[index]
            if verneiner.contains(wort) { return true }
            let zutatDavor = hauptwort.contains(worte[stelle]) && !wort.hasSuffix("s") && istZutat(wort)
            guard zwischen.contains(wort) || zutatDavor else { break }
            index -= 1
        }
        guard let letztes = worte.last, stelle < worte.count - 1, verneiner.contains(letztes) else { return false }
        return treffer(worte).isEmpty && Zutat.genannt(worte).isEmpty
    }

    /// Die Notiz in Gedanken zerlegt: an Satzzeichen und vor „aber“.
    private static func gedanken(_ notiz: String) -> [[String]] {
        var liste: [[String]] = []
        for satz in notiz.components(separatedBy: CharacterSet(charactersIn: ".,;!?()\n/")) {
            var teil: [String] = []
            for wort in Allergenpruefung.woerter(satz) {
                if gegensatz.contains(wort), !teil.isEmpty {
                    // „ma“ und „mas“ heißen je nach Sprache auch „hat“ und „meine“: Dann bleibt der Gedanke ganz.
                    if ["ma", "mas"].contains(wort), teil.count < 2 || verneiner.contains(teil.last ?? "") { teil.append(wort); continue }
                    liste.append(teil)
                    teil = []
                } else if !gegensatz.contains(wort) || ["ma", "mas"].contains(wort) {
                    teil.append(wort)
                }
            }
            if !teil.isEmpty { liste.append(teil) }
        }
        return liste
    }

    /// So viele Zeichen liest der Dienst (`MAX_CONTEXT_VALUE` im Vermittler); das iPhone liest alles.
    static let dienstLiest = 300

    /// „Heute Lust auf Fisch“: Wunschwort vor der Zutat und sonst nur Wörter aus der festen Liste. Ein fremdes Wort, und es wird gefragt.
    private static func istNurWunsch(_ teile: [[String]]) -> Bool {
        guard !teile.isEmpty else { return false }
        return teile.allSatisfy { worte in
            guard let zutat = worte.firstIndex(where: { istZutat($0) }), worte.allSatisfy({ istZutat($0) || wunschRahmen.contains($0) }) else { return false }
            let davor = " " + worte[..<zutat].joined(separator: " ") + " "
            return wunsch.contains { davor.contains($0) }
        }
    }

    static func befund(_ notiz: String) -> Befund {
        struct Teil {
            var worte: [String]
            var zutaten: [Restriction]
            var andere: [Zutat]
            var allergie = false
            var verneinteAllergie = false
            var verbot = false
        }
        var befund = Befund()
        func dazu(_ liste: [Restriction]) { for eine in liste where !befund.einschraenkungen.contains(eine) { befund.einschraenkungen.append(eine) } }

        var teile: [Teil] = []
        for worte in gedanken(notiz) {
            var teil = Teil(worte: worte, zutaten: treffer(worte), andere: Zutat.genannt(worte))
            for (stelle, wort) in worte.enumerated() {
                let verneint = istVerneint(worte, an: stelle)
                if hat(wort, allergie) || hat(wort, zoeliakie) {
                    if verneint { teil.verneinteAllergie = true } else {
                        teil.allergie = true
                        if hat(wort, zoeliakie) { dazu([.gluten]) }
                    }
                }
                if hat(wort, vertraegt), !hat(wort, allergie), Set(worte).isDisjoint(with: alles) || !Set(worte).isDisjoint(with: ausnahme) { teil.allergie = true }
                if hat(wort, schwanger), !verneint { befund.schwanger = true }
                if !verneint {
                    if hat(wort, vegan) { dazu([.vegan]) } else if hat(wort, vegetarisch) { dazu([.vegetarian]) }
                    if hat(wort, ohneSchwein) { dazu([.pork]); befund.rest = true }
                }
            }
            if !teil.zutaten.isEmpty || !teil.andere.isEmpty {
                let satz = " " + worte.joined(separator: " ") + " "
                if schadet.contains(where: { satz.contains($0) }) { teil.allergie = true }
            } else if teile.contains(where: { !$0.zutaten.isEmpty || !$0.andere.isEmpty }) {
                // „Ich mag Fisch, aber er bringt mich um“: Die Zutat stand im Gedanken davor.
                let satz = " " + worte.joined(separator: " ") + " "
                if schadet.contains(where: { satz.contains($0) && !nurDaneben.contains($0) }) { teil.allergie = true }
            }
            let ganzerSatz = " " + worte.joined(separator: " ") + " "
            teil.verbot = worte.contains { verneiner.contains($0) || istFrei($0) } || meiden.contains { ganzerSatz.contains($0) }
            teile.append(teil)
        }

        if istNurWunsch(teile.map(\.worte)), !teile.contains(where: { $0.allergie || $0.verbot }) { return befund }

        // Steht irgendwo eine Allergie, gelten alle genannten Zutaten; sonst nur die hinter „kein“, „ohne“ oder „gegen“.
        let mitAllergie = teile.contains { $0.allergie }
        var listeGehtWeiter = false, verneintDavor = false, offen = false
        for teil in teile {
            if teil.verneinteAllergie, !teil.allergie {
                verneintDavor = true
                listeGehtWeiter = false
                continue
            }
            let nurListe = teil.worte.allSatisfy { istZutat($0) || bekannt.contains($0) } && teil.worte.count <= 4
            let zaehlt = mitAllergie || teil.verbot || (listeGehtWeiter && nurListe) || (verneintDavor && !Set(teil.worte).isDisjoint(with: gegen))
            // „Ohne Zwiebeln“ kann ein Wunsch sein: Außerhalb der festen Liste zählt nur, was bei einer Allergie steht. Sonst bleibt es beim Wortlaut.
            if mitAllergie { for eine in teil.andere where !befund.andere.contains(eine) { befund.andere.append(eine) } } else if !teil.andere.isEmpty { offen = true }
            if zaehlt { dazu(teil.zutaten) } else if !teil.zutaten.isEmpty { offen = true }
            listeGehtWeiter = zaehlt && !teil.zutaten.isEmpty
        }

        let erkannt = !befund.einschraenkungen.isEmpty || !befund.andere.isEmpty
        let fremd = teile.flatMap(\.worte).contains { wort in
            !(bekannt.contains(wort) || verneiner.contains(wort) || zwischen.contains(wort) || gegen.contains(wort) || (erkannt && rahmen.contains(wort)) || istFrei(wort) || wort.allSatisfy(\.isNumber)
              || hat(wort, allergie + vertraegt + zoeliakie + schwanger + vegetarisch + vegan + ohneSchwein) || istZutat(wort))
        }
        let allergieOhneZutat = mitAllergie && !erkannt
        befund.rest = befund.rest || fremd || offen || allergieOhneZutat
        if erkannt || befund.schwanger { befund.lage = .erkannt } else { befund.lage = befund.rest ? .unklar : .harmlos }
        return befund
    }
}

/// Meldung des KI-Dienstes zur Notiz (`note_check` in `menu.ts`).
struct NoteCheck: Codable, Equatable {
    /// „no“ = nur ein Wunsch, „yes“ = Allergie, Unverträglichkeit, Schwangerschaft oder Ernährung, sonst „unsure“.
    var health: String
    /// Kennungen, dazu „pork“, „vegetarian“, „vegan“.
    var needs: [String]
    /// Was nicht in die Liste passt, in der Sprache der Person („Kiwi“).
    var other: [String]
    var pregnant: Bool

    init(health: String, needs: [String] = [], other: [String] = [], pregnant: Bool = false) {
        self.health = health
        self.needs = needs
        self.other = other
        self.pregnant = pregnant
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        health = try c.decodeIfPresent(String.self, forKey: .health) ?? "unsure"
        needs = try c.decodeIfPresent([String].self, forKey: .needs) ?? []
        other = try c.decodeIfPresent([String].self, forKey: .other) ?? []
        pregnant = try c.decodeIfPresent(Bool.self, forKey: .pregnant) ?? false
    }
}

extension DinerProfile {
    /// Die Angaben für einen Besuch: das Profil und alles, was die Notiz an der Kamera sagt. Die Notiz nimmt nie etwas weg.
    /// - Parameter damals: Allergien im Profil bei der Auswertung. Die Rückfrage dazu kam aus dem Profil, nicht aus der Notiz; `nil` = unbekannt.
    func fuer(_ analysis: MenuAnalysis, damals: [Restriction]? = nil) -> DinerProfile {
        var person = self
        func dazu(_ liste: [Restriction]) { for eine in liste where !person.restrictions.contains(eine) { person.restrictions.append(eine) } }

        let notiz = (analysis.userNote ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let befund = Notiz.befund(notiz)
        dazu(befund.einschraenkungen)
        func auch(_ eintraege: [String]) {
            for eintrag in eintraege where !person.otherAllergies.contains(where: { $0.lowercased() == eintrag.lowercased() || (Zutat.zu($0) != nil && Zutat.zu($0) == Zutat.zu(eintrag)) }) {
                person.otherAllergies.append(eintrag)
            }
        }
        auch(befund.andere.map { $0.name(AppLanguageChoice.current) })
        // Der Dienst liest nur den Anfang einer langen Notiz; die App sagt das.
        person.notizZuLang = notiz.utf16.count > Notiz.dienstLiest
        var unklar = false
        switch befund.lage {
        case .harmlos: break
        case .erkannt: unklar = befund.rest
        case .unklar: unklar = true
        }
        person.schwanger = person.schwanger || befund.schwanger
        if let meldung = analysis.noteCheck {
            let genannt = meldung.needs.compactMap(Notiz.einschraenkung)
            dazu(genannt)
            let andere = meldung.other.map { String($0.trimmingCharacters(in: .whitespacesAndNewlines).prefix(40)) }.filter { eintrag in
                guard !eintrag.isEmpty else { return false }
                // „Nüsse“ gehört zu den festen Einschränkungen, nicht zu den eigenen Einträgen.
                let fest = Notiz.befund("allergie " + eintrag).einschraenkungen
                dazu(fest)
                return fest.isEmpty
            }
            auch(Array(andere.prefix(5)))
            person.schwanger = person.schwanger || meldung.pregnant
            if meldung.health != "no", !notiz.isEmpty, befund.lage != .erkannt, genannt.isEmpty, meldung.other.isEmpty, !meldung.pregnant { unklar = true }
        }
        if unklar { person.notiz = notiz }

        // Die Rückfrage des KI-Dienstes wird nie verworfen: Was sie nennt und nicht aus dem Profil kommt, gilt für diesen Besuch.
        let frage = analysis.allergyQuestion.trimmingCharacters(in: .whitespacesAndNewlines)
        if !frage.isEmpty {
            let genannt = (analysis.allergyQuestionNames ?? []).compactMap(Notiz.einschraenkung)
            dazu(genannt.filter { !(damals ?? []).contains($0) })
            if genannt.isEmpty, (damals ?? []).isEmpty, person.allergies.isEmpty, person.otherAllergies.isEmpty { person.frageOffen = true }
        }
        return person
    }

    /// Was die Notiz nennt und noch nicht im Profil steht; `nil` = nichts zu übernehmen. Schwangerschaft bleibt beim Besuch.
    func neu(aus person: DinerProfile) -> DinerProfile? {
        let einschraenkungen = person.restrictions.filter { !restrictions.contains($0) }
        let andere = person.otherAllergies.filter { !otherAllergies.contains($0) }
        guard !einschraenkungen.isEmpty || !andere.isEmpty else { return nil }
        return DinerProfile(goal: goal, restrictions: einschraenkungen, otherAllergies: andere)
    }

    /// Nur auf Knopfdruck, nie still.
    func uebernommen(_ neu: DinerProfile) -> DinerProfile {
        var profil = self
        profil.restrictions += neu.restrictions.filter { !profil.restrictions.contains($0) }
        profil.otherAllergies += neu.otherAllergies.filter { !profil.otherAllergies.contains($0) }
        return profil
    }
}

extension MenuAnalysis {
    /// Die Notiz direkt vom iPhone (`ScanResult.userDescription`), in voller Länge. Was der Dienst zurückgibt, zählt nur, wenn sie fehlt.
    func mitNotiz(_ vomIPhone: String?) -> MenuAnalysis {
        guard let vomIPhone else { return self }
        var copy = self
        copy.userNote = vomIPhone
        return copy
    }

    /// Für den gespeicherten Besuch: was die Notiz ergeben hat. Der Wortlaut bleibt nur, wenn er auf der Bestellkarte steht.
    var fuerVerlauf: MenuAnalysis {
        var ohneFrage = self
        ohneFrage.allergyQuestion = ""
        let ausNotiz = DinerProfile(goal: .balanced, restrictions: []).fuer(ohneFrage)
        var copy = self
        copy.userNote = ausNotiz.notiz
        copy.noteCheck = ausNotiz.mustAsk
            ? NoteCheck(health: ausNotiz.notiz.isEmpty ? "yes" : "unsure", needs: ausNotiz.restrictions.map(\.kennung), other: ausNotiz.otherAllergies, pregnant: ausNotiz.schwanger)
            : NoteCheck(health: "no")
        return copy
    }

    /// Was die Karte selbst über dieses Gericht sagt: „vegan“ oder „vegetarisch“.
    func lautKarte(_ dish: TopDish) -> Restriction? {
        let eintrag = listEntry(for: dish)
        return Allergenpruefung.ernaehrung(name: dish.printedName, beschreibung: [dish.printedDescription, eintrag?.printedDescription ?? ""] + dish.watchOut,
                                           kuerzel: dish.codes + (eintrag?.codes ?? []), legende: legend)
    }

    /// Die Angaben für ein einzelnes Gericht: Steht „vegan“ auf der Karte, muss danach niemand fragen. Eine Allergie bleibt immer.
    func person(_ person: DinerProfile, fuer dish: TopDish) -> DinerProfile {
        var copy = person
        if let angabe = lautKarte(dish) {
            copy.restrictions.removeAll { $0.erfuellt(von: angabe) }
            copy.lautKarte = copy.restrictions.count < person.restrictions.count ? angabe : nil
        }
        // Nur angeboten („vegan erhältlich“): Die Frage bleibt, und man muss es so bestellen.
        if let angebot = angebot(dish), copy.diet?.erfuellt(von: angebot) == true { copy.moeglich = angebot }
        return copy
    }

    /// Bietet die Karte dieses Gericht „vegan“ oder „vegetarisch“ an, ohne dass es das von selbst ist?
    func angebot(_ dish: TopDish) -> Restriction? {
        Allergenpruefung.moeglich(namen: [dish.dish, dish.originalName], kuerzel: dish.codes + (listEntry(for: dish)?.codes ?? []), legende: legend)
    }

    func angebot(_ item: DishFit) -> Restriction? { Allergenpruefung.moeglich(namen: [item.name], kuerzel: item.codes, legende: legend) }

    /// Name in „Alle Gerichte“, mit dem Hinweis, wenn die Karte es so anbietet: „Kürbisrisotto, laut Karte vegan möglich, bestell es so“.
    func listenzeile(_ name: String, profile: DinerProfile) -> String {
        let item = dishFits.first { $0.name == name } ?? DishFit(name: name, fit: "ok")
        guard let angebot = angebot(item), profile.diet?.erfuellt(von: angebot) == true else { return name }
        return name + ", " + T("result.card.possible", angebot.short)
    }

    /// Eine Warnung über einer ganzen Liste: was bei allen offen ist, und die Ernährung, wenn die Karte sie bei manchen Gerichten nennt.
    func warnung(_ person: DinerProfile) -> String? {
        guard person.mustAsk else { return nil }
        let ernaehrung = person.zuFragen.filter { !$0.isAllergy }
        let genannt = top.contains { dish in
            let hier = self.person(person, fuer: dish)
            return hier.lautKarte != nil || hier.moeglich != nil
        } || dishFits.contains { fit in
            let angabe = Allergenpruefung.ernaehrung(name: fit.name, beschreibung: [fit.printedDescription], kuerzel: fit.codes, legende: legend)
            return [angabe, angebot(fit)].compactMap { $0 }.contains { wort in ernaehrung.contains { $0.erfuellt(von: wort) } }
        }
        guard genannt, !ernaehrung.isEmpty else { return T("result.unclear", person.allergyText) }
        var rest = person
        rest.restrictions.removeAll { !$0.isAllergy }
        let teil = T("result.diet.open", Restriction.list(ernaehrung))
        return rest.mustAsk ? T("result.unclear", rest.allergyText) + ". " + teil : teil
    }
}
