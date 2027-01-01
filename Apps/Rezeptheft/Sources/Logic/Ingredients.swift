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
    var label: String { label(in: nil) }

    /// `language`: Sprache des Rezepts; nil = Sprache der App.
    func label(in language: String?) -> String { T("unit.\(rawValue)", in: language) }

    /// Kurzform passend zur Menge: Mehrzahl ab mehr als 1, wo eine Mehrzahlform hinterlegt ist (Stück-Einheiten, Tasse) („2 Tassen“, „3 gousses“).
    func label(for quantity: Double?, in language: String? = nil) -> String {
        guard let q = quantity, q > 1 else { return label(in: language) }
        let key = "unit.\(rawValue).pl"
        let plural = T(key, in: language)
        return plural == key ? label(in: language) : plural
    }

    /// Einheiten aus mehreren Wörtern (längste zuerst), z. B. „c. à s.“, „colher de sopa“, „fl oz“.
    static let phrases: [(String, MeasureUnit)] = phraseList.sorted { $0.0.count > $1.0.count }

    private static let phraseList: [(String, MeasureUnit)] = [
        ("colheres de sopa", .tbsp), ("colheres de chá", .tsp), ("colher de sopa", .tbsp), ("colher de chá", .tsp),
        ("colheres (sopa)", .tbsp), ("colheres (chá)", .tsp), ("colher (sopa)", .tbsp), ("colher (chá)", .tsp),
        ("xícaras de chá", .cup), ("xícara de chá", .cup), ("xícaras (chá)", .cup), ("xícara (chá)", .cup),
        ("cuillères à soupe", .tbsp), ("cuillères à café", .tsp), ("cuillère à soupe", .tbsp), ("cuillère à café", .tsp),
        ("cuillerées à soupe", .tbsp), ("cuillerées à café", .tsp), ("cuillerée à soupe", .tbsp), ("cuillerée à café", .tsp),
        ("cuill. à soupe", .tbsp), ("cuill. à café", .tsp), ("cuill à soupe", .tbsp), ("cuill à café", .tsp), ("cuill. à s.", .tbsp), ("cuill. à c.", .tsp),
        ("cuil. à soupe", .tbsp), ("cuil. à café", .tsp), ("cuil à soupe", .tbsp), ("cuil à café", .tsp),
        ("c. à soupe", .tbsp), ("c. à café", .tsp), ("c à soupe", .tbsp), ("c à café", .tsp),
        ("c. à s.", .tbsp), ("c. à c.", .tsp), ("c.à.s.", .tbsp), ("c.à.c.", .tsp), ("c.à.s", .tbsp), ("c.à.c", .tsp),
        ("c à s", .tbsp), ("c à c", .tsp),
        ("cucharadas soperas", .tbsp), ("cucharada sopera", .tbsp), ("cucharaditas de té", .tsp), ("cucharadita de té", .tsp),
        ("cucchiai da tavola", .tbsp), ("cucchiaio da tavola", .tbsp), ("cucchiaini da tè", .tsp), ("cucchiaino da tè", .tsp),
        ("c. s.", .tbsp), ("c. c.", .tsp), ("cuil. à s.", .tbsp), ("cuil. à c.", .tsp),
        ("c. sopa", .tbsp), ("c. chá", .tsp), ("c.s.", .tbsp), ("c.c.", .tsp),
        ("fl. oz", .floz), ("fl oz", .floz), ("fluid ounces", .floz), ("fluid ounce", .floz)
    ]

    /// Maße, die es als eigene Einheit nicht gibt, mit Umrechnung („10 dag“ → 100 g, „1 Pfund“ → 500 g).
    static let converted: [String: (unit: MeasureUnit, factor: Double)] = [
        "dag": (.g, 10), "deka": (.g, 10), "dkg": (.g, 10), "pfund": (.g, 500), "viertelpfund": (.g, 125),
        "pfd": (.g, 500), "pond": (.g, 500), "etto": (.g, 100), "etti": (.g, 100), "hg": (.g, 100),
        "achtelliter": (.ml, 125), "viertelliter": (.ml, 250), "dreiviertelliter": (.ml, 750),
        "quart": (.cup, 4), "quarts": (.cup, 4), "qt": (.cup, 4), "pint": (.cup, 2), "pints": (.cup, 2), "pt": (.cup, 2)
    ]

    /// „Tasse“, „taza“, „xícara“ … sind keine genormte US-Tasse: Sie bleiben Tassen und werden nicht in ml umgerechnet.
    static let measuredCups: Set<String> = ["cup", "cups"]

    /// Wörter, die als Einheit erkannt werden (klein geschrieben, ohne Punkt). Mehrsprachig, häufigste Formen.
    static let words: [String: MeasureUnit] = {
        var map: [String: MeasureUnit] = [:]
        func add(_ unit: MeasureUnit, _ list: [String]) { for w in list { map[w] = unit } }
        add(.g, ["g", "gr", "gramm", "gram", "grams", "gramme", "grammes", "gramos", "grammi", "grammen", "gramy", "gramów", "gramas", "grama"])
        add(.kg, ["kg", "kilo", "kilogramm", "kilogram", "kilograms", "kilogramme", "kilos", "kilogramy", "kilogramów", "kilogramos", "kilogrammi", "quilo", "quilos"])
        add(.mg, ["mg"])
        add(.ml, ["ml", "ccm", "milliliter", "millilitre", "millilitres", "milliliters", "mililitros", "millilitri", "mililitro", "mililitry", "mililitrów", "millilitro"])
        add(.l, ["l", "liter", "litre", "litres", "liters", "litro", "litros", "litri", "litr", "litry", "litrów", "ltr"])
        add(.cl, ["cl"])
        add(.dl, ["dl"])
        add(.tsp, ["tl", "teelöffel", "tsp", "teaspoon", "teaspoons", "cc", "càc", "cdta", "cucchiaino", "cucchiaini", "theelepel", "tl.", "łyżeczka", "łyżeczki", "cdtas", "cucharadita", "cucharaditas", "theelepels", "theel", "theel.", "łyżeczek", "łyżecz", "teel", "teelöffeln"])
        add(.tbsp, ["el", "essl", "esslöffel", "esslöffeln", "tbsp", "tbs", "tablespoon", "tablespoons", "cs", "càs", "cda", "cucchiaio", "cucchiai", "eetlepel", "eetlepels", "łyżka", "łyżki", "colher", "colheres", "cdas", "cucharada", "cucharadas", "łyżek", "łyż", "eetl", "eetl.", "eßl", "eßlöffel", "eßlöffeln", "tblsp", "tbls"])
        add(.cup, ["cup", "cups", "tasse", "tassen", "taza", "tazas", "tazza", "kopje", "szklanka", "szklanki", "chávena", "tasses", "tazze", "kopjes", "szklanek", "chávenas", "xícara", "xícaras", "tas", "szkl"])
        add(.oz, ["oz", "ounce", "ounces"])
        add(.lb, ["lb", "lbs", "pound", "pounds"])
        add(.floz, ["fl oz", "floz"])
        add(.pinch, ["prise", "prisen", "pinch", "pinches", "pincée", "pizca", "pizzico", "snufje", "szczypta", "pincées", "pizcas", "pizzichi", "snufjes", "szczypty", "szczypt", "pitada", "pitadas", "pr"])
        add(.clove, ["zehe", "zehen", "clove", "cloves", "gousse", "gousses", "diente", "dientes", "spicchio", "spicchi", "teen", "teentjes", "ząbek", "ząbki", "dente", "dentes", "teentje", "tenen", "ząbków"])
        add(.can, ["dose", "dosen", "can", "cans", "tin", "tins", "boîte", "lata", "latas", "scatola", "blik", "puszka", "boîtes", "scatole", "blikken", "blikje", "blikjes", "puszki", "puszek", "bote", "botes"])
        add(.bunch, ["bund", "bunch", "bunches", "botte", "manojo", "mazzo", "bos", "pęczek", "bottes", "bouquet", "manojos", "mazzi", "mazzetto", "bosje", "bosjes", "pęczki", "pęczków", "maço", "maços"])
        add(.pack, ["packung", "packungen", "päckchen", "pck", "pkt", "paket", "pakete", "pkg", "pack", "packet", "packets", "package", "sachet", "paquete", "sobre", "bustina", "pakje", "zakje", "opakowanie", "paczka", "pacote", "pck.", "päckli", "packerl", "packages", "sachets", "paquet", "paquets", "paquetes", "sobres", "bustine", "confezione", "confezioni", "pakjes", "zakjes", "opakowania", "opakowań", "paczki", "paczek", "pacotes", "beutel", "tüte", "tüten"])
        add(.slice, ["scheibe", "scheiben", "slice", "slices", "tranche", "tranches", "rebanada", "fetta", "fette", "plak", "plakken", "plaster", "plastry", "fatia", "fatias", "rebanadas", "rodaja", "rodajas", "loncha", "lonchas", "plakje", "plakjes", "plastrów", "kromka", "kromki", "kromek"])
        add(.piece, ["stück", "stk", "stck", "piece", "pieces", "pc", "pcs", "pièce", "pièces", "pieza", "piezas", "pezzo", "pezzi", "stuk", "stuks", "sztuka", "sztuki", "peça", "stücke", "sztuk", "szt", "peças"])
        add(.handful, ["handvoll", "handful", "handfuls", "poignée", "puñado", "manciata", "handje", "garść", "poignées", "puñados", "manciate", "handjes", "garści", "punhado", "punhados"])
        add(.jar, ["glas", "jar", "jars", "bocal", "tarro", "barattolo", "pot", "słoik", "frasco", "gläser", "bocaux", "tarros", "barattoli", "vasetto", "vasetti", "pots", "potje", "potjes", "słoika", "słoiki", "słoików", "frascos"])
        return map
    }()
}

/// Größe eines Gebindes („2 Dosen Tomaten (je 400 g)“ → 400 · g) oder zweite Angabe derselben Menge („2 cups (480 ml)“).
struct PackSize: Equatable, Hashable, Sendable {
    var value: Double
    var unit: MeasureUnit

    func label(in language: String?) -> String { Quantity.format(value) + " " + unit.label(for: value, in: language) }
}

/// Eine zerlegte Zutatenzeile („400 g Tomaten aus der Dose“ → 400 · g · Tomaten aus der Dose).
struct IngredientLine: Equatable, Sendable {
    /// Menge, bei einer Spanne der obere Wert.
    var quantity: Double?
    var unit: MeasureUnit?
    var name: String
    /// Ursprüngliche Zeile, unverändert (wird angezeigt, wenn nicht sicher gelesen).
    var raw: String
    /// false = nicht sicher gelesen (vage Menge, nichts erkannt) → in der Prüfansicht markiert.
    var confident: Bool
    /// Unterer Wert einer Spanne („2–3“ → 2).
    var lower: Double?
    /// „ca.“, „etwa“, „knapp“ … vor der Menge, so wie es dasteht.
    var approx: String?
    /// Größe je Gebinde („1 Dose Tomaten (400 g)“).
    var size: PackSize?
    /// Dieselbe Menge in einem anderen Maß („2 cups (480 ml) milk“); wächst mit der Portionenzahl.
    var also: PackSize?
    /// „gehäufter“ vor bzw. „colmada“ hinter der Einheit.
    var beforeUnit: String?
    var afterUnit: String?
    /// Text vor der Menge („Saft von“ 2 Zitronen).
    var prefix: String?
    /// „Tasse“, „taza“: kein genormtes Maß, wird nicht umgerechnet.
    var localCup = false
    /// Zwischenüberschrift („Für den Teig:“), keine Zutat.
    var isHeading = false
    /// Sprache des Rezepts, für Einheiten und Mehrzahl. nil = nicht erkennbar, dann die der App.
    var language: String?
    /// Temperatur, Backzeit oder Allergiehinweis zwischen den Zutaten: bleibt wörtlich stehen, wird nie umgerechnet und nie eingekauft.
    var isNote = false
    /// Etwas, das man abmisst und einkauft.
    var isFood: Bool { !isHeading && !isNote }
    /// Unsicher, obwohl eine Zahl dasteht: „bitte prüfen“.
    var needsCheck: Bool { !confident && !isNote && NumberReader.hasNumber(raw) }

    /// Menge für eine andere Portionenzahl.
    func scaled(by factor: Double) -> IngredientLine {
        var copy = self
        if let q = quantity { copy.quantity = q * factor }
        if let l = lower { copy.lower = l * factor }
        if let a = also { copy.also = PackSize(value: a.value * factor, unit: a.unit) }
        return copy
    }

    /// Schlüssel zum Zusammenzählen gleicher Zutaten (klein, Einzahl, mit Zusätzen, die eine andere Ware bedeuten).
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

    // MARK: Zeile zerlegen

    /// Zerlegt eine Zeile. Zahlen liest `NumberReader`. Was nicht erkannt wird, bleibt als Name stehen (nichts geht verloren);
    /// was eine Zahl enthält, die nicht sicher zuzuordnen ist, bleibt wörtlich stehen und wird nachgefragt.
    static func parse(_ input: String) -> IngredientLine {
        var line = read(input)
        line.language = RezeptSprache.language(of: line.raw, unit: line.unit, recipe: RezeptSprache.detect([line.raw]))
        return line
    }

    /// Alle Zeilen eines Rezepts; seine Sprache ergibt sich aus allen Zeilen zusammen.
    static func parseAll(_ inputs: [String]) -> [IngredientLine] {
        let recipe = RezeptSprache.detect(inputs)
        return inputs.map { input in
            var line = read(input)
            line.language = RezeptSprache.language(of: line.raw, unit: line.unit, recipe: recipe)
            return line
        }
    }

    private static func read(_ input: String) -> IngredientLine {
        let raw = cleanLine(input)
        let text = cleanLine(NumberReader.normalized(raw))
        var line = IngredientLine(quantity: nil, unit: nil, name: raw, raw: raw, confident: false)
        if isHeading(raw) {
            line.name = tidy(Substring(raw))
            line.confident = true
            line.isHeading = true
            return line
        }
        if isHeatOrTime(text) || isAllergyNote(text) {
            line.isNote = true
            return line
        }
        // „l EL Senf“ vom Foto: Ob das eine Eins war, weiß nur, wer das Bild sieht.
        if let first = text.first, "lIO|".contains(first), text.dropFirst().first == " ", peekUnit(text.dropFirst(2)) != nil { return line }
        if !startsVague(text) || maybe(Substring(text)) != nil {
            if let found = leading(Substring(text)) ?? juice(text) ?? trailing(text) {
                if found.line.quantity != nil {
                    line = found.line
                    line.raw = raw
                    line.name = tidy(found.rest)
                    // „1 Zwiebel(n)“
                    for ending in ["(n)", "(en)", "(s)"] { line.name = line.name.replacingOccurrences(of: ending, with: "") }
                    takeSize(&line)
                    // „250 g“ ohne Zutat ist nicht sicher.
                    if !line.name.isEmpty, !hasSecondAmount(line) {
                        line.confident = true
                        return line
                    }
                }
                // Zahl da, aber nicht sicher zu lesen.
                return IngredientLine(quantity: nil, unit: nil, name: raw, raw: raw, confident: false)
            }
        }
        // Sicher ohne Menge: kurze Zutat ganz ohne Zahl („Salz“, „Öl zum Braten“).
        let name = tidy(Substring(raw))
        line.name = name.isEmpty ? raw : name
        line.confident = !isVague(raw) && line.name.count <= 45 && line.name.split(separator: " ").count <= 5 && !NumberReader.hasNumber(raw)
        return line
    }

    /// „Für den Teig:“ gliedert die Zutaten; „200 g Mehl:“ bleibt eine Zutat.
    static func isHeading(_ line: String) -> Bool {
        let text = cleanLine(line)
        guard text.hasSuffix(":"), text.count < 60, text.contains(where: \.isLetter) else { return false }
        return leading(Substring(NumberReader.normalized(text)), words: false)?.line.unit == nil
    }

    // MARK: Temperatur, Zeit, Allergiehinweis

    private static let heatMarks: Set<String> = ["gasstufe", "gasherd", "gas", "mark", "gasmark", "regulo", "thermostat", "th", "termostato", "stufe", "gasstand"]
    private static let degreeWords: Set<String> = [
        "grad", "degree", "degrees", "deg", "degré", "degrés", "grado", "grados", "gradi", "grau", "graus", "graden", "graad", "stopni", "stopnie", "celsius", "fahrenheit"
    ]
    /// Dürfen vor der Temperatur stehen, ohne dass es eine Zutat wird.
    private static let heatLeads: Set<String> = [
        "bei", "ofen", "backofen", "den", "im", "in", "auf", "umluft", "heißluft", "ober", "unterhitze", "hitze", "vorheizen", "backen", "temperatur", "ca", "etwa",
        "at", "oven", "fan", "bake", "preheat", "to", "the", "temperature", "about", "four", "chaleur", "tournante", "à", "au", "préchauffer", "température", "environ",
        "horno", "a", "con", "aire", "temperatura", "unos", "forno", "statico", "ventilato", "circa", "em", "op", "hetelucht", "temperatuur", "ongeveer",
        "piekarnik", "w", "termoobieg", "około", "do"
    ]

    /// „180 °C 60 Min.“, „350°F“, „Gasstufe 4“, „45 Min. bei 180 °C“: Die erste Zahl ist eine Temperatur, Gasstufe oder Zeit.
    static func isHeatOrTime(_ line: String) -> Bool {
        var rest = Substring(NumberReader.normalized(cleanLine(line)))
        var marked = false
        while let word = NumberReader.word(rest), heatLeads.contains(word.text) || heatMarks.contains(word.text) {
            // „a 180 °C“, aber „eine Stunde“ und „an hour“ sind schon die Zahl.
            if NumberReader.amount(rest).map({ StepTimes.startsWithUnit($0.rest) }) ?? false { return true }
            marked = heatMarks.contains(word.text)
            rest = word.rest.drop(while: { " .,:/-–".contains($0) })
        }
        guard let found = NumberReader.amount(rest) else { return false }
        if marked, rest.first.map(NumberReader.isNumeric) ?? false { return true }
        // „20/25 min“
        let after = NumberReader.slashRange(rest)?.rest ?? found.rest
        if StepTimes.startsWithUnit(after) { return true }
        let next = after.drop(while: { $0 == " " })
        if let sign = next.first, "°º˚℃℉".contains(sign) { return true }
        guard after.first != "-", let word = NumberReader.word(next) else { return false }
        if degreeWords.contains(word.text) { return true }
        // „375 F for 40 minutes“; „2 C sugar“ sind Tassen.
        return found.amount.value >= 90 && (next.hasPrefix("C") || next.hasPrefix("F")) && word.text.count == 1 && word.rest.first != "-"
    }

    private static let allergyHeads: Set<String> = [
        "allergiehinweis", "allergikerhinweis", "allergiehinweise", "allergene", "allergen", "allergens", "allergy", "allergènes", "allergène", "allergeni", "alérgenos", "alérgeno",
        "alergénios", "alergênicos", "allergenen", "alergeny", "alergen", "enthält", "contains", "contient", "contiene", "contém", "bevat", "zawiera"
    ]
    private static let traces = [
        "kann spuren", "may contain", "peut contenir", "puede contener", "può contenere", "pode conter", "kan sporen", "może zawierać"
    ]

    /// „Allergiehinweis: enthält Nüsse und Ei“, „Contains: gluten, egg, milk“, „Kann Spuren von Nüssen enthalten“.
    static func isAllergyNote(_ line: String) -> Bool {
        let lower = line.lowercased()
        if traces.contains(where: { lower.hasPrefix($0) }) { return true }
        guard let first = NumberReader.word(Substring(lower)), allergyHeads.contains(first.text) else { return false }
        return lower.contains(":")
    }

    /// „evtl. 1 EL Honig“: vielleicht, aber die Menge ist klar.
    private static func maybe(_ s: Substring) -> (word: String, rest: Substring)? {
        let (word, rest) = firstWord(s)
        guard let word, ["evtl", "eventuell", "optional"].contains(word.lowercased().trimmingCharacters(in: CharacterSet(charactersIn: ".,:"))),
              rest.drop(while: { $0 == " " }).first.map(NumberReader.isNumeric) ?? false else { return nil }
        return (word.trimmingCharacters(in: CharacterSet(charactersIn: ",:")), rest)
    }

    /// Nur eine Menge ohne Zutat („250 g“), z. B. aus der Mengenspalte eines Kochbuchs.
    static func amountOnly(_ line: String) -> (unit: MeasureUnit?, quantity: Double)? {
        guard let found = leading(Substring(NumberReader.normalized(cleanLine(line))), words: false), let quantity = found.line.quantity,
              tidy(found.rest).isEmpty else { return nil }
        return (found.line.unit, quantity)
    }

    private static func tidy(_ s: Substring) -> String {
        s.trimmingCharacters(in: CharacterSet(charactersIn: ",;:-–—•*· "))
    }

    private typealias Found = (line: IngredientLine, rest: Substring)

    private static func empty() -> IngredientLine { IngredientLine(quantity: nil, unit: nil, name: "", raw: "", confident: true) }

    /// Menge am Anfang des Texts, mit Einheit, Gebinde und Größe. Eine Zeile ohne Menge darin heißt: Zahl nicht sicher lesbar.
    private static func leading(_ s: Substring, words: Bool = true) -> Found? {
        var line = empty()
        var start = s.drop(while: { $0 == " " })
        if let about = maybe(start) ?? approximate(start) {
            line.approx = about.word
            start = about.rest.drop(while: { $0 == " " })
        }
        guard let (amount, after) = NumberReader.amount(start, words: words, grouping: { isThousand($0, spaced: $1) }) else {
            // „Viertelliter Milch“
            let (word, rest) = firstWord(start)
            guard words, let w = word?.lowercased(), w.hasSuffix("telliter") || w == "viertelpfund", let special = MeasureUnit.converted[w] else { return nil }
            line.quantity = special.factor
            line.unit = special.unit
            return (line, dropConnector(rest))
        }
        guard amount.sure else { return (empty(), after) }
        // „5-Minuten-Terrine“, „7-Korn-Flocken“ sind Namen.
        if after.first == "-", after.dropFirst().first?.isLetter ?? false, peekUnit(after.dropFirst()) == nil { return nil }
        line.quantity = amount.value
        line.lower = amount.lower
        var rest = after
        // „7up“, „12er“: Eine Ziffer im Wort ist keine Menge. „2x Zwiebeln“ und „2Stk“ sind eine.
        if let next = rest.first, next.isLetter, start[..<rest.startIndex].last.map(NumberReader.isNumeric) ?? false, peekUnit(rest) == nil {
            guard "xX×".contains(next), rest.dropFirst().first.map({ $0 == " " || $0.isNumber }) ?? false else { return (empty(), after) }
        }
        if let dozen = NumberReader.word(rest), dozens.contains(dozen.text) {
            // „una docena y media de huevos“
            let more = NumberReader.andHalf(dozen.rest)
            line.quantity = (amount.value + (more?.value ?? 0)) * 12
            line.lower = amount.lower.map { $0 * 12 }
            if more != nil, amount.lower != nil { return (empty(), after) }
            return (line, dropConnector(more?.rest ?? dozen.rest))
        }
        // „1 Msp. Zimt“: Eine Messerspitze ist keine Prise und bleibt so stehen.
        if let tip = NumberReader.word(rest), ["msp", "messerspitze", "messerspitzen"].contains(tip.text) {
            line.afterUnit = tip.text == "msp" ? "Msp." : tip.text.capitalized
            return (line, dropConnector(tip.rest.first == "." ? tip.rest.dropFirst() : tip.rest))
        }

        if let times = afterTimes(rest), let each = measure(times) {
            // „2 x 400 g Dosen Tomaten“ sind zwei Dosen, „2 x 200 g Steak“ zusammen 400 g.
            if let box = container(each.rest) {
                line.unit = box.unit
                line.size = each.size
                return (line, dropConnector(box.rest))
            }
            line.quantity = amount.value * each.size.value
            line.lower = amount.lower.map { $0 * each.size.value }
            line.unit = each.size.unit
            return (line, dropConnector(each.rest))
        }
        if let times = afterTimes(rest), let second = NumberReader.single(times, words: false), second.sure {
            line.quantity = amount.value * second.value
            line.lower = amount.lower.map { $0 * second.value }
            rest = second.rest
        } else if let sign = rest.drop(while: { $0 == " " }).first, "xX×".contains(sign), rest.drop(while: { $0 == " " }).dropFirst().first == " " {
            rest = rest.drop(while: { $0 == " " }).dropFirst()
        } else if let inner = parenthesis(rest), let each = wholeMeasure(inner.text), let box = container(inner.rest) {
            // „1 (14 oz) can tomatoes“
            line.unit = box.unit
            line.size = each
            return (line, dropConnector(box.rest))
        } else if let each = measure(rest.first == "-" ? rest.dropFirst() : rest), let box = container(each.rest) {
            // „1 14-oz can“, „2 400 g cans“
            line.unit = box.unit
            line.size = each.size
            return (line, dropConnector(box.rest))
        }

        if let note = unitNote(rest), let found = peekUnit(note.rest), found.unit.kind == .count || found.unit == .tsp || found.unit == .tbsp || found.unit == .cup {
            line.beforeUnit = note.word
            rest = note.rest
        }
        // „un quart de litre“, „½ de taza“
        if amount.value < 1, peekUnit(rest) == nil {
            let without = dropConnector(rest)
            if let found = peekUnit(without), found.unit.kind != .count { rest = without }
        }
        let beforeUnit = rest
        guard let found = readUnit(&rest, of: amount.value) else { return (line, rest) }
        // „400 g Dose Tomaten“, „400g-Dose“
        if found.factor == 1, found.unit.kind != .count, amount.lower == nil, amount.value >= 10 || found.unit == .oz, let box = container(rest) {
            line.quantity = 1
            line.unit = box.unit
            line.size = PackSize(value: amount.value, unit: found.unit)
            return (line, dropConnector(box.rest))
        }
        if found.butterOnly, !rest.lowercased().contains("butter"), !rest.lowercased().contains("margarin") { return (line, beforeUnit) }
        line.unit = found.unit
        line.localCup = found.localCup
        line.quantity = amount.value * found.factor
        line.lower = amount.lower.map { $0 * found.factor }
        if let note = unitNote(rest) {
            line.afterUnit = note.word
            rest = note.rest
        }
        if found.unit.kind == .count, let more = half(after: found, line, rest) {
            guard let quantity = more.quantity else { return (empty(), after) }
            line.quantity = quantity
            rest = more.rest
        }
        if found.unit.kind == .count {
            // „2 Dosen à 400 g Tomaten“, „1 Dose (400 g) Tomaten“
            if let inner = parenthesis(rest), let each = wholeMeasure(inner.text) {
                line.size = each
                rest = inner.rest
            } else if let each = afterEach(rest), let size = measure(each) {
                line.size = size.size
                rest = size.rest
            } else if [.can, .jar, .pack].contains(found.unit), let size = measure(rest) {
                line.size = size.size
                rest = size.rest
            }
        } else {
            if let more = addition(to: line, rest) {
                line.quantity = more.quantity
                line.unit = more.unit
                rest = more.rest
            } else if let more = half(after: found, line, rest) {
                guard let quantity = more.quantity else { return (empty(), after) }
                line.quantity = quantity
                rest = more.rest
            }
            if let inner = parenthesis(rest), let other = wholeMeasure(inner.text) {
                line.also = other
                rest = inner.rest
            } else if let slash = rest.drop(while: { $0 == " " }).first, slash == "/", let other = measure(rest.drop(while: { $0 == " " }).dropFirst()) {
                line.also = other.size
                rest = other.rest
            }
        }
        // Bleibt „y tres“, „und …“ oder eine nackte Zahl vor dem Namen stehen, fehlt ein Teil der Menge.
        if startsLikeAmount(rest, afterMeasure: found.unit.kind != .count) { return (empty(), after) }
        return (line, dropConnector(rest))
    }

    /// „2 tazas y media“, „1 kg e mezzo“, „1 Tasse und eine halbe“, „1 kg 500 (de farine)“: der Rest der Menge hinter der Einheit.
    /// `quantity == nil`: Da steht noch ein Teil, aber er ist nicht eindeutig.
    private static func half(after found: UnitFound, _ line: IngredientLine, _ s: Substring) -> (quantity: Double?, rest: Substring)? {
        guard let quantity = line.quantity else { return nil }
        if let more = NumberReader.andHalf(s, afterUnit: found.unit.kind != .count) {
            var rest = more.rest
            if let again = readUnit(&rest) {
                // „1 cup and 1/2 cup“; „1 Tasse und ½ EL“ sind zwei Mengen.
                guard again.unit == found.unit, again.factor == found.factor else { return (nil, s) }
            } else {
                rest = more.rest
            }
            return (line.lower == nil ? quantity + more.value * found.factor : nil, rest)
        }
        let tail = s.drop(while: { $0 == " " }).prefix(while: NumberReader.isDigit)
        if found.unit == .kg || found.unit == .l, found.factor == 1, line.lower == nil, quantity == quantity.rounded(), tail.count == 3, let small = Double(tail) {
            let rest = s[tail.endIndex...]
            if rest.first == " ", peekUnit(rest) == nil { return (quantity + small / 1000, rest) }
        }
        return nil
    }

    private static func startsLikeAmount(_ s: Substring, afterMeasure: Bool) -> Bool {
        let t = s.drop(while: { $0 == " " })
        if let word = NumberReader.word(t), ["und", "and", "et", "y", "e", "en", "i", "&"].contains(word.text), word.rest.first == " " { return true }
        let digits = t.prefix(while: NumberReader.isDigit)
        guard afterMeasure, !digits.isEmpty else { return false }
        let next = t.dropFirst(digits.count)
        return next.first == " " && next.drop(while: { $0 == " " }).first != "%"
    }

    private static let dozens: Set<String> = ["dutzend", "dozen", "douzaine", "docena", "dozzina", "dúzia", "dozijn", "tuzin"]

    // MARK: „Saft von 2 Zitronen“ und Mengen am Ende

    private static let juiceWords: Set<String> = [
        "saft", "schale", "abrieb", "zeste", "zesten", "schalenabrieb", "juice", "zest", "rind", "jus", "zestes", "zumo", "jugo", "ralladura", "cáscara",
        "succo", "scorza", "buccia", "sumo", "suco", "raspa", "raspas", "casca", "sap", "rasp", "schil", "sok", "skórka", "skórki"
    ]
    private static let links: Set<String> = ["von", "vom", "of", "de", "di", "van", "z", "ze", "d", "aus", "from", "da"]

    private static let articles: Set<String> = ["le", "la", "les", "l", "el", "il", "lo", "o", "a", "os", "as", "the", "der", "die", "den", "het", "de"]

    /// „Saft von 2 Zitronen“, „Saft einer halben Zitrone“, „juice of 1 lemon“, „Sok z ½ cytryny“.
    private static func juice(_ text: String) -> Found? {
        guard var first = NumberReader.word(Substring(text)) else { return nil }
        // „le jus d’un citron“, „den Saft von 1 Zitrone“
        if articles.contains(first.text), let next = NumberReader.word(first.rest.first.map { "'’".contains($0) } ?? false ? first.rest.dropFirst() : first.rest) { first = next }
        guard juiceWords.contains(first.text) else { return nil }
        var rest = first.rest
        while let next = rest.first {
            guard next == " " || next == "'" || next == "’" else {
                rest = rest.drop(while: { $0 != " " && $0 != "'" && $0 != "’" })
                continue
            }
            rest = rest.dropFirst()
            guard var found = leading(rest) else { continue }
            guard found.line.quantity != nil else { return found }
            var before = String(text[..<rest.startIndex]).trimmingCharacters(in: .whitespaces)
            let last = before.split(whereSeparator: { " '’".contains($0) }).last.map { $0.lowercased() } ?? ""
            if before.hasSuffix("'") || before.hasSuffix("’") { before = String(before.dropLast()) + "e" }
            if !links.contains(last), ["saft", "schale", "abrieb"].contains(where: { before.lowercased().hasSuffix($0) }) { before += " von" }
            found.line.prefix = before
            return found
        }
        return nil
    }

    /// Wörter, nach denen eine Zahl eine Sorte oder Größe benennt („Type 405“, „Größe 3“).
    private static let typeWords: Set<String> = [
        "type", "typ", "typu", "tipo", "größe", "grösse", "gr", "size", "nr", "no", "nº", "taille", "talla", "tamanho", "maat", "rozmiar", "taglia", "stufe", "t"
    ]

    /// Menge am Ende oder in der Mitte: „Spaghetti 320 g“, „Uova 4“, „Mehl: 500 g“, „Tomaten (400 g)“, „Blätter von 3 Zweigen Minze“.
    private static func trailing(_ text: String) -> Found? {
        guard var first = text.firstIndex(where: NumberReader.isNumeric), first > text.startIndex else { return nil }
        // „Farina 00 250 g“, „Mehl Type 405 500 g“: Die erste Zahl nennt die Sorte, die zweite die Menge.
        let sort = text[first...].prefix(while: NumberReader.isDigit)
        let sortWord = text[..<first].split(whereSeparator: { " .:".contains($0) }).last.map { $0.lowercased() } ?? ""
        let behind = text[sort.endIndex...].drop(while: { $0 == " " || $0 == "," })
        if sort == "00" || typeWords.contains(sortWord), text[sort.endIndex...].first.map({ $0 == " " || $0 == "," }) ?? false,
           behind.first.map(NumberReader.isNumeric) ?? false, let found = measure(behind), tidy(found.rest).isEmpty { first = behind.startIndex }
        let previous = text[text.index(before: first)]
        guard " (:-–—~".contains(previous) else { return (empty(), "") }
        var before = String(text[..<first]).trimmingCharacters(in: .whitespaces)
        let inParens = before.hasSuffix("(")
        if inParens { before = String(before.dropLast()).trimmingCharacters(in: .whitespaces) }
        // „Kartoffeln ca. 500 g“
        var about: String?
        let words = before.split(separator: " ").map(String.init)
        for count in [2, 1] where about == nil && words.count > count {
            let tail = words.suffix(count).joined(separator: " ")
            let bare = tail.hasPrefix("(") ? String(tail.dropFirst()) : tail
            if isApproximate(bare) {
                about = bare
                before = words.dropLast(count).joined(separator: " ")
            }
        }
        let opened = inParens || (before.isEmpty == false && text[..<first].filter { $0 == "(" }.count > text[..<first].filter { $0 == ")" }.count)
        guard !before.contains("("), let found = leading(text[first...], words: false), found.line.quantity != nil else { return (empty(), "") }
        var line = found.line
        line.approx = about
        var after = found.rest.drop(while: { $0 == " " })
        if opened {
            guard after.first == ")" else { return (empty(), "") }
            after = after.dropFirst().drop(while: { $0 == " " })
        }
        let last = NumberReader.word(Substring(before.split(separator: " ").last ?? ""))?.text ?? ""
        if links.contains(last), !after.isEmpty, !opened, before.split(separator: " ").count <= 4 {
            line.prefix = before
            return (line, after)
        }
        if let word = approximate(after + " 1"), word.rest.trimmingCharacters(in: .whitespaces) == "1" {
            // „Kartoffeln 500 g ca.“
            line.approx = line.approx ?? word.word
            after = ""
        }
        let closed = after.isEmpty || after.first == "," || after.first == "(" || after.first == ";"
        let isCount = line.unit == nil
        let head = tidy(Substring(before))
        guard closed, head.contains(where: \.isLetter), head.split(separator: " ").count <= 6, !(isCount && ((line.quantity ?? 0) > 30 || typeWords.contains(last))) else { return (empty(), "") }
        let tail = after.trimmingCharacters(in: .whitespaces)
        return (line, Substring(tail.isEmpty ? head : (tail.first == "(" ? head + " " + tail : head + tail)))
    }

    // MARK: Größe und zweite Menge

    /// „1 Dose Tomaten (400 g)“, „2 Dosen Tomaten (je 400 g)“, „2 Dosen Tomaten à 400 g“, „4 EL Butter (60 g)“: Angabe am Ende des Namens.
    private static func takeSize(_ line: inout IngredientLine) {
        guard line.prefix == nil, let unit = line.unit else { return }
        let isBox = [.can, .jar, .pack].contains(unit)
        guard isBox ? line.size == nil : (unit.kind == .volume && line.also == nil) else { return }
        var size: PackSize?
        var head = line.name
        if line.name.hasSuffix(")"), let open = line.name.lastIndex(of: "(") {
            size = wholeMeasure(String(line.name[line.name.index(after: open)...].dropLast()))
            head = String(line.name[..<open])
        } else if isBox {
            let words = line.name.split(separator: " ")
            for index in words.indices.dropFirst() {
                let tail = line.name[words[index].startIndex...]
                guard let each = afterEach(tail) ?? (words[index - 1].hasSuffix(",") || line.quantity == 1 ? tail : nil), let found = measure(each), tidy(found.rest).isEmpty else { continue }
                size = found.size
                head = String(line.name[..<words[index].startIndex])
                break
            }
        }
        let name = tidy(Substring(head))
        guard let size, !name.isEmpty else { return }
        line.name = name
        if isBox { line.size = size } else { line.also = size }
    }

    /// Steht im Namen noch eine weitere Menge („Öl + 1 EL für die Form“, „Zucker und 2 EL Honig“)? Angaben in Klammern, Sorten („Type 405“),
    /// Prozent, Zentimeter und Stückgewichte („à 150 g“) zählen nicht.
    private static func hasSecondAmount(_ line: IngredientLine) -> Bool {
        let name = NumberReader.normalized(line.name)
        var depth = 0
        var index = name.startIndex
        while index < name.endIndex {
            let ch = name[index]
            if ch == "(" { depth += 1 }
            if ch == ")" { depth -= 1 }
            // „1 vaso y medio de agua“, „500 g Tomaten und eine halbe Zwiebel“; „half and half“ ist ein Name.
            if ch == " ", depth <= 0, !name[..<index].lowercased().hasSuffix("half"), NumberReader.andHalf(name[index...], afterUnit: true) != nil { return true }
            guard depth <= 0, NumberReader.isNumeric(ch) else { index = name.index(after: index); continue }
            let before = name[..<index]
            guard let found = NumberReader.amount(name[index...], words: false, grouping: { isThousand($0, spaced: $1) }) else { return true }
            index = found.rest.startIndex
            let previous = before.split(whereSeparator: { " .:".contains($0) }).last.map { $0.lowercased() } ?? ""
            let attached = before.last.map { $0.isLetter || $0 == "-" } ?? false
            if attached || typeWords.contains(previous) { continue }
            let next = found.rest.drop(while: { $0 == " " })
            if let sign = next.first, "%°".contains(sign) { continue }
            let word = NumberReader.word(found.rest)?.text ?? ""
            if ["cm", "mm", "min", "minuten", "minutes"].contains(word) { continue }
            let hasUnit = peekUnit(found.rest) != nil
            // „2 Dosen Kichererbsen à 240 g Abtropfgewicht“
            if line.unit?.kind == .count, eachWords.contains(previous), let size = measure(name[before.endIndex...]), let note = NumberReader.word(size.rest),
               drainedWords.contains(note.text), !size.rest.contains(where: NumberReader.isNumeric) { return false }
            if hasUnit, line.unit == nil, eachWords.contains(previous) || isApproximate(previous) { continue }
            if !hasUnit, found.amount.value >= 100 || found.amount.value == 0 || found.rest.first == "-" || (found.rest.first?.isLetter ?? false) { continue }
            return true
        }
        return false
    }

    /// „150 g + 50 g Butter“, „1 kg 200 g Mehl“, „1 cup plus 2 tbsp flour“: zusammen eine Menge.
    private static func addition(to line: IngredientLine, _ s: Substring) -> (quantity: Double, unit: MeasureUnit, rest: Substring)? {
        guard line.lower == nil, !line.localCup, let first = line.quantity, let unit = line.unit else { return nil }
        var rest = s.drop(while: { $0 == " " })
        var linked = false
        if rest.first == "+" {
            rest = rest.dropFirst()
            linked = true
        } else if let word = NumberReader.word(rest), ["plus", "und", "and", "et", "y", "e", "en", "i", "più", "mais", "más"].contains(word.text) {
            rest = word.rest
            linked = true
        }
        guard let second = measure(rest), second.size.unit.kind == unit.kind, let a = unit.toBase, var b = second.size.unit.toBase else { return nil }
        // Zur US-Tasse gehören 16 US-Esslöffel.
        if unit == .cup, second.size.unit == .tbsp { b = a / 16 } else if unit == .cup, second.size.unit == .tsp { b = a / 48 }
        // Ohne Bindewort nur kg + g, lb + oz.
        guard linked || (b < a && second.size.value * b < a) else { return nil }
        // „2 EL Öl + …“ hat den Namen schon vor dem Plus; „1 EL + 1 EL“ allein ist keine Zutat.
        guard second.rest.contains(where: \.isLetter) else { return nil }
        if second.size.unit == unit { return (first + second.size.value, unit, second.rest) }
        let sum = first * a + second.size.value * b
        // „1 lb 2 oz“ bleibt amerikanisch, „1 kg 200 g“ wird 1,2 kg.
        return (sum / a, unit, second.rest)
    }

    // MARK: Bausteine

    /// Zahl mit Maß („400 g“, „14-oz.“, „ca. 400 g“).
    private static func measure(_ s: Substring) -> (size: PackSize, rest: Substring)? {
        var start = s.drop(while: { $0 == " " })
        if let about = approximate(start) { start = about.rest }
        guard let first = start.first, NumberReader.isNumeric(first),
              let found = NumberReader.amount(start, words: false, grouping: { isThousand($0, spaced: $1) }), found.amount.sure, found.amount.lower == nil else { return nil }
        var rest = found.rest.first == "-" ? found.rest.dropFirst() : found.rest
        guard let unit = readUnit(&rest), unit.unit.kind != .count else { return nil }
        return (PackSize(value: found.amount.value * unit.factor, unit: unit.unit), rest)
    }

    /// Der ganze Text ist eine Größe („400 g“, „je 400 g“, „400 g each“).
    private static func wholeMeasure(_ text: String) -> PackSize? {
        let s = Substring(text)
        guard let found = measure(afterEach(s) ?? s) else { return nil }
        let rest = tidy(found.rest).lowercased()
        return rest.isEmpty || ["each", "chacune", "chacun", "cada", "cada una", "cada uno", "cad.", "cadauno", "ciascuna", "ciascuno", "elk", "per stuk", "każda"].contains(rest) ? found.size : nil
    }

    private static let drainedWords: Set<String> = [
        "abtropfgewicht", "abgetropft", "füllgewicht", "drained", "égoutté", "égouttés", "égouttées", "net", "escurrido", "escurridos", "peso", "sgocciolato", "sgocciolati",
        "escorrido", "escorridos", "uitgelekt", "uitlekgewicht", "odsączone", "odsączonej"
    ]

    private static let eachWords: Set<String> = ["à", "a", "á", "je", "da", "de", "van", "po", "of", "je ca", "jeweils", "di", "cada", "elk", "each"]

    private static func afterEach(_ s: Substring) -> Substring? {
        guard let word = NumberReader.word(s), eachWords.contains(word.text), word.rest.first == " " else { return nil }
        return word.rest
    }

    /// Klammer direkt am Anfang.
    private static func parenthesis(_ s: Substring) -> (text: String, rest: Substring)? {
        let t = s.drop(while: { $0 == " " })
        guard t.first == "(", let close = t.firstIndex(of: ")") else { return nil }
        return (String(t[t.index(after: t.startIndex)..<close]), t[t.index(after: close)...])
    }

    /// Dose, Glas oder Packung am Anfang („-Dose“, „cans“).
    private static func container(_ s: Substring) -> (unit: MeasureUnit, rest: Substring)? {
        var rest = s.drop(while: { $0 == " " || $0 == "-" })
        guard let found = readUnit(&rest), [.can, .jar, .pack].contains(found.unit) else { return nil }
        return (found.unit, rest)
    }

    private static let approximateWords: Set<String> = [
        "ca", "circa", "zirka", "etwa", "ungefähr", "rund", "gut", "knapp", "reichlich", "mindestens", "mind", "maximal", "max", "bis zu",
        "about", "approx", "approximately", "around", "roughly", "scant", "generous", "up to",
        "environ", "env", "à peu près", "aproximadamente", "aprox", "unos", "unas", "alrededor de", "cerca de", "cerca di", "approssimativamente",
        "ongeveer", "około", "ok", "mniej więcej", "~", "±", "≈"
    ]

    private static func isApproximate(_ text: String) -> Bool {
        approximateWords.contains(text.lowercased().trimmingCharacters(in: CharacterSet(charactersIn: ". ")))
    }

    /// „ca.“, „etwa“, „about“ … am Anfang, wenn danach eine Zahl kommt.
    private static func approximate(_ s: Substring) -> (word: String, rest: Substring)? {
        let t = s.drop(while: { $0 == " " })
        if let sign = t.first, "~±≈".contains(sign) { return ("ca.", t.dropFirst()) }
        var candidates: [(String, Substring)] = []
        let first = firstWord(t)
        if let word = first.0 {
            candidates.append((word, first.1))
            let second = firstWord(first.1)
            if let next = second.0 { candidates.insert((word + " " + next, second.1), at: 0) }
        }
        for (word, rest) in candidates {
            // „ca.500 g“
            if let digit = word.firstIndex(where: NumberReader.isNumeric), digit > word.startIndex, isApproximate(String(word[..<digit])), !word.contains(" ") {
                return (String(word[..<digit]), t.dropFirst(word.distance(from: word.startIndex, to: digit)))
            }
            if isApproximate(word), NumberReader.amount(rest) != nil { return (word, rest) }
        }
        return nil
    }

    /// Wörter zur Einheit: „gehäufter EL“, „große Dose“, „cucharadas colmadas“.
    private static let unitNotes: Set<String> = [
        "gehäufte", "gehäufter", "gehäuften", "gehäuft", "geh", "gestrichene", "gestrichener", "gestrichenen", "gestrichen", "gestr", "schwach", "leicht",
        "voll", "volle", "voller", "kleine", "kleiner", "kleines", "kl", "große", "großer", "großes", "grosse", "gr", "großzügige", "gute", "guter",
        "heaped", "heaping", "level", "rounded", "scant", "generous", "large", "small", "big", "bombée", "bombées", "rase", "rases", "petite", "petites", "grande",
        "grandes", "grosse", "grosses", "bonne", "bonnes", "petit", "gros", "colmada", "colmadas", "rasa", "rasas", "pequeña", "pequeñas", "colmo", "colmi", "raso", "rasi", "piccola",
        "piccole", "piccolo", "grandi", "cheia", "cheias", "pequena", "pequenas", "afgestreken", "volle", "grote", "czubata", "czubate", "płaska", "płaskie", "mała",
        "małe", "małej", "duża", "duże", "mały", "duży"
    ]

    private static func unitNote(_ s: Substring) -> (word: String, rest: Substring)? {
        let (word, rest) = firstWord(s)
        guard let w = word, unitNotes.contains(w.lowercased().trimmingCharacters(in: CharacterSet(charactersIn: ".,"))) else { return nil }
        return (w.trimmingCharacters(in: CharacterSet(charactersIn: ",")), rest)
    }

    /// Nach „x“ bzw. „×“ zwischen zwei Zahlen („2 x 400 g“, „2x400g“); sonst nil.
    private static func afterTimes(_ s: Substring) -> Substring? {
        let t = s.drop(while: { $0 == " " })
        guard let sign = t.first, "xX×*".contains(sign) else { return nil }
        let after = t.dropFirst().drop(while: { $0 == " " })
        guard let digit = after.first, NumberReader.isNumeric(digit) else { return nil }
        return after
    }

    private typealias UnitFound = (unit: MeasureUnit, factor: Double, localCup: Bool, butterOnly: Bool)

    private static func peekUnit(_ s: Substring) -> UnitFound? {
        var rest = s
        return readUnit(&rest)
    }

    /// Einheit am Anfang des Rests; bei Maßen wie „dag“ mit Umrechnung. `of`: Menge davor.
    private static func readUnit(_ s: inout Substring, of quantity: Double? = nil) -> UnitFound? {
        let trimmed = s.drop(while: { $0 == " " })
        let lower = trimmed.lowercased()
        // „250 gMehl“: Leerzeichen fehlt.
        if trimmed.startIndex == s.startIndex || quantity != nil {
            for (short, unit) in [("kg", MeasureUnit.kg), ("ml", .ml), ("g", .g), ("l", .l)] where trimmed.hasPrefix(short) {
                let name = trimmed.dropFirst(short.count)
                if name.first?.isUppercase ?? false, name.prefix(while: \.isLetter).count > 2, name.dropFirst().first?.isLowercase ?? false {
                    s = name
                    return (unit, 1, false, false)
                }
            }
        }
        if let match = MeasureUnit.phrases.first(where: { lower.hasPrefix($0.0 + " ") || lower == $0.0 }) {
            s = trimmed.dropFirst(match.0.count)
            return (match.1, 1, match.1 == .cup, false)
        }
        // Wort bis zu Leerzeichen, Klammer, Schrägstrich, Bindestrich („400g-Dose“, „400 g/14 oz“, „400 g)“).
        let end = trimmed.firstIndex(where: { " ()/+,;".contains($0) }) ?? trimmed.endIndex
        var word = trimmed[..<end]
        // „Dose/n“, „Dose(n)“
        for ending in ["/n", "/en", "/s", "(n)", "(en)", "(s)"] where trimmed[end...].hasPrefix(ending) {
            let after = trimmed[end...].dropFirst(ending.count)
            if after.first == " " || after.isEmpty { return known(word, after, &s, quantity) }
        }
        if let dash = word.firstIndex(of: "-") { word = word[..<dash] }
        return known(word, trimmed[word.endIndex...], &s, quantity)
    }

    private static func known(_ word: Substring, _ after: Substring, _ s: inout Substring, _ quantity: Double?) -> UnitFound? {
        let token = word.lowercased().trimmingCharacters(in: CharacterSet(charactersIn: ".,"))
        // „1 gr. Zwiebel“ ist eine große Zwiebel, kein Gramm.
        if token == "gr", word.hasSuffix("."), let q = quantity, q <= 4 { return nil }
        // Amerikanische Kürzel: „1 T“ Esslöffel, „1 t“ Teelöffel, „2 C“ Tassen; „1 P. Vanillezucker“ ist ein Päckchen. „2 c.“ heißt je nach
        // Sprache Tasse oder Löffel und bleibt wörtlich stehen.
        let short: [Substring: MeasureUnit] = ["T": .tbsp, "t": .tsp, "C": .cup, "P.": .pack]
        if let u = short[word], after.first == " " {
            s = after
            return (u, 1, false, false)
        }
        if let u = MeasureUnit.words[token] {
            s = after
            return (u, 1, u == .cup && !MeasureUnit.measuredCups.contains(token), false)
        }
        if let special = MeasureUnit.converted[token] {
            s = after
            return (special.unit, special.factor, false, false)
        }
        if token == "stick" || token == "sticks" {
            // Ein „stick“ Butter sind 4 oz.
            s = after
            return (.oz, 4, false, true)
        }
        return nil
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

    /// Sind „1.500“ und „1 500“ hier Tausender? „1.500 g“ ja, „1.500 kg“ und „0.125 l“ nein. Mit Leerzeichen nur vor g und ml,
    /// und nicht vor einem Gebinde („2 400 g cans tomatoes“ sind zwei Dosen).
    private static func isThousand(_ rest: Substring, spaced: Bool) -> Bool {
        var after = rest
        guard let found = readUnit(&after) else { return !spaced }
        guard [.g, .ml, .mg].contains(found.unit), found.factor == 1 else { return false }
        return !(spaced && container(after) != nil)
    }

    static func firstWord(_ s: Substring) -> (String?, Substring) {
        let t = s.drop(while: { $0 == " " })
        guard !t.isEmpty else { return (nil, t) }
        let end = t.firstIndex(where: { $0 == " " }) ?? t.endIndex
        return (String(t[t.startIndex..<end]), t[end...])
    }

    /// Schlüssel zum Zusammenzählen: klein, einfache Einzahl. Zusätze, die eine andere Ware bedeuten („glutenfrei“, „getrocknet“, „Dose“),
    /// gehören dazu; reine Zubereitung („fein gewürfelt“) und Verwendung („für die Form“) nicht.
    static func key(for name: String) -> String {
        let base = baseKey(for: name)
        let extra = additions(in: name).filter { matters($0, for: base) }.map { words($0).map(singular).joined(separator: " ") }
        return extra.isEmpty ? base : base + ", " + extra.sorted().joined(separator: ", ")
    }

    /// Schlüssel ohne jeden Zusatz (so wurden Gänge und Grundzutaten früher gemerkt).
    static func baseKey(for name: String) -> String {
        // Vage Zusätze gehören nicht zum Namen („etwas Feta nach Geschmack“ → „feta“).
        var t = removingVague(name.lowercased())
        if let r = t.range(of: "(") { t = String(t[..<r.lowerBound]) }
        t = pieces(t).first ?? t
        t = t.trimmingCharacters(in: .whitespaces)
        if t.isEmpty { t = name.lowercased() }
        let words = t.split(separator: " ").map(String.init)
        guard !words.isEmpty else { return t }
        var single = words.map(singular)
        // „ser feta“, „200 g sera feta“ und „queijo feta“ sind derselbe Käse wie „Feta“.
        if single.count > 1, cheeseWords.contains(single[0]), cheeseNames.contains(single[1]) { single.removeFirst() }
        return single.joined(separator: " ")
    }

    // MARK: Zusätze

    /// Zusätze einer Zutat: Text in Klammern und nach einem Komma („Mehl (Type 405), glutenfrei“ → „Type 405“, „glutenfrei“).
    static func additions(in name: String) -> [String] {
        var out: [String] = []
        var rest = Substring(name)
        var plain = ""
        while let open = rest.firstIndex(of: "(") {
            plain += rest[..<open]
            let close = rest[open...].firstIndex(of: ")") ?? rest.endIndex
            // „Zwiebel(n)“ ist nur eine Endung.
            let inner = String(rest[rest.index(after: open)..<close])
            if plain.last == " " || inner.count > 3 || hasDietShort(inner) { out.append(inner) }
            rest = close == rest.endIndex ? "" : rest[rest.index(after: close)...]
        }
        plain += rest
        out += pieces(plain).dropFirst()
        return out.map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
    }

    /// Am Komma trennen, aber nicht in „3,5 %“.
    static func pieces(_ text: String) -> [String] {
        var out = [""]
        let chars = Array(text)
        for (i, ch) in chars.enumerated() {
            let inNumber = ch == "," && i > 0 && i + 1 < chars.count && chars[i - 1].isNumber && chars[i + 1].isNumber
            if ch == ",", !inNumber { out.append("") } else { out[out.count - 1].append(ch) }
        }
        return out
    }

    private static func words(_ text: String) -> [String] {
        // „g.f.“ und „GF“ sind dasselbe.
        let plain = text.lowercased().replacingOccurrences(of: #"(?<![\p{L}\d])([gdl])\.\s?f(?![\p{L}\d])"#, with: "$1f", options: .regularExpression)
        return removingVague(plain).split(whereSeparator: { !$0.isLetter && !$0.isNumber && !"%-'’".contains($0) }).map(String.init)
    }

    /// „GF“, „DF“, „LF“: glutenfrei, milchfrei, laktosefrei. Als ganzes Wort immer eine andere Ware.
    private static let dietShorts: Set<String> = ["gf", "df", "lf"]

    private static func hasDietShort(_ text: String) -> Bool { words(text).contains { dietShorts.contains($0) } }

    /// Bedeutet der Zusatz eine andere Ware im Laden? Unbekannte Zusätze ja (lieber zwei Zeilen als eine falsche).
    static func matters(_ addition: String, for base: String) -> Bool {
        let words = Self.words(addition)
        if words.contains(where: { dietShorts.contains($0) }) { return true }
        guard let first = words.first, words.contains(where: { $0.count > 2 || $0.contains(where: \.isNumber) }) else { return false }
        // „für Allergiker glutenfrei“, „nach Wunsch laktosefrei“: Das ist immer eine andere Ware.
        if usage.contains(first) { return words.contains { word in otherGoods.contains { word.hasPrefix($0) } } }
        if words.contains(where: { $0.contains(where: \.isNumber) }) {
            // Sorte und Fettgehalt zählen, Gewichte je Stück nicht.
            return words.contains { $0.contains("%") || ["type", "typ", "tipo", "typu", "prozent", "percent"].contains($0) }
        }
        let isNut = nuts.contains { base.contains($0) }
        return !words.allSatisfy { word in
            if isNut, cuts.contains(where: { word.hasPrefix($0) }) { return false }
            return fillers.contains(word) || preparations.contains { word.hasPrefix($0) }
        }
    }

    private static let otherGoods = [
        "gluten", "glúten", "laktos", "lactos", "vegan", "vegetar", "végan", "végét", "zuckerfrei", "sugar-free", "dairy-free", "egg-free", "nut-free", "ohne", "without", "sans", "senza", "zonder",
        "bezgluten", "bezlaktoz", "suikervrij", "wegań"
    ]

    /// Beginnt der Zusatz so, sagt er nur, wofür oder wann („für die Form“, „plus mehr“, „or more“).
    private static let usage: Set<String> = [
        "für", "zum", "zur", "nach", "plus", "oder", "je", "ca", "etwa", "evtl", "eventuell", "optional", "ersatzweise", "alternativ", "davon",
        "for", "to", "or", "about", "each", "optionally", "divided",
        "pour", "ou", "environ", "facultatif", "facultative", "para", "opcional", "por", "per", "facoltativo", "oppure", "voor", "of", "optioneel",
        "selon", "au", "según", "al", "secondo", "segundo", "naar", "według", "wedle", "do", "lub", "opcjonalnie", "około", "à", "a", "o"
    ]

    /// Füllwörter in Zubereitungen („in feine Würfel“, „at room temperature“).
    private static let fillers: Set<String> = [
        "in", "und", "sehr", "fein", "feine", "feinen", "grob", "grobe", "groben", "klein", "kleine", "kleinen", "dünn", "dünne", "dünnen", "dick", "dicke", "groß", "große",
        "heiß", "heiße", "heißer", "abrieb", "hot", "juice", "zest", "chaud", "chaude", "jus", "zeste", "caliente", "zumo", "ralladura", "caldo", "succo", "scorza", "quente", "sumo", "raspa", "heet", "hete", "sap", "rasp", "sok", "skórka", "gorący", "gorącego", "gorąca", "frisch", "frische", "frischer", "frisches", "gut", "leicht", "reif", "reife", "reifer", "auf", "bei", "mit", "zimmertemperatur", "zimmerwarm", "weich", "weiche",
        "kalt", "kalte", "warm", "lauwarm", "flüssig", "größe", "mittelgroß", "mittelgroße", "ganz", "halbe", "hälfte", "hälften", "stücke", "stück", "scheiben", "ringe",
        "würfel", "streifen", "spalten", "röschen", "blättchen", "der", "die", "das", "den", "schale", "saft", "davon",
        "and", "finely", "coarsely", "roughly", "thinly", "thickly", "freshly", "fresh", "ripe", "at", "room", "temperature", "soft", "cold", "lightly", "well", "into",
        "cubes", "slices", "pieces", "strips", "rings", "large", "small", "medium", "size", "halves", "wedges", "florets", "very", "warm", "lukewarm",
        "en", "et", "les", "votre", "vos", "goût", "goûts", "dés", "cubes", "tranches", "morceaux", "rondelles", "finement", "grossièrement", "température", "ambiante", "mou", "mûre", "mûres", "mûr", "frais", "fraîche",
        "à", "très", "petits", "petites", "gros", "fines", "lamelles", "quartiers", "taille", "moyen", "moyenne",
        "y", "cubos", "dados", "trozos", "rodajas", "tiras", "láminas", "finamente", "temperatura", "ambiente", "maduro", "maduros", "madura", "maduras", "fresco", "fresca", "muy",
        "pequeños", "pequeñas", "tamaño", "fina", "fino", "finas", "finos", "gruesa", "grueso", "finemente", "talla", "taglia", "tamanho", "maat", "rozmiar", "s", "m", "l", "xl",
        "e", "a", "cubetti", "fette", "pezzi", "strisce", "rondelle", "fettine", "maturo", "maturi", "fresche", "freschi", "freddo", "morbido", "dadini", "sottili",
        "pedaços", "fatias", "rodelas", "maduras", "gelada", "mole", "bem",
        "in", "blokjes", "plakjes", "stukjes", "ringen", "reepjes", "fijn", "grof", "kamertemperatuur", "rijp", "rijpe", "vers", "verse", "kleine", "dunne", "zacht", "koud",
        "w", "i", "kostkę", "plasterki", "drobno", "grubo", "świeży", "świeża", "świeże", "dojrzałe", "dojrzały", "temperaturze", "pokojowej", "miękkie", "zimne", "kawałki", "paski"
    ]

    /// Anfänge von Zubereitungswörtern in acht Sprachen. Kein „gemahlen“, „getrocknet“, „geräuchert“: das ist andere Ware.
    private static let preparations = [
        "gehackt", "gewürfelt", "geschnitten", "geschält", "gepresst", "zerdrückt", "gerieben", "geraspelt", "gehobelt", "gewaschen", "geputzt", "entkernt", "halbiert",
        "geviertelt", "gezupft", "zerzupft", "geschmolzen", "zerlassen", "abgetropft", "abgespült", "verquirlt", "getrennt", "aufgetaut", "zerkleinert", "zerbröselt", "zerkrümelt",
        "gezupfte", "gesiebt", "steif", "feingehackt", "kleingeschnitten", "feingeschnitten", "angedrückt", "entsteint", "abgerieben", "ausgepresst", "vorgeheizt", "geteilt",
        "chopped", "diced", "sliced", "minced", "peeled", "crushed", "grated", "shredded", "washed", "rinsed", "drained", "halved", "quartered", "cored", "seeded", "deseeded",
        "melted", "softened", "beaten", "separated", "thawed", "trimmed", "cubed", "torn", "crumbled", "pressed", "juiced", "zested", "cut", "sifted", "julienned", "pitted", "divided",
        "haché", "émincé", "coupé", "épluché", "pelé", "râpé", "écrasé", "pressé", "lavé", "rincé", "égoutté", "fondu", "ramolli", "battu", "ciselé", "épépiné", "dénoyauté", "taillé", "détaillé", "tamisé",
        "picad", "cortad", "pelad", "rallad", "machacad", "lavad", "escurrid", "derretid", "batid", "trocead", "laminad", "tamizad", "exprimid", "prensad", "desmenuzad",
        "tritat", "tagliat", "sbucciat", "grattugiat", "schiacciat", "lavat", "scolat", "fus", "sbattut", "affettat", "pelat", "ammorbidit", "setacciat", "spremut", "sminuzzat",
        "descascad", "ralad", "esmagad", "escorrid", "amolecid", "peneirad", "espremid", "fatiad",
        "gehakt", "gesneden", "geschild", "geperst", "geraspt", "gewassen", "uitgelekt", "gesmolten", "geklopt", "gesnipperd", "fijngesnipperd", "fijngehakt", "gehalveerd", "verkruimeld", "gezeefd",
        "posiekan", "pokrojon", "obran", "starte", "starta", "starty", "wyciśnięt", "umyt", "odsączon", "roztopion", "roztrzepan", "pokruszon", "przesian", "zmiażdżon", "krojon"
    ]

    /// Gibt es im Laden fertig zerkleinert zu kaufen: Hier ist „gehackt“ eine andere Ware.
    private static let nuts = [
        "nuss", "nüsse", "mandel", "pistazie", "nut", "almond", "pecan", "pistachio", "noix", "noisette", "amande", "pistache", "nuez", "nuec", "avellana", "almendra", "pistacho",
        "noci", "noce", "nocciol", "mandorl", "pistacchi", "noz", "nozes", "avelã", "amêndoa", "noot", "noten", "amandel", "orzech", "migdał", "schokolade", "chocolate", "chocolat", "cioccolat", "chocola", "czekolad"
    ]
    private static let cuts = [
        "gehackt", "gerieben", "gehobelt", "geraspelt", "gestiftelt", "chopped", "grated", "sliced", "slivered", "haché", "râpé", "effilé", "picad", "rallad", "laminad", "tritat", "grattugiat",
        "ralad", "gehakt", "geraspt", "posiekan", "starte", "starta"
    ]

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
    /// Menge, bei einer Spanne der obere Wert.
    var quantity: Double?
    var unit: MeasureUnit?
    /// Titel der Rezepte, aus denen die Zeile kommt.
    var recipes: [String]
    /// Teile, die nicht addiert werden konnten (andere Einheit, vage) → „prüfen“.
    var unmerged: [String]
    var aisle: Aisle
    /// Teilmengen je Rezept in der Einheit der Zeile („3 Zitronen“ → 2 · Pasta, 1 · Ofenfeta); Menge nil = ohne feste Menge.
    var parts: [ShoppingPart] = []
    /// Unterer Wert, wenn eine Spanne dabei ist („2–3“).
    var lower: Double?
    /// „ca.“, wenn eine der Mengen ungefähr ist.
    var approx: String?
    /// Größe je Gebinde („2 Dosen Tomaten (je 400 g)“).
    var size: PackSize?
    /// Zusätze, die im Namen nicht stehen („fein gewürfelt“).
    var note: String?
    var localCup = false
    /// Sprache des Rezepts, aus dem die Zeile kommt.
    var language: String?

    /// Die Menge als Zutatenzeile (für Anzeige und Umrechnung).
    var amountLine: IngredientLine {
        IngredientLine(quantity: quantity, unit: unit, name: name, raw: name, confident: true, lower: lower, approx: approx, size: size, localCup: localCup, language: language)
    }
}

/// Anteil eines Rezepts an einer zusammengezählten Zeile der Einkaufsliste.
struct ShoppingPart: Equatable, Sendable {
    var recipe: String
    var quantity: Double?
    /// Unterer Wert einer Spanne.
    var lower: Double?
}

enum ShoppingMerger {
    /// Eine Zutat mit ihrer Herkunft.
    struct Item: Sendable {
        var line: IngredientLine
        var recipe: String
    }

    /// Zählt gleiche Zutaten zusammen. Gleiche Einheit → Summe in dieser Einheit; andere Einheit derselben Art →
    /// Summe in der Grundeinheit (g/ml), groß genug als kg/l; Stück-Einheiten nur bei gleicher Einheit, Gebinde nur bei gleicher Größe.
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
        // „1 Msp.“ steht im Rezept wörtlich; auf dem Einkaufszettel reicht „1 Prise“.
        if line.unit == nil, line.afterUnit?.lowercased().hasPrefix("m") ?? false, line.quantity != nil {
            var out = line
            out.unit = .pinch
            out.afterUnit = nil
            return out
        }
        guard line.unit == nil, line.quantity != nil, let name = IngredientParser.garlicCloves[IngredientParser.baseKey(for: line.name)] else { return line }
        var out = line
        out.unit = .clove
        let tail = IngredientParser.pieces(line.name).dropFirst().joined(separator: ",")
        out.name = tail.isEmpty ? name : name + "," + tail
        return out
    }

    /// Steht diese Zutat eines Rezepts in der Zeile mit dem Schlüssel `id`? Ohne Menge hängt sie an der Zeile mit Menge.
    static func gehoert(_ line: IngredientLine, zu id: String) -> Bool {
        let line = normalized(line)
        let art = bucket(line)
        return id == line.key + "|" + art || (art == "none" && id.hasPrefix(line.key + "|"))
    }

    private static func bucket(_ line: IngredientLine) -> String {
        guard line.quantity != nil else { return "none" }
        guard let unit = line.unit else { return "count" }
        if let size = line.size { return "count-\(unit.rawValue)-\(Quantity.format(size.value * (size.unit.toBase ?? 1), locale: Locale(identifier: "en_US_POSIX")))\(size.unit.kind == .mass ? "g" : "ml")" }
        if line.localCup { return "count-cup" }
        switch unit.kind {
        case .mass: return "mass"
        case .volume: return "volume"
        case .count: return "count-\(unit.rawValue)"
        }
    }

    private static func mergeGroup(key: String, _ group: [Item]) -> [ShoppingLine] {
        // Nach Einheitenart trennen: Masse, Volumen, je Stück-Einheit und Größe, ohne Einheit (Anzahl), ohne Menge.
        var buckets: [String: [Item]] = [:]
        var bucketOrder: [String] = []
        for item in group {
            let b = bucket(item.line)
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
                let names = noneItems.map(\.line)
                lines.append(ShoppingLine(
                    id: "\(key)|none", name: displayName(names, total: nil), quantity: nil, unit: nil,
                    recipes: unique(noneItems.map(\.recipe)),
                    unmerged: noneItems.filter { !$0.line.confident }.map(\.line.raw),
                    aisle: Aisle.classify(first),
                    parts: unique(noneItems.map(\.recipe)).map { ShoppingPart(recipe: $0, quantity: nil) },
                    note: note(names), language: first.language))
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
        let kind = items.first?.line.unit?.kind ?? .mass
        var unit = units.first
        if units.count > 1 {
            // Verschiedene Einheiten derselben Art → Grundeinheit; nur Löffel bleiben Löffel („1 EL + 1 TL“ = 4 TL).
            let base = items.reduce(0.0) { $0 + ($1.line.quantity ?? 0) * ($1.line.unit?.toBase ?? 1) }
            unit = units.isSubset(of: [.tsp, .tbsp]) ? spoon(base) : bestUnit(base: base, kind: kind).1
        }
        func total(_ value: (IngredientLine) -> Double?) -> Double {
            items.reduce(0.0) { $0 + convert(value($1.line) ?? 0, from: $1.line.unit, to: unit) }
        }
        if let u = unit, u == .g || u == .ml, total({ $0.quantity }) >= 1000 { unit = u == .g ? .kg : .l }
        let quantity = total { $0.quantity }
        let hasRange = items.contains { $0.line.lower != nil }
        let lines = items.map(\.line)
        return ShoppingLine(
            id: "\(key)|\(bucket)", name: displayName(lines, total: quantity), quantity: quantity, unit: unit,
            recipes: unique(items.map(\.recipe)),
            unmerged: lines.filter { !$0.confident }.map(\.raw),
            aisle: Aisle.classify(lines[0]),
            parts: parts(items, unit: unit),
            lower: hasRange ? total { $0.lower ?? $0.quantity } : nil,
            approx: items.count == 1 ? lines[0].approx : lines.compactMap(\.approx).first.map { _ in T("amount.about", in: lines[0].language) },
            size: lines[0].size,
            note: note(lines),
            localCup: lines[0].localCup,
            language: lines[0].language)
    }

    /// Teilmengen je Rezept, umgerechnet in die Einheit der Summe (gleiches Rezept zweimal geplant → zusammengezählt).
    static func parts(_ items: [Item], unit: MeasureUnit?) -> [ShoppingPart] {
        var result: [ShoppingPart] = []
        for item in items {
            let amount = item.line.quantity.map { convert($0, from: item.line.unit, to: unit) }
            let low = item.line.lower.map { convert($0, from: item.line.unit, to: unit) }
            if let i = result.firstIndex(where: { $0.recipe == item.recipe }) {
                if low != nil || result[i].lower != nil {
                    result[i].lower = (result[i].lower ?? result[i].quantity ?? 0) + (low ?? amount ?? 0)
                }
                if let amount { result[i].quantity = (result[i].quantity ?? 0) + amount }
            } else {
                result.append(ShoppingPart(recipe: item.recipe, quantity: amount, lower: low))
            }
        }
        return result
    }

    /// Menge von einer Einheit in eine andere derselben Art (g → kg, EL → ml); sonst unverändert.
    static func convert(_ value: Double, from: MeasureUnit?, to: MeasureUnit?) -> Double {
        guard from != to, let a = from?.toBase, let b = to?.toBase, b > 0 else { return value }
        return value * a / b
    }

    /// EL, wenn es halbe oder ganze werden, sonst TL.
    private static func spoon(_ ml: Double) -> MeasureUnit {
        let halves = ml / 7.5
        return abs(halves - halves.rounded()) < 0.01 ? .tbsp : .tsp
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

    /// Name für den Einkauf ohne reine Zubereitung nach dem Komma („Zwiebel, fein gewürfelt“ → „Zwiebel“). Zusätze, die eine andere Ware
    /// bedeuten („Mehl, glutenfrei“), und Zusätze mit Zahlen bleiben. Was wegfällt, steht in `note`.
    static func shoppingName(_ name: String) -> String {
        let split = splitName(name)
        return split.dropped.isEmpty ? name : split.kept
    }

    private static func splitName(_ name: String) -> (kept: String, dropped: [String]) {
        let pieces = IngredientParser.pieces(name)
        guard pieces.count > 1, let head = pieces.first?.trimmingCharacters(in: .whitespaces), !head.isEmpty else { return (name, []) }
        let base = IngredientParser.baseKey(for: name)
        var kept = [head]
        var dropped: [String] = []
        for piece in pieces.dropFirst() {
            let text = piece.trimmingCharacters(in: .whitespaces)
            guard !text.isEmpty else { continue }
            if text.contains(where: { $0.isNumber }) || IngredientParser.matters(text, for: base) { kept.append(text) } else { dropped.append(text) }
        }
        return (kept.joined(separator: ", "), dropped)
    }

    /// Alle Zusätze, die der Name auf der Liste nicht zeigt, je einmal („fein gewürfelt · in Ringen“).
    private static func note(_ lines: [IngredientLine]) -> String? {
        let all = unique(lines.map { splitName($0.name).dropped.joined(separator: ", ") }.filter { !$0.isEmpty })
        return all.isEmpty ? nil : all.joined(separator: " · ")
    }

    private static func unique(_ list: [String]) -> [String] {
        var seen = Set<String>()
        return list.filter { seen.insert($0).inserted }
    }

    static func formatted(_ line: ShoppingLine) -> String {
        guard line.quantity != nil else { return line.name }
        return Quantity.text(line.amountLine) + " " + line.name + Quantity.size(line.amountLine)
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
            if abs(frac - 0.125) < 0.005 { return whole == 0 ? "⅛" : "\(Int(whole)) ⅛" }
        }
        if abs(frac) < 0.01 || abs(frac - 1) < 0.01 { return "\(Int(value.rounded()))" }
        let digits = value >= 100 ? 0 : (value >= 10 ? 1 : 2)
        return value.formatted(.number.precision(.fractionLength(0...digits)).locale(locale))
    }

    /// „2–3“, sonst nur die Menge.
    static func range(_ lower: Double?, _ upper: Double) -> String {
        guard let lower else { return format(upper) }
        let low = format(lower), high = format(upper)
        return low == high ? high : low + "–" + high
    }

    /// Menge mit Einheit und allem, was dazugehört: „ca. 500 g“, „2–3“, „1 gehäufter EL“, „8 EL“.
    static func text(_ line: IngredientLine) -> String {
        guard let q = line.quantity else { return "" }
        return [line.approx, range(line.lower, q), line.beforeUnit, line.unit?.label(for: q, in: line.language), line.afterUnit]
            .compactMap { $0 }.joined(separator: " ")
    }

    /// „je 400 g“ ab zwei Gebinden, sonst „400 g“.
    static func each(_ size: String, count: Double, language: String?) -> String {
        count > 1 ? T("amount.each", in: language).replacingOccurrences(of: "%@", with: size) : size
    }

    /// „ (je 400 g)“ bzw. bei einem einzelnen Gebinde „ (400 g)“ hinter dem Namen; ebenso die zweite Angabe derselben Menge „ (60 g)“.
    static func size(_ line: IngredientLine) -> String {
        if let also = line.also { return " (" + also.label(in: line.language) + ")" }
        guard let size = line.size else { return "" }
        return " (" + each(size.label(in: line.language), count: line.quantity ?? 1, language: line.language) + ")"
    }
}

/// Umrechnung metrisch ↔ US für die Rezeptansicht.
enum UnitSystem: String, CaseIterable, Sendable {
    case metric, us

    /// Rechnet eine Zeile in das gewählte System um. Löffel und Stück bleiben, wie sie sind.
    static func convert(_ line: IngredientLine, to system: UnitSystem) -> IngredientLine {
        guard let q = line.quantity, let u = line.unit, let factor = u.toBase, !line.localCup else { return line }
        var out = line
        // Steht die Menge schon in beiden Maßen da („2 cups (480 ml)“), gilt die Angabe des Rezepts.
        if let also = line.also, let base = also.unit.toBase, isMetric(also.unit) != isMetric(u), !spoons.contains(u) {
            guard isMetric(also.unit) == (system == .metric) else { return line }
            out.lower = line.lower.map { $0 / q * also.value }
            out.quantity = also.value
            out.unit = also.unit
            out.also = nil
            if also.value * base >= 1000, also.unit == .g || also.unit == .ml { return scaleUp(out) }
            return out
        }
        func set(_ unit: MeasureUnit, _ value: (Double) -> Double) {
            out.unit = unit
            out.quantity = value(q)
            out.lower = line.lower.map(value)
        }
        switch (system, u) {
        // „0,1 g Safran“ wären „0 oz“: So kleine Mengen bleiben in Gramm.
        case (.us, .g) where q * factor < 3, (.us, .mg) where q * factor < 3:
            break
        case (.us, .kg) where q * factor < 3:
            set(.g) { $0 * factor }
        case (.us, .g), (.us, .kg), (.us, .mg):
            let unit: MeasureUnit = q * factor >= 453.59237 ? .lb : .oz
            set(unit) { $0 * factor / unit.toBase! }
        case (.us, .ml), (.us, .l), (.us, .cl), (.us, .dl):
            let ml = q * factor
            if ml >= 59 {
                set(.cup) { kitchen($0 * factor / MeasureUnit.cup.toBase!) }
            } else if ml >= 14 {
                set(.tbsp) { kitchen($0 * factor / MeasureUnit.tbsp.toBase!) }
            } else {
                set(.tsp) { kitchen($0 * factor / MeasureUnit.tsp.toBase!) }
            }
        case (.metric, .oz), (.metric, .lb):
            if q * factor >= 1000 { set(.kg) { $0 * factor / 1000 } } else { set(.g) { visible(($0 * factor).rounded(), exact: $0 * factor) } }
        case (.metric, .cup), (.metric, .floz):
            if q * factor >= 1000 { set(.l) { $0 * factor / 1000 } } else { set(.ml) { visible(($0 * factor / 5).rounded() * 5, exact: $0 * factor) } }
        // Auf wenige Portionen verkleinert: „0,1 kg“ für zwölf wären für eine „0 kg“.
        case (.metric, .kg) where q * factor < 100:
            set(.g) { $0 * factor }
        case (.metric, .l) where q * factor < 100:
            set(.ml) { $0 * factor }
        default:
            break
        }
        return out
    }

    /// Eine kleine Menge wird nie auf 0 gerundet: Die Zutat gehört ins Rezept.
    private static func visible(_ rounded: Double, exact: Double) -> Double {
        if rounded > 0 { return rounded }
        return exact >= 1 ? exact.rounded() : exact
    }

    private static let spoons: Set<MeasureUnit> = [.tsp, .tbsp]

    private static func isMetric(_ unit: MeasureUnit) -> Bool { [.g, .kg, .mg, .ml, .l, .cl, .dl].contains(unit) }

    private static func scaleUp(_ line: IngredientLine) -> IngredientLine {
        var out = line
        out.unit = line.unit == .g ? .kg : .l
        out.quantity = line.quantity.map { $0 / 1000 }
        out.lower = line.lower.map { $0 / 1000 }
        return out
    }

    /// Auf das, was ein Messbecher zeigt: „8,45 cups“ → 8 ½.
    private static func kitchen(_ value: Double) -> Double {
        let whole = value.rounded(.down)
        let steps = [0, 0.25, 1.0 / 3, 0.5, 2.0 / 3, 0.75, 1] + (whole == 0 ? [0.125] : [])
        let part = steps.min { abs($0 - (value - whole)) < abs($1 - (value - whole)) } ?? 0
        return whole + part == 0 ? value : whole + part
    }
}
