import SwiftUI
import SwiftData
import PhotoCore

/// Startseite im Grundstil „Grading-Etikett“ (Platz 1, `entwuerfe/bilder/1-empfehlung.jpg`): Titel mit Umschalter Karte · Münze,
/// Wert-Etikett mit Wertband und Strichcode-Kante (ersetzt Kopf und Kurzblick), breites Sucher-Feld „Bestimmen“, daneben
/// „Zustand schätzen“ mit ehrlichem Gratis-Zähler, darunter „Zuletzt bestimmt“ mit Urteil-Stempel.
struct StartView: View {
    @Environment(CoreServices.self) private var core
    @Query(sort: \CollectedCard.createdAt, order: .reverse) private var cards: [CollectedCard]
    @Query(sort: \CollectedCoin.createdAt, order: .reverse) private var coins: [CollectedCoin]
    @AppStorage(ItemKind.storageKey) private var kindRaw = ItemKind.card.rawValue

    /// Öffnet die Kamera; `focusCondition`: Ablauf „Zustand schätzen“.
    let onScan: (ItemKind, Bool) -> Void
    let onOpenCollection: () -> Void

    private var kind: Binding<ItemKind> {
        Binding(get: { ItemKind(rawValue: kindRaw) ?? .card }, set: { kindRaw = $0.rawValue })
    }

    private var summary: Valuation.Summary { Valuation.summary(of: cards) }
    private var coinRange: (low: Double, high: Double) { CoinValuation.range(of: coins) }
    private var totalLow: Double { summary.low + coinRange.low }
    private var totalHigh: Double { summary.high + coinRange.high }
    private var pieces: Int { summary.cardCount + CoinValuation.count(of: coins) }
    private var folders: Int { Set(cards.map(\.game)).count + (coins.isEmpty ? 0 : 1) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    topBar
                    valueLabel
                    ViewfinderField(
                        title: T("start.identify"),
                        lines: kind.wrappedValue == .card
                            ? [T("start.finder.card"), T("start.finder.sub.card")]
                            : [T("start.finder.coin"), T("start.finder.sub.coin")],
                        isCoin: kind.wrappedValue == .coin
                    ) {
                        onScan(kind.wrappedValue, false)
                    }
                    conditionRow
                    recent
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .kwScreen()
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    /// Titel links, Umschalter Karte · Münze rechts (eckig).
    private var topBar: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .center, spacing: 12) {
                KWPageTitle(text: T("start.title"))
                Spacer(minLength: 8)
                KindToggle(kind: kind)
            }
            VStack(alignment: .leading, spacing: 8) {
                KWPageTitle(text: T("start.title"))
                KindToggle(kind: kind)
            }
        }
    }

    /// Wert-Etikett: Sammlung · Stücke · Ordner, Spanne in Titelschrift, Wertband (Messlatte Nr. 38: immer Spanne). Antippen öffnet die Sammlung.
    private var valueLabel: some View {
        Button(action: onOpenCollection) {
            KWLabel(barcode: true) {
                VStack(alignment: .leading, spacing: 8) {
                    KWLabelHead(text: T("start.label.head", pieces, folders), trailing: String(format: "NR %04ld", pieces))
                    if pieces > 0 {
                        Text(Valuation.coarseRangeText(totalLow, totalHigh))
                            .font(KWStyle.head(40, relativeTo: .largeTitle))
                            .monospacedDigit()
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)
                        ValueBand(low: totalLow, high: totalHigh)
                    } else {
                        Text(T("start.empty.title"))
                            .font(KWStyle.headBold(22, relativeTo: .title2))
                            .fixedSize(horizontal: false, vertical: true)
                        Text(T("start.empty"))
                            .font(KWStyle.body(15, relativeTo: .subheadline))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .foregroundStyle(KWStyle.fg)
            }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(T("start.glance.a11y", pieces, folders))
        .accessibilityValue(pieces > 0 ? Valuation.coarseRangeText(totalLow, totalHigh) : "")
    }

    /// „Zustand schätzen“ als Rahmen-Knopf, daneben der ehrliche Gratis-Zähler (Kern zählt insgesamt, nicht je Tag).
    private var conditionRow: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .center, spacing: 14) {
                conditionButton.frame(maxWidth: 190)
                freeCounter
                Spacer(minLength: 0)
            }
            VStack(alignment: .leading, spacing: 10) {
                conditionButton
                freeCounter
            }
        }
    }

    private var conditionButton: some View {
        Button { onScan(kind.wrappedValue, true) } label: {
            Label(T("start.condition"), systemImage: "viewfinder")
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(.kwOutline)
    }

    @ViewBuilder
    private var freeCounter: some View {
        if !core.purchases.hasAccess {
            let left = core.gate.freeScansLeft
            let total = core.gate.freeScans
            VStack(alignment: .leading, spacing: 4) {
                if total > 0 {
                    HStack(spacing: 3) {
                        ForEach(0..<min(total, 10), id: \.self) { index in
                            Rectangle()
                                .fill(index < left ? KWStyle.ac : KWStyle.card)
                                .overlay { Rectangle().strokeBorder(index < left ? KWStyle.ac : KWStyle.line, lineWidth: KWStyle.hairline) }
                                .frame(width: 11, height: 11)
                        }
                    }
                    .accessibilityHidden(true)
                }
                Text(left > 0 ? T("start.free", left, total) : T("start.free.none"))
                    .font(KWStyle.body(13, weight: .medium, relativeTo: .footnote))
                    .foregroundStyle(KWStyle.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    // MARK: Zuletzt bestimmt

    private struct RecentItem: Identifiable {
        let id: String
        let date: Date
        let title: String
        let detail: String
        let price: String
        let tier: Valuation.Tier?
        let card: CollectedCard?
    }

    private var recentItems: [RecentItem] {
        let cardItems: [RecentItem] = cards.prefix(3).map { card in
            let basis = Valuation.basis(of: card)
            let tier: Valuation.Tier? = basis.countsInSum ? card.analysis.flatMap { Valuation.tier(of: basis, analysis: $0) } : nil
            let price: String
            switch basis {
            case .unverified: price = T("tag.unverified")
            case .open: price = T("tag.open")
            default: price = Valuation.priceText(basis, currency: Valuation.currency(of: card))
            }
            let language = card.analysis?.card.language ?? ""
            let detail = [card.setName, card.number, language].filter { !$0.isEmpty }.joined(separator: " · ")
            return RecentItem(id: "card-\(card.id.uuidString)", date: card.createdAt, title: card.name, detail: detail,
                              price: price, tier: tier, card: card)
        }
        let coinItems: [RecentItem] = coins.prefix(3).map { coin in
            let analysis = coin.analysis
            var tier: Valuation.Tier?
            var price = T("basis.open")
            if coin.identityConfirmed, let analysis {
                let estimate = analysis.price.normalized
                tier = CoinValuation.tier(of: analysis)
                price = Valuation.coarseRangeText(estimate.low, estimate.high, currency: estimate.currency)
            }
            let detail = analysis?.coin.issueLine ?? coin.country
            return RecentItem(id: "coin-\(coin.id.uuidString)", date: coin.createdAt, title: coin.name, detail: detail,
                              price: price, tier: tier, card: nil)
        }
        return Array((cardItems + coinItems).sorted { $0.date > $1.date }.prefix(3))
    }

    @ViewBuilder
    private var recent: some View {
        let items = recentItems
        if !items.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                KWSectionTitle(T("start.recent"))
                    .padding(.top, 6)
                ForEach(items) { item in
                    NavigationLink {
                        if let card = item.card {
                            CardDetailView(card: card)
                        } else {
                            CoinListView()
                        }
                    } label: {
                        recentRow(item)
                    }
                    .buttonStyle(.plain)
                    Rectangle().fill(KWStyle.line).frame(height: KWStyle.hairline)
                }
            }
        }
    }

    private func recentRow(_ item: RecentItem) -> some View {
        HStack(alignment: .top, spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                Text(item.title)
                    .font(KWStyle.body(16, weight: .bold, relativeTo: .headline))
                    .lineLimit(2)
                if !item.detail.isEmpty {
                    Text(item.detail)
                        .font(KWStyle.body(13, relativeTo: .footnote))
                        .foregroundStyle(KWStyle.mute)
                        .lineLimit(2)
                }
            }
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 5) {
                Text(item.price)
                    .font(KWStyle.headBold(19, relativeTo: .headline))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                if let tier = item.tier { VerdictChip(tier: tier) }
            }
        }
        .foregroundStyle(KWStyle.fg)
        .padding(.vertical, 12)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
