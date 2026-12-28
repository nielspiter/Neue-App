import Foundation

/// Hält der Beleg, den die KI nennt? Verglichen wird auf dem iPhone mit dem, was wirklich auf dem Foto steht.
enum Evidence {
    /// `false`, wenn die zitierte Zeile fehlt oder die Antwort eine Zahl nennt, die dort nicht steht (Skript 6,5 %, Karte 7,5 %).
    /// Weicht das Zitat selbst in einer Zahl vom Foto ab, tritt der Wortlaut des Fotos an seine Stelle.
    /// `explanation` darf zusätzlich Zahlen aus `asked` nennen: Sie bezieht sich oft auf die Werte im Fall.
    static func agrees(quote: inout String, answers: [String], explanation: String = "", asked: String = "", in lines: [SourceFinder.Line]) -> Bool {
        let found = SourceFinder.matchingLines(quote, in: lines)
        guard !found.isEmpty else { return false }
        let text = found.map(\.text).joined(separator: " ")
        let isQuoteRight = isBacked(quote, by: text)
        if !isQuoteRight { quote = text }
        return isQuoteRight && answers.allSatisfy { isBacked($0, by: text) } && isBacked(explanation, by: text + " | " + asked)
    }

    /// Steht jede Zahl aus `text` auch in `source`? „6,5“ und „6.5“ sind gleich, ebenso „1.000“, „1 000“ und „1000“.
    static func isBacked(_ text: String, by source: String) -> Bool {
        let known = numbers(source).union(numbers(joined(source)))
        return numbers(text).isSubset(of: known) || numbers(joined(text)).isSubset(of: known)
    }

    static func numbers(_ text: String) -> Set<String> {
        var result: Set<String> = []
        var rest = text[...]
        while let range = rest.range(of: "[0-9]+(?:[.,][0-9]+)*", options: .regularExpression) {
            result.insert(plain(String(rest[range])))
            rest = rest[range.upperBound...]
        }
        return result
    }

    /// Einheitliche Schreibweise: ohne Tausenderzeichen, Punkt als Komma, ohne Nullen am Rand.
    private static func plain(_ number: String) -> String {
        if number.range(of: "^[1-9][0-9]{0,2}(?:[.,][0-9]{3})+$", options: .regularExpression) != nil {
            return number.filter(\.isNumber)
        }
        var parts = number.replacingOccurrences(of: ",", with: ".").components(separatedBy: ".").map { part in String(part) }
        guard parts.count <= 2 else { return parts.joined(separator: ".") }
        parts[0] = String(parts[0].drop { $0 == "0" })
        if parts[0].isEmpty { parts[0] = "0" }
        if parts.count == 2 {
            while parts[1].hasSuffix("0") { parts[1].removeLast() }
            if parts[1].isEmpty { parts.removeLast() }
        }
        return parts.joined(separator: ".")
    }

    /// „8 000“ als eine Zahl lesen.
    private static func joined(_ text: String) -> String {
        text.replacingOccurrences(of: "(?<![0-9.,])([1-9][0-9]{0,2})[ \u{00A0}\u{202F}]([0-9]{3})(?![0-9])", with: "$1$2", options: .regularExpression)
    }
}
