import SwiftUI
import SwiftData
import PhotoCore

/// Wert: oben die Summe und was seit dem Anfang der Linie dazukam, darunter die Linie, groß die Karten, die das ausmachen, und der
/// Unterschied zum Kaufpreis; das füllt genau das erste Bild. Beim Rollen folgen Verkaufen und Abzeichen. Gerechnet wird nur mit belegten Preisen.
/// Neue Gestaltung (`LookVariant.bold`): statt der Linie die Treppe aus `ValueStairs`, die Linie steht hinter „Preisverlauf“.
struct ValueView: View {
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \CollectedCard.createdAt) private var cards: [CollectedCard]
    @Query(sort: \CollectedCoin.createdAt) private var coins: [CollectedCoin]
    @State private var steps = CardSteps()
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    let onScan: () -> Void

    var body: some View {
        NavigationStack(path: $steps.path) {
            GeometryReader { proxy in
                ScrollViewReader { reader in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 0) {
                            if cards.isEmpty && coins.isEmpty {
                                empty
                            } else if LookVariant.shown(lookRaw) == .bold {
                                stairs(proxy.size)
                            } else {
                                filled
                            }
                        }
                        .foregroundStyle(KWStyle.fg)
                        // 3 oben, 8 unten: „Mehr“ steht so über dem weichen Auslauf der Seite.
                        .environment(\.kwPage, KWPageSpace(height: max(proxy.size.height - 11, 0), reader: reader))
                        .padding(.horizontal, KWStyle.side)
                        .padding(.top, 3)
                        .padding(.bottom, 24)
                    }
                    .kwFade()
                }
            }
            .kwScreen()
            .toolbar(.hidden, for: .navigationBar)
            .cardSteps()
        }
        .environment(steps)
    }

    @ViewBuilder
    private var filled: some View {
        let summary = Valuation.summary(of: Valuation.pieces(cards, coins))
        // Nur Karten, die auch in der Summe mit ihrem Marktpreis stehen: Ein eigener Preis geht vor und bewegt sich nicht mit.
        let steady = Valuation.steadyCards(cards.filter { CardDetailView.isMarket($0.priceBasis) })
        let points = Valuation.history(steady)
        if points.count >= 2 {
            ValueFirstScreen(sizes: Self.cardWidths) { cardWidth in
                VStack(alignment: .leading, spacing: 0) {
                    ValueHistoryChart(summary: summary, steady: steady, points: points, cardWidth: cardWidth)
                    bought(summary).fixedSize(horizontal: false, vertical: true).padding(.top, 12)
                }
            }
        } else {
            ValueHeadline(summary: summary)
            if cards.contains(where: { $0.liveQuote != nil }) {
                let text = T("history.notYet")
                Text(text).font(KWStyle.body(15, relativeTo: .subheadline, fitting: text)).foregroundStyle(KWStyle.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 12)
            }
            bought(summary).padding(.top, 16)
        }
        VStack(alignment: .leading, spacing: 0) {
            saleList
            milestones
        }
        .id("more")
        ValueSources(summary: summary).padding(.top, 20)
    }

    private static var cardWidths: [CGFloat] { [140, 134, 128, 124, 120, 116, 112, 106, 100, 92, 84, 76, 68, 60] }

    // MARK: Neue Gestaltung

    private static var stairHeights: [CGFloat] { Array(stride(from: CGFloat(430), through: 200, by: -10)) }

    @ViewBuilder
    private func stairs(_ page: CGSize) -> some View {
        let summary = Valuation.summary(of: Valuation.pieces(cards, coins))
        let steady = Valuation.shownSteady(cards)
        let points = ValueStairs.points(steady), plan = ValueStairs.plan(steady)
        let width = max(page.width - 2 * KWStyle.side, 200)
        // Auf kleinen iPhones gehört der Platz der Treppe; der Kaufpreis folgt beim Rollen.
        let isTall = page.height > 640
        ValueFirstScreen(sizes: Self.stairHeights) { height in
            VStack(alignment: .leading, spacing: 0) {
                stairPicture(summary, plan, points, width: width, height: height, isTall: isTall)
                if points.count >= 2 { historyRow(summary, plan, points, steady) }
                if isTall { paidRow(summary) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
        }
        VStack(alignment: .leading, spacing: 0) {
            if !isTall { paidRow(summary) }
            saleList
            milestones
        }
        .id("more")
        ValueSources(summary: summary).padding(.top, 20)
    }

    @ViewBuilder
    private func stairPicture(_ summary: Valuation.Summary, _ plan: ValueStairs.Plan, _ points: [Valuation.MonthValue],
                              width: CGFloat, height: CGFloat, isTall: Bool) -> some View {
        let since = ValueHistoryChart.monthLabel(points.first?.date ?? .now)
        let hasMoved = points.count >= 2 && !plan.steps.isEmpty
        StairHeadline(summary: summary, change: hasMoved ? (total: plan.total, since: since) : nil, size: isTall ? 84 : 68)
            .padding(.bottom, 16)
        if hasMoved {
            StairView(plan: plan, width: width, height: height)
        } else {
            // Nur ein Marktpreis kann eine Stufe ergeben; ein eigener Preis bewegt sich nicht mit.
            let isWaiting = points.count < 2 && cards.contains { $0.liveQuote != nil }
            FlatStairView(items: flatItems(summary), isWaiting: isWaiting, width: width, height: min(height, 290))
            if isWaiting || points.count >= 2 {
                let text = points.count >= 2 ? T("stair.still", since) : T("stair.notYet")
                Text(text).font(KWStyle.body(17, fitting: text)).fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 14)
            }
        }
    }

    /// Die drei wertvollsten Stücke; ohne jeden Preis die neuesten.
    private func flatItems(_ summary: Valuation.Summary) -> [FlatStairView.Item] {
        var pieces = ValuePiece.all(cards: cards, coins: coins, currency: summary.currency)
        let isPriced = !pieces.isEmpty
        if !isPriced {
            pieces = cards.reversed().map {
                ValuePiece(id: $0.id, name: $0.name, photo: $0.photo, isCoin: false, count: $0.pieces, unit: 0, isOwnPrice: false)
            }
            pieces += coins.reversed().map {
                ValuePiece(id: $0.id, name: $0.name, photo: $0.photo, isCoin: true, count: $0.pieces, unit: 0, isOwnPrice: false)
            }
        }
        let isAlone = pieces.count == 1
        return pieces.prefix(3).compactMap { piece -> FlatStairView.Item? in
            var detail = isPriced ? valueText(shownAmount(piece.value), currency: summary.currency) : T("start.withoutPrice")
            if let card = cards.first(where: { $0.id == piece.id }) {
                // Bei einem einzigen Stück steht der Betrag schon groß darüber.
                let place = [card.setName, card.number].filter { !$0.isEmpty }.joined(separator: " ")
                if isAlone && isPriced && !place.isEmpty { detail = place }
                return FlatStairView.Item(piece: piece, detail: detail, step: .card(card))
            }
            guard let coin = coins.first(where: { $0.id == piece.id }) else { return nil }
            return FlatStairView.Item(piece: piece, detail: detail, step: .coin(coin))
        }
    }

    /// Der Weg zur Linie: Anfang, heute und für wie viele Stücke das gilt.
    private func historyRow(_ summary: Valuation.Summary, _ plan: ValueStairs.Plan, _ points: [Valuation.MonthValue],
                            _ steady: [CollectedCard]) -> some View {
        let included = steady.reduce(0) { $0 + $1.pieces }
        let month = ValueHistoryChart.monthLabel(points.first?.date ?? .now)
        var detail = T("stair.history.line", ValueStairs.amount(plan.before), month, ValueStairs.amount(plan.now))
        if included < summary.pieceCount { detail += " " + T("history.pieces", included, summary.pieceCount) }
        return NavigationLink(value: CardStep.value(.history)) { ValueRow(title: T("stair.history"), detail: detail, value: "") }
            .buttonStyle(.plain)
    }

    /// Unterschied zum Kaufpreis; ohne einen einzigen Kaufpreis der Weg, ihn einzutragen.
    @ViewBuilder
    private func paidRow(_ summary: Valuation.Summary) -> some View {
        if summary.invested > 0 {
            bought(summary)
        } else if let card = Valuation.topCards(cards, limit: 1).first {
            VStack(spacing: 0) {
                KWHairline()
                NavigationLink(value: CardStep.card(card)) {
                    ValueRow(title: T("stair.paid.title"), detail: T("stair.paid.body", card.name), value: "")
                }
                .buttonStyle(.plain)
            }
        }
    }

    /// Stücke mit Kaufpreis: der Unterschied als eine Zeile; je Karte steht er auf der nächsten Seite.
    @ViewBuilder
    private func bought(_ summary: Valuation.Summary) -> some View {
        if summary.hasGain {
            let gain = summary.shownGain
            VStack(spacing: 0) {
                KWHairline()
                NavigationLink(value: CardStep.value(.paid)) {
                    ValueRow(title: T(gain > 0 ? "value.paid.more" : "value.paid.less"),
                             detail: Self.names(Valuation.paidCards(cards, currency: summary.currency)),
                             value: signedMoney(gain, currency: summary.currency))
                }
                .buttonStyle(.plain)
            }
        }
    }

    /// Zum Verkaufen vorgemerkte Karten; das Paket-Inserat wartet auf der nächsten Seite.
    @ViewBuilder
    private var saleList: some View {
        let offered = cards.filter(\.forTrade)
        if !offered.isEmpty {
            let summary = Valuation.summary(of: offered)
            KWHairline()
            NavigationLink(value: CardStep.value(.sale)) {
                ValueRow(title: T("value.trade.title"), detail: Self.names(offered.sorted { Self.lot($0) > Self.lot($1) }),
                         value: summary.offeredPricedCount > 0 ? valueText(shownAmount(summary.offeredValue), currency: summary.currency) : "")
            }
            .buttonStyle(.plain)
        }
    }

    private var milestones: some View {
        let next = badges.all.first { !badges.isUnlocked($0.id) }
        return VStack(spacing: 0) {
            KWHairline()
            NavigationLink(value: CardStep.value(.badges)) {
                ValueRow(title: T("value.badges"), detail: next.map { T("road.next", $0.title) } ?? "",
                         value: T("value.badges.count", badges.unlocked.count, badges.all.count))
            }
            .buttonStyle(.plain)
        }
    }

    private static func lot(_ card: CollectedCard) -> Double { (card.priceBasis.unit ?? 0) * Double(card.pieces) }

    /// „Pharos Ignis und Lacus Stella“; ab drei Karten nur die Zahl.
    static func names(_ cards: [CollectedCard]) -> String {
        guard cards.count <= 2 else { return TN("count.cards", cards.count) }
        let format = ListFormatter()
        format.locale = AppLang.locale
        let names: [String] = cards.map(\.name)
        return format.string(from: names) ?? names.joined(separator: ", ")
    }

    private var empty: some View {
        VStack(spacing: 0) {
            CardBack(width: 150).kwShade(0.8).rotationEffect(.degrees(4)).padding(.top, 40).accessibilityHidden(true)
            Text(T("value.empty.title")).font(KWStyle.head(30)).tracking(-0.6).accessibilityAddTraits(.isHeader).padding(.top, 48)
            Text(T("value.empty.body")).font(KWStyle.body(17)).foregroundStyle(KWStyle.mute).padding(.top, 10)
            Button(T("start.scan"), action: onScan).buttonStyle(.kwFilled).padding(.top, 24)
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity)
    }
}

/// Woher die Beträge kommen und was nicht mitzählt.
struct ValueSources: View {
    let summary: Valuation.Summary

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if summary.pricedCount > 0 { Text(T("value.sources", summary.marketCount, summary.pricedCount - summary.marketCount)) }
            if summary.foreignCount > 0 { Text(TN("value.foreign", summary.foreignCount)) }
            ForEach(Valuation.sumNotes(summary), id: \.self) { Text($0) }
        }
        .font(KWStyle.body(13, relativeTo: .footnote, fitting: T("value.sources")))
        .foregroundStyle(KWStyle.mute)
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Erstes Bild der Wertseite: Es endet genau über der Menüleiste, darum ist dort nie eine Zeile durchgeschnitten. Die Karten sind so groß,
/// wie es passt; was übrig bleibt, bekommt die Linie. In sehr großer Schrift rollt alles frei.
private struct ValueFirstScreen<Content: View>: View {
    @Environment(\.kwPage) private var page
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Bildgrößen zum Probieren, die größte zuerst.
    let sizes: [CGFloat]
    /// Bekommt die Bildgröße.
    @ViewBuilder let content: (CGFloat) -> Content

    var body: some View {
        if typeSize.isAccessibilitySize || page.height <= 0 {
            content(sizes.first ?? 0)
        } else {
            KWFirstScreenLayout(height: page.height) {
                ViewThatFits(in: .vertical) {
                    ForEach(sizes, id: \.self) { content($0) }
                }
                KWJump(title: T("detail.more"), target: "more", isCentered: true)
            }
        }
    }
}

/// Eine Zeile der Wertseite: links Titel und worum es geht, rechts der Betrag und der Pfeil. In großer Schrift steht der Betrag darunter.
private struct ValueRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let title: String
    let detail: String
    let value: String

    var body: some View {
        let isLarge = typeSize.isAccessibilitySize
        let layout = isLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(spacing: 10))
        let room = isLarge ? KWStyle.narrowest - 24 : KWStyle.narrowest
        HStack(spacing: 10) {
            layout {
                VStack(alignment: .leading, spacing: 0) {
                    Text(title).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline, fitting: title, width: room))
                    if !detail.isEmpty {
                        Text(detail).font(KWStyle.body(15, relativeTo: .subheadline, fitting: detail, width: room)).foregroundStyle(KWStyle.mute)
                    }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                if !value.isEmpty {
                    Text(value).font(KWStyle.figure(20, relativeTo: .title3)).lineLimit(1).minimumScaleFactor(0.6)
                        .fixedSize(horizontal: !isLarge, vertical: false)
                }
            }
            Image(systemName: "chevron.right").font(.system(size: 14, weight: .semibold)).foregroundStyle(KWStyle.mute).accessibilityHidden(true)
        }
        .foregroundStyle(KWStyle.fg)
        .padding(.vertical, isLarge ? 14 : 8)
        .frame(maxWidth: .infinity, minHeight: 68, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Seiten hinter den Zeilen der Wertseite.
struct ValuePages: View {
    enum Page: Hashable { case history, paid, sale, badges }

    @Query(sort: \CollectedCard.createdAt) private var cards: [CollectedCard]
    @Query(sort: \CollectedCoin.createdAt) private var coins: [CollectedCoin]
    let page: Page

    var body: some View {
        switch page {
        case .history: StairHistoryPage(cards: cards, summary: Valuation.summary(of: Valuation.pieces(cards, coins)))
        case .paid:
            let summary = Valuation.summary(of: Valuation.pieces(cards, coins))
            PaidPage(cards: cards, currency: summary.currency, gain: summary.shownGain)
        case .sale: SalePage(cards: cards)
        case .badges: BadgesPage(cards: cards)
        }
    }
}

/// Zum Verkaufen vorgemerkte Karten, mit dem Weg zum Paket-Inserat.
private struct SalePage: View {
    let cards: [CollectedCard]
    @State private var showBundle = false

    var body: some View {
        let offered = cards.filter(\.forTrade)
        let summary = Valuation.summary(of: offered)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if summary.offeredPricedCount > 0 {
                    BigNumber(text: valueText(shownAmount(summary.offeredValue), currency: summary.currency)).padding(.bottom, 8)
                    let notes = Valuation.sumNotes(summary)
                    if !notes.isEmpty {
                        Text(notes.joined(separator: " ")).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.bottom, 8)
                    }
                }
                ForEach(offered) { card in
                    NavigationLink(value: CardStep.card(card)) { PieceRow(card: card, asLot: true) }.buttonStyle(.plain)
                    KWHairline()
                }
                if offered.count > 1 {
                    Button(T("bundle.export")) { showBundle = true }.buttonStyle(.kwSoft).padding(.top, 20)
                }
            }
            .foregroundStyle(KWStyle.fg)
            .padding(.horizontal, KWStyle.side)
            .padding(.bottom, 24)
        }
        .kwScreen()
        .navigationTitle(T("value.trade.title"))
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showBundle) { BundleListingSheet(cards: cards) }
    }
}

/// Abzeichen als ruhige Zeilen, geschaffte zuerst; darüber der nächste Schritt der Sammlung.
private struct BadgesPage: View {
    @Environment(BadgeStore.self) private var badges
    let cards: [CollectedCard]

    var body: some View {
        let ordered = badges.all.filter { badges.isUnlocked($0.id) } + badges.all.filter { !badges.isUnlocked($0.id) }
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if !cards.isEmpty, let next = Valuation.milestones(cards).first(where: { !$0.reached }) {
                    Text(T("road.next", T("road.\(next.id)")) + ". " + T("road.\(next.id).d"))
                        .font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.vertical, 8)
                }
                ForEach(ordered) { badge in
                    BadgeRow(badge: badge, isDone: badges.isUnlocked(badge.id))
                    if badge.id != ordered.last?.id { KWHairline() }
                }
            }
            .foregroundStyle(KWStyle.fg)
            .padding(.horizontal, KWStyle.side)
            .padding(.bottom, 24)
        }
        .kwScreen()
        .navigationTitle(T("value.badges"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Dieselbe Summe wie auf dem Start. Mit Verlauf steht darunter, was dazukam, sonst wie viele Stücke einen Preis haben.
struct ValueHeadline: View {
    let summary: Valuation.Summary
    /// „+17 € seit Juli“; leer ohne Verlauf.
    var rise = ""
    /// „für 6 von 8 Stück“
    var scope = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("start.total")).font(.system(size: min(KWStyle.scaled(17, .headline), 34), weight: .semibold))
            if summary.pricedCount > 0 {
                BigNumber(text: valueText(shownAmount(summary.value), currency: summary.currency), size: 64)
            } else {
                Text(T("start.noPrice")).font(KWStyle.head(30)).padding(.vertical, 4)
            }
            if rise.isEmpty {
                quiet(TN("start.priced", summary.pieceCount, summary.pricedCount, summary.pieceCount))
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        change.fixedSize()
                        if !scope.isEmpty { quiet(scope).fixedSize() }
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        change
                        if !scope.isEmpty { quiet(scope) }
                    }
                }
                // Stücke ohne Preis stehen weder in der Linie noch in der Summe.
                if summary.pricedCount < summary.pieceCount {
                    quiet(TN("start.priced", summary.pieceCount, summary.pricedCount, summary.pieceCount))
                }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    private var change: some View {
        Text(rise).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline, fitting: rise))
    }

    private func quiet(_ text: String) -> some View {
        Text(text).font(KWStyle.body(15, relativeTo: .subheadline, fitting: text)).foregroundStyle(KWStyle.mute)
    }
}

/// Karten mit Kaufpreis: bezahlt, heute und der Unterschied.
private struct PaidPage: View {
    let cards: [CollectedCard]
    let currency: String
    /// Unterschied aller Karten zusammen, auf ganze Beträge gerundet wie in den Zeilen.
    let gain: Double

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                BigNumber(text: signedMoney(gain, currency: currency)).padding(.bottom, 8)
                ForEach(Valuation.paidCards(cards, currency: currency)) { card in
                    NavigationLink(value: CardStep.card(card)) { row(card) }.buttonStyle(.plain)
                    KWHairline()
                }
            }
            .foregroundStyle(KWStyle.fg)
            .padding(.horizontal, KWStyle.side)
            .padding(.bottom, 24)
        }
        .kwScreen()
        .navigationTitle(T("csv.paid"))
        .navigationBarTitleDisplayMode(.inline)
    }

    /// Alle Stücke der Karte zusammen, wie in der Summe davor.
    private func row(_ card: CollectedCard) -> some View {
        let count = Double(card.pieces)
        let paid = shownAmount(card.paidPerPiece * count), now = shownAmount((card.priceBasis.unit ?? 0) * count)
        let gain = now - paid
        return HStack(spacing: 14) {
            CardThumb(data: card.photo, name: card.name, width: 41)
            VStack(alignment: .leading, spacing: 1) {
                KWSectionTitle(card.pieces > 1 ? "\(card.pieces)\u{00A0}×\u{00A0}\(card.name)" : card.name,
                               trailing: signedMoney(gain, currency: currency), trailingColor: gain > 0 ? KWStyle.gain : KWStyle.mute)
                Text(T("value.paidLine", valueText(paid, currency: currency), valueText(now, currency: currency)))
                    .font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.vertical, 12)
        .contentShape(Rectangle())
    }
}

private struct BadgeRow: View {
    let badge: Badge
    let isDone: Bool

    var body: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 1) {
                Text(badge.title).font(KWStyle.body(17, weight: .medium)).foregroundStyle(isDone ? KWStyle.fg : KWStyle.mute)
                Text(badge.detail).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            if isDone {
                Image(systemName: "checkmark").font(.system(size: 16, weight: .semibold)).foregroundStyle(KWStyle.fg)
            }
        }
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
        .accessibilityValue(isDone ? T("value.badge.done") : T("value.badge.open"))
    }
}
