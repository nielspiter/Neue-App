import Foundation

/// Was vor einem Verkauf mit der zuständigen Behörde zu klären ist: geschützte Arten (z. B. Elfenbein), Waffen und Munition, Zeichen
/// verbotener Organisationen, Ausgrabungsfunde und altes Kulturgut. Die App sagt nie, ob etwas erlaubt oder verboten ist; sie gibt dann nur keinen Verkaufsrat.
/// Drei Wege, die sich ergänzen: das Feld `clarify_before_sale` der KI, diese feste Wortliste in allen acht Sprachen und, weil beide etwas
/// übersehen können, ein fester Satz an jedem Verkaufsweg und über jedem Anzeigentext (`VerkaufHinweis`).
enum Klaerung: String, CaseIterable, Identifiable {
    case species = "protected_species"
    case weapon
    case symbol = "banned_symbol"
    case culture = "cultural_property"

    var id: String { rawValue }
    var text: String { T("clear.\(rawValue)") }
    /// Kurzer Name der Gruppe, derselbe wie im Leitfaden.
    var name: String {
        switch self {
        case .species: return T("guide.clear.s1.h")
        case .weapon: return T("guide.clear.s2.h")
        case .symbol: return T("guide.clear.s3.h")
        case .culture: return T("guide.clear.s5.h")
        }
    }

    // MARK: Aufheben

    /// Der Mensch weiß es besser oder hat gefragt: Dann gibt es die Verkaufswege wieder. Rücknehmbar.
    enum Antwort: String {
        case nein = "no"
        case gefragt = "asked"
        var text: String { T("clear.lifted.\(rawValue)") }
    }

    /// Eine gefundene Gruppe und worauf sie beruht: Meldung der KI (`ki`) oder ein Wort der Liste, je mit Anzahl.
    struct Befund: Equatable {
        let art: Klaerung
        var belege: [String: Int] = [:]
    }

    /// Gespeicherte Form, z. B. „no:weapon=ki#1+*sabel#2“. Sie gilt nur für diese Gruppen und diese Belege; kommt später eine Gruppe
    /// oder ein Beleg dazu, steht der Hinweis wieder da.
    static func freigabe(_ antwort: Antwort, _ gefunden: [Befund]) -> String {
        antwort.rawValue + ":" + gefunden.map { befund in
            befund.art.rawValue + "=" + befund.belege.sorted { $0.key < $1.key }.map { "\($0.key)#\($0.value)" }.joined(separator: "+")
        }.joined(separator: ",")
    }

    static func antwort(_ freigabe: String) -> Antwort? { freigabe.split(separator: ":").first.flatMap { Antwort(rawValue: String($0)) } }

    /// Was nach der Antwort noch offen ist. „Trifft nicht zu“: Auch dasselbe Wort an einer weiteren Stelle zählt wieder. „Habe nachgefragt“:
    /// Ein Wort, zu dem gefragt wurde, ist erledigt, sonst brächte schon die Notiz „Elfenbein laut Behörde ok“ den Hinweis zurück.
    static func offen(_ gefunden: [Befund], _ freigabe: String) -> [Klaerung] {
        let bekannt = belege(freigabe)
        let gefragt = antwort(freigabe) == .gefragt
        return gefunden.filter { befund in
            guard let alt = bekannt[befund.art.rawValue] else { return true }
            if gefragt { return befund.belege.keys.contains { alt[$0] == nil } }
            return befund.belege.contains { $0.value > alt[$0.key] ?? 0 }
        }.map(\.art)
    }

    private static func belege(_ freigabe: String) -> [String: [String: Int]] {
        let parts = freigabe.split(separator: ":")
        guard antwort(freigabe) != nil, parts.count == 2 else { return [:] }
        var result: [String: [String: Int]] = [:]
        for gruppe in parts[1].split(separator: ",") {
            let teile = gruppe.split(separator: "=", omittingEmptySubsequences: false)
            guard teile.count == 2 else { continue }
            var words: [String: Int] = [:]
            for wort in teile[1].split(separator: "+") {
                let paar = wort.split(separator: "#")
                if paar.count == 2 { words[String(paar[0])] = Int(paar[1]) }
            }
            result[String(teile[0])] = words
        }
        return result
    }

    /// Meldet eine neue Einschätzung die Gruppe noch einmal, zählt die alte Antwort für diese Gruppe nicht mehr.
    static func nachNeuerEinschaetzung(_ freigabe: String, gemeldet: [String]) -> String {
        guard let antwort = antwort(freigabe) else { return "" }
        let bleibt = belege(freigabe).filter { !gemeldet.contains($0.key) }
        let rest = allCases.compactMap { art in bleibt[art.rawValue].map { Befund(art: art, belege: $0) } }
        return rest.isEmpty ? "" : self.freigabe(antwort, rest)
    }

    /// Die Antwort auf eine Frage meldet die Gruppen mit. Eine neue kommt zum Stück, dann steht der Hinweis überall.
    static func ergaenze(_ find: Find, aus antwort: AntiqueAnalysis) {
        guard var analysis = find.analysis else { return }
        let alt = analysis.clarify ?? []
        let neu = allCases.map(\.rawValue).filter { (antwort.clarify ?? []).contains($0) && !alt.contains($0) }
        guard !neu.isEmpty else { return }
        analysis.clarify = alt + neu
        guard let data = try? JSONEncoder().encode(analysis) else { return }
        find.analysisData = data
    }

    /// Noch offene Punkte: Sie sperren Verkaufsweg, Anzeigentext und Kaufrat.
    static func fuer(_ find: Find) -> [Klaerung] { offen(gefunden(find), find.klaerungRaw) }
    static func fuer(_ piece: Piece) -> [Klaerung] { offen(gefunden(piece), piece.klaerungRaw) }

    // MARK: Prüfen

    static func fuer(_ analysis: AntiqueAnalysis, eigenes: [String] = []) -> [Klaerung] { gefunden(analysis, eigenes: eigenes).map(\.art) }
    static func fuer(_ analysis: FurnitureAppraisal, eigenes: [String] = []) -> [Klaerung] { gefunden(analysis, eigenes: eigenes).map(\.art) }

    static func gefunden(_ analysis: AntiqueAnalysis, eigenes: [String] = []) -> [Befund] {
        let object = analysis.object
        let marken = analysis.marks.flatMap { [$0.name, $0.meaning] }
        let stueck = [object.title, object.material, object.style]
        // Auf Bildern, Figuren und Porzellan sind Waffen und Amphoren nur dargestellt, bei Spielzeug nachgemacht. Eigene Angaben zählen immer.
        let dargestellt = ["painting", "print_graphic", "sculpture", "book_paper", "porcelain_ceramics", "toy"].contains(object.category)
        return treffer(ki: analysis.clarify ?? [], texte: stueck + marken + [analysis.condition.summary] + eigenes,
                       sachtexte: (dargestellt ? [] : stueck) + eigenes)
    }

    static func gefunden(_ find: Find) -> [Befund] {
        guard let analysis = find.analysis else { return [] }
        let umbenannt = find.title != analysis.object.title
        return gefunden(analysis, eigenes: (umbenannt ? [find.title] : []) + [find.ownerFacts, find.notes])
    }

    static func gefunden(_ analysis: FurnitureAppraisal, eigenes: [String] = []) -> [Befund] {
        let piece = analysis.piece
        let stueck = [piece.title, piece.kind, piece.style, analysis.wood?.name ?? ""] + piece.materials
        // Ein Gewehrschrank ist keine Waffe, ein Tisch auf Amphoren kein Fund: Bei Möbeln zählt dafür nur die Angabe der KI.
        return treffer(ki: analysis.clarify ?? [], texte: stueck + analysis.clues.map(\.clue) + eigenes, sachtexte: [])
    }

    static func gefunden(_ piece: Piece) -> [Befund] {
        guard let analysis = piece.analysis else { return [] }
        let umbenannt = piece.title != analysis.piece.title
        return gefunden(analysis, eigenes: (umbenannt ? [piece.title] : []) + [piece.ownNote, piece.ownMaker])
    }

    private static func treffer(ki: [String], texte: [String], sachtexte: [String]) -> [Befund] {
        // Listen fragen beim Zeichnen oft nach demselben Stück: Ergebnis merken.
        let key = [ki, texte, sachtexte].map { $0.joined(separator: "\u{1F}") }.joined(separator: "\u{1E}") as NSString
        if let known = speicher.object(forKey: key) { return known.befunde }
        let found = suche(ki: ki, texte: texte, sachtexte: sachtexte)
        speicher.setObject(Merkzettel(found), forKey: key)
        return found
    }

    private final class Merkzettel {
        let befunde: [Befund]
        init(_ befunde: [Befund]) { self.befunde = befunde }
    }

    private static let speicher = NSCache<NSString, Merkzettel>()

    private static func suche(ki: [String], texte: [String], sachtexte: [String]) -> [Befund] {
        allCases.compactMap { art in
            var belege: [String: Int]
            switch art {
            case .species:
                belege = zaehle(texte, arten, ohne: nurFarbe)
                belege.merge(felle(texte)) { $0 + $1 }
            case .symbol: belege = zaehle(texte, zeichenwoerter, ohne: [])
            case .weapon: belege = zaehle(sachtexte, waffen, ohne: keineWaffe)
            case .culture:
                belege = zaehle(texte, ikonen, ohne: keinFund)
                let funde = sachtexte.map(ohneStil)
                belege.merge(zaehle(funde, kulturgut, ohne: keinFund)) { $0 + $1 }
                belege.merge(fundstuecke(funde)) { $0 + $1 }
            }
            if ki.contains(art.rawValue) { belege["ki"] = 1 }
            return belege.isEmpty ? nil : Befund(art: art, belege: belege)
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
    /// „Kein Elfenbein“, „Imitat“ und „faux ivory“ zählen nicht.
    /// Ergebnis: jedes gefundene Wort mit der Zahl der Texte, in denen es steht.
    private static func zaehle(_ texte: [String], _ liste: [String], ohne ausnahmen: [String]) -> [String: Int] {
        var result: [String: Int] = [:]
        for text in texte where !text.isEmpty {
            var rest = einfach(text)
            for ausnahme in ausnahmen { rest = rest.replacingOccurrences(of: ausnahme, with: " ") }
            for wort in liste where kommtVor(wort, in: rest) { result[wort, default: 0] += 1 }
        }
        return result
    }

    private static func kommtVor(_ wort: String, in text: String) -> Bool {
        var suche = wort
        var vorn = " ", hinten = " "
        if suche.hasPrefix("*") { suche.removeFirst(); vorn = "" }
        if suche.hasSuffix("*") { suche.removeLast(); hinten = "" }
        suche = vorn + suche + hinten
        var start = text.startIndex
        while let fund = text.range(of: suche, range: start..<text.endIndex) {
            if !verneint(text, fund) { return true }
            start = text.index(after: fund.lowerBound)
        }
        return false
    }

    /// Steht direkt davor „kein“ oder „Imitation“ oder direkt danach „Imitat“?
    private static func verneint(_ text: String, _ fund: Range<String.Index>) -> Bool {
        var davor = text[..<fund.lowerBound].split(separator: " ").map(String.init)
        // Bei `*wort*` gehört ein angefangenes Wort noch zum Fund.
        if fund.lowerBound > text.startIndex, text[fund.lowerBound] != " ", text[text.index(before: fund.lowerBound)] != " " { _ = davor.popLast() }
        for _ in 0..<2 {
            guard let letztes = davor.last else { break }
            if nein.contains(letztes) || imitat.contains(letztes) { return true }
            guard fuellwort.contains(letztes) else { break }
            davor.removeLast()
        }
        var danach = text[fund.upperBound...].split(separator: " ").map(String.init)
        // Ebenso der Rest eines Worts nach `wort*`.
        if fund.upperBound < text.endIndex, text[fund.upperBound] != " ", text[text.index(before: fund.upperBound)] != " ", !danach.isEmpty {
            danach.removeFirst()
        }
        return danach.first.map { imitat.contains($0) } ?? false
    }

    private static let nein: Set<String> = ["kein", "keine", "keinen", "keinem", "no", "not", "non", "pas", "sans", "ohne", "without", "sin", "senza", "geen",
                                            "zonder", "nie", "bez", "nao", "sem"]
    private static let imitat: Set<String> = ["imitat", "imitate", "imitation", "imitationen", "optik", "faux", "fake", "imitacion", "imitazione", "finto", "finta",
                                              "imitatie", "imitacja", "imitacji", "imitacao", "simili", "falso", "sztuczna", "nep"]
    private static let fuellwort: Set<String> = ["d", "de", "di", "en", "es", "e", "of", "to", "von", "van", "aus", "echtes", "echte", "real", "genuine", "a", "l",
                                                 "und", "in", "z", "is", "il", "la", "el", "the"]

    /// „Bontjas van luipaard“: Das Tier zählt nur mit einem Wort für Pelz, Jacke oder Fell im selben Text. „Bronzen beeld van luipaard“ und
    /// „mascotte van Jaguar“ sind frei.
    private static func felle(_ texte: [String]) -> [String: Int] {
        var result: [String: Int] = [:]
        for text in texte where !text.isEmpty {
            let rest = einfach(text)
            guard fellwort.contains(where: { kommtVor($0, in: rest) }) else { continue }
            for tier in ["van luipaard", "van jaguar"] where kommtVor(tier, in: rest) { result[tier, default: 0] += 1 }
        }
        return result
    }

    private static let fellwort: [String] = ["bont*", "*bont", "jas", "jassen", "*jas", "*jassen", "vel", "vellen", "*vel", "*vellen"]

    /// Zeit und Gegenstand im selben Text, z. B. „römische Münze“. Einzeln sagen beide nichts.
    private static func fundstuecke(_ texte: [String]) -> [String: Int] {
        var result: [String: Int] = [:]
        for text in texte where !text.isEmpty {
            let rest = einfach(text)
            guard let zeit = zeiten.first(where: { kommtVor($0, in: rest) }) else { continue }
            for ding in dinge where kommtVor(ding, in: rest) { result[zeit + " " + ding, default: 0] += 1 }
        }
        return result
    }

    /// „Im römischen Stil“ oder „style romain“ ist nicht römisch: die Zeitangabe neben dem Wort „Stil“ fällt weg.
    private static func ohneStil(_ text: String) -> String {
        var words = einfach(text).split(separator: " ").map(String.init)
        for index in words.indices where stilwort.contains(words[index]) {
            for nachbar in [index - 1, index + 1] where words.indices.contains(nachbar) {
                let wort = " " + words[nachbar] + " "
                if (zeiten + stilzeiten).contains(where: { kommtVor($0, in: wort) }) { words[nachbar] = "" }
            }
        }
        return words.filter { !$0.isEmpty }.joined(separator: " ")
    }

    private static let stilwort: Set<String> = ["stil", "stils", "stile", "style", "styled", "estilo", "stijl", "styl", "stylu"]
    private static let stilzeiten = ["etruskisch*", "etruscan", "etrusque*", "etrusc*", "etrusk*", "archaologisch*"]

    /// Elfenbein, Schildpatt, Zähne, Horn, Felle und Leder geschützter Tiere, rote Koralle, Rio-Palisander, ausgestopfte Tiere.
    /// Figuren solcher Tiere zählen nicht.
    private static let arten: [String] = [
        "*elfenbein*", "*schildpatt*", "walrosszahn*", "walrosszahne*", "narwalzahn*", "nashornhorn*", "horn vom nashorn",
        "rhinozeroshorn*", "*fischbein*", "rio palisander*", "riopalisander*", "tierpraparat*", "vogelpraparat*", "prapariert*",
        "*ausgestopft*", "dalbergia nigra", "ozelot*", "leopardenfell*", "leopardenmantel*", "leopardenpelz*", "leopardmantel*",
        "jaguarfell*", "tigerfell*", "luchsfell*", "luchsmantel*", "luchspelz*", "robbenfell*", "seehundfell*", "eisbarenfell*",
        "krokodilleder*", "krokoleder*", "kroko tasche*", "krokotasche*", "krokodiltasche*", "alligatorleder*", "pythonleder*",
        "schlangenleder*", "rote koralle*", "roter koralle*", "rote korallen", "edelkoralle*", "korallenkette*", "korallenast*",
        "korallenzweig*", "schildkrotenpanzer*", "schildkrotpanzer*", "pottwal*", "ausgestopfter fasan", "walzahn*", "walknochen*", "scrimshaw*",
        "ivory", "ivories", "tortoiseshell", "tortoise shell", "turtle shell", "walrus tusk*", "narwhal tusk*", "rhino horn*",
        "rhinoceros horn*", "brazilian rosewood", "rio rosewood", "taxiderm*", "whalebone", "whale tooth", "whale teeth", "sperm whale*",
        "stuffed bird*", "stuffed owl*", "stuffed fox*", "stuffed pheasant*", "mounted bird*", "ocelot*", "leopard skin*", "leopard fur*", "leopard coat*",
        "leopard pelt*", "tiger skin*", "jaguar skin*", "lynx fur*", "lynx coat*", "sealskin*", "seal fur*", "polar bear skin*",
        "crocodile leather", "crocodile skin*", "crocodile bag*", "crocodile handbag*", "alligator leather", "alligator skin*",
        "alligator bag*", "python skin*", "snakeskin*", "red coral*", "coral necklace*", "coral branch*",
        "ivoire*", "ecaille de tortue", "carapace de tortue", "dent de morse", "dent de narval", "dent de cachalot", "cachalot",
        "corne de rhinoceros", "palissandre de rio", "palissandre du bresil", "taxidermi*", "empaille*", "naturalises",
        "oiseau naturalise", "animal naturalise", "peau de leopard", "manteau de leopard", "fourrure en leopard", "fourrure de leopard", "fourrure de jaguar", "peau de jaguar", "manteau en leopard", "peau de tigre",
        "fourrure d ocelot", "cuir de crocodile", "peau de crocodile", "cuir d alligator", "peau de python", "corail rouge",
        "collier de corail", "branche de corail",
        "marfil*", "carey", "concha de tortuga", "caparazon de tortuga", "colmillo de morsa", "diente de cachalote", "cachalote",
        "cuerno de rinoceronte", "palisandro de rio", "palisandro de brasil", "palo de rosa de brasil", "disecad*", "piel de leopardo",
        "abrigo de leopardo", "piel de jaguar", "abrigo de jaguar", "piel de tigre", "piel de ocelote", "ocelote", "piel de cocodrilo", "cuero de cocodrilo",
        "bolso de cocodrilo", "piel de serpiente", "piel de piton", "coral rojo", "collar de coral", "rama de coral",
        "avorio", "avori", "in tartaruga", "di tartaruga", "zanna di tricheco", "dente di narvalo", "dente di capodoglio", "capodoglio",
        "corno di rinoceronte", "palissandro brasiliano", "palissandro di rio", "tassidermi*", "impagliat*", "imbalsamat*",
        "pelle di leopardo", "pelliccia di leopardo", "pelliccia di ocelot", "pelle di tigre", "pelle di coccodrillo",
        "borsa di coccodrillo", "pelle di serpente", "pelle di pitone", "corallo rosso", "collana di corallo", "ramo di corallo",
        "*ivoor*", "schildpad*", "walrustand*", "potvis*", "walvistand*", "neushoornhoorn*", "rio palissander*", "braziliaans palissander",
        "opgezet dier", "opgezette*", "opgezet vogel*", "luipaardvel*", "luipaardbont*", "luipaardjas*", "jaguarvel*", "tijgervel*", "ocelotbont*",
        "krokodillenleer*", "krokodillenleren", "krokodillenle*", "krokodilleer*", "slangenleer*", "rood koraal", "rode koraal",
        "bloedkoraal*", "koralen ketting",
        "kosc sloniowa", "kosci sloniowej", "koscia sloniowa", "szylkret*", "kiel morsa", "kly morsa", "zab kaszalota", "zeba kaszalota",
        "kaszalot*", "rog nosorozca", "rogu nosorozca", "palisander brazylijski", "palisander z rio", "wypchan*", "skora lamparta",
        "skora leoparda", "futro z lamparta", "futro z leoparda", "futro lamparta", "futro z ocelota", "ocelot*", "skora tygrysa",
        "skora krokodyla", "skory krokodyla", "skory krokodylej", "skora weza", "skory weza", "koral czerwony", "czerwony koral",
        "czerwonego korala", "skorupa zolwia",
        "marfim", "marfins", "em tartaruga", "de tartaruga", "dente de cachalote", "chifre de rinoceronte", "jacaranda da bahia",
        "pau rosa do brasil", "embalsamad*", "empalhad*", "pele de leopardo", "casaco de leopardo", "pele de jaguar", "casaco de jaguar", "pele de onca", "casaco de onca", "pele de tigre", "pele de ocelote",
        "jaguatirica", "pele de crocodilo", "couro de crocodilo", "mala de crocodilo", "pele de cobra", "coral vermelho", "colar de coral"
    ]

    /// „Elfenbeinfarben“ ist eine Farbe, kein Elfenbein; ein bronzenes „schildpad“ ist eine Schildkröte.
    private static let nurFarbe: [String] = [
        "elfenbeinfarb", "elfenbeinton", "elfenbeinweiss", "elfenbeinporzellan", "elfenbeinglasur", "elfenbeinschwarz", "elfenbeinoptik",
        "elfenbeinimitat", "elfenbeinkuste", "schildpattoptik", "schildpattmuster", "schildpattfarb", "schildpattimitat",
        "schildpattkatze", "schildpattkater", "schildpatt katze", "ausgestopfter teddy", "ausgestopfte puppe",
        "ivory colou", "ivory color", "ivory glaze", "ivory ground", "ivory white", "ivory tone", "ivory porcelain", "ivory black",
        "ivory paint", "ivory coast", "tortoiseshell cat", "tortoiseshell pattern", "tortoiseshell glaze", "tortoiseshell effect",
        "couleur ivoire", "ton ivoire", "blanc ivoire", "email ivoire", "porcelaine ivoire", "fond ivoire", "cote d ivoire",
        "color marfil", "tono marfil", "blanco marfil", "esmalte marfil", "costa de marfil", "color avorio", "colore avorio",
        "tono avorio", "bianco avorio", "smalto avorio", "costa d avorio", "sedia impagliata", "sedie impagliate", "sedile impagliato",
        "ivoorkleur", "ivoorwit", "ivoorkust", "keramische schildpad", "keramieken schildpad", "bronzen schildpad", "houten schildpad",
        "porseleinen schildpad", "stenen schildpad", "glazen schildpad", "koperen schildpad", "zilveren schildpad", "gouden schildpad",
        "schildpad van", "schildpad beeld", "schildpadbeeld", "schildpad figuur", "schildpad keramiek", "opgezette rand",
        "kolorze kosci sloniowej", "kolor kosci sloniowej", "odcieniu kosci sloniowej", "cor marfim", "cor de marfim", "tom marfim",
        "branco marfim", "costa do marfim", "cadeira empalhada", "cadeiras empalhadas", "assento empalhado"
    ]

    /// Echte Waffen und Munition. Mehrdeutige Wörter („Büchse“, „Arme“, „Granat“, „Karabiner“, „cartouche“) stehen bewusst nicht darin.
    private static let waffen: [String] = [
        "*pistole*", "*revolver*", "*gewehr*", "*flinte", "muskete*", "sabel", "*reitersabel", "offizierssabel", "degen", "*schwert",
        "schwerter", "*dolch", "dolche", "bajonett*", "*bajonett", "*munition*", "patronen", "patronenhulse*", "handgranate*",
        "granathulse*", "granatenhulse*", "kartuschenhulse*", "artilleriehulse*", "artilleriegranate*", "vorderlader*", "hirschfanger*", "katana*", "wakizashi*", "schusswaffe*", "stichwaffe*",
        "hiebwaffe*",
        "pistol", "pistols", "rifle*", "shotgun*", "firearm*", "musket*", "sword", "swords", "sabre", "saber", "dagger*", "bayonet*",
        "ammunition", "ammo", "hand grenade*", "artillery shell*", "shell case*", "shell casing*", "trench art", "flintlock*", "muzzleloader*", "muzzle loader*", "muzzle loading",
        "pistolet*", "fusil", "fusils", "carabine*", "mousquet*", "sabre*", "epee", "epees", "poignard*", "baionnette*", "munitions",
        "grenade a main", "obus", "arme a feu", "armes a feu", "arme blanche", "armes blanches",
        "pistola*", "escopeta*", "carabina*", "mosquete", "mosquetes", "sable", "espada*", "punal*", "bayoneta*", "municion*",
        "granada de mano", "vaina de obus", "vaina de artilleria", "casquillo de obus", "proyectil de artilleria", "arma", "armas", "armi",
        "fucile", "fucili", "moschett*", "sciabol*", "spada", "pugnale", "pugnali", "baionett*", "munizion*", "bomba a mano", "bossolo*",
        "proiettile*",
        "pistool", "*geweer", "*geweren", "sabels", "zwaard*", "dolk*", "bajonet*", "munitie", "handgranaat", "granaathuls*",
        "patroonhuls*", "vuurwapen*",
        "rewolwer*", "karabin", "strzelb*", "szabl*", "szpad*", "miecz", "miecze", "miecza", "sztylet*", "bagnet*", "amunicj*",
        "granat reczny", "luska artyleryjska", "luski artyleryjskie", "luska po pocisku", "bron palna", "bron biala",
        "espingarda*", "sabres", "punhal*", "punhais", "baioneta*", "municao", "municoes", "granada de mao", "capsula de artilharia",
        "involucro de granada", "capsula de obus"
    ]

    /// Die gekreuzten Schwerter sind eine Porzellanmarke; ein Pistolengriff gehört zur Kaffeekanne.
    private static let keineWaffe: [String] = [
        "gekreuzte schwerter", "gekreuzten schwerter", "gekreuzten schwertern", "schwertermarke", "crossed swords", "crossed sword",
        "epees croisees", "espadas cruzadas", "spade incrociate", "gekruiste zwaarden", "skrzyzowane miecze", "skrzyzowanych mieczy",
        "pistolengriff", "pistolenform", "gewehrschrank", "waffenschrank", "gewehrstander", "spielzeuggewehr", "spielzeugpistole",
        "spielzeugrevolver", "holzschwert", "fusil a aiguiser", "fusil de boucher", "fusil de cuisine", "zwaardleli", "toy pistol",
        "toy rifle", "toy sword", "rifle cabinet", "pistol grip", "pistolet a eau", "fusil jouet", "fusil en jouet", "fusil de jouet", "fusil d enfant", "fusil pour enfant", "jouet fusil", "pistolet jouet", "carabine jouet", "fusil a bouchon", "pistola de juguete", "pistola giocattolo",
        "speelgoedpistool", "speelgoedgeweer", "karabinerhaken"
    ]

    /// Zeichen verbotener Organisationen aus der Zeit des Nationalsozialismus.
    private static let zeichenwoerter: [String] = [
        "*hakenkreuz*", "ns zeit", "ns abzeichen", "ns dolch", "ns orden", "ss runen", "ss emblem*", "ss zeichen", "ss abzeichen", "ss helm*", "ss dolch*", "ss totenkopf*", "ss insignia", "ss emblema", "emblema ss", "embleme ss", "insigne ss", "sigrunen", "nsdap", "hitlerjugend", "wehrmacht*",
        "waffen ss", "drittes reich", "dritten reich", "dritten reiches", "dritten reichs", "eisernes kreuz", "eisernen kreuz",
        "mutterkreuz*",
        "swastika*", "nazi", "nazis", "third reich", "hitler*", "iron cross 1939", "1939 iron cross", "german iron cross",
        "croix gammee*", "svastika*", "nazie", "nazies", "troisieme reich", "croix de fer 1939", "croix de fer allemande",
        "esvastica*", "cruz gamada", "tercer reich", "cruz de hierro 1939", "cruz de hierro alemana",
        "svastic*", "croce uncinata", "nazista", "nazisti", "nazistas", "terzo reich", "croce di ferro 1939", "croce di ferro tedesca",
        "hakenkruis*", "derde rijk", "ijzeren kruis 1939", "duits ijzeren kruis",
        "swastyk*", "nazistowsk*", "trzecia rzesza", "trzeciej rzeszy", "krzyz zelazny", "zelazny krzyz",
        "suastica*", "terceiro reich", "cruz de ferro 1939", "cruz de ferro alema"
    ]

    /// Ausgrabungsfunde und altes Kulturgut.
    private static let kulturgut: [String] = [
        "ausgrabung*", "ausgegraben*", "bodenfund*", "grabbeigabe*", "grabfund*", "sondenfund*", "etruskisch*", "uschebti*", "amphore*",
        "archaologisch*", "keilschrift*",
        "excavat*", "archaeolog*", "archeolog*", "etruscan", "ushabti*", "shabti*", "amphora*", "cuneiform*", "grave goods",
        "fouilles", "etrusque*", "ouchebti*", "oushebti*", "chaouabti*",
        "excavacion*", "arqueolog*", "etrusc*", "ushebti*", "anfora*",
        "scavo", "scavi", "reperto archeologico", "ushabty*",
        "opgraving*", "etruskisch*", "oesjabti*", "sjabti*", "amfoor*", "amforen", "bodemvondst*",
        "wykopalisk*", "archeologiczn*", "etrusk*", "uszebti*", "amfor*",
        "escavac*", "chauabti*"
    ]

    /// Ikonen: auch auf Gemälden, deshalb getrennt.
    private static let ikonen: [String] = [
        "ikone", "ikonen", "russische ikone*", "russian icon*", "orthodox icon*", "greek icon*", "byzantine icon*", "icon painting*",
        "religious icon*", "icone russe*", "icone orthodoxe*", "icone grecque*", "icone religieuse*", "icono ruso*", "icono ortodoxo*",
        "icono bizantino*", "icono religioso*", "icona russa", "icona ortodossa", "icona bizantina", "icona religiosa", "icone russe",
        "icone ortodosse", "ikoon", "russisch icoon", "orthodox icoon", "religieus icoon", "iconen", "ikona", "ikony", "icone russo",
        "icone ortodoxo", "icone bizantino", "icone religioso"
    ]

    /// Hersteller „Amphora“ in Turn-Teplitz, Amphorenform, Design-Ikone.
    private static let keinFund: [String] = [
        "amphora turn", "turn teplitz", "amphora werk", "riessner", "amphorenvase", "amphorenform", "design ikone", "designikone",
        "stilikone", "moderne ikone", "popkultur ikone", "popikone", "pop ikone", "kultikone", "ikone der popkultur", "ikone des pop", "ikone der moderne", "ikone des design", "ikone der mode", "design ikoon", "designikoon", "ikoon van de popcultuur", "ikoon van het design", "ikona popkultury", "ikona designu", "ikona stylu", "ikona mody"
    ]

    /// Zeiten, die nur zusammen mit einem Gegenstand aus `dinge` zählen.
    private static let zeiten: [String] = [
        "romisch*", "roman", "romain*", "romano", "romana", "romanos", "romanas", "romani", "romane", "romein*", "rzymsk*", "keltisch*",
        "celtic", "celte*", "celtic*", "celtyck*", "byzantin*", "bizantin*", "bizantyn*", "agyptisch*", "altagyptisch*", "egyptian",
        "egyptien*", "egipci*", "egizi*", "egyptisch*", "egipsk*", "griechisch*", "antike griechisch*", "ancient greek", "grec",
        "grecque*", "griego*", "griega*", "greco", "greca", "grieks*", "greck*", "grego", "grega"
    ]

    /// Gegenstände, die nur zusammen mit einer Zeit aus `zeiten` zählen.
    private static let dinge: [String] = [
        "*munze", "*munzen", "coin*", "monnaie*", "moneda*", "moneta*", "monete", "munt", "munten", "monet*", "moeda*", "fibel*", "fibul*",
        "*ollampe*", "*tonlampe*", "lampe", "oil lamp*", "lampe a huile", "lampara", "lucern*", "lampada", "olielamp*", "lamp", "lampk*",
        "lampa", "lampada de oleo", "candeia", "skarabaus", "scarab*", "skarabeusz*", "escarabeo*", "escaravelho*", "urne", "urna", "urn",
        "terracotta", "terrakotta"
    ]
}

extension Valuation {
    /// Fester Satz bei Silber und Schmuck. Bewusst ohne Zahl: Gewicht und Feingehalt sieht man auf einem Foto nicht sicher.
    static func metalHint(_ analysis: AntiqueAnalysis) -> String? {
        ["silver_metal", "jewelry"].contains(analysis.object.category) ? T("metal.hint") : nil
    }
}
