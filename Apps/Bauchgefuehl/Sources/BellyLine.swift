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
    /// Nur für Linien: Rundung der gefüllten Fläche. Die Linie beginnt und endet dort, wo sie auf deren Kontur trifft.
    var contour: CGFloat?
    /// Maß eines Hundertstels oberhalb der Brust; kleiner als `unit` bleibt die Linie unter der Uhr noch am Hals.
    var throat: CGFloat?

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

    /// Der Körper ohne Rundung.
    private static func body(_ q: Double) -> Double {
        13 + 17 * step(q, -4, 4.6) + 6 * bump(q, 14.5, 8) + 3 * step(q, 104, 3)
    }

    /// Fläche unter dem Bogen (1 − t²)^0,56 von 0 bis t, als Tabelle. Der Bogen beginnt senkrecht; nur an einzelnen Stellen
    /// abgelesen, bekäme die geglättete Linie dort kleine Wellen.
    private static let bow: [Double] = {
        let cells = 2000, parts = 4
        var out: [Double] = [0]
        out.reserveCapacity(cells + 1)
        var sum: Double = 0
        for cell in 0..<cells {
            for part in 0..<parts {
                let t: Double = (Double(cell) + (Double(part) + 0.5) / Double(parts)) / Double(cells)
                sum += pow(1 - t * t, 0.56) / Double(cells * parts)
            }
            out.append(sum)
        }
        return out
    }()

    private static func bowArea(_ t: Double) -> Double {
        let place: Double = min(abs(t), 1) * Double(bow.count - 1)
        let index: Int = min(Int(place), bow.count - 2)
        let value: Double = bow[index] + (bow[index + 1] - bow[index]) * (place - Double(index))
        return t < 0 ? -value : value
    }

    /// Fläche unter der Rundung (Höhe 1) von der Mitte bis q.
    private static func roundArea(_ q: Double, girth: Double) -> Double {
        let from: Double = q - (61 + 2.5 * girth)
        let radius: Double = from < 0 ? 33 + 3 * girth : 35 + 4 * girth
        return radius * bowArea(from / radius)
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
        let height: Double = 8 + 44 * girth
        var sum: Double = 0
        // Jede Stelle der Glocke steht für ein Hundertstel: dort zählt der Mittelwert der Rundung.
        var before: Double = roundArea(q + kernel[0].offset - 0.5, girth: girth)
        for part in kernel {
            let after: Double = roundArea(q + part.offset + 0.5, girth: girth)
            sum += part.weight * (body(q + part.offset) + height * (after - before))
            before = after
        }
        return sum
    }

    /// Weiteste Stelle der Brust. Hier steht die Linie senkrecht, darum gibt ein anderes Maß darüber keinen Knick.
    static let chestQ: Double = 15.3
    /// Oberhalb davon läuft die Linie am Hals.
    static let neckQ: Double = -16

    /// Maß oberhalb der Brust, mit dem die Linie bis `clock` (Unterkante der Uhr) am Hals bleibt. `base` ist die Höhe der Stelle 0.
    static func throat(base: CGFloat, unit: CGFloat, clock: CGFloat) -> CGFloat? {
        guard clock > 0 else { return nil }
        let chest: CGFloat = base + CGFloat(chestQ) * unit
        return min(unit, max((chest - clock) / CGFloat(chestQ - neckQ), unit * 0.5))
    }

    // MARK: Lage auf der Seite

    /// Stelle der Figur in dieser Höhe.
    private func q(atY y: CGFloat) -> Double {
        let q: Double = Double((y - apexY) / unit) + Self.apexQ(Double(girth))
        guard let throat, q < Self.chestQ else { return q }
        return Self.chestQ + (q - Self.chestQ) * Double(unit / throat)
    }

    /// Wo die Linie in dieser Höhe ist.
    func x(atY y: CGFloat) -> CGFloat {
        let a = Double(girth)
        let q: Double = self.q(atY: y)
        let reach: Double = Self.reach(q, girth: a) - 13.3
        var x: CGFloat = neck + CGFloat(reach) * (unitX ?? unit)
        if kick != 0 {
            let near: Double = Self.bump(q, 52, 2.6) + Self.bump(q, 56, 2.6)
            x += kick * CGFloat(near)
        }
        return x
    }

    /// Waagerechter Abstand zur Kontur der gefüllten Fläche auf dieser Höhe.
    private func gap(atY y: CGFloat, to other: CGFloat) -> CGFloat {
        let q: Double = self.q(atY: y)
        let own: Double = Self.reach(q, girth: Double(girth))
        let base: Double = Self.reach(q, girth: Double(other))
        return CGFloat(abs(own - base)) * (unitX ?? unit)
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
        if !isFilled, let contour {
            points = points.filter { gap(atY: $0.y, to: contour) > 1 }
            guard points.count > 1 else { return Path() }
        }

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

/// Der Bauch als Bild: Fläche, die Frucht der Woche und die Linie von Woche 40.
struct BellyPicture: View {
    var girth: CGFloat
    var apexY: CGFloat
    var unit: CGFloat
    var unitX: CGFloat?
    /// Frucht der Woche (`WeekInfo.sizeKey`).
    var fruit: String?
    var showsWeek40 = false

    var body: some View {
        let line = BellyLine(girth: girth, apexY: apexY, unit: unit, unitX: unitX)
        ZStack(alignment: .topLeading) {
            if showsWeek40 {
                BellyLine(girth: 1, apexY: week40Y, unit: unit, unitX: unitX, isFilled: false)
                    .stroke(Pass.bellyOutline, style: StrokeStyle(lineWidth: 2, lineCap: .round))
            }
            line.fill(Pass.belly)
            if let fruit { FruitInBelly(key: fruit, line: line) }
        }
        .accessibilityHidden(true)
    }

    /// Beide Linien haben dieselbe Brust; die Rundung sitzt später ein wenig tiefer.
    private var week40Y: CGFloat { apexY + 3 * (1 - girth) * unit }
}

/// Die Frucht mit ruhigem Abstand zur Rundung, auf Höhe des weitesten Punkts.
struct FruitInBelly: View {
    let key: String
    let line: BellyLine
    /// Abstand zur Linie, in Hundertsteln der Figur.
    var gap: CGFloat = 5

    var body: some View {
        let size: CGFloat = Fruit.diameter(girth: line.girth, unit: line.unit)
        let apex: CGPoint = line.apex
        FruitView(key: key)
            .frame(width: size, height: size)
            .position(x: apex.x - size / 2 - gap * line.unit, y: apex.y)
            .allowsHitTesting(false)
    }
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
