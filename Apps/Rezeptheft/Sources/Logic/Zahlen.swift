import Foundation

/// Die einzige Stelle, die Zahlen aus Rezepttexten liest: für Mengen (`IngredientParser`), Zeiten (`StepTimes`) und Portionen
/// (`RecipeReader`). Versteht „1“, „1,5“, „1.500“, „1 500“, „½“, „1½“, „1 1/2“, „1-1/2“, „1⁄2“, Spannen („2–3“, „2 bis 3“) und
/// Zahlwörter in acht Sprachen. Was eine Zahl sein könnte, aber nicht sicher zu lesen ist („1OO“, „10/12“), kommt mit `sure == false` zurück.
enum NumberReader {
    struct Amount: Equatable, Sendable {
        /// Zahl, bei einer Spanne der obere Wert.
        var value: Double
        /// Unterer Wert einer Spanne („2–3“ → 2).
        var lower: Double?
        var sure = true
    }

    static let fractions: [Character: Double] = [
        "½": 0.5, "⅓": 1.0 / 3, "⅔": 2.0 / 3, "¼": 0.25, "¾": 0.75, "⅕": 0.2, "⅖": 0.4, "⅗": 0.6, "⅘": 0.8, "⅙": 1.0 / 6, "⅚": 5.0 / 6,
        "⅛": 0.125, "⅜": 0.375, "⅝": 0.625, "⅞": 0.875
    ]

    static func isDigit(_ ch: Character) -> Bool { ch >= "0" && ch <= "9" }

    /// Beginnt hier eine Zahl aus Ziffern oder Bruchzeichen?
    static func isNumeric(_ ch: Character) -> Bool { isDigit(ch) || fractions[ch] != nil }

    static func hasNumber(_ text: String) -> Bool { normalized(text).contains(where: isNumeric) }

    // MARK: Schreibweisen angleichen

    private static let small: [Character: Character] = [
        "⁰": "0", "¹": "1", "²": "2", "³": "3", "⁴": "4", "⁵": "5", "⁶": "6", "⁷": "7", "⁸": "8", "⁹": "9",
        "₀": "0", "₁": "1", "₂": "2", "₃": "3", "₄": "4", "₅": "5", "₆": "6", "₇": "7", "₈": "8", "₉": "9"
    ]

    /// Andere Bruchstriche, schmale Leerzeichen und Minuszeichen angleichen. Jedes Zeichen bleibt ein Zeichen.
    static func normalized(_ text: String) -> String {
        var out = text.map { ch -> Character in
            switch ch {
            case "\u{2044}", "\u{2215}", "／": return "/"
            case "\u{00A0}", "\u{2009}", "\u{202F}", "\u{2007}", "\u{2002}", "\u{2003}", "\u{200A}", "\u{2005}", "\u{2006}", "\t": return " "
            case "−", "‑", "‐", "‒": return "-"
            default: return ch
            }
        }
        // „¹⁄₂“: hoch- und tiefgestellte Ziffern nur neben einem Bruchstrich.
        for slash in out.indices where out[slash] == "/" {
            var left = slash - 1
            while left >= 0, let digit = small[out[left]] { out[left] = digit; left -= 1 }
            var right = slash + 1
            while right < out.count, let digit = small[out[right]] { out[right] = digit; right += 1 }
        }
        return String(out)
    }

    // MARK: Zahlwörter

    private static func table(_ text: String) -> [String: Double] {
        var out: [String: Double] = [:]
        for line in text.split(separator: "\n") {
            let parts = line.split(separator: " ").map(String.init)
            guard let value = parts.first.flatMap(Double.init) else { continue }
            for word in parts.dropFirst() { out[word] = value }
        }
        return out
    }

    /// Ganze Zahlen (Deutsch, Englisch, Französisch, Spanisch, Italienisch, Portugiesisch, Niederländisch, Polnisch).
    /// „once“ (spanisch elf) fehlt: Auf Englisch heißt es „sobald“.
    static let whole: [String: Double] = table("""
        1 ein eine einen einem einer eines eins a an one un une uno una um uma een één jeden jedna jedną jedno
        2 zwei zwo zweier two deux dos due dois duas twee dwa dwie dwóch
        3 drei three trois tres tre três drie trzy
        4 vier four quatre cuatro quattro quatro cztery
        5 fünf five cinq cinco cinque vijf pięć
        6 sechs six seis sei zes sześć
        7 sieben seven sept siete sette sete zeven siedem
        8 acht eight huit ocho otto oito osiem
        9 neun nine neuf nueve nove negen dziewięć
        10 zehn ten dix diez dieci dez tien dziesięć
        11 elf eleven onze undici jedenaście
        12 zwölf twelve douze doce dodici doze twaalf dwanaście
        15 fünfzehn fifteen quinze quince quindici vijftien piętnaście
        18 achtzehn eighteen dieciocho diciotto dezoito achttien osiemnaście
        20 zwanzig twenty vingt veinte venti vinte twintig dwadzieścia
        25 fünfundzwanzig veinticinco venticinque vijfentwintig
        30 dreißig dreissig thirty trente treinta trenta trinta dertig trzydzieści
        35 fünfunddreißig trentacinque vijfendertig
        40 vierzig forty quarante cuarenta quaranta quarenta veertig czterdzieści
        45 fünfundvierzig quarantacinque vijfenveertig
        50 fünfzig fifty cinquante cincuenta cinquanta cinquenta vijftig pięćdziesiąt
        60 sechzig sixty soixante sesenta sessanta sessenta zestig sześćdziesiąt
        90 neunzig ninety noventa novanta negentig dziewięćdziesiąt
        """)

    /// Ein Wort, das schon einen Bruch enthält.
    private static let mixed: [String: Double] = table("""
        0.75 dreiviertel driekwart
        1.25 eineinviertel
        1.5 anderthalb eineinhalb einundeinhalb anderhalf anderhalve półtora półtorej
        2.5 zweieinhalb zweiundeinhalb tweeënhalf tweeëneenhalf
        3.5 dreieinhalb dreiundeinhalb drieënhalf drieëneenhalf
        4.5 viereinhalb vierundeinhalb vierenhalf
        """)

    private static let halves: Set<String> = [
        "halb", "halbe", "halben", "halber", "halbes", "halbem", "half", "demi", "demie", "media", "medio", "mezza", "mezzo", "mezz", "meia",
        "meio", "halve", "pół", "połowa", "połowę", "połowy"
    ]
    private static let quarters: Set<String> = [
        "viertel", "quarter", "quarters", "quart", "quarts", "cuarto", "cuartos", "quarto", "quarti", "quartos", "kwart", "czwarta", "czwarte"
    ]
    private static let thirds: Set<String> = [
        "drittel", "third", "thirds", "tiers", "tercio", "tercios", "terzo", "terzi", "terço", "terços", "derde", "trzecia", "trzecie"
    ]
    private static let eighths: Set<String> = ["achtel", "eighth", "eighths"]
    /// Stehen auch ohne „ein“ für ein Viertel („Viertel Liter“, „quarter cup“).
    private static let bareQuarters: Set<String> = ["viertel", "quarter", "ćwierć"]
    /// Nur diese auch nach einer Ziffer („3 Viertel“): „3 quarts“ sind auf Englisch ein Maß.
    private static let germanParts: [String: Double] = ["viertel": 4, "drittel": 3, "achtel": 8]

    private static let ands: Set<String> = ["und", "and", "et", "y", "e", "en", "i", "&"]
    private static let ones: Set<String> = ["a", "an", "ein", "eine", "einen", "een", "un", "una", "uma", "um"]

    /// Wort (nur Buchstaben) am Anfang; `rest` beginnt direkt dahinter.
    static func word(_ s: Substring) -> (text: String, rest: Substring)? {
        let t = s.drop(while: { $0 == " " })
        if t.first == "&" { return ("&", t.dropFirst()) }
        let end = t.firstIndex(where: { !$0.isLetter }) ?? t.endIndex
        guard end > t.startIndex else { return nil }
        return (t[..<end].lowercased(), t[end...])
    }

    /// Nach „half“, „demi“, „mezz“: „a“, „an“, Bindestrich oder Apostroph überspringen. nil = gehört zu einem Namen („half-and-half“).
    private static func afterHalf(_ word: String, _ rest: Substring) -> Substring? {
        if let next = rest.first, "-'’".contains(next) {
            let after = rest.dropFirst()
            guard let following = Self.word(after), after.first != " ", !ands.contains(following.text),
                  !["glace", "sel", "écrémé", "fat"].contains(following.text) else { return nil }
            return after
        }
        guard word == "half" else { return rest }
        guard let next = Self.word(rest) else { return rest }
        if ands.contains(next.text) { return nil }
        if next.text == "of", let article = Self.word(next.rest), ["a", "an"].contains(article.text) { return article.rest }
        return next.text == "a" || next.text == "an" ? next.rest : rest
    }

    private static func fromWords(_ s: Substring) -> (value: Double, rest: Substring)? {
        guard let first = word(s) else { return nil }
        if let value = mixed[first.text] { return isWordEnd(first.rest) ? (value, first.rest) : nil }
        if halves.contains(first.text) { return afterHalf(first.text, first.rest).map { (0.5, $0) } }
        if bareQuarters.contains(first.text), isWordEnd(first.rest) { return (0.25, skipOf(first.rest)) }
        guard let value = whole[first.text] else { return nil }
        // „un'ora“, „un’ora“
        if let next = first.rest.first, "'’".contains(next) { return first.text == "un" ? (1, first.rest.dropFirst()) : nil }
        // „twenty-five“, „vingt-cinq“, „treinta y cinco“, „trzydzieści pięć“
        if value >= 20 {
            var after = first.rest
            if after.first == "-" { after = after.dropFirst() }
            else if let link = word(after), ["y", "e", "et"].contains(link.text) { after = link.rest }
            if let unit = word(after), let small = Self.whole[unit.text], small < 10, !ones.contains(unit.text) { return (value + small, unit.rest) }
        }
        // „three-quarters of an hour“
        if first.rest.first == "-", let part = word(first.rest.dropFirst()), isWordEnd(part.rest) {
            for (set, whole) in [(quarters, 4.0), (thirds, 3.0), (eighths, 8.0)] where set.contains(part.text) && value < whole {
                return (value / whole, skipOf(part.rest))
            }
        }
        guard isWordEnd(first.rest) else { return nil }
        if let part = word(first.rest) {
            if value == 1, halves.contains(part.text) { return afterHalf(part.text, part.rest).map { (0.5, $0) } }
            // „one quart“ ist auf Englisch ein Maß, „un quart“ auf Französisch ein Viertel.
            let isMeasure = part.text.hasPrefix("quart") && part.text.count <= 6 && ["a", "one", "two", "three"].contains(first.text) && part.text != "quarto"
            for (set, whole) in [(quarters, 4.0), (thirds, 3.0), (eighths, 8.0)] where set.contains(part.text) && value < whole && !isMeasure {
                return (value / whole, skipOf(part.rest))
            }
        }
        return (value, first.rest)
    }

    /// „a quarter of a cup“ → hinter „of a“.
    private static func skipOf(_ s: Substring) -> Substring {
        guard let of = word(s), of.text == "of", let article = word(of.rest), ["a", "an"].contains(article.text) else { return s }
        return article.rest
    }

    private static func isWordEnd(_ rest: Substring) -> Bool { rest.first.map { !$0.isNumber && !"-'’".contains($0) } ?? true }

    /// Ganze Zahl aus einem einzelnen Wort oder aus Ziffern („vier“, „4“).
    static func integer(_ word: String) -> Int? { Int(word) ?? whole[word.lowercased()].map { Int($0) } }

    // MARK: Ziffern

    /// `thousands`: Steht nach der Zahl etwas, bei dem „1.500“ und „1 500“ Tausender sind? (`spaced`: mit Leerzeichen geschrieben)
    typealias Grouping = (_ rest: Substring, _ spaced: Bool) -> Bool

    private static func digits(_ s: Substring) -> Substring { s.prefix(while: isDigit) }

    /// „1OO“, „l00“, „5O“: Buchstaben, die die Texterkennung mit Ziffern verwechselt. „1l“ und „10l“ sind Liter.
    private static func misread(_ s: Substring) -> Substring? {
        let token = s.prefix(while: { isDigit($0) || "OoIl|".contains($0) || ($0 == "," || $0 == ".") })
            .reversed().drop(while: { $0 == "." || $0 == "," })
        let text = String(token.reversed())
        guard text.contains(where: isDigit), text.contains(where: { "OoIl|".contains($0) }) else { return nil }
        let rest = s.dropFirst(text.count)
        if let next = rest.first, next.isLetter || next.isNumber { return nil }
        if text.last == "l", text.dropLast().allSatisfy({ isDigit($0) || $0 == "." || $0 == "," }) { return nil }
        return rest
    }

    /// Brüche, die in Rezepten wirklich als Bruch gemeint sind (½, ⅓, ⅔, ¼, ¾, ⅛ …).
    private static func isCookingFraction(_ num: Double, _ den: Double) -> Bool {
        switch den {
        case 2, 5, 6, 16: return num == 1
        case 3, 4: return num == 1 || num == den - 1
        case 8: return [1, 3, 5, 7].contains(num)
        default: return false
        }
    }

    /// „8/10“, „2/3“ als Spanne gelesen (für Minuten: „8/10 minuti“ sind acht bis zehn). nil = keine zwei ganzen Zahlen mit Schrägstrich.
    static func slashRange(_ s: Substring) -> (lower: Double, upper: Double, rest: Substring)? {
        let above = digits(s)
        guard !above.isEmpty, s[above.endIndex...].first == "/" else { return nil }
        let below = digits(s[above.endIndex...].dropFirst())
        let rest = s[below.endIndex...]
        guard !below.isEmpty, let low = Double(above), let high = Double(below), low > 0, high > low, rest.first != "/" else { return nil }
        return (low, high, rest)
    }

    private static func fromDigits(_ s: Substring, _ grouping: Grouping) -> (value: Double, rest: Substring, sure: Bool)? {
        if let rest = misread(s) {
            let plain = s[..<rest.startIndex].map { "Oo".contains($0) ? "0" : ("Il|".contains($0) ? "1" : ($0 == "," ? "." : $0)) }
            return (Double(String(plain)) ?? 0, rest, false)
        }
        guard let first = s.first else { return nil }
        if let part = fractions[first] { return (part, s.dropFirst(), true) }
        guard isDigit(first) else { return nil }
        let head = digits(s)
        var rest = s[head.endIndex...]
        guard head.count <= 7, var value = Double(head) else { return nil }
        // Bruch „1/2“
        if rest.first == "/", let next = rest.dropFirst().first, isDigit(next) {
            let below = digits(rest.dropFirst())
            let after = s[below.endIndex...]
            let den = Double(below) ?? 0
            // „4/5 cucchiai“, „8/10 Tomaten“ meinen meist „4 bis 5“: kein Bruch, sondern nachfragen.
            guard isCookingFraction(value, den), after.first != "/" else { return (value, after, false) }
            return (value / den, after, true)
        }
        var isWhole = true
        if let mark = rest.first, ".,'’".contains(mark) {
            let tail = digits(rest.dropFirst())
            if !tail.isEmpty {
                let after = s[tail.endIndex...]
                if let again = after.first, again == mark, digits(after.dropFirst()).count == 3, tail.count == 3 {
                    // „1.250.000“ kommt in keinem Rezept vor.
                    return (value, after, false)
                }
                let isThousand = tail.count == 3 && head.count <= 3 && first != "0"
                if "'’".contains(mark) {
                    guard isThousand else { return (value, rest, true) }
                    value = value * 1000 + (Double(tail) ?? 0)
                } else if isThousand && grouping(after, false) {
                    value = value * 1000 + (Double(tail) ?? 0)
                } else {
                    value = Double(head + "." + tail) ?? value
                    isWhole = false
                }
                rest = after
                if !isWhole { return (value, rest, true) }
            }
        }
        if first == "0", value == 0 || head.count > 1 { return (value, rest, false) }
        return finishWhole(value, rest, grouping)
    }

    /// Nach einer ganzen Zahl: „1 500 g“, „1 ½“, „1½“, „1 1/2“, „1-1/2“, „1 und 1/2“, „2 and a half“, „3 Viertel“.
    private static func finishWhole(_ value: Double, _ rest: Substring, _ grouping: Grouping) -> (value: Double, rest: Substring, sure: Bool) {
        let gap = rest.drop(while: { $0 == " " })
        if gap.startIndex != rest.startIndex, value >= 1, value < 100 {
            let tail = digits(gap)
            if tail.count == 3, let low = Double(tail), grouping(gap[tail.endIndex...], true) { return (value * 1000 + low, gap[tail.endIndex...], true) }
        }
        if let part = properFraction(gap) { return (value + part.value, part.rest, true) }
        // „1-1/2 cups“ (amerikanisch) sind anderthalb.
        if rest.first == "-", let part = properFraction(rest.dropFirst()) { return (value + part.value, part.rest, true) }
        if let next = word(rest), let whole = germanParts[next.text], value < whole, isWordEnd(next.rest) { return (value / whole, next.rest, true) }
        if let more = andHalf(rest) { return (value + more.value, more.rest, true) }
        return (value, rest, true)
    }

    /// „½“ oder „1/2“ (kleiner als eins) direkt am Anfang.
    private static func properFraction(_ s: Substring) -> (value: Double, rest: Substring)? {
        guard let first = s.first else { return nil }
        if let part = fractions[first] { return (part, s.dropFirst()) }
        let above = digits(s)
        guard !above.isEmpty, s[above.endIndex...].first == "/" else { return nil }
        let below = digits(s[above.endIndex...].dropFirst())
        guard let num = Double(above), let den = Double(below), isCookingFraction(num, den) else { return nil }
        return (num / den, s[below.endIndex...])
    }

    /// „und ein halb“, „and a half“, „et demie“, „y media“, „e mezza“, „e meia“, „en een half“, „i pół“, „und 1/2“, „et quart“.
    /// `afterUnit`: hinter einer Einheit („1 Tasse und eine halbe Milch“) ist „und eine halbe“ immer ein Teil der Menge.
    static func andHalf(_ s: Substring, afterUnit: Bool = false) -> (value: Double, rest: Substring)? {
        guard s.first == " " || s.first == nil, let link = word(s), ands.contains(link.text) else { return nil }
        if let part = properFraction(link.rest.drop(while: { $0 == " " })) { return part }
        guard var next = word(link.rest) else { return nil }
        // „and three quarters“, „e tre quarti“, „et trois quarts“
        if let part = threeQuarters(link.rest) { return part }
        let hasOne = ones.contains(next.text)
        if hasOne, let after = word(next.rest) { next = after }
        guard isWordEnd(next.rest) else { return nil }
        // „und eine halbe Zwiebel“ ist eine zweite Zutat; auf Deutsch nur „und ein halb“.
        if halves.contains(next.text), afterUnit || next.text == "halb" || !next.text.hasPrefix("halb") { return (0.5, next.rest) }
        if ["quart", "cuarto", "quarto", "quarter", "kwart"].contains(next.text) { return (0.25, next.rest) }
        return nil
    }

    /// „three quarters“, „tre quarti“, „trois quarts“, „dreiviertel“ am Anfang.
    static func threeQuarters(_ s: Substring) -> (value: Double, rest: Substring)? {
        guard let three = word(s), isWordEnd(three.rest) || three.rest.first == "-" else { return nil }
        if mixed[three.text] == 0.75 { return (0.75, three.rest) }
        guard whole[three.text] == 3, let part = word(three.rest.first == "-" ? three.rest.dropFirst() : three.rest), quarters.contains(part.text),
              isWordEnd(part.rest) else { return nil }
        return (0.75, part.rest)
    }

    // MARK: Zahl und Spanne

    /// Eine Zahl am Anfang (Ziffern oder Wort).
    static func single(_ s: Substring, words: Bool = true, grouping: Grouping = { _, _ in false }) -> (value: Double, rest: Substring, sure: Bool)? {
        let t = s.drop(while: { $0 == " " })
        if let found = fromDigits(t, grouping) { return found }
        guard words, let found = fromWords(t) else { return nil }
        if found.value >= 1, let more = andHalf(found.rest) { return (found.value + more.value, more.rest, true) }
        return (found.value, found.rest, true)
    }

    private static let rangeWords = ["bis", "to", "à", "á", "a", "tot", "do", "al", "or", "oder", "od", "o", "ou", "of", "lub", "u"]

    /// Trenner einer Spanne („–“, „bis“, „to“ …) am Anfang; `symbol`: ein Strich.
    static func separator(_ s: Substring) -> (rest: Substring, symbol: Bool)? {
        let t = s.drop(while: { $0 == " " })
        if let first = t.first, "-–—".contains(first) { return (t.dropFirst(), true) }
        guard t.startIndex != s.startIndex, let link = word(t), rangeWords.contains(link.text) else { return nil }
        let rest = link.text == "od" && link.rest.first == "." ? link.rest.dropFirst() : link.rest
        return rest.first == " " ? (rest, false) : nil
    }

    /// Zahl oder Spanne am Anfang. `rest` beginnt direkt dahinter.
    static func amount(_ s: Substring, words: Bool = true, grouping: Grouping = { _, _ in false }) -> (amount: Amount, rest: Substring)? {
        guard var low = single(s, words: words, grouping: grouping) else { return nil }
        // „1 000 à 1 200 g“: Ob die Leerzeichen Tausender trennen, sagt erst die Einheit hinter dem oberen Wert.
        if separator(low.rest) == nil, let again = single(s, words: words, grouping: { _, _ in true }), again.value >= 1000, let link = separator(again.rest),
           let high = single(link.rest, words: false, grouping: grouping), high.value > again.value { low = again }
        guard let link = separator(low.rest),
              let high = single(link.rest, words: words && !link.symbol, grouping: grouping) else {
            return (Amount(value: low.value, lower: nil, sure: low.sure && low.value > 0), low.rest)
        }
        // „1.000–1.200 g“, „1 000 à 1 200 g“: Der untere Wert hat dieselbe Schreibweise wie der obere.
        if high.value >= 1000, low.value < 1000,
           let again = single(s, words: words, grouping: { _, _ in true }), again.rest.startIndex >= low.rest.startIndex, again.value <= high.value,
           separator(again.rest) != nil { low = again }
        var sure = low.sure && high.sure && low.value > 0 && high.value >= low.value
        // „5-10-15“
        if let third = separator(high.rest), third.symbol, let next = third.rest.drop(while: { $0 == " " }).first, isNumeric(next) { sure = false }
        if high.value == low.value { return (Amount(value: low.value, lower: nil, sure: sure), high.rest) }
        return (Amount(value: high.value, lower: low.value, sure: sure), high.rest)
    }
}
