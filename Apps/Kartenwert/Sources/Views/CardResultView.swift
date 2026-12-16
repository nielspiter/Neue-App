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
            .kwScreen()
            // Echter Titel, solange die Ausgabe offen ist (Blindtest Claude Runde 4, Ausgabe Nr. 2).
            .navigationTitle(analysis.isUsable && !isConfirmed ? T("choose.navTitle") : "")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) { onDone(saved != nil) }
                }
            }
            // Leisten-Knöpfe neutral; der Akzent steht nur, wo er ausdrücklich gesetzt ist (Blindtest Claude Runde 5 Nr. 2).
            .tint(KWStyle.fg)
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
            Button(T("result.none.retake"), action: onRetake).buttonStyle(.kwFilled)
        }
        .padding(28)
    }

    private var content: some View {
        GeometryReader { proxy in
            ScrollView {
                VStack(spacing: 16) {
                    if !isConfirmed {
                        // Ausgabe-Schritt (Blindtest Claude Runde 4, Ausgabe): nur Überschrift, dein Foto und Frage für Frage.
                        // Seltenheit, Zustand, Preis und „In die Sammlung“ erst nach der Bestätigung (Messlatte Nr. 37).
                        IdentityConfirmCard(
                            analysis: analysis,
                            onConfirm: { withAnimation(.spring) { confirmed = true } },
                            onChoose: chooseAction,
                            onFix: fixAction,
                            photo: image
                        )
                        if isDemo {
                            DemoPill().frame(maxWidth: .infinity, alignment: .leading)
                        }
                    } else {
                        confirmedContent
                    }
                }
                // Ausgabe-Schritt füllt den Bildschirm, damit die Antworten unten in der Daumenzone stehen (Blindtest Claude
                // Runde 5, Ausgabe Nr. 3); bei großer Schrift wird einfach gescrollt.
                .frame(minHeight: isConfirmed ? nil : max(proxy.size.height - 32, 0), alignment: .top)
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
        }
        .safeAreaInset(edge: .bottom) {
            if isConfirmed { actionBar }
        }
    }

    /// Ergebnis nach der Bestätigung (Blindtest Claude Runde 3 Nr. 2 und 5): Etikett mit Bild, Name, Ausgabe, Sprache → gleich
    /// darunter der Preis (44 pt leicht) mit einem Urteil-Satz und einem Hinweis → Seltenheit → Rest. Keine Urteil-Kapsel.
    @ViewBuilder
    private var confirmedContent: some View {
        header
        PriceBlock(basis: basis, analysis: analysis, quantity: quantity, isLoading: loadingLive, supportsLive: supportsLive,
                   onRefresh: { Task { await loadLive() } }, showsConditionCells: true,
                   tier: Valuation.tier(of: basis, analysis: analysis))
        if !rarityText.isEmpty {
            KWLabel {
                RarityMeter(fraction: Valuation.rarityFraction(rarity: analysis.card.rarity, variant: analysis.card.variant),
                            caption: rarityText)
                    .foregroundStyle(KWStyle.fg)
            }
        }
        if canReanalyze { alternativesAndFix }
        let others = Valuation.otherCards(analysis)
        if !others.isEmpty {
            OtherCardsCard(others: others, mainBasis: basis, currency: currency)
        }
        ConditionCard(condition: analysis.condition)
        GradingCard(analysis: analysis, live: live, basis: basis)
        if analysis.authenticity.concerns { AuthenticityCard(authenticity: analysis.authenticity) }
        // Gruppe: höchstens zehn Bausteine je Ebene.
        Group {
            VStack(alignment: .leading, spacing: 10) {
                KWSectionTitle(T("result.markets"))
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
            if !analysis.careTips.isEmpty { CareTipsCard(tips: analysis.careTips) }
            VStack(alignment: .leading, spacing: 8) {
                if !analysis.note.isEmpty {
                    Label(analysis.note, systemImage: "info.circle")
                        .font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
                }
                if isDemo { DemoPill() }
                // Höchstens ein Hinweis je Bildschirm: bei Schätzungen steht er schon in der Preiskarte.
                if !basis.isEstimate {
                    KWCaveat(text: T("caveat.short"), details: [
                        T("result.disclaimer"),
                        soldURL != nil ? T("sold.footnote") : ""
                    ])
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var soldURL: URL? { Valuation.soldItemsURL(analysis) }

    /// Ergebnis-Moment (Blindtest Claude Runde 5 Nr. 1, Runde 6 Nr. 2): dein Foto oben (höchstens 200 pt hoch), darunter
    /// Name, eine Unterzeile (Set · Nummer · Jahr) und eine Zeile kleiner Abzeichen (Variante, Seltenheit, „Deutsch ▾“,
    /// Sicherheit) statt vieler Textzeilen; gleich danach der Wert als Held (`PriceBlock`), ohne Scrollen sichtbar.
    private var header: some View {
        VStack(alignment: .leading, spacing: 14) {
            ResultHeroPhoto(image: image)
            VStack(alignment: .leading, spacing: 6) {
                Text(analysis.card.name)
                    .font(KWStyle.head(28, relativeTo: .title))
                    .lineLimit(3)
                    .minimumScaleFactor(0.8)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(subLine)
                    .font(KWStyle.body(15, relativeTo: .subheadline))
                    .foregroundStyle(KWStyle.mute)
                    .fixedSize(horizontal: false, vertical: true)
                KWFlowLayout(spacing: 6) {
                    ForEach(chipTexts, id: \.self) { text in
                        KWChip(text: text)
                    }
                    languageChip
                    KWConfidenceChip(confidence: Confidence(analysis.identificationConfidence))
                }
                .padding(.top, 4)
            }
            .padding(.horizontal, 4)
        }
        .foregroundStyle(KWStyle.fg)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// „Pokémon-Karte · Glutflammen · 125/197 · 2023“: Art der Karte und Ausgabe in einer grauen Zeile.
    private var subLine: String {
        ([T("result.kind.card", analysis.card.gameKind.title)] + [setLine]).filter { !$0.isEmpty }.joined(separator: " · ")
    }

    /// Abzeichen aus Variante und Seltenheit („Holo“, „Rare“), ohne doppelte Einträge.
    private var chipTexts: [String] {
        var seen = Set<String>()
        return [analysis.card.variant, analysis.card.rarity]
            .flatMap { $0.components(separatedBy: " · ") }
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty && seen.insert($0.lowercased()).inserted }
    }

    /// Sprache als Abzeichen „Deutsch ▾“: Antippen öffnet wie bisher die Korrektur (Sprache der Ausgabe sichtbar und wählbar,
    /// LEITBILD.md Abschnitt 3); ohne Neuauswertung nur Anzeige.
    @ViewBuilder
    private var languageChip: some View {
        let language = analysis.card.language.trimmingCharacters(in: .whitespaces)
        let text = language.isEmpty ? T("result.language.unknown") : language
        if canReanalyze {
            Button {
                showCorrection = true
            } label: {
                KWChip(text: text, accent: true, trailingSymbol: "chevron.down")
            }
            .buttonStyle(.plain)
            .accessibilityLabel(text)
            .accessibilityHint(T("result.language.change"))
        } else {
            KWChip(text: text)
        }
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
        [analysis.card.setName, analysis.card.number, analysis.card.year]
            .filter { !$0.isEmpty }.joined(separator: " · ")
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
                Text(T("fix.maybe")).font(KWStyle.body(13, weight: .bold, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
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
                        .font(KWStyle.body(15, relativeTo: .subheadline))
                        .foregroundStyle(KWStyle.fg)
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .kwCard()
                    }
                    .buttonStyle(.plain)
                }
            }
            Button {
                showCorrection = true
            } label: {
                Label(T("fix.button"), systemImage: "pencil")
                    .font(KWStyle.body(15, weight: .bold, relativeTo: .subheadline))
            }
            .tint(KWStyle.fg)
            .frame(maxWidth: .infinity)
        }
    }

    /// Unten nur ein Hauptknopf „In die Sammlung“; „Echte Verkäufe ansehen“ steht als Textlink in der Preiskarte.
    @ViewBuilder
    private var actionBar: some View {
        VStack(spacing: 10) {
            if saved == nil {
                Stepper(value: $quantity, in: 1...99) {
                    Text(T("result.quantity", quantity))
                        .font(KWStyle.body(15, weight: .bold, relativeTo: .subheadline))
                        .monospacedDigit()
                }
                Button {
                    save()
                } label: {
                    Label(T("result.add"), systemImage: "plus")
                }
                .buttonStyle(.kwFilled)
            } else {
                Label(T("result.added", quantity), systemImage: "checkmark.circle.fill")
                    .font(KWStyle.body(15, weight: .bold, relativeTo: .subheadline))
                    .foregroundStyle(KWStyle.fg)
                KWButtonPair {
                    Button(T("result.open")) { showDetail = true }
                        .buttonStyle(.kwOutline)
                } second: {
                    Button {
                        onRetake()
                    } label: {
                        Label(T("result.next"), systemImage: "viewfinder")
                    }
                    .buttonStyle(.kwFilled)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background {
            VStack(spacing: 0) {
                Rectangle().fill(KWStyle.line).frame(height: KWStyle.hairline)
                KWStyle.bg
            }
            .ignoresSafeArea(edges: .bottom)
        }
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
