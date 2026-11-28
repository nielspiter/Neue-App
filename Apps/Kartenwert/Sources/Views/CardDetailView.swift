import SwiftUI
import SwiftData
import PhotoCore

/// Eine Karte im Ordner: Wert (mit aktuellem Marktpreis), Zustand, eigene Angaben, Grading und Verkaufsorte.
struct CardDetailView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @Bindable var card: CollectedCard

    @State private var loadingLive = false
    @State private var confirmDelete = false
    @State private var purchaseText = ""
    @FocusState private var editingPrice: Bool

    static let storages = ["binder", "sleeve", "toploader", "graded"]

    var body: some View {
        Group {
            if let analysis = card.analysis {
                content(analysis)
            } else {
                EmptyStateView(systemImage: "questionmark.circle", title: T("detail.broken.title"), message: T("detail.broken.body"))
            }
        }
        .screenBackground()
        .navigationTitle(card.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    Haptics.tick()
                    card.isFavorite.toggle()
                    try? context.save()
                } label: {
                    Image(systemName: card.isFavorite ? "star.fill" : "star")
                        .foregroundStyle(card.isFavorite ? AppRecipe.gold : theme.accent)
                }
                .accessibilityLabel(card.isFavorite ? T("detail.unfavorite") : T("detail.favorite"))
            }
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button(role: .destructive) { confirmDelete = true } label: { Label(T("detail.delete"), systemImage: "trash") }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
                .accessibilityLabel(T("detail.more"))
            }
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button(T("common.done")) { editingPrice = false }
            }
        }
        .confirmationDialog(T("detail.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("detail.delete"), role: .destructive) {
                context.delete(card)
                try? context.save()
                dismiss()
            }
        }
        .onAppear {
            purchaseText = card.purchasePrice > 0 ? card.purchasePrice.formatted(.number.precision(.fractionLength(0...2))) : ""
        }
        .task {
            if Valuation.isStale(card.marketCheckedAt) { await refresh() }
        }
    }

    private func content(_ analysis: CardAnalysis) -> some View {
        let currency = analysis.price.normalized.currency
        let unit = Valuation.unitValue(of: card)
        return ScrollView {
            VStack(spacing: 18) {
                HStack(alignment: .top, spacing: 16) {
                    CardThumb(data: card.photo, game: card.gameKind, name: card.name, width: 118)
                        .shadow(color: .black.opacity(0.2), radius: 10, y: 6)
                    VStack(alignment: .leading, spacing: 6) {
                        Text(card.gameKind.title.uppercased())
                            .font(theme.font(.caption, weight: .bold)).tracking(1.1).foregroundStyle(theme.accent)
                        Text(card.name).font(theme.heading(.title2)).fixedSize(horizontal: false, vertical: true)
                        Text([analysis.card.setName, analysis.card.number.isEmpty ? "" : "#\(analysis.card.number)"].filter { !$0.isEmpty }.joined(separator: " · "))
                            .font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        FlowLayout(spacing: 6) {
                            ForEach([analysis.card.rarity, analysis.card.variant, analysis.card.language].filter { !$0.isEmpty }, id: \.self) { Chip($0) }
                        }
                    }
                    Spacer(minLength: 0)
                }
                .padding(.top, 8)

                Card(padding: 20) {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack(alignment: .firstTextBaseline) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(T("detail.value")).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
                                Text(valueText(unit, currency: currency))
                                    .font(.system(size: 44, weight: .heavy, design: theme.fontDesign))
                                    .monospacedDigit()
                                    .foregroundStyle(theme.gradient)
                                    .contentTransition(.numericText())
                            }
                            Spacer()
                            if card.quantity > 1 {
                                VStack(alignment: .trailing, spacing: 2) {
                                    Text(T("detail.total", card.quantity)).font(theme.font(.caption)).foregroundStyle(.secondary)
                                    Text(valueText(unit * Double(card.quantity), currency: currency))
                                        .font(theme.font(.headline, weight: .bold)).monospacedDigit()
                                }
                            }
                        }
                        if card.purchasePrice > 0 {
                            let diff = unit - card.purchasePrice
                            Label(diff >= 0 ? T("detail.gain", valueText(diff, currency: currency)) : T("detail.loss", valueText(-diff, currency: currency)),
                                  systemImage: diff >= 0 ? "arrow.up.right" : "arrow.down.right")
                                .font(theme.font(.subheadline, weight: .semibold))
                                .foregroundStyle(diff >= 0 ? theme.accent : .orange)
                        }
                        Divider()
                        LivePriceRow(quote: card.liveQuote, isLoading: loadingLive,
                                     isSupported: LivePrices.isSupported(analysis.card, currency: currency)) {
                            Task { await refresh() }
                        }
                        if card.liveQuote != nil {
                            Text(T("detail.liveNote", analysis.condition.short)).font(theme.font(.caption)).foregroundStyle(.secondary)
                        }
                    }
                }

                myCopy(currency: currency)
                ConditionCard(condition: analysis.condition)
                GradingCard(analysis: analysis, live: card.liveQuote)
                if analysis.authenticity.concerns { AuthenticityCard(authenticity: analysis.authenticity) }
                VStack(alignment: .leading, spacing: 10) {
                    SectionHeader(T("result.markets"))
                    MarketComparison(quotes: analysis.markets, currency: currency,
                                     searchQuery: analysis.bestSearchQuery, recommended: analysis.bestMarket)
                }
                if !analysis.careTips.isEmpty { CareTipsCard(tips: analysis.careTips) }
                Text(T("detail.added", card.createdAt.formatted(date: .abbreviated, time: .omitted)))
                    .font(theme.font(.caption)).foregroundStyle(.secondary)
                Text(T("result.disclaimer")).font(theme.font(.caption)).foregroundStyle(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 30)
        }
    }

    /// Eigene Angaben: Anzahl, Kaufpreis, Aufbewahrung, zum Tauschen/Verkaufen.
    private func myCopy(currency: String) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 14) {
                Text(T("detail.mine")).font(theme.font(.subheadline, weight: .bold)).foregroundStyle(theme.accent)
                Stepper(value: Binding(get: { card.quantity }, set: { card.quantity = $0; save() }), in: 1...999) {
                    HStack {
                        Text(T("detail.quantity"))
                        Spacer()
                        Text("\(card.quantity)").monospacedDigit().foregroundStyle(.secondary)
                    }
                }
                HStack {
                    Text(T("detail.paid"))
                    Spacer()
                    TextField(T("detail.paid.placeholder"), text: $purchaseText)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .focused($editingPrice)
                        .frame(maxWidth: 120)
                        .onChange(of: purchaseText) { _, text in
                            let normalized = text.replacingOccurrences(of: ",", with: ".")
                            card.purchasePrice = max(Double(normalized) ?? 0, 0)
                            save()
                        }
                    Text(currency == "EUR" ? "€" : currency).foregroundStyle(.secondary)
                }
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("detail.storage"))
                    Picker(T("detail.storage"), selection: Binding(get: { card.storage }, set: { card.storage = $0; save() })) {
                        ForEach(Self.storages, id: \.self) { Text(T("storage.\($0)")).tag($0) }
                    }
                    .pickerStyle(.segmented)
                }
                Toggle(T("detail.forTrade"), isOn: Binding(get: { card.forTrade }, set: { card.forTrade = $0; save() }))
                    .tint(theme.accent)
            }
            .font(theme.font(.subheadline))
        }
    }

    private func save() {
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<CollectedCard>())) ?? []
        Achievements.evaluate(cards: all, badges: badges)
    }

    private func refresh() async {
        guard !loadingLive, let analysis = card.analysis,
              LivePrices.isSupported(analysis.card, currency: analysis.price.normalized.currency) else { return }
        loadingLive = true
        _ = await PriceRefresher.refresh(card, context: context)
        loadingLive = false
    }
}
