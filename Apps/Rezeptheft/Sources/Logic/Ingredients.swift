import Foundation

/// Einheit einer Zutatenmenge. Umrechnung nur innerhalb derselben Art (Gewicht, Volumen, Stück).
/// Faktoren: SI und US-Küchenmaße (NIST Handbook 44, Anhang C); Löffel metrisch (TL 5 ml, EL 15 ml).
enum MeasureUnit: String, Codable, CaseIterable, Sendable {
    case g, kg, mg, ml, l, cl, dl, tsp, tbsp, cup, oz, lb, floz
    case pinch, clove, can, bunch, pack, slice, piece, handful, jar

    enum Kind: Sendable { case mass, volume, count }

    var kind: Kind {
        switch self {
        case .g, .kg, .mg, .oz, .lb: return .mass
        case .ml, .l, .cl, .dl, .tsp, .tbsp, .cup, .floz: return .volume
        default: return .count
        }
    }

    /// Faktor zur Grundeinheit (g bzw. ml). Stück-Einheiten: nil (nur gleiche Einheit wird addiert).
    var toBase: Double? {
        switch self {
        case .g: return 1
        case .kg: return 1000
        case .mg: return 0.001
        case .oz: return 28.349523125
        case .lb: return 453.59237
        case .ml: return 1
        case .l: return 1000
        case .cl: return 10
        case .dl: return 100
        case .tsp: return 5
        case .tbsp: return 15
        case .cup: return 236.5882365
        case .floz: return 29.5735295625
        default: return nil
        }
    }

    /// Kurzform für die Anzeige (übersetzt).
    var label: String { T("unit.\(rawValue)") }

    /// Kurzform passend zur Menge: Mehrzahl ab mehr als 1, wo eine Mehrzahlform hinterlegt ist (Stück-Einheiten, Tasse) („2 Tassen“, „3 gousses“).
    func label(for quantity: Double?) -> String {
        guard let q = quantity, q > 1 else { return label }
        let key = "unit.\(rawValue).pl"
        let plural = T(key)
        return plural == key ? label : plural
    }

    /// Einheiten aus mehreren Wörtern (längste zuerst), z. B. „c. à s.“, „colher de sopa“, „fl oz“.
    static let phrases: [(String, MeasureUnit)] = phraseList.sorted { $0.0.count > $1.0.count }

    private static let phraseList: [(String, MeasureUnit)] = [
        ("colheres de sopa", .tbsp), ("colheres de chá", .tsp), ("colher de sopa", .tbsp), ("colher de chá", .tsp),
        ("colheres (sopa)", .tbsp), ("colheres (chá)", .tsp), ("colher (sopa)", .tbsp), ("colher (chá)", .tsp),
        ("xícaras de chá", .cup), ("xícara de chá", .cup), ("xícaras (chá)", .cup), ("xícara (chá)", .cup),
        ("cuillères à soupe", .tbsp), ("cuillères à café", .tsp), ("cuillère à soupe", .tbsp), ("cuillère à café", .tsp),
        ("cuillerées à soupe", .tbsp), ("cuillerées à café", .tsp), ("cuillerée à soupe", .tbsp), ("cuillerée à café", .tsp),
        ("cuil. à soupe", .tbsp), ("cuil. à café", .tsp), ("cuil à soupe", .tbsp), ("cuil à café", .tsp),
        ("c. à soupe", .tbsp), ("c. à café", .tsp), ("c à soupe", .tbsp), ("c à café", .tsp),
        ("c. à s.", .tbsp), ("c. à c.", .tsp), ("c.à.s.", .tbsp), ("c.à.c.", .tsp), ("c.à.s", .tbsp), ("c.à.c", .tsp),
        ("c à s", .tbsp), ("c à c", .tsp),
        ("cucharadas soperas", .tbsp), ("cucharada sopera", .tbsp), ("cucharaditas de té", .tsp), ("cucharadita de té", .tsp),
        ("cucchiai da tavola", .tbsp), ("cucchiaio da tavola", .tbsp), ("cucchiaini da tè", .tsp), ("cucchiaino da tè", .tsp),
        ("c. sopa", .tbsp), ("c. chá", .tsp), ("c.s.", .tbsp), ("c.c.", .tsp),
        ("fl. oz", .floz), ("fl oz", .floz), ("fluid ounces", .floz), ("fluid ounce", .floz)
    ]

    /// Maße, die es als eigene Einheit nicht gibt, mit Umrechnung („10 dag“ → 100 g, „1 Pfund“ → 500 g).
    static let converted: [String: (unit: MeasureUnit, factor: Double)] = [
        "dag": (.g, 10), "deka": (.g, 10), "dkg": (.g, 10), "pfund": (.g, 500)
    ]

    /// Wörter, die als Einheit erkannt werden (klein geschrieben, ohne Punkt). Mehrsprachig, häufigste Formen.
    static let words: [String: MeasureUnit] = {
        var map: [String: MeasureUnit] = [:]
        func add(_ unit: MeasureUnit, _ list: [String]) { for w in list { map[w] = unit } }
        add(.g, ["g", "gr", "gramm", "gram", "grams", "gramme", "grammes", "gramos", "grammi", "grammen", "gramy", "gramów", "gramas", "grama"])
        add(.kg, ["kg", "kilo", "kilogramm", "kilogram", "kilograms", "kilogramme", "kilos", "kilogramy", "kilogramów", "kilogramos", "kilogrammi", "quilo", "quilos"])
        add(.mg, ["mg"])
        add(.ml, ["ml", "milliliter", "millilitre", "millilitres", "milliliters", "mililitros", "millilitri", "mililitro", "mililitry", "mililitrów", "millilitro"])
        add(.l, ["l", "liter", "litre", "litres", "liters", "litro", "litros", "litri", "litr", "litry", "litrów"])
        add(.cl, ["cl"])
        add(.dl, ["dl"])
        add(.tsp, ["tl", "teelöffel", "tsp", "teaspoon", "teaspoons", "cc", "càc", "cdta", "cucchiaino", "cucchiaini", "theelepel", "tl.", "łyżeczka", "łyżeczki", "cdtas", "cucharadita", "cucharaditas", "theelepels", "theel", "theel.", "łyżeczek", "teel"])
        add(.tbsp, ["el", "esslöffel", "tbsp", "tbs", "tablespoon", "tablespoons", "cs", "càs", "cda", "cucchiaio", "cucchiai", "eetlepel", "eetlepels", "łyżka", "łyżki", "colher", "colheres", "cdas", "cucharada", "cucharadas", "łyżek", "eetl", "eetl."])
        add(.cup, ["cup", "cups", "tasse", "tassen", "taza", "tazas", "tazza", "kopje", "szklanka", "szklanki", "chávena", "tasses", "tazze", "kopjes", "szklanek", "chávenas", "xícara", "xícaras"])
        add(.oz, ["oz", "ounce", "ounces"])
        add(.lb, ["lb", "lbs", "pound", "pounds"])
        add(.floz, ["fl oz", "floz"])
        add(.pinch, ["prise", "prisen", "pinch", "pinches", "pincée", "pizca", "pizzico", "snufje", "szczypta", "pincées", "pizcas", "pizzichi", "snufjes", "szczypty", "szczypt", "pitada", "pitadas", "msp"])
        add(.clove, ["zehe", "zehen", "clove", "cloves", "gousse", "gousses", "diente", "dientes", "spicchio", "spicchi", "teen", "teentjes", "ząbek", "ząbki", "dente", "dentes", "teentje", "tenen", "ząbków"])
        add(.can, ["dose", "dosen", "can", "cans", "tin", "tins", "boîte", "lata", "latas", "scatola", "blik", "puszka", "boîtes", "scatole", "blikken", "blikje", "blikjes", "puszki", "puszek", "bote", "botes"])
        add(.bunch, ["bund", "bunch", "bunches", "botte", "manojo", "mazzo", "bos", "pęczek", "bottes", "bouquet", "manojos", "mazzi", "mazzetto", "bosje", "bosjes", "pęczki", "pęczków", "maço", "maços"])
        add(.pack, ["packung", "packungen", "päckchen", "pck", "pkg", "pack", "packet", "packets", "package", "sachet", "paquete", "sobre", "bustina", "pakje", "zakje", "opakowanie", "paczka", "pacote", "pck.", "päckli", "packerl", "packages", "sachets", "paquet", "paquets", "paquetes", "sobres", "bustine", "confezione", "confezioni", "pakjes", "zakjes", "opakowania", "opakowań", "paczki", "paczek", "pacotes", "beutel", "tüte", "tüten"])
        add(.slice, ["scheibe", "scheiben", "slice", "slices", "tranche", "tranches", "rebanada", "fetta", "fette", "plak", "plakken", "plaster", "plastry", "fatia", "fatias", "rebanadas", "rodaja", "rodajas", "loncha", "lonchas", "plakje", "plakjes", "plastrów", "kromka", "kromki", "kromek"])
        add(.piece, ["stück", "stk", "stck", "piece", "pieces", "pc", "pcs", "pièce", "pièces", "pieza", "piezas", "pezzo", "pezzi", "stuk", "stuks", "sztuka", "sztuki", "peça", "stücke", "sztuk", "szt", "peças"])
        add(.handful, ["handvoll", "handful", "handfuls", "poignée", "puñado", "manciata", "handje", "garść", "poignées", "puñados", "manciate", "handjes", "garści", "punhado", "punhados"])
        add(.jar, ["glas", "jar", "jars", "bocal", "tarro", "barattolo", "pot", "słoik", "frasco", "gläser", "bocaux", "tarros", "barattoli", "vasetto", "vasetti", "pots", "potje", "potjes", "słoika", "słoiki", "słoików", "frascos"])
        return map
    }()
}

/// Eine zerlegte Zutatenzeile („400 g Tomaten aus der Dose“ → 400 · g · Tomaten aus der Dose).
struct IngredientLine: Equatable, Sendable {
    var quantity: Double?
    var unit: MeasureUnit?
    var name: String
    /// Ursprüngliche Zeile, unverändert (wird angezeigt, wenn nicht sicher gelesen).
    var raw: String
    /// false = nicht sicher gelesen (vage Menge, nichts erkannt) → in der Prüfansicht markiert.
    var confident: Bool

    /// Menge für eine andere Portionenzahl.
    func scaled(by factor: Double) -> IngredientLine {
        var copy = self
        if let q = quantity { copy.quantity = q * factor }
        return copy
    }

    /// Schlüssel zum Zusammenzählen gleicher Zutaten (klein, ohne Klammern, Einzahl).
    var key: String { IngredientParser.key(for: name) }
}

enum IngredientParser {
    /// Wörter, die eine Menge vage machen („etwas Feta nach Geschmack“). Nur als ganze Wörter.
    static let vagueWords = [
        "etwas", "nach geschmack", "nach belieben", "nach bedarf", "optional", "evtl", "eventuell", "einige", "ein paar",
        "ein wenig", "ein bisschen", "wenig",
        "to taste", "some", "a few", "a little", "as needed", "à volonté", "un peu", "quelques", "selon", "au goût",
        "al gusto", "un poco", "algunas", "algunos", "un po'", "un po’", "q.b.", "q.b", "qb",
        "naar smaak", "een beetje", "beetje", "enkele", "do smaku", "trochę", "kilka", "a gosto", "um pouco"
    ]

    private static let vagueRegex: NSRegularExpression? = {
        let words = vagueWords.sorted { $0.count > $1.count }.map { NSRegularExpression.escapedPattern(for: $0) }
        let pattern = "(?<![\\p{L}])(?:" + words.joined(separator: "|") + ")(?![\\p{L}])\\.?"
        return try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive])
    }()

    /// Beginnt die Zeile mit einem vagen Wort („ein paar Zweige Thymian“)? Dann ist „ein“ keine Eins.
    static func startsVague(_ text: String) -> Bool {
        guard let regex = vagueRegex else { return false }
        let whole = NSRange(text.startIndex..., in: text)
        return regex.firstMatch(in: text, options: [.anchored], range: whole) != nil
    }

    static func isVague(_ text: String) -> Bool {
        guard let regex = vagueRegex else { return false }
        return regex.firstMatch(in: text, options: [], range: NSRange(text.startIndex..., in: text)) != nil
    }

    static func removingVague(_ text: String) -> String {
        guard let regex = vagueRegex else { return text }
        let whole = NSRange(text.startIndex..., in: text)
        return regex.stringByReplacingMatches(in: text, options: [], range: whole, withTemplate: " ")
    }

    static let unicodeFractions: [Character: Double] = [
        "½": 0.5, "⅓": 1.0 / 3, "⅔": 2.0 / 3, "¼": 0.25, "¾": 0.75, "⅕": 0.2, "⅛": 0.125, "⅜": 0.375, "⅝": 0.625, "⅞": 0.875, "⅙": 1.0 / 6
    ]

    /// Zahlwörter am Zeilenanfang („eine Zwiebel“, „one onion“).
    static let numberWords: [String: Double] = [
        "ein": 1, "eine": 1, "einen": 1, "einem": 1, "zwei": 2, "drei": 3, "vier": 4, "fünf": 5, "halbe": 0.5, "halber": 0.5,
        "a": 1, "an": 1, "one": 1, "two": 2, "three": 3, "four": 4, "half": 0.5,
        "un": 1, "une": 1, "deux": 2, "trois": 3, "uno": 1, "una": 1, "dos": 2, "tres": 3, "due": 2, "tre": 3,
        "demi": 0.5, "demie": 0.5, "media": 0.5, "medio": 0.5, "mezza": 0.5, "mezzo": 0.5, "meia": 0.5, "meio": 0.5,
        "halve": 0.5, "pół": 0.5, "anderthalb": 1.5, "eineinhalb": 1.5,
        "een": 1, "twee": 2, "drie": 3, "jeden": 1, "jedna": 1, "dwa": 2, "dwie": 2, "trzy": 3, "um": 1, "uma": 1, "duas": 2
    ]

    /// „halb“ als zweites Wort: „eine halbe Zwiebel“, „une demi-pomme“, „half an onion“.
    private static let halfWords: Set<String> = [
        "halbe", "halber", "halben", "halbes", "half", "demi", "demie", "media", "medio", "mezza", "mezzo", "meia", "meio", "halve", "pół"
    ]

    /// Zerlegt eine Zeile. Was nicht erkannt wird, bleibt als Name stehen (nichts geht verloren).
    static func parse(_ input: String) -> IngredientLine {
        let raw = cleanLine(input)
        let vagueStart = startsVague(raw)
        var rest = Substring(raw)
        var quantity: Double?
        var unit: MeasureUnit?

        if !vagueStart {
            quantity = readQuantity(&rest)
            if let count = quantity, let times = afterTimes(rest) {
                // „2 x 400 g Tomaten“ → 800 g
                var second = times
                if let each = readQuantity(&second) {
                    quantity = count * each
                    rest = second
                }
            }
            if quantity == nil { quantity = readNumberWords(&rest) }
        }
        // Einheit direkt nach der Zahl („400g“, „400 g“, „2 EL“, „1 fl oz“)
        if quantity != nil {
            let found = readUnit(&rest)
            unit = found?.unit
            if let factor = found?.factor, let q = quantity { quantity = q * factor }
            if let u = unit {
                // „2 Dosen à 400 g Tomaten“ → 800 g
                if u.kind == .count, let q = quantity, let each = readEach(&rest) {
                    quantity = q * each.quantity
                    unit = each.unit
                }
                rest = dropConnector(rest)
            }
        }

        var name = rest.trimmingCharacters(in: .whitespaces)
        name = name.trimmingCharacters(in: CharacterSet(charactersIn: ",;:-–—•*· "))
        if name.isEmpty { name = raw }

        // Sicher: feste Menge erkannt; oder kurze Zutat ohne Menge („Salz“, „Öl zum Braten“).
        let shortPlain = quantity == nil && !isVague(raw) && name.count <= 45 && name.split(separator: " ").count <= 5
        let confident = quantity != nil || shortPlain
        return IngredientLine(quantity: quantity, unit: unit, name: name, raw: raw, confident: confident)
    }

    /// Nach „x“ bzw. „×“ zwischen zwei Zahlen („2 x 400 g“, „2x400g“); sonst nil.
    private static func afterTimes(_ s: Substring) -> Substring? {
        let t = s.drop(while: { $0 == " " })
        guard let sign = t.first, "xX×".contains(sign) else { return nil }
        let after = t.dropFirst().drop(while: { $0 == " " })
        guard let digit = after.first, digit.isNumber else { return nil }
        return after
    }

    /// Zahlwort am Anfang („eine Zwiebel“, „eine halbe Zwiebel“, „half an onion“).
    private static func readNumberWords(_ s: inout Substring) -> Double? {
        let (word, after) = firstWord(s)
        guard let first = word?.lowercased(), let value = numberWords[first] else { return nil }
        let (second, afterSecond) = firstWord(after)
        guard let next = second?.lowercased() else { s = after; return value }
        if value == 1, halfWords.contains(next) {
            s = afterSecond
            return 0.5
        }
        s = first == "half" && (next == "a" || next == "an") ? afterSecond : after
        return value
    }

    /// Einheit am Anfang des Rests; bei Maßen wie „dag“ mit Umrechnung.
    private static func readUnit(_ s: inout Substring) -> (unit: MeasureUnit, factor: Double)? {
        let trimmed = s.drop(while: { $0 == " " })
        let lower = trimmed.lowercased()
        if let match = MeasureUnit.phrases.first(where: { lower.hasPrefix($0.0 + " ") || lower == $0.0 }) {
            s = trimmed.dropFirst(match.0.count)
            return (match.1, 1)
        }
        let (word, after) = firstWord(trimmed)
        guard let w = word else { return nil }
        let token = w.lowercased().trimmingCharacters(in: CharacterSet(charactersIn: ".,"))
        if let u = MeasureUnit.words[token] {
            s = after
            return (u, 1)
        }
        if let special = MeasureUnit.converted[token] {
            s = after
            return (special.unit, special.factor)
        }
        return nil
    }

    /// „à 400 g“ / „je 400 g“ nach einem Gebinde.
    private static func readEach(_ s: inout Substring) -> (quantity: Double, unit: MeasureUnit)? {
        let (word, after) = firstWord(s)
        guard let w = word?.lowercased(), ["à", "a", "á", "je", "da", "de", "van", "po"].contains(w) else { return nil }
        var rest = after
        guard let q = readQuantity(&rest), let found = readUnit(&rest), found.unit.kind != .count else { return nil }
        s = rest
        return (q * found.factor, found.unit)
    }

    /// Bindewörter nach der Einheit („1 cup of flour“, „2 c. à s. d’huile“, „1 colher de sal“).
    private static let connectors = [
        "of the ", "of ", "de la ", "de l'", "de l’", "du ", "des ", "de ", "d'", "d’", "di ", "del ", "della ", "dell'", "dell’",
        "van ", "do ", "da ", "von ", "vom "
    ]

    private static func dropConnector(_ s: Substring) -> Substring {
        let t = s.drop(while: { $0 == " " })
        let lower = t.lowercased()
        for word in connectors where lower.hasPrefix(word) {
            let after = t.dropFirst(word.count)
            if after.contains(where: { $0.isLetter }) { return after }
        }
        return t
    }

    /// Entfernt Aufzählungszeichen und doppelte Leerzeichen.
    static func cleanLine(_ s: String) -> String {
        var t = s.replacingOccurrences(of: "\u{00A0}", with: " ").trimmingCharacters(in: .whitespacesAndNewlines)
        while let first = t.first, "-–—•*·▢□☐◦‣⁃✔✓".contains(first)
                || (first.unicodeScalars.first?.properties.isEmojiPresentation ?? false) {
            t = String(t.dropFirst()).trimmingCharacters(in: .whitespaces)
        }
        while t.contains("  ") { t = t.replacingOccurrences(of: "  ", with: " ") }
        return t
    }

    /// Liest „1“, „1,5“, „1.5“, „½“, „1 ½“, „1½“, „1/2“, „1 1/2“, „1-2“ (Spanne: oberer Wert) am Anfang.
    static func readQuantity(_ s: inout Substring) -> Double? {
        var total: Double?
        var idx = s.startIndex

        func skipSpaces() { while idx < s.endIndex, s[idx] == " " { idx = s.index(after: idx) } }

        func readNumber() -> Double? {
            let start = idx
            var sawDigit = false
            while idx < s.endIndex, s[idx].isASCII, s[idx].isNumber || s[idx] == "," || s[idx] == "." {
                if s[idx].isNumber { sawDigit = true }
                // Trenner nur, wenn danach eine Ziffer kommt („2, gehackt“ bleibt 2)
                if s[idx] == "," || s[idx] == "." {
                    let next = s.index(after: idx)
                    guard next < s.endIndex, s[next].isASCII, s[next].isNumber else { break }
                }
                idx = s.index(after: idx)
            }
            guard sawDigit else { idx = start; return nil }
            let written = String(s[start..<idx])
            if let grouped = thousands(written, before: s[idx...]) { return grouped }
            let text = written.replacingOccurrences(of: ",", with: ".")
            // Bruch „1/2“
            if idx < s.endIndex, s[idx] == "/" {
                let slash = idx
                idx = s.index(after: idx)
                let denStart = idx
                while idx < s.endIndex, s[idx].isASCII, s[idx].isNumber { idx = s.index(after: idx) }
                if let num = Double(text), let den = Double(s[denStart..<idx]), den > 0 { return num / den }
                idx = slash
            }
            return Double(text)
        }

        func readFraction() -> Double? {
            guard idx < s.endIndex, let f = unicodeFractions[s[idx]] else { return nil }
            idx = s.index(after: idx)
            return f
        }

        skipSpaces()
        if let n = readNumber() {
            total = n
            let afterWhole = idx
            skipSpaces()
            if let grouped = spacedThousands(n, s[idx...]) {
                // „1 500 g“ (Frankreich, Polen)
                total = grouped
                idx = s.index(idx, offsetBy: 3)
            } else if let f = readFraction() {
                total = n + f
            } else if n == n.rounded(), let frac = readNumber(), frac < 1 {
                total = n + frac // „1 1/2“
            } else {
                idx = afterWhole
            }
        } else if let f = readFraction() {
            total = f
        }
        guard var value = total else { return nil }

        // Spanne „1-2“ / „1 – 2“ / „1 bis 2“ / „1 to 2“: oberen Wert nehmen (lieber genug einkaufen).
        let save = idx
        skipSpaces()
        var isRange = false
        if idx < s.endIndex, "-–—".contains(s[idx]) {
            idx = s.index(after: idx); isRange = true
        } else {
            for word in ["bis ", "to ", "à ", "a ", "tot ", "do "] where s[idx...].lowercased().hasPrefix(word) {
                idx = s.index(idx, offsetBy: word.count); isRange = true; break
            }
        }
        if isRange {
            skipSpaces()
            if let upper = readNumber() ?? readFraction(), upper >= value { value = upper } else { idx = save }
        } else {
            idx = save
        }
        s = s[idx...]
        return value
    }

    /// „1.500 g“ / „1,500 ml“ sind 1500, „1.500 kg“ und „0.125 l“ bleiben Kommazahlen. Nur bei genau drei Ziffern nach dem Trenner
    /// und bei Einheiten, bei denen Tausender üblich sind (g, ml, mg, ohne Einheit).
    static func thousands(_ written: String, before rest: Substring) -> Double? {
        let parts = written.split(whereSeparator: { $0 == "." || $0 == "," }).map(String.init)
        guard parts.count == 2, parts[1].count == 3, (1...3).contains(parts[0].count), !parts[0].hasPrefix("0"),
              let value = Double(parts[0] + parts[1]) else { return nil }
        var after = rest
        guard let found = readUnit(&after) else { return value }
        return [.g, .ml, .mg].contains(found.unit) && found.factor == 1 ? value : nil
    }

    private static func spacedThousands(_ whole: Double, _ rest: Substring) -> Double? {
        guard whole >= 1, whole < 100, whole == whole.rounded() else { return nil }
        let digits = rest.prefix(while: { $0.isASCII && $0.isNumber })
        guard digits.count == 3, let tail = Double(digits) else { return nil }
        var after = rest.dropFirst(3)
        guard let found = readUnit(&after), [.g, .ml].contains(found.unit) else { return nil }
        // „2 400 g cans tomatoes“ sind zwei Dosen, keine 2400 g.
        if let next = firstWord(after).0?.lowercased(), MeasureUnit.words[next]?.kind == .count { return nil }
        return whole * 1000 + tail
    }

    static func firstWord(_ s: Substring) -> (String?, Substring) {
        let t = s.drop(while: { $0 == " " })
        guard !t.isEmpty else { return (nil, t) }
        let end = t.firstIndex(where: { $0 == " " }) ?? t.endIndex
        return (String(t[t.startIndex..<end]), t[end...])
    }

    /// Schlüssel zum Zusammenzählen: klein, ohne Klammern und Zusätze nach Komma, einfache Einzahl.
    static func key(for name: String) -> String {
        // Vage Zusätze gehören nicht zum Namen („etwas Feta nach Geschmack“ → „feta“).
        var t = removingVague(name.lowercased())
        if let r = t.range(of: "(") { t = String(t[..<r.lowerBound]) }
        if let r = t.range(of: ",") { t = String(t[..<r.lowerBound]) }
        t = t.trimmingCharacters(in: .whitespaces)
        if t.isEmpty { t = name.lowercased() }
        let words = t.split(separator: " ").map(String.init)
        guard !words.isEmpty else { return t }
        var single = words.map(singular)
        // „ser feta“, „200 g sera feta“ und „queijo feta“ sind derselbe Käse wie „Feta“.
        if single.count > 1, cheeseWords.contains(single[0]), cheeseNames.contains(single[1]) { single.removeFirst() }
        return single.joined(separator: " ")
    }

    /// Das Wort „Käse“ vor einem Käse, der schon einen Namen hat, sagt nichts dazu.
    private static let cheeseWords: Set<String> = ["käse", "kaas", "fromage", "queso", "queijo", "formaggio", "ser"]
    private static let cheeseNames: Set<String> = ["feta", "mozzarella", "gouda", "parmesan", "parmezan", "parmesano", "parmesão", "ricotta", "halloumi", "cheddar",
                                                   "mascarpone", "gorgonzola", "brie", "camembert", "emmental", "pecorino"]

    static let irregular: [String: String] = [
        "eier": "ei", "eggs": "egg", "tomatoes": "tomato", "potatoes": "potato", "leaves": "leaf", "œufs": "œuf",
        "knives": "knife", "cherries": "cherry", "berries": "berry", "chilies": "chili", "chillies": "chili",
        // Deutsch: Mehrzahl mit Umlaut
        "äpfel": "apfel", "nüsse": "nuss", "walnüsse": "walnuss", "haselnüsse": "haselnuss", "erdnüsse": "erdnuss",
        "zehen": "zehe", "knollen": "knolle", "stängel": "stängel",
        // Italienisch
        "limoni": "limone", "pomodori": "pomodoro", "cipolle": "cipolla", "carote": "carota", "patate": "patata",
        "zucchine": "zucchina", "uova": "uovo", "peperoni": "peperone", "melanzane": "melanzana", "mele": "mela",
        "funghi": "fungo", "arance": "arancia", "scalogni": "scalogno", "finocchi": "finocchio", "porri": "porro",
        // Polnisch
        "cytryny": "cytryna", "cytryn": "cytryna", "jajka": "jajko", "jajek": "jajko", "cebule": "cebula", "cebul": "cebula",
        "pomidory": "pomidor", "pomidorów": "pomidor", "ziemniaki": "ziemniak", "ziemniaków": "ziemniak",
        "marchewki": "marchewka", "marchewek": "marchewka", "jabłka": "jabłko", "jabłek": "jabłko", "papryki": "papryka",
        "papryk": "papryka", "ogórki": "ogórek", "ogórków": "ogórek", "cukinie": "cukinia", "cukinii": "cukinia",
        "pieczarki": "pieczarka", "pieczarek": "pieczarka", "limonki": "limonka", "limonek": "limonka", "banany": "banan",
        "bananów": "banan", "pomarańcze": "pomarańcza", "czosnku": "czosnek",
        "sera": "ser", "oliwy": "oliwa", "soli": "sól", "masła": "masło", "mąki": "mąka", "cukru": "cukier", "ryżu": "ryż",
        "mleka": "mleko", "śmietany": "śmietana", "bulionu": "bulion", "parmezanu": "parmezan", "fety": "feta", "pieprzu": "pieprz",
        // Spanisch, Portugiesisch, Französisch, Niederländisch
        "limones": "limón", "pimientos": "pimiento", "limões": "limão", "feijões": "feijão", "choux": "chou",
        "poireaux": "poireau", "uien": "ui", "eieren": "ei", "citroenen": "citroen", "citroen": "citroen", "limoenen": "limoen", "limoen": "limoen", "aardappelen": "aardappel",
        "tomaat": "tomate", "wortelen": "wortel", "bananen": "banane", "banaan": "banane"
    ]

    /// Knoblauch in einem Wort („3 Knoblauchzehen“, „garlic cloves“): zählt mit „3 Zehen Knoblauch“ zusammen.
    static let garlicCloves: [String: String] = [
        "knoblauchzehe": "Knoblauch", "garlic clove": "garlic", "knoflookteentje": "knoflook", "knoflooktee": "knoflook",
        "knoflooktene": "knoflook"
    ]

    /// Sehr einfache Einzahl für DE/EN/FR/ES/IT/NL (genug für „Zitronen“/„Zitrone“, „onions“/„onion“).
    static func singular(_ w: String) -> String {
        if let s = irregular[w] { return s }
        guard w.count > 3 else { return w }
        if w.hasSuffix("ss") { return w }
        if w.hasSuffix("ies") { return String(w.dropLast(3)) + "y" }
        if w.hasSuffix("en"), w.count > 4 { return String(w.dropLast(1)) } // Zitronen → zitrone, Tomaten → tomate
        if w.hasSuffix("ln") || w.hasSuffix("rn") { return String(w.dropLast(1)) } // Zwiebeln, Möhrn
        if w.hasSuffix("es"), w.count > 4, !w.hasSuffix("ses") { return String(w.dropLast(1)) } // cebolles → cebolle (grob)
        if w.hasSuffix("s") { return String(w.dropLast(1)) } // onions → onion, carottes → carotte
        if w.hasSuffix("i"), w.count > 4 { return w } // italienische Mehrzahl bleibt (selten addiert)
        return w
    }
}

/// Eine Zeile der Einkaufsliste nach dem Zusammenzählen.
struct ShoppingLine: Identifiable, Equatable, Sendable {
    /// Schlüssel (Zutat + Einheitenart), stabil für Abhaken.
    var id: String
    var name: String
    var quantity: Double?
    var unit: MeasureUnit?
    /// Titel der Rezepte, aus denen die Zeile kommt.
    var recipes: [String]
    /// Teile, die nicht addiert werden konnten (andere Einheit, vage) → „prüfen“.
    var unmerged: [String]
    var aisle: Aisle
    /// Teilmengen je Rezept in der Einheit der Zeile („3 Zitronen“ → 2 · Pasta, 1 · Ofenfeta); Menge nil = ohne feste Menge.
    var parts: [ShoppingPart] = []
}

/// Anteil eines Rezepts an einer zusammengezählten Zeile der Einkaufsliste.
struct ShoppingPart: Equatable, Sendable {
    var recipe: String
    var quantity: Double?
}

enum ShoppingMerger {
    /// Eine Zutat mit ihrer Herkunft.
    struct Item: Sendable {
        var line: IngredientLine
        var recipe: String
    }

    /// Zählt gleiche Zutaten zusammen. Gleiche Einheit → Summe in dieser Einheit; andere Einheit derselben Art →
    /// Summe in der Grundeinheit (g/ml), groß genug als kg/l; Stück-Einheiten nur bei gleicher Einheit.
    /// Was nicht addierbar ist, bleibt als Unterzeile „prüfen“ (nichts geht verloren).
    static func merge(_ items: [Item]) -> [ShoppingLine] {
        var groups: [String: [Item]] = [:]
        var order: [String] = []
        for item in items {
            var item = item
            item.line = normalized(item.line)
            let k = item.line.key
            if groups[k] == nil { order.append(k) }
            groups[k, default: []].append(item)
        }
        var result: [ShoppingLine] = []
        for k in order {
            guard let group = groups[k] else { continue }
            result.append(contentsOf: mergeGroup(key: k, group))
        }
        return result
    }

    /// „3 Knoblauchzehen“ → 3 Zehen Knoblauch, damit gleiche Zutaten zusammenfinden.
    static func normalized(_ line: IngredientLine) -> IngredientLine {
        guard line.unit == nil, line.quantity != nil, let name = IngredientParser.garlicCloves[line.key] else { return line }
        var out = line
        out.unit = .clove
        out.name = name
        return out
    }

    private static func mergeGroup(key: String, _ group: [Item]) -> [ShoppingLine] {
        // Nach Einheitenart trennen: Masse, Volumen, je Stück-Einheit, ohne Einheit (Anzahl), ohne Menge.
        var buckets: [String: [Item]] = [:]
        var bucketOrder: [String] = []
        for item in group {
            let b: String
            if item.line.quantity == nil {
                b = "none"
            } else if let u = item.line.unit {
                switch u.kind {
                case .mass: b = "mass"
                case .volume: b = "volume"
                case .count: b = "count-\(u.rawValue)"
                }
            } else {
                b = "count"
            }
            if buckets[b] == nil { bucketOrder.append(b) }
            buckets[b, default: []].append(item)
        }
        // Mengen-Eimer zuerst; „ohne Menge“ hängt sich als „prüfen“ an den ersten Mengen-Eimer, sonst eigene Zeile.
        let quantityBuckets = bucketOrder.filter { $0 != "none" }
        let noneItems = buckets["none"] ?? []
        var lines: [ShoppingLine] = []
        for b in quantityBuckets {
            guard let items = buckets[b] else { continue }
            lines.append(sum(key: key, bucket: b, items))
        }
        if !noneItems.isEmpty {
            if lines.isEmpty {
                let first = noneItems[0].line
                lines.append(ShoppingLine(
                    id: "\(key)|none", name: displayName(noneItems.map(\.line), total: nil), quantity: nil, unit: nil,
                    recipes: unique(noneItems.map(\.recipe)),
                    unmerged: noneItems.filter { !$0.line.confident }.map(\.line.raw),
                    aisle: Aisle.classify(first),
                    parts: unique(noneItems.map(\.recipe)).map { ShoppingPart(recipe: $0, quantity: nil) }))
            } else {
                lines[0].unmerged += noneItems.map(\.line.raw)
                lines[0].recipes = unique(lines[0].recipes + noneItems.map(\.recipe))
                for recipe in unique(noneItems.map(\.recipe)) where !lines[0].parts.contains(where: { $0.recipe == recipe }) {
                    lines[0].parts.append(ShoppingPart(recipe: recipe, quantity: nil))
                }
            }
        }
        // Mehrere Mengen-Eimer derselben Zutat (z. B. „2 EL Mehl“ und „200 g Mehl“): Hinweis „prüfen“ an jede Zeile.
        if lines.count > 1 {
            for i in lines.indices {
                let others = lines.enumerated().filter { $0.offset != i }.map { formatted($0.element) }
                lines[i].unmerged += others.map { T("shop.alsoAs", $0) }
            }
        }
        return lines
    }

    private static func sum(key: String, bucket: String, _ items: [Item]) -> ShoppingLine {
        let units = Set(items.compactMap(\.line.unit))
        var quantity: Double
        var unit: MeasureUnit?
        if units.count <= 1 {
            unit = units.first
            quantity = items.reduce(0) { $0 + ($1.line.quantity ?? 0) }
        } else {
            // Verschiedene Einheiten derselben Art → Grundeinheit.
            let base = items.reduce(0.0) { $0 + ($1.line.quantity ?? 0) * ($1.line.unit?.toBase ?? 1) }
            let kind = items.first?.line.unit?.kind ?? .mass
            let best = bestUnit(base: base, kind: kind)
            quantity = best.0
            unit = best.1
        }
        if let u = unit, u == .g || u == .ml, quantity >= 1000 {
            quantity /= 1000
            unit = u == .g ? .kg : .l
        }
        let lines = items.map(\.line)
        return ShoppingLine(
            id: "\(key)|\(bucket)", name: displayName(lines, total: quantity), quantity: quantity, unit: unit,
            recipes: unique(items.map(\.recipe)),
            unmerged: lines.filter { !$0.confident }.map(\.raw),
            aisle: Aisle.classify(lines[0]),
            parts: parts(items, unit: unit))
    }

    /// Teilmengen je Rezept, umgerechnet in die Einheit der Summe (gleiches Rezept zweimal geplant → zusammengezählt).
    static func parts(_ items: [Item], unit: MeasureUnit?) -> [ShoppingPart] {
        var result: [ShoppingPart] = []
        for item in items {
            let amount = item.line.quantity.map { convert($0, from: item.line.unit, to: unit) }
            if let i = result.firstIndex(where: { $0.recipe == item.recipe }) {
                if let amount { result[i].quantity = (result[i].quantity ?? 0) + amount }
            } else {
                result.append(ShoppingPart(recipe: item.recipe, quantity: amount))
            }
        }
        return result
    }

    /// Menge von einer Einheit in eine andere derselben Art (g → kg, EL → ml); sonst unverändert.
    static func convert(_ value: Double, from: MeasureUnit?, to: MeasureUnit?) -> Double {
        guard from != to, let a = from?.toBase, let b = to?.toBase, b > 0 else { return value }
        return value * a / b
    }

    private static func bestUnit(base: Double, kind: MeasureUnit.Kind) -> (Double, MeasureUnit) {
        switch kind {
        case .mass: return base >= 1000 ? (base / 1000, .kg) : (base, .g)
        case .volume: return base >= 1000 ? (base / 1000, .l) : (base, .ml)
        case .count: return (base, .piece)
        }
    }

    /// Mehrzahl bevorzugen, wenn sie vorkommt und die Summe größer als 1 ist („3 Zitronen“).
    private static func displayName(_ lines: [IngredientLine], total: Double?) -> String {
        let names = lines.map { shoppingName($0.name) }
        if let t = total, t > 1 {
            return names.max { $0.count < $1.count } ?? names[0]
        }
        return names.min { $0.count < $1.count } ?? names[0]
    }

    /// Name für den Einkauf ohne Zubereitung nach dem Komma („Zwiebel, fein gewürfelt“ → „Zwiebel“). Zusätze mit Zahlen bleiben.
    static func shoppingName(_ name: String) -> String {
        guard let comma = name.firstIndex(of: ",") else { return name }
        let head = name[..<comma].trimmingCharacters(in: .whitespaces)
        let tail = name[comma...]
        return head.isEmpty || tail.contains(where: { $0.isNumber }) ? name : head
    }

    private static func unique(_ list: [String]) -> [String] {
        var seen = Set<String>()
        return list.filter { seen.insert($0).inserted }
    }

    static func formatted(_ line: ShoppingLine) -> String {
        guard let q = line.quantity else { return line.name }
        return [Quantity.format(q), line.unit?.label(for: q), line.name].compactMap { $0 }.joined(separator: " ")
    }
}

/// Mengen hübsch anzeigen: 0,5 → „½“, 1,5 → „1 ½“, 2,333 → „2 ⅓“, 750 → „750“, 1,25 kg → „1,25“.
enum Quantity {
    static func format(_ value: Double, locale: Locale = AppLanguage.locale) -> String {
        let whole = value.rounded(.down)
        let frac = value - whole
        let fractions: [(Double, String)] = [(0.25, "¼"), (1.0 / 3, "⅓"), (0.5, "½"), (2.0 / 3, "⅔"), (0.75, "¾")]
        if value < 20, frac > 0.01 {
            for (f, s) in fractions where abs(frac - f) < 0.02 {
                return whole == 0 ? s : "\(Int(whole)) \(s)"
            }
        }
        if abs(frac) < 0.01 || abs(frac - 1) < 0.01 { return "\(Int(value.rounded()))" }
        let digits = value >= 100 ? 0 : (value >= 10 ? 1 : 2)
        return value.formatted(.number.precision(.fractionLength(0...digits)).locale(locale))
    }
}

/// Umrechnung metrisch ↔ US für die Rezeptansicht.
enum UnitSystem: String, CaseIterable, Sendable {
    case metric, us

    /// Rechnet eine Zeile in das gewählte System um. Löffel und Stück bleiben, wie sie sind.
    static func convert(_ line: IngredientLine, to system: UnitSystem) -> IngredientLine {
        guard let q = line.quantity, let u = line.unit, let factor = u.toBase else { return line }
        var out = line
        switch (system, u) {
        case (.us, .g), (.us, .kg), (.us, .mg):
            let grams = q * factor
            if grams >= 453.59237 { out.quantity = grams / MeasureUnit.lb.toBase!; out.unit = .lb }
            else { out.quantity = grams / MeasureUnit.oz.toBase!; out.unit = .oz }
        case (.us, .ml), (.us, .l), (.us, .cl), (.us, .dl):
            let ml = q * factor
            if ml >= 59 { out.quantity = ml / MeasureUnit.cup.toBase!; out.unit = .cup }
            else { out.quantity = ml / MeasureUnit.tbsp.toBase!; out.unit = .tbsp }
        case (.metric, .oz), (.metric, .lb):
            let grams = q * factor
            out.quantity = grams >= 1000 ? grams / 1000 : grams.rounded()
            out.unit = grams >= 1000 ? .kg : .g
        case (.metric, .cup), (.metric, .floz):
            let ml = q * factor
            out.quantity = ml >= 1000 ? ml / 1000 : (ml / 5).rounded() * 5
            out.unit = ml >= 1000 ? .l : .ml
        default:
            break
        }
        return out
    }
}
