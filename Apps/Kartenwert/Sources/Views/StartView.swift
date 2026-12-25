import SwiftUI
import SwiftData
import PhotoCore

/// Start: was die Sammlung wert ist, darunter die eigenen Karten groß zum Blättern (die wertvollste in der Mitte), genau ein
/// nächster Schritt und die zuletzt bestimmten Stücke als Bilder.
struct StartView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \CollectedCard.createdAt, order: .reverse) private var cards: [CollectedCard]
    @Query(sort: \CollectedCoin.createdAt, order: .reverse) private var coins: [CollectedCoin]
    @State private var refreshing = false
    @State private var showLookup = false
    @State private var frontID: UUID?
    @State private var flip: Double = 0

    let onScan: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if cards.isEmpty && coins.isEmpty {
                        empty
                    } else {
                        filled
                    }
                }
                .foregroundStyle(KWStyle.fg)
                .padding(.bottom, 24)
            }
            .kwScreen()
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showLookup) { PriceLookupView() }
        }
    }

    @ViewBuilder
    private var filled: some View {
        total.padding(.horizontal, KWStyle.side).padding(.top, 11)
        if !topCards.isEmpty {
            if typeSize.isAccessibilitySize {
                largeFront(topCards[0]).padding(.horizontal, KWStyle.side).padding(.top, 20)
            } else {
                showcase.padding(.top, 26)
            }
        }
        VStack(alignment: .leading, spacing: 0) {
            nextStep.padding(.top, 22)
            KWSectionTitle(T("start.recent")).padding(.top, 26)
        }
        .padding(.horizontal, KWStyle.side)
        recent.padding(.top, 10)
        freeLine.padding(.horizontal, KWStyle.side).padding(.top, 24)
    }

    // MARK: Summe

    private var total: some View {
        let summary = Valuation.summary(of: Valuation.pieces(cards, coins))
        return VStack(alignment: .leading, spacing: 0) {
            Text(T("start.total")).font(KWStyle.body(15, weight: .semibold, relativeTo: .subheadline))
            if summary.pricedCount > 0 {
                BigNumber(text: valueText(shownAmount(summary.value), currency: summary.currency))
            } else {
                Text(T("start.noPrice")).font(KWStyle.head(30)).padding(.vertical, 4)
            }
            Text(TN("start.priced", summary.pieceCount, summary.pricedCount, summary.pieceCount))
                .font(KWStyle.body(15, relativeTo: .subheadline))
                .foregroundStyle(KWStyle.mute)
            if summary.foreignCount > 0 {
                Text(TN("value.foreign", summary.foreignCount))
                    .font(KWStyle.body(15, relativeTo: .subheadline))
                    .foregroundStyle(KWStyle.mute)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    // MARK: Die besten Karten

    /// Die fünf wertvollsten Karten, ohne Preise die fünf neuesten.
    private var topCards: [CollectedCard] {
        let top = Valuation.topCards(cards, limit: 5)
        return top.isEmpty ? Array(cards.prefix(5)) : top
    }

    private var showcase: some View {
        let best = topCards
        let shown = Valuation.fromMiddle(best)
        let front = shown.first { $0.id == frontID } ?? best[0]
        let width: CGFloat = 200
        return VStack(spacing: 0) {
            GeometryReader { proxy in
                // Nachbarn ragen 34 Punkte ins Bild.
                let page = proxy.size.width / 2 - 34 + width * 0.43
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 0) {
                        ForEach(shown) { card in
                            NavigationLink { CardDetailView(card: card) } label: {
                                HeroCard(card: card, width: width, isFront: card.id == front.id)
                            }
                            .buttonStyle(.plain)
                            .frame(width: page)
                            .visualEffect { content, geometry in
                                content.scaleEffect(Self.scale(geometry, page: page))
                            }
                        }
                    }
                    .scrollTargetLayout()
                }
                .scrollClipDisabled()
                .scrollTargetBehavior(.viewAligned)
                .scrollPosition(id: $frontID, anchor: .center)
                .safeAreaPadding(.horizontal, max((proxy.size.width - page) / 2, 0))
                .onAppear { if frontID == nil { frontID = best[0].id } }
            }
            .frame(height: width / cardAspect)
            .accessibilityElement(children: .contain)
            VStack(spacing: 2) {
                Text(front.name).font(KWStyle.head(22, relativeTo: .title2))
                Text(caption(front)).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, KWStyle.side)
            .padding(.top, 20)
            .accessibilityElement(children: .combine)
        }
    }

    /// 1 in der Mitte, 0,86 eine Seite daneben.
    nonisolated private static func scale(_ geometry: GeometryProxy, page: CGFloat) -> CGFloat {
        guard page > 0, let visible = geometry.bounds(of: .scrollView(axis: .horizontal)) else { return 1 }
        let away = abs(visible.midX - geometry.size.width / 2) / page
        return 1 - min(away, 1) * 0.14
    }

    /// Größte Schrift: nur die wertvollste Karte, klein neben ihrem Namen.
    private func largeFront(_ card: CollectedCard) -> some View {
        NavigationLink { CardDetailView(card: card) } label: {
            HStack(alignment: .top, spacing: 18) {
                CardThumb(data: card.photo, name: card.name, width: 132).kwShade(0.6)
                VStack(alignment: .leading, spacing: 4) {
                    Text(card.name).font(KWStyle.body(17, weight: .semibold)).minimumScaleFactor(0.6)
                    Text(PriceWords.short(card.priceBasis, currency: card.currencyCode))
                        .font(KWStyle.body(15, relativeTo: .subheadline)).lineLimit(1).minimumScaleFactor(0.6)
                    if let condition = card.analysis?.condition {
                        Text(condition.word).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute).minimumScaleFactor(0.6)
                    }
                }
                Spacer(minLength: 0)
            }
            .multilineTextAlignment(.leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    /// Preis und Zustand der vorderen Karte.
    private func caption(_ card: CollectedCard) -> String {
        [PriceWords.short(card.priceBasis, currency: card.currencyCode), card.analysis?.condition.word ?? ""]
            .filter { !$0.isEmpty }.joined(separator: " · ")
    }

    // MARK: Nächster Schritt

    /// Höchstens ein Vorschlag: bestätigen, Preis nachtragen, schützen oder Marktpreise auffrischen.
    @ViewBuilder
    private var nextStep: some View {
        if let card = cards.first(where: { !$0.identityConfirmed }) {
            NavigationLink { CardDetailView(card: card) } label: {
                step(T("next.confirm.title", card.name), T("next.confirm.body")) { CardThumb(data: card.photo, name: card.name, width: stepWidth) }
            }
            .buttonStyle(.plain)
        } else if let coin = coins.first(where: { !$0.identityConfirmed }) {
            NavigationLink { CoinDetailView(coin: coin) } label: {
                step(T("next.confirm.title", coin.name), T("next.confirm.body")) { CoinPicture(data: coin.photo, size: stepWidth + 6) }
            }
            .buttonStyle(.plain)
        } else if let card = cards.first(where: { !$0.priceBasis.isProven && Valuation.deservesLook($0.analysis) }) {
            NavigationLink { CardDetailView(card: card) } label: {
                step(T("next.price.title", card.name), T("next.price.body")) { CardThumb(data: card.photo, name: card.name, width: stepWidth) }
            }
            .buttonStyle(.plain)
        } else if let card = Valuation.unprotectedValuable(cards) {
            NavigationLink { CardDetailView(card: card) } label: {
                step(T("next.protect.title", card.name), T("next.protect.body")) { CardThumb(data: card.photo, name: card.name, width: stepWidth) }
            }
            .buttonStyle(.plain)
        } else {
            refreshStep
        }
    }

    /// Vorschaubild im nächsten Schritt; wächst mit der Schrift.
    private var stepWidth: CGFloat { typeSize.isAccessibilitySize ? 80 : 38 }

    @ViewBuilder
    private var refreshStep: some View {
        let stale = Valuation.needsPriceCheck(cards)
        if !stale.isEmpty {
            Button {
                Task {
                    refreshing = true
                    _ = await PriceRefresher.refreshAll(stale, context: context)
                    refreshing = false
                }
            } label: {
                step(TN("next.refresh.title", stale.count), T("next.refresh.body")) {
                    if refreshing {
                        ProgressView().frame(width: 38, height: 44)
                    } else {
                        Image(systemName: "arrow.clockwise").font(.system(size: 19, weight: .medium)).frame(width: 38, height: 44)
                    }
                }
            }
            .buttonStyle(.plain)
            .disabled(refreshing)
        }
    }

    private func step<Picture: View>(_ title: String, _ detail: String, @ViewBuilder picture: () -> Picture) -> some View {
        let isLarge = typeSize.isAccessibilitySize
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(spacing: 14))
        return HStack(spacing: 8) {
            layout {
                picture().accessibilityHidden(true)
                VStack(alignment: .leading, spacing: isLarge ? 8 : 1) {
                    Text(title).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline))
                    Text(detail).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.system(size: 14, weight: .semibold)).foregroundStyle(KWStyle.mute).accessibilityHidden(true)
        }
        .foregroundStyle(KWStyle.fg)
        .padding(.leading, 14)
        .padding(.trailing, 16)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .kwSurface()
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
        let all: [Recent] = cards.prefix(12).map { Recent(id: $0.id, date: $0.createdAt, card: $0) }
            + coins.prefix(12).map { Recent(id: $0.id, date: $0.createdAt, coin: $0) }
        return Array(all.sorted { $0.date > $1.date }.prefix(12))
    }

    private var recent: some View {
        let width: CGFloat = typeSize.isAccessibilitySize ? 80 : 51
        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 9) {
                ForEach(recentItems) { item in
                    if let card = item.card {
                        NavigationLink { CardDetailView(card: card) } label: { CardThumb(data: card.photo, name: card.name, width: width) }
                            .buttonStyle(.plain)
                            .accessibilityLabel(card.name + ", " + PriceWords.short(card.priceBasis, currency: card.currencyCode))
                    } else if let coin = item.coin {
                        NavigationLink { CoinDetailView(coin: coin) } label: { CoinPicture(data: coin.photo, size: width) }
                            .buttonStyle(.plain)
                            .accessibilityLabel(coin.name + ", " + PriceWords.short(coin.priceBasis, currency: coin.currencyCode))
                    }
                }
            }
            .padding(.horizontal, KWStyle.side)
        }
    }

    // MARK: Leer und Gratis-Zähler

    private var empty: some View {
        let isLarge = typeSize.isAccessibilitySize
        return VStack(spacing: 0) {
            Button(action: turnOver) {
                ZStack {
                    CardBack(width: isLarge ? 120 : 196).opacity(0.28).rotationEffect(.degrees(-9)).offset(x: -4, y: -4)
                    CardBack(width: isLarge ? 120 : 196)
                        .kwShade()
                        .rotation3DEffect(.degrees(flip), axis: (x: 0, y: 1, z: 0), perspective: 0.5)
                        .rotationEffect(.degrees(4))
                        .offset(x: 4, y: 2)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHidden(true)
            .padding(.top, isLarge ? 24 : 36)
            Text(T("start.empty.title"))
                .font(KWStyle.head(30)).tracking(-0.6)
                .minimumScaleFactor(0.7)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, 44)
                .padding(.horizontal, isLarge ? 0 : 40)
            Text(T("start.empty")).font(KWStyle.body(17)).foregroundStyle(KWStyle.mute)
                .padding(.top, 10)
                .padding(.horizontal, isLarge ? 0 : 12)
            Button(T("start.scan"), action: onScan).buttonStyle(.kwFilled).padding(.top, 24)
            freeLine.padding(.top, 10)
            Button(T("lookup.button")) { showLookup = true }.buttonStyle(.kwCenteredLink).padding(.top, 6)
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, KWStyle.side)
    }

    /// Die verdeckte Karte dreht sich um, dahinter öffnet sich die Kamera.
    private func turnOver() {
        Haptics.tap()
        guard !reduceMotion else {
            onScan()
            return
        }
        withAnimation(.easeIn(duration: 0.22)) { flip = 88 }
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 230_000_000)
            onScan()
            try? await Task.sleep(nanoseconds: 700_000_000)
            flip = 0
        }
    }

    @ViewBuilder
    private var freeLine: some View {
        if !core.purchases.hasAccess {
            let left = core.gate.freeScansLeft
            Text(left > 0 ? TN("start.free", left) : T("start.free.none"))
                .font(KWStyle.body(13, relativeTo: .footnote))
                .foregroundStyle(KWStyle.mute)
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
        }
    }
}

/// Große Karte auf dem Start; nur die vordere hat einen Schatten.
private struct HeroCard: View {
    let card: CollectedCard
    let width: CGFloat
    let isFront: Bool
    @State private var image: UIImage?

    var body: some View {
        CardFace(image: image ?? card.photo.flatMap { UIImage(data: $0) }, name: card.name, width: width)
            .background {
                RoundedRectangle(cornerRadius: width * 0.05, style: .continuous).fill(KWStyle.bg)
                    .kwShade()
                    .opacity(isFront ? 1 : 0)
            }
            .contentShape(Rectangle())
            .task(id: card.id) { image = card.largePhoto.flatMap { UIImage(data: $0) } }
    }
}
