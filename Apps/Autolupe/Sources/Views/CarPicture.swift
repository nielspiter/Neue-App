import SwiftUI
import PhotoCore

/// Umrechnung vom Raster der Stationen (100 × 220, vorn oben) auf das Auto-Bild. Reine Rechnung (getestet).
enum CarPlace {
    /// Breite des Bildes samt Spiegeln im Verhältnis zur Höhe.
    static let aspect: CGFloat = 616.0 / 1200.0
    /// Halbe Breite der Karosserie ohne Spiegel im Verhältnis zur Höhe.
    static let halfBody: CGFloat = 0.216

    static func point(_ map: CGPoint, center: CGPoint, height: CGFloat) -> CGPoint {
        CGPoint(x: center.x + (map.x - 50) * height / 231.6, y: center.y + (map.y - 110) * height / 220)
    }
}

/// Das Auto von oben als ruhige Zeichnung: feine Linien, Flächen im aufgehellten Lackton des geprüften Wagens.
/// Ohne Farbe neutral. Die Striche werden mit dem Auto feiner, aber nie zu dünn oder klobig.
struct CarPicture: View {
    let paint: CarPaint?
    var form: CarForm = .compact
    let height: CGFloat
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let colors = CarColors(paint: paint, isDark: scheme == .dark)
        let car = form.drawing
        Canvas { context, size in
            context.scaleBy(x: size.width / CarDrawing.size.width, y: size.height / CarDrawing.size.height)
            let unit: CGFloat = CarDrawing.size.height / max(size.height, 1)
            Self.draw(car, colors, outline: min(max(size.height * 0.005, 1), 2.2) * unit,
                      fine: min(max(size.height * 0.0027, 0.6), 1.3) * unit, showsDetails: size.height >= 120, in: context)
        }
        .frame(width: height * CarPlace.aspect, height: height)
        .accessibilityHidden(true)
    }

    private static func draw(_ car: CarDrawing, _ colors: CarColors, outline: CGFloat, fine: CGFloat, showsDetails: Bool,
                             in context: GraphicsContext) {
        let ink = GraphicsContext.Shading.color(colors.ink)
        let outlineStyle = StrokeStyle(lineWidth: outline, lineCap: .round, lineJoin: .round)
        let fineStyle = StrokeStyle(lineWidth: fine, lineCap: .round, lineJoin: .round)
        func area(_ path: Path, _ fill: Color, _ style: StrokeStyle) {
            context.fill(path, with: .color(fill))
            context.stroke(path, with: ink, style: style)
        }
        area(car.mirrors, colors.body, outlineStyle)
        area(car.body, colors.body, outlineStyle)
        if showsDetails { context.stroke(car.seams, with: .color(colors.ink.opacity(0.5)), style: fineStyle) }
        area(car.glass, colors.glass, fineStyle)
        area(car.roof, colors.roof, fineStyle)
        area(car.headlights, colors.lamp, fineStyle)
        area(car.taillights, colors.taillight, fineStyle)
        guard showsDetails else { return }
        context.stroke(car.rails, with: .color(colors.ink.opacity(0.75)), style: outlineStyle)
        context.stroke(car.shine, with: .color(.white.opacity(0.5)), style: fineStyle)
        context.stroke(car.handles, with: .color(colors.ink.opacity(0.6)), style: outlineStyle)
        context.fill(car.antenna, with: ink)
    }
}

/// Farben der Zeichnung. Die Rückleuchten bleiben im Lackton: Rot gehört allein den Funden.
struct CarColors {
    let ink: Color
    let body: Color
    let roof: Color
    let glass: Color
    let lamp: Color
    let taillight: Color

    init(paint: CarPaint?, isDark: Bool) {
        let inkHex: UInt32 = isDark ? 0xDFE7EA : 0x25323A
        let bodyHex: UInt32
        if let paint {
            bodyHex = isDark ? Self.mix(paint.hex, 0x0C1214, 0.38) : Self.mix(paint.hex, 0xFFFFFF, 0.26)
        } else {
            bodyHex = isDark ? 0x2A363B : 0xE9EEF0
        }
        ink = LupeHex(inkHex).color
        body = LupeHex(bodyHex).color
        roof = LupeHex(Self.mix(bodyHex, 0xFFFFFF, isDark ? 0.10 : 0.24)).color
        glass = LupeHex(isDark ? 0x0F171A : 0x5C6E79).color
        lamp = LupeHex(isDark ? 0xC9D5DA : 0xFFFFFF).color
        taillight = LupeHex(Self.mix(bodyHex, inkHex, 0.45)).color
    }

    /// Mischt zwei Farben; 0 = nur die erste, 1 = nur die zweite.
    static func mix(_ first: UInt32, _ second: UInt32, _ share: Double) -> UInt32 {
        var result: UInt32 = 0
        for shift: UInt32 in [16, 8, 0] {
            let a = Double((first >> shift) & 0xFF)
            let b = Double((second >> shift) & 0xFF)
            result |= UInt32((a + (b - a) * share).rounded()) << shift
        }
        return result
    }
}

// MARK: - Funde als runde Fotos

/// Ein Fund, wie ihn Garage, Vergleich und Bezahlseite am Auto zeigen.
struct LensItem: Identifiable {
    let id: UUID
    let image: UIImage?
    let spot: CGPoint?
    var zoom: CGFloat = 3
    /// Stelle im Raster der Stationen.
    let map: CGPoint
    let name: String
    /// „200–400 €“; `nil`, wenn der Fund keinen Betrag hat.
    let price: String?

    /// Alle zählenden Funde eines Rundgangs, der wichtigste zuerst. Ein zweiter Fund an derselben Station rückt nach hinten,
    /// sonst lägen beide Punkte aufeinander.
    static func items(_ inspection: Inspection, image: (Finding) -> UIImage?) -> [LensItem] {
        var used: [StationID: Int] = [:]
        return inspection.counted.map { finding in
            let nth = used[finding.station, default: 0]
            used[finding.station] = nth + 1
            var map = finding.station.mapPoint
            map.y = map.y < 150 ? min(map.y + CGFloat(nth) * 27, 214) : max(map.y - CGFloat(nth) * 27, 6)
            return LensItem(id: finding.id, image: image(finding), spot: finding.spot, zoom: finding.lensZoom, map: map, name: finding.kindTitle,
                            price: finding.discountHigh > 0 ? finding.amountText : nil)
        }
    }
}

/// Verteilt die runden Fotos links und rechts neben dem Auto: höchstens zwei je Seite, nie übereinander, nie außerhalb.
/// Reine Rechnung (getestet).
enum LensLayout {
    struct Slot: Equatable {
        let id: UUID
        let center: CGPoint
        /// Stelle am Auto, zu der die Linie führt.
        let target: CGPoint
    }

    static let perSide = 2

    /// - Parameters:
    ///   - area: Fläche; das Auto steht waagerecht in der Mitte und füllt die Höhe.
    ///   - lens: Durchmesser eines Fotos.
    ///   - below: Platz unter dem Foto für Preis und Namen.
    ///   - edge: Abstand vom Rand der Fläche bis zum Foto.
    ///   - reach: größter Abstand der Fotomitte von der Automitte (`nil` = bis an den Rand).
    static func slots(_ items: [(id: UUID, map: CGPoint)], area: CGSize, lens: CGFloat, below: CGFloat, edge: CGFloat,
                      reach: CGFloat? = nil) -> [Slot] {
        let middle = CGPoint(x: area.width / 2, y: area.height / 2)
        var left: [(id: UUID, target: CGPoint)] = []
        var right: [(id: UUID, target: CGPoint)] = []
        for item in items {
            let target = CarPlace.point(item.map, center: middle, height: area.height)
            var goesLeft = item.map.x < 50
            if item.map.x == 50 { goesLeft = left.count < right.count }
            if goesLeft ? left.count >= perSide : right.count >= perSide { goesLeft.toggle() }
            if goesLeft {
                if left.count < perSide { left.append((id: item.id, target: target)) }
            } else if right.count < perSide {
                right.append((id: item.id, target: target))
            }
        }
        let offset = min(area.width / 2 - edge - lens / 2, reach ?? .infinity)
        return column(left, x: middle.x - offset, area: area, lens: lens, below: below)
            + column(right, x: middle.x + offset, area: area, lens: lens, below: below)
    }

    /// Eine Seite von oben nach unten: so nah wie möglich an der Stelle, mit Abstand zum nächsten Foto.
    private static func column(_ list: [(id: UUID, target: CGPoint)], x: CGFloat, area: CGSize, lens: CGFloat,
                               below: CGFloat) -> [Slot] {
        let sorted = list.sorted { $0.target.y < $1.target.y }
        let top = lens / 2 + 6
        let bottom = max(top, area.height - lens / 2 - below)
        let step = lens + below
        var ys = sorted.map { min(max($0.target.y, top), bottom) }
        for index in ys.indices.dropFirst() { ys[index] = max(ys[index], ys[index - 1] + step) }
        if let last = ys.last, last > bottom {
            let shift = min(last - bottom, max(0, ys[0] - top))
            ys = ys.map { $0 - shift }
        }
        return zip(sorted, ys).map { Slot(id: $0.id, center: CGPoint(x: x, y: $1), target: $0.target) }
    }
}

/// Rundes Foto mit rotem Rand, vergrößert um die Fundstelle. Ohne Foto steht dort ein Ausrufezeichen.
struct LensView: View {
    let image: UIImage?
    let spot: CGPoint?
    let size: CGFloat
    /// Schmaler Rand für kleine Fotos.
    var isSmall = false
    var zoom: CGFloat = 3

    var body: some View {
        let ring: CGFloat = isSmall ? 2 : 3
        ZStack(alignment: .topLeading) {
            Lupe.soft
            if let image {
                let rect = LensView.imageRect(image: image.size, lens: size, spot: spot, zoom: zoom)
                Image(uiImage: image).resizable()
                    .frame(width: rect.width, height: rect.height)
                    .offset(x: rect.minX, y: rect.minY)
            } else {
                Image(systemName: "exclamationmark")
                    .font(.system(size: size * 0.36, weight: .semibold))
                    .foregroundStyle(Lupe.pin)
                    .frame(width: size, height: size)
            }
        }
        .frame(width: size, height: size, alignment: .topLeading)
        .clipShape(Circle())
        .padding(ring)
        .background(Lupe.bg, in: Circle())
        .padding(ring)
        .background(Lupe.pin, in: Circle())
        .accessibilityHidden(true)
    }

    /// Mit Fundstelle vergrößert, sonst das ganze Foto; immer ohne leeren Rand.
    static func imageRect(image: CGSize, lens: CGFloat, spot: CGPoint?, zoom wanted: CGFloat = 3) -> CGRect {
        let zoom: CGFloat = spot == nil ? 1 : wanted
        let full = SpotCrop.imageRect(image: image, box: CGSize(width: lens, height: lens), spot: spot)
        let size = CGSize(width: full.width * zoom, height: full.height * zoom)
        let focus = spot ?? CGPoint(x: 0.5, y: 0.5)
        func offset(_ length: CGFloat, _ at: CGFloat) -> CGFloat { min(0, max(lens - length, lens / 2 - at * length)) }
        return CGRect(x: offset(size.width, focus.x), y: offset(size.height, focus.y), width: size.width, height: size.height)
    }
}

/// Preisschild auf dem Rand eines Fotos.
struct PriceTag: View {
    let text: String
    var isLarge = false

    var body: some View {
        Text(text)
            .font(.system(size: isLarge ? 22 : 16, weight: .semibold).monospacedDigit())
            .foregroundStyle(Lupe.fg)
            .lineLimit(1)
            .fixedSize()
            .padding(.horizontal, isLarge ? 15 : 11)
            .frame(height: isLarge ? 38 : 30)
            .background(Capsule().fill(Lupe.tag).shadow(color: .black.opacity(0.2), radius: 5, y: 2))
    }
}

/// Das Auto mit seinen Funden: Fotos daneben, eine Linie zur Stelle, Preis am Foto. Antippen führt zum Fund.
struct FindingsCar: View {
    let paint: CarPaint?
    var form: CarForm = .compact
    let items: [LensItem]
    var height: CGFloat = 330
    let onTap: (UUID) -> Void

    static let lens: CGFloat = 84
    /// Preisschild und Name unter dem Foto.
    static let below: CGFloat = 48

    var body: some View {
        VStack(spacing: 6) {
            GeometryReader { proxy in
                let area = CGSize(width: proxy.size.width, height: height)
                let slots = LensLayout.slots(items.map { (id: $0.id, map: $0.map) }, area: area, lens: Self.lens, below: Self.below,
                                             edge: Lupe.margin + 6)
                ZStack(alignment: .topLeading) {
                    CarPicture(paint: paint, form: form, height: height)
                        .position(x: area.width / 2, y: height / 2)
                    ForEach(slots, id: \.id) { slot in
                        if let item = items.first(where: { $0.id == slot.id }) {
                            Pointer(from: slot.center, to: slot.target, radius: Self.lens / 2 + 6)
                            lens(item).position(slot.center)
                        }
                    }
                }
                .frame(width: area.width, height: height, alignment: .topLeading)
            }
            .frame(height: height)
            // Die Schrift am Bild bleibt klein; bei großer Schrift zeigt die Garage stattdessen eine Liste.
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            if hidden > 0 {
                Text(T("garage.more", hidden)).lupe(.note).foregroundStyle(Lupe.mute)
            }
        }
    }

    private var hidden: Int {
        items.count - LensLayout.slots(items.map { (id: $0.id, map: $0.map) }, area: CGSize(width: 393, height: height), lens: Self.lens,
                                       below: Self.below, edge: Lupe.margin + 6).count
    }

    private func lens(_ item: LensItem) -> some View {
        Button {
            Haptics.tick()
            onTap(item.id)
        } label: {
            LensView(image: item.image, spot: item.spot, size: Self.lens, zoom: item.zoom)
                .overlay(alignment: .bottom) {
                    VStack(spacing: 2) {
                        if let price = item.price { PriceTag(text: price) }
                        Text(item.name).lupe(.note).foregroundStyle(Lupe.mute).lineLimit(1).fixedSize()
                    }
                    .alignmentGuide(.bottom) { _ in item.price == nil ? -4 : 17 }
                }
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel([item.name, item.price].compactMap { $0 }.joined(separator: ", "))
    }
}

/// Rote Linie vom Foto zur Stelle am Auto, mit Punkt am Ende.
struct Pointer: View {
    let from: CGPoint
    let to: CGPoint
    /// Hier beginnt die Linie, gemessen von der Fotomitte.
    let radius: CGFloat
    var color: Color = Lupe.pin
    var width: CGFloat = 2.5

    var body: some View {
        let dx = to.x - from.x, dy = to.y - from.y
        let length = max(hypot(dx, dy), 1)
        ZStack(alignment: .topLeading) {
            if length > radius {
                Path { path in
                    path.move(to: CGPoint(x: from.x + dx / length * radius, y: from.y + dy / length * radius))
                    path.addLine(to: to)
                }
                .stroke(color, style: StrokeStyle(lineWidth: width, lineCap: .round))
            }
            Circle().fill(color)
                .padding(2)
                .background(Lupe.bg, in: Circle())
                .frame(width: 14, height: 14)
                .position(to)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Ein Auto auf seinem Stellplatz im Vergleich: kleine Fotos direkt am Blech, ohne Linien.
struct ParkedCar: View {
    let paint: CarPaint?
    var form: CarForm = .compact
    let items: [LensItem]
    let height: CGFloat
    let lens: CGFloat

    var body: some View {
        GeometryReader { proxy in
            let area = CGSize(width: proxy.size.width, height: height)
            let slots = LensLayout.slots(items.map { (id: $0.id, map: $0.map) }, area: area, lens: lens, below: 12, edge: 11,
                                         reach: height * CarPlace.halfBody + lens * 0.2)
            ZStack(alignment: .topLeading) {
                CarPicture(paint: paint, form: form, height: height).position(x: area.width / 2, y: height / 2)
                ForEach(slots, id: \.id) { slot in
                    if let item = items.first(where: { $0.id == slot.id }) {
                        LensView(image: item.image, spot: item.spot, size: lens, isSmall: true, zoom: item.zoom).position(slot.center)
                    }
                }
            }
            .frame(width: area.width, height: height, alignment: .topLeading)
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }
}

// MARK: - Stationen am Auto

/// Punkt einer Station: Fund = roter Punkt mit Stationsnummer, fertig = grüner Haken, offen = hohler Punkt,
/// aktuelle Station = grüner Punkt mit Nummer.
struct StationPin: View {
    let station: StationID
    let state: StationState
    var isCurrent = false

    private var hasFinding: Bool { state == .flag || state == .check }
    private var size: CGFloat { isCurrent || hasFinding ? 30 : (state == .clear ? 26 : 20) }

    var body: some View {
        ZStack {
            // Heller Rand trennt den Punkt vom Lack.
            Circle().fill(Lupe.bg).frame(width: size + 5, height: size + 5)
            Circle().fill(isCurrent || state == .clear ? Lupe.btn : (hasFinding ? Lupe.warn : Lupe.bg)).frame(width: size, height: size)
            if isCurrent || hasFinding {
                Text("\(station.number)")
                    .font(.system(size: 15, weight: .semibold).monospacedDigit())
                    .foregroundStyle(Lupe.onAc)
            } else if state == .clear {
                Glyph(kind: .check, size: 14, lineWidth: 2.4).foregroundStyle(Lupe.onAc)
            } else {
                Circle().strokeBorder(Lupe.dot, lineWidth: 2.5).frame(width: size, height: size)
            }
        }
        .frame(width: 44, height: 44)
        .contentShape(Circle())
    }
}

/// Ganzes Auto mit allen zwölf Stationen.
struct CarMap: View {
    let inspection: Inspection?
    var paint: CarPaint?
    var form: CarForm = .compact
    var height: CGFloat = 300
    var current: StationID?
    var onTap: ((StationID) -> Void)?

    private var width: CGFloat { height * CarPlace.aspect + 44 }

    var body: some View {
        ZStack(alignment: .topLeading) {
            CarPicture(paint: paint, form: form, height: height).position(x: width / 2, y: height / 2)
            ForEach(drawOrder) { station in
                pin(station)
                    .position(CarPlace.point(station.mapPoint, center: CGPoint(x: width / 2, y: height / 2), height: height))
            }
        }
        .frame(width: width, height: height)
        .padding(.vertical, 16)
    }

    /// Die aktuelle Station zuletzt, damit sie nie verdeckt ist.
    private var drawOrder: [StationID] { StationID.allCases.filter { $0 != current } + [current].compactMap { $0 } }

    @ViewBuilder
    private func pin(_ station: StationID) -> some View {
        let state = inspection?.state(station) ?? .open
        let view = StationPin(station: station, state: state, isCurrent: current == station)
        if let onTap {
            Button {
                Haptics.tick()
                onTap(station)
            } label: { view }
                .buttonStyle(.plain)
                .accessibilityLabel(T("a11y.station", station.number, station.title, state.title))
                .accessibilityAddTraits(current == station ? .isSelected : [])
        } else {
            view
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("a11y.station", station.number, station.title, state.title))
        }
    }
}

extension StationState {
    var title: String {
        switch self {
        case .flag: return T("state.flag")
        case .check: return T("state.check")
        case .clear: return T("state.clear")
        case .open: return T("state.open")
        }
    }
}
