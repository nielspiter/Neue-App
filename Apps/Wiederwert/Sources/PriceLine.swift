import Foundation
import PhotoCore

/// Die Preiszeile im Inseratstext („Preis: 28 € VB“) nennt immer den Preis, der im Preisfeld derselben Börse steht (P2, 26.12.2026).
/// Bisher blieb sie beim gemeinsamen Preis, auch wenn eine Börse einen eigenen hatte: Der Käufer las dann zwei Preise.
/// Nur die Zeile, die Etikami selbst geschrieben hat, zieht mit. In einem vom Nutzer geänderten Text steht dafür ein Platzhalter; hat er
/// die Zeile gelöscht oder umgeschrieben, bleibt sein Wortlaut. Reine Regeln ohne Ansicht.
enum PriceLine {
    static let placeholder = "{{preis}}"
    private static let currencies = ["EUR", "CHF", "GBP", "USD", "PLN"]

    struct Found: Equatable {
        let line: String
        let kind: PriceKind?
        let currency: String
    }

    /// Die von Etikami geschriebene Zeile zu diesem Preis (auch „Zu verschenken“); `nil`: Es gibt keine.
    static func find(in text: String, price: Double?) -> Found? {
        let lines = Set(text.components(separatedBy: "\n"))
        if let price {
            let kinds: [PriceKind?] = [nil, .fixed, .negotiable]
            for currency in currencies {
                for kind in kinds {
                    guard let line = PriceKind.listingLine(price: price, kind: kind, platform: .kleinanzeigen, currency: currency),
                          lines.contains(line) else { continue }
                    return Found(line: line, kind: kind, currency: currency)
                }
            }
        }
        let free = T("listing.f.giveaway")
        return lines.contains(free) ? Found(line: free, kind: .giveaway, currency: "EUR") : nil
    }

    /// Beschreibung passend zu Preis und Preisart dieser Börse. `proposal`: Felder ohne die eigenen Werte der Börse.
    static func synced(_ steps: [BoerseStep], proposal: [BoerseStep], boerse: Boerse?) -> [BoerseStep] {
        guard let index = steps.firstIndex(where: { $0.field == .description }) else { return steps }
        let base = value(.description, proposal).flatMap { find(in: $0, price: amount(proposal)) }
        let line = wanted(steps, proposal: proposal, base: base, boerse: boerse)
        let old = steps[index]
        let text = old.value.components(separatedBy: "\n").compactMap { row -> String? in
            row == placeholder || row == base?.line ? line : row
        }.joined(separator: "\n")
        var result = steps
        result[index] = BoerseStep(field: .description, value: text, source: old.source, copies: old.copies)
        return result
    }

    /// Vor dem Speichern eines eigenen Textes: Die Zeile, die gerade zu sehen war, wird zum Platzhalter.
    static func masked(_ text: String, shown steps: [BoerseStep]) -> String {
        guard let shown = value(.description, steps), let found = find(in: shown, price: amount(steps)) else { return text }
        return text.components(separatedBy: "\n").map { $0 == found.line ? placeholder : $0 }.joined(separator: "\n")
    }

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

    private static func amount(_ steps: [BoerseStep]) -> Double? {
        value(.price, steps).flatMap { Selling.parsePrice($0) }
    }
}
