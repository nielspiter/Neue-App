import SwiftUI
import PhotoCore

/// Schriften nach DESIGN_STANDARD.md: iOS-Systemschrift (SF Pro), Zahlen in SF Pro Rounded; Titel semibold, große Zahlen leicht.
/// Die Grundgröße wächst mit der Textgröße des iPhones mit (UIFontMetrics der passenden Textrolle).
enum Typo {
    static func head(_ size: CGFloat, _ style: Font.TextStyle = .largeTitle) -> Font {
        make(size, .semibold, style, rounded: false)
    }

    static func text(_ size: CGFloat, _ weight: Font.Weight = .regular, _ style: Font.TextStyle = .body) -> Font {
        make(size, weight, style, rounded: false)
    }

    /// Wertziffern (Codes, Beträge, Tage): SF Pro Rounded, gleich breite Ziffern; große Zahlen leicht.
    static func value(_ size: CGFloat, _ style: Font.TextStyle = .title) -> Font {
        make(size, size >= 40 ? .regular : .semibold, style, rounded: true).monospacedDigit()
    }

    static let label = text(14, .medium, .footnote)

    private static func make(_ size: CGFloat, _ weight: Font.Weight, _ style: Font.TextStyle, rounded: Bool) -> Font {
        var font = UIFont.systemFont(ofSize: size, weight: uiWeight(weight))
        if rounded, let d = font.fontDescriptor.withDesign(.rounded) { font = UIFont(descriptor: d, size: size) }
        return Font(UIFontMetrics(forTextStyle: uiStyle(style)).scaledFont(for: font))
    }

    private static func uiWeight(_ w: Font.Weight) -> UIFont.Weight {
        switch w {
        case .ultraLight: return .ultraLight
        case .thin: return .thin
        case .light: return .light
        case .medium: return .medium
        case .semibold: return .semibold
        case .bold: return .bold
        case .heavy: return .heavy
        case .black: return .black
        default: return .regular
        }
    }

    private static func uiStyle(_ s: Font.TextStyle) -> UIFont.TextStyle {
        switch s {
        case .largeTitle: return .largeTitle
        case .title: return .title1
        case .title2: return .title2
        case .title3: return .title3
        case .headline: return .headline
        case .subheadline: return .subheadline
        case .callout: return .callout
        case .footnote: return .footnote
        case .caption: return .caption1
        case .caption2: return .caption2
        default: return .body
        }
    }
}

/// Kopf eines Hauptbildschirms: kleine Zeile (Datum oder Bereich) über einem Satz in großer Schrift.
/// Kein grauer Untertitel, keine Begrüßung.
struct Headline: View {
    let meta: String
    let title: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(meta).font(Typo.label).foregroundStyle(Palette.muted)
            Text(title).font(Typo.head(32)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 6)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

/// Wochen-Ankunftsband (Markenzeichen 1): sieben Tagesspalten, jedes erwartete Paket als kleines Etikett an seinem Tag.
/// Bei großer Schrift oder vielen Paketen zeigt eine Spalte nur noch die Zahl.
struct ArrivalBand: View {
    let shipments: [Shipment]
    var calendar: Calendar = .current
    var now: Date = .now
    @Environment(\.dynamicTypeSize) private var typeSize

    private var days: [Date] {
        let start = calendar.startOfDay(for: now)
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    }

    private func items(on day: Date) -> [Shipment] {
        shipments.filter { s in
            guard let e = s.expectedDate else { return false }
            return calendar.isDate(e, inSameDayAs: day)
        }
    }

    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(days.enumerated()), id: \.offset) { i, day in
                column(day, today: i == 0)
                if i < 6 { Rectangle().fill(Palette.line).frame(width: 1) }
            }
        }
        .frame(minHeight: 104)
        .background(Palette.paper)
        .clipShape(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.frame, lineWidth: 1))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(T("band.a11y", shipments.filter { $0.expectedDate != nil }.count))
    }

    private func column(_ day: Date, today: Bool) -> some View {
        let list = items(on: day)
        let compact = typeSize.isAccessibilitySize || list.count > 3
        return VStack(spacing: 4) {
            Text(day.formatted(.dateTime.weekday(.abbreviated)))
                .font(Typo.text(12, .semibold, .caption))
                .foregroundStyle(today ? Palette.accent : Palette.muted)
                .lineLimit(1).minimumScaleFactor(0.6)
            if compact {
                if !list.isEmpty {
                    Text("\(list.count)").font(Typo.value(20)).foregroundStyle(today ? Palette.onAccent : Palette.accent)
                }
            } else {
                ForEach(list) { s in
                    Text(s.displayTitle)
                        .font(Typo.text(12, .semibold, .caption))
                        .lineLimit(1).truncationMode(.tail)
                        .padding(.horizontal, 3).padding(.vertical, 4)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .foregroundStyle(today ? Palette.onAccent : Palette.ink)
                        .background(today ? Palette.accent : Palette.tint, in: RoundedRectangle(cornerRadius: 5))
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.vertical, 6).padding(.horizontal, 3)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(today ? Palette.tint : Color.clear)
    }
}

/// Abholschein (Markenzeichen 2): großer Code links, abtrennbarer Abschnitt rechts mit den Tagen bis zur Frist.
struct PickupTicket: View {
    let shipment: Shipment
    var large = false

    private var daysLeft: Int? { shipment.pickupDeadline.map { Ledger.daysUntil($0) } }

    var body: some View {
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                Text(placeLine).font(Typo.label).foregroundStyle(Palette.ink.opacity(0.8)).lineLimit(2)
                Text(shipment.pickupCode.isEmpty ? T("ticket.noCode") : shipment.pickupCode)
                    .font(Typo.value(large ? 36 : 30)).foregroundStyle(Palette.ink)
                    .lineLimit(1).minimumScaleFactor(0.5)
                    .textSelection(.enabled)
                Text("\(shipment.displayTitle) · \(shipment.carrier.displayName)")
                    .font(Typo.text(13, .medium, .footnote)).foregroundStyle(Palette.muted).lineLimit(1)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            Rectangle().fill(Color.clear).frame(width: 1)
                .overlay(Rectangle().stroke(Palette.frame, lineWidth: 1))
            VStack(spacing: 2) {
                if let d = daysLeft {
                    Text("\(max(d, 0))").font(Typo.value(30)).foregroundStyle(d <= 3 ? Palette.signal : Palette.ink)
                    Text(T("ticket.daysLeft")).font(Typo.text(11.5, .semibold, .caption))
                        .foregroundStyle(d <= 3 ? Palette.signal : Palette.ink)
                        .multilineTextAlignment(.center).lineLimit(2).minimumScaleFactor(0.7)
                    if let date = shipment.pickupDeadline {
                        Text(T("ticket.until", date.shortDay)).font(Typo.text(12.5, .medium, .caption))
                            .foregroundStyle(Palette.muted)
                            .multilineTextAlignment(.center).lineLimit(2).minimumScaleFactor(0.7)
                    }
                } else {
                    Text("–").font(Typo.value(30)).foregroundStyle(Palette.muted)
                }
            }
            .frame(width: 88)
            .padding(.vertical, 10)
        }
        .background(Palette.card, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.frame, lineWidth: 1))
        .accessibilityElement(children: .combine)
    }

    private var placeLine: String {
        let place = T(shipment.pickupPlace.titleKey)
        return shipment.pickupAddress.isEmpty ? place : "\(place) · \(shipment.pickupAddress)"
    }
}

/// Stationen-Strich statt Fortschrittsring: fünf Abschnitte vom Eintragen bis „da“.
struct StationStrip: View {
    let status: ShipmentStatus

    static func stage(_ s: ShipmentStatus) -> Int {
        switch s {
        case .added: return 1
        case .inTransit, .problem, .delayed: return 2
        case .attempted: return 4
        case .outForDelivery, .pickupReady: return 4
        case .delivered: return 5
        }
    }

    var body: some View {
        let n = Self.stage(status)
        HStack(spacing: 3) {
            ForEach(0..<5, id: \.self) { i in
                Rectangle().fill(i < n ? (status.isException ? Palette.bad : Palette.accent) : Palette.line).frame(height: 5)
            }
        }
        .accessibilityHidden(true)
    }
}

/// Frist-Lineal für Rücksendungen: Teilstriche je Tag, gefüllt bis heute, rote Marke „noch n Tage“.
struct DeadlineRuler: View {
    let start: Date
    let end: Date
    var now: Date = .now

    var body: some View {
        let total = max(1, Ledger.daysUntil(end, from: start))
        let left = Ledger.daysUntil(end, from: now)
        let done = min(1, max(0, Double(total - left) / Double(total)))
        VStack(spacing: 3) {
            GeometryReader { geo in
                let x = geo.size.width * done
                ZStack(alignment: .bottomLeading) {
                    Path { p in
                        let step = geo.size.width / CGFloat(total)
                        for i in 0...total {
                            let px = CGFloat(i) * step
                            p.move(to: CGPoint(x: px, y: geo.size.height))
                            p.addLine(to: CGPoint(x: px, y: geo.size.height - 8))
                        }
                    }
                    .stroke(Palette.ink.opacity(0.7), lineWidth: 1)
                    Rectangle().fill(Palette.tint).frame(width: x, height: 8)
                    Rectangle().fill(Palette.frame).frame(height: 1)
                    Rectangle().fill(Palette.signal).frame(width: 2, height: geo.size.height).offset(x: x)
                }
            }
            .frame(height: 26)
            HStack {
                Text(T("ruler.left", max(left, 0))).font(Typo.text(12, .bold, .caption)).foregroundStyle(Palette.signal)
                Spacer()
                Text(T("ruler.total", total)).font(Typo.text(12, .medium, .caption)).foregroundStyle(Palette.ink.opacity(0.8))
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("ruler.left", max(left, 0)))
    }
}

/// Stationen von „Eingetragen“ bis „Da“ als Quadrate auf einer Linie (Sendungs-Bildschirm).
struct RouteStations: View {
    let status: ShipmentStatus
    private let keys = ["route.added", "route.transit", "route.depot", "route.out", "route.done"]

    var body: some View {
        let n = StationStrip.stage(status)
        HStack(alignment: .top, spacing: 0) {
            ForEach(0..<5, id: \.self) { i in
                VStack(spacing: 6) {
                    HStack(spacing: 0) {
                        Rectangle().fill(i == 0 ? Color.clear : (i < n ? Palette.accent : Palette.line)).frame(height: 2)
                        Rectangle().fill(i < n ? Palette.accent : Palette.paper).frame(width: 14, height: 14)
                            .overlay(Rectangle().stroke(i < n ? Palette.accent : Palette.muted, lineWidth: 1))
                        Rectangle().fill(i == 4 ? Color.clear : (i + 1 < n ? Palette.accent : Palette.line)).frame(height: 2)
                    }
                    .frame(height: 14)
                    // Nur die aktuelle Station beschriftet (Blindtest „Leicht“ Nr. 1: lange Wörter in 8 Sprachen).
                    Text(i == n - 1 ? T(keys[i]) : " ").font(Typo.text(12, .semibold, .caption)).foregroundStyle(Palette.accent)
                        .multilineTextAlignment(.center).lineLimit(2).minimumScaleFactor(0.7)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T(status.titleKey))
    }
}
