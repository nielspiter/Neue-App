import SwiftUI
import PhotoCore

/// Rundes Kürzel des Paketdienstes (eigene Farbe, kein Marken-Logo).
struct CarrierBadge: View {
    let carrier: Carrier
    var size: CGFloat = 40

    var body: some View {
        // Kleiner Farbpunkt des Dienstes + Name (kein fremdes Logo; Blindtest „Leicht“ Nr. 5).
        HStack(spacing: 5) {
            Circle().fill(Palette.hex(carrier.hue)).frame(width: 8, height: 8)
            Text(carrier.displayName)
                .font(Typo.text(13, .medium, .footnote))
                .foregroundStyle(Palette.muted)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(carrier.displayName)
    }
}

/// Kleiner Stand-Hinweis mit Symbol.
struct StatusChip: View {
    let status: ShipmentStatus

    var color: Color {
        switch status {
        case .delivered: return Palette.good
        case .problem, .attempted, .delayed: return Palette.bad
        case .pickupReady, .outForDelivery: return Palette.signal
        default: return Palette.accent
        }
    }

    var body: some View {
        Text(T(status.titleKey))
            .font(Typo.text(13, .semibold, .footnote))
            .foregroundStyle(color)
    }
}

/// Zeile einer Sendung (Tabelle statt Karte): Tag der Ankunft links, Name und klarer Stand, Kürzel des Dienstes.
struct ShipmentTile: View {
    let shipment: Shipment

    private var dayText: String {
        if shipment.needsPickup { return T("row.pickup") }
        guard let e = shipment.expectedDate, shipment.isOpen else { return "–" }
        return e.formatted(.dateTime.weekday(.short).locale(AppLang.locale))
    }

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let gross = typeSize.isAccessibilitySize
        let zeile = gross ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(alignment: .center, spacing: 12))
        zeile {
            Text(dayText).font(Typo.text(13, .bold, .footnote)).foregroundStyle(Palette.ink)
                .fixedSize()
                .frame(minWidth: gross ? 0 : 40, alignment: .leading)
            VStack(alignment: .leading, spacing: 3) {
                Text(shipment.displayTitle).font(Typo.text(16, .bold, .headline)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                StatusChip(status: shipment.status)
            }
            if !gross { Spacer(minLength: 0) }
            CarrierBadge(carrier: shipment.carrier, size: 40)
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
        .contentShape(Rectangle())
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
            Text(title).font(Typo.head(19, .title3)).foregroundStyle(tint == Palette.muted ? Palette.ink : tint)
            Spacer()
            if let count { Text("\(count)").font(Typo.value(15, .headline)).foregroundStyle(Palette.ink) }
        }
        .padding(.top, 10)
        .accessibilityAddTraits(.isHeader)
    }
}

/// Leerer Zustand als Zettel mit gestricheltem Rand, linksbündig (kein zentriertes Symbol-Satz-Knopf-Muster).
struct EmptyHint: View {
    let symbol: String
    let title: String
    let text: String
    var button: String? = nil
    var action: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(Typo.head(22, .title2)).foregroundStyle(Palette.ink)
            Text(text).font(Typo.text(15)).foregroundStyle(Palette.ink.opacity(0.85))
            if let button {
                Button(button, action: action).buttonStyle(PinkButtonStyle()).padding(.top, 4)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous)
            .stroke(Palette.frame, lineWidth: 1))
    }
}
