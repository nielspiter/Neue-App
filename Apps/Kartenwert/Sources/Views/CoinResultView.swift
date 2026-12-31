import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis nach dem Münzfoto.
struct CoinResultView: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges

    let image: UIImage
    let isDemo: Bool
    let onRetake: () -> Void
    let onDone: (Bool) -> Void

    @State private var analysis: CoinAnalysis
    @State private var confirmed: Bool
    @State private var quantity = 1
    @State private var saved: CollectedCoin?
    @State private var showDetail = false
    @State private var showEdit = false
    @State private var confirmDiscard = false

    init(image: UIImage, analysis: CoinAnalysis, isDemo: Bool, onRetake: @escaping () -> Void, onDone: @escaping (Bool) -> Void) {
        self.image = image
        self.isDemo = isDemo
        self.onRetake = onRetake
        self.onDone = onDone
        _analysis = State(initialValue: isDemo ? ScreenshotSupport.localized(analysis) : analysis)
        _confirmed = State(initialValue: analysis.isSure)
    }

    private var currency: String { analysis.price.normalized.currency }

    var body: some View {
        NavigationStack {
            page
                .navigationTitle(analysis.isUsable && !confirmed ? T("coin.choose.navTitle") : "")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        KWBarButton(symbol: "xmark", label: T("common.close")) {
                            if saved == nil, analysis.isUsable, !isDemo { confirmDiscard = true } else { onDone(saved != nil) }
                        }
                    }
                }
                .confirmationDialog(T("coin.discard.title"), isPresented: $confirmDiscard, titleVisibility: .visible) {
                    Button(T("result.add")) {
                        if save() { onDone(true) }
                    }
                    Button(T("result.discard"), role: .destructive) { onDone(false) }
                }
                .navigationDestination(isPresented: $showDetail) {
                    if let saved {
                        CoinDetailView(coin: saved) {
                            self.saved = nil
                            onDone(false)
                        }
                    }
                }
                .sheet(isPresented: $showEdit) {
                    CoinEditSheet(analysis: analysis) { changed in
                        withAnimation {
                            analysis = confirmed ? changed : changed.confirmed()
                            confirmed = true
                        }
                    }
                }
        }
        .tint(KWStyle.fg)
    }

    @ViewBuilder
    private var page: some View {
        if !analysis.isUsable {
            NothingFound(title: T("coin.none.title"), message: Valuation.remark(analysis.note).isEmpty ? T("coin.none.body") : analysis.note, onRetake: onRetake)
        } else if let saved {
            filed(saved)
        } else if confirmed {
            result
        } else {
            EditionPage(options: EditionOption.coins(analysis, onConfirm: { confirm(nil) }, onChoose: { confirm($0) }),
                        photo: image, isCoin: true, confidence: Confidence(analysis.identificationConfidence), onFix: { showEdit = true })
        }
    }

    private var sure: (confidence: Confidence, isOwn: Bool) {
        (Confidence(analysis.identificationConfidence), analysis.confirmedByUser == true)
    }

    private var result: some View {
        KWPage(top: 0) {
            KWFirstScreen(sizes: CoinHeader.sizes, next: "more") { size in
                CoinHeader(image: image, analysis: analysis, size: size) { showEdit = true }
                if SureLine.isUrgent(sure) { SureLine(confidence: sure.confidence, isOwn: sure.isOwn) }
                PriceBlock(basis: .unknown, currency: currency, unknownText: UnknownPrice.text(analysis)).padding(.top, 12)
                if let url = CoinValuation.soldItemsURL(analysis) { SoldItemsLink(title: T("sold.coins"), url: url) }
                CoinFactsSection(analysis: analysis, image: image).padding(.top, 6)
            }
            VStack(alignment: .leading, spacing: 18) {
                CoinPhotoNotes(analysis: analysis)
                if !SureLine.isUrgent(sure) { SureLine(confidence: sure.confidence, isOwn: sure.isOwn) }
                Stepper(value: $quantity, in: 1...99) {
                    Text(T("result.quantity", quantity)).font(KWStyle.body(17)).monospacedDigit().kwCounts(quantity)
                }
                let note = Valuation.remark(analysis.note, of: analysis.coin)
                if !note.isEmpty { small(note) }
                if isDemo { small(T("result.demo")) }
            }
            .padding(.top, 18)
            .id("more")
        } dock: {
            Button(T("result.add")) { save() }.buttonStyle(.kwFilled)
        }
    }

    private func small(_ text: String) -> some View {
        Text(text).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute).fixedSize(horizontal: false, vertical: true)
    }

    private func filed(_ coin: CollectedCoin) -> some View {
        KWPage(top: 8) {
            VStack(spacing: 0) {
                Text(T("result.added")).font(KWStyle.head(30)).tracking(-0.6).accessibilityAddTraits(.isHeader)
                CoinFace(image: image, size: 236).kwShade().padding(.vertical, 48).accessibilityHidden(true)
                Text(coin.name).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline))
                Text(PriceWords.short(coin.priceBasis, currency: coin.currencyCode)).font(KWStyle.body(17)).foregroundStyle(KWStyle.mute)
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
        } dock: {
            KWButtonPair {
                Button(T("result.open")) { showDetail = true }.buttonStyle(.kwSoft)
            } second: {
                Button(T("coin.next"), action: onRetake).buttonStyle(.kwFilled)
            }
        }
    }

    private func confirm(_ candidate: CoinCandidate?) {
        withAnimation {
            analysis = candidate.map { analysis.choosing($0) } ?? analysis.confirmed()
            confirmed = true
        }
    }

    /// `false`: nicht abgelegt. Dann bleibt die Seite stehen, das Foto ist nicht verloren.
    @discardableResult
    private func save() -> Bool {
        guard saved == nil, !isDemo else { return false }
        let coin = CollectedCoin(analysis: analysis, photo: ImagePrep.thumbnailJPEG(image))
        coin.quantity = quantity
        coin.identityConfirmed = confirmed
        guard SaveTrouble.insert(coin, into: context) else { return false }
        Haptics.success()
        withAnimation { saved = coin }
        let cards = (try? context.fetch(FetchDescriptor<CollectedCard>())) ?? []
        Achievements.evaluate(cards: cards, coins: [coin], badges: badges)
        return true
    }
}
