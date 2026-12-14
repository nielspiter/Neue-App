import SwiftUI
import PhotoCore

/// Reiter „Fahrplan“ (Grundriss, Fahrplan P1): je offenem Raum groß „Als Nächstes“ mit „Erledigt“, darunter die übrigen
/// Schritte als Liste und das Budget als Maßkette; am Ende die fertigen Räume. Einen Wochenplan gibt es nicht, weil der
/// Vorschlag keine Termine enthält (nichts erfinden).
struct PlanTab: View {
    let rooms: [SavedRoom]
    let onOpen: (SavedRoom) -> Void
    let onNew: () -> Void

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
            PlanHeader(room: room, proposal: proposal) { index in
                var done = room.done
                done.insert(index)
                room.done = done
            }
            if !rest.isEmpty {
                VStack(alignment: .leading, spacing: 0) {
                    SectionLabel(T("plan.rest")).padding(.bottom, 4)
                    Hairline()
                    ForEach(rest, id: \.self) { index in
                        IndexRow(number: index + 1, title: proposal.changes[index].title,
                                 trailing: proposal.changes[index].priceText, numberColor: Grundriss.accent)
                    }
                }
            }
            BudgetMasskette(room: room, proposal: proposal)
        }
    }

    @ViewBuilder
    private var finishedList: some View {
        let finished = rooms.filter(\.isFinished)
        if !finished.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                SectionLabel(T("plan.finished.list")).padding(.bottom, 4)
                Hairline()
                ForEach(Array(finished.enumerated()), id: \.offset) { index, room in
                    Button { onOpen(room) } label: { RoomRow(number: index + 1, room: room) }
                        .buttonStyle(.plain)
                }
            }
        }
    }
}
