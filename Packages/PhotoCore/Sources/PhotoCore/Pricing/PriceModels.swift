import Foundation

/// Preis-Baustein: Schätzung eines Verkaufspreises als Spanne.
/// Wird von allen Apps genutzt, die einen Wert schätzen (Kleidung, Sammelkarten, Inserate ...).
/// Passendes Format im Proxy: `proxy/src/recipes/shared/price.ts`.
public struct PriceEstimate: Codable, Equatable, Hashable, Sendable {
    /// Preis für einen schnellen Verkauf (innerhalb weniger Tage).
    public var low: Double
    /// Realistischer Preis.
    public var typical: Double
    /// Preis mit Geduld und sehr gutem Inserat.
    public var high: Double
    /// Währung nach ISO 4217, z. B. "EUR".
    public var currency: String

    public init(low: Double, typical: Double, high: Double, currency: String = "EUR") {
        self.low = low
        self.typical = typical
        self.high = high
        self.currency = currency
    }

    /// Bringt die Werte in eine sinnvolle Ordnung (nie negativ, low ≤ typical ≤ high, gültige Währung).
    public var normalized: PriceEstimate {
        let sorted = [low, typical, high].map { $0.isFinite ? max($0, 0) : 0 }.sorted()
        let code = currency.trimmingCharacters(in: .whitespaces).uppercased()
        return PriceEstimate(low: sorted[0], typical: sorted[1], high: sorted[2], currency: code.count == 3 ? code : "EUR")
    }

    /// Nichts wert bzw. nicht schätzbar.
    public var isZero: Bool { normalized.high <= 0 }

    /// Preis für eine Verkaufsstrategie.
    public func price(for strategy: PriceStrategy) -> Double {
        let value = normalized
        switch strategy {
        case .quick: return value.low
        case .fair: return value.typical
        case .patient: return value.high
        }
    }

    /// Empfohlener Inseratspreis: etwas über dem Zielpreis, damit Platz zum Handeln bleibt, auf glatte Beträge gerundet.
    public func listingPrice(for strategy: PriceStrategy, haggleMargin: Double = 0.1) -> Double {
        Money.roundedToFriendly(price(for: strategy) * (1 + haggleMargin))
    }
}

/// Wie schnell soll verkauft werden?
public enum PriceStrategy: String, CaseIterable, Codable, Sendable, Identifiable {
    case quick, fair, patient
    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .quick: return L("price.strategy.quick")
        case .fair: return L("price.strategy.fair")
        case .patient: return L("price.strategy.patient")
        }
    }

    public var detail: String {
        switch self {
        case .quick: return L("price.strategy.quick.d")
        case .fair: return L("price.strategy.fair.d")
        case .patient: return L("price.strategy.patient.d")
        }
    }

    public var systemImage: String {
        switch self {
        case .quick: return "hare.fill"
        case .fair: return "scalemass.fill"
        case .patient: return "hourglass"
        }
    }
}

/// Schätzung für einen bestimmten Marktplatz (kommt von der KI).
public struct MarketQuote: Codable, Equatable, Hashable, Sendable, Identifiable {
    /// Kennung des Marktplatzes, passend zu `Marketplace.id` (z. B. "vinted").
    public var marketplace: String
    public var low: Double
    public var typical: Double
    public var high: Double
    /// Geschätzte Tage bis zum Verkauf beim realistischen Preis.
    public var sellDays: Int
    /// Kurzer Hinweis, warum dieser Marktplatz (nicht) passt.
    public var note: String

    public var id: String { marketplace }

    enum CodingKeys: String, CodingKey {
        case marketplace, low, typical, high, sellDays = "sell_days", note
    }

    public init(marketplace: String, low: Double, typical: Double, high: Double, sellDays: Int, note: String = "") {
        self.marketplace = marketplace
        self.low = low
        self.typical = typical
        self.high = high
        self.sellDays = sellDays
        self.note = note
    }

    public func estimate(currency: String) -> PriceEstimate {
        PriceEstimate(low: low, typical: typical, high: high, currency: currency).normalized
    }
}

/// Geld formatieren und runden.
public enum Money {
    /// "24 €", "1.250 €" oder mit Cent, wenn `cents` gesetzt ist.
    public static func format(_ value: Double, currency: String = "EUR", cents: Bool = false, locale: Locale = TextLanguage.numbers) -> String {
        value.formatted(
            .currency(code: currency)
                .precision(.fractionLength(cents ? 2 : 0))
                .locale(spelling(locale))
        )
    }

    /// Spanne wie "18–30 €", "€18–30" oder "€ 18–30": Das Währungszeichen steht einmal, dort wo es die Sprache verlangt.
    /// Sind beide Beträge gerundet gleich, steht nur einer da.
    public static func range(_ estimate: PriceEstimate, locale: Locale = TextLanguage.numbers) -> String {
        let value = estimate.normalized
        let low = format(value.low, currency: value.currency, locale: locale)
        let high = format(value.high, currency: value.currency, locale: locale)
        guard low != high, let end = low.lastIndex(where: \.isNumber), let start = high.firstIndex(where: \.isNumber) else { return high }
        // Was vor der Zahl steht, kommt vom kleinen Betrag, was dahinter steht, vom großen.
        return low[...end] + "–" + high[start...]
    }

    /// Preis aus dem App Store. Betrag und Währung sind immer die von Apple, nur die Schreibweise folgt der Sprache der Texte.
    /// - Parameter apple: Apples fertiger Text (`displayPrice`); passt er schon zur Sprache, bleibt er, wie er ist.
    public static func store(_ amount: Decimal, style: Decimal.FormatStyle.Currency, apple: String? = nil, locale: Locale = TextLanguage.numbers) -> String {
        let language = locale.language.languageCode?.identifier ?? ""
        if style.locale.language.languageCode?.identifier == language,
           TextLanguage.speaks(language, in: style.locale.region?.identifier) { return apple ?? amount.formatted(style) }
        // Schreibt Apple den Preis ohne Nachkommastellen (etwa in Taiwan), bleibt es dabei.
        let isWhole = apple.map { $0.filter(\.isNumber) == "\(amount)" } ?? false
        return amount.formatted(isWhole ? style.locale(locale).precision(.fractionLength(0)) : style.locale(locale))
    }

    /// Portugiesisch immer wie in Portugal ("150 €"): So sind die Texte geschrieben, und ohne Land nähme das System Brasilien ("€ 150").
    private static func spelling(_ locale: Locale) -> Locale {
        locale.language.languageCode?.identifier == "pt" ? Locale(identifier: "pt_PT") : locale
    }

    /// Rundet auf Beträge, die in Inseraten üblich sind: unter 20 auf ganze, bis 100 auf 5er, bis 500 auf 10er, darüber auf 50er.
    public static func roundedToFriendly(_ value: Double) -> Double {
        guard value.isFinite, value > 0 else { return 0 }
        let step: Double = value < 20 ? 1 : value < 100 ? 5 : value < 500 ? 10 : 50
        return max((value / step).rounded() * step, 1)
    }
}
