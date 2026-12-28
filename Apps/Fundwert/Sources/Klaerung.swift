import Foundation

/// Was vor einem Verkauf mit der zuständigen Behörde zu klären ist: geschützte Arten (z. B. Elfenbein), Waffen und Munition, Zeichen
/// verbotener Organisationen. Die App sagt nie, ob etwas erlaubt oder verboten ist; sie gibt dann nur keinen Verkaufsrat.
/// Zwei Wege, die sich ergänzen: das Feld `clarify_before_sale` der KI und diese feste Wortliste in allen acht Sprachen.
enum Klaerung: String, CaseIterable, Identifiable {
    case species = "protected_species"
    case weapon
    case symbol = "banned_symbol"

    var id: String { rawValue }
    var text: String { T("clear.\(rawValue)") }

    // MARK: Prüfen

    static func fuer(_ analysis: AntiqueAnalysis, eigenes: [String] = []) -> [Klaerung] {
        let object = analysis.object
        let marken = analysis.marks.flatMap { [$0.name, $0.meaning] }
        let stueck = [object.title, object.material, object.style]
        // Auf Bildern, Figuren und Porzellan sind Waffen nur dargestellt, bei Spielzeug nachgemacht. Eigene Angaben zählen immer.
        let dargestellt = ["painting", "print_graphic", "sculpture", "book_paper", "porcelain_ceramics", "toy"].contains(object.category)
        return treffer(ki: analysis.clarify ?? [], texte: stueck + marken + [analysis.condition.summary] + eigenes,
                       waffentexte: (dargestellt ? [] : stueck) + eigenes)
    }

    static func fuer(_ find: Find) -> [Klaerung] {
        guard let analysis = find.analysis else { return [] }
        let umbenannt = find.title != analysis.object.title
        return fuer(analysis, eigenes: (umbenannt ? [find.title] : []) + [find.ownerFacts, find.notes])
    }

    static func fuer(_ analysis: FurnitureAppraisal, eigenes: [String] = []) -> [Klaerung] {
        let piece = analysis.piece
        let stueck = [piece.title, piece.kind, piece.style, analysis.wood?.name ?? ""] + piece.materials
        // Ein Gewehrschrank ist keine Waffe: Bei Möbeln zählt dafür nur die Angabe der KI.
        return treffer(ki: analysis.clarify ?? [], texte: stueck + analysis.clues.map(\.clue) + eigenes, waffentexte: [])
    }

    static func fuer(_ piece: Piece) -> [Klaerung] {
        guard let analysis = piece.analysis else { return [] }
        return fuer(analysis, eigenes: [piece.title, piece.ownNote, piece.ownMaker])
    }

    private static func treffer(ki: [String], texte: [String], waffentexte: [String]) -> [Klaerung] {
        // Listen fragen beim Zeichnen oft nach demselben Stück: Ergebnis merken.
        let key = [ki, texte, waffentexte].map { $0.joined(separator: "\u{1F}") }.joined(separator: "\u{1E}") as NSString
        if let known = speicher.object(forKey: key) as? [String] { return known.compactMap(Klaerung.init(rawValue:)) }
        let found = suche(ki: ki, texte: texte, waffentexte: waffentexte)
        speicher.setObject(found.map(\.rawValue) as NSArray, forKey: key)
        return found
    }

    private static let speicher = NSCache<NSString, NSArray>()

    private static func suche(ki: [String], texte: [String], waffentexte: [String]) -> [Klaerung] {
        allCases.filter { art in
            if ki.contains(art.rawValue) { return true }
            switch art {
            case .species: return enthaelt(texte, arten, ohne: nurFarbe)
            case .symbol: return enthaelt(texte, zeichenwoerter, ohne: [])
            case .weapon: return enthaelt(waffentexte, waffen, ohne: keineWaffe)
            }
        }
    }

    // MARK: Wörter

    /// Klein, ohne Akzente, nur Buchstaben und Ziffern, Wörter mit genau einem Leerzeichen dazwischen.
    static func einfach(_ text: String) -> String {
        let folded = text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "en_US_POSIX")).lowercased()
            .replacingOccurrences(of: "ł", with: "l").replacingOccurrences(of: "ß", with: "ss")
        let words = folded.split { !$0.isLetter && !$0.isNumber }
        return " " + words.joined(separator: " ") + " "
    }

    /// `wort*` = Wortanfang, `*wort*` = auch mitten im Wort (deutsche Zusammensetzungen), sonst das ganze Wort.
    private static func enthaelt(_ texte: [String], _ liste: [String], ohne ausnahmen: [String]) -> Bool {
        texte.contains { text in
            var rest = einfach(text)
            for ausnahme in ausnahmen { rest = rest.replacingOccurrences(of: ausnahme, with: " ") }
            return liste.contains { wort in
                var suche = wort
                var vorn = " ", hinten = " "
                if suche.hasPrefix("*") { suche.removeFirst(); vorn = "" }
                if suche.hasSuffix("*") { suche.removeLast(); hinten = "" }
                return rest.contains(vorn + suche + hinten)
            }
        }
    }

    /// Elfenbein, Schildpatt, Zähne und Horn geschützter Tiere, Rio-Palisander, ausgestopfte Tiere. Figuren solcher Tiere zählen nicht.
    private static let arten: [String] = [
        "*elfenbein*", "*schildpatt*", "walrosszahn*", "walrosszahne*", "narwalzahn*", "nashornhorn*", "horn vom nashorn", "rhinozeroshorn*", "*fischbein*", "rio palisander*", "riopalisander*", "tierpraparat*",
        "*ausgestopft*", "dalbergia nigra",
        "ivory", "ivories", "tortoiseshell", "tortoise shell", "walrus tusk*", "narwhal tusk*", "rhino horn*", "rhinoceros horn*", "brazilian rosewood", "rio rosewood",
        "taxidermy", "whalebone",
        "ivoire*", "ecaille de tortue", "dent de morse", "dent de narval", "corne de rhinoceros", "palissandre de rio", "palissandre du bresil", "taxidermie*",
        "marfil*", "carey", "concha de tortuga", "colmillo de morsa", "cuerno de rinoceronte", "palisandro de rio", "palisandro de brasil", "taxidermia*",
        "palo de rosa de brasil",
        "avorio", "avori", "in tartaruga", "guscio di tartaruga", "zanna di tricheco", "dente di narvalo", "corno di rinoceronte", "palissandro brasiliano", "palissandro di rio", "tassidermia*",
        "ivoor*", "schildpad*", "walrustand*", "neushoornhoorn*", "rio palissander*", "braziliaans palissander", "opgezet dier", "opgezette dieren",
        "kosc sloniowa", "kosci sloniowej", "koscia sloniowa", "szylkret*", "kiel morsa", "kly morsa", "rog nosorozca", "rogu nosorozca",
        "palisander brazylijski", "palisander z rio",
        "marfim", "marfins", "carapaca de tartaruga", "casco de tartaruga", "chifre de rinoceronte", "jacaranda da bahia", "pau rosa do brasil"
    ]

    /// „Elfenbeinfarben“ ist eine Farbe, kein Elfenbein.
    private static let nurFarbe: [String] = [
        "elfenbeinfarb", "elfenbeinton", "elfenbeinweiss", "elfenbeinporzellan", "elfenbeinglasur", "elfenbeinschwarz",
        " ivory colou", " ivory color", " ivory glaze", " ivory ground", " ivory white", " ivory tone", " ivory porcelain", " ivory black", " ivory paint",
        " couleur ivoire", " ton ivoire", " blanc ivoire", " email ivoire", " porcelaine ivoire", " fond ivoire",
        " color marfil", " tono marfil", " blanco marfil", " esmalte marfil",
        " color avorio", " colore avorio", " tono avorio", " bianco avorio", " smalto avorio",
        "ivoorkleur", "ivoorwit",
        " kolorze kosci sloniowej", " kolor kosci sloniowej", " odcieniu kosci sloniowej",
        " cor marfim", " cor de marfim", " tom marfim", " branco marfim"
    ]

    /// Echte Waffen und Munition. Mehrdeutige Wörter („Büchse“, „Arme“, „Granat“, „Karabiner“, „cartouche“) stehen bewusst nicht darin.
    private static let waffen: [String] = [
        "*pistole*", "*revolver*", "*gewehr*", "*flinte", "muskete*", "sabel", "*reitersabel", "degen", "*schwert", "schwerter", "*dolch", "dolche",
        "bajonett*", "*bajonett", "*munition*", "patronen", "patronenhulse*", "handgranate*", "schusswaffe*", "stichwaffe*", "hiebwaffe*",
        "pistol", "pistols", "rifle*", "shotgun*", "firearm*", "musket*", "sword", "swords", "sabre", "saber", "dagger*", "bayonet*", "ammunition",
        "ammo", "hand grenade*", "flintlock*",
        "pistolet*", "fusil", "fusils", "carabine*", "mousquet*", "sabre*", "epee", "epees", "poignard*", "baionnette*", "munitions", "grenade a main",
        "arme a feu", "armes a feu", "arme blanche", "armes blanches",
        "pistola*", "escopeta*", "carabina*", "mosquete", "mosquetes", "sable", "espada*", "punal*", "bayoneta*", "municion*", "granada de mano", "arma", "armas", "armi",
        "fucile", "fucili", "moschett*", "sciabol*", "spada", "pugnale", "pugnali", "baionett*", "munizion*", "bomba a mano",
        "pistool", "geweer", "geweren", "sabels", "zwaard*", "dolk*", "bajonet*", "munitie", "handgranaat", "vuurwapen*",
        "rewolwer*", "karabin", "strzelb*", "szabl*", "szpad*", "miecz", "miecze", "miecza", "sztylet*", "bagnet*", "amunicj*", "granat reczny", "bron palna", "bron biala",
        "espingarda*", "sabres", "punhal*", "punhais", "baioneta*", "municao", "municoes", "granada de mao"
    ]

    /// Die gekreuzten Schwerter sind eine Porzellanmarke.
    private static let keineWaffe: [String] = [
        "gekreuzte schwerter", "gekreuzten schwerter", "gekreuzten schwertern", "schwertermarke",
        "crossed swords", "crossed sword", "epees croisees", "espadas cruzadas", "spade incrociate", "gekruiste zwaarden", "skrzyzowane miecze",
        "skrzyzowanych mieczy"
    ]

    /// Zeichen verbotener Organisationen aus der Zeit des Nationalsozialismus.
    private static let zeichenwoerter: [String] = [
        "*hakenkreuz*", "ns zeit", "ns abzeichen", "ns dolch", "ss runen", "sigrunen", "nsdap", "hitlerjugend", "drittes reich", "dritten reich",
        "dritten reiches", "dritten reichs",
        "swastika*", "nazi", "nazis", "third reich", "hitler*",
        "croix gammee*", "svastika*", "nazie", "nazies", "troisieme reich",
        "esvastica*", "cruz gamada", "tercer reich",
        "svastic*", "croce uncinata", "nazista", "nazisti", "nazistas", "terzo reich",
        "hakenkruis*", "derde rijk",
        "swastyk*", "nazistowsk*", "trzecia rzesza", "trzeciej rzeszy",
        "suastica*", "terceiro reich"
    ]
}

extension Valuation {
    /// Fester Satz bei Silber und Schmuck. Bewusst ohne Zahl: Gewicht und Feingehalt sieht man auf einem Foto nicht sicher.
    static func metalHint(_ analysis: AntiqueAnalysis) -> String? {
        ["silver_metal", "jewelry"].contains(analysis.object.category) ? T("metal.hint") : nil
    }
}
