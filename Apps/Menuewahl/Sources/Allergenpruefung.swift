import Foundation

/// Eigene Prüfung am Gerät: sucht in Gerichtsname, Beschreibung und Kürzeln der Karte nach dem, was zu einer Einschränkung nicht passt.
/// Sie ergänzt den KI-Dienst und hebt seine Warnung nie auf. Sie kennt nicht jedes Gericht: Kein Treffer heißt „unklar, bitte fragen“,
/// nie „verträglich“.
enum Allergenpruefung {
    /// Text, zum Suchen vorbereitet.
    struct Suchtext {
        /// Wörter klein und ohne Akzente, mit Leerzeichen getrennt, eines davor und danach.
        fileprivate var text: String
        fileprivate var glutenfrei = false
        fileprivate var laktosefrei = false
        /// Derselbe Text für die Ernährung, ohne die Teile, die auf der Karte selbst „vegetarisch“ oder „vegan“ heißen; `nil` = nichts davon.
        fileprivate var ohneVegetarisches: Ernaehrungstext?
        fileprivate var ohneVeganes: Ernaehrungstext?
        fileprivate var angeboten: Restriction?

        fileprivate func istAngeboten(_ kennung: String) -> Bool {
            angeboten == .vegan || (angeboten == .vegetarian && Allergenpruefung.totesTier.contains(kennung))
        }
    }

    fileprivate struct Ernaehrungstext {
        /// Hier zählt, was offen dasteht („Speck“).
        var offen: String
        /// Hier zählen auch Gerichte, in denen es üblich ist. Heißt das ganze Gericht vegan, ist das leer: „Vegane Lasagne“ ist keine Fleischlasagne.
        var gerichte: String
    }

    // MARK: Text vorbereiten

    static func woerter(_ text: String) -> [String] {
        var klar = text.lowercased()
        for (von, nach) in [("ß", "ss"), ("œ", "oe"), ("æ", "ae"), ("ł", "l"), ("ø", "o"), ("ı", "i")] {
            klar = klar.replacingOccurrences(of: von, with: nach)
        }
        return klar.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "en_US"))
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }
    }

    private static let ohne: Set<String> = ["ohne", "without", "senza", "sans", "sin", "sem", "zonder", "bez"]
    /// „Auf Wunsch ohne Nüsse“ heißt: Es sind welche drin. Dann zählt keine Angabe wie „ohne“ oder „vegan“.
    private static let wahlweise: Set<String> = [
        "wunsch", "moglich", "wahlweise", "auch", "oder", "option", "optional", "available", "request", "can", "or", "also", "possible", "demande", "ou", "aussi",
        "disponible", "opcion", "opcional", "o", "tambien", "richiesta", "anche", "possibile", "oppure", "pedido", "tambem", "opcao", "verzoek", "ook", "mogelijk", "of",
        "mozliwosc", "zyczenie", "lub", "takze", "opcja",
        "opzione", "opzioni", "opciones", "options", "opcoes", "opties", "kann", "konnen", "anfrage", "nachfrage", "statt", "puede", "pueden", "peut", "peuvent", "puo", "possono", "pode", "podem", "kan", "kunnen", "aanvraag", "moze", "mozna"
    ]

    /// Damit bietet eine Karte etwas an, das man eigens bestellen muss: „vegan erhältlich“, „vegane Variante“, „make it vegan“.
    private static let angebot: Set<String> = [
        "wunsch", "moglich", "wahlweise", "auch", "option", "options", "optional", "available", "request", "can", "also", "possible", "demande", "aussi", "disponible", "disponibles", "opcion", "opciones", "opcional", "tambien",
        "richiesta", "anche", "possibile", "opzione", "opzioni", "pedido", "tambem", "opcao", "opcoes", "verzoek", "ook", "mogelijk", "optie", "opties", "mozliwosc", "zyczenie", "takze", "opcja", "kann", "konnen", "anfrage", "nachfrage",
        "puede", "pueden", "peut", "peuvent", "puo", "possono", "pode", "podem", "kan", "kunnen", "aanvraag", "moze", "mozna",
        "erhaltlich", "bestellbar", "verfugbar", "variante", "varianten", "variant", "version", "versionen", "versions", "zubereitbar", "umbestellbar", "machbar", "make", "ask", "frag", "fragen", "aufpreis", "upgrade",
        "supplement", "suplemento", "supplemento", "toeslag", "meerprijs", "doplata", "doplaty", "verkrijgbaar", "bestelbaar", "versie", "wersja", "wersji", "dostepne", "dostepna", "dostepny", "versione", "versao", "disponibile", "disponibili", "disponivel", "disponiveis",
        "lieferbar", "alternative", "alternativen", "vorhanden", "go", "veganised", "veganized", "existe", "pedir", "hacer", "bestellen", "mozliwa", "mozliwe", "mozliwy",
        "bestellung", "absprache", "wahl", "abwandelbar", "umwandelbar", "anpassbar", "zuschlag", "order", "ordered", "demand", "choice", "cost", "add", "adapted", "adaptable", "commande", "choix", "adaptar", "adaptable", "encargo", "elegir", "eleccion", "hace",
        "hacemos", "recargo", "scelta", "ordinazione", "fa", "facciamo", "adattabile", "sovrapprezzo", "encomenda", "escolha", "escolher", "faz", "fazemos", "adaptavel", "bestelling", "keuze", "aanpassen", "passen", "aanpasbaar", "wyboru", "zamowienie",
        "aufschlag", "vorbestellen", "vorbestellung", "umstellbar", "goes", "makes", "swap", "asking", "reservation", "peticion", "cargo", "prenotazione", "pagamento", "overleg", "uzgodnieniu"
    ]
    /// Damit wird aus dem Namen ein Satz („Burger, bei uns bekommst du ihn vegan“): Dann ist nicht sicher, was „vegan“ meint.
    private static let satzWoerter: Set<String> = [
        "es", "gibt", "wird", "werden", "ist", "bei", "falls", "wenn", "nach", "als", "wie", "ihn", "uns", "sie", "nur", "it", "is", "if", "as", "we", "you", "your", "us", "them", "only", "like", "se", "si", "lo", "nous", "vous", "comme", "como", "come", "je", "ons", "wij", "als", "jako", "ci",
        "inspired", "style", "friendly", "stil"
    ]
    /// Im selben Teil wie „vegan“ und davor: „Burger extra vegan“, „nichts für Veganer“.
    private static let satzWoerterDavor: Set<String> = ["extra", "fur", "for", "pour", "para", "per", "por", "voor", "dla", "do"]
    /// Kleine Wörter, die in so einem Angebot stehen dürfen, ohne dass eine Zutat gemeint ist.
    private static let angebotRahmen: Set<String> = [
        "auf", "in", "im", "als", "der", "die", "das", "gegen", "es", "gibt", "zubereitet", "gemacht", "bestellt", "werden", "sie", "uns", "nach", "eine", "einer", "ein", "unser", "unsere", "mit", "euro", "eur",
        "as", "a", "an", "be", "made", "it", "for", "us", "to", "upon", "on", "by", "the", "is", "with", "our", "may", "en", "sur", "au", "etre", "une", "un", "avec", "nous", "de", "la", "le", "ser", "bajo", "con", "una", "su",
        "essere", "come", "com", "uma", "sob", "op", "met", "te", "zijn", "bij", "ons", "na", "w", "jako", "byc", "z", "za", "gericht", "dish", "plat", "plato", "piatto", "prato", "gerecht", "danie",
        "gerne", "gern", "if", "you", "like", "se", "aussi", "only", "at", "extra", "fur", "aux", "pour", "les", "para", "por", "per", "ai", "si", "voor", "naar", "aan", "dla", "do", "wybor", "bitte", "previa", "mediante", "po"
    ]

    /// - Parameter name: Gerichtsname; nur dort zählt „vegan“ oder „vegetarisch“ als Angabe zum ganzen Gericht.
    /// - Parameter karte: was die erklärten Kürzel des Gerichts über „vegan“ und „vegetarisch“ sagen.
    static func suchtext(name: [String], beschreibung: [String] = [], karte: Kartenwort = Kartenwort()) -> [Suchtext] {
        let namen = name.filter { !$0.isEmpty }
        let gericht = hoechste(namen.map { lesart($0).gericht } + [karte.ganz])
        let moeglich = hoechste(namen.map { angeboten($0) } + [karte.moeglich])
        let zeilen = namen.map { ($0, false) } + beschreibung.filter { !$0.isEmpty }.map { ($0, true) }
        return zeilen.map { text, istBeschreibung in
            var liste = woerter(text)
            var ergebnis = Suchtext(text: "")
            let gelesen = lesart(text)
            ergebnis.angeboten = moeglich
            ergebnis.ohneVegetarisches = gelesen.ohne(.vegetarian, gericht: gericht, moeglich: moeglich, istBeschreibung: istBeschreibung)
            ergebnis.ohneVeganes = gelesen.ohne(.vegan, gericht: gericht, moeglich: moeglich, istBeschreibung: istBeschreibung)
            if Set(liste).isDisjoint(with: wahlweise.union(angebot)) {
                let zeile = " " + liste.joined(separator: " ") + " "
                func nennt(_ angaben: [String]) -> Bool { angaben.contains { zeile.contains(" " + $0) } }
                ergebnis.glutenfrei = nennt(["glutenfrei", "gluten free", "glutenfree", "sans gluten", "senza glutine", "sin gluten", "sem gluten", "glutenvrij", "zonder gluten", "bezglutenow", "bez glutenu", "ohne gluten", "without gluten"])
                ergebnis.laktosefrei = nennt(["laktosefrei", "lactosefrei", "lactose free", "sans lactose", "senza lattosio", "sin lactosa", "sem lactose", "lactosevrij", "bez laktozy", "ohne laktose", "zonder lactose"])
                liste = ohneVerneintes(liste)
            } else {
                // „Glutenfrei auf Wunsch“ sagt nichts über das Gericht; das Wort selbst ist aber auch keine Zutat.
                liste.removeAll { istFreiWort($0) }
            }
            ergebnis.text = " " + liste.joined(separator: " ") + " "
            return ergebnis
        }
    }

    /// Wörter ohne jede Deutung von „ohne“ oder „frei“, für die Notiz an der Kamera.
    static func roh(_ worte: [String]) -> Suchtext { Suchtext(text: " " + worte.joined(separator: " ") + " ") }

    private static func istFreiWort(_ wort: String) -> Bool {
        ["frei", "freie", "freier", "freies", "freien", "freiem", "vrij", "vrije"].contains { wort.count > $0.count && wort.hasSuffix($0) } || wort.hasPrefix("bezglut")
    }

    /// Nimmt „ohne Nüsse“, „nussfrei“ und „nut free“ heraus, damit sie keinen Treffer auslösen. Immer nur das eine Wort dahinter oder davor.
    private static func ohneVerneintes(_ liste: [String]) -> [String] {
        var rest: [String] = []
        var index = 0
        while index < liste.count {
            let wort = liste[index]
            if ohne.contains(wort) { index += 2; continue }
            // „Free range“ heißt Freiland und verneint nichts.
            if wort == "free", index + 1 < liste.count, liste[index + 1].hasPrefix("rang") { index += 2; continue }
            if wort == "free" { if !rest.isEmpty { rest.removeLast() }; index += 1; continue }
            if !istFreiWort(wort) { rest.append(wort) }
            index += 1
        }
        return rest
    }

    // MARK: Suchen

    private struct Muster {
        let offen: [[UInt8]]
        let gerichte: [[UInt8]]
        let nicht: [String]
    }

    private static let muster: [String: Muster] = Allergenwoerter.alle.mapValues { liste in
        Muster(offen: teile(liste.offen).map(form), gerichte: teile(liste.gerichte).map(form),
               nicht: teile(liste.nicht).map { $0.contains(" ") ? " " + $0 : $0 })
    }

    private static func teile(_ text: String) -> [String] {
        text.split(whereSeparator: { $0 == "," || $0 == "\n" }).map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
    }

    /// `=x` wird „ x “, `^x` wird „ x“, eine Wortfolge beginnt am Wortanfang, alles andere darf mitten im Wort stehen.
    private static func form(_ eintrag: String) -> [UInt8] {
        if eintrag.hasPrefix("=") { return Array((" " + eintrag.dropFirst() + " ").utf8) }
        if eintrag.hasPrefix("^") { return Array((" " + eintrag.dropFirst()).utf8) }
        return Array((eintrag.contains(" ") ? " " + eintrag : eintrag).utf8)
    }

    private static func enthaelt(_ text: [UInt8], _ muster: [UInt8]) -> Bool {
        guard let erstes = muster.first, text.count >= muster.count else { return false }
        var start = 0
        let ende = text.count - muster.count
        while start <= ende {
            if text[start] == erstes {
                var laenge = 1
                while laenge < muster.count, text[start + laenge] == muster[laenge] { laenge += 1 }
                if laenge == muster.count { return true }
            }
            start += 1
        }
        return false
    }

    /// Steckt diese Kennung (z. B. „tree_nuts“) in einem der Texte?
    /// - Parameter ernaehrung: „vegan“ oder „vegetarisch“ im Namen beruhigt nur, wer sich so ernährt oder kein Schwein isst, nie bei einer Allergie.
    /// - Parameter nurOffen: nur die Zutat selbst zählt, nicht Gerichte, in denen sie üblicherweise steckt (Legende, „Mag ich nicht“).
    static func trifft(_ kennung: String, in texte: [Suchtext], nurOffen: Bool = false, ernaehrung: Bool = false) -> Bool {
        guard let muster = muster[kennung] else { return false }
        return texte.contains { eintrag in
            if kennung == "gluten", eintrag.glutenfrei { return false }
            func bytes(_ roh: String) -> [UInt8] {
                var text = roh
                for wort in muster.nicht where text.contains(wort) { text = text.replacingOccurrences(of: wort, with: " # ") }
                return Array(text.utf8)
            }
            let eigener = !ernaehrung ? nil : totesTier.contains(kennung) ? eintrag.ohneVegetarisches : lebendesTier.contains(kennung) ? eintrag.ohneVeganes : nil
            let offen = bytes(eigener?.offen ?? eintrag.text)
            if muster.offen.contains(where: { enthaelt(offen, $0) }) { return true }
            guard !nurOffen else { return false }
            let gerichte = eigener.map { bytes($0.gerichte) } ?? offen
            return muster.gerichte.contains { enthaelt(gerichte, $0) }
        }
    }

    /// Steht eines der Suchwörter (Schreibweise wie in `Allergenwoerter`) in den Texten?
    static func steht(_ suche: String, nicht: String = "", in texte: [Suchtext]) -> Bool {
        let gesucht = teile(suche).map(form), ausnahmen = teile(nicht)
        return texte.contains { eintrag in
            var text = eintrag.text
            for wort in ausnahmen { text = text.replacingOccurrences(of: wort, with: "#") }
            let bytes = Array(text.utf8)
            return gesucht.contains { enthaelt(bytes, $0) }
        }
    }

    // MARK: Grund zum Zeigen

    /// Nennt dieser eine Text die Allergie? `nurOffen`: nur die Zutat selbst, nicht Gerichte, in denen sie üblich ist.
    static func nennt(_ einschraenkung: Restriction, in text: String, nurOffen: Bool) -> Bool {
        var texte = suchtext(name: [], beschreibung: [text])
        if einschraenkung == .lactose { texte = texte.filter { !$0.laktosefrei } }
        return einschraenkung.forbiddenContents.contains { trifft($0, in: texte, nurOffen: nurOffen) }
    }

    private static let spuren: Set<String> = ["spur", "spuren", "trace", "traces", "traza", "trazas", "tracce", "traccia", "vestigios", "tracos", "sporen", "sladowe", "sladowych"]

    /// „Kann Spuren enthalten“: dann heißt es „möglich“.
    static func nurSpuren(_ text: String) -> Bool { !spuren.isDisjoint(with: woerter(text)) }

    /// Das Wort (oder die wenigen Wörter) der Karte, an dem die Prüfung anschlägt; `nil` = keines einzeln erkennbar.
    static func fundwort(in text: String, trifft passt: (String) -> Bool) -> String? {
        let worte = text.split { !($0.isLetter || $0.isNumber) }.map(String.init)
        for laenge in 1...4 {
            guard laenge <= worte.count else { break }
            for start in 0...(worte.count - laenge) {
                // „Ohne Nüsse“ ist kein Grund.
                if start > 0, ohne.contains(woerter(worte[start - 1]).first ?? "") { continue }
                let ende = start + laenge
                let stueck = worte[start..<ende].joined(separator: " ")
                // Mit den Nachbarwörtern: „noix de coco“ ist keine Nuss.
                let umfeld = worte[max(0, start - 2)..<min(worte.count, ende + 2)].joined(separator: " ")
                if passt(stueck), passt(umfeld) { return stueck }
            }
        }
        return nil
    }

    // MARK: „Vegan“ und „vegetarisch“ auf der Karte

    fileprivate static let totesTier = ["meat", "pork", "poultry", "fish", "seafood", "animal_derived"]
    private static let lebendesTier = ["dairy", "egg", "honey"]
    private static func formen(_ stamm: String, _ endungen: String) -> [String] { endungen.components(separatedBy: " ").map { stamm + ($0 == "-" ? "" : $0) } }
    private static let polnisch = "i a ie iej iego ich im imi o"
    /// Nur die echten Formen, nie ein Wortanfang: „veganisierbar“ und „veganizable“ sagen etwas anderes.
    private static let veganWoerter = Set(formen("vegan", "- e er es en em o a os as i istisch istische") + formen("vegetalien", "- ne s nes") + formen("wegansk", polnisch))
    private static let vegetarischWoerter = Set(formen("vegetarisch", "- e er es en em") + formen("vegetarian", "- o a os as i e") + formen("vegetarien", "- ne s nes") + formen("wegetariansk", polnisch)
        + formen("fleischlos", "- e er es en em") + ["veggie", "meatless"])
    /// „Veggieburger“, „Veganburger“: zusammengeschrieben und trotzdem klar.
    private static let zusammen: Set<String> = ["burger", "bowl", "wurst", "schnitzel", "pizza", "curry", "lasagne", "wrap", "teller", "platte"]
    /// Menschen statt Gerichte: zählt nur in `eignung` („für Veganer geeignet“) und beim Angebot.
    private static let veganePersonen: Set<String> = ["vegans", "veganer", "veganern", "veganos", "vegani", "veganisten", "wegan", "vegetaliens"]
    private static let vegetarischePersonen: Set<String> = ["vegetarians", "vegetarier", "vegetariern", "vegetarianos", "vegetariani", "vegetariers", "wegetarian", "vegetariens"]
    /// Der ganze Teil muss so lauten; „#“ steht für „Veganer“.
    private static let eignung: Set<String> = [
        "fur # geeignet", "geeignet fur #", "fur #", "suitable for #", "for #", "convient aux #", "convient pour #", "convient pour les #", "adapte aux #", "adaptes aux #", "pour #", "pour les #",
        "apto para #", "apta para #", "aptos para #", "adecuado para #", "para #", "adatto a #", "adatto ai #", "adatti ai #", "adatta ai #", "per #", "adequado para #", "adequados para #", "indicado para #",
        "ok for #", "ok fur #", "ideal fur #", "ideal for #", "ideal para #", "ideale per #", "geschikt voor #", "voor #", "odpowiednie dla #", "odpowiedni dla #", "dla #"
    ]
    private static let nein: Set<String> = ["nicht", "kein", "keine", "keinen", "not", "non", "no", "pas", "niet", "geen", "nie", "nao", "fast", "almost", "presque", "quasi", "casi", "quase", "bijna", "prawie",
        "nichts", "nothing", "rien", "nada", "niente", "niets", "nic", "ungeeignet", "unsuitable", "inadatto", "ongeschikt", "nieodpowiednie",
        "meist", "meistens", "teils", "halb", "oft", "manchmal", "mostly", "partly", "often", "sometimes", "half", "semi", "souvent", "parfois", "plutot", "moitie", "veces", "medio", "media", "spesso", "volte", "meta", "metade", "vezes", "meestal", "deels", "soms", "vaak", "half",
        "gedeeltelijk", "czesciowo", "zwykle", "czasem", "glownie", "przewaznie", "prawie", "uberwiegend", "grosstenteils", "hauptsachlich", "bald", "soon", "bientot", "pronto", "presto", "breve", "binnenkort", "wkrotce"]
    /// „Teilweise vegan“, „usually vegan“, „parzialmente vegano“: Ein Umstandswort direkt davor schränkt ein. Nur „ganz und gar“ (`reineAngabe`) nicht.
    private static func schraenktEin(_ worte: [String]) -> Bool {
        zip(worte, worte.dropFirst()).contains { davor, wort in
            stufe(wort) != nil && !reineAngabe.contains(davor) && ["weise", "ly", "mente", "ment", "falls"].contains { davor.hasSuffix($0) }
        }
    }
    /// Danach beginnt eine Zutat oder Beilage: Was dort „vegan“ heißt, sagt nichts über das Gericht.
    private static let verbinder: Set<String> = [
        "mit", "und", "auf", "in", "im", "an", "am", "dazu", "sowie", "nebst", "plus", "inkl", "with", "and", "on", "served", "avec", "et", "sur", "au", "aux", "a", "con", "y", "e", "ed", "sobre", "su",
        "al", "alla", "allo", "alle", "ai", "agli", "com", "ao", "aos", "sob", "met", "en", "op", "z", "ze", "i", "w", "na"
    ]
    private static let artikel: Set<String> = ["la", "le", "l", "el", "los", "las", "il", "lo", "gli", "les", "der", "die", "das", "dem", "den", "een", "the", "a", "o", "os", "as", "un", "una", "une", "einem", "einer"]
    /// Garart und übliche pflanzliche Beilagen, die nicht schon in `Wunschwoerter` stehen.
    private static let beilagen: Set<String> = [
        "plancha", "parrilla", "horno", "forno", "griglia", "piastra", "four", "grill", "linsen", "bohnen", "spinat", "kurbis", "seitan", "basilikum", "quinoa", "couscous", "blumenkohl", "aubergine", "zucchini", "brokkoli", "krautern", "kartoffelpuree",
        "lentils", "beans", "spinach", "pumpkin", "cauliflower", "eggplant", "herbs", "lentilles", "haricots", "epinards", "courge", "basilic", "herbes", "lentejas", "alubias", "frijoles", "espinacas", "calabaza", "albahaca", "lenticchie", "fagioli", "spinaci",
        "zucca", "melanzane", "zucchine", "basilico", "lentilhas", "feijao", "espinafres", "abobora", "linzen", "bonen", "spinazie", "pompoen", "bloemkool", "soczewicy", "soczewica", "fasola", "fasoli", "szpinakiem", "dynia", "dyni", "ryzem", "warzywami", "makaronem"
    ]
    /// Von den Bindewörtern nur die, hinter denen sicher eine Beilage kommt.
    private static let begleitung: Set<String> = ["mit", "und", "with", "and", "avec", "et", "con", "y", "com", "met", "z", "ze", "i"]
    /// Steht das neben „vegan“, ist nur die Soße oder Beilage gemeint, auch ohne „mit“ davor.
    private static let beiwerk = ["dressing", "mayo", "maion", "majonez", "aioli", "alioli", "sosse", "topping", "beilag", "guarnicion", "contorno", "acompanham", "garnitur", "patty", "teig", "sirup", "syrup", "sciropp"]
    private static let beiwerkGenau: Set<String> = ["sauce", "sauces", "saus", "sos", "sosem", "salsa", "molho", "dip", "side", "sides", "bun"]
    /// Bekannte Ersatzgerichte, die ein Tierwort im Namen tragen. Sie zählen nur direkt neben „vegan“ oder „vegetarisch“.
    private static let ersatz = [
        "cheeseburger", "cheesecake", "kasekuchen", "kaasburger", "ruhrei", "scrambled eggs", "fischstabchen", "fish fingers", "chicken burger", "chicken nuggets", "chicken wings", "hahnchen nuggets", "hahnchennuggets",
        "hahnchenschnitzel", "leberkase", "fleischkase", "leberwurst", "rahmschnitzel", "jagerschnitzel", "creme brulee", "ice cream", "milkshake"
    ]
    /// Was neben „vegan“ stehen darf, wenn es für sich allein steht: „(100 % vegan, glutenfrei)“.
    private static let reineAngabe: Set<String> = ["100", "rein", "v", "vg", "gf", "glutenfrei", "gluten", "free", "sans", "senza", "sin", "sem", "zonder", "bez", "glutenvrij", "gericht", "gerichte", "speise", "dish", "dishes", "food", "plat", "plats", "plato", "platos", "piatto", "piatti", "prato", "pratos", "gerecht", "gerechten", "danie", "dania",
        "speisen", "produkt", "produkte", "produit", "produits", "product", "products", "producto", "productos", "prodotto", "prodotti", "produto", "produtos", "producten", "fully", "completely", "entirely", "vollstandig", "komplett", "entierement", "totalement", "totalmente", "completamente", "interamente", "volledig", "calkowicie", "w", "pelni"]
    /// „Hamburguesa vegana de lentejas“: Dahinter steht nur noch, woraus es ist.
    private static let woraus: Set<String> = ["de", "du", "des", "d", "di", "del", "della", "dei", "da", "do", "von", "vom", "aus"]

    /// Ein Gerichtsname, zerlegt an Satzzeichen und Bindewörtern.
    private struct Lesart {
        var teile: [(worte: [String], stufe: Restriction?)]
        /// Was der Name über das ganze Gericht sagt; `nil` = nichts.
        var gericht: Restriction?

        /// Text für die Prüfung auf Fleisch (`.vegetarian`) oder Milch, Ei und Honig (`.vegan`); `nil` = ganz normal prüfen.
        func ohne(_ stufe: Restriction, gericht ganzes: Restriction?, moeglich: Restriction?, istBeschreibung: Bool) -> Ernaehrungstext? {
            func reicht(_ angabe: Restriction?) -> Bool { angabe == .vegan || (angabe != nil && angabe == stufe) }
            // Die Karte bietet das Gericht vegan an: Es bleibt in der Auswahl, und `mustAsk` lässt es so bestellen.
            if reicht(moeglich) { return Ernaehrungstext(offen: " ", gerichte: " ") }
            guard reicht(ganzes) || teile.contains(where: { reicht($0.stufe) }) else { return nil }
            // Widerspricht die Beschreibung dem Namen, fliegt das Gericht nicht heraus; `ernaehrung` lässt dann nachfragen.
            if istBeschreibung, reicht(ganzes) { return Ernaehrungstext(offen: " ", gerichte: " ") }
            let rest = teile.filter { !reicht($0.stufe) }.map { ernaehrungszeile($0.worte) }.joined(separator: " # ")
            return Ernaehrungstext(offen: rest, gerichte: reicht(ganzes) ? " " : rest)
        }
    }

    /// Nur für die Ernährung: „Speck-Ersatz“ ist kein Speck. Für Allergien gilt das nie.
    private static func ernaehrungszeile(_ worte: [String]) -> String {
        var rest: [String] = []
        for wort in ohneVerneintes(worte) {
            if wort == "ersatz" || wort == "imitat" || wort.hasPrefix("substitut") { rest = Array(rest.dropLast()) } else if !wort.hasSuffix("ersatz") { rest.append(wort) }
        }
        return " " + rest.joined(separator: " ") + " "
    }

    private static func stufe(_ wort: String) -> Restriction? {
        if veganWoerter.contains(wort) || (wort.hasPrefix("vegan") && zusammen.contains(String(wort.dropFirst(5)))) { return .vegan }
        return vegetarischWoerter.contains(wort) || (wort.hasPrefix("veggie") && zusammen.contains(String(wort.dropFirst(6)))) ? .vegetarian : nil
    }

    /// Klingt nach „vegan“ oder „vegetarisch“, auch in einer Form, die `stufe` nicht kennt. Dann ist die Angabe nicht verstanden.
    private static func klingtDanach(_ wort: String) -> Bool {
        stufe(wort) != nil || (wort != "veggies" && ["vegan", "wegan", "vegetalien", "vegetari", "wegetaria", "veggie"].contains { wort.hasPrefix($0) })
    }

    /// „Veganisierbar“, „veganizable“: ein Angebot in einem Wort.
    private static func istUmwandelbar(_ wort: String) -> Bool { stufe(wort) == nil && !veganePersonen.contains(wort) && ["veganisi", "veganisa", "veganise", "veganiz"].contains { wort.hasPrefix($0) } }

    private static func personen(_ wort: String) -> Restriction? {
        veganePersonen.contains(wort) ? .vegan : vegetarischePersonen.contains(wort) ? .vegetarian : nil
    }

    /// „Für Veganer geeignet“, „suitable for vegetarians and vegans“: Bei beiden zählt nur das Schwächere.
    private static func eignet(_ worte: [String]) -> Restriction? {
        var muster = worte.map { personen($0) != nil ? "#" : $0 }.joined(separator: " ")
        for und in ["und", "and", "et", "y", "e", "en", "i"] { muster = muster.replacingOccurrences(of: "# \(und) #", with: "#") }
        for und in ["aux", "ai", "para", "per", "dla"] { muster = muster.replacingOccurrences(of: "# et \(und) #", with: "#").replacingOccurrences(of: "# e \(und) #", with: "#") }
        return eignung.contains(muster) ? niedrigste(worte.map { personen($0) }) : nil
    }

    private static func hoechste(_ angaben: [Restriction?]) -> Restriction? {
        angaben.contains(.vegan) ? .vegan : angaben.contains(.vegetarian) ? .vegetarian : nil
    }

    /// „Vegetarisch, vegan“ in einer Legende verspricht nur das Schwächere.
    private static func niedrigste(_ angaben: [Restriction?]) -> Restriction? {
        angaben.contains(.vegetarian) ? .vegetarian : angaben.contains(.vegan) ? .vegan : nil
    }

    /// Ganz vorn („Vegan Burger“) oder ganz hinten („Linsencurry vegan“); dazwischen kann die nächste Zutat gemeint sein. Dahinter darf nur stehen, womit
    /// oder woraus es ist („Curry vegan mit Reis“). Alles andere („vegani a scelta“, „végan sur commande“) ist nicht verstanden.
    private static func stehtAmRand(_ worte: [String], gedruckt: String) -> Bool {
        guard let stelle = worte.firstIndex(where: { stufe($0) != nil }) else { return false }
        if schraenktEin(worte) { return false }
        if stelle > 0, !Set(worte).isDisjoint(with: satzWoerterDavor) { return false }
        guard stelle + 1 < worte.count else {
            // Ganz hinten muss davor sicher ein Gericht stehen: das erste Wort, ein bekanntes oder ein großgeschriebenes („Linsencurry“), nie „heute“ oder „di solito“.
            guard stelle > 1 else { return true }
            // „Pizza ciasto wegańskie“: Nur Teig oder Brot ist gemeint.
            guard !nurTeil.contains(worte[stelle - 1]) else { return false }
            let davor = worte[stelle - 1], wieGedruckt = gedruckt.components(separatedBy: CharacterSet.alphanumerics.inverted).filter { !$0.isEmpty }
            if wieGedruckt.count == worte.count, wieGedruckt[stelle - 1].first?.isUppercase == true { return true }
            return istGericht(davor)
        }
        let danach = worte[stelle + 1]
        // „Curry vegan mit Reis“, „Pizza végétarienne aux poivrons“: Dahinter zählt nur, was die App als Lebensmittel oder Garart kennt, nie „mit Aufschlag“ oder „au choix“.
        if woraus.contains(danach) || begleitung.contains(danach) || ["au", "aux", "al", "alla", "allo", "alle", "ai", "agli", "a"].contains(danach) {
            guard let naechstes = worte[(stelle + 2)...].first(where: { !artikel.contains($0) }) else { return false }
            return istGericht(naechstes)
        }
        return stelle == 0 && !verbinder.contains(danach) && !danach.allSatisfy(\.isNumber)
    }

    private static let gerichtWoerter: Set<String> = [
        "bowl", "soup", "stew", "salad", "scramble", "dal", "chili", "wrap", "roll", "rolls", "toast", "sandwich", "brownie", "cookie", "muffin", "waffles", "waffle", "pie", "patties", "balls", "nuggets", "sausages", "steaks", "suppe", "eintopf", "auflauf", "pfanne", "salat",
        "tajine", "tarte", "quiche", "galette", "galettes", "veloute", "legumes", "sopa", "crema", "guiso", "croquetas", "empanada", "empanadas", "albondigas", "cocido", "zuppa", "crema", "polpette", "cotoletta", "ragu", "torta", "tiramisu", "panino", "piadina",
        "feijoada", "caril", "hamburguer", "croquetes", "soep", "stoofpot", "broodje", "kroket", "kroketten", "zupa", "kotlet", "kotlety", "gulasz", "pierogi", "krem", "pad", "thai", "masala", "nougat", "gyros", "kebab", "doner"
    ]
    private static let nurTeil: Set<String> = [
        "brot", "brotchen", "boden", "kruste", "fullung", "sahne", "kase", "bread", "dough", "base", "crust", "shell", "filling", "cheese", "cream", "pain", "pate", "garniture", "fromage", "creme", "pan", "masa", "relleno", "queso", "nata",
        "pane", "impasto", "ripieno", "formaggio", "panna", "pao", "massa", "recheio", "queijo", "natas", "brood", "bodem", "vulling", "kaas", "room", "ciasto", "bulka", "nadzienie", "ser", "smietana"
    ]
    private static func istGericht(_ wort: String) -> Bool {
        gerichtWoerter.contains(wort) || beilagen.contains(wort) || Wunschwoerter.istEssen(wort) || !Zutat.genannt([wort]).isEmpty
    }

    /// „Pancakes vegan +2“: Der Aufpreis heißt, dass man es eigens bestellt.
    private static func hatAufpreis(_ text: String) -> Bool { text.range(of: "\\+ ?[€$£]?[0-9]", options: .regularExpression) != nil }

    /// Bietet der Text „vegan“ oder „vegetarisch“ nur an? Zählt nur, wenn das Angebot für sich steht („(auf Wunsch vegan)“) oder am Rand des Namens
    /// („Pizza Funghi vegan erhältlich“). „Beilage auf Wunsch vegan“ meint die Beilage.
    private static func angeboten(_ text: String, alsLegende: Bool = false) -> Restriction? {
        let alle = woerter(text)
        guard alle.contains(where: { klingtDanach($0) }), Set(alle).isDisjoint(with: nein), !text.contains("?") else { return nil }
        func stufe(_ wort: String) -> Restriction? { istUmwandelbar(wort) ? .vegan : Allergenpruefung.stufe(wort) ?? personen(wort) }
        func bietetAn(_ wort: String) -> Bool { angebot.contains(wort) || istUmwandelbar(wort) }
        var klar = text.replacingOccurrences(of: "\\+ ?[€$£]?[0-9][0-9.,]*", with: " aufpreis ", options: .regularExpression)
        for trenner in [" - ", " – ", " — ", "&"] { klar = klar.replacingOccurrences(of: trenner, with: ";") }
        func gehoertDazu(_ wort: String) -> Bool { stufe(wort) != nil || bietetAn(wort) || angebotRahmen.contains(wort) || wort.allSatisfy(\.isNumber) }
        func istAngebot(_ worte: [String]) -> Bool { worte.contains { stufe($0) != nil } && worte.contains { bietetAn($0) } }
        let saetze = klar.components(separatedBy: CharacterSet(charactersIn: ",;:()[]/|\n\"„“”•·")).map(woerter).filter { !$0.isEmpty }
        for (stelle, worte) in saetze.enumerated() {
            if worte.allSatisfy(gehoertDazu) {
                if istAngebot(worte) { return niedrigste(worte.map { stufe($0) }) }
                continue
            }
            guard stelle == 0, !alsLegende else { continue }
            let vorn = Array(worte.prefix(while: gehoertDazu)), hinten = Array(worte.reversed().prefix(while: gehoertDazu).reversed())
            for (stueck, rest) in [(hinten, Array(worte.dropLast(hinten.count))), (vorn, Array(worte.dropFirst(vorn.count)))] where istAngebot(stueck) {
                if !istBeiwerk(rest), Set(rest).isDisjoint(with: verbinder) { return niedrigste(stueck.map { stufe($0) }) }
            }
        }
        return nil
    }

    /// Was Kürzel oder Name über das ganze Gericht sagen: `ganz` = so, wie es kommt; `moeglich` = nur, wenn man es so bestellt.
    struct Kartenwort: Equatable {
        var ganz: Restriction?
        var moeglich: Restriction?
    }

    /// Eine Legende zählt nur, wenn sie allein „vegan“ oder „vegetarisch“ sagt. Alles andere ist höchstens ein Angebot.
    static func kartenwort(kuerzel: [String], legende: [Kuerzel]) -> Kartenwort {
        let texte = einzeln(kuerzel, legende: legende).compactMap { bedeutung($0, legende: legende) }
        return Kartenwort(ganz: hoechste(texte.map { text in lesart(text).teile.isEmpty ? lesart(text).gericht : nil }), moeglich: hoechste(texte.map { angeboten($0, alsLegende: true) }))
    }

    static func moeglich(namen: [String], kuerzel: [String], legende: [Kuerzel]) -> Restriction? {
        hoechste(namen.map { angeboten($0) } + [kartenwort(kuerzel: kuerzel, legende: legende).moeglich])
    }

    private static func istBeiwerk(_ worte: [String]) -> Bool {
        worte.contains { wort in beiwerkGenau.contains(wort) || wort.hasSuffix("sauce") || wort.hasSuffix("saus") || beiwerk.contains { wort.contains($0) } }
    }

    private static func lesart(_ name: String) -> Lesart {
        let alle = woerter(name)
        let ganz = Lesart(teile: [(alle, nil)], gericht: nil)
        // Nur sicher Gemeintes zählt: „auf Wunsch“, „nicht“, eine Frage oder „Rind / vegan“ sagen nichts über das Gericht.
        // Auch ein Sternchen („vegan*“) verweist auf etwas, das hier nicht steht.
        guard alle.contains(where: { klingtDanach($0) }), Set(alle).isDisjoint(with: wahlweise.union(nein).union(angebot).union(satzWoerter)), !name.contains(where: { "?/|*†¹²³".contains($0) }), !hatAufpreis(name) else { return ganz }
        let getrennt = [" - ", " – ", " — ", "&", "+"].reduce(name) { $0.replacingOccurrences(of: $1, with: ";") }
        var teile: [(worte: [String], stufe: Restriction?)] = []
        var gericht: Restriction?
        for satz in getrennt.components(separatedBy: CharacterSet(charactersIn: ",;:()[]\n\"„“”•·")) {
            let worte = woerter(satz)
            guard !worte.isEmpty else { continue }
            if worte == ["v"] || worte == ["vg"] { continue }
            if let geeignet = eignet(worte) {
                gericht = hoechste([gericht, geeignet])
                continue
            }
            // „Veganizable“, „Veganerstammtisch“: Was nicht als ganzes Wort verstanden ist, sagt nichts über das Gericht.
            guard worte.allSatisfy({ !klingtDanach($0) || stufe($0) != nil }) else { return ganz }
            let angabe = niedrigste(worte.map { stufe($0) })
            if angabe != nil, worte.allSatisfy({ stufe($0) != nil || reineAngabe.contains($0) }) {
                gericht = hoechste([gericht, angabe])
                continue
            }
            let istErster = teile.isEmpty
            for (stelle, stueck) in worte.split(whereSeparator: { verbinder.contains($0) }).map(Array.init).enumerated() {
                // „Ohne vegane Alternative“ verneint die Angabe.
                let verneint = zip(stueck, stueck.dropFirst()).contains { ohne.contains($0) && stufe($1) != nil }
                let genannt = verneint ? nil : hoechste(stueck.map { stufe($0) })
                teile.append((stueck, genannt))
                // Beginnt der Teil mit einem Bindewort („mit veganer Mayo“), ist auch das erste Stück eine Beilage.
                if istErster, stelle == 0, !verbinder.contains(worte[0]), let genannt, !istBeiwerk(stueck), stehtAmRand(worte, gedruckt: satz) { gericht = hoechste([gericht, genannt]) }
            }
        }
        return Lesart(teile: teile, gericht: gericht)
    }

    /// Nimmt ein bekanntes Ersatzgericht direkt neben der Angabe heraus: „veganer Käsekuchen“ nennt keinen Käse.
    private static func ohneErsatz(_ worte: [String]) -> [String] {
        // Ohne eigene Angabe steht sie hinter dem Teil: „Käsekuchen (vegan)“.
        let stelle = worte.firstIndex { stufe($0) != nil } ?? worte.count
        let davor = Array(worte[..<stelle]), danach = stelle < worte.count ? Array(worte[(stelle + 1)...]) : []
        for eintrag in ersatz {
            let gesucht = eintrag.components(separatedBy: " ")
            if danach.starts(with: gesucht) { return davor + danach.dropFirst(gesucht.count) }
            if davor.count >= gesucht.count, Array(davor.suffix(gesucht.count)) == gesucht { return Array(davor.dropLast(gesucht.count)) + danach }
        }
        return davor + danach
    }

    /// Nennt die Karte das ganze Gericht „vegan“ oder „vegetarisch“? Im Namen oder über ein erklärtes Kürzel, nie bei einer Zutat („mit veganer Mayo“),
    /// nie „auf Wunsch“ und nie „nicht vegan“. Die Wortliste gilt weiter: Steht im Namen zugleich Fleisch, Fisch, Ei oder Milch, heißt es `nil`, also nachfragen.
    static func ernaehrung(name: String, beschreibung: [String] = [], kuerzel: [String], legende: [Kuerzel]) -> Restriction? {
        let gelesen = lesart(name)
        // „Burger (kann vegan)“, „mit veganer Mayo“: Sagt der Name etwas anderes, hilft auch kein Kürzel.
        if gelesen.gericht == nil, woerter(name).contains(where: { klingtDanach($0) }) { return nil }
        let angabe = hoechste([gelesen.gericht, kartenwort(kuerzel: kuerzel, legende: legende).ganz])
        guard let angabe else { return nil }

        let offen = gelesen.teile.enumerated().filter { $0.offset == 0 || $0.element.stufe != nil }.map { Suchtext(text: ernaehrungszeile(ohneErsatz($0.element.worte))) }
            + beschreibung.flatMap { lesart($0).teile.filter { $0.stufe == nil } }.map { Suchtext(text: ernaehrungszeile($0.worte)) }
        let streng = gelesen.teile.enumerated().filter { $0.offset > 0 && $0.element.stufe == nil }.map { Suchtext(text: ernaehrungszeile($0.element.worte)) }
        func nennt(_ kennungen: [String]) -> Bool { kennungen.contains { trifft($0, in: offen, nurOffen: true) || trifft($0, in: streng) } }
        if nennt(totesTier) { return nil }
        // Vegan mit Käse im Namen ist ungeklärt; vegetarisch darf es sein.
        return angabe == .vegan && nennt(lebendesTier) ? nil : angabe
    }

    /// Erste Einschränkung, der die Texte oder die erklärten Kürzel widersprechen; `nil` = nichts gefunden (nicht: verträglich).
    static func widerspruch(_ einschraenkungen: [Restriction], name: [String], beschreibung: [String] = [], kuerzel: Set<String> = [], karte: Kartenwort = Kartenwort()) -> Restriction? {
        guard !einschraenkungen.isEmpty else { return nil }
        let texte = suchtext(name: name, beschreibung: beschreibung, karte: karte)
        return einschraenkungen.first { einschraenkung in
            einschraenkung.forbiddenContents.contains { kennung in
                // Bietet die Karte es vegan an, beschreibt das Allergen-Kürzel für Milch nur die übliche Fassung.
                if kuerzel.contains(kennung), einschraenkung.isAllergy || !texte.contains(where: { $0.istAngeboten(kennung) }) { return true }
                // Laktosefreier Käse passt bei Laktose, nicht bei vegan.
                let geprueft = einschraenkung == .lactose ? texte.filter { !$0.laktosefrei } : texte
                return trifft(kennung, in: geprueft, ernaehrung: !einschraenkung.isAllergy)
            }
        }
    }

    // MARK: Kürzel der Karte

    /// Kürzel eines Gerichts in einzelne Zeichen zerlegt: „A, C, G“ und „A C G“, dazu „ACG“, wenn die Legende jedes davon einzeln erklärt.
    static func einzeln(_ kuerzel: [String], legende: [Kuerzel]) -> [String] {
        let bekannt = Set(legende.map { $0.code.lowercased() })
        return kuerzel.flatMap { $0.components(separatedBy: CharacterSet.alphanumerics.inverted) }.filter { !$0.isEmpty }.flatMap { teil -> [String] in
            guard teil.count > 1, !bekannt.contains(teil.lowercased()) else { return [teil] }
            let zeichen = teil.map(String.init)
            return zeichen.allSatisfy { bekannt.contains($0.lowercased()) } ? zeichen : [teil]
        }
    }

    /// Bedeutung eines Kürzels laut Legende auf dem Foto; `nil` = nicht erklärt. Nie eine Annahme: „H“ heißt je nach Land etwas anderes.
    static func bedeutung(_ kuerzel: String, legende: [Kuerzel]) -> String? {
        if let genau = legende.first(where: { $0.code == kuerzel }) { return genau.meaning }
        let aehnlich = legende.filter { $0.code.lowercased() == kuerzel.lowercased() }
        if aehnlich.count == 1 { return aehnlich[0].meaning }
        // „A1“ ist eine Unterart von „A“, wenn nur „A“ erklärt ist.
        let stamm = String(kuerzel.prefix { $0.isLetter })
        guard !stamm.isEmpty, stamm.count < kuerzel.count else { return nil }
        return legende.first { $0.code == stamm }?.meaning
    }

    /// Allergene, die die Kürzel laut Legende nennen, als Kennungen.
    static func kennungen(_ kuerzel: [String], legende: [Kuerzel]) -> Set<String> {
        let texte = einzeln(kuerzel, legende: legende).compactMap { bedeutung($0, legende: legende) }.flatMap { suchtext(name: [], beschreibung: [$0]) }
        return Set(Allergenwoerter.alle.keys.filter { trifft($0, in: texte, nurOffen: true) })
    }

    /// Kürzel ohne Erklärung auf dem Foto. „V“ und „Vegan“ sind keine Allergene und zählen nicht mit.
    static func unerklaert(_ kuerzel: [String], legende: [Kuerzel]) -> [String] {
        einzeln(kuerzel, legende: legende).filter { !["v", "vg", "veg", "vegan"].contains($0.lowercased()) && bedeutung($0, legende: legende) == nil }
    }
}

/// Eine Zeile der Legende auf der Karte, z. B. „H“ und „Schalenfrüchte“.
struct Kuerzel: Codable, Equatable, Hashable {
    var code: String
    var meaning: String
}
