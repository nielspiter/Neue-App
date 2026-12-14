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
                    ScreenTitle(title: T("tab.pickup"),
                                subtitle: items.isEmpty ? nil : T("pickup.count", items.count))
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

/// Karte mit großem Code, gut lesbar auch bei Sonne (hoher Kontrast, Ziffern in Blöcken).
struct PickupCard: View {
    let shipment: Shipment
    let onPickedUp: () -> Void

    private var daysLeft: Int? { shipment.pickupDeadline.map { Ledger.daysUntil($0) } }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                CarrierBadge(carrier: shipment.carrier, size: 32)
                Text(shipment.displayTitle).font(.headline).lineLimit(1)
                Spacer()
                NavigationLink(value: shipment.uuid) {
                    Image(systemName: "square.and.pencil").font(.body.weight(.semibold))
                }
                .accessibilityLabel(T("pickup.edit"))
            }

            VStack(spacing: 4) {
                Text(T("pickup.code")).font(.caption.weight(.heavy)).foregroundStyle(Palette.muted)
                Text(shipment.pickupCode.isEmpty ? "—" : shipment.pickupCode)
                    .font(.system(size: 46, weight: .heavy, design: .monospaced))
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                    .textSelection(.enabled)
                    .accessibilityLabel(T("pickup.code") + " " + shipment.pickupCode.map { String($0) }.joined(separator: " "))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color(uiColor: .systemBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Palette.signal, lineWidth: 2))

            Label {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T(shipment.pickupPlace.titleKey)).font(.subheadline.weight(.semibold))
                    if !shipment.pickupAddress.isEmpty { Text(shipment.pickupAddress).font(.subheadline).foregroundStyle(Palette.muted) }
                }
            } icon: {
                Image(systemName: shipment.pickupPlace.symbol).foregroundStyle(Palette.accent)
            }

            if let d = shipment.pickupDeadline, let left = daysLeft {
                Label(left < 0 ? T("pickup.overdue", d.shortDay) : T("pickup.until", d.shortDay, left),
                      systemImage: "clock")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(left <= 2 ? Palette.signal : Color.primary)
            }

            Button(action: onPickedUp) {
                Label(T("pickup.done"), systemImage: "checkmark").frame(maxWidth: .infinity)
            }
            .buttonStyle(.primary)
        }
        .padding(16)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Palette.line, lineWidth: 1))
    }
}
