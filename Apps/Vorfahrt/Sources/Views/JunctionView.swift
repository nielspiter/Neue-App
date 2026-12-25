import SwiftUI

/// Kreuzung von oben, randlos: eigenes Auto gelb (von unten), andere Autos blau oder grau, Pfeile zeigen, wohin jeder will.
/// Nach dem Prüfen stehen Zahlen neben den Autos: in dieser Reihenfolge wird gefahren.
struct JunctionView: View {
    enum Size { case normal, checked, large }

    let scene: JunctionScene
    /// Verkehrszeichen der Frage, falls es eines gibt.
    var sign: String?
    /// Zeigt die Reihenfolge (nur nach dem Prüfen).
    var showsOrder = false
    var size = Size.normal

    enum Car: Hashable { case own, fromRight, fromLeft, oncoming }

    var height: CGFloat { switch size { case .normal: 240; case .checked: 180; case .large: 200 } }
    private var half: CGFloat { switch size { case .normal: 46; case .checked: 42; case .large: 36 } }
    private var carScale: CGFloat { switch size { case .normal: 1.02; case .checked: 0.92; case .large: 0.78 } }
    /// Näher an die Kreuzung, damit kein Auto am Rand abgeschnitten ist.
    private var closer: CGFloat { switch size { case .normal: 0; case .checked: 6; case .large: 7 } }
    private var middle: CGFloat { switch size { case .normal: 113; case .checked: 100; case .large: 100 } }

    /// Nach dem Prüfen das ganze Bild etwas kleiner: Frage und Antworten sollen darunter ganz zu lesen sein.
    private var zoom: CGFloat { size == .checked ? 0.88 : 1 }

    /// Wer steht wo und biegt links ab?
    static func cars(_ s: JunctionScene) -> [(car: Car, turnsLeft: Bool)] {
        switch s {
        case .right: [(.own, false), (.fromRight, false)]
        case .left: [(.own, false), (.fromLeft, false)]
        case .oncomingLeft: [(.own, true), (.oncoming, false)]
        case .tee: [(.own, true), (.fromRight, false)]
        case .bothLeft: [(.own, true), (.oncoming, true)]
        case .rightAndOncoming: [(.own, true), (.fromRight, false), (.oncoming, false)]
        }
    }

    /// In welcher Reihenfolge gefahren wird. Ohne Zeichen gilt rechts vor links, und Linksabbieger warten auf den Gegenverkehr.
    /// Mit Zeichen 306 oder 301 hat das eigene Auto Vorfahrt vor dem Querverkehr.
    static func order(_ s: JunctionScene, sign: String?) -> [Car: Int] {
        let priority = sign == "306" || sign == "301"
        switch s {
        case .right, .tee: return priority ? [.own: 1, .fromRight: 2] : [.fromRight: 1, .own: 2]
        case .left: return [.own: 1, .fromLeft: 2]
        case .oncomingLeft: return [.oncoming: 1, .own: 2]
        case .bothLeft: return [.own: 1, .oncoming: 1]
        // Von Blau aus kommt Grau von rechts, von Ihnen aus kommt Blau von rechts: Grau, Blau, Sie.
        case .rightAndOncoming: return priority ? [.oncoming: 1, .own: 2, .fromRight: 3] : [.oncoming: 1, .fromRight: 2, .own: 3]
        }
    }

    /// Dieselbe Reihenfolge als Satz.
    static func orderText(_ s: JunctionScene, sign: String?) -> String {
        if s == .bothLeft { return T("scene.together") }
        let names = order(s, sign: sign).sorted { $0.value < $1.value }.map { name($0.key) }
        return names.count == 3 ? T("scene.three", names[0], names[1], names[2]) : T("scene.two", names[0], names[1])
    }

    private static func name(_ c: Car) -> String {
        switch c { case .own: T("scene.you"); case .oncoming: T("scene.grey"); case .fromRight, .fromLeft: T("scene.blue") }
    }

    var body: some View {
        Canvas { base, full in
            var ctx = base
            ctx.scaleBy(x: zoom, y: zoom)
            let size = CGSize(width: full.width / zoom, height: full.height / zoom)
            let c = CGPoint(x: size.width / 2, y: middle)
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Palette.ground))
            ctx.fill(street(c, size), with: .color(Palette.asphalt))
            ctx.stroke(dashes(c, size), with: .color(.white), style: StrokeStyle(lineWidth: 2.6, dash: [15, 11]))
            for item in Self.cars(scene) { draw(item.car, turnsLeft: item.turnsLeft, in: ctx, center: c) }
            if showsOrder {
                for (car, n) in Self.order(scene, sign: sign) { badge(n, for: car, in: ctx, center: c) }
            }
        }
        .frame(height: height)
        .clipped()
        .accessibilityElement()
        .accessibilityLabel(T("quiz.scene.a11y") + (showsOrder ? " " + Self.orderText(scene, sign: sign) : ""))
    }

    /// Fahrbahnen mit runden Ecken; an der Einmündung fehlt der obere Arm.
    private func street(_ c: CGPoint, _ size: CGSize) -> Path {
        let r: CGFloat = 16
        let left = c.x - half, right = c.x + half, top = c.y - half, bottom = c.y + half
        return Path { p in
            p.move(to: CGPoint(x: 0, y: top))
            if scene != .tee {
                p.addLine(to: CGPoint(x: left - r, y: top))
                p.addQuadCurve(to: CGPoint(x: left, y: top - r), control: CGPoint(x: left, y: top))
                p.addLine(to: CGPoint(x: left, y: 0)); p.addLine(to: CGPoint(x: right, y: 0)); p.addLine(to: CGPoint(x: right, y: top - r))
                p.addQuadCurve(to: CGPoint(x: right + r, y: top), control: CGPoint(x: right, y: top))
            }
            p.addLine(to: CGPoint(x: size.width, y: top)); p.addLine(to: CGPoint(x: size.width, y: bottom))
            p.addLine(to: CGPoint(x: right + r, y: bottom))
            p.addQuadCurve(to: CGPoint(x: right, y: bottom + r), control: CGPoint(x: right, y: bottom))
            p.addLine(to: CGPoint(x: right, y: size.height)); p.addLine(to: CGPoint(x: left, y: size.height))
            p.addLine(to: CGPoint(x: left, y: bottom + r))
            p.addQuadCurve(to: CGPoint(x: left - r, y: bottom), control: CGPoint(x: left, y: bottom))
            p.addLine(to: CGPoint(x: 0, y: bottom))
            p.closeSubpath()
        }
    }

    private func dashes(_ c: CGPoint, _ size: CGSize) -> Path {
        let gap = half + 16
        return Path { p in
            p.move(to: CGPoint(x: c.x - gap, y: c.y)); p.addLine(to: CGPoint(x: 0, y: c.y))
            p.move(to: CGPoint(x: c.x + gap, y: c.y)); p.addLine(to: CGPoint(x: size.width, y: c.y))
            p.move(to: CGPoint(x: c.x, y: c.y + gap)); p.addLine(to: CGPoint(x: c.x, y: size.height))
            if scene != .tee { p.move(to: CGPoint(x: c.x, y: c.y - gap)); p.addLine(to: CGPoint(x: c.x, y: 0)) }
        }
    }

    private static func turn(_ car: Car) -> Double {
        switch car { case .own: 0; case .fromRight: -90; case .oncoming: 180; case .fromLeft: 90 }
    }

    private static func color(_ car: Car) -> Color {
        switch car { case .own: Palette.marker; case .oncoming: CarArt.grey; case .fromRight, .fromLeft: CarArt.blue }
    }

    /// Zeichnet jedes Auto so, als käme es von unten, und dreht die Fläche passend.
    private func draw(_ car: Car, turnsLeft: Bool, in base: GraphicsContext, center: CGPoint) {
        var ctx = base
        ctx.translateBy(x: center.x, y: center.y)
        ctx.rotate(by: .degrees(Self.turn(car)))
        let lane = half / 2, side = car == .fromRight || car == .fromLeft
        let color = Self.color(car)
        let tip: CGPoint
        var way = Path()
        if turnsLeft {
            way.move(to: CGPoint(x: lane, y: half))
            if scene == .bothLeft {
                // Voreinander: Beide bleiben auf ihrer Seite der Mitte, die Wege kreuzen sich nicht.
                tip = CGPoint(x: -half - 40, y: -lane + 3)
                way.addQuadCurve(to: tip, control: CGPoint(x: lane * 0.45, y: lane * 0.2))
            } else {
                // Weiter innen in der Spur: Sonst liegt die Spitze auf der des Autos, das dieselbe Spur geradeaus fährt.
                tip = CGPoint(x: -half - 46, y: -lane + 13)
                way.addQuadCurve(to: tip, control: CGPoint(x: lane - 3, y: -lane + 13))
            }
        } else {
            way.move(to: CGPoint(x: lane, y: side ? half + 10 : half - 3))
            tip = CGPoint(x: lane, y: side ? -half - 6 : -half - 18)
            way.addLine(to: tip)
        }
        let line = StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round)
        ctx.stroke(way, with: .color(color), style: line)
        ctx.stroke(head(at: tip, left: turnsLeft), with: .color(color), style: line)
        let y = half + (side ? 46 : car == .own ? 36 : 32) - closer
        CarArt.draw(ctx, at: CGPoint(x: lane, y: y), angle: -.pi / 2, scale: carScale, color: color, blinksLeft: turnsLeft)
    }

    /// Pfeilspitze: nach links oder nach oben.
    private func head(at t: CGPoint, left: Bool) -> Path {
        Path { p in
            p.move(to: CGPoint(x: left ? t.x + 8 : t.x - 7.5, y: left ? t.y - 7.5 : t.y + 8))
            p.addLine(to: t)
            p.addLine(to: CGPoint(x: left ? t.x + 8 : t.x + 7.5, y: left ? t.y + 7.5 : t.y + 8))
        }
    }

    /// Zahl im Kreis neben der Fahrbahn.
    private func badge(_ n: Int, for car: Car, in ctx: GraphicsContext, center c: CGPoint) {
        let offset: CGPoint = switch car {
        case .own: CGPoint(x: half + 26, y: half + 38)
        case .fromRight: CGPoint(x: half + 46, y: -half - 24)
        case .fromLeft: CGPoint(x: -half - 46, y: half + 24)
        case .oncoming: CGPoint(x: -half - 26, y: -half - 34)
        }
        let p = CGPoint(x: c.x + offset.x, y: c.y + offset.y)
        ctx.fill(Path(ellipseIn: CGRect(x: p.x - 15, y: p.y - 15, width: 30, height: 30)), with: .color(Palette.bg))
        ctx.draw(Text(verbatim: "\(n)").font(.custom("NataSans-SemiBold", fixedSize: 17)).foregroundColor(Palette.ink), at: p)
    }
}
