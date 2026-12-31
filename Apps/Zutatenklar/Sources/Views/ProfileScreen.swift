import SwiftUI
import SwiftData
import PhotoCore

/// Profil: Ernährungsweisen als Ankreuzfelder (≥ 44 pt), Auslegung als Zweiwahl mit Erklärsatz, strittige Punkte, Sprache,
/// dazu die gemeinsamen Einstellungen (Abo, Datensatz). Änderungen gleichen sofort alle Prüfungen neu ab.
struct ProfileScreen: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @State private var profile = DietProfile.load()
    @State private var language = AppLanguageChoice.stored()
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    var body: some View {
        NavigationStack {
            CoreSettingsView(appSectionFirst: true, onDeleteAllData: deleteAll) {
                Section {
                    ForEach(Diet.allCases) { diet in
                        let on = profile.diets.contains(diet)
                        Button { binding(for: diet).wrappedValue = !on } label: {
                            ZKChoiceRow(title: diet.title, detail: diet.subtitle, selected: on, square: true)
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(on ? [.isSelected] : [])
                    }
                    .profileRow()
                } header: {
                    Text(T("profile.sub")).font(ZKStyle.text(17)).foregroundStyle(ZKStyle.ink).textCase(nil).listRowInsets(Self.head)
                } footer: {
                    Text(T("profile.diets.footer")).listRowInsets(Self.foot)
                }
                Section {
                    ForEach(Strictness.allCases) { strictness in
                        let on = profile.strictness == strictness
                        Button { profile.strictness = strictness } label: {
                            ZKChoiceRow(title: strictness.title, detail: strictness.subtitle, selected: on, square: false,
                                        example: Self.example(strictness))
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(on ? [.isSelected] : [])
                    }
                    .profileRow()
                } header: {
                    SectionTitle(T("profile.strict")).textCase(nil).listRowInsets(Self.head)
                }
                if !profile.relevantTopics.isEmpty {
                    Section {
                        ForEach(profile.relevantTopics) { topic in
                            Picker(selection: topicBinding(topic)) {
                                ForEach(TopicChoice.allCases) { Text($0.title).tag($0) }
                            } label: {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(topic.title)
                                    Text(topic.subtitle).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute)
                                }
                            }
                        }
                        .profileRow()
                    } header: {
                        SectionTitle(T("profile.topics")).textCase(nil).listRowInsets(Self.head)
                    } footer: {
                        Text(T("profile.topics.footer")).listRowInsets(Self.foot)
                    }
                }
                Section {
                    Picker(T("language.title"), selection: $language) {
                        ForEach(AppLanguageChoice.allCases) { Text($0.title).tag($0) }
                    }
                    .profileRow()
                } header: {
                    SectionTitle(T("language.title")).textCase(nil).listRowInsets(Self.head)
                } footer: {
                    Text(T("language.footer")).listRowInsets(Self.foot)
                }
                Section {
                    BadgeGrid(store: badges).profileRow()
                } header: {
                    SectionTitle(T("profile.badges")).textCase(nil).listRowInsets(Self.head)
                }
                if LookVariant.isTestBuild { lookSection }
            }
            .contentMargins(.bottom, 24, for: .scrollContent)
            .contentMargins(.top, 8, for: .scrollContent)
            // 16 Rand plus 4 je Zeile: Der Text steht am selben Rand wie der Titel.
            .contentMargins(.horizontal, 16, for: .scrollContent)
            .zkPageHead(T("tab.profile"))
            .scrollContentBackground(.hidden)
            .background(ZKStyle.page.ignoresSafeArea())
            .tint(ZKStyle.ink)
            .toolbar(.hidden, for: .navigationBar)
            .navigationTitle(T("tab.profile"))
            // Das Profil kann inzwischen woanders geändert worden sein (Blatt im Ergebnis).
            .onAppear {
                profile = DietProfile.load()
                language = AppLanguageChoice.stored()
            }
            .onChange(of: profile) { _, new in new.save() }
            .onChange(of: language) { _, new in AppLanguageChoice.save(new) }
        }
        .shotScreen("profil")
    }

    /// Nur in Testversionen: bisherige oder neue Gestaltung.
    private var lookSection: some View {
        Section {
            Picker(T("look.title"), selection: $lookRaw) {
                ForEach(LookVariant.allCases) { Text($0.title).tag($0.rawValue) }
            }
            .profileRow()
        }
    }

    private static let head = EdgeInsets(top: 0, leading: 4, bottom: 8, trailing: 4)
    private static let foot = EdgeInsets(top: 8, leading: 4, bottom: 24, trailing: 4)

    /// Dieselben zwei Zutaten in beiden Einstellungen: so sieht ein Ergebnis dann aus.
    static func example(_ strictness: Strictness) -> [MarkedWord] {
        let gelatine = Lexicon.shared.entries.first { $0.id == "e441" }?.name ?? "Gelatine"
        return MarkedWord.name(T("mark.sugar"), verdict: .fits, field: nil, owner: 0, tail: ",")
            + MarkedWord.name(gelatine, verdict: strictness == .strict ? .conflicts : .unclear, field: T("mark.origin"), owner: 1)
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
        guard Self.deleteChecks(in: context) else {
            Sicherungsfehler.zeigenNichtGeloescht()
            return
        }
        AnswerReminder.cancelAll()
        badges.reset()
        Self.resetSettings()
    }

    /// Alle Prüfungen samt Fotos. Einzeln gelöscht, damit offene Listen sofort leer sind.
    /// `false` = ließ sich nicht löschen, dann bleibt alles stehen. `write` gibt es nur für Tests.
    @discardableResult
    static func deleteChecks(in context: ModelContext, write: ((ModelContext) throws -> Void)? = nil) -> Bool {
        do {
            try context.deleteEach(Check.self)
        } catch {
            context.rollback()
            return false
        }
        return context.sichern(write)
    }

    /// Profil, Sprachwahl und gesehenen Einstieg vergessen.
    static func resetSettings(_ defaults: UserDefaults = .standard) {
        defaults.removeObject(forKey: DietProfile.dietsKey)
        defaults.removeObject(forKey: DietProfile.strictKey)
        defaults.removeObject(forKey: IntroView.storageKey)
        defaults.removeObject(forKey: CheckResultContent.tapKey)
        defaults.removeObject(forKey: LookVariant.storageKey)
        AppLanguageChoice.save(.system, defaults: defaults)
    }
}

/// Zeilen der eigenen Einstellungen: ohne Karte, bündig mit dem Seitentitel.
private extension View {
    func profileRow() -> some View {
        listRowInsets(EdgeInsets(top: 6, leading: 4, bottom: 6, trailing: 4))
            .listRowBackground(ZKStyle.page)
            .listRowSeparatorTint(ZKStyle.line)
    }
}

/// Eine Zeile im Profil: Ankreuzfeld (eckig) oder Auswahlfeld (Zweiwahl), Titel fett, Erklärsatz darunter.
struct ZKChoiceRow: View {
    let title: String
    let detail: String
    let selected: Bool
    /// `true` = Ankreuzfeld (mehrere wählbar), `false` = Zweiwahl (genau eine).
    let square: Bool
    /// Beispielzeile mit Leuchtstift zwischen Titel und Erklärung.
    var example: [MarkedWord] = []

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            box
                .frame(width: 26, height: 26)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 6) {
                Text(title).font(ZKStyle.text(17, weight: .semibold)).foregroundStyle(ZKStyle.ink)
                if !example.isEmpty { MarkedText(words: example, size: 19, line: 32, tint: ZKStyle.mute) }
                Text(detail).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .padding(.vertical, 6)
        .frame(minHeight: 44)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var box: some View {
        if square {
            let shape = RoundedRectangle(cornerRadius: 8, style: .continuous)
            ZStack {
                shape.fill(selected ? ZKStyle.ink : Color.clear)
                shape.strokeBorder(selected ? ZKStyle.ink : ZKStyle.quiet, lineWidth: 1.8)
                if selected { Image(systemName: "checkmark").font(.system(size: 13, weight: .bold)).foregroundStyle(ZKStyle.onInk) }
            }
        } else {
            Circle().strokeBorder(selected ? ZKStyle.ink : ZKStyle.quiet, lineWidth: selected ? 7.5 : 1.8)
        }
    }
}
