import SwiftUI
import PhotoCore

/// „Töpfe“ – Platz 1 nach Abstimmung Claude + Astra (Runde 1 + 2): „Feine Balken mit Heute-Strich“ (`entwuerfe/bilder/toepfe-3.jpg`).
/// Ein Topf je Zeile: Name, „noch X von Y“, feiner Balken = was noch drin ist, senkrechter Strich = so viel sollte heute noch drin sein.
/// Das Glas lebt als Detail im Bearbeiten-Blatt weiter.
struct PotsView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BudgetStore.self) private var store
    @State private var editing: PotDraft?

    var body: some View {
        let pots = store.pots
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                header(pots)
                if pots.isEmpty {
                    Text(T("pots.empty")).mr(.body).foregroundStyle(MR.sub)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    tightLine
                    list(pots)
                    Text(T("pots.legend")).mr(.note).foregroundStyle(MR.mute)
                        .fixedSize(horizontal: false, vertical: true)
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
                        subtitle: T("pots.summary", total.shown(store.currency), free.shown(store.currency))) {
            Button { addPot() } label: { MRRoundIcon(glyph: .plus) }
                .buttonStyle(.plain)
                .accessibilityLabel(T("pots.add"))
        }
    }

    /// Knappster Topf (unter 25 %): Hinweis mit Punkt in `over`.
    @ViewBuilder
    private var tightLine: some View {
        if let pot = store.tightestPot {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Circle().fill(MR.over).frame(width: 6, height: 6)
                    .alignmentGuide(.firstTextBaseline) { d in d[.bottom] + 3 }
                Text(T("month.tight", pot.category.title, max(0, store.remaining(pot)).shown(store.currency),
                       store.currentMonth.end.addingTimeInterval(-1).dayMonth))
                    .mr(.note).foregroundStyle(MR.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
        }
    }

    // MARK: Liste

    private func list(_ pots: [Pot]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            MRRule()
            ForEach(pots) { pot in
                Button { editing = PotDraft(pot: pot) } label: {
                    PotRow(pot: pot,
                           remaining: store.remaining(pot),
                           todayFraction: 1 - store.monthElapsedFraction,
                           daysLeft: max(1, store.summary().daysLeft),
                           currency: store.currency)
                }
                .buttonStyle(.plain)
                MRRule()
            }
        }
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
}

/// Eine Topf-Zeile: Name links, „noch X von Y“ rechts (bei großer Schrift untereinander),
/// darunter der Balken (Füllung = Rest) mit Heute-Strich. Überzogen: leerer Balken und „X überzogen“ in `over`.
struct PotRow: View {
    let pot: Pot
    let remaining: Decimal
    let todayFraction: Double
    let daysLeft: Int
    let currency: String

    var body: some View {
        let fraction = pot.limit > 0 ? min(1, max(0, (remaining / pot.limit).double)) : 0
        let overdrawn = remaining < 0
        let low = overdrawn || fraction < 0.25
        let amount: String = overdrawn
            ? T("pots.over", (-remaining).shown(currency))
            : T("pots.row", remaining.shown(currency), pot.limit.shown(currency))
        VStack(alignment: .leading, spacing: 8) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline) {
                    Text(pot.category.title).mr(.bodyBold).foregroundStyle(MR.ink).lineLimit(1)
                    Spacer(minLength: 8)
                    Text(amount).mr(.money).foregroundStyle(low ? MR.over : MR.ink).lineLimit(1)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(pot.category.title).mr(.bodyBold).foregroundStyle(MR.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(amount).mr(.money).foregroundStyle(low ? MR.over : MR.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            PotBar(fraction: fraction, todayFraction: todayFraction, low: low)
                .frame(height: 14)
            if !overdrawn && remaining > 0 {
                Text(T("pots.perDayShort", (remaining / Decimal(daysLeft)).shown(currency)))
                    .mr(.caption).foregroundStyle(MR.mute)
                    .lineLimit(1).minimumScaleFactor(0.8)
            }
        }
        .padding(.vertical, 14)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(overdrawn
            ? pot.category.title + ": " + amount
            : T("pots.a11y", pot.category.title, max(0, remaining).shown(currency), pot.limit.shown(currency)))
        .accessibilityHint(T("pots.edit"))
    }
}

/// Feiner Balken: Spur `surf`, Füllung = Rest (`ink`, knapp `over`), senkrechter Heute-Strich.
struct PotBar: View {
    let fraction: Double
    let todayFraction: Double
    let low: Bool

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let x = w * CGFloat(min(1, max(0, todayFraction)))
            ZStack(alignment: .leading) {
                Capsule().fill(MR.surf).frame(width: w, height: 6)
                Capsule().fill(low ? MR.over : MR.ink).frame(width: max(0, w * CGFloat(fraction)), height: 6)
                Rectangle().fill(MR.ink).frame(width: 1.2, height: h)
                    .offset(x: min(max(0, x - 0.6), w - 1.2))
            }
            .frame(width: w, height: h)
        }
        .accessibilityHidden(true)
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
            Text(max(0, remaining).plainShown)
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
            Text(T("pots.of", pot.limit.wholeShown))
                .mr(.caption).foregroundStyle(MR.mute)
                .lineLimit(1).minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("pots.a11y", pot.category.title, max(0, remaining).shown(currency), pot.limit.shown(currency)))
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
                    HStack(spacing: 16) {
                        if let pot = store.pots.first(where: { $0.category == category }) {
                            let rest = store.remaining(pot)
                            JarGlass(fraction: pot.limit > 0 ? min(1, max(0, (rest / pot.limit).double)) : 0,
                                     todayFraction: 1 - store.monthElapsedFraction,
                                     low: pot.limit > 0 && (rest / pot.limit).double < 0.25)
                                .frame(width: 44, height: 96)
                        }
                        Text(category.title).mr(.bodyBold)
                    }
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
                Text(T("pots.hint", store.spent(category).shown(store.currency))).mr(.note).foregroundStyle(MR.sub)
                if !isNew {
                    Button(T("pots.delete"), role: .destructive) {
                        store.setPot(category, limit: nil)
                        dismiss()
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .mrScreen()
            .tint(MR.active)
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
