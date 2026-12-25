import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis nach dem Foto: die Karte mit vier Strichen am Rand, Name, Preis mit Quelle oder „Preis unbekannt“, Zustand.
/// Nach dem Ablegen rutscht sie sichtbar in ihre Tasche.
struct CardResultView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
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
    @State private var cut: CardCut?
    @State private var guides: CenteringGuides?
    @Query private var allCards: [CollectedCard]
    @State private var saved: CollectedCard?
    @State private var showDetail = false
    @State private var showEdit = false
    @State private var confirmDiscard = false
    @State private var inspected: InspectionPart?

    init(image: UIImage, analysis: CardAnalysis, isDemo: Bool, onRetake: @escaping () -> Void, onDone: @escaping (Bool) -> Void) {
        self.image = image
        self.isDemo = isDemo
        self.onRetake = onRetake
        self.onDone = onDone
        _analysis = State(initialValue: isDemo ? ScreenshotSupport.localized(analysis) : analysis)
        _confirmed = State(initialValue: Confidence(analysis.identificationConfidence) != .low)
    }

    private var currency: String { analysis.price.normalized.currency }
    private var basis: Valuation.PriceBasis { Valuation.basis(live: live, currency: currency, confirmed: confirmed) }
    private var picture: UIImage { cut?.card ?? image }

    var body: some View {
        NavigationStack {
            page
                .navigationTitle(analysis.isUsable && !confirmed ? T("choose.navTitle") : "")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        KWBarButton(symbol: "xmark", label: T("common.close")) {
                            if saved == nil, analysis.isUsable, !isDemo { confirmDiscard = true } else { onDone(saved != nil) }
                        }
                    }
                }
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
                .navigationDestination(item: $inspected) { part in
                    InspectionPage(image: picture, name: analysis.card.name, isCut: cut != nil, corners: cut?.corners ?? [],
                                   condition: analysis.condition, guides: guides, part: part, onMeasure: { guides = $0 }) { EmptyView() }
                }
                .sheet(isPresented: $showEdit) {
                    CardEditSheet(analysis: analysis) { apply($0) }
                }
        }
        .tint(KWStyle.fg)
        .task { await prepare() }
        .task(id: LookupKey(card: analysis.card, confirmed: confirmed)) { await loadLive() }
    }

    private struct LookupKey: Equatable {
        var card: CardFacts
        var confirmed: Bool
    }

    @ViewBuilder
    private var page: some View {
        if !analysis.isUsable {
            NothingFound(title: T("result.none.title"), message: analysis.note.isEmpty ? T("result.none.body") : analysis.note, onRetake: onRetake)
        } else if let saved {
            filed(saved)
        } else if confirmed {
            result
        } else {
            EditionPage(options: EditionOption.cards(analysis, onConfirm: { confirm(nil) }, onChoose: { confirm($0) }),
                        photo: picture, onFix: { showEdit = true })
        }
    }

    private func prepare() async {
        #if DEBUG
        if ScreenshotSupport.isShotScan {
            // Bildschirmfotos zeigen immer dieselbe Beispielkarte, auch wenn der Simulator keine Kanten findet.
            cut = ScreenshotSupport.demoCut
            if ScreenshotSupport.showsCorrection { showEdit = true }
            if ScreenshotSupport.showsFiled {
                saved = (try? context.fetch(FetchDescriptor<CollectedCard>()))?.first { $0.name == analysis.card.name }
            }
            return
        }
        #endif
        cut = await CardCutout.cut(image)
    }

    private var result: some View {
        KWPage(top: 0) {
            KWFirstScreen(sizes: [196, 182, 168, 154, 140, 124, 110, 96], next: "more") { width in first(width) }
            more.id("more")
        } dock: {
            Button(T("result.add")) { save() }.buttonStyle(.kwFilled)
        }
    }

    /// Karte, Preis und die vier Noten: alles, was ohne Rollen zu sehen ist.
    @ViewBuilder
    private func first(_ width: CGFloat) -> some View {
        CardHeader(image: picture, name: analysis.card.name, parts: analysis.card.parts, guides: guides, width: width,
                   onEdit: { showEdit = true }, onPicture: { inspected = .surface })
        PriceBlock(basis: basis, currency: currency, isLoading: isLoading, isWorn: !analysis.condition.isLikeNew,
                   unknownText: UnknownPrice.text(analysis))
            .padding(.top, 10)
        if analysis.authenticity.concerns { AuthenticityNote(authenticity: analysis.authenticity).padding(.top, 16) }
        KWHairline().padding(.top, 16).padding(.bottom, 14)
        conditionTitle
        InspectionScores(condition: analysis.condition, guides: guides) { inspected = $0 }.padding(.top, 8)
        if typeSize.isAccessibilitySize {
            Button(T("fix.title")) { showEdit = true }.buttonStyle(.kwLink).padding(.top, 12)
        }
    }

    private var conditionTitle: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(T("result.conditionLine", analysis.condition.word)).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline)).fixedSize()
                Spacer(minLength: 0)
                Text(T("result.conditionNote")).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute).fixedSize()
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(T("result.conditionLine", analysis.condition.word)).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline))
                Text(T("result.conditionNote")).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    /// Alles Weitere folgt beim Rollen.
    @ViewBuilder
    private var more: some View {
        VStack(alignment: .leading, spacing: 18) {
            ConditionNotes(condition: analysis.condition)
            KWHairline()
            PriceNotes(basis: basis, currency: currency, quantity: quantity, languageCaveat: Valuation.languageCaveat(analysis.card))
            if let url = Valuation.soldItemsURL(analysis) { SoldItemsLink(title: T("sold.cards"), url: url).padding(.vertical, -10) }
            Stepper(value: $quantity, in: 1...99) {
                Text(T("result.quantity", quantity)).font(KWStyle.body(17)).monospacedDigit()
            }
            let others = Valuation.otherCards(analysis)
            if !others.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    KWSectionTitle(TN("pile.title", others.count))
                    ForEach(Array(others.enumerated()), id: \.offset) { _, card in
                        Text(card.label).font(KWStyle.body(15, relativeTo: .subheadline))
                    }
                    Text(T("pile.hint")).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            if !Valuation.remark(analysis.note).isEmpty { small(Valuation.remark(analysis.note)) }
            if isDemo { small(T("result.demo")) }
        }
        .padding(.top, 18)
    }

    private func small(_ text: String) -> some View {
        Text(text).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute).fixedSize(horizontal: false, vertical: true)
    }

    private func filed(_ card: CollectedCard) -> some View {
        KWPage(top: 8) {
            FiledMoment(card: card, cards: allCards.contains { $0.id == card.id } ? allCards : allCards + [card])
        } dock: {
            KWButtonPair {
                Button(T("result.open")) { showDetail = true }.buttonStyle(.kwSoft)
            } second: {
                Button(T("result.next"), action: onRetake).buttonStyle(.kwFilled)
            }
        }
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
        card.largePhoto = (cut?.card).flatMap { ImagePrep.resized($0, maxSide: 1_400).jpegData(compressionQuality: 0.8) }
        card.cornerPhotos = (cut?.corners ?? []).compactMap { $0.jpegData(compressionQuality: 0.85) }
        card.centering = guides
        if let live, confirmed { card.apply(live) } else { card.marketTriedAt = triedAt }
        context.insert(card)
        try? context.save()
        withAnimation { saved = card }
        let all = (try? context.fetch(FetchDescriptor<CollectedCard>())) ?? []
        Achievements.evaluate(cards: all, badges: badges)
    }
}

/// Auf dem Foto war keine Karte oder Münze zu erkennen.
struct NothingFound: View {
    let title: String
    let message: String
    let onRetake: () -> Void

    var body: some View {
        KWPage(top: 120) {
            VStack(spacing: 12) {
                Text(title).font(KWStyle.head(30)).tracking(-0.6).accessibilityAddTraits(.isHeader)
                Text(message).font(KWStyle.body(17)).foregroundStyle(KWStyle.mute)
                Text(T("result.none.free")).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
        } dock: {
            Button(T("result.none.retake"), action: onRetake).buttonStyle(.kwFilled)
        }
    }
}
