import Foundation

/// Umgekehrte Prüfung der freien Notiz: Ruhig bleibt nur, was die App Wort für Wort als alltäglich versteht. Jedes unbekannte Wort heißt
/// „nachfragen“ (`NoteCheck.fixedQuestions`), nie „harmlos“. Neue Wörter gehören nur hierher, wenn sie in keinem Satz ein Notfall sein können;
/// Verneinungen stehen deshalb nicht in den Listen, sie gelten nur direkt vor einem bekannten Zeichen („kein Durchfall“).
enum CalmNote {
    static func isUnderstood(_ note: String) -> Bool {
        // Bildzeichen kann die App nicht deuten.
        let plain = CharacterSet.alphanumerics.union(.whitespacesAndNewlines).union(.punctuationCharacters)
        guard note.unicodeScalars.allSatisfy(plain.contains) else { return false }
        let clauses = Fold.text(note).components(separatedBy: CharacterSet(charactersIn: ".,;:!?\n()")).map(Fold.words).filter { !$0.isEmpty }
        // Alle Wörter müssen zu einer einzigen Sprache passen, sonst träfen sich gleich geschriebene Wörter.
        return !clauses.isEmpty && vocabularies.contains { words in clauses.allSatisfy(words.covers) }
    }

    private struct Vocabulary {
        var exact: Set<String> = []
        var stems: [String] = []
        /// Fressen, trinken, atmen, Kot und Urin absetzen: nur ruhig, wenn im selben Teilsatz „gut“ oder „normal“ steht.
        var vital: Set<String> = []
        var good: Set<String> = []
        /// Bauch, Hals, Auge, Pfote: „größer“ kann hier eine Schwellung sein, außer es geht um eine Stelle oder einen Knubbel.
        var swelling: Set<String> = []
        var size: [String] = []
        var spots: [String] = []
        /// „verliert“ ist nur bei Fell alltäglich.
        var loses: Set<String> = []
        var coat: [String] = []
        var units: Set<String> = []
        var phrases: [[String]] = []

        init(_ text: String) {
            for line in text.split(separator: "\n") {
                let parts = line.split(separator: ":", maxSplits: 1).map { $0.trimmingCharacters(in: .whitespaces) }
                guard parts.count == 2 else { continue }
                let items = parts[1].split(separator: " ").map(String.init)
                switch parts[0] {
                case "words":
                    exact.formUnion(items.filter { !$0.hasSuffix("*") })
                    stems += items.filter { $0.hasSuffix("*") }.map { String($0.dropLast()) }
                case "vital": vital = Set(items)
                case "good": good = Set(items)
                case "swelling": swelling = Set(items)
                case "size": size = items
                case "spots": spots = items
                case "loses": loses = Set(items)
                case "coat": coat = items
                case "units": units = Set(items)
                default: phrases = parts[1].split(separator: ";").map { $0.split(separator: " ").map(String.init) }.sorted { $0.count > $1.count }
                }
            }
        }

        func covers(_ words: [String]) -> Bool {
            var i = 0
            while i < words.count {
                if let phrase = phrases.first(where: { words[i...].starts(with: $0) }) {
                    i += phrase.count
                } else if let end = NoteCheck.deniedSigns(words, from: i) {
                    i = end
                } else if Int(words[i]) != nil {
                    guard i + 1 < words.count, units.contains(words[i + 1]) else { return false }
                    i += 2
                } else if vital.contains(words[i]) {
                    guard words.contains(where: good.contains) else { return false }
                    i += 1
                } else if loses.contains(words[i]) {
                    guard words.contains(where: { word in coat.contains { word.hasPrefix($0) } }) else { return false }
                    i += 1
                } else if knows(words[i]) {
                    i += 1
                } else {
                    return false
                }
            }
            let grows = words.contains { word in size.contains { word.hasPrefix($0) } }
            let names = words.contains { word in spots.contains { word.hasPrefix($0) } }
            return !(grows && !names && words.contains(where: swelling.contains))
        }

        private func knows(_ word: String) -> Bool {
            exact.contains(word) || good.contains(word) || units.contains(word) || swelling.contains(word)
                || (size + spots + stems).contains { word.hasPrefix($0) }
        }
    }

    // Gefaltet: klein und ohne Akzente. „*“ = Wortanfang.
    private static let vocabularies: [Vocabulary] = [
        Vocabulary("""
        words: er sie es ihr ihm sein seine seinem seinen seiner mein meine der die das den dem des ein eine einen einem einer am an im in ins auf aufs ans zwischen unter hinter neben ueber und mit nach vom von seit dem \
        hat ist sich war wird ganz sind haben heute gestern morgen abend letzter letzte letzten vorletzter woche wochen tag tage tagen monat monate monaten jahr jahren manchmal oft ofter gern gerne immer ein wenig etwas bisschen leicht leichte leichten ziemlich \
        viel viele gerade schon noch auch sehr sonst alt alte alten alter neu neue links rechts linke linken linkes rechte rechten rechtes vorne hinten oben unten aussen innen beide beiden \
        hund hundin katze kater kaninchen hase vogel welpe kratz* juckt jucken juckreiz leckt lecken geleckt schleckt putzt schuttelt niest reibt rubbelt knabbert mausert haart traent trant tranen tranend tranendes gahnt \
        ohr ohren auge augen augenlid lid pfote pfoten pfotchen ballen zeh zehe zehen kralle krallen schwanz ruecken rucken nacken schulter seite flanke kinn nase fell haar haare haut zahn zahne maul mund bein beine hinterbein vorderbein ellbogen ellenbogen po achsel \
        schuppe schuppen schuppig* rot rote roten roter rotes gerotet* rotlich* rotung braun* schwarze kahl* trocken trockene trockenes trockener stumpf stumpfes verfilzt* verklebt* weich weiche weicher riecht mundgeruch zahnstein ohrenschmalz schmalz krumel \
        haarausfall lang vorderpfote vorderpfoten hinterpfote hinterpfoten pfotenballen dunn dunne dunner dunnes rander rand flecken kratzer spielen kitzelt wohl denke glaube vielleicht wieder ofters regelmassig nachts abends morgens tagsuber mittwoch montag dienstag donnerstag freitag samstag sonntag \
        gelblich gelbliche weisslich staub schmutz dreck sand gras garten baden gebadet geburstet bursten unterwolle fellwechsel fussel schuppt glanzt glanzlos filz haarlos kreisrund rund runde runden winzig* ringel ohrmilben gelb lange langen munter fit zecke entfernt geworden dunner sommer winter spaziergang spazieren schlafen kopf toben heizung
        vital: frisst trinkt isst atmet kottelt kotet pinkelt fressen trinken gefressen getrunken schlaft
        good: normal gut brav
        swelling: auge augen pfote pfoten bein ohr brust bauch bauchlein hals gesicht kopf kinn
        size: klein gross
        spots: stelle fleck pickel warze knubbel knotchen knoten punkt schuppe rotung narbe kruste beule
        loses: verliert
        coat: haar fell
        units: tag tage tagen woche wochen monat monate monaten jahr jahre jahren cm mm uhr
        phrases: schuttelt den kopf; schuttelt ofter den kopf; tut nicht weh; blutet nicht mehr; blutet nicht; sonst fit und munter; hinkt ein wenig; hinkt etwas; hinkt leicht; trinkt gern aus dem wasserhahn; liegt gern; im see gebadet; narbe von einer alten op; \
        wurmtablette vom tierarzt bekommen; mussen geschnitten werden; frisst gern gras; frisst gerne gras; karotten gefressen; karotte gefressen; mohren gefressen; gurke gefressen; salat gefressen; leckerli gefressen; sein futter gefressen; riecht aus dem maul; riecht etwas aus dem maul; schokobraunes fell; \
        beim anfassen; wie immer; zwei; drei; paar
        """),
        Vocabulary("""
        words: he she it his her its my the a an and on in at of with after since for from is has was are been some little bit slightly quite very lot often sometimes always today yesterday morning evening last week weeks month months monday tuesday wednesday thursday friday saturday sunday day days year \
        just also still left right front back both old new more than usual other otherwise dog cat rabbit bunny bird puppy kitten \
        scratching scratches scratch itchy itching itches licking licks lick shakes sneezes sneezing rubs rubbing smells smelly watery weepy \
        ear ears eye eyes eyelid paw paws toe toes claw claws nail nails tail shoulder side elbow elbows chin nose coat fur hair skin tooth teeth mouth leg legs armpit wax keeps keep still near around under between front hind foot feet edge ring round thin thinner patchy moulting molting bath garden grass brushing brushed summer winter noticed maybe think again nights daily tiny pinkish pink yellowish cheek hip ankle \
        dandruff flaky flakes red redness reddish brown bald dry dull matted greasy soft breath tartar long walks walk sleep happy playful fine tick removed
        vital: eats eating drinks drinking breathing breathes sleeping pees peeing pooping poops eat drink
        good: normal normally well fine good
        swelling: eye eyes paw paws leg ear chest belly tummy stomach throat neck face head
        size: small big large tiny
        spots: spot lump bump wart scab patch pimple scar mole redness
        loses: sheds shedding loses losing
        coat: hair fur more lot
        units: day days week weeks month months year years cm mm
        phrases: shaking his head; shaking her head; shakes his head; shakes her head; not painful; does not hurt; doesnt hurt; bad breath; chocolate lab; chocolate labrador; limps a little; limping a little; ate his food; ate her food; ate a carrot; ate a treat; one; two; three; few
        """),
        Vocabulary("""
        words: il elle se s la le l les un une des du de d au aux a son sa ses mon ma et est sur sous dans entre avec apres depuis hier aujourd hui matin soir semaine semaines mois jour jours an ans derniere dernier un peu souvent parfois toujours tres assez beaucoup \
        gauche droite droit avant arriere vieille vieux ancienne aussi encore chien chienne chat chatte lapin oiseau chiot chaton \
        gratte grattent demange leche lechent lecher gratter mue remarque nouveau nouvelle nouvelles pres autour fine fins clairseme rose jaunatre joue hanche cuisse ete hiver jardin bain brosse promenade regulierement encore secoue eternue frotte larmoie coule pleure sent oreille oreilles oeil yeux paupiere patte pattes coussinet coussinets doigt doigts griffe griffes queue dos epaule cote flanc menton nez pelage poil poils peau dent dents bouche coude \
        pellicules rouge rouges rougeur rougeurs brun marron terne seche sec secs mou molle molles longue longues tartre haleine mauvaise forme tique
        vital: mange boit respire urine dort
        good: bien normalement normal bon
        swelling: oeil yeux patte oreille poitrine ventre gorge cou visage tete
        size: petit grand gros
        spots: tache boule bouton verrue croute plaque cicatrice rougeur grosseur
        loses: perd
        coat: poil pelage
        units: jour jours semaine semaines mois an ans cm mm
        phrases: secoue la tete; ne fait pas mal; pas douloureux; pas douloureuse; deux; trois; quelques
        """),
        Vocabulary("""
        words: el la los las esta estan entre un una unos unas de del al a en y con por se le su sus mi es esta tiene ha lo que desde ayer hoy manana noche semana semanas mes meses dia dias ano anos pasada ultimo un poco algo mucho mucha muchos muchas veces siempre bastante muy \
        izquierdo izquierda derecho derecha delante detras vieja viejo tambien perro perra gato gata conejo pajaro cachorro \
        rasca rascan rascarse rascandose lamerse hace entre los nota notado nuevo nueva cerca alrededor fina fino rosa rosado amarillento muda verano invierno jardin bano cepillo paseo otra vez una delantera trasera cadera pica lame lamen sacude estornuda frota llora lagrimea huele oreja orejas oido ojo ojos parpado pata patas almohadilla dedo dedos una unas cola lomo espalda hombro costado barbilla nariz pelo pelaje piel diente dientes boca codo \
        caspa roja rojo rojas rojos rojez enrojecido enrojecida marron seca seco mate blando blanda largas larga sarro aliento mal calva calvas leganas garrapata contento
        vital: come bebe respira orina duerme
        good: bien normal normalmente
        swelling: ojo ojos pata oreja pecho barriga vientre cuello cara cabeza garganta
        size: pequen grande
        spots: mancha bulto grano verruga costra zona cicatriz rojez calva
        loses: pierde
        coat: pelo pelaje
        units: dia dias semana semanas mes meses ano anos cm mm
        phrases: sacude la cabeza; no le duele; no duele; mal aliento; dos; tres; unos
        """),
        Vocabulary("""
        words: il lo la i gli le l sono un una uno di del della dello dei delle d da dal al alla sul sulla sulle tra fra in nel nella e con per si suo sua suoi mio mia ha e che ieri oggi mattina sera settimana settimane mese mesi giorno giorni anno anni scorsa po poco molto molta spesso volte sempre abbastanza \
        sinistro sinistra destro destra davanti dietro vecchia vecchio anche cane cagna gatto gatta coniglio uccello cucciolo \
        gratta grattano grattarsi leccarsi nuovo nuova vicino intorno sottile rosa rosato giallastro muta estate inverno giardino bagno spazzola passeggiata ancora anteriore posteriore anca guancia prude lecca leccano scuote starnutisce strofina lacrima lacrimano puzza orecchio orecchie orecchi occhio occhi palpebra zampa zampe polpastrelli dito dita unghia unghie coda schiena dorso spalla fianco mento naso pelo mantello pelle dente denti bocca gomito \
        forfora rossa rosso rosse rossi rossore marrone secca secco opaco morbido morbida lunghe tartaro alito cattivo zecca allegro
        vital: mangia beve respira urina dorme
        good: bene normale normalmente
        swelling: occhio occhi zampa orecchio petto pancia addome collo gola muso testa faccia
        size: piccol grande grosso
        spots: macchia bozzo pallina brufolo verruca crosta chiazza cicatrice rossore puntin
        loses: perde perso
        coat: pelo mantello
        units: giorno giorni settimana settimane mese mesi anno anni cm mm
        phrases: scuote la testa; non fa male; alito cattivo; due; tre; qualche
        """),
        Vocabulary("""
        words: ele ela o a os as um uma uns umas de do da dos das no na nos nas ao em entre e com por se lhe seu sua seus suas meu minha esta tem que desde ontem hoje manha noite semana semanas mes meses dia dias ano anos passada pouco muito muita muitos vezes sempre bastante \
        esquerdo esquerda direito direita frente atras velha velho tambem cao cadela gato gata coelho passaro cachorro \
        coca cocam lamber novo nova perto volta fina fino rosa rosado amarelado muda verao inverno jardim banho escova passeio outra dianteira traseira anca lambe lambem sacode espirra esfrega lacrimeja lacrimejar chora cheira orelha orelhas ouvido olho olhos palpebra pata patas almofada dedo dedos unha unhas cauda rabo dorso costas ombro lado queixo nariz pelo pelos pele dente dentes boca cotovelo \
        caspa vermelha vermelho vermelhas vermelhidao castanho seca seco baco mole compridas tartaro halito mau carraca contente
        vital: come bebe respira urina dorme
        good: bem normal normalmente
        swelling: olho olhos pata orelha peito barriga ventre pescoco cara cabeca garganta
        size: pequen grande
        spots: mancha caroco borbulha verruga crosta zona cicatriz vermelhidao inchacinho
        loses: perde
        coat: pelo
        units: dia dias semana semanas mes meses ano anos cm mm
        phrases: sacode a cabeca; nao doi; mau halito; dois; duas; tres; alguns
        """),
        Vocabulary("""
        words: hij zij ze het de een zijn haar mijn aan op in om tussen onder achter naast en met na van uit sinds is heeft wordt gisteren vandaag ochtend avond week weken maand maanden dag dagen jaar vorige paar beetje wat licht lichte vaak soms altijd vrij veel \
        linker rechter links rechts voor oud oude ook nog hond teefje kat poes konijn vogel puppy kitten \
        krabt krabben nieuw nieuwe bij rond dun dunne roze gelig rui verhaart zomer winter tuin bad borstel wandeling weer voorpoot achterpoot heup wang waarschijnlijk jeukt jeuk likt likken schudt niest wrijft traant tranen ruikt stinkt oor oren oog ogen ooglid poot poten pootje teen tenen nagel nagels staart rug schouder zij flank kin neus vacht haar haren huid tand tanden bek elleboog \
        roos rood rode roodheid bruin kaal kale droog droge dof doffe zacht zachte lang lange tandsteen adem slechte teek verwijderd vrolijk
        vital: eet drinkt ademt plast poept slaapt
        good: goed normaal prima
        swelling: oog ogen poot oor borst buik nek keel gezicht kop
        size: klein groot grote
        spots: plek bult pukkel wrat korst vlek litteken knobbel
        loses: verliest
        coat: haar haren vacht
        units: dag dagen week weken maand maanden jaar cm mm
        phrases: schudt met zijn kop; schudt met haar kop; doet geen pijn; loopt normaal; twee; drie
        """),
        Vocabulary("""
        words: on ona jego jej moj moja i w we na za miedzy pod przy z ze po od sie ma jest wczoraj dzis dzisiaj rano wieczorem tydzien tygodnia tygodnie tygodni miesiac miesiaca miesiecy dzien dni rok roku troche lekko nieco czesto czasem czasami zawsze dosc \
        lewe lewy lewa lewej prawe prawy prawa prawej przod tyl stara stary tez pies suczka kot kotka krolik ptak szczeniak \
        drapie swedzi drapac lizac nowy nowa nowe obok wokol cienka cienki rozowa rozowy linieje lato zima ogrod kapiel szczotka spacer spacerze znowu przednia tylna biodro prawdopodobnie sucha suche suchej czerwone czerwonej lize wylizuje trzepie kicha ociera lzawi pachnie ucho ucha uszy uchu uszach oko oczy oka powieka powiece lapa lapy lape lapie poduszka palec palce palcami pazur pazury ogon ogonie grzbiet grzbiecie plecy plecach bark bok boku broda brodzie nos siersc siersci skora skore skory skorze zab zeby pysk pysku lokiec lokciu \
        lupiez czerwona czerwony czerwone zaczerwienienie zaczerwienion* brazow* sucha suchy matowa miekki miekka dlugie kamien nieswiezy oddech kleszcz wesoly
        vital: je pije oddycha sika spi
        good: normalnie dobrze
        swelling: oko oczy oka lapa lape ucho klatka brzuch brzuchu brzuszek szyja szyi gardlo glowa
        size: mal duz
        spots: plamka plama plamk guzek krosta brodawka strup miejsce blizna
        loses: gubi
        coat: siers
        units: dzien dni tydzien tygodnie tygodni miesiac miesiace miesiecy rok lata lat cm mm
        phrases: trzepie glowa; trzepie uszami; nie boli; dwa; trzy; kilka
        """)
    ]
}
