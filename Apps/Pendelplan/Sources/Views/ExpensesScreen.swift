import SwiftUI
import PhotosUI
import PhotoCore

/// Ausgaben: was offen ist und in welche Richtung („von Jana an dich“), darunter „Als bezahlt markieren“ und zwei Häuser, deren
/// Breite der Anteil jedes Elternteils ist. Dann die Posten, das Erledigte und die Aufteilung je Kategorie.
/// Teil von Plus. Ohne Plus zeigt die Seite ein Beispiel; schon eingetragene Ausgaben bleiben auch ohne Plus sichtbar und
/// änderbar.
struct ExpensesScreen: View {
    @Environment(CoreServices.self) private var core
    @Environment(DataStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    let onScan: () -> Void
    @State private var editing: Expense?
    @State private var showSplit = false
    @State private var showPlus = false
    @State private var confirmSettle = false
    @State private var message: ShareItems?
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @ScaledMetric(relativeTo: .largeTitle) private var amountSize: CGFloat = 58

    private var hasAccess: Bool { core.purchases.hasAccess }
    private var showsSample: Bool { !hasAccess && store.data.expenses.isEmpty }
    private var expenses: [Expense] { showsSample ? ExpenseSample.items(today: store.today) : store.data.expenses }
    private var open: [Expense] { expenses.filter { $0.status == .open }.sorted { $0.day > $1.day } }
    private var other: String { store.name(.other) }
    /// Neue Gestaltung ohne Ausgabe; ohne Plus steht hier weiter das Beispiel.
    private var showsStart: Bool { hasAccess && expenses.isEmpty && LookVariant.shown(lookRaw) == .bold }

    var body: some View {
        FooterPage {
            // Jeder Posten ist ein eigenes Kind: Passt einer nicht mehr ganz über den Knopf, beginnt sein Abschnitt tiefer.
            FoldColumn(offset: 12, isActive: !showsSample && !expenses.isEmpty) {
                if showsStart {
                    PaidByStart(names: store.houseNames) { editing = newExpense(paidBy: $0) }
                } else if expenses.isEmpty {
                    head
                    EmptyHouses(height: 170).padding(.horizontal, -Style.gutter).padding(.top, 32)
                } else {
                    head
                    houses.takesSlack()
                    openRows
                    settled
                }
                if !showsSample {
                    ArrowRow(text: T("expenses.split.title"), detail: T("expenses.split.sub")) { showSplit = true }
                        .padding(.top, 18)
                        .takesSlack()
                }
                if !showsSample, !open.isEmpty {
                    ArrowRow(text: T("expenses.send"), detail: T("expenses.send.sub")) {
                        message = ShareItems(items: [ShareText.balance(store.data, today: store.today, names: store.publicNames)])
                    }
                }
                note.takesSlack()
            }
            .padding(.horizontal, Style.gutter)
            .padding(.top, 12)
        } footer: {
            buttons
        }
        .pageBackground()
        .statusBarCover()
        .sheet(item: $editing) { expense in
            ExpenseEditor(expense: expense, isNew: !store.data.expenses.contains { $0.id == expense.id })
        }
        .sheet(isPresented: $showSplit) { CategorySplitSheet() }
        .sheet(item: $message) { ShareSheet(items: $0.items) }
        .plusPage(isPresented: $showPlus)
        .confirmationDialog(T("expenses.settle.title"), isPresented: $confirmSettle, titleVisibility: .visible) {
            Button(T("expenses.settle"), action: settle)
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(TN("expenses.settle.text", open.count))
        }
        .onAppear {
            // Nur für automatische Bildschirmfotos (`-shotSheet expense`).
            if ScreenshotSupport.takeSheet(["expense"]) != nil { editing = store.data.expenses.first }
        }
    }

    @ViewBuilder
    private var buttons: some View {
        if showsStart {
            // Von Hand geht es über die Häuser.
            Button(action: onScan) { Label(T("expenses.receipt.short"), systemImage: "camera") }.buttonStyle(.ink)
        } else if hasAccess {
            ButtonPair {
                Button(action: onScan) { Label(T("expenses.receipt.short"), systemImage: "camera") }
                    .buttonStyle(.smallInk)
            } second: {
                // So breit wie sein Text; der Foto-Knopf bekommt den Rest. Untereinander sind beide gleich breit.
                Button(T("expenses.manual")) { editing = newExpense() }
                    .buttonStyle(.smallSoft)
                    .fixedSize(horizontal: typeSize < .xxxLarge, vertical: false)
            }
        } else {
            Button(T("plus.open")) { showPlus = true }.buttonStyle(.ink)
        }
    }

    private func newExpense() -> Expense {
        Expense(title: "", amountCents: 0, day: store.today, category: .clothing, myShare: store.data.share(for: .clothing))
    }

    private func newExpense(paidBy role: ParentRole) -> Expense {
        var expense = newExpense()
        expense.paidBy = role
        return expense
    }

    /// Der Stand wird von Hand gesetzt; die App überweist nichts.
    private func settle() {
        let today = store.today
        store.update { $0.settleOpenExpenses(on: today) }
        Haptics.success()
    }

    // MARK: Saldo

    private var head: some View {
        let balance = ExpenseBalance(expenses)
        return VStack(alignment: .leading, spacing: 0) {
            Text(showsSample ? T("today.open.title") + ", " + T("sample.tag") : balance.debtor == nil ? T("tab.expenses") : T("today.open.title"))
                .font(Style.text(.subheadline, weight: .semibold))
                .foregroundStyle(Style.mute)
                .accessibilityAddTraits(.isHeader)
            if let debtor = balance.debtor {
                Text(Money2.format(abs(balance.cents)))
                    .font(Style.number(size: min(amountSize, 84), weight: .light))
                    .foregroundStyle(Style.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                Text(Highlight.text(T(debtor == .other ? "expenses.flow.other" : "expenses.flow.me", other), highlight: other,
                                    color: Style.homeText(.other)))
                    .font(Style.head(.title2))
                    .foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
                if !showsSample {
                    Button(T("expenses.settle")) { confirmSettle = true }
                        .buttonStyle(.smallSoft)
                        .fixedSize(horizontal: !typeSize.isAccessibilitySize, vertical: true)
                        .padding(.top, 12)
                }
            } else {
                ScreenTitle(expenses.isEmpty ? T("expenses.empty") : T("expenses.even.title")).padding(.top, 4)
            }
        }
    }

    private var houses: some View {
        let mine = ExpenseBalance.share(open, of: .me)
        let theirs = ExpenseBalance.share(open, of: .other)
        // Ein einziger Posten lässt genug Platz für hohe Häuser; bei mehreren zählt die Liste.
        let isTall = expenses.count == 1
        return VStack(alignment: .leading, spacing: 0) {
            ShareHouses(me: .init(weight: mine, label: T("expenses.share.mine"), value: Money2.format(mine)),
                        other: .init(weight: theirs, label: T("expenses.share.other", other), value: Money2.format(theirs)),
                        height: isTall ? 150 : 76, roof: isTall ? 46 : 20, valueStyle: isTall ? .title2 : .body)
            if !open.isEmpty { paidRow.padding(.top, 4) }
        }
        .padding(.top, 22)
    }

    /// „Du hast bezahlt 179,90 €“; haben beide bezahlt, steht darunter, wer wie viel.
    private var paidRow: some View {
        let mine = ExpenseBalance.advanced(open, by: .me)
        let theirs = ExpenseBalance.advanced(open, by: .other)
        let label = theirs == 0 ? T("expenses.paid.me") : mine == 0 ? T("expenses.paid.other", other) : T("expenses.paid.together")
        let detail = mine > 0 && theirs > 0 ? T("expenses.paid.both", Money2.format(mine), other, Money2.format(theirs)) : nil
        return RowFace(text: label, detail: detail, value: Money2.format(mine + theirs), showsArrow: false)
            .rowRule()
            .accessibilityElement(children: .combine)
    }

    // MARK: Posten

    @ViewBuilder
    private var openRows: some View {
        // Vorzeichen aus Sicht dessen, der ausgleicht: Posten in die andere Richtung stehen mit „−“.
        let direction = ExpenseBalance(expenses).debtor == .me ? -1 : 1
        ForEach(open) { expense in
            if showsSample {
                openRow(expense, signed: expense.balanceCents * direction)
            } else {
                Button { editing = expense } label: { openRow(expense, signed: expense.balanceCents * direction) }
                    .buttonStyle(.plain)
            }
        }
    }

    /// „Brille, für Mia“, darunter Tag, Preis und Aufteilung, rechts der Anteil, der auf den Ausgleich wirkt.
    /// Das Haus davor zeigt, wer bezahlt hat.
    private func openRow(_ expense: Expense, signed: Int) -> some View {
        HStack(alignment: .center, spacing: 12) {
            HouseMark(expense.paidBy)
            rowLayout {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title(expense)).font(Style.text(.body)).foregroundStyle(Style.ink).keepsWords(title(expense), width: 290)
                    Text(detail(expense)).font(Style.number(.subheadline)).foregroundStyle(Style.mute)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                VStack(alignment: typeSize >= .xxxLarge ? .leading : .trailing, spacing: 2) {
                    Text((signed < 0 ? "−\u{202F}" : "") + Money2.format(abs(signed)))
                        .font(Style.number(.body))
                        .foregroundStyle(Style.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    Text(expense.paidBy == .me ? T("expenses.share.other", other) : T("expenses.share.mine"))
                        .font(Style.text(.footnote))
                        .foregroundStyle(Style.mute)
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 10)
        .rowRule()
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    /// Nebeneinander, bei großer Schrift untereinander: Beträge brechen nie mitten um.
    private var rowLayout: AnyLayout {
        typeSize >= .xxxLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(spacing: 10))
    }

    private func title(_ expense: Expense) -> String { store.data.title(of: expense) }

    /// „6. März, 120,00 €, 60 zu 40“
    private func detail(_ expense: Expense) -> String {
        let ratio = Fmt.unbroken(T("expenses.ratio", "\(expense.myShare)", "\(100 - expense.myShare)"))
        return [Fmt.dayMonth(expense.day), Money2.format(expense.amountCents), ratio].joined(separator: ", ")
    }

    // MARK: Erledigt

    @ViewBuilder
    private var settled: some View {
        let items = expenses.filter { $0.status != .open }.sorted { $0.day > $1.day }
        if let first = items.first {
            // Die Überschrift steht nie allein über dem Knopf.
            VStack(alignment: .leading, spacing: 0) {
                SectionTitle(T("expenses.settled")).padding(.bottom, 4)
                settledRow(first)
            }
            .padding(.top, 24)
            .takesSlack()
            ForEach(items.dropFirst()) { settledRow($0) }
        }
    }

    private func settledRow(_ expense: Expense) -> some View {
        ArrowRow(text: title(expense), detail: settledDetail(expense), value: settledState(expense),
                 mark: HouseMark(expense.paidBy, isPlanned: expense.status == .declined)) { editing = expense }
            .rowRule()
    }

    /// „bezahlt 5. März“
    private func settledState(_ expense: Expense) -> String {
        [T("status.\(expense.status.rawValue)"), expense.statusDay.map(Fmt.dayMonth) ?? ""].filter { !$0.isEmpty }.joined(separator: " ")
    }

    /// Tag und Preis, die Aufteilung steht in der Ausgabe; bei „abgelehnt“ der Grund und, wenn keiner da ist, der Hinweis auf den Beleg.
    private func settledDetail(_ expense: Expense) -> String {
        var lines = [Fmt.dayMonth(expense.day) + ", " + Money2.format(expense.amountCents)]
        if expense.status == .declined {
            if !expense.note.isEmpty { lines.append(T("expenses.declined.reason", expense.note)) }
            if expense.receiptFile == nil { lines.append(T("expenses.resubmit")) }
        }
        return lines.joined(separator: "\n")
    }

    private var note: some View {
        VStack(alignment: .leading, spacing: 6) {
            if showsSample {
                Text(T("sample.note", Brand.plusName))
            } else {
                if !expenses.isEmpty { Text(T("expenses.basis", Fmt.dayMonth(store.today))) }
                Text(T("expenses.status.note"))
            }
        }
        .font(Style.text(.footnote))
        .foregroundStyle(Style.mute)
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 12)
    }
}

/// Das eine Beispiel der App, immer klar so bezeichnet: Klassenfahrt für 180 €, von dir bezahlt, 60 zu 40.
enum ExpenseSample {
    static func items(today day: CivilDay) -> [Expense] {
        [Expense(title: T("sample.trip"), amountCents: 18000, day: day.adding(days: -2), category: .school, myShare: 60, paidBy: .me)]
    }
}

/// Übliche Aufteilung je Kategorie: Neue Ausgaben beginnen mit diesem Anteil, je Ausgabe lässt er sich ändern.
struct CategorySplitSheet: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    ForEach(ExpenseCategory.allCases) { category in
                        Stepper(value: binding(category), in: 0...100, step: 5) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(T("category.\(category.rawValue)")).font(Style.text(.body))
                                Text(T("expense.split", T("bar.me"), "\(store.data.share(for: category))",
                                       store.name(.other), "\(100 - store.data.share(for: category))"))
                                    .font(Style.text(.footnote)).foregroundStyle(Style.mute)
                            }
                        }
                    }
                } footer: {
                    Text(T("expenses.split.footer"))
                }
            }
            .navigationTitle(T("expenses.split.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } }
            }
        }
    }

    private func binding(_ category: ExpenseCategory) -> Binding<Int> {
        Binding(get: { store.data.share(for: category) }, set: { value in
            store.update { data in
                var shares = data.categoryShares ?? [:]
                shares[category.rawValue] = value == 50 ? nil : value
                data.categoryShares = shares.isEmpty ? nil : shares
            }
        })
    }
}

/// Ausgabe anlegen oder ändern: Betrag, Tag, Kategorie, Aufteilung, wer hat bezahlt, Stand.
struct ExpenseEditor: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State var expense: Expense
    let isNew: Bool
    /// Belegfoto aus der Auswertung (wird erst beim Speichern abgelegt).
    var receipt: UIImage?
    /// Auf dem Beleg stand kein Datum: Erst nach der Wahl lässt sich sichern.
    var needsDay = false
    /// Betrag in fremder Währung laut Beleg.
    var foreign: ReceiptDraft.Foreign?
    var onSaved: (() -> Void)?
    @State private var amountText = ""
    /// Aus der Fotomediathek gewähltes Belegfoto.
    @State private var pickedItem: PhotosPickerItem?
    @State private var pickedImage: UIImage?
    @State private var dropsReceipt = false
    /// Der Anteil folgt der Kategorie, bis er von Hand geändert wurde.
    @State private var shareTouched = false
    @State private var photoFailed = false
    @State private var problem: String?
    @State private var dayChosen = false

    private var missesDay: Bool { needsDay && !dayChosen }

    /// Ohne Datum auf dem Beleg: Hinweis und zwei Wege, „heute“ oder ein anderer Tag.
    @ViewBuilder
    private var dayFields: some View {
        if missesDay {
            alert(T("review.nodate"))
            Button(T("expense.day.today", Fmt.day(store.today))) {
                expense.day = store.today
                dayChosen = true
            }
        }
        DayPicker(title: T("expense.day"), day: Binding(get: { expense.day }, set: { new in
            expense.day = new
            dayChosen = true
        }))
    }

    private func alert(_ text: String) -> some View {
        Label(text, systemImage: "exclamationmark.triangle")
            .font(Style.text(.subheadline))
            .foregroundStyle(Style.alert)
            .fixedSize(horizontal: false, vertical: true)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("expense.title"), text: $expense.title)
                    TextField(T("expense.amount"), text: $amountText)
                        .keyboardType(.decimalPad)
                        .font(Style.number(.body))
                    if let foreign {
                        alert(T("expense.foreign", Money2.format(foreign.cents, currency: foreign.code), Money2.currency))
                    }
                    dayFields
                    Picker(T("expense.category"), selection: $expense.category) {
                        ForEach(ExpenseCategory.allCases) { category in
                            Text(T("category.\(category.rawValue)")).tag(category)
                        }
                    }
                }
                Section {
                    ParentPicker(title: T("expense.paidby"), role: $expense.paidBy)
                    Stepper(T("expense.split", T("bar.me"), "\(expense.myShare)", store.name(.other), "\(100 - expense.myShare)"),
                            value: Binding(get: { expense.myShare }, set: { value in
                                expense.myShare = value
                                shareTouched = true
                            }), in: 0...100, step: 5)
                    if let cents = Money2.parse(amountText), cents > 0 {
                        let parts = Expense.parts(cents, myShare: expense.myShare, paidBy: expense.paidBy)
                        Text(T("expense.split.amounts", T("bar.me"), Money2.format(parts.me),
                               store.name(.other), Money2.format(parts.other)))
                            .font(Style.text(.footnote))
                            .foregroundStyle(Style.mute)
                    }
                } header: {
                    Text(T("expense.split.header"))
                }
                Section {
                    Picker(T("expense.status"), selection: $expense.status) {
                        ForEach(ExpenseStatus.allCases, id: \.self) { status in
                            Text(T("status.\(status.rawValue)")).tag(status)
                        }
                    }
                    .pickerStyle(.segmented)
                    if let day = expense.statusDay {
                        Text(T("expense.status.since", Fmt.day(day))).font(Style.text(.footnote)).foregroundStyle(Style.mute)
                    }
                    if !store.data.children.isEmpty {
                        ForEach(store.data.children) { child in
                            Toggle(child.name, isOn: Binding(
                                get: { expense.childIDs.contains(child.id) },
                                set: { on in
                                    if on { expense.childIDs.append(child.id) } else { expense.childIDs.removeAll { $0 == child.id } }
                                }
                            ))
                        }
                    }
                    TextField(T("expense.note"), text: $expense.note, axis: .vertical)
                } footer: {
                    Text(T("expense.footer"))
                }
                Section {
                    if let image = shownReceipt {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            // Helle Belege heben sich mit feiner Kante vom Weiß ab.
                            .overlay(Rectangle().stroke(Style.hairline, lineWidth: 1))
                            .frame(maxHeight: 240)
                            .accessibilityLabel(T("expense.receipt"))
                        Button(T("expense.receipt.remove"), role: .destructive) {
                            pickedImage = nil
                            pickedItem = nil
                            dropsReceipt = true
                        }
                    }
                    PhotosPicker(selection: $pickedItem, matching: .images) {
                        Text(shownReceipt == nil ? T("expense.receipt.add") : T("expense.receipt.replace"))
                    }
                } header: {
                    Text(T("expense.receipt"))
                } footer: {
                    Text(T("expense.receipt.note"))
                }
                if !isNew {
                    Section {
                        // Keine Rückfrage: Danach steht „Rückgängig“ da.
                        Button(T("common.delete"), role: .destructive) {
                            let id = expense.id
                            store.remove(T("undo.expense")) { data in data.expenses.removeAll { $0.id == id } }
                            dismiss()
                        }
                    }
                }
            }
            .navigationTitle(isNew ? T("expenses.new") : T("expense.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save"), action: save)
                        .disabled((Money2.parse(amountText) ?? 0) <= 0 || missesDay)
                }
            }
            .alert(T("store.failed.title"), isPresented: $photoFailed) {
                Button(T("common.ok"), role: .cancel) {}
            } message: {
                Text(T("store.failed.text"))
            }
            .tellsProblem($problem)
            .keepsDraft(draftKey)
            .onChange(of: expense.category) { _, category in
                if isNew, !shareTouched { expense.myShare = store.data.share(for: category) }
            }
            .onChange(of: pickedItem) { _, item in
                guard let item else { return }
                Task {
                    let image = (try? await item.loadTransferable(type: Data.self)).flatMap { UIImage(data: $0) }
                    // Inzwischen ein anderes Foto gewählt: Nur das zählt.
                    guard item == pickedItem else { return }
                    guard let image else {
                        problem = T("expense.receipt.failed")
                        pickedItem = nil // dasselbe Foto lässt sich so noch einmal wählen
                        return
                    }
                    pickedImage = image
                    dropsReceipt = false
                }
            }
            .onAppear {
                if amountText.isEmpty, expense.amountCents > 0 {
                    amountText = (Decimal(expense.amountCents) / 100).formatted(
                        .number.precision(.fractionLength(2)).locale(LanguageSettings.locale))
                }
            }
        }
    }

    /// Alles, was man selbst eingegeben hat: Ändert es sich, schließt Wischen das Blatt nicht mehr.
    private var draftKey: [String] {
        let cents: Int = Money2.parse(amountText) ?? expense.amountCents
        let photo: String = pickedImage != nil ? "neu" : dropsReceipt ? "weg" : ""
        var key: [String] = [expense.title, "\(cents)", expense.day.iso, expense.category.rawValue, "\(expense.myShare)"]
        key += [expense.paidBy.rawValue, expense.status.rawValue, expense.note, photo]
        key += expense.childIDs.map(\.uuidString)
        return key
    }

    /// Neu gewähltes Foto, sonst das aus der Auswertung, sonst das schon gespeicherte.
    private var shownReceipt: UIImage? {
        if let pickedImage { return pickedImage }
        return dropsReceipt ? nil : receipt ?? store.receiptImage(expense.receiptFile)
    }

    private func save() {
        guard let cents = Money2.parse(amountText), cents > 0 else { return }
        var saved = expense
        saved.amountCents = cents
        let previous = store.data.expenses.first { $0.id == saved.id }
        if previous?.status != saved.status || previous == nil { saved.statusDay = store.today }
        var photo = pickedImage
        if photo == nil, dropsReceipt {
            saved.receiptFile = nil
        } else if photo == nil, saved.receiptFile == nil {
            photo = receipt
        }
        guard store.saveExpense(saved, photo: photo) else {
            photoFailed = true
            return
        }
        Haptics.success()
        onSaved?()
        dismiss()
    }
}
