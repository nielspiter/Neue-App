import SwiftUI
import PhotoCore

/// Profil: Abo zuerst, dann Sprache, was übertragen wird, Wohnsituation und Abzeichen; dazu Datenschutz, Hilfe und Rechtliches vom Kern.
struct ProfileScreen: View {
    let rooms: [SavedRoom]
    let onDeleteAll: () -> Void
    @Environment(BadgeStore.self) private var badges
    @AppStorage(AppLanguage.storageKey) private var language = ""

    var body: some View {
        NavigationStack {
            CoreSettingsView(layout: CoreSettingsLayout(order: [.subscription, .app, .privacy, .help, .legal]), onDeleteAllData: onDeleteAll) {
                Section {
                    Picker(T("profile.language"), selection: Binding(get: { language }, set: { AppLanguage.select($0) })) {
                        Text(T("profile.language.device")).tag("")
                        ForEach(AppLanguage.all, id: \.code) { Text($0.name).tag($0.code) }
                    }
                    .accessibilityIdentifier("profile.language")
                    row(T("profile.housing"), housing)
                    Button(T("profile.redo")) { OnboardingStore.reset() }
                        .foregroundStyle(Grundriss.accent)
                } header: { Text(T("profile.home")) }
                Section {
                    row(T("profile.leaves.photo"), T("profile.leaves.photo.v"))
                    row(T("profile.leaves.input"), T("profile.leaves.input.v"))
                    row(T("profile.leaves.rooms"), T("profile.leaves.rooms.v"))
                } header: { Text(T("profile.leaves")) } footer: { Text(T("profile.ai.body")) }
                Section {
                    BadgeGrid(store: badges).padding(.vertical, 6)
                } header: { Text(T("profile.badges", badges.unlocked.count, badges.all.count)) }
            }
            .font(Grundriss.body)
            .navigationTitle(T("tab.profile"))
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private var housing: String {
        switch OnboardingStore.load()["housing"] {
        case "rent": return T("q.housing.rent")
        case "own": return T("q.housing.own")
        default: return "–"
        }
    }

    /// Links die Sache, rechts die Angabe; bei großer Schrift untereinander.
    private func row(_ key: String, _ value: String) -> some View {
        AdaptiveRow {
            Text(key).foregroundStyle(Grundriss.ink)
            Spacer(minLength: 0)
            Text(value).foregroundStyle(Grundriss.mute).multilineTextAlignment(.trailing)
        }
        .accessibilityElement(children: .combine)
    }
}
