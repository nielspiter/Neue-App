import SwiftUI
import SwiftData
import PhotoCore

/// Start: was die Sammlung wert ist, darunter die eigenen Stücke als Bilder, so groß wie ihr Betrag. Beim Rollen genau ein nächster
/// Schritt und, wenn nicht alle Stücke oben stehen, die zuletzt bestimmten.
struct StartView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Query(sort: \CollectedCard.createdAt, order: .reverse) private var cards: [CollectedCard]
    @Query(sort: \CollectedCoin.createdAt, order: .reverse) private var coins: [CollectedCoin]
    @State private var refreshing = false
    @State private var showLookup = false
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
            .kwFade()
            .kwScreen()
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showLookup) { PriceLookupView() }
        }
    }

    @ViewBuilder
    private var filled: some View {
        let summary = Valuation.summary(of: Valuation.pieces(cards, coins))
        let pieces = ValuePiece.all(cards: cards, coins: coins, currency: summary.currency)
        VStack(alignment: .leading, spacing: 0) {
            total(summary, hint: hint(pieces)).padding(.top, 3)
            if !pieces.isEmpty {
                ValueWall(pieces: pieces, currency: summary.currency) { id in detail(id) }.padding(.top, 16)
            }
            nextStep.padding(.top, 30)
            if showsRecent(pieces) { KWSectionTitle(T("start.recent")).padding(.top, 26) }
        }
        .padding(.horizontal, KWStyle.side)
        if showsRecent(pieces) { recent.padding(.top, 10) }
        freeLine.padding(.horizontal, KWStyle.side).padding(.top, 24)
    }

    /// Stehen alle Stücke schon oben, braucht es die Reihe „Zuletzt bestimmt“ nicht.
    private func showsRecent(_ pieces: [ValuePiece]) -> Bool {
        pieces.count < cards.count + coins.count || ValueWall<EmptyView>.shown(pieces.count) < pieces.count
    }

    @ViewBuilder
    private func detail(_ id: UUID) -> some View {
        if let card = cards.first(where: { $0.id == id }) {
            CardDetailView(card: card)
        } else if let coin = coins.first(where: { $0.id == id }) {
            CoinDetailView(coin: coin)
        }
    }

    // MARK: Summe

    /// Was die Bildgröße bedeutet. In großer Schrift stehen die Stücke untereinander; dort braucht es den Satz nicht.
    private func hint(_ pieces: [ValuePiece]) -> String? {
        guard pieces.count > 1, !typeSize.isAccessibilitySize else { return nil }
        return T("value.where.sub") + "."
    }

    private func total(_ summary: Valuation.Summary, hint: String?) -> some View {
        let unpriced = summary.pieceCount - summary.pricedCount - summary.foreignCount
        return VStack(alignment: .leading, spacing: 0) {
            // In sehr großer Schrift bleiben Überschrift und Nebentext klein genug, dass der Betrag die Hauptsache ist.
            Text(T("start.total"))
                .font(.system(size: min(KWStyle.scaled(17, .headline), 34), weight: .semibold))
            if summary.pricedCount > 0 {
                BigNumber(text: valueText(shownAmount(summary.value), currency: summary.currency), size: 64)
            } else {
                Text(T("start.noPrice")).font(KWStyle.head(30)).padding(.vertical, 4)
            }
            if unpriced > 0 {
                NavigationLink { PieceListPage(kind: .unpriced) } label: {
                    (Text(TN("start.unpriced", summary.pieceCount, summary.pieceCount, unpriced)) + Text(verbatim: "\u{00A0}")
                        + Text(Image(systemName: "chevron.right")).fontWeight(.semibold))
                        .font(quietFont)
                        .multilineTextAlignment(.leading)
                        .padding(.vertical, 12)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                // Tippfläche 44, ohne die Zeilen auseinanderzuziehen.
                .padding(.vertical, -12)
                if let hint { quiet(hint) }
            } else {
                quiet(TN("count.pieces", summary.pieceCount) + (hint.map { ". " + $0 } ?? ""))
            }
            if summary.foreignCount > 0 { quiet(TN("value.foreign", summary.foreignCount)) }
            let notes = Valuation.sumNotes(summary)
            if !notes.isEmpty { quiet(notes.joined(separator: " ")) }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func quiet(_ text: String) -> some View {
        Text(text).font(quietFont).foregroundStyle(KWStyle.mute)
    }

    private var quietFont: Font { .system(size: min(KWStyle.scaled(15, .subheadline), 28)) }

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
    /// Textbreite im nächsten Schritt in großer Schrift: ohne Innenrand und Pfeil.
    private var stepText: CGFloat { KWStyle.narrowest - 54 }

    @ViewBuilder
    private var refreshStep: some View {
        let stale = Valuation.stalePrices(cards)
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
                    Text(title).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline, fitting: title, width: stepText))
                    Text(detail).font(KWStyle.body(15, relativeTo: .subheadline, fitting: detail, width: stepText)).foregroundStyle(KWStyle.mute)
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
            Text(T("start.empty")).font(KWStyle.body(17, fitting: T("start.empty"))).foregroundStyle(KWStyle.mute)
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
            let text = left > 0 ? TN("start.free", left) : T("start.free.none")
            Text(text)
                .font(KWStyle.body(13, relativeTo: .footnote, fitting: text))
                .foregroundStyle(KWStyle.mute)
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
        }
    }
}
