import SwiftUI
import PhotoCore

// Die großen Motive der neuen Gestaltung (`LookVariant.bold`): das randlose Hantelende auf „Training“ und der Stapel auf „Ich“.
// Teile und Farben kommen aus `LoadDrawing.swift`; neu sind Randwulst, Drehrillen und Bodenschatten.

/// Das Hantelende über den rechten Bildrand hinaus. Reine Rechnung, testbar.
struct BoldBar: Equatable {
    struct Spot: Equatable {
        /// Hintere Kante (rechts) und Dicke im Bild.
        let back: CGFloat
        let width: CGFloat
        let radius: CGFloat
        let plate: LoadPlate
        var front: CGFloat { back - width }
        /// Linkester Punkt der Scheibe.
        var left: CGFloat { front - radius * BoldBar.lean }
    }

    /// Radius einer 20-kg-Scheibe.
    let radius: CGFloat
    let y: CGFloat
    /// Wo die innerste Scheibe sitzt.
    let collar: CGFloat
    let spots: [Spot]

    static let lean: CGFloat = 0.5
    /// Freie Hülse vor der letzten Scheibe, in Einheiten (225 = Radius der 20-kg-Scheibe).
    private static let sleeve: CGFloat = 78
    /// So viel der Breite links bleibt frei von großen Scheiben, dort stehen Titel und Zahl.
    static let clear: CGFloat = 0.44

    private var unit: CGFloat { radius / 225 }
    var sleeveRadius: CGFloat { radius * 0.112 }
    var sleeveLength: CGFloat { Self.sleeve * unit }
    /// Linkes Ende der Hülse samt Rundung.
    var tip: CGFloat { (spots.last?.front ?? collar) - sleeveLength - sleeveRadius * Self.lean }

    /// Linkester Punkt von Scheiben und Hülse zwischen zwei Höhen; `nil`: Dort ist nichts im Weg.
    func left(from top: CGFloat, to bottom: CGFloat) -> CGFloat? {
        let off = max(top - y, y - bottom, 0)
        var edges: [CGFloat] = spots.compactMap { spot -> CGFloat? in
            guard off < spot.radius else { return nil }
            let share = off / spot.radius
            return spot.front - spot.radius * Self.lean * (1 - share * share).squareRoot()
        }
        if off < sleeveRadius { edges.append(tip) }
        return edges.min()
    }

    /// Linkester Punkt aller Scheiben oberhalb von `bottom`: So weit nach rechts darf Text reichen, der dort endet. `nil`: keine reicht so hoch.
    func left(above bottom: CGFloat) -> CGFloat? {
        spots.compactMap { spot -> CGFloat? in
            let up = max(y - bottom, 0)
            guard up < spot.radius else { return nil }
            let share = up / spot.radius
            return spot.front - spot.radius * Self.lean * (1 - share * share).squareRoot()
        }.min()
    }

    private static func width(_ plate: LoadPlate) -> CGFloat { LoadBarMath.width(plate.size) * 0.58 }
    private static func share(_ plate: LoadPlate) -> CGFloat { LoadBarMath.diameter(plate.size) / 450 }

    /// Wie weit die Beladung vom Bund nach links reicht, in Einheiten. `free` ist der Platz für Text, den nur die Hülse nutzen darf.
    private static func reach(_ plates: [LoadPlate], gap: CGFloat, free: CGFloat) -> CGFloat {
        var way: CGFloat = 0
        var most: CGFloat = 0
        for (index, plate) in plates.enumerated() {
            way += width(plate) + (index == 0 ? 0 : gap)
            if share(plate) > 0.5 { most = max(most, way + 225 * share(plate) * lean) }
        }
        let tip = way + sleeve + 225 * 0.112 * lean
        return max(most, tip - free)
    }

    /// Viele Scheiben rücken erst zusammen, dann weiter nach rechts, und erst danach wird das ganze Bild kleiner. Jede bleibt zu zählen.
    static func make(_ plates: [LoadPlate], width: CGFloat, y: CGFloat, radius: CGFloat) -> BoldBar {
        let border = width * clear
        var unit = max(radius, 1) / 225
        var collar = width - 68
        var gap: CGFloat = 13
        func need(_ gap: CGFloat) -> CGFloat { reach(plates, gap: gap, free: (border - 16) / unit) * unit }
        for tighter in [CGFloat(13), 10, 7, 4, 2.5] {
            gap = tighter
            if need(gap) <= collar - border { break }
        }
        if need(gap) > collar - border { collar = min(width - 36, border + need(gap)) }
        // Mit dem Bild schrumpft auch, was die Hülse vom freien Platz braucht; darum schrittweise.
        while need(gap) > collar - border + 0.01, unit > 0.05 { unit *= 0.98 }
        var back = collar
        var spots: [Spot] = []
        for plate in plates {
            let spot = Spot(back: back, width: Self.width(plate) * unit, radius: 225 * unit * share(plate), plate: plate)
            spots.append(spot)
            back = spot.front - gap * unit
        }
        return BoldBar(radius: 225 * unit, y: y, collar: collar, spots: spots)
    }

    /// Eine Zahl, die von der nächsten Scheibe verdeckt würde, entfällt; auf kleinen Scheiben wäre sie nicht zu lesen.
    static func showsNumber(radius: CGFloat, next: CGFloat?) -> Bool {
        radius >= 64 && (next ?? 0) < radius * 0.5
    }

    /// `seated` schiebt die äußerste Scheibe auf die Hülse (0 = noch draußen, 1 = sitzt).
    func draw(in context: GraphicsContext, size: CGSize, colors: LoadColors, isDark: Bool, unitText: String, seated: Double) {
        let painter = LoadPainter(context: context, colors: colors, lean: Self.lean, unit: unit)
        let largest = spots.map(\.radius).max() ?? radius * 0.2
        painter.floorShadow(x: collar - 20 * unit, y: y + largest + 8, half: largest * 0.72, isDark: isDark, blur: max(largest * 0.1, 8))
        painter.cylinder(size.width + 80, y, width: size.width + 80 - collar, radius: radius * 0.06, LoadColors.steel)
        painter.cylinder(collar + 20 * unit, y, width: 20 * unit, radius: radius * 0.19, LoadColors.steel)
        painter.disc(collar, y, radius * 0.19, LoadColors.steelFace)
        let away = CGFloat(1 - min(max(seated, 0), 1)) * sleeveLength * 0.8
        for (index, spot) in spots.enumerated() {
            let next: Spot? = spots.indices.contains(index + 1) ? spots[index + 1] : nil
            let shift = next == nil ? away : 0
            let before = index == 0 ? collar : spots[index - 1].front
            painter.cylinder(before, y, width: before - spot.back + shift + 4, radius: sleeveRadius, LoadColors.steel)
            painter.boldPlate(spot.back - shift, y, width: spot.width, radius: spot.radius, tone: spot.plate.fresh > 0 ? colors.fresh : colors.plate,
                              number: Self.showsNumber(radius: spot.radius, next: next?.radius) ? LogMath.kg(spot.plate.weight) : nil,
                              unitText: unitText, hub: sleeveRadius * 1.15, next: next?.radius ?? sleeveRadius * 1.3)
        }
        let end = (spots.last?.front ?? collar) - away
        let length = sleeveLength - away
        painter.cylinder(end, y, width: length, radius: sleeveRadius, LoadColors.steel)
        painter.disc(end - length, y, sleeveRadius, LoadColors.steelFace)
        context.stroke(painter.ellipse(end - length, y, sleeveRadius * 0.72), with: .color(LoadColors.steelLine), lineWidth: 1)
        context.fill(painter.ellipse(end - length, y, sleeveRadius * 0.28), with: .color(LoadColors.steelLine))
    }
}

/// Das insgesamt bewegte Gewicht als Scheiben auf einer Stange. Reine Rechnung, testbar.
struct BoldStack: Equatable {
    /// Menge je Scheibe in der gewählten Einheit.
    let step: Double
    /// Scheiben, die vorderste mitgezählt.
    let count: Int
    /// Wie voll die vorderste ist, über 0 bis 1; so dick ist sie im Bild.
    let last: Double

    /// Mehr sind nicht mehr als einzelne Scheiben zu erkennen; dann steht eine für mehr.
    static let most = 30
    static let lean: CGFloat = 0.4

    /// 1.000, dann 5.000, 10.000, 50.000 und so weiter; unter 1.000 steht eine Scheibe für 100.
    static func step(_ value: Double) -> Double {
        guard value >= 1_000 else { return 100 }
        var step = 1_000.0
        var isFive = false
        while value / step > Double(most) + 0.000001 {
            step *= isFive ? 2 : 5
            isFive.toggle()
        }
        return step
    }

    static func of(_ value: Double) -> BoldStack? {
        guard value.isFinite, value > 0 else { return nil }
        let step = Self.step(value)
        let count = max(Int((value / step - 0.000001).rounded(.up)), 1)
        return BoldStack(step: step, count: count, last: min(value / step - Double(count - 1), 1))
    }

    struct Place: Equatable {
        /// Hintere Kante der hintersten Scheibe.
        let right: CGFloat
        let pitch: CGFloat
        let plate: CGFloat
        let lastWidth: CGFloat
        let count: Int
        /// Hintere Kante der Scheibe `index`, von hinten gezählt.
        func back(_ index: Int) -> CGFloat { right - CGFloat(index) * pitch }
        var front: CGFloat { back(count - 1) - lastWidth }
    }

    /// Freier Rand links und rechts; auch die Stange endet dort.
    static let margin: CGFloat = 24

    /// Mittig, mit freiem Rand auf beiden Seiten; viele Scheiben stehen enger.
    func place(width: CGFloat, radius: CGFloat) -> Place {
        // Neben den Scheiben bleibt je ein Stück Stange zu sehen.
        let room = width - 2 * (Self.margin + 14 + radius * Self.lean)
        let pitch = min(24, room / CGFloat(count))
        let plate = pitch * 0.8
        let lastWidth = max(plate * CGFloat(last), 1.5)
        let total = CGFloat(count - 1) * pitch + lastWidth
        let right = (width + total) / 2
        return Place(right: right, pitch: pitch, plate: plate, lastWidth: lastWidth, count: count)
    }

    func draw(in context: GraphicsContext, size: CGSize, radius: CGFloat, colors: LoadColors, isDark: Bool, unitText: String, seated: Double) {
        let painter = LoadPainter(context: context, colors: colors, lean: Self.lean, unit: radius / 225)
        let y = size.height / 2
        let place = self.place(width: size.width, radius: radius)
        painter.floorShadow(x: (place.front + place.right) / 2 + 6, y: y + radius + 6, half: (place.right - place.front) / 2 + radius * Self.lean * 0.6,
                            isDark: isDark, blur: 14, high: 10)
        let sleeve = radius * 0.115
        // Höchstens ein kurzes Stück Stange über die Scheiben hinaus, nie bis an den Bildschirmrand.
        let reach = radius * Self.lean + 34
        let end = min(size.width - Self.margin - sleeve * Self.lean, place.right + reach)
        let tip = max(Self.margin + sleeve * Self.lean, place.front - reach)
        painter.cylinder(end, y, width: end - place.right, radius: sleeve, LoadColors.steel)
        painter.cylinder(place.right + 14, y, width: 12, radius: radius * 0.2, LoadColors.steel)
        let away = CGFloat(1 - min(max(seated, 0), 1)) * 36
        for index in 0..<count {
            let back = place.back(index)
            if index < count - 1 {
                painter.edgePlate(back, y, width: place.plate, radius: radius, tone: colors.plate, isDark: isDark)
            } else {
                if away > 0 { painter.cylinder(back, y, width: away + 2, radius: sleeve, LoadColors.steel) }
                painter.boldPlate(back - away, y, width: place.lastWidth, radius: radius, tone: colors.plate, number: radius >= 100 ? step.whole : nil,
                                  unitText: unitText, hub: radius * 0.16, next: radius * 0.13)
            }
        }
        let front = place.front - away
        painter.cylinder(front, y, width: max(front - tip, 1), radius: sleeve, LoadColors.steel)
        painter.disc(min(tip, front), y, sleeve, LoadColors.steelFace)
    }
}

extension LoadPainter {
    /// Rechte Hälfte des Randes einer Scheibe.
    private func rightRim(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat) -> Path {
        let wide = radius * lean
        let bx = wide * 0.5523
        let by = radius * 0.5523
        var path = Path()
        path.move(to: CGPoint(x: x, y: y - radius))
        path.addCurve(to: CGPoint(x: x + wide, y: y), control1: CGPoint(x: x + bx, y: y - radius), control2: CGPoint(x: x + wide, y: y - by))
        path.addCurve(to: CGPoint(x: x, y: y + radius), control1: CGPoint(x: x + wide, y: y + by), control2: CGPoint(x: x + bx, y: y + radius))
        return path
    }

    /// Lichtkante links am Rand. Auf kleinen Scheiben (größte Schrift) kräftiger, sonst ginge sie dort unter.
    private func litEdge(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat, tone: LoadTone) {
        let light = Gradient(stops: [.init(color: tone.edge, location: 0), .init(color: tone.edge, location: 0.45), .init(color: tone.side, location: 0.9)])
        var half = context
        half.clip(to: Path(CGRect(x: x - radius, y: y - radius - 2, width: radius, height: 2 * radius + 4)))
        half.stroke(ellipse(x, y, radius - 1), with: Self.shading(light, y: y, radius: radius), lineWidth: radius < 100 ? 2.6 : 1.8)
    }

    /// Weicher Schatten auf dem Boden.
    func floorShadow(x: CGFloat, y: CGFloat, half: CGFloat, isDark: Bool, blur: CGFloat, high: CGFloat = 16) {
        let shape = Path(ellipseIn: CGRect(x: x - half, y: y - high, width: 2 * half, height: 2 * high))
        let color = isDark ? Color.black.opacity(0.7) : Color(hex: 0x1E2D46).opacity(0.34)
        context.drawLayer { layer in
            layer.addFilter(.blur(radius: blur))
            layer.fill(shape, with: .color(color))
        }
    }

    /// Eine Scheibe im Stapel: nur Mantel, heller Rand und dunkle Fuge.
    func edgePlate(_ x: CGFloat, _ y: CGFloat, width: CGFloat, radius: CGFloat, tone: LoadTone, isDark: Bool) {
        let front = x - width
        cylinder(x, y, width: width, radius: radius, tone.sides)
        disc(front, y, radius, tone.faces)
        ring(front, y, radius - 1, tone.edges, width: 1.3)
        let light = isDark ? [Color.white, Color(hex: 0xCBD3DE), Color(hex: 0x5D6877)] : [Color(hex: 0x9FB0C8), Color(hex: 0x5B6A80), Color(hex: 0x1C2430)]
        let rim = Gradient(stops: [.init(color: light[0], location: 0), .init(color: light[1], location: 0.35), .init(color: light[2], location: 1)])
        context.stroke(rightRim(front + 1.6, y, radius - 0.6), with: Self.shading(rim, y: y, radius: radius), lineWidth: 1.1)
        context.stroke(rightRim(x + 0.6, y, radius - 1.4), with: .color(.black.opacity(0.65)), lineWidth: min(2.2, width * 0.3))
    }

    /// Eine große Scheibe mit Randwulst, Mulde, Licht, Drehrillen, Nabe und Prägung. `next`: Radius des Teils davor, das Schatten wirft.
    func boldPlate(_ x: CGFloat, _ y: CGFloat, width: CGFloat, radius: CGFloat, tone: LoadTone, number: String?, unitText: String,
                   hub: CGFloat, next: CGFloat) {
        let front = x - width
        cylinder(x, y, width: width, radius: radius, tone.sides)
        disc(front, y, radius, tone.faces)
        ring(front, y, radius - 1, tone.edges, width: 1.8)
        litEdge(front, y, radius, tone: tone)
        let groove = Gradient(stops: [.init(color: tone.bottom, location: 0), .init(color: tone.well, location: 0.5), .init(color: tone.face, location: 1)])
        disc(front, y, radius * 0.86, groove)
        let inner = radius * 0.845
        disc(front + 1, y + 1.5, inner, Gradient(colors: [tone.well, tone.side]))
        // Licht von links oben.
        var glow = context
        glow.clip(to: ellipse(front, y, inner))
        glow.translateBy(x: front, y: y)
        glow.scaleBy(x: lean, y: 1)
        let light = Gradient(colors: [Color.white.opacity(colors.glow * 1.33), Color.white.opacity(0)])
        glow.fill(Path(CGRect(x: -radius, y: -radius, width: 2 * radius, height: 2 * radius)),
                  with: .radialGradient(light, center: CGPoint(x: -0.35 * radius, y: -0.6 * radius), startRadius: 0, endRadius: 1.15 * radius))
        for share in stride(from: CGFloat(0.3), to: 0.82, by: 0.055) {
            context.stroke(ellipse(front, y, radius * share), with: .color(.white.opacity(0.09)), lineWidth: 0.8)
        }
        if let number {
            text(number, x: front, y: y, offset: -radius * 0.63, size: radius * 0.25, color: tone.number)
            text(unitText, x: front, y: y, offset: radius * 0.65, size: radius * 0.16, color: tone.number)
        }
        // Schatten des nächsten Teils.
        var clipped = context
        clipped.clip(to: ellipse(front, y, radius - 1))
        let shade = ellipse(front + next * 0.12, y + next * 0.16, next * 1.04)
        clipped.drawLayer { layer in
            layer.addFilter(.blur(radius: max(min(radius * 0.055, 14), 3)))
            layer.fill(shade, with: .color(.black.opacity(0.55)))
        }
        disc(front, y, hub + 3, tone.edges)
        disc(front, y, hub, Gradient(colors: [Color(hex: 0xA7B0BD), Color(hex: 0x525C6A)]))
    }
}

/// Das Hantelende als Ansicht. Beim Erscheinen gleitet die äußerste Scheibe auf die Hülse.
struct BoldBarImage: View, Animatable {
    @Environment(\.colorScheme) private var scheme
    let bar: BoldBar
    let unitText: String
    var seated: Double

    var animatableData: Double {
        get { seated }
        set { seated = newValue }
    }

    var body: some View {
        let colors = LoadColors.of(scheme)
        let isDark = scheme == .dark
        Canvas { context, size in
            bar.draw(in: context, size: size, colors: colors, isDark: isDark, unitText: unitText, seated: seated)
        }
        .accessibilityHidden(true)
    }
}

struct BoldStackImage: View, Animatable {
    @Environment(\.colorScheme) private var scheme
    let stack: BoldStack
    let radius: CGFloat
    let unitText: String
    var seated: Double

    var animatableData: Double {
        get { seated }
        set { seated = newValue }
    }

    var body: some View {
        let colors = LoadColors.of(scheme)
        let isDark = scheme == .dark
        Canvas { context, size in
            stack.draw(in: context, size: size, radius: radius, colors: colors, isDark: isDark, unitText: unitText, seated: seated)
        }
        .accessibilityHidden(true)
    }
}

/// Reicht `seated` einmal beim Erscheinen von 0 bis 1; mit „Bewegung reduzieren“ sitzt alles sofort.
struct Arriving<Content: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ViewBuilder let content: (Double) -> Content
    @State private var arrived = false

    var body: some View {
        content(arrived || reduceMotion ? 1 : 0)
            .onAppear {
                guard !arrived else { return }
                withAnimation(reduceMotion ? nil : Animation.easeOut(duration: 0.55).delay(0.25)) { arrived = true }
            }
    }
}

/// Heller Schein hinter einem Motiv, `reach` weit in alle Richtungen. Er wird nach außen immer flacher, damit nirgends eine Kante steht,
/// und ist so groß wie nötig, auch wenn sein Motiv in einem schmalen Band steht.
struct BoldGlow: View {
    let reach: CGFloat
    /// Nach oben und unten weniger weit, damit der Schein vor der Uhr-Leiste ausläuft.
    var high: CGFloat?

    var body: some View {
        let steps: [(place: CGFloat, share: Double)] = [(0, 1), (0.3, 0.86), (0.5, 0.58), (0.7, 0.26), (0.85, 0.08), (1, 0)]
        let stops: [Gradient.Stop] = steps.map { Gradient.Stop(color: Brand.glow.opacity($0.share), location: $0.place) }
        RadialGradient(stops: stops, center: .center, startRadius: 0, endRadius: max(reach, 1))
            .frame(width: 2 * reach, height: 2 * reach)
            .scaleEffect(x: 1, y: (high ?? reach) / max(reach, 1))
            .accessibilityHidden(true)
    }
}

/// Sehr große Zahl mit Einheit. Dünn nur ab 40 Punkt, die Einheit immer in normaler Stärke.
struct BoldNumber: View {
    let value: String
    let unit: String
    let size: CGFloat
    var unitShare: CGFloat = 0.24

    /// Breite einer Zahl im Verhältnis zur Schriftgröße, nach den Maßen von Outfit Light.
    static func breadth(_ value: String) -> CGFloat {
        value.reduce(CGFloat(0)) { sum, letter in
            switch letter {
            case "1": return sum + 0.35
            case ".", ",", " ", "\u{00A0}", "\u{202F}", "’", ":": return sum + 0.29
            default: return sum + (letter.isNumber ? 0.6 : 0.58)
            }
        }
    }

    static func unitSize(_ size: CGFloat, share: CGFloat) -> CGFloat { max(size * share, 15) }

    /// Größte Schrift, mit der Zahl und Einheit in `room` passen.
    static func fit(_ value: String, unit: String, room: CGFloat, largest: CGFloat, unitShare: CGFloat = 0.24) -> CGFloat {
        let digits = breadth(value) + 0.06
        let letters = breadth(unit)
        let size = min(largest, room / (digits + letters * unitShare))
        // Die Einheit wird nie kleiner als 15 Punkt.
        guard size * unitShare < 15 else { return size }
        return max(min(largest, (room - letters * 15) / digits), 12)
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: size * 0.06) {
            Text(value)
                .font(size >= 40 ? Brand.bigFixed(size) : Brand.fixed(size))
                .kerning(-0.03 * size)
                .foregroundStyle(Brand.ink)
            Text(unit)
                .font(Brand.fixed(Self.unitSize(size, share: unitShare)))
                .foregroundStyle(Brand.muted)
        }
        .lineLimit(1)
        .fixedSize()
        .accessibilityElement(children: .combine)
    }
}
