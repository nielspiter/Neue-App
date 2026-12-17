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
        ("cuillères à soupe", .tbsp), ("cuillères à café", .tsp), ("cuillère à soupe", .tbsp), ("cuillère à café", .tsp),
        ("c. à s.", .tbsp), ("c. à c.", .tsp), ("c. sopa", .tbsp), ("c. chá", .tsp), ("c.s.", .tbsp), ("c.c.", .tsp),
        ("fl. oz", .floz), ("fl oz", .floz)
    ]

    /// Wörter, die als Einheit erkannt werden (klein geschrieben, ohne Punkt). Mehrsprachig, häufigste Formen.
    static let words: [String: MeasureUnit] = {
        var map: [String: MeasureUnit] = [:]
        func add(_ unit: MeasureUnit, _ list: [String]) { for w in list { map[w] = unit } }
        add(.g, ["g", "gr", "gramm", "gram", "grams", "gramme", "grammes", "gramos", "grammi", "grammen"])
        add(.kg, ["kg", "kilo", "kilogramm", "kilogram", "kilograms", "kilogramme", "kilos"])
        add(.mg, ["mg"])
        add(.ml, ["ml", "milliliter", "millilitre", "millilitres", "milliliters", "mililitros", "millilitri"])
        add(.l, ["l", "liter", "litre", "litres", "liters", "litro", "litros", "litri", "litr", "litry"])
        add(.cl, ["cl"])
        add(.dl, ["dl"])
        add(.tsp, ["tl", "teelöffel", "tsp", "teaspoon", "teaspoons", "cc", "càc", "cdta", "cucchiaino", "cucchiaini", "theelepel", "tl.", "łyżeczka", "łyżeczki"])
        add(.tbsp, ["el", "esslöffel", "tbsp", "tbs", "tablespoon", "tablespoons", "cs", "càs", "cda", "cucchiaio", "cucchiai", "eetlepel", "eetlepels", "łyżka", "łyżki", "colher", "colheres"])
        add(.cup, ["cup", "cups", "tasse", "tassen", "taza", "tazas", "tazza", "kopje", "szklanka", "szklanki", "chávena"])
        add(.oz, ["oz", "ounce", "ounces"])
        add(.lb, ["lb", "lbs", "pound", "pounds"])
        add(.floz, ["fl oz", "floz"])
        add(.pinch, ["prise", "prisen", "pinch", "pinches", "pincée", "pizca", "pizzico", "snufje", "szczypta"])
        add(.clove, ["zehe", "zehen", "clove", "cloves", "gousse", "gousses", "diente", "dientes", "spicchio", "spicchi", "teen", "teentjes", "ząbek", "ząbki", "dente", "dentes"])
        add(.can, ["dose", "dosen", "can", "cans", "tin", "tins", "boîte", "lata", "latas", "scatola", "blik", "puszka"])
        add(.bunch, ["bund", "bunch", "bunches", "botte", "manojo", "mazzo", "bos", "pęczek"])
        add(.pack, ["packung", "packungen", "päckchen", "pck", "pkg", "pack", "packet", "packets", "package", "sachet", "paquete", "sobre", "bustina", "pakje", "zakje", "opakowanie", "paczka", "pacote"])
        add(.slice, ["scheibe", "scheiben", "slice", "slices", "tranche", "tranches", "rebanada", "fetta", "fette", "plak", "plakken", "plaster", "plastry", "fatia", "fatias"])
        add(.piece, ["stück", "stk", "stck", "piece", "pieces", "pc", "pcs", "pièce", "pièces", "pieza", "piezas", "pezzo", "pezzi", "stuk", "stuks", "sztuka", "sztuki", "peça"])
        add(.handful, ["handvoll", "handful", "handfuls", "poignée", "puñado", "manciata", "handje", "garść"])
        add(.jar, ["glas", "jar", "jars", "bocal", "tarro", "barattolo", "pot", "słoik", "frasco"])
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
    /// Wörter, die eine Menge vage machen („etwas Feta nach Geschmack“).
    static let vagueWords = [
        "etwas", "nach geschmack", "nach belieben", "optional", "evtl", "eventuell", "einige", "ein paar", "wenig",
        "to taste", "some", "a few", "as needed", "optional", "à volonté", "un peu", "selon", "al gusto", "un poco",
        "q.b.", "qb", "naar smaak", "beetje", "do smaku", "trochę", "a gosto", "q.b"
    ]

    static let unicodeFractions: [Character: Double] = [
        "½": 0.5, "⅓": 1.0 / 3, "⅔": 2.0 / 3, "¼": 0.25, "¾": 0.75, "⅕": 0.2, "⅛": 0.125, "⅜": 0.375, "⅝": 0.625, "⅞": 0.875, "⅙": 1.0 / 6
    ]

    /// Zahlwörter am Zeilenanfang („eine Zwiebel“, „one onion“).
    static let numberWords: [String: Double] = [
        "ein": 1, "eine": 1, "einen": 1, "einem": 1, "zwei": 2, "drei": 3, "vier": 4, "fünf": 5, "halbe": 0.5, "halber": 0.5,
        "a": 1, "an": 1, "one": 1, "two": 2, "three": 3, "four": 4, "half": 0.5,
        "un": 1, "une": 1, "deux": 2, "trois": 3, "uno": 1, "una": 1, "dos": 2, "tres": 3, "due": 2, "tre": 3,
        "een": 1, "twee": 2, "drie": 3, "jeden": 1, "jedna": 1, "dwa": 2, "dwie": 2, "trzy": 3, "um": 1, "uma": 1, "duas": 2
    ]

    /// Zerlegt eine Zeile. Was nicht erkannt wird, bleibt als Name stehen (nichts geht verloren).
    static func parse(_ input: String) -> IngredientLine {
        let raw = cleanLine(input)
        var rest = Substring(raw)
        var quantity = readQuantity(&rest)
        var unit: MeasureUnit?

        if quantity == nil {
            // Zahlwort am Anfang („eine Zwiebel“)
            let (word, after) = firstWord(rest)
            if let w = word, let n = numberWords[w.lowercased()] {
                quantity = n
                rest = after
            }
        }
        // Einheit direkt nach der Zahl („400g“, „400 g“, „2 EL“, „1 fl oz“)
        if quantity != nil {
            let trimmed = rest.drop(while: { $0 == " " })
            let lower = trimmed.lowercased()
            if let match = MeasureUnit.phrases.first(where: { lower.hasPrefix($0.0 + " ") || lower == $0.0 }) {
                unit = match.1
                rest = trimmed.dropFirst(match.0.count)
            } else {
                let (word, after) = firstWord(trimmed)
                if let w = word {
                    let token = w.lowercased().trimmingCharacters(in: CharacterSet(charactersIn: ".,"))
                    if let u = MeasureUnit.words[token] {
                        // „1 l“ ist Liter, aber „a“ allein nicht; Einzelbuchstaben nur g/l.
                        unit = u
                        rest = after
                    }
                }
            }
            // „von“/„of“ nach der Einheit („2 EL von dem Öl“ selten, „1 cup of flour“ häufig)
            let (next, afterNext) = firstWord(rest)
            if unit != nil, let n = next?.lowercased(), ["of", "de", "d'", "di", "van", "do"].contains(n) {
                rest = afterNext
            }
        }

        var name = rest.trimmingCharacters(in: .whitespaces)
        name = name.trimmingCharacters(in: CharacterSet(charactersIn: ",;:-–—•*· "))
        if name.isEmpty { name = raw }

        let lower = raw.lowercased()
        let vague = vagueWords.contains { lower.contains($0) }
        // Sicher: Menge erkannt und nicht vage; oder ganz kurze Zutat ohne Menge („Salz“, „Pfeffer“).
        let shortPlain = quantity == nil && name.split(separator: " ").count <= 3 && !vague
        let confident = (quantity != nil && !vague) || shortPlain
        return IngredientLine(quantity: quantity, unit: unit, name: name, raw: raw, confident: confident)
    }

    /// Entfernt Aufzählungszeichen und doppelte Leerzeichen.
    static func cleanLine(_ s: String) -> String {
        var t = s.replacingOccurrences(of: "\u{00A0}", with: " ").trimmingCharacters(in: .whitespacesAndNewlines)
        while let first = t.first, "-–—•*·▢□☐◦‣⁃".contains(first) {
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
            let text = String(s[start..<idx]).replacingOccurrences(of: ",", with: ".")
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
            if let f = readFraction() {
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

    static func firstWord(_ s: Substring) -> (String?, Substring) {
        let t = s.drop(while: { $0 == " " })
        guard !t.isEmpty else { return (nil, t) }
        let end = t.firstIndex(where: { $0 == " " }) ?? t.endIndex
        return (String(t[t.startIndex..<end]), t[end...])
    }

    /// Schlüssel zum Zusammenzählen: klein, ohne Klammern und Zusätze nach Komma, einfache Einzahl.
    static func key(for name: String) -> String {
        var t = name.lowercased()
        // Vage Zusätze gehören nicht zum Namen („etwas Feta nach Geschmack“ → „feta“).
        for phrase in vagueWords.sorted(by: { $0.count > $1.count }) {
            t = t.replacingOccurrences(of: phrase, with: " ")
        }
        if let r = t.range(of: "(") { t = String(t[..<r.lowerBound]) }
        if let r = t.range(of: ",") { t = String(t[..<r.lowerBound]) }
        t = t.trimmingCharacters(in: .whitespaces)
        if t.isEmpty { t = name.lowercased() }
        let words = t.split(separator: " ").map(String.init)
        guard !words.isEmpty else { return t }
        return words.map(singular).joined(separator: " ")
    }

    static let irregular: [String: String] = [
        "eier": "ei", "eggs": "egg", "tomatoes": "tomato", "potatoes": "potato", "leaves": "leaf", "œufs": "œuf",
        "knives": "knife", "cherries": "cherry", "berries": "berry", "chilies": "chili", "chillies": "chili"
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
                    aisle: Aisle.classify(first.name),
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
            aisle: Aisle.classify(lines[0].name),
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
        let names = lines.map(\.name)
        if let t = total, t > 1 {
            return names.max { $0.count < $1.count } ?? names[0]
        }
        return names.min { $0.count < $1.count } ?? names[0]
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
