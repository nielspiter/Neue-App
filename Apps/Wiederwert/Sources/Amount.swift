import Foundation

/// Nachprüfung 22.12.2026 (N6): der eine Leser für eingetippte Beträge (Preis, Einkaufspreis, Verkaufserlös, Preis im
/// Börsen-Formular). „1.299“, „1.299,00“ und „1299“ sind 1299, nicht 1,30. Was sich nicht eindeutig lesen lässt, wird
/// abgelehnt statt geraten.
enum Amount {
    /// Betrag größer oder gleich null; `nil`, wenn leer, kein Betrag oder zweideutig.
    static func parse(_ text: String, locale: Locale = .current) -> Double? {
        var rest = text
        for sign in ["EUR", "CHF", "PLN", "Fr.", "Fr", "€", "$", "£", "zł", "VB"] {
            rest = rest.replacingOccurrences(of: sign, with: "", options: .caseInsensitive)
        }
        // Leerzeichen (auch schmale) und Hochkommas trennen nur Tausender: „1 299“, „1’299“.
        let digits = "0123456789"
        rest.removeAll { $0.isWhitespace || "'’".contains($0) }
        guard !rest.isEmpty, rest.contains(where: { digits.contains($0) }), rest.allSatisfy({ digits.contains($0) || $0 == "." || $0 == "," })
        else { return nil }

        let marks = rest.filter { !digits.contains($0) }
        guard let last = marks.last else { return Double(rest) }
        let kinds = Set(marks)
        let tail = rest.split(separator: last, omittingEmptySubsequences: false).last ?? ""

        if kinds.count == 2 {
            // „1.299,00“ und „1,299.00“: Das letzte Zeichen trennt die Cent und kommt nur einmal vor.
            let other: Character = last == "," ? "." : ","
            let parts = rest.split(separator: last, omittingEmptySubsequences: false).map(String.init)
            guard parts.count == 2, parts[1].count <= 2, let whole = grouped(parts[0], by: other) else { return nil }
            return Double(whole + "." + (parts[1].isEmpty ? "0" : parts[1]))
        }
        // Mehrfach dasselbe Zeichen: nur als Tausender lesbar („1.299.000“).
        if marks.count > 1 { return grouped(rest, by: last).flatMap(Double.init) }
        // Ein Zeichen, höchstens zwei Stellen danach: Cent, egal ob Punkt oder Komma.
        if tail.count <= 2 {
            let value = rest.replacingOccurrences(of: String(last), with: ".")
            return Double((value.hasPrefix(".") ? "0" : "") + value + (tail.isEmpty ? "0" : ""))
        }
        // Drei Stellen danach: Tausender, wenn dieses Zeichen in der Sprache des Nutzers nicht die Cent trennt; sonst zweideutig.
        guard String(last) != (locale.decimalSeparator ?? ","), let whole = grouped(rest, by: last) else { return nil }
        return Double(whole)
    }

    /// „1.299.000“ → „1299000“; `nil`, wenn die Gruppen nicht stimmen (z. B. „12.99.1“ oder „0.299“).
    private static func grouped(_ text: String, by mark: Character) -> String? {
        let parts = text.split(separator: mark, omittingEmptySubsequences: false).map(String.init)
        guard let first = parts.first, (1...3).contains(first.count) || parts.count == 1 else { return nil }
        guard parts.count == 1 || (first.first != "0" && parts.dropFirst().allSatisfy { $0.count == 3 }) else { return nil }
        return parts.joined()
    }
}
