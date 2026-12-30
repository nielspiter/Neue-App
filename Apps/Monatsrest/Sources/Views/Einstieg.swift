import SwiftUI
import PhotoCore

/// Einstieg in drei ruhigen Seiten: worum es geht, wie viel Geld ab wann kommt, was fest abgeht.
/// Schreibt erst am Ende. Wer die Begrüßung später noch einmal ansieht, findet seine Werte vor.
struct Einstieg: View {
    let onDone: () -> Void

    @Environment(BudgetStore.self) private var store
    @State private var page = min(2, max(0, UserDefaults.standard.integer(forKey: "shotPage")))
    @State private var income: AmountInput
    @State private var startDay: Int
    @State private var rows: [SetupRow]

    /// Die gespeicherten Werte stehen vom ersten Bild an da.
    init(store: BudgetStore, onDone: @escaping () -> Void) {
        self.onDone = onDone
        let isShot = UserDefaults.standard.object(forKey: "shotPage") != nil
        // Beim Foto liegen hier noch die Beispiele des vorigen Bildes.
        var rows = isShot ? FixedSuggestion.onboarding.map { SetupRow(suggestion: $0) } : SetupRow.missing(in: store)
        if isShot {
            for (i, amount) in ["780", "64", "15"].enumerated() where rows.indices.contains(i) { rows[i].amount = AmountInput(typed: amount) }
        }
        _income = State(initialValue: isShot ? AmountInput(2340) : AmountInput(store.monthlyIncome))
        _startDay = State(initialValue: store.monthStartDay)
        _rows = State(initialValue: rows)
    }

    var body: some View {
        VStack(spacing: 0) {
            // Bleibt stehen, wenn die Seite darunter rollt: Der Titel beginnt bei 107, auf dem kleinen iPhone bei 64.
            if page > 0 { back }
            ScrollView {
                Group {
                    switch page {
                    case 0: WelcomePage()
                    case 1: MoneyPage(income: $income.text, startDay: $startDay, currency: store.currency)
                    default: FixedPage(rows: $rows, currency: store.currency)
                    }
                }
                .padding(.top, page == 0 ? MRGrid.top : MRGrid.isSmall ? 6 : 7)
                .padding(.bottom, 16)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)
            MRFoot(line: page == 2) {
                Button(action: forward) { Text(T(page == 2 ? "setup.go" : page == 0 ? "setup.begin" : "q.finish")) }
                    .buttonStyle(MRButtonStyle())
                    // „1,2,3“ ist kein Betrag: Er fiele sonst still weg.
                    .disabled(page == 2 && rows.contains { $0.amount.isUnreadable })
                    .accessibilityIdentifier("continue")
            }
        }
        .mrScreen()
        .onAppear(perform: takeCurrency)
    }

    private var back: some View {
        Button { go(page - 1) } label: {
            MRIcon(glyph: .chevronLeft, size: 26, lineWidth: 1.8).foregroundStyle(MR.ink)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("common.back"))
        .padding(.leading, 6)
        // Zeichen in der Mitte einer Zeile von 34, die 3 (klein 4) unter dem sicheren Bereich beginnt.
        .frame(maxWidth: .infinity, minHeight: 34, maxHeight: 34, alignment: .leading)
        .padding(.top, MRGrid.isSmall ? 4 : 3)
        .padding(.bottom, MRGrid.isSmall ? 0 : 4)
        .zIndex(1)
    }

    private func forward() {
        MRKeyboard.dismiss()
        if page < 2 { go(page + 1) } else { finish() }
    }

    private func go(_ new: Int) {
        page = new
    }

    /// Noch leer: Die Währung kommt vom iPhone.
    private func takeCurrency() {
        if store.isEmpty, let code = Locale.current.currency?.identifier, MRCurrency.codes.contains(code) { store.setCurrency(code) }
    }

    private func finish() {
        SetupRow.apply(income: income, startDay: startDay, rows: rows, to: store)
        Haptics.success()
        onDone()
    }
}

/// Eine Fixkosten-Zeile der Einrichtung.
struct SetupRow: Identifiable, Equatable {
    let suggestion: FixedSuggestion
    var amount = AmountInput()
    var day = 1
    var id: String { suggestion.rawValue }

    /// Schon eingetragene Fixkosten werden nicht noch einmal angeboten.
    @MainActor
    static func missing(in store: BudgetStore) -> [SetupRow] {
        let names = Set(store.fixed.map(\.name))
        return FixedSuggestion.onboarding.map { SetupRow(suggestion: $0) }.filter { !names.contains($0.suggestion.title) }
    }

    /// Übernimmt nur, was ausgefüllt oder geändert ist.
    @MainActor
    static func apply(income: AmountInput, startDay: Int, rows: [SetupRow], to store: BudgetStore) {
        if startDay != store.monthStartDay { store.setMonthStartDay(startDay) }
        if income.isChanged, let value = income.value, value > 0 { store.setMonthlyIncome(value) }
        let month = store.currentMonth
        for row in rows {
            guard let amount = row.amount.value, amount > 0 else { continue }
            // Der Tag liegt im laufenden Monat des Nutzers, damit die Zahlung schon jetzt vom Rest abgeht.
            store.upsertFixed(row.suggestion.draft(amount: amount, firstDue: month.date(day: row.day)))
        }
    }
}

private struct WelcomePage: View {
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let large = typeSize.isAccessibilitySize
        VStack(alignment: .leading, spacing: 0) {
            MRTitle(T("q.welcome.title")).padding(.horizontal, MRGrid.margin)
            Text(T("q.welcome.line").mrTied).mr(.text).foregroundStyle(MR.sub).mrWrap()
                .padding(.horizontal, MRGrid.margin)
                .padding(.top, 8)
            RampSketch(named: true)
                // Die Achse kommt zur Höhe der Zeichnung dazu.
                .frame(height: MRGrid.sketch(large: large) + (large ? 34 : 24))
                .padding(.top, large || MRGrid.isSmall ? 16 : 24)
        }
    }
}

private struct MoneyPage: View {
    @Binding var income: String
    @Binding var startDay: Int
    let currency: String
    @State private var typing = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            MRTitle(T("q.income.title"))
            amount.padding(.top, 16)
            MRRule(color: MR.line).padding(.top, 4)
            Text(T("q.income.sub")).mr(.note).foregroundStyle(MR.sub).mrWrap().padding(.top, 8)
            Menu {
                DayOfMonthPicker(day: $startDay)
            } label: { MRChoiceRow(title: T("q.start.title"), value: T("setup.day", startDay), first: true) }
                .padding(.top, MRGrid.isSmall ? 8 : 16)
            Text(T("q.start.sub")).mr(.note).foregroundStyle(MR.sub).mrWrap().padding(.top, -8)
        }
        .padding(.horizontal, MRGrid.margin)
        .task {
            await MRKeyboard.settle()
            typing = true
        }
    }

    /// Große Zahl zum Tippen, Währung direkt dahinter.
    private var amount: some View {
        let shown = income.isEmpty ? "0" : AmountTyping().shown(income)
        let n = BigNumber(shown, type: .figure, symbol: MRCurrency.symbol(currency), cursor: true, typeSize: typeSize, width: MRGrid.inner)
        let font = MRAmountEntry.font(n.size)
        let above = (n.line - font.lineHeight) / 2
        return ZStack(alignment: Alignment(horizontal: .leading, vertical: .firstTextBaseline)) {
            MRAmountEntry(label: T("profile.income"), identifier: "income", raw: $income, isTyping: $typing, size: n.size)
                .frame(height: font.lineHeight)
                .padding(.vertical, above)
                .alignmentGuide(.firstTextBaseline) { _ in above + font.ascender }
            Text(MRCurrency.symbol(currency)).font(MRFace.regular.font(n.unit)).foregroundStyle(MR.sub)
                .padding(.vertical, (n.line - MRFace.regular.ui(n.unit).lineHeight) / 2)
                .padding(.leading, MRAmountEntry.width(shown, size: n.size) + 12)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
        .padding(.leading, -n.shift)
        .padding(.vertical, -1)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .onTapGesture { typing = true }
    }
}

private struct FixedPage: View {
    @Binding var rows: [SetupRow]
    let currency: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            MRTitle(T("q.fixed.title"))
            Text(T("setup.intro").mrTied).mr(.text).foregroundStyle(MR.sub).mrWrap().padding(.top, 8).padding(.bottom, 12)
            ForEach($rows) { $row in
                MRFormRow(title: row.suggestion.title, first: row.id == rows.first?.id) {
                    Menu {
                        DayOfMonthPicker(day: $row.day)
                    } label: { day(row.day) }
                        .accessibilityLabel(row.suggestion.title + ", " + T("edit.date") + ": " + T("setup.day", row.day))
                } value: {
                    MRAmountField(label: row.suggestion.title, text: $row.amount.text, currency: currency, prompt: T("profile.income.none"))
                }
            }
        }
        .padding(.horizontal, MRGrid.margin)
    }

    /// „am 1. ⌄“ unter dem Namen.
    private func day(_ value: Int) -> some View {
        HStack(spacing: 4) {
            Text(T("setup.day", value)).mr(.note)
            MRIcon(glyph: .chevronDown, size: 14, large: 24, lineWidth: 1.9)
        }
        .foregroundStyle(MR.ac)
        .fixedSize()
        .mrTap(13, 8)
    }
}

/// Tag im Monat (1–28) zum Auswählen in einem Menü.
struct DayOfMonthPicker: View {
    @Binding var day: Int

    var body: some View {
        Picker(selection: $day) {
            ForEach(1...28, id: \.self) { Text(T("setup.day", $0)).tag($0) }
        } label: { EmptyView() }
    }
}
