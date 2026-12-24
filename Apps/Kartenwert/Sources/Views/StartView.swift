import SwiftUI
import SwiftData
import PhotoCore

/// Start: was die Sammlung nach belegten Preisen wert ist, die drei wertvollsten Karten, genau ein nächster Schritt und die
/// letzten Stücke.
struct StartView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Query(sort: \CollectedCard.createdAt, order: .reverse) private var cards: [CollectedCard]
    @Query(sort: \CollectedCoin.createdAt, order: .reverse) private var coins: [CollectedCoin]
    @State private var refreshing = false
    @State private var showLookup = false

    let onScan: () -> Void
    let onOpenCollection: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    if cards.isEmpty && coins.isEmpty {
                        empty
                    } else {
                        hero
                        if !fanCards.isEmpty { fan }
                        nextStep
                        recent
                    }
                    freeLine
                }
                .foregroundStyle(KWStyle.fg)
                .padding(.horizontal, 20)
                .padding(.top, 24)
                .padding(.bottom, 24)
            }
            .kwScreen()
            .kwClockStrip()
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showLookup) { PriceLookupView() }
        }
    }

    // MARK: Wert

    private var hero: some View {
        let summary = Valuation.summary(of: Valuation.pieces(cards, coins))
        return VStack(alignment: .leading, spacing: 4) {
            Text(T("start.value"))
                .font(KWStyle.body(16, relativeTo: .body))
                .foregroundStyle(KWStyle.mute)
            Text(summary.pricedCount > 0 ? valueText(summary.value, currency: summary.currency) : T("start.noPrice"))
                .font(summary.pricedCount > 0 ? KWStyle.number(64) : KWStyle.head(34, relativeTo: .largeTitle))
                .lineLimit(summary.pricedCount > 0 ? 1 : 2)
                .minimumScaleFactor(0.5)
            Text(T("start.priced", summary.pricedCount, summary.pieceCount))
                .font(KWStyle.body(16, relativeTo: .body))
                .foregroundStyle(KWStyle.mute)
            if summary.foreignCount > 0 {
                Text(TN("value.foreign", summary.foreignCount))
                    .font(KWStyle.body(14, relativeTo: .subheadline))
                    .foregroundStyle(KWStyle.mute)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    /// Die drei wertvollsten Karten, ohne Preise die drei neuesten.
    private var fanCards: [CollectedCard] {
        let top = Valuation.topCards(cards)
        return top.isEmpty ? Array(cards.prefix(3)) : top
    }

    private var fan: some View {
        let shown = fanCards
        return Button(action: onOpenCollection) {
            ZStack {
                ForEach(Array(shown.enumerated()).reversed(), id: \.element.id) { index, card in
                    // Die erste liegt vorn in der Mitte, die anderen links und rechts dahinter.
                    let side: Double = index == 0 ? 0 : (index == 1 ? -1 : 1)
                    CardThumb(data: card.photo, name: card.name, width: 180 * cardAspect)
                        .overlay {
                            RoundedRectangle(cornerRadius: 180 * cardAspect * 0.05, style: .continuous).strokeBorder(KWStyle.bg, lineWidth: 1.5)
                        }
                        .rotationEffect(.degrees(side * 9), anchor: .bottom)
                        .offset(x: side * 82, y: side == 0 ? 0 : 8)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 204)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("start.openCollection"))
    }

    // MARK: Nächster Schritt

    /// Höchstens ein Vorschlag: bestätigen, Preis nachtragen, schützen oder Marktpreise auffrischen.
    @ViewBuilder
    private var nextStep: some View {
        if let card = cards.first(where: { !$0.identityConfirmed }) {
            NavigationLink { CardDetailView(card: card) } label: { step(T("next.confirm.title", card.name), T("next.confirm.body")) }
                .buttonStyle(.plain)
        } else if let coin = coins.first(where: { !$0.identityConfirmed }) {
            NavigationLink { CoinDetailView(coin: coin) } label: { step(T("next.confirm.title", coin.name), T("next.confirm.body")) }
                .buttonStyle(.plain)
        } else if let card = cards.first(where: { !$0.priceBasis.isProven && Valuation.deservesLook($0.analysis) }) {
            NavigationLink { CardDetailView(card: card) } label: { step(T("next.price.title", card.name), T("next.price.body")) }
                .buttonStyle(.plain)
        } else if let card = Valuation.unprotectedValuable(cards) {
            NavigationLink { CardDetailView(card: card) } label: { step(T("next.protect.title", card.name), T("next.protect.body")) }
                .buttonStyle(.plain)
        } else {
            let stale = Valuation.needsPriceCheck(cards)
            if !stale.isEmpty {
                Button {
                    Task {
                        refreshing = true
                        _ = await PriceRefresher.refreshAll(stale, context: context)
                        refreshing = false
                    }
                } label: {
                    step(TN("next.refresh.title", stale.count), T("next.refresh.body"), isBusy: refreshing)
                }
                .buttonStyle(.plain)
                .disabled(refreshing)
            }
        }
    }

    private func step(_ title: String, _ detail: String, isBusy: Bool = false) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline))
                Text(detail).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            if isBusy {
                ProgressView()
            } else {
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(KWStyle.mute).accessibilityHidden(true)
            }
        }
        .foregroundStyle(KWStyle.fg)
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .kwCard()
        .contentShape(Rectangle())
    }

    // MARK: Zuletzt

    private struct Recent: Identifiable {
        let id: UUID
        let date: Date
        var card: CollectedCard?
        var coin: CollectedCoin?
    }

    private var recentItems: [Recent] {
        let all: [Recent] = cards.prefix(4).map { Recent(id: $0.id, date: $0.createdAt, card: $0) }
            + coins.prefix(4).map { Recent(id: $0.id, date: $0.createdAt, coin: $0) }
        return Array(all.sorted { $0.date > $1.date }.prefix(4))
    }

    private var recent: some View {
        VStack(alignment: .leading, spacing: 4) {
            KWSectionTitle(T("start.recent"))
            ForEach(recentItems) { item in
                if let card = item.card {
                    NavigationLink { CardDetailView(card: card) } label: { PieceRow(card: card) }.buttonStyle(.plain)
                } else if let coin = item.coin {
                    NavigationLink { CoinDetailView(coin: coin) } label: { PieceRow(coin: coin) }.buttonStyle(.plain)
                }
                KWHairline()
            }
        }
    }

    // MARK: Leer und Gratis-Zähler

    private var empty: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(T("start.empty.title")).font(KWStyle.head(32, relativeTo: .largeTitle)).accessibilityAddTraits(.isHeader)
            Text(T("start.empty")).font(KWStyle.body(17, relativeTo: .body)).foregroundStyle(KWStyle.mute)
            HStack(spacing: 10) {
                ForEach(0..<3, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .strokeBorder(KWStyle.pocket, lineWidth: 1.5)
                        .aspectRatio(cardAspect, contentMode: .fit)
                }
            }
            .accessibilityHidden(true)
            Button(T("start.scan"), action: onScan).buttonStyle(.kwFilled)
            Button(T("lookup.button")) { showLookup = true }.buttonStyle(.kwOutline)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    private var freeLine: some View {
        if !core.purchases.hasAccess {
            let left = core.gate.freeScansLeft
            Text(left > 0 ? TN("start.free", left) : T("start.free.none"))
                .font(KWStyle.body(14, relativeTo: .footnote))
                .foregroundStyle(KWStyle.mute)
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
        }
    }
}
