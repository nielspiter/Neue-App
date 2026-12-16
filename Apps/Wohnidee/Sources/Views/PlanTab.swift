import SwiftUI
import PhotoCore

/// Reiter „Fahrplan“ (Grundriss, Fahrplan M): je offenem Raum der Kasten „Als Nächstes“ mit großer Nummer und
/// „Erledigt“, darunter „Danach“ die offenen Schritte als Abhakliste; Erledigtes eingeklappt und wieder aufklappbar
/// (abwählen öffnet den Schritt wieder). Das Budget als Maßkette zeigt nur die Schätzung aus dem Vorschlag
/// („geschätzt für Erledigtes“), denn tatsächliche Ausgaben speichert die App nicht. Einen Wochenplan gibt es nicht,
/// weil der Vorschlag keine Termine enthält (nichts erfinden). Am Ende die fertigen Räume.
struct PlanTab: View {
    let rooms: [SavedRoom]
    let onOpen: (SavedRoom) -> Void
    let onNew: () -> Void
    /// Räume, deren erledigte Schritte aufgeklappt sind.
    @State private var expanded: Set<UUID> = []
    @Environment(CoreServices.self) private var core

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                    if rooms.isEmpty {
                        empty
                    } else {
                        GrundrissTitle(title: T("plan.next.title"), label: T("tab.plan"))
                        ForEach(rooms.filter { !$0.isFinished }) { room in
                            if let proposal = room.proposal {
                                roomPlan(room, proposal)
                            }
                        }
                        finishedList
                    }
                }
                .padding(.horizontal, Grundriss.gutter)
                .padding(.top, PremiumMetrics.tight)
                .padding(.bottom, PremiumMetrics.section)
            }
            .navigationTitle(T("tab.plan"))
            .toolbar(.hidden, for: .navigationBar)
            .grundrissScreen()
        }
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: PremiumMetrics.row) {
            GrundrissTitle(title: T("plan.empty"), label: T("tab.plan"))
            Text(T("plan.empty.d"))
                .font(Grundriss.note)
                .foregroundStyle(Grundriss.mute)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("ideas.new"), action: onNew)
                .buttonStyle(.grundriss)
                .padding(.top, PremiumMetrics.tight)
        }
    }

    private func roomPlan(_ room: SavedRoom, _ proposal: InteriorProposal) -> some View {
        let rest = proposal.changes.indices.filter { !room.done.contains($0) && $0 != room.nextIndex }
        let finished = proposal.changes.indices.filter { room.done.contains($0) }
        let isExpanded = expanded.contains(room.id)
        return VStack(alignment: .leading, spacing: PremiumMetrics.row) {
            Button { onOpen(room) } label: {
                HStack(alignment: .firstTextBaseline) {
                    SectionLabel(T("plan.room.label", room.name), color: Grundriss.ink)
                    Spacer(minLength: 8)
                    Text("→").font(Grundriss.figure).foregroundStyle(Grundriss.ink).accessibilityHidden(true)
                }
                .frame(minHeight: PremiumMetrics.tapTarget)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            PlanHeader(room: room, proposal: proposal, showsProgress: false) { index in
                toggle(room, index)
            }
            if !rest.isEmpty {
                VStack(alignment: .leading, spacing: 0) {
                    SectionLabel(T("plan.rest")).padding(.bottom, 4)
                    Hairline()
                    ForEach(rest, id: \.self) { index in
                        checkRow(room, proposal.changes[index], index: index, isDone: false)
                    }
                }
            }
            if !finished.isEmpty {
                VStack(alignment: .leading, spacing: 0) {
                    Button {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            if isExpanded { expanded.remove(room.id) } else { expanded.insert(room.id) }
                        }
                    } label: {
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text(T("plan.done.count", finished.count))
                                .font(.body)
                                .foregroundStyle(Grundriss.mute)
                            Spacer(minLength: 8)
                            Text(isExpanded ? T("plan.done.hide") + " ↑" : T("plan.done.show") + " ↓")
                                .font(Grundriss.label)
                                .foregroundStyle(Grundriss.mute)
                        }
                        .frame(minHeight: PremiumMetrics.tapTarget)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .combine)
                    .accessibilityIdentifier("plan.done.toggle")
                    if isExpanded {
                        Hairline()
                        ForEach(finished, id: \.self) { index in
                            checkRow(room, proposal.changes[index], index: index, isDone: true)
                        }
                    }
                }
            }
            if proposal.totalMax > 0 {
                BudgetMasskette(room: room, proposal: proposal)
            }
        }
    }

    /// Zeile der Abhakliste: Kästchen, Schritt, Preisspanne; tippen hakt ab oder öffnet wieder.
    private func checkRow(_ room: SavedRoom, _ change: InteriorProposal.Change, index: Int, isDone: Bool) -> some View {
        Button { toggle(room, index) } label: {
            VStack(spacing: 0) {
                HStack(alignment: .center, spacing: 12) {
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .strokeBorder(isDone ? Grundriss.accentFill : Grundriss.line, lineWidth: 1.5)
                        .background(RoundedRectangle(cornerRadius: 7, style: .continuous).fill(isDone ? Grundriss.accentFill : Color.clear))
                        .overlay {
                            if isDone {
                                Image(systemName: "checkmark").font(.system(size: 12, weight: .bold)).foregroundStyle(Grundriss.onAccent)
                            }
                        }
                        .frame(width: 22, height: 22)
                        .accessibilityHidden(true)
                    Text(change.title)
                        .font(.body)
                        .strikethrough(isDone)
                        .foregroundStyle(isDone ? Grundriss.mute : Grundriss.ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(change.priceText)
                        .font(Grundriss.figure)
                        .foregroundStyle(isDone ? Grundriss.mute : Grundriss.ink)
                }
                .padding(.vertical, 11)
                Hairline()
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isDone ? AccessibilityTraits.isSelected : AccessibilityTraits())
        .accessibilityHint(isDone ? T("plan.undo") : T("plan.done"))
    }

    /// Schritt abhaken oder wieder öffnen (gleiche Logik wie im Raum).
    private func toggle(_ room: SavedRoom, _ index: Int) {
        var done = room.done
        if done.contains(index) { done.remove(index) } else { done.insert(index); core.notePositiveMoment() }
        room.done = done
    }

    @ViewBuilder
    private var finishedList: some View {
        let finished = rooms.filter(\.isFinished)
        if !finished.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                SectionLabel(T("plan.finished.list")).padding(.bottom, 4)
                Hairline()
                ForEach(finished, id: \.id) { room in
                    Button { onOpen(room) } label: { RoomRow(room: room) }
                        .buttonStyle(.plain)
                }
            }
        }
    }
}
