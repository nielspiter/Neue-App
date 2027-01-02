import SwiftUI
import MapKit
import PhotoCore

// Neue Gestaltung der Karte (`LookVariant.bold`): der Ring, in dem man den Wind antippt, und der Sitz, der am nächsten dran ist.

/// Lage des Rings zwischen Kopf und Blatt. Er steht etwas höher als die Mitte der freien Karte, damit unter ihm die Quellen frei bleiben; das Revier rückt mit.
struct WindAskLayout: Equatable {
    let center: CGPoint
    let outer: CGFloat
    let inner: CGFloat
    /// Der Teil der Karte, den die Kamera füllt.
    let free: CGSize

    /// Seitenrand der Karte, wie bei `safeAreaPadding`.
    static let side: CGFloat = 16
    /// Unter dem Ring bleibt eine ganze Zeile frei für Apples Zeichen und „Rechtliche Informationen“, auch auf dem kleinen iPhone.
    static let air: CGFloat = CreditRoom.least
    static let above: CGFloat = 4
    /// Kleiner wären die Felder zu schmal für den Daumen.
    static let smallest: CGFloat = 96
    /// So weit steht die Mitte des Rings über der Mitte der freien Karte.
    var lift: CGFloat { (Self.air - Self.above) / 2 }

    init(screen: CGSize, top: CGFloat, bottom: CGFloat) {
        let height = max(screen.height - top - bottom, 1)
        free = CGSize(width: max(screen.width - 2 * Self.side, 1), height: height)
        center = CGPoint(x: screen.width / 2, y: top + (height - Self.air + Self.above) / 2)
        let radius = max(min(screen.width / 2 - 18, (height - Self.air - Self.above) / 2), Self.smallest)
        outer = radius
        // Jedes Feld ist mindestens 44 breit.
        inner = radius - (radius >= 170 ? 50 : 46)
    }

    /// Bei sehr großer Schrift bleibt neben dem Blatt kein Platz für den Ring, auf dem kleinen iPhone schon bei großer nicht mehr.
    static func hasRoom(screen: CGSize, typeSize: DynamicTypeSize) -> Bool {
        guard screen.height > 0, !typeSize.isAccessibilitySize else { return false }
        return screen.height >= 700 || typeSize <= .xLarge
    }

    /// Ausschnitt, bei dem alle Punkte innen im Ring liegen.
    func region(around points: [Coord]) -> MKCoordinateRegion? {
        let lats = points.map(\.lat), lons = points.map(\.lon)
        guard let south = lats.min(), let north = lats.max(), let west = lons.min(), let east = lons.max() else { return nil }
        let lat = (south + north) / 2, lon = (west + east) / 2
        let narrow = max(cos(lat * .pi / 180), 0.01)
        // Mindestens etwa 200 m, falls die Punkte fast aufeinander liegen.
        let far = max(points.map { hypot($0.lat - lat, ($0.lon - lon) * narrow) }.max() ?? 0, 0.002)
        let perPoint = far / Double(inner * 0.9)
        let span = MKCoordinateSpan(latitudeDelta: perPoint * Double(free.height), longitudeDelta: perPoint * Double(free.width) / narrow)
        // Die Karte mittelt die freie Fläche; der Ring steht höher, also rückt die Kartenmitte um so viel nach Süden.
        let middle = lat - perPoint * Double(lift)
        return MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: middle, longitude: lon), span: span)
    }
}

/// Acht Felder rund um das Revier. Der Pfeil zeigt nach innen: Von dort kommt der Wind. Innen bleibt die Karte bedienbar.
struct WindAskRing: View {
    let layout: WindAskLayout
    let action: (WindDir) -> Void

    var body: some View {
        ZStack {
            RingBand(inner: layout.inner, outer: layout.outer)
                .fill(AppRecipe.page, style: FillStyle(eoFill: true))
                .shadow(color: .black.opacity(0.16), radius: 9, y: 2)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            ForEach(WindDir.allCases) { d in edge(d) }
            ForEach(WindDir.allCases) { d in field(d) }
        }
        .frame(width: 2 * layout.outer, height: 2 * layout.outer)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(T("map.wind.ask"))
    }

    /// Feine Linie zwischen zwei Feldern.
    private func edge(_ d: WindDir) -> some View {
        Capsule().fill(AppRecipe.ring)
            .frame(width: 1.5, height: layout.outer - layout.inner - 12)
            .offset(y: -(layout.outer + layout.inner) / 2)
            .rotationEffect(.degrees(d.degrees + 22.5))
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private func field(_ d: WindDir) -> some View {
        let letter = spot(d, layout.outer - 19), arrow = spot(d, layout.inner + 8)
        return Button {
            Haptics.tick()
            action(d)
        } label: {
            ZStack {
                Color.clear
                Text(d.title).font(.system(size: 20, weight: .semibold)).offset(x: letter.x, y: letter.y)
                Image(systemName: "chevron.down").font(.system(size: 13, weight: .bold))
                    .rotationEffect(.degrees(d.degrees))
                    .offset(x: arrow.x, y: arrow.y)
            }
            .foregroundStyle(AppRecipe.ink)
            .frame(width: 2 * layout.outer, height: 2 * layout.outer)
            .contentShape([.interaction, .accessibility], RoseField(bearing: d.degrees, inner: layout.inner, outer: layout.outer, gap: 0))
        }
        .buttonStyle(RingFieldStyle(field: RoseField(bearing: d.degrees, inner: layout.inner, outer: layout.outer)))
        .accessibilityLabel(d.longTitle)
    }

    private func spot(_ d: WindDir, _ far: CGFloat) -> CGPoint {
        WindArt.place(CGPoint(x: 1, y: 0), from: .zero, length: far, bearing: d.degrees)
    }
}

/// Gedrückt wird genau das berührte Feld grau.
private struct RingFieldStyle: ButtonStyle {
    let field: RoseField

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background { if configuration.isPressed { field.fill(AppRecipe.ring) } }
    }
}

private struct RingBand: Shape {
    let inner: CGFloat
    let outer: CGFloat

    func path(in rect: CGRect) -> Path {
        var p = Path()
        for r in [outer, inner] { p.addEllipse(in: CGRect(x: rect.midX - r, y: rect.midY - r, width: 2 * r, height: 2 * r)) }
        return p
    }
}

/// „Büchsenlicht bis 16:59 (Richtwert)“. `showsMark`: davor der gelbe Strich, außerhalb des Büchsenlichts dunkel.
struct LightWords: View {
    let light: Astro.LightStatus
    var showsMark = false

    private var isLight: Bool { if case .until = light { true } else { false } }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            if showsMark {
                Capsule().fill(isLight ? AppRecipe.yellow : AppRecipe.night).frame(width: 22, height: 8)
                    .alignmentGuide(.firstTextBaseline) { $0[.bottom] + 2 }
                    .accessibilityHidden(true)
            }
            Text(isLight ? light.line + " (" + T("sit.guide") + ")" : light.line).jk(16).monospacedDigit()
                .foregroundStyle(showsMark ? AppRecipe.ink : AppRecipe.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// „Am nächsten dran / Wiesenleiter / Knapp. Gut bei N und NO“. Mit `wind` sagt es in Worten, woher der Wind kommt und welchen der Sitz braucht:
/// „Wind aus Osten, Stärke 3 / Passt nicht. Braucht Wind aus N oder NO“.
struct NearestWords: View {
    let seat: Facility
    let outlook: SeatOutlook
    /// Der Wind, um den es geht; `nil` = ohne diese Zeile.
    var wind: WindSlot?
    /// Kleines iPhone: Passt der Sitz heute noch, steht nur ab wann, damit die Karte groß bleibt.
    var isSmall = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let big = typeSize.isAccessibilitySize
        let need: String? = wind == nil ? nil : SeatText.needsWind(seat.goodWinds)
        let isLater: Bool = outlook.nextGood != nil
        let plain = SeatText.nearest(outlook, good: seat.goodWinds)
        let words = (verdict: plain.verdict, note: isLater ? plain.note : need ?? plain.note)
        VStack(alignment: .leading, spacing: 1) {
            Text(T("map.nearest")).jk(15).foregroundStyle(wind == nil ? AppRecipe.muted : AppRecipe.caption)
            Text(seat.name).jk(20, .semibold).foregroundStyle(AppRecipe.ink)
            if let wind {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Image(systemName: "wind").accessibilityHidden(true)
                    Text(WindText.spoken(wind.direction, wind.strength))
                }
                .jk(16).foregroundStyle(AppRecipe.ink)
            }
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                if let symbol = outlook.fit.symbol { Image(systemName: symbol).foregroundStyle(AppRecipe.color(outlook.fit)).accessibilityHidden(true) }
                verdict(words)
            }
            .jk(big ? 17 : 16)
            if isLater, !isSmall, let need { Text(need).jk(16).foregroundStyle(AppRecipe.ink) }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    private func verdict(_ words: (verdict: String, note: String)) -> Text {
        let first = Text(words.verdict).fontWeight(.semibold).foregroundStyle(AppRecipe.color(outlook.fit))
        let second = Text(" " + words.note).foregroundStyle(AppRecipe.ink)
        return first + second
    }
}
