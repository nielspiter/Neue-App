import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Nach dem Fragebogen: das Tier bekommt einen Namen und auf Wunsch ein Foto; dazwischen steht, was die App ab jetzt tut.
struct PetSetupView: View {
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Pet.createdAt) private var pets: [Pet]
    let answers: OnboardingAnswers
    let onContinue: () -> Void

    @State private var name = ""
    /// Das eben angelegte Tier; danach kommt sein Foto.
    @State private var created: Pet?
    @State private var notSaved = false
    @FocusState private var nameFocused: Bool

    private var species: Species { Species(raw: answers["species"]) }
    private var age: AgeGroup { AgeGroup(raw: answers["age"]) }
    private var concerns: [BodyArea] { answers.list("concerns").compactMap { BodyArea(rawValue: $0) } }
    private var trimmed: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        if let created {
            PetPhotoStep(name: created.displayName, species: created.species, skipTitle: T("pet.photo.skip")) { made in
                if let made {
                    created.apply(made)
                    guard context.keep(tells: false) else {
                        notSaved = true
                        return
                    }
                }
                onContinue()
            }
            .saveAlert($notSaved)
        } else {
            form.saveAlert($notSaved)
        }
    }

    private var form: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 26) {
                EmergencyDoor().frame(maxWidth: .infinity, alignment: .trailing).padding(.bottom, -18)
                VStack(alignment: .leading, spacing: 6) {
                    Text(T("setup.pet.title"))
                        .font(AppFont.title).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    TextField(T("pet.namePlaceholder"), text: $name)
                        .font(AppFont.text(.title2, .semibold))
                        .textInputAutocapitalization(.words)
                        .submitLabel(.done)
                        .focused($nameFocused)
                        .padding(.vertical, 12)
                        .overlay(alignment: .bottom) {
                            Rectangle().fill(nameFocused ? Palette.action : Palette.muted).frame(height: nameFocused ? 2 : 1)
                        }
                }
                VStack(alignment: .leading, spacing: 18) {
                    planItem(T("setup.plan.checkup"), T("setup.plan.checkup.d", Triage.checkupIntervalMonths(age)))
                    planItem(T("setup.plan.round"), concerns.isEmpty ? T("setup.plan.round.d")
                             : T("setup.plan.round.first", concerns.map { Spots.areaName($0, species) }.joined(separator: ", ")))
                    if age != .adult || species.isFragile { planItem(T("setup.plan.careful"), T("setup.plan.careful.d")) }
                    planItem(T("setup.plan.emergency"), T("setup.plan.emergency.d"))
                }
                VetDisclaimer()
            }
            .padding(.horizontal, 24)
            .padding(.top, 8)
            .padding(.bottom, 20)
        }
        .scrollDismissesKeyboard(.interactively)
        .paper()
        .bottomAction { Button(T("setup.next"), action: finish).buttonStyle(.primary) }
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
            context.insert(pet)
            guard context.keep(tells: false) else {
                notSaved = true
                return
            }
            UserDefaults.standard.set(pet.id.uuidString, forKey: "pfote.selectedPet")
            Achievements.evaluate(context: context, badges: badges)
            nameFocused = false
            created = pet
        } else {
            onContinue()
        }
    }
}

enum PetSetup {
    /// Neues Tier nur, wenn es noch keins gibt oder ein Name dasteht, den es bei dieser Tierart noch nicht gibt.
    static func addsPet(name: String, species: Species, existing: [(String, Species)]) -> Bool {
        if existing.isEmpty { return true }
        return !name.isEmpty && !existing.contains { $0.0 == name && $0.1 == species }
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
    @State private var portrait: Portrait?
    @State private var showPhoto = false
    @State private var lastCheckup = Date.now
    @State private var knowsCheckup = false
    @State private var weight = ""
    @State private var loadedWeight = ""
    @State private var conditions = ""
    @State private var confirmDelete = false
    @State private var confirmPassed = false
    @State private var notSaved = false
    /// Gesichert: Ein zweiter Tipp, während das Blatt zugeht, legt kein zweites Tier an.
    @State private var isDone = false
    /// Der Stand beim Öffnen; `nil`, bis er geladen ist.
    @State private var loaded: Draft?

    /// Alles, was sich hier eintippen oder wählen lässt.
    private struct Draft: Equatable {
        var name: String
        var species: Species
        var age: AgeGroup
        var weight: String
        var conditions: String
        var checkup: Date?
    }

    private var draft: Draft {
        Draft(name: name, species: species, age: age, weight: weight, conditions: conditions, checkup: knowsCheckup ? lastCheckup : nil)
    }
    private var hasChanges: Bool { !isDone && (portrait != nil || (loaded.map { $0 != draft } ?? false)) }

    private var trimmed: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var weightIsUsable: Bool { weight.trimmingCharacters(in: .whitespaces).isEmpty || Weight.parse(weight) != nil }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Button { showPhoto = true } label: {
                        VStack(spacing: 10) {
                            face
                            Text(T(hasPhoto ? "pet.photo.change" : "pet.photo.add")).font(AppFont.strong).foregroundStyle(Palette.action)
                        }
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    TextField(T("pet.namePlaceholder"), text: $name)
                        .textInputAutocapitalization(.words)
                    Picker(T("pet.species"), selection: $species) {
                        ForEach(Species.allCases) { Text(T("species.\($0.rawValue)")).tag($0) }
                    }
                    Picker(T("pet.age"), selection: $age) {
                        ForEach(AgeGroup.allCases, id: \.self) { Text(T("age.\($0.rawValue)")).tag($0) }
                    }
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
                if let pet {
                    Section {
                        if let passed = pet.passedAt {
                            LabeledContent(T("passed.date"), value: Dates.medium(passed))
                            Button(T("passed.undo")) { setPassed(nil, pet) }
                        } else {
                            Button(T("passed.action")) { confirmPassed = true }
                                .accessibilityIdentifier("pet.passed")
                        }
                    } footer: {
                        Text(T(pet.hasPassed ? "passed.footer.done" : "passed.footer"))
                    }
                    Section {
                        Button(T("pet.delete"), role: .destructive) { confirmDelete = true }
                    }
                }
            }
            .navigationTitle(pet == nil ? T("pet.add") : T("pet.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save"), action: save).disabled(trimmed.isEmpty || !weightIsUsable)
                }
            }
            .keepsDraft(hasChanges)
            .saveAlert($notSaved)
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
            .confirmationDialog(T("passed.confirm", pet?.displayName ?? ""), isPresented: $confirmPassed, titleVisibility: .visible) {
                Button(T("passed.confirm.yes")) { if let pet { setPassed(.now, pet) } }
                Button(T("common.cancel"), role: .cancel) {}
            } message: {
                Text(T("passed.confirm.body"))
            }
            .onAppear(perform: load)
            .sheet(isPresented: $showPhoto) {
                PetPhotoStep(name: trimmed.isEmpty ? T("pet.yours") : trimmed, species: species) { made in
                    if let made { portrait = made }
                    showPhoto = false
                }
                .overlay(alignment: .topLeading) { CloseButton { showPhoto = false }.padding(.leading, 16).padding(.top, 12) }
            }
        }
    }

    private func setPassed(_ date: Date?, _ pet: Pet) {
        if PetStore.setPassed(date, pet: pet, context: context) { dismiss() } else { notSaved = true }
    }

    private var hasPhoto: Bool { portrait != nil || pet?.portrait != nil }

    /// Neues Foto schon vor dem Sichern zeigen.
    @ViewBuilder
    private var face: some View {
        if let image = portrait.flatMap({ UIImage(data: $0.photo) }) {
            Image(uiImage: image).resizable().scaledToFill().frame(width: 120, height: 120).clipShape(Circle())
        } else if let pet {
            PetFace(pet: pet, diameter: 120)
        } else {
            Circle().fill(Palette.field).frame(width: 120, height: 120)
                .overlay { Image(systemName: "camera").font(.system(size: 28)).foregroundStyle(Palette.action) }
        }
    }

    private func load() {
        // Auch nach dem Foto-Blatt wieder gerufen: Getipptes bleibt dann stehen.
        guard loaded == nil else { return }
        defer { loaded = draft }
        guard let pet else { return }
        name = pet.name
        species = pet.species
        age = pet.ageGroup
        weight = pet.weightKg > 0 ? Weight.text(pet.weightKg) : ""
        loadedWeight = weight
        conditions = pet.conditions
        if let last = pet.lastCheckup {
            knowsCheckup = true
            lastCheckup = last
        }
    }

    private func save() {
        guard !isDone else { return }
        let target: Pet
        if let pet {
            target = pet
        } else {
            target = Pet(name: trimmed, species: species, ageGroup: age)
            context.insert(target)
        }
        target.name = trimmed
        target.speciesRaw = species.rawValue
        target.ageGroupRaw = age.rawValue
        if let portrait { target.apply(portrait) }
        target.lastCheckup = knowsCheckup ? lastCheckup : nil
        // Nur ein geändertes Gewicht wird geschrieben: Das Feld zeigt 12,34 kg gerundet, und Sichern darf daraus nicht 12,3 machen.
        target.weightKg = Weight.edited(weight, loaded: loadedWeight, stored: target.weightKg)
        target.conditions = conditions.trimmingCharacters(in: .whitespacesAndNewlines)
        let newID = target.id.uuidString
        guard context.keep(tells: false) else {
            notSaved = true
            return
        }
        isDone = true
        if pet == nil { UserDefaults.standard.set(newID, forKey: "pfote.selectedPet") }
        CareReminders.refresh(context)
        Achievements.evaluate(context: context, badges: badges)
        dismiss()
    }
}

@MainActor
enum PetStore {
    /// „Ist gestorben“ und zurück: Nichts wird gelöscht, alle Mitteilungen zu diesem Tier hören sofort auf.
    /// `false`: nicht gesichert, nichts ist geändert.
    @discardableResult
    static func setPassed(_ date: Date?, pet: Pet, context: ModelContext) -> Bool {
        RecordRules.setPassed(date, pet: pet, checks: (try? context.fetch(FetchDescriptor<HealthCheck>())) ?? [])
        guard context.keep(tells: false) else { return false }
        if date != nil { CareReminders.removeDelivered(for: pet, context: context) }
        CareReminders.refresh(context)
        return true
    }

    /// Geteilte Berichte und Antworten des Dienstes aus früheren Fassungen: Beides könnte noch Angaben des gelöschten Tiers enthalten.
    /// Der Ordner gehört dem Kern (`ResultCache`); seit `reusesAnswers: false` kommt nichts Neues hinein.
    static func removeTraces() {
        PetReportPDF.removeFiles()
        PictureCache.clear()
        if let folder = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first {
            try? FileManager.default.removeItem(at: folder.appendingPathComponent("PhotoCoreResults", isDirectory: true))
        }
    }

    /// Löscht ein Tier mit allen Checks und Erinnerungen, geteilten Berichten und Antworten aus früheren Fassungen.
    static func delete(_ pet: Pet, context: ModelContext) {
        let id: UUID? = pet.id
        // Ohne die Liste blieben Checks mit Fotos unbemerkt liegen.
        guard let related = try? context.fetch(FetchDescriptor<HealthCheck>(predicate: #Predicate { $0.petID == id })) else {
            SaveNotice.shared.isShown = true
            return
        }
        related.forEach { context.delete($0) }
        context.delete(pet)
        guard context.keep() else { return }
        UndoCenter.shared.clear()
        removeTraces()
        CareReminders.refresh(context)
    }

    /// „Alle Daten löschen“: Tiere, Checks, Abzeichen, Praxis-Nummer, Erinnerungen, geteilte Dateien, Sprachwahl.
    static func deleteEverything(context: ModelContext, badges: BadgeStore) {
        // Einzeln statt als Stapel: Nur so verschwinden auch die ausgelagerten Fotos und offene Listen zeichnen sich neu.
        // Ließ sich nichts löschen, bleibt alles stehen, und die App sagt es.
        guard context.keep(by: { context in
            for check in try context.fetch(FetchDescriptor<HealthCheck>()) { context.delete(check) }
            for pet in try context.fetch(FetchDescriptor<Pet>()) { context.delete(pet) }
            try context.save()
        }) else { return }
        UndoCenter.shared.clear()
        removeTraces()
        badges.reset()
        CareReminders.removeAll()
        [Contact.phoneKey, Contact.nameKey, "pfote.selectedPet", AppLang.key, LookVariant.storageKey].forEach { UserDefaults.standard.removeObject(forKey: $0) }
    }
}
