import SwiftUI
import UIKit
import PhotoCore

/// Ein Tagebuch-Tag auf der Mondscheibe.
struct MonthDot {
    /// Winkel vom Geburtspunkt (oben) aus, gegen den Uhrzeigersinn: dort stand der Himmelskörper.
    var turn: Double
    /// 1 = schwer (innen), 5 = hell (außen).
    var mood: Double
    /// Gehört zu den gezählten Tagen eines Funds.
    var isCounted = false
    var photo: UIImage?
}

/// Plätze der Tage, ohne Oberfläche und darum prüfbar.
struct MonthLayout {
    let center: CGPoint
    let radius: CGFloat
    /// Halbmesser eines gezählten Tags.
    let countedRadius: CGFloat
    let points: [CGPoint]
    /// Welche Fotos am Rand stehen: Liegen zwei zu nah, bleibt das neuere.
    let photos: [Int]

    /// Abstand vom Mittelpunkt je Stimmung als Anteil des Halbmessers.
    static func ring(_ mood: Double) -> CGFloat { CGFloat(0.16 + 0.14 * min(5, max(1, mood))) }

    init(dots: [MonthDot], center: CGPoint, radius: CGFloat, countedRadius: CGFloat) {
        self.center = center
        self.radius = radius
        self.countedRadius = countedRadius
        var at = dots.map { DomeLayout.point(center, radius * Self.ring($0.mood), 90 + $0.turn) }
        // Gezählte Tage liegen oft fast an derselben Stelle: senkrecht auseinanderrücken, bis jeder einzeln zu sehen ist.
        let counted = dots.indices.filter { dots[$0].isCounted }
        let need = 2 * countedRadius + 5
        for _ in 0..<80 {
            var moved = false
            for (n, i) in counted.enumerated() {
                for j in counted[(n + 1)...] {
                    let dx = at[j].x - at[i].x, dy = at[j].y - at[i].y
                    guard hypot(dx, dy) < need else { continue }
                    // So weit auseinander, dass der Abstand stimmt, je zur Hälfte.
                    let wanted = (need * need - dx * dx).squareRoot()
                    let push = (wanted - abs(dy)) / 2 + 0.05
                    let down: CGFloat = dy >= 0 ? 1 : -1
                    at[i].y -= down * push
                    at[j].y += down * push
                    moved = true
                }
            }
            if !moved { break }
        }
        points = at
        var kept: [Int] = []
        for i in dots.indices.reversed() where dots[i].photo != nil {
            if kept.allSatisfy({ Aspects.separation(dots[$0].turn, dots[i].turn) >= 21 }) { kept.append(i) }
        }
        photos = kept
    }

    /// 1 = rechts, -1 = links der Mitte: die Seite, auf der die gezählten Tage weiter von der Mitte entfernt liegen.
    func freeSide(_ dots: [MonthDot]) -> CGFloat {
        var right = CGFloat.infinity, left = CGFloat.infinity
        for i in dots.indices where dots[i].isCounted {
            let away = hypot(points[i].x - center.x, points[i].y - center.y)
            if points[i].x >= center.x { right = min(right, away) } else { left = min(left, away) }
        }
        return left > right ? -1 : 1
    }
}

/// Der Mondmonat: jeder Tag dort, wo der Mond stand. Oben die Stelle aus der Geburt, außen helle Tage, innen schwere.
struct MonthDisc: View {
    let dots: [MonthDot]
    /// Himmelskörper der Geburt oben auf der Scheibe.
    var natal: Planet = .sun
    /// Winkel des Funds: zeigt die Linien, an denen die gezählten Tage liegen.
    var kind: AspectKind?
    var radius: CGFloat = 140
    var showsLabels = true
    var spoken: String
    @Environment(\.dynamicTypeSize) private var typeSize

    private var hasPhotos: Bool { dots.contains { $0.photo != nil } }
    private var hasCounted: Bool { dots.contains { $0.isCounted } }
    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        // Platz über der Scheibe für Punkt und Beschriftung, bei Fotos auch ringsum.
        let top: CGFloat = showsLabels && !big ? 26 : 12
        let bottom: CGFloat = hasPhotos ? 24 : 2
        VStack(spacing: 6) {
            if showsLabels, big {
                Text(T("your.\(natal.rawValue)")).font(InkFont.text(15, weight: .semibold)).foregroundStyle(Ink.birthText)
                    .frame(maxWidth: .infinity, alignment: .center)
            }
            Canvas { context, size in
                let s = min(size.width / 393, size.height / (2 * radius + top + bottom))
                draw(context, size: size, scale: s, top: top * s)
            }
            .aspectRatio(393 / (2 * radius + top + bottom), contentMode: .fit)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
        .accessibilityAddTraits(.isImage)
    }

    private func draw(_ context: GraphicsContext, size: CGSize, scale s: CGFloat, top: CGFloat) {
        let r = radius * s, c = CGPoint(x: size.width / 2, y: top + r)
        let layout = MonthLayout(dots: dots, center: c, radius: r, countedRadius: (radius > 120 ? 8 : 5.5) * s)
        func circle(_ p: CGPoint, _ rr: CGFloat) -> Path { Path(ellipseIn: CGRect(x: p.x - rr, y: p.y - rr, width: 2 * rr, height: 2 * rr)) }
        func line(_ a: CGPoint, _ b: CGPoint) -> Path { Path { $0.move(to: a); $0.addLine(to: b) } }

        // Auf der freieren Seite steht das Winkelzeichen: Es berührt keinen gezählten Tag.
        let side = layout.freeSide(dots)

        context.fill(circle(c, r), with: .color(Ink.sky))
        for (mood, strength) in [(1.0, 0.5), (3.0, 0.28), (5.0, 0.5)] {
            context.stroke(circle(c, r * MonthLayout.ring(mood)), with: .color(Ink.skyMute.opacity(strength)), lineWidth: 1)
        }

        // Linien des Funds: Geburt in Orange, der Winkel leise. Kräftig weiß sind nur die gezählten Tage.
        if let kind {
            let turns: [Double] = kind.isDouble ? [kind.rawValue, -kind.rawValue] : (kind == .opposition ? [180] : [])
            for turn in turns {
                context.stroke(line(c, DomeLayout.point(c, r * 0.9, 90 + turn)), with: .color(Ink.skyMute.opacity(0.75)), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
            }
            context.stroke(line(c, CGPoint(x: c.x, y: c.y - r)), with: .color(Ink.birth), lineWidth: 2.5)
            if kind == .square {
                let e = 14 * min(1, radius * s / 130)
                let x = c.x + side * e
                var corner = Path()
                corner.move(to: CGPoint(x: x, y: c.y))
                corner.addLine(to: CGPoint(x: x, y: c.y - e))
                corner.addLine(to: CGPoint(x: c.x, y: c.y - e))
                context.stroke(corner, with: .color(Ink.skyMute), lineWidth: 1.5)
            }
        }

        if let kind, radius > 120, kind != .conjunction {
            // Innerhalb des innersten Rings liegen keine Tage: Hier steht der Winkel direkt an der Zeichnung.
            let turn = kind.rawValue / 2
            let at = DomeLayout.point(c, r * 0.2, side > 0 ? 90 - turn : 90 + turn)
            context.draw(FitText.line("\(Int(kind.rawValue))°", in: context, size: 13, width: r * 0.2, color: Ink.onSky), at: at)
        }

        for i in layout.photos {
            context.stroke(line(layout.points[i], DomeLayout.point(c, r + 10 * s, 90 + dots[i].turn)), with: .color(Ink.onSky), lineWidth: 1.5)
        }
        // Zuerst die übrigen Tage, darüber die gezählten mit dunklem Rand.
        for i in dots.indices where !dots[i].isCounted {
            // Neben einem Fund treten die übrigen Tage zurück: klein, gleich groß und leise.
            let own: CGFloat = hasCounted ? 3 : CGFloat(2 + dots[i].mood * 0.9)
            let size = own * s * (radius > 120 ? 1 : 0.8)
            context.fill(circle(layout.points[i], size), with: .color(hasCounted ? Ink.skyMute.opacity(0.38) : Ink.onSky))
        }
        for i in dots.indices where dots[i].isCounted {
            context.fill(circle(layout.points[i], layout.countedRadius + 2.5), with: .color(Ink.sky))
            context.fill(circle(layout.points[i], layout.countedRadius), with: .color(Ink.onSky))
        }
        if showsLabels { ringLabels(context, c, r) }
        for i in layout.photos {
            guard let photo = dots[i].photo else { continue }
            let p = DomeLayout.point(c, r + 10 * s, 90 + dots[i].turn), half = 24 * s
            context.fill(circle(p, half + 2.5), with: .color(Ink.sheet))
            var frame = context
            frame.clip(to: circle(p, half))
            let ratio = max(1, photo.size.width) / max(1, photo.size.height)
            let w = 2 * half * max(1, ratio), h = 2 * half * max(1, 1 / ratio)
            frame.draw(frame.resolve(Image(uiImage: photo)), in: CGRect(x: p.x - w / 2, y: p.y - h / 2, width: w, height: h))
        }
        CenterMark.draw(context, at: c, radius: 5 * s)
        let sun = CGPoint(x: c.x, y: c.y - r), dot = (radius > 120 ? 10 : 8) * s
        context.fill(circle(sun, dot), with: .color(Ink.birth))
        if showsLabels, !big {
            let left = sun.x + 17 * s
            let name = FitText.line(T("your.\(natal.rawValue)"), in: context, size: 14, width: size.width - left - 6, color: Ink.birthText)
            context.draw(name, at: CGPoint(x: left, y: sun.y - 13 * s), anchor: .leading)
        }
    }

    /// „schwer“ innen und „hell“ außen, direkt auf den Ringen.
    private func ringLabels(_ context: GraphicsContext, _ c: CGPoint, _ r: CGFloat) {
        for mood in [1, 5] {
            let word = FitText.line(T("mood.\(mood)"), in: context, size: 13, weight: .medium, width: r * 0.6, color: Ink.skyMute)
            let box = word.measure(in: CGSize(width: r, height: 60))
            let p = CGPoint(x: c.x, y: c.y + r * MonthLayout.ring(Double(mood)))
            let tag = CGRect(x: p.x - box.width / 2 - 6, y: p.y - box.height / 2, width: box.width + 12, height: box.height)
            context.fill(Path(roundedRect: tag, cornerRadius: tag.height / 2), with: .color(Ink.sky))
            context.draw(word, at: p)
        }
    }
}

extension MonthDisc {
    /// So lange braucht der Mond einmal um den Tierkreis, in Tagen (gerundet).
    static let orbitDays = 27

    /// Die Tage des letzten Mondumlaufs, der heutige eingeschlossen; die ältesten zuerst.
    static func lastOrbit(_ entries: [DiaryEntry], now: Date, calendar: Calendar = TextLanguage.calendar) -> [DiaryEntry] {
        guard let start = calendar.date(byAdding: .day, value: 1 - orbitDays, to: calendar.startOfDay(for: now)) else { return [] }
        return entries.filter { $0.day >= start && $0.day < calendar.startOfDay(for: now).addingTimeInterval(36 * 3600) }.sorted { $0.createdAt < $1.createdAt }
    }

    /// Wo ein Himmelskörper zu einem Zeitpunkt stand, gemessen von einer Stelle im Geburtshoroskop.
    static func turn(_ body: Planet, at date: Date, from natal: Double) -> Double {
        Ephemeris.norm(Ephemeris.position(of: body, jdUT: Ephemeris.julianDay(date)).longitude - natal)
    }
}
