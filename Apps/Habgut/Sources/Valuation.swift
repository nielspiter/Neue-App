import Foundation

/// Wertspanne in Euro.
struct ValueRange: Equatable {
    var low: Double
    var high: Double

    static let zero = ValueRange(low: 0, high: 0)
    static func + (lhs: ValueRange, rhs: ValueRange) -> ValueRange {
        ValueRange(low: lhs.low + rhs.low, high: lhs.high + rhs.high)
    }

    var mid: Double { (low + high) / 2 }
    var isExact: Bool { abs(high - low) < 0.5 }
    var isZero: Bool { high <= 0 }

    /// "450 €" oder "450 – 600 €".
    var text: String {
        isExact ? Euro.euro(high) : "\(Euro.euro(low)) – \(Euro.euro(high))"
    }
}

enum Euro {
    /// Ganze Euro, z. B. "1.250 €".
    static func euro(_ value: Double) -> String {
        value.formatted(.currency(code: "EUR").precision(.fractionLength(0)))
    }

    /// Zahl für Tabellen (CSV), mit dem Dezimalzeichen der Sprache, ohne Tausenderpunkt.
    static func plain(_ value: Double) -> String {
        let text = String(format: "%.2f", value)
        return Locale.current.decimalSeparator == "," ? text.replacingOccurrences(of: ".", with: ",") : text
    }
}

/// Woher der Wert eines Eintrags stammt. Die App trennt das überall sichtbar.
enum ValueSource: String {
    /// Eigene Angabe: heutiger Neuwert.
    case own
    /// Kaufpreis mit Beleg-Foto.
    case receipt
    /// Schätzung der KI aus dem Foto.
    case estimated
    /// Noch kein Wert.
    case none

    var title: String { T("source.\(rawValue)") }

    var symbol: String {
        switch self {
        case .own: return "pencil.circle.fill"
        case .receipt: return "doc.text.fill"
        case .estimated: return "sparkles"
        case .none: return "questionmark.circle"
        }
    }
}

extension Item {
    var valueSource: ValueSource {
        if let own = ownNewValue, own > 0 { return .own }
        if receipt != nil, let price = purchasePrice, price > 0 { return .receipt }
        if aiHigh > 0 { return .estimated }
        return .none
    }

    /// Wert je Stück.
    var unitRange: ValueRange {
        switch valueSource {
        case .own: return ValueRange(low: ownNewValue ?? 0, high: ownNewValue ?? 0)
        case .receipt: return ValueRange(low: purchasePrice ?? 0, high: purchasePrice ?? 0)
        case .estimated: return ValueRange(low: min(aiLow, aiHigh), high: max(aiLow, aiHigh))
        case .none: return .zero
        }
    }

    var count: Int { max(quantity, 1) }

    /// Wert für alle Stücke zusammen.
    var totalRange: ValueRange {
        let unit = unitRange
        return ValueRange(low: unit.low * Double(count), high: unit.high * Double(count))
    }

    var hasReceipt: Bool { receipt != nil }
    var isValuable: Bool { Valuables.isValuable(category: category, flaggedByAI: aiValuable, unitHigh: unitRange.high) }

    /// Was für die Versicherung noch fehlt (Kaufdatum, Kaufpreis, Beleg, Foto).
    var missingForClaim: [String] {
        var missing: [String] = []
        if photo == nil { missing.append(T("missing.photo")) }
        if purchaseDate == nil { missing.append(T("missing.date")) }
        if (purchasePrice ?? 0) <= 0 { missing.append(T("missing.price")) }
        if receipt == nil, unitRange.high >= Valuables.receiptWorthFrom { missing.append(T("missing.receipt")) }
        return missing
    }
}

/// Wertsachen haben in der Hausratversicherung oft eine eigene, niedrigere Grenze.
/// Wertsache ist eine Frage der Art (Schmuck, Uhren, Kunst, Antiquitäten, Sammlungen, Pelze), nicht des Preises:
/// ein teures Sofa oder ein Laptop zählt nicht dazu und darf die Wertsachen-Grenze nicht scheinbar sprengen.
enum Valuables {
    /// Ab diesem Wert je Stück lohnt sich ein Beleg-Foto besonders.
    static let receiptWorthFrom = 250.0

    static func isValuable(category: ItemCategory, flaggedByAI: Bool, unitHigh: Double) -> Bool {
        if category == .jewelryWatches || category == .artCollectibles { return true }
        // Die KI markiert nur echte Wertsachen-Arten (z. B. Pelz, Silberbesteck); Möbel und Technik nie.
        let neverValuables: Set<ItemCategory> = [.furniture, .electronics, .appliance]
        return flaggedByAI && !neverValuables.contains(category)
    }
}

/// Summen über beliebig viele Einträge.
struct Totals: Equatable {
    var all: ValueRange = .zero
    /// Teil, der durch Beleg oder eigene Angabe feststeht.
    var fixed: Double = 0
    /// Teil, der nur von der KI geschätzt ist.
    var estimated: ValueRange = .zero
    var valuables: ValueRange = .zero
    var itemCount = 0
    var pieceCount = 0
    var receiptCount = 0
    var withoutValue = 0

    init() {}

    init(items: [Item]) {
        for item in items {
            let range = item.totalRange
            all = all + range
            itemCount += 1
            pieceCount += item.count
            if item.hasReceipt { receiptCount += 1 }
            switch item.valueSource {
            case .own, .receipt: fixed += range.high
            case .estimated: estimated = estimated + range
            case .none: withoutValue += 1
            }
            if item.isValuable { valuables = valuables + range }
        }
    }

    /// Anteil der Einträge mit Beleg (0…1).
    var receiptShare: Double { itemCount == 0 ? 0 : Double(receiptCount) / Double(itemCount) }
}

/// Abgleich mit der Versicherungssumme. Alles auf dem Gerät gerechnet, mit Faustregeln der
/// Stiftung Warentest (Stand 2026): 650 € je Quadratmeter, Wertsachen oft bis 20 % der Summe.
struct InsuranceCheck: Equatable {
    static let flatRatePerSqm = 650.0
    static let valuablesShare = 0.20
    static let claimDeadlineDays = 14

    var totals: Totals
    /// 0 = unbekannt.
    var insuredSum: Double
    /// 0 = unbekannt.
    var livingArea: Double

    enum Status: String {
        case unknown, ok, borderline, under
        var title: String { T("check.status.\(rawValue)") }
        var detail: String { T("check.status.\(rawValue).d") }
        var symbol: String {
            switch self {
            case .unknown: return "questionmark.circle.fill"
            case .ok: return "checkmark.shield.fill"
            case .borderline: return "exclamationmark.shield.fill"
            case .under: return "xmark.shield.fill"
            }
        }
    }

    var flatRate: Double { livingArea * Self.flatRatePerSqm }

    var status: Status {
        guard insuredSum > 0, !totals.all.isZero else { return .unknown }
        if totals.all.low > insuredSum { return .under }
        if totals.all.high > insuredSum { return .borderline }
        return .ok
    }

    /// Wie viel Prozent der Summe die Liste schon ausmacht (obere Grenze).
    var coverage: Double { insuredSum > 0 ? totals.all.high / insuredSum : 0 }

    var valuablesLimit: Double { insuredSum * Self.valuablesShare }
    var valuablesOverLimit: Bool { insuredSum > 0 && totals.valuables.high > valuablesLimit }

    /// Summe liegt unter der Faustregel (650 € je m²).
    var belowFlatRate: Bool { insuredSum > 0 && livingArea > 0 && insuredSum < flatRate }

    /// Beispiel für die Kürzung bei Unterversicherung: Von 1.000 € Schaden würde etwa so viel gezahlt.
    /// Gerechnet mit der Mitte der Spanne. nil, wenn nicht unterversichert.
    func payout(forDamage damage: Double = 1_000) -> Double? {
        guard insuredSum > 0, totals.all.mid > insuredSum else { return nil }
        return (damage * insuredSum / totals.all.mid).rounded()
    }

    /// Vorschlag: Summe, die mindestens die obere Grenze der Liste und die Faustregel abdeckt, auf 1.000 € gerundet.
    var suggestedSum: Double {
        let target = max(totals.all.high, flatRate)
        return (target / 1_000).rounded(.up) * 1_000
    }
}

/// Schadensfall: Frist und Zählung.
enum Claim {
    static func deadline(from date: Date, calendar: Calendar = .current) -> Date {
        calendar.date(byAdding: .day, value: InsuranceCheck.claimDeadlineDays, to: date) ?? date
    }

    static func daysLeft(from date: Date, now: Date = .now, calendar: Calendar = .current) -> Int {
        let start = calendar.startOfDay(for: now)
        let end = calendar.startOfDay(for: deadline(from: date, calendar: calendar))
        return calendar.dateComponents([.day], from: start, to: end).day ?? 0
    }
}

/// Beträge eintippen und anzeigen.
enum Amount {
    /// Liest "1.299,50", "1299.5" oder "1299" als Zahl.
    static func parse(_ text: String) -> Double? {
        var clean = text.replacingOccurrences(of: "€", with: "").replacingOccurrences(of: " ", with: "")
        if clean.contains(",") {
            clean = clean.replacingOccurrences(of: ".", with: "").replacingOccurrences(of: ",", with: ".")
        } else if clean.filter({ $0 == "." }).count > 1 {
            clean = clean.replacingOccurrences(of: ".", with: "")
        } else if let dot = clean.firstIndex(of: "."), clean[clean.index(after: dot)...].count == 3 {
            // "1.299" ist im Deutschen eintausendzweihundertneunundneunzig.
            clean = clean.replacingOccurrences(of: ".", with: "")
        }
        guard let value = Double(clean), value > 0 else { return nil }
        return value
    }

    static func format(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0...2)).grouping(.never))
    }
}

extension Double {
    func rounded(toPlaces places: Int) -> Double {
        let factor = pow(10, Double(places))
        return (self * factor).rounded() / factor
    }
}
