import SwiftUI
import PhotosUI
import PhotoCore

/// Ausgaben: oben, was offen ist und in welche Richtung („von Jana an dich“), darunter die zwei Häuser mit dem, was jeder
/// ausgelegt hat. Dann die Rechnung dazu und das Erledigte. Ist nichts offen, brennt in beiden Häusern Licht.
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

    private var hasAccess: Bool { core.purchases.hasAccess }
    private var showsSample: Bool { !hasAccess && store.data.expenses.isEmpty }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if showsSample {
                        balance(ExpenseSample.items(today: store.today), basis: T("sample.note", Brand.plusName), isSample: true)
                        invoice(ExpenseSample.items(today: store.today), isSample: true)
                            .padding(.horizontal, Style.gutter)
                            .padding(.top, 24)
                    } else {
                        balance(store.data.expenses, basis: store.data.expenses.isEmpty ? nil : T("expenses.basis", Fmt.dayMonth(store.today)), isSample: false)
                        VStack(alignment: .leading, spacing: 0) {
                            if !store.data.expenses.isEmpty {
                                invoice(store.data.expenses, isSample: false)
                                    .padding(.top, 24)
                            }
                            excluded
                                .padding(.top, 28)
                            ArrowRow(text: T("expenses.split.title"), detail: T("expenses.split.sub")) { showSplit = true }
                                .rowRule()
                                .padding(.top, 20)
                            Text(T("expenses.status.note"))
                                .font(Style.text(.footnote))
                                .foregroundStyle(Style.mute)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.top, 12)
                        }
                        .padding(.horizontal, Style.gutter)
                    }
                }
                .padding(.bottom, 26)
            }
            BottomBar {
                if hasAccess {
                    ButtonPair {
                        Button(action: onScan) { Label(T("expenses.receipt.short"), systemImage: "camera") }
                            .buttonStyle(BlockButtonStyle.ink)
                    } second: {
                        Button { editing = newExpense() } label: { Text(T("expenses.manual")) }
                            .buttonStyle(LineButtonStyle())
                    }
                } else {
                    Button(T("plus.open")) { showPlus = true }
                        .buttonStyle(BlockButtonStyle.ink)
                }
            }
        }
        .timecardBackground()
        .statusBarCover(skyColor(shownExpenses))
        .sheet(item: $editing) { expense in
            ExpenseEditor(expense: expense, isNew: !store.data.expenses.contains { $0.id == expense.id })
        }
        .sheet(isPresented: $showSplit) { CategorySplitSheet() }
        .plusPage(isPresented: $showPlus)
        .onAppear {
            // Nur für automatische Bildschirmfotos (`-shotSheet expense`).
            if ScreenshotSupport.takeSheet(["expense"]) != nil { editing = store.data.expenses.first }
        }
    }

    private func newExpense() -> Expense {
        Expense(title: "", amountCents: 0, day: store.today, category: .clothing, myShare: store.data.share(for: .clothing))
    }

    private var shownExpenses: [Expense] { showsSample ? ExpenseSample.items(today: store.today) : store.data.expenses }

    // MARK: Saldo

    /// Himmel in der Farbe dessen, der ausgleicht; ist nichts offen, in der eigenen.
    private func skyColor(_ expenses: [Expense]) -> Color { Style.homeTint(ExpenseBalance(expenses).debtor ?? .me) }

    private func balance(_ expenses: [Expense], basis: String?, isSample: Bool) -> some View {
        let value = ExpenseBalance(expenses)
        return VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                Text(isSample ? T("tab.expenses") + " · " + T("sample.tag") : T("tab.expenses"))
                    .font(Style.text(.subheadline, weight: .semibold))
                    .foregroundStyle(Style.ink.opacity(0.72))
                    .frame(minHeight: 28)
                    .accessibilityAddTraits(.isHeader)
                if let debtor = value.debtor {
                    Text(Money2.format(abs(value.cents)))
                        .font(Style.bigNumber(typeSize.isAccessibilitySize ? 60 : 48))
                        .foregroundStyle(Style.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                    Text(Highlight.text(ExpenseText.flow(debtor, other: store.name(.other)), highlight: debtor == .other ? store.name(.other) : "",
                                        color: Style.homeText(debtor)))
                        .font(Style.head(.title2))
                        .foregroundStyle(Style.ink)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    ScreenTitle(expenses.isEmpty ? T("expenses.empty") : T("expenses.even.title"))
                }
                if let basis {
                    Text(basis)
                        .font(Style.text(.subheadline))
                        .foregroundStyle(Style.ink.opacity(0.72))
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 4)
                }
            }
            .accessibilityElement(children: .combine)
            .padding(.horizontal, Style.gutter)
            .padding(.top, 14)
            .padding(.bottom, 24)
            .frame(maxWidth: .infinity, alignment: .leading)
            TwoHomes(me: .init(name: T("bar.me"), amount: Money2.format(ExpenseBalance.advanced(expenses, by: .me))),
                     other: .init(name: store.name(.other), amount: Money2.format(ExpenseBalance.advanced(expenses, by: .other))),
                     debtor: value.debtor, caption: T("expenses.laidout"))
        }
        .sky(skyColor(expenses))
    }

    // MARK: Rechnung

    @ViewBuilder
    private func invoice(_ expenses: [Expense], isSample: Bool) -> some View {
        let items = expenses.filter { $0.status == .open }.sorted { $0.day > $1.day }
        let value = ExpenseBalance(expenses)
        // Vorzeichen aus Sicht dessen, der ausgleicht: Posten in die andere Richtung stehen mit „−“.
        let direction = value.debtor == .me ? -1 : 1
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(T("expenses.invoice.title"))
                .padding(.bottom, 4)
            if items.isEmpty {
                Text(T("expenses.formula.none"))
                    .font(Style.text(.body))
                    .foregroundStyle(Style.mute)
                    .padding(.vertical, 10)
            } else {
                ForEach(items) { expense in
                    if isSample {
                        invoiceRow(expense, signed: expense.balanceCents * direction)
                    } else {
                        Button { editing = expense } label: { invoiceRow(expense, signed: expense.balanceCents * direction) }
                            .buttonStyle(.plain)
                    }
                }
                HStack(alignment: .firstTextBaseline) {
                    Text(TN("expenses.invoice.sum", items.count))
                        .font(Style.text(.body, weight: .semibold))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(Money2.format(abs(value.cents)))
                        .font(Style.number(.body))
                        .fixedSize()
                }
                .foregroundStyle(Style.ink)
                .padding(.vertical, 12)
                .overlay(alignment: .top) { Rectangle().fill(Style.ink).frame(height: 1).accessibilityHidden(true) }
                .accessibilityElement(children: .combine)
            }
        }
    }

    /// „Winterjacke · Leo“ / „14.12. · 59,90 € · 50/50“, rechts der Anteil, der auf den Ausgleich wirkt.
    /// Das Haus davor zeigt, wer bezahlt hat.
    private func invoiceRow(_ expense: Expense, signed: Int) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            HouseMark(expense.paidBy)
            VStack(alignment: .leading, spacing: 2) {
                rowLayout {
                    titleText(expense).frame(maxWidth: .infinity, alignment: .leading)
                    share(signed)
                }
                rowLayout {
                    Text(invoiceDetail(expense))
                        .font(Style.text(.footnote))
                        .foregroundStyle(Style.mute)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(shareLabel(expense))
                        .font(Style.text(.footnote))
                        .foregroundStyle(Style.mute)
                }
            }
        }
        .padding(.vertical, 12)
        .rowRule()
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    /// Nebeneinander, bei großer Schrift untereinander: Beträge brechen nie mitten um.
    private var rowLayout: AnyLayout {
        typeSize >= .xxxLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 10))
    }

    private func titleText(_ expense: Expense) -> some View {
        Text(titleWithChildren(expense))
            .font(Style.text(.body))
            .foregroundStyle(Style.ink)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func share(_ signed: Int) -> some View {
        Text((signed < 0 ? "−\u{202F}" : "") + Money2.format(abs(signed)))
            .font(Style.number(.body))
            .foregroundStyle(Style.ink)
            .fixedSize()
    }

    /// „Winterjacke · Leo“ (Kinder aus der Ausgabe, falls eingetragen).
    private func titleWithChildren(_ expense: Expense) -> String {
        let title = expense.title.isEmpty ? T("category.\(expense.category.rawValue)") : expense.title
        let names = store.data.children.filter { expense.childIDs.contains($0.id) }.map(\.name).filter { !$0.isEmpty }
        return ([title] + names).joined(separator: " · ")
    }

    /// „14.12. · 59,90 € · 50/50“: Tag, Gesamtpreis, Aufteilung (ich/anderer Elternteil).
    private func invoiceDetail(_ expense: Expense) -> String {
        [Fmt.dayNumeric(expense.day), Money2.format(expense.amountCents), "\(expense.myShare)/\(100 - expense.myShare)"]
            .joined(separator: " · ")
    }

    /// Wessen Anteil rechts steht: „Anteil Jana“ (ich habe bezahlt) oder „dein Anteil“ (Jana hat bezahlt).
    private func shareLabel(_ expense: Expense) -> String {
        expense.paidBy == .me ? T("expenses.share.other", store.name(.other)) : T("expenses.share.mine")
    }

    // MARK: Nicht im Saldo

    @ViewBuilder
    private var excluded: some View {
        let items = store.data.expenses.filter { $0.status != .open }.sorted { $0.day > $1.day }
        if !items.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                SectionTitle(T("expenses.excluded.title"))
                    .padding(.bottom, 4)
                ForEach(items) { expense in
                    Button { editing = expense } label: { excludedRow(expense) }
                        .buttonStyle(.plain)
                }
            }
        }
    }

    private func excludedRow(_ expense: Expense) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            HouseMark(expense.paidBy, isPlanned: expense.status == .declined)
            excludedText(expense)
        }
        .padding(.vertical, 12)
        .rowRule()
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private func excludedText(_ expense: Expense) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            rowLayout {
                Text(titleWithChildren(expense))
                    .font(Style.text(.body))
                    .foregroundStyle(Style.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(T("status.\(expense.status.rawValue).title"))
                    .font(Style.text(.body))
                    .foregroundStyle(Style.mute)
            }
            rowLayout {
                Text(excludedDetail(expense))
                    .font(Style.text(.footnote))
                    .foregroundStyle(Style.mute)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if let day = expense.statusDay {
                    Text(Fmt.dayNumeric(day))
                        .font(Style.number(.footnote, weight: .regular))
                        .foregroundStyle(Style.mute)
                }
            }
            if expense.status == .declined, !expense.note.isEmpty {
                Text(T("expenses.declined.reason", expense.note))
                    .font(Style.text(.footnote))
                    .foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if expense.status == .declined, expense.receiptFile == nil {
                Text(T("expenses.resubmit"))
                    .font(Style.text(.subheadline, weight: .semibold))
                    .foregroundStyle(Style.action)
                    .frame(minHeight: Style.tap)
            }
        }
    }

    /// „182,00 € · Jana zahlt ganz“ bzw. „120,00 € · 60/40“.
    private func excludedDetail(_ expense: Expense) -> String {
        let amount = Money2.format(expense.amountCents)
        if expense.myShare == 0, expense.paidBy == .other {
            return T("expenses.excluded.otherFull", amount, store.name(.other))
        }
        if expense.myShare == 100, expense.paidBy == .me {
            return T("expenses.excluded.meFull", amount)
        }
        return "\(amount) · \(expense.myShare)/\(100 - expense.myShare)"
    }
}

enum ExpenseText {
    /// „von Jana an dich“: eine Richtung statt einer Schuld.
    static func flow(_ debtor: ParentRole, other: String) -> String {
        T(debtor == .other ? "expenses.flow.other" : "expenses.flow.me", other)
    }
}

/// Drei erfundene Posten, immer klar als Beispiel bezeichnet (Ausgaben ohne Plus und Bezahlseite).
enum ExpenseSample {
    static func items(today day: CivilDay) -> [Expense] {
        [
            Expense(title: T("sample.shoes"), amountCents: 3900, day: day.adding(days: -2), category: .clothing, paidBy: .me),
            Expense(title: T("sample.swimming"), amountCents: 4000, day: day.adding(days: -5), category: .activities, paidBy: .me),
            Expense(title: T("sample.trip"), amountCents: 3000, day: day.adding(days: -9), category: .school, paidBy: .other)
        ]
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
    var onSaved: (() -> Void)?
    @State private var amountText = ""
    /// Aus der Fotomediathek gewähltes Belegfoto.
    @State private var pickedItem: PhotosPickerItem?
    @State private var pickedImage: UIImage?
    @State private var dropsReceipt = false
    /// Der Anteil folgt der Kategorie, bis er von Hand geändert wurde.
    @State private var shareTouched = false
    @State private var confirmDelete = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("expense.title"), text: $expense.title)
                    TextField(T("expense.amount"), text: $amountText)
                        .keyboardType(.decimalPad)
                        .font(Style.number(.body))
                    DayPicker(title: T("expense.day"), day: $expense.day)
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
                        Text(T("expense.split.amounts", T("bar.me"), Money2.format(Money2.percent(cents, expense.myShare)),
                               store.name(.other), Money2.format(cents - Money2.percent(cents, expense.myShare))))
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
                            .overlay(Rectangle().stroke(Style.line, lineWidth: 1))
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
                        Button(T("common.delete"), role: .destructive) { confirmDelete = true }
                    }
                }
            }
            .navigationTitle(isNew ? T("expenses.new") : T("expense.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save"), action: save)
                        .disabled((Money2.parse(amountText) ?? 0) <= 0)
                }
            }
            .confirmationDialog(T("expense.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("common.delete"), role: .destructive) {
                    store.deleteExpense(expense.id)
                    dismiss()
                }
                Button(T("common.cancel"), role: .cancel) {}
            }
            .onChange(of: expense.category) { _, category in
                if isNew, !shareTouched { expense.myShare = store.data.share(for: category) }
            }
            .onChange(of: pickedItem) { _, item in
                guard let item else { return }
                Task {
                    guard let raw = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: raw) else { return }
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
        if let pickedImage {
            saved.receiptFile = store.saveReceipt(pickedImage)
        } else if dropsReceipt {
            saved.receiptFile = nil
        } else if let receipt, saved.receiptFile == nil {
            saved.receiptFile = store.saveReceipt(receipt)
        }
        store.update { data in
            if let index = data.expenses.firstIndex(where: { $0.id == saved.id }) {
                data.expenses[index] = saved
            } else {
                data.expenses.append(saved)
            }
        }
        store.removeOrphanReceipts()
        Haptics.success()
        onSaved?()
        dismiss()
    }
}
