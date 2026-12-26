import Foundation
import PhotoCore

/// Die Preiszeile im Inseratstext („Preis: 28 € VB“) nennt immer den Preis, der im Preisfeld derselben Börse steht (P2, 26.12.2026).
/// Bisher blieb sie beim gemeinsamen Preis, auch wenn eine Börse einen eigenen hatte: Der Käufer las dann zwei Preise.
/// Erkannt wird sie am Muster, gleich mit welchem Betrag und in welcher der acht Sprachen (Q1, Q2): So zieht auch eine Zeile mit, die mit
/// dem Text einer anderen Börse kam oder vor diesem Stand gespeichert wurde. Im gespeicherten Text steht dafür ein Platzhalter. Jeder
/// andere Satz mit einem Betrag („Neupreis 80 €“) bleibt, wie er ist. Reine Regeln ohne Ansicht.
enum PriceLine {
    static let placeholder = "{{preis}}"

    struct Found: Equatable {
        let line: String
        let kind: PriceKind?
        let currency: String
        /// `nil` bei „Zu verschenken“.
        let amount: Double?
    }

    // MARK: Erkennen

    private struct Template {
        let kind: PriceKind?
        let before: String
        let after: String
    }

    /// Die Zeilen, die Etikami schreibt, in allen Sprachen: Anfang und Ende um den Betrag.
    private static let templates: [Template] = {
        let keys: [(String, PriceKind?)] = [("listing.f.price", nil), ("listing.f.price.fixed", .fixed), ("listing.f.price.negotiable", .negotiable)]
        return AppLanguage.codes.flatMap { code in
            keys.compactMap { key, kind -> Template? in
                guard let parts = AppLanguage.text(key, in: code).map(plain)?.components(separatedBy: "%@"), parts.count == 2 else { return nil }
                return Template(kind: kind, before: parts[0], after: parts[1])
            }
        }
    }()
    private static let giveaways: Set<String> = Set(AppLanguage.codes.compactMap { AppLanguage.text("listing.f.giveaway", in: $0).map(plain) })

    private static let number = "\\d{1,3}(?:[.,'’ ]\\d{3})+(?:[.,]\\d{1,2})?|\\d+(?:[.,]\\d{1,2})?"
    private static let sign = "€|EUR|CHF|£GB|£|GBP|US\\$|\\$US|\\$|USD|zł|PLN"
    private static let codes = ["€": "EUR", "£": "GBP", "£GB": "GBP", "US$": "USD", "$US": "USD", "$": "USD", "zł": "PLN"]
    /// Ein Betrag mit genau einem Währungszeichen davor oder dahinter, so wie `Money` ihn schreibt.
    private static let money = try? NSRegularExpression(pattern: "^(?:(\(sign)) ?(\(number))|(\(number)) ?(\(sign)))$")

    /// Geschützte und schmale Leerzeichen wie gewöhnliche; Leerzeichen am Rand zählen nicht.
    private static func plain(_ text: String) -> String {
        String(text.map { "\u{00A0}\u{202F}\u{2009}".contains($0) ? " " : $0 })
    }

    /// Ist diese Zeile genau nach dem Muster von Etikami geschrieben?
    static func read(_ row: String) -> Found? {
        let text = plain(row).trimmingCharacters(in: .whitespaces)
        if giveaways.contains(text) { return Found(line: row, kind: .giveaway, currency: "EUR", amount: nil) }
        for template in templates where text.hasPrefix(template.before) && text.hasSuffix(template.after)
            && text.count > template.before.count + template.after.count {
            let middle = String(text.dropFirst(template.before.count).dropLast(template.after.count))
            if let sum = amount(in: middle) { return Found(line: row, kind: template.kind, currency: sum.currency, amount: sum.amount) }
        }
        return nil
    }

    private static func amount(in text: String) -> (amount: Double, currency: String)? {
        guard let match = money?.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)) else { return nil }
        func group(_ index: Int) -> String? { Range(match.range(at: index), in: text).map { String(text[$0]) } }
        guard let digits = group(2) ?? group(3), let symbol = group(1) ?? group(4), let sum = value(of: digits) else { return nil }
        return (sum, codes[symbol] ?? symbol)
    }

    /// „1.299,50“ und „1,299.50“: Nur ein Trennzeichen mit höchstens zwei Ziffern dahinter trennt Cent ab.
    private static func value(of digits: String) -> Double? {
        let parts = digits.components(separatedBy: CharacterSet(charactersIn: ".,"))
        let whole = digits.filter(\.isNumber)
        guard parts.count > 1, let last = parts.last, last.count < 3 else { return Double(whole) }
        return Double(String(whole.dropLast(last.count)) + "." + last)
    }

    /// Welche Zeile des Textes ist die von Etikami? Sieht eine zweite genauso aus (zwei Teile in einem Text), gilt die mit einem bekannten
    /// Preis; die andere gehört dem Nutzer.
    private static func ownRow(_ rows: [String], prices: [Double?]) -> Int? {
        if let index = rows.firstIndex(of: placeholder) { return index }
        let known = prices.compactMap { $0 }
        var first: Int?
        for (offset, row) in rows.enumerated() {
            guard let found = read(row) else { continue }
            if let amount = found.amount, known.contains(where: { same($0, amount) }) { return offset }
            if first == nil { first = offset }
        }
        return first
    }

    private static func same(_ one: Double, _ other: Double) -> Bool { abs(one - other) < 0.005 }

    /// Die von Etikami geschriebene Zeile; `price`: der Preis, zu dem sie gehört.
    static func find(in text: String, price: Double?) -> Found? {
        let rows = text.components(separatedBy: "\n")
        return ownRow(rows, prices: [price]).flatMap { read(rows[$0]) }
    }

    // MARK: Schreiben

    /// Beschreibung passend zu Preis und Preisart dieser Börse. `proposal`: Felder ohne die eigenen Werte der Börse.
    static func synced(_ steps: [BoerseStep], proposal: [BoerseStep], boerse: Boerse?) -> [BoerseStep] {
        guard let index = steps.firstIndex(where: { $0.field == .description }) else { return steps }
        let base = value(.description, proposal).flatMap { find(in: $0, price: amount(proposal)) }
        let line = wanted(steps, proposal: proposal, base: base, boerse: boerse)
        let old = steps[index]
        let rows = old.value.components(separatedBy: "\n")
        let own = ownRow(rows, prices: [amount(proposal), amount(steps)])
        var kept: [String] = []
        for (offset, row) in rows.enumerated() {
            if offset == own {
                if let line { kept.append(line) }
            } else if row != placeholder {
                kept.append(row)
            }
        }
        var result = steps
        result[index] = BoerseStep(field: .description, value: kept.joined(separator: "\n"), source: old.source, copies: old.copies)
        return result
    }

    /// Vor dem Speichern eines eigenen Textes: Die Zeile von Etikami wird zum Platzhalter. `prices`: die Beträge, die dort gerade gelten.
    static func masked(_ text: String, prices: [Double?]) -> String {
        var rows = text.components(separatedBy: "\n")
        guard let index = ownRow(rows, prices: prices) else { return text }
        rows[index] = placeholder
        return rows.joined(separator: "\n")
    }

    static func masked(_ text: String, shown steps: [BoerseStep]) -> String { masked(text, prices: [amount(steps)]) }

    private static func wanted(_ steps: [BoerseStep], proposal: [BoerseStep], base: Found?, boerse: Boerse?) -> String? {
        guard let price = amount(steps) else { return base?.line }
        let before = value(.priceKind, proposal), after = value(.priceKind, steps)
        var kind = base?.kind == .giveaway ? nil : base?.kind
        // Nur Kleinanzeigen nennt die Preisart im Text.
        if before != after { kind = boerse?.id == .kleinanzeigen ? Self.kind(after, boerse: boerse) : nil }
        return PriceKind.listingLine(price: price, kind: kind, platform: .kleinanzeigen, currency: base?.currency ?? "EUR")
    }

    private static func kind(_ word: String?, boerse: Boerse?) -> PriceKind? {
        guard let word else { return nil }
        return PriceKind.withAmount.first { [$0.label, $0.shownLabel, boerse?.words.priceWord($0) ?? $0.label].contains(word) }
    }

    private static func value(_ field: BoerseField, _ steps: [BoerseStep]) -> String? { steps.first { $0.field == field }?.value }

    static func amount(_ steps: [BoerseStep]) -> Double? { value(.price, steps).flatMap { Selling.parsePrice($0) } }

    // MARK: Hinweis vor dem Formular

    /// Der Text nennt einen anderen Preis als das Preisfeld (beide in Euro usw., wie sie dort stehen).
    struct Mismatch: Equatable {
        let inText: Double
        let inField: Double
    }

    /// Hat der Nutzer die Preiszeile selbst umgeschrieben („VB 25 €“, „Preis 25 € inkl. Versand“), bleibt sein Wortlaut. Nennt er einen anderen
    /// Betrag als das Preisfeld, sagt Etikami das vor dem Öffnen. Andere Beträge im Text („Neupreis 80 €“) sind keine Preisangabe, und steht
    /// der richtige Preis irgendwo als Angabe da, ist nichts zu sagen.
    static func mismatch(_ steps: [BoerseStep]) -> Mismatch? {
        guard let price = amount(steps), let text = value(.description, steps) else { return nil }
        let rows = text.components(separatedBy: "\n")
        let lines = rows.compactMap { read($0)?.amount }
        let stated = lines.isEmpty ? rows.flatMap(statedAmounts) : lines
        guard !stated.isEmpty, !stated.contains(where: { same($0, price) }), let first = stated.first else { return nil }
        return Mismatch(inText: first, inField: price)
    }

    /// Beträge, die der Text als seinen Preis nennt: nach „Preis“ am Zeilenanfang oder neben „VB“, „Festpreis“ und ihren Übersetzungen.
    static func statedAmounts(_ row: String) -> [Double] {
        guard let statement else { return [] }
        let text = plain(row)
        return statement.matches(in: text, range: NSRange(text.startIndex..., in: text)).compactMap { match -> Double? in
            for group in 1..<match.numberOfRanges {
                if let range = Range(match.range(at: group), in: text) { return value(of: String(text[range])) }
            }
            return nil
        }
    }

    private static let statement: NSRegularExpression? = {
        func either(_ words: [String]) -> String {
            Set(words.map { plain($0).trimmingCharacters(in: CharacterSet.letters.inverted) }).filter { !$0.isEmpty }
                .sorted { ($0.count, $0) > ($1.count, $1) }.map(NSRegularExpression.escapedPattern(for:)).joined(separator: "|")
        }
        let label = either(templates.filter { $0.kind == nil }.map(\.before))
        let kinds = either(templates.map(\.after) + AppLanguage.codes.flatMap { code in
            ["price.kind.fixed", "price.kind.negotiable"].compactMap { AppLanguage.text($0, in: code) }
        } + ["Verhandlungsbasis", "FP"])
        guard !label.isEmpty, !kinds.isEmpty else { return nil }
        let unit = "\(sign)|euros?", gap = "[^\\p{L}\\d€$£\\n]*"
        let digits = "(?:\(unit))?\\s?(\(number))"
        let patterns = [
            // „Preis 25 €“, „Preis: VB 25,-“ am Anfang der Zeile
            "^[^\\p{L}\\d]*(?:\(label))(?!\\p{L})\(gap)(?:(?:\(kinds))(?!\\p{L})\(gap))?\(digits)(?=\\s?(?:\(unit)|,-|$))",
            "^[^\\p{L}\\d]*(?:\(label))(?!\\p{L})\(gap)(?:(?:\(kinds))(?!\\p{L})\(gap))?(?:\(unit))\\s?(\(number))",
            // „25 € VB“, „Festpreis 25 €“
            "(?<![\\p{L}\\d.,])(\(number))\\s?(?:\(unit))\\s?(?:\(kinds))(?!\\p{L})",
            "(?<!\\p{L})(?:\(kinds))(?!\\p{L})\(gap)(\(number))\\s?(?:\(unit))",
        ]
        return try? NSRegularExpression(pattern: patterns.joined(separator: "|"), options: [.caseInsensitive])
    }()
}
