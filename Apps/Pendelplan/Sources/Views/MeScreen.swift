import SwiftUI
import UniformTypeIdentifiers
import PhotoCore

/// Profil: oben wie auf allen Reitern der Titel, darunter eine Karte mit Kindern und Plan. Dann Einstellungen, Schutz und
/// Sicherung. Abo, Datenschutz, Hilfe und „Alle Daten löschen“ (mit Rückfrage) kommen aus dem Kern.
struct MeScreen: View {
    @Environment(CoreServices.self) private var core
    @Environment(DataStore.self) private var store
    @Environment(AppLock.self) private var lock
    @AppStorage(LanguageSettings.storageKey) private var language = ""
    @State private var showReport = false
    @State private var showBackup = false
    @State private var showImport = false
    @State private var importFile: ImportedFile?
    @State private var problem: String?

    var body: some View {
        NavigationStack {
            CoreSettingsView(appSectionFirst: true, onDeleteAllData: deleteEverything) {
                Section {
                    VStack(alignment: .leading, spacing: 14) {
                        ScreenTitle(T("tab.me"))
                        planCard
                    }
                    .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 8, trailing: 0))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                }
                settingsSection
                protectionSection
            }
            .scrollContentBackground(.hidden)
            .background(Style.background.ignoresSafeArea())
            .contentMargins(.top, 12, for: .scrollContent)
            .statusBarCover()
            .tint(Style.action)
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showReport) { ReportSheet() }
            .sheet(isPresented: $showBackup) { BackupSheet() }
            .sheet(item: $importFile) { RestoreSheet(file: $0.data) }
            .fileImporter(isPresented: $showImport, allowedContentTypes: [.data], onCompletion: readBackup)
            .alert(problem ?? "", isPresented: Binding(get: { problem != nil }, set: { if !$0 { problem = nil } })) {
                Button(T("common.ok"), role: .cancel) {}
            }
        }
        .onAppear {
            // Nur für automatische Bildschirmfotos (`-shotSheet report|backup`).
            switch ScreenshotSupport.takeSheet(["report", "backup"]) {
            case "report": showReport = true
            case "backup": showBackup = true
            default: break
            }
        }
    }

    /// Alles weg: Einträge, Belegfotos, Sperre, Sprachwahl, Erinnerungen, zwischengespeicherte Dateien.
    private func deleteEverything() {
        store.deleteAll()
        lock.disable()
        HandoverReminders.sync(store)
        Exports.clear()
        LanguageSettings.select("")
    }

    private func readBackup(_ result: Result<URL, Error>) {
        guard case .success(let url) = result else { return }
        let access = url.startAccessingSecurityScopedResource()
        defer { if access { url.stopAccessingSecurityScopedResource() } }
        if let data = try? Data(contentsOf: url) {
            importFile = ImportedFile(data: data)
        } else {
            problem = T("restore.unreadable")
        }
    }

    // MARK: Karte

    private var childNames: [String] { store.data.children.map(\.name).filter { !$0.isEmpty } }

    /// „Leo & Mia“ / „2-2-5-5 mit Jana“
    private var planCard: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(childNames.isEmpty ? Brand.name : childNames.joined(separator: " & "))
                .font(Style.head(.title3))
                .foregroundStyle(Style.ink)
            Text(store.data.plan.map { T("me.plan", T("model.\($0.model.rawValue)"), store.name(.other)) } ?? T("plan.empty"))
                .font(Style.text(.body))
                .foregroundStyle(Style.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
        .ticket()
        .accessibilityElement(children: .combine)
    }

    // MARK: Einstellungen

    private var settingsSection: some View {
        Section {
            NavigationLink {
                LanguagePicker()
            } label: {
                VStack(alignment: .leading, spacing: 2) {
                    Label(T("me.language"), systemImage: "globe")
                        .font(Style.text(.body))
                        .foregroundStyle(Style.ink)
                    Text(languageValue)
                        .font(Style.text(.footnote))
                        .foregroundStyle(Style.mute)
                }
                .frame(minHeight: Style.tap)
            }
            Picker(selection: Binding(
                get: { store.data.state?.rawValue ?? "" },
                set: { raw in store.update { $0.state = GermanState(rawValue: raw) } }
            )) {
                Text(T("q.state.none")).tag("")
                ForEach(GermanState.allCases) { state in
                    Text(state.officialName).tag(state.rawValue)
                }
            } label: {
                label(T("me.state.holidays"), "map")
            }
            Picker(selection: Binding(
                get: { store.data.currency ?? "EUR" },
                set: { code in store.update { $0.currency = code == "EUR" ? nil : code } }
            )) {
                ForEach(Money2.choices, id: \.self) { code in
                    Text(Self.currencyName(code)).tag(code)
                }
            } label: {
                label(T("me.currency"), "banknote")
            }
            Toggle(isOn: Binding(get: { store.data.handoverReminder == true }, set: { setReminder($0) })) {
                label(T("me.reminder"), "bell")
            }
            row(T("me.report"), symbol: "doc.richtext", value: nil) { showReport = true }
        } header: {
            Text(T("me.section.settings"))
        } footer: {
            Text(T("me.settings.footer"))
        }
    }

    private func label(_ text: String, _ symbol: String) -> some View {
        Label(text, systemImage: symbol)
            .font(Style.text(.body))
            .foregroundStyle(Style.ink)
    }

    /// „Euro (EUR)“ in der Sprache der App.
    static func currencyName(_ code: String) -> String {
        (LanguageSettings.locale.localizedString(forCurrencyCode: code) ?? code) + " (\(code))"
    }

    /// Erinnerung am Abend vor der Übergabe. Fragt erst beim Einschalten nach der Erlaubnis.
    private func setReminder(_ on: Bool) {
        guard on else {
            store.update { $0.handoverReminder = nil }
            return
        }
        store.update { $0.handoverReminder = true }
        Task {
            if await Reminders.requestPermission() {
                HandoverReminders.sync(store)
            } else {
                store.update { $0.handoverReminder = nil }
                problem = T("me.reminder.denied")
            }
        }
    }

    /// „Wie das iPhone (Deutsch)“ oder die gewählte Sprache in Eigenbezeichnung.
    private var languageValue: String {
        if language.isEmpty {
            return T("me.language.system.value", LanguageSettings.nativeName(LanguageSettings.effectiveCode))
        }
        return LanguageSettings.nativeName(language)
    }

    // MARK: Schutz und Sicherung

    private var protectionSection: some View {
        Section {
            Toggle(isOn: Binding(
                get: { lock.isEnabled },
                set: { on in
                    if on {
                        Task {
                            let ok = await lock.enable()
                            if !ok { problem = T("me.lock.failed") }
                        }
                    } else {
                        lock.disable()
                    }
                }
            )) {
                label(T("me.lock", T(AppLock.biometryKey)), "lock")
            }
            .disabled(!AppLock.isAvailable)
            row(T("me.backup"), symbol: "externaldrive", value: nil) { showBackup = true }
            row(T("me.restore"), symbol: "square.and.arrow.down", value: nil) { showImport = true }
        } header: {
            Text(T("me.section.protection"))
        } footer: {
            Text(T("me.protection.footer"))
        }
    }

    private func row(_ title: String, symbol: String, value: String?, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Label(title, systemImage: symbol)
                    .font(Style.text(.body))
                    .foregroundStyle(Style.ink)
                Spacer(minLength: 8)
                if let value {
                    Text(value)
                        .font(Style.number(.footnote, weight: .regular))
                        .foregroundStyle(Style.mute)
                        .multilineTextAlignment(.trailing)
                }
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Style.mute)
                    .accessibilityHidden(true)
            }
            .frame(minHeight: Style.tap)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Sprachauswahl: „Wie das iPhone“ und die acht Sprachen in ihrer eigenen Bezeichnung (keine Kürzel, keine Flaggen).
struct LanguagePicker: View {
    @AppStorage(LanguageSettings.storageKey) private var language = ""

    var body: some View {
        List {
            Section {
                choice(title: T("me.language.system"),
                       detail: T("me.language.current", LanguageSettings.nativeName(LanguageSettings.effectiveCode)),
                       selected: language.isEmpty) { LanguageSettings.select("") }
                ForEach(LanguageSettings.codes, id: \.self) { code in
                    choice(title: LanguageSettings.nativeName(code), detail: nil, selected: language == code) {
                        LanguageSettings.select(code)
                    }
                }
            } footer: {
                Text(T("me.language.footer")).font(Style.text(.footnote))
            }
        }
        .scrollContentBackground(.hidden)
        .background(Style.background.ignoresSafeArea())
        .navigationTitle(T("me.language"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func choice(title: String, detail: String?, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(title).font(Style.text(.body, weight: selected ? .bold : .regular))
                    if let detail {
                        Text(detail).font(Style.text(.footnote)).foregroundStyle(Style.mute)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if selected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 15, weight: .bold))
                        .accessibilityHidden(true)
                }
            }
            .foregroundStyle(Style.ink)
            .frame(minHeight: Style.tap)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

struct ImportedFile: Identifiable {
    let id = UUID()
    let data: Data
}

/// Datensicherung als verschlüsselte Datei.
struct BackupSheet: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var password = ""
    @State private var repeated = ""
    @State private var shareItems: ShareItems?
    @State private var working = false

    private var valid: Bool { password.count >= 8 && password == repeated }

    /// Das Verschlüsseln dauert absichtlich einen Moment (Schutz gegen Durchprobieren) und läuft im Hintergrund.
    private func create() {
        let data = store.data
        let password = self.password
        working = true
        Task {
            let url = await Task.detached { Backup.writeFile(data, password: password) }.value
            working = false
            if let url { shareItems = ShareItems(items: [url]) } else { store.saveFailed = true }
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SecureField(T("backup.password"), text: $password)
                        .textContentType(.newPassword)
                    SecureField(T("backup.repeat"), text: $repeated)
                        .textContentType(.newPassword)
                } footer: {
                    Text(T("backup.footer"))
                }
                Section {
                    Button(T("backup.create")) {
                        create()
                    }
                    .disabled(!valid || working)
                }
            }
            .navigationTitle(T("me.backup"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
            }
            .sheet(item: $shareItems) { items in ShareSheet(items: items.items) }
        }
    }
}

/// Datensicherung einlesen (ersetzt die Daten auf diesem iPhone).
struct RestoreSheet: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let file: Data
    @State private var password = ""
    @State private var failed = false
    @State private var working = false

    private func restore() {
        let file = self.file
        let password = self.password
        working = true
        Task {
            let opened = await Task.detached { try? Backup.open(file, password: password) }.value
            working = false
            if let opened {
                store.replace(with: opened)
                // Auf einem neuen iPhone fehlt die Erlaubnis noch: fragen oder den Schalter ehrlich ausschalten.
                if opened.handoverReminder == true, await !Reminders.requestPermission() {
                    store.update { $0.handoverReminder = nil }
                }
                HandoverReminders.sync(store)
                dismiss()
            } else {
                failed = true
            }
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    SecureField(T("backup.password"), text: $password)
                } footer: {
                    Text(failed ? T("restore.failed") : T("restore.footer"))
                        .foregroundStyle(failed ? Style.warning : Style.mute)
                }
                Section {
                    Button(T("restore.button"), role: .destructive) {
                        restore()
                    }
                    .disabled(password.isEmpty || working)
                }
            }
            .navigationTitle(T("me.restore"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
            }
        }
    }
}
