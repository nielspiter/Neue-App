import SwiftUI
import PhotoCore

/// Einstieg in drei ruhigen Seiten: worum es geht, wie viel Geld ab wann kommt, was fest abgeht.
/// Schreibt erst am Ende. Wer die Begrüßung später noch einmal ansieht, findet seine Werte vor.
struct Einstieg: View {
    let onDone: () -> Void

    @Environment(BudgetStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var page = min(2, max(0, UserDefaults.standard.integer(forKey: "shotPage")))
    @State private var income = AmountInput()
    @State private var startDay = 1
    @State private var rows: [SetupRow] = FixedSuggestion.onboarding.map { SetupRow(suggestion: $0) }
    @State private var loaded = false

    var body: some View {
        VStack(spacing: 0) {
            if page > 0 {
                HStack {
                    Button { go(page - 1) } label: {
                        MRIcon(glyph: .chevronLeft, size: 24).foregroundStyle(MR.ink)
                            .frame(minWidth: 44, minHeight: 44, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("common.back"))
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 6)
            }
            ScrollView {
                Group {
                    switch page {
                    case 0: WelcomePage()
                    case 1: MoneyPage(income: $income.text, startDay: $startDay, currency: store.currency)
                    default: FixedPage(rows: $rows, currency: store.currency)
                    }
                }
                .padding(.bottom, 24)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)
            Button(action: forward) { Text(T(page == 2 ? "setup.go" : page == 0 ? "setup.begin" : "q.finish")) }
                .buttonStyle(MRButtonStyle(kind: .primary))
                .accessibilityIdentifier("continue")
                .padding(.horizontal, 24)
                .padding(.top, 10)
                .padding(.bottom, 10)
        }
        .mrScreen()
        .onAppear(perform: load)
    }

    private func forward() {
        MRKeyboard.dismiss()
        if page < 2 { go(page + 1) } else { finish() }
    }

    private func go(_ new: Int) {
        if reduceMotion { page = new } else { withAnimation(.easeInOut(duration: 0.25)) { page = new } }
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        startDay = store.monthStartDay
        if store.monthlyIncome > 0 { income = AmountInput(store.monthlyIncome) }
        if store.isEmpty, let code = Locale.current.currency?.identifier, MRCurrency.codes.contains(code) { store.setCurrency(code) }
        // Schon eingetragene Fixkosten nicht noch einmal anbieten.
        let names = Set(store.fixed.map(\.name))
        rows.removeAll { names.contains($0.suggestion.title) }
        if UserDefaults.standard.object(forKey: "shotPage") != nil {
            income = AmountInput(2340)
            for (i, amount) in ["780", "64", "15"].enumerated() where rows.indices.contains(i) { rows[i].amount = AmountInput(typed: amount) }
        }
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
        VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: "Quedo").mr(.sectionHead).foregroundStyle(MR.ac)
                .padding(.horizontal, 24)
                .padding(.top, 22)
            RampSketch()
                .frame(height: typeSize.isAccessibilitySize ? 110 : 250)
                .padding(.top, typeSize.isAccessibilitySize ? 16 : 30)
            Text(T("q.welcome.title")).mr(.headline).foregroundStyle(MR.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.horizontal, 24)
                .padding(.top, 34)
            Text(T("q.welcome.line")).mr(.bodyLarge).foregroundStyle(MR.sub)
                .fixedSize(horizontal: false, vertical: true)
                // Bei größter Schrift passt der ganze Satz über den Knopf.
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .padding(.horizontal, 24)
                .padding(.top, 10)
        }
    }
}

private struct MoneyPage: View {
    @Binding var income: String
    @Binding var startDay: Int
    let currency: String
    @FocusState private var typing: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            MRTitle(T("q.income.title"))
                .padding(.top, 14)
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                TextField(T("profile.income"), text: $income, prompt: MRPrompt("0"))
                    .keyboardType(.decimalPad)
                    .font(MR.font(.figure))
                    .foregroundStyle(MR.ink)
                    .focused($typing)
                    // So breit wie die Zahl: Das Währungszeichen steht direkt dahinter.
                    .fixedSize()
                    .accessibilityIdentifier("income")
                Text(MRCurrency.symbol(currency)).mr(.unit).foregroundStyle(MR.sub).accessibilityHidden(true)
                Spacer(minLength: 0)
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .contentShape(Rectangle())
            .onTapGesture { typing = true }
            .padding(.top, 26)
            MRRule(color: MR.line)
            Text(T("q.income.sub")).mr(.note).foregroundStyle(MR.sub)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)
            MRRow {
                Text(T("q.start.title")).mr(.bodyLarge).foregroundStyle(MR.ink).fixedSize(horizontal: false, vertical: true)
            } value: {
                DayOfMonthMenu(day: $startDay)
            }
            .padding(.top, 30)
            Text(T("q.start.sub")).mr(.note).foregroundStyle(MR.sub)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 24)
    }
}

private struct FixedPage: View {
    @Binding var rows: [SetupRow]
    let currency: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            MRTitle(T("q.fixed.title"))
                .padding(.top, 14)
            Text(T("setup.intro")).mr(.bodyLarge).foregroundStyle(MR.sub)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
                .padding(.bottom, 14)
            ForEach($rows) { $row in
                MRRow(minHeight: 66) {
                    VStack(alignment: .leading, spacing: 0) {
                        Text(row.suggestion.title).mr(.bodyLarge).foregroundStyle(MR.ink)
                        DayOfMonthMenu(day: $row.day, type: .note, isChip: true).padding(.vertical, -5)
                            .accessibilityLabel(row.suggestion.title + ", " + T("edit.date") + ": " + T("setup.day", row.day))
                    }
                } value: {
                    MRAmountField(label: row.suggestion.title, text: $row.amount.text, currency: currency, type: .potAmount)
                }
                MRRule()
            }
        }
        .padding(.horizontal, 24)
    }
}
