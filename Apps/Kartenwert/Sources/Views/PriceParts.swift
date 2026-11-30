import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Preis einer Karte mit sichtbarer Herkunft (Gutachten Kartenwert 1, Nr. 1, 2 und 6; Messlatte Nr. 37 und 38):
/// Marktpreis mit Quelle, Stand und Beleg; eigene Angabe mit Datum; Schätzung nur als Spanne mit „etwa“;
/// wertvolle Karte ohne Beleg ohne Zahl, dafür verkaufte Artikel; unsichere Erkennung bleibt offen.
struct PriceBlock: View {
    @Environment(\.theme) private var theme
    @Environment(\.openURL) private var openURL
    let basis: Valuation.PriceBasis
    let analysis: CardAnalysis
    var quantity = 1
    var isLoading = false
    var supportsLive = false
    var onRefresh: (() -> Void)?

    private var currency: String { analysis.price.normalized.currency }

    var body: some View {
        Card(padding: 20) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    BasisLabel(basis: basis)
                    Spacer(minLength: 0)
                    if isLoading {
                        ProgressView()
                    } else if supportsLive, basis != .open, let onRefresh {
                        Button(action: onRefresh) {
                            Image(systemName: "arrow.clockwise").font(.subheadline.weight(.bold))
                        }
                        .accessibilityLabel(T("live.refresh"))
                    }
                }
                switch basis {
                case .market(let unit, let quote):
                    bigValue(valueText(unit, currency: currency))
                    if quantity > 1 { totalLine(unit) }
                    Text(T("price.market.detail", Money.format(quote.trend, currency: quote.currency, cents: quote.trend < 10), analysis.condition.short))
                        .font(theme.font(.footnote)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    SourceNote(.verified, source: quote.source, asOf: quote.fetchedAt)
                    if let link = quote.link {
                        Link(destination: link) {
                            Label(T("live.proof", quote.source), systemImage: "arrow.up.right.square")
                        }
                        .font(theme.font(.subheadline, weight: .semibold))
                    }
                    if let caveat = Valuation.liveCaveat(for: analysis.card) {
                        Label(caveat, systemImage: "info.circle")
                            .font(theme.font(.caption)).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                case .own(let unit, let date):
                    bigValue(valueText(unit, currency: currency))
                    if quantity > 1 { totalLine(unit) }
                    Text(T("price.own.detail", date.formatted(date: .abbreviated, time: .omitted)))
                        .font(theme.font(.footnote)).foregroundStyle(.secondary)
                case .estimate(let low, let high):
                    bigValue(T("approx.range", Valuation.rangeText(low, high, currency: currency)))
                    Text(supportsLive ? T("price.estimate.noMarket") : T("price.estimate.detail"))
                        .font(theme.font(.footnote)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    SourceNote(.estimated)
                case .unverified:
                    Text(T("price.unverified.title"))
                        .font(theme.heading(.title2))
                    Text(unverifiedText)
                        .font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    if let url = Valuation.soldItemsURL(analysis) {
                        Button {
                            openURL(url)
                        } label: {
                            Label(T("price.sold"), systemImage: "checkmark.seal")
                        }
                        .buttonStyle(.secondary)
                    }
                case .open:
                    Text(T("price.open.title"))
                        .font(theme.heading(.title2))
                    Text(T("price.open.detail"))
                        .font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private var unverifiedText: String {
        let estimate = analysis.price.normalized
        guard estimate.high > 0 else { return T("price.unverified.noHint") }
        return T("price.unverified.detail", Valuation.rangeText(estimate.low, estimate.high, currency: currency))
    }

    private func bigValue(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 40, weight: .heavy, design: theme.fontDesign))
            .foregroundStyle(theme.gradient)
            .monospacedDigit()
            .minimumScaleFactor(0.5)
            .lineLimit(1)
    }

    private func totalLine(_ unit: Double) -> some View {
        Text(T("detail.total.line", quantity, valueText(unit * Double(quantity), currency: currency)))
            .font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
    }
}

/// Kleine Plakette mit der Herkunft des Preises.
struct BasisLabel: View {
    @Environment(\.theme) private var theme
    let basis: Valuation.PriceBasis

    var body: some View {
        Label(basis.kindTitle, systemImage: symbol)
            .font(theme.font(.caption, weight: .bold))
            .foregroundStyle(tint)
            .padding(.horizontal, 10).padding(.vertical, 5)
            .background(tint.opacity(0.12), in: Capsule())
    }

    private var symbol: String {
        switch basis {
        case .market: return "checkmark.seal.fill"
        case .own: return "person.fill.checkmark"
        case .estimate: return "sparkles"
        case .unverified: return "exclamationmark.magnifyingglass"
        case .open: return "questionmark.circle"
        }
    }

    private var tint: Color {
        switch basis {
        case .market, .own: return theme.accent
        case .estimate: return .secondary
        case .unverified, .open: return .orange
        }
    }
}

/// Kurzer Preis in Listen und Ordner-Fächern: belegt fett, geschätzt mit „etwa“, sonst ein Hinweis statt Zahl.
struct PriceTag: View {
    @Environment(\.theme) private var theme
    let basis: Valuation.PriceBasis
    let currency: String
    var quantity = 1
    var font: Font.TextStyle = .caption

    var body: some View {
        Text(text)
            .font(theme.font(font, weight: basis.isProven ? .heavy : .semibold))
            .monospacedDigit()
            .foregroundStyle(color)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
    }

    private var text: String {
        switch basis {
        case .unverified: return T("tag.unverified")
        case .open: return T("tag.open")
        default: return Valuation.priceText(basis, currency: currency, quantity: quantity)
        }
    }

    private var color: Color {
        switch basis {
        case .market, .own: return theme.accent
        case .estimate: return .secondary
        case .unverified, .open: return .orange
        }
    }
}

/// Unsichere Erkennung: erst bestätigen oder eine andere Ausgabe wählen, dann gibt es einen Wert (Gutachten Nr. 6).
struct IdentityConfirmCard: View {
    @Environment(\.theme) private var theme
    let analysis: CardAnalysis
    let onConfirm: () -> Void
    /// `nil`: Alternativen werden nicht angeboten.
    var onChoose: ((CardCandidate) -> Void)?
    var onFix: (() -> Void)?

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Label(T("confirm.title"), systemImage: "questionmark.circle.fill")
                    .font(theme.font(.headline, weight: .bold))
                    .foregroundStyle(.orange)
                Text(T("confirm.body"))
                    .font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Button {
                    Haptics.success()
                    onConfirm()
                } label: {
                    Label(T("confirm.yes", mainLabel), systemImage: "checkmark")
                        .multilineTextAlignment(.leading)
                }
                .buttonStyle(.primary)
                let candidates = (analysis.alternatives ?? []).filter { !$0.label.isEmpty }.prefix(3)
                if let onChoose, !candidates.isEmpty {
                    Text(T("confirm.other")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                    ForEach(Array(candidates), id: \.self) { candidate in
                        Button {
                            Haptics.tap()
                            onChoose(candidate)
                        } label: {
                            HStack {
                                Image(systemName: "rectangle.portrait.on.rectangle.portrait")
                                Text(candidate.label).multilineTextAlignment(.leading)
                                Spacer(minLength: 4)
                                Image(systemName: "chevron.right")
                            }
                            .font(theme.font(.subheadline))
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(theme.accent.opacity(0.08), in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
                        }
                        .buttonStyle(.plain)
                    }
                }
                if let onFix {
                    Button(action: onFix) {
                        Label(T("fix.button"), systemImage: "pencil").font(theme.font(.subheadline, weight: .semibold))
                    }
                    .tint(theme.accent)
                    .frame(maxWidth: .infinity)
                }
            }
        }
    }

    private var mainLabel: String {
        [analysis.card.name, analysis.card.number].filter { !$0.isEmpty }.joined(separator: " · ")
    }
}

/// Wertverlauf der Sammlung je Monat, nur aus Marktpreisen gleicher Herkunft (Gutachten Nr. 7).
/// Ohne zweiten Monat kein Diagramm, sondern ein ehrlicher Hinweis.
struct ValueHistoryCard: View {
    @Environment(\.theme) private var theme
    let cards: [CollectedCard]

    var body: some View {
        let points = Valuation.history(cards)
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("history.title")).font(theme.font(.subheadline, weight: .bold)).foregroundStyle(.secondary)
                if points.count >= 2 {
                    Chart(points) { point in
                        AreaMark(x: .value(T("history.month"), point.date, unit: .month), y: .value(T("history.value"), point.value))
                            .foregroundStyle(theme.accent.opacity(0.15))
                            .interpolationMethod(.monotone)
                        LineMark(x: .value(T("history.month"), point.date, unit: .month), y: .value(T("history.value"), point.value))
                            .foregroundStyle(theme.accent)
                            .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round))
                            .interpolationMethod(.monotone)
                        PointMark(x: .value(T("history.month"), point.date, unit: .month), y: .value(T("history.value"), point.value))
                            .foregroundStyle(theme.accent)
                    }
                    .chartXAxis {
                        AxisMarks(values: .stride(by: .month)) { _ in
                            AxisValueLabel(format: .dateTime.month(.abbreviated))
                        }
                    }
                    .frame(height: 160)
                    .accessibilityLabel(T("history.a11y", points.count))
                    if let change = Valuation.sameCardsChange(cards) {
                        let since = Self.monthLabel(change.since)
                        Label(T("history.same", (change.change >= 0 ? "+" : "−") + Money.format(abs(change.change)), since),
                              systemImage: change.change >= 0 ? "arrow.up.right" : "arrow.down.right")
                            .font(theme.font(.subheadline, weight: .semibold))
                            .foregroundStyle(change.change >= 0 ? theme.accent : .orange)
                    }
                    Text(T("history.note")).font(theme.font(.caption)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    Label(T("history.notYet"), systemImage: "calendar.badge.clock")
                        .font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private static func monthLabel(_ month: String) -> String {
        Valuation.MonthValue(month: month, value: 0).date.formatted(.dateTime.month(.wide).year())
    }
}

/// Einzel-Inserat nach dem Muster von Wiederwert: Plattform wählen, Text aus bestätigten Angaben,
/// Preis nur aus einem belegten Preis, dann Foto und Text übergeben (Gutachten Nr. 8).
struct SingleListingSheet: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    let card: CollectedCard

    @State private var platform = "cardmarket"
    @State private var priceText = ""

    private static let platforms = ["cardmarket", "ebay", "kleinanzeigen"]

    private var askingPrice: Double? {
        Double(priceText.replacingOccurrences(of: ",", with: ".")).flatMap { $0 > 0 ? $0 : nil }
    }

    private var listing: (title: String, text: String) { Valuation.singleListing(card, askingPrice: askingPrice) }

    private var images: [UIImage] {
        card.photo.flatMap { UIImage(data: $0) }.map { [$0] } ?? []
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 14) {
                        CardThumb(data: card.photo, game: card.gameKind, name: card.name, width: 64)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(listing.title).font(theme.font(.headline, weight: .bold)).fixedSize(horizontal: false, vertical: true)
                            if let analysis = card.analysis { GradeBadge(condition: analysis.condition) }
                        }
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        Text(T("listing.platform")).font(theme.font(.caption, weight: .bold)).foregroundStyle(.secondary)
                        Picker(T("listing.platform"), selection: $platform) {
                            ForEach(Self.platforms, id: \.self) { id in
                                Text(Marketplaces.find(id)?.name ?? id).tag(id)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                    priceSection
                    VStack(alignment: .leading, spacing: 8) {
                        Text(T("listing.text")).font(theme.font(.caption, weight: .bold)).foregroundStyle(.secondary)
                        Text(listing.text)
                            .font(theme.font(.subheadline))
                            .textSelection(.enabled)
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .cardSurface()
                    }
                    HandoverBar(text: listing.text, images: images, shareTitle: T("listing.share"))
                    if let sell = Marketplaces.find(platform)?.sellURL {
                        Button {
                            Handover.copy(listing.text)
                            openURL(sell)
                        } label: {
                            Label(T("listing.open", Marketplaces.find(platform)?.name ?? ""), systemImage: "arrow.up.right.square")
                        }
                        .buttonStyle(.secondary)
                    }
                }
                .padding(20)
            }
            .screenBackground()
            .navigationTitle(T("listing.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } }
            }
            .onAppear {
                if priceText.isEmpty, let suggested = Valuation.suggestedAskingPrice(card) {
                    priceText = suggested.formatted(.number.precision(.fractionLength(0...2)))
                }
            }
        }
    }

    @ViewBuilder
    private var priceSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(T("listing.price.label")).font(theme.font(.subheadline, weight: .semibold))
                Spacer()
                TextField(T("listing.price.placeholder"), text: $priceText)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: 110)
                Text(Valuation.currency(of: card) == "EUR" ? "€" : Valuation.currency(of: card)).foregroundStyle(.secondary)
            }
            switch Valuation.basis(of: card) {
            case .market(_, let quote):
                Text(T("listing.price.fromMarket", quote.source)).font(theme.font(.caption)).foregroundStyle(.secondary)
            case .own:
                Text(T("listing.price.fromOwn")).font(theme.font(.caption)).foregroundStyle(.secondary)
            default:
                Text(T("listing.price.none")).font(theme.font(.caption)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                if let analysis = card.analysis, let url = Valuation.soldItemsURL(analysis) {
                    Link(destination: url) { Label(T("price.sold"), systemImage: "checkmark.seal") }
                        .font(theme.font(.subheadline, weight: .semibold))
                }
            }
        }
        .padding(14)
        .cardSurface()
    }
}

/// Verkaufsorte ohne geschätzte Zahlen: für belegte Preise (die Schätzung würde ihnen widersprechen)
/// und für Karten ohne Beleg (dort zeigen wir keine Zahl). Je Ort ein Link zur Suche.
struct MarketLinks: View {
    @Environment(\.theme) private var theme
    let analysis: CardAnalysis

    private static let order = ["cardmarket", "ebay", "kleinanzeigen"]

    var body: some View {
        VStack(spacing: 8) {
            ForEach(Self.order, id: \.self) { id in
                if let market = Marketplaces.find(id), let url = market.searchURL(for: analysis.bestSearchQuery) {
                    Link(destination: url) {
                        HStack(spacing: 12) {
                            Image(systemName: market.systemImage)
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(market.tint)
                                .frame(width: 30, height: 30)
                                .background(market.tint.opacity(0.12), in: Circle())
                            VStack(alignment: .leading, spacing: 2) {
                                HStack(spacing: 6) {
                                    Text(market.name).font(theme.font(.subheadline, weight: .semibold))
                                    if id == analysis.bestMarket {
                                        Text(T("market.recommended"))
                                            .font(theme.font(.caption2, weight: .bold))
                                            .foregroundStyle(theme.onAccent)
                                            .padding(.horizontal, 6).padding(.vertical, 2)
                                            .background(theme.accent, in: Capsule())
                                    }
                                }
                                Text(T(id == "ebay" ? "market.link.sold" : "market.link.search"))
                                    .font(theme.font(.caption)).foregroundStyle(.secondary)
                            }
                            Spacer(minLength: 0)
                            Image(systemName: "arrow.up.right.square").foregroundStyle(.secondary)
                        }
                        .padding(12)
                        .cardSurface()
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

/// Sammel-Inserat für den Kleinkram: Text plus die eigenen Fotos der Karten (höchstens zehn), zum Teilen oder Sichern.
struct BundleListingSheet: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    let cards: [CollectedCard]

    private var chosen: [CollectedCard] { Valuation.bundleCards(cards) }
    private var text: String { Valuation.bundleListing(cards) }
    private var images: [UIImage] { chosen.compactMap { $0.photo.flatMap(UIImage.init(data:)) }.prefix(10).map { $0 } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if !images.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(Array(chosen.filter { $0.photo != nil }.prefix(10))) { card in
                                    CardThumb(data: card.photo, game: card.gameKind, name: card.name, width: 64)
                                }
                            }
                        }
                        Text(T("bundle.photos", images.count)).font(theme.font(.caption)).foregroundStyle(.secondary)
                    }
                    Text(text)
                        .font(theme.font(.subheadline))
                        .textSelection(.enabled)
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .cardSurface()
                    HandoverBar(text: text, images: images, shareTitle: T("listing.share"))
                }
                .padding(20)
            }
            .screenBackground()
            .navigationTitle(T("bundle.share"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } }
            }
        }
    }
}
