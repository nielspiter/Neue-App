import UIKit

/// Zwei Lesarten eines unsicher gelesenen Namens („Kornau“ und „Komau“) und die Buchstaben, in denen sie sich unterscheiden.
enum NameReadings {
    /// Die zweite Lesart: zuerst eine der Texterkennung selbst, sonst der übliche Lesefehler. `nil`, wenn es keine glaubhafte gibt.
    /// `others`: andere Lesarten ganzer Zeilen.
    static func other(for name: String, others: [String: [String]] = [:]) -> String? {
        for line in others.keys.sorted() {
            guard let at = line.range(of: name) else { continue }
            let before = line.distance(from: line.startIndex, to: at.lowerBound)
            let after = line.distance(from: at.upperBound, to: line.endIndex)
            for reading in others[line] ?? [] {
                let part = String(reading.dropFirst(before).dropLast(after)).trimmingCharacters(in: .whitespaces)
                if isPlausible(part, for: name) { return part }
            }
        }
        return swapped(name)
    }

    private static func isPlausible(_ part: String, for name: String) -> Bool {
        guard part.count >= 3, part.lowercased() != name.lowercased() else { return false }
        let d = difference(name, part)
        return d.first.count <= 3 && d.second.count <= 3
    }

    /// Übliche Lesefehler: 0 statt o und 1 statt l mitten im Wort, „rn“ statt „m“ und umgekehrt.
    private static func swapped(_ name: String) -> String? {
        let rules: [(pattern: String, with: String)] = [
            ("(?<=\\p{L})0(?=\\p{L})", "o"), ("(?<=\\p{L})1(?=\\p{L})", "l"), ("(?<=[aeiouäöü])rn(?=\\p{Ll})", "m"),
            ("(?<=[aeiouäöü])m(?=[aeiouäöü])", "rn")
        ]
        for rule in rules {
            guard let at = name.range(of: rule.pattern, options: .regularExpression) else { continue }
            return name.replacingCharacters(in: at, with: rule.with)
        }
        return nil
    }

    /// Stelle, an der sich beide Lesarten unterscheiden (Buchstaben-Positionen), nie leer.
    static func difference(_ a: String, _ b: String) -> (first: Range<Int>, second: Range<Int>) {
        let x = Array(a), y = Array(b)
        let short = min(x.count, y.count)
        var start = 0
        while start < short, x[start] == y[start] { start += 1 }
        var end = 0
        while end < short - start, x[x.count - 1 - end] == y[y.count - 1 - end] { end += 1 }
        // Fehlt nur ein Buchstabe, gehört der davor dazu, damit in beiden Lesarten etwas markiert ist.
        if start > 0, x.count - end == start || y.count - end == start { start -= 1 }
        return (start..<max(start, x.count - end), start..<max(start, y.count - end))
    }

    static func letters(_ range: Range<Int>, of name: String) -> String {
        String(Array(name)[range.clamped(to: 0..<name.count)])
    }

    /// Wo die Buchstaben in der gedruckten Zeile stehen (0…1), aus den Buchstabenbreiten geschätzt.
    static func share(_ range: Range<Int>, of name: String) -> ClosedRange<CGFloat> {
        let font = UIFont.systemFont(ofSize: 40, weight: .bold)
        func width(_ count: Int) -> CGFloat { (String(name.prefix(count)) as NSString).size(withAttributes: [.font: font]).width }
        let all = max(width(name.count), 1)
        let low = width(range.lowerBound) / all
        return low...max(low, width(range.upperBound) / all)
    }
}
