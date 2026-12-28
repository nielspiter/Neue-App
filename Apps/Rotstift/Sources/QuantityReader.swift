import Foundation

/// Rechnet mit Größen und Prozent, nur wo es eindeutig ist: „3 m =“, „3 m + 45 cm =“, „250 ml · 4 =“, „20 % von 50 =“.
/// Flächen, Uhrzeiten, „80 − 25 %“ und unbekannte Einheiten rechnet Margino nicht.
struct QuantityTask {
    enum Kind { case length, mass, volume, time, euro, dollar, pound, number }

    let value: Fraction
    let kind: Kind
    /// „3 m = __ cm“: Einheit für eine Antwort ohne Einheit.
    private var target: String?

    /// Einheit und wie viele der kleinsten Einheit sie hat.
    private static let units: [String: (Kind, Int)] = [
        "mm": (.length, 1), "cm": (.length, 10), "dm": (.length, 100), "m": (.length, 1000), "km": (.length, 1_000_000),
        "mg": (.mass, 1), "g": (.mass, 1000), "kg": (.mass, 1_000_000), "t": (.mass, 1_000_000_000),
        "ml": (.volume, 1), "cl": (.volume, 10), "dl": (.volume, 100), "l": (.volume, 1000),
        "s": (.time, 1), "min": (.time, 60), "h": (.time, 3600),
        "ct": (.euro, 1), "cent": (.euro, 1), "€": (.euro, 100), "euro": (.euro, 100), "$": (.dollar, 100), "£": (.pound, 100)
    ]

    private static let amount = "[0-9][0-9.,/⁄'’ ]*(?:[a-z]+|[€$£])"
    private static let quantity = amount + "(?: " + amount + ")*"

    /// `sides`: Aufgabe vor und nach dem „=“. `nil`: nicht eindeutig zu rechnen.
    init?(sides: [String], answer: String) {
        guard let left = sides.first?.lowercased() else { return nil }
        if sides.count == 2, !sides[1].isEmpty, sides[1] != AnswerCheck.lastPart(answer) {
            let rest = sides[1].lowercased()
            guard let unit = QuantityTask.units.keys.first(where: { SumReader.matches(rest, SumReader.blankPattern + " ?" + NSRegularExpression.escapedPattern(for: $0)) })
            else { return nil }
            target = unit
        }
        if let found = QuantityTask.percent(left) {
            (value, kind) = found
            return
        }
        guard sides.count == 2, let found = QuantityTask.sum(left) else { return nil }
        (value, kind) = found
    }

    /// „20 % von 50“, „10 % von 45 €“, „50% · 80“
    private static func percent(_ text: String) -> (Fraction, Kind)? {
        guard let word = text.range(of: " ?% ?(?:von|of|de|di|van|z|·|×|\\*) ", options: .regularExpression) else { return nil }
        let share = SumReader.numbers(String(text[..<word.lowerBound]))
        let whole = String(text[word.upperBound...])
        guard share.count == 1, let hundredth = Fraction(1, 100), let part = Fraction.product(share[0], hundredth) else { return nil }
        let numbers = SumReader.numbers(whole)
        if numbers.count == 1 { return Fraction.product(part, numbers[0]).map { ($0, .number) } }
        return read(whole).flatMap { base in Fraction.product(part, base.0).map { ($0, base.1) } }
    }

    /// Nur Größen derselben Art mit + und −, oder eine Größe mal oder durch eine Zahl.
    private static func sum(_ text: String) -> (Fraction, Kind)? {
        if let single = read(text) { return single }
        let number = "[0-9][0-9.,/⁄'’ ]*"
        if let sign = text.range(of: " ?[·×*:÷] ?", options: .regularExpression) {
            let (a, b) = (String(text[..<sign.lowerBound]), String(text[sign.upperBound...]))
            let divides = text[sign].contains { ":÷".contains($0) }
            let isReversed = !divides && SumReader.matches(a, number)
            let factor = SumReader.numbers(isReversed ? a : b)
            guard factor.count == 1, let size = read(isReversed ? b : a) else { return nil }
            return (divides ? Fraction.quotient(size.0, factor[0]) : Fraction.product(size.0, factor[0])).map { ($0, size.1) }
        }
        var signs: [Character] = []
        var parts = [""]
        for character in text {
            if "+-".contains(character) {
                signs.append(character)
                parts.append("")
            } else { parts[parts.count - 1].append(character) }
        }
        let sizes = parts.compactMap { read($0.trimmingCharacters(in: .whitespaces)) }
        guard parts.count > 1, sizes.count == parts.count, var total = sizes.first else { return nil }
        for (sign, size) in zip(signs, sizes.dropFirst()) {
            guard size.1 == total.1, let next = Fraction.sum(total.0, sign == "+" ? size.0 : size.0.negative) else { return nil }
            total.0 = next
        }
        return total
    }

    /// „3 h 5 min“, „4,50 €“ in der kleinsten Einheit.
    static func read(_ text: String) -> (Fraction, Kind)? {
        guard SumReader.matches(text, quantity) else { return nil }
        var rest = text
        var total: (Fraction, Kind)?
        while !rest.isEmpty {
            guard let found = rest.range(of: "^" + amount, options: .regularExpression) else { return nil }
            let piece = String(rest[found])
            let name = unitName(piece)
            let numbers = SumReader.numbers(String(piece.dropLast(name.count)))
            guard let (kind, factor) = units[name], numbers.count == 1, let size = Fraction(factor), let value = Fraction.product(numbers[0], size) else { return nil }
            if let before = total {
                guard before.1 == kind, let next = Fraction.sum(before.0, value) else { return nil }
                total = (next, kind)
            } else { total = (value, kind) }
            rest = String(rest[found.upperBound...]).trimmingCharacters(in: .whitespaces)
        }
        return total
    }

    /// Einheit am Ende („300 cm“ → „cm“); leer ohne Einheit.
    static func unitName(_ text: String) -> String {
        String(text.reversed().prefix { $0.isLetter || "€$£".contains($0) }.reversed())
    }

    /// Länge, Gewicht oder Inhalt, höchstens `share` auseinander.
    static func isClose(_ a: String, _ b: String, within share: Fraction?) -> Bool {
        guard share != nil else { return false }
        // Winkel auf 2° genau, Flächen wie Längen.
        for unit in ["°", "mm²", "cm²", "dm²", "km²", "m²"] where a.hasSuffix(unit) && b.hasSuffix(unit) {
            guard let x = SumReader.numbers(String(a.dropLast(unit.count)).trimmingCharacters(in: .whitespaces)).first,
                  let y = SumReader.numbers(String(b.dropLast(unit.count)).trimmingCharacters(in: .whitespaces)).first,
                  let apart = Fraction.sum(x, y.negative), let limit = unit == "°" ? Fraction(2) : share.flatMap({ Fraction.product($0, max(x, y)) }) else { return false }
            return max(apart, apart.negative) <= limit
        }
        guard let x = read(a.lowercased()), let y = read(b.lowercased()), x.1 == y.1, [.length, .mass, .volume].contains(x.1),
              let apart = Fraction.sum(x.0, y.0.negative), let limit = share.flatMap({ Fraction.product($0, max(x.0, y.0)) }) else { return false }
        return max(apart, apart.negative) <= limit
    }

    /// Passt die Antwort? `nil`: andere oder fehlende Einheit, mehrdeutige Zahl.
    func fit(_ part: String) -> SumTask.Fit? {
        let text = part.lowercased()
        let numbers = SumReader.numbers(text)
        let found: (Fraction, Kind)
        var step = Fraction(1)
        if !numbers.isEmpty {
            guard kind == .number || target != nil else { return nil }
            let factor = target.flatMap { QuantityTask.units[$0] }
            guard let size = Fraction(factor?.1 ?? 1) else { return nil }
            let values = numbers.compactMap { Fraction.product($0, size) }
            if values.contains(value), factor == nil || factor?.0 == kind { return .exact }
            guard values.count == 1 else { return nil }
            found = (values[0], factor?.0 ?? .number)
            step = size
        } else {
            guard let size = QuantityTask.read(text) else { return nil }
            found = size
            step = QuantityTask.units[QuantityTask.unitName(text)].flatMap { Fraction($0.1) }
        }
        guard found.1 == kind else { return nil }
        if found.0 == value { return .exact }
        // „23 h 30 min + 45 min“ ist als Uhrzeit 0 h 15 min.
        if kind == .time, let day = Fraction(86_400), Fraction.sum(found.0, day) == value { return .exact }
        let digits = text.filter { $0.isNumber || ".,".contains($0) }
        guard let half = SumTask.half(digits), let step, let limit = Fraction.product(half, step),
              let apart = Fraction.sum(value, found.0.negative) else { return .no }
        return max(apart, apart.negative) <= limit ? .rounded : .no
    }
}
