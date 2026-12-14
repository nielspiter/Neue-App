import SwiftUI
import SwiftData
import PhotoCore

/// Verlauf (gewählter Entwurf B1): Stellen als Zeilen mit Stufe, darunter Vergleichen und PDF-Bericht für den Vermieter.
struct SpotsView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Query(sort: \Spot.createdAt, order: .reverse) private var spots: [Spot]
    @Binding var openSpot: Spot?
    let onScan: () -> Void
    let onRecheck: (Spot) -> Void
    @State private var start: String?

    /// Stelle für „Vergleichen“: die offene (sonst irgendeine) Stelle mit mindestens zwei Fotos und dem jüngsten Foto.
    private var compareSpot: Spot? {
        let candidates = spots.filter { $0.checks.count >= 2 }
        let pool = candidates.filter { !$0.isResolved }.isEmpty ? candidates : candidates.filter { !$0.isResolved }
        return pool.max { ($0.latest?.date ?? .distantPast) < ($1.latest?.date ?? .distantPast) }
    }

    private var open: [Spot] { spots.filter { !$0.isResolved } }
    private var resolved: [Spot] { spots.filter(\.isResolved) }

    private var rooms: [Room] {
        Room.allCases.filter { room in open.contains { $0.room == room } }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    if !open.isEmpty {
                        Text(T("spots.watching", "\(open.count)")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    }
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
                    if !spots.isEmpty { actions.padding(.top, 8) }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.spots"))
            .navigationDestination(item: $openSpot) { spot in
                SpotDetailView(spot: spot, onRecheck: { onRecheck(spot) }, start: start)
            }
            .onChange(of: openSpot) { _, spot in if spot == nil { start = nil } }
        }
    }

    /// Zwei Wege aus dem Verlauf heraus: Fotos vergleichen und Bericht für den Vermieter.
    @ViewBuilder private var actions: some View {
        if let spot = compareSpot {
            actionRow(T("spots.compare"), systemImage: "rectangle.split.2x1") { start = "compare"; openSpot = spot }
        }
        if let spot = open.first ?? spots.first {
            actionRow(T("spots.pdf"), systemImage: "doc.richtext") { start = "pdf"; openSpot = spot }
        }
    }

    private func actionRow(_ title: String, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: systemImage).font(.system(size: 18, weight: .bold)).frame(width: 28).accessibilityHidden(true)
                Text(title).font(theme.font(.headline, weight: .bold)).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.caption.weight(.bold)).foregroundStyle(.tertiary)
            }
            .foregroundStyle(theme.accent)
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 6).stroke(theme.accent, lineWidth: 1.5))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func link(_ spot: Spot) -> some View {
        Button { start = nil; openSpot = spot } label: { SpotRow(spot: spot) }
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
