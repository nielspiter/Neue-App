import Foundation

/// Was die Notiz an der Kamera über Allergien, Unverträglichkeiten, Schwangerschaft und Ernährung sagt (acht Sprachen).
/// Zwei Quellen, die sich nur ergänzen: diese Wortregeln am Gerät und die Meldung des KI-Dienstes (`note_check`). Was keine von beiden
/// sicher versteht, gilt als „unklar“: Dann wird gefragt, und die Notiz steht im Wortlaut auf der Bestellkarte.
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
        var schwanger = false
        /// Neben dem Erkannten steht etwas, das die Wortregeln nicht kennen („Nüsse und Kiwi“).
        var rest = false
        /// Allergiewort oder Verbot, auch ohne erkannte Zutat: Dann reicht ein „harmlos“ des KI-Dienstes nicht.
        var verdacht = false
    }

    // MARK: Wörter (klein, ohne Akzente)

    private static func menge(_ text: String) -> Set<String> { Set(text.split(whereSeparator: { $0 == " " || $0 == "\n" }).map(String.init)) }

    /// Allergie oder Unverträglichkeit, auch mitten im Wort („Nussallergie“).
    private static let allergie = [
        "allerg", "alerg", "alerj", "unvertrag", "intoler", "intoller", "nietoler", "uczul", "overgevoelig", "nadwrazliw", "anaphyla", "anafyla", "anafila", "epipen"
    ]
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
    essen esse isst gericht gerichte salat gemuse gunstig teuer euro unter hauptsache bekannt bekannte bekannten lebensmittel schon zwei drei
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
    ik wij we jij hij zij ons mij me mijn onze dochter zoon kind kinderen vrouw man moeder vader broer zus vriend vriendin vrienden iemand heb heeft hebben ben bent is zijn en of ook alleen vandaag vanavond
    middag graag wil willen zin trek de het een met voor van iets alles veel weinig meer erg voorgerecht voorgerechten hoofdgerecht hoofdgerechten deel delen licht klein kleine groot grote honger snel tijd
    pittig heet warm koud eten eet gerecht gerechten salade groenten alstublieft bekende
    ja my on ona nas mi moja moj moje nasza nasz corka syn dziecko dzieci zona maz mama tata matka ojciec brat siostra przyjaciel przyjaciolka przyjaciele ktos mam ma mamy jestem jest i lub albo tez tylko dzis dzisiaj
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

    private static func hat(_ wort: String, _ teile: [String]) -> Bool { teile.contains { wort.contains($0) } }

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
            let zutatDavor = hauptwort.contains(worte[stelle]) && !wort.hasSuffix("s") && !treffer([wort]).isEmpty
            guard zwischen.contains(wort) || zutatDavor else { break }
            index -= 1
        }
        guard let letztes = worte.last, stelle < worte.count - 1, verneiner.contains(letztes) else { return false }
        return treffer(worte).isEmpty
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

    static func befund(_ notiz: String) -> Befund {
        struct Teil {
            var worte: [String]
            var zutaten: [Restriction]
            var allergie = false
            var verneinteAllergie = false
            var verbot = false
        }
        var befund = Befund()
        func dazu(_ liste: [Restriction]) { for eine in liste where !befund.einschraenkungen.contains(eine) { befund.einschraenkungen.append(eine) } }

        var teile: [Teil] = []
        for worte in gedanken(notiz) {
            var teil = Teil(worte: worte, zutaten: treffer(worte))
            for (stelle, wort) in worte.enumerated() {
                let verneint = istVerneint(worte, an: stelle)
                if hat(wort, allergie) || hat(wort, zoeliakie) {
                    if verneint { teil.verneinteAllergie = true } else {
                        teil.allergie = true
                        if hat(wort, zoeliakie) { dazu([.gluten]) }
                    }
                }
                if hat(wort, schwanger), !verneint { befund.schwanger = true }
                if !verneint {
                    if hat(wort, vegan) { dazu([.vegan]) } else if hat(wort, vegetarisch) { dazu([.vegetarian]) }
                    if hat(wort, ohneSchwein) { dazu([.pork]); befund.rest = true }
                }
            }
            teil.verbot = worte.contains { verneiner.contains($0) || istFrei($0) }
            teile.append(teil)
        }

        // Steht irgendwo eine Allergie, gelten alle genannten Zutaten; sonst nur die hinter „kein“, „ohne“ oder „gegen“.
        let mitAllergie = teile.contains { $0.allergie }
        var listeGehtWeiter = false, verneintDavor = false, offen = false
        for teil in teile {
            if teil.verneinteAllergie, !teil.allergie {
                verneintDavor = true
                listeGehtWeiter = false
                continue
            }
            let nurListe = teil.worte.allSatisfy { !treffer([$0]).isEmpty || bekannt.contains($0) } && teil.worte.count <= 4
            let zaehlt = mitAllergie || teil.verbot || (listeGehtWeiter && nurListe) || (verneintDavor && !Set(teil.worte).isDisjoint(with: gegen))
            if zaehlt { dazu(teil.zutaten) } else if !teil.zutaten.isEmpty { offen = true }
            listeGehtWeiter = zaehlt && !teil.zutaten.isEmpty
        }

        let erkannt = !befund.einschraenkungen.isEmpty
        let fremd = teile.flatMap(\.worte).contains { wort in
            !(bekannt.contains(wort) || verneiner.contains(wort) || zwischen.contains(wort) || gegen.contains(wort) || (erkannt && rahmen.contains(wort)) || istFrei(wort) || wort.allSatisfy(\.isNumber)
              || hat(wort, allergie + zoeliakie + schwanger + vegetarisch + vegan + ohneSchwein) || !treffer([wort]).isEmpty)
        }
        let allergieOhneZutat = mitAllergie && befund.einschraenkungen.isEmpty
        befund.rest = befund.rest || fremd || offen || allergieOhneZutat
        befund.verdacht = mitAllergie || (offen && verneintDavor) || (fremd && teile.contains { $0.verbot && !$0.verneinteAllergie })
        if !befund.einschraenkungen.isEmpty || befund.schwanger { befund.lage = .erkannt } else { befund.lage = befund.rest ? .unklar : .harmlos }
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
        var unklar = false
        switch befund.lage {
        case .harmlos: break
        case .erkannt: unklar = befund.rest
        case .unklar: unklar = befund.verdacht || analysis.noteCheck?.health != "no"
        }
        person.schwanger = person.schwanger || befund.schwanger
        if let meldung = analysis.noteCheck {
            let genannt = meldung.needs.compactMap(Notiz.einschraenkung)
            dazu(genannt)
            let andere = meldung.other.map { String($0.trimmingCharacters(in: .whitespacesAndNewlines).prefix(40)) }.filter { eintrag in
                guard !eintrag.isEmpty, !person.otherAllergies.contains(where: { $0.lowercased() == eintrag.lowercased() }) else { return false }
                // „Nüsse“ gehört zu den festen Einschränkungen, nicht zu den eigenen Einträgen.
                let fest = Notiz.befund("allergie " + eintrag).einschraenkungen
                dazu(fest)
                return fest.isEmpty
            }
            person.otherAllergies += andere.prefix(5)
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
