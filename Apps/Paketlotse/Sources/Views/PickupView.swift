import SwiftUI
import SwiftData
import PhotoCore

/// „Abholen“ (SOLL.md V2): der Abholschein füllt den Schirm, der Code ist aus einem Meter lesbar, darunter nur „Abgeholt“.
struct PickupView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Shipment.createdAt, order: .reverse) private var shipments: [Shipment]

    private var items: [Shipment] {
        shipments.filter(\.needsPickup)
            .sorted { ($0.pickupDeadline ?? .distantFuture) < ($1.pickupDeadline ?? .distantFuture) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    if items.isEmpty {
                        Headline(meta: "", title: T("pickup.empty.title"))
                        EmptyHint(text: T("pickup.empty.text"))
                    } else {
                        Headline(meta: items.count == 1 ? T("pickup.count.one") : T("pickup.count", items.count), title: T("pickup.head"))
                    }
                    ForEach(items) { s in
                        PickupCard(shipment: s) {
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
            .modifier(BrightWhileVisible(active: !items.isEmpty))
        }
    }
}

/// Ein Schein mit seinem Knopf. „Abgeholt“ reißt den Abschnitt ab, erst danach wandert die Sendung ins Archiv.
struct PickupCard: View {
    let shipment: Shipment
    let onPickedUp: () -> Void
    @State private var torn = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(spacing: 12) {
            PickupSlip(place: shipment.placeText, code: shipment.pickupCode.isEmpty ? T("ticket.noCode") : shipment.pickupCode,
                       title: typeSize.isAccessibilitySize ? shipment.displayTitle : "\(shipment.displayTitle) · \(shipment.carrier.displayName)",
                       stub: shipment.deadlineLine(stacked: typeSize.isAccessibilitySize), holes: shipment.pickupHoles(), torn: torn)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(shipment.displayTitle + ", " + shipment.placeLine)
                .accessibilityValue(T("pickup.code") + " " + shipment.pickupCode.map { String($0) }.joined(separator: " ") + ", " + shipment.deadlineLine())
                .zIndex(1)
            Button(T("pickup.done")) {
                Haptics.success()
                withAnimation(.easeIn(duration: 0.35)) { torn = true }
                Task { @MainActor in
                    try? await Task.sleep(nanoseconds: 370_000_000)
                    onPickedUp()
                }
            }
            .buttonStyle(PinkButtonStyle())
            .disabled(torn)
            .accessibilityIdentifier("pickedUp")
            NavigationLink(value: shipment.uuid) {
                Text(T("pickup.edit")).font(Typo.text(15, .semibold)).foregroundStyle(Palette.accent).frame(minHeight: 44)
            }
        }
        .padding(.bottom, 16)
    }
}

extension Shipment {
    /// Ort einmal genannt: „Packstation 127, Lindenstraße 4“ statt „Packstation · Packstation 127 …“.
    var placeLine: String {
        let place = T(pickupPlace.titleKey), address = pickupAddress.trimmingCharacters(in: .whitespaces)
        if address.isEmpty { return place }
        // „Packstation 127“ nennt den Ort schon, auch wenn die App ihn anders übersetzt („Packstation (paczkomat)“).
        let named = address.localizedCaseInsensitiveContains(place)
            || (pickupPlace == .packstation && address.localizedCaseInsensitiveContains("Packstation"))
        return named ? address : place + " · " + address
    }

    /// Zum Anzeigen: Die Hausnummer bleibt bei der Straße („Lindenstraße 4“ bricht nie vor der 4).
    var placeText: String { placeLine.replacingOccurrences(of: " (?=[0-9])", with: "\u{00A0}", options: .regularExpression) }

    /// „Noch 6 Tage · bis Mo., 28. Dez.“, bei sehr großer Schrift in zwei Zeilen ohne den Punkt.
    func deadlineLine(stacked: Bool = false) -> String {
        guard let d = pickupDeadline else { return T("slip.noDeadline") }
        let days = Ledger.daysUntil(d)
        if days < 0 { return T("pickup.overdue", d.shortDay) }
        let rest = days == 0 ? T("slip.today") : days == 1 ? T("slip.day") : T("slip.days", days)
        return rest + (stacked ? "\n" : " · ") + T("ticket.until", d.shortDay)
    }
}
