import SwiftUI
import UniformTypeIdentifiers
import PhotoCore

/// Profil: Sprache, App-Sperre, Bundesland, Datensicherung, Bericht und Export; Abo, Datenschutz und
/// „Daten löschen“ kommen aus dem Kern.
struct MeScreen: View {
    @Environment(CoreServices.self) private var core
    @Environment(DataStore.self) private var store
    @Environment(AppLock.self) private var lock
    @AppStorage(LanguageSettings.storageKey) private var language = ""
    @State private var showReport = false
    @State private var showBackup = false
    @State private var showImport = false
    @State private var importData: Data?
    @State private var lockFailed = false

    var body: some View {
        NavigationStack {
            CoreSettingsView(appSectionFirst: true, onDeleteAllData: { store.deleteAll() }) {
                Section {
                    Picker(T("me.language"), selection: Binding(
                        get: { language },
                        set: { LanguageSettings.select($0) }
                    )) {
                        Text(T("me.language.system")).tag("")
                        ForEach(LanguageSettings.codes, id: \.self) { code in
                            Text(LanguageSettings.nativeName(code)).tag(code)
                        }
                    }
                } footer: {
                    Text(T("me.language.footer"))
                }

                Section {
                    Toggle(T("me.lock", T(AppLock.biometryKey)), isOn: Binding(
                        get: { lock.isEnabled },
                        set: { on in
                            if on {
                                Task {
                                    let ok = await lock.enable()
                                    if !ok { lockFailed = true }
                                }
                            } else {
                                lock.disable()
                            }
                        }
                    ))
                    .disabled(!AppLock.isAvailable)
                    Picker(T("me.state"), selection: Binding(
                        get: { store.data.state?.rawValue ?? "" },
                        set: { raw in store.update { $0.state = GermanState(rawValue: raw) } }
                    )) {
                        Text(T("q.state.none")).tag("")
                        ForEach(GermanState.allCases) { state in
                            Text(state.officialName).tag(state.rawValue)
                        }
                    }
                } header: {
                    Text(T("me.section.privacy"))
                } footer: {
                    Text(T("me.lock.footer"))
                }

                Section {
                    Button { showReport = true } label: { Label(T("me.report"), systemImage: "doc.richtext") }
                    Button { showBackup = true } label: { Label(T("me.backup"), systemImage: "externaldrive") }
                    Button { showImport = true } label: { Label(T("me.restore"), systemImage: "square.and.arrow.down") }
                } header: {
                    Text(T("me.section.data"))
                } footer: {
                    Text(T("me.data.footer"))
                }
            }
            .navigationTitle(T("tab.me"))
            .sheet(isPresented: $showReport) { ReportSheet() }
            .sheet(isPresented: $showBackup) { BackupSheet() }
            .sheet(item: Binding(get: { importData.map(ImportedFile.init(data:)) }, set: { importData = $0?.data })) { file in
                RestoreSheet(file: file.data)
            }
            .fileImporter(isPresented: $showImport, allowedContentTypes: [.data]) { result in
                guard case .success(let url) = result else { return }
                let access = url.startAccessingSecurityScopedResource()
                defer { if access { url.stopAccessingSecurityScopedResource() } }
                importData = try? Data(contentsOf: url)
            }
            .alert(T("me.lock.failed"), isPresented: $lockFailed) {
                Button(T("common.ok"), role: .cancel) {}
            }
        }
    }
}

struct ImportedFile: Identifiable {
    let data: Data
    var id: Int { data.hashValue }
}

/// Bericht und Export: Zeitraum, Bereiche, PDF mit Prüfsumme, Kalenderdatei, Text.
struct ReportSheet: View {
    @Environment(CoreServices.self) private var core
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var from: CivilDay = CivilDay.today.firstOfMonth
    @State private var to: CivilDay = CivilDay.today.lastOfMonth
    @State private var sections: Set<CareReport.Section> = Set(CareReport.Section.allCases)
    @State private var shareItems: ShareItems?

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    DayPicker(title: T("report.from"), day: $from)
                    DayPicker(title: T("report.to"), day: $to)
                } header: {
                    Text(T("report.range"))
                }
                Section {
                    ForEach(CareReport.Section.allCases) { section in
                        Toggle(T("report.section.\(section.rawValue)"), isOn: Binding(
                            get: { sections.contains(section) },
                            set: { on in if on { sections.insert(section) } else { sections.remove(section) } }
                        ))
                    }
                } header: {
                    Text(T("report.sections"))
                }
                Section {
                    if core.purchases.hasAccess {
                        Button { sharePDF() } label: { Label(T("report.pdf"), systemImage: "doc.richtext") }
                            .disabled(sections.isEmpty)
                        Button { shareText() } label: { Label(T("report.text"), systemImage: "text.alignleft") }
                            .disabled(sections.isEmpty)
                    } else {
                        Button { core.isPaywallPresented = true } label: {
                            Label(T("report.plus", Brand.plusName), systemImage: "lock")
                        }
                    }
                    Button { shareICS() } label: { Label(T("plan.ics"), systemImage: "calendar.badge.plus") }
                        .disabled(store.calculator == nil)
                } footer: {
                    Text(T("report.footer.note"))
                }
            }
            .navigationTitle(T("me.report"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } }
            }
            .sheet(item: $shareItems) { items in ShareSheet(items: items.items) }
        }
    }

    private var report: CareReport {
        CareReport(range: DayRange(from, to), sections: sections, data: store.data,
                   calculator: store.calculator, names: store.names)
    }

    private func sharePDF() {
        if let url = report.writeFile() { shareItems = ShareItems(items: [url]) }
    }

    private func shareText() {
        let text = report.lines().map(\.text).joined(separator: "\n")
        shareItems = ShareItems(items: [text])
    }

    private func shareICS() {
        guard let calculator = store.calculator else { return }
        let text = CalendarExport.ics(changeovers: calculator.changeovers(in: DayRange(from, to)),
                                      names: store.names, place: calculator.plan.handoverPlace)
        if let url = CalendarExport.writeFile(text) { shareItems = ShareItems(items: [url]) }
    }
}

struct ShareItems: Identifiable {
    let id = UUID()
    let items: [Any]
}

/// Datensicherung als verschlüsselte Datei.
struct BackupSheet: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var password = ""
    @State private var repeated = ""
    @State private var shareItems: ShareItems?

    private var valid: Bool { password.count >= 8 && password == repeated }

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
                        if let url = Backup.writeFile(store.data, password: password) {
                            shareItems = ShareItems(items: [url])
                        }
                    }
                    .disabled(!valid)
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
                        do {
                            let data = try Backup.open(file, password: password)
                            store.replace(with: data)
                            dismiss()
                        } catch {
                            failed = true
                        }
                    }
                    .disabled(password.isEmpty)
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
