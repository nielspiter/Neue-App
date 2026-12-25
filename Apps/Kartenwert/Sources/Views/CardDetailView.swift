import SwiftUI
import SwiftData
import PhotoCore

/// Eine Karte der Sammlung: unter der Lupe, Ausgabe, Preis, dann eigenes Exemplar und Grading.
struct CardDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @Bindable var card: CollectedCard
    /// Karte entfernt; wer sie noch in der Hand hat, räumt auf.
    var onDeleted: () -> Void = {}

    @State private var loadingLive = false
    @State private var image: UIImage?
    @State private var confirmDelete = false
    @State private var showListing = false
    @State private var showEdit = false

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
                    save()
                } label: {
                    Image(systemName: card.isFavorite ? "star.fill" : "star")
                        .foregroundStyle(card.isFavorite ? KWStyle.gold : KWStyle.fg)
                }
                .accessibilityLabel(card.isFavorite ? T("detail.unfavorite") : T("detail.favorite"))
            }
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    if card.analysis != nil {
                        Button { showEdit = true } label: { Label(T("fix.title"), systemImage: "pencil") }
                    }
                    Button(role: .destructive) { confirmDelete = true } label: { Label(T("detail.delete"), systemImage: "trash") }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
                .accessibilityLabel(T("detail.more"))
            }
        }
        .confirmationDialog(T("detail.delete.confirm", card.name), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("detail.delete"), role: .destructive) {
                dismiss()
                onDeleted()
                context.deleteAfterClosing(card)
            }
        }
        .sheet(isPresented: $showListing) { SingleListingSheet(card: card) }
        .sheet(isPresented: $showEdit) {
            if let analysis = card.analysis {
                CardEditSheet(analysis: analysis) { changed in
                    card.update(to: changed)
                    card.game = changed.card.game
                    save()
                    Task { await refresh() }
                }
            }
        }
        .task {
            image = (card.largePhoto ?? card.photo).flatMap { UIImage(data: $0) }
            if Valuation.isStale(card.marketTriedAt ?? card.marketCheckedAt) { await refresh() }
        }
    }

    private func content(_ analysis: CardAnalysis) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if card.identityConfirmed {
                    InspectionStage(image: image, name: card.name, isCut: card.largePhoto != nil, condition: analysis.condition,
                                    guides: card.centering, width: 208, explains: true) { measured in
                        card.centering = measured
                        save()
                    }
                } else {
                    CardFace(image: image, name: card.name, width: 170).frame(maxWidth: .infinity)
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text(card.name).font(KWStyle.head(26, relativeTo: .title2)).accessibilityAddTraits(.isHeader)
                    Text(([card.gameKind.title] + [analysis.card.line]).filter { !$0.isEmpty }.joined(separator: " · "))
                        .font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                }
                .fixedSize(horizontal: false, vertical: true)

                if card.identityConfirmed {
                    confirmed(analysis)
                } else {
                    EditionPicker(options: EditionOption.cards(analysis, onConfirm: { confirm(nil) }, onChoose: { confirm($0) })) { showEdit = true }
                }
                Text(T("detail.added", dateText(card.createdAt)))
                    .font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
            }
            .foregroundStyle(KWStyle.fg)
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 32)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    @ViewBuilder
    private func confirmed(_ analysis: CardAnalysis) -> some View {
        PriceBlock(basis: card.priceBasis, currency: card.currencyCode, quantity: card.quantity, isLoading: loadingLive,
                   soldURL: Valuation.soldItemsURL(analysis),
                   caveat: Valuation.marketCaveat(card: analysis.card, condition: analysis.condition),
                   unknownText: UnknownPrice.text(analysis), alsoMarket: card.liveQuote)
        if let tier = Valuation.tier(of: card.priceBasis) {
            Text(tier.tip)
                .font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        Button(T("listing.button")) { showListing = true }.buttonStyle(.kwOutline)

        KWSectionTitle(T("detail.mine"))
        KWPanel { myCopy }
        if analysis.authenticity.concerns { AuthenticityNote(authenticity: analysis.authenticity) }
        if card.storage != "graded" {
            KWSectionTitle(T("grading.title"))
            GradingSection(card: card, analysis: analysis, onChange: save)
        }
    }

    /// Anzahl, Kaufpreis, Aufbewahrung, zum Verkaufen vorgemerkt.
    private var myCopy: some View {
        VStack(alignment: .leading, spacing: 12) {
            Stepper(value: Binding(get: { card.quantity }, set: { card.quantity = $0; save() }), in: 1...999) {
                Text(T("result.quantity", card.quantity)).monospacedDigit()
            }
            KWHairline()
            VStack(alignment: .leading, spacing: 6) {
                AmountField(label: T("own.label"), currency: card.currencyCode, value: card.ownPrice) { value in
                    card.setOwnPrice(value)
                    save()
                }
                Text(T("own.hint")).font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            KWHairline()
            AmountField(label: T("detail.paid"), currency: card.currencyCode, value: card.purchasePrice) { value in
                card.purchasePrice = value
                save()
            }
            if card.purchasePrice > 0, let unit = card.priceBasis.unit {
                let gain = unit - card.purchasePrice
                Text(T(gain >= 0 ? "detail.gain" : "detail.loss", valueText(abs(gain), currency: card.currencyCode)))
                    .font(KWStyle.body(15, weight: .medium, relativeTo: .subheadline))
                    .foregroundStyle(gain > 0 ? KWStyle.gain : KWStyle.mute)
            }
            KWHairline()
            KWMenuRow(title: T("detail.storage")) {
                Picker(T("detail.storage"), selection: Binding(get: { card.storage }, set: { card.storage = $0; save() })) {
                    ForEach(Self.storages, id: \.self) { Text(T("storage.\($0)")).tag($0) }
                }
            }
            KWHairline()
            Toggle(T("detail.forTrade"), isOn: Binding(get: { card.forTrade }, set: { card.forTrade = $0; save() }))
                .tint(KWStyle.ac)
        }
        .font(KWStyle.body(16, relativeTo: .body))
    }

    private func confirm(_ candidate: CardCandidate?) {
        if let candidate { card.choose(candidate) } else { card.identityConfirmed = true }
        save()
        Task { await refresh() }
    }

    private func save() {
        try? context.save()
        let all = (try? context.fetch(FetchDescriptor<CollectedCard>())) ?? []
        Achievements.evaluate(cards: all, badges: badges)
    }

    private func refresh() async {
        guard !loadingLive, Valuation.canAskMarket(card) else { return }
        // Einen vorhandenen Preis nicht gegen einen Ladekreis tauschen.
        loadingLive = !card.priceBasis.isProven
        _ = await PriceRefresher.refresh(card, context: context)
        loadingLive = false
    }
}

extension ModelContext {
    /// Erst die Seite schließen, dann löschen: Sonst liest die ausblendende Seite ein Stück, das es nicht mehr gibt.
    @MainActor
    func deleteAfterClosing(_ piece: any PersistentModel) {
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 600_000_000)
            delete(piece)
            try? save()
        }
    }
}

/// Zeile mit Auswahl-Menü; in großer Schrift steht die Auswahl darunter.
struct KWMenuRow<Content: View>: View {
    let title: String
    @ViewBuilder var menu: Content

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) {
                Text(title).fixedSize()
                Spacer(minLength: 12)
                menu.labelsHidden().fixedSize()
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(title).fixedSize(horizontal: false, vertical: true)
                menu.labelsHidden()
            }
        }
        .pickerStyle(.menu)
        .tint(KWStyle.ac)
        .frame(minHeight: 44)
    }
}

/// Warum es keinen Preis gibt, in einem Satz.
enum UnknownPrice {
    static func text(_ analysis: CardAnalysis) -> String {
        let reason: String
        switch analysis.card.gameKind {
        case .yugioh: reason = T("price.unknown.yugioh")
        case .magic, .pokemon: reason = T("price.unknown.database")
        default: reason = T("price.unknown.detail")
        }
        return Valuation.deservesLook(analysis) ? reason + " " + T("price.unknown.look") : reason
    }
}
