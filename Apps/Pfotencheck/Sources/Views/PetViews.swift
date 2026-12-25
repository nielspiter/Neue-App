import SwiftUI
import SwiftData
import PhotoCore

/// Nach dem Fragebogen: das Tier bekommt Namen und Fellfarbe, darunter steht, was die App ab jetzt tut.
struct PetSetupView: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Pet.createdAt) private var pets: [Pet]
    let answers: OnboardingAnswers
    let onContinue: () -> Void

    @State private var name = ""
    @State private var coat: Coat = .cream
    @FocusState private var nameFocused: Bool

    private var species: Species { Species(raw: answers["species"]) }
    private var age: AgeGroup { AgeGroup(raw: answers["age"]) }
    private var concerns: [BodyArea] { answers.list("concerns").compactMap { BodyArea(rawValue: $0) } }
    private var trimmed: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 26) {
                FigureField(maxWidth: 260) {
                    BodyFigure(species: species, coat: coat, marks: concerns.filter { $0 != .figure }.map {
                        BodyMark(id: $0.rawValue, point: Spots.anchor($0, species), kind: .due)
                    })
                }
                .padding(.top, 20)
                .background(Palette.field)
                VStack(alignment: .leading, spacing: 26) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(T("setup.pet.title"))
                            .font(AppFont.title).foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityAddTraits(.isHeader)
                        TextField(T("pet.namePlaceholder"), text: $name)
                            .font(AppFont.rounded(.title2, .semibold))
                            .textInputAutocapitalization(.words)
                            .submitLabel(.done)
                            .focused($nameFocused)
                            .padding(.vertical, 12)
                            .overlay(alignment: .bottom) {
                                Rectangle().fill(nameFocused ? Palette.action : Palette.muted).frame(height: nameFocused ? 2 : 1)
                            }
                    }
                    CoatPicker(coat: $coat, species: species)
                    VStack(alignment: .leading, spacing: 18) {
                        planItem(T("setup.plan.checkup"), checkupText)
                        planItem(T("setup.plan.round"), concerns.isEmpty ? T("setup.plan.round.d")
                                 : T("setup.plan.round.first", concerns.map { Spots.areaName($0, species) }.joined(separator: ", ")))
                        if age != .adult || species.isFragile { planItem(T("setup.plan.careful"), T("setup.plan.careful.d")) }
                        planItem(T("setup.plan.emergency"), T("setup.plan.emergency.d"))
                    }
                    VetDisclaimer()
                }
                .padding(.horizontal, 24)
            }
            .padding(.bottom, 20)
        }
        .scrollDismissesKeyboard(.interactively)
        .paper(top: Palette.field)
        .bottomAction { Button(T("setup.pet.cta"), action: finish).buttonStyle(.primary) }
    }

    private var checkupText: String {
        let months = Triage.checkupIntervalMonths(age)
        let last = Triage.estimatedLastCheckup(answer: answers["checkup"])
        if let next = Triage.nextCheckup(last: last, ageGroup: age), next > .now {
            return T("setup.plan.checkup.next", months, Dates.month(next))
        }
        return T("setup.plan.checkup.due", months)
    }

    private func planItem(_ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(AppFont.strong).foregroundStyle(Palette.ink)
            Text(detail).font(AppFont.body).foregroundStyle(Palette.muted)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    private func finish() {
        // Begrüßung noch einmal angesehen: Ohne neuen Namen kommt kein zweites Tier dazu.
        if PetSetup.addsPet(name: trimmed, species: species, existing: pets.map { ($0.name, $0.species) }) {
            let pet = Pet(name: trimmed.isEmpty ? T("species.\(species.rawValue)") : trimmed, species: species, ageGroup: age,
                          lastCheckup: Triage.estimatedLastCheckup(answer: answers["checkup"]))
            pet.coatRaw = coat.rawValue
            context.insert(pet)
            try? context.save()
            UserDefaults.standard.set(pet.id.uuidString, forKey: "pfote.selectedPet")
            Achievements.evaluate(context: context, badges: badges)
        }
        onContinue()
    }
}

enum PetSetup {
    /// Neues Tier nur, wenn es noch keins gibt oder ein Name dasteht, den es bei dieser Tierart noch nicht gibt.
    static func addsPet(name: String, species: Species, existing: [(String, Species)]) -> Bool {
        if existing.isEmpty { return true }
        return !name.isEmpty && !existing.contains { $0.0 == name && $0.1 == species }
    }
}

/// Fellfarbe der gezeichneten Figur als Farbtupfer.
struct CoatPicker: View {
    @Binding var coat: Coat
    let species: Species

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T(species == .bird ? "coat.label.bird" : "coat.label")).font(AppFont.strong).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: 6) {
                ForEach(Coat.allCases) { item in
                    Button {
                        Haptics.tick()
                        coat = item
                    } label: {
                        Circle().fill(item.color)
                            .overlay(Circle().strokeBorder(Palette.muted.opacity(0.6), lineWidth: 1))
                            .frame(width: 30, height: 30)
                            .padding(4)
                            .overlay(Circle().strokeBorder(coat == item ? Palette.action : Color.clear, lineWidth: 2.5))
                            .frame(minWidth: 44, minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(item.title)
                    .accessibilityAddTraits(coat == item ? .isSelected : [])
                }
            }
        }
    }
}

/// Tier anlegen oder ändern.
struct PetEditor: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    let pet: Pet?

    @State private var name = ""
    @State private var species: Species = .dog
    @State private var age: AgeGroup = .adult
    @State private var coat: Coat = .cream
    @State private var lastCheckup = Date.now
    @State private var knowsCheckup = false
    @State private var weight = ""
    @State private var conditions = ""
    @State private var confirmDelete = false

    private var trimmed: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var weightIsUsable: Bool { weight.trimmingCharacters(in: .whitespaces).isEmpty || Weight.parse(weight) != nil }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    BodyFigure(species: species, coat: coat)
                        .frame(maxWidth: 200)
                        .frame(maxWidth: .infinity)
                        .listRowBackground(Palette.field)
                    TextField(T("pet.namePlaceholder"), text: $name)
                        .textInputAutocapitalization(.words)
                    Picker(T("pet.species"), selection: $species) {
                        ForEach(Species.allCases) { Text(T("species.\($0.rawValue)")).tag($0) }
                    }
                    Picker(T("pet.age"), selection: $age) {
                        ForEach(AgeGroup.allCases, id: \.self) { Text(T("age.\($0.rawValue)")).tag($0) }
                    }
                    CoatPicker(coat: $coat, species: species)
                }
                Section {
                    LabeledContent(T("pet.weight")) {
                        HStack {
                            TextField(T("pet.weight.placeholder"), text: $weight)
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                            Text(verbatim: "kg").foregroundStyle(.secondary)
                        }
                    }
                    TextField(T("pet.conditions.placeholder"), text: $conditions, axis: .vertical)
                        .lineLimit(1...4)
                } header: {
                    Text(T("pet.health"))
                } footer: {
                    Text(weightIsUsable ? T("pet.health.footer") : T("pet.weight.invalid"))
                }
                Section {
                    Toggle(T("pet.checkupKnown"), isOn: $knowsCheckup)
                    if knowsCheckup {
                        DatePicker(T("pet.checkup"), selection: $lastCheckup, in: ...Date.now, displayedComponents: .date)
                    }
                } footer: {
                    Text(T("pet.checkup.footer"))
                }
                if pet != nil {
                    Section {
                        Button(T("pet.delete"), role: .destructive) { confirmDelete = true }
                    }
                }
            }
            .navigationTitle(pet == nil ? T("pet.add") : T("pet.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save"), action: save).disabled(trimmed.isEmpty || !weightIsUsable)
                }
            }
            .confirmationDialog(T("pet.delete.confirm", pet?.displayName ?? ""), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("pet.delete"), role: .destructive) {
                    guard let pet else { return }
                    let modelContext = context
                    dismiss()
                    // Erst wenn das Blatt zu ist: Bis dahin liest es noch aus dem Tier.
                    Task { @MainActor in
                        try? await Task.sleep(nanoseconds: 600_000_000)
                        PetStore.delete(pet, context: modelContext)
                    }
                }
                Button(T("common.cancel"), role: .cancel) {}
            } message: {
                Text(T("pet.delete.message"))
            }
            .onAppear(perform: load)
        }
    }

    private func load() {
        guard let pet else { return }
        name = pet.name
        species = pet.species
        age = pet.ageGroup
        coat = pet.coat
        weight = pet.weightKg > 0 ? Weight.text(pet.weightKg) : ""
        conditions = pet.conditions
        if let last = pet.lastCheckup {
            knowsCheckup = true
            lastCheckup = last
        }
    }

    private func save() {
        let target: Pet
        if let pet {
            target = pet
        } else {
            target = Pet(name: trimmed, species: species, ageGroup: age)
            context.insert(target)
            UserDefaults.standard.set(target.id.uuidString, forKey: "pfote.selectedPet")
        }
        target.name = trimmed
        target.speciesRaw = species.rawValue
        target.ageGroupRaw = age.rawValue
        target.coatRaw = coat.rawValue
        target.lastCheckup = knowsCheckup ? lastCheckup : nil
        target.weightKg = Weight.parse(weight) ?? 0
        target.conditions = conditions.trimmingCharacters(in: .whitespacesAndNewlines)
        try? context.save()
        CareReminders.refresh(context)
        Achievements.evaluate(context: context, badges: badges)
        dismiss()
    }
}

@MainActor
enum PetStore {
    /// Löscht ein Tier mit allen Checks und Erinnerungen.
    static func delete(_ pet: Pet, context: ModelContext) {
        let id: UUID? = pet.id
        let related = (try? context.fetch(FetchDescriptor<HealthCheck>(predicate: #Predicate { $0.petID == id }))) ?? []
        related.forEach { context.delete($0) }
        context.delete(pet)
        try? context.save()
        CareReminders.refresh(context)
    }

    /// „Alle Daten löschen“: Tiere, Checks, Abzeichen, Praxis-Nummer, Erinnerungen, geteilte Dateien, Sprachwahl.
    static func deleteEverything(context: ModelContext, badges: BadgeStore) {
        // Einzeln statt als Stapel: Nur so verschwinden auch die ausgelagerten Fotos und offene Listen zeichnen sich neu.
        ((try? context.fetch(FetchDescriptor<HealthCheck>())) ?? []).forEach { context.delete($0) }
        ((try? context.fetch(FetchDescriptor<Pet>())) ?? []).forEach { context.delete($0) }
        try? context.save()
        badges.reset()
        CareReminders.removeAll()
        PetReportPDF.removeFiles()
        [Contact.phoneKey, Contact.nameKey, "pfote.selectedPet", AppLang.key].forEach { UserDefaults.standard.removeObject(forKey: $0) }
    }
}
