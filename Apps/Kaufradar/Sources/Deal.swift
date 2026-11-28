import SwiftUI
import PhotoCore

/// Urteil über einen Preis im Vergleich zum üblichen Gebrauchtpreis (drei Stufen, dazu "unsicher" und "Preis fehlt").
enum Verdict: String, CaseIterable {
    /// Bis zum üblichen Preis: einfach nehmen.
    case good
    /// Bis zur oberen Grenze: in Ordnung, aber handeln.
    case fair
    /// Über der Spanne: zu teuer.
    case pricey
    /// Erkennung unsicher: kein Urteil "guter Preis", selbst vergleichen.
    case uncertain
    /// Ohne verlangten Preis kein Urteil.
    case unknown

    var title: String { T("verdict.\(rawValue)") }
    var advice: String { T("verdict.\(rawValue).advice") }

    var systemImage: String {
        switch self {
        case .good: return "hand.thumbsup.fill"
        case .fair: return "bubble.left.and.bubble.right.fill"
        case .pricey: return "exclamationmark.triangle.fill"
        case .uncertain: return "magnifyingglass"
        case .unknown: return "questionmark.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .good: return Color(hex: 0x2F9E44)
        case .fair: return Color(hex: 0xE8A40C)
        case .pricey: return Color(hex: 0xE03131)
        case .uncertain: return Color(hex: 0x6C757D)
        case .unknown: return .secondary
        }
    }

    /// Farbe für "günstiger als üblich" bzw. "teurer als üblich".
    static let cheaper = Verdict.good.color
    static let dearer = Verdict.pricey.color
}

/// Ein festes Warnzeichen für Betrug bei Online-Anzeigen.
enum FraudSignal: String, CaseIterable {
    case prepayment, friendsPayment, abroad, offPlatform, tooCheap

    var text: String { T("fraud.\(rawValue)") }

    /// Suchwörter (klein geschrieben) im gelesenen Anzeigentext.
    var keywords: [String] {
        switch self {
        case .prepayment: return ["vorkasse", "vorauskasse", "nur überweisung", "überweisung vorab", "prepayment", "pay in advance", "bank transfer only"]
        case .friendsPayment: return ["freunde und familie", "freunde & familie", "friends and family", "friends & family"]
        case .abroad: return ["im ausland", "aus dem ausland", "versand aus", "spedition", "western union", "moneygram", "shipping from abroad"]
        case .offPlatform: return ["whatsapp", "telegram", "schreib mir per mail", "e-mail an", "contact me by email"]
        case .tooCheap: return []
        }
    }
}

/// Ton der Verhandlungs-Nachricht.
enum Tone: String, CaseIterable, Identifiable {
    case friendly, direct, pickup
    var id: String { rawValue }
    var title: String { T("tone.\(rawValue)") }
}

/// Rechenlogik rund um Angebote (ohne Oberfläche, damit sie sich gut testen lässt).
enum Deal {
    /// Gleicher Preis, gleiche Spanne und gleiche Sicherheit ergeben immer dasselbe Urteil.
    static func verdict(asking: Double, market: PriceEstimate, confidence: String = "medium") -> Verdict {
        let value = market.normalized
        guard asking > 0, asking.isFinite, value.high > 0 else { return .unknown }
        if confidence == "low" { return .uncertain }
        if asking <= value.typical { return .good }
        if asking <= value.high { return .fair }
        return .pricey
    }

    /// 0 bis 100: 100 = halber Marktwert oder weniger, 60 = genau Marktwert, 0 = deutlich zu teuer.
    static func score(asking: Double, market: PriceEstimate) -> Int {
        let typical = market.normalized.typical
        guard asking > 0, typical > 0 else { return 0 }
        let ratio = asking / typical
        return Int(min(max(100 - (ratio - 0.5) * 80, 0), 100).rounded())
    }

    /// Ersparnis gegenüber dem realistischen Marktwert (negativ = teurer als üblich).
    static func savings(price: Double, market: PriceEstimate) -> Double {
        market.normalized.typical - price
    }

    /// Erstes eigenes Angebot: etwa 15 % unter dem verlangten Preis, höchstens der realistische Marktwert,
    /// nie unter 90 % des schnellen Verkaufspreises und nie über dem verlangten Preis.
    static func openingOffer(asking: Double, market: PriceEstimate) -> Double {
        let value = market.normalized
        guard asking > 0 else { return roundDown(value.low) }
        let target = min(asking * 0.85, value.typical)
        let floor = min(value.low * 0.9, asking)
        return min(roundDown(max(target, floor)), asking)
    }

    /// Rundet auf glatte Beträge nach unten (unter 20 ganze, bis 100 auf 5er, bis 500 auf 10er, darüber auf 50er),
    /// damit ein Angebot nie über dem Marktwert landet.
    static func roundDown(_ value: Double) -> Double {
        guard value.isFinite, value > 0 else { return 0 }
        let step: Double = value < 20 ? 1 : value < 100 ? 5 : value < 500 ? 10 : 50
        return max((value / step).rounded(.down) * step, 1)
    }

    /// Höchstens zahlen: für den Eigenbedarf der realistische Marktwert, zum Weiterverkaufen so viel,
    /// dass nach Gebühren noch rund ein Viertel Gewinn bleibt. Nie unter dem eigenen Angebot.
    static func walkAway(asking: Double, analysis: BargainAnalysis, purpose: Purpose) -> Double {
        let offer = openingOffer(asking: asking, market: analysis.market)
        let limit: Double
        switch purpose {
        case .own: limit = analysis.market.normalized.typical
        case .resale: limit = maxBuyForResale(analysis)
        case .both: limit = max(maxBuyForResale(analysis), analysis.market.normalized.low)
        }
        let rounded = limit.rounded()
        let capped = asking > 0 ? min(rounded, asking) : rounded
        return max(capped, offer)
    }

    /// Was nach Gebühren beim Weiterverkauf übrig bleibt (realistischer Preis).
    static func payout(_ quote: MarketQuote, currency: String) -> Double {
        let price = quote.estimate(currency: currency).typical
        return Marketplaces.find(quote.marketplace)?.payout(price: price) ?? price
    }

    /// Weiterverkaufs-Spielraum je Marktplatz, der empfohlene zuerst, dann nach Gewinn.
    static func resaleOptions(_ analysis: BargainAnalysis, buyPrice: Double) -> [(quote: MarketQuote, profit: Double)] {
        analysis.resale
            .map { (quote: $0, profit: payout($0, currency: analysis.currency) - buyPrice) }
            .sorted { lhs, rhs in
                let lhsBest = lhs.quote.marketplace == analysis.bestResaleMarket
                let rhsBest = rhs.quote.marketplace == analysis.bestResaleMarket
                if lhsBest != rhsBest { return lhsBest }
                return lhs.profit > rhs.profit
            }
    }

    /// Bester Erlös nach Gebühren über alle Marktplätze.
    static func bestPayout(_ analysis: BargainAnalysis) -> Double {
        analysis.resale.map { payout($0, currency: analysis.currency) }.max() ?? analysis.market.normalized.typical
    }

    /// Höchster Einkaufspreis, damit sich Weiterverkaufen lohnt (rund 25 % Spielraum für Aufwand und Risiko).
    static func maxBuyForResale(_ analysis: BargainAnalysis) -> Double {
        max(bestPayout(analysis) * 0.75, 0)
    }

    /// Fertige Nachricht an den Verkäufer, zum Kopieren oder Sagen.
    static func message(tone: Tone, verdict: Verdict, title: String, offer: Double, currency: String, points: [String]) -> String {
        let name = title.isEmpty ? T("msg.item") : title
        if verdict == .good { return T("msg.accept", name) }
        let amount = Money.format(offer, currency: currency)
        var text: String
        switch tone {
        case .friendly: text = T("msg.friendly", name, amount)
        case .direct: text = T("msg.direct", name, amount)
        case .pickup: text = T("msg.pickup", name, amount)
        }
        if let point = points.first(where: { !$0.isEmpty }), tone != .pickup {
            text += " " + T("msg.reason", point)
        }
        return text
    }

    /// Deutlich unter dem schnellen Verkaufspreis (weniger als 60 %): Warnung vor Fälschung oder Betrug.
    static func isSuspiciouslyCheap(asking: Double, market: PriceEstimate) -> Bool {
        let low = market.normalized.low
        return asking > 0 && low > 0 && asking < low * 0.6
    }

    /// Unter dem Preis für einen schnellen Verkauf: ein echter Glücksgriff.
    static func isBelowQuickSale(asking: Double, market: PriceEstimate) -> Bool {
        asking > 0 && asking < market.normalized.low
    }

    /// Faktor je Zustand (bezogen auf "gut").
    static func conditionFactor(_ grade: String) -> Double {
        switch grade {
        case "new": return 1.3
        case "like_new": return 1.12
        case "fair": return 0.78
        case "poor": return 0.45
        default: return 1
        }
    }

    /// Spanne umrechnen, wenn der Nutzer den Zustand ändert (von der KI erkannt → vom Nutzer gewählt).
    static func adjusted(_ market: PriceEstimate, from detected: String, to chosen: String) -> PriceEstimate {
        let value = market.normalized
        guard detected != chosen else { return value }
        let factor = conditionFactor(chosen) / conditionFactor(detected)
        return PriceEstimate(low: (value.low * factor).rounded(), typical: (value.typical * factor).rounded(),
                             high: (value.high * factor).rounded(), currency: value.currency)
    }

    /// Feste Warnzeichen aus dem gelesenen Anzeigentext und dem Preis (auf dem Gerät, ohne KI).
    static func fraudSignals(listingText: String, asking: Double, market: PriceEstimate) -> [FraudSignal] {
        let text = listingText.lowercased()
        var found = FraudSignal.allCases.filter { signal in signal.keywords.contains { text.contains($0) } }
        if isSuspiciouslyCheap(asking: asking, market: market) { found.append(.tooCheap) }
        return found
    }

    /// Der eine Hauptschritt: bieten, nehmen, lassen oder selbst vergleichen.
    static func nextStep(verdict: Verdict, offer: Double, currency: String) -> String {
        let amount = Money.format(offer, currency: currency)
        switch verdict {
        case .good: return T("step.good")
        case .fair: return T("step.fair", amount)
        case .pricey: return T("step.pricey", amount)
        case .uncertain: return T("step.uncertain")
        case .unknown: return T("step.unknown")
        }
    }

    /// Betrag aus einem Eingabefeld ("45", "45,50", "45.5"); `nil` bei Unsinn.
    static func parsePrice(_ text: String) -> Double? {
        let cleaned = text
            .replacingOccurrences(of: "€", with: "")
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: ",", with: ".")
        guard !cleaned.isEmpty, let value = Double(cleaned), value.isFinite, value >= 0, value < 1_000_000 else { return nil }
        return value
    }

    /// Wert für ein Eingabefeld, ohne Nachkommastellen, wenn es glatt ist.
    static func fieldText(_ value: Double) -> String {
        guard value > 0 else { return "" }
        if value.rounded() == value { return String(Int(value)) }
        return value.formatted(.number.precision(.fractionLength(2)).grouping(.never))
    }

    /// Kennzahlen für Radar und Bilanz.
    struct Summary: Equatable {
        var openCount = 0
        var boughtCount = 0
        var flipCount = 0
        /// Summe aus (Marktwert − bezahlt) aller Käufe.
        var saved: Double = 0
        var spent: Double = 0
        /// Gewinn aus Weiterverkäufen (Erlös − bezahlt).
        var flipProfit: Double = 0
        /// Durchschnittlich unter Marktwert gekauft, 0…1.
        var averageDiscount: Double = 0
    }

    static func summary(of finds: [Find]) -> Summary {
        var result = Summary()
        var marketTotal: Double = 0
        for find in finds {
            if find.status.isOpen { result.openCount += 1 }
            guard find.status.isBought, let analysis = find.analysis else { continue }
            result.boughtCount += 1
            result.spent += find.paidPrice
            let typical = analysis.market.normalized.typical
            marketTotal += typical
            result.saved += typical - find.paidPrice
            if find.status == .resold {
                result.flipCount += 1
                result.flipProfit += find.soldPrice - find.paidPrice
            }
        }
        if marketTotal > 0 { result.averageDiscount = max(0, 1 - result.spent / marketTotal) }
        return result
    }

    /// Der Fund, bei dem als Nächstes etwas zu tun ist: im Gespräch vor gemerkt vor gekauft, bei Gleichstand der neueste.
    static func nextUp(_ finds: [Find]) -> Find? {
        func rank(_ status: FindStatus) -> Int {
            switch status {
            case .negotiating: return 3
            case .watching: return 2
            case .bought: return 1
            default: return 0
            }
        }
        return finds.filter { rank($0.status) > 0 }.max { lhs, rhs in
            if rank(lhs.status) != rank(rhs.status) { return rank(lhs.status) < rank(rhs.status) }
            return lhs.createdAt < rhs.createdAt
        }
    }
}
