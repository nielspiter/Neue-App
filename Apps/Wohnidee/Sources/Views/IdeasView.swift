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
                .padding(.top, PremiumMetrics.tight)
                .padding(.bottom, PremiumMetrics.section)
            }
            .softBottom()
            .onChange(of: Self.current(rooms)?.id) { _, _ in picked = nil }
            .toolbar(.hidden, for: .navigationBar)
            .statusBarShield()
            .grundrissScreen()
        }
    }

    // MARK: Ein Raum

    @ViewBuilder
    private func roomPage(_ room: SavedRoom) -> some View {
        if room.isFinished {
            Geschafft(room: room)
            openLink(room)
        } else {
            let focus = Self.focus(room, picked: picked)
            VStack(alignment: .leading, spacing: 4) {
                GrundrissTitle(title: room.name)
                if room.budget > 0 {
                    Text(T("start.money", room.paidTotal.euro, room.budget.euro)).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                }
            }
            .padding(.horizontal, Grundriss.gutter)
            RoomHero(room: room, selected: focus) { picked = $0 }
            EtappenBand(changes: room.proposal?.changes ?? [], done: room.done, selected: focus, hasAfter: room.afterPhoto != nil)
                .padding(.horizontal, Grundriss.gutter)
            VStack(alignment: .leading, spacing: 16) {
                step(room, focus)
                action(room, focus)
            }
            .padding(.horizontal, Grundriss.gutter)
            openLink(room)
        }
    }

    @ViewBuilder
    private func step(_ room: SavedRoom, _ focus: Int?) -> some View {
        let changes = room.proposal?.changes ?? []
        VStack(alignment: .leading, spacing: 4) {
            if let focus, changes.indices.contains(focus) {
                let change = changes[focus]
                Text(T("start.step", focus + 1, room.stepCount)).font(Grundriss.note).foregroundStyle(Grundriss.mute)
                Text(change.title).font(Grundriss.heading)
                if !change.detail.isEmpty { Text(change.detail).font(Grundriss.body) }
                Text(change.paid.map { T("step.paid.v", $0.euro) } ?? change.priceText).font(Grundriss.strong).padding(.top, 2)
            } else if changes.isEmpty {
                Text(T("ideas.next.first")).font(Grundriss.heading)
            } else {
                Text(T("plan.after.next")).font(Grundriss.heading)
                Text(T("room.after.d")).font(Grundriss.body)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func action(_ room: SavedRoom, _ focus: Int?) -> some View {
        if let focus {
            if room.done.contains(focus) {
                Button(T("plan.undo")) { toggle(room, focus) }.buttonStyle(.grundrissOutline)
            } else {
                Button(T("plan.done")) { toggle(room, focus) }
                    .buttonStyle(.grundriss)
                    .accessibilityIdentifier("ideas.done")
            }
        } else if !(room.proposal?.changes.isEmpty ?? true) {
            Button(T("after.make")) { onOpen(room) }.buttonStyle(.grundriss)
        }
    }

    private func toggle(_ room: SavedRoom, _ index: Int) {
        withAnimation(.easeInOut(duration: 0.25)) {
            onToggle(room, index)
            picked = nil
        }
    }

    private func openLink(_ room: SavedRoom) -> some View {
        Button { onOpen(room) } label: {
            Text(T("ideas.open"))
                .font(Grundriss.strong)
                .foregroundStyle(Grundriss.accent)
                .frame(maxWidth: .infinity, minHeight: PremiumMetrics.tapTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.horizontal, Grundriss.gutter)
        .accessibilityIdentifier("ideas.active")
    }

    // MARK: Erststart

    private var firstStart: some View {
        VStack(alignment: .leading, spacing: 16) {
            GrundrissTitle(title: T("ideas.first.title"))
            BeispielZimmer()
            Text(T("ideas.first.d")).font(Grundriss.body).fixedSize(horizontal: false, vertical: true)
            Button(T("ideas.first.photo"), action: onNew)
                .buttonStyle(.grundriss)
                .accessibilityIdentifier("tool.room")
            Button(action: onManual) {
                Text(T("manual.open"))
                    .font(Grundriss.strong)
                    .foregroundStyle(Grundriss.accent)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity, minHeight: PremiumMetrics.tapTarget)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("manual.open")
        }
        .padding(.horizontal, Grundriss.gutter)
    }
}
