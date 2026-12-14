import SwiftUI
import PhotoCore

/// Rundes Kürzel des Paketdienstes (eigene Farbe, kein Marken-Logo).
struct CarrierBadge: View {
    let carrier: Carrier
    var size: CGFloat = 40

    var body: some View {
        Text(carrier.initials)
            .font(.system(size: size * 0.34, weight: .heavy))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(Palette.hex(carrier.hue), in: RoundedRectangle(cornerRadius: size * 0.28, style: .continuous))
            .accessibilityLabel(carrier.displayName)
    }
}

/// Kleiner Stand-Hinweis mit Symbol.
struct StatusChip: View {
    let status: ShipmentStatus

    var color: Color {
        switch status {
        case .delivered: return Palette.good
        case .problem: return Palette.bad
        case .pickupReady, .outForDelivery: return Palette.signal
        default: return Palette.accent
        }
    }

    var body: some View {
        Label(T(status.titleKey), systemImage: status.symbol)
            .font(.caption.weight(.semibold))
            .foregroundStyle(color)
            .padding(.horizontal, 8).padding(.vertical, 4)
            .background(color.opacity(0.12), in: Capsule())
    }
}

/// Kachel einer Sendung in der Liste (Aufbau „tiles“, umrandet).
struct ShipmentTile: View {
    let shipment: Shipment

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            CarrierBadge(carrier: shipment.carrier)
            VStack(alignment: .leading, spacing: 4) {
                Text(shipment.displayTitle).font(.headline).foregroundStyle(.primary).lineLimit(1)
                Text("\(shipment.carrier.displayName) · \(shipment.number)")
                    .font(.caption.monospaced()).foregroundStyle(Palette.muted).lineLimit(1).truncationMode(.middle)
                HStack(spacing: 8) {
                    StatusChip(status: shipment.status)
                    if let e = shipment.expectedDate, shipment.isOpen, !shipment.needsPickup {
                        Text(T("list.expected", e.shortDay)).font(.caption).foregroundStyle(Palette.muted)
                    }
                    if shipment.needsPickup, let d = shipment.pickupDeadline {
                        Text(T("list.pickupBy", d.shortDay)).font(.caption.weight(.semibold)).foregroundStyle(Palette.signal)
                    }
                }
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Palette.muted)
        }
        .padding(14)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).stroke(Palette.line, lineWidth: 1))
        .accessibilityElement(children: .combine)
    }
}

/// Überschrift über einer Gruppe.
struct GroupHeader: View {
    let title: String
    var count: Int? = nil
    var tint: Color = Palette.muted

    var body: some View {
        HStack {
            Text(title.uppercased()).font(.caption.weight(.heavy)).foregroundStyle(tint).tracking(0.6)
            if let count { Text("\(count)").font(.caption.weight(.heavy)).foregroundStyle(Palette.muted) }
            Spacer()
        }
        .padding(.top, 10)
        .accessibilityAddTraits(.isHeader)
    }
}

/// Großer Titel oben links (Überschriften „heavy“).
struct ScreenTitle: View {
    let title: String
    var subtitle: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.largeTitle.weight(.heavy))
            if let subtitle { Text(subtitle).font(.subheadline).foregroundStyle(Palette.muted) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityAddTraits(.isHeader)
    }
}

/// Leerer Zustand mit Symbol, Satz und Knopf.
struct EmptyHint: View {
    let symbol: String
    let title: String
    let text: String
    var button: String? = nil
    var action: () -> Void = {}

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: symbol).font(.system(size: 44, weight: .semibold)).foregroundStyle(Palette.accent)
            Text(title).font(.title3.weight(.heavy)).multilineTextAlignment(.center)
            Text(text).font(.subheadline).foregroundStyle(Palette.muted).multilineTextAlignment(.center)
            if let button {
                Button(button, action: action).buttonStyle(.primary).padding(.top, 6)
            }
        }
        .padding(28)
        .frame(maxWidth: .infinity)
    }
}
