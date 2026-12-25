import SwiftUI
import SwiftData
import PhotoCore

/// Eine Münze der Sammlung: Bild, Angaben, eigener Preis, Zustand, Metall. Einen Marktpreis gibt es für Münzen nicht, dafür
/// den Weg zu verkauften Stücken.
struct CoinDetailView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Bindable var coin: CollectedCoin
    var onDeleted: () -> Void = {}

    @State private var confirmDelete = false
    @State private var showEdit = false

    var body: some View {
        Group {
            if let analysis = coin.analysis {
                content(analysis)
            } else {
                EmptyStateView(systemImage: "questionmark.circle", title: T("detail.broken.title"), message: T("detail.broken.body"))
            }
        }
        .kwScreen()
        .navigationTitle(coin.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    if coin.analysis != nil {
                        Button { showEdit = true } label: { Label(T("coin.fix.title"), systemImage: "pencil") }
                    }
                    Button(role: .destructive) { confirmDelete = true } label: { Label(T("detail.delete"), systemImage: "trash") }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
                .accessibilityLabel(T("detail.more"))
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
    }

    private func content(_ analysis: CoinAnalysis) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                CoinPicture(data: coin.photo, size: 200).coinRing().frame(maxWidth: .infinity)
                CoinHeading(analysis: analysis)
                if coin.identityConfirmed {
                    PriceBlock(basis: coin.priceBasis, currency: coin.currencyCode, quantity: coin.quantity,
                               soldURL: CoinValuation.soldItemsURL(analysis), unknownText: UnknownPrice.text(analysis))
                    KWPanel {
                        VStack(alignment: .leading, spacing: 12) {
                            VStack(alignment: .leading, spacing: 6) {
                                AmountField(label: T("coin.own.label"), currency: coin.currencyCode, value: coin.ownPrice) { value in
                                    coin.setOwnPrice(value)
                                    save()
                                }
                                Text(T("own.hint")).font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            KWHairline()
                            Stepper(value: Binding(get: { coin.quantity }, set: { coin.quantity = $0; save() }), in: 1...999) {
                                Text(T("result.quantity", coin.quantity)).font(KWStyle.body(16, relativeTo: .body)).monospacedDigit()
                            }
                        }
                    }
                    CoinFactsSection(analysis: analysis)
                } else {
                    EditionPicker(options: EditionOption.coins(analysis, onConfirm: { confirm(nil) }, onChoose: { confirm($0) }), isCoin: true) { showEdit = true }
                }
                Text(T("detail.added", dateText(coin.createdAt)))
                    .font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
            }
            .foregroundStyle(KWStyle.fg)
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 32)
        }
        .scrollDismissesKeyboard(.interactively)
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

/// Name, Land, Jahr, Prägezeichen.
struct CoinHeading: View {
    let analysis: CoinAnalysis

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(analysis.coin.name).font(KWStyle.head(26, relativeTo: .title2)).accessibilityAddTraits(.isHeader)
            Text(analysis.coin.issueLine).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Zustand, Seltenheit, Metall: alles nach dem Foto eingeschätzt, ohne Beträge.
struct CoinFactsSection: View {
    let analysis: CoinAnalysis

    var body: some View {
        if analysis.authenticity.concerns { AuthenticityNote(authenticity: analysis.authenticity) }
        KWSectionTitle(T("result.condition"))
        KWPanel {
            VStack(alignment: .leading, spacing: 10) {
                if !analysis.condition.title.isEmpty {
                    Text(analysis.condition.title).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline))
                }
                ForEach(Array([analysis.condition.wear, analysis.condition.scratches, analysis.condition.toning].enumerated()), id: \.offset) { _, line in
                    if !line.isEmpty { Text(line).font(KWStyle.body(15, relativeTo: .subheadline)).foregroundStyle(KWStyle.mute) }
                }
                KWHairline()
                row(T("rarity.title"), CoinValuation.rarityWord(analysis.rarity))
                if !analysis.coin.metalLine.isEmpty { row(T("coin.metal"), analysis.coin.metalLine) }
                Text(T("coin.photoNote")).font(KWStyle.body(13, relativeTo: .footnote)).foregroundStyle(KWStyle.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(KWStyle.fg)
    }

    private func row(_ title: String, _ value: String) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(title).foregroundStyle(KWStyle.mute).fixedSize()
                Spacer(minLength: 0)
                Text(value).fixedSize()
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title).foregroundStyle(KWStyle.mute)
                Text(value)
            }
        }
        .font(KWStyle.body(15, relativeTo: .subheadline))
        .accessibilityElement(children: .combine)
    }
}

extension UnknownPrice {
    static func text(_ analysis: CoinAnalysis) -> String {
        let reason = T("price.unknown.coin")
        return CoinValuation.deservesLook(analysis) ? reason + " " + T("price.unknown.look") : reason
    }
}
