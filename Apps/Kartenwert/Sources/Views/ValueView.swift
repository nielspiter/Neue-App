import SwiftUI
import SwiftData
import PhotoCore

/// Wert der Sammlung: Gesamtwert, Gewinn gegenüber dem Kaufpreis, Wert je Karten-Art, Top-Karten,
/// Tauschliste, Sammler-Fahrplan und Abzeichen.
struct ValueView: View {
    @Environment(\.theme) private var theme
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \CollectedCard.createdAt) private var cards: [CollectedCard]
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
                        ValueHistoryCard(cards: cards)
                        byGame
                        topCards
                        if summary.forTradeCount > 0 { tradeList }
                    }
                    SectionHeader(T("value.roadmap"))
                    RoadmapView(steps: roadmapSteps)
                    SectionHeader(T("value.badges"), trailing: "\(badges.unlocked.count)/\(badges.all.count)")
                    Card { BadgeGrid(store: badges) }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 100)
            }
            .screenBackground()
            .navigationTitle(T("tab.value"))
        }
    }

    private var totals: some View {
        HStack(spacing: 10) {
            StatTile(value: Valuation.sumText(low: summary.low, high: summary.high), label: T("value.total"), systemImage: "eurosign.circle.fill")
            StatTile(value: "\(summary.cardCount)", label: T("value.cards"), systemImage: "rectangle.portrait.on.rectangle.portrait.fill")
            if summary.hasPurchases {
                // Kaufpreis gegen heutigen Wert: immer „etwa“, weil der Zustands-Abschlag ein Richtwert ist (Gutachten Nr. 9).
                let mid = (summary.gainLow + summary.gainHigh) / 2
                StatTile(value: gainText, label: T("value.gain"),
                         systemImage: mid >= 0 ? "arrow.up.right.circle.fill" : "arrow.down.right.circle.fill")
            } else {
                StatTile(value: "\(summary.provenCount)", label: T("value.provenCount"), systemImage: "checkmark.seal.fill")
            }
        }
    }

    private var gainText: String {
        let low = summary.gainLow, high = summary.gainHigh
        func signed(_ value: Double) -> String { (value >= 0 ? "+" : "−") + Money.format(abs(value)) }
        if abs(high - low) < 0.005 { return T("approx") + " " + signed(low) }
        return T("approx") + " " + signed(low) + " … " + signed(high)
    }

    private var byGame: some View {
        let groups = Valuation.valueByGame(cards)
        let total = max(summary.high, 0.01)
        return Card {
            VStack(alignment: .leading, spacing: 14) {
                Text(T("value.byGame")).font(theme.font(.subheadline, weight: .bold)).foregroundStyle(.secondary)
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
                .frame(height: 14)
                .accessibilityHidden(true)
                ForEach(Array(groups.enumerated()), id: \.offset) { index, group in
                    HStack(spacing: 10) {
                        Circle().fill(color(index)).frame(width: 10, height: 10)
                        Text(group.game.title).font(theme.font(.subheadline, weight: .semibold))
                        Text(T("value.count", group.count)).font(theme.font(.caption)).foregroundStyle(.secondary)
                        Spacer()
                        Text(Valuation.sumText(low: group.low, high: group.high)).font(theme.font(.subheadline, weight: .bold)).monospacedDigit()
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    private func color(_ index: Int) -> Color {
        [theme.accent, theme.accentSecondary, AppRecipe.gold, .pink, .purple, .orange, .gray][index % 7]
    }

    private var topCards: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("value.top"))
            ForEach(Array(Valuation.topCards(cards).enumerated()), id: \.element.id) { index, card in
                NavigationLink { CardDetailView(card: card) } label: {
                    HStack(spacing: 12) {
                        Text("\(index + 1)")
                            .font(.system(size: 20, weight: .heavy, design: theme.fontDesign))
                            .foregroundStyle(index == 0 ? AppRecipe.gold : .secondary)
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
                    .cardSurface()
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var tradeList: some View {
        Card {
            HStack(spacing: 14) {
                Image(systemName: "arrow.left.arrow.right.circle.fill").font(.title).foregroundStyle(theme.accent)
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
            // Profil A3 (Entwurf): Abo-Karte oben (Plan, nächste Abbuchung, Kündigen), dann die Einstellungen der App.
            CoreSettingsView(layout: CoreSettingsLayout(order: [.subscription, .app, .privacy, .help, .legal]), onDeleteAllData: deleteAll) {
                Section {
                    Stepper(value: $gradingCost, in: 10...200, step: 5) {
                        HStack {
                            Text(T("profile.gradingCost"))
                            Spacer()
                            Text(Money.format(gradingCost)).foregroundStyle(.secondary).monospacedDigit()
                        }
                    }
                    Button(T("profile.redo")) { OnboardingStore.reset() }
                } header: {
                    Text(T("profile.collection"))
                } footer: {
                    Text(T("profile.gradingCost.footer"))
                }
                // Sprachauswahl in der App (SOLL.md 14.12.2026 04:40): „Wie das iPhone“ + acht Sprachen, sofort wirksam.
                Section {
                    Picker(T("profile.language"), selection: Binding(
                        get: { languageRaw },
                        set: { AppLang.set($0.isEmpty ? nil : $0); languageRaw = $0 }
                    )) {
                        Text(T("profile.language.system")).tag("")
                        ForEach(AppLang.codes, id: \.self) { code in
                            Text(AppLang.names[code] ?? code).tag(code)
                        }
                    }
                } footer: {
                    Text(T("profile.language.footer"))
                }
                Section {
                    Text(T("profile.sources.body")).font(.footnote).foregroundStyle(.secondary)
                } header: {
                    Text(T("profile.sources"))
                } footer: {
                    Text(T("profile.independent"))
                }
            }
            .navigationTitle(T("tab.profile"))
        }
    }

    private func deleteAll() {
        try? context.delete(model: CollectedCard.self)
        try? context.delete(model: CollectedCoin.self)
        try? context.save()
        badges.reset()
        gradingCost = Valuation.gradingCost
    }
}
