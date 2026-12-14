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
    /// Unsichere Erkennung bleibt offen, bis der Nutzer bestätigt oder eine andere Ausgabe wählt (Gutachten Nr. 6).
    @State private var confirmed: Bool?

    private var currency: String { analysis.price.normalized.currency }
    private var supportsLive: Bool { !isDemo && isConfirmed && LivePrices.isSupported(analysis.card, currency: currency) }
    private var isConfirmed: Bool { confirmed ?? (Confidence(analysis.identificationConfidence) != .low) }
    private var basis: Valuation.PriceBasis { Valuation.basis(analysis: analysis, live: live, confirmed: isConfirmed) }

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
        .onChange(of: confirmed) { _, _ in
            Task { await loadLive() }
        }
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
            VStack(spacing: 16) {
                // Ergebnis A1 (Entwurf): Urteil-Band ganz oben, dann Name und Ausgabe, Sprache, Seltenheit, Wert.
                if let tier = Valuation.tier(of: basis, analysis: analysis) {
                    VerdictBand(tier: tier, sentence: tier.tip, presumed: !basis.isProven)
                }
                header
                languageLine
                if !rarityText.isEmpty {
                    let fraction = Valuation.rarityFraction(rarity: analysis.card.rarity, variant: analysis.card.variant)
                    RarityMeter(fraction: fraction, caption: rarityText)
                }
                if !isConfirmed {
                    IdentityConfirmCard(
                        analysis: analysis,
                        onConfirm: { withAnimation(.spring) { confirmed = true } },
                        onChoose: chooseAction,
                        onFix: fixAction
                    )
                }
                // Antwort auf die Frage der App gleich oben: Preis mit Herkunft, dann das Urteil für Laien.
                PriceBlock(basis: basis, analysis: analysis, quantity: quantity, isLoading: loadingLive, supportsLive: supportsLive) {
                    Task { await loadLive() }
                }
                if isConfirmed { SoldItemsButton(url: Valuation.soldItemsURL(analysis)) }
                if isConfirmed && canReanalyze { alternativesAndFix }
                let others = Valuation.otherCards(analysis)
                if !others.isEmpty {
                    OtherCardsCard(others: others, mainBasis: basis, currency: currency)
                }
                ConditionCard(condition: analysis.condition)
                if isConfirmed { GradingCard(analysis: analysis, live: live, basis: basis) }
                if analysis.authenticity.concerns { AuthenticityCard(authenticity: analysis.authenticity) }
                if isConfirmed {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionHeader(T("result.markets"))
                        if basis.isEstimate {
                            MarketComparison(
                                quotes: orderedMarkets,
                                currency: currency,
                                searchQuery: analysis.bestSearchQuery,
                                recommended: analysis.bestMarket
                            )
                        } else {
                            MarketLinks(analysis: analysis)
                        }
                    }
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

    /// Kartenfoto klein neben Name und Set; die Sicherheit bezieht sich sichtbar auf die Erkennung, nicht auf den Preis.
    private var header: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 92, height: 92 / cardAspect)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay { RoundedRectangle(cornerRadius: 8, style: .continuous).strokeBorder(.white.opacity(0.4), lineWidth: 1) }
                .shadow(color: .black.opacity(0.2), radius: 8, y: 4)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 5) {
                Text(analysis.card.gameKind.title.uppercased())
                    .font(theme.font(.caption, weight: .bold)).tracking(1.1).foregroundStyle(theme.accent)
                Text(analysis.card.name)
                    .font(theme.heading(.title2))
                    .fixedSize(horizontal: false, vertical: true)
                if !setLine.isEmpty {
                    Text(setLine)
                        .font(theme.font(.subheadline, weight: .medium))
                        .foregroundStyle(.secondary)
                }
                FlowLayout(spacing: 6) {
                    ForEach(chips, id: \.self) { Chip($0) }
                }
                ConfidenceBadge(Confidence(analysis.identificationConfidence), reason: T("result.idConfidence"), style: .dots)
            }
            Spacer(minLength: 0)
        }
        .padding(.top, 8)
    }

    /// „Deutsch · ändern“: Sprache der Ausgabe sichtbar und wählbar (größte Lücke der Nische, LEITBILD.md Abschnitt 3).
    @ViewBuilder
    private var languageLine: some View {
        let language = analysis.card.language.trimmingCharacters(in: .whitespaces)
        HStack(spacing: 8) {
            Image(systemName: "globe").foregroundStyle(theme.accent)
            Text(language.isEmpty ? T("result.language.unknown") : language)
                .font(theme.font(.subheadline, weight: .semibold))
            if canReanalyze {
                Text("·").foregroundStyle(.secondary)
                Button(T("result.language.change")) { showCorrection = true }
                    .font(theme.font(.subheadline, weight: .semibold))
                    .tint(theme.accent)
            }
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Beschriftung des Seltenheits-Reglers: gedruckte Seltenheit, sonst leer (dann kein Regler).
    private var rarityText: String {
        let printed = [analysis.card.rarity, analysis.card.variant].filter { !$0.isEmpty }.joined(separator: " · ")
        return printed
    }

    /// Andere Ausgabe antippen: mit dieser Angabe neu auswerten (nur wenn das möglich ist).
    private var chooseAction: ((CardCandidate) -> Void)? {
        guard canReanalyze else { return nil }
        let correct = onCorrect
        return { candidate in correct([T("fix.card"): candidate.label]) }
    }

    private var fixAction: (() -> Void)? {
        guard canReanalyze else { return nil }
        return { showCorrection = true }
    }

    private var setLine: String {
        [analysis.card.setName, analysis.card.number.isEmpty ? "" : "#\(analysis.card.number)", analysis.card.year]
            .filter { !$0.isEmpty }.joined(separator: " · ")
    }

    private var chips: [String] {
        [analysis.card.rarity, analysis.card.variant, analysis.card.language].filter { !$0.isEmpty }
    }

    private var orderedMarkets: [MarketQuote] {
        analysis.markets.sorted { lhs, rhs in
            let lhsBest = lhs.marketplace == analysis.bestMarket, rhsBest = rhs.marketplace == analysis.bestMarket
            if lhsBest != rhsBest { return lhsBest }
            return lhs.typical > rhs.typical
        }
    }

    /// Bei mittlerer Sicherheit: andere mögliche Ausgaben zum Antippen, sonst Angaben selbst korrigieren (Soll P1, P6).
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
        if let quote, let saved, saved.identityConfirmed {
            saved.apply(quote)
            try? context.save()
        }
    }

    /// Legt die Karte in den Ordner.
    private func save() {
        Haptics.success()
        let card = CollectedCard(analysis: analysis, photo: ImagePrep.thumbnailJPEG(image))
        card.quantity = quantity
        card.identityConfirmed = isConfirmed
        if let live, isConfirmed { card.apply(live) }
        context.insert(card)
        try? context.save()
        withAnimation { saved = card }
        let all = (try? context.fetch(FetchDescriptor<CollectedCard>())) ?? []
        Achievements.evaluate(cards: all, badges: badges)
    }
}
