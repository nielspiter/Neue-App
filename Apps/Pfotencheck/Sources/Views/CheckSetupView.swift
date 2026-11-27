import SwiftUI
import SwiftData
import PhotoCore

/// Kurz-Abfrage vor dem Foto: welches Tier, welcher Bereich, Warnzeichen, Allgemeinzustand.
/// Warnzeichen führen sofort zur Notfall-Seite, ohne auf eine Auswertung zu warten.
struct CheckSetupView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Pet.createdAt) private var pets: [Pet]

    let request: SetupRequest
    let onStart: (CheckSession) -> Void
    let onCancel: () -> Void

    enum Step { case what, how, emergency }

    @State private var step: Step = .what
    @State private var session = CheckSession()
    @State private var newName = ""
    @State private var newSpecies: Species = .dog
    @State private var didLoad = false

    private var selectedPet: Pet? { pets.first { $0.id == session.petID } }
    private var species: Species { selectedPet?.species ?? newSpecies }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    switch step {
                    case .what: whatStep
                    case .how: howStep
                    case .emergency: emergencyStep
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 24)
                .animation(.spring(response: 0.4, dampingFraction: 0.85), value: step)
            }
            .screenBackground()
            .safeAreaInset(edge: .bottom) { bottomBar }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    if step == .what {
                        Button(T("common.cancel"), action: onCancel)
                    } else {
                        Button {
                            withAnimation { step = step == .emergency ? .how : .what }
                        } label: {
                            Label(T("common.back"), systemImage: "chevron.left")
                        }
                    }
                }
                ToolbarItem(placement: .principal) {
                    Text(T("check.new")).font(theme.font(.headline, weight: .semibold))
                }
            }
        }
        .onAppear(perform: load)
    }

    private func load() {
        guard !didLoad else { return }
        didLoad = true
        session.petID = request.petID ?? pets.first?.id
        if let area = request.area { session.area = area }
        session.followUpOf = request.followUpOf
    }

    // MARK: Schritt 1: Wer und was?

    @ViewBuilder
    private var whatStep: some View {
        header(T("setup.what.title"), T("setup.what.sub"))
        if pets.isEmpty {
            Card {
                VStack(alignment: .leading, spacing: 12) {
                    TextField(T("pet.namePlaceholder"), text: $newName)
                        .font(theme.font(.title3, weight: .semibold))
                        .textInputAutocapitalization(.words)
                    FlowLayout(spacing: 8) {
                        ForEach(Species.allCases) { item in
                            choiceChip(T("species.\(item.rawValue)"), symbol: item.symbol, selected: newSpecies == item) {
                                newSpecies = item
                            }
                        }
                    }
                }
            }
        } else {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(pets) { pet in
                        Button {
                            Haptics.tick()
                            session.petID = pet.id
                        } label: {
                            VStack(spacing: 6) {
                                PetAvatar(species: pet.species, size: 58)
                                Text(pet.name).font(theme.font(.subheadline, weight: .semibold)).lineLimit(1)
                            }
                            .frame(width: 92)
                            .padding(.vertical, 12)
                            .cardSurface(selected: session.petID == pet.id)
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(session.petID == pet.id ? .isSelected : [])
                    }
                }
                .padding(2)
            }
        }

        SectionHeader(T("setup.area"))
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
            ForEach(BodyArea.allCases) { area in
                Button {
                    Haptics.tick()
                    session.area = area
                } label: {
                    VStack(alignment: .leading, spacing: 8) {
                        Image(systemName: area.symbol)
                            .font(.title3)
                            .foregroundStyle(session.area == area ? theme.onAccent : theme.accent)
                            .frame(width: 40, height: 40)
                            .background(session.area == area ? AnyShapeStyle(theme.accent) : AnyShapeStyle(theme.accent.opacity(0.12)), in: Circle())
                        Text(T("area.\(area.rawValue)")).font(theme.font(.headline, weight: .semibold))
                        Text(T("area.\(area.rawValue).hint")).font(.caption).foregroundStyle(.secondary)
                            .lineLimit(2, reservesSpace: true)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .cardSurface(selected: session.area == area)
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(session.area == area ? .isSelected : [])
            }
        }
    }

    // MARK: Schritt 2: Wie geht es dem Tier?

    @ViewBuilder
    private var howStep: some View {
        header(T("setup.flags.title"), T("setup.flags.sub"))
        Card(padding: 6) {
            VStack(spacing: 0) {
                ForEach(Triage.redFlags(for: species)) { flag in
                    Button {
                        Haptics.tick()
                        if session.flags.contains(flag.id) { session.flags.remove(flag.id) } else { session.flags.insert(flag.id) }
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: flag.systemImage)
                                .foregroundStyle(Urgency.emergency.color)
                                .frame(width: 28)
                            Text(flag.title).font(theme.font(.subheadline)).multilineTextAlignment(.leading)
                            Spacer(minLength: 8)
                            Image(systemName: session.flags.contains(flag.id) ? "checkmark.circle.fill" : "circle")
                                .font(.title3)
                                .foregroundStyle(session.flags.contains(flag.id) ? Urgency.emergency.color : Color.secondary.opacity(0.5))
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 11)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(session.flags.contains(flag.id) ? .isSelected : [])
                }
            }
        }

        SectionHeader(T("setup.general"))
        segmented([("normal", T("general.normal")), ("quiet", T("general.quiet")), ("ill", T("general.ill"))], value: $session.general)
        SectionHeader(T("setup.since"))
        segmented([("today", T("since.today")), ("days", T("since.days")), ("week", T("since.week"))], value: $session.since)
    }

    // MARK: Schritt 3: Notfall

    @ViewBuilder
    private var emergencyStep: some View {
        VStack(alignment: .leading, spacing: 14) {
            Image(systemName: Urgency.emergency.symbol)
                .font(.system(size: 44, weight: .bold))
                .foregroundStyle(Urgency.emergency.color)
                .symbolEffect(.pulse)
            Text(T("setup.emergency.title")).font(theme.heading(.title))
            Text(T("setup.emergency.sub")).font(theme.font(.body)).foregroundStyle(.secondary)
        }
        .padding(.top, 8)
        Card {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("setup.emergency.youSaid")).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                ForEach(Triage.redFlags(for: species).filter { session.flags.contains($0.id) }) { flag in
                    Label(flag.title, systemImage: flag.systemImage)
                        .font(theme.font(.subheadline, weight: .semibold))
                        .foregroundStyle(Urgency.emergency.color)
                }
            }
        }
        EmergencyActions()
        SectionHeader(T("emergency.onTheWay"))
        Card {
            VStack(alignment: .leading, spacing: 10) {
                ForEach(1...4, id: \.self) { index in
                    Label(T("emergency.way.\(index)"), systemImage: "checkmark")
                        .font(theme.font(.subheadline))
                }
            }
        }
    }

    // MARK: Knopfleiste unten

    private var bottomBar: some View {
        VStack(spacing: 8) {
            switch step {
            case .what:
                Button(T("setup.next")) {
                    ensurePet()
                    withAnimation { step = .how }
                }
                .buttonStyle(.primary)
            case .how:
                if session.flags.isEmpty {
                    Button {
                        onStart(session)
                    } label: {
                        Label(T("setup.toPhoto"), systemImage: "camera.fill")
                    }
                    .buttonStyle(.primary)
                } else {
                    Button(T("setup.emergency.button")) {
                        Haptics.warning()
                        withAnimation { step = .emergency }
                    }
                    .buttonStyle(EmergencyButtonStyle())
                }
            case .emergency:
                Button(T("setup.emergency.photo")) { onStart(session) }
                    .buttonStyle(.secondary)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(.bar)
    }

    // MARK: Hilfen

    private func header(_ title: String, _ sub: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(theme.heading(.title2))
            Text(sub).font(theme.font(.subheadline)).foregroundStyle(.secondary)
        }
    }

    private func choiceChip(_ title: String, symbol: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Label(title, systemImage: symbol)
                .font(theme.font(.subheadline, weight: .semibold))
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .foregroundStyle(selected ? theme.onAccent : theme.accent)
                .background(selected ? AnyShapeStyle(theme.accent) : AnyShapeStyle(theme.accent.opacity(0.12)), in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func segmented(_ options: [(String, String)], value: Binding<String>) -> some View {
        HStack(spacing: 8) {
            ForEach(options.indices, id: \.self) { index in
                let option = options[index]
                let selected = value.wrappedValue == option.0
                Button {
                    Haptics.tick()
                    value.wrappedValue = option.0
                } label: {
                    Text(option.1)
                        .font(theme.font(.subheadline, weight: .semibold))
                        .multilineTextAlignment(.center)
                        .minimumScaleFactor(0.8)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .padding(.horizontal, 6)
                        .foregroundStyle(selected ? theme.onAccent : .primary)
                        .background(selected ? AnyShapeStyle(theme.accent) : AnyShapeStyle(Color.cardBackground),
                                    in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
    }

    /// Ohne angelegtes Tier wird es hier angelegt (Name darf leer bleiben).
    private func ensurePet() {
        guard pets.isEmpty else { return }
        let name = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        let pet = Pet(name: name.isEmpty ? T("species.\(newSpecies.rawValue)") : name, species: newSpecies, ageGroup: .adult)
        context.insert(pet)
        try? context.save()
        session.petID = pet.id
        Achievements.evaluate(context: context, badges: badges)
    }
}
