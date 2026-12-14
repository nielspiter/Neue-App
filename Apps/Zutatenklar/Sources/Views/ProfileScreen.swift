import SwiftUI
import SwiftData
import PhotoCore

/// Profil: Ernährungsweisen und Strenge ändern (gleicht sofort alle Prüfungen neu ab), dazu die gemeinsamen Einstellungen.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @State private var profile = DietProfile.load()
    @State private var language = AppLanguageChoice.stored()

    var body: some View {
        NavigationStack {
            CoreSettingsView(onDeleteAllData: deleteAll) {
                Section {
                    ForEach(Diet.allCases) { diet in
                        Toggle(isOn: binding(for: diet)) {
                            Label {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(diet.title)
                                    Text(diet.subtitle).font(.caption).foregroundStyle(.secondary)
                                }
                            } icon: { Image(systemName: diet.symbol) }
                        }
                    }
                } header: {
                    Text(T("profile.section.diets"))
                } footer: {
                    Text(T("profile.diets.footer"))
                }
                Section {
                    Picker(T("profile.strict"), selection: $profile.strictness) {
                        ForEach(Strictness.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    Text(profile.strictness.subtitle).font(.footnote).foregroundStyle(.secondary)
                } header: {
                    Text(T("profile.strict"))
                }
                if !profile.relevantTopics.isEmpty {
                    Section {
                        ForEach(profile.relevantTopics) { topic in
                            Picker(selection: topicBinding(topic)) {
                                ForEach(TopicChoice.allCases) { Text($0.title).tag($0) }
                            } label: {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(topic.title)
                                    Text(topic.subtitle).font(.caption).foregroundStyle(.secondary)
                                }
                            }
                        }
                    } header: {
                        Text(T("profile.topics"))
                    } footer: {
                        Text(T("profile.topics.footer"))
                    }
                }
                Section {
                    Picker(T("language.title"), selection: $language) {
                        ForEach(AppLanguageChoice.allCases) { Text($0.title).tag($0) }
                    }
                } header: {
                    Text(T("language.title"))
                } footer: {
                    Text(T("language.footer"))
                }
                Section {
                    BadgeGrid(store: badges)
                } header: {
                    Text(T("profile.badges"))
                }
            }
            .contentMargins(.bottom, 96, for: .scrollContent)
            .navigationTitle(T("tab.profile"))
            .onChange(of: profile) { _, new in new.save() }
            .onChange(of: language) { _, new in AppLanguageChoice.save(new) }
        }
    }

    private func binding(for diet: Diet) -> Binding<Bool> {
        Binding(
            get: { profile.diets.contains(diet) },
            set: { on in
                var diets = profile.diets
                if on {
                    if !diets.contains(diet) { diets.append(diet) }
                } else {
                    diets.removeAll { $0 == diet }
                    // Mindestens eine Ernährungsweise bleibt gewählt.
                    if diets.isEmpty { return }
                }
                profile = DietProfile(diets: diets, strictness: profile.strictness, topics: profile.topics)
            }
        )
    }

    private func topicBinding(_ topic: Topic) -> Binding<TopicChoice> {
        Binding(
            get: { profile.choice(topic) },
            set: { choice in
                var topics = profile.topics
                topics[topic] = choice
                profile = DietProfile(diets: profile.diets, strictness: profile.strictness, topics: topics)
            }
        )
    }

    private func deleteAll() {
        try? context.delete(model: Check.self)
        try? context.save()
        badges.reset()
        UserDefaults.standard.removeObject(forKey: DietProfile.dietsKey)
        UserDefaults.standard.removeObject(forKey: DietProfile.strictKey)
    }
}
