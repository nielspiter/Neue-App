import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis nach dem Foto: welche Karte, welcher Zustand, was sie wert ist, lohnt sich Grading.
/// Sammler erfassen oft viele Karten am Stück: nach dem Ablegen ist der nächste Schritt "Nächste Karte".
struct CardResultView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges

    let image: UIImage
    let analysis: CardAnalysis
    let isDemo: Bool
    let onRetake: () -> Void
    /// Dieselben Fotos mit Korrekturen neu auswerten (Kern: `ScanResult.reanalyze`).
    var canReanalyze: Bool = false
    var onCorrect: ([String: String]) -> Void = { _ in }
    /// Schließen; `true`, wenn die Karte abgelegt wurde.
    let onDone: (Bool) -> Void

    @State private var quantity = 1
    @State private var live: LiveQuote?
    @State private var loadingLive = false
    @State private var saved: CollectedCard?
    @State private var showDetail = false
    @State private var showCorrection = false

    private var currency: String { analysis.price.normalized.currency }
    private var supportsLive: Bool { !isDemo && LivePrices.isSupported(analysis.card, currency: currency) }
    private var unitValue: Double { Valuation.unitValue(analysis: analysis, live: live) }
    private var unitRange: (low: Double, high: Double) { Valuation.unitRange(analysis: analysis, live: live) }

    var body: some View {
        NavigationStack {
            Group {
                if analysis.isUsable {
                    content
                } else {
                    notRecognised
                }
            }
            .screenBackground()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { onDone(saved != nil) }
                }
            }
            .navigationDestination(isPresented: $showDetail) {
                if let saved { CardDetailView(card: saved) }
            }
            .sheet(isPresented: $showCorrection) {
                CorrectionSheet(title: T("fix.title"), fields: [
                    CorrectionField(label: T("fix.name"), value: analysis.card.name),
                    CorrectionField(label: T("fix.set"), placeholder: T("fix.set.ph"), value: analysis.card.setName),
                    CorrectionField(label: T("fix.number"), placeholder: "125/197", value: analysis.card.number),
                    CorrectionField(label: T("fix.variant"), placeholder: T("fix.variant.ph"), value: analysis.card.variant),
                    CorrectionField(label: T("fix.language"), placeholder: T("fix.language.ph"), value: analysis.card.language),
                    CorrectionField(label: T("fix.condition"), placeholder: T("fix.condition.ph"), value: analysis.condition.title)
                ]) { changes in
                    onCorrect(changes)
                }
            }
        }
        .task { await loadLive() }
    }

    private var notRecognised: some View {
        VStack(spacing: 16) {
            Spacer()
            HoloCard(image: image, width: 150, shine: false)
            Text(T("result.none.title")).font(theme.heading(.title2)).multilineTextAlignment(.center)
            Text(analysis.note.isEmpty ? T("result.none.body") : analysis.note)
                .font(theme.font(.body)).foregroundStyle(.secondary).multilineTextAlignment(.center)
            Text(T("result.none.free")).font(theme.font(.footnote)).foregroundStyle(.secondary)
            Spacer()
            Button(T("result.none.retake"), action: onRetake).buttonStyle(.primary)
        }
        .padding(28)
    }

    private var content: some View {
        ScrollView {
            VStack(spacing: 20) {
                HoloCard(image: image, width: 210)
                    .padding(.top, 8)
                identity
                if canReanalyze { alternativesAndFix }
                TierCard(tier: Valuation.tier(unitValue))
                valueCard
                let others = Valuation.otherCards(analysis)
                if !others.isEmpty {
                    OtherCardsCard(others: others, mainValue: unitValue, currency: currency)
                }
                ConditionCard(condition: analysis.condition)
                GradingCard(analysis: analysis, live: live)
                if analysis.authenticity.concerns { AuthenticityCard(authenticity: analysis.authenticity) }
                VStack(alignment: .leading, spacing: 10) {
                    SectionHeader(T("result.markets"))
                    MarketComparison(
                        quotes: orderedMarkets,
                        currency: currency,
                        searchQuery: analysis.bestSearchQuery,
                        recommended: analysis.bestMarket
                    )
                }
                if !analysis.careTips.isEmpty { CareTipsCard(tips: analysis.careTips) }
                VStack(alignment: .leading, spacing: 8) {
                    if !analysis.note.isEmpty {
                        Label(analysis.note, systemImage: "info.circle")
                            .font(theme.font(.footnote)).foregroundStyle(.secondary)
                    }
                    if isDemo { DemoPill() }
                    Text(T("result.disclaimer")).font(theme.font(.caption)).foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) { actionBar }
    }

    private var identity: some View {
        VStack(spacing: 8) {
            Text(analysis.card.name)
                .font(theme.heading(.title))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Text(setLine)
                .font(theme.font(.subheadline, weight: .medium))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            FlowLayout(spacing: 6) {
                ForEach(chips, id: \.self) { Chip($0) }
            }
            ConfidenceBadge(Confidence(analysis.identificationConfidence), reason: T("result.idConfidence"), style: .dots)
            if analysis.identificationConfidence == "low" {
                Label(T("result.unsure"), systemImage: "questionmark.circle")
                    .font(theme.font(.footnote)).foregroundStyle(.orange)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var setLine: String {
        [analysis.card.setName, analysis.card.number.isEmpty ? "" : "#\(analysis.card.number)", analysis.card.year]
            .filter { !$0.isEmpty }.joined(separator: " · ")
    }

    private var chips: [String] {
        [analysis.card.gameKind.title, analysis.card.rarity, analysis.card.variant, analysis.card.language].filter { !$0.isEmpty }
    }

    private var orderedMarkets: [MarketQuote] {
        analysis.markets.sorted { lhs, rhs in
            let lhsBest = lhs.marketplace == analysis.bestMarket, rhsBest = rhs.marketplace == analysis.bestMarket
            if lhsBest != rhsBest { return lhsBest }
            return lhs.typical > rhs.typical
        }
    }

    private var valueCard: some View {
        Card(padding: 20) {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("result.value")).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
                    // Die Spanne ist die Hauptaussage, nicht eine scheingenaue Einzelzahl.
                    Text(EstimateRange.text(low: unitRange.low, high: unitRange.high) { Money.format($0, currency: currency, cents: $0 < 10) })
                        .font(.system(size: 40, weight: .heavy, design: theme.fontDesign))
                        .foregroundStyle(theme.gradient)
                        .minimumScaleFactor(0.6)
                        .lineLimit(1)
                    Text(T("result.value.likely", valueText(unitValue, currency: currency)))
                        .font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
                }
                PriceRangeBar(estimate: analysis.price, selected: min(max(unitValue, analysis.price.normalized.low), analysis.price.normalized.high))
                Divider()
                LivePriceRow(quote: live, isLoading: loadingLive, isSupported: supportsLive) {
                    Task { await loadLive() }
                }
                if live != nil, let caveat = Valuation.liveCaveat(for: analysis.card) {
                    Label(caveat, systemImage: "info.circle")
                        .font(theme.font(.caption)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if let live {
                    SourceNote(.verified, source: live.source, asOf: live.fetchedAt)
                } else {
                    SourceNote(.estimated)
                }
            }
        }
    }

    /// Bei unsicherer Erkennung: andere mögliche Ausgaben zum Antippen, sonst Angaben selbst korrigieren (Soll P1, P6).
    private var alternativesAndFix: some View {
        VStack(alignment: .leading, spacing: 8) {
            let candidates = (analysis.alternatives ?? []).filter { !$0.label.isEmpty }.prefix(3)
            if !candidates.isEmpty {
                Text(T("fix.maybe")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                ForEach(Array(candidates), id: \.self) { candidate in
                    Button {
                        Haptics.tap()
                        onCorrect([T("fix.card"): candidate.label])
                    } label: {
                        HStack {
                            Image(systemName: "rectangle.portrait.on.rectangle.portrait")
                            Text(candidate.label).multilineTextAlignment(.leading)
                            Spacer(minLength: 4)
                            Image(systemName: "arrow.triangle.2.circlepath")
                        }
                        .font(theme.font(.subheadline))
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(theme.accent.opacity(0.08), in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
            Button {
                showCorrection = true
            } label: {
                Label(T("fix.button"), systemImage: "pencil")
                    .font(theme.font(.subheadline, weight: .semibold))
            }
            .tint(theme.accent)
            .frame(maxWidth: .infinity)
        }
    }

    @ViewBuilder
    private var actionBar: some View {
        VStack(spacing: 10) {
            if saved == nil {
                HStack(spacing: 12) {
                    Stepper(value: $quantity, in: 1...99) {
                        Text(T("result.quantity", quantity)).font(theme.font(.subheadline, weight: .semibold)).monospacedDigit()
                    }
                }
                Button {
                    save()
                } label: {
                    Label(T("result.add"), systemImage: "plus.rectangle.on.rectangle")
                }
                .buttonStyle(.primary)
            } else {
                Label(T("result.added", quantity), systemImage: "checkmark.circle.fill")
                    .font(theme.font(.subheadline, weight: .bold))
                    .foregroundStyle(theme.accent)
                HStack(spacing: 10) {
                    Button(T("result.open")) { showDetail = true }
                        .buttonStyle(.secondary)
                    Button {
                        onRetake()
                    } label: {
                        Label(T("result.next"), systemImage: "camera.viewfinder")
                    }
                    .buttonStyle(.primary)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(.bar)
        .animation(.spring(response: 0.35, dampingFraction: 0.85), value: saved != nil)
    }

    private func loadLive() async {
        guard supportsLive, !loadingLive else { return }
        loadingLive = true
        let quote = await LivePrices.fetch(for: analysis.card, currency: currency)
        withAnimation(.spring) {
            if let quote { live = quote }
            loadingLive = false
        }
        if let quote, let saved {
            saved.apply(quote)
            try? context.save()
        }
    }

    /// Legt die Karte in den Ordner.
    private func save() {
        Haptics.success()
        let card = CollectedCard(analysis: analysis, photo: ImagePrep.thumbnailJPEG(image))
        card.quantity = quantity
        if let live { card.apply(live) }
        context.insert(card)
        try? context.save()
        withAnimation { saved = card }
        let all = (try? context.fetch(FetchDescriptor<CollectedCard>())) ?? []
        Achievements.evaluate(cards: all, badges: badges)
    }
}
