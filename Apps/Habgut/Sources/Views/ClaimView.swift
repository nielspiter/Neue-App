import SwiftUI
import SwiftData
import PhotoCore

/// Schadensfall: betroffene Stücke antippen, Datum wählen, fertige Schadensliste und Liste für die Polizei als PDF.
struct ClaimView: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \Room.createdAt) private var rooms: [Room]

    @State private var date = Date.now
    @State private var selected: Set<UUID> = []
    @State private var previewed: SharedFile?

    private var chosenItems: [Item] { rooms.flatMap(\.items).filter { selected.contains($0.id) } }
    private var totals: Totals { Totals(items: chosenItems) }

    var body: some View {
        List {
            Section {
                DatePicker(T("claim.date"), selection: $date, in: ...Date.now, displayedComponents: .date)
                // Keine pauschale Frist: Was gilt, steht im eigenen Vertrag.
                Label(T("claim.deadline"), systemImage: "calendar.badge.exclamationmark")
                    .font(theme.font(.subheadline, weight: .semibold))
                    .foregroundStyle(theme.accent)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 4)
            } footer: {
                Text(T("claim.steps"))
            }

            ForEach(rooms.filter { !$0.items.isEmpty }) { room in
                Section(room.name) {
                    ForEach(room.sortedItems) { item in
                        Button { toggle(item.id) } label: {
                            HStack(spacing: 12) {
                                Image(systemName: selected.contains(item.id) ? "checkmark.circle.fill" : "circle")
                                    .font(.title3)
                                    .foregroundStyle(selected.contains(item.id) ? theme.accent : .secondary)
                                ItemRow(item: item)
                            }
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(selected.contains(item.id) ? .isSelected : [])
                    }
                }
            }
        }
        .navigationTitle(T("claim.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(T("common.close")) { dismiss() }
            }
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 6) {
                if !chosenItems.isEmpty {
                    Text(T("claim.summary", "\(totals.itemCount)", totals.allText))
                        .font(theme.font(.footnote)).foregroundStyle(.secondary)
                    if let open = totals.openNote {
                        Text(open).font(theme.font(.footnote)).foregroundStyle(.orange)
                    }
                }
                Button(T("claim.create")) {
                    let sections = Export.sections(rooms: rooms, only: selected)
                    if let url = Export.writePDF(kind: .claim(date: date), sections: sections, check: nil) {
                        previewed = SharedFile(url: url)
                        badges.evaluate("exported", when: true)
                    }
                }
                .buttonStyle(.primary)
                .disabled(selected.isEmpty)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            .background(.bar)
        }
        .pdfPreview($previewed)
        .onAppear {
            // Nur für automatische Bildschirmfotos (`-openClaim YES`): drei Stücke aus dem Wohnzimmer als betroffen zeigen.
            if UserDefaults.standard.bool(forKey: "openClaim"), selected.isEmpty,
               let room = rooms.max(by: { $0.items.count < $1.items.count }) {
                selected = Set(room.sortedItems.prefix(3).map(\.id))
            }
        }
    }

    private func toggle(_ id: UUID) {
        Haptics.tick()
        if selected.contains(id) { selected.remove(id) } else { selected.insert(id) }
    }
}
