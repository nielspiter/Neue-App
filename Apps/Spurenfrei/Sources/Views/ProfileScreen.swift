import SwiftUI
import SwiftData
import PhotoCore

/// Profil: eigene Allergene, eigene Einträge, Stärke der Reaktion, dazu die gemeinsamen Einstellungen.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @State private var profile = AllergyProfile.load()
    @State private var newEntry = ""

    var body: some View {
        NavigationStack {
            CoreSettingsView(onDeleteAllData: deleteAll) {
                Section {
                    ForEach(Allergen.allCases) { allergen in
                        Toggle(isOn: binding(for: allergen)) {
                            HStack(spacing: 12) {
                                AllergenLetter(allergen: allergen, tint: AppRecipe.theme.accent, filled: profile.contains(allergen))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(allergen.title)
                                    Text(allergen.examples).font(.caption).foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                } header: {
                    Text(T("profile.section.allergens"))
                } footer: {
                    Text(T("profile.allergens.footer"))
                }
                Section {
                    ForEach(profile.custom, id: \.self) { entry in
                        Label(entry, systemImage: "plus.circle.fill")
                    }
                    .onDelete { offsets in profile.custom.remove(atOffsets: offsets) }
                    if profile.custom.count < AllergyProfile.maxCustom {
                        HStack {
                            TextField(T("profile.custom.placeholder"), text: $newEntry)
                                .submitLabel(.done)
                                .onSubmit(addEntry)
                            Button(T("profile.custom.add"), action: addEntry)
                                .disabled(newEntry.trimmingCharacters(in: .whitespaces).isEmpty)
                        }
                    }
                } header: {
                    Text(T("profile.section.custom"))
                } footer: {
                    Text(T("profile.custom.footer"))
                }
                Section {
                    Picker(T("profile.severity"), selection: $profile.severity) {
                        ForEach(Severity.allCases) { severity in
                            Label(severity.title, systemImage: severity.symbol).tag(severity)
                        }
                    }
                } header: {
                    Text(T("profile.section.severity"))
                } footer: {
                    Text(profile.severity.subtitle)
                }
                Section(T("profile.section.badges")) {
                    BadgeGrid(store: badges)
                }
            }
            .navigationTitle(T("tab.profile"))
            .onChange(of: profile) { _, new in new.save() }
        }
    }

    private func addEntry() {
        let entry = newEntry.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !entry.isEmpty else { return }
        profile.custom = AllergyProfile.cleanedCustom(profile.custom + [entry])
        newEntry = ""
        Haptics.tick()
    }

    private func binding(for allergen: Allergen) -> Binding<Bool> {
        Binding(
            get: { profile.contains(allergen) },
            set: { on in
                if on {
                    if !profile.allergens.contains(allergen) {
                        profile.allergens = Allergen.allCases.filter { profile.allergens.contains($0) || $0 == allergen }
                    }
                } else {
                    profile.allergens.removeAll { $0 == allergen }
                }
            }
        )
    }

    private func deleteAll() {
        try? context.delete(model: Check.self)
        try? context.save()
        badges.reset()
        UserDefaults.standard.removeObject(forKey: Keys.cardShown)
        UserDefaults.standard.removeObject(forKey: Keys.cardLanguage)
    }
}
