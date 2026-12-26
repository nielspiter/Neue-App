import Foundation

/// Betrag beim Tippen. Gemerkt wird nur, was zählt: Ziffern und höchstens ein Dezimalzeichen („10340,5“). Die Tausenderzeichen kommen
/// erst in der Anzeige dazu, genau wie in den Beträgen daneben („10.340,5“); der gespeicherte Wert sieht sie nie.
struct AmountTyping {
    struct Result: Equatable {
        let raw: String
        /// Schreibmarke: so viele Zeichen von `raw` stehen links davon.
        let caret: Int
    }

    static let maximumDigits = 9

    let locale: Locale
    let separator: Character

    init(locale: Locale = MRLanguage.locale) {
        self.locale = locale
        separator = locale.decimalSeparator?.first ?? ","
    }

    private static func isDigit(_ c: Character) -> Bool { "0123456789".contains(c) }
    private func counts(_ c: Character) -> Bool { Self.isDigit(c) || c == separator }

    /// Mit Tausenderzeichen der Region, ob ab vier oder fünf Stellen, entscheidet sie auch („2.340“, auf Polnisch „2340“).
    func shown(_ raw: String) -> String {
        let whole = String(raw.prefix { $0 != separator })
        return grouped(whole) + raw.dropFirst(whole.count)
    }

    private func grouped(_ whole: String) -> String {
        guard whole.count > 3, whole.allSatisfy(Self.isDigit), let value = Decimal(string: whole) else { return whole }
        let text = value.formatted(.currency(code: "EUR").precision(.fractionLength(0)).locale(locale))
        guard let first = text.firstIndex(where: Self.isDigit), let last = text.lastIndex(where: Self.isDigit) else { return whole }
        let out = String(text[first...last])
        return out.filter(Self.isDigit) == whole && !out.contains(separator) ? out : whole
    }

    /// Stelle der Schreibmarke in `shown`: gleich hinter ihrer Ziffer, nie hinter einem Tausenderzeichen.
    func position(_ caret: Int, in shown: String) -> Int {
        var seen = 0
        guard caret > 0 else { return 0 }
        for (i, c) in shown.enumerated() where counts(c) {
            seen += 1
            if seen == caret { return i + 1 }
        }
        return shown.count
    }

    /// Eine Eingabe in `shown`: Tippen, Löschen oder Einfügen. `nil` = geht nicht (zweites Komma, dritte Nachkommastelle, kein Betrag),
    /// dann bleibt alles, wie es ist.
    func edit(_ shown: String, _ range: NSRange, _ new: String) -> Result? {
        guard let added = insertion(new) else { return nil }
        let all = Array(shown)
        let low = min(max(range.location, 0), all.count), high = min(low + max(range.length, 0), all.count)
        var before = all[..<low].filter(counts)
        // Löschen vor einem Tausenderzeichen meint die Ziffer davor.
        if added.isEmpty, low < high, !all[low..<high].contains(where: counts), !before.isEmpty { before.removeLast() }
        var text = before + Array(added) + all[high...].filter(counts)
        var caret = before.count + added.count
        guard text.filter({ $0 == separator }).count <= 1 else { return nil }
        if text.first == separator {
            text.insert("0", at: 0)
            caret += 1
        }
        while text.count > 1, text[0] == "0", text[1] != separator {
            text.removeFirst()
            caret = max(0, caret - 1)
        }
        let whole = text.prefix { $0 != separator }.count
        guard added.isEmpty || (whole <= Self.maximumDigits && text.count - whole <= 3) else { return nil }
        return Result(raw: String(text), caret: caret)
    }

    /// Getipptes oder Eingefügtes in unserer Schreibweise; „1.234,56 €“ aus einem anderen Programm wird zu „1234,56“.
    private func insertion(_ new: String) -> String? {
        if new.allSatisfy(Self.isDigit) { return new }
        if let first = new.first, ",.".contains(first), new.dropFirst().allSatisfy(Self.isDigit) { return String(separator) + new.dropFirst() }
        return Decimal.parse(new).map { $0.typed(locale) }
    }
}
