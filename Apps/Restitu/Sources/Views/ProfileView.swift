import SwiftUI
import SwiftData
import PhotoCore

/// „Ich“ (Platz 1 = V2 „Auf diesem iPhone“): Zahlen als ein Satz (Auflage 4), Sprache, Erinnerungen, Aussehen, Datenblatt.
struct ProfileView: View {
    @Environment(\.modelContext) private var context
    @Query private var cases: [CaseFile]
    @AppStorage(AppLang.key) private var language = ""
    @AppStorage(Prefs.remindersKey) private var reminders = true
    @AppStorage(Prefs.appearanceKey) private var appearance = 0

    var body: some View {
        NavigationStack {
            CoreSettingsView(layout: CoreSettingsLayout(order: [.app, .subscription, .privacy, .help, .legal]),
                             onDeleteAllData: deleteAll) {
                Section {
                    Text(summary).font(Typo.text(17, .regular, .body)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.vertical, 4)
                } header: {
                    Text(T("tab.me")).font(Typo.head(32)).foregroundStyle(Palette.ink).textCase(nil)
                }

                Section(T("me.settings")) {
                    Picker(selection: $language) {
                        Text(T("settings.language.system")).tag("")
                        ForEach(AppLang.codes, id: \.self) { Text(AppLang.nativeName($0)).tag($0) }
                    } label: {
                        Label(T("settings.language"), systemImage: "character.bubble")
                    }
                    .accessibilityIdentifier("languagePicker")
                    .listRowSeparatorTint(Palette.line)
                    Toggle(isOn: $reminders) {
                        Label(T("settings.reminders"), systemImage: "bell")
                    }
                    .listRowSeparatorTint(Palette.line)
                    .onChange(of: reminders) { _, on in
                        Task {
                            if on { _ = await Reminders.requestPermission() }
                            await ReminderPlanner.refresh(cases: cases)
                        }
                    }
                    Picker(selection: $appearance) {
                        Text(T("settings.appearance.system")).tag(0)
                        Text(T("settings.appearance.light")).tag(1)
                        Text(T("settings.appearance.dark")).tag(2)
                    } label: {
                        Label(T("settings.appearance"), systemImage: "moon")
                    }
                }

                Section {
                    NavigationLink { DataSheetView() } label: {
                        Label(T("me.datasheet"), systemImage: "iphone")
                    }
                } footer: {
                    Text(T("me.local")).font(Typo.text(13, .regular, .footnote))
                }
            }
            // Lauf 2 D4: heller kühler Grund #F6F7F9 statt Systemgrau, weiße Karten. Feine Linien #ECEDF0 nur in den Zeilen
            // der App (an der Liste selbst wirkt `listRowSeparatorTint` nicht); Kern-Zeilen und Eckenradius legt der Kern fest.
            .scrollContentBackground(.hidden)
            .background(Palette.card.ignoresSafeArea())
        }
    }

    /// „Auf diesem iPhone: 4 Akten, davon 2 offen. 2026 zurückgeholt: 422,48 €.“
    private var summary: String {
        let year = Calendar.current.component(.year, from: .now)
        return T("me.summary", cases.count, cases.filter(\.isOpen).count, String(year), Ledger.recovered(cases, year: year).money())
    }

    private func deleteAll() {
        try? context.delete(model: CaseFile.self)
        try? context.save()
    }
}

/// Datenblatt: was wo bleibt (SOLL.md, Datenschutz). Nichts verlässt das iPhone.
struct DataSheetView: View {
    var body: some View {
        List {
            ForEach(["ds.cases", "ds.pass", "ds.letters", "ds.reminders", "ds.catalog", "ds.purchase"], id: \.self) { key in
                VStack(alignment: .leading, spacing: 4) {
                    Text(T(key)).font(Typo.text(16, .medium, .body))
                    Text(T(key + ".where")).font(Typo.text(14, .regular, .subheadline)).foregroundStyle(Palette.muted)
                }
                .padding(.vertical, 4)
            }
        }
        .navigationTitle(T("me.datasheet"))
    }
}
