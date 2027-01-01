import SwiftUI
import UIKit
import PhotoCore

/// Neue Gestaltung der Garage nach dem Rundgang: links das Auto, daneben das Foto des wichtigsten Schadens. Eine rote Linie führt vom
/// Bauteil zur eingekreisten Stelle, unten im Foto steht der Name. Liegt der Schaden links am Auto, tauschen Auto und Foto die Seite.
struct DamageHero: View {
    let finding: Finding
    let paint: CarPaint?
    let form: CarForm
    /// Alle Funde am Auto, der wichtigste zuerst; bei mehreren tragen die Punkte dieselben Nummern wie das Schild und die Zeilen darunter.
    let items: [LensItem]
    let image: UIImage?
    let height: CGFloat
    let onTap: () -> Void

    /// Höhe des roten Schilds; danach richtet sich, wo Platz für den Ring ist.
    @State private var tag: CGFloat = 58
    @ScaledMetric(relativeTo: .subheadline) private var wordSize: CGFloat = 15

    /// „Unsicher · und 2 weitere“
    static func detail(_ finding: Finding, others: Int) -> String? {
        let more: String? = others > 0 ? T("garage.more", others) : nil
        let parts: [String] = [finding.listDoubt, more].compactMap { $0 }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }

    /// So viele weitere Funde nennt das Schild mit Nummer.
    static func named(others: Int) -> Int { min(max(0, others), 2) }

    private var isNumbered: Bool { items.count > 1 }
    private var named: [LensItem] { Array(items.dropFirst().prefix(Self.named(others: items.count - 1))) }
    /// Was nicht mit Nummer genannt ist, bleibt als Zahl stehen.
    private var detail: String? { Self.detail(finding, others: items.count - 1 - named.count) }

    var body: some View {
        Button {
            Haptics.tick()
            onTap()
        } label: {
            GeometryReader { proxy in
                picture(DamageLayout(area: proxy.size, map: items.first?.map ?? finding.station.mapPoint))
            }
            .frame(height: height)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(([finding.title] + named.map(\.name) + [detail]).compactMap { $0 }.joined(separator: ", "))
    }

    private func picture(_ layout: DamageLayout) -> some View {
        let target: DamageLayout.Target = layout.target(image: image?.size, spot: finding.spot, tag: tag)
        return ZStack(alignment: .topLeading) {
            CarPicture(paint: paint, form: form, height: layout.carHeight)
                .position(layout.car)
            photo(layout, target)
                .frame(width: layout.panel.width, height: layout.panel.height)
                .overlay(alignment: .bottom) { label(layout.panel.width) }
                .clipShape(shape(layout.isMirrored))
                .offset(x: layout.panel.minX, y: layout.panel.minY)
            ForEach(Array(items.enumerated().dropFirst()), id: \.element.id) { index, item in
                FindingNumber(number: index + 1).position(layout.point(item.map))
            }
            pointer(layout, target)
        }
        .frame(width: layout.area.width, height: layout.area.height, alignment: .topLeading)
    }

    /// Das Foto läuft am Bildschirmrand aus, rund ist nur die Seite zum Auto.
    private func shape(_ isMirrored: Bool) -> UnevenRoundedRectangle {
        let left: CGFloat = isMirrored ? 0 : 20
        let right: CGFloat = isMirrored ? 20 : 0
        return UnevenRoundedRectangle(topLeadingRadius: left, bottomLeadingRadius: left, bottomTrailingRadius: right,
                                      topTrailingRadius: right, style: .continuous)
    }

    /// Ohne Foto steht dort die Zeichnung der Stelle.
    @ViewBuilder
    private func photo(_ layout: DamageLayout, _ target: DamageLayout.Target) -> some View {
        ZStack(alignment: .topLeading) {
            Lupe.soft
            if let image {
                SmallPhoto(image: image, pixels: 1200)
                    .frame(width: target.photo.width, height: target.photo.height)
                    .offset(x: target.photo.minX, y: target.photo.minY)
            } else {
                StationSketch(station: finding.station, paint: paint, form: form)
                    .frame(width: layout.panel.width, height: max(1, layout.panel.height - tag))
            }
        }
        .frame(width: layout.panel.width, height: layout.panel.height, alignment: .topLeading)
    }

    private func label(_ width: CGFloat) -> some View {
        let size: CGFloat = Self.wordSize(finding.title, width: width - 28, largest: wordSize)
        return VStack(alignment: .leading, spacing: 3) {
            Text(finding.title).font(.system(size: size, weight: .semibold)).lineLimit(5)
            if !named.isEmpty {
                // Am liebsten in einer Zeile: So bleibt auch im niedrigen Bild Platz für den Ring.
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 12) { others(width - 28) }.fixedSize()
                    VStack(alignment: .leading, spacing: 2) { others(width - 28) }
                }
            }
            if let detail { Text(detail).font(.system(size: min(size, 13))) }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .foregroundStyle(Lupe.onAc)
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .frame(width: width, alignment: .leading)
        .background(Lupe.warn)
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { tag = $0 }
    }

    private func others(_ width: CGFloat) -> some View {
        ForEach(Array(named.enumerated()), id: \.element.id) { index, item in other(index + 2, item.name, width: width) }
    }

    /// „2 Delle“: dieselbe Nummer wie am Auto, in einem hellen Kreis.
    private func other(_ number: Int, _ name: String, width: CGFloat) -> some View {
        HStack(spacing: 6) {
            Image(systemName: "\(number).circle.fill").font(.system(size: 15, weight: .semibold))
            Text(name).font(.system(size: Self.wordSize(name, width: width - 24, largest: 14), weight: .medium)).lineLimit(2)
        }
    }

    /// So groß, dass auch das längste Wort mit 6 Prozent Luft in eine Zeile passt: Kein Wort bricht im Wort.
    static func wordSize(_ text: String, width: CGFloat, largest: CGFloat) -> CGFloat {
        let words: [String] = text.split { $0 == " " || $0 == "-" }.map(String.init)
        let smallest: CGFloat = 9
        var size: CGFloat = largest
        while size > smallest {
            let font = UIFont.systemFont(ofSize: size, weight: .semibold)
            let widths: [CGFloat] = words.map { ($0 as NSString).size(withAttributes: [.font: font]).width }
            let longest: CGFloat = widths.max() ?? 0
            if longest * 1.06 <= width { return size }
            size -= 1
        }
        return smallest
    }

    private func dot(_ size: CGFloat) -> some View {
        Circle().fill(Lupe.pin).padding(2).background(Color.white, in: Circle()).frame(width: size, height: size)
    }

    /// Weiß unterlegt: So bleibt die Linie auf jedem Lack und jedem Foto zu sehen.
    @ViewBuilder
    private func pointer(_ layout: DamageLayout, _ target: DamageLayout.Target) -> some View {
        let line = Path { path in
            path.move(to: layout.dot)
            path.addLine(to: target.end)
        }
        line.stroke(Color.white, style: StrokeStyle(lineWidth: 6, lineCap: .round))
        if let ring = target.ring {
            Circle().stroke(Color.white, lineWidth: 6.5)
                .frame(width: DamageLayout.ring, height: DamageLayout.ring)
                .position(ring)
        }
        line.stroke(Lupe.pin, style: StrokeStyle(lineWidth: 3, lineCap: .round))
        if let ring = target.ring {
            Circle().stroke(Lupe.pin, lineWidth: 3)
                .frame(width: DamageLayout.ring, height: DamageLayout.ring)
                .position(ring)
        }
        if isNumbered {
            FindingNumber(number: 1).position(layout.dot)
        } else {
            dot(18).position(layout.dot)
        }
    }
}

/// Nummer eines Funds, am Auto und vor seiner Zeile gleich: So ist jeder Punkt benannt.
struct FindingNumber: View {
    let number: Int

    var body: some View {
        Text(String(number))
            .font(.system(size: 13, weight: .bold).monospacedDigit())
            .foregroundStyle(Lupe.onAc)
            .frame(width: 21, height: 21)
            .background(Lupe.warn, in: Circle())
            .padding(2)
            .background(Color.white, in: Circle())
            .accessibilityHidden(true)
    }
}

/// Wo Auto, Foto, Punkt, Linie und Ring stehen. Reine Rechnung (getestet).
struct DamageLayout {
    struct Target: Equatable {
        /// Lage des ganzen Fotos in seiner Fläche.
        let photo: CGRect
        /// Mitte des Rings; `nil`, wenn die Stelle auf dem Foto nicht bekannt ist oder kein Foto da ist.
        let ring: CGPoint?
        /// Hier endet die Linie: am Ring, sonst am Rand des Fotos.
        let end: CGPoint
    }

    static let ring: CGFloat = 58

    let area: CGSize
    /// Schaden links am Auto: Auto rechts, Foto links.
    let isMirrored: Bool
    let carHeight: CGFloat
    /// Mitte des Autos.
    let car: CGPoint
    let panel: CGRect
    /// Stelle des Schadens am Auto.
    let dot: CGPoint

    init(area: CGSize, map: CGPoint) {
        let edge: CGFloat = 18
        let gap: CGFloat = 14
        // Das Foto bekommt immer die größere Hälfte.
        let widest: CGFloat = max(1, area.width * 0.46)
        let tall: CGFloat = min(max(1, area.height), widest / CarPlace.aspect)
        let wide: CGFloat = tall * CarPlace.aspect
        let isLeft: Bool = map.x < 50
        let middle: CGFloat = isLeft ? area.width - edge - wide / 2 : edge + wide / 2
        let room: CGFloat = max(1, area.width - edge - wide - gap)
        let center = CGPoint(x: middle, y: area.height / 2)
        self.area = area
        isMirrored = isLeft
        carHeight = tall
        car = center
        panel = CGRect(x: isLeft ? 0 : area.width - room, y: 0, width: room, height: max(1, area.height))
        dot = CarPlace.point(map, center: center, height: tall)
    }

    func point(_ map: CGPoint) -> CGPoint { CarPlace.point(map, center: car, height: carHeight) }

    /// `tag`: Höhe des Schilds unten im Foto; der Ring steht ganz darüber.
    func target(image: CGSize?, spot: CGPoint?, tag: CGFloat) -> Target {
        let free = CGSize(width: panel.width, height: max(1, panel.height - tag))
        let rect: CGRect = SpotCrop.imageRect(image: image ?? panel.size, box: panel.size, spot: spot, zoom: 1.08, lift: tag / 2)
        guard image != nil, let spot else {
            let side: CGFloat = isMirrored ? panel.maxX : panel.minX
            let level: CGFloat = min(max(dot.y, 24), max(24, free.height - 16))
            return Target(photo: rect, ring: nil, end: CGPoint(x: side, y: level))
        }
        let inside: CGPoint = SpotCrop.ringCenter(imageRect: rect, box: free, spot: spot, ring: Self.ring)
        let center = CGPoint(x: panel.minX + inside.x, y: panel.minY + inside.y)
        let dx: CGFloat = dot.x - center.x
        let dy: CGFloat = dot.y - center.y
        let share: CGFloat = min(1, Self.ring / 2 / max(hypot(dx, dy), 1))
        return Target(photo: rect, ring: center, end: CGPoint(x: center.x + dx * share, y: center.y + dy * share))
    }
}

/// Höhe des Bildes in der neuen Garage. Text und Hinweise sind gemessen, das Bild bekommt den Rest. Reine Rechnung (getestet).
struct GarageFit: Equatable {
    /// Flacher wären die Reihen der Tafel keine 44 Punkt mehr hoch.
    static let lowest: CGFloat = 232
    /// Auto und Schadenfoto haben keine Reihen und bleiben auch flacher gut zu lesen.
    static let lowestDamage: CGFloat = 170
    static let highest: CGFloat = 424
    /// Kopf, Abstände und Taste.
    static let rest: CGFloat = 154
    /// Eine Zeile unter der Taste, mit Luft zur Menüleiste.
    static let row: CGFloat = 64

    /// Niedriges iPhone mit Home-Taste.
    static func isShort(_ screen: CGFloat) -> Bool { screen < 640 }
    /// Zusätzliche Luft zwischen Taste und Menüleiste; auf niedrigen iPhones zählt jeder Punkt für das Bild.
    static func air(_ screen: CGFloat) -> CGFloat { isShort(screen) ? 0 : 10 }

    let height: CGFloat
    /// `false`: Lange Hinweise lassen dem Bild keinen Platz. Dann steht die Taste vor dem Bild, damit sie nicht aus dem Blick gerät.
    let isWhole: Bool

    /// `texts`: Höhe von allem Text über der Taste. `least`: So flach darf das Bild werden.
    init(screen: CGFloat, texts: CGFloat, least: CGFloat = GarageFit.lowest) {
        let free: CGFloat = screen - Self.rest - Self.air(screen) - texts
        guard free >= least else {
            isWhole = false
            height = min(max(screen * 0.42, Self.lowest), 320)
            return
        }
        // Eine ganze Zeile unter der Taste gibt es nur, wenn das Bild groß genug bleibt; sonst keine statt einer halben.
        let wanted: CGFloat = free - Self.row >= 300 ? free - Self.row : free
        isWhole = true
        height = min(wanted, Self.highest)
    }
}

/// Bild bei „Nicht weiterfahren“: klein und direkt unter der roten Fläche, solange jede Warnung mit „nicht fahren“ ganz im ersten Blick
/// bleibt; sonst gehen die Warnungen vor. Reine Rechnung (getestet).
struct StopFit: Equatable {
    /// Flacher hätte der Ring über dem Schild keinen Platz.
    static let lowest: CGFloat = 160
    static let highest: CGFloat = 220
    static let gap: CGFloat = 12
    /// Kopfzeile mit Autowahl.
    static let head: CGFloat = 44
    /// Taste mit Abstand darüber.
    static let button: CGFloat = 54 + gap
    static let air: CGFloat = 8

    let height: CGFloat
    /// `true`: Das Bild steht zwischen roter Fläche und Warnungen.
    let isAbove: Bool

    /// `lead`: rote Fläche, `warnings`: ganze Warnungen, `hints`: einzeilige Hinweise, je mit Abstand. Tafel und Karte (`isDamage` falsch)
    /// brauchen mehr Höhe und stehen nur oben, wenn auch die Taste noch ganz passt.
    init(screen: CGFloat, lead: CGFloat, warnings: CGFloat, hints: CGFloat, isDamage: Bool) {
        let free: CGFloat = screen - Self.head - lead - Self.gap - warnings - Self.air
        let least: CGFloat = isDamage ? Self.lowest : GarageFit.lowest
        let most: CGFloat = isDamage ? Self.highest : GarageFit.highest
        let all: CGFloat = free - hints - Self.button
        // Am liebsten passt alles; sonst endet der erste Blick nach den Hinweisen oder nach den Warnungen.
        let rooms: [CGFloat] = isDamage ? [all, free - hints, free] : [all]
        if let room = rooms.first(where: { $0 >= least }) {
            isAbove = true
            height = min(room, most)
        } else {
            isAbove = false
            height = min(max(screen * 0.42, GarageFit.lowest), 320)
        }
    }
}

/// Foto, verkleinert geladen: Volle Größe wäre für kleine Flächen zu viel.
struct SmallPhoto: View {
    let image: UIImage
    /// Kürzere Seite in Bildpunkten.
    let pixels: CGFloat
    @State private var small: UIImage?

    var body: some View {
        ZStack {
            Color.clear
            if let small { Image(uiImage: small).resizable() }
        }
        .accessibilityHidden(true)
        .task(id: ObjectIdentifier(image)) { await load() }
    }

    private func load() async {
        let full: CGSize = image.size
        let short: CGFloat = min(full.width, full.height)
        guard short > pixels else {
            small = image
            return
        }
        let factor: CGFloat = pixels / short
        let target = CGSize(width: full.width * factor, height: full.height * factor)
        let made = await image.byPreparingThumbnail(ofSize: target)
        small = made ?? image
    }
}
