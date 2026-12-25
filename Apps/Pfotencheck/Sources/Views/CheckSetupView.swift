import SwiftUI
import SwiftData
import UIKit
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
    /// Der Kopf ist auf dem ganzen Tier klein; antippen vergrößert ihn erst.
    @State private var isZoomed = false
    @State private var showPhoto = false
    @Environment(\.dynamicTypeSize) private var typeSize

    private var selectedPet: Pet? { pets.first { $0.id == session.petID } }
    private var species: Species { selectedPet?.species ?? newSpecies }
    /// Beim Kontrollfoto stehen Tier und Stelle fest.
    private var isFollowUp: Bool { session.followUpOf != nil }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            if step == .what, let pet = selectedPet, let look = PetLook(pet), !typeSize.isAccessibilitySize {
                pointing(pet, look)
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        switch step {
                        case .what: wordStep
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
                .scrollDismissesKeyboard(.interactively)
            }
        }
        .background(Palette.page.ignoresSafeArea())
        .bottomAction { bottomButton }
        .sheet(isPresented: $showPhoto) { if let pet = selectedPet { PetPhotoSheet(pet: pet) } }
        .onAppear(perform: load)
    }

    private var topBar: some View {
        HStack {
            if step == .what || (step == .flags && isFollowUp) {
                RoundButton(symbol: "xmark", label: T("common.cancel"), action: onCancel)
            } else {
                RoundButton(symbol: "chevron.left", label: T("common.back"), action: back)
            }
            Spacer()
            if step == .what, pets.count > 1 {
                PetSwitch(pets: pets, selected: session.petID, onSelect: { pet in
                    session.petID = pet.id
                    animalChanged()
                }, tint: Palette.field)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 6)
        .padding(.bottom, 2)
    }

    private func load() {
        guard !didLoad else { return }
        didLoad = true
        session.petID = request.petID ?? pets.first { $0.id.uuidString == selectedRaw }?.id ?? pets.first?.id
        if let area = request.area { session.area = area }
        session.side = request.side
        session.spot = request.spot
        session.photoSpot = request.photoSpot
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

    private static let wordHeight: CGFloat = 44
    private static let wordGap: CGFloat = 4

    /// Das Tier rechts, die Wörter links; Linien verbinden beides.
    private func pointing(_ pet: Pet, _ look: PetLook) -> some View {
        GeometryReader { geo in
            ScrollView {
                VStack(spacing: 8) {
                    GeometryReader { area in
                        figure(pet, look, size: area.size)
                    }
                    .frame(minHeight: 460)
                    below(pet)
                        .frame(maxWidth: .infinity, minHeight: 76, alignment: .top)
                        .padding(.horizontal, 24)
                }
                .frame(minHeight: geo.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }

    private func stage(_ look: PetLook, size: CGSize) -> PhotoStage {
        let box = CGRect(x: size.width * 0.415, y: 4, width: size.width * 0.585 - 2, height: size.height - 12)
        guard isZoomed, let head = look.anchors.head else { return PhotoStage.whole(look.anchors, isCutout: look.isCutout, in: box) }
        return PhotoStage.cover(box, box: head, aspect: look.anchors.aspect)
    }

    private func figure(_ pet: Pet, _ look: PetLook, size: CGSize) -> some View {
        let stage = self.stage(look, size: size)
        let chosen = pet.photoPoint(area: session.area, side: session.side, spot: session.photoSpot)
        let headIsSmall = !isZoomed && stage.frame.width * (look.anchors.head?.rect.width ?? 1) < 200
        return ZStack(alignment: .topLeading) {
            PetPhoto(look: look, stage: stage) { tap($0, look: look, zoomsFirst: headIsSmall) }
            VStack(alignment: .leading, spacing: Self.wordGap) {
                Text(T("setup.what.title")).font(AppFont.title).foregroundStyle(Palette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .accessibilityAddTraits(.isHeader)
                    // Auf einer Kante mit den Wörtern, mit Abstand zum Schließen-Knopf.
                    .padding(.leading, 12)
                    .padding(.top, 8)
                    .padding(.bottom, 12)
                ForEach(BodyArea.choices) { area in word(area) }
            }
            .padding(.leading, 12)
            .frame(maxWidth: size.width * 0.5, alignment: .leading)
            if isZoomed {
                Button(T("setup.what.zoomOut")) { zoom(false) }
                    .buttonStyle(QuietButtonStyle())
                    .padding(.horizontal, 14)
                    .background(Palette.page.opacity(0.92), in: Capsule())
                    .position(x: size.width * 0.71, y: size.height - 40)
            }
        }
        .overlayPreferenceValue(WordBounds.self) { bounds in
            GeometryReader { proxy in
                ZStack(alignment: .topLeading) {
                    ForEach(Self.pointed) { area in
                        if area != session.area, let point = look.anchors.point(area, side: nil), let anchor = bounds[area], !isHidden(point, stage) {
                            link(from: proxy[anchor], to: stage.place(point), gap: 6, color: Palette.done, width: 1.2)
                            Circle().fill(Palette.page).overlay(Circle().strokeBorder(Palette.done, lineWidth: 1.5))
                                .frame(width: 11, height: 11)
                                .position(stage.place(point))
                        }
                    }
                    if let chosen, !isHidden(chosen, stage) {
                        if let anchor = bounds[session.area] {
                            link(from: proxy[anchor], to: stage.place(chosen), gap: 18, color: Palette.action, width: 2)
                        }
                        SpotRing(color: Palette.action, diameter: 32, width: 4).position(stage.place(chosen))
                    }
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }

    /// Bereiche mit einem festen Punkt am Tier.
    private static let pointed: [BodyArea] = [.eye, .ear, .mouth, .paw]

    private func isHidden(_ point: PhotoPoint, _ stage: PhotoStage) -> Bool {
        guard isZoomed, let clip = stage.clip else { return false }
        return !clip.contains(stage.place(point))
    }

    private func link(from word: CGRect, to point: CGPoint, gap: CGFloat, color: Color, width: CGFloat) -> some View {
        LinkLine(from: CGPoint(x: word.maxX + 2, y: word.midY), to: point, endGap: gap, color: color, width: width)
    }

    private func word(_ area: BodyArea) -> some View {
        let isOn = session.area == area
        return Button {
            Haptics.tick()
            choose(area)
        } label: {
            Text(Spots.areaName(area, species))
                .font(AppFont.text(.body, isOn ? .semibold : .medium))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .foregroundStyle(isOn ? Palette.onAction : Palette.ink)
                .padding(.horizontal, 12)
                .frame(minHeight: Self.wordHeight)
                .background(isOn ? Palette.action : Color.clear, in: Capsule())
                .anchorPreference(key: WordBounds.self, value: .bounds) { [area: $0] }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }

    /// Unter dem Tier: die Frage nach der Seite, sonst ein Hinweis.
    @ViewBuilder
    private func below(_ pet: Pet) -> some View {
        if Spots.isFree(session.area), session.photoSpot == nil {
            hint(T("setup.what.point"), strong: true)
        } else if Spots.hasSide(session.area) {
            sides
        } else {
            hint(session.area == .figure ? T("area.figure.hint") : T("setup.what.tap", pet.displayName), strong: false)
        }
    }

    private func hint(_ text: String, strong: Bool) -> some View {
        Text(text).font(strong ? AppFont.strong : AppFont.small).foregroundStyle(strong ? Palette.ink : Palette.muted)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
    }

    private var sides: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("side.title")).font(AppFont.small).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            FlowLayout(spacing: 8) {
                ForEach(BodySide.allCases) { side in
                    WordChip(title: side.title, selected: session.side == side) {
                        session.side = session.side == side ? nil : side
                        // Der getippte Punkt lag vielleicht auf der anderen Seite; bei Haut bleibt er.
                        if !Spots.isFree(session.area) { session.photoSpot = nil }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func choose(_ area: BodyArea) {
        guard session.area != area else { return }
        session.area = area
        session.spot = nil
        session.photoSpot = nil
        if !Spots.hasSide(area) { session.side = nil }
        if ![.eye, .ear, .mouth].contains(area) { zoom(false) }
    }

    private func zoom(_ on: Bool) {
        guard isZoomed != on else { return }
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.25)) { isZoomed = on }
    }

    private func tap(_ point: PhotoPoint, look: PetLook, zoomsFirst: Bool) {
        Haptics.tick()
        // Auge, Ohr und Maul liegen dicht beieinander: ein kleiner Kopf wird erst groß.
        if zoomsFirst, let head = look.anchors.head, head.contains(point) { return zoom(true) }
        let reach = isZoomed ? 0.035 : Spots.reach
        let hit = Spots.hit(point, anchors: look.anchors, current: session.area, side: session.side, reach: reach)
        session.area = hit.area
        session.side = Spots.hasSide(hit.area) ? hit.side : nil
        session.spot = nil
        session.photoSpot = hit.point.flatMap { selectedPet?.spot(at: $0) }
    }

    /// Ohne Foto des Tiers und bei sehr großer Schrift: alles als Wörter.
    @ViewBuilder
    private var wordStep: some View {
        header(T("setup.what.title"), pets.isEmpty ? "" : (selectedPet?.displayName ?? ""))
        if pets.isEmpty {
            VStack(alignment: .leading, spacing: 14) {
                TextField(T("pet.namePlaceholder"), text: $newName)
                    .font(AppFont.text(.title2, .semibold))
                    .textInputAutocapitalization(.words)
                    .submitLabel(.done)
                    .padding(.vertical, 8)
                    .overlay(alignment: .bottom) { Hairline() }
                WordQuestion(title: T("pet.species"),
                             options: Species.allCases.map { WordOption(id: $0.rawValue, title: T("species.\($0.rawValue)")) },
                             selection: Binding(get: { newSpecies.rawValue }, set: { newSpecies = Species(raw: $0); animalChanged() }))
            }
        }
        if let pet = selectedPet, let look = PetLook(pet) {
            GeometryReader { geo in
                let box = CGRect(origin: .zero, size: geo.size)
                let stage = PhotoStage.whole(look.anchors, isCutout: look.isCutout, in: box, alignment: .center)
                ZStack(alignment: .topLeading) {
                    PetPhoto(look: look, stage: stage) { tap($0, look: look, zoomsFirst: false) }
                    if let point = pet.photoPoint(area: session.area, side: session.side, spot: session.photoSpot) {
                        SpotRing(color: Palette.action, diameter: 32, width: 4).position(stage.place(point))
                    }
                }
            }
            .frame(height: 320)
        }
        VStack(alignment: .leading, spacing: 12) {
            FlowLayout(spacing: 8) {
                ForEach(BodyArea.choices) { area in
                    WordChip(title: Spots.areaName(area, species), selected: session.area == area) { choose(area) }
                }
            }
            Text(areaHint).font(AppFont.small).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        if Spots.isFree(session.area) {
            if let pet = selectedPet, pet.portrait != nil {
                Text(T("setup.what.point")).font(AppFont.strong).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            } else if !Spots.regions(species).isEmpty {
                WordQuestion(title: T("setup.region"),
                             options: Spots.regions(species).map { region in
                                 let name = T("region.\(region)")
                                 return WordOption(id: region, title: name.prefix(1).uppercased() + name.dropFirst())
                             },
                             selection: Binding(get: { session.spot.flatMap { Spots.region($0, species: species) } ?? "" },
                                                set: { session.spot = Spots.regionPoint($0, species: species) }))
            }
        }
        if Spots.hasSide(session.area) { sides }
        if let pet = selectedPet, pet.portrait == nil {
            Button { showPhoto = true } label: { LinkRow(title: T("pet.photo.title", pet.displayName), detail: T("pet.photo.body")) }
                .buttonStyle(.plain)
        }
    }

    private var areaHint: String { T(species == .bird && session.area == .coat ? "area.coat.bird.hint" : "area.\(session.area.rawValue).hint") }

    /// Anderes Tier: Stelle und Warnzeichen gehören zum Tier und beginnen von vorn.
    private func animalChanged() {
        session.spot = nil
        session.photoSpot = nil
        session.flags = []
        isZoomed = false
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
                                .font(AppFont.text(.body, isOn ? .semibold : .regular))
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
            Text(T("setup.emergency.title")).font(AppFont.text(.largeTitle, .bold)).foregroundStyle(Palette.alarm)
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
            if !sub.isEmpty { Text(sub).font(AppFont.body).foregroundStyle(Palette.muted) }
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

/// Wo jedes Wort steht, damit die Linie dort beginnt.
private struct WordBounds: PreferenceKey {
    static let defaultValue: [BodyArea: Anchor<CGRect>] = [:]
    static func reduce(value: inout [BodyArea: Anchor<CGRect>], nextValue: () -> [BodyArea: Anchor<CGRect>]) {
        value.merge(nextValue()) { _, new in new }
    }
}
