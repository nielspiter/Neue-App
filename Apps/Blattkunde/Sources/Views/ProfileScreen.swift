import SwiftUI
import SwiftData
import PhotoCore

/// Profil: Haushalt für die Gift-Hervorhebung ganz oben (Entwurf), dann Sprache (9 zur Wahl), Gieß-Erinnerung, Abzeichen; Abo, Datenschutz und Löschen kommen vom Kern.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @AppStorage(Household.remindersKey) private var reminders = false
    @AppStorage(Household.reminderHourKey) private var reminderHour = 8
    @Query private var specimens: [Specimen]
    @Query private var cases: [DoctorCase]
    @State private var household = Set(Household.members)

    var body: some View {
        NavigationStack {
            CoreSettingsView(appSectionFirst: true, onDeleteAllData: deleteAll) {
                Section {
                    memberToggle("kids", T("q.household.kids"))
                    memberToggle("dog", T("q.household.dog"))
                    memberToggle("cat", T("q.household.cat"))
                } header: {
                    Text(T("profile.household"))
                } footer: {
                    Text(T("profile.household.footer"))
                }
                Section {
                    LanguagePicker()
                } header: {
                    Text(T("profile.language.header"))
                }
                Section {
                    Toggle(T("profile.reminders"), isOn: $reminders)
                        .onChange(of: reminders) { _, on in
                            Task {
                                if on, !(await Reminders.requestPermission()) { reminders = false }
                                await rescheduleAll()
                            }
                        }
                    if reminders {
                        Picker(T("profile.reminders.hour"), selection: $reminderHour) {
                            ForEach([7, 8, 9, 12, 18, 19, 20], id: \.self) { hour in
                                Text(String(format: "%02d:00", hour)).tag(hour)
                            }
                        }
                        .onChange(of: reminderHour) { _, _ in Task { await rescheduleAll() } }
                    }
                } header: {
                    Text(T("profile.reminders.header"))
                } footer: {
                    Text(T("profile.reminders.footer"))
                }
                Section {
                    BadgeGrid(store: badges)
                } header: {
                    Text(T("profile.badges"))
                }
                Section {
                    Text(T("profile.note"))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle(T("tab.profile"))
        }
    }

    private func memberToggle(_ id: String, _ title: String) -> some View {
        Toggle(title, isOn: Binding(
            get: { household.contains(id) },
            set: { on in
                if on { household.insert(id); household.remove("none") } else { household.remove(id) }
                var answers = OnboardingStore.load()
                answers.values["household"] = household.isEmpty ? "none" : household.sorted().joined(separator: ",")
                OnboardingStore.save(answers)
            }
        ))
        .tint(Herb.violet)
    }

    @MainActor private func rescheduleAll() async {
        for specimen in specimens { await Watering.schedule(for: specimen) }
    }

    private func deleteAll() {
        // Alle Erinnerungen mit löschen: Gießen/Düngen je Pflanze und die Nachkontrolle je Fall (Blattkunde-P5).
        Reminders.cancel(specimens.flatMap { Watering.reminderIDs($0.number) } + cases.map { "pflanzen.recheck.\($0.number)" })
        try? context.delete(model: Specimen.self)
        try? context.delete(model: DoctorCase.self)
        try? context.save()
        badges.reset()
    }
}
