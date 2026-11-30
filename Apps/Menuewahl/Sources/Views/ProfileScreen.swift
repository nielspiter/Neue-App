import SwiftUI
import SwiftData
import PhotoCore

/// Profil: Ziel und Einschränkungen ändern, dazu die gemeinsamen Einstellungen.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @State private var profile = DinerProfile(answers: OnboardingStore.load())
    @State private var dislikesText = DinerProfile(answers: OnboardingStore.load()).dislikes.joined(separator: ", ")

    var body: some View {
        NavigationStack {
            CoreSettingsView(onDeleteAllData: deleteAll) {
                Section {
                    Picker(T("profile.goal"), selection: $profile.goal) {
                        ForEach(DinerGoal.allCases) { goal in
                            Label(goal.title, systemImage: goal.symbol).tag(goal)
                        }
                    }
                } header: {
                    Text(T("profile.section.goal"))
                } footer: {
                    Text(profile.goal.subtitle)
                }
                Section {
                    ForEach(Restriction.allCases) { restriction in
                        Toggle(isOn: binding(for: restriction)) {
                            Label(restriction.title, systemImage: restriction.symbol)
                        }
                    }
                } header: {
                    Text(T("profile.section.restrictions"))
                } footer: {
                    Text(T("profile.restrictions.footer"))
                }
                Section {
                    TextField(T("profile.dislikes.placeholder"), text: $dislikesText, axis: .vertical)
                        .lineLimit(1...3)
                        .onChange(of: dislikesText) { _, text in profile.dislikes = DinerProfile.parseDislikes(text) }
                } header: {
                    Text(T("profile.section.dislikes"))
                } footer: {
                    Text(T("profile.dislikes.footer"))
                }
            }
            .navigationTitle(T("tab.profile"))
            .onChange(of: profile) { _, new in
                var answers = OnboardingStore.load()
                new.apply(to: &answers)
                OnboardingStore.save(answers)
            }
        }
    }

    private func binding(for restriction: Restriction) -> Binding<Bool> {
        Binding(
            get: { profile.restrictions.contains(restriction) },
            set: { on in
                if on {
                    if !profile.restrictions.contains(restriction) { profile.restrictions.append(restriction) }
                } else {
                    profile.restrictions.removeAll { $0 == restriction }
                }
            }
        )
    }

    private func deleteAll() {
        try? context.delete(model: Visit.self)
        try? context.save()
        badges.reset()
        UserDefaults.standard.removeObject(forKey: Hunger.storageKey)
    }
}
