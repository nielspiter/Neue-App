import SwiftUI
import SwiftData
import PhotoCore

/// Startseite (Blindtest Claude Runde 4 Nr. 8, Runde 5 Nr. 7–8): großer Systemtitel, Wert-Etikett mit der Spanne, eine
/// Aktionskarte mit dem Umschalter Karte · Münze oben, „Karte fotografieren“ (Foto-Hinweis und Gratis-Zähler darin, darunter
/// die Zeile „Zustand schätzen ›“), dann „Zuletzt bestimmt“ mit Vorschaubildern (bis zu fünf Einträge).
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
                    valueLabel
                    // Eine Aktionskarte statt loser Kleinzeilen (Blindtest Claude Runde 4, Start Nr. 1).
                    actionCard
                    recent
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .kwScreen()
            // Großer Systemtitel wie auf Sammlung, Wert und Profil: gleicher Abstand oben auf allen Hauptseiten
            // (Blindtest Claude Runde 5 Nr. 7).
            .navigationTitle(T("start.title"))
        }
    }

    /// Wert-Etikett: Sammlung · Stücke · Ordner, Spanne in Titelschrift (Messlatte Nr. 38: immer Spanne), ohne Wertband
    /// (Blindtest Claude Runde 3 Nr. 7). Antippen öffnet die Sammlung.
    private var valueLabel: some View {
        Button(action: onOpenCollection) {
            KWLabel {
                VStack(alignment: .leading, spacing: 8) {
                    // Mit Münzen steht da, dass die Zahl Karten und Münzen zusammen meint; Sammlung und Wert zeigen nur
                    // Karten und sagen das ebenso (Blindtest Claude Runde 4 Nr. 4).
                    KWLabelHead(text: coins.isEmpty ? T("start.label.head", pieces, folders) : T("start.label.head.both", pieces, folders))
                    if pieces > 0 {
                        Text(Valuation.coarseRangeText(totalLow, totalHigh))
                            .font(KWStyle.number(44))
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

    /// Aktionskarte (Blindtest Claude Runde 4, Start Nr. 1): Kamerakreis 44 pt, „Karte fotografieren“ bzw. „Münze
    /// fotografieren“ mit Foto-Hinweis, Gratis-Zähler als kleine Pille, Pfeil; darunter eine Zeile „Zustand schätzen ›“.
    /// Beide Zeilen fast schwarz, kein Akzent-Link.
    private var actionCard: some View {
        let isCard = kind.wrappedValue == .card
        return VStack(alignment: .leading, spacing: 0) {
            // Umschalter Karte · Münze oben in der Kamera-Karte: er bestimmt nur, was fotografiert wird
            // (Blindtest Claude Runde 5, Start Nr. 1; die Wertkarte darüber zeigt beides).
            KWSegmented(options: ItemKind.allCases.map { (value: $0, title: $0.title) }, selection: kind)
                .padding(.horizontal, 12)
                .padding(.top, 12)
            Button {
                Haptics.tap()
                onScan(kind.wrappedValue, false)
            } label: {
                HStack(alignment: .center, spacing: 14) {
                    // Kein zweiter schwarzer Kamera-Kreis neben dem Kamera-Knopf der Menüleiste (Blindtest Claude Runde 6,
                    // Start Nr. 1): ein kleiner Umriss der Karte bzw. Münze im Akzent auf heller Akzent-Fläche.
                    Group {
                        if isCard {
                            Image(systemName: "rectangle.portrait")
                                .font(.system(size: 20, weight: .medium))
                                .foregroundStyle(KWStyle.ac)
                        } else {
                            CoinSymbol(size: 22, color: KWStyle.ac)
                        }
                    }
                    .frame(width: 44, height: 44)
                    .background(KWStyle.acTint, in: Circle())
                    .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(isCard ? T("start.action.card") : T("start.action.coin"))
                            .font(KWStyle.body(17, weight: .semibold, relativeTo: .headline))
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(isCard ? T("start.hint.card") : T("start.hint.coin"))
                            .font(KWStyle.body(14, relativeTo: .subheadline))
                            .foregroundStyle(KWStyle.mute)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        freePill
                    }
                    Spacer(minLength: 8)
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(KWStyle.mute)
                        .accessibilityHidden(true)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            KWHairline()
                .padding(.leading, 74)
            Button {
                Haptics.tap()
                onScan(kind.wrappedValue, true)
            } label: {
                // Zweite Zeile mit Unterzeile statt verwaistem Text (Blindtest Claude Runde 6, Start Nr. 3).
                HStack(spacing: 8) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("start.condition"))
                            .font(KWStyle.body(15, weight: .semibold, relativeTo: .subheadline))
                        Text(T("start.condition.sub"))
                            .font(KWStyle.body(13, relativeTo: .footnote))
                            .foregroundStyle(KWStyle.mute)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 8)
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(KWStyle.mute)
                        .accessibilityHidden(true)
                }
                .padding(.leading, 74)
                .padding(.trailing, 16)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .foregroundStyle(KWStyle.fg)
        .kwCard()
    }

    /// Gratis-Zähler als kleine Pille in der Aktionskarte: helle Akzent-Fläche, Akzent-Schrift (Blindtest Claude Runde 5
    /// Nr. 2: Fortschritt ist eine feste Aufgabe des Akzents); mit Abo keiner.
    @ViewBuilder
    private var freePill: some View {
        if !core.purchases.hasAccess {
            let left = core.gate.freeScansLeft
            let total = core.gate.freeScans
            Text(left > 0 ? T("start.free", left, total) : T("start.free.none"))
                .font(KWStyle.body(12, weight: .semibold, relativeTo: .caption))
                .foregroundStyle(KWStyle.ac)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(KWStyle.acTint, in: Capsule())
                .padding(.top, 2)
        }
    }

    // MARK: Zuletzt bestimmt

    private struct RecentItem: Identifiable {
        let id: String
        let date: Date
        let title: String
        let detail: String
        let price: String
        /// Hat eine Zahl (belegt oder geschätzt); „noch ohne Preis“ und „offen“ bleiben grau.
        let hasPrice: Bool
        let card: CollectedCard?
        let isCoin: Bool
        let photo: Data?
        let game: CardGame
    }

    private var recentItems: [RecentItem] {
        let cardItems: [RecentItem] = cards.prefix(Self.recentLimit).map { card in
            let basis = Valuation.basis(of: card)
            let price: String
            switch basis {
            case .unverified: price = T("tag.unverified")
            case .open: price = T("tag.open")
            default: price = Valuation.listPriceText(basis, currency: Valuation.currency(of: card))
            }
            let language = card.analysis?.card.language ?? ""
            let detail = [card.setName, card.number, language].filter { !$0.isEmpty }.joined(separator: " · ")
            return RecentItem(id: "card-\(card.id.uuidString)", date: card.createdAt, title: card.name, detail: detail,
                              price: price, hasPrice: basis.countsInSum, card: card, isCoin: false,
                              photo: card.photo, game: card.gameKind)
        }
        let coinItems: [RecentItem] = coins.prefix(Self.recentLimit).map { coin in
            let analysis = coin.analysis
            var price = T("basis.open")
            var hasPrice = false
            if coin.identityConfirmed, let analysis {
                hasPrice = true
                let estimate = analysis.price.normalized
                price = Valuation.listSumText(low: estimate.low, high: estimate.high, currency: estimate.currency)
            }
            let detail = analysis?.coin.issueLine ?? coin.country
            return RecentItem(id: "coin-\(coin.id.uuidString)", date: coin.createdAt, title: coin.name, detail: detail,
                              price: price, hasPrice: hasPrice, card: nil, isCoin: true,
                              photo: coin.photo, game: .other)
        }
        return Array((cardItems + coinItems).sorted { $0.date > $1.date }.prefix(Self.recentLimit))
    }

    /// Bis zu fünf Einträge, damit unten kein leerer Bereich bleibt (Blindtest Claude Runde 4, Start Nr. 4).
    private static let recentLimit = 5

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

    /// Zeile 64 pt: Vorschaubild links (Karte 40 × 56 pt, Münze Kreis 44 pt; ohne Foto Platzhalter), Name und Angaben,
    /// rechts der Preis 17 pt halbfett, immer fast schwarz, Schätzung mit „ca.“ (Blindtest Claude Runde 5 Nr. 5).
    private func recentRow(_ item: RecentItem) -> some View {
        HStack(alignment: .center, spacing: 12) {
            recentThumb(item)
            VStack(alignment: .leading, spacing: 3) {
                Text(item.title)
                    .font(KWStyle.body(16, weight: .semibold, relativeTo: .headline))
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
            // Alle Preise gleich dunkel; Schätzungen tragen „ca.“ (Blindtest Claude Runde 5 Nr. 5).
            Text(item.price)
                .font(KWStyle.price(16, relativeTo: .headline))
                .foregroundStyle(item.hasPrice ? KWStyle.fg : KWStyle.mute)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .foregroundStyle(KWStyle.fg)
        .frame(minHeight: 64)
        .padding(.vertical, 6)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func recentThumb(_ item: RecentItem) -> some View {
        if item.isCoin {
            Group {
                if let data = item.photo, let image = UIImage(data: data) {
                    Image(uiImage: image).resizable().scaledToFill()
                } else {
                    CoinSymbol(size: 24).frame(maxWidth: .infinity, maxHeight: .infinity).background(KWStyle.soft)
                }
            }
            .frame(width: 44, height: 44)
            .clipShape(Circle())
            .accessibilityHidden(true)
        } else {
            CardThumb(data: item.photo, game: item.game, name: item.title, width: 40)
                .frame(width: 44)
        }
    }
}
