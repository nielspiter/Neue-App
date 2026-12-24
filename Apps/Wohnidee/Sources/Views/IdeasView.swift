import SwiftUI
import PhotoCore

/// Start: EIN Raum groß, der zuletzt bearbeitete. Mit Farbprobe oder Nachher-Foto als Vorhang, der so weit offen ist,
/// wie der Raum fertig ist; darunter der nächste Schritt und ein Knopf. Ohne Räume ein klar beschriftetes Beispiel.
struct IdeasView: View {
    let rooms: [SavedRoom]
    let onNew: () -> Void
    let onManual: () -> Void
    let onOpen: (SavedRoom) -> Void

    /// Zuletzt bearbeiteter offener Raum, sonst der zuletzt fertig gewordene.
    static func current(_ rooms: [SavedRoom]) -> SavedRoom? {
        let open = rooms.filter { !$0.isFinished }
        return (open.isEmpty ? rooms : open).max { $0.lastWorkedAt < $1.lastWorkedAt }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                    if let room = Self.current(rooms) { roomPage(room) } else { firstStart }
                }
                .padding(.top, PremiumMetrics.tight)
                .padding(.bottom, PremiumMetrics.section)
            }
            .toolbar(.hidden, for: .navigationBar)
            .statusBarShield()
            .grundrissScreen()
        }
    }

    // MARK: Ein Raum

    @ViewBuilder
    private func roomPage(_ room: SavedRoom) -> some View {
        GrundrissTitle(title: room.name, label: subtitle(room))
            .padding(.horizontal, Grundriss.gutter)
        RoomPicture(room: room, share: room.progress)
        VStack(alignment: .leading, spacing: PremiumMetrics.row) {
            nextStep(room)
            Button(T("ideas.open")) { onOpen(room) }
                .buttonStyle(.grundriss)
                .accessibilityIdentifier("ideas.active")
        }
        .padding(.horizontal, Grundriss.gutter)
    }

    private func subtitle(_ room: SavedRoom) -> String {
        var parts = [room.style?.title ?? room.proposal?.styleTitle ?? ""]
        if room.isExample { parts.append(T("ideas.example.label")) }
        parts.append(room.isFinished ? T("ideas.state.finished") : T("plan.progress", room.doneCount, room.stepCount))
        return parts.filter { !$0.isEmpty }.joined(separator: " · ")
    }

    @ViewBuilder
    private func nextStep(_ room: SavedRoom) -> some View {
        let changes = room.proposal?.changes ?? []
        VStack(alignment: .leading, spacing: 4) {
            if let next = room.nextIndex, changes.indices.contains(next) {
                Text(T("ideas.next", changes[next].title)).font(Grundriss.heading)
                Text(changes[next].priceText).font(Grundriss.body).foregroundStyle(Grundriss.mute)
            } else if changes.isEmpty {
                Text(T("ideas.next.first")).font(Grundriss.heading)
            } else {
                Text(room.isFinished ? T("plan.finished") : T("plan.after.next")).font(Grundriss.heading)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    // MARK: Erststart

    private var firstStart: some View {
        VStack(alignment: .leading, spacing: PremiumMetrics.section) {
            GrundrissTitle(title: T("ideas.first.title"))
            DemoVorhang(height: 320)
            Text(T("ideas.first.d")).font(Grundriss.body).fixedSize(horizontal: false, vertical: true)
            VStack(spacing: 12) {
                Button(T("ideas.first.photo"), action: onNew)
                    .buttonStyle(.grundriss)
                    .accessibilityIdentifier("tool.room")
                Button(T("manual.open"), action: onManual)
                    .buttonStyle(.grundrissOutline)
                    .accessibilityIdentifier("manual.open")
            }
        }
        .padding(.horizontal, Grundriss.gutter)
    }
}

/// Bild eines Raums über die ganze Breite: Vorhang, wenn es ein Vorher und ein Nachher gibt, sonst das Foto oder der Stil.
struct RoomPicture: View {
    let room: SavedRoom
    var share: Double = 0.5
    var height: CGFloat = 360

    var body: some View {
        if let before = room.photoImage, let after = room.afterImage ?? room.previewImage {
            Vorhang(before: before, after: after, height: height, share: share)
                // Anderer Stand oder anderes Bild: Vorhang neu auf den Fortschritt stellen.
                .id("\(room.id)-\(room.doneCount)-\(room.afterPhoto?.count ?? 0)-\(room.previewPhoto?.count ?? 0)")
        } else {
            Color.clear
                .frame(height: height)
                .frame(maxWidth: .infinity)
                .overlay { RoomThumb(room: room) }
                .clipped()
                .overlay(alignment: .bottomLeading) {
                    // Gezeichneter Stil-Raum: nicht als eigenes Foto ausgeben.
                    if room.photo == nil {
                        Text(T("room.drawing"))
                            .font(Grundriss.note)
                            .foregroundStyle(Color.black)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Capsule().fill(Color.white.opacity(0.92)))
                            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                            .padding(12)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(room.photo == nil ? T("room.drawing") : T("result.photo"))
        }
    }
}
