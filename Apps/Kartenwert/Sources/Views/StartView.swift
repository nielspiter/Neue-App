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
    @State private var isOffline = false
    @State private var showSum = false
    @State private var showLookup = false
    @State private var flip: Double = 0
    @State private var steps = CardSteps()
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    let onScan: () -> Void

    var body: some View {
        NavigationStack(path: $steps.path) {
            GeometryReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        if cards.isEmpty && coins.isEmpty {
                            empty
                        } else {
                            filled(height: proxy.size.height, width: proxy.size.width)
                        }
                    }
                    .foregroundStyle(KWStyle.fg)
                    .padding(.bottom, 24)
                }
                .kwFade()
            }
            .background { if showsTable { TableTop() } }
            .kwScreen()
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showLookup) { PriceLookupView() }
            .cardSteps()
        }
        .environment(steps)
    }

    /// Summe und Bilder füllen das erste Bild, darunter folgt der nächste Schritt (`StartLayout`: nie steht eine halbe Zeile über der Leiste).
    private func filled(height: CGFloat, width: CGFloat) -> some View {
        let summary = Valuation.summary(of: Valuation.pieces(cards, coins))
        let pieces = ValuePiece.all(cards: cards, coins: coins, currency: summary.currency)
        let isTable = showsTable
        return StartLayout(height: height, keepsStep: !isTable) {
            Group {
                if isTable {
                    ViewThatFits(in: .vertical) {
                        ForEach(CardTable.sizes, id: \.self) { table(summary, pieces, largest: $0, width: width, isTall: height > 640) }
                    }
                } else if typeSize.isAccessibilitySize {
                    top(summary, pieces, largest: ValueSize.highest, width: width)
                } else {
                    ViewThatFits(in: .vertical) {
                        ForEach(ValueSize.sizes, id: \.self) { top(summary, pieces, largest: $0, width: width) }
                    }
                }
            }
            .padding(.horizontal, isTable ? 0 : KWStyle.side)
            VStack(spacing: 0) { nextStep }.padding(.horizontal, KWStyle.side)
            VStack(alignment: .leading, spacing: 10) {
                if showsRecent(pieces) {
                    KWSectionTitle(T("start.recent")).padding(.horizontal, KWStyle.side)
                    recent
                }
            }
            VStack(spacing: 0) { freeLine }.padding(.horizontal, KWStyle.side)
        }
        .sheet(isPresented: $showSum) { SumSheet(summary: summary, showsSizes: pieces.count > 1 && !typeSize.isAccessibilitySize) }
    }

    /// Neue Gestaltung: die Stücke groß auf dem Tisch. Ohne Preise und in sehr großer Schrift bleibt die bisherige Seite.
    private var showsTable: Bool {
        guard LookVariant.shown(lookRaw) == .bold, !typeSize.isAccessibilitySize else { return false }
        return Valuation.summary(of: Valuation.pieces(cards, coins)).pricedCount > 0
    }

    private func table(_ summary: Valuation.Summary, _ pieces: [ValuePiece], largest: CGFloat, width: CGFloat, isTall: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            total(summary, size: isTall ? 84 : 64).padding(.top, 3).padding(.horizontal, KWStyle.side)
            CardTableView(pieces: pieces, currency: summary.currency, width: width, wanted: largest) { id in detail(id) }.padding(.top, 14)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
    }

    private func top(_ summary: Valuation.Summary, _ pieces: [ValuePiece], largest: CGFloat, width: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            total(summary).padding(.top, 3)
            if !pieces.isEmpty {
                ValueWall(pieces: pieces, currency: summary.currency, width: max(width - 2 * KWStyle.side, 200), wanted: largest) { id in detail(id) }
                    .padding(.top, 16)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Stehen alle Stücke schon oben, braucht es die Reihe „Zuletzt bestimmt“ nicht.
    private func showsRecent(_ pieces: [ValuePiece]) -> Bool {
        pieces.count < cards.count + coins.count || ValueWall.shown(pieces.count) < pieces.count
    }

    private func detail(_ id: UUID) -> CardStep? {
        if let card = cards.first(where: { $0.id == id }) { return .card(card) }
        return coins.first { $0.id == id }.map { CardStep.coin($0) }
    }

    // MARK: Summe

    private func total(_ summary: Valuation.Summary, size: CGFloat = 64) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            // In sehr großer Schrift bleiben Überschrift und Nebentext klein genug, dass der Betrag die Hauptsache ist.
            Text(T("start.total"))
                .font(.system(size: min(KWStyle.scaled(17, .headline), 34), weight: .semibold))
                .accessibilityAddTraits(.isHeader)
            if summary.pricedCount > 0 {
                BigNumber(text: valueText(shownAmount(summary.value), currency: summary.currency), size: size)
            } else {
                Text(T("start.noPrice")).font(KWStyle.head(30)).padding(.vertical, 4)
            }
            Button { showSum = true } label: {
                (Text(SumSheet.line(summary)) + Text(verbatim: "\u{00A0}") + Text(Image(systemName: "chevron.right")).fontWeight(.semibold))
                    .font(quietFont)
                    .foregroundStyle(KWStyle.mute)
                    .multilineTextAlignment(.leading)
                    .padding(.vertical, 12)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(SumSheet.line(summary))
            .accessibilityHint(T("price.how"))
            // Tippfläche 44, ohne die Zeilen auseinanderzuziehen.
            .padding(.vertical, -12)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var quietFont: Font { .system(size: min(KWStyle.scaled(15, .subheadline), 28)) }

    // MARK: Nächster Schritt

    /// Höchstens ein Vorschlag: bestätigen, Preis nachtragen, schützen oder Marktpreise auffrischen.
    @ViewBuilder
    private var nextStep: some View {
        if let card = cards.first(where: { !$0.identityConfirmed }) {
            NavigationLink(value: CardStep.card(card)) {
                step(T("next.confirm.title", card.name), T("next.confirm.body")) { CardThumb(data: card.photo, name: card.name, width: stepWidth) }
            }
            .buttonStyle(.plain)
        } else if let coin = coins.first(where: { !$0.identityConfirmed }) {
            NavigationLink(value: CardStep.coin(coin)) {
                step(T("next.confirm.title", coin.name), T("next.confirm.body")) { CoinPicture(data: coin.photo, size: stepWidth + 6) }
            }
            .buttonStyle(.plain)
        } else if let card = cards.first(where: { !$0.priceBasis.isProven && Valuation.deservesLook($0.analysis) }) {
            NavigationLink(value: CardStep.card(card)) {
                step(T("next.price.title", card.name), T("next.price.body")) { CardThumb(data: card.photo, name: card.name, width: stepWidth) }
            }
            .buttonStyle(.plain)
        } else if let card = Valuation.unprotectedValuable(cards) {
            NavigationLink(value: CardStep.card(card)) {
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
                    isOffline = await PriceRefresher.refreshAll(stale, context: context).isOffline
                    refreshing = false
                    if isOffline { UIAccessibility.post(notification: .announcement, argument: T("price.offline")) }
                }
            } label: {
                step(TN("next.refresh.title", stale.count), T(isOffline ? "price.offline" : "next.refresh.body")) {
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
                        NavigationLink(value: CardStep.card(card)) { CardThumb(data: card.photo, name: card.name, width: width) }
                            .buttonStyle(.plain)
                            .accessibilityLabel(card.name + ", " + PriceWords.short(card.priceBasis, currency: card.currencyCode))
                    } else if let coin = item.coin {
                        NavigationLink(value: CardStep.coin(coin)) { CoinPicture(data: coin.photo, size: width) }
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

/// Erstes Bild des Starts: Summe und Bilder werden so klein, dass auch der nächste Schritt ganz zu sehen ist. Was nicht mehr ganz passt,
/// beginnt erst unter dem sichtbaren Teil; so steht nie eine halbe Zeile über der Leiste.
struct StartLayout: Layout {
    /// Sichtbare Höhe über der Leiste; 0 = unbekannt.
    let height: CGFloat
    /// `false`: Die Bilder nehmen sich die ganze Höhe, der nächste Schritt folgt dann beim Rollen.
    var keepsStep = true
    static let gap: CGFloat = 28
    /// So hoch ist der weiche Auslauf am unteren Rand (`kwFade`); darin steht nichts.
    static let fade: CGFloat = 24

    /// Oberkanten der Blöcke unter den Bildern und die Gesamthöhe. Leere Blöcke zählen nicht.
    static func places(main: CGFloat, others: [CGFloat], height: CGFloat) -> (tops: [CGFloat], total: CGFloat) {
        var end = main
        var tops: [CGFloat] = []
        for other in others {
            guard other > 0 else {
                tops.append(end)
                continue
            }
            var top = end + gap
            if (top < height) && (top + other > height - fade) { top = height }
            tops.append(top)
            end = top + other
        }
        return (tops, end)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.replacingUnspecifiedDimensions(by: CGSize(width: 393, height: height)).width
        let parts = measure(width: width, subviews: subviews)
        return CGSize(width: width, height: Self.places(main: parts.main, others: parts.others, height: height).total)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let parts = measure(width: bounds.width, subviews: subviews)
        let tops = Self.places(main: parts.main, others: parts.others, height: height).tops
        subviews.first?.place(at: bounds.origin, anchor: .topLeading, proposal: ProposedViewSize(width: bounds.width, height: parts.room))
        for (index, top) in tops.enumerated() {
            subviews[index + 1].place(at: CGPoint(x: bounds.minX, y: bounds.minY + top), anchor: .topLeading,
                                      proposal: ProposedViewSize(width: bounds.width, height: parts.others[index]))
        }
    }

    /// `room`: Höhe, für die sich die Bilder ihre Größe suchen.
    private func measure(width: CGFloat, subviews: Subviews) -> (main: CGFloat, others: [CGFloat], room: CGFloat) {
        let others = subviews.dropFirst().map { $0.sizeThatFits(ProposedViewSize(width: width, height: nil)).height }
        func main(_ room: CGFloat) -> CGFloat { subviews.first?.sizeThatFits(ProposedViewSize(width: width, height: room)).height ?? 0 }
        let full = max(height - Self.fade, 0)
        if keepsStep, let step = others.first, step > 0 {
            let room = max(full - Self.gap - step, 0), size = main(room)
            if size <= room { return (size, others, room) }
        }
        return (main(full), others, full)
    }
}

/// Was zur Summe zu wissen ist: Stücke ohne Preis, was der Marktpreis nicht berücksichtigt, alte Preise, offene Echtheit.
struct SumSheet: View {
    @Environment(\.dismiss) private var dismiss
    let summary: Valuation.Summary
    let showsSizes: Bool
    @State private var steps = CardSteps()

    /// Die eine Zeile unter der Summe. Fehlen Preise, ist das die wichtigste Angabe; sonst, was die Zahl heißt.
    static func line(_ summary: Valuation.Summary) -> String {
        let unpriced = Self.unpriced(summary)
        if unpriced > 0 { return TN("start.unpriced", summary.pieceCount, summary.pieceCount, unpriced) }
        return TN(summary.marketCount > 0 ? "start.line" : "count.pieces", summary.pieceCount)
    }

    static func unpriced(_ summary: Valuation.Summary) -> Int { summary.pieceCount - summary.pricedCount - summary.foreignCount }

    static func notes(_ summary: Valuation.Summary, showsSizes: Bool) -> [String] {
        var notes = Valuation.sumNotes(summary)
        if summary.foreignCount > 0 { notes.append(TN("value.foreign", summary.foreignCount)) }
        if showsSizes { notes.append(T("value.where.sub") + ".") }
        return notes
    }

    var body: some View {
        NavigationStack(path: $steps.path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    ForEach(Self.notes(summary, showsSizes: showsSizes), id: \.self) { Text($0).font(KWStyle.body(17)) }
                    if Self.unpriced(summary) > 0 {
                        KWHairline()
                        NavigationLink(value: CardStep.pieces(.unpriced)) {
                            KWListLabel(title: T("start.withoutPrice"), value: TN("count.pieces", Self.unpriced(summary)))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .foregroundStyle(KWStyle.fg)
                .padding(KWStyle.side)
            }
            .kwScreen()
            .navigationTitle(TN("count.pieces", summary.pieceCount))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { KWBarButton(symbol: "xmark", label: T("common.close")) { dismiss() } } }
            .cardSteps()
        }
        .environment(steps)
        .tint(KWStyle.fg)
        .kwRemovedBar()
        .presentationDetents([.medium, .large])
    }
}
