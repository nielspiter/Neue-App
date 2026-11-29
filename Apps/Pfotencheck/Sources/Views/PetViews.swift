import SwiftUI
import SwiftData
import PhotoCore

/// Nach dem Fragebogen: Tier benennen und den persönlichen Gesundheitsplan sehen.
struct PetSetupView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query private var pets: [Pet]
    let answers: OnboardingAnswers
    let onContinue: () -> Void

    @State private var name = ""
    @State private var appeared = false
    @FocusState private var nameFocused: Bool

    private var species: Species { Species(raw: answers["species"]) }
    private var age: AgeGroup { AgeGroup(raw: answers["age"]) }
    private var concerns: [BodyArea] { answers.list("concerns").compactMap { BodyArea(rawValue: $0) } }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                PetAvatar(species: species, size: 96)
                    .scaleEffect(appeared ? 1 : 0.5)
                    .padding(.top, 28)
                Text(species == .other ? T("setup.pet.title.other") : T("setup.pet.title", T("species.\(species.rawValue)"))).font(theme.heading(.title2))
                    .multilineTextAlignment(.center)
                TextField(T("pet.namePlaceholder"), text: $name)
                    .font(theme.font(.title2, weight: .semibold))
                    .multilineTextAlignment(.center)
                    .textInputAutocapitalization(.words)
                    .submitLabel(.done)
                    .focused($nameFocused)
                    .padding(.vertical, 14)
                    .cardSurface(selected: nameFocused)

                VStack(alignment: .leading, spacing: 12) {
                    Text(T("setup.plan.title")).font(theme.heading(.headline))
                    planRow("cross.case.fill", T("setup.plan.checkup"), checkupText)
                    planRow("calendar", T("setup.plan.round"), T("setup.plan.round.d"))
                    if !concerns.isEmpty {
                        planRow("scope", T("setup.plan.focus"), concerns.map { T("area.\($0.rawValue)") }.joined(separator: ", "))
                    }
                    if age != .adult || species.isFragile {
                        planRow("exclamationmark.shield.fill", T("setup.plan.careful"), T("setup.plan.careful.d"))
                    }
                    planRow("light.beacon.max.fill", T("setup.plan.emergency"), T("setup.plan.emergency.d"))
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .cardSurface()
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 20)
                VetDisclaimer()
            }
            .padding(.horizontal, 22)
        }
        .scrollDismissesKeyboard(.interactively)
        .screenBackground()
        .safeAreaInset(edge: .bottom) {
            Button(T("setup.pet.cta"), action: finish)
                .buttonStyle(.primary)
                .padding(.horizontal, 22)
                .padding(.vertical, 10)
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) { appeared = true }
            Haptics.success()
        }
    }

    private var checkupText: String {
        let months = Triage.checkupIntervalMonths(age)
        let last = Triage.estimatedLastCheckup(answer: answers["checkup"])
        if let next = Triage.nextCheckup(last: last, ageGroup: age), next > .now {
            return T("setup.plan.checkup.next", months, next.formatted(.dateTime.month(.wide).year()))
        }
        return T("setup.plan.checkup.due", months)
    }

    private func planRow(_ icon: String, _ title: String, _ detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon).foregroundStyle(theme.accent).frame(width: 26)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(theme.font(.subheadline, weight: .semibold))
                Text(detail).font(theme.font(.footnote)).foregroundStyle(.secondary)
            }
        }
    }

    private func finish() {
        // Bei erneutem Fragebogen kein zweites Tier mit gleichem Namen anlegen.
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalName = trimmed.isEmpty ? T("species.\(species.rawValue)") : trimmed
        if !pets.contains(where: { $0.name == finalName && $0.speciesRaw == species.rawValue }) {
            let pet = Pet(name: finalName, species: species, ageGroup: age,
                          lastCheckup: Triage.estimatedLastCheckup(answer: answers["checkup"]))
            context.insert(pet)
            try? context.save()
            UserDefaults.standard.set(pet.id.uuidString, forKey: "pfote.selectedPet")
            Achievements.evaluate(context: context, badges: badges)
        }
        onContinue()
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
    @State private var lastCheckup = Date.now
    @State private var knowsCheckup = false
    @State private var weight: Double?
    @State private var conditions = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("pet.namePlaceholder"), text: $name)
                        .textInputAutocapitalization(.words)
                    Picker(T("pet.species"), selection: $species) {
                        ForEach(Species.allCases) { Label(T("species.\($0.rawValue)"), systemImage: $0.symbol).tag($0) }
                    }
                    Picker(T("pet.age"), selection: $age) {
                        ForEach(AgeGroup.allCases, id: \.self) { Text(T("age.\($0.rawValue)")).tag($0) }
                    }
                }
                Section {
                    HStack {
                        Text(T("pet.weight"))
                        Spacer()
                        TextField(T("pet.weight.placeholder"), value: $weight, format: .number.precision(.fractionLength(0...1)))
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(maxWidth: 90)
                        Text("kg").foregroundStyle(.secondary)
                    }
                    TextField(T("pet.conditions.placeholder"), text: $conditions, axis: .vertical)
                        .lineLimit(1...4)
                } header: {
                    Text(T("pet.health"))
                } footer: {
                    Text(T("pet.health.footer"))
                }
                Section {
                    Toggle(T("pet.checkupKnown"), isOn: $knowsCheckup)
                    if knowsCheckup {
                        DatePicker(T("pet.checkup"), selection: $lastCheckup, in: ...Date.now, displayedComponents: .date)
                    }
                } footer: {
                    Text(T("pet.checkup.footer"))
                }
            }
            .navigationTitle(pet == nil ? T("pet.add") : T("pet.edit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save"), action: save)
                        .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear(perform: load)
        }
    }

    private func load() {
        guard let pet else { return }
        name = pet.name
        species = pet.species
        age = pet.ageGroup
        weight = pet.weightKg > 0 ? pet.weightKg : nil
        conditions = pet.conditions
        if let last = pet.lastCheckup {
            knowsCheckup = true
            lastCheckup = last
        }
    }

    private func save() {
        let trimmed = name.trimmingCharacters(in: .whitespaces)
        if let pet {
            pet.name = trimmed
            pet.speciesRaw = species.rawValue
            pet.ageGroupRaw = age.rawValue
            pet.lastCheckup = knowsCheckup ? lastCheckup : nil
            pet.weightKg = max(0, min(weight ?? 0, 200))
            pet.conditions = conditions.trimmingCharacters(in: .whitespacesAndNewlines)
        } else {
            let new = Pet(name: trimmed, species: species, ageGroup: age, lastCheckup: knowsCheckup ? lastCheckup : nil)
            new.weightKg = max(0, min(weight ?? 0, 200))
            new.conditions = conditions.trimmingCharacters(in: .whitespacesAndNewlines)
            context.insert(new)
            UserDefaults.standard.set(new.id.uuidString, forKey: "pfote.selectedPet")
        }
        try? context.save()
        Achievements.evaluate(context: context, badges: badges)
        dismiss()
    }
}
