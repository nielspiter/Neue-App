import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore

/// „Meine Räume“ als Raumbuch (Grundriss, Meine Räume P1): je Raum eine Zeile mit Nummer, Name, Budget, Stil und Maßkette.
struct RoomsView: View {
    let rooms: [SavedRoom]
    @Binding var openRoom: SavedRoom?
    let onNew: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PremiumMetrics.row) {
                    GrundrissTitle(title: T("rooms.book"), label: T("tab.rooms"))
                    if rooms.isEmpty {
                        Text(T("rooms.empty")).font(Grundriss.strong).foregroundStyle(Grundriss.ink)
                        Text(T("rooms.empty.d")).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                            .fixedSize(horizontal: false, vertical: true)
                        Button(T("ideas.new"), action: onNew)
                            .buttonStyle(.grundriss)
                            .padding(.top, PremiumMetrics.tight)
                    } else {
                        LazyVStack(spacing: 0) {
                            ForEach(Array(rooms.enumerated()), id: \.offset) { index, room in
                                Button { openRoom = room } label: { RoomRow(number: index + 1, room: room) }
                                    .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(.horizontal, Grundriss.gutter)
                .padding(.top, PremiumMetrics.tight)
                .padding(.bottom, PremiumMetrics.section)
            }
            .navigationTitle(T("tab.rooms"))
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(item: $openRoom) { RoomDetailView(room: $0) }
            .grundrissScreen()
        }
    }
}

/// Zeile im Raumbuch: Nummer, Name, Budget rechts, darunter Stil und Datum, dann der Fortschritt als Maßkette.
struct RoomRow: View {
    let number: Int
    let room: SavedRoom

    var body: some View {
        let proposal = room.proposal
        let percent = Int((room.progress * 100).rounded())
        VStack(spacing: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(Grundriss.number(number))
                    .font(Grundriss.figure)
                    .foregroundStyle(Grundriss.accent)
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(room.name).font(Grundriss.heading).foregroundStyle(Grundriss.ink)
                        Spacer(minLength: 8)
                        Text(room.budget > 0 ? room.budget.euro : T("budget.open"))
                            .font(Grundriss.label)
                            .foregroundStyle(Grundriss.mute)
                    }
                    Text([room.style?.title ?? proposal?.styleTitle,
                          room.createdAt.formatted(.dateTime.day().month().locale(AppLanguage.locale))]
                            .compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " · "))
                        .font(Grundriss.note)
                        .foregroundStyle(Grundriss.mute)
                    Masskette(progress: room.progress, trailing: room.isFinished ? "✓" : "\(percent) %")
                        .padding(.top, 2)
                }
            }
            .padding(.vertical, 12)
            Hairline()
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Ein Raum: Fahrplan oben (nächster Schritt groß), darunter der ganze Vorschlag zum Abhaken, am Ende das Nachher-Foto.
struct RoomDetailView: View {
    @Bindable var room: SavedRoom
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var afterItem: PhotosPickerItem?
    @State private var confirmDelete = false

    var body: some View {
        ScrollView {
            if let proposal = room.proposal {
                VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                    PlanHeader(room: room, proposal: proposal, onDone: toggle)
                        .padding(.horizontal, Grundriss.gutter)
                    ProposalContent(photo: room.photo.flatMap(UIImage.init(data:)), proposal: proposal, done: room.done, onToggle: toggle)
                    afterSection
                        .padding(.horizontal, Grundriss.gutter)
                }
                .padding(.top, PremiumMetrics.tight)
                .padding(.bottom, PremiumMetrics.section)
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
        return lines.joined(separator: "\n")
    }

    private func toggle(_ index: Int) {
        var done = room.done
        if done.contains(index) { done.remove(index) } else { done.insert(index) }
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
                    Button(T("plan.done")) { onDone(next) }
                        .buttonStyle(.grundriss)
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
