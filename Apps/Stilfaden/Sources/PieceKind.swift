import Foundation

/// Was für ein Teil es genau ist, aus dem Namen in allen acht Sprachen gelesen. Die Arten der App sind grob
/// („Hose oder Rock“, „Zubehör“); für „So etwas hast du schon“ reicht das nicht: Ein Rock ist keine Hose, ein Gürtel keine Mütze.
enum PieceKind {
    /// Reihenfolge zählt: Das Genauere steht vorn („Lederjacke“ vor „Jacke“).
    private static let outerwear: [(String, [String])] = [
        ("blazer", ["blazer", "sakko", "suit jacket", "veste de costume", "americana", "marynark", "colbert"]),
        ("leather", ["lederjack", "leather jacket", "biker", "perfecto", "blouson en cuir", "veste en cuir", "cazadora de cuero", "chaqueta de cuero",
                     "chaqueta de piel", "giacca di pelle", "giacca in pelle", "blusão de couro", "casaco de couro", "leren jas", "leren jack",
                     "skórzan", "ramones"]),
        ("denim", ["jeansjack", "denim jacket", "jean jacket", "veste en jean", "chaqueta vaquera", "cazadora vaquera", "giacca di jeans",
                   "blusão de ganga", "casaco de ganga", "spijkerjas", "spijkerjack", "kurtka jeansow", "kurtka dżins"]),
        ("vest", ["weste", "vest", "gilet", "chaleco", "colete", "bodywarmer", "kamizelk"]),
        ("puffer", ["daunen", "stepp", "puffer", "down jacket", "doudoune", "plumífero", "plumas", "piumino", "acolchoad", "donsjas", "puchow", "pikowan"]),
        ("rain", ["regen", "raincoat", "rain jacket", "imperméable", "chubasquero", "impermeabil", "impermeável", "przeciwdeszcz"]),
        ("parka", ["parka", "parca"]),
        ("coat", ["mantel", "trench", "coat", "manteau", "abrigo", "gabardina", "cappotto", "casaco comprido", "sobretudo", "jas lang", "płaszcz"])
    ]
    private static let shoes: [(String, [String])] = [
        ("loafer", ["loafer", "mokassin", "mocas", "mokas", "instap", "mocassin", "bootsschuh", "boat shoe"]),
        ("ankle", ["stiefelette", "ankle boot", "bottine", "botín", "botines", "tronchett", "botim", "enkellaars", "botki", "chelsea"]),
        ("boot", ["stiefel", "boot", "bottes", "botas", "stival", "laarz", "kozak"]),
        ("sandal", ["sandal", "sandał", "flip", "badelatsch", "pantolette", "tongs", "chanclas", "infradito", "chinelo"]),
        ("heel", ["pumps", "high heel", "stiletto", "absatz", "escarpin", "tacón", "tacones", "décollet", "salto alto", "hakken", "szpilk", "czółenk"]),
        ("ballet", ["ballerina", "ballet", "bailarina", "sabrina", "baletk", "balerin"]),
        ("sport", ["laufschuh", "running", "sportschuh", "fußballschuh", "course à pied", "corsa", "corrida", "hardloop", "do biegania"]),
        ("sneaker", ["sneaker", "turnschuh", "trainer", "basket", "zapatillas", "ténis", "ginnastica", "gymschoen", "sportow"]),
        ("lace", ["schnürschuh", "lederschuh", "oxford", "derby", "derbies", "budapester", "brogue", "leather shoe", "chaussures en cuir",
                  "zapatos de cuero", "zapatos de piel", "scarpe di pelle", "scarpe in pelle", "sapatos de couro", "sapatos de pele", "leren schoen",
                  "skórzane buty", "buty skórzan", "półbut"])
    ]
    private static let accessories: [(String, [String])] = [
        ("belt", ["gürtel", "belt", "ceinture", "cinturón", "cintura", "cinto", "riem", "pasek"]),
        ("hat", ["mütze", "beanie", "hut", "kappe", "cap", "hat", "bonnet", "chapeau", "casquette", "gorr", "sombrero", "berrett", "cappell",
                 "chapéu", "boné", "muts", "hoed", "pet", "czapk", "kapelusz"]),
        ("scarf", ["schal", "tuch", "scarf", "écharpe", "foulard", "bufanda", "pañuelo", "sciarpa", "cachecol", "lenço", "sjaal", "szal", "chust"]),
        ("glove", ["handschuh", "glove", "gants", "guantes", "guanti", "luvas", "handschoen", "rękawicz"]),
        ("tie", ["krawatte", "fliege", "necktie", "bow tie", "cravate", "corbata", "cravatta", "gravata", "stropdas", "krawat"]),
        ("watch", ["uhr", "watch", "montre", "reloj", "orologio", "relógio", "horloge", "zegar"]),
        ("glasses", ["brille", "glasses", "lunettes", "gafas", "occhiali", "óculos", "bril", "okular"]),
        ("necklace", ["kette", "necklace", "collier", "collar", "collana", "colar", "ketting", "naszyjnik"]),
        ("bracelet", ["armband", "bracelet", "pulsera", "bracciale", "pulseira", "bransolet"]),
        ("ring", ["ring", "bague", "anillo", "anello", "anel", "pierścion"]),
        ("earring", ["ohrring", "earring", "boucles d", "pendiente", "orecchin", "brinco", "oorbel", "kolczyk"])
    ]
    private static let bags: [(String, [String])] = [
        ("backpack", ["rucksack", "backpack", "sac à dos", "mochila", "zaino", "rugzak", "plecak"]),
        ("sport", ["sporttasche", "gym bag", "sac de sport", "bolsa de deporte", "borsone", "saco de desporto", "sporttas", "torba sportow"]),
        ("wallet", ["geldbörse", "portemonnaie", "wallet", "portefeuille", "cartera", "portafogli", "carteira", "portemonnee", "portfel"])
    ]

    static func of(category: GarmentCategory, name: String, warmth: Warmth, formality: Int) -> String? {
        let text = name.lowercased()
        let words = text.split { !$0.isLetter }.map(String.init)
        // Kurze Wörter wie „Hut“ oder „Ring“ zählen nur als Wort oder am Wortende („Strohhut“), nicht mitten in einem anderen.
        func has(_ part: String) -> Bool {
            guard part.count <= 4 else { return text.contains(part) }
            return words.contains { $0.hasSuffix(part) || $0 == part + "s" || $0 == part + "e" }
        }
        func first(_ list: [(String, [String])]) -> String? { list.first { entry in entry.1.contains(where: has) }?.0 }
        switch category {
        case .top, .bottom: return GarmentCut.best(category: category, name: name, warmth: warmth, formality: formality).rawValue
        case .dress: return "dress"
        case .outerwear: return first(outerwear)
        case .shoes: return first(shoes)
        case .bag: return first(bags) ?? "bag"
        // „Ohrring“ und „Ohrringe“ enthalten „ring“, darum das Genauere zuerst.
        case .accessory: return accessories.last.flatMap { first([$0]) } ?? first(accessories)
        }
    }

    /// Was ein Teil dem Namen nach sein kann. Gröber als `of`: „Hose“ und „Stoffhose“ sind beide lange Hosen, „Stiefel“ und
    /// „Stiefeletten“ beide Stiefel, ein Poloshirt kann als T-Shirt oder als Hemd gelesen werden. Leer, wenn der Name nichts verrät.
    static func families(category: GarmentCategory, name: String) -> Set<String> {
        let text = name.lowercased()
        func has(_ words: [String]) -> Bool { words.contains { text.contains($0) } }
        // Derselbe Schnitt bei gegensätzlicher Wärme und Schick-Stufe heißt: Er kommt aus dem Namen, nicht aus der Annahme.
        let low = GarmentCut.best(category: category, name: name, warmth: .light, formality: 1)
        let high = GarmentCut.best(category: category, name: name, warmth: .warm, formality: 5)
        let named = low == high ? low : nil
        func kind() -> String? { of(category: category, name: name, warmth: .medium, formality: 3) }
        switch category {
        case .top:
            if has(["polo"]) { return ["tee", "shirt"] }
            // „Shirt“ allein ist auf Deutsch ein T-Shirt, auf Englisch ein Hemd.
            if named == .shirt, has(["shirt"]) { return ["tee", "shirt"] }
            return named.map { [$0.rawValue] } ?? []
        case .bottom:
            if named == .skirt || named == .shorts { return named.map { [$0.rawValue] } ?? [] }
            if named != nil || has(["hose", "pants", "trouser", "pantal", "calça", "broek", "spodni"]) { return ["long"] }
            return []
        case .dress: return ["dress"]
        case .outerwear:
            guard let kind = kind() else { return [] }
            return ["coat", "parka", "rain", "puffer"].contains(kind) ? ["coat"] : [kind]
        case .shoes:
            switch kind() {
            case "ankle", "boot": return ["boot"]
            case "loafer", "lace": return ["low"]
            case "sport", "sneaker": return ["sneaker"]
            case let other?: return [other]
            case nil: return []
            }
        case .bag: return kind() == "wallet" ? ["wallet"] : ["bag"]
        case .accessory: return kind().map { [$0] } ?? []
        }
    }

    enum Likeness { case same, unknown, different }

    /// Verrät ein Name von Jacke, Schuhen oder Zubehör die Art nicht, bleibt es offen: dann ist höchstens die Farbe ähnlich.
    static func compare(_ a: PlannerPiece, _ b: PlannerPiece) -> Likeness {
        guard a.category == b.category else { return .different }
        if let x = a.kind, let y = b.kind { return x == y ? .same : .different }
        switch a.category {
        case .outerwear, .shoes, .accessory: return .unknown
        default: return .same
        }
    }

    /// Wie nah zwei Farben sein müssen. Dunkle Töne liegen im Rechenraum eng beieinander, darum gilt dort eine kleinere Grenze:
    /// Dunkelblau ist nicht Schwarz.
    static func colorLimit(_ a: String, _ b: String) -> Double {
        let brightness = max(ColorHarmony.hsb(hex: a)?.brightness ?? 1, ColorHarmony.hsb(hex: b)?.brightness ?? 1)
        return brightness < 0.4 ? 0.1 : 0.2
    }
}

/// „Ist das dein Hellblaues Hemd?“: Erkannte Teile werden auf dem iPhone mit dem ganzen Schrank verglichen, nicht nur mit den
/// Namen, die in die Anfrage passen.
enum OwnedGuess {
    /// Teile aus dem Schrank, die es sein könnten, das ähnlichste zuerst. Leer = wohl neu.
    static func candidates(for item: PlannerPiece, in closet: [PlannerPiece], limit: Int = 4) -> [UUID] {
        closet.compactMap { piece -> (UUID, Double)? in
            // Hier wird nur gefragt: Still bleibt es erst, wenn beide Namen klar Verschiedenes sagen (Rock und Hose).
            guard item.category == piece.category,
                  item.families.isEmpty || piece.families.isEmpty || !item.families.isDisjoint(with: piece.families),
                  let distance = ClosetMatch.colorDistance(piece.hex, item.hex) else { return nil }
            // Licht verfälscht Farben auf Fotos, darum etwas großzügiger als beim Kauf: Hier wird nur gefragt.
            let limit = PieceKind.colorLimit(piece.hex, item.hex) * 1.6
            guard distance < limit else { return nil }
            return (piece.id, distance + (PieceKind.compare(item, piece) == .same ? 0 : 0.1))
        }
        .sorted { $0.1 == $1.1 ? $0.0.uuidString < $1.0.uuidString : $0.1 < $1.1 }
        .prefix(limit).map(\.0)
    }
}
