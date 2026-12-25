import SwiftUI
import SwiftData
import PhotoCore

/// Start: die besten Karten groß im Messrahmen zum Blättern, darüber der Wert der Sammlung, darunter genau ein nächster
/// Schritt und die letzten Stücke.
struct StartView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Query(sort: \CollectedCard.createdAt, order: .reverse) private var cards: [CollectedCard]
    @Query(sort: \CollectedCoin.createdAt, order: .reverse) private var coins: [CollectedCoin]
    @State private var refreshing = false
    @State private var showLookup = false
    @State private var frontID: UUID?
    @Environment(\.dynamicTypeSize) private var typeSize

    let onScan: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if cards.isEmpty && coins.isEmpty {
                        empty.padding(.horizontal, 20)
                    } else {
                        hero.padding(.horizontal, 20)
                        if !showCards.isEmpty { showcase }
                        VStack(alignment: .leading, spacing: 20) {
                            nextStep
                            recent
                        }
                        .padding(.horizontal, 20)
                    }
                    freeLine.padding(.horizontal, 20)
                }
                .foregroundStyle(KWStyle.fg)
                .padding(.top, 16)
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
        let stacked = typeSize.isAccessibilitySize
        let layout = stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
        return VStack(alignment: .leading, spacing: 4) {
            layout {
                Text(summary.pricedCount > 0 ? valueText(summary.value, currency: summary.currency) : T("start.noPrice"))
                    .font(summary.pricedCount > 0 ? KWStyle.number(42) : KWStyle.head(28, relativeTo: .title))
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                if !stacked { Spacer(minLength: 0) }
                Text(T("start.priced", summary.pricedCount, summary.pieceCount))
                    .font(KWStyle.body(15, relativeTo: .subheadline))
                    .foregroundStyle(KWStyle.mute)
                    .multilineTextAlignment(stacked ? .leading : .trailing)
            }
            if summary.foreignCount > 0 {
                Text(TN("value.foreign", summary.foreignCount))
                    .font(KWStyle.body(14, relativeTo: .subheadline))
                    .foregroundStyle(KWStyle.mute)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    // MARK: Die besten Karten

    /// Die fünf wertvollsten Karten, ohne Preise die fünf neuesten.
    private var showCards: [CollectedCard] {
        let top = Valuation.topCards(cards, limit: 5)
        return top.isEmpty ? Array(cards.prefix(5)) : top
    }

    private var showcase: some View {
        let shown = showCards
        let front = shown.first { $0.id == frontID } ?? shown[0]
        let width: CGFloat = typeSize.isAccessibilitySize ? 150 : 226
        let page = width + 28
        return VStack(spacing: 10) {
            GeometryReader { proxy in
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: 0) {
                        ForEach(shown) { card in
                            NavigationLink { CardDetailView(card: card) } label: { HeroCard(card: card, width: width, isFront: card.id == front.id) }
                                .buttonStyle(.plain)
                                .frame(width: page)
                                .scrollTransition(.interactive, axis: .horizontal) { content, phase in
                                    content.scaleEffect(1 - abs(phase.value) * 0.2)
                                }
                        }
                    }
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.viewAligned)
                .scrollPosition(id: $frontID)
                .safeAreaPadding(.horizontal, max((proxy.size.width - page) / 2, 0))
            }
            .frame(height: width / cardAspect + 28)
            VStack(spacing: 3) {
                Text(front.name).font(KWStyle.head(21, relativeTo: .title3))
                Text(caption(front)).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 20)
            .accessibilityElement(children: .combine)
        }
    }

    /// Preis und Zustand der vorderen Karte.
    private func caption(_ card: CollectedCard) -> String {
        let basis = card.priceBasis
        let price = basis.isProven ? Valuation.priceText(basis, currency: card.currencyCode)
            : T(basis == .open ? "price.open.title" : "price.unknown.title")
        return [price, card.analysis?.condition.title ?? ""].filter { !$0.isEmpty }.joined(separator: " · ")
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
        VStack(spacing: 0) {
            KWHairline()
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
            .padding(.vertical, 14)
            KWHairline()
        }
        .foregroundStyle(KWStyle.fg)
        .frame(maxWidth: .infinity, alignment: .leading)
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
            MeasureFrame {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(KWStyle.soft)
                    .frame(width: typeSize.isAccessibilitySize ? 110 : 178, height: (typeSize.isAccessibilitySize ? 110 : 178) / cardAspect)
            }
            .frame(maxWidth: .infinity)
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

/// Große Karte auf dem Start; nur die vordere steckt im Messrahmen.
private struct HeroCard: View {
    let card: CollectedCard
    let width: CGFloat
    let isFront: Bool
    @State private var image: UIImage?

    var body: some View {
        MeasureFrame(corners: card.analysis?.condition.corners, guides: card.centering, isQuiet: !isFront) {
            CardFace(image: image ?? card.photo.flatMap { UIImage(data: $0) }, name: card.name, width: width)
        }
        .contentShape(Rectangle())
        .task(id: card.id) { image = card.largePhoto.flatMap { UIImage(data: $0) } }
    }
}
