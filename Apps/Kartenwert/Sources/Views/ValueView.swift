import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// Wert: eine Zahl aus belegten Preisen, darunter Verlauf, Verteilung, Verkaufsliste und der Weg der Sammlung.
struct ValueView: View {
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \CollectedCard.createdAt) private var cards: [CollectedCard]
    @Query(sort: \CollectedCoin.createdAt) private var coins: [CollectedCoin]
    @State private var showBundle = false
    let onScan: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    if cards.isEmpty && coins.isEmpty {
                        empty
                    } else {
                        totals
                        if cards.contains(where: { $0.liveQuote != nil }) {
                            VStack(alignment: .leading, spacing: 12) {
                                KWSectionTitle(T("history.title"))
                                ValueHistoryChart(cards: cards)
                            }
                        }
                        if cards.contains(where: \.priceBasis.isProven) { byGame }
                        saleList
                    }
                    if !(cards.isEmpty && coins.isEmpty) { milestones }
                }
                .foregroundStyle(KWStyle.fg)
                .padding(.horizontal, 20)
                .padding(.vertical, 20)
            }
            .kwScreen()
            .navigationTitle(T("tab.value"))
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showBundle) { BundleListingSheet(cards: cards) }
        }
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(T("value.empty.title")).font(KWStyle.head(28, relativeTo: .title)).accessibilityAddTraits(.isHeader)
            Text(T("value.empty.body")).font(KWStyle.body(17, relativeTo: .body)).foregroundStyle(KWStyle.mute)
            SetRuler(owned: [], total: 0).padding(.vertical, 28)
            Button(T("start.scan"), action: onScan).buttonStyle(.kwFilled)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Abzeichen als Karten: geschaffte liegen in der Tasche, offene sind noch leer. Darüber der nächste Schritt.
    private var milestones: some View {
        VStack(alignment: .leading, spacing: 14) {
            KWSectionTitle(T("value.badges"), trailing: T("value.badges.count", badges.unlocked.count, badges.all.count))
            if !cards.isEmpty, let next = Valuation.milestones(cards).first(where: { !$0.reached }) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("road.next", T("road.\(next.id)"))).font(KWStyle.body(16, weight: .semibold, relativeTo: .headline))
                    Text(T("road.\(next.id).d")).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                }
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityElement(children: .combine)
            }
            MilestoneShelf(store: badges)
        }
    }

    private var totals: some View {
        let summary = Valuation.summary(of: Valuation.pieces(cards, coins))
        return VStack(alignment: .leading, spacing: 6) {
            Text(summary.pricedCount > 0 ? valueText(summary.value, currency: summary.currency) : T("start.noPrice"))
                .font(summary.pricedCount > 0 ? KWStyle.number(44) : KWStyle.head(30, relativeTo: .title))
                .lineLimit(summary.pricedCount > 0 ? 1 : 2)
                .minimumScaleFactor(0.5)
            Group {
                Text(T("start.priced", summary.pricedCount, summary.pieceCount))
                if summary.marketCount > 0 { Text(T("value.sources", summary.marketCount, summary.pricedCount - summary.marketCount)) }
                if summary.foreignCount > 0 { Text(TN("value.foreign", summary.foreignCount)) }
            }
            .font(KWStyle.body(15, relativeTo: .subheadline))
            .foregroundStyle(KWStyle.mute)
            if summary.hasPurchases {
                // Nur Stücke, zu denen Kaufpreis und Preis bekannt sind. Zuwachs grün, Verlust bleibt grau.
                Text(T(summary.gain >= 0 ? "detail.gain" : "detail.loss", valueText(abs(summary.gain), currency: summary.currency)))
                    .font(KWStyle.body(15, weight: .semibold, relativeTo: .subheadline))
                    .foregroundStyle(summary.gain > 0 ? KWStyle.gain : KWStyle.mute)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    private var byGame: some View {
        let groups = Valuation.valueByGame(cards)
        let highest = max(groups.map(\.value).max() ?? 0, 0.01)
        let currency = Valuation.mainCurrency(cards)
        return VStack(alignment: .leading, spacing: 16) {
            KWSectionTitle(T("value.byGame"))
            ForEach(groups) { group in
                VStack(alignment: .leading, spacing: 8) {
                    ViewThatFits(in: .horizontal) {
                        HStack(alignment: .firstTextBaseline) {
                            Text(group.game.title).fixedSize()
                            Spacer(minLength: 12)
                            groupValue(group, currency).fixedSize()
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(group.game.title)
                            groupValue(group, currency)
                        }
                    }
                    .font(KWStyle.body(16, relativeTo: .body))
                    GeometryReader { proxy in
                        ZStack(alignment: .leading) {
                            Capsule().fill(KWStyle.track)
                            Capsule().fill(KWStyle.ac)
                                .frame(width: group.value > 0 ? max(proxy.size.width * group.value / highest, 10) : 0)
                        }
                    }
                    .frame(height: 10)
                    .accessibilityHidden(true)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    private func groupValue(_ group: Valuation.GameValue, _ currency: String) -> Text {
        group.pricedCount > 0 ? Text(valueText(group.value, currency: currency)).monospacedDigit().fontWeight(.semibold)
            : Text(T("tag.unknown")).foregroundStyle(KWStyle.mute)
    }

    /// Zum Verkaufen vorgemerkte Karten, mit dem Weg zum Paket-Inserat.
    @ViewBuilder
    private var saleList: some View {
        let offered = cards.filter(\.forTrade)
        if !offered.isEmpty {
            let summary = Valuation.summary(of: offered)
            VStack(alignment: .leading, spacing: 4) {
                KWSectionTitle(T("value.trade.title"), trailing: summary.offeredPricedCount > 0 ? valueText(summary.offeredValue, currency: summary.currency) : nil)
                ForEach(offered) { card in
                    NavigationLink { CardDetailView(card: card) } label: { PieceRow(card: card) }.buttonStyle(.plain)
                    KWHairline()
                }
                if offered.count > 1 {
                    Button(T("bundle.export")) { showBundle = true }.buttonStyle(.kwOutline).padding(.top, 12)
                }
            }
        }
    }
}

/// Reihe von Abzeichen in Kartenform, ohne Symbole.
struct MilestoneShelf: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let store: BadgeStore

    var body: some View {
        // Geschaffte zuerst.
        let ordered = store.all.filter { store.isUnlocked($0.id) } + store.all.filter { !store.isUnlocked($0.id) }
        let large = typeSize.isAccessibilitySize
        LazyVGrid(columns: [GridItem(.adaptive(minimum: large ? 260 : 104), spacing: 10, alignment: .top)], spacing: 10) {
            ForEach(ordered) { badge in slip(badge, isDone: store.isUnlocked(badge.id), large: large) }
        }
    }

    private func slip(_ badge: Badge, isDone: Bool, large: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: 6, style: .continuous)
        return VStack(alignment: .leading, spacing: 4) {
            Spacer(minLength: 0)
            Text(badge.title)
                .font(KWStyle.body(14, weight: .semibold, relativeTo: .subheadline))
                .foregroundStyle(isDone ? KWStyle.fg : KWStyle.mute)
            Text(badge.detail)
                .font(KWStyle.body(11, relativeTo: .caption2))
                .foregroundStyle(KWStyle.mute)
        }
        .multilineTextAlignment(.leading)
        .minimumScaleFactor(0.8)
        .padding(12)
        .frame(maxWidth: .infinity, minHeight: large ? 0 : 148, alignment: .bottomLeading)
        .background {
            if isDone {
                shape.fill(KWStyle.card)
                shape.strokeBorder(KWStyle.pocket, lineWidth: 0.5)
                RoundedRectangle(cornerRadius: 3, style: .continuous).strokeBorder(KWStyle.ac, lineWidth: 1).padding(5)
            } else {
                PocketCorners().stroke(KWStyle.tick, style: StrokeStyle(lineWidth: 1.5, lineCap: .round)).padding(1)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityValue(isDone ? T("value.badge.done") : T("value.badge.open"))
    }
}

/// Profil: das laufende Abo, die Einstellungen der App, danach die Blöcke des Kerns.
struct ProfileScreen: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @AppStorage("kartenwert.gradingCost") private var gradingCost: Double = Valuation.gradingCost
    @AppStorage(AppLang.key) private var languageRaw = ""

    var body: some View {
        NavigationStack {
            CoreSettingsView(layout: CoreSettingsLayout(order: [.app, .subscription, .privacy, .help, .legal]), onDeleteAllData: deleteAll) {
                if core.purchases.isPremium {
                    Section { SubscriptionReceipt() }
                }
                Section {
                    KWMenuRow(title: T("profile.language")) {
                        Picker(T("profile.language"), selection: Binding(
                            get: { languageRaw },
                            set: { AppLang.set($0.isEmpty ? nil : $0); languageRaw = $0 }
                        )) {
                            Text(T("profile.language.system")).tag("")
                            ForEach(AppLang.codes, id: \.self) { code in
                                Text(AppLang.names[code] ?? code).tag(code)
                            }
                        }
                    }
                    KWMenuRow(title: T("profile.gradingCost")) {
                        Picker(T("profile.gradingCost"), selection: $gradingCost) {
                            ForEach(gradingOptions, id: \.self) { Text(money($0, currency: gradingCurrency)).tag($0) }
                        }
                    }
                } footer: {
                    Text(T("profile.gradingCost.footer"))
                }
                Section {
                    NavigationLink { SourcesPage() } label: { Text(T("profile.sources")) }
                }
            }
            .scrollContentBackground(.hidden)
            .kwScreen()
            .navigationTitle(T("tab.profile"))
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    /// 10 bis 200 in Fünferschritten; ein anderer gespeicherter Wert steht zusätzlich in der Auswahl.
    static let gradingSteps: [Double] = Array(stride(from: 10.0, through: 200.0, by: 5.0))

    private var gradingOptions: [Double] {
        Self.gradingSteps.contains(gradingCost) ? Self.gradingSteps : (Self.gradingSteps + [gradingCost]).sorted()
    }

    /// Dieselbe Währung wie die Sammlung, denn damit wird gerechnet.
    private var gradingCurrency: String {
        Valuation.mainCurrency((try? context.fetch(FetchDescriptor<CollectedCard>())) ?? [])
    }

    private func deleteAll() {
        AppData.deleteAll(context: context)
        badges.reset()
        gradingCost = Valuation.gradingCost
        languageRaw = ""
    }
}

/// Woher die Preise kommen und was dafür übertragen wird.
struct SourcesPage: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(T("profile.sources.body")).font(KWStyle.body(16, relativeTo: .body)).foregroundStyle(KWStyle.fg)
                Text(T("profile.independent")).font(KWStyle.body(14, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
        }
        .kwScreen()
        .navigationTitle(T("profile.sources"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Alles löschen, was die App gespeichert hat.
@MainActor
enum AppData {
    static let settingKeys = [AppLang.key, "AppleLanguages", ItemKind.storageKey, "kartenwert.sort", "kartenwert.binderLayout", "kartenwert.gradingCost"]

    static func deleteAll(context: ModelContext, defaults: UserDefaults = .standard) {
        // Einzeln statt in einem Rutsch: So verschwinden auch die ausgelagerten Fotos, und offene Listen merken es.
        for card in (try? context.fetch(FetchDescriptor<CollectedCard>())) ?? [] { context.delete(card) }
        for coin in (try? context.fetch(FetchDescriptor<CollectedCoin>())) ?? [] { context.delete(coin) }
        try? context.save()
        settingKeys.forEach { defaults.removeObject(forKey: $0) }
        CollectionExport.removeFiles()
    }
}

/// Laufendes Abo: Plan, Preis und das Datum, auf das es ankommt. Verwalten und Laden stehen im Abo-Block des Kerns.
struct SubscriptionReceipt: View {
    @Environment(CoreServices.self) private var core
    @State private var info: ReceiptInfo?

    struct ReceiptInfo: Equatable {
        var productID: String
        /// Ende des laufenden Zeitraums.
        var periodEnd: Date?
        var isTrial: Bool
        /// `nil` = Apple hat dazu nichts gesagt; dann behauptet die App keine Abbuchung.
        var willRenew: Bool?

        /// Beschriftung des Datums.
        var dateKey: String {
            switch willRenew {
            case true?: return isTrial ? "receipt.firstPayment" : "receipt.next"
            case false?: return "receipt.ends"
            case nil: return "receipt.until"
            }
        }
    }

    private var isYearly: Bool { info?.productID == core.purchases.config.yearlyID }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline) {
                    Text(planTitle).fixedSize()
                    Spacer(minLength: 12)
                    Text(price).monospacedDigit().fixedSize()
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(planTitle)
                    if !price.isEmpty { Text(price).monospacedDigit() }
                }
            }
            .font(KWStyle.head(20, relativeTo: .title3))
            if let info, let end = info.periodEnd {
                Text(T(info.dateKey, dateText(end)))
                    .font(KWStyle.body(15, relativeTo: .subheadline))
                    .foregroundStyle(KWStyle.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .foregroundStyle(KWStyle.fg)
        .padding(.vertical, 6)
        .accessibilityElement(children: .combine)
        .task(id: core.purchases.isPremium) { await load() }
    }

    private var planTitle: String {
        guard info != nil else { return T("receipt.premium") }
        return isYearly ? T("receipt.yearly") : T("receipt.monthly")
    }

    private var price: String {
        guard info != nil else { return "" }
        return (isYearly ? core.purchases.yearly : core.purchases.monthly)?.displayPrice ?? ""
    }

    /// Liest das laufende Abo aus StoreKit: Produkt, Ende des Zeitraums, Probezeitraum ja/nein, verlängert sich ja/nein.
    @MainActor
    private func load() async {
        var found: ReceiptInfo?
        let subscriptionIDs = [core.purchases.config.yearlyID, core.purchases.config.monthlyID].compactMap { $0 }
        for await result in StoreKit.Transaction.currentEntitlements {
            guard case .verified(let transaction) = result, transaction.revocationDate == nil,
                  subscriptionIDs.contains(transaction.productID) else { continue }
            found = ReceiptInfo(
                productID: transaction.productID,
                periodEnd: transaction.expirationDate,
                isTrial: Self.isTrial(transaction),
                willRenew: nil
            )
        }
        if let current = found {
            let product = core.purchases.products.first { $0.id == current.productID }
            let statuses = (try? await product?.subscription?.status) ?? []
            for status in statuses {
                guard case .verified(let renewal) = status.renewalInfo, renewal.currentProductID == current.productID else { continue }
                found?.willRenew = renewal.willAutoRenew
            }
        }
        info = found
    }

    /// Probezeitraum: die laufende Transaktion ist das Einführungsangebot.
    private static func isTrial(_ transaction: StoreKit.Transaction) -> Bool {
        transaction.offerType == .introductory
    }
}
