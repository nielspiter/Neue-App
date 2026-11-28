import Foundation
import PhotoCore

/// Rechenlogik rund um Wert, Sammlung und Grading (ohne Oberfläche, damit sie sich gut testen lässt).
enum Valuation {
    /// Ab wie vielen Tagen ein Marktpreis als veraltet gilt.
    static let staleAfterDays = 14

    /// Anteil vom Near-Mint-Marktpreis, den eine Karte im jeweiligen Zustand üblicherweise erzielt (Richtwerte).
    static func conditionFactor(_ grade: String) -> Double {
        switch grade {
        case "mint", "near_mint": return 1.0
        case "excellent": return 0.85
        case "good": return 0.7
        case "light_played": return 0.6
        case "played": return 0.45
        case "poor": return 0.3
        default: return 1.0
        }
    }

    /// Wert eines Exemplars: Live-Marktpreis angepasst an den Zustand, sonst die Schätzung der KI.
    static func unitValue(analysis: CardAnalysis, live: LiveQuote?) -> Double {
        let estimate = analysis.price.normalized
        if let live, live.currency == estimate.currency, live.trend > 0 {
            return live.trend * conditionFactor(analysis.condition.safeGrade)
        }
        return estimate.typical
    }

    static func unitValue(of card: CollectedCard) -> Double {
        guard let analysis = card.analysis else { return 0 }
        return unitValue(analysis: analysis, live: card.liveQuote)
    }

    static func currency(of card: CollectedCard) -> String {
        card.analysis?.price.normalized.currency ?? "EUR"
    }

    static func isStale(_ checkedAt: Date?, now: Date = .now) -> Bool {
        guard let checkedAt else { return true }
        return now.timeIntervalSince(checkedAt) > Double(staleAfterDays) * 86_400
    }

    // MARK: Sammlung

    struct Summary: Equatable {
        var totalValue: Double = 0
        /// Alle Exemplare inklusive doppelter.
        var cardCount: Int = 0
        /// Verschiedene Karten.
        var uniqueCount: Int = 0
        /// Bezahlt für Karten mit Kaufpreis.
        var invested: Double = 0
        /// Heutiger Wert genau dieser Karten.
        var investedNow: Double = 0
        var forTradeValue: Double = 0
        var forTradeCount: Int = 0

        var gain: Double { investedNow - invested }
        var hasPurchases: Bool { invested > 0 }
    }

    static func summary(of cards: [CollectedCard]) -> Summary {
        var result = Summary()
        for card in cards {
            let quantity = max(card.quantity, 1)
            let value = unitValue(of: card) * Double(quantity)
            result.totalValue += value
            result.cardCount += quantity
            result.uniqueCount += 1
            if card.purchasePrice > 0 {
                result.invested += card.purchasePrice * Double(quantity)
                result.investedNow += value
            }
            if card.forTrade {
                result.forTradeValue += value
                result.forTradeCount += quantity
            }
        }
        return result
    }

    /// Wert je Karten-Art, größter zuerst.
    static func valueByGame(_ cards: [CollectedCard]) -> [(game: CardGame, value: Double, count: Int)] {
        var table: [CardGame: (Double, Int)] = [:]
        for card in cards {
            let quantity = max(card.quantity, 1)
            let current = table[card.gameKind] ?? (0, 0)
            table[card.gameKind] = (current.0 + unitValue(of: card) * Double(quantity), current.1 + quantity)
        }
        return table.map { (game: $0.key, value: $0.value.0, count: $0.value.1) }.sorted { $0.value > $1.value }
    }

    /// Wertvollste Karten (nach Wert pro Exemplar).
    static func topCards(_ cards: [CollectedCard], limit: Int = 5) -> [CollectedCard] {
        Array(cards.sorted { unitValue(of: $0) > unitValue(of: $1) }.prefix(limit))
    }

    /// Wertvolle Karte, die noch ungeschützt im Ordner steckt: der wichtigste nächste Schritt.
    static func unprotectedValuable(_ cards: [CollectedCard], threshold: Double = 20) -> CollectedCard? {
        cards.filter { $0.storage == "binder" && unitValue(of: $0) >= threshold }
            .max { unitValue(of: $0) < unitValue(of: $1) }
    }

    /// Karten mit veraltetem Marktpreis, für die eine Abfrage möglich ist.
    static func needsPriceCheck(_ cards: [CollectedCard], now: Date = .now) -> [CollectedCard] {
        cards.filter { card in
            guard let analysis = card.analysis, LivePrices.isSupported(analysis.card, currency: analysis.price.normalized.currency) else { return false }
            return isStale(card.marketCheckedAt, now: now)
        }
    }

    // MARK: Grading

    /// Übliche Kosten für eine Bewertung bei einem Grading-Dienst inkl. anteiligem Versand und Versicherung (Richtwert).
    static let gradingCost: Double = 35

    enum GradingVerdict: Equatable {
        case worthIt, maybe, notWorth
    }

    struct GradingAdvice: Equatable {
        var verdict: GradingVerdict
        /// Mehrwert nach Abzug der Kosten (kann negativ sein).
        var netGain: Double
        var rawValue: Double
        var gradedValue: Double
        var cost: Double
    }

    static func gradingAdvice(for analysis: CardAnalysis, live: LiveQuote? = nil, cost: Double = gradingCost) -> GradingAdvice {
        let raw = unitValue(analysis: analysis, live: live)
        let graded = max(analysis.grading.gradedValue, 0)
        let net = graded - raw - cost
        let verdict: GradingVerdict
        if graded <= 0 || analysis.grading.expectedGrade.isEmpty || net <= 0 {
            verdict = .notWorth
        } else if net >= 25 && graded >= raw * 1.4 {
            verdict = .worthIt
        } else {
            verdict = .maybe
        }
        return GradingAdvice(verdict: verdict, netGain: net, rawValue: raw, gradedValue: graded, cost: cost)
    }

    // MARK: Fahrplan der Sammlung

    struct Milestone: Equatable {
        var id: String
        var reached: Bool
    }

    /// Stufen der Sammlung in fester Reihenfolge.
    static func milestones(_ cards: [CollectedCard]) -> [Milestone] {
        let summary = summary(of: cards)
        let protected = cards.contains { $0.storage != "binder" }
        return [
            Milestone(id: "first", reached: summary.uniqueCount >= 1),
            Milestone(id: "ten", reached: summary.uniqueCount >= 10),
            Milestone(id: "protect", reached: protected),
            Milestone(id: "value100", reached: summary.totalValue >= 100),
            Milestone(id: "fifty", reached: summary.uniqueCount >= 50),
            Milestone(id: "value500", reached: summary.totalValue >= 500)
        ]
    }

    // MARK: Urteil für Laien (Soll V1, V3)

    enum Tier: String, Equatable {
        /// Lohnt sich einzeln zu verkaufen und gut zu schützen.
        case valuable
        /// Ein paar Euro: einzeln oder mit ähnlichen Karten.
        case medium
        /// Cent-Bereich: lohnt sich nur als Sammlung bzw. Konvolut.
        case bulk

        var title: String { T("tier.\(rawValue)") }
        var tip: String { T("tier.\(rawValue).tip") }
        var systemImage: String {
            switch self {
            case .valuable: return "diamond.fill"
            case .medium: return "circle.hexagongrid.fill"
            case .bulk: return "square.stack.3d.down.right.fill"
            }
        }
    }

    static let valuableFrom: Double = 20
    static let mediumFrom: Double = 2

    static func tier(_ value: Double) -> Tier {
        if value >= valuableFrom { return .valuable }
        if value >= mediumFrom { return .medium }
        return .bulk
    }

    // MARK: Album-Seite: einzeln, Paket oder behalten (Soll Kartenwert P7)

    /// Was mit einer Karte von der Album-Seite am besten passiert.
    enum PileAdvice: String, Equatable {
        case single, bundle, keep
        var title: String { T("pile.\(rawValue)") }
    }

    static func pileAdvice(_ value: Double) -> PileAdvice {
        switch tier(value) {
        case .valuable: return .single
        case .medium: return .bundle
        case .bulk: return .keep
        }
    }

    /// Brauchbare weitere Karten (mit Namen), höchster Wert zuerst.
    static func otherCards(_ analysis: CardAnalysis) -> [OtherCard] {
        (analysis.otherCards ?? [])
            .filter { !$0.name.trimmingCharacters(in: .whitespaces).isEmpty }
            .sorted { $0.typical > $1.typical }
    }

    /// Summe der Album-Seite: Hauptkarte (pro Stück) plus alle weiteren Karten.
    static func pageTotal(main: Double, others: [OtherCard]) -> Double {
        main + others.reduce(0) { $0 + max(0, $1.typical) }
    }

    // MARK: Ehrlicher Hinweis zum Marktpreis (Soll P2, A13)

    /// Was der Live-Preis genau bedeutet, oder `nil`, wenn er ohne Einschränkung zur Karte passt.
    static func liveCaveat(for card: CardFacts) -> String? {
        var parts: [String] = []
        if !card.isEnglishPrint { parts.append(T("live.caveat.english")) }
        if card.gameKind == .yugioh { parts.append(T("live.caveat.prints")) }
        return parts.isEmpty ? nil : parts.joined(separator: " ")
    }

    // MARK: Liste der Sammlung (Soll A17, F6)

    /// Sammlung als Tabelle (CSV, Semikolon, für Excel und Numbers). Auch ohne Abo.
    static func csv(_ cards: [CollectedCard]) -> String {
        func field(_ text: String) -> String {
            let cleaned = text.replacingOccurrences(of: "\"", with: "\"\"")
            return cleaned.contains(";") || cleaned.contains("\"") || cleaned.contains("\n") ? "\"\(cleaned)\"" : cleaned
        }
        let header = [T("csv.name"), T("csv.game"), T("csv.set"), T("csv.number"), T("csv.variant"), T("csv.language"),
                      T("csv.condition"), T("csv.quantity"), T("csv.value"), T("csv.currency"), T("csv.source")]
        var lines = [header.joined(separator: ";")]
        for card in cards {
            let analysis = card.analysis
            let value = unitValue(of: card)
            let row = [
                card.name, card.gameKind.title, card.setName, card.number,
                analysis?.card.variant ?? "", analysis?.card.language ?? "",
                analysis?.condition.short ?? "", String(max(card.quantity, 1)),
                String(format: "%.2f", locale: Locale(identifier: "en_US_POSIX"), value),
                currency(of: card),
                card.liveQuote?.source ?? T("csv.estimate")
            ]
            lines.append(row.map(field).joined(separator: ";"))
        }
        return lines.joined(separator: "\n")
    }

    // MARK: Spannen statt Einzelzahlen (Befund Prüf-Strang)

    /// Spanne eines Exemplars: die KI-Spanne, verschoben auf den aktuellen Wert (Live-Preis und Zustand).
    static func unitRange(of card: CollectedCard) -> (low: Double, high: Double) {
        guard let analysis = card.analysis else { return (0, 0) }
        return unitRange(analysis: analysis, live: card.liveQuote)
    }

    static func unitRange(analysis: CardAnalysis, live: LiveQuote?) -> (low: Double, high: Double) {
        let estimate = analysis.price.normalized
        let value = unitValue(analysis: analysis, live: live)
        guard estimate.typical > 0 else { return (value, value) }
        let low = value * min(estimate.low / estimate.typical, 1)
        let high = value * max(estimate.high / estimate.typical, 1)
        return (low, high)
    }

    /// Spanne der ganzen Sammlung (Summe der Spannen aller Exemplare).
    static func collectionRange(_ cards: [CollectedCard]) -> (low: Double, high: Double) {
        cards.reduce((0, 0)) { sum, card in
            let range = unitRange(of: card)
            let quantity = Double(max(card.quantity, 1))
            return (sum.0 + range.low * quantity, sum.1 + range.high * quantity)
        }
    }

    // MARK: Paket-Inserat (Vorlagen-Blatt Nr. 28: Kleinkram als Sammlung verkaufen)

    /// Kurzer, ehrlicher Text für ein Paket aus den Karten im Cent-Bereich (sonst aus allen), ohne Preisversprechen.
    static func bundleListing(_ cards: [CollectedCard]) -> String {
        let bulk = cards.filter { tier(unitValue(of: $0)) == .bulk }
        let chosen = bulk.isEmpty ? cards : bulk
        let count = chosen.reduce(0) { $0 + max(1, $1.quantity) }
        let games = Array(Set(chosen.map { $0.gameKind.title })).sorted().joined(separator: ", ")
        let names = chosen.sorted { unitValue(of: $0) > unitValue(of: $1) }.prefix(5).map(\.name).filter { !$0.isEmpty }
        var lines = [T("bundle.title", count, games)]
        if !names.isEmpty { lines.append(T("bundle.includes", names.joined(separator: ", "))) }
        lines.append(T("bundle.condition"))
        return lines.joined(separator: "\n\n")
    }
}

