import SwiftUI
import SwiftData
import PhotoCore

/// Profil: Sprache (sofort wirksam), Wohnsituation, gespeicherte Daten, Abzeichen; dazu die Kern-Einstellungen.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query private var rooms: [SavedRoom]
    @AppStorage(AppLanguage.storageKey) private var language = ""

    var body: some View {
        NavigationStack {
            CoreSettingsView(onDeleteAllData: deleteAll) {
                // Entwurf Profil-B2 (Empfehlung): ehrlich, was die KI bekommt.
                Section {
                    Label(T("profile.ai.title"), systemImage: "checkmark.shield.fill").font(.headline)
                    Text(T("profile.ai.body")).font(.subheadline).foregroundStyle(.secondary)
                }
                Section {
                    Picker(selection: $language) {
                        Text(T("profile.language.device")).tag("")
                        ForEach(AppLanguage.all, id: \.code) { Text($0.name).tag($0.code) }
                    } label: {
                        Label(T("profile.language"), systemImage: "globe")
                    }
                    .accessibilityIdentifier("profile.language")
                } footer: {
                    Text(T("profile.language.footer"))
                }
                Section {
                    let housing = OnboardingStore.load()["housing"]
                    KeyValueRow(T("profile.housing"), value: housing == "rent" ? T("q.housing.rent") : (housing == "own" ? T("q.housing.own") : "–"),
                                systemImage: "house.fill")
                    Button(T("profile.redo")) { OnboardingStore.reset() }
                } header: {
                    Text(T("profile.home"))
                }
                Section {
                    KeyValueRow(T("profile.data.rooms"), value: "\(rooms.count)", systemImage: "square.grid.2x2")
                    KeyValueRow(T("profile.data.finished"), value: "\(rooms.filter(\.isFinished).count)", systemImage: "checkmark.seal")
                } header: {
                    Text(T("profile.data"))
                } footer: {
                    Text(T("profile.data.footer"))
                }
                Section {
                    BadgeGrid(store: badges).padding(.vertical, 6)
                } header: {
                    Text(T("profile.badges", badges.unlocked.count, badges.all.count))
                }
            }
            .navigationTitle(T("tab.profile"))
        }
    }

    private func deleteAll() {
        try? context.delete(model: SavedRoom.self)
        try? context.save()
        badges.reset()
    }
}
