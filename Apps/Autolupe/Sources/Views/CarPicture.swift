import SwiftUI
import PhotoCore

/// Umrechnung vom Raster der Stationen (100 × 220, vorn oben) auf das Auto-Bild. Reine Rechnung (getestet).
enum CarPlace {
    /// Breite des Bildes samt Spiegeln im Verhältnis zur Höhe.
    static let aspect: CGFloat = 616.0 / 1200.0

    static func point(_ map: CGPoint, center: CGPoint, height: CGFloat) -> CGPoint {
        CGPoint(x: center.x + (map.x - 50) * height / 231.6, y: center.y + (map.y - 110) * height / 220)
    }
}

/// Das Auto von oben als ruhige Zeichnung: feine Linien, Flächen im satten Lackton des geprüften Wagens.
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
        let ink = GraphicsContext.Shading.color(colors.edge)
        let outlineStyle = StrokeStyle(lineWidth: outline, lineCap: .round, lineJoin: .round)
        let fineStyle = StrokeStyle(lineWidth: fine, lineCap: .round, lineJoin: .round)
        func area(_ path: Path, _ fill: Color, _ style: StrokeStyle) {
            context.fill(path, with: .color(fill))
            context.stroke(path, with: ink, style: style)
        }
        area(car.wheels, colors.tyre, fineStyle)
        area(car.mirrors, colors.body, outlineStyle)
        context.fill(car.body, with: .color(colors.body))
        shade(car.body, colors, in: context)
        context.stroke(car.body, with: ink, style: outlineStyle)
        if showsDetails {
            context.stroke(car.panels, with: .color(colors.edge.opacity(0.3)), style: fineStyle)
            context.stroke(car.seams, with: .color(colors.edge.opacity(0.5)), style: fineStyle)
        }
        area(car.glass, colors.glass, fineStyle)
        context.fill(car.roof, with: .color(colors.roof))
        shade(car.roof, colors, in: context)
        context.stroke(car.roof, with: ink, style: fineStyle)
        area(car.headlights, colors.lamp, fineStyle)
        area(car.taillights, colors.taillight, fineStyle)
        guard showsDetails else { return }
        context.fill(car.lampCores, with: .color(colors.lampCore))
        context.stroke(car.lampCores, with: .color(colors.edge.opacity(0.7)), style: fineStyle)
        context.stroke(car.rails, with: .color(colors.edge.opacity(0.75)), style: outlineStyle)
        context.stroke(car.shine, with: .color(.white.opacity(0.5)), style: fineStyle)
        context.stroke(car.handles, with: .color(colors.edge.opacity(0.6)), style: outlineStyle)
        context.fill(car.antenna, with: ink)
    }

    /// Weiche Wölbung: Die Flanken laufen dunkler aus, in der Mitte liegt etwas Licht; Bug und Heck fallen leicht ab.
    private static func shade(_ path: Path, _ colors: CarColors, in context: GraphicsContext) {
        let box = path.boundingRect
        let across = Gradient(stops: [
            .init(color: .black.opacity(0.18), location: 0),
            .init(color: .black.opacity(0.05), location: 0.16),
            .init(color: .white.opacity(colors.gloss), location: 0.4),
            .init(color: .white.opacity(colors.gloss), location: 0.6),
            .init(color: .black.opacity(0.05), location: 0.84),
            .init(color: .black.opacity(0.18), location: 1),
        ])
        let left = CGPoint(x: box.minX, y: box.midY)
        let right = CGPoint(x: box.maxX, y: box.midY)
        context.fill(path, with: .linearGradient(across, startPoint: left, endPoint: right))
        let along = Gradient(stops: [
            .init(color: .black.opacity(0.12), location: 0),
            .init(color: .black.opacity(0), location: 0.08),
            .init(color: .black.opacity(0), location: 0.92),
            .init(color: .black.opacity(0.14), location: 1),
        ])
        let top = CGPoint(x: box.midX, y: box.minY)
        let bottom = CGPoint(x: box.midX, y: box.maxY)
        context.fill(path, with: .linearGradient(along, startPoint: top, endPoint: bottom))
    }
}

/// Farben der Zeichnung. Die Rückleuchten bleiben im Lackton: Rot gehört allein den Funden.
struct CarColors {
    let ink: Color
    /// Umrisse und Kanten auf dem Lack. Auf dem weißen Auto auch im Dunkeln dunkel, sonst wären sie nicht zu sehen.
    let edge: Color
    let body: Color
    let roof: Color
    let shade: Color
    let glass: Color
    let lamp: Color
    /// Linsen im Scheinwerfer.
    let lampCore: Color
    /// Stärke des Lichts auf Haube und Dach.
    let gloss: Double
    let taillight: Color
    let tyre: Color

    init(paint: CarPaint?, isDark: Bool) {
        let inkHex: UInt32 = isDark ? 0xDFE7EA : 0x25323A
        let edgeHex = Self.edge(paint, isDark: isDark)
        let isWhite = paint == .white
        let bodyHex = Self.lacquer(paint, isDark: isDark)
        ink = LupeHex(inkHex).color
        edge = LupeHex(edgeHex).color
        body = LupeHex(bodyHex).color
        roof = LupeHex(Self.mix(bodyHex, 0xFFFFFF, isDark ? 0.10 : 0.18)).color
        shade = LupeHex(Self.mix(bodyHex, 0x0C1214, 0.22)).color
        let darkGlass: UInt32 = isWhite ? 0x33434C : 0x0F171A
        glass = LupeHex(isDark ? darkGlass : 0x5C6E79).color
        // Weiße Scheinwerfer gingen im weißen Lack unter.
        let darkLamp: UInt32 = isWhite ? 0x9DB7C4 : 0xC9D5DA
        let lightLamp: UInt32 = isWhite ? 0xD3E0E6 : 0xFFFFFF
        lamp = LupeHex(isDark ? darkLamp : lightLamp).color
        lampCore = LupeHex(isDark ? 0x71838D : 0x9FB2BC).color
        gloss = isDark ? 0.07 : 0.15
        taillight = LupeHex(Self.mix(bodyHex, edgeHex, 0.45)).color
        tyre = LupeHex(isDark ? 0x5C6A72 : 0x39444B).color
    }

    static func edge(_ paint: CarPaint?, isDark: Bool) -> UInt32 {
        isDark && paint != .white ? 0xDFE7EA : 0x25323A
    }

    /// Satter Lack der Zeichnung. Schwarz bleibt heller als die Umrisse, damit Türen und Kanten zu sehen sind.
    static func lacquer(_ paint: CarPaint?, isDark: Bool) -> UInt32 {
        guard let paint else { return isDark ? 0x2A363B : 0xE9EEF0 }
        switch paint {
        case .white: return isDark ? 0xF1F4F5 : 0xF4F6F7
        case .silver: return isDark ? 0x7F8B92 : 0xC6CED3
        case .grey: return isDark ? 0x565E65 : 0x788087
        case .black: return isDark ? 0x333D43 : 0x4B555C
        case .blue: return isDark ? 0x2B5C87 : 0x2F6799
        case .red: return isDark ? 0xA32C26 : 0xBE2F28
        case .green: return isDark ? 0x29694D : 0x2E7A58
        case .brown: return isDark ? 0x754C34 : 0x8B5A3D
        case .beige: return isDark ? 0xA8977A : 0xDDC8A2
        case .yellow: return isDark ? 0xC2982A : 0xF1BD2B
        case .orange: return isDark ? 0xB95A21 : 0xE36C22
        }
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
    /// Stelle auf dem Bauteil im Raster der Stationen.
    let map: CGPoint
    let name: String
    /// „200–400 €“; `nil`, wenn der Fund keinen Betrag hat.
    let price: String?

    /// Alle zählenden Funde eines Rundgangs, der wichtigste zuerst. Der Punkt sitzt auf dem Bauteil (`FindingPlaces`).
    static func items(_ inspection: Inspection, form: CarForm = .compact, image: (Finding) -> UIImage?) -> [LensItem] {
        let counted = inspection.counted
        let places = FindingPlaces.map(counted, form: form)
        return counted.map { finding in
            LensItem(id: finding.id, image: image(finding), spot: finding.spot, zoom: finding.lensZoom,
                     map: places[finding.id] ?? finding.station.mapPoint, name: finding.kindTitle,
                     price: finding.discountHigh > 0 ? finding.amountText : nil)
        }
    }
}

/// Verteilt die runden Fotos links und rechts neben dem Auto: höchstens zwei je Seite, nie übereinander, nie außerhalb.
/// Die Fotos dürfen das Auto überdecken, aber möglichst keine Fundstelle und keine fremde Linie. Reine Rechnung (getestet).
enum LensLayout {
    struct Slot: Equatable {
        let id: UUID
        let center: CGPoint
        /// Stelle am Auto, zu der die Linie führt.
        let target: CGPoint
        let isLeft: Bool
    }

    static let perSide = 2
    /// Luft über (oder unter) dem Auto, damit ein Foto über seiner Fundstelle Platz hat.
    static let space: CGFloat = 24
    private static let heights: ClosedRange<CGFloat> = 324...374
    /// Was die Garage sonst zeigt, von der Autowahl bis zur zweiten Zeile unter dem Knopf.
    private static let rest: CGFloat = 378
    /// Eine Zeile mehr samt Trennlinie.
    private static let row: CGFloat = 45

    /// Höhe samt Luft: Auf kleinen Bildschirmen wird das Auto etwas kleiner, damit unter dem Knopf ganze Zeilen stehen und keine halbe:
    /// zwei, auf hohen Bildschirmen drei.
    static func height(screen: CGFloat) -> CGFloat {
        let two: CGFloat = screen - rest
        let three: CGFloat = two - row
        let wanted: CGFloat = three >= 345 ? three : two
        return min(max(wanted, heights.lowerBound), heights.upperBound)
    }

    /// Liegen alle Funde auf einer Seite, rückt das Auto ein Stück von den Fotos weg: So bleibt der Außenspiegel frei.
    static func shift(_ spots: [CGPoint]) -> CGFloat {
        let step: CGFloat = 32
        guard !spots.isEmpty else { return 0 }
        if spots.allSatisfy({ $0.x > 50 }) { return -step }
        return spots.allSatisfy { $0.x < 50 } ? step : 0
    }

    /// Liegen die Funde eher vorn, ist oben Luft, sonst unten.
    static func carTop(_ spots: [CGPoint], space: CGFloat) -> CGFloat {
        let front = spots.filter { $0.y < 110 }.count
        return front * 2 >= spots.count ? space : 0
    }

    /// - Parameters:
    ///   - area: Fläche; das Auto steht waagerecht in der Mitte.
    ///   - lens: Durchmesser eines Fotos.
    ///   - below: Platz unter dem Foto für den Preis.
    ///   - edge: Abstand vom Rand der Fläche bis zum Foto.
    ///   - car: Höhe des Autos (`nil` = es füllt die Fläche).
    ///   - carTop: Abstand des Autos von oben.
    ///   - shift: Versatz des Autos aus der Mitte (`shift(_:)`).
    static func slots(_ items: [(id: UUID, map: CGPoint)], area: CGSize, lens: CGFloat, below: CGFloat, edge: CGFloat,
                      car: CGFloat? = nil, carTop: CGFloat = 0, shift: CGFloat = 0) -> [Slot] {
        let carHeight: CGFloat = car ?? area.height
        let center: CGFloat = area.width / 2
        let middle = CGPoint(x: center + shift, y: carTop + carHeight / 2)
        var left: [(id: UUID, target: CGPoint)] = []
        var right: [(id: UUID, target: CGPoint)] = []
        for item in items {
            let target = CarPlace.point(item.map, center: middle, height: carHeight)
            var goesLeft = item.map.x < 50
            if item.map.x == 50 { goesLeft = left.count < right.count }
            if goesLeft ? left.count >= perSide : right.count >= perSide { goesLeft.toggle() }
            if goesLeft {
                if left.count < perSide { left.append((id: item.id, target: target)) }
            } else if right.count < perSide {
                right.append((id: item.id, target: target))
            }
        }
        let offset: CGFloat = area.width / 2 - edge - lens / 2
        let spots: [CGPoint] = (left + right).map { $0.target }
        let mirrors: [CGPoint] = [CGPoint(x: -5, y: 83), CGPoint(x: 105, y: 83)].map { CarPlace.point($0, center: middle, height: carHeight) }
        // Ein einzelnes Foto hat Platz: Es rückt weiter weg, damit die Ecke des Autos frei und die Linie gut zu sehen ist.
        let air: CGFloat = items.count == 1 ? 60 : 45
        return column(left, x: center - offset, isLeft: true, spots: spots, mirrors: mirrors, area: area, lens: lens, below: below, air: air)
            + column(right, x: center + offset, isLeft: false, spots: spots, mirrors: mirrors, area: area, lens: lens, below: below, air: air)
    }

    /// Eine Seite von oben nach unten: alle Lagen im Raster von 4 pt durchgehen, die beste nehmen.
    private static func column(_ list: [(id: UUID, target: CGPoint)], x: CGFloat, isLeft: Bool, spots: [CGPoint], mirrors: [CGPoint],
                               area: CGSize, lens: CGFloat, below: CGFloat, air: CGFloat) -> [Slot] {
        let sorted = list.sorted { $0.target.y < $1.target.y }
        guard let first = sorted.first else { return [] }
        let top: CGFloat = lens / 2 + 6
        let bottom: CGFloat = max(top, area.height - lens / 2 - below)
        let step: CGFloat = lens + below
        let rows: [CGFloat] = Array(stride(from: top, through: bottom, by: 4))
        func own(_ y: CGFloat, _ target: CGPoint) -> CGFloat {
            let place = CGPoint(x: x, y: y)
            let onSpots: CGFloat = covering(place, spots: spots, lens: lens, air: air)
            let onMirrors: CGFloat = covering(place, mirrors: mirrors, lens: lens)
            return abs(y - target.y) + onSpots + onMirrors
        }
        let firstCosts: [CGFloat] = rows.map { own($0, first.target) }
        guard sorted.count > 1 else {
            let best = rows.indices.min { firstCosts[$0] < firstCosts[$1] } ?? 0
            return [Slot(id: first.id, center: CGPoint(x: x, y: rows[best]), target: first.target, isLeft: isLeft)]
        }
        let second = sorted[1]
        let secondCosts: [CGFloat] = rows.map { own($0, second.target) }
        var upper: CGFloat = top
        var lower: CGFloat = max(bottom, top + step)
        var bestCost: CGFloat = .infinity
        for a in rows.indices {
            for b in rows.indices where rows[b] - rows[a] >= step {
                let one = CGPoint(x: x, y: rows[a])
                let two = CGPoint(x: x, y: rows[b])
                var cost: CGFloat = firstCosts[a] + secondCosts[b]
                if distance(from: two, toLine: one, first.target) < lens / 2 + 6 { cost += 300 }
                if distance(from: one, toLine: two, second.target) < lens / 2 + 6 { cost += 300 }
                if cost < bestCost {
                    bestCost = cost
                    upper = rows[a]
                    lower = rows[b]
                }
            }
        }
        return [Slot(id: first.id, center: CGPoint(x: x, y: upper), target: first.target, isLeft: isLeft),
                Slot(id: second.id, center: CGPoint(x: x, y: lower), target: second.target, isLeft: isLeft)]
    }

    /// Wie sehr ein Foto Fundstellen verdeckt; 0 = alle Punkte und ein Stück ihrer Linie sind frei.
    private static func covering(_ center: CGPoint, spots: [CGPoint], lens: CGFloat, air: CGFloat) -> CGFloat {
        var cost: CGFloat = 0
        for spot in spots {
            let gap: CGFloat = hypot(center.x - spot.x, center.y - spot.y)
            cost += max(0, lens / 2 + 15 - gap) * 8
            // Möglichst mehr Luft: So bleibt auch das Blech um die Stelle zu sehen.
            cost += max(0, lens / 2 + air - gap) * 2
        }
        return cost
    }

    /// Wie sehr ein Foto einen Außenspiegel verdeckt; die Fundstellen gehen vor.
    private static func covering(_ center: CGPoint, mirrors: [CGPoint], lens: CGFloat) -> CGFloat {
        var cost: CGFloat = 0
        for mirror in mirrors {
            let gap: CGFloat = hypot(center.x - mirror.x, center.y - mirror.y)
            cost += max(0, lens / 2 + 12 - gap) * 6
        }
        return cost
    }

    /// Abstand eines Punkts von der Strecke zwischen zwei anderen.
    private static func distance(from point: CGPoint, toLine a: CGPoint, _ b: CGPoint) -> CGFloat {
        let dx: CGFloat = b.x - a.x
        let dy: CGFloat = b.y - a.y
        let square: CGFloat = dx * dx + dy * dy
        guard square > 0 else { return hypot(point.x - a.x, point.y - a.y) }
        let along: CGFloat = ((point.x - a.x) * dx + (point.y - a.y) * dy) / square
        let t: CGFloat = min(1, max(0, along))
        return hypot(point.x - a.x - t * dx, point.y - a.y - t * dy)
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

/// Schild am Foto: an der Lupe immer unten in der Mitte mit dem Namen des Funds, auf dem großen Foto der Betrag; wächst mit der Schriftgröße, so weit das Bild es zulässt.
struct PriceTag: View {
    let text: String
    @ScaledMetric(relativeTo: .body) private var scale: CGFloat = 1

    var body: some View {
        let k: CGFloat = min(scale, 1.8)
        // Lange Namen („Cuentakilómetros“) etwas kleiner, damit das Schild mittig bleibt und nicht über den Bildschirmrand ragt.
        let fit: CGFloat = min(1, 14 / CGFloat(max(text.count, 1)))
        Text(text)
            .font(.system(size: 16 * k * fit, weight: .semibold).monospacedDigit())
            .foregroundStyle(Lupe.fg)
            .lineLimit(1)
            .fixedSize()
            .padding(.horizontal, 11)
            .frame(height: 30 * k)
            .background(Capsule().fill(Lupe.tag).shadow(color: .black.opacity(0.2), radius: 5, y: 2))
    }
}

/// Das Auto mit seinen Funden: große Fotos daneben, eine Linie zur Stelle, am Foto der Name. Ein Betrag steht hier nicht: Er wäre die
/// Reparatur, die große Zahl darunter aber der Spielraum beim Preis. Antippen führt zum Bericht.
struct FindingsCar: View {
    let paint: CarPaint?
    var form: CarForm = .compact
    let items: [LensItem]
    let onTap: (UUID) -> Void

    /// Schild unter dem Foto samt Rand des nächsten.
    private static let below: CGFloat = 23
    /// Ein einzelner Fund bekommt das größte Foto.
    private var lens: CGFloat { items.count == 1 ? 128 : 104 }
    private var carTop: CGFloat { LensLayout.carTop(items.map(\.map), space: LensLayout.space) }

    var body: some View {
        VStack(spacing: 6) {
            GeometryReader { proxy in
                picture(proxy.size)
            }
            .containerRelativeFrame(.vertical) { length, _ in LensLayout.height(screen: length) }
            // Die Schrift am Bild bleibt klein; bei großer Schrift zeigt die Garage stattdessen eine Liste.
            .dynamicTypeSize(...DynamicTypeSize.large)
            if hidden > 0 {
                Text(T("garage.more", hidden)).lupe(.note).foregroundStyle(Lupe.mute)
            }
        }
    }

    private var hidden: Int { max(0, items.count - 2 * LensLayout.perSide) }

    private func picture(_ area: CGSize) -> some View {
        let car: CGFloat = max(1, area.height - LensLayout.space)
        let shift: CGFloat = LensLayout.shift(items.map(\.map))
        let slots = LensLayout.slots(items.map { (id: $0.id, map: $0.map) }, area: area, lens: lens, below: Self.below,
                                     edge: Lupe.margin + 6, car: car, carTop: carTop, shift: shift)
        return ZStack(alignment: .topLeading) {
            CarPicture(paint: paint, form: form, height: car)
                .position(x: area.width / 2 + shift, y: carTop + car / 2)
            // Erst alle Linien, dann alle Fotos: So läuft keine Linie über ein Foto.
            ForEach(slots, id: \.id) { slot in
                Pointer(from: slot.center, to: slot.target, radius: lens / 2 + 6)
            }
            ForEach(slots, id: \.id) { slot in
                if let item = items.first(where: { $0.id == slot.id }) {
                    button(item).position(slot.center)
                }
            }
        }
        .frame(width: area.width, height: area.height, alignment: .topLeading)
    }

    private func button(_ item: LensItem) -> some View {
        Button {
            Haptics.tick()
            onTap(item.id)
        } label: {
            LensView(image: item.image, spot: item.spot, size: lens, zoom: item.zoom)
                .overlay(alignment: .bottom) { PriceTag(text: item.name).offset(y: 11) }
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

/// Ein Auto auf seinem Stellplatz: rote Punkte an den Fundstellen, auf Wunsch die Fotos als Reihe darunter.
struct ParkedCar: View {
    let paint: CarPaint?
    var form: CarForm = .compact
    let items: [LensItem]
    let height: CGFloat
    /// Durchmesser der Fotos; 0 = nur das Auto mit seinen Punkten.
    var lens: CGFloat = 0

    @Environment(\.quietFindings) private var isQuiet

    /// Mehr Fotos passen nicht nebeneinander; die Zahl der Funde steht darunter in Worten.
    private static let photos = 3
    private static let gap: CGFloat = 8
    /// Foto samt Rand.
    private var outer: CGFloat { lens + 8 }

    var body: some View {
        GeometryReader { proxy in
            let width: CGFloat = proxy.size.width
            ZStack(alignment: .topLeading) {
                CarPicture(paint: paint, form: form, height: height).position(x: width / 2, y: height / 2)
                ForEach(items) { item in
                    dot.position(CarPlace.point(item.map, center: CGPoint(x: width / 2, y: height / 2), height: height))
                }
                if lens > 0 {
                    row(width)
                        .frame(width: width, height: outer)
                        .offset(y: height + Self.gap)
                }
            }
            .frame(width: width, height: proxy.size.height, alignment: .topLeading)
        }
        .frame(height: lens > 0 ? height + Self.gap + outer : height)
        .accessibilityHidden(true)
    }

    private var dot: some View {
        let size: CGFloat = max(11, height * 0.062)
        return Circle().fill(isQuiet ? Lupe.plate : Lupe.pin).padding(2).background(isQuiet ? Color.white : Lupe.bg, in: Circle()).frame(width: size, height: size)
    }

    /// Reichen die Fotos nicht nebeneinander, liegen sie wie Karten; der wichtigste Fund liegt vorn.
    private func row(_ width: CGFloat) -> some View {
        let shown = Array(items.prefix(Self.photos).enumerated())
        let count = CGFloat(max(shown.count - 1, 1))
        let spacing: CGFloat = min(4, (width - 10 - outer) / count - outer)
        return HStack(spacing: spacing) {
            ForEach(shown, id: \.element.id) { index, item in
                LensView(image: item.image, spot: item.spot, size: lens, isSmall: true, zoom: item.zoom)
                    .zIndex(Double(Self.photos - index))
            }
        }
    }
}

// MARK: - Stationen am Auto

/// Punkt einer Station: Fund = roter Punkt mit Stationsnummer, fertig = grüner Haken, offen = hohler Punkt,
/// aktuelle Station = grüner Punkt mit Nummer.
struct StationPin: View {
    let station: StationID
    let state: StationState
    var isCurrent = false
    /// Fertiger Rundgang: „fotografiert“ statt „in Ordnung“. Zwölf grüne Haken lasen sich wie ein geprüftes Auto.
    var saysPhoto = false

    private var hasFinding: Bool { state == .flag || state == .check }
    private var size: CGFloat { isCurrent || hasFinding ? 30 : (state == .clear ? 26 : 20) }
    private var fill: Color {
        if saysPhoto && state == .clear && !isCurrent { return Lupe.mute }
        if isCurrent || state == .clear { return Lupe.btn }
        return hasFinding ? Lupe.warn : Lupe.openFill
    }

    var body: some View {
        ZStack {
            // Heller Rand trennt den Punkt vom Lack.
            Circle().fill(Lupe.bg).frame(width: size + 5, height: size + 5)
            Circle().fill(fill).frame(width: size, height: size)
            if isCurrent || hasFinding {
                Text("\(station.number)")
                    .font(.system(size: 15, weight: .semibold).monospacedDigit())
                    .foregroundStyle(Lupe.onAc)
            } else if state == .clear && saysPhoto {
                Glyph(kind: .camera, size: 15, lineWidth: 1.8).foregroundStyle(Lupe.bg)
            } else if state == .clear {
                Glyph(kind: .check, size: 14, lineWidth: 2.4).foregroundStyle(Lupe.onAc)
            } else {
                Circle().strokeBorder(Lupe.openRing, lineWidth: 2.5).frame(width: size, height: size)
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
    var saysPhoto = false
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
        let view = StationPin(station: station, state: state, isCurrent: current == station, saysPhoto: saysPhoto)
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
        case .unchecked: return T("state.unchecked")
        case .open: return T("state.open")
        }
    }
}

/// „12 von 12 Stationen fotografiert, keine Funde.“ leise, dahinter in voller Farbe, dass erst Probefahrt und Werkstatt zeigen, ob das Auto
/// in Ordnung ist: Die Einschränkung darf niemand überlesen.
struct NoFindingsText: View {
    let count: Int

    static func parts(_ text: String) -> (first: String, rest: String) {
        guard let end = text.range(of: ". ") else { return ("", text) }
        return (String(text[..<end.lowerBound]) + ". ", String(text[end.upperBound...]))
    }

    var body: some View {
        let words = Self.parts(T("report.noFindings", count))
        let first: Text = Text(verbatim: words.first).foregroundColor(Lupe.mute)
        let rest: Text = Text(verbatim: words.rest).foregroundColor(Lupe.fg).fontWeight(.semibold)
        return (first + rest).font(.body)
    }
}
