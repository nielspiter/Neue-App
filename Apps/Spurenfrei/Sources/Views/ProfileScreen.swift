import SwiftUI
import SwiftData
import PhotoCore

/// Profil: Personen (ich, Kind, Partner) mit ihren Allergenen und die gemeinsamen Einstellungen.
struct ProfileScreen: View {
    /// D22 (Lauf 4): Abzeichen werden im Profil nicht gezeigt.
    static let showsBadges = false
    // Lauf 12 (Aufräumen L11): `personSymbol` entfernt (seit Lauf 11 Gesichter, `usesFaces`).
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
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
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
                if LookVariant.isTestBuild {
                    Section {
                        Picker(T("look.title"), selection: $lookRaw) {
                            ForEach(LookVariant.allCases) { look in Text(look.title).tag(look.rawValue) }
                        }
                        .accessibilityIdentifier("profile.lookVariant")
                    }
                }
                // D22 (Lauf 4): kein Abzeichen-Abschnitt im Profil (violetter Fleck unter "Decknamen nachschlagen").
                // Die Abzeichen selbst bleiben (Feier beim Freischalten, Zurücksetzen beim Löschen).
            }
            .navigationTitle(T("tab.profile"))
            .undoBar()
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
        UndoCenter.shared.clear()
        let number: Int = Household.nextNumber(names: list.map(\.name))
        let person = ExtraPerson(id: UUID().uuidString, name: T("profile.person.new", number),
                                 profile: AllergyProfile(allergens: []))
        list.append(person)
        // Lauf 18 (G10): unlesbare Einträge bleiben erhalten.
        extrasData = Household.encode(list, keeping: extrasData)
        Haptics.tick()
    }

    private func deletePeople(_ offsets: IndexSet) {
        // Index 0 ist "Ich" und kann nicht gelöscht werden.
        let ids: [String] = offsets.compactMap { $0 == 0 ? nil : people[$0].id }
        for id in ids { PersonRemoval.remove(id: id) }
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

    /// Was „Alles löschen“ neben Prüfungen, Fragebogen und Abzeichen zurücksetzt.
    static let keysToDelete: [String] = [Keys.cardShown, Keys.cardLanguage, Household.extrasKey, Household.activeKey,
                                         RecheckReminder.enabledKey, RecheckReminder.announcedKey, RecheckReminder.pausedKey,
                                         LookVariant.storageKey]

    private func deleteAll() {
        RecheckReminder.removeAll()
        UndoCenter.shared.clear()
        // Geht es nicht, holt es `RootView` beim nächsten Öffnen nach und sagt es.
        DataWipe.run(in: context)
        badges.reset()
        for key in ProfileScreen.keysToDelete {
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
    /// Einträge, die nicht mehr hineinpassten (höchstens zwölf).
    @State private var leftOut: [String] = []
    @Environment(\.dismiss) private var dismiss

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
                    HStack {
                        Label(AllergyProfile.displayName(entry), systemImage: "plus.circle.fill")
                        Spacer(minLength: 8)
                        Button { removeEntry(entry) } label: {
                            Image(systemName: "minus.circle")
                                .foregroundStyle(Palette.redInk)
                                .frame(width: 44, height: 44)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.borderless)
                        .accessibilityLabel(T("profile.custom.remove", AllergyProfile.displayName(entry)))
                    }
                }
                .onDelete { offsets in
                    let gone: [String] = offsets.map { profile.custom[$0] }
                    for entry in gone { removeEntry(entry) }
                }
                if profile.custom.count < AllergyProfile.maxCustom {
                    ForEach(IntoleranceGroup.all.filter { group in !profile.custom.contains { IntoleranceGroup.group(for: $0)?.id == group.id } }) { group in
                        Button {
                            UndoCenter.shared.leavePage()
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
                if !leftOut.isEmpty {
                    Label(T("profile.custom.full", AllergyProfile.maxCustom, leftOut.joined(separator: ", ")),
                          systemImage: "exclamationmark.triangle")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Palette.redInk)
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
            if !isMe {
                Section {
                    Button(role: .destructive) {
                        if PersonRemoval.remove(id: personID) { dismiss() }
                    } label: {
                        Label(T("profile.person.remove"), systemImage: "person.badge.minus")
                    }
                }
            }
        }
        .undoBar()
        .navigationTitle(isMe ? T("person.me") : (name.isEmpty ? T("profile.person.name") : name))
        .onAppear(perform: load)
        .onChange(of: profile) { _, _ in save() }
        .onChange(of: name) { _, _ in save() }
        .onDisappear(perform: keepTyped)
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

    private func save() { store(profile) }

    /// Getippt, aber nicht „Hinzufügen“ gedrückt: Beim Verlassen kommt es trotzdem ins Profil. Vorher ging es still
    /// verloren, und Spurenfrei suchte nie danach.
    private func keepTyped() {
        UndoCenter.shared.leavePage()
        guard loaded, let next = PersonEditor.adding(newEntry, to: profile) else { return }
        newEntry = ""
        profile = next
        store(next)
    }

    /// Profil mit der getippten Eingabe, `nil` = nichts Neues. Getestet.
    static func adding(_ typed: String, to profile: AllergyProfile) -> AllergyProfile? {
        guard !typed.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return nil }
        var next = profile
        next.custom = AllergyProfile.cleanedCustom(profile.custom + [typed])
        return next
    }

    private func removeEntry(_ entry: String) {
        guard let index = profile.custom.firstIndex(of: entry) else { return }
        let binding: Binding<AllergyProfile> = $profile
        withAnimation { _ = profile.custom.remove(at: index) }
        leftOut = []
        UndoCenter.shared.propose(T("undo.deleted", AllergyProfile.displayName(entry)), onlyHere: true) {
            var custom: [String] = binding.wrappedValue.custom
            guard !custom.contains(entry) else { return true }
            custom.insert(entry, at: min(index, custom.count))
            binding.wrappedValue.custom = custom
            return true
        }
    }

    private func store(_ profile: AllergyProfile) {
        guard loaded else { return }
        if isMe {
            profile.save()
        } else {
            var list = Household.extras(from: extrasData)
            guard let index = list.firstIndex(where: { $0.id == personID }) else { return }
            let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
            list[index].name = trimmed.isEmpty ? list[index].name : String(trimmed.prefix(30))
            list[index].profile = profile
            extrasData = Household.encode(list, keeping: extrasData)
        }
    }

    private func addEntry() {
        guard let next = PersonEditor.adding(newEntry, to: profile) else { return }
        UndoCenter.shared.leavePage()
        leftOut = AllergyProfile.leftOut(newEntry, from: next.custom)
        profile = next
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
