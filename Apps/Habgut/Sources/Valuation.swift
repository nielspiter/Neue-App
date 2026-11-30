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

    /// Genaue Beträge nur, wenn der Wert genau ist (eigene Angabe, Kaufpreis); sonst gerundet mit „etwa“ (Messlatte Nr. 38):
    /// "450 €" oder "etwa 4.700 bis 7.500 €".
    var text: String { text(approximate: !isExact) }

    /// Wie `text`, aber eine Schätzung wird auch dann mit „etwa“ gezeigt, wenn untere und obere Grenze gleich sind.
    func text(approximate: Bool) -> String {
        if !approximate { return isExact ? Euro.euro(high) : "\(Euro.euro(low)) – \(Euro.euro(high))" }
        let r = rounded
        if r.isExact { return T("approx.one", Euro.euro(r.high)) }
        return T("approx.range", Euro.number(r.low), Euro.euro(r.high))
    }

    /// Kurzform ohne „etwa“ für Stellen, an denen „etwa“ schon daneben steht: "4.700 – 7.500 €".
    func short(approximate: Bool) -> String {
        guard approximate else { return text(approximate: false) }
        let r = rounded
        return r.isExact ? Euro.euro(r.high) : "\(Euro.euro(r.low)) – \(Euro.euro(r.high))"
    }

    /// Auf glatte Beträge gerundet; die Stufe wächst mit der Größe (5, 10, 100, 1.000 €).
    var rounded: ValueRange {
        ValueRange(low: Self.round(low), high: max(Self.round(high), Self.round(low)))
    }

    static func round(_ value: Double) -> Double {
        let step: Double
        switch abs(value) {
        case ..<100: step = 5
        case ..<1_000: step = 10
        case ..<20_000: step = 100
        default: step = 1_000
        }
        return (value / step).rounded() * step
    }
}

enum Euro {
    /// Ganze Euro, z. B. "1.250 €".
    static func euro(_ value: Double) -> String {
        value.formatted(.currency(code: "EUR").precision(.fractionLength(0)))
    }

    /// Ganze Zahl ohne Währungszeichen, z. B. "4.700".
    static func number(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0)))
    }

    /// Zahl für Tabellen (CSV), mit dem Dezimalzeichen der Sprache, ohne Tausenderpunkt.
    static func plain(_ value: Double) -> String {
        let text = String(format: "%.2f", value)
        return Locale.current.decimalSeparator == "," ? text.replacingOccurrences(of: ".", with: ",") : text
    }
}

/// Woher der heutige Wert eines Eintrags stammt. Kaufpreis und Beleg sind Nachweise und werden getrennt geführt;
/// der Kaufpreis zählt nur dann als Wert, wenn es weder eine eigene Angabe noch eine Schätzung gibt.
enum ValueSource: String {
    /// Eigene Angabe: heutiger Neuwert.
    case own
    /// Schätzung der KI aus dem Foto.
    case estimated
    /// Nur der Kaufpreis ist bekannt (kein heutiger Neuwert).
    case purchase
    /// Noch kein Wert.
    case none

    var title: String { T("source.\(rawValue)") }

    var symbol: String {
        switch self {
        case .own: return "pencil.circle.fill"
        case .estimated: return "sparkles"
        case .purchase: return "cart.fill"
        case .none: return "questionmark.circle"
        }
    }
}

extension Item {
    var valueSource: ValueSource {
        if let own = ownNewValue, own > 0 { return .own }
        if aiHigh > 0 { return .estimated }
        if let price = purchasePrice, price > 0 { return .purchase }
        return .none
    }

    /// Heutiger Wert je Stück.
    var unitRange: ValueRange {
        switch valueSource {
        case .own: return ValueRange(low: ownNewValue ?? 0, high: ownNewValue ?? 0)
        case .estimated: return ValueRange(low: min(aiLow, aiHigh), high: max(aiLow, aiHigh))
        case .purchase: return ValueRange(low: purchasePrice ?? 0, high: purchasePrice ?? 0)
        case .none: return .zero
        }
    }

    var count: Int { max(quantity, 1) }

    /// Heutiger Wert für alle Stücke zusammen.
    var totalRange: ValueRange {
        let unit = unitRange
        return ValueRange(low: unit.low * Double(count), high: unit.high * Double(count))
    }

    /// Kaufpreis für alle Stücke zusammen, getrennt vom heutigen Wert; nil, wenn unbekannt.
    var purchaseTotal: Double? {
        guard let price = purchasePrice, price > 0 else { return nil }
        return price * Double(count)
    }

    var hasReceipt: Bool { receipt != nil }

    // MARK: Offener Zustand (Messlatte Nr. 37)
    // Ein Wert ist bestätigt, wenn er vom Nutzer stammt (eigene Angabe oder Kaufpreis). Eine KI-Schätzung bleibt offen,
    // eine unsichere erst recht. Alle Ansichten (Summe, Raum, Versicherung, Schadensliste, PDF, Tabelle) lesen diese Werte.

    /// Wert vom Nutzer bestätigt (und die Anzahl nicht nur aus dem Foto gezählt).
    var isValueConfirmed: Bool { (valueSource == .own || valueSource == .purchase) && !isCountEstimated }
    /// Anzahl aus dem Foto gezählt und noch nicht bestätigt, z. B. „etwa 60 Bücher“ (Messlatte Nr. 38).
    var isCountEstimated: Bool { !quantityConfirmed && count > 1 }
    /// Summe dieses Eintrags ist eine Schätzung (KI-Wert oder geschätzte Anzahl).
    var isValueApproximate: Bool { valueSource == .estimated || isCountEstimated }
    /// Wert des Eintrags zum Anzeigen: genau bei eigener Angabe oder Kaufpreis, sonst gerundet mit „etwa“.
    var valueText: String { totalRange.isZero ? "–" : totalRange.text(approximate: isValueApproximate) }
    /// "Sofa", "2 × Regal" oder "etwa 60 × Bücher".
    func titleWithCount(_ name: String) -> String {
        if isCountEstimated { return T("qty.about", "\(count)", name) }
        return count > 1 ? "\(count) × \(name)" : name
    }
    /// KI-Schätzung, bei der die KI selbst unsicher war (oder keine Angabe machte).
    var isUnsureEstimate: Bool { valueSource == .estimated && (aiLevel ?? .low) == .low }
    /// Bezeichnung der Wertquelle für Listen, PDF und Tabelle; eine unsichere Schätzung heißt überall so.
    var valueLabel: String { isUnsureEstimate ? T("source.estimated.unsure") : valueSource.title }
    /// Wertsache nur auf Hinweis der KI; die Art hat der Nutzer nicht als Schmuck/Kunst eingeordnet.
    var isValuableByHintOnly: Bool { isValuable && !Valuables.byKind.contains(category) }
    /// "Wertsache" oder "Wertsache? (KI-Hinweis)".
    var valuableLabel: String { isValuableByHintOnly ? T("valuable.hint") : T("pdf.valuable") }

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

/// Wertsachen haben in der Hausratversicherung oft eine eigene Grenze; welche, steht im Vertrag.
/// Wertsache ist eine Frage der Art (Schmuck, Uhren, Kunst, Antiquitäten, Sammlungen, Pelze), nicht des Preises:
/// ein teures Sofa oder ein Laptop zählt nicht dazu.
enum Valuables {
    /// Ab diesem Wert je Stück lohnt sich ein Beleg-Foto besonders.
    static let receiptWorthFrom = 250.0

    /// Arten, die immer als Wertsache zählen.
    static let byKind: Set<ItemCategory> = [.jewelryWatches, .artCollectibles]

    static func isValuable(category: ItemCategory, flaggedByAI: Bool, unitHigh: Double) -> Bool {
        if byKind.contains(category) { return true }
        // Die KI markiert nur echte Wertsachen-Arten (z. B. Pelz, Silberbesteck); Möbel und Technik nie.
        let neverValuables: Set<ItemCategory> = [.furniture, .electronics, .appliance]
        return flaggedByAI && !neverValuables.contains(category)
    }
}

/// Summen über beliebig viele Einträge. Heutiger Wert, Kaufpreise und Belege werden getrennt gezählt.
struct Totals: Equatable {
    /// Heutiger Wert aller Einträge (Spanne, solange Schätzungen darin sind).
    var all: ValueRange = .zero
    /// Teil des heutigen Werts aus eigenen Angaben.
    var own: Double = 0
    /// Teil des heutigen Werts, der nur von der KI geschätzt ist.
    var estimated: ValueRange = .zero
    /// Teil, für den nur der Kaufpreis bekannt ist.
    var purchaseOnly: Double = 0
    /// Summe aller bekannten Kaufpreise (Nachweis, nicht heutiger Wert).
    var purchaseSum: Double = 0
    var purchaseCount = 0
    var valuables: ValueRange = .zero
    var itemCount = 0
    var pieceCount = 0
    var receiptCount = 0
    var withoutValue = 0
    /// Einträge mit KI-Schätzung (offen, nicht bestätigt) und davon unsichere.
    var estimatedCount = 0
    var unsureCount = 0
    /// Wertsachen nur auf KI-Hinweis.
    var valuableHints = 0
    /// Einträge, deren Anzahl nur aus dem Foto gezählt ist.
    var countEstimated = 0

    init() {}

    init(items: [Item]) {
        for item in items {
            let range = item.totalRange
            all = all + range
            itemCount += 1
            pieceCount += item.count
            if item.hasReceipt { receiptCount += 1 }
            if let paid = item.purchaseTotal {
                purchaseSum += paid
                purchaseCount += 1
            }
            switch item.valueSource {
            case .own: own += range.high
            case .estimated:
                estimated = estimated + range
                estimatedCount += 1
                if item.isUnsureEstimate { unsureCount += 1 }
            case .purchase: purchaseOnly += range.high
            case .none: withoutValue += 1
            }
            if item.isValuable { valuables = valuables + range }
            if item.isValuableByHintOnly { valuableHints += 1 }
            if item.isCountEstimated { countEstimated += 1 }
        }
    }

    /// Alle Einträge haben einen vom Nutzer bestätigten Wert.
    var isConfirmed: Bool { itemCount > 0 && estimatedCount == 0 && withoutValue == 0 && countEstimated == 0 }
    /// Die Summe enthält Schätzungen: dann gerundet und mit „etwa“.
    var isApproximate: Bool { estimatedCount > 0 || countEstimated > 0 }
    /// Gesamtwert zum Anzeigen ("–", genau oder "etwa … bis … €").
    var allText: String { all.isZero ? "–" : all.text(approximate: isApproximate) }
    /// Teil der Summe aus KI-Schätzungen, gerundet.
    var estimatedText: String { estimated.isZero ? Euro.euro(0) : estimated.text(approximate: true) }

    /// Was in der Summe noch offen ist, z. B. "Noch offen: 2 ohne Wert, 1 unsicher geschätzt."; nil, wenn nichts offen ist.
    /// Eine Zeile für Übersicht, Raum, Versicherung, Schadensliste und PDF, damit überall dasselbe steht.
    var openNote: String? {
        var parts: [String] = []
        if withoutValue > 0 { parts.append(T("open.novalue", "\(withoutValue)")) }
        if unsureCount > 0 { parts.append(T("open.unsure", "\(unsureCount)")) }
        if countEstimated > 0 { parts.append(T("open.count", "\(countEstimated)")) }
        guard !parts.isEmpty else { return nil }
        return T("open.note", parts.joined(separator: ", "))
    }

    /// Anteil der Einträge mit Beleg (0…1).
    var receiptShare: Double { itemCount == 0 ? 0 : Double(receiptCount) / Double(itemCount) }
}

/// Liste neben der Versicherungssumme. Habgut fällt bewusst kein Urteil, ob die Summe reicht:
/// Das hängt vom Vertrag ab und davon, was in der Liste noch fehlt.
struct SumComparison: Equatable {
    var totals: Totals
    /// 0 = unbekannt.
    var insuredSum: Double

    var isAvailable: Bool { insuredSum > 0 && !totals.all.isZero }
    /// Wie viel Prozent der Summe die Liste schon ausmacht (obere Grenze).
    var coverage: Double { insuredSum > 0 ? totals.all.high / insuredSum : 0 }
    /// Anteil der Wertsachen an der Summe (obere Grenze).
    var valuablesShare: Double { insuredSum > 0 ? totals.valuables.high / insuredSum : 0 }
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

    /// Ganze Zahl mit Tausenderpunkt, z. B. "45.000" (wird von parse wieder gelesen).
    static func grouped(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0)))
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
