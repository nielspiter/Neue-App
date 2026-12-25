import SwiftUI
import PhotoCore

/// Start: EIN Zimmer groß, das zuletzt bearbeitete, mit seinen Schritten an der richtigen Stelle im Foto.
/// Darunter genau ein Schritt und ein Knopf. Ohne Räume ein klar beschriftetes Beispiel.
struct IdeasView: View {
    let rooms: [SavedRoom]
    let onNew: () -> Void
    let onManual: () -> Void
    let onOpen: (SavedRoom) -> Void
    /// Schritt abhaken oder wieder öffnen.
    let onToggle: (SavedRoom, Int) -> Void
    /// Neues Foto vom Stand der Arbeit.
    let onProgressPhoto: (SavedRoom, Data) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var newPhoto: SavedRoom?
    /// Im Foto angetippter Schritt; ohne Auswahl der nächste offene.
    @State private var picked: Int?

    /// Zuletzt bearbeiteter offener Raum, sonst der zuletzt fertig gewordene.
    static func current(_ rooms: [SavedRoom]) -> SavedRoom? {
        let open = rooms.filter { !$0.isFinished }
        return (open.isEmpty ? rooms : open).max { $0.lastWorkedAt < $1.lastWorkedAt }
    }

    /// Welcher Schritt unter dem Foto steht.
    static func focus(_ room: SavedRoom, picked: Int?) -> Int? {
        let count = room.proposal?.changes.count ?? 0
        if let picked, (0..<count).contains(picked) { return picked }
        return room.nextIndex
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if let room = Self.current(rooms) {
                        roomPage(room)
                    } else {
                        firstStart
                    }
                }
                .padding(.top, 4)
                .padding(.bottom, PremiumMetrics.section)
            }
            .onChange(of: Self.current(rooms)?.id) { _, _ in picked = nil }
            .toolbar(.hidden, for: .navigationBar)
            .statusBarShield()
            .grundrissScreen()
        }
        .sheet(item: $newPhoto) { room in
            StandFotoSheet(room: room) { data in onProgressPhoto(room, data) }
        }
    }

    // MARK: Ein Raum

    @ViewBuilder
    private func roomPage(_ room: SavedRoom) -> some View {
        if room.isFinished {
            Geschafft(room: room)
            Button(T("ideas.open")) { onOpen(room) }
                .buttonStyle(.grundrissLink)
                .padding(.horizontal, Grundriss.gutter)
                .accessibilityIdentifier("ideas.active")
        } else {
            let focus = Self.focus(room, picked: picked)
            VStack(alignment: .leading, spacing: 8) {
                header(room)
                RoomHero(room: room, selected: focus) { picked = $0 }
            }
            Budgetstrecke(changes: room.proposal?.changes ?? [], budget: room.budget, done: room.done, selected: focus) { picked = $0 }
                .padding(.horizontal, Grundriss.gutter)
            VStack(alignment: .leading, spacing: 16) {
                step(room, focus)
                action(room, focus)
            }
            .padding(.horizontal, Grundriss.gutter)
            if room.photo != nil, room.currentPhoto == nil, !room.done.isEmpty {
                Button(T("photo.progress")) { newPhoto = room }
                    .buttonStyle(.grundrissLink)
                    .padding(.horizontal, Grundriss.gutter)
            }
        }
    }

    /// Name des Raums; rechts steht, was der Pfeil tut.
    private func header(_ room: SavedRoom) -> some View {
        Button { onOpen(room) } label: {
            AdaptiveRow(alignment: .center, spacing: 12) {
                GrundrissTitle(title: room.name)
                if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
                HStack(spacing: 6) {
                    Text(T("ideas.open")).font(Grundriss.note)
                    Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold))
                }
                .foregroundStyle(Grundriss.mute)
                .fixedSize()
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, minHeight: PremiumMetrics.tapTarget, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.horizontal, Grundriss.gutter)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("ideas.active")
    }

    private func step(_ room: SavedRoom, _ focus: Int?) -> some View {
        let changes = room.proposal?.changes ?? []
        return VStack(alignment: .leading, spacing: 4) {
            if let focus, changes.indices.contains(focus) {
                let change = changes[focus]
                Text(T("start.step", focus + 1, room.stepCount)).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                Text(change.title).font(Grundriss.name).tracking(-0.4)
                if !change.detail.isEmpty { Text(change.detail).font(Grundriss.body).foregroundStyle(Grundriss.mute) }
                Text(change.paid.map { T("step.paid.v", $0.euro) } ?? change.priceText).font(Grundriss.strong).padding(.top, 2)
            } else if changes.isEmpty {
                Text(T("ideas.next.first")).font(Grundriss.name)
            } else {
                Text(T("plan.after.next")).font(Grundriss.name)
                Text(T("room.after.d")).font(Grundriss.body).foregroundStyle(Grundriss.mute)
            }
        }
        .minimumScaleFactor(0.8)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func action(_ room: SavedRoom, _ focus: Int?) -> some View {
        if let focus {
            if room.done.contains(focus) {
                Button(T("plan.undo")) { toggle(room, focus) }.buttonStyle(.grundrissQuiet)
            } else {
                Button(T("plan.done")) { toggle(room, focus) }
                    .buttonStyle(.grundriss)
                    .accessibilityIdentifier("ideas.done")
            }
        } else {
            Button(room.stepCount == 0 ? T("step.add") : T("after.make")) { onOpen(room) }.buttonStyle(.grundriss)
        }
    }

    private func toggle(_ room: SavedRoom, _ index: Int) {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) {
            onToggle(room, index)
            picked = nil
        }
    }

    // MARK: Erststart

    private var firstStart: some View {
        VStack(alignment: .leading, spacing: 16) {
            GrundrissTitle(title: T("ideas.first.title")).padding(.horizontal, Grundriss.gutter)
            BeispielZimmer(isCard: false)
            VStack(alignment: .leading, spacing: 8) {
                Text(T("ideas.first.d")).font(Grundriss.body).fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 12)
                Button(action: onNew) { Label(T("ideas.first.photo"), systemImage: "camera") }
                    .buttonStyle(.grundriss)
                    .accessibilityIdentifier("tool.room")
                Button(T("manual.open"), action: onManual)
                    .buttonStyle(.grundrissLink)
                    .accessibilityIdentifier("manual.open")
            }
            .padding(.horizontal, Grundriss.gutter)
        }
    }
}

/// Kleines Blatt: Foto vom heutigen Stand, das alte Foto liegt in der Kamera durchscheinend darüber.
struct StandFotoSheet: View {
    let room: SavedRoom
    let onPhoto: (Data) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            Kopfleiste(leading: .init(title: T("common.cancel")) { dismiss() }).padding(.top, 12)
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    GrundrissTitle(title: T("photo.progress"), font: Grundriss.page)
                    Text(T("photo.progress.d")).font(Grundriss.body).foregroundStyle(Grundriss.mute)
                        .fixedSize(horizontal: false, vertical: true)
                    PhotoButtons(ghost: room.workImage) { data in
                        onPhoto(data)
                        dismiss()
                    }
                }
                .padding(Grundriss.gutter)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .grundrissScreen()
        .presentationDetents([.medium, .large])
    }
}
