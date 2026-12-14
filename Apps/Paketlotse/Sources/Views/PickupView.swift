import SwiftUI
import SwiftData
import UIKit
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
    @State private var showFull = false

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button { showFull = true } label: { PickupTicket(shipment: shipment, large: true) }
                .buttonStyle(.plain)
                .accessibilityLabel(T("pickup.code") + " " + shipment.pickupCode.map { String($0) }.joined(separator: " "))
                .accessibilityHint(T("pickup.full.hint"))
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
        .fullScreenCover(isPresented: $showFull) {
            PickupFullscreen(shipment: shipment) {
                showFull = false
                onPickedUp()
            }
        }
    }
}

/// Vollbild zum Vorzeigen am Schalter oder an der Packstation: Code riesig, Bildschirm auf volle Helligkeit,
/// „Abgeholt“ direkt hier (Astra Runde 1, Punkt 4). Helligkeit wird beim Schließen zurückgesetzt.
struct PickupFullscreen: View {
    let shipment: Shipment
    let onPickedUp: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var previousBrightness: CGFloat?

    var body: some View {
        VStack(spacing: 18) {
            HStack {
                Spacer()
                Button(T("action.close")) { dismiss() }
                    .font(Typo.text(17, .semibold, .body))
                    .foregroundStyle(Palette.ink)
            }
            Spacer()
            Text(T(shipment.pickupPlace.titleKey)).font(Typo.label).foregroundStyle(Palette.muted)
            Text(shipment.pickupCode.isEmpty ? T("ticket.noCode") : shipment.pickupCode)
                .font(.system(size: 84, weight: .heavy, design: .monospaced))
                .foregroundStyle(Color.black)
                .lineLimit(1).minimumScaleFactor(0.3)
                .padding(.vertical, 24).padding(.horizontal, 12)
                .frame(maxWidth: .infinity)
                .background(Color.white, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Color.black, lineWidth: 2))
                .accessibilityLabel(T("pickup.code") + " " + shipment.pickupCode.map { String($0) }.joined(separator: " "))
            Text("\(shipment.displayTitle) · \(shipment.carrier.displayName)")
                .font(Typo.text(15, .medium, .subheadline)).foregroundStyle(Palette.muted)
            if !shipment.pickupAddress.isEmpty {
                Text(shipment.pickupAddress).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.center)
            }
            Spacer()
            Button {
                Haptics.success()
                onPickedUp()
            } label: {
                Text(T("pickup.done")).frame(maxWidth: .infinity)
            }
            .buttonStyle(.primary)
        }
        .padding(20)
        .background(Palette.paper.ignoresSafeArea())
        .onAppear {
            previousBrightness = UIScreen.main.brightness
            UIScreen.main.brightness = 1
        }
        .onDisappear {
            if let b = previousBrightness { UIScreen.main.brightness = b }
        }
    }
}
