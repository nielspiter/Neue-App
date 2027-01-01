import Foundation
import PhotoCore

/// Was in die Summe einer Sammlung eingeht: Karten und Münzen gleich.
protocol Priced {
    var pieces: Int { get }
    var currencyCode: String { get }
    var priceBasis: Valuation.PriceBasis { get }
    /// Bezahlt je Stück (0 = nicht angegeben).
    var paidPerPiece: Double { get }
    var isOffered: Bool { get }
    /// Auf dem Foto ist etwas an der Echtheit aufgefallen, und der Besitzer hat das Stück noch nicht prüfen lassen.
    var hasDoubt: Bool { get }
}

extension CollectedCard: Priced {
    var pieces: Int { max(quantity, 1) }
    var priceBasis: Valuation.PriceBasis { Valuation.basis(of: self) }
    var paidPerPiece: Double { purchasePrice }
    var isOffered: Bool { forTrade }
    var hasDoubt: Bool { checkedAt == nil && analysis?.authenticity.concerns == true }
}

/// Rechenlogik rund um Wert, Sammlung und Grading (ohne Oberfläche, damit sie sich gut testen lässt).
enum Valuation {
    /// Ab wie vielen Tagen ein Marktpreis als veraltet gilt.
    static let staleAfterDays = 14

    static func isStale(_ checkedAt: Date?, now: Date = .now) -> Bool {
        guard let checkedAt else { return true }
        return now.timeIntervalSince(checkedAt) > Double(staleAfterDays) * 86_400
    }

    // MARK: Herkunft je Preis

    /// Es gibt nur zwei Arten von Preisen: aus einer Datenbank (mit Quelle, Datum und Link) oder selbst eingetragen (mit
    /// Datum). Alles andere ist „unbekannt“. Eine Schätzung der KI wird nie als Betrag gezeigt und nie mitgerechnet.
    enum PriceBasis: Equatable {
        case market(unit: Double, quote: LiveQuote)
        case own(unit: Double, date: Date)
        case unknown
        /// Erkennung unsicher und noch nicht bestätigt.
        case open

        /// Preis je Stück, `nil` = kein Preis.
        var unit: Double? {
            switch self {
            case .market(let unit, _), .own(let unit, _): return unit
            case .unknown, .open: return nil
            }
        }

        var isProven: Bool { unit != nil }

        /// Kurzer Name der Herkunft, z. B. für die Tabelle.
        var kindTitle: String {
            switch self {
            case .market: return T("basis.market")
            case .own: return T("basis.own")
            case .unknown: return T("basis.unknown")
            case .open: return T("basis.open")
            }
        }

        /// Woher und von wann, als ein Satz; leer ohne Preis.
        var stamp: String {
            switch self {
            case .market(_, let quote): return quote.stamp
            case .own(_, let date): return T("price.own.detail", dateText(date))
            case .unknown, .open: return ""
            }
        }
    }

    /// Der eigene Preis geht vor: Wer ihn einträgt, hat die Karte in der Hand und Verkäufe verglichen.
    static func basis(live: LiveQuote?, currency: String, ownPrice: Double = 0, ownPriceAt: Date? = nil, confirmed: Bool = true) -> PriceBasis {
        guard confirmed else { return .open }
        if ownPrice > 0, let ownPriceAt { return .own(unit: ownPrice, date: ownPriceAt) }
        if let live, live.currency == currency, live.trend > 0 { return .market(unit: live.trend, quote: live) }
        return .unknown
    }

    static func basis(of card: CollectedCard) -> PriceBasis {
        basis(live: card.liveQuote, currency: card.currencyCode, ownPrice: card.ownPrice, ownPriceAt: card.ownPriceAt, confirmed: card.identityConfirmed)
    }

    /// Preistext: „96 €“, „unbekannt“ oder „offen“.
    static func priceText(_ basis: PriceBasis, currency: String, quantity: Int = 1) -> String {
        switch basis {
        case .market(let unit, _), .own(let unit, _): return valueText(unit * Double(max(quantity, 1)), currency: currency)
        case .unknown: return T("tag.unknown")
        case .open: return T("tag.open")
        }
    }

    /// Lohnt ein Blick auf echte Verkäufe? Einziger Einsatz der KI-Einschätzung: ein Hinweis in Worten, nie ein Betrag.
    static func deservesLook(_ analysis: CardAnalysis?) -> Bool {
        (analysis?.price.normalized.typical ?? 0) >= valuableFrom
    }

    /// Freier Satz der KI. Nennt er einen Betrag, in Ziffern oder in Worten, erscheint er nicht: Beträge kommen nur aus belegten Preisen.
    /// Der Nennwert der erkannten Münze ist kein Preis („Die 2 Euro Münze ist am Rand abgenutzt“).
    static func remark(_ text: String, of coin: CoinFacts? = nil) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let checked = coin.map { withoutFaceValue(trimmed, of: $0) } ?? trimmed
        let found = [amountInDigits, amountInWords].contains { checked.range(of: $0, options: [.regularExpression, .caseInsensitive]) != nil }
        return found ? "" : trimmed
    }

    /// Je Währung: Wörter und Zeichen hinter der Zahl, Zeichen vor der Zahl.
    private static let moneyWords: [(after: String, before: String)] = [
        (#"euro\w*|eur|€"#, "€"), (#"dollar\w*|dólar\w*|dolar\w*|usd|\$"#, #"\$"#), (#"franken\w*|francs?|francos?|franchi|franco|frank\w*|chf"#, "chf"),
        (#"pfund\w*|pounds?|livres?|libras?|sterlin\w*|pond|funt\w*|gbp|£"#, "£"), (#"złot\w*|zł|pln"#, "pln")
    ]

    /// Nimmt nur den Nennwert der Münze heraus: gleiche Zahl und gleiche Währung. Jeder andere Betrag bleibt stehen.
    private static func withoutFaceValue(_ text: String, of coin: CoinFacts) -> String {
        let options: String.CompareOptions = [.regularExpression, .caseInsensitive]
        for source in [coin.denomination, coin.name] {
            for money in moneyWords {
                guard let amount = source.range(of: #"(?<![\d.,])\d+(?=[\s-]*("# + money.after + #")(?!\w))"#, options: options) else { continue }
                let number = String(source[amount])
                return text.replacingOccurrences(of: #"(?<![\d.,])"# + number + #"[\s-]*("# + money.after + #")(?!\w)|("# + money.before + #")\s*"# + number
                                                    + #"(?![\d.,]*\d)"#, with: " ", options: options)
            }
        }
        return text
    }

    private static let amountInDigits = #"\d\s*(€|euro|eur\b|\$|usd|£|gbp|zł|pln|chf|dollar|dólar|franken|pfund\b|pounds?\b)|(€|\$|£|\b(eur|usd|chf|gbp|pln))\s*\d"#

    /// „hundert Euro“, „a few dollars“, „vingt euros“: ein Zahlwort einer der acht Sprachen, höchstens ein Wort dazwischen, dann die Währung.
    private static let amountInWords: String = {
        let numbers = [
            #"\w*(hundert|tausend|zig|ßig)\w*|zwei|drei|vier|fünf|sechs|sieben|acht|neun|zehn|elf|zwölf|paar|einige|mehrere|wenige"#,
            #"two|three|four|five|six|seven|eight|nine|ten|eleven|twelve|\w+teen|(twen|thir|for|fif|six|seven|eigh|nine)ty(-\w+)?|hundreds?|thousands?|few|several"#,
            #"deux|trois|quatre|cinq|sept|huit|neuf|dix|douze|quinze|vingts?|trente|quarante|cinquante|soixante|cents?|mille|quelques|centaines?|dizaines?"#,
            #"dos|tres|cuatro|cinco|seis|siete|ocho|nueve|diez|quince|veinte|treinta|cuarenta|cincuenta|sesenta|cien|cientos?|\w+cientos|mil|unos|varios"#,
            #"due|tre|quattro|cinque|sei|sette|otto|nove|dieci|venti|trenta|quaranta|cinquanta|sessanta|\w*cento|\w*mila|alcuni|pochi"#,
            #"dois|três|quatro|sete|oito|dez|vinte|trinta|quarenta|cinquenta|sessenta|cem|duzentos|trezentos|\w+centos|alguns|poucos|vários"#,
            #"twee|drie|vijf|zes|zeven|negen|tien|\w*tig|\w*honderd|\w*duizend|enkele|paar"#,
            #"dwa|trzy|cztery|pięć|sześć|siedem|osiem|dziewięć|dziesięć|\w+dzieścia|\w+dzieści|\w+dziesiąt|sto|dwieście|\w+sta|\w+set|tysiąc\w*|kilka\w*|kilku"#
        ].joined(separator: "|")
        let currencies = #"euros?|eur|€|dollars?|dólares|dollari|dolar\w*|franken|francs?|francos|franchi|pfund|pounds?|livres|libras|sterline|funt\w*|złot\w*|zł"#
        return #"(?<!\w)("# + numbers + #")\s+(\w+\s+)?("# + currencies + #")(?!\w)"#
    }()

    /// Pflegetipps der Auswertung, höchstens drei, ohne Beträge.
    static func careTips(_ analysis: CardAnalysis) -> [String] {
        Array(analysis.careTips.map { remark($0) }.filter { !$0.isEmpty }.prefix(3))
    }

    static func soldItemsURL(_ analysis: CardAnalysis) -> URL? {
        Shops.ebay().searchURL(for: analysis.bestSearchQuery)
    }

    /// Verkaufte Exemplare derselben Karte mit Note.
    static func gradedItemsURL(_ analysis: CardAnalysis) -> URL? {
        Shops.ebay().searchURL(for: analysis.bestSearchQuery + " PSA")
    }

    // MARK: Sammlung

    struct Summary: Equatable {
        /// Währung der Summe. Stücke in einer anderen Währung zählen nicht mit (es gibt keine Umrechnung).
        var currency = "EUR"
        var value: Double = 0
        /// Alle Stücke inklusive doppelter und verschiedene Stücke.
        var pieceCount = 0
        var uniqueCount = 0
        /// Stücke, die in der Summe stehen, davon mit Marktpreis.
        var pricedCount = 0
        var marketCount = 0
        var foreignCount = 0
        /// Stücke in der Summe, deren Marktpreis älter als zwei Wochen ist, und solche, bei denen etwas an der Echtheit auffiel.
        var oldCount = 0
        var doubtCount = 0
        /// Bezahlt und heutiger Wert derselben Stücke (nur Stücke mit Preis und Kaufpreis).
        var invested: Double = 0
        var investedNow: Double = 0
        var investedCount = 0
        var offeredCount = 0
        var offeredPricedCount = 0
        var offeredValue: Double = 0

        /// Zuwachs aus den gerundeten Beträgen, damit „99 € bezahlt, heute 146 €“ auch +47 € ergibt.
        var shownGain: Double { shownAmount(investedNow) - shownAmount(invested) }
        /// Es gibt Kaufpreise, und heute steht ein anderer Betrag daneben.
        var hasGain: Bool { invested > 0 && abs(shownGain) >= 0.005 }
    }

    /// Häufigste Währung der Stücke mit Preis, sonst aller Stücke; bei Gleichstand Euro.
    static func mainCurrency(_ items: [any Priced]) -> String {
        func most(_ list: [any Priced]) -> String? {
            let counts = Dictionary(grouping: list, by: { $0.currencyCode }).mapValues(\.count)
            guard let top = counts.values.max() else { return nil }
            let leaders = counts.filter { $0.value == top }.keys
            return leaders.contains("EUR") ? "EUR" : leaders.sorted().first
        }
        return most(items.filter { $0.priceBasis.isProven }) ?? most(items) ?? "EUR"
    }

    static func pieces(_ cards: [CollectedCard], _ coins: [CollectedCoin]) -> [any Priced] {
        cards.map { $0 as any Priced } + coins.map { $0 as any Priced }
    }

    static func summary(of items: [any Priced], now: Date = .now) -> Summary {
        var result = Summary()
        result.currency = mainCurrency(items)
        for item in items {
            let count = item.pieces
            result.pieceCount += count
            result.uniqueCount += 1
            if item.isOffered { result.offeredCount += count }
            let basis = item.priceBasis
            guard let unit = basis.unit else { continue }
            guard item.currencyCode == result.currency else {
                result.foreignCount += count
                continue
            }
            let value = unit * Double(count)
            result.value += value
            result.pricedCount += count
            if case .market(_, let quote) = basis {
                result.marketCount += count
                if isStale(quote.fetchedAt, now: now) { result.oldCount += count }
            }
            if item.hasDoubt { result.doubtCount += count }
            if item.paidPerPiece > 0 {
                result.invested += item.paidPerPiece * Double(count)
                result.investedNow += value
                result.investedCount += count
            }
            if item.isOffered {
                result.offeredPricedCount += count
                result.offeredValue += value
            }
        }
        return result
    }

    /// Mehr oder weniger als bezahlt, je Stück. Gerechnet aus dem Preis, wie er groß auf der Kartenseite steht (Cent unter 100 €), und dem
    /// eingetragenen Kaufpreis: „12,60 €“ und „15,40“ bezahlt sind 2,80 € weniger, nicht 2 €.
    static func gain(unit: Double, paid: Double) -> Double {
        let shown = abs(unit) < 100 ? (unit * 100).rounded() / 100 : unit.rounded()
        return ((shown - paid) * 100).rounded() / 100
    }

    /// Karten hinter dem Zuwachs: mit Preis und Kaufpreis in der Währung der Summe, die wertvollste zuerst.
    static func paidCards(_ cards: [CollectedCard], currency: String) -> [CollectedCard] {
        cards.filter { $0.currencyCode == currency && $0.paidPerPiece > 0 && $0.priceBasis.isProven }
            .sorted { ($0.priceBasis.unit ?? 0) > ($1.priceBasis.unit ?? 0) }
    }

    /// Wertvollste Karten je Stück; Karten ohne Preis stehen nicht dabei.
    static func topCards(_ cards: [CollectedCard], limit: Int = 3) -> [CollectedCard] {
        let currency = mainCurrency(cards)
        let priced = cards.filter { $0.currencyCode == currency && $0.priceBasis.isProven }
        return Array(priced.sorted { ($0.priceBasis.unit ?? 0) > ($1.priceBasis.unit ?? 0) }.prefix(limit))
    }

    /// Wertvolle Karte, die noch ungeschützt im Ordner steckt.
    static func unprotectedValuable(_ cards: [CollectedCard]) -> CollectedCard? {
        topCards(cards.filter { $0.storage == "binder" }, limit: 1).first { ($0.priceBasis.unit ?? 0) >= valuableFrom }
    }

    /// Karten mit veraltetem Marktpreis, für die eine Abfrage möglich ist. Eine erfolglose Abfrage zählt auch als Abfrage.
    static func needsPriceCheck(_ cards: [CollectedCard], now: Date = .now) -> [CollectedCard] {
        cards.filter { canAskMarket($0, now: now) && isStale($0.marketTriedAt ?? $0.marketCheckedAt, now: now) }
    }

    /// Karten, deren vorhandener Marktpreis veraltet ist. Karten, die nie einen hatten, gehören nicht dazu.
    static func stalePrices(_ cards: [CollectedCard], now: Date = .now) -> [CollectedCard] {
        needsPriceCheck(cards, now: now).filter { $0.liveQuote != nil && isStale($0.marketCheckedAt, now: now) }
    }

    /// Was unter einer Summe stehen muss: Zustand nicht eingerechnet, alte Preise, offene Echtheit. Leer, wenn nichts davon zutrifft.
    static func sumNotes(_ summary: Summary) -> [String] {
        var notes: [String] = []
        if summary.marketCount > 0 { notes.append(T("value.caveat")) }
        if summary.oldCount > 0 { notes.append(TN("value.old", summary.oldCount)) }
        if summary.doubtCount > 0 { notes.append(TN("value.doubt", summary.doubtCount)) }
        return notes
    }

    /// Jetzt abfragen erlaubt und sinnvoll? Frühestens einen Tag nach der letzten Abfrage.
    static func canAskMarket(_ card: CollectedCard, now: Date = .now) -> Bool {
        guard card.identityConfirmed, let analysis = card.analysis,
              LivePrices.isSupported(analysis.card, currency: card.currencyCode) else { return false }
        guard let last = card.marketTriedAt ?? card.marketCheckedAt else { return true }
        return now.timeIntervalSince(last) >= LivePrices.minimumAge
    }

    // MARK: Wertverlauf: nur Marktpreise gleicher Herkunft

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
        let months = Set(series.flatMap { $0.points.map(\.month) }).sorted().suffix(12)
        return months.map { month in
            MonthValue(month: month, value: series.reduce(0) { sum, entry in
                guard let point = entry.points.last(where: { $0.month <= month }) else { return sum }
                return sum + point.trend * entry.count
            })
        }
    }

    /// Karten, die schon im ersten Monat einen Marktpreis hatten. Nur sie zeigt die Linie: Eine neue Karte soll nicht wie
    /// ein gestiegener Preis aussehen. Der Blick reicht höchstens zwölf Monate zurück.
    static func steadyCards(_ cards: [CollectedCard]) -> [CollectedCard] {
        let months = Set(marketSeries(cards).flatMap { $0.points.map(\.month) }).sorted().suffix(12)
        guard let first = months.first else { return [] }
        return cards.filter { card in
            guard let entry = marketSeries([card]).first else { return false }
            return entry.points.contains { $0.month <= first }
        }
    }

    /// Eine Karte und was ihr Marktpreis über die Zeit der Linie ausgemacht hat, alle gleichen zusammen.
    struct Move: Identifiable {
        let card: CollectedCard
        let now: Double
        let change: Double
        var id: UUID { card.id }
        /// Betrag am Anfang der Linie, auf Cent genau.
        var before: Double { ((now - change) * 100).rounded() / 100 }
    }

    /// Welche Karten der Linie sich bewegt haben, die größte Veränderung zuerst. Gerechnet wie die Linie: vom ersten bis zum letzten Monat.
    static func moves(_ steady: [CollectedCard]) -> [Move] {
        lots(steady).filter { abs($0.change) >= 0.005 }.sorted { abs($0.change) > abs($1.change) }
    }

    /// Alle Karten der Linie, auch die mit unverändertem Preis.
    static func lots(_ steady: [CollectedCard]) -> [Move] {
        guard let first = history(steady).first?.month else { return [] }
        return steady.compactMap { card in
            guard let entry = marketSeries([card]).first, let last = entry.points.last,
                  let start = entry.points.last(where: { $0.month <= first }) else { return nil }
            let now = shownAmount(last.trend * entry.count), before = shownAmount(start.trend * entry.count)
            return Move(card: card, now: now, change: now - before)
        }
    }

    /// Betrag einer Karte je Monat, alle gleichen zusammen und gerundet wie angezeigt; 0, solange sie keinen Preis hatte.
    static func amounts(_ card: CollectedCard, months: [String]) -> [Double] {
        guard let entry = marketSeries([card]).first else { return months.map { _ in 0 } }
        return months.map { month in
            guard let point = entry.points.last(where: { $0.month <= month }) else { return 0 }
            return shownAmount(point.trend * entry.count)
        }
    }

    /// Karten für Linie und Veränderung: nur solche, die auch in der Summe mit ihrem Marktpreis stehen.
    static func shownSteady(_ cards: [CollectedCard]) -> [CollectedCard] {
        steadyCards(cards.filter { card in
            if case .market = card.priceBasis { return true }
            return false
        })
    }

    private static func marketSeries(_ cards: [CollectedCard]) -> [(points: [PricePoint], count: Double)] {
        cards.compactMap { card in
            guard card.identityConfirmed, !card.marketSource.isEmpty else { return nil }
            let points = card.priceHistory.filter { $0.source == card.marketSource && $0.currency == "EUR" && $0.trend > 0 }
            return points.isEmpty ? nil : (points, Double(card.pieces))
        }
    }

    // MARK: Grading

    /// Vorgabe für die Kosten einer Bewertung; im Profil einstellbar.
    static let gradingCost: Double = 35

    enum GradingVerdict: Equatable {
        case worthIt, maybe, notWorth
    }

    struct GradingAdvice: Equatable {
        var verdict: GradingVerdict
        /// Mehrwert nach Abzug der Kosten (kann negativ sein).
        var netGain: Double
    }

    /// Rechnet nur mit zwei belegten Preisen: dem der Karte und dem, den der Nutzer bei verkauften Karten mit Note gefunden
    /// hat. Fehlt einer, gibt es kein Urteil.
    static func gradingAdvice(raw: Double?, graded: Double, cost: Double = gradingCost) -> GradingAdvice? {
        guard let raw, raw > 0, graded > 0 else { return nil }
        let net = graded - raw - cost
        if net <= 0 { return GradingAdvice(verdict: .notWorth, netGain: net) }
        return GradingAdvice(verdict: net >= 25 && graded >= raw * 1.4 ? .worthIt : .maybe, netGain: net)
    }

    // MARK: Fahrplan der Sammlung

    struct Milestone: Equatable {
        var id: String
        var reached: Bool
    }

    static func milestones(_ cards: [CollectedCard]) -> [Milestone] {
        let summary = Self.summary(of: cards)
        return [
            Milestone(id: "first", reached: summary.uniqueCount >= 1),
            Milestone(id: "ten", reached: summary.uniqueCount >= 10),
            Milestone(id: "protect", reached: cards.contains { $0.storage != "binder" }),
            Milestone(id: "value100", reached: summary.value >= 100),
            Milestone(id: "fifty", reached: summary.uniqueCount >= 50),
            Milestone(id: "value500", reached: summary.value >= 500)
        ]
    }

    // MARK: Einordnung für Laien, nur aus einem belegten Preis

    enum Tier: String, Equatable {
        case valuable, medium, bulk
        var tip: String { T("tier.\(rawValue).tip") }
    }

    static let valuableFrom: Double = 20
    static let mediumFrom: Double = 2

    static func tier(_ value: Double) -> Tier {
        if value >= valuableFrom { return .valuable }
        if value >= mediumFrom { return .medium }
        return .bulk
    }

    /// Ohne Preis keine Einordnung: unbekannt heißt nicht wertlos.
    static func tier(of basis: PriceBasis) -> Tier? { basis.unit.map { tier($0) } }

    /// Rat zum Verkaufen; keiner, solange an der Echtheit etwas offen ist.
    static func tip(for card: CollectedCard) -> String? { card.hasDoubt ? nil : tier(of: card.priceBasis)?.tip }

    /// Die Datenbank trennt nicht nach Sprache; bei einer anderen als der englischen Ausgabe sagt die App das dazu.
    static func languageCaveat(_ card: CardFacts) -> String? {
        let language = KWStyle.languageCode(card.language)
        if language.isEmpty || language == "EN" { return nil }
        return T(language == "DE" ? "live.caveat.german" : "live.caveat.language")
    }

    /// Weitere Karten auf demselben Foto (mit Namen).
    static func otherCards(_ analysis: CardAnalysis) -> [OtherCard] {
        (analysis.otherCards ?? []).filter { !$0.name.trimmingCharacters(in: .whitespaces).isEmpty }
    }

    // MARK: Einzel-Inserat

    /// Der Satz unter dem Preisfeld: woher der Vorschlag kommt und was er nicht weiß, oder warum es keinen gibt.
    static func askingPriceNote(_ card: CollectedCard) -> String {
        if card.hasDoubt { return T("listing.price.doubt") }
        switch card.priceBasis {
        case .market(_, let quote):
            let isWorn = card.analysis?.condition.isLikeNew == false
            return T("listing.price.fromMarket", quote.stamp) + " " + T(isWorn ? "live.caveat.condition" : "value.caveat")
        // Nach geänderter Ausgabe oder geändertem Zustand ist offen, ob der eigene Preis noch gilt.
        case .own: return T(card.own.isOpen(for: card.priceState) ? "listing.price.fromOwn.open" : "listing.price.fromOwn")
        case .unknown, .open: return T("listing.price.none")
        }
    }

    /// Text für eine einzelne Karte, nur aus bestätigten Angaben. Ein Preis steht nur drin, wenn der Nutzer ihn einträgt.
    static func singleListing(_ card: CollectedCard, askingPrice: Double? = nil) -> (title: String, text: String) {
        guard let analysis = card.analysis else { return (card.name, card.name) }
        let facts = analysis.card
        let title = [facts.name, facts.setName, facts.number, facts.variant, facts.language]
            .map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }.joined(separator: " · ")
        var lines = [title]
        // Ohne Foto eingetragen: „nach Foto eingeschätzt“ stimmte nicht, und ohne Angabe steht gar kein Zustand da.
        if analysis.condition.hasScores {
            lines.append(T("listing.condition", analysis.condition.title, analysis.condition.short))
        } else if !analysis.condition.isUnknown {
            lines.append(T("result.conditionLine", analysis.condition.title))
        }
        let flaws = analysis.condition.shownFlaws
        if !flaws.isEmpty { lines.append(T("listing.flaws", flaws.joined(separator: ", "))) }
        if card.hasDoubt { lines.append(T("listing.doubt")) }
        if analysis.authenticity.concerns, let checkedAt = card.checkedAt { lines.append(T("checked.line", dateText(checkedAt)) + ".") }
        if card.quantity > 1 { lines.append(T("listing.quantity", card.quantity)) }
        if card.storage != "binder" { lines.append(T("listing.storage", T("storage.\(card.storage)"))) }
        if let askingPrice, askingPrice > 0 {
            lines.append(T(card.quantity > 1 ? "listing.price.each" : "listing.price", valueText(askingPrice, currency: card.currencyCode)))
        }
        lines.append(T("listing.photos"))
        lines.append(T("listing.private"))
        return (title, lines.joined(separator: "\n"))
    }

    /// Vorschlag für den Preis im Inserat: nur aus einem belegten Preis und nie, wenn etwas an der Echtheit auffiel.
    static func suggestedAskingPrice(_ card: CollectedCard) -> Double? {
        guard !card.hasDoubt else { return nil }
        return card.priceBasis.unit.map { ($0 * 100).rounded() / 100 }
    }

    // MARK: Paket-Inserat

    /// Karten fürs Paket: die der Nutzer zum Verkaufen markiert hat, sonst die mit belegtem Preis im Cent-Bereich.
    /// Karten ohne Preis oder mit offener Echtheit kommen nie von selbst hinein.
    static func bundleCards(_ cards: [CollectedCard]) -> [CollectedCard] {
        let offered = cards.filter { $0.forTrade && $0.identityConfirmed }
        return offered.isEmpty ? cards.filter { tier(of: $0.priceBasis) == .bulk && !$0.hasDoubt } : offered
    }

    /// Kurzer Text für ein Paket, ohne Preisversprechen.
    static func bundleListing(_ chosen: [CollectedCard]) -> String {
        let count = chosen.reduce(0) { $0 + $1.pieces }
        let games = Array(Set(chosen.map { $0.gameKind.title })).sorted().joined(separator: ", ")
        let names = chosen.map(\.name).filter { !$0.isEmpty }.prefix(5)
        var lines = [TN("bundle.title", count, count, games)]
        if !names.isEmpty { lines.append(T("bundle.includes", names.joined(separator: ", "))) }
        let doubtful = chosen.filter(\.hasDoubt).map(\.name)
        if !doubtful.isEmpty { lines.append(T("bundle.doubt", doubtful.joined(separator: ", "))) }
        lines.append(T("bundle.condition"))
        return lines.joined(separator: "\n\n")
    }
}
