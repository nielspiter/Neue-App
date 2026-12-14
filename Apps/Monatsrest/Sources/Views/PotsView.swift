import SwiftUI
import PhotoCore

/// „Töpfe“ – Platz 1 v2 „Gläser mit Heute-Strich“ (`entwuerfe/bilder/toepfe-2.jpg`).
/// Füllung = was noch im Topf ist; der gestrichelte Heute-Strich zeigt, wo man bei gleichmäßigem Verbrauch heute stünde.
struct PotsView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BudgetStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var editing: PotDraft?

    var body: some View {
        let pots = store.pots
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                header(pots)
                if pots.isEmpty {
                    Text(T("pots.empty")).mr(.body).foregroundStyle(MR.sub)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    jars(pots)
                    tightLine
                    table(pots)
                }
                if !core.purchases.hasAccess {
                    Text(T("pots.freeLimit", AppRecipe.freePots)).mr(.note).foregroundStyle(MR.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .mrScreen()
        .sheet(item: $editing) { draft in
            PotEditView(draft: draft)
                .presentationDetents([.medium, .large])
        }
    }

    // MARK: Kopf

    private func header(_ pots: [Pot]) -> some View {
        let total = pots.reduce(Decimal(0)) { $0 + $1.limit }
        let free = pots.reduce(Decimal(0)) { $0 + max(0, store.remaining($1)) }
        return MRHeader(title: T("tab.pots"),
                        subtitle: T("pots.summary", total.money(store.currency), free.money(store.currency))) {
            Button { addPot() } label: { MRRoundIcon(glyph: .plus) }
                .buttonStyle(.plain)
                .accessibilityLabel(T("pots.add"))
        }
    }

    // MARK: Gläser

    private func jars(_ pots: [Pot]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            LazyVGrid(columns: columns(pots.count), alignment: .leading, spacing: 18) {
                ForEach(pots) { pot in
                    Button { editing = PotDraft(pot: pot) } label: {
                        PotJar(pot: pot, remaining: store.remaining(pot), todayFraction: 1 - store.monthElapsedFraction,
                               currency: store.currency)
                    }
                    .buttonStyle(.plain)
                }
            }
            Text(T("pots.legend")).mr(.note).foregroundStyle(MR.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Knappster Topf (unter 25 %): Hinweis mit Punkt in `over`.
    @ViewBuilder
    private var tightLine: some View {
        if let pot = store.tightestPot {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Circle().fill(MR.over).frame(width: 6, height: 6)
                    .alignmentGuide(.firstTextBaseline) { d in d[.bottom] + 3 }
                Text(T("month.tight", pot.category.title, max(0, store.remaining(pot)).money(store.currency),
                       store.currentMonth.end.addingTimeInterval(-1).dayMonth))
                    .mr(.note).foregroundStyle(MR.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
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
        let previous = store.currentMonth.shifted(by: -1)
        return VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(T("pots.col.pot")).mr(.section).foregroundStyle(MR.sub)
                Spacer()
                Text(T("pots.col.perDay")).mr(.section).foregroundStyle(MR.sub)
                    .lineLimit(1).minimumScaleFactor(0.8)
                    .frame(width: 104, alignment: .trailing)
                Text(previous.start.monthName).mr(.section).foregroundStyle(MR.sub)
                    .lineLimit(1).minimumScaleFactor(0.8)
                    .frame(width: 92, alignment: .trailing)
            }
            .padding(.bottom, 10)
            .accessibilityAddTraits(.isHeader)
            MRRule()
            ForEach(pots) { pot in
                tableRow(pot, previous: previous)
                MRRule()
            }
        }
    }

    private func tableRow(_ pot: Pot, previous: BudgetMonth) -> some View {
        let left = max(1, store.summary().daysLeft)
        let rest = max(0, store.remaining(pot))
        let last = store.spent(pot.category, in: previous)
        let over = last > pot.limit
        return HStack(alignment: .firstTextBaseline) {
            Text(pot.category.title).mr(.body).foregroundStyle(MR.ink)
                .lineLimit(2).minimumScaleFactor(0.8)
            Spacer(minLength: 6)
            Text((rest / Decimal(left)).money(store.currency)).mr(.money).foregroundStyle(MR.ink)
                .lineLimit(1).minimumScaleFactor(0.7)
                .frame(width: 104, alignment: .trailing)
            Text(last.plain).mr(.money).foregroundStyle(over ? MR.over : MR.mute)
                .lineLimit(1).minimumScaleFactor(0.7)
                .frame(width: 92, alignment: .trailing)
        }
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
    }
}

/// Ein Topf zum Bearbeiten (neu oder vorhanden).
struct PotDraft: Identifiable {
    let id = UUID()
    var pot: Pot?
    var category: Category = .groceries
}

/// Umriss eines Glases: Hals, runde Schultern, Boden mit Radius 10.
struct JarShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        let neck = w * 0.18
        let neckBottom = h * 0.12
        let shoulderBottom = h * 0.22
        let r = min(10, w / 4)
        var p = Path()
        p.move(to: CGPoint(x: rect.minX + neck, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.minX + neck, y: rect.minY + neckBottom))
        p.addQuadCurve(to: CGPoint(x: rect.minX, y: rect.minY + shoulderBottom), control: CGPoint(x: rect.minX, y: rect.minY + neckBottom))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY - r))
        p.addQuadCurve(to: CGPoint(x: rect.minX + r, y: rect.maxY), control: CGPoint(x: rect.minX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.maxX - r, y: rect.maxY))
        p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.maxY - r), control: CGPoint(x: rect.maxX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + shoulderBottom))
        p.addQuadCurve(to: CGPoint(x: rect.maxX - neck, y: rect.minY + neckBottom), control: CGPoint(x: rect.maxX, y: rect.minY + neckBottom))
        p.addLine(to: CGPoint(x: rect.maxX - neck, y: rect.minY))
        p.closeSubpath()
        return p
    }
}

/// Glas: Umriss 1,25 pt `line`, Füllung von unten (= Rest, 7 % `ink`) mit Füllstrich, knapp in `over`;
/// Heute-Strich gestrichelt bei „so viel sollte heute noch drin sein“. Darunter Rest, Name, „von 420“.
struct PotJar: View {
    let pot: Pot
    let remaining: Decimal
    /// Wo der Füllstand bei gleichmäßigem Verbrauch heute stünde (1 = Monatsanfang, 0 = Monatsende).
    let todayFraction: Double
    let currency: String
    @ScaledMetric(relativeTo: .body) private var glassHeight: CGFloat = 128

    var body: some View {
        let fraction = pot.limit > 0 ? min(1, max(0, (remaining / pot.limit).double)) : 0
        let low = fraction < 0.25
        VStack(spacing: 3) {
            JarGlass(fraction: fraction, todayFraction: todayFraction, low: low)
                .frame(width: 56, height: glassHeight)
                .padding(.bottom, 8)
            Text(max(0, remaining).plain)
                .mr(.money)
                .foregroundStyle(low ? MR.over : MR.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(pot.category.title)
                .mr(.note)
                .foregroundStyle(MR.ink)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.75)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("pots.of", pot.limit.whole))
                .mr(.caption).foregroundStyle(MR.mute)
                .lineLimit(1).minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("pots.a11y", pot.category.title, max(0, remaining).money(currency), pot.limit.money(currency)))
    }
}

/// Das gezeichnete Glas (eigene Ansicht, damit der Compiler den Ausdruck schnell prüft).
struct JarGlass: View {
    let fraction: Double
    let todayFraction: Double
    let low: Bool

    var body: some View {
        let tone = low ? MR.over : MR.ink
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let fillHeight = h * CGFloat(fraction)
            let planY = h * CGFloat(1 - min(1, max(0, todayFraction)))
            ZStack(alignment: .topLeading) {
                Rectangle()
                    .fill(tone.opacity(low ? 0.14 : 0.07))
                    .frame(width: w, height: fillHeight)
                    .offset(y: h - fillHeight)
                if fraction > 0 {
                    Rectangle()
                        .fill(tone)
                        .frame(width: max(0, w - 16), height: 1.5)
                        .offset(x: 8, y: max(0, h - fillHeight - 0.75))
                }
                MRLineShape()
                    .stroke(MR.ink, style: StrokeStyle(lineWidth: 1, dash: [2, 2.5]))
                    .frame(width: w, height: 1)
                    .offset(y: planY)
            }
            .frame(width: w, height: h, alignment: .topLeading)
            .clipShape(JarShape())
            .overlay(JarShape().stroke(MR.line, lineWidth: 1.25))
        }
        .accessibilityHidden(true)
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
            .tint(MR.ink)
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
