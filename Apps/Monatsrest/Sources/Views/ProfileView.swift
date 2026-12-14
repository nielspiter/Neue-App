import SwiftUI
import PhotoCore

/// „Profil“ – Platz 1 Variante 2 „Formularblatt“ (`entwuerfe/bilder/profil-2.jpg`), geöffnet oben rechts auf „Monat“.
/// Oben „Dein Monat in einem Satz“, darunter das Formularblatt; danach die Profil-Blöcke des Kerns
/// (Abo, Datenschutz, Hilfe, Rechtliches, Alle Daten löschen).
struct ProfileView: View {
    @Environment(BudgetStore.self) private var store
    @AppStorage(MRLanguage.key) private var language = ""
    @AppStorage(MRStil.key) private var stil = ""
    @State private var incomeText = ""
    @State private var csvURL: URL?
    @FocusState private var incomeFocused: Bool

    var body: some View {
        CoreSettingsView(appSectionFirst: true, onDeleteAllData: { store.eraseAll() }) {
            Section {
                sentence
                    .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 12, trailing: 16))
                myMonth
                    .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 8, trailing: 16))
                myData
                    .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 8, trailing: 16))
                subscription
                    .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 12, trailing: 16))
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            // Mehrere Knöpfe je Zeile: jeder nur für sich antippbar.
            .buttonStyle(.plain)
        }
        .scrollContentBackground(.hidden)
        .mrScreen()
        .tint(MR.ac)
        .navigationTitle(T("profile.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .onAppear {
            incomeText = store.monthlyIncome > 0 ? store.monthlyIncome.plain : ""
            csvURL = writeCSV()
        }
        .onChange(of: incomeFocused) { _, focused in
            if !focused { saveIncome() }
        }
    }

    // MARK: Satz

    private var sentence: some View {
        let s = store.summary()
        let name = store.now().monthName
        let text = s.rest > 0
            ? T("profile.sentence", name, s.rest.whole + " " + MRCurrency.symbol(store.currency), s.perDay.money(store.currency))
            : T("profile.sentence.none", name)
        return Text(text)
            .mr(.figure)
            .foregroundStyle(MR.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    // MARK: Mein Monat

    private var myMonth: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionTitle(T("profile.myMonth"))
            fieldRow(T("profile.startDay")) {
                HStack(spacing: 10) {
                    Button { store.setMonthStartDay(store.monthStartDay - 1) } label: { stepGlyph("−") }
                        .disabled(store.monthStartDay <= 1)
                        .accessibilityLabel(T("profile.startDay.earlier"))
                    DigitBoxes(text: String(format: "%02d", store.monthStartDay))
                    Button { store.setMonthStartDay(store.monthStartDay + 1) } label: { stepGlyph("+") }
                        .disabled(store.monthStartDay >= 28)
                        .accessibilityLabel(T("profile.startDay.later"))
                    Spacer(minLength: 6)
                    Text(T("profile.startDay.hint")).mr(.note).foregroundStyle(MR.sub)
                        .multilineTextAlignment(.trailing)
                }
            }
            MRRule()
            fieldRow(T("profile.income")) {
                HStack {
                    TextField(T("profile.income.placeholder"), text: $incomeText)
                        .keyboardType(.decimalPad)
                        .focused($incomeFocused)
                        .font(MR.font(.moneyLarge))
                        .foregroundStyle(MR.ink)
                    Text(MRCurrency.symbol(store.currency)).mr(.money).foregroundStyle(MR.ink)
                    if incomeFocused {
                        Button(T("common.done")) { incomeFocused = false }
                            .font(MR.font(.bodyBold))
                            .foregroundStyle(MR.ink)
                    }
                }
            }
            MRRule()
            fieldRow(T("profile.currencyLanguage")) {
                HStack(spacing: 12) {
                    Menu {
                        ForEach(MRCurrency.codes, id: \.self) { code in
                            Button(MRCurrency.name(code)) { store.setCurrency(code) }
                        }
                    } label: {
                        menuLabel(MRCurrency.name(store.currency))
                    }
                    Text(verbatim: "·").mr(.body).foregroundStyle(MR.sub)
                    Menu {
                        Picker(selection: $language) {
                            ForEach(MRLanguage.codes, id: \.self) { Text(MRLanguage.name($0)).tag($0) }
                        } label: {
                            EmptyView()
                        }
                    } label: {
                        menuLabel(MRLanguage.name(language))
                    }
                    Spacer(minLength: 0)
                }
            }
            MRRule()
            fieldRow(T("profile.style")) {
                Menu {
                    Picker(selection: $stil) {
                        ForEach(MRStil.allCases) { s in
                            Text(T(s.titleKey)).tag(s == .ueberweisung ? "" : s.rawValue)
                        }
                    } label: {
                        EmptyView()
                    }
                } label: {
                    HStack {
                        menuLabel(T(MRStil.current.titleKey))
                        Spacer(minLength: 0)
                    }
                }
            }
            MRRule()
        }
    }

    private func stepGlyph(_ s: String) -> some View {
        Text(verbatim: s)
            .mr(.digit)
            .foregroundStyle(MR.ink)
            .frame(width: 36, height: 36)
            .contentShape(Rectangle())
    }

    private func menuLabel(_ title: String) -> some View {
        HStack(spacing: 4) {
            Text(title).mr(.bodyStrong).lineLimit(1).minimumScaleFactor(0.7)
            MRIcon(glyph: .chevronDown, size: 12)
        }
        .foregroundStyle(MR.ink)
        .frame(minHeight: 44)
    }

    // MARK: Meine Daten

    private var myData: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle(T("profile.myData"))
            HStack(alignment: .top, spacing: 10) {
                MRIcon(glyph: .lock, size: 18).foregroundStyle(MR.ink)
                Text(T("profile.local")).mr(.body).foregroundStyle(MR.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let csvURL, !store.entries.isEmpty {
                ShareLink(item: csvURL) {
                    HStack(spacing: 8) {
                        MRIcon(glyph: .share, size: 18)
                        Text(T("profile.export"))
                    }
                }
                .buttonStyle(MRButtonStyle(kind: .frame, compact: true))
            } else {
                Text(T("profile.export.empty")).mr(.note).foregroundStyle(MR.sub)
            }
        }
    }

    // MARK: Abo

    private var subscription: some View {
        VStack(alignment: .leading, spacing: 6) {
            sectionTitle(T("profile.subscription"))
            (Text(T("profile.free.label") + " ").bold() + Text(T("profile.free", AppRecipe.freePots, AppRecipe.freeReceiptsPerMonth)))
                .mr(.note).foregroundStyle(MR.ink)
                .fixedSize(horizontal: false, vertical: true)
            (Text(T("profile.full.label") + " ").bold() + Text(T("profile.full")))
                .mr(.note).foregroundStyle(MR.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("profile.noAdvice")).mr(.note).foregroundStyle(MR.sub)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Bausteine

    private func sectionTitle(_ title: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).mr(.section).foregroundStyle(MR.ink)
                .accessibilityAddTraits(.isHeader)
            MRRule(strong: true)
        }
        .padding(.top, 6)
    }

    private func fieldRow<Content: View>(_ name: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            MRField(name)
            content()
        }
        .padding(.vertical, 10)
    }

    private func saveIncome() {
        let value = Decimal.parse(incomeText) ?? 0
        guard value != store.monthlyIncome else { return }
        store.setMonthlyIncome(value)
        incomeText = value > 0 ? value.plain : ""
    }

    /// CSV-Datei im Zwischenspeicher (wird nur geteilt, wenn der Nutzer es selbst tut).
    private func writeCSV() -> URL? {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("Monatsrest.csv")
        do {
            try store.csv().write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            return nil
        }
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
                                Text(s.title).mr(.bodyBold)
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
            .tint(MR.ac)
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
