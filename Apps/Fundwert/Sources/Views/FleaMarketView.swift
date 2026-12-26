import SwiftUI
import SwiftData
import PhotoCore

/// Preis am Stand prüfen: eine große Zahl mit sofort offener Zifferntastatur, ein Knopf, darunter die bisherigen Funde auf Brettern.
struct FleaMarketView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(filter: #Predicate<Find> { $0.askingPrice > 0 }, sort: \Find.createdAt, order: .reverse) private var finds: [Find]
    @State private var priceText = ""
    @FocusState private var priceFocused: Bool
    let onCheck: (Double) -> Void

    private var price: Double { SoldItems.parse(priceText) }

    /// Eine Skala für alle Funde, auf die auch der höchste verlangte Preis passt.
    private var skala: Preisskala? {
        guard let werte = Preisskala.gemeinsam(finds.map { Stueckwert.von($0) }) else { return nil }
        let preise = finds.filter { $0.analysis?.value.normalized.currency == werte.currency }.map(\.standpreis)
        return Preisskala(ende: Valuation.niceMax(max(werte.ende, preise.max() ?? 0)), currency: werte.currency)
    }

    var body: some View {
        let skala = self.skala
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(T("flea.lead")).font(InvFont.text(17)).foregroundStyle(Inv.blue)
                            .fixedSize(horizontal: false, vertical: true)
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            preisfeld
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
                            VStack(alignment: .leading, spacing: typeSize.isAccessibilitySize ? 32 : 18) {
                                ForEach(finds) { find in
                                    NavigationLink { FindDetailView(find: find) } label: { FleaRow(find: find, skala: skala) }
                                        .buttonStyle(.plain)
                                }
                            }
                            .padding(.top, 10)
                            if !typeSize.isAccessibilitySize, let skala {
                                let einziges = finds.count == 1 ? finds.first.map { Stueckwert.von($0) } : nil
                                SkalaAchse(skala: skala, wert: einziges?.spanne, unklar: einziges?.unklar ?? false).padding(.top, 10)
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

    /// Die blasse 0 steht neben der Eingabemarke, nicht darunter; nach der letzten Ziffer bleibt ebenso Luft.
    private var preisfeld: some View {
        ZStack(alignment: .leadingFirstTextBaseline) {
            if priceText.isEmpty {
                Text(verbatim: "0").font(InvFont.wert(64)).foregroundStyle(Color(uiColor: .placeholderText))
                    .padding(.leading, 10)
                    .accessibilityHidden(true)
            }
            TextField("", text: $priceText)
                .keyboardType(.decimalPad)
                .focused($priceFocused)
                .font(InvFont.wert(64))
                .foregroundStyle(Inv.ink)
                .tint(Inv.stamp)
                .frame(minWidth: 10)
                .fixedSize(horizontal: true, vertical: false)
                .padding(.trailing, 6)
                .accessibilityLabel(T("flea.price.label"))
        }
    }

    /// Zeichen der Währung, in der auch geschätzt wird (Land des iPhones).
    static var currencySymbol: String { Markt.symbol() }
}

extension Find {
    /// Bezahlter Preis, sonst der verlangte.
    var standpreis: Double { paidPrice > 0 ? paidPrice : askingPrice }
}

/// Flohmarkt-Fund auf seinem Brett: blau der geschätzte Wert, schwarz der Preis am Stand (nur als Schild, nicht noch einmal in Worten). Das Urteil steht bei den Preisen,
/// damit zwischen Brett und Skala nichts liegt.
struct FleaRow: View {
    let find: Find
    let skala: Preisskala?

    private var stueck: Schaustueck { Schaustueck(find) }
    private var currency: String { find.analysis?.value.normalized.currency ?? "EUR" }

    private var preis: Double? { skala?.currency == currency ? find.standpreis : nil }
    private var preiswort: String { T(find.paidPrice > 0 ? "flea.paid" : "flea.asking", Geld.format(find.standpreis, currency: currency)) }

    var body: some View {
        Brettzeile(stueck: stueck, skala: skala, hoehe: 90, breite: 102, tiefe: 18, kante: 7, massstab: false, preis: preis) {
            Text(stueck.wert.text)
                .font(stueck.wert.betrag ? InvFont.wert(20, relativeTo: .title3) : InvFont.text(15, relativeTo: .subheadline))
                .foregroundStyle(stueck.wert.betrag && !stueck.wert.unklar ? Inv.ink : Inv.blue).lineLimit(1)
            // Ohne Schild (andere Währung) steht der Preis in Worten da.
            if preis == nil {
                Text(preiswort).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue).monospacedDigit().lineLimit(1)
            }
            if let call = Valuation.priceCall(for: find) {
                StatusPunkt(text: T("flea.status.\(call.rawValue)"), color: call.color)
            }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityValue(preis == nil ? "" : preiswort)
    }
}
