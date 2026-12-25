import SwiftUI
import SwiftData
import PhotoCore

/// Eine Karte der Sammlung: groß mit gemessenem Rand, Ausgabe, Preis, Zustand; beim Rollen das eigene Exemplar und Grading.
/// Die Prüfpunkte öffnen die Nahansicht.
struct CardDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @Bindable var card: CollectedCard
    /// Karte entfernt; wer sie noch in der Hand hat, räumt auf.
    var onDeleted: () -> Void = {}

    @State private var loadingLive = false
    @State private var image: UIImage?
    @State private var corners: [UIImage] = []
    @State private var inspected: InspectionPart?
    @State private var confirmDelete = false
    @State private var showListing = false
    @State private var showEdit = false

    static let storages = ["binder", "sleeve", "toploader", "graded"]

    var body: some View {
        Group {
            if let analysis = card.analysis {
                if card.identityConfirmed {
                    content(analysis)
                } else {
                    EditionPage(options: EditionOption.cards(analysis, onConfirm: { confirm(nil) }, onChoose: { confirm($0) }),
                                photo: image, onFix: { showEdit = true })
                        .navigationTitle(T("choose.navTitle"))
                }
            } else {
                EmptyStateView(systemImage: "questionmark.circle", title: T("detail.broken.title"), message: T("detail.broken.body")).kwScreen()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { ToolbarItem(placement: .topBarTrailing) { tools } }
        .navigationDestination(item: $inspected) { part in
            if let analysis = card.analysis {
                InspectionPage(image: image, name: card.name, isCut: card.largePhoto != nil, corners: corners, condition: analysis.condition,
                               guides: card.centering, part: part, onMeasure: { measured in
                    card.centering = measured
                    save()
                }) { tools }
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
            corners = card.cornerPhotos.compactMap { UIImage(data: $0) }
            if inspected == nil, let part = ScreenshotSupport.inspectionPart { inspected = part }
            if Valuation.isStale(card.marketTriedAt ?? card.marketCheckedAt) { await refresh() }
        }
    }

    /// Stern und Menü, auf der Karte und in der Nahansicht gleich.
    private var tools: some View {
        HStack(spacing: 0) {
            KWIconButton(symbol: card.isFavorite ? "star.fill" : "star", label: card.isFavorite ? T("detail.unfavorite") : T("detail.favorite")) {
                Haptics.tick()
                card.isFavorite.toggle()
                save()
            }
            Menu {
                if card.analysis != nil {
                    Button { fromHere { showEdit = true } } label: { Label(T("fix.title"), systemImage: "pencil") }
                }
                Button(role: .destructive) { fromHere { confirmDelete = true } } label: { Label(T("detail.delete"), systemImage: "trash") }
            } label: {
                KWMenuDots()
            }
            .accessibilityLabel(T("detail.more"))
        }
    }

    /// Blätter gehören zu dieser Seite: Ist die Nahansicht offen, schließt sie sich zuerst.
    private func fromHere(_ action: @escaping () -> Void) {
        guard inspected != nil else {
            action()
            return
        }
        inspected = nil
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 600_000_000)
            action()
        }
    }

    private func content(_ analysis: CardAnalysis) -> some View {
        KWPage(top: 0) {
            CardHeader(image: image, name: card.name, parts: analysis.card.parts, guides: card.centering, width: 190,
                       onPicture: { inspected = .surface })
            PriceBlock(basis: card.priceBasis, currency: card.currencyCode, isLoading: loadingLive, isWorn: !analysis.condition.isLikeNew,
                       unknownText: UnknownPrice.text(analysis))
                .padding(.top, 10)
            if let url = Valuation.soldItemsURL(analysis) { SoldItemsLink(title: T("sold.cards"), url: url) }
            if analysis.authenticity.concerns { AuthenticityNote(authenticity: analysis.authenticity).padding(.top, 8) }
            KWHairline().padding(.top, 8).padding(.bottom, 12)
            InspectionScores(condition: analysis.condition, guides: card.centering) { inspected = $0 }
            more(analysis)
        } dock: {
            Button(T("listing.button")) { showListing = true }.buttonStyle(.kwFilled)
        }
    }

    /// Alles Weitere folgt beim Rollen.
    private func more(_ analysis: CardAnalysis) -> some View {
        VStack(alignment: .leading, spacing: 20) {
            ConditionNotes(condition: analysis.condition)
            PriceNotes(basis: card.priceBasis, currency: card.currencyCode, quantity: card.quantity,
                       languageCaveat: Valuation.languageCaveat(analysis.card), alsoMarket: card.liveQuote,
                       tip: Valuation.tier(of: card.priceBasis)?.tip)
            VStack(alignment: .leading, spacing: 8) {
                KWSectionTitle(T("detail.mine"))
                myCopy
            }
            .padding(.top, 10)
            if card.storage != "graded" {
                VStack(alignment: .leading, spacing: 8) {
                    KWSectionTitle(T("grading.title"))
                    GradingSection(card: card, analysis: analysis, onChange: save)
                }
                .padding(.top, 10)
            }
            Text([card.gameKind.title, T("detail.added", dateText(card.createdAt))].joined(separator: " · "))
                .font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 18)
    }

    /// Anzahl, Kaufpreis, Aufbewahrung, zum Verkaufen vorgemerkt.
    private var myCopy: some View {
        VStack(alignment: .leading, spacing: 10) {
            Stepper(value: Binding(get: { card.quantity }, set: { card.quantity = $0; save() }), in: 1...999) {
                Text(T("result.quantity", card.quantity)).monospacedDigit()
            }
            KWHairline()
            VStack(alignment: .leading, spacing: 4) {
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
                let gain = shownAmount(unit) - shownAmount(card.purchasePrice)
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
        .font(KWStyle.body(17))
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

/// Drei Punkte für das Menü einer Seite.
struct KWMenuDots: View {
    var body: some View {
        Image(systemName: "ellipsis")
            .font(.system(size: 18, weight: .semibold))
            .foregroundStyle(KWStyle.fg)
            .frame(width: 44, height: 44)
            .contentShape(Rectangle())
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
