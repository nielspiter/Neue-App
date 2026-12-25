import SwiftUI
import SwiftData
import PhotoCore

/// Wert: oben die Summe, darunter der Preisverlauf. Dann je eine Gruppe: Stücke mit Kaufpreis, Verkaufsliste und die Abzeichen.
/// Welches Stück wie viel ausmacht, zeigt der Start. Gerechnet wird nur mit belegten Preisen.
struct ValueView: View {
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \CollectedCard.createdAt) private var cards: [CollectedCard]
    @Query(sort: \CollectedCoin.createdAt) private var coins: [CollectedCoin]
    @State private var showBundle = false
    let onScan: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if cards.isEmpty && coins.isEmpty { empty } else { filled }
                }
                .foregroundStyle(KWStyle.fg)
                .padding(.horizontal, KWStyle.side)
                .padding(.top, 11)
                .padding(.bottom, 24)
            }
            .kwScreen()
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showBundle) { BundleListingSheet(cards: cards) }
        }
    }

    @ViewBuilder
    private var filled: some View {
        let summary = Valuation.summary(of: Valuation.pieces(cards, coins))
        ValueHeadline(summary: summary)
        if cards.contains(where: { $0.liveQuote != nil }) {
            KWHairline().padding(.top, 20).padding(.bottom, 16)
            ValueHistoryChart(cards: cards, coinCount: coins.count)
        }
        bought(summary)
        saleList
        KWHairline().padding(.top, 24).padding(.bottom, 20)
        milestones
        sources(summary).padding(.top, 24)
    }

    /// Stücke mit Kaufpreis: der Zuwachs als eine Zeile; je Karte steht er auf der nächsten Seite.
    @ViewBuilder
    private func bought(_ summary: Valuation.Summary) -> some View {
        if summary.hasGain {
            let gain = summary.shownGain
            KWHairline().padding(.top, 24).padding(.bottom, 8)
            NavigationLink { PaidPage(cards: cards, currency: summary.currency) } label: {
                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 1) {
                        KWSectionTitle(TN("value.bought", summary.investedCount), trailing: signedMoney(gain, currency: summary.currency),
                                       trailingColor: gain > 0 ? KWStyle.gain : KWStyle.mute)
                        Text(T("value.paidLine", valueText(shownAmount(summary.invested), currency: summary.currency),
                               valueText(shownAmount(summary.investedNow), currency: summary.currency)))
                            .font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Image(systemName: "chevron.right").font(.system(size: 14, weight: .semibold)).foregroundStyle(KWStyle.mute).accessibilityHidden(true)
                }
                .padding(.vertical, 12)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    /// Zum Verkaufen vorgemerkte Karten, mit dem Weg zum Paket-Inserat.
    @ViewBuilder
    private var saleList: some View {
        let offered = cards.filter(\.forTrade)
        if !offered.isEmpty {
            let summary = Valuation.summary(of: offered)
            KWHairline().padding(.top, 8).padding(.bottom, 20)
            KWSectionTitle(T("value.trade.title"),
                           trailing: summary.offeredPricedCount > 0 ? valueText(summary.offeredValue, currency: summary.currency) : nil)
            ForEach(offered) { card in
                NavigationLink { CardDetailView(card: card) } label: { PieceRow(card: card, asLot: true) }.buttonStyle(.plain)
                if card.id != offered.last?.id { KWHairline() }
            }
            if offered.count > 1 {
                Button(T("bundle.export")) { showBundle = true }.buttonStyle(.kwSoft).padding(.top, 12)
            }
        }
    }

    /// Abzeichen als ruhige Zeilen, geschaffte zuerst; darüber der nächste Schritt.
    private var milestones: some View {
        let ordered = badges.all.filter { badges.isUnlocked($0.id) } + badges.all.filter { !badges.isUnlocked($0.id) }
        return VStack(alignment: .leading, spacing: 0) {
            KWSectionTitle(T("value.badges"), trailing: T("value.badges.count", badges.unlocked.count, badges.all.count))
            if !cards.isEmpty, let next = Valuation.milestones(cards).first(where: { !$0.reached }) {
                Text(T("road.next", T("road.\(next.id)")) + ". " + T("road.\(next.id).d"))
                    .font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 2)
            }
            ForEach(ordered) { badge in
                BadgeRow(badge: badge, isDone: badges.isUnlocked(badge.id))
                if badge.id != ordered.last?.id { KWHairline() }
            }
        }
    }

    /// Woher die Beträge kommen und was nicht mitzählt.
    @ViewBuilder
    private func sources(_ summary: Valuation.Summary) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            if summary.pricedCount > 0 { Text(T("value.sources", summary.marketCount, summary.pricedCount - summary.marketCount)) }
            if summary.foreignCount > 0 { Text(TN("value.foreign", summary.foreignCount)) }
        }
        .font(KWStyle.body(13, relativeTo: .footnote))
        .foregroundStyle(KWStyle.mute)
        .fixedSize(horizontal: false, vertical: true)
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

/// Die eine große Zahl ist dieselbe Summe wie auf dem Start, mit demselben Satz darunter.
struct ValueHeadline: View {
    let summary: Valuation.Summary

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(T("start.total")).font(KWStyle.body(15, weight: .semibold, relativeTo: .subheadline))
            if summary.pricedCount > 0 {
                BigNumber(text: valueText(shownAmount(summary.value), currency: summary.currency))
            } else {
                Text(T("start.noPrice")).font(KWStyle.head(30)).padding(.vertical, 4)
            }
            Text(TN("start.priced", summary.pieceCount, summary.pricedCount, summary.pieceCount))
                .font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }
}

/// Karten mit Kaufpreis: bezahlt, heute und der Unterschied.
private struct PaidPage: View {
    let cards: [CollectedCard]
    let currency: String

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(Valuation.paidCards(cards, currency: currency)) { card in
                    NavigationLink { CardDetailView(card: card) } label: { row(card) }.buttonStyle(.plain)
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
