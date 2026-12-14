import SwiftUI
import PhotoCore

/// „Profil“ – Platz 1 v2 „Dein Monat als Satz“ (`entwuerfe/bilder/profil-2.jpg`), geöffnet oben rechts auf „Monat“.
/// Oben der Satz mit unterstrichenen Werten (antippen = ändern), darunter Daten, Aussehen, Abo;
/// danach die Profil-Blöcke des Kerns (Abo, Datenschutz, Hilfe, Rechtliches, Alle Daten löschen).
struct ProfileView: View {
    @Environment(BudgetStore.self) private var store
    @AppStorage(MRLanguage.key) private var language = ""
    @AppStorage(MRStil.key) private var stil = ""
    @State private var csvURL: URL?
    @State private var monthSheet: MonthValue?

    /// Welcher Wert im Satz angetippt wurde.
    enum MonthValue: String, Identifiable {
        case start, income
        var id: String { rawValue }
    }

    var body: some View {
        CoreSettingsView(appSectionFirst: true, onDeleteAllData: { store.eraseAll() }) {
            Section {
                sentenceBlock
                    .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 16, trailing: 20))
                myData
                    .listRowInsets(EdgeInsets(top: 4, leading: 20, bottom: 12, trailing: 20))
                subscription
                    .listRowInsets(EdgeInsets(top: 4, leading: 20, bottom: 12, trailing: 20))
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            // Mehrere Knöpfe je Zeile: jeder nur für sich antippbar.
            .buttonStyle(.plain)
        }
        .scrollContentBackground(.hidden)
        .mrScreen()
        .tint(MR.ink)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(T("profile.title")).mr(.titleSmall).foregroundStyle(MR.ink)
                    .accessibilityAddTraits(.isHeader)
            }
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

    // MARK: Satz

    private var sentenceBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            MRField(T("profile.myMonth"))
            Text(sentence)
                .mr(.sentence)
                .lineSpacing(9)
                .foregroundStyle(MR.ink)
                .tint(MR.ink)
                .fixedSize(horizontal: false, vertical: true)
                .environment(\.openURL, OpenURLAction { url in
                    switch url.host {
                    case "start": monthSheet = .start
                    case "income": monthSheet = .income
                    default: return .discarded
                    }
                    return .handled
                })
            Text(T("profile.tapHint")).mr(.note).foregroundStyle(MR.mute)
        }
    }

    /// „Er beginnt am 1., bringt 2.340,00 €, und nach den Fixkosten bleiben 1.368,82 € für den Alltag.“
    /// Die ersten beiden Werte sind unterstrichene Verweise (öffnen das Ändern-Blatt), der dritte ist hervorgehoben.
    private var sentence: AttributedString {
        let s = store.summary()
        let code = store.currency
        let free = max(0, s.income - s.fixed)
        let markers: [Character] = ["\u{E000}", "\u{E001}", "\u{E002}"]
        let raw = T("profile.sentence2", String(markers[0]), String(markers[1]), String(markers[2]))
        let values: [(text: String, link: URL?)] = [
            (text: "\(store.monthStartDay).", link: URL(string: "monatsrest://start")),
            (text: store.monthlyIncome > 0 ? store.monthlyIncome.money(code) : T("profile.income.placeholder"),
             link: URL(string: "monatsrest://income")),
            (text: free.money(code), link: nil)
        ]
        var out = AttributedString()
        var plain = ""
        for ch in raw {
            if let index = markers.firstIndex(of: ch) {
                out += AttributedString(plain)
                plain = ""
                out += Self.piece(values[index].text, link: values[index].link)
            } else {
                plain.append(ch)
            }
        }
        out += AttributedString(plain)
        return out
    }

    private static func piece(_ text: String, link: URL?) -> AttributedString {
        var piece = AttributedString(text)
        if let link {
            piece[AttributeScopes.FoundationAttributes.LinkAttribute.self] = link
            piece[AttributeScopes.SwiftUIAttributes.UnderlineStyleAttribute.self] = Text.LineStyle.single
        } else {
            piece[AttributeScopes.SwiftUIAttributes.FontAttribute.self] = MR.font(.sentenceStrong)
        }
        return piece
    }

    // MARK: Daten

    private var myData: some View {
        VStack(alignment: .leading, spacing: 0) {
            MRField(T("profile.myData")).padding(.bottom, 10)
            HStack(alignment: .top, spacing: 10) {
                MRIcon(glyph: .lock, size: 18).foregroundStyle(MR.ink)
                Text(T("profile.local")).mr(.note).foregroundStyle(MR.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.bottom, 8)
            if let csvURL, !store.entries.isEmpty {
                ShareLink(item: csvURL) {
                    row(T("profile.export")) { EmptyView() }
                }
            } else {
                Text(T("profile.export.empty")).mr(.note).foregroundStyle(MR.mute)
                    .padding(.vertical, 12)
            }
            MRRule()
            currencyLanguageRow
            MRRule()
            styleRow
            MRRule()
        }
    }

    private var currencyLanguageRow: some View {
        HStack(spacing: 8) {
            Text(T("profile.currencyLanguage")).mr(.body).foregroundStyle(MR.ink)
                .lineLimit(1).minimumScaleFactor(0.8)
            Spacer(minLength: 6)
            Menu {
                ForEach(MRCurrency.codes, id: \.self) { code in
                    Button(MRCurrency.name(code)) { store.setCurrency(code) }
                }
            } label: {
                menuLabel(MRCurrency.symbol(store.currency))
            }
            Text(verbatim: "·").mr(.body).foregroundStyle(MR.mute)
            Menu {
                Picker(selection: $language) {
                    ForEach(MRLanguage.codes, id: \.self) { Text(MRLanguage.name($0)).tag($0) }
                } label: {
                    EmptyView()
                }
            } label: {
                menuLabel(MRLanguage.name(language))
            }
        }
        .frame(minHeight: 48)
    }

    private var styleRow: some View {
        HStack(spacing: 8) {
            Text(T("profile.style")).mr(.body).foregroundStyle(MR.ink)
            Spacer(minLength: 6)
            Menu {
                Picker(selection: $stil) {
                    ForEach(MRStil.allCases) { s in
                        Text(T(s.titleKey)).tag(s.storedValue)
                    }
                } label: {
                    EmptyView()
                }
            } label: {
                menuLabel(T(MRStil.current.titleKey))
            }
        }
        .frame(minHeight: 48)
    }

    private func menuLabel(_ title: String) -> some View {
        HStack(spacing: 4) {
            Text(title).mr(.body).lineLimit(1).minimumScaleFactor(0.7)
            MRIcon(glyph: .chevronDown, size: 12)
        }
        .foregroundStyle(MR.sub)
        .frame(minHeight: 44)
    }

    private func row<Trailing: View>(_ title: String, @ViewBuilder trailing: () -> Trailing) -> some View {
        HStack(spacing: 8) {
            Text(title).mr(.body).foregroundStyle(MR.ink)
            Spacer(minLength: 6)
            trailing()
            MRIcon(glyph: .chevronRight, size: 14).foregroundStyle(MR.mute)
        }
        .frame(minHeight: 48)
        .contentShape(Rectangle())
    }

    // MARK: Abo

    private var subscription: some View {
        VStack(alignment: .leading, spacing: 8) {
            MRField(T("profile.subscription"))
            (Text(T("profile.free.label") + " ").font(MR.font(.bodyStrong))
                + Text(T("profile.free", AppRecipe.freePots, AppRecipe.freeReceiptsPerMonth)).font(MR.font(.body)))
                .foregroundStyle(MR.ink)
                .fixedSize(horizontal: false, vertical: true)
            (Text(T("profile.full.label") + " ").font(MR.font(.bodyStrong))
                + Text(T("profile.full")).font(MR.font(.body)))
                .foregroundStyle(MR.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("profile.noAdvice")).mr(.note).foregroundStyle(MR.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
        }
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
            .tint(MR.ink)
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
            .tint(MR.ink)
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
