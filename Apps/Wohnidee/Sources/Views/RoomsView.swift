import SwiftUI
import SwiftData
import PhotoCore

/// „Räume“: jeder Raum mit Bild, Name, Stil und Stand; zuletzt bearbeitete zuerst.
struct RoomsView: View {
    let rooms: [SavedRoom]
    @Binding var openRoom: SavedRoom?
    let onNew: () -> Void
    let onManual: () -> Void
    let onRestyle: (SavedRoom) -> Void
    let onDelete: (SavedRoom) -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                    GrundrissTitle(title: T("tab.rooms"))
                    if rooms.isEmpty {
                        LeererSucher().clipShape(RoundedRectangle(cornerRadius: Grundriss.radius, style: .continuous))
                        Text(T("rooms.empty.d")).font(Grundriss.body).fixedSize(horizontal: false, vertical: true)
                    } else {
                        ForEach(rooms.sorted { $0.lastWorkedAt > $1.lastWorkedAt }, id: \.id) { room in
                            Button { openRoom = room } label: { RoomCard(room: room) }
                                .buttonStyle(.plain)
                        }
                    }
                    Button(T("manual.open"), action: onManual)
                        .buttonStyle(.grundrissLink)
                        .accessibilityIdentifier("rooms.manual")
                }
                .padding(.horizontal, Grundriss.gutter)
                .padding(.top, 4)
                .rollEnde()
                .padding(.bottom, 12)
            }
            .festerFuss {
                Button(action: onNew) { Label(T("ideas.new"), systemImage: "camera") }
                    .buttonStyle(.grundriss)
                    .accessibilityIdentifier("rooms.new")
            }
            .toolbar(.hidden, for: .navigationBar)
            .statusBarShield()
            .navigationDestination(item: $openRoom) { room in
                RoomDetailView(room: room, onRestyle: { onRestyle(room) }, onDelete: { onDelete(room) })
            }
            .grundrissScreen()
        }
    }
}

/// Ein Raum in der Liste: das eigene Foto mit der Strecke daran, darunter Name, Stand und was bezahlt ist.
struct RoomCard: View {
    let room: SavedRoom

    private var stand: BudgetStand { room.budgetStand }

    private var state: String {
        if room.isFinished { return T("ideas.state.finished") }
        return room.stepCount == 0 ? "" : T("plan.progress", room.done.count, room.stepCount)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(spacing: 0) {
                RoomHero(room: room, marks: .none, height: 172, showsTag: room.isExample)
                Budgetstrecke(changes: room.proposal?.changes ?? [], budget: room.budget, done: room.done, selected: room.nextIndex, isSlim: true)
            }
            .clipShape(RoundedRectangle(cornerRadius: Grundriss.radius, style: .continuous))
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                AdaptiveRow {
                    Text(room.name).font(Grundriss.heading).foregroundStyle(Grundriss.ink)
                    Spacer(minLength: 0)
                    Text(state).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                }
                if room.stepCount > 0, stand.budget > 0 || stand.paid > 0 {
                    Text(stand.paidLine).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                }
            }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}

/// Ein Raum: das Foto mit den Schritten, zwei Werkzeuge, die Strecke, die Schritte zum Abhaken, Farben, Nachher-Foto.
struct RoomDetailView: View {
    @Bindable var room: SavedRoom
    let onRestyle: () -> Void
    let onDelete: () -> Void
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(BadgeStore.self) private var badges
    @Query private var rooms: [SavedRoom]
    @State private var confirmsDelete = false
    @State private var renames = false
    @State private var newName = ""
    @State private var paints = false
    @State private var plans = false
    @State private var editing: StepTarget?
    @State private var viewing: StepTarget?
    @State private var paying: StepTarget?
    @State private var question: KaufFrage?
    @State private var shared: SharedImage?
    @State private var showsDone = false
    @State private var newPhoto = false
    /// Gerade entferntes Nachher-Foto, damit es sich zurückholen lässt.
    @State private var removedAfter: (photo: Data, finishedAt: Date?)?
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private struct SharedImage: Identifiable {
        let id = UUID()
        let image: UIImage
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                VStack(alignment: .leading, spacing: 16) {
                    picture
                    tools.padding(.horizontal, Grundriss.gutter)
                    steps.padding(.horizontal, Grundriss.gutter)
                }
                if let proposal = room.proposal {
                    VorschlagRest(proposal: proposal).padding(.horizontal, Grundriss.gutter)
                }
                afterSection.padding(.horizontal, Grundriss.gutter)
                VStack(alignment: .leading, spacing: 0) {
                    Hairline()
                    if room.photo != nil, !room.isFinished {
                        Button { newPhoto = true } label: { AngabeZeile(title: T("photo.progress")) }
                            .accessibilityIdentifier("room.progress")
                        Hairline()
                    }
                    Button(action: onRestyle) { AngabeZeile(title: T("room.restyle")) }
                        .accessibilityIdentifier("room.restyle")
                    Hairline()
                }
                .buttonStyle(.plain)
                .padding(.horizontal, Grundriss.gutter)
                if let proposal = room.proposal {
                    VorschlagHinweise(proposal: proposal).padding(.horizontal, Grundriss.gutter)
                }
            }
            .padding(.bottom, PremiumMetrics.section)
        }
        .navigationTitle(room.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbar { ToolbarItem(placement: .topBarTrailing) { menu } }
        .confirmationDialog(T("room.delete.q", room.name), isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button(T("room.delete"), role: .destructive, action: onDelete)
            Button(T("common.cancel"), role: .cancel) {}
        }
        .alert(T("room.rename"), isPresented: $renames) {
            TextField(T("manual.name"), text: $newName)
            Button(T("common.save")) {
                let clean = newName.trimmingCharacters(in: .whitespacesAndNewlines)
                if !clean.isEmpty {
                    room.name = clean
                    saveChanges()
                }
            }
            Button(T("common.cancel"), role: .cancel) {}
        }
        .fullScreenCover(isPresented: $paints) { paintView }
        .fullScreenCover(isPresented: $plans) {
            LayoutPlanView(plan: room.layout) { plan in
                room.layout = plan
                room.editedAt = .now
                saveChanges()
            }
        }
        .sheet(item: $editing) { target in StepEditor(target: target, onDone: saveChanges) }
        .sheet(item: $viewing) { target in SchrittBlatt(target: target, onChange: saveChanges) }
        .sheet(item: $paying) { target in
            BezahltBlatt(target: target) { if let index = target.index { toggle(index) } }
        }
        .kaufRueckfrage($question, onChange: saveChanges)
        .sheet(item: $shared) { ShareSheet(items: [$0.image]) }
        .sheet(isPresented: $newPhoto) {
            StandFotoSheet(room: room) { data, keepsSpots in
                room.updateProgress(photo: data, keepsSpots: keepsSpots)
                saveChanges()
            }
        }
        .task { await openForShot() }
        .grundrissScreen()
    }

    private var menu: some View {
        Menu {
            Button {
                newName = room.name
                renames = true
            } label: { Label(T("room.rename"), systemImage: "pencil") }
            ShareLink(item: shareText) { Label(T("room.share"), systemImage: "list.bullet") }
            if room.photo != nil, room.afterPhoto != nil || room.previewPhoto != nil {
                Button { shareImage() } label: { Label(room.afterPhoto == nil ? T("room.share.colour") : T("room.share.image"), systemImage: "photo.on.rectangle") }
            }
            Button(role: .destructive) { confirmsDelete = true } label: { Label(T("room.delete"), systemImage: "trash") }
        } label: { Image(systemName: "ellipsis").font(.system(size: 17, weight: .semibold)).frame(minWidth: 44, minHeight: 44) }
        .tint(Grundriss.ink)
        .accessibilityLabel(T("room.menu"))
    }

    // MARK: Bild, Farbe, Möbel

    @ViewBuilder private var picture: some View {
        if room.isFinished {
            VStack(alignment: .leading, spacing: 16) {
                GeschafftBild(room: room, height: 360)
                GeschafftText(room: room).padding(.horizontal, Grundriss.gutter)
                VorherNachherTeilen(room: room).padding(.horizontal, Grundriss.gutter)
            }
        } else {
            VStack(alignment: .leading, spacing: 10) {
                VStack(spacing: 0) {
                    RoomHero(room: room, selected: room.nextIndex) { viewing = StepTarget(room: room, index: $0) }
                    Budgetstrecke(changes: room.proposal?.changes ?? [], budget: room.budget, done: room.done, selected: room.nextIndex) {
                        viewing = StepTarget(room: room, index: $0)
                    }
                }
                if room.stepCount > 0 {
                    BudgetZeile(stand: room.budgetStand).padding(.horizontal, Grundriss.gutter)
                }
            }
        }
        if room.photo == nil {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("room.photo.add")).font(Grundriss.body).fixedSize(horizontal: false, vertical: true)
                PhotoButtons { data in
                    guard room.attach(photo: data, isAfter: false) else { return }
                    saveChanges()
                }
            }
            .padding(.horizontal, Grundriss.gutter)
        }
    }

    /// Zwei Werkzeuge, die ganz auf dem iPhone laufen, mit kleiner Zeichnung.
    private var tools: some View {
        AdaptiveRow(alignment: .center, spacing: 12) {
            if room.photo != nil {
                Button { paints = true } label: {
                    toolLabel(T("paint.title")) { FarbZeichen(colors: paletteColors) }
                }
                .accessibilityIdentifier("room.paint")
            }
            Button { plans = true } label: {
                toolLabel(T("layout.title")) { PlanZeichen() }
            }
            .accessibilityIdentifier("room.layout")
        }
        .buttonStyle(.plain)
    }

    private var paletteColors: [Color] {
        let own = (room.proposal?.palette ?? []).map(\.hex)
        let hexes = own.count >= 3 ? Array(own.prefix(3)) : ["#F2EEE6", "#A9B7A0", "#9FB1BD"]
        return hexes.map { Color(hexString: $0) }
    }

    private func toolLabel<Art: View>(_ title: String, @ViewBuilder art: () -> Art) -> some View {
        HStack(spacing: 10) {
            art().frame(width: 32, height: 32).accessibilityHidden(true)
            Text(title).font(Grundriss.strong).lineLimit(typeSize.isAccessibilitySize ? 2 : 1).minimumScaleFactor(0.75)
        }
        .foregroundStyle(Grundriss.ink)
        .padding(.horizontal, 10)
        .frame(maxWidth: .infinity, minHeight: 54)
        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Grundriss.card))
        .contentShape(Rectangle())
    }

    // MARK: Schritte

    @ViewBuilder private var steps: some View {
        let changes = room.proposal?.changes ?? []
        let done = room.done
        let open = changes.indices.filter { !done.contains($0) }
        let finished = changes.indices.filter { done.contains($0) }
        VStack(alignment: .leading, spacing: 0) {
            if changes.isEmpty {
                Text(T("step.none")).font(Grundriss.body).foregroundStyle(Grundriss.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !open.isEmpty {
                // „2 von 5 erledigt“
                Text(T("plan.progress", finished.count, changes.count)).font(Grundriss.heading)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
            }
            ForEach(open, id: \.self) { row($0, changes[$0], isDone: false, isFirst: $0 == open.first) }
            if !finished.isEmpty {
                ErledigtZeile(count: finished.count, isOpen: $showsDone)
                if showsDone { ForEach(finished, id: \.self) { row($0, changes[$0], isDone: true) } }
            }
            SchrittZurueck(room: room, onChange: saveChanges)
            Button { editing = StepTarget(room: room) } label: { Label(T("step.add"), systemImage: "plus") }
                .buttonStyle(GrundrissLinkButtonStyle(alignment: .leading))
                .accessibilityIdentifier("step.add")
        }
    }

    /// Der nächste Schritt steht mit Beschreibung da, die übrigen nur mit Preis; die Dauer steht im Schritt.
    private func row(_ index: Int, _ change: InteriorProposal.Change, isDone: Bool, isFirst: Bool = false) -> some View {
        VStack(spacing: 0) {
            StepRow(change: change, number: index + 1, isDone: isDone, isNow: isFirst, showsDetail: isFirst,
                    safety: Sicherheit.hints(for: change, isFacade: room.tool == .exterior),
                    onToggle: { check(index) }, onOpen: { viewing = StepTarget(room: room, index: index) })
            Hairline()
        }
    }

    @ViewBuilder private var paintView: some View {
        if let photo = (room.currentPhoto ?? room.photo).flatMap({ ImagePrep.downsampled(data: $0, maxSide: 2048) }) {
            PaintView(photo: photo, palette: room.proposal?.palette ?? [], layout: room.layout, draft: room.paint,
                      changes: room.proposal?.changes ?? [], done: room.done) { draft, image, adds in
                room.applyPaint(draft, preview: image.flatMap { PhotoData.jpeg($0) }, adds: adds)
                saveChanges()
            }
        }
    }

    // MARK: Nachher

    private var afterSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Abschnitt(T("room.after"))
            if !room.isFinished {
                Text(room.afterPhoto == nil ? T("room.after.d") : T("room.after.wait"))
                    .font(Grundriss.body)
                    .fixedSize(horizontal: false, vertical: true)
            }
            PhotoButtons(ghost: room.photoImage) { data in
                guard room.attach(photo: data, isAfter: true) else { return }
                removedAfter = nil
                if room.isFinished {
                    room.finishedAt = .now
                    core.notePositiveMoment()
                }
                saveChanges()
            }
            if room.afterPhoto != nil {
                Button(T("room.after.remove")) {
                    if let photo = room.afterPhoto { removedAfter = (photo, room.finishedAt) }
                    room.afterPhoto = nil
                    room.finishedAt = nil
                    saveChanges()
                }
                .font(Grundriss.strong)
                .foregroundStyle(Grundriss.warn)
                .frame(minHeight: PremiumMetrics.tapTarget)
            } else if let removed = removedAfter {
                Button {
                    room.afterPhoto = removed.photo
                    room.finishedAt = removed.finishedAt
                    removedAfter = nil
                    saveChanges()
                } label: { Label(T("paint.undo"), systemImage: "arrow.uturn.backward") }
                    .buttonStyle(GrundrissLinkButtonStyle(alignment: .leading))
                    .accessibilityIdentifier("room.after.undo")
            }
        }
    }

    // MARK: Teilen und Ändern

    private var shareText: String {
        guard let p = room.proposal else { return room.name }
        var lines = [[room.name, p.styleTitle].filter { !$0.isEmpty }.joined(separator: ": ")]
        if room.isExample { lines.append(T("result.demo")) }
        if !p.idea.isEmpty { lines.append(p.idea) }
        lines.append("")
        lines += p.changes.map { "• \($0.title) (\($0.priceText))" }
        if p.totalMax > 0 { lines.append(T("result.total", p.totalText)) }
        if !p.palette.isEmpty { lines += ["", p.paletteText] }
        return lines.joined(separator: "\n")
    }

    private func shareImage() {
        guard let before = room.photoImage, let after = room.afterImage ?? room.previewImage else { return }
        shared = SharedImage(image: BeforeAfterImage.make(
            before: before, after: after, afterLabel: room.afterPhoto == nil ? T("paint.tag") : T("room.after.label")))
    }

    /// Kostet der Schritt etwas und fehlt der Preis, fragt die App erst danach.
    private func check(_ index: Int) {
        if !room.done.contains(index), room.asksForPrice(index) {
            paying = StepTarget(room: room, index: index)
        } else if room.asksBeforeReopening(index) {
            question = KaufFrage(room: room, index: index, isReopening: true)
        } else {
            toggle(index)
        }
    }

    private func toggle(_ index: Int) {
        // Erledigter Schritt = gelungener Moment; die Bewertungsbitte kommt so erst nach echtem Fortschritt.
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) {
            if room.toggleStep(index) {
                Haptics.success()
                core.notePositiveMoment()
            }
        }
        saveChanges()
    }

    private func saveChanges() {
        Speicher.sichern(context)
        Achievements.evaluate(rooms: rooms, badges: badges)
    }

    /// Ohne Bewegung: Ein halb hochgeschobenes Blatt soll auf kein Foto.
    private static func atOnce(_ change: () -> Void) {
        var quiet = Transaction()
        quiet.disablesAnimations = true
        withTransaction(quiet, change)
    }

    /// Nur für Bildschirmfotos (`-shotOpen farbe|stellprobe|schritt|erledigt`): öffnet das Blatt gleich mit.
    private func openForShot() async {
        guard let shot = UserDefaults.standard.string(forKey: "shotOpen") else { return }
        // Erst den Seitenwechsel zu Ende laufen lassen, sonst verschluckt iOS das Blatt.
        try? await Task.sleep(for: .milliseconds(800))
        switch shot {
        case "farbe", "farbliste", "bedarf": Self.atOnce { paints = true }
        case "erledigt": showsDone = true
        case "stellprobe": Self.atOnce { plans = true }
        case "schritt": Self.atOnce { editing = StepTarget(room: room, index: 0) }
        default: break
        }
        Bildlauf.isReady()
    }
}

/// „Erledigt: 2“ zum Auf- und Zuklappen, in Raum und Fahrplan gleich.
struct ErledigtZeile: View {
    let count: Int
    var title: String?
    @Binding var isOpen: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button {
            withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) { isOpen.toggle() }
        } label: {
            AngabeZeile(title: title ?? T("plan.done.count", count), color: Grundriss.mute, arrow: isOpen ? "chevron.up" : "chevron.down")
        }
        .buttonStyle(.plain)
        .accessibilityHint(isOpen ? T("plan.done.hide") : T("plan.done.show"))
        .accessibilityIdentifier("plan.done.toggle")
    }
}

/// Drei Farbstreifen des Raums.
private struct FarbZeichen: View {
    let colors: [Color]

    var body: some View {
        HStack(spacing: 0) { ForEach(colors.indices, id: \.self) { colors[$0] } }
            .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 7, style: .continuous).strokeBorder(Grundriss.line, lineWidth: Grundriss.hairline))
    }
}

/// Kleiner Raum von oben: Sofa, Tisch, Schrank.
private struct PlanZeichen: View {
    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 6, style: .continuous).fill(Grundriss.bg)
            RoundedRectangle(cornerRadius: 6, style: .continuous).strokeBorder(Grundriss.ink, lineWidth: 1.6)
            RoundedRectangle(cornerRadius: 2).fill(Grundriss.ink).frame(width: 14, height: 7).offset(x: 9, y: 5)
            RoundedRectangle(cornerRadius: 1.5).fill(Grundriss.outline).frame(width: 6, height: 5).offset(x: 13, y: 15)
            RoundedRectangle(cornerRadius: 1.5).fill(Grundriss.outline).frame(width: 5, height: 9).offset(x: 23, y: 18)
        }
    }
}
