import SwiftUI
import SwiftData
import PhotoCore

/// „Ich“: die eigenen Allergene groß auf der Fläche, darunter weitere Personen, Nachschlagen, Erinnerung, Abo und Daten.
struct ProfileScreen: View {
    @Environment(BadgeStore.self) private var badges
    @AppStorage(Household.extrasKey) private var extrasData = Data()
    @AppStorage(RecheckReminder.enabledKey) private var reminderOn = false
    @Query(sort: \Check.date, order: .reverse) private var checks: [Check]
    private let household = HouseholdState()

    private enum Route: Hashable {
        case person(String), names, account, sources
    }

    @State private var path: [Route] = []
    @State private var reminderDenied = false

    var body: some View {
        let people = household.people
        NavigationStack(path: $path) {
            Page {
                if let me = people.first { plane(me) }
                CrumbleEdge(recipe: .short(seed: 5))
                if household.people.first?.profile.isEmpty == true {
                    Button(T("home.choose")) { path = [.person(Person.meID)] }
                        .buttonStyle(.ink)
                        .padding(.horizontal, sideMargin)
                        .padding(.vertical, 8)
                }
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(people.dropFirst()) { person in
                        link(.person(person.id), person.name, summary(person.profile))
                    }
                    if people.count <= Household.maxExtras {
                        Button(action: addPerson) {
                            Label(T("profile.person.add"), systemImage: "plus")
                                .font(.body.weight(.semibold))
                                .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        HairLine()
                    }
                    link(.names, T("lookup.title"), T("lookup.link.footer"))
                    reminder
                    link(.account, T("profile.account"), T("profile.account.d"))
                    link(.sources, T("profile.sources"), T("profile.sources.d"))
                }
                .padding(.horizontal, sideMargin)
                .padding(.top, 8)
            }
            .pageBar(onBerry: true)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Text(T("person.me")).font(.body.weight(.semibold)).foregroundStyle(.white).dynamicTypeSize(...DynamicTypeSize.xxxLarge).fixedSize()
                }
                .withoutCapsule()
                ToolbarItem(placement: .topBarTrailing) {
                    Button { path = [.person(Person.meID)] } label: {
                        Text(T("profile.edit")).foregroundStyle(.white).dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                    }
                }
            }
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .person(let id):
                    PersonEditor(personID: id, onDelete: id == Person.meID ? nil : { deletePerson(id) })
                case .names: AliasLookupView()
                case .account: AccountPage(checks: checks, person: household.person, badges: badges)
                case .sources: SourcesPage()
                }
            }
        }
        .tint(Palette.ink)
    }

    private func plane(_ me: Person) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("home.avoid")).font(.title2.weight(.semibold)).accessibilityAddTraits(.isHeader)
            if me.profile.isEmpty {
                Big(T("home.profile.empty"), 34)
            } else {
                AvoidWords(words: me.profile.words)
                Text(me.profile.severity.title + ". " + (me.profile.severity.tracesMatter ? T("profile.traces") : T("profile.traces.note")))
                    .font(.subheadline)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
            }
        }
        .padding(.horizontal, sideMargin)
        .padding(.top, 8)
        .padding(.bottom, 20)
        .berryPlane()
    }

    private func link(_ route: Route, _ title: String, _ detail: String) -> some View {
        VStack(spacing: 0) {
            Button { path = [route] } label: { RowLabel(title) { Text(detail) } }.buttonStyle(.plain)
            HairLine()
        }
    }

    private var reminder: some View {
        VStack(spacing: 0) {
            Toggle(isOn: Binding(get: { reminderOn }, set: setReminder)) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(T("reminder.toggle")).font(.body.weight(.semibold))
                    Text(reminderDenied ? T("reminder.denied") : T("reminder.footer")).font(.subheadline).foregroundStyle(Palette.soft)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            .tint(Palette.toggle)
            .padding(.vertical, 12)
            HairLine()
        }
    }

    private func summary(_ profile: AllergyProfile) -> String {
        profile.isEmpty ? T("profile.person.none") : profile.words.joined(separator: ", ")
    }

    private func addPerson() {
        var list = Household.extras(from: extrasData)
        let person = ExtraPerson(id: UUID().uuidString, name: T("profile.person.new", list.count + 2), profile: AllergyProfile(allergens: []))
        list.append(person)
        extrasData = Household.encode(list)
        Haptics.tick()
        path = [.person(person.id)]
    }

    private func deletePerson(_ id: String) {
        path = []
        var list = Household.extras(from: extrasData)
        list.removeAll { $0.id == id }
        extrasData = Household.encode(list)
        if household.person.id == id { household.choose(Person.meID) }
    }

    private func setReminder(_ on: Bool) {
        reminderDenied = false
        guard on else {
            reminderOn = false
            RecheckReminder.reschedule(checks: checks)
            return
        }
        Task { @MainActor in
            let allowed = await RecheckReminder.requestPermission()
            reminderOn = allowed
            reminderDenied = !allowed
            RecheckReminder.reschedule(checks: checks)
        }
    }
}

/// Abo, Datenschutz, Export, Abzeichen, Rechtliches und Löschen (Einstellungen des Kerns).
private struct AccountPage: View {
    @Environment(\.modelContext) private var context
    let checks: [Check]
    let person: Person
    let badges: BadgeStore

    var body: some View {
        CoreSettingsView(onDeleteAllData: deleteAll) {
            if !checks.isEmpty {
                Section {
                    ShareLink(item: ShelfExport.text(checks, person: person)) {
                        Label(T("shelf.export"), systemImage: "square.and.arrow.up")
                    }
                } footer: {
                    Text(T("shelf.export.note"))
                }
            }
            Section(T("profile.section.badges")) { BadgeGrid(store: badges) }
        }
        .scrollContentBackground(.hidden)
        .background(Palette.page.ignoresSafeArea())
        .navigationTitle(T("profile.account"))
        .pageBar(onBerry: false)
    }

    private func deleteAll() {
        RecheckReminder.removeAll()
        try? context.delete(model: Check.self)
        try? context.save()
        badges.reset()
        for key in Keys.all + [Household.extrasKey, Household.activeKey, RecheckReminder.enabledKey] {
            UserDefaults.standard.removeObject(forKey: key)
        }
    }
}

/// Was die App kann und was nicht, und woher die Liste der Allergene stammt.
private struct SourcesPage: View {
    @Environment(CoreServices.self) private var core

    var body: some View {
        Page {
            VStack(alignment: .leading, spacing: 18) {
                Big(T("profile.sources"), 34).accessibilityAddTraits(.isHeader)
                Text(T("report.disclaimer"))
                Text(T("report.ask.source"))
                Text(T("report.severe") + " " + T("home.emergency.body"))
                Text(T("report.matching", AllergenTable.stand))
                Text(T("sources.names"))
                if let url = URL(string: "https://eur-lex.europa.eu/eli/reg/2011/1169/oj") { link(T("sources.eu"), url) }
                if let support = core.config.legal.support { link(T("report.wrong"), support) }
            }
            .font(.body)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, sideMargin)
            .padding(.top, 8)
        }
        .pageBar(onBerry: false)
    }

    private func link(_ title: String, _ url: URL) -> some View {
        Link(destination: url) {
            Text(title).font(.subheadline.weight(.semibold)).underline().multilineTextAlignment(.leading)
                .frame(minHeight: 44).contentShape(Rectangle())
        }
        .foregroundStyle(Palette.ink)
    }
}

/// Bearbeiten als Blatt, z. B. direkt aus dem Ergebnis.
struct PersonEditorSheet: View {
    @Environment(\.dismiss) private var dismiss
    let personID: String

    var body: some View {
        NavigationStack {
            PersonEditor(personID: personID, onDelete: nil)
                .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("result.done")) { dismiss() } } }
        }
        .tint(Palette.ink)
    }
}

/// Allergene, eigene Einträge und Stärke einer Person bearbeiten.
struct PersonEditor: View {
    @AppStorage(Household.extrasKey) private var extrasData = Data()
    let personID: String
    /// `nil` = kann hier nicht gelöscht werden.
    let onDelete: (() -> Void)?

    @State private var name = ""
    @State private var profile = AllergyProfile(allergens: [])
    @State private var newEntry = ""
    @State private var loaded = false
    @State private var confirmDelete = false

    private var isMe: Bool { personID == Person.meID }

    var body: some View {
        Form {
            if !isMe {
                Section(T("profile.person.name")) { TextField(T("profile.person.name"), text: $name) }
            }
            allergenSection
            customSection
            Section {
                Picker(T("profile.severity"), selection: $profile.severity) {
                    ForEach(Severity.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.inline)
                .labelsHidden()
            } header: {
                Text(T("profile.severity"))
            } footer: {
                Text(profile.severity.subtitle)
            }
            if onDelete != nil {
                Section {
                    Button(T("profile.person.delete"), role: .destructive) { confirmDelete = true }
                } footer: {
                    Text(T("profile.people.footer"))
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Palette.page.ignoresSafeArea())
        .navigationTitle(isMe ? T("person.me") : (name.isEmpty ? T("profile.person.name") : name))
        .pageBar(onBerry: false)
        .confirmationDialog(T("profile.person.delete.title", name), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("profile.person.delete"), role: .destructive) { onDelete?() }
        }
        .onAppear(perform: load)
        .onChange(of: profile) { _, _ in save() }
        .onChange(of: name) { _, _ in save() }
    }

    private var allergenSection: some View {
        Section {
            ForEach(Allergen.allCases) { allergen in
                Toggle(isOn: binding(for: allergen)) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        AllergenLetter(allergen: allergen)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(allergen.title).fontWeight(profile.contains(allergen) ? .semibold : .regular)
                            Text(allergen.examples).font(.footnote).foregroundStyle(Palette.soft)
                        }
                    }
                }
                .tint(Palette.berry)
            }
        } header: {
            Text(T("home.avoid"))
        } footer: {
            Text(T("profile.allergens.footer"))
        }
    }

    private var customSection: some View {
        Section {
            ForEach(profile.custom, id: \.self) { Text($0).fontWeight(.semibold) }
                .onDelete { offsets in profile.custom.remove(atOffsets: offsets) }
            if profile.custom.count < AllergyProfile.maxCustom {
                ForEach(openGroups) { group in
                    Button {
                        profile.custom = AllergyProfile.cleanedCustom(profile.custom + [group.title])
                        Haptics.tick()
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("profile.group.add", group.title)).foregroundStyle(Palette.ink)
                            Text(group.examples).font(.footnote).foregroundStyle(Palette.soft)
                        }
                    }
                }
                HStack {
                    TextField(T("profile.custom.placeholder"), text: $newEntry).submitLabel(.done).onSubmit(addEntry)
                    Button(T("profile.custom.add"), action: addEntry)
                        .disabled(newEntry.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        } header: {
            Text(T("profile.section.custom"))
        } footer: {
            Text(T("profile.custom.footer"))
        }
    }

    /// Unverträglichkeiten, die noch nicht eingetragen sind.
    private var openGroups: [IntoleranceGroup] {
        let taken = Set(profile.custom.compactMap { IntoleranceGroup.group(for: $0)?.id })
        return IntoleranceGroup.all.filter { !taken.contains($0.id) }
    }

    private func load() {
        guard !loaded else { return }
        if isMe {
            profile = AllergyProfile.load()
        } else if let extra = Household.extras(from: extrasData).first(where: { $0.id == personID }) {
            name = extra.name
            profile = extra.profile
        }
        loaded = true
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
