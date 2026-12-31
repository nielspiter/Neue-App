import SwiftUI
import SwiftData
import PhotoCore

/// Ich: Sperre, jährliche Erinnerung, Sicherung, Sprache und die gemeinsamen Einstellungen.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var phase
    @Environment(AppLock.self) private var lock
    @Environment(ClaimBook.self) private var claim
    @AppStorage(AppLang.key) private var language = ""
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @AppStorage(Yearly.key) private var yearly = false
    @State private var showLanguages = false
    @State private var denied = false
    @State private var shared: SharedFile?
    @State private var lastBackup = BackupFile.lastBackup
    @State private var failed = false

    var body: some View {
        CoreSettingsView(layout: CoreSettingsLayout(order: [.app, .subscription, .privacy, .help, .legal]), onDeleteAllData: deleteAll) {
            // Gleicher Titel wie auf den anderen Seiten statt des schwarzen Systemtitels mit Leerraum darüber.
            PageTitle(T("tab.profile"))
                .padding(.top, 8).padding(.bottom, 6)
                .listRowSeparator(.hidden)
                .listRowBackground(Tone.page)
            Section {
                Toggle(isOn: Binding(get: { lock.isEnabled }, set: { on in Task { await lock.setEnabled(on) } })) {
                    label(T("profile.lock"), AppLock.isAvailable ? T("profile.lock.footer") : T("profile.lock.unavailable"))
                }
                    .disabled(!AppLock.isAvailable && !lock.isEnabled)
                    .accessibilityIdentifier("me.lock")
            }
            Section {
                Toggle(isOn: Binding(get: { yearly }, set: setYearly)) {
                    label(T("profile.yearly"), denied ? T("reminder.denied") : T("profile.yearly.footer"))
                }
                    .accessibilityIdentifier("me.yearly")
            }
            Section {
                Button {
                    // Lässt sich die Liste nicht lesen, darf keine leere Datei als Sicherung herauskommen.
                    let rooms = try? context.fetch(FetchDescriptor<Room>(sortBy: [SortDescriptor(\.createdAt)]))
                    if let rooms, let url = BackupFile.write(rooms: rooms) { shared = SharedFile(url: url) } else { failed = true }
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("export.backup")).foregroundStyle(Tone.ink)
                            Text(lastBackup.map { T("export.last", $0.shortText) } ?? T("export.never")).font(.subheadline).foregroundStyle(Tone.mute)
                        }
                        Spacer(minLength: 12)
                        Image(systemName: "square.and.arrow.up").foregroundStyle(Tone.mute).accessibilityHidden(true)
                    }
                }
                .accessibilityIdentifier("me.backup")
            }
            Section {
                Button { showLanguages = true } label: {
                    HStack {
                        Text(T("me.language")).foregroundStyle(Tone.ink)
                        Spacer(minLength: 12)
                        Text(language.isEmpty ? T("me.language.device") : AppLang.nativeName(language)).foregroundStyle(Tone.mute)
                            .multilineTextAlignment(.trailing)
                    }
                }
                .accessibilityIdentifier("me.language")
                .confirmationDialog(T("me.language"), isPresented: $showLanguages, titleVisibility: .visible) {
                    Button(T("me.language.device")) { language = "" }
                    ForEach(AppLang.codes, id: \.self) { code in Button(AppLang.nativeName(code)) { language = code } }
                }
            }
            if LookVariant.isTestBuild { lookSection }
        }
        // Nur ein Teil der Zeilen des Kerns hat ein Zeichen davor: ohne Zeichen beginnt jede Zeile an derselben Kante.
        .labelStyle(.titleOnly)
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        // Die Zeilen des Systems beginnen auf schmalen iPhones bei 16, die übrigen Seiten bei 20.
        .padding(.horizontal, UIScreen.main.bounds.width < 414 ? PageGrid.side - 16 : 0)
        .background(Tone.page.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .safeAreaInset(edge: .top, spacing: 0) { Color.clear.frame(height: 0).background(Tone.page, ignoresSafeAreaEdges: .top) }
        .shareSheet($shared) { _ in
            BackupFile.noteSaved()
            lastBackup = BackupFile.lastBackup
        }
        .alert(T("export.failed"), isPresented: $failed) { Button(T("common.ok"), role: .cancel) {} }
        .onAppear { lastBackup = BackupFile.lastBackup }
        .task(id: phase) { await readPermission() }
    }

    /// Nur in Testversionen: bisherige oder neue Gestaltung.
    private var lookSection: some View {
        Section {
            Picker(T("look.title"), selection: $lookRaw) {
                ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
            }
            .accessibilityIdentifier("me.look")
        }
    }

    /// Schalter mit leiser Erklärung darunter, statt als eigene Zeile der Liste.
    private func label(_ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).foregroundStyle(Tone.ink)
            Text(detail).font(.subheadline).foregroundStyle(Tone.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func setYearly(_ on: Bool) {
        Task {
            await Yearly.set(on)
            await readPermission(asked: on)
        }
    }

    /// Eingeschaltet, aber in den iPhone-Einstellungen gesperrt: Das steht dann dabei, statt still nichts zu tun.
    private func readPermission(asked: Bool = false) async {
        guard yearly || asked, case .none = await Reminders.promise() else {
            denied = false
            return
        }
        denied = true
    }

    private func deleteAll() {
        // Erst die Liste: Scheitert das, bleibt alles andere auch.
        guard DataWipe.removeEntries(context: context) else {
            Sicherungsfehler.zeigen(T("delete.failed"))
            return
        }
        claim.set(nil)
        lock.reset()
        language = ""
        Task { await DataWipe.finish() }
    }
}
