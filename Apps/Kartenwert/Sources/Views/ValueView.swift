import SwiftUI
import SwiftData
import PhotoCore

/// Wert: oben die Summe, dann die eigenen Bilder nach Wert. Darunter je eine Gruppe: Karten mit Preisverlauf (im ersten Bild ganz zu
/// sehen), Stücke mit Kaufpreis, Verkaufsliste und die Abzeichen. Gerechnet wird nur mit belegten Preisen.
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
        if summary.pricedCount > 0 {
            gallery(summary).padding(.top, 24)
        }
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

    private func gallery(_ summary: Valuation.Summary) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            KWSectionTitle(T("value.where"))
            Text(T("value.where.sub")).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                .fixedSize(horizontal: false, vertical: true)
            ValueGallery(pieces: ValueGallery.pieces(cards: cards, coins: coins, currency: summary.currency), currency: summary.currency)
                .padding(.top, 14)
        }
    }

    /// Stücke mit Kaufpreis: Zuwachs, die Bilder dazu und die Rechnung.
    @ViewBuilder
    private func bought(_ summary: Valuation.Summary) -> some View {
        if summary.hasGain {
            let gain = summary.shownGain
            let paid = Valuation.paidCards(cards, currency: summary.currency)
            KWHairline().padding(.top, 24).padding(.bottom, 20)
            KWSectionTitle(TN("value.bought", summary.investedCount), trailing: signedMoney(gain, currency: summary.currency),
                           trailingColor: gain > 0 ? KWStyle.gain : KWStyle.mute)
            HStack(spacing: 9) {
                ForEach(paid.prefix(6)) { CardThumb(data: $0.photo, name: $0.name, width: 41) }
            }
            .padding(.top, 12)
            Text(T("value.paidLine", valueText(shownAmount(summary.invested), currency: summary.currency),
                   valueText(shownAmount(summary.investedNow), currency: summary.currency)))
                .font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)
        }
    }

    /// Zum Verkaufen vorgemerkte Karten, mit dem Weg zum Paket-Inserat.
    @ViewBuilder
    private var saleList: some View {
        let offered = cards.filter(\.forTrade)
        if !offered.isEmpty {
            let summary = Valuation.summary(of: offered)
            KWHairline().padding(.top, 20).padding(.bottom, 20)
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
