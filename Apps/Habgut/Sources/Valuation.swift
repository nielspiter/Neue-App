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

    /// Genaue Beträge mit Cent, wenn sie welche haben: Sonst ergäben „12 €“ und „12 €“ in der Summe 25 €.
    /// Genaue Beträge nur, wenn der Wert genau ist (eigene Angabe, Kaufpreis); sonst gerundet mit „etwa“ (Messlatte Nr. 38):
    /// "450 €" oder "etwa 4.700 bis 7.500 €".
    var text: String { text(approximate: !isExact) }

    /// Wie `text`, aber eine Schätzung wird auch dann mit „etwa“ gezeigt, wenn untere und obere Grenze gleich sind.
    func text(approximate: Bool) -> String {
        if !approximate { return isExact ? Euro.exact(high) : T("range.to", Euro.lower(low), Euro.euro(high)) }
        let r = rounded
        if r.isExact { return T("approx.one", Euro.euro(r.high)) }
        return T("approx.range", Euro.lower(r.low), Euro.euro(r.high))
    }

    /// Große Zahl ohne „etwa“ (steht dann daneben): "4.700 bis 7.500 €".
    func headline(approximate: Bool) -> String {
        guard approximate else { return isExact ? Euro.exact(high) : T("range.to", Euro.lower(low), Euro.euro(high)) }
        let r = rounded
        return r.isExact ? Euro.euro(r.high) : T("range.to", Euro.lower(r.low), Euro.euro(r.high))
    }

    /// Kürzeste Form für den Grundriss: "4.700–7.500 €".
    func compact(approximate: Bool) -> String {
        let r = approximate ? rounded : self
        return r.isExact ? Euro.exact(r.high) : "\(Euro.lower(r.low))–\(Euro.euro(r.high))"
    }

    /// Auf glatte Beträge gerundet; die Stufe wächst mit der Größe (5, 10, 100, 1.000 €).
    var rounded: ValueRange {
        ValueRange(low: Self.round(low), high: max(Self.round(high), Self.round(low)))
    }

    /// Für Summen mit „etwa“: beide Grenzen auf den nächsten Zehner, nie einseitig ab.
    var nearestTen: ValueRange {
        ValueRange(low: (low / 10).rounded() * 10, high: (high / 10).rounded() * 10)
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
        value.formatted(.currency(code: "EUR").precision(.fractionLength(0)).locale(AppLang.locale))
    }

    /// Ganze Zahl ohne Währungszeichen, z. B. "4.700".
    static func number(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0)).locale(AppLang.locale))
    }

    /// Untere Grenze einer Spanne: ohne Euro-Zeichen, wenn es hinter der oberen Zahl steht; sonst mit ("€4,700 to €7,500").
    static func lower(_ value: Double) -> String {
        let full = euro(value)
        return full.first?.isNumber == true ? number(value) : full
    }

    /// Betrag mit Cent, wenn er welche hat, z. B. "668,99 €".
    static func exact(_ value: Double) -> String {
        let cents = abs(value - value.rounded()) > 0.004
        return value.formatted(.currency(code: "EUR").precision(.fractionLength(cents ? 2 : 0)).locale(AppLang.locale))
    }

    /// Zahl für Tabellen (CSV), mit dem Dezimalzeichen der Sprache, ohne Tausenderpunkt.
    static func plain(_ value: Double) -> String {
        let text = String(format: "%.2f", value)
        return AppLang.locale.decimalSeparator == "," ? text.replacingOccurrences(of: ".", with: ",") : text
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
}

/// Der eine Prüfstatus der App, überall mit demselben Wort („prüfen“) und derselben Regel: Ergebnis, Liste, Zuhause,
/// Versicherung und Bericht. Gezählt werden immer Sachen (Einträge), nicht Stück und nicht Gründe.
enum CheckStatus {
    static func isNeeded(name: String, hasValue: Bool, isUnsure: Bool, isCountOpen: Bool) -> Bool {
        !hasValue || isUnsure || isCountOpen || name.isEmpty
    }

    /// Was genau zu prüfen ist, als Frage; nil, wenn nichts offen ist.
    static func question(name: String, hasValue: Bool, isUnsure: Bool, isCountOpen: Bool) -> String? {
        if name.isEmpty { return T("ask.name") }
        if isCountOpen { return T("ask.count") }
        if !hasValue { return T("ask.value") }
        guard isUnsure else { return nil }
        return namesSize(name) ? T("ask.size") : T("ask.price")
    }

    /// Steht eine Größe in der Bezeichnung („160 × 230 cm“)? Dann hängt der Wert an ihr.
    private static func namesSize(_ name: String) -> Bool {
        name.range(of: #"\d\s*(×|x|cm\b)"#, options: .regularExpression) != nil
    }
}

extension Item {
    var valueSource: ValueSource {
        if let own = ownNewValue, own > 0 { return .own }
        if aiHigh > 0 { return .estimated }
        if let price = unitPrice, price > 0 { return .purchase }
        return .none
    }

    /// Heutiger Wert je Stück.
    var unitRange: ValueRange {
        switch valueSource {
        case .own: return ValueRange(low: ownNewValue ?? 0, high: ownNewValue ?? 0)
        case .estimated: return ValueRange(low: min(aiLow, aiHigh), high: max(aiLow, aiHigh))
        case .purchase: return ValueRange(low: unitPrice ?? 0, high: unitPrice ?? 0)
        case .none: return .zero
        }
    }

    var count: Int { max(quantity, 1) }
    /// Alle Stücke dieser Sache; im Schadensfall zählt stattdessen `ClaimDraft.portion`.
    var whole: Portion { Portion(self) }

    /// Heutiger Wert für alle Stücke zusammen.
    var totalRange: ValueRange { whole.totalRange }
    /// Wie er in der Zeile steht (`Portion.shownRange`).
    var shownRange: ValueRange { whole.shownRange }
    /// Kaufpreis für alle Stücke zusammen, getrennt vom heutigen Wert; nil, wenn unbekannt.
    var purchaseTotal: Double? { whole.purchaseTotal }

    var hasReceipt: Bool { receipt != nil }

    // MARK: Offener Zustand (Messlatte Nr. 37)
    // Ein Wert ist bestätigt, wenn er vom Nutzer stammt (eigene Angabe oder Kaufpreis). Eine KI-Schätzung bleibt offen,
    // eine unsichere erst recht. Alle Ansichten (Summe, Raum, Versicherung, Schadensliste, PDF, Tabelle) lesen diese Werte.

    /// Wert vom Nutzer bestätigt (und die Anzahl nicht nur aus dem Foto gezählt).
    var isValueConfirmed: Bool { (valueSource == .own || valueSource == .purchase) && !isCountEstimated }
    /// Anzahl aus dem Foto gezählt und noch nicht bestätigt, z. B. „etwa 60 Bücher“ (Messlatte Nr. 38).
    var isCountEstimated: Bool { !quantityConfirmed && count > 1 }
    /// Summe dieses Eintrags ist eine Schätzung (KI-Wert oder geschätzte Anzahl).
    var isValueApproximate: Bool { whole.isValueApproximate }
    /// Wert des Eintrags zum Anzeigen: genau bei eigener Angabe oder Kaufpreis, sonst gerundet mit „etwa“.
    var valueText: String { whole.valueText }
    /// "Sofa", "2 × Regal" oder "etwa 60 × Bücher".
    func titleWithCount(_ name: String) -> String { whole.title(name) }
    /// Hier sollte der Nutzer noch einmal hinschauen: kein Wert, unsichere Schätzung, gezählte Menge oder kein Name.
    var needsCheck: Bool {
        CheckStatus.isNeeded(name: name, hasValue: valueSource != .none, isUnsure: isUnsureEstimate, isCountOpen: isCountEstimated)
    }
    /// Die Frage dazu, z. B. „Anzahl stimmt?“.
    var checkQuestion: String? {
        CheckStatus.question(name: name, hasValue: valueSource != .none, isUnsure: isUnsureEstimate, isCountOpen: isCountEstimated)
    }
    /// Name für Listen, auch wenn noch keiner eingetragen ist.
    var displayName: String { name.trimmingCharacters(in: .whitespaces).isEmpty ? T("item.unnamed") : name }
    /// Wert mit Herkunft in Worten: "geschätzt 900 bis 1.400 €", "1.199 €", "Kaufpreis 80 €", "noch ohne Wert".
    var valueLine: String { whole.valueLine }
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
        if (unitPrice ?? 0) <= 0, foreignPriceText == nil { missing.append(T("missing.price")) }
        if receipt == nil, !receiptUnavailable, unitRange.high >= Valuables.receiptWorthFrom { missing.append(T("missing.receipt")) }
        return missing
    }
}

/// Eine Sache mit der Anzahl, um die es gerade geht: in der Liste alle Stücke, in der Schadensakte nur die betroffenen.
/// Alle Werte, Titel und Summen kommen von hier, damit App, PDF und Liste für die Polizei nie verschieden zählen.
struct Portion {
    let item: Item
    let count: Int
    /// Anzahl nur aus dem Foto gezählt; eine im Schadensfall genannte Anzahl ist nie geschätzt.
    let isCountEstimated: Bool
    /// Nur ein Teil der Stücke aus der Liste.
    var isPart: Bool { count < item.count }

    init(_ item: Item) {
        self.item = item
        count = item.count
        isCountEstimated = item.isCountEstimated
    }

    /// Vom Nutzer genannte Anzahl, höchstens so viele, wie in der Liste stehen.
    init(_ item: Item, count: Int) {
        self.item = item
        self.count = min(max(count, 1), item.count)
        isCountEstimated = false
    }

    /// Ein Belegbetrag gilt für alle Stücke zusammen und ist genau, auch wenn die Anzahl nur gezählt ist.
    var isValueApproximate: Bool {
        if item.valueSource == .purchase, item.receiptTotal != nil { return false }
        return item.valueSource == .estimated || isCountEstimated
    }

    var totalRange: ValueRange {
        if item.valueSource == .purchase, let paid = purchaseTotal { return ValueRange(low: paid, high: paid) }
        let unit = item.unitRange
        return ValueRange(low: unit.low * Double(count), high: unit.high * Double(count))
    }

    /// Die Spanne, wie sie in der Zeile steht: Geschätztes gerundet, Genaues genau. Summen addieren genau diese Werte,
    /// damit jede Raumsumme zu den Zeilen darunter passt.
    var shownRange: ValueRange { isValueApproximate ? totalRange.rounded : totalRange }

    /// Bezahlt für diese Stücke. Der Belegbetrag kommt unverändert wieder heraus, ohne Rundungsrest; nur ein Teil davon wird
    /// auf Cent gerundet.
    var purchaseTotal: Double? {
        if let paid = item.receiptTotal, paid > 0 {
            return isPart ? (paid * Double(count) / Double(item.count) * 100).rounded() / 100 : paid
        }
        guard let price = item.purchasePrice, price > 0 else { return nil }
        return price * Double(count)
    }

    var valueText: String { totalRange.isZero ? "–" : totalRange.text(approximate: isValueApproximate) }

    var valueLine: String {
        switch item.valueSource {
        case .own where !isCountEstimated: return valueText
        case .own, .estimated: return T("value.estimated", totalRange.headline(approximate: true))
        case .purchase: return T("value.purchase", totalRange.headline(approximate: isValueApproximate))
        case .none: return T("value.none")
        }
    }

    func title(_ name: String) -> String {
        if isCountEstimated { return T("qty.about", "\(count)", name) }
        return count > 1 ? "\(count) × \(name)" : name
    }

    var needsCheck: Bool {
        CheckStatus.isNeeded(name: item.name, hasValue: item.valueSource != .none, isUnsure: item.isUnsureEstimate, isCountOpen: isCountEstimated)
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
    /// Einträge, bei denen der Nutzer noch hinsehen sollte (`Item.needsCheck`); die einzige Zahl, die Seiten dafür zeigen.
    var checkCount = 0

    init() {}

    init(items: [Item]) { self.init(portions: items.map(Portion.init)) }

    init(portions: [Portion]) {
        for portion in portions {
            let item = portion.item
            let range = portion.shownRange
            all = all + range
            itemCount += 1
            pieceCount += portion.count
            if item.hasReceipt { receiptCount += 1 }
            if let paid = portion.purchaseTotal {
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
            if portion.isCountEstimated { countEstimated += 1 }
            if portion.needsCheck { checkCount += 1 }
        }
    }

    /// Alle Einträge haben einen vom Nutzer bestätigten Wert.
    var isConfirmed: Bool { itemCount > 0 && estimatedCount == 0 && withoutValue == 0 && countEstimated == 0 }
    /// Die Summe enthält Schätzungen: dann gerundet und mit „etwa“.
    var isApproximate: Bool { estimatedCount > 0 || countEstimated > 0 }
    /// Gesamtwert zum Anzeigen ("–", genau oder "etwa … bis … €").
    var allText: String {
        if all.isZero { return "–" }
        return isApproximate ? Self.about(all) : all.text(approximate: false)
    }
    /// Große Zahl; steht „etwa“ schon darüber oder davor, auf den nächsten Zehner gerundet, sonst genau.
    var headline: String {
        let shown = isApproximate ? all.nearestTen : all
        return shown.headline(approximate: false)
    }
    /// Summe ohne „etwa“ daneben (Liste, Grundriss): untere und obere Grenzen genau addiert, nichts gerundet.
    var sumText: String { all.compact(approximate: false) }
    /// Teil der Summe aus KI-Schätzungen, mit „etwa“.
    var estimatedText: String { estimated.isZero ? Euro.euro(0) : Self.about(estimated) }

    private static func about(_ range: ValueRange) -> String {
        let near = range.nearestTen
        if near.isExact { return T("approx.one", Euro.euro(near.high)) }
        return T("approx.range", Euro.lower(near.low), Euro.euro(near.high))
    }

    /// Satz für den Bericht, z. B. "Noch zu prüfen: 4 Sachen."; nil, wenn nichts offen ist. Warum, steht dort bei jeder Sache.
    var openNote: String? {
        checkCount > 0 ? T("open.note", T("n.things", checkCount)) : nil
    }

}

/// Liste neben der Versicherungssumme. Habgut fällt bewusst kein Urteil, ob die Summe reicht:
/// Das hängt vom Vertrag ab und davon, was in der Liste noch fehlt.
struct SumComparison: Equatable {
    var totals: Totals
    /// 0 = unbekannt.
    var insuredSum: Double

    var isAvailable: Bool { insuredSum > 0 && !totals.all.isZero }
    /// Wie viel Prozent der Summe die Liste schon ausmacht (obere Grenze).
    var coverage: Double { share(totals.all.high) }
    func share(_ value: Double) -> Double { insuredSum > 0 ? value / insuredSum : 0 }
    /// Anteil der Wertsachen an der Summe (obere Grenze).
    var valuablesShare: Double { insuredSum > 0 ? totals.valuables.high / insuredSum : 0 }
}

/// Ein Betrag, der gerade getippt wird. Er gilt erst, wenn die Eingabe fertig ist: Sonst stünde nach der „1“ von „1250“
/// schon 1 € in Liste und Summe, und die Sache rutschte in der Sortierung weg.
enum AmountEntry {
    static func text(_ value: Double?) -> String { value.map(Amount.format) ?? "" }

    /// Neuer Wert nach dem Tippen. Unveränderter Text lässt den gespeicherten Wert genau, wie er war.
    static func finish(_ typed: String, old: Double?) -> Double? {
        typed == text(old) ? old : Amount.parse(typed)
    }
}

/// Beträge eintippen und anzeigen.
enum Amount {
    /// Liest "1.299,50", "1,299.50", "45 000", "1'299" oder "12.5" als Zahl, egal in welcher Schreibweise.
    /// Das letzte Trennzeichen mit ein oder zwei Ziffern dahinter ist das Komma; alles andere trennt Tausender.
    static func parse(_ text: String) -> Double? {
        let kept = text.filter { ("0"..."9").contains($0) || $0 == "." || $0 == "," }
        guard !kept.isEmpty else { return nil }
        var whole = kept
        var cents = ""
        if let mark = kept.lastIndex(where: { $0 == "." || $0 == "," }) {
            let tail = kept[kept.index(after: mark)...]
            let sameMarks = kept.filter { $0 == kept[mark] }.count
            if (1...2).contains(tail.count), sameMarks == 1 {
                whole = String(kept[..<mark])
                cents = String(tail)
            }
        }
        let digits = whole.filter(\.isNumber)
        guard let value = Double("\(digits.isEmpty ? "0" : digits).\(cents.isEmpty ? "0" : cents)"), value > 0, value < 100_000_000 else { return nil }
        return value
    }

    /// Ganze Zahl mit Tausendertrennung der Sprache, z. B. "45.000" (wird von parse wieder gelesen).
    static func grouped(_ value: Double) -> String { Euro.number(value) }

    /// Mit Tausendertrennung und immer zwei Stellen, ohne Währung, z. B. "1.299,00".
    static func exact(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(2)).locale(AppLang.locale))
    }

    static func format(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0...2)).grouping(.never).locale(AppLang.locale))
    }
}
