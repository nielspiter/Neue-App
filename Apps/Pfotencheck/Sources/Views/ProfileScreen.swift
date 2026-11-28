import SwiftUI
import SwiftData
import PhotoCore

/// Profil: Tiere, eigene Tierarztpraxis, Erinnerung, dazu die gemeinsamen Einstellungen.
struct ProfileScreen: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Pet.createdAt) private var pets: [Pet]
    @AppStorage("pfote.reminder") private var reminder = false
    @AppStorage("pfote.vetPhone") private var vetPhone = ""
    @AppStorage("pfote.vetName") private var vetName = ""
    @State private var editing: Pet?
    @State private var showAdd = false
    @State private var showVet = false

    var body: some View {
        NavigationStack {
            CoreSettingsView(onDeleteAllData: deleteAll) {
                Section {
                    ForEach(pets) { pet in
                        Button { editing = pet } label: {
                            HStack(spacing: 12) {
                                PetAvatar(species: pet.species, size: 36)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(pet.name).foregroundStyle(.primary)
                                    Text("\(T("species.\(pet.speciesRaw)")) · \(T("age.\(pet.ageGroupRaw)"))")
                                        .font(.caption).foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                    .onDelete(perform: deletePets)
                    Button { showAdd = true } label: { Label(T("pet.add"), systemImage: "plus") }
                } header: {
                    Text(T("profile.pets"))
                }
                Section {
                    Button { showVet = true } label: {
                        HStack {
                            Label(vetName.isEmpty ? T("vet.title") : vetName, systemImage: "cross.case")
                            Spacer()
                            Text(vetPhone.isEmpty ? T("vet.none") : vetPhone).foregroundStyle(.secondary)
                        }
                    }
                    Toggle(T("profile.reminder"), isOn: $reminder)
                        .onChange(of: reminder) { _, on in
                            Task {
                                Reminders.cancel(["pfote.weekly"])
                                guard on else { return }
                                if await Reminders.requestPermission() {
                                    // Sonntag, 10 Uhr: kurzer Rundum-Blick.
                                    await Reminders.scheduleWeekly(id: "pfote.weekly", weekday: 1, hour: 10, title: "Pfotencheck", body: T("rem.weekly"))
                                } else {
                                    reminder = false
                                }
                            }
                        }
                    Button(T("profile.redo")) { OnboardingStore.reset() }
                } header: {
                    Text(T("profile.care"))
                }
                Section {
                    VetDisclaimer()
                } header: {
                    Text(T("profile.notice"))
                }
            }
            .navigationTitle(T("tab.profile"))
            .sheet(item: $editing) { PetEditor(pet: $0) }
            .sheet(isPresented: $showAdd) { PetEditor(pet: nil) }
            .sheet(isPresented: $showVet) { VetContactEditor() }
        }
    }

    private func deletePets(_ offsets: IndexSet) {
        for index in offsets {
            let pet = pets[index]
            let id: UUID? = pet.id
            let related = (try? context.fetch(FetchDescriptor<HealthCheck>(predicate: #Predicate { $0.petID == id }))) ?? []
            related.forEach {
                FollowUpReminder.cancel(for: $0)
                context.delete($0)
            }
            context.delete(pet)
        }
        try? context.save()
    }

    private func deleteAll() {
        let all = (try? context.fetch(FetchDescriptor<HealthCheck>())) ?? []
        all.forEach { FollowUpReminder.cancel(for: $0) }
        try? context.delete(model: HealthCheck.self)
        try? context.delete(model: Pet.self)
        try? context.save()
        badges.reset()
        reminder = false
        vetPhone = ""
        vetName = ""
        Reminders.cancel(["pfote.weekly"])
        UserDefaults.standard.removeObject(forKey: "pfote.selectedPet")
    }
}
