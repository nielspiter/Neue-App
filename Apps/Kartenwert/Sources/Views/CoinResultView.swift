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
        _confirmed = State(initialValue: Confidence(analysis.identificationConfidence) != .low && !ScreenshotSupport.showsChoice)
    }

    private var currency: String { analysis.price.normalized.currency }

    var body: some View {
        NavigationStack {
            Group {
                if analysis.isUsable { content } else { notRecognised }
            }
            .kwScreen()
            .navigationTitle(analysis.isUsable && !confirmed ? T("coin.choose.navTitle") : "")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("common.close")) {
                        if saved == nil, analysis.isUsable, !isDemo { confirmDiscard = true } else { onDone(saved != nil) }
                    }
                }
            }
            .tint(KWStyle.fg)
            .confirmationDialog(T("coin.discard.title"), isPresented: $confirmDiscard, titleVisibility: .visible) {
                Button(T("result.add")) {
                    save()
                    onDone(true)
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
                        analysis = changed
                        confirmed = true
                    }
                }
            }
        }
    }

    private var notRecognised: some View {
        VStack(spacing: 16) {
            Spacer()
            Text(T("coin.none.title")).font(KWStyle.head(24, relativeTo: .title2))
            Text(analysis.note.isEmpty ? T("coin.none.body") : analysis.note)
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
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: confirmed ? 210 : 150, height: confirmed ? 210 : 150)
                    .clipShape(Circle())
                    .overlay { Circle().strokeBorder(KWStyle.pocket, lineWidth: 1) }
                    .coinRing()
                    .frame(maxWidth: .infinity)
                    .accessibilityLabel(T("choose.photo"))
                if confirmed {
                    PriceBlock(basis: .unknown, currency: currency, soldURL: CoinValuation.soldItemsURL(analysis), unknownText: UnknownPrice.text(analysis))
                    VStack(alignment: .leading, spacing: 4) {
                        CoinHeading(analysis: analysis)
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
                    CoinFactsSection(analysis: analysis)
                    if !Valuation.remark(analysis.note).isEmpty {
                        Text(Valuation.remark(analysis.note)).font(KWStyle.body(14, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                } else {
                    Text(analysis.coin.name).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                    EditionPicker(options: EditionOption.coins(analysis, onConfirm: { confirm(nil) }, onChoose: { confirm($0) }), isCoin: true) { showEdit = true }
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
                    Button(T("coin.next"), action: onRetake).buttonStyle(.kwFilled)
                }
            }
        }
        .foregroundStyle(KWStyle.fg)
        .kwBottomBar()
    }

    private func confirm(_ candidate: CoinCandidate?) {
        withAnimation {
            if let candidate { analysis = analysis.choosing(candidate) }
            confirmed = true
        }
    }

    private func save() {
        guard saved == nil else { return }
        Haptics.success()
        let coin = CollectedCoin(analysis: analysis, photo: ImagePrep.thumbnailJPEG(image))
        coin.quantity = quantity
        coin.identityConfirmed = confirmed
        context.insert(coin)
        try? context.save()
        withAnimation { saved = coin }
        let cards = (try? context.fetch(FetchDescriptor<CollectedCard>())) ?? []
        Achievements.evaluate(cards: cards, coins: [coin], badges: badges)
    }
}
