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
                .font(Typo.text(13, .medium))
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
            .font(Typo.text(13, .semibold))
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
            Text(dayText).font(Typo.text(13, .bold)).foregroundStyle(Palette.ink)
                .fixedSize()
                .frame(minWidth: gross ? 0 : 44, alignment: .leading)
            VStack(alignment: .leading, spacing: 3) {
                Text(shipment.displayTitle).font(Typo.text(16, .bold)).foregroundStyle(Palette.ink)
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
            Text(title).font(Typo.head(19)).foregroundStyle(tint == Palette.muted ? Palette.ink : tint)
            Spacer()
            if let count { Text("\(count)").font(Typo.value(15)).foregroundStyle(Palette.ink) }
        }
        .padding(.top, 10)
        .accessibilityAddTraits(.isHeader)
    }
}

/// Leerer Zustand: der noch unbeschriebene Abholschein, gestrichelt, mit einem Satz darauf und höchstens einem Knopf darunter.
struct EmptyHint: View {
    let text: String
    var button: String? = nil
    var action: () -> Void = {}

    private var edge: some ShapeStyle { Palette.slipEdge }
    private let dash = StrokeStyle(lineWidth: 1.5, lineCap: .round, dash: [5, 6])

    var body: some View {
        VStack(spacing: 14) {
            VStack(spacing: 0) {
                VStack(spacing: 22) {
                    Text(verbatim: "••• •••").font(.system(size: 52, weight: .bold, design: .rounded))
                        .foregroundStyle(edge).lineLimit(1).minimumScaleFactor(0.5).accessibilityHidden(true)
                    Text(text).font(Typo.text(17)).foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                }
                .padding(24)
                .frame(maxWidth: .infinity, minHeight: 300)
                .overlay(SlipPart(side: .top).stroke(edge, style: dash))
                Color.clear.frame(height: 64)
                    .overlay(SlipPart(side: .stub, closed: false).stroke(edge, style: dash))
            }
            if let button { Button(button, action: action).buttonStyle(PinkButtonStyle()) }
        }
        .padding(.top, 6)
    }
}

/// Zeile, deren Teile bei sehr großer Schrift untereinander stehen statt sich zu quetschen.
struct FlexRow<Content: View>: View {
    var alignment: VerticalAlignment = .center
    var spacing: CGFloat = 12
    @ViewBuilder let content: () -> Content
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
                                                  : AnyLayout(HStackLayout(alignment: alignment, spacing: spacing))
        layout(content).frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Eingabefeld mit gut lesbarem Platzhalter (der von iOS ist zu blass).
struct ClearField: View {
    let title: String
    @Binding var text: String
    var axis: Axis = .horizontal

    init(_ title: String, text: Binding<String>, axis: Axis = .horizontal) {
        self.title = title
        _text = text
        self.axis = axis
    }

    var body: some View { TextField(title, text: $text, prompt: Text(title).foregroundStyle(Palette.muted), axis: axis) }
}
