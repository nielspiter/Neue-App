import SwiftUI
import SwiftData
import PhotosUI
import PhotoCore

/// „Meine Räume“: alle gespeicherten Räume mit Bild, Stil, Datum und Fortschritt.
struct RoomsView: View {
    let rooms: [SavedRoom]
    @Binding var openRoom: SavedRoom?
    let onNew: () -> Void

    var body: some View {
        NavigationStack {
            Group {
                if rooms.isEmpty {
                    EmptyStateView(systemImage: "square.grid.2x2", title: T("rooms.empty"), message: T("rooms.empty.d"),
                                   actionTitle: T("tool.room"), action: onNew)
                } else {
                    List(rooms) { room in
                        Button { openRoom = room } label: { RoomRow(room: room) }
                            .buttonStyle(.plain)
                    }
                    .listStyle(.insetGrouped)
                    .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 80) }
                }
            }
            .navigationTitle(T("tab.rooms"))
            .navigationDestination(item: $openRoom) { RoomDetailView(room: $0) }
            .screenBackground()
        }
    }
}

struct RoomRow: View {
    let room: SavedRoom
    @Environment(\.theme) private var theme
    var body: some View {
        HStack(spacing: 12) {
            RoomThumb(room: room).frame(width: 68, height: 68).clipShape(RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 4) {
                Text(room.name).textRole(.bodyStrong)
                Text([room.style?.title, room.createdAt.formatted(.dateTime.day().month().locale(AppLanguage.locale))]
                        .compactMap { $0 }.joined(separator: " · "))
                    .textRole(.note).foregroundStyle(.secondary)
                ProgressView(value: room.progress).tint(theme.accent)
            }
            Text(room.isFinished ? "✓" : "\(Int((room.progress * 100).rounded())) %").textRole(.note).foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }
}

/// Ein Raum: Fahrplan oben (nächster Schritt groß), darunter der ganze Vorschlag zum Abhaken, am Ende das Nachher-Foto.
struct RoomDetailView: View {
    @Bindable var room: SavedRoom
    @Environment(\.modelContext) private var context
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    @State private var afterItem: PhotosPickerItem?
    @State private var confirmDelete = false

    var body: some View {
        ScrollView {
            if let proposal = room.proposal {
                VStack(alignment: .leading, spacing: PremiumMetrics.row) {
                    PlanHeader(room: room, proposal: proposal, onDone: toggle)
                    ProposalContent(photo: room.photo.flatMap(UIImage.init(data:)), proposal: proposal, done: room.done, onToggle: toggle)
                        .padding(-PremiumMetrics.outer)
                        .padding(.vertical, PremiumMetrics.outer)
                    afterSection
                }
                .padding(PremiumMetrics.outer)
                .padding(.bottom, 90)
            }
        }
        .navigationTitle(room.name)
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
                    if room.isFinished { room.finishedAt = .now }
                    try? context.save()
                }
            }
        }
        .screenBackground()
    }

    private var afterSection: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Label(T("room.after"), systemImage: "camera.fill").textRole(.bodyStrong)
                if let data = room.afterPhoto, let image = UIImage(data: data) {
                    HStack(spacing: 8) {
                        if let before = room.photo.flatMap(UIImage.init(data:)) {
                            labeled(before, T("room.before.label"))
                        }
                        labeled(image, T("room.after.label"))
                    }
                } else {
                    Text(T("room.after.d")).textRole(.note).foregroundStyle(.secondary)
                }
                PhotosPicker(selection: $afterItem, matching: .images) {
                    Text(room.afterPhoto == nil ? T("room.after.add") : T("room.after.change"))
                }
                .buttonStyle(.secondary)
            }
        }
    }

    private func labeled(_ image: UIImage, _ label: String) -> some View {
        Image(uiImage: image).resizable().scaledToFill().frame(height: 130).frame(maxWidth: .infinity).clipped()
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(alignment: .topLeading) { InfoPill(label, systemImage: "photo").padding(6) }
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

/// Fahrplan-Kopf: Punkte-Leiste, großer nächster Schritt mit „Erledigt“.
struct PlanHeader: View {
    let room: SavedRoom
    let proposal: InteriorProposal
    let onDone: (Int) -> Void
    @Environment(\.theme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 6) {
                ForEach(0..<room.stepCount, id: \.self) { i in
                    Capsule().fill(isDone(i) ? theme.accent : Color.secondary.opacity(0.2)).frame(height: 8)
                }
            }
            .accessibilityElement()
            .accessibilityLabel(T("plan.progress", room.doneCount, room.stepCount))
            if let next = room.nextIndex {
                let change = proposal.changes[next]
                VStack(alignment: .leading, spacing: 6) {
                    Text(T("plan.step", next + 1, room.stepCount)).textRole(.note).opacity(0.85)
                    Text(change.title).font(theme.heading(.title2))
                    Text("\(change.priceText) · " + (change.diy ? T("result.diy") : T("result.pro"))).textRole(.note).opacity(0.85)
                    Button(T("plan.done")) { onDone(next) }
                        .buttonStyle(.borderedProminent).tint(.white).foregroundStyle(theme.accentSecondary)
                        .accessibilityIdentifier("plan.done")
                }
                .foregroundStyle(.white)
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: PremiumMetrics.cardRadius).fill(theme.accentSecondary))
            } else if room.afterPhoto == nil {
                InfoPill(T("plan.after.next"), systemImage: "camera.fill", tint: theme.accent)
            } else {
                InfoPill(T("plan.finished"), systemImage: "checkmark.seal.fill", tint: theme.accent)
            }
        }
    }

    private func isDone(_ i: Int) -> Bool {
        i < proposal.changes.count ? room.done.contains(i) : room.afterPhoto != nil
    }
}
