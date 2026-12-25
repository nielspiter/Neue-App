import SwiftUI
import SwiftData
import PhotoCore

/// Preis am Stand prüfen: eine große Zahl mit sofort offener Zifferntastatur, ein Knopf, darunter die bisherigen Funde.
struct FleaMarketView: View {
    @Environment(\.dismiss) private var dismiss
    @Query(filter: #Predicate<Find> { $0.askingPrice > 0 }, sort: \Find.createdAt, order: .reverse) private var finds: [Find]
    @State private var priceText = ""
    @FocusState private var priceFocused: Bool
    let onCheck: (Double) -> Void

    private var price: Double { SoldItems.parse(priceText) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("flea.lead")).font(InvFont.text(17)).foregroundStyle(Inv.blue)
                            .fixedSize(horizontal: false, vertical: true)
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            TextField("0", text: $priceText)
                                .keyboardType(.decimalPad)
                                .focused($priceFocused)
                                .font(InvFont.wert(64))
                                .foregroundStyle(Inv.ink)
                                .tint(Inv.stamp)
                                .fixedSize(horizontal: true, vertical: false)
                                .accessibilityLabel(T("flea.price.label"))
                            Text(Self.currencySymbol).font(InvFont.wert(40)).foregroundStyle(Inv.blue)
                            Spacer(minLength: 0)
                        }
                        .contentShape(Rectangle())
                        .onTapGesture { priceFocused = true }
                    }
                    Button(T("flea.check")) {
                        priceFocused = false
                        onCheck(price)
                    }
                    .buttonStyle(.haupt)
                    .disabled(price < 1)
                    if finds.isEmpty {
                        Text(T("flea.tips.2")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                            .fixedSize(horizontal: false, vertical: true)
                    } else {
                        VStack(alignment: .leading, spacing: 0) {
                            CatalogHeading(T("flea.history"))
                            ForEach(finds) { find in
                                NavigationLink { FindDetailView(find: find) } label: { FleaRow(find: find) }
                                    .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(.horizontal, Inv.edge)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Inv.paper.ignoresSafeArea())
            .navigationTitle(T("tab.flea"))
            .navigationBarTitleDisplayMode(.inline)
            .solidHeader()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } }
            }
            .task {
                // Kurz warten, bis das Blatt steht; dann ist die Zifferntastatur sofort offen.
                try? await Task.sleep(nanoseconds: 350_000_000)
                priceFocused = true
            }
        }
    }

    /// Zeichen der Währung, in der auch geschätzt wird (Land des iPhones).
    static var currencySymbol: String { Markt.symbol() }
}

/// Flohmarkt-Fund mit Urteil zum verlangten Preis: Name, Punkt mit Satz, rechts der Preis.
struct FleaRow: View {
    let find: Find

    var body: some View {
        StueckZeile(foto: StueckFoto(find: find), art: Stueckwert.von(find).art) {
            Text(find.title).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink)
                .lineLimit(3).multilineTextAlignment(.leading)
            if let call = Valuation.priceCall(for: find) {
                StatusPunkt(text: T("flea.status.\(call.rawValue)"), color: call.color)
                    .multilineTextAlignment(.leading)
            }
        } ende: { _ in
            Text(Money.format(find.paidPrice > 0 ? find.paidPrice : find.askingPrice, currency: currency))
                .font(InvFont.text(17)).foregroundStyle(Inv.ink).monospacedDigit()
            Text(find.paidPrice > 0 ? T("flea.row.bought") : T("flea.row.skipped"))
                .font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
        }
    }

    private var currency: String { find.analysis?.value.normalized.currency ?? "EUR" }
}
