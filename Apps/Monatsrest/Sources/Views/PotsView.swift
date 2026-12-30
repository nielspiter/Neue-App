import SwiftUI
import PhotoCore

/// „Töpfe“: je Topf ein Balken, links was ausgegeben ist, rechts was noch da ist. „Vergleich“: dieser Monat gegen den Vormonat.
struct PotsView: View {
    @Environment(CoreServices.self) private var core
    @Environment(BudgetStore.self) private var store
    @Environment(\.mrActions) private var actions
    @State private var editing: PotDraft?
    @State private var comparing = UserDefaults.standard.bool(forKey: "shotCompare")

    var body: some View {
        let pots = store.potsOverFirst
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
        .sheet(item: $editing) { PotEditView(draft: $0, onDelete: remove) }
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
        let meaning = T(left < 0 ? "pots.overOf" : "pots.leftOf", limit.shown(store.currency))
        // Wie auf „Monat“: Was die Zahl bedeutet, steht direkt über ihr.
        VStack(alignment: .leading, spacing: 0) {
            Text(meaning).mr(.text).foregroundStyle(MR.sub).mrWrap()
            BigAmount(left, currency: store.currency, type: .figure)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(meaning + ": " + left.balance(store.currency))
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

    /// Topf weg, mit „Rückgängig“ über der Menüleiste.
    private func remove(_ pot: Pot) {
        store.setPot(pot.category, limit: nil)
        actions.undo(T("undo.potDeleted"), pot.category.title) {
            if store.pot(for: pot.category) == nil { store.setPot(pot.category, limit: pot.limit) }
        }
    }

    private func addPot() {
        if !core.purchases.hasAccess && store.pots.count >= AppRecipe.freePots {
            core.isPaywallPresented = true
            return
        }
        let used = Set(store.pots.map(\.category))
        let next = (store.recentCategories + store.spendingCategories).first { !used.contains($0) } ?? .other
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
    /// Rechter Teil des Balkens = was noch da ist. Aufgebraucht und überzogen: nichts.
    var filled: Double { limit > 0 && remaining > 0 ? min(1, (remaining / limit).double) : 0 }
    /// Überzogen: Der ganze Balken ist, was ausgegeben ist; dies ist der Anteil davon, der zu viel ist.
    var overShare: Double { isOver && spent > 0 ? min(1, (-remaining / spent).double) : 0 }
    var perDay: Decimal { remaining > 0 ? remaining / Decimal(max(1, daysLeft)) : 0 }
    /// Wird knapp: Je Tag bleiben weniger als drei Viertel dessen, was der Topf für jeden Tag des Monats vorsieht.
    /// Mal genommen statt geteilt, damit die Grenze auf den Cent stimmt.
    var isTight: Bool {
        remaining > 0 && remaining * Decimal(monthDays) * 4 < limit * Decimal(max(1, daysLeft)) * 3
    }

    /// Muster für den Betrag rechts oben, immer ein Wort und die Zahl: „noch 176,25 €“ oder „zu viel 29,00 €“.
    var meaning: String { T(isOver ? "pots.overBy" : "pad.left") }

    /// Auf den Feldern beim Tippen: „noch 176,25 €“ oder „63,75 € zu viel“.
    func rest(_ currency: String) -> String { T(isOver ? "pad.over" : "pad.left", abs(remaining).shown(currency)) }

    /// Reicht der Topf für `amount`, bleibt alles, wie es ist; sonst der Stand, als wäre `amount` schon gebucht.
    func warned(adding amount: Decimal) -> PotLevel {
        remaining < amount ? booked(amount) : self
    }

    /// Der Stand, wenn `amount` gebucht ist.
    func booked(_ amount: Decimal) -> PotLevel {
        PotLevel(limit: limit, spent: spent + amount, daysLeft: daysLeft, monthDays: monthDays)
    }

    /// Unter dem Balken: „22,03 € pro Tag“, „aufgebraucht“ oder „89,00 € ausgegeben“.
    func status(_ currency: String) -> String {
        if isOver { return T("pots.spent", spent.shown(currency)) }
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
            PotBar(filled: level.filled, over: level.overShare, isTight: level.isTight)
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

    /// „noch 176,25 €“, überzogen „zu viel 29,00 €“ in Rot: das Wort klein, die Zahl groß, in jeder Zeile gleich gebaut.
    private var rest: some View {
        let words = level.meaning.components(separatedBy: "%@")
        let small = level.isOver ? MR.over : MR.sub
        return HStack(alignment: .firstTextBaseline, spacing: 0) {
            if let before = words.first, !before.isEmpty { Text(verbatim: before).mr(.note).foregroundStyle(small) }
            Text(abs(level.remaining).shown(currency)).mr(.amountLarge).foregroundStyle(level.isOver ? MR.over : MR.ink)
            if let after = words.last, !after.isEmpty { Text(verbatim: after).mr(.note).foregroundStyle(small) }
        }
        .lineLimit(1)
        .fixedSize()
    }

    private var status: Text {
        let first = Text(level.status(currency)).foregroundStyle(MR.sub)
        guard level.isTight else { return first }
        return first + Text(verbatim: ", ").foregroundStyle(MR.sub) + Text(T("pots.tight")).font(MRType.noteStrong.font(typeSize)).foregroundStyle(MR.warn)
    }
}

/// Balken 10 pt. Grau heißt immer: ausgegeben. Es beginnt links; nach einer Lücke folgt rechts, unter „noch …“, was noch da ist: violett,
/// wird es knapp, in der Warnfarbe. Überzogen ist nichts mehr da: Rechts steht in Rot, was zu viel ist.
struct PotBar: View {
    /// Was noch da ist, als Anteil am Topf.
    let filled: Double
    /// Überzogen: größer als 0.
    let over: Double
    var isTight = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    static let gap: CGFloat = 2

    var body: some View {
        let share = over > 0 ? over : filled
        let color = over > 0 ? MR.over : isTight ? MR.warn : MR.ac
        GeometryReader { geo in
            HStack(spacing: Self.gap) {
                if share < 1 { Rectangle().fill(MR.bar) }
                if share > 0 { Rectangle().fill(color).frame(width: Self.right(share, width: geo.size.width)) }
            }
            .clipShape(Capsule())
            .animation(reduceMotion ? nil : .easeOut(duration: 0.25), value: filled - over)
        }
        .frame(height: 10)
        .accessibilityHidden(true)
    }

    /// Breite des rechten Teils. Sind beide zu sehen, ist jeder mindestens 8 breit: Auch ein Cent ausgegeben, übrig oder zu viel ist zu sehen.
    static func right(_ share: Double, width: CGFloat) -> CGFloat {
        guard share > 0 else { return 0 }
        return share < 1 ? max(8, min(width - 8 - gap, width * CGFloat(share))) : width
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
    @State private var addsCategory = false
    private let pot: Pot?
    private let suggested: Category
    private let onDelete: (Pot) -> Void
    private var isNew: Bool { pot == nil }

    init(draft: PotDraft, onDelete: @escaping (Pot) -> Void) {
        _category = State(initialValue: draft.pot?.category ?? draft.category)
        _amount = State(initialValue: AmountInput(draft.pot?.limit))
        pot = draft.pot
        suggested = draft.pot?.category ?? draft.category
        self.onDelete = onDelete
    }

    var body: some View {
        MRForm(fits: true, opensKeyboard: true, hasChanges: amount.isChanged || category != suggested, canSave: (amount.value ?? 0) > 0, onCancel: { dismiss() }, onSave: save) {
            MRTitle(isNew ? T("pots.add") : category.title, icons: 1)
        } content: {
            if isNew {
                Menu {
                    ForEach(free) { c in Button(c.title) { category = c } }
                    Divider()
                    Button(T("cat.own.add")) { addsCategory = true }
                } label: { MRChoiceRow(title: T("receipt.category"), value: category.title, first: true) }
            }
            MRFormRow(T("pots.limit"), first: !isNew) {
                MRAmountField(label: T("pots.limit"), text: $amount.text, currency: store.currency, opensKeyboard: true)
            }
            MRRule()
            Text(hint).mr(.link).foregroundStyle(MR.sub).mrWrap().padding(.top, 12)
            if let pot {
                Button {
                    onDelete(pot)
                    dismiss()
                } label: { MRLink(T("pots.delete"), color: MR.over) }
                    .buttonStyle(.plain)
                    .padding(.top, 8)
            }
        }
        .sheet(isPresented: $addsCategory) { OwnCategoryView { category = $0 } }
    }

    /// Nur Kategorien ohne Topf: Ein zweiter Topf würde den ersten still ersetzen.
    private var free: [Category] {
        let used = Set(store.pots.map(\.category))
        return store.spendingCategories.filter { !used.contains($0) }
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
