import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis nach dem Foto: die Karte groß, direkt darunter der Preis mit Quelle oder „Preis unbekannt“. Alles Weitere
/// (Zustand, Grading, Verkaufen) steht in der abgelegten Karte.
struct CardResultView: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges

    let image: UIImage
    let isDemo: Bool
    let onRetake: () -> Void
    /// Schließen; `true`, wenn die Karte abgelegt wurde.
    let onDone: (Bool) -> Void

    @State private var analysis: CardAnalysis
    @State private var confirmed: Bool
    @State private var quantity = 1
    @State private var live: LiveQuote?
    @State private var triedAt: Date?
    @State private var isLoading = false
    @State private var cutout: UIImage?
    @State private var saved: CollectedCard?
    @State private var showDetail = false
    @State private var showEdit = false
    @State private var confirmDiscard = false

    init(image: UIImage, analysis: CardAnalysis, isDemo: Bool, onRetake: @escaping () -> Void, onDone: @escaping (Bool) -> Void) {
        self.image = image
        self.isDemo = isDemo
        self.onRetake = onRetake
        self.onDone = onDone
        _analysis = State(initialValue: analysis)
        _confirmed = State(initialValue: Confidence(analysis.identificationConfidence) != .low && !ScreenshotSupport.showsChoice)
    }

    private var currency: String { analysis.price.normalized.currency }
    private var basis: Valuation.PriceBasis { Valuation.basis(live: live, currency: currency, confirmed: confirmed) }
    private var picture: UIImage { cutout ?? image }

    var body: some View {
        NavigationStack {
            Group {
                if analysis.isUsable { content } else { notRecognised }
            }
            .kwScreen()
            .navigationTitle(analysis.isUsable && !confirmed ? T("choose.navTitle") : "")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) {
                        if saved == nil, analysis.isUsable, !isDemo { confirmDiscard = true } else { onDone(saved != nil) }
                    }
                }
            }
            .tint(KWStyle.fg)
            .confirmationDialog(T("result.discard.title"), isPresented: $confirmDiscard, titleVisibility: .visible) {
                Button(T("result.add")) {
                    save()
                    onDone(true)
                }
                Button(T("result.discard"), role: .destructive) { onDone(false) }
            }
            .navigationDestination(isPresented: $showDetail) {
                if let saved {
                    CardDetailView(card: saved) {
                        // Aus der Ansicht heraus entfernt: Dieses Ergebnis ist damit erledigt.
                        self.saved = nil
                        onDone(false)
                    }
                }
            }
            .sheet(isPresented: $showEdit) {
                CardEditSheet(analysis: analysis) { apply($0) }
            }
        }
        .task {
            cutout = await CardCutout.cut(image)
            if ScreenshotSupport.showsCorrection { showEdit = true }
        }
        .task(id: LookupKey(card: analysis.card, confirmed: confirmed)) { await loadLive() }
    }

    private struct LookupKey: Equatable {
        var card: CardFacts
        var confirmed: Bool
    }

    private var notRecognised: some View {
        VStack(spacing: 16) {
            Spacer()
            Text(T("result.none.title")).font(KWStyle.head(24, relativeTo: .title2))
            Text(analysis.note.isEmpty ? T("result.none.body") : analysis.note)
                .font(KWStyle.body(16, relativeTo: .body)).foregroundStyle(KWStyle.mute)
            Text(T("result.none.free")).font(KWStyle.body(14, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
            Spacer()
            Button(T("result.none.retake"), action: onRetake).buttonStyle(.kwFilled)
        }
        .multilineTextAlignment(.center)
        .foregroundStyle(KWStyle.fg)
        .padding(28)
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                CardPicture(image: picture, width: confirmed ? 220 : 150)
                    .frame(maxWidth: .infinity)
                if confirmed {
                    PriceBlock(basis: basis, currency: currency, quantity: quantity, isLoading: isLoading,
                               soldURL: Valuation.soldItemsURL(analysis),
                               caveat: Valuation.marketCaveat(card: analysis.card, condition: analysis.condition),
                               unknownText: UnknownPrice.text(analysis))
                    facts
                } else {
                    Text(analysis.card.name).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                    EditionPicker(options: EditionOption.cards(analysis, onConfirm: { confirm(nil) }, onChoose: { confirm($0) })) { showEdit = true }
                }
                if isDemo {
                    Text(T("result.demo")).font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
                }
            }
            .foregroundStyle(KWStyle.fg)
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) {
            if confirmed { actionBar }
        }
    }

    @ViewBuilder
    private var facts: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(analysis.card.name).font(KWStyle.head(24, relativeTo: .title2)).accessibilityAddTraits(.isHeader)
            Text(analysis.card.line).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
            Text(T("result.conditionLine", analysis.condition.title))
                .font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
            if saved == nil {
                Button { showEdit = true } label: {
                    Text(T("fix.button"))
                        .font(KWStyle.body(15, weight: .semibold, relativeTo: .subheadline))
                        .foregroundStyle(KWStyle.ac)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        if analysis.authenticity.concerns { AuthenticityNote(authenticity: analysis.authenticity) }
        let others = Valuation.otherCards(analysis)
        if !others.isEmpty {
            KWSectionTitle(TN("pile.title", others.count))
            VStack(alignment: .leading, spacing: 8) {
                ForEach(Array(others.enumerated()), id: \.offset) { _, card in
                    Text(card.label).font(KWStyle.body(15, relativeTo: .subheadline))
                }
                Text(T("pile.hint")).font(KWStyle.body(14, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        if !Valuation.remark(analysis.note).isEmpty {
            Text(Valuation.remark(analysis.note)).font(KWStyle.body(14, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var actionBar: some View {
        VStack(spacing: 10) {
            if saved == nil {
                Stepper(value: $quantity, in: 1...99) {
                    Text(T("result.quantity", quantity)).font(KWStyle.body(16, relativeTo: .body)).monospacedDigit()
                }
                Button(T("result.add")) { save() }.buttonStyle(.kwFilled)
            } else {
                Label(T("result.added"), systemImage: "checkmark")
                    .font(KWStyle.body(15, weight: .semibold, relativeTo: .subheadline))
                KWButtonPair {
                    Button(T("result.open")) { showDetail = true }.buttonStyle(.kwOutline)
                } second: {
                    Button(T("result.next"), action: onRetake).buttonStyle(.kwFilled)
                }
            }
        }
        .foregroundStyle(KWStyle.fg)
        .kwBottomBar()
    }

    private func confirm(_ candidate: CardCandidate?) {
        withAnimation {
            if let candidate { analysis = analysis.choosing(candidate) }
            confirmed = true
        }
    }

    private func apply(_ changed: CardAnalysis) {
        withAnimation {
            analysis = changed
            confirmed = true
        }
    }

    private func loadLive() async {
        guard confirmed, saved == nil else { return }
        live = nil
        triedAt = nil
        // Eine abgebrochene Abfrage (Angaben geändert) lässt keinen Ladekreis stehen.
        isLoading = false
        if isDemo {
            live = ScreenshotSupport.demoQuote
            return
        }
        guard LivePrices.isSupported(analysis.card, currency: currency) else { return }
        isLoading = true
        let quote = await LivePrices.fetch(for: analysis.card, currency: currency)
        guard !Task.isCancelled else { return }
        isLoading = false
        live = quote
        triedAt = .now
        // Schon abgelegt, während die Antwort unterwegs war.
        if let saved, saved.modelContext != nil {
            if let quote { saved.apply(quote) } else { saved.marketTriedAt = triedAt }
            try? context.save()
        }
    }

    private func save() {
        guard saved == nil else { return }
        Haptics.success()
        let card = CollectedCard(analysis: analysis, photo: ImagePrep.thumbnailJPEG(picture))
        card.quantity = quantity
        card.identityConfirmed = confirmed
        if let live, confirmed { card.apply(live) } else { card.marketTriedAt = triedAt }
        context.insert(card)
        try? context.save()
        withAnimation { saved = card }
        let all = (try? context.fetch(FetchDescriptor<CollectedCard>())) ?? []
        Achievements.evaluate(cards: all, badges: badges)
    }
}

/// Karte in voller Größe im Ergebnis.
struct CardPicture: View {
    let image: UIImage
    let width: CGFloat

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: width * 0.05, style: .continuous)
        Image(uiImage: image)
            .resizable()
            .scaledToFill()
            .frame(width: width, height: width / cardAspect)
            .clipShape(shape)
            .overlay { shape.strokeBorder(KWStyle.pocket, lineWidth: 1) }
            .accessibilityLabel(T("choose.photo"))
    }
}

extension View {
    /// Leiste am unteren Rand: undurchsichtig mit feiner Linie, damit nichts durchscheint.
    func kwBottomBar() -> some View {
        padding(.horizontal, 20)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(KWStyle.bg.ignoresSafeArea(edges: .bottom))
            .overlay(alignment: .top) { KWHairline() }
    }
}
