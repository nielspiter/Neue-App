import SwiftUI
import SwiftData
import UIKit
import PhotoCore

/// Kurz-Abfrage vor dem Foto: wo, vier Ja/Nein-Fragen mit den übrigen Warnzeichen, Allgemeinzustand.
/// Warnzeichen führen sofort zur Notfall-Seite, ohne auf eine Auswertung zu warten.
struct CheckSetupView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(BadgeStore.self) private var badges
    @Query(filter: #Predicate<Pet> { $0.passedAt == nil }, sort: \Pet.createdAt) private var pets: [Pet]
    @AppStorage("pfote.selectedPet") private var selectedRaw = ""

    let request: SetupRequest
    let onStart: (CheckSession) -> Void
    let onCancel: () -> Void

    enum Step: String { case what, flags, general, ask, emergency }

    @State private var step: Step = .what
    @State private var session = CheckSession()
    @State private var newName = ""
    @State private var newSpecies: Species = .dog
    @State private var didLoad = false
    @State private var asksDiscard = false
    /// Der Kopf ist auf dem ganzen Tier klein; antippen vergrößert ihn erst.
    @State private var isZoomed = false
    @State private var showPhoto = false
    /// Ausweg: alle Bereiche als Wörter.
    @State private var showWords = false
    /// Nachfragen zu Gefahrenwörtern der Notiz und die Antworten („yes“, „no“).
    @State private var questions: [String] = []
    @State private var answers: [String: String] = [:]
    /// Von wo es zur Notfall-Seite ging; Zurück führt wieder dorthin.
    @State private var beforeEmergency: Step = .flags
    /// Zeichen, die nur aus der Notiz stammen: Beim Zurückgehen verschwinden sie wieder, damit geänderte Worte neu gelten.
    @State private var fromNote: Set<String> = []
    /// „Heute noch anrufen“ unter der Notiz; wird erst nach einer kurzen Tipp-Pause neu gerechnet.
    @State private var callsToday = false
    @FocusState private var isTyping: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    private var selectedPet: Pet? { pets.first { $0.id == session.petID } }
    private var species: Species { selectedPet?.species ?? newSpecies }
    /// Beim Kontrollfoto stehen Tier und Stelle fest.
    private var isFollowUp: Bool { session.followUpOf != nil }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            if isPointing, let pet = selectedPet, let look = PetLook(pet) {
                pointing(pet, look)
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        switch step {
                        case .what: wordStep
                        case .flags: flagsStep
                        case .general: generalStep
                        case .ask: askStep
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
        // Bei den Warnzeichen steht rechts ein Kästchen: Der Rand ist dort hoch genug, dass kein Rest davon stehen bleibt.
        .bottomAction(edge: step == .flags ? 52 : 18) { bottomButton }
        .sheet(isPresented: $showPhoto) { if let pet = selectedPet { PetPhotoSheet(pet: pet) } }
        .sheet(isPresented: $showWords) { wordsSheet }
        .asksToDiscard($asksDiscard, discard: onCancel)
        .onAppear(perform: load)
    }

    /// Mit einem Foto des Tiers wird gezeigt statt gelesen; bei sehr großer Schrift stehen die Wörter da.
    private var isPointing: Bool { step == .what && !typeSize.isAccessibilitySize && PetLook(selectedPet) != nil }

    private var topBar: some View {
        HStack {
            if step == .what || (step == .flags && isFollowUp) {
                RoundButton(symbol: "xmark", label: T("common.cancel"), action: leave)
            } else {
                RoundButton(symbol: "chevron.left", label: T("common.back"), action: back)
            }
            if isPointing {
                Text(T("setup.what.title")).font(AppFont.title).foregroundStyle(Palette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.leading, 6)
            }
            Spacer(minLength: 8)
            // Der Weg zum Notfall steht auf jeder Seite, ohne etwas anzukreuzen.
            if step != .emergency { RoundButton(symbol: "cross.case", label: T("tab.emergency")) { showEmergency() } }
            if step == .what, pets.count > 1 {
                PetSwitch(pets: pets, selected: session.petID, onSelect: { pet in
                    session.petID = pet.id
                    animalChanged()
                }, tint: Palette.field)
            }
        }
        .padding(.horizontal, 24)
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
        isZoomed = zooms(to: session.area)
        // Bildschirmfotos: `-shotSetup what|flags|general|emergency`; `note` = eine Notiz mit Gift führt zur Notfall-Seite, `ask` = zur Nachfrage bei einem Gefahrenwort.
        if let raw = UserDefaults.standard.string(forKey: "shotSetup") {
            if raw == "ask" {
                step = .general
                session.note = T("setup.note.shot.open")
                proceed()
            } else if let shot = Step(rawValue: raw) {
                step = shot
                if shot == .emergency { session.flags = ["breathing"] }
                if shot == .general { session.note = T("setup.note.shot.calm") }
            } else if raw == "note" {
                step = .general
                session.note = T("setup.note.shot")
                proceed()
            }
        }
    }

    private func go(_ next: Step) {
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { step = next }
    }

    private func back() {
        switch step {
        case .what: leave()
        case .flags: go(.what)
        case .general: go(.flags)
        case .ask: go(.general)
        case .emergency:
            session.flags.subtract(fromNote)
            fromNote = []
            go(beforeEmergency)
        }
    }

    /// Eine geschriebene Notiz geht nicht mit einem Tipp verloren.
    private func leave() {
        if session.note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { onCancel() } else { asksDiscard = true }
    }

    private func showEmergency() {
        isTyping = false
        beforeEmergency = step
        go(.emergency)
    }

    // MARK: Notiz prüfen

    /// Die eigenen Worte werden hier geprüft, auf dem iPhone und ohne Netz, bevor die Kamera aufgeht.
    private func proceed() {
        isTyping = false
        let before = session.flags
        let open = Triage.applyNote(&session, species: species)
        fromNote = session.flags.subtracting(before)
        if !session.flags.isEmpty {
            Haptics.warning()
            showEmergency()
        } else if open.isEmpty {
            session.noteAnswered = true
            onStart(session)
        } else {
            questions = open
            answers = [:]
            go(.ask)
        }
    }

    /// „Trifft nicht zu“: Das Wort war anders gemeint. Weitere Nachfragen kommen noch, und das Ergebnis heißt trotzdem nie „Weiter beobachten“.
    private func denyNote() {
        session.denied.formUnion(fromNote)
        session.flags.subtract(fromNote)
        fromNote = []
        step = .general
        proceed()
    }

    private func answer(_ id: String, applies: Bool) {
        guard applies else {
            answers[id] = "no"
            return
        }
        // Beim Zurückgehen ist die Frage wieder offen.
        answers[id] = nil
        session.flags.insert(id)
        fromNote = [id]
        Haptics.warning()
        showEmergency()
    }

    // MARK: Seite 1, wo?

    /// Das Tier füllt die Seite, darauf die erkannten Punkte und der blaue Ring. Darunter steht in Worten, was gewählt ist.
    private func pointing(_ pet: Pet, _ look: PetLook) -> some View {
        GeometryReader { geo in
            ScrollView {
                VStack(spacing: 14) {
                    GeometryReader { area in
                        figure(pet, look, size: area.size)
                    }
                    .frame(minHeight: 340)
                    chosenSpot(pet)
                        .frame(maxWidth: .infinity, minHeight: 104, alignment: .top)
                        .padding(.horizontal, 24)
                        .padding(.bottom, 14)  // „links“ und „rechts“ stehen frei über dem weichen Rand der Knopfleiste
                }
                .frame(minHeight: geo.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }

    private func stage(_ look: PetLook, size: CGSize) -> PhotoStage {
        let box = CGRect(x: 24, y: 10, width: size.width - 48, height: size.height - 18)
        // Beiderseits Platz für die Namen; der Kopf füllt die Mitte.
        let middle = CGRect(x: AnchorNames.room, y: box.minY, width: size.width - AnchorNames.room * 2, height: box.height)
        if isZoomed, look.isCutout {
            let head = CGRect(x: middle.minX, y: size.height * 0.14, width: middle.width, height: size.height * 0.62)
            if let close = PhotoStage.closeUp(look.anchors, in: head, clip: CGRect(origin: .zero, size: size)) { return close }
        }
        guard isZoomed, let head = look.anchors.head else {
            let subject = look.anchors.subject.rect
            let isNarrow = subject.width * CGFloat(look.anchors.aspect) < subject.height * 0.75
            if look.isCutout, isNarrow {
                // Unter den Pfoten bleibt Platz für ihre Namen.
                var standing = middle
                standing.size.height -= AnchorNames.pawDrop + 4
                // Über dem Kopf stehen die Namen der Augen.
                standing.origin.y += 30
                standing.size.height -= 30
                return PhotoStage.whole(look.anchors, isCutout: true, in: standing, alignment: .center)
            }
            let centered = PhotoStage.whole(look.anchors, isCutout: look.isCutout, in: box, alignment: .center)
            let isWide = centered.frame.width * look.anchors.subject.rect.width > size.width - 200
            guard look.isCutout, isWide else { return centered }
            // Ein breites Tier rückt nach links, damit rechts Platz für die Namen bleibt.
            let free = CGRect(x: 14, y: box.minY, width: size.width - 114, height: box.height)
            return PhotoStage.whole(look.anchors, isCutout: true, in: free, alignment: .leading)
        }
        return PhotoStage.cover(box, box: head, aspect: look.anchors.aspect)
    }

    private func figure(_ pet: Pet, _ look: PetLook, size: CGSize) -> some View {
        let stage = self.stage(look, size: size)
        let chosen = pet.photoPoint(area: session.area, side: session.side, spot: session.photoSpot)
        let headIsSmall = !isZoomed && stage.frame.width * (look.anchors.head?.rect.width ?? 1) < 200
        return ZStack(alignment: .topLeading) {
            PetPhoto(look: look, stage: stage, fadesBelow: isZoomed && look.isCutout) { tap($0, look: look, zoomsFirst: headIsSmall) }
            AnchorDots(anchors: look.anchors, stage: stage, except: chosen)
            AnchorNames(items: named(look, stage: stage, chosen: chosen, size: size), species: species, width: size.width) { area, side in
                Haptics.tick()
                choose(area, side: side)
            }
            .id(isZoomed)
            if let chosen, !isHidden(chosen, stage) {
                SpotRing(color: Palette.action, diameter: 38, width: 4.5).position(stage.place(chosen)).allowsHitTesting(false)
            }
        }
        // VoiceOver kann nicht auf das Bild zeigen und bekommt dieselben Bereiche als Knöpfe.
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(pet.displayName)
        .accessibilityChildren {
            VStack {
                ForEach(BodyArea.choices) { area in
                    Button(Spots.areaName(area, species)) { choose(area) }
                        .accessibilityAddTraits(session.area == area ? .isSelected : [])
                }
            }
        }
        .overlay(alignment: .bottom) {
            if isZoomed {
                Button(T("setup.what.zoomOut")) { zoom(false) }
                    .buttonStyle(QuietButtonStyle())
                    .padding(.horizontal, 16)
                    .background(Palette.page, in: Capsule())
                    .padding(.bottom, 20)
            }
        }
    }

    /// Je Punkt ein Name; beim gewählten zeigt er auf den Ring.
    private func named(_ look: PetLook, stage: PhotoStage, chosen: PhotoPoint?, size: CGSize) -> [AnchorNames.Item] {
        // Ohne Angabe der Seite sitzt der Ring auf einem der beiden Punkte; nur dessen Name ist blau.
        let fixed = look.anchors.point(session.area, side: session.side)
        let points = look.anchors.named.compactMap { item -> AnchorNames.Mark? in
            let isOn = item.area == session.area && (session.side == nil ? item.point == fixed : item.side == session.side)
            let point = isOn ? chosen ?? item.point : item.point
            guard !isHidden(point, stage) else { return nil }
            return (area: item.area, side: item.side, at: stage.place(point), isOn: isOn)
        }
        return AnchorNames.place(points, in: size, eyesAt: AnchorNames.eyeHeight(look, stage: stage))
    }

    private func isHidden(_ point: PhotoPoint, _ stage: PhotoStage) -> Bool {
        guard isZoomed, let clip = stage.clip else { return false }
        return !clip.contains(stage.place(point))
    }

    private var hasPoint: Bool { !Spots.isFree(session.area) || session.photoSpot != nil }

    /// Name der gewählten Stelle, rechts der Weg zu den Wörtern, darunter höchstens eine Nachfrage.
    private func chosenSpot(_ pet: Pet) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(hasPoint ? chosenName : T("setup.what.point")).font(AppFont.section).foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Button(T("setup.what.words")) { showWords = true }
                    .buttonStyle(QuietButtonStyle())
                    .fixedSize()
            }
            if !hasPoint {
                if session.area != .skin { hint(Spots.areaName(session.area, species)) }
            } else if Spots.isFree(session.area) {
                kinds
            } else if Spots.hasSide(session.area) {
                sideChips
            } else {
                hint(session.area == .figure ? T("area.figure.hint") : T("setup.what.tap"))
            }
        }
    }

    private var chosenName: String {
        Spots.name(area: session.area, side: session.side, point: session.spot, photo: session.photoSpot, species: species)
    }

    private func hint(_ text: String) -> some View {
        Text(text).font(AppFont.small).foregroundStyle(Palette.muted)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Freie Stelle: Haut, Fell oder etwas anderes. Der Punkt bleibt, wo er ist.
    private var kinds: some View {
        FlowLayout(spacing: 8) {
            ForEach([BodyArea.skin, .coat, .other]) { area in
                WordChip(title: Spots.areaName(area, species), selected: session.area == area) {
                    session.area = area
                    if !Spots.hasSide(area) { session.side = nil }
                }
            }
        }
    }

    private func areaWords(_ pick: @escaping (BodyArea) -> Void) -> some View {
        FlowLayout(spacing: 8) {
            ForEach(BodyArea.choices) { area in
                WordChip(title: Spots.areaName(area, species), selected: session.area == area) { pick(area) }
            }
        }
    }

    private var wordsSheet: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack(spacing: 12) {
                    Text(T("setup.what.title")).font(AppFont.title).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Spacer(minLength: 0)
                    RoundButton(symbol: "xmark", label: T("common.close")) { showWords = false }
                }
                areaWords { area in
                    choose(area)
                    // Freie Stellen zeigt man danach am Tier; nur bei einer Frage nach der Seite bleibt das Blatt offen.
                    if Spots.isFree(area) || !Spots.hasSide(area) { showWords = false }
                }
                if Spots.hasSide(session.area) { sides }
            }
            .padding(24)
        }
        .background(Palette.page.ignoresSafeArea())
        .presentationDetents([.medium, .large])
    }

    private var sides: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("side.title")).font(AppFont.small).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            sideChips
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var sideChips: some View {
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

    private func choose(_ area: BodyArea, side: BodySide? = nil) {
        guard session.area != area || (side != nil && session.side != side) else { return }
        session.area = area
        if let side { session.side = side }
        session.spot = nil
        session.photoSpot = nil
        if !Spots.hasSide(area) { session.side = nil }
        zoom(zooms(to: area))
    }

    /// Auge, Ohr und Maul zeigt der Kopf groß, alles andere das ganze Tier.
    private func zooms(to area: BodyArea) -> Bool {
        guard [.eye, .ear, .mouth].contains(area), let look = PetLook(selectedPet), look.isCutout, let head = look.anchors.head else { return false }
        return head.height < look.anchors.subject.height * 0.4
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
            areaWords { choose($0) }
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
        session.denied = []
        session.noteAnswered = false
        isZoomed = false
    }

    // MARK: Seite 2, vier Fragen und die übrigen Warnzeichen

    @ViewBuilder
    private var flagsStep: some View {
        header(T("setup.flags.title"), T("setup.flags.sub"))
        VStack(spacing: 0) {
            ForEach(Triage.questions(for: species)) { flag in
                signRow(flag.id, Text(flag.title))
            }
        }
        TextSection(title: T("setup.flags.more")) {
            VStack(spacing: 0) {
                ForEach(Triage.otherSigns(for: species)) { flag in
                    signRow(flag.id, flag.text(strong: !session.flags.contains(flag.id)))
                }
            }
        }
    }

    /// Antippen heißt „Ja“, noch einmal antippen nimmt es zurück.
    private func signRow(_ id: String, _ text: Text) -> some View {
        let isOn = session.flags.contains(id)
        return Button {
            Haptics.tick()
            if isOn { session.flags.remove(id) } else { session.flags.insert(id) }
        } label: {
            VStack(spacing: 0) {
                Hairline()
                HStack(alignment: .firstTextBaseline, spacing: 14) {
                    text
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

    // MARK: Seite 3, wie wirkt es sonst?

    @ViewBuilder
    private var generalStep: some View {
        WordQuestion(title: T("setup.general"), options: options(["normal", "quiet", "ill"], prefix: "general."), selection: $session.general)
        WordQuestion(title: T("setup.since"), options: options(["today", "days", "week"], prefix: "since."), selection: $session.since)
        noteField
            // Die Notiz wird erst nach einer Tipp-Pause gelesen, neben der Oberfläche; danach ist das Ergebnis gemerkt.
            .task(id: session) {
                let note = session.note, kind = species
                // Vor dem Warten lesen: Das Tier kann währenddessen gelöscht werden.
                let age = selectedPet?.ageGroup ?? .adult
                if !note.isEmpty {
                    try? await Task.sleep(for: .milliseconds(400))
                    guard !Task.isCancelled else { return }
                    _ = await Task.detached { NoteCheck.read(note, species: kind) }.value
                    guard !Task.isCancelled else { return }
                }
                callsToday = Triage.callsToday(session, species: kind, ageGroup: age)
            }
        if callsToday {
            Text(T("setup.general.call")).font(AppFont.strong).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Freie Worte. Mehr als 300 Zeichen kämen beim Dienst nicht an, deshalb endet das Feld dort und zählt mit.
    private var noteField: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("scan.describe")).font(AppFont.section).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            TextField(T("setup.note.placeholder"), text: Binding(get: { session.note }, set: {
                session.note = NoteCheck.limited($0)
                session.denied = []
                session.noteAnswered = false
            }), axis: .vertical)
                .font(AppFont.text(.title3))
                .focused($isTyping)
                .lineLimit(1...6)
                .padding(.vertical, 12)
                .overlay(alignment: .bottom) { Rectangle().fill(isTyping ? Palette.action : Palette.muted).frame(height: isTyping ? 2 : 1) }
                .accessibilityLabel(T("scan.describe"))
                .accessibilityIdentifier("setup.note")
            Text(session.note.utf16.count > 200 ? T("setup.note.count", session.note.utf16.count, NoteCheck.limit) : T("setup.note.hint"))
                .font(AppFont.text(.footnote)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func options(_ values: [String], prefix: String) -> [WordOption] {
        values.map { WordOption(id: $0, title: T(prefix + $0)) }
    }

    // MARK: Nachfrage zur Notiz

    /// Nur wenn in den eigenen Worten ein Gefahrenwort steht. Ein „Ja“ führt sofort zur Notfall-Seite.
    @ViewBuilder
    private var askStep: some View {
        header(T("setup.ask.title"), T("setup.ask.sub"))
        ForEach(questions, id: \.self) { id in
            WordQuestion(title: RedFlag(id: id, species: species).title,
                         options: [WordOption(id: "yes", title: T("setup.ask.yes")), WordOption(id: "no", title: T("setup.note.no"))],
                         selection: Binding(get: { answers[id] ?? "" }, set: { answer(id, applies: $0 == "yes") }))
        }
    }

    private var isOnlyFromNote: Bool { beforeEmergency == .general && !fromNote.isEmpty && session.flags.isSubset(of: fromNote) }
    private var isAllDenied: Bool { questions.allSatisfy { answers[$0] == "no" } }

    // MARK: Notfall

    @ViewBuilder
    private var emergencyStep: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("setup.emergency.title")).font(AppFont.text(.largeTitle, .bold)).foregroundStyle(Palette.alarm)
                // Kein Trennstrich mitten in „Tierarzt“.
                .typesettingLanguage(Locale.Language(identifier: "und"))
                .accessibilityAddTraits(.isHeader)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            Text(T("setup.emergency.sub")).font(AppFont.body).foregroundStyle(Palette.ink)
        }
        .fixedSize(horizontal: false, vertical: true)
        EmergencyActions()
        if session.flags.contains("poison") { PoisonHelpRow() }
        // Nur wenn der Alarm allein aus der Notiz kommt; selbst Angekreuztes nimmt man auf der Seite davor zurück.
        if isOnlyFromNote {
            VStack(alignment: .leading, spacing: 4) {
                Sentences(items: Triage.said(session, species: species).map(\.title))
                Button(T("setup.emergency.notSo"), action: denyNote).buttonStyle(QuietButtonStyle())
            }
        }
        // Alle Hinweise für den Weg bleiben offen; eingeklappt ist nur, was man eben selbst angekreuzt hat.
        TextSection(title: T("emergency.onTheWay")) {
            Sentences(items: (1...4).map { T("emergency.way.\($0)") })
        }
        if !isOnlyFromNote, !session.flags.isEmpty {
            FoldRow(title: T("setup.emergency.youSaid")) {
                Sentences(items: Triage.said(session, species: species).map(\.title))
            }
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
                    showEmergency()
                }
                .buttonStyle(AlarmButtonStyle())
            }
        case .general:
            Button(T("setup.toPhoto"), action: proceed).buttonStyle(.primary)
        case .ask:
            Button(T("setup.toPhoto")) {
                session.denied.formUnion(questions)
                session.noteAnswered = true
                onStart(session)
            }
            .buttonStyle(.primary)
            .disabled(!isAllDenied)
            Button(T("setup.ask.call")) { showEmergency() }.buttonStyle(QuietButtonStyle())
        case .emergency:
            // Ohne Angabe wäre das ein Check ohne Fragen; dann führt der Pfeil oben zurück.
            if !session.flags.isEmpty {
                Button(T("setup.emergency.photo")) { onStart(session) }.buttonStyle(QuietButtonStyle())
            }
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
        // Klappt es nicht, geht der Weg zum Rat trotzdem weiter; das Ergebnis sagt dann, dass nichts gesichert ist.
        guard context.keep(tells: false) else { return }
        selectedRaw = pet.id.uuidString
        session.petID = pet.id
        Achievements.evaluate(context: context, badges: badges)
    }
}
