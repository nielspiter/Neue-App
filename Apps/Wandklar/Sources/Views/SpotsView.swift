import SwiftUI
import SwiftData
import PhotoCore

/// Alle Stellen, nach Raum gruppiert.
struct SpotsView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Query(sort: \Spot.createdAt, order: .reverse) private var spots: [Spot]
    @Binding var openSpot: Spot?
    let onScan: () -> Void
    let onRecheck: (Spot) -> Void

    private var open: [Spot] { spots.filter { !$0.isResolved } }
    private var resolved: [Spot] { spots.filter(\.isResolved) }

    private var rooms: [Room] {
        Room.allCases.filter { room in open.contains { $0.room == room } }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    if spots.isEmpty {
                        EmptyStateView(systemImage: "square.grid.2x2", title: T("spots.empty.title"), message: T("spots.empty.body"),
                                       actionTitle: T("scan.button"), action: onScan)
                            .padding(.top, 40)
                    }
                    ForEach(rooms) { room in
                        ReportLabel(text: room.title)
                        ForEach(open.filter { $0.room == room }) { spot in link(spot) }
                    }
                    if !resolved.isEmpty {
                        ReportLabel(text: T("spots.resolved"), tint: .secondary).padding(.top, 8)
                        ForEach(resolved) { spot in link(spot) }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.spots"))
            .navigationDestination(item: $openSpot) { spot in
                SpotDetailView(spot: spot, onRecheck: { onRecheck(spot) })
            }
        }
    }

    private func link(_ spot: Spot) -> some View {
        Button { openSpot = spot } label: { SpotRow(spot: spot) }
            .buttonStyle(.plain)
            .contextMenu {
                Button(T("spots.delete"), role: .destructive) {
                    Reminders.cancel(["wandklar.recheck.\(spot.id.uuidString)"])
                    context.delete(spot)
                    try? context.save()
                }
            }
    }
}
