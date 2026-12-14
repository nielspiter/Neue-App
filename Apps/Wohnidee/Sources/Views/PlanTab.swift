import SwiftUI
import PhotoCore

/// Reiter „Fahrplan“: je offenem Raum der nächste Schritt, darunter fertige Räume.
struct PlanTab: View {
    let rooms: [SavedRoom]
    let onOpen: (SavedRoom) -> Void
    let onNew: () -> Void

    var body: some View {
        NavigationStack {
            Group {
                if rooms.isEmpty {
                    EmptyStateView(systemImage: "flag", title: T("plan.empty"), message: T("plan.empty.d"),
                                   actionTitle: T("tool.room"), action: onNew)
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                            ForEach(rooms.filter { !$0.isFinished }) { room in
                                if let proposal = room.proposal {
                                    VStack(alignment: .leading, spacing: 8) {
                                        Button { onOpen(room) } label: {
                                            HStack {
                                                Text(room.name).textRole(.bodyStrong)
                                                Spacer()
                                                Text(T("plan.progress", room.doneCount, room.stepCount)).textRole(.note).foregroundStyle(.secondary)
                                                Image(systemName: "chevron.right").foregroundStyle(.tertiary)
                                            }
                                        }
                                        .buttonStyle(.plain)
                                        PlanHeader(room: room, proposal: proposal) { index in
                                            var done = room.done
                                            done.insert(index)
                                            room.done = done
                                        }
                                    }
                                }
                            }
                            let finished = rooms.filter(\.isFinished)
                            if !finished.isEmpty {
                                SectionHeader(T("plan.finished.list"))
                                ForEach(finished) { room in
                                    Button { onOpen(room) } label: { RoomRow(room: room) }.buttonStyle(.plain)
                                }
                            }
                        }
                        .padding(PremiumMetrics.outer)
                        .padding(.bottom, 90)
                    }
                }
            }
            .navigationTitle(T("tab.plan"))
            .screenBackground()
        }
    }
}
