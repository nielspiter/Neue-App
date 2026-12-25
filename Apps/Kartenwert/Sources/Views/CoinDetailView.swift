import SwiftUI
import SwiftData
import PhotoCore

/// Eine Münze der Sammlung: groß und frei, eigener Preis, Zustand, Metall. Einen Marktpreis gibt es für Münzen nicht, dafür
/// den Weg zu verkauften Stücken.
struct CoinDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Bindable var coin: CollectedCoin
    var onDeleted: () -> Void = {}

    @State private var confirmDelete = false
    @State private var showEdit = false
    @State private var showPrice = false

    var body: some View {
        Group {
            if let analysis = coin.analysis {
                if coin.identityConfirmed {
                    content(analysis)
                } else {
                    EditionPage(options: EditionOption.coins(analysis, onConfirm: { confirm(nil) }, onChoose: { confirm($0) }),
                                photo: picture, isCoin: true, onFix: { showEdit = true }, onDelete: { confirmDelete = true })
                        .navigationTitle(T("coin.choose.navTitle"))
                }
            } else {
                EmptyStateView(systemImage: "questionmark.circle", title: T("detail.broken.title"), message: T("detail.broken.body")).kwScreen()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if coin.identityConfirmed || coin.analysis == nil {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        if coin.analysis != nil {
                            Button { showEdit = true } label: { Label(T("coin.fix.title"), systemImage: "pencil") }
                        }
                        Button(role: .destructive) { confirmDelete = true } label: { Label(T("detail.delete"), systemImage: "trash") }
                    } label: {
                        KWBarSymbol(name: "ellipsis")
                    }
                    .accessibilityLabel(T("detail.more"))
                }
            }
        }
        .confirmationDialog(T("coin.delete.confirm", coin.name), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("detail.delete"), role: .destructive) {
                dismiss()
                onDeleted()
                context.deleteAfterClosing(coin)
            }
        }
        .sheet(isPresented: $showEdit) {
            if let analysis = coin.analysis {
                CoinEditSheet(analysis: analysis) { changed in
                    coin.update(to: changed)
                    save()
                }
            }
        }
        .sheet(isPresented: $showPrice) {
            CoinPriceSheet(currency: coin.currencyCode, value: coin.ownPrice) { value in
                coin.setOwnPrice(value)
                save()
            }
        }
    }

    private var picture: UIImage? { coin.photo.flatMap { UIImage(data: $0) } }

    private func content(_ analysis: CoinAnalysis) -> some View {
        KWPage(top: 0) {
            KWFirstScreen(sizes: CoinHeader.sizes, next: "more") { size in
                CoinHeader(image: picture, analysis: analysis, size: size)
                PriceBlock(basis: coin.priceBasis, currency: coin.currencyCode, unknownText: UnknownPrice.text(analysis)).padding(.top, 12)
                PriceNotes(basis: coin.priceBasis, currency: coin.currencyCode, quantity: coin.quantity).padding(.top, coin.quantity > 1 ? 6 : 0)
                if let url = CoinValuation.soldItemsURL(analysis) { SoldItemsLink(title: T("sold.coins"), url: url) }
                CoinFactsSection(analysis: analysis).padding(.top, 6)
            }
            VStack(alignment: .leading, spacing: 18) {
                CoinPhotoNotes(analysis: analysis)
                Stepper(value: Binding(get: { coin.quantity }, set: { coin.quantity = $0; save() }), in: 1...999) {
                    Text(T("result.quantity", coin.quantity)).font(KWStyle.body(17)).monospacedDigit()
                }
                Text(T("detail.added", dateText(coin.createdAt)))
                    .font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
            }
            .padding(.top, 18)
            .id("more")
        } dock: {
            Button(T(coin.priceBasis.isProven ? "coin.price.change" : "coin.price.add")) { showPrice = true }.buttonStyle(.kwFilled)
        }
    }

    private func confirm(_ candidate: CoinCandidate?) {
        if let candidate, let analysis = coin.analysis {
            coin.update(to: analysis.choosing(candidate))
        } else {
            coin.identityConfirmed = true
        }
        save()
    }

    private func save() { try? context.save() }
}

/// Eigenen Preis je Münze eintragen; leer lassen löscht ihn.
struct CoinPriceSheet: View {
    @Environment(\.dismiss) private var dismiss
    let currency: String
    let onSave: (Double) -> Void
    @State private var value: Double

    init(currency: String, value: Double, onSave: @escaping (Double) -> Void) {
        self.currency = currency
        self.onSave = onSave
        _value = State(initialValue: value)
    }

    var body: some View {
        NavigationStack {
            KWPage(top: 12) {
                AmountField(label: T("coin.own.label"), currency: currency, value: value) { value = $0 }
                Text(T("own.hint")).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
            } dock: {
                Button(T("common.save")) {
                    onSave(value)
                    dismiss()
                }
                .buttonStyle(.kwFilled)
            }
            .navigationTitle(T("coin.own.label"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { KWBarButton(symbol: "xmark", label: T("common.close")) { dismiss() } } }
        }
        .presentationDetents([.medium, .large])
    }
}

/// Münze groß und frei, darunter Name, Land, Jahr, Prägezeichen. In sehr großer Schrift klein neben dem Namen.
struct CoinHeader: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let image: UIImage?
    let analysis: CoinAnalysis
    /// Durchmesser der Münze in normaler Schrift.
    var size: CGFloat = 236
    var onEdit: (() -> Void)?

    static let sizes: [CGFloat] = [236, 218, 200, 182, 164, 146, 128]

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 14) {
                face(130)
                texts
                if let onEdit { Button(T("coin.fix.title"), action: onEdit).buttonStyle(.kwLink) }
            }
        } else {
            VStack(alignment: .leading, spacing: 0) {
                face(size)
                    .shadow(color: KWStyle.shade.opacity(0.34), radius: 18, y: 18)
                    .frame(maxWidth: .infinity)
                    .padding(.top, 8)
                    .padding(.bottom, 36)
                HStack(alignment: .top, spacing: 12) {
                    texts
                    Spacer(minLength: 0)
                    if let onEdit {
                        Button(T("fix.short"), action: onEdit).buttonStyle(.kwLink).accessibilityLabel(T("coin.fix.title"))
                    }
                }
            }
        }
    }

    private func face(_ size: CGFloat) -> some View {
        CoinFace(image: image, size: size)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(analysis.coin.name)
            .accessibilityAddTraits(.isImage)
    }

    private var texts: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(analysis.coin.name).font(KWStyle.head(30)).tracking(-0.6).minimumScaleFactor(0.6).accessibilityAddTraits(.isHeader)
            Text(analysis.coin.issueLine).font(KWStyle.body(17)).foregroundStyle(KWStyle.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Zustand, Seltenheit, Metall als Zeilen, ohne Beträge.
struct CoinFactsSection: View {
    let analysis: CoinAnalysis

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if analysis.authenticity.concerns { AuthenticityNote(authenticity: analysis.authenticity).padding(.bottom, 16) }
            KWHairline()
            if !analysis.condition.title.isEmpty {
                FactRow(title: T("coin.condition"), value: analysis.condition.title)
                KWHairline()
            }
            FactRow(title: T("rarity.title"), value: CoinValuation.rarityWord(analysis.rarity))
            if !analysis.coin.metalLine.isEmpty {
                KWHairline()
                FactRow(title: T("coin.metal"), value: analysis.coin.metalLine)
            }
        }
        .foregroundStyle(KWStyle.fg)
    }
}

/// Was auf dem Münzfoto auffällt, und dass es nur nach dem Foto eingeschätzt ist.
struct CoinPhotoNotes: View {
    let analysis: CoinAnalysis

    var body: some View {
        let notes = [analysis.condition.wear, analysis.condition.scratches, analysis.condition.toning].filter { !$0.isEmpty }
        VStack(alignment: .leading, spacing: 6) {
            ForEach(notes, id: \.self) { Text(ConditionText.sentence($0)) }
            Text(T("coin.photoNote"))
        }
        .font(KWStyle.body(15, relativeTo: .subheadline))
        .foregroundStyle(KWStyle.mute)
        .fixedSize(horizontal: false, vertical: true)
    }
}

extension UnknownPrice {
    static func text(_ analysis: CoinAnalysis) -> String {
        let reason = T("price.unknown.coin")
        return CoinValuation.deservesLook(analysis) ? reason + " " + T("price.unknown.look") : reason
    }
}
