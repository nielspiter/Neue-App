import Foundation

/// Ordnet einem Kochschritt die Zutaten zu, die darin vorkommen („Eier unterrühren“ → „2 Eier“).
enum StepIngredients {
    /// Wörter, die allein keine Zutat benennen: Zubereitung, Farbe, Größe, Verpackung, Bindewörter (alle ohne Akzente).
    static let fillers: Set<String> = [
        "aus", "der", "die", "das", "dem", "den", "mit", "und", "von", "vom", "oder", "fur", "zum", "dose", "dosen", "glas", "pack", "packung",
        "frisch", "frische", "frischer", "frisches", "rote", "roter", "rotes", "rot", "grune", "gruner", "grunes", "gelbe", "gelber", "weisse",
        "weisser", "grosse", "grosser", "grosses", "kleine", "kleiner", "kleines", "fein", "feine", "gehackt", "gehackte", "gerieben", "geriebener",
        "getrocknet", "getrocknete", "heiss", "kalt", "warm", "weich", "reife", "reifer", "stuck",
        "the", "and", "with", "from", "for", "can", "cans", "tin", "fresh", "red", "green", "yellow", "white", "black", "large", "small", "medium",
        "chopped", "dried", "ground", "grated", "ripe", "warm", "cold", "soft", "canned", "tinned",
        "les", "des", "une", "avec", "boite", "frais", "fraiche", "rouge", "vert", "verte", "blanc", "blanche", "grand", "petit", "petite", "hache",
        "del", "las", "los", "con", "lata", "fresco", "fresca", "rojo", "roja", "verde", "blanco", "blanca", "grande", "pequeno", "picado",
        "della", "dei", "delle", "rosso", "rossa", "bianco", "bianca", "piccolo", "piccola", "tritato", "barattolo",
        "com", "dos", "das", "vermelho", "vermelha", "branco", "pequena", "picada",
        "uit", "het", "van", "een", "met", "blik", "verse", "rode", "groene", "witte", "gele", "grote", "gehakte",
        "puszki", "swieze", "swieza", "czerwona", "czerwony", "zielona", "biala", "duza", "duzy", "maly", "mala"
    ]

    /// Zutaten, die ein Schritt nennt. Jedes Wort des Schritts gehört der Zutat, die es am genauesten trifft: „Butter“ meint die Butter
    /// und nicht die Erdnussbutter, „olive oil“ das Öl und nicht die Oliven. Gebeugte Formen zählen in allen acht Sprachen mit
    /// („bulionu“ und „bulion“, „cebulę“ und „cebula“, „limões“ und „limão“).
    static func find(_ lines: [IngredientLine], in step: String) -> [IngredientLine] {
        let polish = WordForms.isPolish(lines.map(\.raw).joined(separator: " ") + " " + step)
        let text = tokens(step).map { Token($0, polish: polish) }
        let nouns = lines.map { line in line.isHeading ? [] : Self.nouns(line.name.isEmpty ? line.raw : line.name).map { Noun($0, polish: polish) } }
        let hits = nouns.map { list in list.map { noun in text.map { noun.match($0) } } }
        var owners = text.indices.map { owner(of: $0, hits: hits, text: text) }
        for index in text.indices where owners[index].count > 1 && isTwin(text[index].forms.word) {
            owners[index] = seasoned(owners[index], at: index, owners: owners, lines: lines)
        }
        let found = Set(owners.joined())
        return lines.indices.filter { found.contains($0) }.map { lines[$0] }
    }

    /// Wie genau ein Wort des Schritts eine Zutat trifft.
    private enum Match: Int, Comparable {
        case nothing, base, part, word
        static func < (a: Match, b: Match) -> Bool { a.rawValue < b.rawValue }
    }

    /// Tragendes Wort einer Zutat mit allem, was zum Vergleichen gebraucht wird.
    private struct Noun {
        let whole: WordForms
        /// „knoblauch“ aus „knoblauchzehe“.
        let bare: WordForms?
        /// „reis“ aus „risottoreis“.
        let bases: [WordForms]

        init(_ word: String, polish: Bool) {
            whole = WordForms(word, polish: polish)
            bare = StepIngredients.withoutPart(word).map { WordForms($0, polish: polish) }
            let ends = StepIngredients.baseNouns.filter { base in
                ["", "n", "en", "e", "s"].contains { word.count >= base.count + $0.count + 3 && word.hasSuffix(base + $0) }
            }
            bases = ends.map { WordForms($0, polish: false) }
        }

        func match(_ token: Token) -> Match {
            if token.forms.word.isEmpty { return .nothing }
            if whole.isSame(token.forms) { return .word }
            if let bare, bare.isSame(token.forms) { return .part }
            // „Zitronenschale“ nennt die Zitrone, „Eigelb“ die Eier.
            if let rest = token.rest, whole.isSame(rest) { return .part }
            // „Brühe angießen“ meint die Gemüsebrühe, „Reis zugeben“ den Risottoreis.
            return bases.contains { $0.isSame(token.forms) } ? .base : .nothing
        }
    }

    /// Wort des Schritts, auch ohne angehängten Teil („zitronenschale“ → „zitronen“).
    private struct Token {
        let forms: WordForms
        let rest: WordForms?

        init(_ word: String, polish: Bool) {
            forms = WordForms(word, polish: polish)
            rest = StepIngredients.withoutPart(word).map { WordForms($0, polish: polish) }
        }
    }

    /// Zutaten, die das Wort an dieser Stelle am besten trifft (mehrere nur bei Gleichstand).
    private static func owner(of index: Int, hits: [[[Match]]], text: [Token]) -> [Int] {
        let beside = neighbours(of: index, in: text)
        var best: (phrase: Bool, match: Match, nouns: Int) = (false, .nothing, .max)
        var result: [Int] = []
        for (line, list) in hits.enumerated() {
            let match = list.map { $0[index] }.max() ?? .nothing
            guard match > .nothing else { continue }
            // Steht daneben ein zweites Wort derselben Zutat („olive oil“, „huile d’olive“)?
            let phrase = match >= .part && list.contains { noun in noun[index] < .part && beside.contains { noun[$0] >= .part } }
            let better: Bool
            if phrase != best.phrase {
                better = phrase
            } else if match != best.match {
                better = match > best.match
            } else {
                better = list.count < best.nouns
            }
            if better {
                best = (phrase, match, list.count)
                result = [line]
            } else if phrase == best.phrase, match == best.match, list.count == best.nouns {
                result.append(line)
            }
        }
        return result
    }

    private static func neighbours(of index: Int, in text: [Token]) -> [Int] {
        var result: [Int] = []
        for way in [-1, 1] where text.indices.contains(index + way) {
            result.append(index + way)
            if links.contains(text[index + way].forms.word), text.indices.contains(index + 2 * way) { result.append(index + 2 * way) }
        }
        return result
    }

    /// „pepper“, „papryka“ und „Paprika“ sind Gewürz und Gemüse. Es zählt, was im Schritt danebensteht: „salt and pepper“ oder „onion and pepper“.
    private static func isTwin(_ word: String) -> Bool { ["pepper", "papryk", "paprik"].contains { word.hasPrefix($0) } }

    private static func seasoned(_ candidates: [Int], at index: Int, owners: [[Int]], lines: [IngredientLine]) -> [Int] {
        guard Set(candidates.map { isSeasoning(lines[$0]) }).count == 2 else { return candidates }
        let around = (max(0, index - 2)...min(owners.count - 1, index + 2)).filter { $0 != index }.flatMap { owners[$0] }
        let spice = around.contains { !candidates.contains($0) && isSeasoning(lines[$0]) }
        return candidates.filter { isSeasoning(lines[$0]) == spice }
    }

    private static func isSeasoning(_ line: IngredientLine) -> Bool {
        line.quantity == nil || line.unit == .tsp || line.unit == .pinch
    }

    // MARK: Wörter

    /// Wörter des Schritts; ein leeres Wort trennt an Satzzeichen („olive oil, olives“).
    private static func tokens(_ step: String) -> [String] {
        var out: [String] = []
        for part in step.components(separatedBy: CharacterSet(charactersIn: ",.;:()!?")) {
            // „agli“ ist im Italienischen meist nur „an den“, nicht der Knoblauch.
            for word in words(part) where word != "agli" {
                if let named = verbs[word] { out += named } else { out.append(word) }
            }
            out.append("")
        }
        return out
    }

    /// Tragende Wörter einer Zutat: „320 g ryżu do risotto“ → „ryzu“, „Tomaten aus der Dose“ → „tomaten“.
    static func nouns(_ name: String) -> [String] {
        let plain = IngredientParser.removingVague(name)
        let head = plain.components(separatedBy: CharacterSet(charactersIn: ",(")).first ?? plain
        var list = words(head)
        if list.isEmpty { list = words(name) }
        if let end = list.indices.first(where: { $0 > 0 && cuts.contains(list[$0]) }) { list = Array(list[..<end]) }
        let long = list.filter { ($0.count >= 3 || shortNouns.contains($0)) && !fillers.contains($0) }
        let named = long.filter { !general.contains($0) }
        let core = named.filter { !parts.contains($0) }
        if !core.isEmpty { return core }
        return named.isEmpty ? long.filter { !cuts.contains($0) } : named
    }

    /// „zitronenschale“ → „zitronen“, „eigelb“ → „ei“; nil, wenn kein Teil einer Zutat angehängt ist.
    static func withoutPart(_ word: String) -> String? {
        for part in gluedParts where word.count > part.count && word.hasSuffix(part) {
            let rest = String(word.dropLast(part.count))
            if rest == "ei" || rest == "ui" || (rest.count >= 4 && !notNouns.contains(rest)) { return rest }
        }
        return nil
    }

    private static func list(_ text: String) -> [String] { text.split(whereSeparator: \.isWhitespace).map(String.init) }

    /// Nach diesen Wörtern steht nur noch der Zweck oder die Verpackung („ryżu do risotto“, „tomates en conserve“).
    private static let cuts = Set(list("""
        according aus avec con dla do em for from fur in met mit na nach para per pour selon to uit voor w with zum
        """))

    /// Zwischen zwei Wörtern einer Zutat („huile d’olive“, „oliwa z oliwek“).
    private static let links = Set(list("""
        d da de del des di do du of van z
        """))

    /// Zutaten mit nur zwei Buchstaben.
    private static let shortNouns: Set<String> = ["ei", "ol", "ui", "il"]

    /// Beschreiben eine Zutat, benennen sie aber nicht (Farbe, Zustand, „Gemüse“ in „Gemüsebrühe“). Nur für die Schritte;
    /// `fillers` gilt auch für den Titel.
    private static let general = Set(list("""
        all baking biale bialego bialej bialy bialych bianche bianchi bio blancas blanches blancos blancs boneless branca brancas
        brancos braune braunen brauner brown calda caliente chaud chaude chimique conserve czarna czarne czarny czarnych czerwone
        czerwonego czerwonej czerwonych dark demi douce doux dunkle duze duzych extra fijn fijne fraiches fredda freddo free frescas
        fresche freschi frescos freshly fria frio frischen froid froide ganze ganzer gedroogde geel gehackten gehacktes gelben gelbes
        gemischte gemischter gemuse geraspte geriebene geriebenen geriebenes getrockneter getrocknetes goraca gorace goracego goracy
        gosto gout gouts grob grobes groen groente groenten grof grunen gusto hachee haches halbe half heisse heisser heisses helle
        hete hot kalte kalter kaltes koude legume legumes light male malych mixed morada moradas naar negra negras negro negros nera
        nere neri nero noir noire noires noirs optional ostra ostrej ostry pelati plain preta pretas preto pretos purpose quente
        quimica range reifen risotti risotto rojas rojos rood rosse rossi roten rouges roxa roxas salted schwarze schwarzen schwarzer
        schwarzes sea selon skinless slodka slodki slodkiej smaak smaku suszone suszonego suszonej suszony suszonych swiezego swiezej
        swiezy swiezych unsalted vegetable vegetables vegetale verdes verdi verdura verduras vermelhas vermelhos vertes verts vierge
        virgem virgen virgin warme warmes warzywna warzywnego warzywny weiche weissen weisses whole wit zielone zielonego zielonej
        zielony zielonych zolta zolte zoltej zolty zwart zwarte
        """))

    /// Teile einer Zutat als eigenes Wort („lemon juice“, „feuilles de basilic“).
    private static let parts = Set(list("""
        abrieb blaadjes blancs blatt blatter blokjes breast breasts brin brins brust casca clove cloves dente dentes diente dientes
        feuille feuilles file filet filete filetes filets filetti filetto filety fillet fillets flakes foglia foglie folha folhas
        galazka galazki gelb gemisch gousse gousses hoja hojas juice jus leaf leaves lisc lisci liscie masse mischung morceaux natka
        natke natki partjes pechuga pechugas peel peito peitos petti petto piel piers piersi plakjes poeder powder pulver ralladura
        rama ramas rametti rametto raminho rasp raspa reepjes ring ringe ringen saft sap schale schalen scheibe scheiben schenkel
        schil schnee scorza skorka skorke skorki slices sok soku spalte spalten spicchi spicchio sprig sprigs streifen stuck
        stuckchen stucke stukjes succo sumo takje takjes teen teentje teentjes tenen thigh thighs wedges weiss wurfel zabek zabki
        zabkow zehe zehen zest zeste zesten zumo zweig zweige
        """))

    /// Teile, die im Deutschen und Niederländischen angehängt werden, längste zuerst.
    private static let gluedParts = list("""
        abrieb blaadjes blatt blatter blattern blokjes gelb gemisch masse mischung partjes plakjes poeder pulver rasp reepjes ringe
        ringen saft sap schale scheibe scheiben schil schnee spalte spalten streifen stuckchen stucke stucken stukjes takje takjes
        teen teentje teentjes tenen weiss wurfel wurfeln zehe zehen zeste zesten zweig zweige zweigen
        """).sorted { ($0.count, $0) > ($1.count, $1) }

    /// Keine Zutaten vor einem angehängten Teil („Backpulver“ hat nichts mit „backen“ zu tun).
    private static let notNouns: Set<String> = ["back", "bak", "koch", "brat", "mess"]

    /// Grundwörter, mit denen ein Schritt eine zusammengesetzte Zutat meint (Deutsch, Niederländisch; ohne Akzente).
    private static let baseNouns = list("""
        azijn beeren bloem bohnen bonen boter bouillon brood brot bruhe butter essig fleisch fond hackfleisch honig joghurt kaas
        kartoffeln kase linsen mehl melk milch nudeln nusse ol olie pfeffer pilze reis rijst saft sahne salz sauce saus schinken
        schokolade senf sosse suiker tomaten wein wijn wurst zucker zwiebeln
        """)

    /// Tätigkeiten, die eine Zutat nennen („saler et poivrer“, „salpimienta“).
    private static let verbs: [String: [String]] = [
        "saler": ["sel"],
        "salez": ["sel"],
        "poivrer": ["poivre"],
        "poivrez": ["poivre"],
        "salpimienta": ["sal", "pimienta"],
        "salpimentar": ["sal", "pimienta"],
        "salpimentad": ["sal", "pimienta"],
        "salare": ["sale"],
        "salate": ["sale"],
        "pepare": ["pepe"],
        "pepate": ["pepe"],
        "posol": ["sol"],
        "posolic": ["sol"],
        "popieprz": ["pieprz"],
        "popieprzyc": ["pieprz"]
    ]

    /// Kleine Wörter ohne Akzente.
    static func words(_ text: String) -> [String] {
        text.lowercased()
            .replacingOccurrences(of: "ß", with: "ss")
            .replacingOccurrences(of: "ł", with: "l")
            .replacingOccurrences(of: "œ", with: "oe")
            .folding(options: .diacriticInsensitive, locale: Locale(identifier: "en"))
            .components(separatedBy: CharacterSet.letters.inverted)
            .filter { !$0.isEmpty }
    }
}

/// Mengen im Schritt-Text („in 10 g Butter“) gelten für die Portionen des Rezepts, nicht für die gerade gewählten.
enum StepAmounts {
    private static let pattern = try? NSRegularExpression(
        pattern: "(?:\\d+(?:[.,/]\\d+)?|[½¼¾⅓⅔])\\s?(?:kg|g|mg|ml|cl|dl|l|EL|TL|Prisen?|cups?|tbsp|tsp|oz|lb|c\\.|łyżk\\p{L}*|cucchiai\\p{L}*|eetlepels?|theelepels?|cucharad\\p{L}*|colher\\p{L}*|cuill\\p{L}*)(?![\\p{L}])",
        options: []
    )

    static func contains(_ text: String) -> Bool {
        guard let pattern else { return false }
        return pattern.firstMatch(in: text, options: [], range: NSRange(text.startIndex..<text.endIndex, in: text)) != nil
    }
}
