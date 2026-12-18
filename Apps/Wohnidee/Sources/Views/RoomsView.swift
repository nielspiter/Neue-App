import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore

/// „Meine Räume“ (Grundriss, gemeinsame Wahl Claude + Astra, Meine Räume E, frage-design-wohnidee-alle-3): oben der zuletzt bearbeitete Raum
/// groß als helle Hauptkarte mit Foto, darunter die übrigen Räume; jeder Raum zeigt Etappen-Segmente, „x von y“, Budget und geschätzte Kostenspanne.
struct RoomsView: View {
    let rooms: [SavedRoom]
    @Binding var openRoom: SavedRoom?
    let onNew: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PremiumMetrics.row) {
                    HStack(alignment: .top) {
                        GrundrissTitle(title: T("tab.rooms"), label: T("rooms.book"))
                        Spacer(minLength: 8)
                        if !rooms.isEmpty {
                            Button(action: onNew) {
                                Image(systemName: "plus")
                                    .font(.system(.title3, weight: .bold))
                                    .foregroundStyle(Grundriss.onAccent)
                                    .frame(width: 44, height: 44)
                                    .background(Circle().fill(Grundriss.accentFill))
                            }
                            .accessibilityLabel(T("rooms.add"))
                        }
                    }
                    if rooms.isEmpty {
                        Text(T("rooms.empty")).font(Grundriss.strong).foregroundStyle(Grundriss.ink)
                        Text(T("rooms.empty.d")).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                            .fixedSize(horizontal: false, vertical: true)
                        Button(T("ideas.new"), action: onNew)
                            .buttonStyle(.grundriss)
                            .padding(.top, PremiumMetrics.tight)
                    } else {
                        let ordered = rooms.sorted { $0.lastWorkedAt > $1.lastWorkedAt }
                        if let first = ordered.first {
                            Button { openRoom = first } label: { FeaturedRoomCard(room: first) }
                                .buttonStyle(.plain)
                        }
                        LazyVStack(spacing: 0) {
                            ForEach(ordered.dropFirst(), id: \.id) { room in
                                Button { openRoom = room } label: { RoomRow(room: room) }
                                    .buttonStyle(.plain)
                            }
                        }
                        Button(action: onNew) {
                            Label(T("rooms.add"), systemImage: "plus")
                                .font(Grundriss.rowTitle)
                                .foregroundStyle(Grundriss.accent)
                        }
                        .padding(.top, PremiumMetrics.tight)
                    }
                }
                .padding(.horizontal, Grundriss.gutter)
                .padding(.top, PremiumMetrics.tight)
                .padding(.bottom, 110)
            }
            .navigationTitle(T("tab.rooms"))
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $openRoom) { RoomDetailView(room: $0) }
            .grundrissScreen()
        }
    }
}

/// Etappen als Segmente: je Schritt ein Balken, erledigte in Akzentfarbe (Markenzeichen „Etappen“).
struct EtappenSegmente: View {
    let done: Int
    let total: Int

    var body: some View {
        // Dünner Balken mit Prozent statt einzelner Striche (Blindtest 16.12.).
        let share = total > 0 ? Double(done) / Double(total) : 0
        HStack(spacing: 10) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Grundriss.line)
                    Capsule().fill(Grundriss.accentFill).frame(width: max(share > 0 ? 6 : 0, geo.size.width * CGFloat(share)))
                }
            }
            .frame(height: 6)
            Text("\(Int((share * 100).rounded())) %").font(Grundriss.figure).foregroundStyle(Grundriss.mute)
        }
        .accessibilityHidden(true)
    }
}

/// Kurztexte eines Raums für Hauptkarte und Zeile.
private extension SavedRoom {
    var budgetText: String { T("rooms.budget", budget > 0 ? budget.euro : T("budget.open")) }
    var estimateText: String? {
        guard let p = proposal, p.totalMax > 0 else { return nil }
        return T("plan.estimate", p.totalText)
    }
    var subtitle: String {
        [style?.title ?? proposal?.styleTitle].compactMap { $0 }.filter { !$0.isEmpty }.joined()
    }
}

/// Hauptkarte: zuletzt bearbeiteter Raum, hell mit Akzentrahmen, Foto rechts.
struct FeaturedRoomCard: View {
    let room: SavedRoom

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Raumbild groß oben (eigenes Foto, sonst gezeichneter Raum im Stil): Atmosphäre statt reiner Liste.
            Color.clear
                .frame(maxWidth: .infinity).frame(height: 150)
                .overlay { RoomThumb(room: room) }
                .clipShape(RoundedRectangle(cornerRadius: Grundriss.radius - 6, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(room.name).font(Grundriss.title2).foregroundStyle(Grundriss.ink)
                    .fixedSize(horizontal: false, vertical: true)
                if !room.subtitle.isEmpty {
                    Text(room.subtitle).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                }
            }
            HStack(alignment: .firstTextBaseline) {
                Text(room.isFinished ? "✓ " + T("plan.finished") : T("plan.progress", room.doneCount, room.stepCount))
                    .font(Grundriss.rowTitle).foregroundStyle(Grundriss.ink)
                Spacer(minLength: 8)
                Text(room.budgetText).font(Grundriss.note).foregroundStyle(Grundriss.mute)
            }
            EtappenSegmente(done: room.doneCount, total: room.stepCount)
            if let estimate = room.estimateText {
                Text(estimate).font(Grundriss.note).foregroundStyle(Grundriss.mute)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .grundrissBox()
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Zeile für die übrigen Räume: Name und Budget, darunter Segmente, „x von y“ und geschätzte Spanne.
struct RoomRow: View {
    let room: SavedRoom

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(room.name).font(Grundriss.heading).foregroundStyle(Grundriss.ink)
                    Spacer(minLength: 8)
                    Text(room.budgetText).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                }
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 12) { progressLine; Spacer(minLength: 8); estimate }
                    VStack(alignment: .leading, spacing: 4) { progressLine; estimate }
                }
            }
            .padding(.vertical, 14)
            Hairline()
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var progressLine: some View {
        HStack(spacing: 10) {
            EtappenSegmente(done: room.doneCount, total: room.stepCount)
            Text(room.isFinished ? "✓" : T("rooms.of", room.doneCount, room.stepCount))
                .font(Grundriss.figure).foregroundStyle(Grundriss.ink)
        }
    }

    @ViewBuilder private var estimate: some View {
        if let text = room.estimateText {
            Text(text).font(Grundriss.note).foregroundStyle(Grundriss.mute)
        }
    }
}

/// Ein Raum: Fahrplan oben (nächster Schritt groß), darunter der ganze Vorschlag zum Abhaken, am Ende das Nachher-Foto.
struct RoomDetailView: View {
    @Bindable var room: SavedRoom
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(CoreServices.self) private var core
    @State private var afterItem: PhotosPickerItem?
    @State private var confirmDelete = false

    var body: some View {
        ScrollView {
            if let proposal = room.proposal {
                VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                    PlanHeader(room: room, proposal: proposal, onDone: toggle)
                        .padding(.horizontal, Grundriss.gutter)
                    ProposalContent(photo: room.photo.flatMap(UIImage.init(data:)), proposal: proposal, budget: room.budget, done: room.done, onToggle: toggle)
                    afterSection
                        .padding(.horizontal, Grundriss.gutter)
                }
                .padding(.top, PremiumMetrics.tight)
                .padding(.bottom, 110)
            }
        }
        .navigationTitle(room.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    ShareLink(item: shareText) { Label(T("room.share"), systemImage: "square.and.arrow.up") }
                    Button(T("room.delete"), role: .destructive) { confirmDelete = true }
                } label: { Image(systemName: "ellipsis.circle") }
            }
        }
        .confirmationDialog(T("room.delete.q"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button(T("room.delete"), role: .destructive) {
                context.delete(room)
                try? context.save()
                dismiss()
            }
        }
        .onChange(of: afterItem) { _, item in
            Task {
                if let data = try? await item?.loadTransferable(type: Data.self) {
                    room.afterPhoto = UIImage(data: data)?.jpegData(compressionQuality: 0.8)
                    room.editedAt = .now
                    if room.isFinished { room.finishedAt = .now }
                    try? context.save()
                }
            }
        }
        .grundrissScreen()
    }

    private var afterSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionLabel(T("room.after"))
            if let data = room.afterPhoto, let image = UIImage(data: data) {
                HStack(spacing: 8) {
                    if let before = room.photo.flatMap(UIImage.init(data:)) {
                        labeled(before, T("room.before.label"))
                    }
                    labeled(image, T("room.after.label"))
                }
            } else {
                Text(T("room.after.d"))
                    .font(Grundriss.note)
                    .foregroundStyle(Grundriss.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            PhotosPicker(selection: $afterItem, matching: .images) {
                Text(room.afterPhoto == nil ? T("room.after.add") : T("room.after.change"))
            }
            .buttonStyle(.grundrissOutline)
        }
    }

    private func labeled(_ image: UIImage, _ label: String) -> some View {
        Color.clear
            .frame(height: 130)
            .frame(maxWidth: .infinity)
            .overlay { Image(uiImage: image).resizable().scaledToFill() }
            .clipped()
            .overlay(alignment: .topLeading) {
                SectionLabel(label, color: Grundriss.ink)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(Grundriss.card)
                    .padding(6)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(label)
    }

    private var shareText: String {
        guard let p = room.proposal else { return room.name }
        var lines = ["\(room.name): \(p.styleTitle)", p.idea, ""]
        lines += p.changes.map { "• \($0.title) (\($0.priceText))" }
        lines.append(T("result.total", p.totalText))
        if !p.palette.isEmpty { lines += ["", p.paletteText] }
        return lines.joined(separator: "\n")
    }

    private func toggle(_ index: Int) {
        var done = room.done
        // Erledigter Schritt = gelungener Moment; die Bewertungsbitte kommt so erst nach echtem Fortschritt (Video-Nachprüfung).
        if done.contains(index) { done.remove(index) } else { done.insert(index); core.notePositiveMoment() }
        room.done = done
        try? context.save()
    }
}

/// Fahrplan-Kopf (Grundriss, Fahrplan M): optional Fortschritt als Maßkette, darunter im Akzentrahmen „Als Nächstes“
/// mit großer Nummer, Schritt, geschätztem Preis und breitem Knopf „Erledigt“.
struct PlanHeader: View {
    let room: SavedRoom
    let proposal: InteriorProposal
    /// Maßkette „x von y erledigt“ über dem Kasten (im Reiter Fahrplan aus, dort steht „n erledigt“ unter der Liste).
    var showsProgress = true
    let onDone: (Int) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: PremiumMetrics.row) {
            if showsProgress {
                Masskette(progress: room.progress,
                          leading: T("plan.progress", room.doneCount, room.stepCount),
                          trailing: "\(Int((room.progress * 100).rounded())) %")
            }
            if let next = room.nextIndex, proposal.changes.indices.contains(next) {
                let change = proposal.changes[next]
                VStack(alignment: .leading, spacing: PremiumMetrics.row) {
                    SectionLabel(T("plan.step", next + 1, room.stepCount))
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Text(Grundriss.number(next + 1))
                            .font(Grundriss.bigFigure)
                            .foregroundStyle(Grundriss.accent)
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(change.title)
                                .font(Grundriss.heading)
                                .foregroundStyle(Grundriss.ink)
                                .fixedSize(horizontal: false, vertical: true)
                            Text((change.diy ? T("result.diy") : T("result.pro")) + " · "
                                 + (change.priceMax > 0 ? T("plan.estimate", change.priceText) : change.priceText)
                                 + " · " + T("result.minutes", change.minutes))
                                .font(Grundriss.note)
                                .foregroundStyle(Grundriss.mute)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    // Blindtest 5: Abhaken als ruhige Haken-Zeile statt vollbreitem Knopf.
                    Button { onDone(next) } label: {
                        Label(T("plan.done"), systemImage: "circle")
                            .font(Grundriss.strong)
                            .foregroundStyle(Grundriss.accent)
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("plan.done")
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .grundrissBox(accented: true)
            } else {
                Text(room.afterPhoto == nil ? T("plan.after.next") : T("plan.finished"))
                    .font(Grundriss.strong)
                    .foregroundStyle(Grundriss.ink)
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .grundrissBox()
            }
        }
    }
}
