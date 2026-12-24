import SwiftUI
import PhotoCore

/// „Töpfe“: je Topf ein Balken für das, was übrig ist, mit Heute-Strich. „Vergleich“: jede Kategorie gegen den Vormonat.
struct PotsView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BudgetStore.self) private var store
    @State private var editing: PotDraft?
    @State private var comparing = UserDefaults.standard.bool(forKey: "shotCompare")

    var body: some View {
        let pots = store.pots
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                MRSegment(options: [(value: false, title: T("tab.pots")), (value: true, title: T("compare.title"))], selection: $comparing)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                if comparing {
                    ComparisonView().padding(.top, 26)
                } else {
                    // Ein eigener Stapel: Ohne ihn bekäme jedes Teil der Seite den Abstand noch einmal.
                    VStack(alignment: .leading, spacing: 0) { potPage(pots) }.padding(.top, 26)
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 10)
            .padding(.bottom, 36)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .mrScreen()
        .sheet(item: $editing) { PotEditView(draft: $0) }
    }

    @ViewBuilder
    private func potPage(_ pots: [Pot]) -> some View {
        if pots.isEmpty {
            MRTitle(T("pots.empty.title"))
            Text(T("pots.empty")).mr(.bodyLarge).foregroundStyle(MR.sub)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
        } else {
            total(pots)
            // Der erste Balken mit Heute-Strich erklärt ihn.
            let named = pots.first { !store.level($0).isOver }?.id
            VStack(alignment: .leading, spacing: 28) {
                ForEach(pots) { pot in
                    Button { editing = PotDraft(pot: pot) } label: {
                        PotRow(level: store.level(pot), title: pot.category.title, currency: store.currency, namesToday: pot.id == named)
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint(T("pots.edit"))
                }
            }
            .padding(.top, 34)
        }
        Button { addPot() } label: { Text(T("pots.add")) }
            .buttonStyle(MRButtonStyle(kind: pots.isEmpty ? .primary : .frame))
            .padding(.top, pots.isEmpty ? 24 : 32)
        if pots.isEmpty { ideas }
        if !core.purchases.hasAccess {
            Text(T("pots.freeLimit", AppRecipe.freePots)).mr(.note).foregroundStyle(MR.sub)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 12)
        }
    }

    /// Häufige Töpfe zum Antippen, damit der leere Bildschirm gleich weiterhilft.
    private var ideas: some View {
        FlowLayout(spacing: 8) {
            ForEach([Category.groceries, .eating_out, .leisure, .fuel, .clothing]) { category in
                Button { editing = PotDraft(pot: nil, category: category) } label: {
                    MRPill(title: category.title, glyph: .plus).frame(minHeight: 44)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.top, 14)
    }

    private func total(_ pots: [Pot]) -> some View {
        let limit = pots.reduce(Decimal(0)) { $0 + $1.limit }
        let left = pots.reduce(Decimal(0)) { $0 + store.remaining($1) }
        return VStack(alignment: .leading, spacing: 0) {
            Text(left.balance(store.currency)).mr(.figure).foregroundStyle(left < 0 ? MR.over : MR.ink)
                .lineLimit(1).minimumScaleFactor(0.5)
            Text(T("pots.leftOf", limit.shown(store.currency))).mr(.bodyLarge).foregroundStyle(MR.sub)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    private func addPot() {
        if !core.purchases.hasAccess && store.pots.count >= AppRecipe.freePots {
            core.isPaywallPresented = true
            return
        }
        let used = Set(store.pots.map(\.category))
        let next = (store.recentCategories + Category.spending).first { !used.contains($0) } ?? .other
        editing = PotDraft(pot: nil, category: next)
    }
}

/// Stand eines Topfs, ohne Ansicht, damit er prüfbar ist.
struct PotLevel: Equatable {
    let limit: Decimal
    let spent: Decimal
    /// Vergangener Anteil des Monats, heute eingeschlossen.
    let dayFraction: Double
    let daysLeft: Int
    var monthDays = 31

    var remaining: Decimal { limit - spent }
    var isOver: Bool { remaining < 0 }
    /// Gefüllter Anteil des Balkens = was noch übrig ist. Überzogen: wie viel zu viel es ist, gemessen am Topf (dann rot).
    var filled: Double { limit > 0 ? min(1, (abs(remaining) / limit).double) : 0 }
    /// Lage des Heute-Strichs = Anteil des Monats, der mit heute noch kommt (noch 9 von 31 Tagen → 29 %).
    /// Reicht die Füllung bis an den Strich oder darüber, reicht das Geld bei gleichmäßigem Verbrauch.
    var monthLeft: Double { monthDays > 0 ? min(1, max(0, Double(daysLeft) / Double(monthDays))) : 0 }
    /// So viel mehr als bei gleichmäßigem Verbrauch bis heute Abend: Der Anteil des heutigen Tages darf schon weg sein,
    /// darum liegt die Warnung nie über dem Strich. Erst über einem Prozent des Topfs nennenswert.
    var ahead: Decimal {
        let more = spent - (limit * Decimal(dayFraction)).cents
        return more > limit / 100 ? more : 0
    }
    var perDay: Decimal { remaining > 0 ? remaining / Decimal(max(1, daysLeft)) : 0 }

    /// In Worten, was die Farbe des Balkens sagt.
    func status(_ currency: String) -> String {
        if isOver { return T("pots.over") }
        if ahead > 0 { return T("pots.ahead", ahead.shown(currency)) }
        return T("pots.perDay", perDay.shown(currency))
    }

    /// Für VoiceOver: „Topf Haushalt ist überzogen: …“ oder Rest und was er pro Tag bedeutet.
    func spoken(_ title: String, _ currency: String) -> String {
        if isOver { return T("pots.a11y.over", title, (-remaining).shown(currency), limit.shown(currency)) }
        return T("pots.a11y", title, remaining.shown(currency), limit.shown(currency)) + ". " + status(currency)
    }
}

/// Eine Topf-Zeile: Name und Rest, darunter der Balken. Violett = reicht, rot = schneller als der Monat oder überzogen; Worte sagen es immer mit.
struct PotRow: View {
    let level: PotLevel
    let title: String
    let currency: String
    /// Nur die erste Zeile beschriftet den Heute-Strich.
    let namesToday: Bool
    @ScaledMetric(relativeTo: .caption2) private var labelHeight: CGFloat = 16

    private var warns: Bool { level.isOver || level.ahead > 0 }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            MRRow(minHeight: 40, padding: 0) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(title).mr(.bodyLarge).foregroundStyle(MR.ink)
                    Text(level.status(currency)).mr(.note).foregroundStyle(warns ? MR.over : MR.sub)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            } value: {
                PotAmount(level: level, currency: currency)
            }
            Group {
                if namesToday, !level.isOver { TodayLabel(fraction: level.monthLeft).frame(height: labelHeight) } else { Color.clear.frame(height: 8) }
            }
            PotBar(filled: level.filled, today: level.isOver ? nil : level.monthLeft, warns: warns).frame(height: 18)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(level.spoken(title, currency))
        .accessibilityAddTraits(.isButton)
    }
}

private struct PotAmount: View {
    let level: PotLevel
    let currency: String
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: typeSize.isAccessibilitySize ? .leading : .trailing, spacing: 1) {
            Text(level.remaining.balance(currency)).mr(.potAmount).foregroundStyle(level.isOver ? MR.over : MR.ink)
            Text(T("pots.of", level.limit.shown(currency))).mr(.note).foregroundStyle(MR.sub)
        }
        .lineLimit(1)
        .fixedSize()
    }
}

private struct TodayLabel: View {
    let fraction: Double

    var body: some View {
        GeometryReader { geo in
            Text(T("month.today")).mr(.caption).foregroundStyle(MR.sub).fixedSize()
                .position(x: min(max(geo.size.width * CGFloat(fraction), 20), geo.size.width - 20), y: geo.size.height / 2)
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityHidden(true)
    }
}

/// Balken 10 pt: Füllung = übrig, senkrechter Strich = so viel vom Monat kommt noch.
struct PotBar: View {
    let filled: Double
    /// `nil` = überzogen: Dann gibt es nichts mehr einzuteilen.
    let today: Double?
    let warns: Bool

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            ZStack(alignment: .leading) {
                Capsule().fill(MR.track).frame(height: 10)
                if filled > 0 {
                    Capsule().fill(warns ? MR.over : MR.ac).frame(width: max(10, width * CGFloat(filled)), height: 10)
                }
                if let today {
                    let mark = width * CGFloat(min(1, max(0, today)))
                    RoundedRectangle(cornerRadius: 1).fill(MR.ink).frame(width: 2, height: 18)
                        .padding(.horizontal, 1.5)
                        .background(MR.bg)
                        .offset(x: min(max(0, mark - 2.5), width - 5))
                }
            }
            .frame(width: width, height: geo.size.height)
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

/// Topf setzen: Kategorie und Betrag.
struct PotEditView: View {
    @Environment(BudgetStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var category: Category
    @State private var amount: AmountInput
    let isNew: Bool

    init(draft: PotDraft) {
        _category = State(initialValue: draft.pot?.category ?? draft.category)
        _amount = State(initialValue: AmountInput(draft.pot?.limit))
        isNew = draft.pot == nil
    }

    var body: some View {
        MRForm(title: isNew ? T("pots.add") : category.title, canSave: (amount.value ?? 0) > 0,
               onCancel: { dismiss() }, onSave: save) {
            if isNew {
                Menu {
                    ForEach(free) { c in Button(c.title) { category = c } }
                } label: {
                    MRRow {
                        Text(T("receipt.category")).mr(.bodyLarge).foregroundStyle(MR.ink)
                    } value: {
                        HStack(spacing: 6) {
                            Text(category.title).mr(.bodyLarge)
                            MRIcon(glyph: .chevronDown, size: 14)
                        }
                        .foregroundStyle(MR.ac)
                    }
                }
                MRRule()
            }
            MRRow {
                Text(T("pots.limit")).mr(.bodyLarge).foregroundStyle(MR.ink)
            } value: {
                MRAmountField(label: T("pots.limit"), text: $amount.text, currency: store.currency)
            }
            MRRule()
            Text(hint).mr(.note).foregroundStyle(MR.sub)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 12)
            if !isNew {
                Button {
                    store.setPot(category, limit: nil)
                    dismiss()
                } label: {
                    MRLink(T("pots.delete"), color: MR.over)
                }
                .buttonStyle(.plain)
                .padding(.top, 24)
            }
        }
        .presentationDetents([.medium, .large])
    }

    /// Nur Kategorien ohne Topf: Ein zweiter Topf würde den ersten still ersetzen.
    private var free: [Category] {
        let used = Set(store.pots.map(\.category))
        return Category.spending.filter { !used.contains($0) }
    }

    /// Was in dieser Kategorie schon ausgegeben ist, im laufenden und im letzten Monat: hilft beim Festlegen.
    private var hint: String {
        let now = store.spent(category).shown(store.currency)
        let before = store.spent(category, in: store.currentMonth.shifted(by: -1))
        return before > 0 ? T("pots.hint2", now, before.shown(store.currency)) : T("pots.hint", now)
    }

    private func save() {
        guard let limit = amount.value, limit > 0 else { return }
        store.setPot(category, limit: limit)
        Haptics.success()
        dismiss()
    }
}
