import SwiftUI
import SwiftData
import PhotoCore

/// Startseite: Titel mit Umschalter Karte · Münze, Wert-Etikett mit der Spanne, eine leise Zeile mit Foto-Hinweis,
/// „Zustand schätzen“ und Gratis-Zähler, darunter „Zuletzt bestimmt“ (nur Preise, keine Urteil-Kapseln). Bestimmen läuft
/// über den runden Kamera-Knopf der Menüleiste (Blindtest Claude Runde 3).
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
                VStack(alignment: .leading, spacing: 16) {
                    topBar
                    valueLabel
                    // Keine zweite „Bestimmen“-Karte mehr: die Hauptaktion ist der runde Kamera-Knopf in der Menüleiste
                    // (Blindtest Claude Runde 3 Nr. 4). Hier nur eine leise Zeile mit Hinweis, „Zustand schätzen“ und Gratis-Zähler.
                    quietScanHint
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

    /// Wert-Etikett: Sammlung · Stücke · Ordner, Spanne in Titelschrift (Messlatte Nr. 38: immer Spanne), ohne Wertband
    /// (Blindtest Claude Runde 3 Nr. 7). Antippen öffnet die Sammlung.
    private var valueLabel: some View {
        Button(action: onOpenCollection) {
            KWLabel {
                VStack(alignment: .leading, spacing: 8) {
                    KWLabelHead(text: T("start.label.head", pieces, folders))
                    if pieces > 0 {
                        Text(Valuation.coarseRangeText(totalLow, totalHigh))
                            .font(KWStyle.head(44, relativeTo: .largeTitle))
                            .monospacedDigit()
                            .lineLimit(1)
                            .minimumScaleFactor(0.5)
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

    /// Leise Zeile statt zweiter Bestimmen-Karte: Hinweis zum Foto (grau), „Zustand schätzen“ als Textlink und darunter
    /// der Gratis-Zähler als 13-pt-Fußzeile (Blindtest Claude Runde 3 Nr. 1, 4 und 5).
    private var quietScanHint: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(kind.wrappedValue == .card ? T("start.finder.card") : T("start.finder.coin"))
                .font(KWStyle.body(15, relativeTo: .subheadline))
                .foregroundStyle(KWStyle.mute)
                .fixedSize(horizontal: false, vertical: true)
            Button {
                Haptics.tap()
                onScan(kind.wrappedValue, true)
            } label: {
                HStack(spacing: 4) {
                    Text(T("start.condition"))
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .accessibilityHidden(true)
                }
                .font(KWStyle.body(15, weight: .semibold, relativeTo: .subheadline))
                .foregroundStyle(KWStyle.ac)
                .frame(minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            freeCounter
        }
        .padding(.horizontal, 4)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var freeCounter: some View {
        if !core.purchases.hasAccess {
            let left = core.gate.freeScansLeft
            let total = core.gate.freeScans
            Text(left > 0 ? T("start.free", left, total) : T("start.free.none"))
                .font(KWStyle.body(13, relativeTo: .footnote))
                .foregroundStyle(KWStyle.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Zuletzt bestimmt

    private struct RecentItem: Identifiable {
        let id: String
        let date: Date
        let title: String
        let detail: String
        let price: String
        let card: CollectedCard?
    }

    private var recentItems: [RecentItem] {
        let cardItems: [RecentItem] = cards.prefix(3).map { card in
            let basis = Valuation.basis(of: card)
            let price: String
            switch basis {
            case .unverified: price = T("tag.unverified")
            case .open: price = T("tag.open")
            default: price = Valuation.priceText(basis, currency: Valuation.currency(of: card))
            }
            let language = card.analysis?.card.language ?? ""
            let detail = [card.setName, card.number, language].filter { !$0.isEmpty }.joined(separator: " · ")
            return RecentItem(id: "card-\(card.id.uuidString)", date: card.createdAt, title: card.name, detail: detail,
                              price: price, card: card)
        }
        let coinItems: [RecentItem] = coins.prefix(3).map { coin in
            let analysis = coin.analysis
            var price = T("basis.open")
            if coin.identityConfirmed, let analysis {
                let estimate = analysis.price.normalized
                price = Valuation.coarseRangeText(estimate.low, estimate.high, currency: estimate.currency)
            }
            let detail = analysis?.coin.issueLine ?? coin.country
            return RecentItem(id: "coin-\(coin.id.uuidString)", date: coin.createdAt, title: coin.name, detail: detail,
                              price: price, card: nil)
        }
        return Array((cardItems + coinItems).sorted { $0.date > $1.date }.prefix(3))
    }

    @ViewBuilder
    private var recent: some View {
        let items = recentItems
        if !items.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                KWSectionTitle(T("start.recent"))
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
            // Nur der Preis, ohne Urteil-Kapsel daneben (Blindtest Claude Runde 3 Nr. 2: sie wiederholte den Preis).
            Text(item.price)
                .font(KWStyle.headBold(19, relativeTo: .headline))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .foregroundStyle(KWStyle.fg)
        .padding(.vertical, 12)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
