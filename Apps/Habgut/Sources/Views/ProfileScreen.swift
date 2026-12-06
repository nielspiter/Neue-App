import SwiftUI
import SwiftData
import PhotoCore

/// Profil mit Sperre, jährlicher Erinnerung, Abzeichen und den gemeinsamen Einstellungen.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Environment(AppLock.self) private var lock
    @AppStorage(Yearly.key) private var yearly = false

    var body: some View {
        NavigationStack {
            CoreSettingsView(onDeleteAllData: deleteAll) {
                Section {
                    Toggle(isOn: Binding(get: { lock.isEnabled }, set: { on in Task { await lock.setEnabled(on) } })) {
                        Label(T("profile.lock"), systemImage: "faceid")
                    }
                    .disabled(!AppLock.isAvailable && !lock.isEnabled)
                    Toggle(isOn: Binding(get: { yearly }, set: { on in Task { await Yearly.set(on); yearly = Yearly.isOn } })) {
                        Label(T("profile.yearly"), systemImage: "calendar.badge.clock")
                    }
                } header: {
                    Text(T("profile.safety"))
                } footer: {
                    Text(ProfileFooter.text(lockAvailable: AppLock.isAvailable))
                }
                Section {
                    BadgeGrid(store: badges)
                        .padding(.vertical, 6)
                } header: {
                    Text(T("profile.badges", "\(badges.unlocked.count)", "\(badges.all.count)"))
                }
            }
            // Im Profil wird nichts fotografiert: kein schwebender Knopf über „Abo verwalten oder kündigen“.
            .hidesShellScanButton()
            .navigationTitle(T("tab.profile"))
        }
    }

    private func deleteAll() {
        try? context.delete(model: Item.self)
        try? context.delete(model: Room.self)
        try? context.save()
        badges.reset()
        Household.area = 0
        Household.insured = 0
        Reminders.cancel([Yearly.id])
        UserDefaults.standard.set(false, forKey: Yearly.key)
        UserDefaults.standard.removeObject(forKey: BackupFile.lastBackupKey)
    }
}

/// Einmal im Jahr: "Neues dazugekommen?" Danach plant die App die nächste Erinnerung beim Öffnen neu.
enum Yearly {
    static let key = "habgut.yearly"
    static let id = "habgut.yearly"

    static var isOn: Bool { UserDefaults.standard.bool(forKey: key) }

    static func set(_ on: Bool) async {
        if on {
            guard await Reminders.requestPermission() else {
                UserDefaults.standard.set(false, forKey: key)
                return
            }
            await Reminders.scheduleOnce(id: id, afterDays: 365, hour: 18, title: T("yearly.title"), body: T("yearly.body"))
            UserDefaults.standard.set(true, forKey: key)
        } else {
            Reminders.cancel([id])
            UserDefaults.standard.set(false, forKey: key)
        }
    }
}
