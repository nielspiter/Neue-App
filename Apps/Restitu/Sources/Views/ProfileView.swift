import SwiftUI
import SwiftData
import PhotoCore

/// „Ich“ (Platz 1 = V2 „Auf diesem iPhone“): Zahlen als ein Satz (Auflage 4), Sprache, Erinnerungen, Aussehen, Datenblatt.
@MainActor
struct ProfileView: View {
    @Environment(\.modelContext) private var context
    @Query private var cases: [CaseFile]
    @AppStorage(AppLang.key) private var language = ""
    @AppStorage(Prefs.remindersKey) private var reminders = true
    @AppStorage(Prefs.appearanceKey) private var appearance = 0
    @Environment(\.today) private var today
    @State private var backup: BackupDocument?
    @State private var exporting = false
    @State private var importing = false
    @State private var backupNote: String?
    /// Beim Löschen springt der Schalter auf „an“ zurück; dann nicht nach Mitteilungen fragen.
    @State private var deleting = false

    var body: some View {
        NavigationStack {
            CoreSettingsView(layout: CoreSettingsLayout(order: [.app, .subscription, .privacy, .help, .legal]),
                             onDeleteAllData: deleteAll) {
                // Lauf 5 D5: Kopf ohne eigene Karte – Betrag 40 pt leicht, darunter eine graue Zeile.
                Section {
                } header: {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(T("tab.me")).font(Typo.head(32)).foregroundStyle(Palette.ink)
                        Text(recovered.money()).font(Typo.light(40)).foregroundStyle(Palette.ink)
                            .lineLimit(1).minimumScaleFactor(0.6)
                            .padding(.top, 8)
                            .accessibilityIdentifier("meRecovered")
                        Text(summary).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.subtle)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .textCase(nil)
                    .padding(.bottom, 8)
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
                            if on, !deleting { _ = await Reminders.requestPermission() }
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
                    Button {
                        backup = BackupDocument(cases: cases)
                        exporting = true
                    } label: { Label(T("backup.export"), systemImage: "square.and.arrow.up") }
                        .disabled(cases.isEmpty)
                        .accessibilityIdentifier("backupExport")
                    Button { importing = true } label: { Label(T("backup.import"), systemImage: "square.and.arrow.down") }
                        .accessibilityIdentifier("backupImport")
                } footer: {
                    Text(T("me.local") + " " + T("backup.note")).font(Typo.text(13, .regular, .footnote))
                }
            }
            // Lauf 2 D4: heller kühler Grund #F6F7F9 statt Systemgrau, weiße Karten. Feine Linien #ECEDF0 nur in den Zeilen
            // der App (an der Liste selbst wirkt `listRowSeparatorTint` nicht); Kern-Zeilen und Eckenradius legt der Kern fest.
            .scrollContentBackground(.hidden)
            .background(Palette.card.ignoresSafeArea())
            // Lauf 5 D5: Fußzeile frei über der Leiste.
            .contentMargins(.bottom, 96, for: .scrollContent)
            .statusBarShield(Palette.card)
            .fileExporter(isPresented: $exporting, document: backup, contentType: .json,
                          defaultFilename: "Restitu-\(DayKey.string(today))") { result in
                backup = nil
                if case .success = result { backupNote = T("backup.done") } else { backupNote = T("backup.failed") }
            }
            .fileImporter(isPresented: $importing, allowedContentTypes: [.json]) { result in backupNote = restore(result) }
            .alert(backupNote ?? "", isPresented: Binding(get: { backupNote != nil }, set: { if !$0 { backupNote = nil } })) {
                Button(T("common.done"), role: .cancel) {}
            }
        }
    }

    /// „Auf diesem iPhone: 4 Akten, davon 2 offen. 2026 zurückgeholt: 422,48 €.“
    private var year: Int { Calendar.current.component(.year, from: today) }
    private var recovered: Double { Ledger.recovered(cases, year: year) }

    /// „zurückgeholt 2026 · Akten: 4 · offen: 2“ (Bezeichnung + Zahl: keine Ein-/Mehrzahl-Fehler)
    private var summary: String {
        T("me.header", String(year), cases.count, cases.filter(\.isOpen).count)
    }

    /// Alles weg: Akten, geplante und gezeigte Mitteilungen, eigene Einstellungen (Sprache, Aussehen, Erinnerungen, Auswahl vom Start).
    private func deleteAll() {
        deleting = true
        ReminderPlanner.cancelAll()
        for file in cases { context.delete(file) }
        try? context.save()
        Prefs.reset()
    }

    private func restore(_ result: Result<URL, Error>) -> String {
        guard case .success(let url) = result else { return T("backup.failed") }
        let scoped = url.startAccessingSecurityScopedResource()
        defer { if scoped { url.stopAccessingSecurityScopedResource() } }
        guard let data = try? Data(contentsOf: url), let records = BackupDocument.read(data) else { return T("backup.unreadable") }
        let known = Set(cases.map(\.uuid))
        let fresh = records.filter { !known.contains($0.uuid) }
        fresh.forEach { context.insert($0.makeCase()) }
        try? context.save()
        return T("backup.imported", fresh.count)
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
