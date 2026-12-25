import SwiftUI
import PhotoCore

/// „Töpfe“: je Topf ein Balken für das, was noch da ist. „Vergleich“: dieser Monat gegen den Vormonat.
struct PotsView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BudgetStore.self) private var store
    @State private var editing: PotDraft?
    @State private var comparing = UserDefaults.standard.bool(forKey: "shotCompare")

    var body: some View {
        let pots = store.pots
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                MRTwin(first: T("tab.pots"), second: T("compare.title"), onSecond: $comparing)
                if comparing {
                    ComparisonView().padding(.top, 4)
                } else {
                    // Ein eigener Stapel: Ohne ihn bekäme jedes Teil der Seite den Abstand noch einmal.
                    VStack(alignment: .leading, spacing: 0) {
                        if pots.isEmpty { empty } else { list(pots) }
                    }
                    .padding(.top, 12)
                }
            }
            .padding(.horizontal, MRGrid.margin)
            .padding(.top, MRGrid.top)
            .padding(.bottom, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .mrScreen()
        .sheet(item: $editing) { PotEditView(draft: $0) }
        .task {
            // Nur für Bildschirmfotos: Topf ändern, sobald die Seite steht.
            guard UserDefaults.standard.string(forKey: "shotOpen") == "pot" else { return }
            try? await Task.sleep(nanoseconds: 1_200_000_000)
            editing = store.pots.first.map { PotDraft(pot: $0) }
        }
    }

    @ViewBuilder
    private func list(_ pots: [Pot]) -> some View {
        let limit = pots.reduce(Decimal(0)) { $0 + $1.limit }
        let left = pots.reduce(Decimal(0)) { $0 + store.remaining($1) }
        VStack(alignment: .leading, spacing: 0) {
            BigAmount(left, currency: store.currency, type: .figure)
            Text(T("pots.leftOf", limit.shown(store.currency))).mr(.text).foregroundStyle(MR.sub).mrWrap()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(left.balance(store.currency) + " " + T("pots.leftOf", limit.shown(store.currency)))
        VStack(alignment: .leading, spacing: MRGrid.isSmall ? 20 : 28) {
            ForEach(pots) { pot in
                Button { editing = PotDraft(pot: pot) } label: {
                    PotRow(level: store.level(pot), title: pot.category.title, currency: store.currency)
                }
                .buttonStyle(.plain)
                .accessibilityHint(T("pots.edit"))
            }
        }
        .padding(.top, 24)
        Button(action: addPot) { MRLink(T("pots.add"), glyph: .plus) }
            .buttonStyle(.plain)
            .accessibilityIdentifier("addPot")
            .padding(.top, 12)
        if !core.purchases.hasAccess {
            Text(T("pots.freeLimit", AppRecipe.freePots)).mr(.note).foregroundStyle(MR.sub).mrWrap()
        }
    }

    /// Noch kein Topf: ein Beispiel zeigt, wie es aussieht, darunter häufige Töpfe zum Antippen.
    @ViewBuilder
    private var empty: some View {
        Text(T("pots.empty.title")).mr(.text).foregroundStyle(MR.sub).mrWrap()
        Text(T("receipt.demo")).mr(.note).foregroundStyle(MR.sub).padding(.top, 24)
            .accessibilityHidden(true)
        PotRow(level: PotLevel(limit: 420, spent: Decimal(24375) / 100, daysLeft: 8, monthDays: 31), title: Category.groceries.title,
               currency: store.currency, isSample: true)
            .padding(.top, 4)
        MRSectionHead(title: T("pots.start")).padding(.top, 32)
        VStack(spacing: 0) {
            let ideas = Array([Category.groceries, .eating_out, .leisure, .fuel, .clothing].prefix(MRGrid.isSmall ? 4 : 5))
            ForEach(ideas) { category in
                MRPlusRow(title: category.title, first: category == ideas.first) { editing = PotDraft(pot: nil, category: category) }
            }
            MRPlusRow(title: T("pots.own"), action: addPot).accessibilityIdentifier("addPot")
        }
        if !core.purchases.hasAccess {
            Text(T("pots.freeLimit", AppRecipe.freePots)).mr(.note).foregroundStyle(MR.sub).mrWrap().padding(.top, 8)
        }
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

/// Stand eines Topfs, ohne Ansicht, damit er prüfbar ist. Alles rechnet mit derselben Zahl von Resttagen, heute zählt mit.
struct PotLevel: Equatable {
    let limit: Decimal
    let spent: Decimal
    let daysLeft: Int
    let monthDays: Int

    var remaining: Decimal { limit - spent }
    var isOver: Bool { remaining < 0 }
    /// Gefüllter Anteil des Balkens = was noch da ist. Aufgebraucht und überzogen: leer.
    var filled: Double { limit > 0 && remaining > 0 ? min(1, (remaining / limit).double) : 0 }
    /// Überzogen steht die ganze Breite für das Ausgegebene: So weit reicht der Topf, dahinter ist es zu viel.
    var limitShare: Double { isOver && spent > 0 ? max(0, (limit / spent).double) : 1 }
    var perDay: Decimal { remaining > 0 ? remaining / Decimal(max(1, daysLeft)) : 0 }
    /// Wird knapp: Je Tag bleiben weniger als drei Viertel dessen, was der Topf für jeden Tag des Monats vorsieht.
    /// Mal genommen statt geteilt, damit die Grenze auf den Cent stimmt.
    var isTight: Bool {
        remaining > 0 && remaining * Decimal(monthDays) * 4 < limit * Decimal(max(1, daysLeft)) * 3
    }

    /// Unter dem Balken: „22,03 € pro Tag“, „aufgebraucht“ oder „40,75 € über dem Topf“.
    func status(_ currency: String) -> String {
        if isOver { return T("pots.overBy", (-remaining).shown(currency)) }
        return remaining == 0 ? T("pots.used") : T("pots.perDay", perDay.shown(currency))
    }

    /// Für VoiceOver: „Topf Haushalt ist überzogen: …“ oder Rest, Tagesbetrag und „wird knapp“.
    func spoken(_ title: String, _ currency: String) -> String {
        if isOver { return T("pots.a11y.over", title, (-remaining).shown(currency), limit.shown(currency)) }
        return T("pots.a11y", title, remaining.shown(currency), limit.shown(currency)) + ". " + status(currency) + (isTight ? ", " + T("pots.tight") : "")
    }
}

/// Eine Topf-Zeile: Name und Rest, der Balken, darunter was pro Tag geht. Worte sagen immer, was die Farbe sagt.
struct PotRow: View {
    let level: PotLevel
    let title: String
    let currency: String
    /// Beispiel im leeren Bildschirm: nicht antippbar.
    var isSample = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            pair { Text(title).mr(.text).foregroundStyle(MR.ink).mrWrap() } right: { rest }
            PotBar(filled: level.filled, limitShare: level.isOver ? level.limitShare : nil)
                // Nur der Balken tritt zurück, die Worte bleiben voll lesbar.
                .opacity(isSample ? 0.5 : 1)
            pair { status.mr(.note).mrWrap() } right: {
                Text(T("pots.of", level.limit.shown(currency))).mr(.note).foregroundStyle(MR.sub).lineLimit(1).fixedSize()
            }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel((isSample ? T("receipt.demo") + ": " : "") + level.spoken(title, currency))
        .accessibilityAddTraits(isSample ? [] : .isButton)
    }

    /// Links und rechts auf derselben Grundlinie, bei großer Schrift untereinander.
    private func pair<Left: View, Right: View>(@ViewBuilder left: () -> Left, @ViewBuilder right: () -> Right) -> some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
        return layout {
            left().frame(maxWidth: .infinity, alignment: .leading)
            right()
        }
    }

    /// „noch 176,25 €“, das Wort klein; überzogen das Ausgegebene in Rot, darunter „von 20,00 €“.
    private var rest: some View {
        let words = level.isOver ? ["", ""] : T("pad.left").components(separatedBy: "%@")
        return HStack(alignment: .firstTextBaseline, spacing: 0) {
            if let before = words.first, !before.isEmpty { Text(verbatim: before).mr(.note).foregroundStyle(MR.sub) }
            Text((level.isOver ? level.spent : level.remaining).shown(currency)).mr(.amountLarge).foregroundStyle(level.isOver ? MR.over : MR.ink)
            if let after = words.last, !after.isEmpty { Text(verbatim: after).mr(.note).foregroundStyle(MR.sub) }
        }
        .lineLimit(1)
        .fixedSize()
    }

    private var status: Text {
        let first = Text(level.status(currency)).foregroundStyle(level.isOver ? MR.over : MR.sub)
        guard level.isTight else { return first }
        return first + Text(verbatim: ", ").foregroundStyle(MR.sub) + Text(T("pots.tight")).font(MRType.noteStrong.font(typeSize)).foregroundStyle(MR.ink)
    }
}

/// Balken 10 pt: von links gefüllt mit dem, was noch da ist. Überzogen: bis zur Topfgrenze die Schiene, dahinter rot, was zu viel
/// ist; ein Strich steht auf der Grenze.
struct PotBar: View {
    let filled: Double
    /// Gesetzt = überzogen: Anteil des Ausgegebenen, der noch in den Topf passte.
    let limitShare: Double?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(MR.track)
                if let limitShare {
                    MR.over.padding(.leading, Self.edge(limitShare, width: geo.size.width)).clipShape(Capsule())
                } else {
                    Capsule().fill(MR.ac).frame(width: filled > 0 ? max(10, geo.size.width * CGFloat(filled)) : 0)
                }
            }
            .frame(height: 10)
            // Der Strich ragt über den Balken hinaus, ohne ihn dicker zu machen.
            .overlay(alignment: .leading) {
                if let limitShare {
                    RoundedRectangle(cornerRadius: 1).fill(MR.ink).frame(width: 2, height: 16)
                        .offset(x: Self.edge(limitShare, width: geo.size.width) - 1)
                }
            }
            .animation(reduceMotion ? nil : .easeOut(duration: 0.25), value: filled)
        }
        .frame(height: 10)
        .accessibilityHidden(true)
    }

    /// Lage der Grenze; auch ein kleiner Überzug bleibt zu sehen.
    static func edge(_ share: Double, width: CGFloat) -> CGFloat { min(max(1, width * CGFloat(share)), max(1, width - 8)) }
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
        MRForm(fits: true, opensKeyboard: true, canSave: (amount.value ?? 0) > 0, onCancel: { dismiss() }, onSave: save) {
            MRTitle(isNew ? T("pots.add") : category.title, icons: 1)
        } content: {
            if isNew {
                Menu {
                    ForEach(free) { c in Button(c.title) { category = c } }
                } label: { MRChoiceRow(title: T("receipt.category"), value: category.title, first: true) }
            }
            MRFormRow(T("pots.limit"), first: !isNew) {
                MRAmountField(label: T("pots.limit"), text: $amount.text, currency: store.currency, opensKeyboard: true)
            }
            MRRule()
            Text(hint).mr(.link).foregroundStyle(MR.sub).mrWrap().padding(.top, 12)
            if !isNew {
                Button {
                    store.setPot(category, limit: nil)
                    dismiss()
                } label: { MRLink(T("pots.delete"), color: MR.over) }
                    .buttonStyle(.plain)
                    .padding(.top, 8)
            }
        }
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
