import SwiftUI
import SwiftData
import PhotoCore

/// Profil: Personen (ich, Kind, Partner) mit ihren Allergenen und die gemeinsamen Einstellungen.
struct ProfileScreen: View {
    /// D22 (Lauf 4): Abzeichen werden im Profil nicht gezeigt.
    static let showsBadges = false
    /// D28 (Lauf 4): dasselbe Symbol für jede Person. Lauf 11 (H9): in der Liste nicht mehr gezeigt (Gesichter,
    /// `usesFaces`); bleibt als Wert, weil ein bestehender Test ihn prüft.
    static let personSymbol = "person.fill"
    /// Lauf 11 (H9): Personen mit ihrem gezeichneten Gesicht (30 pt), wie überall sonst in der App.
    static let usesFaces = true
    static let faceSize: CGFloat = 30
    /// D28: Fußtexte im Profil höchstens 60 Zeichen.
    static let footerKeys = ["profile.people.footer", "reminder.footer", "lookup.link.footer"]
    static let footerMaxLength = 60
    /// Lauf 7 (D55): Allergene unter dem Namen in `.subheadline` (15 pt) statt `.caption` (12 pt).
    static let summaryFont: Font = .subheadline

    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @AppStorage(AllergyProfile.storageKey) private var answersData = Data()
    @AppStorage(Household.extrasKey) private var extrasData = Data()
    @AppStorage(Household.activeKey) private var activeID = Person.meID
    @AppStorage(RecheckReminder.enabledKey) private var reminderOn = false
    @AppStorage(RecheckReminder.pausedKey) private var reminderPaused = false
    @State private var reminderDenied = false
    @Environment(\.scenePhase) private var scenePhase
    @Query private var checks: [Check]

    private var people: [Person] { Household.people(answersData: answersData, extrasData: extrasData) }
    private var extras: [ExtraPerson] { Household.extras(from: extrasData) }

    var body: some View {
        NavigationStack {
            CoreSettingsView(onDeleteAllData: deleteAll) {
                Section {
                    ForEach(people) { person in
                        NavigationLink {
                            PersonEditor(personID: person.id)
                        } label: {
                            // D28 (Lauf 4): ein Symbol je Person, nicht „zwei Personen“ für eine.
                            // Lauf 7 (D55): Name und Allergene beginnen auf derselben Kante wie „Person hinzufügen“
                            // (vorher x≈74 gegen 33); Allergene 15 pt in lesbarem Grau statt 12 pt.
                            Label {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(person.name)
                                    Text(summary(person.profile))
                                        .font(ProfileScreen.summaryFont)
                                        .foregroundStyle(Palette.secondaryInk)
                                        .lineLimit(2)
                                }
                            } icon: {
                                // Lauf 11 (H9): das gezeichnete Gesicht wie auf Start, Karte und im Bericht statt des
                                // allgemeinen Personen-Symbols.
                                FaceView(isMe: person.isMe, size: ProfileScreen.faceSize)
                            }
                        }
                        .deleteDisabled(person.isMe)
                    }
                    .onDelete(perform: deletePeople)
                    if extras.count < Household.maxExtras {
                        Button {
                            addPerson()
                        } label: {
                            Label(T("profile.person.add"), systemImage: "person.badge.plus")
                        }
                    }
                } header: {
                    Text(T("profile.section.people"))
                } footer: {
                    Text(T("profile.people.footer"))
                }
                Section {
                    Toggle(isOn: Binding(get: { reminderOn }, set: setReminder)) {
                        Label(T("reminder.toggle"), systemImage: "bell.badge")
                    }
                } footer: {
                    Text(reminderDenied ? T("reminder.denied") : T("reminder.footer"))
                }
                Section {
                    NavigationLink {
                        AliasLookupView()
                    } label: {
                        Label(T("lookup.title"), systemImage: "character.book.closed")
                    }
                } footer: {
                    Text(T("lookup.link.footer"))
                }
                // D22 (Lauf 4): kein Abzeichen-Abschnitt im Profil (violetter Fleck unter "Decknamen nachschlagen").
                // Die Abzeichen selbst bleiben (Feier beim Freischalten, Zurücksetzen beim Löschen).
            }
            .navigationTitle(T("tab.profile"))
        }
        .task { await syncReminderPermission() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { Task { await syncReminderPermission() } }
        }
    }

    /// Mitteilungen später in den iPhone-Einstellungen verboten: Schalter aus und Hinweis zeigen, statt "an" zu behaupten.
    /// Der Wunsch bleibt gemerkt: Erlaubt man Mitteilungen wieder, ist die Erinnerung von selbst wieder an.
    @MainActor
    private func syncReminderPermission() async {
        reminderDenied = await RecheckReminder.syncPermission(checks: checks)
    }

    /// Lauf 11 (H14): kurze Namen wie auf Karte, Start und in „Produkte“ („Nüsse“ statt „Schalenfrüchte (Nüsse)“).
    private func summary(_ profile: AllergyProfile) -> String {
        let names = profile.allergens.map(\.shortTitle) + profile.customTitles
        return names.isEmpty ? T("profile.person.none") : names.joined(separator: ", ")
    }

    private func addPerson() {
        var list = extras
        let person = ExtraPerson(id: UUID().uuidString, name: T("profile.person.new", list.count + 2),
                                 profile: AllergyProfile(allergens: []))
        list.append(person)
        extrasData = Household.encode(list)
        Haptics.tick()
    }

    private func deletePeople(_ offsets: IndexSet) {
        // Index 0 ist "Ich" und kann nicht gelöscht werden.
        var list = extras
        let ids = offsets.compactMap { $0 == 0 ? nil : people[$0].id }
        list.removeAll { ids.contains($0.id) }
        extrasData = Household.encode(list)
        if ids.contains(activeID) { activeID = Person.meID }
    }

    private func setReminder(_ on: Bool) {
        reminderDenied = false
        reminderPaused = false
        guard on else {
            reminderOn = false
            RecheckReminder.reschedule(checks: checks)
            return
        }
        Task { @MainActor in
            let allowed = await RecheckReminder.requestPermission()
            reminderOn = allowed
            reminderDenied = !allowed
            // Verboten: Wunsch merken, damit der Schalter nach einer späteren Erlaubnis von selbst an ist.
            reminderPaused = !allowed
            RecheckReminder.reschedule(checks: checks)
        }
    }

    private func deleteAll() {
        RecheckReminder.removeAll()
        try? Check.deleteAll(in: context)
        badges.reset()
        for key in [Keys.cardShown, Keys.cardLanguage, Household.extrasKey, Household.activeKey, RecheckReminder.enabledKey,
                    RecheckReminder.announcedKey, RecheckReminder.pausedKey] {
            UserDefaults.standard.removeObject(forKey: key)
        }
    }
}

/// Allergene, eigene Einträge und Stärke einer Person bearbeiten.
struct PersonEditor: View {
    @AppStorage(Household.extrasKey) private var extrasData = Data()
    let personID: String

    @State private var name = ""
    @State private var profile = AllergyProfile(allergens: [])
    @State private var newEntry = ""
    @State private var loaded = false

    private var isMe: Bool { personID == Person.meID }

    var body: some View {
        Form {
            if !isMe {
                Section(T("profile.person.name")) {
                    TextField(T("profile.person.name"), text: $name)
                }
            }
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
                    Label(AllergyProfile.displayName(entry), systemImage: "plus.circle.fill")
                }
                .onDelete { offsets in profile.custom.remove(atOffsets: offsets) }
                if profile.custom.count < AllergyProfile.maxCustom {
                    ForEach(IntoleranceGroup.all.filter { group in !profile.custom.contains { IntoleranceGroup.group(for: $0)?.id == group.id } }) { group in
                        Button {
                            profile.custom = AllergyProfile.cleanedCustom(profile.custom + [group.storageKey])
                            Haptics.tick()
                        } label: {
                            VStack(alignment: .leading, spacing: 2) {
                                Label(T("profile.group.add", group.title), systemImage: "plus.circle")
                                Text(group.examples).font(.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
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
                        // Nur Text, ohne Symbole (D10).
                        Text(severity.title).tag(severity)
                    }
                }
            } header: {
                Text(T("profile.section.severity"))
            } footer: {
                Text(profile.severity.subtitle)
            }
        }
        .navigationTitle(isMe ? T("person.me") : (name.isEmpty ? T("profile.person.name") : name))
        .onAppear(perform: load)
        .onChange(of: profile) { _, _ in save() }
        .onChange(of: name) { _, _ in save() }
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        if isMe {
            profile = AllergyProfile.load()
        } else if let extra = Household.extras(from: extrasData).first(where: { $0.id == personID }) {
            name = extra.name
            profile = extra.profile
        }
    }

    private func save() {
        guard loaded else { return }
        if isMe {
            profile.save()
        } else {
            var list = Household.extras(from: extrasData)
            guard let index = list.firstIndex(where: { $0.id == personID }) else { return }
            let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
            list[index].name = trimmed.isEmpty ? list[index].name : String(trimmed.prefix(30))
            list[index].profile = profile
            extrasData = Household.encode(list)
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
                    profile.allergens = Allergen.allCases.filter { profile.allergens.contains($0) || $0 == allergen }
                } else {
                    profile.allergens.removeAll { $0 == allergen }
                }
            }
        )
    }
}
