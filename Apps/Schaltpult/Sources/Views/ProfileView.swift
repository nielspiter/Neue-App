import SwiftUI
import PhotoCore

/// „Ich“: Sprache, Datenblatt; Kauf, Datenschutz, Hilfe und Rechtliches kommen aus dem Kern (`CoreSettingsView`).
struct ProfileView: View {
    @Environment(TVStore.self) private var store
    @Environment(AppNav.self) private var nav
    @AppStorage(AppLang.key) private var language = ""

    var body: some View {
        NavigationStack {
            CoreSettingsView(layout: CoreSettingsLayout(order: [.app, .subscription, .privacy, .help, .legal]),
                             onDeleteAllData: deleteAll) {
                Section {
                    Picker(selection: $language) {
                        Text(T("settings.language.system")).tag("")
                        ForEach(AppLang.codes, id: \.self) { Text(AppLang.nativeName($0)).tag($0) }
                    } label: {
                        Label(T("settings.language"), systemImage: "character.bubble")
                    }
                    Button { nav.showCheck = true } label: {
                        Label(T("check.title"), systemImage: "checklist")
                    }
                } header: {
                    Text(T("tab.me")).font(StyleFont.label(30)).foregroundStyle(Palette.ink)
                }
                Section {
                    NavigationLink { DataSheetView() } label: {
                        Label(T("me.datasheet"), systemImage: "list.bullet.rectangle")
                    }
                } footer: {
                    Text(T("me.datasheet.footer"))
                }
            }
            .scrollContentBackground(.hidden)
            .background(Palette.bg)
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private func deleteAll() {
        for d in store.devices { store.remove(d.id) }
        UserDefaults.standard.removeObject(forKey: Prefs.favouritesKey)
        UserDefaults.standard.removeObject(forKey: Prefs.brandKey)
    }
}

/// Datenblatt: was wo bleibt (ehrlich und vollständig).
struct DataSheetView: View {
    var body: some View {
        List {
            Section(T("ds.device")) {
                Text(T("ds.device.1"))
                Text(T("ds.device.2"))
                Text(T("ds.device.3"))
            }
            Section(T("ds.sent")) {
                Text(T("ds.sent.1"))
            }
            Section(T("ds.never")) {
                Text(T("ds.never.1"))
            }
        }
        .font(StyleFont.text(15))
        .navigationTitle(T("me.datasheet"))
    }
}
