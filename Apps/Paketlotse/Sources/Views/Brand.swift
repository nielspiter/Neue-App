import SwiftUI
import PhotoCore

/// Schriften nach DESIGN_STANDARD.md: iOS-Systemschrift (SF Pro), Zahlen in SF Pro Rounded; Titel semibold, große Zahlen leicht.
/// Immer Apples Textstile: Nur sie wachsen in jeder Ansicht mit und beachten zugleich eine Obergrenze (`dynamicTypeSize`).
enum Typo {
    static func head(_ size: CGFloat) -> Font { .system(style(size), weight: .semibold) }

    static func text(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font { .system(style(size), weight: weight) }

    /// Wertziffern (Codes, Beträge, Tage): SF Pro Rounded, gleich breite Ziffern.
    static func value(_ size: CGFloat) -> Font { .system(style(size), design: .rounded, weight: .semibold).monospacedDigit() }

    static let label = text(13, .medium)

    /// Entwurfsgröße in pt → nächster Textstil (Standardgrößen 34, 28, 22, 20, 17, 16, 15, 13, 12).
    static func style(_ size: CGFloat) -> Font.TextStyle {
        switch size {
        case 31...: return .largeTitle
        case 25...: return .title
        case 21...: return .title2
        case 18.5...: return .title3
        case 16.5...: return .body
        case 15.5...: return .callout
        case 14...: return .subheadline
        case 12.5...: return .footnote
        default: return .caption
        }
    }
}

/// Kopf eines Hauptbildschirms: kleine Zeile (Datum oder Bereich) über einem Satz in großer Schrift.
/// Kein grauer Untertitel, keine Begrüßung.
struct Headline: View {
    let meta: String
    let title: String
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Bei sehr großer Schrift zählt der Satz; Datum und Anzahl stehen darunter ohnehin noch einmal.
            if !meta.isEmpty, !typeSize.isAccessibilitySize { Text(meta).font(Typo.text(15)).foregroundStyle(Palette.muted) }
            Text(title).font(Typo.head(32)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 22)
        .padding(.bottom, 6)  // Astra Runde 2: mehr Luft oben
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

/// Wochenstreifen: sieben Tage mit Datum, je erwarteter Sendung ein kleiner Würfel. Tippen springt zur Zeile.
struct ArrivalBand: View {
    let shipments: [Shipment]
    var calendar: Calendar = .current
    var now: Date = .now
    let onTap: (Shipment) -> Void

    private var days: [Date] {
        let start = calendar.startOfDay(for: now)
        return (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: start) }
    }

    static func items(_ shipments: [Shipment], on day: Date, calendar: Calendar = .current) -> [Shipment] {
        shipments.filter { s in s.expectedDate.map { calendar.isDate($0, inSameDayAs: day) } ?? false }
    }

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(Array(days.enumerated()), id: \.offset) { i, day in
                let list = Self.items(shipments, on: day, calendar: calendar)
                Button { if let first = list.first { onTap(first) } } label: { DayColumn(day: day, today: i == 0, count: list.count) }
                    .buttonStyle(.plain)
                    // Nicht `disabled`: Das macht Tag und Datum zu blass zum Lesen.
                    .allowsHitTesting(!list.isEmpty)
                    .accessibilityLabel(day.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(AppLang.locale)))
                    .accessibilityValue("\(list.count)")
            }
        }
        .frame(minHeight: 64)
        // Sieben Spalten: größer als das passt kein Datum mehr hinein, die Liste darunter wächst voll mit.
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }

    private struct DayColumn: View {
        let day: Date
        let today: Bool
        let count: Int
        // Wächst mit, aber nur bis zur Obergrenze des Streifens (`Typo` kennt diese Grenze nicht).
        @ScaledMetric(relativeTo: .caption) private var small: CGFloat = 13
        @ScaledMetric(relativeTo: .headline) private var number: CGFloat = 17

        var body: some View {
        VStack(spacing: 3) {
            Text(day.formatted(.dateTime.weekday(.short).locale(AppLang.locale)))
                .font(.system(size: small)).foregroundStyle(today ? Palette.accent : Palette.muted)
            Text(day.formatted(.dateTime.day().locale(AppLang.locale)).filter(\.isNumber))
                .font(.system(size: number, weight: .semibold, design: .rounded)).foregroundStyle(today ? Palette.accent : Palette.ink)
            HStack(spacing: 3) {
                ForEach(0..<min(count, 3), id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 3, style: .continuous).fill(today ? Palette.accent : Palette.later).frame(width: 12, height: 12)
                }
            }
            .frame(height: 12)
        }
        .lineLimit(1)
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
        }
    }
}

/// Abholschein (Markenzeichen 2): auf dem Start und im Detail, mit Code, Lochlinie und Frist.
struct PickupTicket: View {
    let shipment: Shipment
    /// Im Detail: größerer Code, ohne den Namen, der schon als Titel darüber steht.
    var large = false
    var torn = false
    @Environment(\.dynamicTypeSize) private var typeSize

    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        SlipFrame(holes: shipment.pickupHoles(), torn: torn) {
            VStack(alignment: .leading, spacing: large ? 8 : 4) {
                if !big { place.foregroundStyle(Palette.muted) }
                Text(shipment.pickupCode.isEmpty ? T("ticket.noCode") : shipment.pickupCode)
                    .font(big || large ? Font.system(size: big ? 64 : 44, weight: .bold, design: .rounded).monospacedDigit() : Typo.value(34))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1).minimumScaleFactor(0.4)
                if !big, !large { name }
            }
            .padding(.horizontal, large ? 20 : 16).padding(.top, 16).padding(.bottom, 18)
        } stub: {
            VStack(alignment: .leading, spacing: 8) {
                Text(shipment.deadlineLine(stacked: big)).font(Typo.text(large ? 17 : 15, .semibold)).foregroundStyle(Palette.ink)
                if big {
                    place.foregroundStyle(Palette.ink)
                    if !large { name }
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .padding(.horizontal, large ? 20 : 16).padding(.top, 16).padding(.bottom, 14)
        }
        .accessibilityElement(children: .combine)
    }

    private var place: some View {
        Text(shipment.placeText).font(Typo.text(15)).fixedSize(horizontal: false, vertical: true)
    }

    private var name: some View {
        // In sehr großer Schrift ohne den Dienst, sonst stünde er allein in einer Zeile.
        Text(big ? shipment.displayTitle : "\(shipment.displayTitle) · \(shipment.carrier.displayName)")
            .font(Typo.text(15)).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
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

/// Stationen von „Eingetragen“ bis „Da“ als Quadrate auf einer Linie (Sendungs-Bildschirm).
struct RouteStations: View {
    let status: ShipmentStatus
    /// Ohne Wort, wenn der Stand schon groß darüber steht.
    var labelled = true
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
                    if labelled { Text(i == n - 1 ? (status == .pickupReady || status == .outForDelivery ? T(status.titleKey) : T(keys[i])) : " ").font(Typo.text(12, .semibold)).foregroundStyle(Palette.accent)
                        .multilineTextAlignment(.center).lineLimit(2).minimumScaleFactor(0.7) }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T(status.titleKey))
    }
}
