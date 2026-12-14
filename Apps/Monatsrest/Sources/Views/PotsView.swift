import SwiftUI
import PhotoCore

/// „Töpfe“ – Platz 1 Variante 2 „Topf-Füllstand nebeneinander“ (`entwuerfe/bilder/toepfe-2.jpg`).
/// Füllstand = was noch im Topf ist; der Heute-Strich zeigt, wo man bei gleichmäßigem Verbrauch heute stünde.
struct PotsView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BudgetStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var editing: PotDraft?

    var body: some View {
        let pots = store.pots
        let total = pots.reduce(Decimal(0)) { $0 + $1.limit }
        let free = pots.reduce(Decimal(0)) { $0 + max(0, store.remaining($1)) }
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(T("tab.pots")).mr(.title).foregroundStyle(MR.ink)
                            .accessibilityAddTraits(.isHeader)
                        Spacer()
                        Text(T("pots.total", total.money(store.currency))).mr(.moneySmall).foregroundStyle(MR.sub)
                    }
                    (Text(T("pots.explain") + " ") + Text(free.money(store.currency)).bold() + Text(" " + T("pots.free")))
                        .mr(.note).foregroundStyle(MR.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if pots.isEmpty {
                    Text(T("pots.empty")).mr(.body).foregroundStyle(MR.sub)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    LazyVGrid(columns: columns(pots.count), alignment: .leading, spacing: 18) {
                        ForEach(pots) { pot in
                            Button { editing = PotDraft(pot: pot) } label: {
                                PotJar(pot: pot, remaining: store.remaining(pot), todayFraction: 1 - store.monthElapsedFraction,
                                       currency: store.currency)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    table(pots)
                }
                Button {
                    addPot()
                } label: {
                    HStack(spacing: 8) {
                        MRIcon(glyph: .plus, size: 16)
                        Text(T("pots.add"))
                    }
                }
                .buttonStyle(MRButtonStyle(kind: .frame))
                if !core.purchases.hasAccess {
                    Text(T("pots.freeLimit", AppRecipe.freePots)).mr(.note).foregroundStyle(MR.sub)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 24)
        }
        .mrScreen()
        .sheet(item: $editing) { draft in
            PotEditView(draft: draft)
                .presentationDetents([.medium, .large])
        }
    }

    /// Bis zu fünf Gläser je Reihe, bei großer Schrift drei; mehr Töpfe brechen in die nächste Reihe um.
    private func columns(_ count: Int) -> [GridItem] {
        let perRow = typeSize.isAccessibilitySize ? 3 : min(max(count, 3), 5)
        return Array(repeating: GridItem(.flexible(), spacing: 8, alignment: .top), count: perRow)
    }

    private func addPot() {
        if !core.purchases.hasAccess && store.pots.count >= AppRecipe.freePots {
            core.isPaywallPresented = true
            return
        }
        let used = Set(store.pots.map(\.category))
        let next = Category.spending.first { !used.contains($0) } ?? .other
        editing = PotDraft(pot: nil, category: next)
    }

    // MARK: Tabelle

    private func table(_ pots: [Pot]) -> some View {
        let left = store.summary().daysLeft
        let previous = store.currentMonth.shifted(by: -1)
        return VStack(alignment: .leading, spacing: 0) {
            HStack {
                MRField(T("pots.col.pot"))
                Spacer()
                MRField(T("pots.col.perDay")).frame(width: 110, alignment: .trailing)
                MRField(T("pots.col.previous")).frame(width: 96, alignment: .trailing)
            }
            .padding(.bottom, 6)
            MRRule(strong: true)
            ForEach(pots) { pot in
                let rest = max(0, store.remaining(pot))
                let last = store.spent(pot.category, in: previous)
                let over = last > pot.limit
                HStack(alignment: .firstTextBaseline) {
                    Text(pot.category.title).mr(.bodyStrong).foregroundStyle(MR.ink)
                        .lineLimit(2).minimumScaleFactor(0.8)
                    Spacer(minLength: 6)
                    Text(T("pots.perDay", (rest / Decimal(left)).plain)).mr(.moneySmall).foregroundStyle(MR.sub)
                        .frame(width: 110, alignment: .trailing)
                    Text(previous.start.monthShort + " " + last.plain)
                        .mr(over ? .money : .moneySmall)
                        .foregroundStyle(over ? MR.ink : MR.sub)
                        .lineLimit(1).minimumScaleFactor(0.7)
                        .frame(width: 96, alignment: .trailing)
                }
                .padding(.vertical, 10)
                .accessibilityElement(children: .combine)
                MRRule()
            }
        }
    }
}

/// Ein Topf zum Bearbeiten (neu oder vorhanden).
struct PotDraft: Identifiable {
    let id = UUID()
    var pot: Pot?
    var category: Category = .groceries
}

/// Glas: Deckel, Hals, Glas mit Füllung von unten (= Rest), Etikett mit Restbetrag, Heute-Strich.
struct PotJar: View {
    let pot: Pot
    let remaining: Decimal
    /// Wo der Füllstand bei gleichmäßigem Verbrauch heute stünde (1 = Monatsanfang, 0 = Monatsende).
    let todayFraction: Double
    let currency: String
    @ScaledMetric(relativeTo: .body) private var glassHeight: CGFloat = 142

    var body: some View {
        let fraction = pot.limit > 0 ? min(1, max(0, (remaining / pot.limit).double)) : 0
        let low = fraction < 0.25
        let shoulder = MR.radius + 12
        VStack(spacing: 6) {
            VStack(spacing: 0) {
                // Deckel
                Rectangle().fill(MR.ink).frame(height: 10).padding(.horizontal, 6)
                // Glas
                GeometryReader { geo in
                    let h = geo.size.height
                    ZStack(alignment: .bottom) {
                        UnevenRoundedRectangle(topLeadingRadius: shoulder, bottomLeadingRadius: MR.radius,
                                               bottomTrailingRadius: MR.radius, topTrailingRadius: shoulder, style: .continuous)
                            .fill(MR.bg)
                        Rectangle()
                            .fill(low ? MR.ac2 : MR.ac)
                            .frame(height: h * CGFloat(fraction))
                        // Heute-Strich (gestrichelt)
                        MRLineShape()
                            .stroke(MR.ink, style: StrokeStyle(lineWidth: 1.5, dash: [3, 2]))
                            .frame(height: 2)
                            .offset(y: -h * CGFloat(min(1, max(0, todayFraction))) + 1)
                        // Etikett
                        Text(remaining > 0 ? remaining.whole + " " + MRCurrency.symbol(currency) : "0")
                            .mr(.moneySmall).bold()
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                            .foregroundStyle(MR.ink)
                            .padding(.horizontal, 4)
                            .padding(.vertical, 3)
                            .background(MR.bg)
                            .overlay(Rectangle().strokeBorder(MR.line, lineWidth: 1))
                            .padding(.horizontal, 6)
                            .frame(maxHeight: .infinity, alignment: .center)
                    }
                    .clipShape(UnevenRoundedRectangle(topLeadingRadius: shoulder, bottomLeadingRadius: MR.radius,
                                                      bottomTrailingRadius: MR.radius, topTrailingRadius: shoulder, style: .continuous))
                    .overlay(
                        UnevenRoundedRectangle(topLeadingRadius: shoulder, bottomLeadingRadius: MR.radius,
                                               bottomTrailingRadius: MR.radius, topTrailingRadius: shoulder, style: .continuous)
                            .stroke(MR.line, lineWidth: MR.border)
                    )
                }
                .frame(height: glassHeight)
            }
            Text(pot.category.title)
                .mr(.noteStrong)
                .foregroundStyle(low ? MR.warn : MR.ink)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.75)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("pots.of", pot.limit.whole + " " + MRCurrency.symbol(currency)))
                .mr(.moneySmall).foregroundStyle(MR.sub)
                .lineLimit(1).minimumScaleFactor(0.7)
        }
        .frame(maxWidth: 72)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("pots.a11y", pot.category.title, max(0, remaining).money(currency), pot.limit.money(currency)))
    }
}

/// Topf setzen: Kategorie und Betrag (3 Tipps: Töpfe → Topf → Betrag).
struct PotEditView: View {
    @Environment(BudgetStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var category: Category
    @State private var text: String
    let isNew: Bool

    init(draft: PotDraft) {
        _category = State(initialValue: draft.pot?.category ?? draft.category)
        _text = State(initialValue: draft.pot.map { $0.limit.plain } ?? "")
        isNew = draft.pot == nil
    }

    var body: some View {
        NavigationStack {
            Form {
                if isNew {
                    Picker(T("edit.category"), selection: $category) {
                        ForEach(Category.spending) { c in Text(c.title).tag(c) }
                    }
                } else {
                    Text(category.title).mr(.bodyBold)
                }
                HStack {
                    Text(T("pots.limit")).mr(.body)
                    Spacer()
                    TextField("0", text: $text)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .font(MR.font(.moneyLarge))
                    Text(MRCurrency.symbol(store.currency)).mr(.money)
                }
                Text(T("pots.hint", store.spent(category).money(store.currency))).mr(.note).foregroundStyle(MR.sub)
                if !isNew {
                    Button(T("pots.delete"), role: .destructive) {
                        store.setPot(category, limit: nil)
                        dismiss()
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .mrScreen()
            .tint(MR.ac)
            .navigationTitle(isNew ? T("pots.add") : T("pots.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        store.setPot(category, limit: Decimal.parse(text))
                        Haptics.success()
                        dismiss()
                    }
                    .disabled((Decimal.parse(text) ?? 0) <= 0)
                }
            }
        }
    }
}
