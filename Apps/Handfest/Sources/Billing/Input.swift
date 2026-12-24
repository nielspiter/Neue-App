import Foundation

/// Eingaben aus Textfeldern lesen („2,5“, „1.234,50“, „12.5“) – ohne Kommazahlen-Rundungsfehler.
enum Input {
    /// Liest eine Zahl in Tausendsteln (Menge): „2,5“ → 2500. `nil` bei ungültiger Eingabe.
    static func milli(_ text: String) -> Int? { scaled(text, digits: 3).flatMap { abs($0) <= maxMilli ? $0 : nil } }

    /// Liest einen Betrag in Cent: „1.234,5“ → 123450. `nil` bei ungültiger Eingabe.
    static func cents(_ text: String) -> Int? { scaled(text, digits: 2).flatMap { abs($0) <= maxCents ? $0 : nil } }

    /// Größte Menge (99.999,999), größter Betrag (9.999.999,99 €) und größte Zeile (99.999.999,99 €): Ein Tippfehler mit
    /// zu vielen Ziffern gilt als ungültig, statt die Rechnung mit riesigen Zahlen zu sprengen.
    static let maxMilli = 99_999_999
    static let maxCents = 999_999_999
    static let maxLineCents = 9_999_999_999

    /// Netto einer Position aus den beiden Textfeldern; `nil`, wenn etwas fehlt, keine Zahl oder zu groß ist.
    static func lineNet(quantity: String, price: String) -> Int? {
        guard let amount = milli(quantity), let unitPrice = cents(price) else { return nil }
        let net = Money.roundDiv(amount * unitPrice, 1000)
        return abs(net) <= maxLineCents ? net : nil
    }

    /// Betrag einer Zahlung: leeres Feld = der ganze offene Rest; `nil`, wenn keine Zahl oder nicht größer als null.
    static func payment(_ text: String, dueCents: Int) -> Int? {
        guard !text.trimmingCharacters(in: .whitespaces).isEmpty else { return dueCents > 0 ? dueCents : nil }
        return cents(text).flatMap { $0 > 0 ? $0 : nil }
    }

    /// Liest Prozent in Hundertstel-Prozent: „5“ → 500, „2,5“ → 250.
    static func basisPoints(_ text: String) -> Int? { scaled(text, digits: 2) }

    static func scaled(_ text: String, digits: Int) -> Int? {
        var s = text.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: "€", with: "")
            .replacingOccurrences(of: " ", with: "")
        guard !s.isEmpty else { return nil }
        let negative = s.hasPrefix("-")
        if negative { s.removeFirst() }
        // Letztes Komma oder letzter Punkt ist das Dezimaltrennzeichen, wenn danach höchstens `digits` Ziffern folgen.
        var whole = s, frac = ""
        if let sep = s.lastIndex(where: { $0 == "," || $0 == "." }) {
            let tail = String(s[s.index(after: sep)...])
            if tail.count <= digits || s[sep] == "," {
                whole = String(s[..<sep])
                frac = tail
            }
        }
        whole = whole.replacingOccurrences(of: ".", with: "").replacingOccurrences(of: ",", with: "")
        guard frac.count <= digits, !(whole.isEmpty && frac.isEmpty),
              whole.allSatisfy({ $0.isASCII && $0.isNumber }), frac.allSatisfy({ $0.isASCII && $0.isNumber }),
              whole.count <= 12 else { return nil }
        var scale = 1
        for _ in 0..<digits { scale *= 10 }
        let padded = frac.padding(toLength: digits, withPad: "0", startingAt: 0)
        let value = (Int(whole.isEmpty ? "0" : whole) ?? 0) * scale + (Int(padded) ?? 0)
        return negative ? -value : value
    }

    /// Menge für Textfelder: 2500 → „2,5“, 1000 → „1“.
    static func text(milli: Int) -> String {
        let sign = milli < 0 ? "-" : ""
        let a = abs(milli)
        var frac = String(format: "%03d", a % 1000)
        while frac.hasSuffix("0") { frac.removeLast() }
        return sign + String(a / 1000) + (frac.isEmpty ? "" : "," + frac)
    }

    /// Betrag für Textfelder: 123450 → „1234,50“.
    static func text(cents: Int) -> String {
        let sign = cents < 0 ? "-" : ""
        let a = abs(cents)
        return sign + String(a / 100) + "," + String(format: "%02d", a % 100)
    }
}
