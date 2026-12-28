import Foundation

/// Versteht die App die freie Notiz Wort für Wort als alltäglich? Nur dann bleibt das Ergebnis grün. Eine Frage stellt die App deshalb nicht, dafür sind
/// die vier Fragen (`Triage.firstQuestions`) und die Gefahrenwörter da. Bei einem unbekannten Wort ist das Ergebnis neutral und rät, bei Sorge heute anzurufen (seit Lauf 5). Neue Wörter gehören nur hierher, wenn sie in keinem Satz ein Notfall sein können;
/// Verneinungen stehen deshalb nicht in den Listen, sie gelten nur direkt vor einem bekannten Zeichen („kein Durchfall“).
enum CalmNote {
    static func isUnderstood(_ note: String) -> Bool {
        // Lauter bekannte Wörter, aber matt: „Kopf nach unten“, „está hecho polvo“ (völlig fertig).
        if ["nach unten", "hecho polvo", "schwanz unten", "rute unten", "kopf unten", "tail down", "head down"].contains(where: Fold.text(note).contains) { return false }
        // Bildzeichen kann die App nicht deuten.
        let plain = CharacterSet.alphanumerics.union(.whitespacesAndNewlines).union(.punctuationCharacters)
        guard note.unicodeScalars.allSatisfy(plain.contains) else { return false }
        let clauses = Fold.text(note).components(separatedBy: CharacterSet(charactersIn: ".,;:!?\n()")).map(Fold.words).filter { !$0.isEmpty }
        // Alle Wörter müssen zu einer einzigen Sprache passen, sonst träfen sich gleich geschriebene Wörter.
        return !clauses.isEmpty && vocabularies.contains { words in clauses.allSatisfy(words.covers) && (clauses.contains(where: words.hasTopic) || clauses.allSatisfy(words.isAbout)) }
    }

    /// „Zecke entfernt und liegt nur noch“: Liegen und Sitzen ist auch neben einem alltäglichen Thema nur mit „gern“ ruhig (oder als fester Ausdruck).
    private static let posture: Set<String> = [
        "liegt", "liegen", "sitzt", "sitzen", "steht", "korb", "korbchen", "basket", "lies", "lying", "laying", "lays", "sits", "sitting", "stands", "couche", "couchee", "allonge", "allongee", "assis", "assise",
        "panier", "tumbado", "tumbada", "sentado", "sentada", "cesta", "sdraiato", "sdraiata", "seduto", "seduta", "cuccia", "deitado", "deitada", "cesto", "ligt", "zit", "staat", "mand",
        "lezy", "siedzi", "stoi", "koszyku", "poslaniu", "legowisku"
    ]
    /// Weich ist bei Fell und Knubbel alltäglich, nicht bei Bein oder Bauch.
    private static let soft: Set<String> = ["weich", "weiche", "weicher", "weiches", "soft", "mou", "molle", "blando", "blanda", "morbido", "morbida", "mole", "zacht", "zachte", "miekki", "miekka", "miekkie"]
    /// „viel dünner geworden“, „Pfote hängt“: Dünn und hängend ist nur bei Fell oder einer Stelle alltäglich.
    private static let thin: Set<String> = [
        "dunn", "dunne", "dunner", "dunnes", "schlank", "hangt", "thin", "thinner", "skinny", "slim", "maigre", "mince", "delgado", "delgada", "delgados", "delgadas", "flaco", "flaca",
        "magro", "magra", "mager", "dun", "slank", "cienki", "cienka", "cienkie", "chudy", "chuda", "szczuply", "szczupla"
    ]
    /// „wird immer größer“ ohne Knubbel oder Stelle bleibt offen.
    private static let bigger: Set<String> = [
        "grosser", "bigger", "larger", "growing", "grew", "grandi", "grandit", "crece", "crecio", "crecido", "cresce", "cresciuto", "cresciuta", "cresceu", "maior", "groter", "groeit", "gegroeid", "wiekszy", "wieksza",
        "wieksze", "rosnie", "urosl", "uroslo", "urosla"
    ]
    /// Zwei einzeln alltägliche Wörter, die im selben Teilsatz ein Zeichen sind: Sabbern, Verkriechen, Kreislaufen, dickes Ohr, stark rotes Auge, laufende Nase. Wortanfänge; mit „gern“ bleibt es ruhig.
    private static let pairs: [(first: [String], second: [String])] = [
        (["maul", "mund", "schnauze", "mouth", "muzzle", "gueule", "bouche", "boca", "bocca", "bek", "mond", "pysk"], ["nass", "wet", "mouill", "mojad", "bagnat", "molhad", "nat", "mokr"]),
        (["unter", "under", "sous", "debajo", "bajo", "sotto", "debaixo", "onder", "pod"], ["bett", "bed", "sofa", "couch", "lit", "canape", "cama", "letto", "divano", "bank", "lozk", "kanap"]),
        (["lauft", "walk", "run", "tourn", "marche", "camina", "corre", "cammina", "gira", "anda", "loopt", "chodzi", "biega"], ["kreis", "circle", "rond", "circul", "circol", "tondo", "cercl", "kolk"]),
        (["ohr", "ear", "oreille", "oreja", "orecchi", "orelha", "oor", "oren", "uch", "usz"], ["dick", "thick", "epais", "gorda", "grues", "gross", "grub"]),
        (["auge", "eye", "oeil", "yeux", "ojo", "occhi", "olho", "oog", "ogen", "oko", "oczy"], ["ganz", "sehr", "stark", "extrem", "total", "very", "really", "tres", "muy", "molto", "muito", "erg", "heel", "bardzo"]),
        (["nase", "nose", "nez", "nariz", "naso", "neus", "nos"], ["lauft", "running", "runny", "coule", "cola", "corre", "loopt", "cieknie"])
    ]
    /// „tombe“, „cae“, „fällt“: Ruhig nur, wenn Fell, Kralle, Zahn, Feder, Kruste oder Zecke selbst ausfällt (`isShedding`). Sonst kann das Tier fallen.
    /// Ohne Akzente sieht „il est tombé“ (gestürzt) genauso aus wie „son poil tombe“.
    private static let falls: Set<String> = [
        "fallt", "fallen", "falls", "falling", "fall", "tombe", "tombent", "cae", "caen", "cade", "cadono", "cai", "caem", "valt", "vallen", "wypada", "wypadaja"
    ]
    /// Was ausfallen darf, als Wortanfänge.
    private static let shed = [
        "haar", "haren", "fell", "krall", "zahn", "milchz", "zeck", "krust", "schupp", "feder", "wimper", "schnurrhaar", "winterfell", "unterwoll", "warze",
        "hair", "fur", "coat", "claw", "nail", "tooth", "teeth", "tick", "scab", "crust", "feather", "whisker", "poil", "pelage", "griffe", "ongle", "dents", "tique", "croute", "plume", "moustache",
        "pelo", "pelaje", "diente", "garrapata", "costra", "pluma", "bigote", "peli", "mantello", "unghi", "artigl", "dente", "denti", "zecc", "crost", "piume", "baffi",
        "unha", "carraca", "bigode", "vacht", "nagel", "tand", "teek", "teken", "korst", "veren", "snorha",
        "siers", "wlos", "pazur", "zab", "zeby", "kleszcz", "strup", "pior", "wasy"
    ]
    /// „in Büscheln“: So fällt nur Fell aus.
    private static let tufts = ["buschel", "clump", "touffe", "mechon", "ciuff", "tufo", "pluk", "kepk"]
    /// Ohne diese Wörter ist auf Deutsch, Englisch und Niederländisch nicht gesagt, dass etwas ausfällt.
    private static let outward: Set<String> = ["aus", "ab", "raus", "heraus", "out", "off", "uit", "af"]
    /// Hinter diesen Wörtern ist Zecke, Kralle oder Fell nicht das, was fällt: „seit der Zecke“, „beim Krallen schneiden“, „sur ses dents“.
    private static let relations: Set<String> = [
        "seit", "nach", "am", "an", "im", "in", "auf", "on", "at", "for", "since", "from", "depuis", "sur", "au", "aux", "dans", "a", "desde", "en", "sobre", "da", "dal", "dalla", "dai", "su", "sul", "sulla", "na", "no", "nas", "nos", "aos",
        "ha", "do", "da", "op", "aan", "bij", "sinds", "od", "z", "ze", "przy"
    ]
    private static let articles: Set<String> = [
        "der", "die", "das", "dem", "den", "ein", "eine", "einer", "einem", "sein", "seine", "seiner", "seinem", "ihr", "ihre", "ihrer", "ihrem", "unser", "unsere", "the", "his", "her", "its", "some",
        "le", "la", "les", "l", "son", "sa", "ses", "des", "du", "de", "el", "los", "las", "su", "sus", "un", "una", "une", "il", "lo", "i", "gli", "del", "dei", "suo", "sua", "o", "os", "as", "um", "uma", "seu", "seus",
        "het", "een", "zijn", "haar", "jego", "jej"
    ]
    /// Was sonst noch im Satzstück stehen darf: wem, wie viel, wie oft, wann. Alles andere („er“, „um“, „hin“, „wenn“, „se cae“) kann ein Sturz sein.
    private static let shedFillers: Set<String> = [
        "ihm", "ihr", "gli", "lui", "lhe", "mu", "jej", "viel", "viele", "sehr", "etwas", "ein", "wenig", "paar", "oft", "gerade", "immer", "wieder", "noch", "stark", "ganz", "is", "are", "a", "lot", "much", "more", "some", "often", "still",
        "beaucoup", "peu", "souvent", "plus", "mucho", "mucha", "muchos", "poco", "molto", "molti", "spesso", "tanto", "muito", "muitos", "pouco", "veel", "vaak", "erg", "steeds", "duzo", "troche", "czesto", "bardzo",
        "lait", "leche", "latte", "leite", "baby", "milk", "mleczne", "mleczny"
    ]
    private static let shedTimes = [
        "heute", "gester", "tag", "woche", "monat", "winter", "sommer", "fruhling", "herbst", "today", "yester", "day", "week", "month", "summer", "spring", "autumn", "aujourd", "hier", "jour", "semaine", "mois", "hiver", "ete", "printemps",
        "hoy", "ayer", "dias", "semana", "mes", "invierno", "verano", "oggi", "ieri", "giorn", "settiman", "mesi", "estate", "inverno", "hoje", "ontem", "verao", "vandaag", "gister", "dagen", "weken", "maand", "zomer", "dzis", "wczoraj", "dni", "tygod",
        "miesiac", "zima", "lato", "zwei", "drei", "two", "three", "deux", "trois", "dos", "tres", "due", "tre", "dois", "twee", "drie", "dwa", "dwoch", "trzy", "trzech"
    ]
    private static let shedPlaces = [
        "ruck", "bauch", "ohr", "pfote", "schwanz", "bein", "back", "belly", "ear", "paw", "tail", "leg", "dos", "ventre", "oreille", "patte", "queue", "lomo", "barriga", "oreja", "pata", "cola", "schiena", "pancia", "orecchi", "zamp", "coda",
        "costas", "orelha", "cauda", "rug", "buik", "oor", "poot", "poten", "staart", "grzbie", "brzuch", "uch", "uszach", "lap", "ogon"
    ]

    /// Ist Fell, Kralle, Zahn oder Zecke selbst das, was fällt? `piece` ist das Satzstück um das Fallen herum.
    private static func isShedding(_ piece: [String], verb: Int) -> Bool {
        func starts(_ word: String, _ list: [String]) -> Bool { list.contains { word.hasPrefix($0) } }
        let isGermanic = ["fallt", "fallen", "falls", "falling", "fall", "valt", "vallen"].contains(piece[verb])
        if isGermanic, !piece.contains(where: outward.contains) { return false }
        // „se le cae el pelo“, nie „se cae“.
        if let own = piece.firstIndex(of: "se"), own + 1 >= piece.count || !["le", "les"].contains(piece[own + 1]) { return false }
        var hasSubject = false
        for (i, word) in piece.enumerated() where i != verb {
            var before = i - 1
            while before >= 0, before != verb, articles.contains(piece[before]) || shedFillers.contains(piece[before]) { before -= 1 }
            let isGoverned = before >= 0 && before != verb && relations.contains(piece[before])
            // Niederländisch „haar“ heißt auch „ihr“, darum nur direkt vor dem Fallen.
            if word == "haar", piece[verb].hasPrefix("va"), i + 1 != verb { continue }
            if starts(word, tufts) { hasSubject = true; continue }
            if starts(word, shed) {
                if isGoverned { return false }
                // „tique tombe“ ohne Artikel kann heißen: Zecke gehabt, das Tier fällt.
                if starts(word, ["zeck", "tick", "tique", "garrapata", "zecc", "carraca", "teek", "kleszcz"]), i == 0 || !articles.contains(piece[i - 1]) { return false }
                hasSubject = true
                continue
            }
            let isPlace = starts(word, shedPlaces) && isGoverned
            guard isPlace || Int(word) != nil || word == "se" || articles.contains(word) || shedFillers.contains(word) || relations.contains(word) || outward.contains(word) || starts(word, shedTimes) else { return false }
        }
        return hasSubject
    }

    private static let joins: Set<String> = ["und", "aber", "and", "but", "et", "mais", "y", "pero", "e", "ma", "mas", "en", "maar", "i", "ale"]
    private static let only: Set<String> = ["nur", "only", "just", "seulement", "solo", "so", "alleen", "tylko", "viel", "lot", "beaucoup", "mucho", "molto", "muito", "veel", "duzo"]
    private static let likes: Set<String> = [
        "gern", "gerne", "lieber", "likes", "loves", "aime", "adore", "gusta", "encanta", "piace", "ama", "gosta", "adora", "graag", "lubi", "uwielbia"
    ]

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
        /// „gelb“ ist nur bei Zähnen alltäglich; an Augen, Ohren oder Haut kann es Gelbsucht sein.
        var tint: [String] = []
        var teeth: [String] = []
        /// Weiß, grau, blau: im Fell alltäglich, an Auge oder Zahnfleisch nicht.
        var pale: Set<String> = []
        var gums: [String] = []
        /// Worum es geht: Ohne ein alltägliches Thema bleibt auch ein Satz aus lauter bekannten Wörtern offen („kann nur noch liegen“).
        var topic: [String] = []
        /// Anlässe ohne Beschwerde (Routine, Züchter, Bürste, Mauser, Häutung). Sie machen einen Satz aus bekannten Wörtern alltäglich, aber nicht
        /// „liegt nur“ im selben Teilsatz. Bis drei Buchstaben zählt das ganze Wort.
        var theme: [String] = []
        /// Liegen, sitzen, sich verkriechen: nur ruhig, wenn das Thema im selben Teilsatz steht.
        var still: Set<String> = []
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
                case "swelling": swelling.formUnion(items)
                case "size": size += items
                case "spots": spots = items
                case "loses": loses.formUnion(items)
                case "coat": coat += items
                case "tint": tint = items
                case "teeth": teeth = items
                case "pale": pale = Set(items)
                case "gums": gums = items
                case "topic": topic += items
                case "theme": theme += items
                case "still": still.formUnion(items)
                case "units": units.formUnion(items)
                default: phrases += parts[1].split(separator: ";").map { $0.split(separator: " ").map(String.init) }
                }
            }
            phrases.sort { $0.count > $1.count }
        }

        /// Auch ein verneintes Zeichen ist ein Thema: „kein Durchfall“.
        func hasTopic(_ words: [String]) -> Bool {
            words.contains { word in good.contains(word) || topic.contains { word.hasPrefix($0) } || spots.contains { word.hasPrefix($0) } }
                || words.indices.contains { NoteCheck.deniedSigns(words, from: $0) != nil }
        }

        /// Steht nur ein Anlass da („Routinecheck“), braucht jeder Teilsatz sein eigenes Thema: „Routinecheck, Bein weich“ hat im zweiten keines.
        func isAbout(_ words: [String]) -> Bool {
            hasTopic(words) || hasTheme(words) || words.indices.contains { i in phrases.contains { words[i...].starts(with: $0) } }
        }

        private func hasTheme(_ words: [String]) -> Bool {
            words.contains { word in theme.contains { $0.count <= 3 ? word == $0 : word.hasPrefix($0) } }
        }

        func covers(_ words: [String]) -> Bool {
            let isAbout = hasTopic(words)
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
                    // „schläft nur noch“ und „schläft viel“ sind auch neben „normal“ nicht ruhig.
                    guard words.contains(where: good.contains), !(i - 2...i + 2).contains(where: { words.indices.contains($0) && CalmNote.only.contains(words[$0]) }) else { return false }
                    i += 1
                } else if loses.contains(words[i]) {
                    guard words.contains(where: { word in coat.contains { word.hasPrefix($0) } }) else { return false }
                    i += 1
                } else if tint.contains(where: words[i].hasPrefix) {
                    guard words.contains(where: { word in teeth.contains { word.hasPrefix($0) } }), !words.contains(where: swelling.contains) else { return false }
                    i += 1
                } else if CalmNote.soft.contains(words[i]) {
                    guard words.count == 1 || words.contains(where: { word in (coat + spots).contains { word.hasPrefix($0) } }) else { return false }
                    i += 1
                } else if CalmNote.thin.contains(words[i]) {
                    // „Fell verfilzt und viel dünner“: Hinter „und“ kann das Tier gemeint sein.
                    guard !words[..<i].contains(where: CalmNote.joins.contains), words.contains(where: { word in (coat + spots).contains { word.hasPrefix($0) } }) else { return false }
                    i += 1
                } else if still.contains(words[i]) {
                    guard isAbout, !CalmNote.posture.contains(words[i]) || words.contains(where: CalmNote.likes.contains) else { return false }
                    i += 1
                } else if knows(words[i]) {
                    i += 1
                } else {
                    return false
                }
            }
            for i in words.indices where CalmNote.falls.contains(words[i]) {
                // Nur bis zum nächsten „und“: „son poil tombe et il tombe“.
                // Italienisch „i“ ist ein Artikel („cadono i denti“), polnisch „i“ heißt „und“.
                let ends = ["cade", "cadono"].contains(words[i]) ? CalmNote.joins.subtracting(["i"]) : CalmNote.joins
                let from = words[..<i].lastIndex(where: ends.contains).map { $0 + 1 } ?? 0
                let to = words[i...].firstIndex(where: ends.contains) ?? words.count
                guard CalmNote.isShedding(Array(words[from..<to]), verb: i - from) else { return false }
            }
            func has(_ starts: [String]) -> Bool { words.contains { word in starts.contains { word.hasPrefix($0) } } }
            if !words.contains(where: CalmNote.likes.contains), CalmNote.pairs.contains(where: { has($0.first) && has($0.second) }) { return false }
            if words.contains(where: pale.contains), words.contains(where: { word in swelling.contains(word) || gums.contains { word.hasPrefix($0) } }) { return false }
            let grows = words.contains { word in size.contains { word.hasPrefix($0) } }
            let names = words.contains { word in spots.contains { word.hasPrefix($0) } }
            return names || !(words.contains(where: CalmNote.bigger.contains) || grows && words.contains(where: swelling.contains))
        }

        private func knows(_ word: String) -> Bool {
            exact.contains(word) || good.contains(word) || units.contains(word) || swelling.contains(word)
                || (size + spots + stems).contains { word.hasPrefix($0) }
        }
    }

    // Gefaltet: klein und ohne Akzente. „*“ = Wortanfang.
    private static let vocabularies: [Vocabulary] = [
        Vocabulary("""
        words: routinecheck routinekontrolle routineuntersuchung routinefoto routine kontrollfoto vergleichen vergleich vergleichsfoto zuchter zuchterin verfilzung verfilzungen scheren kammen entfilzen kinnakne akne mauser hautung hautet kuhmist reinigung zahnreinigung papa mama
        phrases: nur ein routinecheck; nur eine routinekontrolle; nur zur kontrolle; nur eine kontrolle; nur vergleichen; der zuchter meinte; die zuchterin meinte; wachst sich raus; mag die neue burste uberhaupt nicht; mag die neue burste nicht; mag die burste nicht; mag das bursten nicht; hasst die burste; das kennen wir schon; kennen wir schon; zecke gezogen; schnabel ist etwas lang geworden; schnabel ist etwas lang; schnabel ist zu lang; verliert federn; verliert gerade federn; bekommt neue federn; wollen ein neues shampoo ausprobieren; neues shampoo ausprobieren
        theme: geschoren routine kontroll vergleich zuchter burste bursten verfilz kinnakne akne mauser hautung hautet zahnreinigung schnabel federn
        words: er sie es ihr ihm sein seine seinem seinen seiner mein meine der die das den dem des ein eine einen einem einer am an im in ins auf aufs ans zwischen unter hinter neben ueber und mit nach vom von seit dem \
        hat ist sich war wird ganz sind haben heute gestern morgen abend letzter letzte letzten vorletzter woche wochen tag tage tagen monat monate monaten jahr jahren manchmal oft ofter gern gerne immer ein etwas bisschen leicht leichte leichten ziemlich \
        viel viele gerade schon noch auch sehr sonst alt alte alten alter neu neue links rechts linke linken linkes rechte rechten rechtes vorne hinten oben unten aussen innen beide beiden \
        hund hundin katze kater kaninchen hase vogel welpe kratz* juckt jucken juckreiz leckt lecken geleckt schleckt putzt schuttelt niest reibt rubbelt knabbert mausert haart traent trant tranen tranend tranendes gahnt \
        ohr ohren auge augen augenlid lid pfote pfoten pfotchen ballen zeh zehe zehen kralle krallen schwanz ruecken rucken nacken schulter seite flanke kinn nase fell haar haare haut zahn zahne maul mund bein beine hinterbein vorderbein ellbogen ellenbogen po achsel \
        schuppe schuppen schuppig* rot rote roten roter rotes gerotet* rotlich* rotung braun* schwarze kahl* trocken trockene trockenes trockener stumpf stumpfes verfilzt* verklebt* weich weiche weicher riecht mundgeruch zahnstein ohrenschmalz schmalz krumel \
        haarausfall lang vorderpfote vorderpfoten hinterpfote hinterpfoten pfotenballen dunn dunne dunner dunnes rander rand flecken kratzer spielen kitzelt wohl denke glaube vielleicht wieder ofters regelmassig nachts abends morgens tagsuber mittwoch montag dienstag donnerstag freitag samstag sonntag \
        staub schmutz dreck sand gras garten baden gebadet geburstet bursten unterwolle fellwechsel fussel schuppt glanzt glanzlos filz haarlos kreisrund rund runde runden winzig* ringel ohrmilben lange langen munter fit zecke entfernt geworden dunner sommer winter spaziergang spazieren schlafen kopf toben heizung
        vital: frisst trinkt isst atmet kottelt kotet pinkelt fressen trinken gefressen getrunken schlaft
        good: normal gut brav
        swelling: auge augen pfote pfoten bein ohr brust bauch bauchlein hals gesicht kopf kinn
        size: klein gross
        spots: stelle fleck pilz hautpilz pickel warze knubbel knotchen knoten punkt schuppe rotung narbe kruste beule
        loses: verliert
        coat: haar fell
        units: tag tage tagen woche wochen monat monate monaten jahr jahre jahren cm mm uhr
        phrases: schuttelt den kopf; schuttelt ofter den kopf; tut nicht weh; blutet nicht mehr; blutet nicht; sonst fit und munter; hinkt ein wenig; hinkt etwas; hinkt leicht; trinkt gern aus dem wasserhahn; liegt gern; im see gebadet; narbe von einer alten op; \
        wurmtablette vom tierarzt bekommen; mussen geschnitten werden; frisst gern gras; frisst gerne gras; karotten gefressen; karotte gefressen; mohren gefressen; gurke gefressen; salat gefressen; leckerli gefressen; sein futter gefressen; riecht aus dem maul; riecht etwas aus dem maul; schokobraunes fell; \
        beim anfassen; wie immer; zwei; drei; paar
        words: wir unser unsere unserer wenn weil dass jetzt laut seitdem momentan aktuell da dann bei beim ob als so zum zur dort dieser diese dieses jeden jede mal schon stark extrem richtig total komplett eigentlich ansonsten uebrigens ubrigens deutlich \
        wollen gassi matsch schlamm sofa couch bett decke teppich korb korbchen wald wiese park strand see regen regenwetter schnee fruhling fruhjahr herbst winterfell sommerfell halsband geschirr leine burste kamm kratzbaum hundesalon friseur frisor geschoren getrimmt geschnitten gekammt gewaschen \
        gewalzt walzt spielt spielt gespielt schnurrt schnarcht bellt schnuffelt lauft rennt tobt buddelt kuschelt wedelt schwimmt putzen frohlich neugierig verspielt entspannt zufrieden munteres lebhaft gluckl* kinder kind familie zuhause \
        lippe lefze lefzen zahnfleisch popo hintern bauchfell wimpern schnurrhaare schnauzhaare daumenkralle wolfskralle krallchen pfotenhaare \
        abgerieben gescheuert scheuert verknotet knotenfrei verknoten filzig fettig lockig wellig glanzend glanzendes struppig buschel hornhaut schwiele sommersprosse pigment* falte falten grau graue grauer weisse weissen heller dunkler farbe farblich \
        zahnbelag belag zahnwechsel milchzahn milchzahne angestossen zahnburste zahnarzt tierarzt impfung geimpft kontrolle vorsorge verheilt abgeheilt geheilt heilt nachgewachsen wachst nach abgebrochen rau raue rauer sprode rissig
        tint: gelb
        teeth: zahn zahne zahnstein zahnbelag belag ohrenschmalz schmalz
        phrases: im moment; ein wenig; zu lang; zu lange; mehr als sonst; mehr als im letzten jahr; weniger als sonst haart; war noch nie beim zahnarzt; war noch nie beim tierarzt; das ganze sofa ist voll; alles voller haare; voller haare; auf dem rucken liegt; liegt auf dem rucken; liegt auf dem sofa; \
        liegt gern in der sonne; liegt gerne in der sonne; kralle steckte fest; futter umgestellt; futter gewechselt; neues futter; anderes futter; juckt es ihn; juckt es sie; fast weg; schon weg; wieder weg; fast verheilt; wird besser; schon besser; wieder besser; mit appetit; frisst mit appetit; frisst mit gutem appetit; \
        hat guten appetit; hat appetit; zahnstein wird mehr; bekommt neue zahne; verliert milchzahne; verliert die milchzahne; verliert gerade milchzahne; hat einen milchzahn verloren; geht normal aufs klo; geht normal auf toilette; geht normal gassi; wie sieht das aus; ist das schlimm; ist das normal; was ist das; was konnte das sein; was kann das sein; ist das okay; \
        muss ich etwas tun; muss das behandelt werden; muss ich zum tierarzt; soll ich zum tierarzt; humpelt etwas; humpelt leicht; humpelt ganz leicht; humpelt ein wenig; humpelt ein bisschen; hinkt ganz leicht; hinkt ein bisschen; mussten geschnitten werden; mussen gekurzt werden; mussten gekurzt werden; \
        alles normal; alles gut; geht es gut; geht es ihm gut; geht es ihr gut; schlaft gern; schlaft gerne; schlaft auf dem sofa; schlaft gut; vor dem fressen; nach dem fressen; bettelt am tisch; nichts auffalliges; hat zugenommen; etwas zugenommen; zu dick; etwas zu dick; hat abgenommen durch diat; kein problem; keine probleme; keine schmerzen; mit neuem shampoo gebadet; neues shampoo
        words: nur vor allem ums oder dabei davon dazu dafur damit nochmal nachdem bevor wahrend mochte wollte wissen gesagt sagt meint gesehen gefunden bemerkt entdeckt aufgefallen sieht aussieht aus wirkt scheint muss mussen mussten sollte konnte kann \
        riechen kratzen lecken schutteln haaren schuppen tranen jucken reiben niesen wechselt wechseln verliert liegen sitzen laufen rennen hupfen letztes nachstes ersten erste erster ende anfang januar februar marz april mai juni juli august september oktober november dezember \
        gewicht gewogen wiegt alterswarz* alterswarzchen muttermal pigmentfleck meerschweinchen hamster kaninchens wellensittich kanarienvogel papagei ratte welpen kitten rude hundin mischling mix labrador pudel dackel terrier retriever schaferhund \
        stellen punkte punktchen puntkchen schwarzer schwarzes schwarzen dunkle dunkles helle helles verfarbt verfarbung nasser nass nasse schmutzig sauber gereinigt reinigen saubermachen burzel bauchseite innenseite aussenseite oberseite unterseite schwanzspitze ohrspitze ohrspitzen nasenrucken stirn wange lende huefte hufte \
        wohnung sofas bettchen kissen haus gestreichelt streicheln anfassen frage mal bitte danke hallo foto bild aufnahme
        gums: zahnfleisch lefze lippe maul mund zunge
        pale: weiss weisse weisses weissen weisser grau graue grauer hell helle heller helles dunkel dunkle dunkler dunkles
        phrases: sonst alles gut; sonst ist alles gut; sonst alles okay; sonst alles normal; sonst geht es ihm gut; sonst geht es ihr gut; sonst fit; monate alt; wochen alt; jahre alt; vor allem; vom liegen; mochte wissen; stort ihn nicht; stort sie nicht; juckt nicht; tut ihm nicht weh; tut ihr nicht weh; zu viel gewicht; zu lang geworden; nicht schlimm oder; frisst und trinkt normal; frisst und trinkt gut
        words: sehen gesehen fruher frueher letztens neulich derzeit seither erst einmal zweimal dreimal mehrere einige einzelne wenige verschiedene gleiche gleichen ahnlich ungefahr circa etwa genau eben halt bloss leider zuerst danach spater schliesslich damals trotzdem ausserdem allerdings sowie sowohl weder \
        weiss* gemacht machen macht mache geht gehen kommt kommen bekommt bekommen gibt geben lasst lassen steht hangt fuhlt anfuhlt aussehen werden wurde worden waren hatte hatten soll will wollen darf braucht brauchen hilft tun getan zeigt zeigen \
        kontrollieren kontrolliert prufen pruefen standig dauernd hundefriseur hundefriseurin tierarztin tierarztpraxis praxis termin streusalz salz pfutze bach fluss meer wasser urlaub ausflug reise feld felder laub blatter blatt heu stroh einstreu kafig gehege stall aquarium terrarium napf \
        sauberkeit pflege pflegen ohrenpflege zahnpflege fellpflege krallenpflege krallenschneiden schneiden kurzen gekurzt nachgeschnitten \
        ohrmuschel ohrrand ohrlappchen ohrenspitze nasenspiegel nasenloch wimper augenbraue augenrand augenwinkel innenlid wange backe backen kiefer schneidezahn schneidezahne backenzahn eckzahn eckzahne fangzahn oberkiefer unterkiefer \
        hals nacken widerrist rippen huften knie sprunggelenk ferse daumen pfotenunterseite zwischenraum bauchnabel brustwarze brustwarzen zitze zitzen schulterblatt rutenansatz rute schwanzansatz schwanzwurzel \
        fellfarbe fellstruktur unterfell deckhaar strahnen haarballen haarbuschel haarlose haarlosen licht lichter lichte zottelig langhaar kurzhaar rotbraun rosig pink orange cremefarben beige grun* gefarbt gefleckt gepunktet gestreift getigert \
        trockenheit verfarbungen kratzspuren kratzstelle kratzspur leckstelle liegeschwiele liegeschwielen druckstelle hornig verhornt schorfig verkrustet abgeblattert broselig klebrig stinkt stinken geruch muffelt muffig gestank fischig \
        umzug neue neuer neues neuen besuch zweithund artgenosse artgenossen katzen hunde hunden vogel tiere tier fellnase liebling rentner opa oma dame herr jungs madchen zuechter zuchter tierheim adoptiert stubenrein kastriert sterilisiert \
        huhnchen bekam wurmkur entwurmt gegen vorbeugend regelmassige regelmassiger tagliche taglich wochentlich monatlich jahrlich stunde stunden minuten
        size: klein gross rund
        still: nur kann konnen liegt liegen sitzt sitzen steht unter bett sofa couch decke kissen teppich korb korbchen dunkel dunkle dunkles dunkler
        topic: alterswarz punkte rot wurmtablette verkleb wasserhahn gern fit munter krumel karott mohre gurke salat leckerli kratz juckt jucken juckreiz leckt lecken schleckt putzt schuttel niest reibt rubbel knabbert mausert haar fell krall zahn schupp warze pickel zeck floh milben mundgeruch schmalz riech stinkt geruch muffel spielt spielen gespielt schnurrt schnarcht humpelt hinkt gewicht wiegt gewalzt walzt matsch gebadet baden geburst fellwechsel pigment sommerspross kruste ohren pfote pfoten ballen haut nase schwiele falte futter appetit geimpft impfung rote rotung gerotet punkt bellt trant tranen
        phrases: weniger fell; weniger haare; weniger haar; haart weniger; aus dem maul; aus den ohren; am ganzen korper; juckt am ganzen korper; auto fahren; fahrt gern auto; hat angst vor gewitter; hat angst vor silvester
        words: ich fur wie aber du man um uber habe ja mir hier mich bis doch uns bin ihre also ab denn dir zwei drei vier ihn diesem ihrer andere anderen warum wirklich ihnen ihren sind bereits naturlich ware finden finde fast meiner welche welcher welches ihrem darauf zwar mochten wurden sagen eher daran wo was wer hab hallo meinem meinen unserem unseren seit seitlich nah nahe zuerst jahrelang ganzen ganze ganzer \
        klette kletten pollen fallt fallen buschelweise strahnig ausgefallen ausgekammt eingerissen eingewachsen krumm splittert verschmutzt verschmutzung schmutzige sauberes dreck ubergewicht ubergewichtig moppelig pummelig schlank diat halbes halben knubbelchen fettgeschwulst lipom warzig warzen pickelchen mitesser mal malen \
        grasmilben herbstgrasmilben zeckenstelle zeckenkopf rotlich rosa hautfalte hautfalten achselhohle gahnen gekratzt geputzt gerieben geknabbert gestern vorgestern pfotchen vorderbeine hinterbeine schwanzchen naschen ohrchen auglein baeuchlein bauchlein stummel
        units: kg g gramm kilo
        phrases: zu dick; er zu dick; sie zu dick; lauft aber normal; lauft normal; lauft gut; steigt gern ins auto; so weit gesund; sonst gesund; ist gesund; ist kerngesund; ist sonst gesund; zu trocken; zu fettig; zu schwer; muss das sein; muss man das behandeln; muss man etwas tun; was hilft; was soll ich tun; was kann ich tun; ein paar; ab und zu; hin und wieder; von zeit zu zeit
        topic: dick ubergewicht schlank gesund diat knubbel verschmutz schmutz lipom klette fleck gras
        """),
        Vocabulary("""
        words: routine compare comparing comparison mats matted acne booked dad mum mom
        phrases: just a routine check; just a check; only a routine check; just want to compare; only want to compare; will grow out; hates the new brush; hates the brush; hates her brush; hates his brush; hates being brushed; does not like the brush; cow dung; smells awful; beak looks a little long; beak is a bit long; beak is too long; shedding skin; shedding his skin; shedding her skin; shedding its skin; in moult; in molt
        theme: routine breeder brush acne compar shedding moult molt beak
        words: he she it his her its my the a an and on in at of with after since for from is has was are been some bit slightly quite very lot often sometimes always today yesterday morning evening last week weeks month months monday tuesday wednesday thursday friday saturday sunday day days year \
        just also still left right front back both old new more than usual other otherwise dog cat rabbit bunny bird puppy kitten \
        scratching scratches scratch itchy itching itches licking licks lick shakes sneezes sneezing rubs rubbing smells smelly watery weepy \
        ear ears eye eyes eyelid paw paws toe toes claw claws nail nails tail shoulder side elbow elbows chin nose coat fur hair skin tooth teeth mouth leg legs armpit wax keeps keep still near around under between front hind foot feet edge ring round thin thinner patchy moulting molting bath garden grass brushing brushed summer winter noticed maybe think again nights daily tiny pinkish pink cheek hip ankle \
        dandruff flaky flakes red redness reddish brown bald dry dull matted greasy soft breath tartar long walks walk sleep happy playful fine tick removed
        vital: eats eating drinks drinking breathing breathes sleeping pees peeing pooping poops eat drink
        good: normal normally well fine good
        swelling: eye eyes paw paws leg ear chest belly tummy stomach throat neck face head
        size: small big large tiny
        spots: spot lump bump wart scab patch pimple scar mole redness
        words: sheds shedding more lot
        loses: loses losing
        coat: hair fur
        units: day days week weeks month months year years cm mm
        phrases: shaking his head; shaking her head; shakes his head; shakes her head; not painful; does not hurt; doesnt hurt; bad breath; chocolate lab; chocolate labrador; limps a little; limping a little; ate his food; ate her food; ate a carrot; ate a treat; one; two; three; few
        words: we our this that these those there when where if because now lately recently currently but so to be being got gets getting has had goes going into as like really pretty bit all every other another \
        sofa couch bed blanket carpet rug basket crate kitchen forest woods park meadow beach lake rain rainy snow spring autumn collar harness leash brush comb combed groomer groomed grooming haircut trimmed trim trimming shaved clipped washed bathed shampooed \
        rolled rolls rolling mud muddy plays playing played purrs purring snores snoring barks barking sniffs sniffing runs running digs digging cuddles cuddly wags wagging swims swimming cheerful curious relaxed active lively energetic kids family home \
        lip lips gum gums bottom butt bum whiskers eyelashes lashes dewclaw dewclaws undercoat topcoat tuft tufts tangle tangled tangles knots knotted curly wavy shiny glossy scruffy oily rough callus freckle freckles wrinkle wrinkles pigment gray grey white lighter darker colour color \
        plaque dentist vet vaccinated vaccination checkup healed healing heals growing grows back regrown chipped cracked crusty cleaned cleaning cleans noticed seems looks looking overgrown wet
        tint: yellow
        teeth: tooth teeth tartar plaque wax earwax
        phrases: a little; a little bit; little scab; little lump; little spot; little bump; little wart; little pimple; all over the sofa; all over the house; all over the couch; more than last year; than last year; than last month; than before; rubbed off; sleeps on his back; sleeps on her back; when he sleeps; when she sleeps; sleeps well; sleeps on the sofa; \
        changed his food; changed her food; changed food; switched his food; switched her food; new food; new shampoo; since then; almost gone; nearly gone; already gone; almost healed; getting better; much better; gets better; with appetite; good appetite; eats with appetite; eats with a good appetite; losing baby teeth; losing his baby teeth; losing her baby teeth; lost a baby tooth; new teeth; \
        what is this; what is that; what could it be; what could this be; is this normal; is that normal; is it normal; is it serious; is this serious; is this ok; is this okay; should i worry; do i need a vet; should i see a vet; limps slightly; limping slightly; slight limp; a slight limp; need trimming; need a trim; needs a trim; too long; everything normal; all good; no pain; no problem; no problems; \
        before dinner; after dinner; in the sun; lies in the sun; likes to lie in the sun; put on weight; gained weight; a bit overweight; a bit chubby; happy and healthy; as always; as usual; like always
        words: just want know if his him them do does can could should would or about because only also anything what how which who whether saw found spotted noticing itch weight weighs ok okay please hello thanks photo picture question first second next ago january february march april may june july august september october november december \
        dot dots spots black dark patches lick smelling sniff shake sneeze rub shed bark play purr lie sit sitting jump jumps jumping hamster guinea pig parrot budgie rat breed mix mixed labrador poodle terrier retriever shepherd dachshund kittens puppies male female boy girl guy \
        house pillow outside inside outdoors indoors dirt dirty dust dusty sand clean stained stain stains tip base forehead thigh belly skinned sensitive birthmark mole age older senior
        gums: gum lip mouth tongue
        pale: white gray grey light lighter dark darker
        phrases: months old; weeks old; years old; month old; year old; otherwise fine; otherwise he is fine; otherwise she is fine; he is fine; she is fine; does not bother him; does not bother her; doesnt bother him; doesnt bother her; eats and drinks normally; eats and drinks fine; eats and drinks well; no itching; not itchy; want to know
        words: before earlier recent once twice several couple different same similar approximately roughly exactly unfortunately then afterwards later finally still again anyway however though while during until till every each \
        went gone go come came comes make makes made give gives given get feel feels felt look looked see seems need needs want wanted try tried trying check checking checked checks show shows start started begin began stay stays became become turned turning \
        swam swim smell smells smelling crust crusts crusted road salt puddle river stream sea ocean water holiday trip travel field fields leaves hay straw bedding cage hutch pen tank bowl appointment clinic practice vets \
        care grooming cleaned clean wash washing cut cutting clip clipping filed long longer short shorter \
        earlobe eartip nostril nostrils eyebrow corner jaw front molar molars canine canines incisor incisors fang fangs upper lower neck ribs hips knee knees thumb webbing underside rump haunch nipple nipples belly \
        coloured colored coarse thick thicker fluffy fluffier long-haired short-haired orange cream beige green tan patchier fading faded spotted striped tabby strands clump clumps bald \
        dryness discoloured discolored discoloration scratched mark marks calluses crumbly sticky stinks stinky odour odor musty fishy \
        moved visitors friend friends brother sister another cats dogs animals pets rescue rescued adopted breeder shelter neutered spayed boy boys girls lady old elderly \
        dewormed worming prevention preventive regular regularly weekly monthly yearly hour hours minute minutes constantly keep someone think thought wonder wondering tell told said says am im ive hes shes theyre whats
        size: small big large tiny round
        still: only can could lie lying sit sitting just stay stays under bed sofa couch blanket carpet rug basket crate pillow dark darker
        topic: dots spots itch scratch lick shak sneez rubb rub smell groom claw nail tooth teeth hair fur coat shed moult molt dandruff flak wart pimple tick flea breath tartar plaque wax play purr snor limp weigh rolled mud bath brush pigment freckle crust ears paw paws pads skin nose callus wrinkle food appetite vaccin red redness bark tear watery dewclaw mole birthmark
        phrases: less fur; less hair; sheds less; on and off; all over his body; all over her body; road salt; long hair; scared of thunder; scared of fireworks; likes the car; a few; every few days
        words: i you have by your they me one will were people any us way most much even here why use three find own four five made yes someone being few part probably maybe naturally almost already lately had did its itself himself herself onto along across towards per each both same myself \
        burr burrs pollen falls falling fall came comes torn split splits broken chip ingrown overgrown crooked gunk debris dirt grime greasy waxy crumbs speck specks overweight chubby plump slim skinny diet heavy heavily moderate mild mildly fatty lipoma warty warts pimples blackheads blackhead \
        tickbite harvest pads padded folds fold crease armpits groomed combing bathing washes shampoo flap flaps lids lash forelegs foreleg hindleg hind forepaw whisker flank flanks moment period season seasonal
        units: kg g gram grams kilo kilos lb lbs pounds
        phrases: she walks normally; he walks normally; walks normally; walks fine; walks well; runs fine; runs normally; at the moment; right now; in clumps; fur comes out; hair comes out; hair falls out; fur falls out; is he too fat; is she too fat; too heavy; too fat; too dry; too oily; what can i do; what should i do; what helps; now and then; once in a while; from time to time; as well; is healthy; he is healthy; she is healthy; perfectly healthy; otherwise healthy; had it for years; for years; comes and goes; not growing
        topic: overweight fat chubby slim healthy diet lipoma spot debris gunk wax burr dirt
        """),
        Vocabulary("""
        words: routine comparer comparaison bourres tondre tonte acne bouse
        phrases: simple controle; juste un controle; juste comparer; deteste la nouvelle brosse; deteste la brosse; n aime pas la brosse; petite tique enlevee; tique enlevee; tique retiree; prevu en; on connait deja; sent mauvais; bec est un peu long; bec est trop long; en pleine mue; en mue; fait sa mue; tache par la litiere; mon pere dit; ma mere dit
        theme: routine controle eleveur bross acne compar tondre tonte bourres mue bec
        words: il elle se s la le l les un une des du de d au aux a son sa ses mon ma et est sur sous dans entre avec apres depuis hier aujourd hui matin soir semaine semaines mois jour jours an ans derniere dernier un souvent parfois toujours tres assez beaucoup \
        gauche droite droit avant arriere vieille vieux ancienne aussi encore chien chienne chat chatte lapin oiseau chiot chaton \
        gratte grattent demange leche lechent lecher gratter mue remarque nouveau nouvelle nouvelles pres autour fine fins clairseme rose joue hanche cuisse ete hiver jardin bain brosse promenade regulierement encore secoue eternue frotte larmoie coule pleure sent oreille oreilles oeil yeux paupiere patte pattes coussinet coussinets doigt doigts griffe griffes queue dos epaule cote flanc menton nez pelage poil poils peau dent dents bouche coude \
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
        words: sont on nous notre nos cette cet ce c ces quand lorsque parce car maintenant actuellement en ne par qui y aux comme mais si tout toute tous toutes vraiment plutot \
        canape lit couverture tapis panier cuisine foret parc prairie plage lac pluie neige printemps automne collier harnais laisse peigne peignes toiletteur toilettage toilette tondu tondue coupe coupes brossage brosser lave lavee baigne \
        roule roulee boue ronronne ronfle joue jouer aboie renifle court creuse nage joueur joueuse content contente curieux curieuse calin detendu detendue enfants famille maison \
        levre levres babine babines gencive gencives fesses derriere moustaches cils ergot emmele emmeles emmelee noeud noeuds boucle boucles brillant brillants gras grasse rugueux rugueuse callosite ride rides pigment* gris grise blanc blancs blanche blanches clair claire fonce couleur \
        dentiste veterinaire vaccine vaccinee vaccin controle gueri guerie cicatrise cicatrisee repousse casse cassee fendille fendillee mouille use usee mouillee nettoie eraflure bourre sous-poil laine cerumen
        tint: jaun
        teeth: dent tartre cerumen
        phrases: un peu; plein de poils; sur le canape; s est roule; s est roulee; plus que d habitude; que d habitude; que l an dernier; comme d habitude; comme toujours; change de croquettes; change de nourriture; changement de croquettes; nouvelles croquettes; nouvelle nourriture; nouveau shampooing; se gratte depuis; presque parti; presque partie; presque gueri; presque guerie; deja mieux; \
        ca va mieux; va mieux; avec appetit; mange avec appetit; mange avec bon appetit; bon appetit; trop longues; trop longs; trop long; dort sur le dos; dort sur le canape; dort bien; perd ses dents de lait; dents de lait; a perdu une dent de lait; de nouvelles dents; qu est ce que c est; est ce normal; est ce que c est normal; c est normal; est ce grave; c est grave; que faire; \
        faut il consulter; dois je consulter; dois je m inquieter; boite un peu; boite legerement; boite tres legerement; doivent etre coupees; a couper; tout est normal; tout va bien; il va bien; elle va bien; au soleil; pas de douleur; pas de probleme; a pris du poids; un peu de poids; a grossi; un peu rond; un peu ronde
        words: est a ont fait font peut pouvez doit voir vu trouve decouvert semble parait seulement surtout alors avait etait depuis fin debut janvier fevrier mars avril mai juin juillet aout septembre octobre novembre decembre bonjour merci photo image question savoir poids pese normale age agee \
        zone zones point points noir noire noirs noires fonces sombre tache taches sentent sent odeur mue muer gratouille lecher eternuer frotter secouer hamster cochon inde perruche perroquet rat chiots chatons race croise labrador caniche teckel terrier berger male femelle \
        petites petits partie bout interieur exterieur dessus dessous front aine poussiere sale propre propres nettoyer sable terre sensible detartrer detartrage grain beaute gros coussin coussins maintenant ci tellement deux trois
        gums: gencive babine levre bouche langue
        pale: blanc blancs blanche blanches gris grise clair claire fonce sombre
        phrases: sans poils; sans poil; ce mois ci; sinon tout va bien; sinon il va bien; sinon elle va bien; elle ne le gene pas; ne le gene pas; ne la gene pas; ca ne le gene pas; ca ne la gene pas; de 2 mois; de 3 mois; de 4 mois; faut il; je voudrais savoir si; je voudrais savoir; est ce que; son poids; mange et boit bien; mange et boit normalement
        words: ou qu que avant recemment dernierement une fois deux plusieurs quelque quelques differents differentes meme memes pareil environ exactement malheureusement ensuite puis apres enfin pendant jusqu chaque encore toutefois cependant autres autre \
        va aller vient venir donne donner devient devenu devenue commence commencer regarde regarder verifie verifier verifie besoin veut veux voudrais essaie essayer passe passer reste rester mettre mis sens sentir touche toucher j je tu m t me te cause grace \
        baignade truffe sel route flaque riviere fleuve mer eau vacances voyage sortie champ champs feuilles foin paille cage enclos clapier aquarium gamelle rendez vous rdv clinique cabinet \
        soin soins toilettage nettoyage couper coupe raccourcir limer longueur court courte courts courtes \
        lobe pointe narine narines sourcil coin machoire incisive incisives molaire canine canines croc crocs haut bas cotes cotes hanches genou genoux pouce dessous croupe mamelle mamelles nombril cuisses joues \
        epais epaisse epaissi clairsemes doux douce orange creme beige vert verte roux rousse tachete raye tigre meche meches touffe touffes chauve \
        secheresse decoloration decolore marque marques trace traces cor friable collant collante pue odeurs moisi poisson \
        demenage visiteurs ami amis frere soeur chats chiens animaux animal refuge adopte adoptee eleveur sterilise sterilisee castre castree garcon fille papy mamie agees \
        vermifuge vermifugee prevention preventif regulier reguliere quotidien hebdomadaire mensuel heure heures minute minutes pense crois demande dit dire sais
        size: petit grand gros rond
        still: seulement peut couche couchee allonge allongee assis assise reste sous lit canape couverture tapis panier coussin sombre fonce foncee
        topic: point gratt demang lech secou etern frott mue muer perd poil pelage griff dent dents pellicul verrue bouton tique puce haleine tartre cerumen joue jouer ronronne ronfle boite poids pese roule boue bain baign bross toilett pigment croute oreille coussinet patte pattes peau truffe nez callosit ride croquettes appetit vaccin roug aboie larmoie coule sent odeur
        phrases: moins de poils; moins de poil; le ventre depuis; a cause du sel; sur tout le corps; de temps en temps; tous les jours; peur de l orage; peur des feux d artifice; aime la voiture
        words: pour ca ai ils faire lui leur moi suis avoir non donc deja mes comment cela chose ceux elles pourquoi prendre etat vos leurs juste oui lors selon avez certains quel quelle quels quelles aux jeune nuit eu es ait aurait serait quoi annees longtemps normaux \
        balade bardane bardanes tique tombe tombent marche salete saletes crasse surpoids maigre mince regime leger legere legerement lourd lourde lipome graisseux verrues boutons points enormement moment periode saison saisonniere automne pollen casse cassee fendue fendu incarne \
        plis pli aisselle aisselles paupieres coudes joues orteils orteil griffure coussins mouchete demangeaison demangeaisons irritation irritee irrite rougeatre roses peluche
        units: kg g gramme grammes kilo kilos
        phrases: c est quoi; en ce moment; a ce moment; par touffes; elle marche normalement; il marche normalement; marche normalement; marche bien; trop gros; trop grosse; trop lourd; trop gras; trop sec; trop seche; que puis je faire; que dois je faire; que faire; est en bonne sante; en bonne sante; bonne sante; depuis des annees; depuis toujours; une fois par semaine
        topic: gros surpoids maigre mince regime sante lipome demangeaison tache tiqu mue salete bardane
        """),
        Vocabulary("""
        words: rutina comparar queremos estiercol raparlo raparla esquilar acne
        phrases: solo una revision; solo un control; solo queremos comparar; odia el cepillo nuevo; odia el cepillo; no le gusta el cepillo; le quitamos una garrapata pequena; le quitamos una garrapata; quitamos una garrapata; sigue rojo; el color se ira; ya lo conocemos; huele fatal; esta mudando la piel; esta mudando; muda la piel; muda de piel; muda de plumas; el pico esta un poco largo; el pico esta muy largo; por el lecho; mi padre dice; mi madre dice; el ano pasado
        theme: rutina revision criador cepillo acne compar rapar esquil muda mudando pico
        words: el la los las esta estan entre un una unos unas de del al a en y con por se le su sus mi es esta tiene ha lo que desde ayer hoy manana noche semana semanas mes meses dia dias ano anos pasada ultimo un algo mucho mucha muchos muchas veces siempre bastante muy \
        izquierdo izquierda derecho derecha delante detras vieja viejo tambien perro perra gato gata conejo pajaro cachorro \
        rasca rascan rascarse rascandose lamerse hace entre los nota notado nuevo nueva cerca alrededor fina fino rosa rosado muda verano invierno jardin bano cepillo paseo otra vez una delantera trasera cadera pica lame lamen sacude estornuda frota llora lagrimea huele oreja orejas oido ojo ojos parpado pata patas almohadilla dedo dedos una unas cola lomo espalda hombro costado barbilla nariz pelo pelaje piel diente dientes boca codo \
        caspa roja rojo rojas rojos rojez enrojecido enrojecida marron seca seco mate blando blanda largas larga sarro aliento mal calva calvas leganas garrapata contento
        vital: come bebe respira orina duerme
        good: bien normal normalmente
        swelling: ojo ojos pata oreja pecho barriga vientre cuello cara cabeza garganta
        size: pequen grande
        spots: mancha bulto grano granito verruga costra zona cicatriz rojez calva
        loses: pierde
        coat: pelo pelaje
        units: dia dias semana semanas mes meses ano anos cm mm
        phrases: sacude la cabeza; no le duele; no duele; mal aliento; dos; tres; unos
        words: nos nuestro nuestra cuando porque ahora ultimamente si pero este estos estas ese eso esto como todo toda todos todas sobre hay son ser han hemos los sin embargo bastantes \
        sofa cama manta alfombra cesta cocina bosque parque prado playa lago lluvia nieve primavera otono collar arnes correa peine peinar peinado peluquero peluqueria cortado cortar corte cepillar cepillado lavado banado \
        revolco revuelca barro ronronea ronca juega jugar jugueton juguetona ladra olfatea corre cava nada alegre curioso curiosa relajado relajada contenta feliz ninos familia casa \
        labio labios encia encias trasero culete bigotes pestanas espolon enredado enredada enredos nudo nudos rizado brillante graso grasa aspero aspera callo peca pecas arruga arrugas pigment* gris blanco blanca blancos blancas claro clara oscuro color rozado roza rozadura gastado \
        dentista veterinario vacunado vacunada vacuna revision curado curada cura crecer crece agrietada agrietadas rota roto mojado mojada limpia limpian cerumen cera morro almohadillas mudando
        loses: suelta pierde
        tint: amarill
        teeth: diente dientes sarro cera cerumen
        phrases: un poco; el collar le ha rozado; mas que de costumbre; mas de lo normal; mas que el ano pasado; como siempre; boca arriba; duerme boca arriba; duerme bien; duerme en el sofa; le cambiamos el pienso; cambiamos el pienso; hemos cambiado el pienso; cambio de pienso; pienso nuevo; nuevo pienso; comida nueva; champu nuevo; desde entonces; casi curado; casi curada; casi ha desaparecido; \
        casi no se nota; va mejor; esta mejor; ya mejor; mejorando; con apetito; come con apetito; come con buen apetito; buen apetito; tiene apetito; demasiado largas; muy largas; dientes de leche; se le caen los dientes de leche; dientes nuevos; que es esto; que es; que puede ser; es normal; es grave; debo preocuparme; tengo que ir al veterinario; voy al veterinario; cojea un poco; cojea ligeramente; cojea muy poco; \
        hay que cortarlas; hay que cortarle las unas; todo normal; todo bien; al sol; toma el sol; sin dolor; ha engordado; ha engordado un poco; un poco gordito; un poco gordita; esta muy bien; no le molesta
        words: ha han he visto encontrado parece puede debe solo tambien antes despues entonces enero febrero marzo abril mayo junio julio agosto septiembre octubre noviembre diciembre hola gracias foto imagen pregunta saber quiero peso pesa edad noches tarde tardes mananas final principio \
        zonas punto puntos negro negros negra negras oscuros oscura huelen olor muda mudar rascar lamer estornudar frotar sacudir hamster cobaya periquito loro rata cachorros gatitos raza cruce mestizo labrador caniche salchicha terrier pastor macho hembra detras \
        pequena pequeno pequenas pequenos parte punta interior exterior encima debajo frente mejilla muslo polvo sucio sucia limpio limpios arena tierra sensible lunar cambia cambiar cambiando invierno
        gums: encia labio boca lengua
        pale: blanco blanca blancos blancas gris claro clara oscuro oscura
        phrases: sin pelo; por lo demas esta bien; por lo demas todo bien; por lo demas bien; no le molesta; no le molestan; quiero saber si; me gustaria saber si; de 2 meses; de 3 meses; de 4 meses; el pelo esta apagado; pelo apagado; come y bebe bien; come y bebe normal; cambia los dientes; esta cambiando los dientes
        words: o ni donde recientemente ultimas ultimos una dos varias varios algunos algunas diferentes mismo misma parecido aproximadamente exactamente desgraciadamente luego despues finalmente durante hasta cada aun todavia aunque mientras otro otros otras \
        fue ido va ir vamos viene venir da dar dado hacer hizo hecho queda puesto poner pone empezado empieza empezo mirar miro reviso revisar revisado necesita quiere quiero quisiera intento probar tocar toco sentir siente me te yo creo pienso dice decir dijo se causa gracias \
        nado nadar secas secos marrones rojo sal carretera charco rio mar agua vacaciones viaje salida campo hojas heno paja jaula recinto conejera acuario comedero cita clinica consulta \
        cuidado cuidados limpieza limpiar recortar recortadas largo largos corto corta cortos cortas \
        lobulo fosa fosas ceja cejas esquina mandibula incisivo incisivos molar molares colmillo colmillos arriba abajo costillas caderas rodilla rodillas pulgar grupa pezon pezones ombligo mejillas \
        grueso gruesa espeso espesa suave naranja crema beige verde canela manchado atigrado mechon mechones \
        sequedad descolorido marca marcas senal senales pegajoso pegajosa apesta moho pescado \
        mudanza visitas amigo amigos hermano hermana gatos perros animales animal refugio adoptado adoptada criador esterilizado esterilizada castrado castrada chico chica abuelo abuela mayor mayores \
        desparasitado desparasitada prevencion regular regularmente diario diaria semanal mensual hora horas minutos
        size: pequen grande redond
        still: solo puede tumbado tumbada sentado sentada echado echada bajo debajo cama sofa manta alfombra cesta cojin oscuro oscura
        topic: punto legana rasc pica picor lame lamer sacud estorn frota muda mudando pierde suelta pelo pelaje una unas garra diente sarro caspa verruga grano garrapata pulga aliento cerumen juega jugar ronronea ronca cojea peso pesa revolc barro bano banado cepill peluquer pigment costra oreja orejas oido almohadilla pata patas piel nariz callo arruga pienso apetito vacuna roj ladra lagrime llora huele huelen olor peca lunar
        phrases: menos pelo; por todo el cuerpo; de vez en cuando; todos los dias; miedo a las tormentas; miedo a los petardos
        words: para mas ya tu asi era tiempo uno tan ver esa estado estoy sea sido aqui ella estar tienen caso mis pues cual tipo general cualquier fueron manera forma tenia estaba persona nosotros tenemos dentro lado buen estan casi seguro donde tres cuatro cinco igual ademas desde hasta anos joven quiza quizas tal vez entre si cuanto cuantos \
        abrojo abrojos camina caminar suciedad mugre gordo gorda gordito sobrepeso delgado delgada dieta muchisimo caen cae mechon tenia temporada epoca polen partida partido astillada encarnada lipoma grasiento granos verrugas pliegue pliegues axila axilas parpados mejilla codos lomo ligero ligera ligeramente irritada irritado irritacion comezon sonrosado
        units: kg g gramo gramos kilo kilos
        phrases: se le cae el pelo; se le cae mucho pelo; a mechones; camina normal; camina bien; anda normal; anda bien; en este momento; ahora mismo; muy gordo; muy gorda; esta gordo; esta gorda; que puedo hacer; que debo hacer; que hago; esta sano; esta sana; por lo demas sano; desde siempre; una vez por semana; una vez a la semana
        topic: gord sobrepeso delgad dieta sano sana lipoma mancha suciedad cera abrojo picaz comezon irrita
        """),
        Vocabulary("""
        words: routine confrontare vogliamo tosato tosata tosare acne letame stamattina
        phrases: solo un controllo; solo una visita di routine; vogliamo solo confrontare; odia la spazzola nuova; odia la spazzola; non gli piace la spazzola; non le piace la spazzola; tolta una piccola zecca; tolta una zecca; tolto una zecca; zecca tolta; andra via; la conosciamo gia; macchiato dalla lettiera; becco e un po lungo; becco e troppo lungo; in muta; fa la muta; sta facendo la muta; cambia la pelle; cambia pelle; mio padre dice; mia madre dice; l anno scorso
        theme: routine controllo allevator spazzol acne confront tosat tosare muta becco cambia
        words: il lo la i gli le l sono un una uno di del della dello dei delle d da dal al alla sul sulla sulle tra fra in nel nella e con per si suo sua suoi mio mia ha e che ieri oggi mattina sera settimana settimane mese mesi giorno giorni anno anni scorsa po molto molta spesso volte sempre abbastanza \
        sinistro sinistra destro destra davanti dietro vecchia vecchio anche cane cagna gatto gatta coniglio uccello cucciolo \
        gratta grattano grattarsi leccarsi nuovo nuova vicino intorno sottile rosa rosato muta estate inverno giardino bagno spazzola passeggiata ancora anteriore posteriore anca guancia prude lecca leccano scuote starnutisce strofina lacrima lacrimano puzza orecchio orecchie orecchi occhio occhi palpebra zampa zampe polpastrelli dito dita unghia unghie coda schiena dorso spalla fianco mento naso pelo mantello pelle dente denti bocca gomito \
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
        words: noi nostro nostra quando perche ora adesso ultimamente se ma questo questa questi queste quello come tutto tutta tutti tutte c ci sono essere hanno abbiamo ne po davvero piuttosto \
        divano letto coperta tappeto cesta cuccia cucina bosco parco prato spiaggia lago pioggia neve primavera autunno collare pettorina guinzaglio pettine pettinato toelettatore toelettatura tagliato tagliare taglio spazzolare spazzolato lavato \
        rotolato rotola fango russa gioca giocare giocherellone abbaia annusa corre scava nuota curioso curiosa rilassato rilassata contento contenta felice vivace bambini famiglia casa \
        labbro labbra gengiva gengive sedere sederino baffi ciglia sperone annodato annodata nodi nodo aggrovigliato arruffato riccio lucido lucida unto unta ruvido ruvida callo lentiggine ruga rughe pigment* grigio grigia bianco bianca bianchi bianche chiaro chiara scuro colore consumato sfregato \
        dentista veterinario vaccinato vaccinata vaccino controllo guarito guarita guarisce ricresce ricresciuto screpolat* spezzata scheggiata bagnato bagnata pulisce puliscono cerume brufoletto pallina polpastrello
        coat: pelo mantello peli
        tint: giall
        teeth: dente denti tartaro cerume
        phrases: un po; un poco; tanto pelo; tanti peli; piu del solito; piu dell anno scorso; come sempre; come al solito; dorme sulla schiena; dorme tanto; dorme bene; dorme sul divano; fa le fusa; cambiato crocchette; cambiato le crocchette; cambiato cibo; cibo nuovo; nuovo cibo; nuove crocchette; crocchette nuove; nuovo shampoo; shampoo nuovo; da allora; quasi sparito; quasi sparita; quasi guarito; quasi guarita; va meglio; sta meglio; gia meglio; \
        con appetito; mangia con appetito; mangia con buon appetito; buon appetito; ha appetito; troppo lunghe; denti da latte; perde i denti da latte; denti nuovi; che cos e; cos e; cosa puo essere; e normale; e grave; devo preoccuparmi; devo andare dal veterinario; zoppica un po; zoppica leggermente; zoppica appena; sono da tagliare; vanno tagliate; tutto normale; tutto bene; sta bene; al sole; nessun dolore; \
        e ingrassato; e ingrassata; ingrassato un po; un po grassottello; non gli da fastidio; non le da fastidio
        words: ho visto trovato notato sembra puo deve solo soltanto prima dopo quindi anche gennaio febbraio marzo aprile maggio giugno luglio agosto settembre ottobre novembre dicembre ciao grazie foto immagine domanda sapere vorrei peso pesa eta sere mattine fine inizio \
        zona zone punto punti nero neri nera nere scuri scure puzzano odore odora grattare leccare starnutire strofinare criceto cavia pappagallo pappagallino ratto cuccioli gattini razza incrocio meticcio labrador barboncino bassotto terrier pastore maschio femmina dietro \
        piccola piccolo piccole piccoli parte punta interno esterno sopra sotto fronte guancia coscia polvere sporco sporca pulito puliti sabbia terra sensibile neo cambia cambiare cambiando all dell sull nell l gli i dai
        gums: gengiv labbr bocca lingua
        pale: bianco bianca bianchi bianche grigio grigia chiaro chiara scuro scura
        phrases: senza pelo; senza peli; per il resto sta bene; per il resto tutto bene; per il resto bene; non gli da fastidio; non le da fastidio; vorrei sapere se; di 2 mesi; di 3 mesi; di 4 mesi; il pelo e spento; pelo spento; va bene; mangia e beve bene; mangia e beve normalmente; cambia i denti; sta cambiando i denti
        words: o ne dove recentemente ultimi ultime una due volta alcune alcuni diversi diverse stesso stessa simile circa esattamente purtroppo poi infine durante fino ogni ancora tuttavia pero mentre altro altri altre altra \
        stato stata andato andata va andare viene venire da dare dato fare fatto messo mettere inizia iniziato guardo guardare controllo controllare controllato serve vuole voglio provo provare toccare tocco sentire sento mi ti io credo penso dice dire detto causa grazie \
        nuotato nuotare secchi secche marroni sale strada pozzanghera fiume mare acqua vacanza vacanze viaggio uscita campo campi foglie fieno paglia gabbia recinto conigliera acquario ciotola appuntamento clinica visita \
        cura cure pulizia pulire accorciare lungo lunga lunghi corto corta corti corte \
        lobo narice narici sopracciglio angolo mascella mandibola incisivo incisivi molare molari canino canini alto basso costole fianchi ginocchio ginocchia pollice groppa capezzolo capezzoli ombelico guance \
        spesso spessa folto folta morbidi arancione crema beige verde fulvo maculato tigrato ciocca ciocche ciuffo ciuffi \
        secchezza scolorito segno segni appiccicoso appiccicosa puzzare muffa pesce \
        trasloco ospiti amico amici fratello sorella gatti cani animali animale rifugio canile adottato adottata allevatore sterilizzato sterilizzata castrato castrata ragazzo ragazza nonno nonna anziano anziana \
        sverminato sverminata prevenzione regolare regolarmente quotidiano settimanale mensile ora ore minuti
        size: piccol grande grosso tond rotond
        still: solo soltanto puo sdraiato sdraiata seduto seduta sotto letto divano coperta tappeto cesta cuccia cuscino scuro scura
        topic: punti gratta prude lecc sternut starnut scuot strofin muta perde pelo peli mantello unghi dente denti tartaro forfora verruca brufol zecca pulc alito cerume gioca giocare fusa russa zoppic peso pesa rotol fango bagno spazzol toelett pigment crosta orecchi polpastrell zampa zampe pelle naso callo ruga crocchett appetito vaccin ross abbaia lacrim puzza odor neo lentiggin
        phrases: meno pelo; di prima; su tutto il corpo; ogni tanto; di tanto in tanto; tutti i giorni; paura dei temporali; paura dei botti
        words: piu su ad cui era ed cosa loro sia ai cosi degli alle fa chi quanto tempo nei gia sei quella secondo hai proprio modo nelle nello nella vi qui sta tu siamo quel tale qualche quale aveva dalle sara erano avere vedere forse invece agli fosse allora posto tipo quelli tre quattro cinque due a tuo mie miei certo giovane quasi periodo momento \
        cammina camminare grasso grassa sovrappeso magro magra dieta facendo fa cade cadono ciuffo stagione polline rotta spezzata scheggiata incarnita lipoma brufoli verruche pieghe piega ascella ascelle palpebre gomiti leggero leggera leggermente irritata irritato irritazione prurito sporcizia arrossata arrossato arrossamento
        units: kg g grammo grammi chilo chili
        phrases: sta facendo la muta; a ciuffi; cammina normalmente; cammina bene; in questo periodo; in questo momento; troppo grasso; troppo grassa; troppo secca; cosa posso fare; cosa devo fare; che fare; e sano; e sana; per il resto sano; da anni; da sempre; una volta alla settimana; e grasso
        topic: grass sovrappeso magr dieta sano sana lipoma macchia sporc cerume prurito irrita arross
        """),
        Vocabulary("""
        words: rotina verificacao comparar queremos tosquiar tosquia estrume acne
        phrases: so uma verificacao; so um controlo; so queremos comparar; detesta a escova nova; detesta a escova; nao gosta da escova; tiramos uma carraca pequena; tiramos uma carraca; tiramos a carraca; a cor vai desaparecer; ja conhecemos; e preciso tosquiar; cheira muito mal; cheira mal; o bico esta um pouco comprido; o bico esta comprido; esta na muda; na muda; muda de pele; a mudar de pele; a mudar a pele; muda de penas; o meu pai diz; a minha mae diz; no ano passado
        theme: rotina verificac controlo criador escova acne compar tosqui muda mudar bico
        words: ele ela o a os as um uma uns umas de do da dos das no na nos nas ao em entre e com por se lhe seu sua seus suas meu minha esta tem que desde ontem hoje manha noite semana semanas mes meses dia dias ano anos passada muito muita muitos vezes sempre bastante \
        esquerdo esquerda direito direita frente atras velha velho tambem cao cadela gato gata coelho passaro cachorro \
        coca cocam lamber novo nova perto volta fina fino rosa rosado muda verao inverno jardim banho escova passeio outra dianteira traseira anca lambe lambem sacode espirra esfrega lacrimeja lacrimejar chora cheira orelha orelhas ouvido olho olhos palpebra pata patas almofada dedo dedos unha unhas cauda rabo dorso costas ombro lado queixo nariz pelo pelos pele dente dentes boca cotovelo \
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
        words: nos nosso nossa quando porque agora ultimamente se mas este esta estes estas esse isso isto como todo toda todos todas sobre ha sao ser foi pela pelo mesmo la \
        sofa cama manta tapete cesto cozinha bosque parque prado praia lago chuva neve primavera outono coleira arnes trela pente pentear penteado tosquia tosquiado tosquiada cortado cortada cortar corte escovar escovado lavado \
        rebolou rebola lama ronrona ressona brinca brincar brincalhao brincalhona ladra cheira corre escava nada alegre curioso curiosa relaxado relaxada contente feliz criancas familia casa \
        labio labios gengiva gengivas rabinho traseiro bigodes pestanas esporao emaranhado emaranhada nos no encaracolado brilhante oleoso oleosa aspero aspera calo sarda ruga rugas pigment* cinzento cinzenta branco branca brancos brancas claro clara escuro cor gastou gasto rocou \
        dentista veterinario vacinado vacinada vacina consulta curado curada cura cresce gretada gretadas partida lascada molhado molhada limpa limpam cera borbulhinha almofadas mudar muda
        loses: perde larga
        tint: amarel
        teeth: dente dentes tartaro cera
        phrases: um pouco; mais do que o habitual; mais do que o normal; mais do que no ano passado; como sempre; como de costume; dorme de costas; dorme bem; dorme no sofa; mudamos a racao; mudamos de racao; mudei a racao; racao nova; nova racao; comida nova; champo novo; desde entao; quase curada; quase curado; quase desapareceu; esta melhor; ja melhor; a melhorar; com apetite; come com apetite; come com bom apetite; bom apetite; tem apetite; \
        demasiado compridas; muito compridas; dentes de leite; perde os dentes de leite; dentes novos; o que e isto; o que e; o que pode ser; e normal; e grave; devo preocupar me; devo ir ao veterinario; coxeia um pouco; coxeia ligeiramente; coxeia muito pouco; precisam de ser cortadas; tudo normal; tudo bem; esta bem; ao sol; sem dor; sem dores; engordou um pouco; engordou; um pouco gordinho; nao o incomoda; nao a incomoda
        words: vi visto encontrei notei reparei parece pode deve so apenas antes depois entao tambem janeiro fevereiro marco abril maio junho julho agosto setembro outubro novembro dezembro ola obrigado obrigada foto imagem pergunta saber gostava queria peso pesa idade noites tarde tardes manhas fim inicio bom boa \
        zonas ponto pontos preto pretos preta pretas escuros escura cheiram cheiro cocar lamber espirrar esfregar sacudir hamster porquinho india periquito papagaio rato gatinhos raca cruzado rafeiro labrador caniche terrier pastor macho femea \
        pequena pequeno pequenas pequenos parte ponta interior exterior cima baixo testa bochecha coxa po sujo suja limpo limpos areia terra sensivel sinal muda mudar mudando
        gums: gengiv labio boca lingua
        pale: branco branca brancos brancas cinzento cinzenta claro clara escuro escura
        phrases: sem pelo; sem pelos; de resto esta bem; de resto tudo bem; de resto esta tudo bem; nao o incomoda; nao a incomoda; gostava de saber se; queria saber se; de 2 meses; de 3 meses; de 4 meses; come e bebe bem; come e bebe normalmente; muda os dentes; esta a mudar os dentes
        words: ou nem onde recentemente ultimos ultimas uma duas varias varios alguns algumas diferentes mesma parecido aproximadamente exatamente infelizmente logo finalmente durante ate cada ainda embora enquanto outro outros outras \
        foi ido vai ir vem vir da dar dado fazer fez feito fica posto por comecou comeca comecar olhar vejo ver verificar verifico verificado precisa quer quero queria tento tentar tocar sentir sinto me eu acho penso diz dizer disse causa \
        nadou nadar secas secos castanhos castanha sal estrada poca rio mar agua ferias viagem saida campo folhas feno palha gaiola cercado coelheira aquario comedouro taca marcacao clinica \
        cuidado cuidados limpeza limpar aparar aparadas longo longa longas curto curta curtos curtas \
        lobulo narina narinas sobrancelha canto maxilar mandibula incisivo incisivos molar molares canino caninos cima costelas ancas joelho joelhos polegar garupa mamilo mamilos umbigo bochechas \
        grosso grossa espesso espessa macio macia laranja creme bege verde malhado tigrado madeixa tufo tufos \
        secura descolorado marca marcas pegajoso pegajosa cheirar bolor peixe \
        mudanca visitas amigo amigos irmao irma gatos caes animais animal abrigo canil adotado adotada criador esterilizado esterilizada castrado castrada rapaz menina avo idoso idosa \
        desparasitado desparasitada prevencao regular regularmente diario diaria semanal mensal hora horas minutos
        size: pequen grande redond
        still: so apenas pode deitado deitada sentado sentada debaixo cama sofa manta tapete cesto almofada escuro escura
        topic: ponto coca cocar lamb espirr sacod esfreg muda mudar perde larga pelo pelos unha dente tartaro caspa verruga borbulh carraca pulga halito cera brinca brincar ronrona ressona coxeia peso pesa rebol lama banho escov tosqui pigment crosta orelha ouvido almofadas pata patas pele nariz calo ruga racao apetite vacina vermelh ladra lacrimej chora cheir sarda sinal
        phrases: menos pelo; por todo o corpo; de vez em quando; todos os dias; medo de trovoada; medo de foguetes
        words: para mais ja voce tudo aqui assim tempo essa eles tenho vez aos ser tao forma seja qualquer sim alguem coisa tinha estava ter tres caso pois quase dentro tipo eu estou vou nossos dele dela deste desta quatro cinco talvez quanto lado geral foram isso jovem altura \
        carrapicho carrapichos anda andar caminha sujidade sujo gordo gorda gordinho excesso magro magra dieta imenso cai caem tufo epoca estacao polen partida lascada encravada lipoma verrugas borbulhas prega pregas axila axilas palpebras cotovelos leve ligeiro ligeira ligeiramente irritada irritado irritacao comichao avermelhada avermelhado
        units: kg g grama gramas quilo quilos
        phrases: aos tufos; anda normalmente; anda bem; neste momento; de momento; muito gordo; muito gorda; excesso de peso; o que posso fazer; o que devo fazer; que fazer; esta saudavel; e saudavel; de resto saudavel; ha anos; desde sempre; uma vez por semana
        topic: gord magr excesso dieta saudavel lipoma mancha suj cera comichao irrita avermelh carrapicho
        """),
        Vocabulary("""
        words: routinecontrole routine vergelijken geschoren scheren trimmen acne gebitsreiniging vanochtend koeienmest linksboven linksonder rechtsboven rechtsonder
        phrases: zit wat in de klit; zit in de klit; gewoon een routinecontrole; alleen een controle; alleen vergelijken; haat de nieuwe borstel; haat de borstel; houdt niet van de borstel; dat kennen we al; de kleur weggaat; schoonmaak is in; snavel is wat lang geworden; snavel is wat lang; snavel is te lang; in de rui; is aan het vervellen; aan het vervellen; door het strooisel; mijn vader zegt; mijn moeder zegt; vorig jaar
        theme: routine controle fokker borstel acne vergelijk geschoren scheren rui vervel snavel
        words: hij zij ze het de een zijn haar mijn aan op in om tussen onder achter naast en met na van uit sinds is heeft wordt gisteren vandaag ochtend avond week weken maand maanden dag dagen jaar vorige paar beetje wat licht lichte vaak soms altijd vrij veel \
        linker rechter links rechts voor oud oude ook nog hond teefje kat poes konijn vogel puppy kitten \
        krabt krabben nieuw nieuwe bij rond dun dunne roze rui verhaart zomer winter tuin bad borstel wandeling weer voorpoot achterpoot heup wang waarschijnlijk jeukt jeuk likt likken schudt niest wrijft traant tranen ruikt stinkt oor oren oog ogen ooglid poot poten pootje teen tenen nagel nagels staart rug schouder zij flank kin neus vacht haar haren huid tand tanden bek elleboog \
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
        words: we wij onze ons als wanneer omdat nu momenteel dat dit deze die daar er maar dan zo best echt helemaal alle elke ander andere anders hebben zijn was zit door zich \
        bank sofa bed deken kleed mand keuken bos park weide strand meer regen sneeuw lente herfst halsband tuigje riem kam gekamd trimsalon getrimd geknipt knippen geborsteld borstelen gewassen gebadderd \
        gerold rolt modder snurkt spint speelt spelen speels blaft snuffelt rent graaft zwemt kwispelt nieuwsgierig ontspannen tevreden blij levendig kinderen gezin huis thuis \
        lip lippen tandvlees billen kont snorharen wimpers bijklauw klit klitten geklit knoop knopen krullend glanzend glanst vet vettig ruw ruwe eelt sproet rimpel rimpels pigment* grijs grijze wit witte witjes licht donker kleur geschuurd schuurt afgesleten \
        tandarts dierenarts ingeent gevaccineerd vaccinatie controle genezen geneest groeit terug gebarsten gescheurd nat natte schoon oorsmeer pukkeltje bultje plekje vlekje korstje pootjes haartjes voetkussen voetkussens zooltje zooltjes
        tint: geel gele gelig
        teeth: tand tanden tandsteen oorsmeer
        phrases: meer dan anders; meer dan normaal; meer dan vorig jaar; zoals altijd; net als altijd; op zijn rug slaapt; op haar rug slaapt; slaapt op zijn rug; slaapt op haar rug; slaapt goed; slaapt op de bank; op de bank; ander voer; nieuw voer; van voer gewisseld; van voer veranderd; nieuwe shampoo; sindsdien; bijna weg; al weg; bijna genezen; gaat beter; wordt beter; al beter; met smaak; eet met smaak; eet met goede eetlust; goede eetlust; heeft eetlust; te lang; \
        krijgt nieuwe tanden; nieuwe tanden; melktanden; wisselt zijn tanden; wat is dit; wat is dat; wat kan dit zijn; wat kan het zijn; is dit normaal; is dat normaal; is het erg; is dit erg; moet ik me zorgen maken; moet ik naar de dierenarts; hinkt een beetje; hinkt licht; loopt een beetje mank; loopt licht mank; moeten geknipt worden; alles normaal; alles goed; gaat goed met hem; gaat goed met haar; in de zon; geen pijn; geen last; is aangekomen; een beetje dik; iets te dik
        words: heb gezien gevonden gemerkt ontdekt lijkt kan moet zou alleen vooral daarna dus of januari februari maart april mei juni juli augustus september oktober november december hallo bedankt foto vraag weten graag wil gewicht weegt leeftijd avonds ochtends avonden s einde begin ze hem \
        plekken puntje puntjes punten zwart zwarte zwarts donkere ruiken geur krabbelt likken niezen wrijven schudden hamster cavia parkiet papegaai rat pup pups kittens ras kruising labrador poedel teckel terrier retriever herder reu wisselt wisselen \
        kleine kleintje deel punt binnenkant buitenkant bovenkant onderkant voorhoofd dij rechteroor linkeroor rechteroog linkeroog ooglid stof vies vieze zand aarde gevoelig moedervlek wratje wratjes
        swelling: oog ogen poot oor borst buik nek keel gezicht kop rechteroog linkeroog
        gums: tandvlees lip lippen bek tong
        pale: wit witte witjes grijs grijze licht lichte donker donkere
        phrases: maanden oud; weken oud; jaar oud; verder gaat het goed; verder alles goed; verder is hij gezond; verder is ze gezond; hij heeft er geen last van; heeft er geen last van; zij heeft er geen last van; ze heeft er geen last van; wil graag weten of; goed is; pup van 4 maanden; eet en drinkt goed; eet en drinkt normaal
        words: naar geweest eerst eerder onlangs laatst een twee keer keren enkele verschillende hetzelfde zelfde soortgelijk ongeveer precies helaas toen later eindelijk tijdens tot elk steeds toch hoewel terwijl andere \
        gaat gaan komt komen geeft geven gegeven doet doen gedaan maakt maken gemaakt begint begonnen kijken kijk gekeken controleren gecontroleerd nodig wilt willen proberen aanraken voelt voelen mij ik je denk zeg zegt gezegd door vanwege \
        zwom zwemmen puistje puist puistjes strooizout zout plas rivier zee water vakantie reis uitje veld velden bladeren hooi stro kooi hok ren aquarium bak bakje voerbak afspraak kliniek praktijk \
        verzorging schoonmaken knippen vijlen langer kort korte kortere bruine bruin \
        oorlel oorpunt neusgat neusgaten wenkbrauw hoek hoekje kaak snijtand snijtanden kies kiezen hoektand hoektanden boven onder ribben heupen knie knieen duim onderkant tepel tepels navel wangen \
        donzig oranje creme beige groen rossig gevlekt gestreept pluk plukken plukjes \
        droogte verkleurd verkleuring streep kras krasje plakkerig stinken muf vis \
        verhuisd bezoek vriend vrienden broer zus katten honden dieren dier asiel geadopteerd fokker gesteriliseerd gecastreerd jongen meisje opa oma ouder oudere \
        ontwormd preventie regelmatig dagelijks wekelijks maandelijks uur uren minuten
        size: klein groot grote rond
        still: alleen kan ligt liggen zit zitten onder bed bank sofa deken kleed mand kussen donker donkere
        topic: puntjes smaak krab jeuk likt likken schud niest niezen wrijf wrijv verhaar rui haar haren vacht nagel tand tanden tandsteen roos wrat pukkel puist teek vlo adem oorsmeer speelt spelen spint snurkt hinkt mank gewicht weegt gerold modder bad borstel geborsteld trimsalon pigment korst oren oor voetkussen poot poten huid neus eelt rimpel voer eetlust gevaccineerd vaccinatie rood rode roodheid blaft traan tranen ruikt ruiken stinkt sproet moedervlek
        phrases: minder haar; minder vacht; minder haren; over zijn hele lijf; over haar hele lijf; af en toe; elke dag; bang voor onweer; bang voor vuurwerk
        words: al wel worden ben hoe waar hun zien moeten eens heel mee zoals iets ja waarom alles even gewoon hele iemand aantal hebt samen vinden allemaal vind want misschien zeker natuurlijk bijna jaren moment drie vier vijf eigenlijk soort had was hadden waren kunnen hier jong jonge ongeveer sommige via \
        klis klissen vuil viezigheid gewandeld wandelen loopt lopen dik dikkerd overgewicht mollig slank dieet flink valt vallen seizoen pollen gescheurde ingegroeid lipoom puistjes wratten plooi plooien oksel oksels oogleden ellebogen lichtjes geirriteerd irritatie roodachtig rossige zij
        units: kg g gram kilo
        phrases: loopt normaal; loopt goed; in plukken; valt uit; valt in plukken uit; op dit moment; op het moment; in de rui; te dik; te zwaar; te droog; te vet; wat kan ik doen; wat moet ik doen; wat helpt; is gezond; is verder gezond; verder gezond; al jaren; sinds jaren; een keer per week; ze loopt normaal
        topic: dik overgewicht slank dieet gezond lipoom vlek vuil irrita geirrit klis bult
        """),
        Vocabulary("""
        words: rutynowa rutynowe rutynowy porownac ostrzyc strzyzenie tradzik lutym styczniu marcu
        phrases: tylko rutynowa kontrola; w normie; kolor zniknie; nie znosi nowej szczotki; nie znosi szczotki; nie lubi szczotki; usunelismy malego kleszcza; usunelismy kleszcza; kleszcz usuniety; chcemy tylko porownac; juz to znamy; kamien nazebny; u gory; w krowim lajnie; za uszami; trzeba go ostrzyc; trzeba ja ostrzyc; dziob troche za dlugi; dziob jest za dlugi; przechodzi wylinke; w trakcie wylinki; tata mowi; mama mowi; w zeszlym roku
        theme: rutynow kontrol hodowc szczotk porown ostrzyc strzyz tradzik nazebn koltun wylink dziob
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
        words: my nasz nasza nasze gdy kiedy bo teraz ostatnio obecnie ten ta to te tego tym tej ale jak wszystko caly cala cale inny inna inne juz sa byl byla bardzo jeszcze jakas jakis jakies ktory ktora \
        kanapa kanapie sofa sofie lozko lozku koc kocu dywan dywanie koszyk kuchnia kuchni las lesie park parku laka lace plaza jezioro deszcz deszczu snieg sniegu wiosna jesien zimowa letnia obroza obrozy szelki smycz grzebien czesany czesana czesanie groomer fryzjer strzyzony strzyzenie obciete obciac wyczesany wykapany wykapana \
        wytarzal wytarzala tarza blocie bloto mruczy chrapie bawi bawic szczeka wacha biega kopie plywa merda zabawowy ciekawski ciekawska zrelaksowany zadowolony zadowolona radosny radosna dzieci rodzina domu dom \
        warga wardze wargi dziaslo dziasla pupa pupie wasy rzesy ostroga skoltuniona skoltunione koltun koltuny splatana splatane krecona blyszczaca lsniaca tlusta szorstka szorstkie odcisk pieg zmarszczka pigment* szary szara siwa siwe siwy bialy biala biale jasna jasny ciemna ciemny kolor wytarla wytarta \
        dentysta weterynarz weterynarza szczepiony szczepiona szczepienie kontrola zagojone zagojona zagojony goi odrasta odrosla popekane peknieta pekniety mokra mokry czysci woskowina lojotok krostka wlos wlosy
        tint: zolt
        teeth: zab zeby zebow kamien woskowin
        phrases: wiecej niz zwykle; wiecej niz w zeszlym roku; jak zawsze; jak zwykle; spi na plecach; spi dobrze; spi na kanapie; zmienilismy karme; zmiana karmy; zmienilam karme; zmienilem karme; nowa karma; nowa karme; nowy szampon; od tego czasu; od tamtej pory; prawie zniknela; prawie zniknal; prawie zniknelo; prawie zagojona; prawie zagojone; jest lepiej; juz lepiej; z apetytem; je z apetytem; je z duzym apetytem; dobry apetyt; ma apetyt; \
        za dlugie; mleczne zeby; zeby mleczne; wymienia zeby; nowe zeby; co to jest; co to moze byc; czy to normalne; czy to grozne; czy to powazne; czy mam sie martwic; czy isc do weterynarza; lekko kuleje; troche kuleje; kuleje troche; kuleje lekko; trzeba obciac; do obciecia; wszystko dobrze; wszystko w porzadku; czuje sie dobrze; na sloncu lezy chetnie; bez bolu; przytyl; przytyla; troche przytyl; troche gruby; nie przeszkadza mu; nie przeszkadza jej; duzo siersci
        words: widze widac znalazlam znalazlem zauwazylam zauwazylem wyglada wydaje moze tylko glownie potem wiec tak styczen luty marzec kwiecien maj czerwiec lipiec sierpien wrzesien pazdziernik listopad grudzien dzien dobry dziekuje zdjecie pytanie wiedziec chce chcialabym chcialbym czy waga wazy wiek wieczorami rano wieczor koniec poczatek zimy lata wiosny jesieni miesiacu tygodniu \
        lyse lysy lysa miejsca kropki kropka kropek czarne czarny czarna ciemne pachna zapach drapac lizac kichac trzec chomik swinka morska papuga papuzka szczur szczeniaki kociak rasa mieszaniec labrador pudel jamnik terier owczarek samiec samica prawym lewym prawego lewego uchem okiem lokciem matowe matowy \
        male mala maly czesc koniuszek wewnatrz zewnatrz gorze dole czolo policzek udo kurz brudny brudne czyste czysty piasek wrazliwa pieprzyk wymienia lokciach zadna
        gums: dziasl warg pysk jezyk
        pale: bialy biala biale szary szara siwa siwe siwy jasna jasny ciemna ciemny ciemne
        phrases: poza tym wszystko dobrze; poza tym wszystko w porzadku; poza tym jest zdrowy; poza tym jest zdrowa; poza tym czuje sie dobrze; chce wiedziec; jest dobra; je i pije dobrze; je i pije normalnie; ma 4 miesiace; ma 3 miesiace; ma 2 miesiace
        words: niz wczesniej ostatnim raz dwa kilka kilku rozne rozny samo podobne podobny okolo dokladnie niestety pozniej nastepnie wreszcie podczas dopoki kazdy kazda codziennie ciagle jednak chociaz inne \
        idzie poszedl poszla byc bylo byli daje dac dal zrobic zrobil robi zaczelo zaczal zaczela patrze patrzec sprawdzam sprawdzic sprawdzone potrzebuje chce chcialbym probuje dotyka dotykac czuje mnie mi ja mysle mowi powiedzial powodu od u za \
        plywal plywac pryszcz pryszcze kapieli kapiel jeziorze poduszki soli sol szorstki droga kaluza rzeka rzece morze morzu woda wody wakacje wycieczka pole polu liscie siano slomie zagroda akwarium miska wizyta klinika gabinet groomera \
        pielegnacja czyszczenie czyscic przycinac przyciete dlugi dluga krotki krotka krotkie dluzsze krotsze \
        koncowka nozdrze nozdrza brew kacik szczeka siekacz siekacze trzonowy trzonowe kiel kly gorne dolne zebra biodra kolano kolana kciuk sutek sutki pepek policzki lap lapach lapek \
        gruba gruby gesta gesty puszysta pomaranczowy kremowy bezowy zielony rudy laciaty pregowany kepka kepki kepkami \
        suchosc przebarwienie przebarwiona slad slady lepki lepka smierdzi smierdza plesn ryba \
        przeprowadzka goscie przyjaciel brat siostra koty psy zwierzeta zwierze schronisko adoptowany adoptowana hodowca sterylizowana kastrowany chlopak dziewczynka dziadek babcia starszy starsza \
        odrobaczony odrobaczona profilaktyka regularnie tygodniowo miesiecznie godzina godziny godzin minut
        size: mal duz okragl
        still: tylko moze lezy lezec siedzi siedziec pod lozko lozku lozkiem kanapa kanapie sofa sofie koc kocu dywan dywanie poduszka ciemna ciemny ciemne
        topic: krop drap swedz liz trzep kich ociera linie gubi siers siersc pazur zab zeby lupiez brodawk krost pryszcz kleszcz pchl woskowin bawi mruczy chrapie kuleje waga wazy tarza wytarz bloci kapiel szczotk czesan pigment strup uszy ucho uchu poduszki lapa lapy lape skora skore nos odcisk zmarszcz karm apetyt szczepi czerwon zaczerwien szczeka lzawi pachn smierdz zapach pieg pieprzyk oddech
        phrases: mniej siersci; od czasu do czasu; na calym ciele; codziennie rano; boi sie burzy; boi sie fajerwerkow; z powodu; za prawym uchem; za lewym uchem
        words: do co dla przez oraz bedzie sobie ich mam jesli ktore jako jestem cos ci tam gdzie lub wiem mozna przed chyba takze tu tych rowniez ktos wlasnie albo czas maja bardziej dlaczego nad im mamy innych temu beda byly nam ktorych prostu razem taki dlatego moje naprawde miec moga osoby moim czym oczywiscie pewnie miejscu piec cztery trzy mial miala miec mlody mloda zwykle calkiem calego \
        rzep rzepy brud brudu wypada wypadaja linienie chodzi chodzic gruby gruba otyly nadwaga nadwage szczuply szczupla dieta dieta mocno sezon pylki pekniety wrosniety tluszczak pryszcze brodawki fald faldy pacha pachy powieki lokcie lekki lekka lekkie podrazniona podraznione podraznienie swiad zarozowiona
        units: kg g gram gramow kilo kilogramow
        phrases: kepkami wypada; chodzi normalnie; chodzi dobrze; w tej chwili; w tym momencie; za gruby; za gruba; za ciezki; za sucha; co robic; co moge zrobic; co powinnam zrobic; co powinienem zrobic; jest zdrowy; jest zdrowa; poza tym zdrowy; poza tym zdrowa; od lat; od zawsze; raz w tygodniu; co to za
        topic: grub nadwag szczupl diet zdrow tluszcz plam brud podrazn swiad guzek rzep
        """)
    ]
}
