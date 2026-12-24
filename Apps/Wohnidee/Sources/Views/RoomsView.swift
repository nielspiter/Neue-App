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
                        VStack(alignment: .leading, spacing: PremiumMetrics.row) {
                            Text(T("rooms.empty")).font(Grundriss.heading)
                            Text(T("rooms.empty.d")).font(Grundriss.body).foregroundStyle(Grundriss.mute)
                                .fixedSize(horizontal: false, vertical: true)
                            Button(T("ideas.new"), action: onNew)
                                .buttonStyle(.grundriss)
                                .padding(.top, PremiumMetrics.tight)
                        }
                    } else {
                        ForEach(rooms.sorted { $0.lastWorkedAt > $1.lastWorkedAt }, id: \.id) { room in
                            Button { openRoom = room } label: { RoomCard(room: room) }
                                .buttonStyle(.plain)
                        }
                    }
                    Button(T("manual.open"), action: onManual)
                        .buttonStyle(.grundrissOutline)
                        .accessibilityIdentifier("rooms.manual")
                }
                .padding(.horizontal, Grundriss.gutter)
                .padding(.top, PremiumMetrics.tight)
                .padding(.bottom, PremiumMetrics.section)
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

/// Ein Raum in der Liste: Bild, darunter Name, Stil, Stand und Balken.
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
            Color.clear
                .frame(maxWidth: .infinity).frame(height: 180)
                .overlay { RoomThumb(room: room) }
                .clipShape(RoundedRectangle(cornerRadius: Grundriss.radius, style: .continuous))
                .accessibilityHidden(true)
            Text(room.name).font(Grundriss.heading).foregroundStyle(Grundriss.ink)
            Text(line).font(Grundriss.note).foregroundStyle(Grundriss.mute)
            Masskette(progress: room.progress).accessibilityHidden(true)
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}

/// Ein Raum: Vorhang oder Foto, Farbe testen und Möbel stellen, der Vorschlag zum Abhaken, Ausgaben, Nachher-Foto.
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
                tools.padding(.horizontal, Grundriss.gutter)
                if let proposal = room.proposal {
                    ProposalContent(proposal: proposal, isDemo: room.isExample, budget: 0, done: room.done, onToggle: toggle,
                                    onEdit: { editing = StepTarget(room: room, index: $0) },
                                    onAdd: { editing = StepTarget(room: room) })
                        .padding(.horizontal, Grundriss.gutter)
                }
                VStack(alignment: .leading, spacing: 10) {
                    SectionLabel(T("budget.title"))
                    BudgetMasskette(room: room)
                }
                .padding(.horizontal, Grundriss.gutter)
                afterSection.padding(.horizontal, Grundriss.gutter)
                Button { onRestyle() } label: { Label(T("room.restyle"), systemImage: "arrow.triangle.2.circlepath") }
                    .buttonStyle(.grundrissOutline)
                    .padding(.horizontal, Grundriss.gutter)
                    .accessibilityIdentifier("room.restyle")
            }
            .padding(.bottom, PremiumMetrics.section)
        }
        .navigationTitle(room.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbar { ToolbarItem(placement: .topBarTrailing) { menu } }
        .confirmationDialog(T("room.delete.q"), isPresented: $confirmsDelete, titleVisibility: .visible) {
            Button(T("room.delete"), role: .destructive, action: onDelete)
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
                Button { shareImage() } label: { Label(T("room.share.image"), systemImage: "photo.on.rectangle") }
            }
            Button(role: .destructive) { confirmsDelete = true } label: { Label(T("room.delete"), systemImage: "trash") }
        } label: { Image(systemName: "ellipsis.circle") }
        .accessibilityLabel(T("room.menu"))
    }

    // MARK: Bild, Farbe, Möbel

    @ViewBuilder private var picture: some View {
        if room.photo != nil || room.afterPhoto != nil || room.style != nil {
            RoomPicture(room: room)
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
            .padding(.top, PremiumMetrics.row)
        }
    }

    private var tools: some View {
        AdaptiveRow(alignment: .top, spacing: 12) {
            if room.photo != nil {
                toolCard(T("paint.title"), T("paint.d"), "paintbrush") { paints = true }
                    .accessibilityIdentifier("room.paint")
            }
            toolCard(T("layout.title"), T("layout.d"), "ruler") { plans = true }
                .accessibilityIdentifier("room.layout")
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func toolCard(_ title: String, _ detail: String, _ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 6) {
                Image(systemName: symbol).font(.system(size: 22)).foregroundStyle(Grundriss.accent).accessibilityHidden(true)
                Text(title).font(Grundriss.strong).foregroundStyle(Grundriss.ink)
                Text(detail).font(Grundriss.note).foregroundStyle(Grundriss.mute)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(16)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .grundrissBox()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private var paintView: some View {
        if let photo = room.photo.flatMap({ ImagePrep.downsampled(data: $0, maxSide: 2048) }) {
            PaintView(photo: photo, palette: room.proposal?.palette ?? [], layout: room.layout, draft: room.paint) { draft, image in
                room.paint = draft
                room.previewPhoto = image.flatMap { PhotoData.jpeg($0) }
                room.editedAt = .now
                saveChanges()
            }
        }
    }

    // MARK: Nachher

    private var afterSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(T("room.after"))
            Text(room.afterPhoto == nil ? T("room.after.d") : T("room.after.done"))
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
                .foregroundStyle(Grundriss.accent)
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
        shared = SharedImage(image: BeforeAfterImage.make(before: before, after: after))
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
