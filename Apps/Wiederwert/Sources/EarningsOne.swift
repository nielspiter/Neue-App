import Foundation
import PhotoCore

/// Bündel O „Einnahmen: eine Zahl, ein Weg“ (WW-0261 bis WW-0264, Prüfung „Verkauft und danach“ vom 10.12.2026, Befunde
/// Q1–Q5, N1, N2, N4 und Soll D). Alles hier wirkt nur mit `PreviewFlag.earnings` (die Ansichten fragen den Schalter);
/// ohne ihn bleibt die Einnahmen-Seite wie bisher. Rein rechnend, damit ein Test es ohne Oberfläche prüfen kann.
enum EarningsOne {
    // MARK: WW-0261 (O-1) eine Quelle je Zahl

    /// Q1: EIN Durchschnitt für die ganze Seite (Kachel „Ø pro Teil“ und Zeile „Im Schnitt … je Sache“). Es zählen nur
    /// Verkäufe mit einem Betrag über 0; verschenkte Sachen ziehen den Schnitt nicht nach unten. `nil` ohne solche Verkäufe.
    static func averagePerSale(_ amounts: [Double]) -> Double? {
        let priced = amounts.filter { $0 > 0 }
        guard !priced.isEmpty else { return nil }
        return priced.reduce(0, +) / Double(priced.count)
    }

    /// Q5: Währung der Seite. Eine Währung, oder mehrere (dann sagt die Seite das, statt still zusammenzuzählen).
    enum Currency: Equatable {
        case single(String)
        case mixed([String])

        /// Währung für die Anzeige; bei gemischten die vorn stehende (Euro, sonst die häufigste), mit Hinweis auf der Seite.
        var code: String {
            switch self {
            case .single(let code): return code
            case .mixed(let codes): return codes.first ?? "EUR"
            }
        }

        var isMixed: Bool { if case .mixed = self { return true }; return false }

        /// Alle Währungen (für den Hinweis bei gemischten).
        var codes: [String] {
            switch self {
            case .single(let code): return [code]
            case .mixed(let codes): return codes
            }
        }
    }

    /// Eine Funktion für alle Beträge der Seite: Währungen der Verkäufe, ohne Angabe Euro (wie bisher überall). Bei mehreren
    /// steht vorn, womit die Seite formatiert: Euro, wenn dabei, sonst die häufigste (bei Gleichstand alphabetisch).
    static func currency(codes: [String]) -> Currency {
        let cleaned = codes.map { $0.trimmingCharacters(in: .whitespaces).uppercased() }.filter { !$0.isEmpty }
        var counts: [String: Int] = [:]
        for code in cleaned { counts[code, default: 0] += 1 }
        guard counts.count > 1 else { return .single(counts.keys.first ?? "EUR") }
        let primary = counts["EUR"] != nil ? "EUR"
            : counts.max { ($0.value, $1.key) < ($1.value, $0.key) }?.key ?? "EUR"
        return .mixed([primary] + counts.keys.filter { $0 != primary }.sorted())
    }

    /// Nur verkaufte Sachen zählen: Die Einnahmen sind Verkaufsbeträge. Eine noch nicht verkaufte Sache in CHF macht
    /// Euro-Einnahmen nicht zu Franken.
    static func currency(entries: [(sold: Bool, code: String)]) -> Currency {
        currency(codes: entries.filter { $0.sold }.map { $0.code })
    }

    static func currency(of items: [ClosetItem]) -> Currency {
        currency(entries: items.map { (sold: $0.stage.isSold, code: $0.stage.isSold ? ($0.analysis?.price.normalized.currency ?? "EUR") : "") })
    }

    /// Q3: Eine Rundung für alle Beträge der Seite: genau mit Cent wie die Karte „Einnahmen im Zeitraum“ (nichts wird
    /// gerundet). Ohne Schalter (`currency == nil`) wie bisher: ganze Euro.
    static func money(_ value: Double, currency: Currency?) -> String {
        guard let currency else { return Money.format(value) }
        return money(value, code: currency.code)
    }

    /// Die Regel selbst (mit Cent), auch für die Rechnung „Erlös je Börse“.
    static func money(_ value: Double, code: String) -> String {
        Money.format(value, currency: code, cents: true)
    }

    /// Q4: Inseratspreise mit Stückzahl, dieselbe Regel wie `StandOverview` (eigener bestätigter Preis × Stück).
    static func listingValue(_ entries: [(price: Double, units: Int)]) -> Double {
        entries.reduce(0) { $0 + max($1.price, 0) * Double(max($1.units, 1)) }
    }

    static func listingValue(of items: [ClosetItem]) -> Double {
        listingValue(items.filter { !$0.stage.isSold }.compactMap { item in
            Selling.stackPrice(of: item).map { (price: $0.price, units: ItemQuantity.units(of: item)) }
        })
    }

    // MARK: WW-0263 (O-3) nächster Schritt

    /// N1: Sachen, die du als online bestätigt hast und noch nicht verkauft sind (dort lässt sich ein Verkauf eintragen).
    static func sellable(_ items: [ClosetItem]) -> [ClosetItem] {
        items.filter { $0.stage == .listed }
    }

    // MARK: WW-0264 (O-4) Deine Verkäufe in Zahlen (Soll D, nur aus vorhandenen Daten)

    /// Abstand zwischen deinen zwei Eingaben „online bestätigt“ und „Verkauf eingetragen“. Das ist keine Verkaufsdauer bei der
    /// Börse; die Seite nennt es auch nicht so.
    struct EntryGap: Equatable {
        /// Mittel in ganzen Tagen (gerundet).
        let meanDays: Int
        /// Aus so vielen Verkäufen (nur solche mit beiden Zeitpunkten).
        let count: Int
    }

    /// Nur Verkäufe mit beiden Zeitpunkten (und „verkauft“ nicht vor „online“); ohne solche `nil` (keine Zeile).
    static func entryGap(_ pairs: [(listedAt: Date?, soldAt: Date?)], calendar: Calendar = .current) -> EntryGap? {
        var days: [Int] = []
        for pair in pairs {
            guard let listed = pair.listedAt, let sold = pair.soldAt, sold >= listed,
                  let day = calendar.dateComponents([.day], from: calendar.startOfDay(for: listed),
                                                    to: calendar.startOfDay(for: sold)).day else { continue }
            days.append(day)
        }
        guard !days.isEmpty else { return nil }
        let mean = Double(days.reduce(0, +)) / Double(days.count)
        return EntryGap(meanDays: Int(mean.rounded()), count: days.count)
    }

    static func entryGap(of items: [ClosetItem], calendar: Calendar = .current) -> EntryGap? {
        entryGap(items.filter { $0.stage.isSold }.map { (listedAt: $0.listedAt, soldAt: $0.soldAt) }, calendar: calendar)
    }

    /// Monate mit mindestens einem Verkauf, neuester zuerst (Monate ohne Verkauf bekommen keine Zeile).
    static func soldMonths(_ months: [MonthEarning]) -> [MonthEarning] {
        Array(months.filter { $0.sold > 0 }.reversed())
    }
}
