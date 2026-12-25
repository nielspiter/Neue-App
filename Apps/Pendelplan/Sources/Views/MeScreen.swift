import SwiftUI
import UniformTypeIdentifiers
import PhotoCore

/// Ich: oben Plan und Kinder mit den nächsten zwei Wochen als Häuserzeile, dann der Bericht und die Einstellungen als ruhige
/// Zeilen. Schutz und Sicherung sowie Abo, Datenschutz und Hilfe haben eigene Unterseiten; „Alle Daten löschen“ (mit
/// Rückfrage) kommt aus dem Kern und steht auf der letzten davon.
struct MeScreen: View {
    /// Unterseiten.
    enum Route: Hashable { case language, state, currency, protection, more }

    @Environment(DataStore.self) private var store
    @Environment(AppLock.self) private var lock
    @AppStorage(LanguageSettings.storageKey) private var language = ""
    @State private var path: [Route] = []
    @State private var showReport = false
    @State private var showBackup = false
    @State private var problem: String?

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ScreenTitle(T("tab.me"))
                    planBlock
                        .padding(.top, 14)
                    row(T("me.report")) { showReport = true }
                        .padding(.top, 14)
                    SectionTitle(T("me.section.settings"))
                        .padding(.top, 32)
                        .padding(.bottom, 4)
                    row(T("me.language"), value: languageValue) { path.append(.language) }
                    row(T("me.state.holidays"), value: store.data.state?.officialName ?? T("q.state.none")) { path.append(.state) }
                    row(T("me.currency"), value: Self.currencyName(store.data.currency ?? "EUR")) { path.append(.currency) }
                    reminderRow
                    Text(T("me.settings.footer"))
                        .font(Style.text(.footnote))
                        .foregroundStyle(Style.mute)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 10)
                        .padding(.bottom, 22)
                    row(T("me.section.protection"), value: lock.isEnabled ? T("me.on") : nil) { path.append(.protection) }
                    row(T("me.more")) { path.append(.more) }
                }
                .padding(.horizontal, Style.gutter)
                .padding(.top, 14)
                .padding(.bottom, 26)
            }
            .timecardBackground()
            .statusBarCover()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Route.self) { route in
                page(route)
                    .tint(Style.action)
                    .navigationBarTitleDisplayMode(.inline)
            }
            .sheet(isPresented: $showReport) { ReportSheet() }
            .sheet(isPresented: $showBackup) { BackupSheet() }
            .alert(problem ?? "", isPresented: Binding(get: { problem != nil }, set: { if !$0 { problem = nil } })) {
                Button(T("common.ok"), role: .cancel) {}
            }
        }
        .onAppear {
            // Nur für automatische Bildschirmfotos (`-shotSheet report|backup`, `-shotScrollTo subscription`).
            switch ScreenshotSupport.takeSheet(["report", "backup", "protection"]) {
            case "report": showReport = true
            case "backup": showBackup = true
            case "protection": path = [.protection]
            default: break
            }
            if path.isEmpty, UserDefaults.standard.string(forKey: "shotScrollTo") == "subscription" { path = [.more] }
        }
    }

    @ViewBuilder
    private func page(_ route: Route) -> some View {
        switch route {
        case .language:
            LanguagePicker()
        case .state:
            ChoicePage(title: T("me.state.holidays"),
                       options: [ChoicePage.Option(id: "", title: T("q.state.none"))]
                           + GermanState.allCases.map { ChoicePage.Option(id: $0.rawValue, title: $0.officialName) },
                       selected: store.data.state?.rawValue ?? "") { raw in
                store.update { $0.state = GermanState(rawValue: raw) }
            }
        case .currency:
            ChoicePage(title: T("me.currency"),
                       options: Money2.choices.map { ChoicePage.Option(id: $0, title: Self.currencyName($0)) },
                       selected: store.data.currency ?? "EUR") { code in
                store.update { $0.currency = code == "EUR" ? nil : code }
            }
        case .protection:
            ProtectionPage()
        case .more:
            CoreSettingsView(appSectionFirst: true, onDeleteAllData: deleteEverything) { EmptyView() }
                .scrollContentBackground(.hidden)
                .background(Style.background.ignoresSafeArea())
                .navigationTitle(T("me.more"))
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

    // MARK: Plan

    private var childNames: [String] { store.data.children.map(\.name).filter { !$0.isEmpty } }

    /// „Leo & Mia“ / „2-2-5-5 mit Jana“, darunter die nächsten 14 Tage.
    private var planBlock: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(childNames.isEmpty ? Brand.name : childNames.joined(separator: " & "))
                .font(Style.head(.title3))
                .foregroundStyle(Style.ink)
            Text(store.data.plan.map { T("me.plan", T("model.\($0.model.rawValue)"), store.name(.other)) } ?? T("plan.empty"))
                .font(Style.text(.body))
                .foregroundStyle(Style.mute)
            if let calculator = store.calculator {
                let first = max(store.today, calculator.firstDay)
                RangeBand(calculator: calculator, range: DayRange(first, first.adding(days: 13)), height: 58)
                    .padding(.top, 14)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    // MARK: Zeilen

    private func row(_ title: String, value: String? = nil, action: @escaping () -> Void) -> some View {
        ArrowRow(text: title, value: value, action: action)
            .rowRule()
    }

    private var reminderRow: some View {
        Toggle(isOn: Binding(get: { store.data.handoverReminder == true }, set: { setReminder($0) })) {
            Text(T("me.reminder"))
                .font(Style.text(.body))
                .foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .tint(Style.action)
        .padding(.vertical, 8)
        .frame(minHeight: 52)
        .rowRule()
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

    /// Tatsächlich benutzte Sprache in Eigenbezeichnung; ob sie dem iPhone folgt, steht auf der Unterseite.
    private var languageValue: String {
        LanguageSettings.nativeName(language.isEmpty ? LanguageSettings.effectiveCode : language)
    }
}

/// Unterseite „Schutz und Sicherung“: App-Sperre, Sicherung erstellen und einlesen.
struct ProtectionPage: View {
    @Environment(AppLock.self) private var lock
    @State private var showBackup = false
    @State private var showImport = false
    @State private var importFile: ImportedFile?
    @State private var problem: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Toggle(isOn: lockBinding) {
                    Text(T("me.lock", T(AppLock.biometryKey)))
                        .font(Style.text(.body))
                        .foregroundStyle(Style.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .tint(Style.action)
                .disabled(!AppLock.isAvailable)
                .padding(.vertical, 8)
                .frame(minHeight: 52)
                .rowRule()
                ArrowRow(text: T("me.backup")) { showBackup = true }
                    .rowRule()
                ArrowRow(text: T("me.restore")) { showImport = true }
                    .rowRule()
                Text(T("me.protection.footer"))
                    .font(Style.text(.footnote))
                    .foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 14)
            }
            .padding(.horizontal, Style.gutter)
            .padding(.vertical, 12)
        }
        .timecardBackground()
        .navigationTitle(T("me.section.protection"))
        .sheet(isPresented: $showBackup) { BackupSheet() }
        .sheet(item: $importFile) { RestoreSheet(file: $0.data) }
        .fileImporter(isPresented: $showImport, allowedContentTypes: [.data], onCompletion: readBackup)
        .alert(problem ?? "", isPresented: Binding(get: { problem != nil }, set: { if !$0 { problem = nil } })) {
            Button(T("common.ok"), role: .cancel) {}
        }
    }

    private var lockBinding: Binding<Bool> {
        Binding(get: { lock.isEnabled }, set: { on in
            if on {
                Task {
                    let ok = await lock.enable()
                    if !ok { problem = T("me.lock.failed") }
                }
            } else {
                lock.disable()
            }
        })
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
}

/// Unterseite mit genau einer Auswahl: Zeilen, die gewählte trägt einen Haken.
struct ChoicePage: View {
    struct Option: Identifiable {
        let id: String
        let title: String
        var detail: String?
    }

    let title: String
    let options: [Option]
    let selected: String
    var footer: String?
    let onSelect: (String) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(options) { option in
                    ChoiceRow(title: option.title, detail: option.detail, isOn: option.id == selected) { onSelect(option.id) }
                }
                if let footer {
                    Text(footer)
                        .font(Style.text(.footnote))
                        .foregroundStyle(Style.mute)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 14)
                }
            }
            .padding(.horizontal, Style.gutter)
            .padding(.vertical, 12)
        }
        .timecardBackground()
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Zeile einer Auswahl; die gewählte trägt einen Haken.
struct ChoiceRow: View {
    let title: String
    var detail: String?
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.tick()
            action()
        } label: {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(Style.text(.body, weight: isOn ? .semibold : .regular))
                    if let detail {
                        Text(detail).font(Style.text(.footnote)).foregroundStyle(Style.mute)
                    }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                if isOn {
                    Image(systemName: "checkmark")
                        .font(Style.text(.body, weight: .semibold))
                        .accessibilityHidden(true)
                }
            }
            .foregroundStyle(Style.ink)
            .padding(.vertical, 8)
            .frame(minHeight: 52)
            .rowRule()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

/// Sprachauswahl: „Wie das iPhone“ und die acht Sprachen in ihrer eigenen Bezeichnung (keine Kürzel, keine Flaggen).
struct LanguagePicker: View {
    @AppStorage(LanguageSettings.storageKey) private var language = ""

    var body: some View {
        ChoicePage(title: T("me.language"),
                   options: [ChoicePage.Option(id: "", title: T("me.language.system"), detail: systemDetail)]
                       + LanguageSettings.codes.map { ChoicePage.Option(id: $0, title: LanguageSettings.nativeName($0)) },
                   selected: language,
                   footer: T("me.language.footer")) { LanguageSettings.select($0) }
    }

    private var systemDetail: String {
        T("me.language.current", LanguageSettings.nativeName(LanguageSettings.effectiveCode))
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
