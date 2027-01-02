import SwiftUI
import PhotoCore

// Alle Gerätebilder aus einem Baukasten: Zylinder, schräg von links vorn gesehen, von hinten (rechts) nach vorn (links)
// gezeichnet. Hell sind die Scheiben dunkel, im Dunkelmodus hell, damit sie immer klar vor dem Grund stehen.

/// Töne eines Teils: Rand oben, Mantel, Mantel unten, Fläche, Vertiefung, Zahl, Kante.
struct LoadTone {
    let top, side, bottom, face, well, number, edge: Color

    init(_ top: UInt32, _ side: UInt32, _ bottom: UInt32, _ face: UInt32, _ well: UInt32, _ number: UInt32, _ edge: UInt32) {
        self.top = Color(hex: top)
        self.side = Color(hex: side)
        self.bottom = Color(hex: bottom)
        self.face = Color(hex: face)
        self.well = Color(hex: well)
        self.number = Color(hex: number)
        self.edge = Color(hex: edge)
    }

    var sides: Gradient {
        Gradient(stops: [.init(color: top, location: 0), .init(color: side, location: 0.1), .init(color: side, location: 0.6),
                         .init(color: bottom, location: 1)])
    }
    var faces: Gradient { Gradient(colors: [face, well]) }
    var wells: Gradient { Gradient(colors: [well, face]) }
    var edges: Gradient {
        Gradient(stops: [.init(color: edge, location: 0), .init(color: side, location: 0.35), .init(color: bottom, location: 1)])
    }
}

/// Farben der Zeichnung: Scheiben und das Orange für „mehr als letztes Mal“.
struct LoadColors {
    let plate: LoadTone
    let fresh: LoadTone
    /// Wie hell das Licht oben links auf einer Scheibe liegt.
    let glow: Double
    /// Schatten des Griffs auf dem Kopf der Kurzhantel: auf dunklem kräftig, auf hellem zart und bläulich, sonst wirkt er wie ein Fleck.
    let cast: Color
    /// Zeit und Ring auf der Scheibe: weiß auf der dunklen, dunkel auf der hellen.
    let onPlate: Color

    static let light = LoadColors(
        plate: LoadTone(0x66738A, 0x29333F, 0x0C1118, 0x333E4D, 0x161D27, 0xAEB9C9, 0x8693A8),
        fresh: LoadTone(0xF58A52, 0xBE450F, 0x7C2806, 0xD45A20, 0xB03D0B, 0xFFE3D3, 0xFFB088),
        glow: 0.2, cast: .black.opacity(0.5), onPlate: .white)
    static let dark = LoadColors(
        plate: LoadTone(0xEEF2F7, 0xAEB8C6, 0x747F8E, 0xD3DBE5, 0xA9B4C2, 0x1B222C, 0xFFFFFF),
        fresh: LoadTone(0xFFC29E, 0xFF9562, 0xC95A26, 0xFFA578, 0xF07F48, 0x5A2006, 0xFFD9C2),
        glow: 0.34, cast: Color(hex: 0x1B222C).opacity(0.24), onPlate: Color(hex: 0x1B222C))

    /// Dieselben Farben mit leiseren, aber vollen Scheiben: auf der Bezahlseite die Routinen, die ohnehin gratis sind.
    static func quiet(_ scheme: ColorScheme) -> LoadColors {
        let whole = LoadColors.of(scheme)
        let plate = scheme == .dark
            ? LoadTone(0x6B7788, 0x465160, 0x29313C, 0x566272, 0x414C5A, 0xF1F5FA, 0x8D97A5)
            : LoadTone(0xDDE3EA, 0xB3BCC8, 0x838E9D, 0xCFD6DF, 0xB6BFCB, 0x19212D, 0xF3F6FA)
        return LoadColors(plate: plate, fresh: whole.fresh, glow: whole.glow, cast: whole.cast, onPlate: whole.onPlate)
    }

    static let steel = Gradient(stops: [
        .init(color: Color(hex: 0x8E98A6), location: 0), .init(color: Color(hex: 0xF7F9FB), location: 0.2),
        .init(color: Color(hex: 0xC9D0D9), location: 0.42), .init(color: Color(hex: 0x7B8593), location: 0.78),
        .init(color: Color(hex: 0x525C6A), location: 1)
    ])
    static let steelFace = Gradient(colors: [Color(hex: 0xE9EDF2), Color(hex: 0xA7B0BD)])
    static let steelLine = Color(hex: 0x8993A1)
    static let hand = Color(hex: 0x19212D)
}

/// Die gemeinsamen Teile. `unit` ist die Länge eines Millimeters, `lean` wie schmal eine Scheibe von der Seite wirkt.
struct LoadPainter {
    var context: GraphicsContext
    let colors: LoadColors
    let lean: CGFloat
    let unit: CGFloat

    /// Längen in Richtung der Stange wirken aus dieser Sicht kürzer.
    var along: CGFloat { (1 - lean * lean).squareRoot() }

    static func shading(_ gradient: Gradient, y: CGFloat, radius: CGFloat) -> GraphicsContext.Shading {
        .linearGradient(gradient, startPoint: CGPoint(x: 0, y: y - radius), endPoint: CGPoint(x: 0, y: y + radius))
    }

    func ellipse(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat) -> Path {
        let wide = max(radius * lean, 0.1)
        let high = max(radius, 0.1)
        return Path(ellipseIn: CGRect(x: x - wide, y: y - high, width: 2 * wide, height: 2 * high))
    }

    /// Liegender Zylinder, dessen rechtes Ende bei `x` steht.
    func cylinder(_ x: CGFloat, _ y: CGFloat, width: CGFloat, radius: CGFloat, _ gradient: Gradient) {
        context.fill(barrel(x, y, width: width, radius: radius), with: Self.shading(gradient, y: y, radius: radius))
    }

    /// Umriss dieses Zylinders.
    func barrel(_ x: CGFloat, _ y: CGFloat, width: CGFloat, radius: CGFloat) -> Path {
        let wide = radius * lean
        let bx = wide * 0.5523
        let by = radius * 0.5523
        let far = x - width
        var path = Path()
        path.move(to: CGPoint(x: x, y: y - radius))
        path.addCurve(to: CGPoint(x: x + wide, y: y), control1: CGPoint(x: x + bx, y: y - radius), control2: CGPoint(x: x + wide, y: y - by))
        path.addCurve(to: CGPoint(x: x, y: y + radius), control1: CGPoint(x: x + wide, y: y + by), control2: CGPoint(x: x + bx, y: y + radius))
        path.addLine(to: CGPoint(x: far, y: y + radius))
        path.addCurve(to: CGPoint(x: far - wide, y: y), control1: CGPoint(x: far - bx, y: y + radius),
                      control2: CGPoint(x: far - wide, y: y + by))
        path.addCurve(to: CGPoint(x: far, y: y - radius), control1: CGPoint(x: far - wide, y: y - by),
                      control2: CGPoint(x: far - bx, y: y - radius))
        path.closeSubpath()
        return path
    }

    func disc(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat, _ gradient: Gradient, opacity: Double = 1) {
        var layer = context
        layer.opacity = context.opacity * opacity
        layer.fill(ellipse(x, y, radius), with: Self.shading(gradient, y: y, radius: radius))
    }

    func ring(_ x: CGFloat, _ y: CGFloat, _ radius: CGFloat, _ gradient: Gradient, width: CGFloat, opacity: Double = 1) {
        var layer = context
        layer.opacity = context.opacity * opacity
        layer.stroke(ellipse(x, y, radius), with: Self.shading(gradient, y: y, radius: radius), lineWidth: width)
    }

    /// Eine Scheibe: Mantel, Fläche, Kante, Vertiefung, Licht, Nabe, Zahl. `fresh` ist ihr oranger Anteil: außen auf der Fläche und
    /// vorn am Mantel. Langhantelscheiben sind immer ganz oder gar nicht orange; eine Scheibe, die für das ganze Gewicht steht
    /// (Kurzhantel, sonstiges Gerät), zeigt den Anteil, der dazukam. `isFar`: hinterer Kopf der Kurzhantel; dort sitzt der orange
    /// Ring am abgewandten Ende, so liegt er an beiden Köpfen außen.
    func plate(_ x: CGFloat, _ y: CGFloat, width: CGFloat, radius: CGFloat, fresh: Double = 0, number: String? = nil,
               unitText: String? = nil, hasHub: Bool = true, isFar: Bool = false) {
        let isNew = fresh > 0.999
        let isPart = fresh > 0 && !isNew
        let tone = isNew ? colors.fresh : colors.plate
        let front = x - width
        if isPart, isFar {
            let strip = width * CGFloat(max(fresh, 0.2))
            cylinder(x, y, width: width, radius: radius, colors.fresh.sides)
            cylinder(x - strip, y, width: width - strip, radius: radius, tone.sides)
            disc(front, y, radius, tone.faces)
            disc(front, y, radius * 0.86, tone.wells)
            return
        }
        cylinder(x, y, width: width, radius: radius, tone.sides)
        var inner = radius
        if isPart {
            let strip = width * CGFloat(max(fresh, 0.2))
            inner = radius * min(CGFloat((1 - fresh).squareRoot()), 0.92)
            cylinder(front + strip, y, width: strip, radius: radius, colors.fresh.sides)
            disc(front, y, radius, colors.fresh.faces)
            disc(front, y, inner, colors.plate.faces)
        } else {
            disc(front, y, radius, tone.faces)
        }
        let edges = fresh > 0 ? colors.fresh.edges : colors.plate.edges
        let rim: CGFloat = isPart ? 0.94 : 0.86
        if radius < 34 {
            ring(front, y, radius * 0.97, edges, width: 1, opacity: 0.7)
            if radius > 12 { disc(front, y, inner * (rim - 0.08), tone.wells, opacity: 0.85) }
            return
        }
        ring(front, y, radius - 1, edges, width: 1.6)
        disc(front, y, inner * rim, tone.wells)
        context.stroke(ellipse(front, y, inner * rim), with: .color(tone.bottom.opacity(0.55)), lineWidth: 1.2)
        shine(front, y, radius: inner * rim)
        let isBig = radius > 150 * unit
        let hub = (isBig ? 56 : 33) * unit
        if hasHub {
            disc(front, y, hub, tone.faces)
            ring(front, y, hub, tone.edges, width: 1, opacity: 0.7)
        }
        let size = (isBig ? 66 : 42) * unit
        // Auf großen Scheiben steht die Zahl nah am Rand, damit eine kleinere davor sie nicht verdeckt.
        let middle = isBig ? inner * rim - 39 * unit : (hub + inner * rim) / 2
        guard let number, inner * rim - hub > size * 0.8 else { return }
        text(number, x: front, y: y, offset: -middle, size: size, color: tone.number)
        if isBig, let unitText { text(unitText, x: front, y: y, offset: middle, size: size * 0.72, color: tone.number) }
    }

    /// Weiches Licht von links oben und eine feine Linie auf der Vertiefung.
    private func shine(_ x: CGFloat, _ y: CGFloat, radius: CGFloat) {
        var layer = context
        layer.translateBy(x: x, y: y)
        layer.scaleBy(x: lean, y: 1)
        let light = Gradient(colors: [Color.white.opacity(colors.glow), Color.white.opacity(0)])
        layer.fill(Path(ellipseIn: CGRect(x: -radius, y: -radius, width: 2 * radius, height: 2 * radius)),
                   with: .radialGradient(light, center: CGPoint(x: -0.4 * radius, y: -0.68 * radius), startRadius: 0, endRadius: 1.24 * radius))
        context.stroke(ellipse(x, y, radius * 0.93), with: .color(Color.white.opacity(0.07)), lineWidth: 1)
    }

    /// Aufdruck, so schmal wie die Fläche, auf der er steht.
    func text(_ value: String, x: CGFloat, y: CGFloat, offset: CGFloat, size: CGFloat, color: Color, squeeze: CGFloat? = nil) {
        var layer = context
        layer.translateBy(x: x, y: y)
        layer.scaleBy(x: squeeze ?? lean, y: 1)
        layer.draw(Text(verbatim: value).font(Brand.plateNumber(size)).foregroundStyle(color), at: CGPoint(x: 0, y: offset))
    }

    /// Weicher Schatten des nächsten Teils auf der Fläche einer Scheibe: hell wie dunkel kräftig, damit auch kleine Scheiben sich trennen.
    func shadow(_ front: CGFloat, _ y: CGFloat, radius: CGFloat, next: CGFloat, color: Color = .black.opacity(0.5)) {
        var clipped = context
        clipped.clip(to: ellipse(front, y, radius - 1))
        let shape = ellipse(front + 14 * unit, y + 18 * unit, next)
        let blur = 12 * unit
        clipped.drawLayer { layer in
            layer.addFilter(.blur(radius: blur))
            layer.fill(shape, with: .color(color))
        }
    }
}

/// Maße eines Hantelendes in einem Bild fester Größe. In jedem anderen Rahmen wächst alles mit, der Schaft bleibt rechts.
struct LoadPlace: Equatable {
    let size: CGSize
    /// Durchmesser der 20-kg-Scheibe.
    let diameter: CGFloat
    /// Stelle des Bundes; ohne Angabe steht das Ende allein und mittig im Bild.
    var collar: CGFloat?
    /// Abstand zwischen den Scheiben.
    let gap: CGFloat
    /// Länge der Hülse vor der letzten Scheibe in Millimetern.
    let sleeve: CGFloat
    /// Anteil der Breite links, den Zahlen im selben Bild brauchen. Dorthin läuft keine Scheibe.
    var clear: CGFloat = 0
    /// Schaft nach rechts bis zum Bildrand.
    var showsShaft = true
    /// Aufdruck auf den Scheiben.
    var showsNumbers = true

    /// Begrüßung über die ganze Breite.
    static let welcome = LoadPlace(size: CGSize(width: 393, height: 432), diameter: 330, collar: 292, gap: 16, sleeve: 105)
    /// Rechts neben der Zahl von heute, die Scheiben aneinander wie auf der echten Stange.
    static let today = LoadPlace(size: CGSize(width: 250, height: 300), diameter: 262, collar: 184, gap: 1.75, sleeve: 58, clear: 0.28)
    /// Im Satz: dieselbe Stange, links daneben steht die Beladung in Zahlen.
    static let set = LoadPlace(size: CGSize(width: 393, height: 276), diameter: 257, collar: 326, gap: 1.5, sleeve: 52, clear: 0.33)
    /// Größte Schrift, neben der Zahl; ein Aufdruck wäre dort nicht zu lesen.
    static let largeType = LoadPlace(size: CGSize(width: 160, height: 180), diameter: 160, collar: 118, gap: 1.1, sleeve: 40, showsNumbers: false)
    /// Allein in der Mitte: Übungs-Seite und Übungs-Liste.
    static let alone = LoadPlace(size: CGSize(width: 180, height: 140), diameter: 130, gap: 0.9, sleeve: 50)
    /// Scheibenrechner: auseinandergezogen, damit jede Scheibe zu zählen ist.
    static let spread = LoadPlace(size: CGSize(width: 180, height: 140), diameter: 130, gap: 14, sleeve: 50)
    /// Bestwerte auf „Ich“, drei nebeneinander.
    static let best = LoadPlace(size: CGSize(width: 108, height: 108), diameter: 98, gap: 1.6, sleeve: 46, showsShaft: false)
    /// Zeile im Verlauf: Der Bund steht fest, damit alle großen Scheiben auf einer Achse liegen.
    static let row = LoadPlace(size: CGSize(width: 96, height: 96), diameter: 88, collar: 77, gap: 1.6, sleeve: 46, showsShaft: false)
    /// Stufen bis heute im Abschluss: Der Bund steht fest, damit man die Scheiben wachsen sieht.
    static let step = LoadPlace(size: CGSize(width: 96, height: 62), diameter: 58, collar: 62, gap: 1.2, sleeve: 46, showsShaft: false)
    /// „Wie schwer war es?“: nur die Scheiben, eng aneinander.
    static let feeling = LoadPlace(size: CGSize(width: 58, height: 68), diameter: 62, gap: 1.5, sleeve: 34, showsShaft: false, showsNumbers: false)
    /// Kleine Zeile (Routinen, Rekorde).
    static let slot = LoadPlace(size: CGSize(width: 48, height: 40), diameter: 36, gap: 1.2, sleeve: 44)
}

/// Das Ende der Hantel: Schaft, Bund, Scheiben von innen nach außen, Hülse.
struct LoadEnd {
    let plates: [LoadPlate]
    let place: LoadPlace
    /// Am Gurt: ohne Schaft nach rechts.
    var isPin = false
    /// Ohne Zahlen, wenn die Beladung unbekannt ist.
    var isMute = false
    var unitText = "KG"

    static let lean: CGFloat = 0.5
    private static let along: CGFloat = 0.8660254

    /// Wo eine Scheibe steht: Mitte ihrer vorderen Fläche und ihr Radius.
    struct Spot: Equatable {
        let front: CGPoint
        let radius: CGFloat
        let fresh: Double
    }

    struct Fit {
        var unit: CGFloat
        var gap: CGFloat
        var collar: CGFloat
        let y: CGFloat
        let isMini: Bool
    }

    /// Passt die Beladung nicht, rücken erst die Scheiben zusammen, dann wird das Bild kleiner. Nichts läuft links hinaus.
    func fit(in size: CGSize) -> Fit {
        let scale = min(size.width / place.size.width, size.height / place.size.height)
        let diameter = place.diameter * scale
        let isMini = diameter < 100
        var unit = diameter / 450
        var gap = place.gap * scale
        let thick: CGFloat = isMini ? 1.25 : 1
        let count = CGFloat(max(plates.count - 1, 0))
        let bodies = plates.reduce(CGFloat(0)) { $0 + LoadBarMath.width($1.size) } * Self.along
        // Alles links vom Bund außer den Lücken, in Millimetern.
        let fixed = 15 + bodies + overhang(thick: thick)
        let widest = plates.map { LoadBarMath.diameter($0.size) / 2 * Self.lean - 15 }.max() ?? 0
        let right = max(widest, 30)
        let anchor = place.collar.map { size.width - (place.size.width - $0) * scale }
        let room = max((anchor ?? size.width) - 4 - place.clear * size.width, 10)
        let extra = anchor == nil ? right : 0
        if fixed * unit + extra * unit + count * gap > room {
            gap = count > 0 ? max((room - (fixed + extra) * unit) / count, 3 * unit) : gap
            let needed = (fixed + extra) * unit + count * gap
            if needed > room {
                unit *= room / needed
                gap = 3 * unit
            }
        }
        let left = fixed * unit + count * gap
        let collar = anchor ?? size.width / 2 + (left - right * unit) / 2
        return Fit(unit: unit, gap: gap, collar: collar, y: size.height / 2, isMini: isMini)
    }

    /// Was links über die letzte Scheibe hinausragt, in Millimetern: die Hülse oder die vordere Rundung einer großen Scheibe.
    private func overhang(thick: CGFloat) -> CGFloat {
        var most = place.sleeve * Self.along + 25 * thick * Self.lean
        var behind: CGFloat = 0
        for plate in plates.reversed() {
            most = max(most, LoadBarMath.diameter(plate.size) / 2 * Self.lean - behind)
            behind += LoadBarMath.width(plate.size) * Self.along
        }
        return most
    }

    func spots(in size: CGSize) -> [Spot] {
        let fit = self.fit(in: size)
        var x = fit.collar - 12 * fit.unit
        return plates.enumerated().map { index, plate in
            x -= (index == 0 ? 3 * fit.unit : fit.gap) + LoadBarMath.width(plate.size) * fit.unit * Self.along
            return Spot(front: CGPoint(x: x, y: fit.y), radius: LoadBarMath.diameter(plate.size) / 2 * fit.unit, fresh: plate.fresh)
        }
    }

    /// Linkester Punkt von Scheiben und Hülse: So weit nach rechts darf Text neben dem Bild reichen.
    func leftEdge(in size: CGSize) -> CGFloat {
        let fit = self.fit(in: size)
        let spots = self.spots(in: size)
        let last: CGFloat = spots.last?.front.x ?? fit.collar - 12 * fit.unit
        let thick: CGFloat = fit.isMini ? 1.25 : 1
        let tip: CGFloat = last - (place.sleeve * Self.along + 25 * thick * Self.lean) * fit.unit
        let plates: [CGFloat] = spots.map { $0.front.x - $0.radius * Self.lean }
        return min(tip, plates.min() ?? tip)
    }

    /// `seated` schiebt die neuen Scheiben von links auf die Hülse (0 = noch draußen, 1 = sitzt).
    func draw(in context: GraphicsContext, size: CGSize, colors: LoadColors, seated: Double = 1) {
        guard size.width > 12, size.height > 6 else { return }
        let fit = self.fit(in: size)
        let u = fit.unit
        let y = fit.y
        let painter = LoadPainter(context: context, colors: colors, lean: Self.lean, unit: u)
        let sleeve = 25 * u * (fit.isMini ? 1.25 : 1)
        let shaft = 14 * u * (fit.isMini ? 1.4 : 1)
        var x = fit.collar
        if !isPin, place.showsShaft, place.collar != nil {
            let rect = CGRect(x: x, y: y - shaft, width: max(size.width + 20 - x, 0), height: 2 * shaft)
            context.fill(Path(rect), with: LoadPainter.shading(LoadColors.steel, y: y, radius: shaft))
        }
        painter.cylinder(x + 10 * u, y, width: 22 * u, radius: 42 * u, LoadColors.steel)
        painter.disc(x - 12 * u, y, 42 * u, LoadColors.steelFace)
        x -= 12 * u
        let out = place.sleeve * u * Self.along
        let away = CGFloat(1 - min(max(seated, 0), 1.06)) * out * 0.9
        // Was vor der ersten neuen Scheibe steckt, gleitet mit ihr herein.
        let firstNew = plates.firstIndex { $0.fresh > 0 } ?? plates.count
        for (index, plate) in plates.enumerated() {
            let radius = LoadBarMath.diameter(plate.size) / 2 * u
            let width = LoadBarMath.width(plate.size) * u * Self.along
            let gap = index == 0 ? 3 * u : fit.gap
            let next = plates.indices.contains(index + 1) ? plates[index + 1] : nil
            let nextRadius = next.map { LoadBarMath.diameter($0.size) / 2 * u } ?? sleeve
            let shift = index >= firstNew ? away : 0
            painter.cylinder(x, y, width: gap + 4 + shift, radius: sleeve, LoadColors.steel)
            x -= gap
            painter.plate(x - shift, y, width: width, radius: radius, fresh: plate.fresh,
                          number: showsNumber(radius: radius, next: next, nextRadius: nextRadius, fit: fit) ? Self.label(plate.weight) : nil,
                          unitText: unitText)
            x -= width
            if !fit.isMini {
                let shade = (next != nil && fit.gap > 3.1 * u ? sleeve * 1.6 : nextRadius) * 1.05
                painter.shadow(x - shift, y, radius: radius, next: shade)
            }
        }
        // Solange die neuen Scheiben noch außen sind, ragt die Hülse nur vor ihnen heraus.
        let passed = firstNew < plates.count ? away : 0
        painter.cylinder(x - passed, y, width: out - passed, radius: sleeve, LoadColors.steel)
        painter.disc(x - out, y, sleeve, LoadColors.steelFace)
        if !fit.isMini {
            context.stroke(painter.ellipse(x - out, y, sleeve * 0.72), with: .color(LoadColors.steelLine), lineWidth: 1)
            context.fill(painter.ellipse(x - out, y, sleeve * 0.3), with: .color(LoadColors.steelLine))
        }
    }

    /// Eine Zahl, die von der nächsten Scheibe angeschnitten würde, entfällt ganz; sonst läse man „5“ statt „2,5“.
    private func showsNumber(radius: CGFloat, next: LoadPlate?, nextRadius: CGFloat, fit: Fit) -> Bool {
        if isMute || !place.showsNumbers || fit.isMini { return false }
        guard let next, nextRadius > radius * 0.6 else { return true }
        let distance = fit.gap + LoadBarMath.width(next.size) * fit.unit * Self.along
        return distance >= radius * Self.lean * 1.9
    }

    static func label(_ weight: Double) -> String { LogMath.kg(weight) }
}

/// Die ganze Hantel, gehoben und unter dem Gewicht gebogen. Links sieht man die Außenseite der Scheiben, rechts die Innenseite.
struct LoadArc {
    let plates: [LoadPlate]
    /// Biegung nach `LoadBarMath.bend`.
    var bend: Double
    /// Nahaufnahme im Erfolg: nur das linke Ende, groß und stärker von vorn, damit die orange Scheibe die Hauptsache ist. Der Schaft läuft
    /// rechts aus dem Bild.
    var isClose = false

    static let size = CGSize(width: 393, height: 206)
    static let closeSize = CGSize(width: 393, height: 250)
    private var lean: CGFloat { isClose ? 0.6 : 0.42 }

    /// Länge eines Millimeters im Bild. Viele Scheiben werden kleiner, damit in der Mitte Stange zu sehen bleibt.
    private func unit(in size: CGSize) -> CGFloat {
        let whole = isClose ? Self.closeSize : Self.size
        let scale = min(size.width / whole.width, size.height / whole.height)
        let along = (1 - lean * lean).squareRoot()
        let u = (isClose ? 236 : 172) * scale / 450
        let load = plates.reduce(CGFloat(0)) { $0 + LoadBarMath.width($1.size) * along + 3 }
        let widest = isClose ? size.width * 0.6 : (size.width - 48 * size.width / whole.width) * 0.4
        let side = load + 52 * along + 30
        return side * u > widest ? widest / side : u
    }

    /// Halber Durchmesser des größten Teils: So tief unter der Mitte liegt die Hantel auf; ohne Scheiben auf dem Bund.
    func radius(in size: CGSize) -> CGFloat {
        let largest: CGFloat = plates.map { LoadBarMath.diameter($0.size) / 2 }.max() ?? 42
        return largest * unit(in: size)
    }

    func draw(in context: GraphicsContext, size: CGSize, colors: LoadColors) {
        guard size.width > 12, size.height > 6 else { return }
        let whole = isClose ? Self.closeSize : Self.size
        let scale = min(size.width / whole.width, size.height / whole.height)
        let left = (isClose ? 44 : 24) * size.width / whole.width
        // Nah gesehen liegt die Mitte der Stange rechts außerhalb des Bildes.
        let right = isClose ? size.width * 2.3 : size.width - left
        let sag = isClose ? 88 * scale * CGFloat(min(max(bend, 0), 0.7)) : 20 * scale * CGFloat(min(max(bend, 0), 1.4))
        // Die Scheiben stehen in der Höhe mittig, bei der leeren Stange die Stange selbst.
        let base = size.height / 2 + sag * (isClose ? 0.26 : plates.isEmpty ? 0.5 : 0)
        let curve = LoadBarCurve(left: left, right: right, base: base, rise: sag)
        let along = (1 - lean * lean).squareRoot()
        let u = unit(in: size)
        let load = plates.reduce(CGFloat(0)) { $0 + LoadBarMath.width($1.size) * along + 3 }
        let tail = 52 * u * along
        let sleeve = 25 * u
        let straight = LoadPainter(context: context, colors: colors, lean: lean, unit: u)

        // Alles steht senkrecht auf der gebogenen Stange.
        func tilted(at x: CGFloat) -> LoadPainter {
            let point = curve.point(x)
            var turned = straight
            turned.context.translateBy(x: point.x, y: point.y)
            turned.context.rotate(by: .radians(Double(atan(curve.slope(x)))))
            turned.context.translateBy(x: -point.x, y: -point.y)
            return turned
        }

        func collar(_ x: CGFloat) {
            let y = curve.point(x - 10 * u).y
            let painter = tilted(at: x - 10 * u)
            painter.cylinder(x, y, width: 20 * u, radius: 42 * u, LoadColors.steel)
            painter.disc(x - 20 * u, y, 42 * u, LoadColors.steelFace)
        }

        // Rechts: Hülse, Scheiben von außen nach innen, Bund.
        var x = right
        if !isClose {
            tilted(at: x - tail / 2).cylinder(x, curve.point(x - tail / 2).y, width: tail + 8 * u, radius: sleeve, LoadColors.steel)
            x -= tail
            for plate in plates.reversed() {
                let width = LoadBarMath.width(plate.size) * u * along
                let y = curve.point(x - width / 2).y
                tilted(at: x - width / 2).plate(x, y, width: width, radius: LoadBarMath.diameter(plate.size) / 2 * u, fresh: plate.fresh)
                x -= width + 3 * u
            }
            collar(x)
        }
        // Der Schaft in vier Tönen, dann wirkt er rund.
        let shaftEnd = isClose ? size.width + 20 : x - 20 * u - 6 * u
        let shaftStart = left + tail + load * u + 10 * u
        let tones: [(color: UInt32, width: CGFloat, lift: CGFloat)] = [(0x525C6A, 36, 0), (0x8E98A6, 30, -1.5), (0xC9D0D9, 21, -4), (0xF7F9FB, 8, -8)]
        let shaft = curve.path(from: shaftStart, to: shaftEnd)
        // Rechts steckt der Schaft mitten im Bund: rundes Ende, darunter ein weicher Schatten auf dessen Fläche.
        let joint = tilted(at: shaftEnd)
        let jointY = curve.point(shaftEnd).y
        joint.context.fill(joint.ellipse(shaftEnd + 2 * u, jointY + 2 * u, 21 * u), with: .color(LoadColors.hand.opacity(0.28)))
        for tone in tones {
            let color = Color(hex: tone.color)
            context.stroke(shaft.offsetBy(dx: 0, dy: tone.lift * u), with: .color(color), lineWidth: tone.width * u)
            joint.context.fill(joint.ellipse(shaftEnd, jointY + tone.lift * u, tone.width * u / 2), with: .color(color))
        }
        // Links: Bund, Scheiben von innen nach außen, Hülse.
        x = shaftStart + 10 * u
        collar(x)
        x -= 20 * u
        for (index, plate) in plates.enumerated() {
            let width = LoadBarMath.width(plate.size) * u * along
            let radius = LoadBarMath.diameter(plate.size) / 2 * u
            let next = plates.indices.contains(index + 1) ? LoadBarMath.diameter(plates[index + 1].size) / 2 * u : sleeve
            x -= 3 * u
            let y = curve.point(x - width / 2).y
            let painter = tilted(at: x - width / 2)
            painter.plate(x, y, width: width, radius: radius, fresh: plate.fresh)
            painter.shadow(x - width, y, radius: radius, next: next * 1.05)
            x -= width
        }
        let end = tilted(at: x - tail / 2)
        let endY = curve.point(x - tail / 2).y
        end.cylinder(x, endY, width: tail, radius: sleeve, LoadColors.steel)
        end.disc(x - tail, endY, sleeve, LoadColors.steelFace)
        end.context.fill(end.ellipse(x - tail, endY, sleeve * 0.3), with: .color(LoadColors.steelLine))
    }
}

/// Die übrigen Geräte, mittig in der Bildfläche.
struct GearDrawing {
    let gear: Gear
    /// Gewicht als Text auf Hantel und Kugel.
    var number: String?
    /// Gewicht in der gewählten Einheit, für die Platten im Block.
    var load: Double = 0
    var previous: Double?

    private static let lean: CGFloat = 0.5
    private var share: Double { LoadBarMath.share(load: load, previous: previous) }

    /// Breite des Bildes im Verhältnis zu seiner Höhe.
    private var breadth: CGFloat {
        switch gear {
        case .mat: return 1.28
        case .dumbbell: return 0.96
        case .kettlebell, .stack: return 0.76
        default: return 0.6
        }
    }

    func draw(in context: GraphicsContext, size: CGSize, colors: LoadColors) {
        // In der Höhe gezeichnet; ein zu schmaler Rahmen verkleinert das Bild.
        let high = min(size.height, size.width / breadth)
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        switch gear {
        case .dumbbell: dumbbell(context, high: high, center: center, colors: colors)
        case .kettlebell: kettlebell(context, high: high, center: center, colors: colors)
        case .stack: stack(context, high: high, center: center, colors: colors)
        case .mat: mat(context, high: high, center: center, colors: colors)
        case .watch: watch(context, high: high, center: center, colors: colors)
        case .barbell, .pin, .disc: break
        }
    }

    private func dumbbell(_ context: GraphicsContext, high: CGFloat, center: CGPoint, colors: LoadColors) {
        let radius = high * 0.30
        // Schmale Köpfe und ein langer Griff, sonst sähe man nur zwei Zylinder.
        let painter = LoadPainter(context: context, colors: colors, lean: 0.4, unit: radius / 112)
        let width = radius * 0.3
        let grip = radius * 1.6
        let total = 2 * width + grip
        let right = center.x + total / 2
        painter.plate(right, center.y, width: width, radius: radius, fresh: share, hasHub: false, isFar: true)
        // Der Griff steckt in den Köpfen: hinten ein Bund mit Schatten auf der Fläche, vorn liegt der Schatten des Kopfes auf dem Griff.
        let far = right - width
        let bund = radius * 0.13
        painter.shadow(far, center.y, radius: radius, next: radius * 0.42, color: colors.cast)
        painter.cylinder(far, center.y, width: bund, radius: radius * 0.3, LoadColors.steel)
        painter.disc(far - bund, center.y, radius * 0.3, LoadColors.steelFace)
        painter.cylinder(far - bund, center.y, width: grip - bund + 4, radius: radius * 0.2, LoadColors.steel)
        let near = far - grip
        let dim = Gradient(colors: [LoadColors.hand.opacity(0.55), LoadColors.hand.opacity(0)])
        context.fill(Path(CGRect(x: near, y: center.y - radius * 0.2, width: radius * 0.75, height: radius * 0.4)),
                     with: .linearGradient(dim, startPoint: CGPoint(x: near, y: 0), endPoint: CGPoint(x: near + radius * 0.75, y: 0)))
        painter.plate(near, center.y, width: width, radius: radius, fresh: share, hasHub: false)
        if radius > 30, let number {
            painter.text(number, x: right - total, y: center.y, offset: 0, size: radius * 0.62, color: colors.plate.number)
        }
    }

    private func kettlebell(_ context: GraphicsContext, high: CGFloat, center: CGPoint, colors: LoadColors) {
        let radius = high * 0.33
        let tone = colors.plate
        let painter = LoadPainter(context: context, colors: colors, lean: 1, unit: radius / 112)
        let x = center.x
        let y = center.y + high / 2 - radius - high * 0.04
        var handle = Path()
        handle.move(to: CGPoint(x: x - radius * 0.55, y: y - radius * 0.62))
        handle.addCurve(to: CGPoint(x: x + radius * 0.55, y: y - radius * 0.62), control1: CGPoint(x: x - radius * 1.05, y: y - radius * 2.05),
                        control2: CGPoint(x: x + radius * 1.05, y: y - radius * 2.05))
        context.stroke(handle, with: .color(tone.bottom), lineWidth: radius * 0.34)
        context.stroke(handle.offsetBy(dx: -radius * 0.03, dy: -radius * 0.04), with: .color(tone.side), lineWidth: radius * 0.24)
        context.stroke(handle.offsetBy(dx: -radius * 0.05, dy: -radius * 0.08), with: .color(tone.top), lineWidth: radius * 0.07)
        // Kugel mit flachem Boden.
        var ball = context
        ball.clip(to: Path(CGRect(x: x - radius, y: y - radius, width: 2 * radius, height: radius * 1.86)))
        let light = Gradient(stops: [.init(color: tone.top, location: 0), .init(color: tone.side, location: 0.45), .init(color: tone.bottom, location: 1)])
        ball.fill(painter.ellipse(x, y, radius),
                  with: .radialGradient(light, center: CGPoint(x: x - radius * 0.28, y: y - radius * 0.44), startRadius: 0, endRadius: radius * 1.7))
        if share > 0 { painter.disc(x, y, radius * 0.62, colors.fresh.faces) }
        let inner = share > 0 ? min(CGFloat((1 - share).squareRoot()), 0.88) : 1
        painter.disc(x, y, radius * 0.62 * inner, tone.wells)
        if radius > 30, let number {
            painter.text(number, x: x, y: y, offset: 0, size: radius * 0.56, color: tone.number)
        }
    }

    /// Gewichtsblock: Die gehobenen Platten sind das Gewicht von heute, die unterste davon ist orange, wenn es mehr geworden ist.
    private func stack(_ context: GraphicsContext, high: CGFloat, center: CGPoint, colors: LoadColors) {
        let raised = StackMath.raised(max(load, 0.1))
        let fresh = StackMath.fresh(load, previous: previous)
        let plate = high * 0.056
        let width = high * 0.5
        let depth = width * 0.24
        let left = center.x - (width - depth) / 2
        let origin = center.y - high / 2
        let top = origin + high * 0.12
        let painter = LoadPainter(context: context, colors: colors, lean: Self.lean, unit: high / 450)

        func slab(_ y: CGFloat, height: CGFloat) -> (front: Path, side: Path) {
            var side = Path()
            side.move(to: CGPoint(x: left, y: y))
            side.addLine(to: CGPoint(x: left - depth, y: y - depth * 0.32))
            side.addLine(to: CGPoint(x: left - depth, y: y - depth * 0.32 + height))
            side.addLine(to: CGPoint(x: left, y: y + height))
            side.closeSubpath()
            return (Path(CGRect(x: left, y: y, width: width, height: height)), side)
        }
        func lid(_ y: CGFloat) -> Path {
            var path = Path()
            path.move(to: CGPoint(x: left, y: y))
            path.addLine(to: CGPoint(x: left - depth, y: y - depth * 0.32))
            path.addLine(to: CGPoint(x: left - depth + width, y: y - depth * 0.32))
            path.addLine(to: CGPoint(x: left + width, y: y))
            path.closeSubpath()
            return path
        }
        func lifted(_ y: CGFloat, height: CGFloat, tone: LoadTone) {
            let shape = slab(y, height: height)
            let middle = y + height / 2
            context.fill(shape.front, with: LoadPainter.shading(tone.faces, y: middle, radius: height / 2))
            context.fill(shape.side, with: LoadPainter.shading(tone.sides, y: middle, radius: height))
            context.fill(Path(CGRect(x: left, y: y, width: width, height: 1)), with: .color(tone.edge))
        }

        for x in [left + width * 0.12, left + width * 0.8] {
            context.fill(Path(CGRect(x: x, y: origin + high * 0.03, width: high * 0.02, height: high * 0.94)), with: .color(Brand.steel))
        }
        context.fill(Path(CGRect(x: left + width * 0.47, y: origin, width: high * 0.018, height: high * 0.12)), with: .color(colors.plate.side))
        var y = top
        for index in 0..<StackMath.plates {
            if index < raised {
                let part = CGFloat(min(1, max(0, fresh - Double(raised - 1 - index))))
                lifted(y, height: plate, tone: part > 0.999 ? colors.fresh : colors.plate)
                if part > 0, part <= 0.999 { lifted(y + plate * (1 - part), height: plate * part, tone: colors.fresh) }
                if index == 0 { context.fill(lid(y), with: .color(colors.plate.top)) }
                if index == raised - 1 {
                    let pin = CGRect(x: left + width * 0.62, y: y + plate * 0.28, width: width * 0.5, height: plate * 0.44)
                    context.fill(Path(roundedRect: pin, cornerRadius: plate * 0.2),
                                 with: LoadPainter.shading(LoadColors.steel, y: pin.midY, radius: pin.height / 2))
                    var knob = painter
                    knob.context.translateBy(x: left + width * 1.14, y: y + plate * 0.5)
                    knob.context.fill(Path(ellipseIn: CGRect(x: -plate * 0.52, y: -plate * 0.52, width: plate * 1.04, height: plate * 1.04)),
                                      with: LoadPainter.shading(colors.plate.sides, y: 0, radius: plate * 0.52))
                }
            } else {
                if index == raised { y += high * 0.09 }
                let shape = slab(y, height: plate)
                context.fill(shape.front, with: .color(Brand.oldArc))
                context.fill(shape.side, with: .color(Brand.steel.opacity(0.7)))
                if index == raised { context.fill(lid(y), with: .color(Brand.line)) }
            }
            y += plate + high * 0.012
        }
    }

    /// Gerollte Matte für alles mit dem eigenen Körper.
    private func mat(_ context: GraphicsContext, high: CGFloat, center: CGPoint, colors: LoadColors) {
        let radius = high * 0.3
        let tone = colors.plate
        let painter = LoadPainter(context: context, colors: colors, lean: Self.lean, unit: radius / 112)
        let width = high * 0.95
        let right = center.x + width / 2 - radius * 0.12
        let front = right - width
        let y = center.y
        painter.cylinder(right, y, width: width, radius: radius, tone.sides)
        // Zwei Bänder, die die Rolle halten.
        for share in [CGFloat(0.28), 0.72] {
            let x = front + width * share + radius * 0.16
            let wide = radius * Self.lean
            var band = Path()
            band.move(to: CGPoint(x: x, y: y - radius))
            band.addCurve(to: CGPoint(x: x + wide, y: y), control1: CGPoint(x: x + wide * 0.5523, y: y - radius),
                          control2: CGPoint(x: x + wide, y: y - radius * 0.5523))
            band.addCurve(to: CGPoint(x: x, y: y + radius), control1: CGPoint(x: x + wide, y: y + radius * 0.5523),
                          control2: CGPoint(x: x + wide * 0.5523, y: y + radius))
            context.stroke(band, with: .color(tone.top), lineWidth: radius * 0.13)
        }
        painter.disc(front, y, radius, tone.faces)
        var spiral = Path()
        let turns = 4.4 * 2 * Double.pi
        for step in 0...230 {
            let angle = turns * Double(step) / 230
            let reach = Double(radius) * (0.1 + 0.86 * angle / turns)
            let point = CGPoint(x: front + CGFloat(cos(angle) * reach) * Self.lean, y: y + CGFloat(sin(angle) * reach))
            if step == 0 { spiral.move(to: point) } else { spiral.addLine(to: point) }
        }
        context.stroke(spiral, with: .color(tone.edge.opacity(0.75)), lineWidth: max(radius * 0.035, 0.8))
        painter.ring(front, y, radius - 0.8, tone.edges, width: 1.4)
    }

    /// Stoppuhr für Ausdauer.
    private func watch(_ context: GraphicsContext, high: CGFloat, center: CGPoint, colors: LoadColors) {
        let radius = high * 0.36
        let painter = LoadPainter(context: context, colors: colors, lean: Self.lean, unit: radius / 225)
        let width = radius * 0.3
        let right = center.x + width / 2
        let front = right - width
        let y = center.y + high * 0.05
        let button = CGRect(x: right - width * 0.5 - radius * 0.09, y: y - radius * 1.27, width: radius * 0.18, height: radius * 0.36)
        context.fill(Path(roundedRect: button, cornerRadius: radius * 0.04),
                     with: LoadPainter.shading(LoadColors.steel, y: button.midY, radius: button.height / 2))
        painter.plate(right, y, width: width, radius: radius, hasHub: false)
        painter.disc(front, y, radius * 0.76, LoadColors.steelFace)
        func spot(_ angle: Double, _ reach: CGFloat) -> CGPoint {
            CGPoint(x: front + CGFloat(sin(angle)) * radius * reach * Self.lean, y: y - CGFloat(cos(angle)) * radius * reach)
        }
        for hour in 0..<12 {
            let angle = Double(hour) * .pi / 6
            var mark = Path()
            mark.move(to: spot(angle, 0.62))
            mark.addLine(to: spot(angle, 0.7))
            context.stroke(mark, with: .color(LoadColors.hand), lineWidth: radius * (hour % 3 == 0 ? 0.04 : 0.02))
        }
        var hand = Path()
        hand.move(to: CGPoint(x: front, y: y))
        hand.addLine(to: spot(.pi * 0.68, 0.54))
        context.stroke(hand, with: .color(LoadColors.hand), style: StrokeStyle(lineWidth: radius * 0.055, lineCap: .round))
        context.fill(painter.ellipse(front, y, radius * 0.07), with: .color(LoadColors.hand))
    }
}
