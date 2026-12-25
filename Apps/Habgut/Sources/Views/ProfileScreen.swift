import SwiftUI
import SwiftData
import PhotoCore

/// Ich: Sprache, Sperre, jährliche Erinnerung und die gemeinsamen Einstellungen.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var phase
    @Environment(AppLock.self) private var lock
    @Environment(ClaimBook.self) private var claim
    @AppStorage(AppLang.key) private var language = ""
    @AppStorage(Yearly.key) private var yearly = false
    @State private var showLanguages = false
    @State private var denied = false

    var body: some View {
        CoreSettingsView(layout: CoreSettingsLayout(order: [.app, .subscription, .privacy, .help, .legal]), onDeleteAllData: deleteAll) {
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
            Section {
                Toggle(T("profile.lock"), isOn: Binding(get: { lock.isEnabled }, set: { on in Task { await lock.setEnabled(on) } }))
                    .disabled(!AppLock.isAvailable && !lock.isEnabled)
                    .accessibilityIdentifier("me.lock")
            } footer: {
                Text(AppLock.isAvailable ? T("profile.lock.footer") : T("profile.lock.unavailable"))
            }
            Section {
                Toggle(T("profile.yearly"), isOn: Binding(get: { yearly }, set: setYearly))
                    .accessibilityIdentifier("me.yearly")
            } footer: {
                Text(denied ? T("reminder.denied") : T("profile.yearly.footer"))
            }
        }
        .scrollContentBackground(.hidden)
        .background(Tone.page.ignoresSafeArea())
        .navigationTitle(T("tab.profile"))
        .task(id: phase) { await readPermission() }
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
        claim.set(nil)
        lock.reset()
        language = ""
        let store = context
        Task { await DataWipe.run(context: store) }
    }
}
