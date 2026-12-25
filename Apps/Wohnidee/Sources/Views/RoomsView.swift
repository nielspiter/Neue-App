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
                    AdaptiveRow {
                        GrundrissTitle(title: T("tab.rooms"))
                        Spacer(minLength: 0)
                        if !rooms.isEmpty { newMenu }
                    }
                    if rooms.isEmpty {
                        LeererSucher().clipShape(RoundedRectangle(cornerRadius: Grundriss.radius, style: .continuous))
                        Text(T("rooms.empty.d")).font(Grundriss.body).fixedSize(horizontal: false, vertical: true)
                        VStack(spacing: PremiumMetrics.row) {
                            Button(T("ideas.new"), action: onNew).buttonStyle(.grundriss)
                            Button(T("manual.open"), action: onManual).buttonStyle(.grundrissOutline)
                                .accessibilityIdentifier("rooms.manual")
                        }
                    } else {
                        ForEach(rooms.sorted { $0.lastWorkedAt > $1.lastWorkedAt }, id: \.id) { room in
                            Button { openRoom = room } label: { RoomCard(room: room) }
                                .buttonStyle(.plain)
                        }
                    }
                }
                .padding(.horizontal, Grundriss.gutter)
                .padding(.top, PremiumMetrics.tight)
                .padding(.bottom, PremiumMetrics.section)
            }
            .softBottom()
            .toolbar(.hidden, for: .navigationBar)
            .statusBarShield()
            .navigationDestination(item: $openRoom) { room in
                RoomDetailView(room: room, onRestyle: { onRestyle(room) }, onDelete: { onDelete(room) })
            }
            .grundrissScreen()
        }
    }

    private var newMenu: some View {
        Menu {
            Button(T("ideas.new"), action: onNew)
            Button(T("manual.open"), action: onManual).accessibilityIdentifier("rooms.manual")
        } label: {
            Label(T("rooms.new"), systemImage: "plus")
                .font(Grundriss.strong)
                .foregroundStyle(Grundriss.accent)
                .frame(minHeight: PremiumMetrics.tapTarget)
                .contentShape(Rectangle())
        }
        .accessibilityIdentifier("rooms.new")
    }
}

/// Ein Raum in der Liste: das eigene Foto mit den Schritten darin, darunter Name, Stand und Etappenband.
struct RoomCard: View {
    let room: SavedRoom

    private var line: String {
        var parts = [room.style?.title ?? room.proposal?.styleTitle ?? ""]
        if room.isExample { parts.append(T("ideas.example.label")) }
        parts.append(room.isFinished ? T("ideas.state.finished") : T("plan.progress", room.doneCount, room.stepCount))
        return parts.filter { !$0.isEmpty }.joined(separator: " · ")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            RoomHero(room: room, selected: room.nextIndex, minRatio: 1.6)
                .clipShape(RoundedRectangle(cornerRadius: Grundriss.radius, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: Grundriss.radius, style: .continuous).strokeBorder(Grundriss.line, lineWidth: Grundriss.hairline))
                .accessibilityHidden(true)
            EtappenBand(changes: room.proposal?.changes ?? [], done: room.done, selected: room.nextIndex, hasAfter: room.afterPhoto != nil)
                .accessibilityHidden(true)
            Text(room.name).font(Grundriss.heading).foregroundStyle(Grundriss.ink)
            Text(line).font(Grundriss.note).foregroundStyle(Grundriss.mute)
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}

/// Ein Raum: das Foto mit den Schritten, der Vorschlag zum Abhaken, Ausgaben, Farbe testen und Möbel stellen, Nachher-Foto.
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
    @State private var shared: SharedImage?

    private struct SharedImage: Identifiable {
        let id = UUID()
        let image: UIImage
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                picture
                if let proposal = room.proposal {
                    ProposalContent(proposal: proposal, image: room.photoImage, isDemo: room.isExample, done: room.done, onToggle: toggle,
                                    onEdit: { editing = StepTarget(room: room, index: $0) },
                                    onAdd: { editing = StepTarget(room: room) })
                        .padding(.horizontal, Grundriss.gutter)
                }
                if room.budget > 0 || room.paidTotal > 0 || room.openCost.max > 0 {
                    VStack(alignment: .leading, spacing: 10) {
                        SectionLabel(T("budget.title"))
                        BudgetMasskette(room: room)
                    }
                    .padding(.horizontal, Grundriss.gutter)
                }
                tools.padding(.horizontal, Grundriss.gutter)
                afterSection.padding(.horizontal, Grundriss.gutter)
                Button(T("room.restyle")) { onRestyle() }
                    .buttonStyle(.grundrissOutline)
                    .padding(.horizontal, Grundriss.gutter)
                    .accessibilityIdentifier("room.restyle")
            }
            .padding(.bottom, PremiumMetrics.section)
        }
        .softBottom()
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
        .sheet(item: $shared) { ShareSheet(items: [$0.image]) }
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
        } label: { Image(systemName: "ellipsis.circle") }
        .accessibilityLabel(T("room.menu"))
    }

    // MARK: Bild, Farbe, Möbel

    @ViewBuilder private var picture: some View {
        if room.isFinished {
            Geschafft(room: room)
        } else {
            VStack(alignment: .leading, spacing: 12) {
                RoomHero(room: room, selected: room.nextIndex) { editing = StepTarget(room: room, index: $0) }
                EtappenBand(changes: room.proposal?.changes ?? [], done: room.done, selected: room.nextIndex, hasAfter: room.afterPhoto != nil)
                    .padding(.horizontal, Grundriss.gutter)
                if room.openCost.max > 0 {
                    Text(T("band.note")).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, Grundriss.gutter)
                }
            }
        }
        if room.photo == nil {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("room.photo.add")).font(Grundriss.body).fixedSize(horizontal: false, vertical: true)
                PhotoButtons { data in
                    room.photo = data
                    room.editedAt = .now
                    saveChanges()
                }
            }
            .padding(.horizontal, Grundriss.gutter)
        }
    }

    /// Zwei Werkzeuge, die ganz auf dem iPhone laufen, als schlichte Zeilen.
    private var tools: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionLabel(T("room.tools")).padding(.bottom, 4)
            if room.photo != nil {
                toolRow(T("paint.title"), T("paint.d")) { paints = true }.accessibilityIdentifier("room.paint")
                Hairline()
            }
            toolRow(T("layout.title"), T("layout.d")) { plans = true }.accessibilityIdentifier("room.layout")
            Hairline()
        }
    }

    private func toolRow(_ title: String, _ detail: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(Grundriss.strong).foregroundStyle(Grundriss.ink)
                    Text(detail).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Grundriss.mute)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var paintView: some View {
        if let photo = room.photo.flatMap({ ImagePrep.downsampled(data: $0, maxSide: 2048) }) {
            PaintView(photo: photo, palette: room.proposal?.palette ?? [], layout: room.layout, draft: room.paint) { draft, image in
                room.applyPaint(draft, preview: image.flatMap { PhotoData.jpeg($0) })
                saveChanges()
            }
        }
    }

    // MARK: Nachher

    private var afterSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(T("room.after"))
            Text(room.afterPhoto == nil ? T("room.after.d") : (room.isFinished ? T("room.after.done") : T("room.after.wait")))
                .font(Grundriss.body)
                .fixedSize(horizontal: false, vertical: true)
            PhotoButtons(ghost: room.photoImage) { data in
                room.afterPhoto = data
                room.editedAt = .now
                if room.isFinished {
                    room.finishedAt = .now
                    core.notePositiveMoment()
                }
                saveChanges()
            }
            if room.afterPhoto != nil {
                Button(T("room.after.remove")) {
                    room.afterPhoto = nil
                    room.finishedAt = nil
                    saveChanges()
                }
                .font(Grundriss.strong)
                .foregroundStyle(Grundriss.warn)
                .frame(minHeight: PremiumMetrics.tapTarget)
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

    private func toggle(_ index: Int) {
        // Erledigter Schritt = gelungener Moment; die Bewertungsbitte kommt so erst nach echtem Fortschritt.
        if room.toggleStep(index) { core.notePositiveMoment() }
        saveChanges()
    }

    private func saveChanges() {
        try? context.save()
        Achievements.evaluate(rooms: rooms, badges: badges)
    }

    /// Nur für Bildschirmfotos (`-shotOpen farbe|stellprobe|schritt`): öffnet das Blatt gleich mit.
    private func openForShot() async {
        guard let shot = UserDefaults.standard.string(forKey: "shotOpen") else { return }
        // Erst den Seitenwechsel zu Ende laufen lassen, sonst verschluckt iOS das Blatt.
        try? await Task.sleep(for: .milliseconds(800))
        switch shot {
        case "farbe": paints = true
        case "stellprobe": plans = true
        case "schritt": editing = StepTarget(room: room, index: 0)
        default: break
        }
    }
}
