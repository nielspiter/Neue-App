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

/// Geburtsrad (D4): Kreis, zwölf Teilstriche mit den Tierkreiszeichen, Planeten als gezeichnete Zeichen;
/// Sonne, Mond und Aszendent in Orange. Antippen wählt einen Planeten. Mit `other` steht die zweite Person im äußeren Ring.
/// Gezeichnet wird nur, was sicher ist: Ohne Geburtszeit fehlt der Mond (auf beiden Seiten).
struct BirthWheel: View {
    let chart: NatalChart
    var other: NatalChart?
    @Binding var selected: Planet?

    private let glyph: CGFloat = 18

    private var offset: Double { chart.ascendant ?? 0 }
    private var bodies: [Planet] { DailyReading.bodies.filter { chart.reliable[$0] != nil } }

    private struct Rings {
        let center: CGPoint, outer: CGFloat, signs: CGFloat, inner: CGFloat, others: CGFloat, planets: CGFloat, aspects: CGFloat

        init(_ size: CGSize, compare: Bool) {
            let r = min(size.width, size.height) / 2 - 1
            center = CGPoint(x: size.width / 2, y: size.height / 2)
            outer = r
            signs = r * 0.885
            inner = r * 0.77
            others = r * 0.66
            planets = r * (compare ? 0.48 : 0.63)
            aspects = r * (compare ? 0.37 : 0.48)
        }
    }

    private func places(_ rings: Rings) -> [Planet: CGPoint] {
        let longitudes = Dictionary(uniqueKeysWithValues: bodies.map { ($0, chart.positions[$0]?.longitude ?? 0) })
        let gap = Double(glyph + 5) / Double(rings.planets) * 180 / .pi
        return WheelLayout.spread(longitudes, gap: gap)
            .mapValues { WheelLayout.point($0, ascendant: offset, radius: rings.planets, center: rings.center) }
    }

    var body: some View {
        GeometryReader { geo in
            Canvas { context, size in draw(context, size) }
                .contentShape(Circle())
                .gesture(SpatialTapGesture().onEnded { tap in
                    let near = places(Rings(geo.size, compare: other != nil))
                        .map { (body: $0.key, distance: hypot($0.value.x - tap.location.x, $0.value.y - tap.location.y)) }
                        .min { $0.distance < $1.distance }
                    withAnimation(.easeOut(duration: 0.15)) {
                        if let near, near.distance < 30 { selected = selected == near.body ? nil : near.body } else { selected = nil }
                    }
                })
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("chart.wheel.a11y"))
        .accessibilityChildren {
            ForEach(bodies, id: \.self) { body in
                Button(TransitText.body(body) + ", " + TransitText.signs(chart.signs(of: body))) { selected = body }
            }
        }
    }

    private func draw(_ context: GraphicsContext, _ size: CGSize) {
        let rings = Rings(size, compare: other != nil)
        func point(_ longitude: Double, _ radius: CGFloat) -> CGPoint {
            WheelLayout.point(longitude, ascendant: offset, radius: radius, center: rings.center)
        }
        func circle(_ radius: CGFloat) -> Path {
            Path(ellipseIn: CGRect(x: rings.center.x - radius, y: rings.center.y - radius, width: 2 * radius, height: 2 * radius))
        }
        func line(_ a: CGPoint, _ b: CGPoint) -> Path { Path { $0.move(to: a); $0.addLine(to: b) } }

        context.fill(circle(rings.outer), with: .color(Ink.card))
        context.stroke(circle(rings.outer), with: .color(Ink.midnight), lineWidth: 1.5)
        context.stroke(circle(rings.inner), with: .color(Ink.line), lineWidth: 1)
        for sign in Sign.allCases {
            let start = Double(sign.rawValue) * 30
            context.stroke(line(point(start, rings.outer), point(start, rings.inner)), with: .color(Ink.midnight), lineWidth: 1)
            GlyphData.draw(GlyphData.signs[sign] ?? "", in: context, at: point(start + 15, rings.signs), size: 15, color: Ink.mute, weight: 1.2)
        }

        // Verbindungen: fein im Hintergrund, die des gewählten Planeten deutlich.
        let links = other.map { Aspects.between(chart.reliable, $0.reliable) } ?? Aspects.between(chart.reliable, chart.reliable, sameChart: true)
        for link in links where link.a != .node && link.b != .node && link.kind != .conjunction {
            guard let a = chart.reliable[link.a], let b = (other ?? chart).reliable[link.b] else { continue }
            let active = selected == link.a || (other == nil && selected == link.b)
            if other != nil && !active { continue }
            let tense = link.kind == .square || link.kind == .opposition
            context.stroke(line(point(a.longitude, rings.aspects), point(b.longitude, rings.aspects)),
                           with: .color((tense ? Ink.tense : Ink.midnight).opacity(active ? 0.9 : (selected == nil ? 0.28 : 0.1))),
                           lineWidth: active ? 1.4 : 0.8)
        }

        // Aszendent: oranger Strich mit Pfeil nach links (Osten).
        if chart.ascendant != nil {
            let tip = point(offset, rings.outer), root = point(offset, rings.inner - 8)
            context.stroke(line(root, tip), with: .color(Ink.sun), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
            context.stroke(Path { $0.move(to: CGPoint(x: tip.x + 8, y: tip.y - 6)); $0.addLine(to: tip); $0.addLine(to: CGPoint(x: tip.x + 8, y: tip.y + 6)) },
                           with: .color(Ink.sun), style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
        }

        if let other {
            let longitudes = Dictionary(uniqueKeysWithValues: DailyReading.bodies.compactMap { body in other.reliable[body].map { (body, $0.longitude) } })
            let gap = Double(glyph + 4) / Double(rings.others) * 180 / .pi
            for (body, longitude) in WheelLayout.spread(longitudes, gap: gap) {
                GlyphData.draw(GlyphData.planets[body] ?? "", in: context, at: point(longitude, rings.others), size: 16, color: Ink.mute, weight: 1.3)
            }
        }

        let spots = places(rings)
        for body in bodies {
            guard let spot = spots[body], let longitude = chart.positions[body]?.longitude else { continue }
            let color = body == .sun || body == .moon ? Ink.sun : Ink.midnight
            if other == nil {
                // Feiner Zeiger vom echten Grad am Ring zum (vielleicht verschobenen) Zeichen.
                let edge = point(longitude, rings.inner)
                let dx = spot.x - edge.x, dy = spot.y - edge.y, length = max(1, hypot(dx, dy))
                let end = CGPoint(x: spot.x - dx / length * 12, y: spot.y - dy / length * 12)
                if length > 14 { context.stroke(line(edge, end), with: .color(color.opacity(0.35)), lineWidth: 1) }
            }
            context.fill(Path(ellipseIn: CGRect(x: edgeDot(longitude, rings).x - 2, y: edgeDot(longitude, rings).y - 2, width: 4, height: 4)), with: .color(color))
            if selected == body {
                context.fill(Path(ellipseIn: CGRect(x: spot.x - 14, y: spot.y - 14, width: 28, height: 28)), with: .color(Ink.mist))
            }
            GlyphData.draw(GlyphData.planets[body] ?? "", in: context, at: spot, size: glyph, color: color, weight: 1.7)
        }
    }

    private func edgeDot(_ longitude: Double, _ rings: Rings) -> CGPoint {
        WheelLayout.point(longitude, ascendant: offset, radius: other == nil ? rings.inner : rings.aspects, center: rings.center)
    }
}
