import SwiftUI
import UserNotifications
import PhotoCore

/// Einstellungen: Aussehen, Datenblatt, Blockierte; Abo, Zustimmung zur Foto-KI, Datenschutz, Hilfe und Rechtliches
/// kommen aus dem Kern (`CoreSettingsView`).
struct SettingsView: View {
    @Environment(ActiveDatingService.self) private var dating
    @AppStorage(Prefs.appearanceKey) private var appearance = 0
    @AppStorage(Prefs.pausedKey) private var paused = false

    var body: some View {
        CoreSettingsView(layout: CoreSettingsLayout(order: [.app, .subscription, .privacy, .help, .legal]),
                         onDeleteAllData: deleteAll) {
            Section(T("me.settings")) {
                Picker(selection: $appearance) {
                    Text(T("settings.appearance.system")).tag(0)
                    Text(T("settings.appearance.light")).tag(1)
                    Text(T("settings.appearance.dark")).tag(2)
                } label: {
                    Label(T("settings.appearance"), systemImage: "moon")
                }
                NavigationLink { DataSheetView() } label: {
                    Label(T("me.datasheet"), systemImage: "list.bullet.rectangle")
                }
                NavigationLink { BlockedView() } label: {
                    Label(T("me.blocked"), systemImage: "hand.raised")
                }
            }
            Section {
                Toggle(isOn: $paused) {
                    Label(T("pause.toggle"), systemImage: "pause.circle")
                }
                .tint(Palette.accent)
            } footer: {
                Text(T("pause.footer"))
            }
            Section {
                Text(T("sample.settings")).font(.footnote).foregroundStyle(.secondary)
            }
        }
        .navigationTitle(T("me.settings"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func deleteAll() {
        PhotoStore.deleteAll()
        dating.deleteAll(now: .now)
        UserDefaults.standard.removeObject(forKey: Prefs.checkInKey)
        UserDefaults.standard.removeObject(forKey: Prefs.rulesKey)
        UserDefaults.standard.removeObject(forKey: Prefs.pausedKey)
        Task {
            let center = UNUserNotificationCenter.current()
            let ids = await center.pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix(CheckIn.prefix) }
            center.removePendingNotificationRequests(withIdentifiers: ids)
        }
    }
}

/// Blockierte Personen: Aufheben mit einem Tipp.
struct BlockedView: View {
    @Environment(ActiveDatingService.self) private var dating

    var body: some View {
        List {
            let people = dating.people.filter { dating.blocked.contains($0.id) }
            if people.isEmpty {
                Text(T("blocked.empty")).foregroundStyle(.secondary)
            }
            ForEach(people) { person in
                HStack {
                    Text("\(person.firstName), \(person.age)")
                    Spacer()
                    Button(T("blocked.undo")) { dating.unblock(personID: person.id) }
                }
            }
        }
        .navigationTitle(T("me.blocked"))
    }
}

/// Datenblatt (SOLL.md 10): was heute auf dem iPhone liegt, was zur Foto-KI geht, was später auf den Server geht.
struct DataSheetView: View {
    var body: some View {
        List {
            Section(T("sheet.local.title")) {
                row("iphone", T("sheet.local.1"))
                row("person.crop.square", T("sheet.local.2"))
                row("bell", T("sheet.local.3"))
            }
            Section(T("sheet.ai.title")) {
                row("checkmark.shield", T("sheet.ai.1"))
                row("camera", T("sheet.ai.2"))
                row("trash", T("sheet.ai.3"))
            }
            Section(T("sheet.server.title")) {
                row("server.rack", T("sheet.server.1"))
                row("bubble.left", T("sheet.server.2"))
            }
            Section(T("sheet.never.title")) {
                row("location.slash", T("sheet.never.1"))
                row("megaphone", T("sheet.never.2"))
                row("arrow.up.circle", T("sheet.never.3"))
            }
        }
        .navigationTitle(T("me.datasheet"))
    }

    private func row(_ symbol: String, _ text: String) -> some View {
        Label { Text(text).font(.subheadline) } icon: { Image(systemName: symbol).foregroundStyle(Palette.accent) }
    }
}
