import SwiftUI

/// Rechnung hinter dem Geburtsrad: Zeichen auseinanderrücken, die sich überdecken würden, und den angetippten Planeten finden.
enum WheelLayout {
    /// Winkel (Grad), an denen die Zeichen stehen: Reihenfolge bleibt, Mindestabstand `gap`, möglichst nah am echten Ort.
    static func spread(_ longitudes: [Planet: Double], gap: Double) -> [Planet: Double] {
        let order = longitudes.sorted { $0.value == $1.value ? $0.key.rawValue < $1.key.rawValue : $0.value < $1.value }
        guard order.count > 1 else { return longitudes }
        let gap = min(gap, 340 / Double(order.count))
        var at = order.map(\.value)
        for _ in 0..<400 {
            var moved = false
            for i in at.indices {
                let j = (i + 1) % at.count
                let next = at[j] + (j == 0 ? 360 : 0)
                let missing = gap - (next - at[i])
                if missing > 0.01 {
                    at[i] -= missing / 2
                    at[j] += missing / 2
                    moved = true
                }
            }
            if !moved { break }
        }
        return Dictionary(uniqueKeysWithValues: zip(order.map(\.key), at.map(Ephemeris.norm)))
    }

    /// Winkel auf dem Bildschirm (Bogenmaß, 0 = rechts, gegen den Uhrzeigersinn): Aszendent links, Tierkreis gegen den Uhrzeigersinn.
    static func angle(_ longitude: Double, ascendant: Double) -> Double { (180 + longitude - ascendant) * .pi / 180 }

    static func point(_ longitude: Double, ascendant: Double, radius: CGFloat, center: CGPoint) -> CGPoint {
        let a = angle(longitude, ascendant: ascendant)
        return CGPoint(x: center.x + radius * CGFloat(cos(a)), y: center.y - radius * CGFloat(sin(a)))
    }
}

/// Geburtsrad (D4) als Himmel im Augenblick der Geburt: oben, was über dem Horizont stand, unten, was darunter lag, links Osten.
/// Jeder Planet ist ein oranger Punkt an seiner Stelle, eine kurze Linie führt nach außen zu seinem Namen. Mit `showsAll` stehen Zeichen
/// statt Namen da, auch die des Tierkreises; Antippen nennt sie beim Namen. Mit `other` liegt die zweite Person im äußeren Ring. Gezeichnet wird nur, was sicher ist: Ohne Geburtszeit gibt es keinen
/// Horizont, und der Mond fehlt (auf beiden Seiten).
struct BirthWheel: View {
    let chart: NatalChart
    var other: NatalChart?
    /// Alle Zeichen von Planeten und Tierkreis. Sonst steht jeder Planet mit seinem Namen da (`WheelNames`).
    var showsAll = true
    @Binding var selected: Planet?
    /// Hervorgehoben, solange nichts angetippt ist: der Planet, dessen Deutung unter dem Rad steht.
    var resting: Planet?
    @State private var pickedSign: Sign?
    @State private var memo = WheelNamesMemo()

    /// Alle Maße gelten für 393 pt Breite und wachsen mit ihr.
    static let radius: CGFloat = 164
    static let aspect: CGFloat = 393 / 344
    /// Mit Namen außen ist die Scheibe kleiner und braucht weniger Höhe.
    static let namedAspect: CGFloat = 393 / 306

    private var offset: Double { chart.ascendant ?? 0 }
    private var isCompare: Bool { other != nil }
    private var hasHorizon: Bool { chart.ascendant != nil && !isCompare }
    private var bodies: [Planet] { DailyReading.bodies.filter { chart.reliable[$0] != nil } }

    private struct Rings {
        let scale: CGFloat, center: CGPoint, outer: CGFloat, signs: CGFloat
        /// Punkte und Zeichen der eigenen Planeten; im Vergleich dazu die der zweiten Person.
        let dots: CGFloat, glyphs: CGFloat, otherDots: CGFloat, otherGlyphs: CGFloat

        init(_ size: CGSize, compare: Bool, named: Bool) {
            let s = size.width / 393, r = (named ? WheelNames.disc : BirthWheel.radius) * s
            scale = s
            center = CGPoint(x: size.width / 2, y: size.height / 2)
            outer = r
            signs = r * 0.905
            dots = r - (compare ? 82 : 34) * s
            glyphs = r - (compare ? 104 : 62) * s
            otherDots = r - 32 * s
            otherGlyphs = r - 54 * s
        }
    }

    private func point(_ longitude: Double, _ radius: CGFloat, _ rings: Rings) -> CGPoint {
        WheelLayout.point(longitude, ascendant: offset, radius: radius, center: rings.center)
    }

    /// Stellen der Zeichen, auseinandergerückt.
    private func spots(_ chart: NatalChart, radius: CGFloat, _ rings: Rings) -> [Planet: CGPoint] {
        var longitudes: [Planet: Double] = [:]
        for body in DailyReading.bodies { longitudes[body] = chart.reliable[body]?.longitude }
        let gap = Double(25 * rings.scale / radius) * 180 / .pi
        return WheelLayout.spread(longitudes, gap: gap).mapValues { point($0, radius, rings) }
    }

    var body: some View {
        GeometryReader { geo in
            Canvas { context, size in draw(context, size) }
                .contentShape(Rectangle())
                .gesture(SpatialTapGesture().onEnded { tap in pick(tap.location, Rings(geo.size, compare: isCompare, named: !showsAll)) })
        }
        .aspectRatio(showsAll ? Self.aspect : Self.namedAspect, contentMode: .fit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("chart.wheel.a11y"))
        .accessibilityChildren {
            ForEach(bodies, id: \.self) { body in
                Button(TransitText.body(body) + ", " + TransitText.signs(chart.signs(of: body))) { selected = body }
            }
        }
    }

    private func pick(_ location: CGPoint, _ rings: Rings) {
        func distance(_ p: CGPoint) -> CGFloat { hypot(p.x - location.x, p.y - location.y) }
        let glyphs = spots(chart, radius: rings.glyphs, rings)
        // Ohne Zeichen tippt man auf Namen oder Punkt.
        var drawn: [(body: Planet, distance: CGFloat)] = []
        if showsAll {
            for (body, spot) in glyphs { drawn.append((body: body, distance: distance(spot))) }
        } else {
            let p = CGPoint(x: location.x - rings.center.x, y: location.y - rings.center.y)
            for place in memo.names(chart, scale: rings.scale).places {
                let dx = max(place.rect.minX - p.x, 0, p.x - place.rect.maxX), dy = max(place.rect.minY - p.y, 0, p.y - place.rect.maxY)
                drawn.append((body: place.body, distance: min(hypot(dx, dy), hypot(place.dot.x - p.x, place.dot.y - p.y))))
            }
        }
        let planet = drawn.min { $0.distance < $1.distance }
        let signs = (showsAll ? Sign.allCases : []).map { (sign: $0, distance: distance(point(Double($0.rawValue) * 30 + 15, rings.signs, rings))) }
        let sign = signs.min { $0.distance < $1.distance }
        let toPlanet = planet?.distance ?? .infinity, toSign = sign?.distance ?? .infinity
        if let planet, toPlanet < 26, toPlanet <= toSign {
            pickedSign = nil
            selected = selected == planet.body ? nil : planet.body
        } else if let sign, toSign < 26 {
            selected = nil
            pickedSign = pickedSign == sign.sign ? nil : sign.sign
        } else {
            selected = nil
            pickedSign = nil
        }
    }

    // MARK: Zeichnung

    private func circle(_ p: CGPoint, _ r: CGFloat) -> Path { Path(ellipseIn: CGRect(x: p.x - r, y: p.y - r, width: 2 * r, height: 2 * r)) }
    private func line(_ a: CGPoint, _ b: CGPoint) -> Path { Path { $0.move(to: a); $0.addLine(to: b) } }

    /// Dunkler Grund an dieser Stelle?
    private func isDark(_ p: CGPoint, _ rings: Rings) -> Bool { isCompare || (hasHorizon && p.y < rings.center.y) }

    private func draw(_ context: GraphicsContext, _ size: CGSize) {
        let rings = Rings(size, compare: isCompare, named: !showsAll)
        context.fill(circle(rings.center, rings.outer), with: .color(isCompare ? Ink.sky : Ink.below))
        if hasHorizon {
            context.fill(HalfDisc.path(center: rings.center, radius: rings.outer), with: .color(Ink.sky))
            // Zwischen den Namen endet die Linie kurz hinter der Scheibe.
            let reach: CGFloat = showsAll ? size.width / 2 : rings.outer + 8 * rings.scale
            context.stroke(line(CGPoint(x: rings.center.x - reach, y: rings.center.y), CGPoint(x: rings.center.x + reach, y: rings.center.y)), with: .color(Ink.horizon), lineWidth: 1.5)
        }
        // Striche ohne Zeichen erklären nichts: Der Tierkreis steht nur bei „Alle zehn Planeten“.
        if showsAll { drawZodiac(context, rings) }
        if !showsAll, hasHorizon, selected == nil { drawHalves(context, rings) }
        drawLinks(context, rings)
        if showsAll {
            if let other { drawPlanets(other, isMine: false, context, rings) }
            drawPlanets(chart, isMine: true, context, rings)
        } else {
            drawNames(context, rings)
        }
        if hasHorizon { drawArrow(context, rings) }
        CenterMark.draw(context, at: rings.center, radius: 5.5 * rings.scale)
        drawTag(context, rings, width: size.width)
    }

    private func drawZodiac(_ context: GraphicsContext, _ rings: Rings) {
        for sign in Sign.allCases {
            let start = Double(sign.rawValue) * 30
            let outer = point(start, rings.outer, rings), inner = point(start, rings.outer * 0.84, rings)
            context.stroke(line(outer, inner), with: .color(isDark(inner, rings) ? Ink.skyMute.opacity(0.7) : Ink.horizon), lineWidth: 1)
            let at = point(start + 15, rings.signs, rings)
            GlyphData.draw(GlyphData.signs[sign] ?? "", in: context, at: at, size: 14 * rings.scale, color: isDark(at, rings) ? Ink.skyMute : Ink.mute, weight: 1.3)
        }
    }

    /// Sagt in der Scheibe, was dunkel und hell heißen. Nach dem Antippen laufen dort die Verbindungen.
    private func drawHalves(_ context: GraphicsContext, _ rings: Rings) {
        let c = rings.center, up = 30 * rings.scale, width = 112 * rings.scale
        let above = FitText.line(T("chart.above"), in: context, size: 13, weight: .regular, width: width, color: Ink.skyMute)
        let below = FitText.line(T("sky.below"), in: context, size: 13, weight: .regular, width: width, color: Ink.mute)
        context.draw(above, at: CGPoint(x: c.x, y: c.y - up))
        context.draw(below, at: CGPoint(x: c.x, y: c.y + up))
    }

    /// Mit Namen können enge Punkte nach innen gerückt sein; die Linie endet dann dort.
    private func place(_ body: Planet, _ spot: CGPoint, _ rings: Rings) -> CGPoint {
        guard !showsAll, let dot = memo.names(chart, scale: rings.scale).places.first(where: { $0.body == body })?.dot else { return spot }
        return CGPoint(x: dot.x + rings.center.x, y: dot.y + rings.center.y)
    }

    /// Winkel des gewählten Planeten zu den anderen (im Vergleich: zu denen der zweiten Person).
    private func drawLinks(_ context: GraphicsContext, _ rings: Rings) {
        guard let selected else { return }
        let links = other.map { Aspects.between(chart.reliable, $0.reliable) } ?? Aspects.between(chart.reliable, chart.reliable, sameChart: true)
        for link in links where link.a != .node && link.b != .node && link.kind != .conjunction {
            guard selected == link.a || (!isCompare && selected == link.b) else { continue }
            guard let a = chart.reliable[link.a], let b = (other ?? chart).reliable[link.b] else { continue }
            let from = place(link.a, point(a.longitude, rings.dots, rings), rings)
            let to = place(link.b, point(b.longitude, isCompare ? rings.otherDots : rings.dots, rings), rings)
            let style = StrokeStyle(lineWidth: 1.4, lineCap: .round, dash: link.kind.isTense ? [5, 4] : [])
            context.stroke(line(from, to), with: .color(Ink.birth.opacity(0.75)), style: style)
        }
    }

    private func drawPlanets(_ person: NatalChart, isMine: Bool, _ context: GraphicsContext, _ rings: Rings) {
        let s = rings.scale
        let places = spots(person, radius: isMine ? rings.glyphs : rings.otherGlyphs, rings)
        let mark = isMine ? Ink.birth : Ink.skyMute
        for body in DailyReading.bodies {
            guard let spot = places[body], let longitude = person.reliable[body]?.longitude else { continue }
            let dot = point(longitude, isMine ? rings.dots : rings.otherDots, rings)
            let big: Bool = isMine && (body == .sun || body == .moon)
            let dx = spot.x - dot.x, dy = spot.y - dot.y, length = max(1, hypot(dx, dy))
            let gap = 13 * s
            if length > gap {
                let end = CGPoint(x: spot.x - dx / length * gap, y: spot.y - dy / length * gap)
                context.stroke(line(dot, end), with: .color(mark), lineWidth: 1.2)
            }
            context.fill(circle(dot, (big ? 6 : 4) * s), with: .color(mark))
            let dark = isDark(spot, rings)
            if isMine, selected == body {
                context.fill(circle(spot, 14 * s), with: .color(dark ? Ink.onSky.opacity(0.2) : Ink.horizon))
            }
            let color = dark ? (isMine ? Ink.onSky : Ink.skyMute) : Ink.ink
            GlyphData.draw(GlyphData.planets[body] ?? "", in: context, at: spot, size: 17 * s, color: color, weight: 1.7)
        }
    }

    /// Alle Planeten beim Namen, außen um die Scheibe, mit kurzer Linie zum Punkt.
    private func drawNames(_ context: GraphicsContext, _ rings: Rings) {
        let s = rings.scale, names = memo.names(chart, scale: s)
        let marked = selected ?? resting
        func onScreen(_ p: CGPoint) -> CGPoint { CGPoint(x: p.x + rings.center.x, y: p.y + rings.center.y) }
        for place in names.places {
            context.stroke(line(onScreen(place.dot), onScreen(place.end)), with: .color(Ink.birth), lineWidth: 1.2)
        }
        for place in names.places {
            let dot = onScreen(place.dot), rect = place.rect.offsetBy(dx: rings.center.x, dy: rings.center.y)
            let isUp = isDark(dot, rings), isMarked = marked == place.body
            let isBig: Bool = place.body == .sun || place.body == .moon
            let size: CGFloat = (isBig ? 5 : 3.6) * s
            // Schmaler Rand in der Farbe des Grunds: Enge Punkte bleiben einzeln zu sehen.
            context.fill(circle(dot, size + 1.5 * s), with: .color(isUp ? Ink.sky : Ink.below))
            context.fill(circle(dot, size), with: .color(Ink.birth))
            if isMarked {
                let tag = rect.insetBy(dx: -4, dy: -1)
                context.fill(Path(roundedRect: tag, cornerRadius: tag.height / 2), with: .color(Ink.midnight))
            }
            let font = Font(WheelNames.font(names.fontSize, place.body) as CTFont)
            let word = Text(TransitText.body(place.body)).font(font).foregroundColor(isMarked ? Ink.onMidnight : Ink.ink)
            context.draw(word, at: CGPoint(x: rect.midX, y: rect.midY))
        }
    }

    /// Aszendent: Pfeil am Horizont nach links, dort ging bei der Geburt der Tierkreis auf.
    private func drawArrow(_ context: GraphicsContext, _ rings: Rings) {
        let s = rings.scale, y = rings.center.y, right = rings.center.x - rings.outer, tip = right - 15 * s
        let arrow = Path {
            $0.move(to: CGPoint(x: right, y: y))
            $0.addLine(to: CGPoint(x: tip, y: y))
            $0.move(to: CGPoint(x: tip + 8 * s, y: y - 7 * s))
            $0.addLine(to: CGPoint(x: tip, y: y))
            $0.addLine(to: CGPoint(x: tip + 8 * s, y: y + 7 * s))
        }
        context.stroke(arrow, with: .color(Ink.midnight), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
    }

    private func drawTag(_ context: GraphicsContext, _ rings: Rings, width: CGFloat) {
        if let pickedSign {
            NameTag.draw(TransitText.sign(pickedSign), in: context, near: point(Double(pickedSign.rawValue) * 30 + 15, rings.signs, rings), towards: rings.center, width: width)
        } else if showsAll, let selected, let spot = spots(chart, radius: rings.glyphs, rings)[selected] {
            NameTag.draw(TransitText.body(selected), in: context, near: spot, towards: rings.center, width: width)
        }
    }
}

/// Dieselbe Scheibe klein, nur Himmel und Punkte: im Profil.
struct MiniWheel: View {
    let chart: NatalChart

    var body: some View {
        Canvas { context, size in
            let c = CGPoint(x: size.width / 2, y: size.height / 2), r = min(size.width, size.height) / 2
            func circle(_ p: CGPoint, _ rr: CGFloat) -> Path { Path(ellipseIn: CGRect(x: p.x - rr, y: p.y - rr, width: 2 * rr, height: 2 * rr)) }
            context.fill(circle(c, r), with: .color(Ink.below))
            if chart.ascendant != nil { context.fill(HalfDisc.path(center: c, radius: r), with: .color(Ink.sky)) }
            // Enge Nachbarn stehen auf verschiedenen Ringen, der Winkel bleibt der echte.
            let items = WheelNames.items(chart)
            func dotSize(_ isBig: Bool) -> CGFloat { r * (isBig ? 0.085 : 0.055) }
            let dots = WheelNames.smallDots(items, radius: r, size: dotSize)
            for (item, dot) in zip(items, dots) {
                let at = CGPoint(x: c.x + dot.x, y: c.y + dot.y)
                let ground: Color = chart.ascendant != nil && dot.y < 0 ? Ink.sky : Ink.below
                context.fill(circle(at, dotSize(item.isBig) + 1), with: .color(ground))
                context.fill(circle(at, dotSize(item.isBig)), with: .color(Ink.birth))
            }
            CenterMark.draw(context, at: c, radius: r * 0.065)
        }
        .accessibilityHidden(true)
    }
}
