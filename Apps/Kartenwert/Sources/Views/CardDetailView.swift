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
    @State private var ownText = ""
    @State private var showListing = false
    @State private var showFix = false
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
        .kwScreen()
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
            ownText = card.ownPrice > 0 ? card.ownPrice.formatted(.number.precision(.fractionLength(0...2))) : ""
        }
        .sheet(isPresented: $showListing) { SingleListingSheet(card: card) }
        .sheet(isPresented: $showFix) {
            if let analysis = card.analysis {
                CorrectionSheet(title: T("fix.title"), fields: [
                    CorrectionField(label: T("fix.name"), value: analysis.card.name),
                    CorrectionField(label: T("fix.set"), placeholder: T("fix.set.ph"), value: analysis.card.setName),
                    CorrectionField(label: T("fix.number"), placeholder: "125/197", value: analysis.card.number),
                    CorrectionField(label: T("fix.variant"), placeholder: T("fix.variant.ph"), value: analysis.card.variant)
                ], allowsFreeText: false) { changes in
                    applyFix(changes)
                }
            }
        }
        .task {
            if Valuation.isStale(card.marketCheckedAt) { await refresh() }
        }
    }

    private func content(_ analysis: CardAnalysis) -> some View {
        let currency = analysis.price.normalized.currency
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

                if !card.identityConfirmed {
                    IdentityConfirmCard(
                        analysis: analysis,
                        onConfirm: {
                            card.identityConfirmed = true
                            save()
                            Task { await refresh() }
                        },
                        onChoose: { candidate in
                            card.choose(candidate)
                            save()
                            Task { await refresh() }
                        },
                        onFix: { showFix = true }
                    )
                }
                PriceBlock(basis: basis, analysis: analysis, quantity: card.quantity, isLoading: loadingLive,
                           supportsLive: card.identityConfirmed && LivePrices.isSupported(analysis.card, currency: currency)) {
                    Task { await refresh() }
                }
                if card.purchasePrice > 0, let range = basis.range {
                    gainLine(range: range, currency: currency)
                }
                if card.identityConfirmed, !isMarket { ownPriceCard(currency: currency) }
                if card.identityConfirmed {
                    Button {
                        showListing = true
                    } label: {
                        Label(T("listing.button"), systemImage: "tag.fill")
                    }
                    .buttonStyle(.kwFilled)
                }

                myCopy(currency: currency)
                ConditionCard(condition: analysis.condition)
                if card.identityConfirmed { GradingCard(analysis: analysis, live: card.liveQuote, basis: basis) }
                if analysis.authenticity.concerns { AuthenticityCard(authenticity: analysis.authenticity) }
                VStack(alignment: .leading, spacing: 10) {
                    SectionHeader(T("result.markets"))
                    if basis.isEstimate {
                        MarketComparison(quotes: analysis.markets, currency: currency,
                                         searchQuery: analysis.bestSearchQuery, recommended: analysis.bestMarket)
                    } else {
                        MarketLinks(analysis: analysis)
                    }
                }
                if !analysis.careTips.isEmpty { CareTipsCard(tips: analysis.careTips) }
                Text(T("detail.added", card.createdAt.formatted(date: .abbreviated, time: .omitted)))
                    .font(theme.font(.caption)).foregroundStyle(.secondary)
                // Höchstens ein Hinweis: bei Schätzungen steht er schon in der Preiskarte (Blindtest Claude Runde 3 Nr. 1).
                if !basis.isEstimate {
                    KWCaveat(text: T("caveat.short"), details: [T("result.disclaimer"), basis != .open ? T("sold.footnote") : ""])
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 30)
        }
    }

    private var basis: Valuation.PriceBasis { Valuation.basis(of: card) }

    private var isMarket: Bool {
        if case .market = basis { return true }
        return false
    }

    /// Gewinn oder Verlust seit Kauf. Immer „etwa“: der Zustands-Abschlag ist ein Richtwert (Gutachten Nr. 9).
    private func gainLine(range: (low: Double, high: Double), currency: String) -> some View {
        let low = range.low - card.purchasePrice, high = range.high - card.purchasePrice
        let mid = (low + high) / 2
        let amount = abs(high - low) < 0.005
            ? valueText(abs(low), currency: currency)
            : Valuation.rangeText(min(abs(low), abs(high)), max(abs(low), abs(high)), currency: currency)
        return Label(mid >= 0 ? T("detail.gain", amount) : T("detail.loss", amount),
                     systemImage: mid >= 0 ? "arrow.up.right" : "arrow.down.right")
            .font(theme.font(.subheadline, weight: .semibold))
            .foregroundStyle(mid >= 0 ? theme.accent : .orange)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Eigener Preis, z. B. aus verkauften Artikeln: macht eine Karte ohne Marktpreis belegt.
    private func ownPriceCard(currency: String) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("own.title")).font(theme.font(.subheadline, weight: .bold)).foregroundStyle(theme.accent)
                HStack {
                    Text(T("own.label"))
                    Spacer()
                    TextField(T("own.placeholder"), text: $ownText)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .focused($editingPrice)
                        .frame(maxWidth: 120)
                        .onChange(of: ownText) { _, text in
                            let value = max(Double(text.replacingOccurrences(of: ",", with: ".")) ?? 0, 0)
                            guard abs(value - card.ownPrice) > 0.001 else { return }
                            card.ownPrice = value
                            card.ownPriceAt = value > 0 ? .now : nil
                            save()
                        }
                    Text(currency == "EUR" ? "€" : currency).foregroundStyle(.secondary)
                }
                Text(T("own.hint")).font(theme.font(.caption)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .font(theme.font(.subheadline))
        }
    }

    /// Angaben von Hand korrigiert: übernehmen wie eine gewählte Ausgabe (alte Schätzung gilt nicht mehr).
    private func applyFix(_ changes: [String: String]) {
        guard let analysis = card.analysis else { return }
        let candidate = CardCandidate(
            name: changes[T("fix.name")] ?? analysis.card.name,
            setName: changes[T("fix.set")] ?? analysis.card.setName,
            number: changes[T("fix.number")] ?? analysis.card.number,
            variant: changes[T("fix.variant")] ?? analysis.card.variant
        )
        card.choose(candidate)
        save()
        Task { await refresh() }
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
        guard !loadingLive, card.identityConfirmed, let analysis = card.analysis,
              LivePrices.isSupported(analysis.card, currency: analysis.price.normalized.currency) else { return }
        loadingLive = true
        _ = await PriceRefresher.refresh(card, context: context)
        loadingLive = false
    }
}
