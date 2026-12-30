import Foundation

/// Genaue Zahl als gekürzter Bruch. Kommazahlen würden bei 1/3 runden. Wird eine Zahl zu groß, gibt es kein Ergebnis.
struct Fraction: Hashable, Comparable {
    let top: Int
    let bottom: Int

    init?(_ top: Int, _ bottom: Int = 1) {
        guard bottom != 0, top != .min, bottom != .min else { return nil }
        var (a, b) = (abs(top), abs(bottom))
        while b != 0 { (a, b) = (b, a % b) }
        self.top = (bottom < 0 ? -top : top) / a
        self.bottom = abs(bottom) / a
    }

    /// „0.125“ mit Punkt als Komma.
    init?(decimal text: String) {
        let parts = text.split(separator: ".", omittingEmptySubsequences: false)
        guard parts.count <= 2, let digits = Int(parts.joined()) else { return nil }
        var scale = 1
        for _ in 0..<(parts.count == 2 ? parts[1].count : 0) {
            let (next, overflow) = scale.multipliedReportingOverflow(by: 10)
            guard !overflow else { return nil }
            scale = next
        }
        self.init(digits, scale)
    }

    static func sum(_ a: Fraction, _ b: Fraction) -> Fraction? {
        let (x, xo) = a.top.multipliedReportingOverflow(by: b.bottom)
        let (y, yo) = b.top.multipliedReportingOverflow(by: a.bottom)
        let (top, to) = x.addingReportingOverflow(y)
        let (bottom, bo) = a.bottom.multipliedReportingOverflow(by: b.bottom)
        return xo || yo || to || bo ? nil : Fraction(top, bottom)
    }

    static func product(_ a: Fraction, _ b: Fraction) -> Fraction? {
        let (top, to) = a.top.multipliedReportingOverflow(by: b.top)
        let (bottom, bo) = a.bottom.multipliedReportingOverflow(by: b.bottom)
        return to || bo ? nil : Fraction(top, bottom)
    }

    static func quotient(_ a: Fraction, _ b: Fraction) -> Fraction? {
        Fraction(b.bottom, b.top).flatMap { product(a, $0) }
    }

    var negative: Fraction { Fraction(-top, bottom) ?? self }

    static func < (a: Fraction, b: Fraction) -> Bool { (sum(a, b.negative)?.top ?? 0) < 0 }

    /// Als Dezimalzahl; gebraucht wird sie nur bei Lösungen, die selbst als ganze Zahl oder Dezimalzahl dastehen.
    var decimal: Decimal { Decimal(top) / Decimal(bottom) }
}

/// Liest eine Rechnung aus Zahlen, Brüchen, gemischten Zahlen, + − · : und Klammern und rechnet sie genau aus.
/// Lässt sich eine Schreibweise verschieden verstehen („6 : 1/2“), wird nicht gerechnet.
enum SumReader {
    enum Outcome: Equatable {
        /// Keine reine Rechnung.
        case none
        /// Verschiedene Lesarten ergeben Verschiedenes. `usual`: Ergebnis der üblichen Lesart („1/2“ ohne Leerzeichen ist ein
        /// Bruch, also 6 : 1/2 = 12); leer, wenn es keine übliche gibt. `others`: Ergebnisse der übrigen.
        case unclear(usual: [Fraction], others: [Fraction])
        /// Ergebnis; zwei nur, wenn „1.200“ je nach Land 1200 oder 1,2 heißen kann.
        case value([Fraction])
    }

    enum Token: Equatable {
        case number([Fraction]), sign(Character), slash(tight: Bool), open, close, blank
    }

    /// Bruchstrich bindet immer, nie oder nur ohne Leerzeichen stärker als „:“.
    private enum Slash: CaseIterable { case binds, divides, bindsTight }

    // MARK: Zahlen

    private static let vulgar: [Character: (Int, Int)] = [
        "½": (1, 2), "⅓": (1, 3), "⅔": (2, 3), "¼": (1, 4), "¾": (3, 4), "⅕": (1, 5), "⅖": (2, 5), "⅗": (3, 5), "⅘": (4, 5),
        "⅙": (1, 6), "⅚": (5, 6), "⅐": (1, 7), "⅛": (1, 8), "⅜": (3, 8), "⅝": (5, 8), "⅞": (7, 8), "⅑": (1, 9), "⅒": (1, 10)
    ]

    /// Einheitliche Leerzeichen und Striche; „½“ als „1⁄2“ mit eigenem Bruchstrich.
    static func plain(_ text: String) -> String {
        var result = ""
        for character in text {
            if character.isWhitespace { result += " " }
            // Ziffern anderer Tastaturen („٥٦“) und ihr Komma zählen wie unsere.
            else if let digit = otherDigit(character) { result += String(digit) }
            else if character == "\u{066B}" { result += "." }
            else if "−–—".contains(character) { result += "-" }
            else if let (top, bottom) = vulgar[character] { result += " \(top)⁄\(bottom)" }
            else { result.append(character) }
        }
        // „£5.20“ und „$ 3“ wie „5.20 £“.
        result = result.replacingOccurrences(of: "(?<![0-9])(?<![0-9] )([€$£]) ?([0-9]+(?:[.,][0-9]+)*)", with: "$2 $1", options: .regularExpression)
        return result.replacingOccurrences(of: " {2,}", with: " ", options: .regularExpression).trimmingCharacters(in: .whitespaces)
    }

    /// Wert einer Dezimalziffer außerhalb von 0 bis 9; Hochzahlen und Bruchzeichen zählen nicht.
    private static func otherDigit(_ character: Character) -> Int? {
        guard !character.isASCII, character.unicodeScalars.first?.properties.generalCategory == .decimalNumber else { return nil }
        return character.wholeNumberValue
    }

    static func matches(_ text: String, _ pattern: String) -> Bool {
        text.range(of: "^(?:" + pattern + ")$", options: .regularExpression) != nil
    }

    /// Welche Zahlen eine Schreibweise meinen kann: „1.200“ ist je nach Land 1,2 oder 1200 (in dieser Reihenfolge).
    static func numbers(_ text: String) -> [Fraction] {
        var text = plain(text)
        let negative = text.hasPrefix("-")
        if negative { text = text.dropFirst().trimmingCharacters(in: .whitespaces) }
        let found = unsigned(text)
        return negative ? found.map(\.negative) : found
    }

    private static func unsigned(_ text: String) -> [Fraction] {
        if text.contains("/") || text.contains("⁄") { return fraction(text) }
        var result: [Fraction] = []
        func add(_ number: Fraction?) { if let number, !result.contains(number) { result.append(number) } }
        // „.5“ und „,5“ gelten wie „0,5“ (in englischen Schulen üblich).
        if matches(text, "[0-9]+([.,][0-9]+)?|[.,][0-9]+") { add(Fraction(decimal: text.replacingOccurrences(of: ",", with: "."))) }
        if matches(text, "[1-9][0-9]{0,2}([.,'’ ][0-9]{3})+") { add(Fraction(decimal: text.filter(\.isNumber))) }
        // „1.234,50“ und „1,234.50“
        for (group, point) in [(".", ","), (",", "."), (" ", ","), (" ", "."), ("'", "."), ("’", ".")]
        where matches(text, "[1-9][0-9]{0,2}([" + group + "][0-9]{3})+[" + point + "][0-9]+") {
            add(Fraction(decimal: text.replacingOccurrences(of: group, with: "").replacingOccurrences(of: point, with: ".")))
        }
        return result
    }

    /// „3/4“, „2 1/2“ und „35 000/7“.
    private static func fraction(_ text: String) -> [Fraction] {
        let parts = text.split(whereSeparator: { "/⁄ ".contains($0) }).map(String.init)
        let numbers = parts.compactMap { Int($0) }
        guard numbers.count == parts.count, let bottom = numbers.last else { return [] }
        if matches(text, "[0-9]+ ?[/⁄] ?[0-9]+") { return [Fraction(numbers[0], bottom)].compactMap { $0 } }
        guard matches(text, "[0-9]+ [0-9]+[/⁄][0-9]+"), let whole = Fraction(numbers[0]), let part = Fraction(numbers[1], bottom) else { return [] }
        let mixed = numbers[1] < bottom ? Fraction.sum(whole, part) : nil
        let grouped = matches(text, "[1-9][0-9]{0,2} [0-9]{3}[/⁄][0-9]+") ? Int(parts[0] + parts[1]).flatMap { Fraction($0, bottom) } : nil
        return [mixed, grouped].compactMap { $0 }
    }

    // MARK: Rechnungen

    static func outcome(_ expression: String) -> Outcome {
        guard let tokens = tokens(expression), tokens.count > 1, !tokens.contains(.blank) else { return .none }
        return outcome(tokens, blank: nil)
    }

    /// `blank`: Zahl, die in die Lücke kommt.
    static func outcome(_ tokens: [Token], blank: Fraction?) -> Outcome {
        var found: [Fraction] = []
        var others: [Fraction] = []
        var isUnclear = false
        for last in [false, true] {
            var parser = Parser(tokens: tokens, last: last, blank: blank)
            let values = Slash.allCases.map { parser.run($0) }
            if let first = values[0], values.allSatisfy({ $0 == first }) {
                if !found.contains(first) { found.append(first) }
                continue
            }
            guard values.contains(where: { $0 != nil }) else { continue }
            isUnclear = true
            let usual = hasUsual(tokens) ? values[2] : nil
            if let usual, !found.contains(usual) { found.append(usual) }
            others += values.compactMap { $0 }.filter { $0 != usual }
        }
        if isUnclear { return .unclear(usual: found, others: others.filter { !found.contains($0) }) }
        return found.isEmpty ? .none : .value(found)
    }

    /// Eine übliche Lesart gibt es, wenn Bruchstriche ohne Leerzeichen dastehen und keine zwei davon aneinanderhängen („1/2/4“).
    private static func hasUsual(_ tokens: [Token]) -> Bool {
        let tight = tokens.indices.filter { tokens[$0] == .slash(tight: true) }
        return !tight.isEmpty && !zip(tight, tight.dropFirst()).contains { $1 - $0 == 2 }
    }

    /// Zerlegt eine Rechnung; `nil`, sobald etwas anderes vorkommt (Wörter, Einheiten, %). `letter`: „x“ darf die Lücke sein.
    static func tokens(_ expression: String, letter: Bool = false) -> [Token]? {
        let text = plain(expression)
        // „8:30 + 0:45“ sind Uhrzeiten, keine Teilungen.
        if text.range(of: "(^|[^0-9])[0-9]{1,2}:[0-5][0-9]($|[^0-9])", options: .regularExpression) != nil,
           text.contains("+") || text.contains("-") { return nil }
        var tokens: [Token] = []
        var index = text.startIndex
        while index < text.endIndex {
            let character = text[index]
            let before = index > text.startIndex && text[text.index(before: index)] == " "
            let next = text.index(after: index)
            if let end = numberEnd(text, from: index) {
                let found = numbers(String(text[index..<end]))
                guard !found.isEmpty else { return nil }
                tokens.append(.number(found))
                index = end
                continue
            }
            if let end = blankEnd(text, from: index) {
                // „1__“ kann eine Ziffer der Zahl sein, „3 __“ gar nichts Eindeutiges.
                if case .number = tokens.last { return nil }
                tokens.append(.blank)
                index = end
                if numberEnd(text, from: end) != nil { return nil }
                continue
            }
            index = next
            switch character {
            case " ": continue
            case "+", "-": tokens.append(.sign(character))
            case "·", "×", "*", "∙", "⋅", "•": tokens.append(.sign("*"))
            case ":", "÷": tokens.append(.sign(":"))
            case "/": tokens.append(.slash(tight: !before && next < text.endIndex && text[next] != " "))
            case "²", "³":
                // „7²“ als (7 · 7); hinter Klammer oder Lücke rechnet Margino nicht.
                guard case .number(let base)? = tokens.popLast() else { return nil }
                tokens += [.open, .number(base), .sign("*"), .number(base)] + (character == "³" ? [.sign("*"), .number(base)] : []) + [.close]
            case "(", "[": tokens.append(.open)
            case ")", "]": tokens.append(.close)
            case "x", "X", "y", "z", "a", "b", "n":
                let rest = text[next...].drop { $0 == " " }
                let follows = rest.first.map { $0.isNumber || ".,(".contains($0) } ?? false || blankEnd(text, from: rest.startIndex) != nil
                let isAfter: Bool
                switch tokens.last { case .number, .close, .blank: isAfter = true; default: isAfter = false }
                if "xX".contains(character), isAfter, follows { tokens.append(.sign("*")); continue }
                guard letter, !follows else { return nil }
                if isAfter {
                    // „3x“ heißt 3 · x; neben einer Teilung ist die Reihenfolge nicht eindeutig.
                    guard !before, !tokens.contains(.sign(":")), !tokens.contains(where: { if case .slash = $0 { return true }; return false }) else { return nil }
                    tokens.append(.sign("*"))
                }
                tokens.append(.blank)
            default: return nil
            }
        }
        return tokens
    }

    private static func numberEnd(_ text: String, from index: String.Index) -> String.Index? {
        for pattern in ["[0-9]+ [0-9]+[/⁄][0-9]+", "[0-9]+⁄[0-9]+", "[1-9][0-9]{0,2}( [0-9]{3})+(?![0-9])([.,][0-9]+)?",
                        "[0-9]+([.,'’][0-9]+)*", "[.,][0-9]+"] {
            if let end = end(of: pattern, in: text, from: index) { return end }
        }
        return nil
    }

    private static func blankEnd(_ text: String, from index: String.Index) -> String.Index? { end(of: blankPattern, in: text, from: index) }

    /// Ende des Musters, wenn es genau an dieser Stelle beginnt.
    private static func end(of pattern: String, in text: String, from index: String.Index) -> String.Index? {
        let rest = String(text[index...])
        guard let found = rest.range(of: "^(?:" + pattern + ")", options: .regularExpression) else { return nil }
        return text.index(index, offsetBy: rest[found].count)
    }

    /// Lücke auf dem Blatt: „__“, „…“, „□“, „?“.
    static let blankPattern = "(?:_+(?: _+)*|…|\\.{2,}|[□☐▢⬜◻]|\\?)"

    /// Punkt vor Strich, von links nach rechts, Klammern zuerst.
    private struct Parser {
        let tokens: [Token]
        /// Von zwei möglichen Zahlen die zweite („1.200“ als 1200), in der ganzen Rechnung gleich.
        let last: Bool
        let blank: Fraction?
        private var position = 0
        private var slash = Slash.binds

        init(tokens: [Token], last: Bool, blank: Fraction?) {
            self.tokens = tokens
            self.last = last
            self.blank = blank
        }

        mutating func run(_ mode: Slash) -> Fraction? {
            position = 0
            slash = mode
            let value = sum()
            return position == tokens.count ? value : nil
        }

        private var current: Token? { position < tokens.count ? tokens[position] : nil }

        private mutating func sum() -> Fraction? {
            guard var value = product() else { return nil }
            while case .sign(let sign)? = current, sign == "+" || sign == "-" {
                position += 1
                guard let next = product(), let total = Fraction.sum(value, sign == "+" ? next : next.negative) else { return nil }
                value = total
            }
            return value
        }

        private mutating func product() -> Fraction? {
            guard var value = factor() else { return nil }
            while let token = current {
                let divides: Bool
                switch token {
                case .sign("*"): divides = false
                case .sign(":"), .slash: divides = true
                default: return value
                }
                position += 1
                guard let next = factor(), let result = divides ? Fraction.quotient(value, next) : Fraction.product(value, next) else { return nil }
                value = result
            }
            return value
        }

        private mutating func factor() -> Fraction? {
            if current == .sign("-") {
                position += 1
                return factor()?.negative
            }
            guard var value = atom() else { return nil }
            while case .slash(let tight)? = current, slash == .binds || (slash == .bindsTight && tight) {
                position += 1
                guard let next = atom(), let result = Fraction.quotient(value, next) else { return nil }
                value = result
            }
            return value
        }

        private mutating func atom() -> Fraction? {
            defer { position += 1 }
            switch current {
            case .number(let found)?: return last ? found.last : found.first
            case .blank?: return blank
            case .open?:
                position += 1
                let value = sum()
                return current == .close ? value : nil
            default: return nil
            }
        }
    }
}

/// Was von einer Aufgabe nachgerechnet werden kann: eine Rechnung („7 · 8 =“) oder eine Gleichung mit einer Lücke („5 + __ = 12“).
struct SumTask {
    enum Fit { case exact, rounded, no }

    private enum Kind {
        case unclear
        case value([Fraction])
        case equation([SumReader.Token], [SumReader.Token])
        case quantity(QuantityTask)
    }

    private var kind: Kind
    /// Enthält eine Teilung: Dann darf eine Lösung gerundet sein.
    private var divides = false
    /// „17 : 5“ für Antworten mit Rest.
    private var division: (Int, Int)?
    /// Ohne „=“ kann „10 : 30“ auch etwas anderes heißen: Geprüft wird nur, wenn die Lösung zur Rechnung passt.
    private(set) var needsAgreement = false

    /// Ergebnisse unüblicher Lesarten („6 : 1/2“ als 6 : 1 : 2 = 3).
    private var others: [Fraction] = []
    /// „0,5 =“ oder „1/4 =“ als Prozent; eine einzelne Zahl wird nur mit einer Prozent-Antwort verglichen.
    private var isSingle = false

    /// Es gibt nur eine Art, die Aufgabe zu lesen.
    var hasOneReading: Bool { !isUnclear && others.isEmpty }

    /// Die Antwort passt nur, wenn man die Aufgabe unüblich liest.
    func fitsOnlyOther(_ text: String) -> Bool {
        let numbers = AnswerCheck.answers(in: text)
        return !numbers.isDisjoint(with: others) && fit(text) != .exact
    }

    /// Die Schreibweise lässt sich verschieden verstehen, ohne eine übliche Lesart („8 : 4 / 2“).
    var isUnclear: Bool { if case .unclear = kind { return true }; return false }

    init?(_ question: String, answer: String) {
        var text = SumTask.bare(question)
        let isNumbered = text.range(of: "^[0-9]{1,2}: (?=[^=]*[0-9)] ?[-+·×*:÷x] ?[0-9(])", options: .regularExpression) != nil
        if isNumbered { text = String(text[text.index(after: text.firstIndex(of: ":") ?? text.startIndex)...]).trimmingCharacters(in: .whitespaces) }
        let sides = text.components(separatedBy: "=").map { $0.trimmingCharacters(in: .whitespaces) }
        guard sides.count <= 2, let left = sides.first, !left.isEmpty else { return nil }
        if let task = QuantityTask(sides: sides, answer: answer) {
            kind = .quantity(task)
            return
        }
        if sides.count == 2, !sides[1].isEmpty {
            if let a = SumReader.tokens(left, letter: true), let b = SumReader.tokens(sides[1], letter: true),
               (a + b).filter({ $0 == .blank }).count == 1 {
                kind = .equation(a, b)
                return
            }
            // „7 · 8 = 54“: Die Antwort ist mit in die Aufgabe geraten.
            guard !Set(SumReader.numbers(sides[1])).isDisjoint(with: AnswerCheck.answers(in: answer)) else { return nil }
        }
        guard let tokens = SumReader.tokens(left) else { return nil }
        if sides.count == 2, tokens.count == 1, case .number(let values) = tokens[0] {
            kind = .value(values)
            isSingle = true
            return
        }
        switch SumReader.outcome(left) {
        case .none: return nil
        case .unclear(let usual, let rest):
            kind = usual.isEmpty ? .unclear : .value(usual)
            others = usual.isEmpty ? [] : rest
        case .value(let values): kind = .value(values)
        }
        divides = tokens.contains { if case .slash = $0 { return true }; return $0 == .sign(":") }
        if sides.count == 1 {
            // „24:6“ geht auf: eine Teilung, auch ohne „=“.
            var isEven = false
            if tokens.count == 3, tokens[1] == .sign(":"), case .number(let a) = tokens[0], case .number(let b) = tokens[2],
               let a = a.last, let b = b.last, a.bottom == 1, b.bottom == 1, b.top > 1 { isEven = a.top > b.top && a.top % b.top == 0 }
            let isSum = isEven || tokens.contains(.sign("*")) || tokens.contains(.sign("+")) || left != SumReader.plain(question)
            needsAgreement = !isSum
        }
        // „3: 7 · 8 =“: wahrscheinlich eine Nummer, sicher ist es nicht.
        if isNumbered { needsAgreement = true }
        if tokens.count == 3, divides, case .number(let a) = tokens[0], case .number(let b) = tokens[2],
           let a = a.last, let b = b.last, a.bottom == 1, b.bottom == 1, b.top > 0 {
            division = (a.top, b.top)
        }
    }

    /// Ohne Nummer („a)“) und Aufforderung („Berechne“), Rechenwörter als Zeichen.
    private static func bare(_ question: String) -> String {
        var text = SumReader.plain(PracticeSheet.normalized(question))
        func replace(_ pattern: String, _ new: String) {
            text = text.replacingOccurrences(of: pattern, with: new, options: [.regularExpression, .caseInsensitive])
        }
        replace("^(?:\\([a-z]\\)|[a-z]\\)|[0-9]{1,2}\\)) ?", "")
        replace("^(?:berechne|rechne(?: aus)?|calculate|compute|work out|calcule[rz]?|calcula|calcola|bereken|oblicz) ?:? ", "")
        replace(" (?:geteilt durch|divided by|divisé par|dividido por|diviso per|gedeeld door|podzielić przez) ", " : ")
        replace(" (?:mal|times|fois|por|keer|razy) ", " · ")
        replace(" plus ", " + ")
        replace(" minus ", " - ")
        return text
    }

    /// Gibt es zwei mögliche Ergebnisse („1.200 + 300“), gilt das, zu dem die Lösung passt.
    func narrowed(to solution: String) -> SumTask {
        guard case .value(let values) = kind, values.count > 1 else { return self }
        let fitting = values.filter { !Set(SumReader.numbers(solution)).isDisjoint(with: [$0]) }
        guard !fitting.isEmpty else { return self }
        var copy = self
        copy.kind = .value(fitting)
        return copy
    }

    /// Passt eine Antwort zur Rechnung? `nil`: Das lässt sich nicht sagen (Text, Einheit, unklare Schreibweise).
    func fit(_ text: String) -> Fit? {
        let part = AnswerCheck.lastPart(text)
        if case .quantity(let task) = kind { return task.fit(part) }
        if case .value(let values) = kind, divides || isSingle, part.hasSuffix("%") { return percentFit(String(part.dropLast()), values) }
        guard !isSingle else { return nil }
        if let (whole, rest) = AnswerCheck.remainder(part) {
            guard let division, case .value = kind else { return nil }
            let (product, overflow) = whole.multipliedReportingOverflow(by: division.1)
            guard !overflow, product < Int.max - rest else { return nil }
            return product + rest == division.0 && rest < division.1 ? .exact : .no
        }
        let numbers = SumReader.numbers(part)
        guard !numbers.isEmpty else { return nil }
        let half = SumTask.half(part)
        switch kind {
        case .unclear, .quantity: return nil
        case .value(let values):
            if !Set(numbers).isDisjoint(with: values) { return .exact }
            guard divides, let half else { return .no }
            let isRounded = values.contains { value in
                guard let apart = Fraction.sum(value, numbers[0].negative) else { return false }
                return max(apart, apart.negative) <= half
            }
            return isRounded ? .rounded : .no
        case .equation(let a, let b):
            // „5 + 7 = 12“ als Antwort: Die letzte Zahl ist nicht die Lücke.
            guard part == SumReader.plain(text) || SumReader.matches(SumReader.plain(text), "[A-Za-z_…□] ?= ?" + NSRegularExpression.escapedPattern(for: part)) else { return nil }
            let apart = numbers.map { gap(a, b, $0) }
            guard apart.contains(where: { $0 != nil }) else { return nil }
            if apart.contains(where: { $0?.top == 0 }) { return .exact }
            if let half, let low = Fraction.sum(numbers[0], half.negative).flatMap({ gap(a, b, $0) }),
               let high = Fraction.sum(numbers[0], half).flatMap({ gap(a, b, $0) }), (low.top < 0) != (high.top < 0) { return .rounded }
            return .no
        }
    }

    /// „1/4 = 25 %“; auch auf ganze Prozent gerundet („1/3 = 33 %“).
    private func percentFit(_ text: String, _ values: [Fraction]) -> Fit? {
        let text = text.trimmingCharacters(in: .whitespaces)
        guard let number = SumReader.numbers(text).first, let hundred = Fraction(100), let half = SumTask.half(text) ?? Fraction(1, 2) else { return nil }
        let apart = values.compactMap { Fraction.product($0, hundred).flatMap { Fraction.sum($0, number.negative) } }
        if apart.contains(where: { $0.top == 0 }) { return .exact }
        return apart.contains { max($0, $0.negative) <= half } ? .rounded : .no
    }

    /// „24:5“ ohne „=“ und 4: der ganze Teil einer Teilung, die nicht aufgeht.
    func isWholePart(_ text: String) -> Bool {
        guard needsAgreement, let (a, b) = division, a > b, a % b > 0 else { return false }
        return AnswerCheck.answers(in: text) == Set([Fraction(a / b)].compactMap { $0 })
    }

    /// „8.30 + 0.45 = 9.15“: mit Punkt geschriebene Uhrzeiten, die Lösung passt nur als Uhrzeit.
    static func isClock(_ question: String, _ solution: String) -> Bool {
        let time = "[0-9]{1,2}[.:][0-5][0-9]"
        let left = bare(question).replacingOccurrences(of: "=", with: "").trimmingCharacters(in: .whitespaces)
        let right = AnswerCheck.lastPart(solution)
        guard SumReader.matches(left, time + " ?[-+] ?" + time), SumReader.matches(right, time) else { return false }
        let parts = (left + " " + right).split { !$0.isNumber }.compactMap { Int($0) }
        guard parts.count == 6 else { return false }
        let minutes = stride(from: 0, to: 6, by: 2).map { parts[$0] * 60 + parts[$0 + 1] }
        return minutes[0] + (left.contains("+") ? minutes[1] : -minutes[1]) == minutes[2]
    }

    static func isExact(_ value: Fraction, in sum: SumTask) -> Bool {
        if case .value(let values) = sum.kind { return values.contains(value) }
        return false
    }

    /// Linke minus rechte Seite mit `value` in der Lücke.
    private func gap(_ a: [SumReader.Token], _ b: [SumReader.Token], _ value: Fraction) -> Fraction? {
        guard case .value(let left) = SumReader.outcome(a, blank: value), case .value(let right) = SumReader.outcome(b, blank: value),
              left.count == 1, right.count == 1 else { return nil }
        return Fraction.sum(left[0], right[0].negative)
    }

    /// Halbe letzte Stelle einer Kommazahl („0,88“ → 0,005); ganze Zahlen gelten nie als gerundet.
    static func half(_ text: String) -> Fraction? {
        guard SumReader.matches(text, "-? ?[0-9]*[.,][0-9]{1,9}"), let point = text.lastIndex(where: { ".,".contains($0) }) else { return nil }
        let digits = text.distance(from: point, to: text.endIndex) - 1
        return Fraction(1, 2 * (0..<digits).reduce(1) { value, _ in value * 10 })
    }
}
