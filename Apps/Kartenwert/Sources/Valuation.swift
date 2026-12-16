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

    static func currency(of card: CollectedCard) -> String {
        card.analysis?.price.normalized.currency ?? "EUR"
    }

    static func isStale(_ checkedAt: Date?, now: Date = .now) -> Bool {
        guard let checkedAt else { return true }
        return now.timeIntervalSince(checkedAt) > Double(staleAfterDays) * 86_400
    }

    // MARK: Herkunft je Preis (Messlatte Nr. 37 und 38)

    /// Woher der Preis einer Karte stammt. Nur Marktpreis und eigene Angabe sind belegt;
    /// Schätzungen erscheinen nur als Spanne mit „etwa“, wertvolle Karten ohne Beleg und offene Karten ohne Zahl.
    enum PriceBasis: Equatable {
        /// Marktpreis aus einer Karten-Datenbank, an den Zustand angepasst (Wert je Exemplar).
        case market(unit: Double, quote: LiveQuote)
        /// Vom Nutzer eingetragen, z. B. aus verkauften Artikeln.
        case own(unit: Double, date: Date)
        /// KI-Schätzung für eine günstige Karte: nur als Spanne.
        case estimate(low: Double, high: Double)
        /// Wertvoll laut KI, aber kein belegter Preis: keine Zahl, nicht in der Summe, Link zu verkauften Artikeln.
        case unverified
        /// Erkennung unsicher und noch nicht bestätigt: kein Preis, nicht in der Summe.
        case open

        /// Belegt (Marktpreis oder eigene Angabe).
        var isProven: Bool {
            switch self {
            case .market, .own: return true
            default: return false
            }
        }

        var isEstimate: Bool {
            if case .estimate = self { return true }
            return false
        }

        /// Geht in die Summe ein (belegt oder als Spanne geschätzt).
        var countsInSum: Bool {
            switch self {
            case .market, .own, .estimate: return true
            case .unverified, .open: return false
            }
        }

        /// Spanne je Exemplar (bei belegten Preisen ein Wert), `nil` = kein Preis.
        var range: (low: Double, high: Double)? {
            switch self {
            case .market(let unit, _), .own(let unit, _): return (unit, unit)
            case .estimate(let low, let high): return (low, high)
            case .unverified, .open: return nil
            }
        }

        /// Kurzer Name der Herkunft, z. B. für die Tabelle.
        var kindTitle: String {
            switch self {
            case .market: return T("basis.market")
            case .own: return T("basis.own")
            case .estimate: return T("basis.estimate")
            case .unverified: return T("basis.unverified")
            case .open: return T("basis.open")
            }
        }
    }

    /// Ab diesem geschätzten Wert zeigt die App ohne Beleg keine Zahl mehr (Gutachten Kartenwert 1, Nr. 2).
    static let proofNeededFrom: Double = 20

    static func basis(analysis: CardAnalysis, live: LiveQuote?, ownPrice: Double = 0, ownPriceAt: Date? = nil, confirmed: Bool = true) -> PriceBasis {
        guard confirmed else { return .open }
        let estimate = analysis.price.normalized
        if let live, live.currency == estimate.currency, live.trend > 0 {
            return .market(unit: live.trend * conditionFactor(analysis.condition.safeGrade), quote: live)
        }
        if ownPrice > 0, let ownPriceAt { return .own(unit: ownPrice, date: ownPriceAt) }
        if estimate.high <= 0 || estimate.typical >= proofNeededFrom { return .unverified }
        return .estimate(low: max(estimate.low, 0), high: max(estimate.high, estimate.low))
    }

    static func basis(of card: CollectedCard) -> PriceBasis {
        guard let analysis = card.analysis else { return .open }
        return basis(analysis: analysis, live: card.liveQuote, ownPrice: card.ownPrice, ownPriceAt: card.ownPriceAt, confirmed: card.identityConfirmed)
    }

    /// Wert nur zum Sortieren und Einstufen (nie als Zahl anzeigen): belegt, sonst die Mitte der Schätzung.
    static func rankValue(of card: CollectedCard) -> Double {
        switch basis(of: card) {
        case .market(let unit, _), .own(let unit, _): return unit
        case .estimate(let low, let high): return (low + high) / 2
        case .unverified: return card.analysis?.price.normalized.typical ?? 0
        case .open: return 0
        }
    }

    /// Einstufung für Laien: belegt oder geschätzt; offene Karten bekommen keine.
    static func tier(of basis: PriceBasis, analysis: CardAnalysis) -> Tier? {
        switch basis {
        case .market(let unit, _), .own(let unit, _): return tier(unit)
        case .estimate(let low, let high): return tier((low + high) / 2)
        case .unverified: return tier(analysis.price.normalized.typical)
        case .open: return nil
        }
    }

    /// Preistext: „96 €“ (belegt), „etwa 1,20–2 €“ (geschätzt) oder „kein belegter Preis“ / „offen“.
    static func priceText(_ basis: PriceBasis, currency: String, quantity: Int = 1) -> String {
        let count = Double(max(quantity, 1))
        switch basis {
        case .market(let unit, _), .own(let unit, _): return valueText(unit * count, currency: currency)
        case .estimate(let low, let high): return T("approx.range", rangeText(low * count, high * count, currency: currency))
        case .unverified: return T("basis.unverified")
        case .open: return T("basis.open")
        }
    }

    /// Preis für Listen und Fächer, eine Regel überall (Blindtest Claude Runde 6, Start Nr. 4): eine Spanne steht ohne „ca.“
    /// (sie zeigt die Unsicherheit selbst, wie die großen Zahlen), eine Schätzung mit nur einem Wert bekommt „ca.“ davor,
    /// ein belegter Einzelwert steht ohne Zusatz. VoiceOver und Inserate nutzen weiter `priceText` mit „etwa“.
    static func listPriceText(_ basis: PriceBasis, currency: String, quantity: Int = 1) -> String {
        let count = Double(max(quantity, 1))
        switch basis {
        case .estimate(let low, let high):
            let lower = low * count, upper = high * count
            let text = rangeText(lower, upper, currency: currency)
            return text == valueText(upper, currency: currency) ? T("approx.short", text) : text
        default: return priceText(basis, currency: currency, quantity: quantity)
        }
    }

    /// Summe in Listen (Ordner-Zeilen, Seiten, Wert je Art), gleiche Regel wie `listPriceText`: genau „186 €“, eine Spanne
    /// „180–196 €“ ohne „ca.“, eine geschätzte Summe, die auf einen Wert zusammenfällt, „ca. 186 €“.
    static func listSumText(low: Double, high: Double, currency: String = "EUR") -> String {
        if abs(high - low) < 0.005 { return valueText(low, currency: currency) }
        let text = coarseRangeText(low, high, currency: currency)
        let single = Money.format(max(high.rounded(), max(low.rounded(), 1)), currency: currency, cents: false)
        return text == single ? T("approx.short", text) : text
    }

    /// Summe für große Zahlen (Blindtest Claude Runde 4 Nr. 4): „186 €“ oder „180–196 €“, ohne „etwa“ vor der Spanne.
    static func sumRangeText(low: Double, high: Double, currency: String = "EUR") -> String {
        if abs(high - low) < 0.005 { return valueText(low, currency: currency) }
        return coarseRangeText(low, high, currency: currency)
    }

    /// Geschätzte Summen ohne Scheingenauigkeit (Messlatte Nr. 38): auf ganze Euro gerundet, unter 50 Cent „unter 1 €“.
    static func coarseRangeText(_ low: Double, _ high: Double, currency: String = "EUR") -> String {
        if high < 0.5 { return T("approx.belowOne", Money.format(1, currency: currency)) }
        let lower = max(low.rounded(), 1), upper = max(high.rounded(), lower)
        let whole = { (value: Double) in Money.format(value, currency: currency, cents: false) }
        if whole(lower) == whole(upper) { return whole(upper) }
        return EstimateRange.text(low: lower, high: upper, format: whole)
    }

    /// Spanne als Text; sehen beide Enden gerundet gleich aus, nur ein Wert (kein „194–194 €“).
    static func rangeText(_ low: Double, _ high: Double, currency: String = "EUR") -> String {
        let lower = valueText(low, currency: currency), upper = valueText(high, currency: currency)
        if lower == upper { return upper }
        return EstimateRange.text(low: low, high: high) { valueText($0, currency: currency) }
    }

    /// Suche nach verkauften Artikeln (eBay, abgeschlossene Verkäufe) als Beleg für wertvolle Karten.
    static func soldItemsURL(_ analysis: CardAnalysis) -> URL? {
        Marketplaces.ebay.searchURL(for: analysis.bestSearchQuery)
    }

    // MARK: Sammlung

    struct Summary: Equatable {
        /// Summe der belegten Preise (Marktpreis, eigene Angabe).
        var provenValue: Double = 0
        /// Spanne der geschätzten Karten.
        var estimateLow: Double = 0
        var estimateHigh: Double = 0
        /// Alle Exemplare inklusive doppelter.
        var cardCount: Int = 0
        /// Verschiedene Karten.
        var uniqueCount: Int = 0
        /// Exemplare je Herkunft.
        var provenCount: Int = 0
        var estimateCount: Int = 0
        var unverifiedCount: Int = 0
        var openCount: Int = 0
        /// Bezahlt für Karten mit Kaufpreis (nur Karten, die in der Summe stehen).
        var invested: Double = 0
        /// Heutiger Wert genau dieser Karten, als Spanne.
        var investedNowLow: Double = 0
        var investedNowHigh: Double = 0
        var forTradeLow: Double = 0
        var forTradeHigh: Double = 0
        var forTradeCount: Int = 0

        /// Summe als Spanne: belegte Preise plus Spanne der Schätzungen.
        var low: Double { provenValue + estimateLow }
        var high: Double { provenValue + estimateHigh }
        /// Nur belegte Preise, ohne jede Schätzung.
        var isAllProven: Bool { estimateCount == 0 }
        var gainLow: Double { investedNowLow - invested }
        var gainHigh: Double { investedNowHigh - invested }
        var hasPurchases: Bool { invested > 0 }
        /// Exemplare, die nicht in der Summe stehen.
        var missingCount: Int { unverifiedCount + openCount }
    }

    static func summary(of cards: [CollectedCard]) -> Summary {
        var result = Summary()
        for card in cards {
            let quantity = max(card.quantity, 1)
            let count = Double(quantity)
            let priceBasis = basis(of: card)
            result.cardCount += quantity
            result.uniqueCount += 1
            switch priceBasis {
            case .market, .own: result.provenCount += quantity
            case .estimate: result.estimateCount += quantity
            case .unverified: result.unverifiedCount += quantity
            case .open: result.openCount += quantity
            }
            guard let range = priceBasis.range else { continue }
            if priceBasis.isProven {
                result.provenValue += range.low * count
            } else {
                result.estimateLow += range.low * count
                result.estimateHigh += range.high * count
            }
            if card.purchasePrice > 0 {
                result.invested += card.purchasePrice * count
                result.investedNowLow += range.low * count
                result.investedNowHigh += range.high * count
            }
            if card.forTrade {
                result.forTradeLow += range.low * count
                result.forTradeHigh += range.high * count
                result.forTradeCount += quantity
            }
        }
        return result
    }

    /// Text einer Summe: „186 €“ (nur belegt) oder „etwa 180–196 €“.
    static func sumText(low: Double, high: Double, currency: String = "EUR") -> String {
        if abs(high - low) < 0.005 { return valueText(low, currency: currency) }
        return T("approx.range", coarseRangeText(low, high, currency: currency))
    }

    /// Wert je Karten-Art als Spanne, größter zuerst (nur Karten, die in der Summe stehen).
    static func valueByGame(_ cards: [CollectedCard]) -> [(game: CardGame, low: Double, high: Double, count: Int)] {
        var table: [CardGame: (Double, Double, Int)] = [:]
        for card in cards {
            let quantity = max(card.quantity, 1)
            let range = basis(of: card).range ?? (0, 0)
            let current = table[card.gameKind] ?? (0, 0, 0)
            table[card.gameKind] = (current.0 + range.low * Double(quantity), current.1 + range.high * Double(quantity), current.2 + quantity)
        }
        return table.map { (game: $0.key, low: $0.value.0, high: $0.value.1, count: $0.value.2) }.sorted { $0.high > $1.high }
    }

    /// Wertvollste Karten (nach Wert pro Exemplar).
    static func topCards(_ cards: [CollectedCard], limit: Int = 5) -> [CollectedCard] {
        Array(cards.filter { basis(of: $0) != .open }.sorted { rankValue(of: $0) > rankValue(of: $1) }.prefix(limit))
    }

    /// Wertvolle Karte, die noch ungeschützt im Ordner steckt: der wichtigste nächste Schritt.
    static func unprotectedValuable(_ cards: [CollectedCard], threshold: Double = 20) -> CollectedCard? {
        cards.filter { $0.storage == "binder" && rankValue(of: $0) >= threshold }
            .max { rankValue(of: $0) < rankValue(of: $1) }
    }

    /// Karten mit veraltetem Marktpreis, für die eine Abfrage möglich ist.
    static func needsPriceCheck(_ cards: [CollectedCard], now: Date = .now) -> [CollectedCard] {
        cards.filter { card in
            guard card.identityConfirmed, let analysis = card.analysis,
                  LivePrices.isSupported(analysis.card, currency: analysis.price.normalized.currency) else { return false }
            return isStale(card.marketCheckedAt, now: now)
        }
    }

    // MARK: Wertverlauf (Gutachten Nr. 7): nur Marktpreise gleicher Herkunft

    struct MonthValue: Equatable, Identifiable {
        /// "2026-11"
        var month: String
        var value: Double
        var id: String { month }

        var date: Date {
            let parts = month.split(separator: "-").compactMap { Int($0) }
            guard parts.count == 2 else { return .distantPast }
            return Calendar(identifier: .gregorian).date(from: DateComponents(year: parts[0], month: parts[1], day: 15)) ?? .distantPast
        }
    }

    /// Summe je Monat aus den gespeicherten Marktpreisen. Je Karte zählen nur Preise derselben Quelle wie der aktuelle;
    /// für jeden Monat gilt der letzte bekannte Preis bis dahin. Karten ohne Marktpreis bleiben draußen.
    static func history(_ cards: [CollectedCard]) -> [MonthValue] {
        let series = marketSeries(cards)
        let months = Set(series.flatMap { $0.points.map(\.month) }).sorted()
        return months.map { month in
            MonthValue(month: month, value: series.reduce(0) { sum, entry in
                guard let point = entry.points.last(where: { $0.month <= month }) else { return sum }
                return sum + point.trend * entry.factor
            })
        }
    }

    /// Veränderung genau derselben Karten zwischen erstem und letztem Monat (neu hinzugekommene zählen nicht mit).
    static func sameCardsChange(_ cards: [CollectedCard]) -> (since: String, change: Double)? {
        let series = marketSeries(cards)
        let months = Set(series.flatMap { $0.points.map(\.month) }).sorted()
        guard let first = months.first, let last = months.last, first != last else { return nil }
        var change = 0.0
        var any = false
        for entry in series {
            guard let start = entry.points.first(where: { $0.month == first }), let end = entry.points.last else { continue }
            change += (end.trend - start.trend) * entry.factor
            any = true
        }
        return any ? (first, change) : nil
    }

    /// Exemplare, die im Wertverlauf stecken (bestätigt, mit Marktpreis derselben Quelle); für die Beschriftung des Diagramms.
    static func historyCardCount(_ cards: [CollectedCard]) -> Int {
        cards.reduce(0) { sum, card in
            guard card.identityConfirmed, let analysis = card.analysis, !card.marketSource.isEmpty else { return sum }
            let currency = analysis.price.normalized.currency
            let hasPoint = card.priceHistory.contains { $0.source == card.marketSource && $0.currency == currency && $0.trend > 0 }
            return hasPoint ? sum + max(card.quantity, 1) : sum
        }
    }

    private static func marketSeries(_ cards: [CollectedCard]) -> [(points: [PricePoint], factor: Double)] {
        cards.compactMap { card in
            guard card.identityConfirmed, let analysis = card.analysis, !card.marketSource.isEmpty else { return nil }
            let currency = analysis.price.normalized.currency
            let points = card.priceHistory.filter { $0.source == card.marketSource && $0.currency == currency && $0.trend > 0 }
            guard !points.isEmpty else { return nil }
            return (points, conditionFactor(analysis.condition.safeGrade) * Double(max(card.quantity, 1)))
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
            Milestone(id: "value100", reached: summary.low >= 100),
            Milestone(id: "fifty", reached: summary.uniqueCount >= 50),
            Milestone(id: "value500", reached: summary.low >= 500)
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

    /// Summe der Album-Seite als Spanne: Hauptkarte (falls sie einen Preis hat) plus die günstigen weiteren Karten.
    /// Weitere Karten ab `proofNeededFrom` sind ohne Beleg und zählen nicht mit (Messlatte Nr. 37).
    static func pageTotal(main: (low: Double, high: Double)?, others: [OtherCard]) -> (low: Double, high: Double) {
        let rest = others.filter { $0.typical > 0 && $0.typical < proofNeededFrom }.reduce(0) { $0 + $1.typical }
        return ((main?.low ?? 0) + rest, (main?.high ?? 0) + rest)
    }

    /// Fehlen in der Summe der Seite Karten (ohne Beleg, offen oder Wert unklar)?
    static func pageIsComplete(main: PriceBasis, others: [OtherCard]) -> Bool {
        main.countsInSum && others.allSatisfy { $0.typical > 0 && $0.typical < proofNeededFrom }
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
    /// Je Karte Herkunft des Preises: Marktpreis mit Quelle, Stand und Beleg, eigene Angabe, Schätzung als Spanne oder kein Preis.
    static func csv(_ cards: [CollectedCard]) -> String {
        func field(_ text: String) -> String {
            let cleaned = text.replacingOccurrences(of: "\"", with: "\"\"")
            return cleaned.contains(";") || cleaned.contains("\"") || cleaned.contains("\n") ? "\"\(cleaned)\"" : cleaned
        }
        func number(_ value: Double) -> String {
            String(format: "%.2f", locale: Locale(identifier: "en_US_POSIX"), value)
        }
        let header = [T("csv.name"), T("csv.game"), T("csv.set"), T("csv.number"), T("csv.variant"), T("csv.language"),
                      T("csv.condition"), T("csv.quantity"), T("csv.valueLow"), T("csv.valueHigh"), T("csv.currency"),
                      T("csv.basis"), T("csv.source"), T("csv.asOf"), T("csv.proof")]
        let dateFormat = Date.ISO8601FormatStyle().year().month().day()
        var lines = [header.joined(separator: ";")]
        for card in cards {
            let analysis = card.analysis
            let priceBasis = basis(of: card)
            var source = "", asOf = "", proof = ""
            switch priceBasis {
            case .market(_, let quote):
                source = quote.source
                asOf = quote.fetchedAt.formatted(dateFormat)
                proof = quote.link?.absoluteString ?? ""
            case .own(_, let date):
                asOf = date.formatted(dateFormat)
            case .estimate:
                source = T("csv.estimate")
            case .unverified:
                proof = analysis.flatMap { soldItemsURL($0)?.absoluteString } ?? ""
            case .open:
                break
            }
            let range = priceBasis.range
            let row = [
                card.name, card.gameKind.title, card.setName, card.number,
                analysis?.card.variant ?? "", analysis?.card.language ?? "",
                analysis?.condition.short ?? "", String(max(card.quantity, 1)),
                range.map { number($0.low) } ?? "", range.map { number($0.high) } ?? "",
                currency(of: card), priceBasis.kindTitle, source, asOf, proof
            ]
            lines.append(row.map(field).joined(separator: ";"))
        }
        return lines.joined(separator: "\n")
    }

    // MARK: Einzel-Inserat (Gutachten Nr. 8, Muster Wiederwert)

    /// Text für eine einzelne Karte, nur aus bestätigten Angaben. Ein Preis steht nur drin, wenn er belegt ist.
    static func singleListing(_ card: CollectedCard, askingPrice: Double? = nil) -> (title: String, text: String) {
        guard let analysis = card.analysis else { return (card.name, card.name) }
        let facts = analysis.card
        let title = [facts.name, facts.setName, facts.number.isEmpty ? "" : "#\(facts.number)", facts.variant, facts.language]
            .map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }.joined(separator: " · ")
        var lines = [title]
        lines.append(T("listing.condition", analysis.condition.title, analysis.condition.short))
        if !analysis.condition.flaws.isEmpty {
            lines.append(T("listing.flaws", analysis.condition.flaws.joined(separator: ", ")))
        }
        if card.quantity > 1 { lines.append(T("listing.quantity", card.quantity)) }
        if card.storage != "binder" { lines.append(T("listing.storage", T("storage.\(card.storage)"))) }
        if let askingPrice, askingPrice > 0 {
            lines.append(T("listing.price", valueText(askingPrice, currency: currency(of: card))))
        }
        lines.append(T("listing.photos"))
        lines.append(T("listing.private"))
        return (title, lines.joined(separator: "\n"))
    }

    /// Vorschlag für den Preis im Inserat: nur aus einem belegten Preis.
    static func suggestedAskingPrice(_ card: CollectedCard) -> Double? {
        switch basis(of: card) {
        case .market(let unit, _), .own(let unit, _): return unit > 0 ? (unit * 100).rounded() / 100 : nil
        default: return nil
        }
    }

    // MARK: Paket-Inserat (Vorlagen-Blatt Nr. 28: Kleinkram als Sammlung verkaufen)

    /// Karten fürs Paket: die im Cent-Bereich, sonst alle.
    static func bundleCards(_ cards: [CollectedCard]) -> [CollectedCard] {
        let bulk = cards.filter { basis(of: $0) != .open && tier(rankValue(of: $0)) == .bulk }
        return bulk.isEmpty ? cards : bulk
    }

    /// Kurzer, ehrlicher Text für ein Paket aus den Karten im Cent-Bereich (sonst aus allen), ohne Preisversprechen.
    static func bundleListing(_ cards: [CollectedCard]) -> String {
        let chosen = bundleCards(cards)
        let count = chosen.reduce(0) { $0 + max(1, $1.quantity) }
        let games = Array(Set(chosen.map { $0.gameKind.title })).sorted().joined(separator: ", ")
        let names = chosen.sorted { rankValue(of: $0) > rankValue(of: $1) }.prefix(5).map(\.name).filter { !$0.isEmpty }
        var lines = [T("bundle.title", count, games)]
        if !names.isEmpty { lines.append(T("bundle.includes", names.joined(separator: ", "))) }
        lines.append(T("bundle.condition"))
        return lines.joined(separator: "\n\n")
    }
}

