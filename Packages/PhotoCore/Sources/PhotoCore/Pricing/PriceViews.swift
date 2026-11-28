import SwiftUI

/// Großer Preis, der beim Erscheinen hochzählt, mit Spanne darunter.
public struct PriceHero: View {
    @Environment(\.theme) private var theme
    let estimate: PriceEstimate
    let caption: String
    let cents: Bool

    /// - Parameters:
    ///   - caption: Zeile über dem Preis, z. B. "Realistischer Verkaufspreis".
    ///   - cents: Nachkommastellen zeigen (für Kleinbeträge, z. B. Sammelkarten unter 1 €).
    public init(estimate: PriceEstimate, caption: String, cents: Bool = false) {
        self.estimate = estimate.normalized
        self.caption = caption
        self.cents = cents
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(caption)
                .font(theme.font(.subheadline, weight: .semibold))
                .foregroundStyle(.secondary)
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                CountUp(estimate.typical, fractionDigits: cents ? 2 : 0, font: .system(size: 60, weight: .heavy, design: theme.fontDesign))
                Text(currencySymbol)
                    .font(.system(size: 34, weight: .bold, design: theme.fontDesign))
            }
            .foregroundStyle(theme.gradient)
            Text(L("price.range", Money.range(estimate)))
                .font(theme.font(.subheadline))
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(caption): \(Money.format(estimate.typical, currency: estimate.currency, cents: cents)). \(L("price.range", Money.range(estimate)))")
    }

    private var currencySymbol: String {
        let locale = Locale.current
        if locale.currency?.identifier == estimate.currency { return locale.currencySymbol ?? estimate.currency }
        return estimate.currency == "EUR" ? "€" : estimate.currency
    }
}

/// Balken von "schnell" bis "mit Geduld" mit Markierung beim realistischen Preis.
public struct PriceRangeBar: View {
    @Environment(\.theme) private var theme
    let estimate: PriceEstimate
    /// Optional: gewählter Preis (z. B. aus der Strategie-Auswahl), wird als Punkt gezeigt.
    let selected: Double?

    public init(estimate: PriceEstimate, selected: Double? = nil) {
        self.estimate = estimate.normalized
        self.selected = selected
    }

    private func fraction(_ value: Double) -> Double {
        let span = estimate.high - estimate.low
        guard span > 0 else { return 0.5 }
        return min(max((value - estimate.low) / span, 0), 1)
    }

    public var body: some View {
        VStack(spacing: 8) {
            GeometryReader { proxy in
                let width = proxy.size.width
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(LinearGradient(colors: [theme.accent.opacity(0.25), theme.accent, theme.accentSecondary], startPoint: .leading, endPoint: .trailing))
                        .frame(height: 10)
                    Circle()
                        .fill(Color.cardBackground)
                        .frame(width: 22, height: 22)
                        .overlay { Circle().strokeBorder(theme.accent, lineWidth: 5) }
                        .shadow(color: .black.opacity(0.15), radius: 4, y: 2)
                        .offset(x: (width - 22) * fraction(selected ?? estimate.typical))
                        .animation(.spring(response: 0.4, dampingFraction: 0.75), value: selected)
                }
                .frame(height: 22)
            }
            .frame(height: 22)
            HStack(alignment: .top) {
                label(L("price.strategy.quick"), value: estimate.low, alignment: .leading)
                Spacer()
                label(L("price.strategy.fair"), value: estimate.typical, alignment: .center)
                Spacer()
                label(L("price.strategy.patient"), value: estimate.high, alignment: .trailing)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func label(_ title: String, value: Double, alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 1) {
            Text(Money.format(value, currency: estimate.currency))
                .font(theme.font(.subheadline, weight: .bold))
                .monospacedDigit()
            Text(title).font(theme.font(.caption)).foregroundStyle(.secondary)
        }
    }
}

/// Auswahl "schnell / fair / mit Geduld" mit dem jeweiligen Preis.
public struct PriceStrategyPicker: View {
    @Environment(\.theme) private var theme
    let estimate: PriceEstimate
    @Binding var selection: PriceStrategy

    public init(estimate: PriceEstimate, selection: Binding<PriceStrategy>) {
        self.estimate = estimate.normalized
        self._selection = selection
    }

    public var body: some View {
        HStack(spacing: 8) {
            ForEach(PriceStrategy.allCases) { strategy in
                let isSelected = strategy == selection
                Button {
                    Haptics.tick()
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) { selection = strategy }
                } label: {
                    VStack(spacing: 5) {
                        Image(systemName: strategy.systemImage).font(.subheadline.weight(.semibold))
                        Text(strategy.title)
                            .font(theme.font(.caption, weight: .semibold))
                            .lineLimit(1)
                            .minimumScaleFactor(0.75)
                        Text(Money.format(estimate.price(for: strategy), currency: estimate.currency))
                            .font(theme.font(.subheadline, weight: .bold))
                            .monospacedDigit()
                    }
                    .foregroundStyle(isSelected ? theme.onAccent : .primary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(
                        isSelected ? theme.actionFill : AnyShapeStyle(Color.secondary.opacity(0.1)),
                        in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                    )
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(strategy.title), \(Money.format(estimate.price(for: strategy), currency: estimate.currency)). \(strategy.detail)")
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
    }
}

/// Vergleich der Marktplätze: Preis, was nach Gebühren übrig bleibt, wie schnell es geht, Link zum Nachprüfen.
public struct MarketComparison: View {
    @Environment(\.theme) private var theme
    @Environment(\.openURL) private var openURL
    let quotes: [MarketQuote]
    let currency: String
    /// Suchbegriff für die Links "Preise ansehen", z. B. "Levi's 501 Jeans".
    let searchQuery: String
    /// Kennung des empfohlenen Marktplatzes.
    let recommended: String?

    public init(quotes: [MarketQuote], currency: String, searchQuery: String, recommended: String? = nil) {
        self.quotes = quotes
        self.currency = currency
        self.searchQuery = searchQuery
        self.recommended = recommended
    }

    public var body: some View {
        VStack(spacing: 10) {
            ForEach(quotes) { quote in
                row(quote, market: Marketplaces.find(quote.marketplace))
            }
            Text(L("price.feesNote", Marketplaces.feesAsOf))
                .font(theme.font(.caption))
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func row(_ quote: MarketQuote, market: Marketplace?) -> some View {
        let estimate = quote.estimate(currency: currency)
        let payout = market?.payout(price: estimate.typical) ?? estimate.typical
        let isRecommended = recommended?.lowercased() == quote.marketplace.lowercased()
        return VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                Image(systemName: market?.systemImage ?? "storefront.fill")
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                    .background(market?.tint ?? theme.accent, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(market?.name ?? quote.marketplace.capitalized)
                            .font(theme.font(.headline, weight: .semibold))
                        if isRecommended {
                            Text(L("price.recommended"))
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(theme.onAccent)
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3)
                                .background(theme.actionFill, in: Capsule())
                        }
                    }
                    Text(L("price.sellDays", max(quote.sellDays, 1)))
                        .font(theme.font(.caption))
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 4)
                VStack(alignment: .trailing, spacing: 2) {
                    Text(Money.format(estimate.typical, currency: currency))
                        .font(theme.font(.headline, weight: .bold))
                        .monospacedDigit()
                    Text(Money.range(estimate))
                        .font(theme.font(.caption))
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
            }
            if !quote.note.isEmpty {
                Text(quote.note)
                    .font(theme.font(.footnote))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack {
                Label(
                    market?.fee.isFree == false
                        ? L("price.payout.fee", Money.format(payout, currency: currency))
                        : L("price.payout.free"),
                    systemImage: "banknote"
                )
                .font(theme.font(.caption, weight: .medium))
                .foregroundStyle(theme.accent)
                Spacer()
                if let url = market?.searchURL(for: searchQuery) {
                    Button {
                        openURL(url)
                    } label: {
                        Label(L("price.check"), systemImage: "arrow.up.right.square")
                            .font(theme.font(.caption, weight: .semibold))
                    }
                    .tint(theme.accent)
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface(selected: isRecommended)
    }
}
