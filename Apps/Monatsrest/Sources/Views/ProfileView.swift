import SwiftUI
import PhotoCore

/// „Profil“ – Tagspur 7-a „Mein Monat“ (`entwuerfe/astra/profil-a.jpg`), geöffnet oben rechts auf „Monat“.
/// Zuerst die Berechnungsgrundlagen (Monatsbeginn, Geld im Monat, Währung, Sprache, Aussehen), dann die Daten
/// (Export, ehrlicher Datenschutz-Satz) und das Abo; danach die Profil-Blöcke des Kerns (Abo, Datenschutz, Hilfe,
/// Rechtliches, Alle Daten löschen).
struct ProfileView: View {
    @Environment(BudgetStore.self) private var store
    @AppStorage(MRLanguage.key) private var language = ""
    @AppStorage(MRStil.key) private var stil = ""
    @State private var csvURL: URL?
    @AppStorage(MRPrivacy.lockKey) private var lockOn = false
    @AppStorage(MRPrivacy.hideKey) private var hideAmounts = false
    @State private var monthSheet: MonthValue?

    /// Welcher Wert geändert werden soll.
    enum MonthValue: String, Identifiable {
        case start, income
        var id: String { rawValue }
    }

    var body: some View {
        CoreSettingsView(appSectionFirst: true, onDeleteAllData: { store.eraseAll() }) {
            Section {
                titleBlock
                    .listRowInsets(EdgeInsets(top: 4, leading: 24, bottom: 8, trailing: 24))
                myMonth
                    .listRowInsets(EdgeInsets(top: 8, leading: 24, bottom: 8, trailing: 24))
                myData
                    .listRowInsets(EdgeInsets(top: 8, leading: 24, bottom: 8, trailing: 24))
                subscription
                    .listRowInsets(EdgeInsets(top: 8, leading: 24, bottom: 16, trailing: 24))
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            // Mehrere Knöpfe je Zeile: jeder nur für sich antippbar.
            .buttonStyle(.plain)
        }
        .scrollContentBackground(.hidden)
        .mrScreen()
        .tint(MR.active)
        .toolbar {
            ToolbarItem(placement: .principal) { EmptyView() }
        }
        .navigationTitle(T("profile.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .onAppear { csvURL = writeCSV() }
        .sheet(item: $monthSheet) { value in
            MonthValuesSheet(startDay: store.monthStartDay, income: store.monthlyIncome, focusIncome: value == .income)
                .presentationDetents([.medium])
        }
    }

    // MARK: Titel

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("profile.title")).mr(.title).foregroundStyle(MR.ink)
                .accessibilityAddTraits(.isHeader)
            Text(T("profile.noAccount")).mr(.body).foregroundStyle(MR.sub)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Dein Monat

    private var myMonth: some View {
        let code = store.currency
        let income = store.monthlyIncome > 0 ? store.monthlyIncome.money(code) : T("profile.income.placeholder")
        return VStack(alignment: .leading, spacing: 0) {
            MRSectionHead(title: T("profile.yourMonth"))
                .padding(.bottom, 4)
            Button { monthSheet = .start } label: {
                ProfileRow(title: T("profile.monthStart"), value: T("profile.monthStart.value", store.monthStartDay))
            }
            Text(T("profile.monthStart.hint")).mr(.note).foregroundStyle(MR.sub)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 8)
            MRRule()
            Button { monthSheet = .income } label: {
                ProfileRow(title: T("profile.income"), value: income)
            }
            MRRule()
            currencyRow
            MRRule()
            languageRow
            MRRule()
            styleRow
        }
    }

    private var currencyRow: some View {
        Menu {
            ForEach(MRCurrency.codes, id: \.self) { code in
                Button(MRCurrency.name(code)) { store.setCurrency(code) }
            }
        } label: {
            ProfileRow(title: T("profile.currency"), value: MRCurrency.name(store.currency))
        }
    }

    private var languageRow: some View {
        Menu {
            Picker(selection: $language) {
                ForEach(MRLanguage.codes, id: \.self) { Text(MRLanguage.name($0)).tag($0) }
            } label: {
                EmptyView()
            }
        } label: {
            ProfileRow(title: T("profile.language"), value: MRLanguage.name(language))
        }
    }

    private var styleRow: some View {
        Menu {
            Picker(selection: $stil) {
                ForEach(MRStil.allCases) { s in
                    Text(T(s.titleKey)).tag(s.storedValue)
                }
            } label: {
                EmptyView()
            }
        } label: {
            ProfileRow(title: T("profile.style"), value: T(MRStil.current.titleKey))
        }
    }

    // MARK: Deine Daten

    private var myData: some View {
        VStack(alignment: .leading, spacing: 0) {
            MRSectionHead(title: T("profile.yourData"))
                .padding(.bottom, 4)
            if let csvURL, !store.entries.isEmpty {
                ShareLink(item: csvURL) {
                    exportRow
                }
            } else {
                Text(T("profile.export.empty")).mr(.note).foregroundStyle(MR.sub)
                    .padding(.vertical, 12)
            }
            MRRule()
            if MRPrivacy.canLock {
                toggleRow(T("profile.lock"), T("profile.lock.sub"), isOn: $lockOn)
                MRRule()
            }
            toggleRow(T("profile.hide"), T("profile.hide.sub"), isOn: $hideAmounts)
            MRRule()
            HStack(alignment: .top, spacing: 10) {
                MRIcon(glyph: .lock, size: 18).foregroundStyle(MR.ac)
                Text(T("profile.privacy")).mr(.note).foregroundStyle(MR.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, 14)
            .accessibilityElement(children: .combine)
        }
    }

    /// Schalter-Zeile (App-Sperre, Beträge verbergen).
    private func toggleRow(_ title: String, _ sub: String, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title).mr(.bodyLarge).foregroundStyle(MR.ink)
                Text(sub).mr(.note).foregroundStyle(MR.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .tint(MR.ac)
        .frame(minHeight: 56)
    }

    private var exportRow: some View {
        HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                Text(T("profile.export2")).mr(.bodyLarge).foregroundStyle(MR.ink)
                Text(T("profile.export.sub")).mr(.note).foregroundStyle(MR.sub)
            }
            Spacer(minLength: 8)
            HStack(spacing: 6) {
                MRIcon(glyph: .share, size: 18)
                Text(T("profile.share")).mr(.body)
            }
            .foregroundStyle(MR.ac)
        }
        .frame(minHeight: 56)
        .contentShape(Rectangle())
    }

    // MARK: Abo

    private var subscription: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("paywall.headline")).mr(.titleSmall).foregroundStyle(MR.ink)
                .accessibilityAddTraits(.isHeader)
            (Text(T("profile.free.label") + " ").font(MR.font(.bodyStrong))
                + Text(T("profile.free", AppRecipe.freePots, AppRecipe.freeReceiptsPerMonth)).font(MR.font(.body)))
                .foregroundStyle(MR.ink)
                .fixedSize(horizontal: false, vertical: true)
            (Text(T("profile.full.label") + " ").font(MR.font(.bodyStrong))
                + Text(T("profile.full")).font(MR.font(.body)))
                .foregroundStyle(MR.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("profile.noAdvice")).mr(.note).foregroundStyle(MR.sub)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 2)
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .mrSurface()
    }

    /// CSV-Datei im Zwischenspeicher (wird nur geteilt, wenn der Nutzer es selbst tut).
    private func writeCSV() -> URL? {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("Quedo.csv")
        do {
            try store.csv().write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            return nil
        }
    }
}

/// Profil-Zeile: Name links, aktueller Wert rechts in Akzentfarbe mit „›“; bei großer Schrift untereinander.
struct ProfileRow: View {
    let title: String
    let value: String

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) {
                Text(title).mr(.bodyLarge).foregroundStyle(MR.ink).lineLimit(1)
                Spacer(minLength: 8)
                valueLabel
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title).mr(.bodyLarge).foregroundStyle(MR.ink)
                    .fixedSize(horizontal: false, vertical: true)
                valueLabel
            }
        }
        .padding(.vertical, 8)
        .frame(minHeight: 52)
        .contentShape(Rectangle())
    }

    private var valueLabel: some View {
        HStack(spacing: 4) {
            Text(value).mr(.body).lineLimit(1).minimumScaleFactor(0.8)
            MRIcon(glyph: .chevronRight, size: 12)
        }
        .foregroundStyle(MR.ac)
    }
}

/// Blatt zum Ändern von Monatsbeginn und Geld im Monat (aus dem Satz im Profil).
struct MonthValuesSheet: View {
    @Environment(BudgetStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var startDay: Int
    @State private var incomeText: String
    @FocusState private var incomeFocused: Bool
    let focusIncome: Bool

    init(startDay: Int, income: Decimal, focusIncome: Bool) {
        _startDay = State(initialValue: startDay)
        _incomeText = State(initialValue: income > 0 ? income.plain : "")
        self.focusIncome = focusIncome
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Stepper(value: $startDay, in: 1...28) {
                        HStack {
                            Text(T("profile.startDay")).mr(.body)
                            Spacer(minLength: 6)
                            Text(verbatim: "\(startDay).").mr(.value)
                        }
                    }
                } footer: {
                    Text(T("profile.startDay.hint")).mr(.note)
                }
                Section {
                    HStack {
                        Text(T("profile.income")).mr(.body)
                        Spacer(minLength: 6)
                        TextField(T("profile.income.placeholder"), text: $incomeText)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .font(MR.font(.value))
                            .focused($incomeFocused)
                        Text(MRCurrency.symbol(store.currency)).mr(.money)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .mrScreen()
            .tint(MR.active)
            .navigationTitle(T("profile.myMonth"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) { save() }
                }
            }
            .onAppear {
                if focusIncome { incomeFocused = true }
            }
        }
    }

    private func save() {
        if startDay != store.monthStartDay { store.setMonthStartDay(startDay) }
        let value = Decimal.parse(incomeText) ?? 0
        if value != store.monthlyIncome { store.setMonthlyIncome(value) }
        Haptics.success()
        dismiss()
    }
}

/// Erste Einrichtung nach dem Fragebogen: Beträge der gewählten Fixkosten (2–3 Vorschläge), dann direkt zum Monat.
struct FirstSetupView: View {
    @Environment(BudgetStore.self) private var store
    let answers: OnboardingAnswers
    let onContinue: () -> Void
    @State private var amounts: [String: String] = [:]
    @State private var days: [String: Int] = [:]

    private var chosen: [FixedSuggestion] {
        let picked = answers.list("fixed").compactMap(FixedSuggestion.init(rawValue:))
        return picked.isEmpty ? [.rent, .energy, .phone] : picked
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text(T("setup.intro")).mr(.body).foregroundStyle(MR.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Section(T("setup.fixed")) {
                    ForEach(chosen) { s in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(s.title).mr(.bodyStrong)
                                Spacer()
                                TextField(T("setup.amount"), text: Binding(get: { amounts[s.rawValue] ?? "" },
                                                                         set: { amounts[s.rawValue] = $0 }))
                                    .keyboardType(.decimalPad)
                                    .multilineTextAlignment(.trailing)
                                    .font(MR.font(.money))
                                    .frame(maxWidth: 120)
                                Text(MRCurrency.symbol(store.currency)).mr(.money)
                            }
                            Stepper(value: Binding(get: { days[s.rawValue] ?? 1 }, set: { days[s.rawValue] = $0 }), in: 1...28) {
                                Text(T("setup.day", days[s.rawValue] ?? 1)).mr(.note).foregroundStyle(MR.sub)
                            }
                        }
                    }
                }
                Section {
                    Button(T("setup.go")) { finish() }
                        .buttonStyle(MRButtonStyle(kind: .primary))
                        .listRowBackground(Color.clear)
                } footer: {
                    Text(T("setup.later")).mr(.note)
                }
            }
            .scrollContentBackground(.hidden)
            .mrScreen()
            .tint(MR.active)
            .navigationTitle(T("setup.title"))
        }
    }

    private func finish() {
        let cal = Calendar.current
        let now = store.now()
        let comps = cal.dateComponents([.year, .month], from: now)
        for s in chosen {
            guard let amount = Decimal.parse(amounts[s.rawValue] ?? ""), amount > 0 else { continue }
            let day = days[s.rawValue] ?? 1
            let first = cal.date(from: DateComponents(year: comps.year, month: comps.month, day: day)) ?? now
            store.upsertFixed(s.draft(amount: amount, firstDue: first))
        }
        onContinue()
    }
}
