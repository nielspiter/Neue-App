import SwiftUI
import SwiftData
import PhotoCore

/// „Abholen“ (SOLL.md V2): Abholcode groß zum Vorzeigen, Ort, Frist mit Erinnerung, „Abgeholt“ mit einem Tipp.
struct PickupView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Shipment.createdAt, order: .reverse) private var shipments: [Shipment]
    @State private var selection: UUID?

    private var items: [Shipment] {
        shipments.filter(\.needsPickup)
            .sorted { ($0.pickupDeadline ?? .distantFuture) < ($1.pickupDeadline ?? .distantFuture) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    Headline(meta: items.isEmpty ? T("tab.pickup") : T("pickup.count", items.count), title: T("pickup.head"))
                    if items.isEmpty {
                        EmptyHint(symbol: "building.2", title: T("pickup.empty.title"), text: T("pickup.empty.text"))
                    }
                    ForEach(items) { s in
                        PickupCard(shipment: s) {
                            Haptics.success()
                            withAnimation { s.record(.delivered) }
                            try? context.save()
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 12)
            }
            .background(Palette.paper)
            .navigationDestination(for: UUID.self) { id in
                if let s = shipments.first(where: { $0.uuid == id }) { ShipmentDetailView(shipment: s) }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

/// Abholschein mit großem Code (gut lesbar bei Sonne), darunter „Abgeholt“ und Bearbeiten.
struct PickupCard: View {
    let shipment: Shipment
    let onPickedUp: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            PickupTicket(shipment: shipment, large: true)
                .accessibilityLabel(T("pickup.code") + " " + shipment.pickupCode.map { String($0) }.joined(separator: " "))
            HStack(spacing: 8) {
                Button(action: onPickedUp) {
                    Text(T("pickup.done")).frame(maxWidth: .infinity)
                }
                .buttonStyle(.primary)
                NavigationLink(value: shipment.uuid) {
                    Image(systemName: "square.and.pencil").font(.body.weight(.semibold))
                        .foregroundStyle(Palette.ink)
                        .frame(width: 52, height: 50)
                        .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.ink, lineWidth: Palette.rule))
                }
                .accessibilityLabel(T("pickup.edit"))
            }
        }
        .padding(.bottom, 8)
    }
}
