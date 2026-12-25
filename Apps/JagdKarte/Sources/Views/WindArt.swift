import SwiftUI
import PhotoCore

// Das Bild der App: ein Revier mit fester Grenze, Sitze als runde Zeichen und die Witterungsfahne, die jeder Sitz heute zieht.
// Dieselbe Form steht auf der echten Karte (MapScreen), in jedem gezeichneten Revier (RevierPicture) und in der Sitzscheibe (WindCompass).

/// Gemeinsame Zeichenteile für alle Bilder der App.
enum WindArt {
    /// Punkt der Fahnenform (längs, quer; 1 = ganze Länge) auf dem Bildschirm.
    static func place(_ p: CGPoint, from c: CGPoint, length: CGFloat, bearing: Double) -> CGPoint {
        let a = CGFloat((bearing - 90) * .pi / 180)
        let x = p.x * length, y = p.y * length
        return CGPoint(x: c.x + x * cos(a) - y * sin(a), y: c.y + x * sin(a) + y * cos(a))
    }

    /// Witterungsfahne: am Sitz dicht, nach außen auslaufend; `bearing` ist die Richtung, in die der Geruch zieht.
    static func plume(_ ctx: GraphicsContext, at c: CGPoint, length: CGFloat, bearing: Double, color: Color, lineWidth: CGFloat = 1.5) {
        var shape = Path()
        shape.move(to: c)
        for p in ScentPlume.outline { shape.addLine(to: place(p, from: c, length: length, bearing: bearing)) }
        shape.closeSubpath()
        let tip = place(CGPoint(x: 1, y: 0), from: c, length: length, bearing: bearing)
        let fade = Gradient(colors: [color.opacity(0.75), color.opacity(0.38), color.opacity(0.10)])
        ctx.fill(shape, with: .linearGradient(fade, startPoint: c, endPoint: tip))
        // Kleine Fahnen bleiben ohne Fäden, sonst verschwimmen sie.
        guard length > 64 else { return }
        for thread in ScentPlume.threads {
            var line = Path()
            line.addLines(thread.map { place($0, from: c, length: length, bearing: bearing) })
            ctx.stroke(line, with: .color(color.opacity(0.85)), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
        }
    }

    /// Feine Windfäden über den Grund, in Zugrichtung. Ohne Wind gibt es keine.
    static func field(_ ctx: GraphicsContext, size: CGSize, bearing: Double, gap: CGFloat = 26) {
        let a = CGFloat((bearing - 90) * .pi / 180)
        let reach = hypot(size.width, size.height)
        let mid = CGPoint(x: size.width / 2, y: size.height / 2)
        let rows = Int((reach / 2 / gap).rounded(.up))
        var lines = Path()
        for k in -rows...rows {
            let base = CGFloat(k) * gap
            let shift = CGFloat(((k * 79) % 100 + 100) % 100)
            var start = -reach / 2 - shift
            while start < reach / 2 {
                for i in 0...12 {
                    let x = start + 76 * CGFloat(i) / 12
                    let y = base + sin(x / 19 + CGFloat(k)) * 2.6
                    let p = CGPoint(x: mid.x + x * cos(a) - y * sin(a), y: mid.y + x * sin(a) + y * cos(a))
                    if i == 0 { lines.move(to: p) } else { lines.addLine(to: p) }
                }
                start += 120
            }
        }
        ctx.stroke(lines, with: .color(AppRecipe.windLine), style: StrokeStyle(lineWidth: 1.2, lineCap: .round))
    }

    /// Zeichen eines Sitzes: gefüllt in der Windfarbe, mit Haken, Welle oder Kreuz (auch ohne Farben lesbar).
    static func mark(_ ctx: GraphicsContext, at c: CGPoint, radius r: CGFloat, fit: WindFit) {
        let disc = Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r))
        let color = fit == .unknown ? AppRecipe.ink : AppRecipe.flagColor(fit)
        ctx.fill(disc, with: .color(color))
        ctx.stroke(disc, with: .color(AppRecipe.card), lineWidth: max(1.5, r * 0.18))
        guard let glyph = glyph(fit, center: c, radius: r) else { return }
        ctx.stroke(glyph, with: .color(AppRecipe.card), style: StrokeStyle(lineWidth: max(1.6, r * 0.2), lineCap: .round, lineJoin: .round))
    }

    private static func glyph(_ fit: WindFit, center c: CGPoint, radius r: CGFloat) -> Path? {
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: c.x + x * r, y: c.y + y * r) }
        var path = Path()
        switch fit {
        case .good:
            path.move(to: p(-0.38, 0.03))
            path.addLine(to: p(-0.08, 0.33))
            path.addLine(to: p(0.42, -0.3))
        case .borderline:
            path.move(to: p(-0.48, 0.02))
            path.addQuadCurve(to: p(0, 0.02), control: p(-0.24, -0.42))
            path.addQuadCurve(to: p(0.48, 0.02), control: p(0.24, 0.46))
        case .bad:
            path.move(to: p(-0.3, -0.3))
            path.addLine(to: p(0.3, 0.3))
            path.move(to: p(0.3, -0.3))
            path.addLine(to: p(-0.3, 0.3))
        case .unknown:
            return nil
        }
        return path
    }
}

/// Bringt Koordinaten eines Reviers maßstabsgetreu in eine Bildfläche (Norden oben).
struct RevierFit {
    private let midLat: Double
    private let midLon: Double
    /// Längengrade werden zum Pol hin schmaler: mit cos(Breite) ausgleichen, sonst ist das Revier zu breit.
    private let narrow: Double
    /// Bildpunkte je Breitengrad.
    let scale: Double
    private let mid: CGPoint

    init?(_ points: [Coord], size: CGSize, padding: CGFloat, shift: CGFloat = 0) {
        guard points.count >= 3,
              let minLat = points.map(\.lat).min(), let maxLat = points.map(\.lat).max(),
              let minLon = points.map(\.lon).min(), let maxLon = points.map(\.lon).max() else { return nil }
        midLat = (minLat + maxLat) / 2
        midLon = (minLon + maxLon) / 2
        narrow = cos(midLat * .pi / 180)
        let w = max((maxLon - minLon) * narrow, 1e-9), h = max(maxLat - minLat, 1e-9)
        scale = min(Double(max(size.width - 2 * padding, 8)) / w, Double(max(size.height - 2 * padding, 8)) / h)
        mid = CGPoint(x: size.width / 2 + shift, y: size.height / 2)
    }

    /// Ausschnitt um einen Punkt, `radius` Bildpunkte entsprechen `meters` Metern.
    init(around c: Coord, meters: Double, radius: CGFloat, mid: CGPoint) {
        midLat = c.lat
        midLon = c.lon
        narrow = cos(c.lat * .pi / 180)
        scale = Double(radius) / (meters / 111_320)
        self.mid = mid
    }

    func point(_ c: Coord) -> CGPoint {
        CGPoint(x: mid.x + CGFloat((c.lon - midLon) * narrow * scale), y: mid.y - CGFloat((c.lat - midLat) * scale))
    }

    func length(meters: Double) -> CGFloat { CGFloat(meters / 111_320 * scale) }

    func path(_ points: [Coord]) -> Path {
        var p = Path()
        p.addLines(points.map { point($0) })
        p.closeSubpath()
        return p
    }
}

/// Das Revier als Bild: Grenze, Sitze mit ihrer Witterungsfahne oder die Orte der Strecke. Keine erfundenen Wege oder Wälder.
struct RevierPicture: View {
    struct Seat {
        var coord: Coord
        var name: String
        var goodWinds: [WindDir]

        init(coord: Coord, name: String, goodWinds: [WindDir]) {
            self.coord = coord
            self.name = name
            self.goodWinds = goodWinds
        }

        init(_ f: Facility) { self.init(coord: f.coord, name: f.name, goodWinds: f.goodWinds) }
    }

    let boundary: [Coord]
    var seats: [Seat] = []
    var wind: WindDir?
    /// Orte von Abschüssen oder Sichtungen; dann treten die Sitze zurück (außer mit `keepsSeats`).
    var spots: [Coord]?
    var keepsSeats = false
    var showsNames = false
    var markRadius: CGFloat = 11
    var padding: CGFloat = 26
    /// Verschiebt das Revier nach links und zeigt daneben ein zweites, noch leeres (Bezahlseite).
    var showsNeighbour = false
    /// Noch kein Revier: nur ein gestrichelter Umriss.
    var isPlaceholder = false

    var body: some View {
        Canvas { ctx, size in
            let shift: CGFloat = showsNeighbour ? -size.width * 0.16 : 0
            if let wind { WindArt.field(ctx, size: size, bearing: wind.scentDegrees) }
            guard let fit = RevierFit(boundary, size: size, padding: padding, shift: shift) else { return }
            let border = fit.path(boundary)
            if showsNeighbour {
                let move = CGAffineTransform(translationX: size.width * 0.56, y: -size.height * 0.2)
                ctx.stroke(border.applying(move), with: .color(AppRecipe.ink.opacity(0.75)), style: Self.dashed)
            }
            if isPlaceholder {
                ctx.stroke(border, with: .color(AppRecipe.ink.opacity(0.75)), style: Self.dashed)
                return
            }
            ctx.fill(border, with: .color(AppRecipe.land))
            ctx.stroke(border, with: .color(AppRecipe.ink), style: StrokeStyle(lineWidth: 2.5, lineJoin: .round))
            if spots == nil || keepsSeats { drawSeats(ctx, fit) }
            if let spots { drawSpots(ctx, spots.map { fit.point($0) }) }
        }
        .background(AppRecipe.ground)
        .accessibilityHidden(true)
    }

    private static let dashed = StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round, dash: [2, 7])

    private func drawSpots(_ ctx: GraphicsContext, _ points: [CGPoint]) {
        for p in points {
            let dot = Path(ellipseIn: CGRect(x: p.x - 6.5, y: p.y - 6.5, width: 13, height: 13))
            ctx.fill(dot, with: .color(AppRecipe.ink))
            ctx.stroke(dot, with: .color(AppRecipe.card), lineWidth: 2)
        }
    }

    private func drawSeats(_ ctx: GraphicsContext, _ fit: RevierFit) {
        let length = min(fit.length(meters: ScentFlag.length), markRadius * 9)
        if let wind {
            for s in seats {
                let rating = WindFit.rate(wind: wind, good: s.goodWinds)
                let color = rating == .unknown ? AppRecipe.ink : AppRecipe.flagColor(rating)
                WindArt.plume(ctx, at: fit.point(s.coord), length: length, bearing: wind.scentDegrees, color: color)
            }
        }
        var taken: [CGRect] = []
        for s in seats {
            let p = fit.point(s.coord)
            WindArt.mark(ctx, at: p, radius: markRadius, fit: WindFit.rate(wind: wind, good: s.goodWinds))
            taken.append(CGRect(x: p.x - markRadius, y: p.y - markRadius, width: 2 * markRadius, height: 2 * markRadius))
        }
        guard showsNames else { return }
        for s in seats {
            let p = fit.point(s.coord)
            let text = ctx.resolve(Text(s.name).font(.custom(JKFont.strong, fixedSize: 14)).foregroundColor(AppRecipe.ink))
            let size = text.measure(in: CGSize(width: 220, height: 40))
            let box = CGRect(x: p.x - size.width / 2, y: p.y + markRadius + 5, width: size.width, height: size.height)
            // Zwei Namen übereinander wären beide unlesbar: der zweite entfällt.
            guard !taken.contains(where: { $0.intersects(box) }) else { continue }
            taken.append(box)
            let plate = Path(roundedRect: box.insetBy(dx: -4, dy: -1), cornerRadius: 5)
            ctx.fill(plate, with: .color(AppRecipe.land.opacity(0.85)))
            ctx.draw(text, in: box)
        }
    }
}

extension RevierPicture {
    /// Das Beispiel-Revier aus `DemoData` für Begrüßung, Leerzustände und die Bezahlseite ohne eigenes Revier.
    static let sampleBoundary = DemoData.boundary
    static var sampleSeats: [Seat] {
        DemoData.seats.filter { $0.kind.isSeat }.map { Seat(coord: $0.coord, name: $0.name, goodWinds: $0.winds) }
    }
}

/// Sitzscheibe: der Sitz in der Mitte, außen grün die guten Windrichtungen, innen die Witterungsfahne von heute.
/// Groß (`rim`) mit Himmelsrichtungen, Windmarke und dem Stück Revier rund um den Sitz, wie durch eine Lupe.
struct WindCompass: View {
    let good: [WindDir]
    let wind: WindDir?
    var size: CGFloat = 44
    /// Nur den Wind zeigen, ohne Urteil über einen Sitz (Wind-Kopf, Windwahl).
    var neutral = false
    var rim = false
    var strength: Int?
    var boundary: [Coord] = []
    var center: Coord?
    var others: [RevierPicture.Seat] = []

    /// So viel Gelände zeigt die große Scheibe vom Sitz bis zum Rand.
    private static let reach = 690.0

    var body: some View {
        let fit = WindFit.rate(wind: wind, good: good)
        Canvas { ctx, sz in
            let c = CGPoint(x: sz.width / 2, y: sz.height / 2)
            let r = min(sz.width, sz.height) / 2 - (rim ? 42 : 1.5)
            let ring = Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r))
            var inner = ctx
            inner.clip(to: ring)
            inner.fill(ring, with: .color(AppRecipe.ground))
            if rim, let wind { WindArt.field(inner, size: sz, bearing: wind.scentDegrees, gap: 24) }
            if let center, boundary.count >= 3 { drawLand(inner, center: center, mid: c, radius: r) }
            drawGoodWinds(inner, mid: c, radius: r)
            let color: Color = neutral || fit == .unknown ? AppRecipe.ink : AppRecipe.flagColor(fit)
            if let wind {
                WindArt.plume(inner, at: c, length: r * 0.86, bearing: wind.scentDegrees, color: color, lineWidth: rim ? 2 : 1.5)
            }
            ctx.stroke(ring, with: .color(AppRecipe.ink), lineWidth: rim ? 2.5 : (sz.width > 80 ? 2 : 1.25))
            if rim {
                WindArt.mark(ctx, at: c, radius: 18, fit: neutral ? .unknown : fit)
                drawRim(ctx, mid: c, radius: r)
            } else {
                let dot = max(3, sz.width * 0.075)
                let circle = Path(ellipseIn: CGRect(x: c.x - dot, y: c.y - dot, width: 2 * dot, height: 2 * dot))
                ctx.fill(circle, with: .color(color))
                ctx.stroke(circle, with: .color(AppRecipe.card), lineWidth: max(1, dot * 0.3))
            }
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(fit.title)
    }

    private func drawLand(_ ctx: GraphicsContext, center: Coord, mid: CGPoint, radius r: CGFloat) {
        let map = RevierFit(around: center, meters: Self.reach, radius: r, mid: mid)
        let border = map.path(boundary)
        ctx.fill(border, with: .color(AppRecipe.land))
        ctx.stroke(border, with: .color(AppRecipe.ink), style: StrokeStyle(lineWidth: 2.5, lineJoin: .round))
        for s in others {
            WindArt.mark(ctx, at: map.point(s.coord), radius: 8, fit: WindFit.rate(wind: wind, good: s.goodWinds))
        }
    }

    /// Kompass: 0° = Norden oben, im Uhrzeigersinn; Bogen ±22,5° um die Richtung, aus der der Wind kommen soll.
    private func drawGoodWinds(_ ctx: GraphicsContext, mid c: CGPoint, radius r: CGFloat) {
        let width: CGFloat = rim ? 13 : max(4, r * 0.2)
        for d in good {
            var arc = Path()
            arc.addArc(center: c, radius: r - width / 2, startAngle: .degrees(d.degrees - 112.5), endAngle: .degrees(d.degrees - 67.5), clockwise: false)
            ctx.stroke(arc, with: .color(AppRecipe.flagColor(.good)), lineWidth: width)
        }
    }

    /// Himmelsrichtungen außen; wo der Wind herkommt, steht statt des Buchstabens die Windmarke („SW 3“).
    private func drawRim(_ ctx: GraphicsContext, mid c: CGPoint, radius r: CGFloat) {
        for d in [WindDir.n, .e, .s, .w] where d != wind {
            let p = WindArt.place(CGPoint(x: 1, y: 0), from: c, length: r + 17, bearing: d.degrees)
            ctx.draw(Text(d.title).font(.custom(JKFont.strong, fixedSize: 15)).foregroundColor(Color.readableSecondary), at: p)
        }
        guard let wind else { return }
        let tip = WindArt.place(CGPoint(x: 1, y: 0), from: c, length: r - 11, bearing: wind.degrees)
        let left = WindArt.place(CGPoint(x: 1, y: 0), from: c, length: r + 11, bearing: wind.degrees - 5.5)
        let right = WindArt.place(CGPoint(x: 1, y: 0), from: c, length: r + 11, bearing: wind.degrees + 5.5)
        var arrow = Path()
        arrow.addLines([tip, left, right])
        arrow.closeSubpath()
        ctx.fill(arrow, with: .color(AppRecipe.ink))
        ctx.stroke(arrow, with: .color(AppRecipe.page), style: StrokeStyle(lineWidth: 2, lineJoin: .round))
        let isDiagonal = [WindDir.ne, .se, .sw, .nw].contains(wind)
        let p = WindArt.place(CGPoint(x: 1, y: 0), from: c, length: r + (isDiagonal ? 36 : 26), bearing: wind.degrees)
        let label = Text(WindText.short(wind, strength)).font(.custom(JKFont.strong, fixedSize: 20)).foregroundColor(AppRecipe.ink)
        ctx.draw(label, at: p)
    }
}

/// Acht große Windrichtungen rund um die Scheibe, auch mit Handschuhen zu treffen (je 64 pt). Bei sehr großer Schrift ein Raster.
struct WindRose: View {
    /// Wind von heute (Windwahl) oder `nil` (gute Richtungen eines Sitzes).
    let wind: WindDir?
    let good: [WindDir]
    let isOn: (WindDir) -> Bool
    let action: (WindDir) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(spacing: 16) {
                disc(132)
                WindGrid(isOn: isOn, action: action)
            }
        } else {
            ZStack {
                disc(170)
                ForEach(WindDir.allCases) { d in
                    let p = WindArt.place(CGPoint(x: 1, y: 0), from: .zero, length: 126, bearing: d.degrees)
                    RoseButton(title: d.title, name: d.longTitle, selected: isOn(d)) {
                        Haptics.tick()
                        action(d)
                    }
                    .offset(x: p.x, y: p.y)
                }
            }
            .frame(width: 320, height: 320)
        }
    }

    private func disc(_ size: CGFloat) -> some View {
        WindCompass(good: good, wind: wind, size: size, neutral: true).accessibilityHidden(true)
    }
}

private struct RoseButton: View {
    let title: String
    let name: String
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title).font(JKFont.heading(20))
                .foregroundStyle(selected ? AppRecipe.onInk : AppRecipe.ink)
                .frame(width: 64, height: 64)
                .background(selected ? AppRecipe.ink : AppRecipe.card, in: Circle())
                .overlay(Circle().strokeBorder(selected ? Color.clear : AppRecipe.chipLine, lineWidth: 1))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityLabel(name)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// Der Tag als Lichtband: Nacht, Dämmerung, Büchsenlicht, Dämmerung, Nacht, mit einer Marke für jetzt.
struct DaylightBand: View {
    let day: Astro.Day
    /// `nil` an anderen Tagen.
    let now: Date?

    var body: some View {
        Canvas { ctx, size in
            guard let scale = DaylightScale(day) else { return }
            let bar = CGRect(x: 0, y: 7, width: size.width, height: size.height - 14)
            let shape = Path(roundedRect: bar, cornerRadius: 9)
            let stops: [Gradient.Stop] = [
                .init(color: AppRecipe.night, location: 0),
                .init(color: AppRecipe.night, location: scale.dawn),
                .init(color: AppRecipe.twilight, location: scale.dawn),
                .init(color: AppRecipe.light, location: scale.sunrise),
                .init(color: AppRecipe.light, location: scale.sunset),
                .init(color: AppRecipe.twilight, location: scale.dusk),
                .init(color: AppRecipe.night, location: scale.dusk),
                .init(color: AppRecipe.night, location: 1)
            ]
            ctx.fill(shape, with: .linearGradient(Gradient(stops: stops), startPoint: .zero, endPoint: CGPoint(x: size.width, y: 0)))
            guard let now else { return }
            let x = min(max(scale.position(now) * size.width, 3), size.width - 3)
            let needle = Path(roundedRect: CGRect(x: x - 2.5, y: 0, width: 5, height: size.height), cornerRadius: 2.5)
            ctx.stroke(needle, with: .color(AppRecipe.page), lineWidth: 4)
            ctx.fill(needle, with: .color(AppRecipe.ink))
        }
        .frame(height: 48)
        .accessibilityHidden(true)
    }
}

/// Lage der Tageszeiten auf dem Lichtband (0…1), von einer Dreiviertelstunde vor Dämmerungsbeginn bis nach Beginn der Nachtzeit.
struct DaylightScale {
    private let start: TimeInterval
    private let length: TimeInterval
    let dawn: CGFloat
    let sunrise: CGFloat
    let sunset: CGFloat
    let dusk: CGFloat

    init?(_ day: Astro.Day) {
        guard let first = day.civilDawn, let up = day.sunrise, let down = day.sunset, let last = day.civilDusk,
              first < up, up < down, down < last else { return nil }
        let from = first.timeIntervalSince1970 - 45 * 60
        let to = max(day.nightStarts ?? last, last).timeIntervalSince1970 + 15 * 60
        start = from
        length = to - from
        func at(_ d: Date) -> CGFloat { CGFloat((d.timeIntervalSince1970 - from) / (to - from)) }
        dawn = at(first)
        sunrise = at(up)
        sunset = at(down)
        dusk = at(last)
    }

    func position(_ d: Date) -> CGFloat { min(max(CGFloat((d.timeIntervalSince1970 - start) / length), 0), 1) }
}
