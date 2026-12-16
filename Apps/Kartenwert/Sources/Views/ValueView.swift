import SwiftUI
import SwiftData
import StoreKit
import PhotoCore

/// Wert der Sammlung: Gesamtwert, Gewinn gegenüber dem Kaufpreis, Wert je Karten-Art, Top-Karten,
/// Tauschliste, Sammler-Fahrplan und Abzeichen.
struct ValueView: View {
    @Environment(\.theme) private var theme
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \CollectedCard.createdAt) private var cards: [CollectedCard]
    /// Nur, um zu sagen, dass Münzen hier nicht mitzählen (Blindtest Claude Runde 4 Nr. 4).
    @Query(sort: \CollectedCoin.createdAt) private var coins: [CollectedCoin]
    let onScan: () -> Void

    private var summary: Valuation.Summary { Valuation.summary(of: cards) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if cards.isEmpty {
                        EmptyStateView(systemImage: "chart.line.uptrend.xyaxis", title: T("value.empty.title"),
                                       message: T("value.empty.body"), actionTitle: T("scan.button"), action: onScan)
                            .padding(.top, 40)
                    } else {
                        totals
                        // Nur eine Veränderungszahl (Blindtest Claude Runde 5 Nr. 4): mit Kaufpreisen steht „Seit Kauf“ oben,
                        // dann zeigt der Verlauf keine zweite.
                        ValueHistoryCard(cards: cards, showsChange: !summary.hasPurchases)
                        byGame
                        topCards
                        if summary.forTradeCount > 0 { tradeList }
                    }
                    KWSectionTitle(T("value.roadmap"))
                    RoadmapView(steps: roadmapSteps)
                    KWSectionTitle(T("value.badges"), trailing: "\(badges.unlocked.count)/\(badges.all.count)")
                    KWLabel { BadgeGrid(store: badges) }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 100)
            }
            .kwScreen()
            .navigationTitle(T("tab.value"))
        }
    }

    /// Eine Karte statt drei Kacheln: Wert-Spanne groß und leicht über die volle Breite (nie abgeschnitten, schrumpft
    /// höchstens), darunter Anzahl und Veränderung seit Kauf bzw. belegte Preise als Nebenzeilen.
    private var totals: some View {
        KWLabel {
            VStack(alignment: .leading, spacing: 8) {
                // Mit Münzen in der Sammlung steht ausdrücklich da, dass hier nur Karten zählen (Start zeigt beides).
                KWLabelHead(text: coins.isEmpty ? T("value.total") : T("value.total.cardsOnly"))
                // Spanne ohne „etwa“ davor (Blindtest Claude Runde 4 Nr. 4).
                Text(Valuation.sumRangeText(low: summary.low, high: summary.high))
                    .font(KWStyle.number(44))
                    .lineLimit(1)
                    .minimumScaleFactor(0.4)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if summary.hasPurchases {
                    // Eine Zeile „205 Karten · Seit Kauf  +45 € bis +80 €“ (Blindtest Claude Runde 5, Wert Nr. 4).
                    // Zuwachs grün #12A150 (nur die Zahl), Verlust neutral grau (Blindtest Claude Runde 3 Nr. 8).
                    secondaryLine(label: T("value.count", summary.cardCount) + " · " + T("value.gain"), value: gainText,
                                  color: summary.gainLow + summary.gainHigh > 0 ? KWStyle.gain : KWStyle.mute)
                } else {
                    secondaryLine(label: T("value.count", summary.cardCount) + " · " + T("value.provenCount"),
                                  value: "\(summary.provenCount)")
                }
            }
            .foregroundStyle(KWStyle.fg)
        }
        .accessibilityElement(children: .combine)
    }

    /// Nebenzeile 15 pt: Beschriftung grau links, Wert rechts; der Wert schrumpft statt abgeschnitten zu werden.
    private func secondaryLine(label: String, value: String, color: Color = KWStyle.fg) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(label)
                .font(KWStyle.body(15, relativeTo: .subheadline))
                .foregroundStyle(KWStyle.mute)
            Spacer(minLength: 8)
            Text(value)
                .font(KWStyle.body(15, weight: .medium, relativeTo: .subheadline))
                .foregroundStyle(color)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
    }

    private var gainText: String {
        let low = summary.gainLow, high = summary.gainHigh
        func signed(_ value: Double) -> String { (value >= 0 ? "+" : "−") + Money.format(abs(value)) }
        if abs(high - low) < 0.005 { return T("approx") + " " + signed(low) }
        // „+45 € bis +80 €“: die Spanne zeigt die Unsicherheit, kein „etwa“ davor (Blindtest Claude Runde 4 Nr. 4).
        return T("band.range", signed(low), signed(high))
    }

    private var byGame: some View {
        let groups = Valuation.valueByGame(cards)
        let total = max(summary.high, 0.01)
        return KWLabel {
            VStack(alignment: .leading, spacing: 14) {
                KWLabelHead(text: T("value.byGame"))
                // Gestapelter Balken
                GeometryReader { proxy in
                    HStack(spacing: 2) {
                        ForEach(Array(groups.enumerated()), id: \.offset) { index, group in
                            Rectangle()
                                .fill(color(index))
                                .frame(width: max(proxy.size.width * group.high / total - 2, 2))
                        }
                    }
                    .clipShape(Capsule())
                }
                .frame(height: 6)
                .accessibilityHidden(true)
                ForEach(Array(groups.enumerated()), id: \.offset) { index, group in
                    HStack(spacing: 10) {
                        Circle().fill(color(index)).frame(width: 8, height: 8)
                        Text(group.game.title).font(theme.font(.subheadline, weight: .semibold))
                        Text(T("value.count", group.count)).font(theme.font(.caption)).foregroundStyle(.secondary)
                        Spacer()
                        Text(Valuation.listSumText(low: group.low, high: group.high)).font(KWStyle.price(15))
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    private func color(_ index: Int) -> Color {
        // Stufen der Akzentfarbe statt Schwarz (Blindtest 2 Nr. 3: keine dunklen Balken).
        [KWStyle.ac, KWStyle.ac.opacity(0.55), KWStyle.ac.opacity(0.3), KWStyle.ac.opacity(0.15)][index % 4]
    }

    private var topCards: some View {
        VStack(alignment: .leading, spacing: 10) {
            KWSectionTitle(T("value.top"))
            ForEach(Array(Valuation.topCards(cards).enumerated()), id: \.element.id) { index, card in
                NavigationLink { CardDetailView(card: card) } label: {
                    HStack(spacing: 12) {
                        Text("\(index + 1)")
                            .font(KWStyle.head(22, relativeTo: .title3))
                            .foregroundStyle(index == 0 ? KWStyle.fg : KWStyle.mute)
                            .frame(width: 24)
                        CardThumb(data: card.photo, game: card.gameKind, name: card.name, width: 36)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(card.name).font(theme.font(.subheadline, weight: .semibold)).lineLimit(1)
                            Text(card.setName).font(theme.font(.caption)).foregroundStyle(.secondary).lineLimit(1)
                        }
                        Spacer(minLength: 4)
                        PriceTag(basis: Valuation.basis(of: card), currency: Valuation.currency(of: card), font: .subheadline)
                    }
                    .padding(12)
                    .kwCard()
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var tradeList: some View {
        KWLabel {
            HStack(spacing: 14) {
                Image(systemName: "arrow.left.arrow.right").font(.title2).foregroundStyle(KWStyle.fg)
                VStack(alignment: .leading, spacing: 3) {
                    Text(T("value.trade.title", summary.forTradeCount)).font(theme.font(.headline, weight: .bold))
                    Text(T("value.trade.body", Valuation.sumText(low: summary.forTradeLow, high: summary.forTradeHigh))).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                }
            }
        }
    }

    private var roadmapSteps: [RoadmapStep] {
        let milestones = Valuation.milestones(cards)
        let firstOpen = milestones.firstIndex { !$0.reached }
        return milestones.enumerated().map { index, milestone in
            let state: RoadmapStep.Status = milestone.reached ? .done : (index == firstOpen ? .current : .upcoming)
            let action: (() -> Void)? = state == .current && ["first", "ten", "fifty"].contains(milestone.id) ? onScan : nil
            return RoadmapStep(
                id: milestone.id,
                title: T("road.\(milestone.id)"),
                detail: T("road.\(milestone.id).d"),
                state: state,
                actionTitle: action == nil ? nil : T("scan.button"),
                action: action
            )
        }
    }
}

/// Profil mit den gemeinsamen Einstellungen und den Einstellungen der App.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @AppStorage("kartenwert.gradingCost") private var gradingCost: Double = Valuation.gradingCost
    @AppStorage(AppLang.key) private var languageRaw = ""

    var body: some View {
        NavigationStack {
            // Profil im Grundstil (Bild 6-empfehlung): Abo als Beleg mit Abreißkante oben, dann die Einstellungen der App.
            // Der Abo-Block des Kerns (Käufe wiederherstellen, Abo verwalten) folgt danach; er ist nicht abwählbar.
            CoreSettingsView(layout: CoreSettingsLayout(order: [.app, .subscription, .privacy, .help, .legal]), onDeleteAllData: deleteAll) {
                Section {
                    SubscriptionReceipt()
                        .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 4, trailing: 0))
                        .listRowBackground(Color.clear)
                }
                // Eine gemeinsame Gruppe „App“ mit feinen Trennlinien statt einzelner Karten (Blindtest Claude Runde 6, Profil
                // Nr. 1–3): Grading-Kosten als normale Zeile mit Wert und Auswahl (10–200 € in 5-€-Schritten) statt Plus/Minus,
                // Sprache, „Fragen neu beantworten“.
                Section {
                    Picker(selection: $gradingCost) {
                        ForEach(gradingOptions, id: \.self) { value in
                            Text(Money.format(value)).tag(value)
                        }
                    } label: {
                        Text(T("profile.gradingCost"))
                    }
                    .pickerStyle(.menu)
                    .tint(KWStyle.mute)
                    Picker(T("profile.language"), selection: Binding(
                        get: { languageRaw },
                        set: { AppLang.set($0.isEmpty ? nil : $0); languageRaw = $0 }
                    )) {
                        Text(T("profile.language.system")).tag("")
                        ForEach(AppLang.codes, id: \.self) { code in
                            Text(AppLang.names[code] ?? code).tag(code)
                        }
                    }
                    .pickerStyle(.menu)
                    .tint(KWStyle.mute)
                    Button { OnboardingStore.reset() } label: {
                        HStack {
                            Text(T("profile.redo"))
                            Spacer(minLength: 8)
                            Image(systemName: "chevron.right")
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(KWStyle.mute)
                                .accessibilityHidden(true)
                        }
                        .foregroundStyle(KWStyle.fg)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                } header: {
                    sectionHeader(T("profile.app"))
                } footer: {
                    Text(T("profile.gradingCost.footer"))
                }
                Section {
                    Text(T("profile.sources.body")).font(.footnote).foregroundStyle(.secondary)
                } header: {
                    sectionHeader(T("profile.sources"))
                } footer: {
                    Text(T("profile.independent"))
                }
            }
            // Einheitlicher Grund #F6F7F9 wie auf allen anderen Bildschirmen (Blindtest 2 Nr. 8); die Liste des Kerns
            // zeichnet dann keinen eigenen Hintergrund.
            .scrollContentBackground(.hidden)
            .kwScreen()
            .navigationTitle(T("tab.profile"))
        }
    }

    /// Auswahl der Grading-Kosten: 10 bis 200 € in 5-€-Schritten (wie der frühere Plus/Minus-Regler). Ein gespeicherter
    /// Wert außerhalb der Schritte wird mit angeboten, damit die Auswahl ihn zeigt.
    static let gradingSteps: [Double] = Array(stride(from: 10.0, through: 200.0, by: 5.0))

    private var gradingOptions: [Double] {
        Self.gradingSteps.contains(gradingCost) ? Self.gradingSteps : (Self.gradingSteps + [gradingCost]).sorted()
    }

    /// Abschnittstitel in normaler Schreibweise (keine Großbuchstaben), 13 pt halbfett grau.
    private func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(KWStyle.body(13, weight: .semibold, relativeTo: .footnote))
            .foregroundStyle(KWStyle.mute)
            .textCase(nil)
    }

    private func deleteAll() {
        try? context.delete(model: CollectedCard.self)
        try? context.delete(model: CollectedCoin.self)
        try? context.save()
        badges.reset()
        gradingCost = Valuation.gradingCost
    }
}

/// Abo als Beleg (Grundstil „Grading-Etikett“, Bild 6-empfehlung): Plan und Preis groß, gestrichelte Linie, nächste Abbuchung,
/// „Gratis-Woche endet“ nur im Probezeitraum (abstimmung.md Nr. 4), „Kündigen“ als sichtbarer Text-Knopf, Abreißkante unten.
/// Angaben kommen direkt von StoreKit (Transaktion des Abos); der Kern bleibt unverändert.
struct SubscriptionReceipt: View {
    @Environment(CoreServices.self) private var core
    @State private var info: ReceiptInfo?
    @State private var showManage = false

    struct ReceiptInfo: Equatable {
        var productID: String
        /// Ende des laufenden Zeitraums (= nächste Abbuchung bzw. Ende der Gratis-Woche).
        var periodEnd: Date?
        var isTrial: Bool
        var willRenew: Bool
    }

    private var isYearly: Bool { info?.productID == core.purchases.config.yearlyID }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Ohne „kein Wochenabo“ daneben (Blindtest Claude Runde 4: negativer Hinweis).
            KWLabelHead(text: T("receipt.head"))
            if core.purchases.isPremium {
                premiumBody
            } else {
                freeBody
            }
        }
        .foregroundStyle(KWStyle.fg)
        .padding(16)
        .background { ReceiptShape().fill(KWStyle.card) }
        .shadow(color: .black.opacity(0.04), radius: 1.5, x: 0, y: 1)
        .manageSubscriptionsSheet(isPresented: $showManage)
        .task(id: core.purchases.isPremium) { await load() }
    }

    private var planTitle: String {
        guard info != nil else { return T("receipt.premium") }
        return isYearly ? T("receipt.yearly") : T("receipt.monthly")
    }

    @ViewBuilder
    private var premiumBody: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(planTitle)
                .font(KWStyle.head(22, relativeTo: .title2))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Spacer(minLength: 8)
            if info != nil, let price = (isYearly ? core.purchases.yearly : core.purchases.monthly)?.displayPrice {
                Text(price).font(KWStyle.head(22, relativeTo: .title2)).monospacedDigit()
            }
        }
        KWHairline()
        if let info, let end = info.periodEnd {
            if info.isTrial {
                row(T("receipt.trialEnds"), end)
            }
            row(info.willRenew ? T("receipt.next") : T("receipt.ends"), end)
        }
        if info != nil, core.purchases.config.monthlyID != nil {
            // Planwechsel und Kündigen laufen über Apples Abo-Verwaltung.
            Button(isYearly ? T("receipt.toMonthly") : T("receipt.toYearly")) { showManage = true }
                .buttonStyle(.kwOutline)
        }
        // Kündigen: sichtbar, aber nicht gleich gewichtet (abstimmung.md Nr. 4); öffnet Apples Abo-Verwaltung.
        Button(T("receipt.cancel")) { showManage = true }
            .font(KWStyle.body(15, weight: .bold, relativeTo: .subheadline))
            .underline()
            .foregroundStyle(KWStyle.fg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .buttonStyle(.plain)
    }

    @ViewBuilder
    private var freeBody: some View {
        Text(T("receipt.free"))
            .font(KWStyle.head(22, relativeTo: .title2))
        KWHairline()
        if core.gate.freeScans > 0 {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(T("receipt.freeLeft"))
                        .font(KWStyle.body(15, relativeTo: .subheadline))
                    Spacer()
                    Text(T("receipt.freeLeft.value", core.gate.freeScansLeft, core.gate.freeScans))
                        .font(KWStyle.body(15, weight: .bold, relativeTo: .subheadline))
                        .monospacedDigit()
                }
                // Gratis-Zähler als feine Leiste im Akzent (Blindtest Claude Runde 5, Profil Nr. 3).
                KWProgressBar(fraction: Double(core.gate.freeScansLeft) / Double(max(core.gate.freeScans, 1)))
            }
        }
        // Zeile mit Pfeil, fast schwarz statt Akzent-Link, 44 pt Tippfläche (Blindtest Claude Runde 4 Nr. 1).
        Button {
            core.isPaywallPresented = true
        } label: {
            HStack(spacing: 8) {
                Text(T("receipt.getPremium"))
                    .font(KWStyle.body(17, weight: .semibold, relativeTo: .headline))
                Spacer(minLength: 8)
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(KWStyle.mute)
                    .accessibilityHidden(true)
            }
            .foregroundStyle(KWStyle.fg)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func row(_ title: String, _ date: Date) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title).font(KWStyle.body(15, relativeTo: .subheadline))
            Spacer(minLength: 8)
            Text(date.formatted(date: .numeric, time: .omitted))
                .font(KWStyle.body(15, weight: .bold, relativeTo: .subheadline))
                .monospacedDigit()
        }
        .accessibilityElement(children: .combine)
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
                willRenew: true
            )
        }
        if var current = found,
           let product = core.purchases.products.first(where: { $0.id == current.productID }),
           let statuses = try? await product.subscription?.status {
            for status in statuses {
                if case .verified(let renewal) = status.renewalInfo, renewal.currentProductID == current.productID {
                    current.willRenew = renewal.willAutoRenew
                }
            }
            found = current
        }
        info = found
    }

    /// Probezeitraum: die laufende Transaktion ist das Einführungsangebot (bei Kartenwert nur die Gratis-Woche).
    private static func isTrial(_ transaction: StoreKit.Transaction) -> Bool {
        transaction.offerType == .introductory
    }
}
