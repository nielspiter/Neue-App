import SwiftUI
import SwiftData
import PhotoCore

/// Profil: Bundesland, Zielfische, Schonzeit-Erinnerungen, Lieblingsköder, Fangbuch als Tabelle, dazu die gemeinsamen Einstellungen.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @AppStorage(SeasonReminders.enabledKey) private var remindersOn = false
    @State private var profile = AnglerProfile(answers: OnboardingStore.load())
    @State private var remindersDenied = false
    @Query(sort: \Catch.date) private var catches: [Catch]
    @Query(sort: \BlankDay.date) private var blanks: [BlankDay]

    var body: some View {
        NavigationStack {
            CoreSettingsView(onDeleteAllData: deleteAll) {
                Section {
                    Picker(T("profile.region"), selection: $profile.region) {
                        ForEach(FishingRegion.allCases) { Text($0.title).tag($0) }
                    }
                } header: {
                    Text(T("profile.section.angler"))
                } footer: {
                    if let table = RulesTables.table(for: profile.region) {
                        Text(T("rules.source", table.source, table.version, table.checked, table.reviewBy))
                    } else {
                        Text(T("rules.notVerified", profile.region.phrase))
                    }
                }
                Section {
                    Toggle(isOn: $remindersOn) { Label(T("plan.reminders"), systemImage: "bell.badge") }
                        .disabled(!profile.region.isVerified)
                    ForEach(FishSpecies.targets) { species in
                        Toggle(isOn: toggle(species, in: \.targets)) { Text(species.title) }
                    }
                } header: {
                    Text(T("profile.section.targets"))
                } footer: {
                    Text(remindersDenied ? T("profile.reminders.denied") : T("profile.targets.footer"))
                }
                Section {
                    ForEach(Bait.allCases.filter { $0 != .other }) { bait in
                        Toggle(isOn: toggle(bait, in: \.baits)) { Label(bait.title, systemImage: bait.symbol) }
                    }
                } header: {
                    Text(T("profile.section.baits"))
                } footer: {
                    Text(T("profile.baits.footer"))
                }
                Section {
                    ShareLink(item: FangbuchTable(catches: catches, blanks: blanks),
                              preview: SharePreview(T("profile.export.title"))) {
                        Label(T("profile.export.title"), systemImage: "tablecells")
                    }
                    .disabled(catches.isEmpty && blanks.isEmpty)
                } header: {
                    Text(T("profile.section.data"))
                } footer: {
                    Text(T("profile.export.footer", catches.count, blanks.count))
                }
            }
            .navigationTitle(T("tab.profile"))
            .onChange(of: profile) { _, new in
                var answers = OnboardingStore.load()
                new.apply(to: &answers)
                OnboardingStore.save(answers)
                reschedule()
            }
            .onChange(of: remindersOn) { _, _ in reschedule() }
        }
    }

    private func reschedule() {
        let current = profile
        Task {
            let ok = await SeasonReminders.reschedule(profile: current)
            remindersDenied = !ok
        }
    }

    private func toggle<Item: Equatable>(_ item: Item, in path: WritableKeyPath<AnglerProfile, [Item]>) -> Binding<Bool> {
        Binding(
            get: { profile[keyPath: path].contains(item) },
            set: { on in
                if on {
                    if !profile[keyPath: path].contains(item) { profile[keyPath: path].append(item) }
                } else {
                    profile[keyPath: path].removeAll { $0 == item }
                }
            }
        )
    }

    private func deleteAll() {
        FangbuchStore.deleteAll(in: context)
        badges.reset()
        SeasonReminders.cancelAll()
        UserDefaults.standard.removeObject(forKey: WaterView.waterKey)
        UserDefaults.standard.removeObject(forKey: Bait.storageKey)
        UserDefaults.standard.removeObject(forKey: SeasonReminders.enabledKey)
    }
}
