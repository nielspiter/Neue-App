import SwiftUI
import SwiftData
import PhotoCore

/// Ergebnis: das eigene Foto groß, jeder Schritt an seiner Stelle, darunter der Vorschlag mit ehrlicher Summe als Spanne.
/// Was von der KI kommt, ist so beschriftet; im Foto selbst ändert die KI nichts.
struct ProposalView: View {
    let photo: UIImage
    let proposal: InteriorProposal
    let isDemo: Bool
    /// Der Vorschlag gehört zum Beispielzimmer: Nur dann gibt es ein Bild vom fertigen Zimmer. Für das Foto des Nutzers erzeugt die App
    /// keines, und ein fremdes Zimmer im selben Stil widerspräche den Schritten.
    var showsExampleGoal = false
    /// Das Foto selbst ist das Beispielzimmer: Dann zeigt das große Bild jeden angetippten Schritt, immer als Beispiel beschriftet.
    var photoIsExample = false
    let request: ScanRequest
    let onRetake: () -> Void
    /// Vorschlag verwerfen.
    let onClose: () -> Void
    /// Dieselben Fotos mit einer Korrektur neu auswerten; `nil`, wenn das nicht mehr geht.
    var onCorrect: (([String: String]) -> Void)?
    let onSave: (SavedRoom) -> Void
    /// Nur im Beispiel vor dem ersten Foto: Der Hauptknopf führt zur Kamera statt zum Sichern, und das Zimmer ändert sich mit jedem Schritt.
    var onFirstPhoto: (() -> Void)?
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var paint: PaintDraft?
    @State private var preview: UIImage?
    @State private var paints = false
    @State private var triedColour = false
    @State private var corrects = false
    @State private var confirmsLeave = false
    @State private var saved = false
    @State private var selected: Int?
    /// Was die Breite der Felder bedeutet, steht nur beim ersten Vorschlag da.
    @State private var explainsStrip = !UserDefaults.standard.bool(forKey: ProposalView.stripKey)
    private static let stripKey = "wohnidee.strip"

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var isExample: Bool { onFirstPhoto != nil }
    private var showsRoomAfterStep: Bool { isExample || photoIsExample }

    /// Im Beispielzimmer sind bis zum angetippten Schritt alle früheren zu sehen: Strecke, Foto und Liste haken sie ab. Im Beispiel vor dem
    /// ersten Foto auch den angetippten, wie auf Start.
    private var shownDone: Set<Int> {
        guard showsRoomAfterStep, let selected else { return [] }
        return isExample ? Set(0...selected) : Set(0..<selected)
    }

    var body: some View {
        if proposal.isUsable {
            FotoSeite(height: .fixed(isLarge ? 300 : 336)) { height in
                picture(height)
                    .overlay(alignment: .top) { controls }
            } content: {
                VStack(alignment: .leading, spacing: 0) {
                    Budgetstrecke(changes: proposal.changes, budget: request.budget, done: shownDone, selected: selected, onSelect: select)
                    VStack(alignment: .leading, spacing: 28) {
                        VStack(alignment: .leading, spacing: 14) {
                            legend
                            intro
                            steps
                        }
                        VorschlagRest(proposal: proposal)
                        if !isExample { ownRoom }
                        VStack(alignment: .leading, spacing: 8) {
                            if !isExample {
                                Text(T("result.tap")).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            VorschlagHinweise(proposal: proposal)
                        }
                    }
                    .padding(.horizontal, Grundriss.gutter)
                    .padding(.top, 12)
                    .padding(.bottom, PremiumMetrics.section)
                }
            }
            .festerFuss {
                if let onFirstPhoto {
                    Button(action: onFirstPhoto) { Label(T("ideas.first.photo"), systemImage: "camera") }
                        .buttonStyle(.grundriss)
                        .accessibilityIdentifier("example.photo")
                } else {
                    Button(T("result.save")) { save() }
                        .buttonStyle(.grundriss)
                        .disabled(saved)
                        .accessibilityIdentifier("result.save")
                }
            }
            .grundrissScreen()
            .onDisappear { UserDefaults.standard.set(true, forKey: Self.stripKey) }
            .task {
                // Der erste Schritt ist gleich gewählt: im Foto schwarz, die übrigen weiß.
                if !isExample, !isLarge, selected == nil, !triedColour { selected = 0 }
                await showColour()
                // Nur für Bildschirmfotos (`-shotStep 3`): dieser Schritt ist angetippt.
                let shot = UserDefaults.standard.integer(forKey: "shotStep")
                if proposal.changes.indices.contains(shot - 1) { selected = shot - 1 }
            }
            .fullScreenCover(isPresented: $paints) {
                PaintView(photo: photo, palette: proposal.palette, layout: nil, draft: paint) { draft, image in
                    paint = draft
                    preview = image
                }
            }
            .sheet(isPresented: $corrects) {
                CorrectionSheet(fields: [
                    CorrectionField(label: T("pick.kind"), value: RoomKind.title(proposal.room.kind)),
                    CorrectionField(label: T("result.keeps"), value: proposal.keeps.joined(separator: ", "))
                ]) { changes in
                    if !changes.isEmpty { onCorrect?(changes) }
                }
            }
            .confirmationDialog(T("result.leave.q"), isPresented: $confirmsLeave, titleVisibility: .visible) {
                Button(T("result.retake"), action: onRetake)
                Button(T("layout.discard"), role: .destructive, action: onClose)
                Button(T("common.cancel"), role: .cancel) {}
            }
        } else {
            unusable
        }
    }

    /// Mit Farbprobe: links das Zimmer heute, rechts dieselbe Wand in der vorgeschlagenen Farbe. Jeder
    /// Schritt steht mit seiner Nummer an seiner Stelle, der gewählte schwarz. Bei jedem Schritt außer dem Streichen füllt die
    /// Farbprobe das Foto ganz.
    @ViewBuilder private func picture(_ height: CGFloat) -> some View {
        if photoIsExample, isPaintSelected, let painted = Beispielraum.image(after: (selected ?? 0) + 1) {
            curtain(painted, label: T("example.after", (selected ?? 0) + 1), height: height)
        } else if showsRoomAfterStep {
            examplePicture(height)
        } else if showsSelected, preview == nil || !isPaintSelected {
            RaumFoto(image: preview ?? photo, changes: proposal.changes, selected: selected,
                     tag: preview == nil ? nil : T("paint.wall.only"), height: height, isUnderClock: true, onSelect: select)
        } else if let preview {
            curtain(preview, label: T("paint.wall.only"), height: height)
        } else {
            RaumFoto(image: photo, changes: proposal.changes, height: height, isUnderClock: true, onSelect: select)
        }
    }

    /// Links das Zimmer heute, rechts mit neuer Wandfarbe, darüber die Nummern.
    private func curtain(_ after: UIImage, label: String, height: CGFloat) -> some View {
        Vorhang(before: photo, after: after, height: height, share: Self.curtain, isUnderClock: true, handleAt: Self.handle,
                afterLabel: label, showsBeforeLabel: false) { frame in
            FotoMarken(changes: proposal.changes, done: shownDone, selected: showsSelected ? selected : nil, image: photo.size, frame: frame,
                       blocked: RaumFoto.controls(frame.width) + [grip(frame), sign(frame)] + things(frame), onSelect: select)
        }
    }

    /// Was im Beispielzimmer frei bleiben soll; im Foto des Nutzers ist es unbekannt.
    private func things(_ frame: CGSize) -> [CGRect] {
        guard photoIsExample || isExample else { return [] }
        let area = SpotMap.fill(photo.size, frame, SpotMap.center)
        return Beispielraum.keepsFree(after: 1).map { part in
            CGRect(x: area.minX + area.width * part.minX, y: area.minY + area.height * part.minY,
                   width: area.width * part.width, height: area.height * part.height)
        }
    }

    /// Das Beispielzimmer: vorher und fertig, oder so weit, wie es nach dem angetippten Schritt ist.
    @ViewBuilder private func examplePicture(_ height: CGFloat) -> some View {
        if let selected, let image = Beispielraum.image(after: selected + 1) {
            RaumFoto(image: image, changes: proposal.changes, done: shownDone, selected: selected,
                     tag: T("example.after", selected + 1), height: height, isUnderClock: true,
                     keepsFree: Beispielraum.keepsFree(after: selected + 1), onSelect: select)
        } else {
            Vorhang(before: photo, after: Beispielraum.image(after: Beispielraum.last) ?? photo, height: height, share: 0.3, isUnderClock: true,
                    handleAt: 0.61, afterLabel: T("example.finished")) { _ in EmptyView() }
        }
    }

    /// Der angetippte Schritt liegt im Foto; ohne Stelle bleiben alle Nummern stehen.
    private var showsSelected: Bool {
        guard let selected, proposal.changes.indices.contains(selected) else { return false }
        return proposal.changes[selected].spot?.isVisible ?? false
    }

    /// Beim Streichen zeigt der Vorhang genau diesen Schritt: links die Wand heute, rechts in der neuen Farbe.
    private var isPaintSelected: Bool {
        guard let selected, proposal.changes.indices.contains(selected) else { return false }
        return proposal.changes[selected].kind == "paint"
    }

    private static let curtain = 0.31
    private static let handle: CGFloat = 0.71

    /// Platz des Griffs am Vorhang, damit keine Nummer darunter liegt.
    private func grip(_ frame: CGSize) -> CGRect {
        CGRect(x: frame.width * CGFloat(Self.curtain) - 26, y: frame.height * Self.handle - 26, width: 52, height: 52)
    }

    /// Platz des Schilds unten rechts, das die Farbprobe benennt.
    private func sign(_ frame: CGSize) -> CGRect {
        let left = frame.width * CGFloat(Self.curtain)
        return CGRect(x: left, y: frame.height - 48, width: frame.width - left, height: 48)
    }

    private var controls: some View {
        HStack {
            RundKnopf(symbol: "xmark", label: coreText("common.close"), isOnPhoto: true) { if isExample { onClose() } else { confirmsLeave = true } }
                .accessibilityIdentifier("result.close")
            Spacer(minLength: 0)
            if onCorrect != nil {
                RundKnopf(symbol: "pencil", label: T("result.correct"), isOnPhoto: true) { corrects = true }
            }
        }
        .padding(.horizontal, Grundriss.gutter)
        .modifier(UnterUhr())
    }

    /// Die vorgeschlagene Wandfarbe gleich im eigenen Foto zeigen. Rechnet auf dem iPhone; geht es nicht sicher, bleibt das Foto, wie es ist.
    private func showColour() async {
        guard !isExample, !triedColour, paint == nil else { return }
        triedColour = true
        let proposal = proposal
        let photo = photo
        let found = await Task.detached(priority: .userInitiated) { WallPaint.automatic(for: proposal, photo: photo) }.value
        guard let found, paint == nil, !saved, !paints else { return }
        paint = found.draft
        preview = found.image
    }

    private func select(_ index: Int) { selected = selected == index ? nil : index }

    /// Nur beim eigenen Foto: andere Wandfarben probieren oder neu fotografieren.
    private var ownRoom: some View {
        VStack(spacing: 8) {
            Button(preview == nil ? T("paint.open") : T("paint.change")) { paints = true }
                .buttonStyle(.grundrissQuiet)
                .accessibilityIdentifier("result.paint")
            Button(T("result.retake"), action: onRetake).buttonStyle(.grundrissLink)
        }
    }

    /// Was alles zusammen kostet und wie viel Budget da ist: „370–710 € von 800 €“.
    @ViewBuilder private var legend: some View {
        if proposal.totalMax > 0 {
            VStack(alignment: .leading, spacing: 2) {
                Text(request.budget > 0 ? T("strip.sum", proposal.totalText, request.budget.euro) : T("strip.sum.free", proposal.totalText))
                    .font(Grundriss.noteStrong).foregroundStyle(Grundriss.ink)
                if explainsStrip { Text(T("strip.explain")).font(Grundriss.small).foregroundStyle(Grundriss.mute) }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Wohin die Schritte führen, und von wem der Vorschlag kommt; beim Beispielzimmer rechts das Ziel, als Beispiel beschriftet.
    private var intro: some View {
        HStack(alignment: .center, spacing: 12) {
            introText
            if !isLarge, !isExample, showsExampleGoal {
                VStack(spacing: 3) {
                    Color.clear.frame(width: 112, height: 84)
                        .overlay { Image(Beispielraum.names[Beispielraum.last]).resizable().scaledToFill() }
                        .clipShape(RoundedRectangle(cornerRadius: Grundriss.radius, style: .continuous))
                    Text(T("example.finished")).font(Grundriss.small).foregroundStyle(Grundriss.mute)
                        .lineLimit(1).minimumScaleFactor(0.7)
                        .frame(width: 112)
                }
                .accessibilityHidden(true)
            }
        }
    }

    private var introText: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(proposalTitle(steps: proposal.changes.count, style: request.style))
                .font(isLarge ? Grundriss.heading : Grundriss.name).tracking(-0.4).accessibilityAddTraits(.isHeader)
            Text(isDemo ? T("result.demo") : T("result.ai"))
                .font(Grundriss.note).foregroundStyle(Grundriss.mute)
        }
        .minimumScaleFactor(0.8)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Alle Schritte als Zeilen; Antippen zeigt Beschreibung und Dauer.
    private var steps: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(proposal.changes.indices, id: \.self) { index in
                Button { select(index) } label: {
                    VorschlagZeile(change: proposal.changes[index], number: index + 1, isOpen: selected == index,
                                   isDone: shownDone.contains(index), piece: piece(index))
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected == index ? .isSelected : [])
                if index < proposal.changes.count - 1 { Hairline().padding(.leading, isLarge ? 0 : 38) }
            }
        }
    }

    /// Ausschnitt aus dem Beispielzimmer zum aufgeklappten Schritt; im Beispielzimmer selbst zeigt ihn schon das große Bild.
    private func piece(_ index: Int) -> Musterstueck? {
        guard !showsRoomAfterStep, !isLarge, selected == index else { return nil }
        return Musterstueck.passend(zu: proposal.changes[index], room: proposal.room.kind)
    }

    /// Kein Raum erkannt: Grund in einem Satz, ein Knopf für ein neues Foto.
    private var unusable: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PremiumMetrics.row) {
                GrundrissTitle(title: T("result.unusable"), font: Grundriss.page)
                Text(proposal.room.summary.isEmpty ? T("result.unusable.d") : proposal.room.summary)
                    .font(Grundriss.body)
                    .fixedSize(horizontal: false, vertical: true)
                Button(T("result.retake"), action: onRetake)
                    .buttonStyle(.grundriss)
                    .padding(.top, PremiumMetrics.tight)
            }
            .padding(Grundriss.gutter)
            .padding(.top, PremiumMetrics.section)
            .frame(maxWidth: .infinity, alignment: .topLeading)
        }
        .statusBarShield()
        .grundrissScreen()
    }

    private func save() {
        guard !saved else { return }
        saved = true
        let room = SavedRoom(name: RoomKind.title(proposal.room.kind), tool: request.tool, style: request.style, budget: request.budget,
                             photo: PhotoData.jpeg(photo), proposal: proposal)
        room.isExample = isDemo
        if let paint { room.applyPaint(paint, preview: preview.flatMap { PhotoData.jpeg($0) }) }
        room.layoutData = request.layoutData
        context.insert(room)
        try? context.save()
        onSave(room)
    }
}

/// Zeile im Vorschlag: Nummer, Name, Preis; aufgeklappt mit Beschreibung und Dauer.
private struct VorschlagZeile: View {
    let change: InteriorProposal.Change
    let number: Int
    let isOpen: Bool
    /// Im Beispielbild schon zu sehen.
    var isDone = false
    /// Beispiel für das gesuchte Stück, neben der Beschreibung.
    var piece: Musterstueck?
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if typeSize.isAccessibilitySize {
                NummerKreis(number: number, isDone: isDone, isNow: isOpen)
                title
                price
            } else {
                HStack(alignment: .center, spacing: 12) {
                    NummerKreis(number: number, isDone: isDone, isNow: isOpen)
                    title.frame(maxWidth: .infinity, alignment: .leading)
                    price
                }
            }
            if isOpen {
                HStack(alignment: .top, spacing: 12) {
                    VStack(alignment: .leading, spacing: 2) {
                        if !change.detail.isEmpty { Text(change.detail) }
                        Text(change.facts)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    if let piece { MusterKarte(piece: piece) }
                }
                .font(Grundriss.note)
                .foregroundStyle(Grundriss.mute)
                .padding(.leading, typeSize.isAccessibilitySize ? 0 : 38)
            }
        }
        .multilineTextAlignment(.leading)
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity, minHeight: 56, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var title: some View {
        Text(change.title).font(Self.titleFont(isOpen)).minimumScaleFactor(0.8).fixedSize(horizontal: false, vertical: true)
    }

    private static func titleFont(_ isOpen: Bool) -> Font {
        .custom(isOpen ? Grundriss.strongFont : Grundriss.regularFont, size: 16, relativeTo: .body)
    }

    private var price: some View {
        Text(change.priceText).font(Grundriss.note).foregroundStyle(Grundriss.mute).lineLimit(1).fixedSize()
    }
}

/// Idee, Farben und was bleibt: im Vorschlag und im gesicherten Raum gleich.
struct VorschlagRest: View {
    let proposal: InteriorProposal

    var body: some View {
        if !proposal.idea.isEmpty { block(proposal.styleTitle.isEmpty ? T("result.idea") : proposal.styleTitle, proposal.idea) }
        if !proposal.palette.isEmpty { FarbStreifen(palette: proposal.palette, shareText: proposal.paletteText) }
        if !proposal.keeps.isEmpty { block(T("result.keeps"), proposal.keeps.joined(separator: ", ")) }
    }

    private func block(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Abschnitt(title)
            Text(text).font(Grundriss.body).fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Was zu vermeiden ist, Hinweis für Mieter und dass Preise geschätzt sind.
struct VorschlagHinweise: View {
    let proposal: InteriorProposal

    var body: some View {
        if !proposal.renterNote.isEmpty || !proposal.avoid.isEmpty || proposal.totalMax > 0 {
            VStack(alignment: .leading, spacing: 8) {
                if !proposal.avoid.isEmpty { Text(proposal.avoid) }
                if !proposal.renterNote.isEmpty { Text(proposal.renterNote) }
                if proposal.totalMax > 0 { Text(T("result.disclaimer")) }
            }
            .font(Grundriss.note)
            .foregroundStyle(Grundriss.mute)
            .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Ein Schritt: Kreis zum Abhaken, Text, rechts die Nummer aus dem Foto; tippen auf den Text öffnet Maße, Suche und Bearbeiten.
struct StepRow: View {
    let change: InteriorProposal.Change
    let number: Int
    var isDone = false
    /// Der nächste Schritt: Nummer schwarz.
    var isNow = false
    var showsDetail = false
    /// Foto des Raums: Ein kleiner Ausschnitt zeigt, wo der Schritt passiert, die Nummer liegt darauf.
    var photo: UIImage?
    let onToggle: () -> Void
    let onOpen: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                // Kreis und Nummer oben, der Text darunter in voller Breite: So bleibt jedes Wort ganz.
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 12) {
                        circle
                        if let place { place } else { badge }
                    }
                    text
                }
            } else {
                HStack(alignment: .center, spacing: 0) {
                    circle
                    if let place {
                        place.padding(.trailing, 12)
                        text
                    } else {
                        text
                        badge.padding(.leading, 12)
                    }
                }
            }
        }
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
    }

    /// Die Stelle des Schritts im eigenen Foto; ohne Foto oder Stelle bleibt es bei der Nummer.
    private var place: AnyView? {
        guard let photo, let spot = change.spot, spot.isVisible else { return nil }
        let side: CGFloat = typeSize.isAccessibilitySize ? 104 : 72
        return AnyView(
            Button(action: onOpen) {
                FotoAusschnitt(image: photo, x: CGFloat(spot.x) / 100, y: CGFloat(spot.y) / 100, share: 0.4, side: side, radius: 12)
                    .opacity(isDone ? 0.6 : 1)
                    .overlay(alignment: .topLeading) { SchrittMarke(number: number, isNow: isNow, size: 24).padding(4) }
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHidden(true)
        )
    }

    private var badge: some View {
        Button(action: onOpen) {
            NummerKreis(number: number, isNow: isNow)
                .frame(minWidth: 30, minHeight: PremiumMetrics.tapTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHidden(true)
    }

    private var circle: some View {
        HakenKreis(isDone: isDone, label: (isDone ? T("plan.undo") : T("plan.done")) + ": " + change.title, action: onToggle)
    }

    private var text: some View {
        Button(action: onOpen) {
            VStack(alignment: .leading, spacing: 1) {
                Text(change.title).font(Grundriss.strong).foregroundStyle(isDone ? Grundriss.mute : Grundriss.ink)
                if showsDetail, !change.detail.isEmpty {
                    Text(change.detail).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                }
                Text(facts).font(Grundriss.note).foregroundStyle(change.paid == nil ? Grundriss.mute : Grundriss.ink)
                if let note = change.note, !note.isEmpty {
                    Text(note).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                }
            }
            .minimumScaleFactor(0.8)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("step.view"))
    }

    private var facts: String {
        change.paid.map { T("step.paid.v", $0.euro) } ?? change.priceText
    }
}

/// Kreis zum Abhaken, in Schritten und Einkauf gleich.
struct HakenKreis: View {
    let isDone: Bool
    let label: String
    let action: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let side: CGFloat = typeSize.isAccessibilitySize ? 44 : 28
        Button(action: action) {
            ZStack {
                if isDone {
                    Circle().fill(Grundriss.done)
                    Image(systemName: "checkmark").font(.system(size: side * 0.5, weight: .bold)).foregroundStyle(Grundriss.onDone)
                } else {
                    Circle().strokeBorder(Grundriss.outline, lineWidth: 1.8)
                }
            }
            .frame(width: side, height: side)
            .frame(minWidth: PremiumMetrics.tapTarget, minHeight: PremiumMetrics.tapTarget, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityAddTraits(isDone ? .isSelected : [])
    }
}

/// Eine Sache auf der Einkaufsliste: ihre Stelle im Foto des Raums, was, in welcher Größe oder Menge, für welchen Raum, rechts der Preis.
struct EinkaufZeile: View {
    let entry: ShoppingEntry
    let isBought: Bool
    let onToggle: () -> Void
    let onEdit: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    private var price: String { isBought ? (entry.change.paid.map(\.euro) ?? entry.change.priceText) : entry.change.priceText }

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 12) {
                        circle
                        picture(104)
                    }
                    edit
                }
            } else {
                HStack(alignment: .top, spacing: 0) {
                    circle.padding(.top, 6)
                    picture(56).padding(.top, 6).padding(.trailing, 12)
                    edit.padding(.top, 10)
                }
            }
        }
        .padding(.vertical, 5)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Ausschnitt aus dem Foto; ohne Foto oder Stelle das Zeichen der Gruppe.
    private func picture(_ side: CGFloat) -> some View {
        Button(action: onEdit) {
            Group {
                if let photo = entry.room.stageImage, let spot = entry.change.spot, spot.isVisible {
                    FotoAusschnitt(image: photo, x: CGFloat(spot.x) / 100, y: CGFloat(spot.y) / 100, share: 0.4, side: side, radius: 12)
                } else {
                    Image(systemName: ShoppingGroup(kind: entry.change.kind).symbol)
                        .font(.system(size: side * 0.32, weight: .semibold))
                        .foregroundStyle(Grundriss.ink)
                        .frame(width: side, height: side)
                        .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Grundriss.card))
                }
            }
            .opacity(isBought ? 0.6 : 1)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHidden(true)
    }

    private var circle: some View {
        HakenKreis(isDone: isBought, label: (isBought ? T("shop.unmark") : T("shop.mark")) + ": " + entry.change.title, action: onToggle)
    }

    private var edit: some View {
        Button(action: onEdit) {
            VStack(alignment: .leading, spacing: 1) {
                AdaptiveRow(alignment: .firstTextBaseline, spacing: 12) {
                    Text(entry.change.title).font(Grundriss.strong).foregroundStyle(isBought ? Grundriss.mute : Grundriss.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(price).font(Grundriss.noteStrong).foregroundStyle(Grundriss.ink)
                        .lineLimit(1).fixedSize()
                }
                if !entry.size.isEmpty { Text(entry.size).font(Grundriss.note).foregroundStyle(Grundriss.mute) }
                Text(entry.room.name).font(Grundriss.small).foregroundStyle(Grundriss.mute).padding(.top, 1)
            }
            .minimumScaleFactor(0.8)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, 8)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(T("step.view"))
    }
}

/// Farben als durchgehender Streifen, 72 pt hoch: gleich breite Felder, Name darunter; tippen zeigt, wofür die Farbe gedacht ist.
struct FarbStreifen: View {
    let palette: [InteriorProposal.Swatch]
    let shareText: String
    @State private var selected: Int?
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Große Schrift braucht ganze Zeilen, sonst brechen Farbnamen mitten im Wort um.
    private var stacks: Bool { typeSize >= .xxLarge }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center) {
                Abschnitt(T("result.palette"))
                Spacer(minLength: 8)
                ShareLink(item: shareText) {
                    Image(systemName: "square.and.arrow.up")
                        .foregroundStyle(Grundriss.ink)
                        .frame(width: PremiumMetrics.tapTarget, height: PremiumMetrics.tapTarget)
                        .background(Circle().fill(Grundriss.card))
                }
                .accessibilityLabel(T("result.palette.share"))
            }
            if stacks { list } else { strip }
            if !stacks, let selected, palette.indices.contains(selected) {
                let swatch = palette[selected]
                Text([swatch.name, swatch.code, swatch.use].filter { !$0.isEmpty }.joined(separator: " · "))
                    .font(Grundriss.note)
                    .foregroundStyle(Grundriss.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .textSelection(.enabled)
            }
        }
    }

    private var strip: some View {
        VStack(spacing: 6) {
            HStack(spacing: 0) {
                ForEach(Array(palette.enumerated()), id: \.offset) { index, swatch in
                    swatch.color
                        .frame(height: 72)
                        .overlay(alignment: .bottom) {
                            if selected == index {
                                Capsule().fill(swatch.isDark ? Color.white : Color.black).frame(width: 20, height: 3).padding(.bottom, 8)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture { selected = selected == index ? nil : index }
                        .accessibilityElement()
                        .accessibilityLabel("\(swatch.name), \(swatch.use)")
                        .accessibilityAddTraits(.isButton)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).strokeBorder(Grundriss.line, lineWidth: Grundriss.hairline))
            HStack(alignment: .top, spacing: 4) {
                ForEach(Array(palette.enumerated()), id: \.offset) { _, swatch in
                    // Ein langes Wort wird kleiner statt getrennt.
                    VStack(spacing: 0) {
                        ForEach(Array(swatch.name.split(separator: " ").prefix(3).enumerated()), id: \.offset) { _, word in
                            Text(String(word)).lineLimit(1).minimumScaleFactor(0.6)
                        }
                    }
                    .font(Grundriss.small)
                    .foregroundStyle(Grundriss.ink)
                    .frame(maxWidth: .infinity)
                }
            }
            .accessibilityHidden(true)
        }
    }

    private var list: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(palette.enumerated()), id: \.offset) { _, swatch in
                VStack(alignment: .leading, spacing: 6) {
                    swatch.color.frame(height: 56).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    Text(swatch.name).font(Grundriss.strong)
                    Text(swatch.use).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 14)
                .accessibilityElement(children: .combine)
            }
        }
    }
}
