import SwiftUI
import SwiftData
import PhotoCore

/// Kurz-Abfrage vor dem Foto, eine Frage je Seite: wo, Warnzeichen, Allgemeinzustand.
/// Warnzeichen führen sofort zur Notfall-Seite, ohne auf eine Auswertung zu warten.
struct CheckSetupView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Pet.createdAt) private var pets: [Pet]
    @AppStorage("pfote.selectedPet") private var selectedRaw = ""

    let request: SetupRequest
    let onStart: (CheckSession) -> Void
    let onCancel: () -> Void

    enum Step: String { case what, flags, general, emergency }

    @State private var step: Step = .what
    @State private var session = CheckSession()
    @State private var newName = ""
    @State private var newSpecies: Species = .dog
    @State private var didLoad = false

    private var selectedPet: Pet? { pets.first { $0.id == session.petID } }
    private var species: Species { selectedPet?.species ?? newSpecies }
    /// Beim Kontrollfoto stehen Tier und Stelle fest.
    private var isFollowUp: Bool { session.followUpOf != nil }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    switch step {
                    case .what: whatStep
                    case .flags: flagsStep
                    case .general: generalStep
                    case .emergency: emergencyStep
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 4)
                .padding(.bottom, 24)
            }
            // Jede Seite beginnt oben.
            .id(step)
            .background(Palette.page.ignoresSafeArea())
            .bottomAction { bottomButton }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    if step == .what || (step == .flags && isFollowUp) {
                        Button(T("common.cancel"), action: onCancel)
                    } else {
                        Button(T("common.back"), action: back)
                    }
                }
            }
        }
        .interactiveDismissDisabled(step != .what)
        .onAppear(perform: load)
    }

    private func load() {
        guard !didLoad else { return }
        didLoad = true
        session.petID = request.petID ?? pets.first { $0.id.uuidString == selectedRaw }?.id ?? pets.first?.id
        if let area = request.area { session.area = area }
        session.side = request.side
        session.spot = request.spot
        session.followUpOf = request.followUpOf
        if isFollowUp { step = .flags }
        // Bildschirmfotos: `-shotSetup what|flags|general|emergency`.
        if let raw = UserDefaults.standard.string(forKey: "shotSetup"), let shot = Step(rawValue: raw) {
            step = shot
            if shot == .emergency { session.flags = ["breathing"] }
        }
    }

    private func go(_ next: Step) {
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { step = next }
    }

    private func back() {
        switch step {
        case .what: onCancel()
        case .flags: go(.what)
        case .general, .emergency: go(.flags)
        }
    }

    // MARK: Seite 1, wo?

    @ViewBuilder
    private var whatStep: some View {
        header(T("setup.what.title"), T("setup.what.sub"))
        if pets.isEmpty {
            VStack(alignment: .leading, spacing: 14) {
                TextField(T("pet.namePlaceholder"), text: $newName)
                    .font(AppFont.rounded(.title2, .semibold))
                    .textInputAutocapitalization(.words)
                    .submitLabel(.done)
                    .padding(.vertical, 8)
                    .overlay(alignment: .bottom) { Hairline() }
                WordQuestion(title: T("pet.species"),
                             options: Species.allCases.map { WordOption(id: $0.rawValue, title: T("species.\($0.rawValue)")) },
                             selection: Binding(get: { newSpecies.rawValue }, set: { newSpecies = Species(raw: $0); animalChanged() }))
            }
        } else if pets.count > 1 {
            FlowLayout(spacing: 8) {
                ForEach(pets) { pet in
                    WordChip(title: pet.displayName, selected: session.petID == pet.id) {
                        session.petID = pet.id
                        animalChanged()
                    }
                }
            }
        }

        BodyFigure(species: species, coat: selectedPet?.coat ?? .white, marks: marks, onTap: tap)
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .background(Palette.field, in: RoundedRectangle(cornerRadius: 18, style: .continuous))

        VStack(alignment: .leading, spacing: 12) {
            Text(Spots.name(area: session.area, side: session.side, point: session.spot, species: species))
                .font(AppFont.section).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.updatesFrequently)
            FlowLayout(spacing: 8) {
                ForEach(BodyArea.allCases) { area in
                    WordChip(title: Spots.areaName(area, species), selected: session.area == area) {
                        guard session.area != area else { return }
                        session.area = area
                        session.spot = nil
                        if !Spots.hasSide(area) { session.side = nil }
                    }
                }
            }
            Text(T(species == .bird && session.area == .coat ? "area.coat.bird.hint" : "area.\(session.area.rawValue).hint"))
                .font(AppFont.small).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }

        if Spots.hasSide(session.area) {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("side.title")).font(AppFont.strong).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                FlowLayout(spacing: 8) {
                    ForEach(BodySide.allCases) { side in
                        WordChip(title: side.title, selected: session.side == side) {
                            session.side = session.side == side ? nil : side
                        }
                    }
                }
            }
        }
    }

    /// Anderes Tier: Punkt und Warnzeichen gehören zur Tierart und beginnen von vorn.
    private func animalChanged() {
        session.spot = nil
        session.flags = []
    }

    private var marks: [BodyMark] {
        var all: [BodyMark] = []
        if species != .other {
            for area in [BodyArea.eye, .ear, .mouth, .paw] where area != session.area {
                all.append(BodyMark(id: area.rawValue, point: Spots.anchor(area, species), kind: .target))
            }
        }
        if session.area != .figure {
            all.append(BodyMark(id: "chosen", point: session.spot ?? Spots.anchor(session.area, species), kind: .chosen))
        }
        return all
    }

    private func tap(_ point: CGPoint) {
        Haptics.tick()
        let hit = Spots.hit(point, species: species, current: session.area)
        session.area = hit.area
        session.spot = Spots.isFree(hit.area) ? hit.point : nil
        if !Spots.hasSide(hit.area) { session.side = nil }
    }

    // MARK: Seite 2, Warnzeichen

    @ViewBuilder
    private var flagsStep: some View {
        header(T("setup.flags.title"), T("setup.flags.sub"))
        VStack(spacing: 0) {
            ForEach(Triage.redFlags(for: species)) { flag in
                let isOn = session.flags.contains(flag.id)
                Button {
                    Haptics.tick()
                    if isOn { session.flags.remove(flag.id) } else { session.flags.insert(flag.id) }
                } label: {
                    VStack(spacing: 0) {
                        Hairline()
                        HStack(alignment: .firstTextBaseline, spacing: 14) {
                            Text(flag.title)
                                .font(AppFont.rounded(.body, isOn ? .semibold : .regular))
                                .foregroundStyle(isOn ? Palette.alarm : Palette.ink)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: 0)
                            Image(systemName: isOn ? "checkmark.square.fill" : "square")
                                .font(.title3)
                                .foregroundStyle(isOn ? Palette.alarm : Palette.muted)
                                .accessibilityHidden(true)
                        }
                        .padding(.vertical, 13)
                        .contentShape(Rectangle())
                    }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
    }

    // MARK: Seite 3, wie wirkt es sonst?

    @ViewBuilder
    private var generalStep: some View {
        WordQuestion(title: T("setup.general"), options: options(["normal", "quiet", "ill"], prefix: "general."), selection: $session.general)
        WordQuestion(title: T("setup.since"), options: options(["today", "days", "week"], prefix: "since."), selection: $session.since)
        if Triage.floor(session: session, species: species, ageGroup: selectedPet?.ageGroup ?? .adult) >= .today {
            Text(T("setup.general.call")).font(AppFont.strong).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func options(_ values: [String], prefix: String) -> [WordOption] {
        values.map { WordOption(id: $0, title: T(prefix + $0)) }
    }

    // MARK: Notfall

    @ViewBuilder
    private var emergencyStep: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("setup.emergency.title")).font(AppFont.rounded(.largeTitle, .bold)).foregroundStyle(Palette.alarm)
                .accessibilityAddTraits(.isHeader)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            Text(T("setup.emergency.sub")).font(AppFont.body).foregroundStyle(Palette.ink)
        }
        .fixedSize(horizontal: false, vertical: true)
        EmergencyActions()
        TextSection(title: T("setup.emergency.youSaid")) {
            Sentences(items: Triage.redFlags(for: species).filter { session.flags.contains($0.id) }.map(\.title))
        }
        TextSection(title: T("emergency.onTheWay")) {
            Sentences(items: (1...4).map { T("emergency.way.\($0)") })
        }
    }

    // MARK: Knopf unten

    @ViewBuilder
    private var bottomButton: some View {
        switch step {
        case .what:
            Button(T("setup.next")) {
                ensurePet()
                go(.flags)
            }
            .buttonStyle(.primary)
        case .flags:
            if session.flags.isEmpty {
                Button(T("setup.flags.none")) { go(.general) }.buttonStyle(.primary)
            } else {
                Button(T("setup.emergency.button")) {
                    Haptics.warning()
                    go(.emergency)
                }
                .buttonStyle(AlarmButtonStyle())
            }
        case .general:
            Button(T("setup.toPhoto")) { onStart(session) }.buttonStyle(.primary)
        case .emergency:
            Button(T("setup.emergency.photo")) { onStart(session) }.buttonStyle(QuietButtonStyle())
        }
    }

    private func header(_ title: String, _ sub: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(AppFont.title).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
            Text(sub).font(AppFont.body).foregroundStyle(Palette.muted)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    /// Ohne angelegtes Tier wird es hier angelegt (Name darf leer bleiben).
    private func ensurePet() {
        guard pets.isEmpty else { return }
        let name = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        let pet = Pet(name: name.isEmpty ? T("species.\(newSpecies.rawValue)") : name, species: newSpecies, ageGroup: .adult)
        context.insert(pet)
        try? context.save()
        selectedRaw = pet.id.uuidString
        session.petID = pet.id
        Achievements.evaluate(context: context, badges: badges)
    }
}
