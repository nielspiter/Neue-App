import SwiftUI
import SwiftData
import PhotoCore

/// Profil (Platz 1 der Entwürfe Fassung 2: „Prüfauftrag als Formular“, Stil „Zutatenverzeichnis“):
/// Ernährungsweisen als Ankreuzfelder (≥ 44 pt), Auslegung als Zweiwahl mit Erklärsatz, strittige Punkte, Sprache,
/// dazu die gemeinsamen Einstellungen (Abo, Datensatz). Änderungen gleichen sofort alle Prüfungen neu ab.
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
                        let on = profile.diets.contains(diet)
                        Button { binding(for: diet).wrappedValue = !on } label: {
                            ZKChoiceRow(title: diet.title, detail: diet.subtitle, selected: on, square: true)
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(on ? [.isSelected] : [])
                    }
                } header: {
                    Text(T("profile.section.diets"))
                } footer: {
                    Text(T("profile.diets.footer"))
                }
                Section {
                    ForEach(Strictness.allCases) { strictness in
                        let on = profile.strictness == strictness
                        Button { profile.strictness = strictness } label: {
                            ZKChoiceRow(title: strictness.title, detail: strictness.subtitle, selected: on, square: false)
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(on ? [.isSelected] : [])
                    }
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
            .scrollContentBackground(.hidden)
            .background(ZKStyle.paper.ignoresSafeArea())
            .tint(ZKStyle.ink)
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

/// Eine Zeile im Prüfauftrag: Ankreuzfeld (eckig) oder Auswahlfeld (Zweiwahl), Titel fett, Erklärsatz darunter.
struct ZKChoiceRow: View {
    let title: String
    let detail: String
    let selected: Bool
    /// `true` = Ankreuzfeld (mehrere wählbar), `false` = Zweiwahl (genau eine).
    let square: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                if square {
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .fill(selected ? ZKStyle.accent : Color.clear)
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .strokeBorder(selected ? ZKStyle.accent : ZKStyle.mute.opacity(0.5), lineWidth: 1.5)
                    if selected {
                        Image(systemName: "checkmark").font(.system(size: 13, weight: .bold)).foregroundStyle(.white)
                    }
                } else {
                    Circle().strokeBorder(selected ? ZKStyle.accent : ZKStyle.mute.opacity(0.5), lineWidth: 1.5)
                    if selected { Circle().fill(ZKStyle.accent).padding(6) }
                }
            }
            .frame(width: 26, height: 26)
            .padding(.top, 1)
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(ZKStyle.text(16, weight: .semibold))
                Text(detail).font(ZKStyle.text(13)).foregroundStyle(ZKStyle.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .foregroundStyle(ZKStyle.ink)
        .frame(minHeight: 44)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
