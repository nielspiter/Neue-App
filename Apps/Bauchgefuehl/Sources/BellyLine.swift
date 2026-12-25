import SwiftUI

/// Wie weit der Bauch in einer Woche ist: 0 in Woche 4, 1 in Woche 40, dazwischen stufenlos.
/// Ein Schema, kein Maß für den eigenen Bauch (steht so in den Quellen der Wochenseite).
enum Growing {
    static func share(week: Double) -> CGFloat {
        CGFloat(min(max((week - Double(WeekInfo.first)) / Double(40 - WeekInfo.first), 0), 1))
    }

    /// Anteil für heute: Tage zählen mit, damit die Linie jeden Tag ein wenig wandert.
    static func share(week: Int, day: Int) -> CGFloat { share(week: Double(week) + Double(day) / 7) }
}

/// Die Bauchlinie von der Seite: links der Körper, rechts die Rundung. x ist eine Funktion der Höhe, darum gibt es nie Knicke.
/// Angegeben wird, wo der weiteste Punkt liegt (`apexY`) und wie groß ein Hundertstel der Figur ist (`unit`, `unitX`).
/// Im Grenzfall einer sehr hohen Seite läuft die Linie oben gerade weiter.
struct BellyLine: Shape {
    /// 0…1, siehe `Growing`.
    var girth: CGFloat
    var apexY: CGFloat
    var unit: CGFloat
    /// Waagerechtes Maß; ohne Angabe wie `unit`.
    var unitX: CGFloat?
    /// Abstand der Linie vom linken Rand oben am Hals.
    var neck: CGFloat = 42
    /// Kleine Beule beim Tritt, in Punkt.
    var kick: CGFloat = 0
    /// `true` = Fläche bis zum linken Rand, `false` = nur die Linie ab der Brust.
    var isFilled = true

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(girth, kick) }
        set { girth = newValue.first; kick = newValue.second }
    }

    // MARK: Form in Hundertsteln

    private static func bump(_ q: Double, _ middle: Double, _ width: Double) -> Double {
        let t: Double = (q - middle) / width
        return exp(-t * t / 2)
    }

    private static func step(_ q: Double, _ middle: Double, _ width: Double) -> Double {
        1 / (1 + exp(-(q - middle) / width))
    }

    /// Weiteste Stelle der Rundung.
    private static func apexQ(_ girth: Double) -> Double { 62 + 3 * girth }

    private static func raw(_ q: Double, girth: Double) -> Double {
        let centre: Double = 61 + 2.5 * girth
        let radius: Double = q < centre ? 33 + 3 * girth : 35 + 4 * girth
        let t: Double = (q - centre) / radius
        let chest: Double = 17 * step(q, -4, 4.6) + 6 * bump(q, 14.5, 8)
        let body: Double = 13 + chest + 3 * step(q, 104, 3)
        guard abs(t) < 1 else { return body }
        return body + (8 + 44 * girth) * pow(1 - t * t, 0.56)
    }

    /// Glättung mit fester Glocke.
    private static let kernel: [(offset: Double, weight: Double)] = {
        let offsets: [Double] = stride(from: -8.0, through: 8.0, by: 1.0).map { $0 }
        let weights: [Double] = offsets.map { exp(-$0 * $0 / (2 * 2.9 * 2.9)) }
        let sum: Double = weights.reduce(0, +)
        return zip(offsets, weights).map { (offset: $0, weight: $1 / sum) }
    }()

    /// Abstand vom Körper in Hundertsteln an der Stelle q.
    static func reach(_ q: Double, girth: Double) -> Double {
        var sum: Double = 0
        for part in kernel { sum += part.weight * raw(q + part.offset, girth: girth) }
        return sum
    }

    // MARK: Lage auf der Seite

    /// Wo die Linie in dieser Höhe ist.
    func x(atY y: CGFloat) -> CGFloat {
        let a = Double(girth)
        let q: Double = Double((y - apexY) / unit) + Self.apexQ(a)
        let reach: Double = Self.reach(q, girth: a) - 13.3
        var x: CGFloat = neck + CGFloat(reach) * (unitX ?? unit)
        if kick != 0 {
            let near: Double = Self.bump(q, 52, 2.6) + Self.bump(q, 56, 2.6)
            x += kick * CGFloat(near)
        }
        return x
    }

    var apex: CGPoint { CGPoint(x: x(atY: apexY), y: apexY) }

    func path(in rect: CGRect) -> Path {
        // Die Linie allein beginnt unter der Brust, dort liegen alle Wochen übereinander.
        let first: CGFloat = isFilled ? rect.minY : max(rect.minY, apexY - (CGFloat(Self.apexQ(Double(girth))) - 21) * unit)
        guard rect.maxY > first else { return Path() }
        let spacing: CGFloat = max(unit * 1.5, 3)
        var points: [CGPoint] = []
        var y: CGFloat = first
        while y < rect.maxY {
            points.append(CGPoint(x: x(atY: y), y: y))
            y += spacing
        }
        points.append(CGPoint(x: x(atY: rect.maxY), y: rect.maxY))

        var path = Path()
        path.move(to: points[0])
        for index in 0..<(points.count - 1) {
            let before = points[max(index - 1, 0)]
            let from = points[index]
            let to = points[index + 1]
            let after = points[min(index + 2, points.count - 1)]
            let one = CGPoint(x: from.x + (to.x - before.x) / 6, y: from.y + (to.y - before.y) / 6)
            let two = CGPoint(x: to.x - (after.x - from.x) / 6, y: to.y - (after.y - from.y) / 6)
            path.addCurve(to: to, control1: one, control2: two)
        }
        if isFilled {
            path.addLine(to: CGPoint(x: rect.minX - 9, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX - 9, y: first))
            path.closeSubpath()
        }
        return path
    }
}

/// Was im Bauch wächst: für jede Woche dieselbe ruhige Form, rechts mit der Rundung der Bauchlinie, links flacher, leicht geneigt.
/// Sie sagt nur „es wird größer“; womit sich die Größe vergleichen lässt, steht in Worten daneben.
struct GrowingShape: Shape {
    func path(in rect: CGRect) -> Path {
        let radius: CGFloat = min(rect.width, rect.height) / 2
        let count = 48
        let tilt: CGFloat = 0.62
        let points: [CGPoint] = (0..<count).map { index in
            let angle: CGFloat = CGFloat(index) / CGFloat(count) * 2 * .pi
            let c: CGFloat = cos(angle)
            let side: CGFloat = c > 0 ? 1 : 0.8
            let x: CGFloat = side * radius * c + radius * 0.08
            let y: CGFloat = radius * 1.02 * sin(angle)
            return CGPoint(x: rect.midX + x * cos(tilt) - y * sin(tilt), y: rect.midY + x * sin(tilt) + y * cos(tilt))
        }
        var path = Path()
        path.move(to: points[0])
        for index in 0..<count {
            let before = points[(index + count - 1) % count]
            let from = points[index]
            let to = points[(index + 1) % count]
            let after = points[(index + 2) % count]
            let one = CGPoint(x: from.x + (to.x - before.x) / 6, y: from.y + (to.y - before.y) / 6)
            let two = CGPoint(x: to.x - (after.x - from.x) / 6, y: to.y - (after.y - from.y) / 6)
            path.addCurve(to: to, control1: one, control2: two)
        }
        path.closeSubpath()
        return path
    }

    /// Durchmesser im Bauch: wächst gleichmäßig mit der Woche.
    static func diameter(girth: CGFloat, unit: CGFloat) -> CGFloat { (2.8 + 51.2 * girth) * unit }
}

/// Der Bauch als Bild: Fläche, was darin wächst, und die Linie von Woche 40.
struct BellyPicture: View {
    var girth: CGFloat
    var apexY: CGFloat
    var unit: CGFloat
    var unitX: CGFloat?
    var showsGrowing = false
    var showsWeek40 = false

    var body: some View {
        let line = BellyLine(girth: girth, apexY: apexY, unit: unit, unitX: unitX)
        ZStack(alignment: .topLeading) {
            if showsWeek40 {
                BellyLine(girth: 1, apexY: week40Y, unit: unit, unitX: unitX, isFilled: false)
                    .stroke(Pass.bellyOutline, style: StrokeStyle(lineWidth: 2, lineCap: .round))
            }
            line.fill(Pass.belly)
            if showsGrowing {
                let size = GrowingShape.diameter(girth: girth, unit: unit)
                GrowingShape()
                    .fill(Pass.bellyLight)
                    .frame(width: size, height: size)
                    .position(x: line.apex.x - size / 2 - 5 * unit, y: apexY)
            }
        }
        .accessibilityHidden(true)
    }

    /// Beide Linien haben dieselbe Brust; die Rundung sitzt später ein wenig tiefer.
    private var week40Y: CGFloat { apexY + 3 * (1 - girth) * unit }
}

/// Foto als Teller: runder Ausschnitt mit weißem Ring, überall gleich.
struct PlatePhoto: View {
    let image: UIImage?
    let size: CGFloat
    var ring: CGFloat = 3

    var body: some View {
        ZStack {
            Circle().fill(Color.white)
            if let image {
                Image(uiImage: image).resizable().interpolation(.high).scaledToFill()
                    .frame(width: size, height: size)
                    .clipShape(Circle())
            } else {
                Image(systemName: "fork.knife").font(.system(size: size * 0.3)).foregroundStyle(Pass.belly)
            }
        }
        .frame(width: size, height: size)
        .background { Circle().fill(Color.white).padding(-ring).shadow(color: Color.black.opacity(0.18), radius: 9, y: 6) }
        .accessibilityHidden(true)
    }
}
