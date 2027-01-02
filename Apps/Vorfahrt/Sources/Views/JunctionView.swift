import SwiftUI

/// Kreuzung von oben, randlos: eigenes Auto gelb (von unten), andere Autos blau oder grau, Pfeile zeigen, wohin jeder will.
/// Nach dem Prüfen stehen Nummer und Name neben den Autos: in dieser Reihenfolge wird gefahren.
struct JunctionView: View {
    /// `solved` = Auflösung in der Übung: so groß, wie es die Seite erlaubt.
    enum Size { case normal, large, solved }

    let scene: JunctionScene
    /// Verkehrszeichen der Frage, falls es eines gibt.
    var sign: String?
    /// Zeigt die Reihenfolge (nur nach dem Prüfen).
    var showsOrder = false
    var size = Size.normal

    enum Car: Hashable { case own, fromRight, fromLeft, oncoming }

    var height: CGFloat { switch size { case .normal, .solved: 220; case .large: 200 } }
    private var half: CGFloat { switch size { case .normal, .solved: 44; case .large: 36 } }
    private var carScale: CGFloat { switch size { case .normal, .solved: 0.98; case .large: 0.78 } }
    /// Näher an die Kreuzung, damit kein Auto am Rand abgeschnitten ist.
    private var closer: CGFloat { switch size { case .normal, .solved: 3; case .large: 7 } }
    private var middle: CGFloat { switch size { case .normal, .solved: 106; case .large: 100 } }

    /// Höhe der Auflösung, je nach Platz zwischen Kopf und Fuß: 210 auf dem kleinen iPhone (darunter passen Begründung und Regel-Zeile), höchstens 300.
    static func solvedHeight(page: CGFloat) -> CGFloat { min(300, max(210, page * 0.6 - 110)) }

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

    /// Für die große Überschrift: Der letzte Teil („dann Sie.“) bleibt zusammen, damit kein Wort allein in der zweiten Zeile steht.
    static func heading(_ s: JunctionScene, sign: String?) -> String {
        let text: String = orderText(s, sign: sign)
        guard let comma = text.range(of: ", ", options: .backwards) else { return text }
        let start = String(text[..<comma.upperBound])
        return start + text[comma.upperBound...].replacingOccurrences(of: " ", with: "\u{00A0}")
    }

    private static func name(_ c: Car) -> String {
        switch c { case .own: T("scene.you"); case .oncoming: T("scene.grey"); case .fromRight, .fromLeft: T("scene.blue") }
    }

    /// Name allein am Auto oder am Zeilenanfang, darum groß geschrieben: „Blau“, „La bleue“.
    static func label(_ c: Car) -> String {
        let name: String = name(c)
        return name.prefix(1).uppercased() + String(name.dropFirst())
    }

    /// Welche Antwort begründet welches Auto? In der Reihenfolge, in der gefahren wird. Nur wenn jede richtige Antwort genau ein
    /// fremdes Auto nennt und alle fremden Autos vorkommen; sonst nil, dann bleiben die Antworten als Liste stehen.
    static func reasons(_ q: Question) -> [(car: Car, answer: Int)]? {
        guard let scene = q.scene, !q.isNumber else { return nil }
        let others: [Car] = cars(scene).map { $0.car }.filter { $0 != .own }
        var found: [(car: Car, answer: Int)] = []
        for (i, answer) in q.answers.enumerated() where answer.correct {
            let named: [Car] = others.filter { car in words(car).contains { answer.text.localizedCaseInsensitiveContains($0) } }
            guard named.count == 1, !found.contains(where: { $0.car == named[0] }) else { return nil }
            found.append((car: named[0], answer: i))
        }
        guard found.count == others.count else { return nil }
        let rank: [Car: Int] = order(scene, sign: q.sign)
        return found.sorted { (rank[$0.car] ?? 0) < (rank[$1.car] ?? 0) }
    }

    /// So heißen die Autos in den Antworten (Fragen gibt es auf Deutsch und Englisch).
    private static func words(_ c: Car) -> [String] {
        switch c {
        case .own: []
        case .oncoming: ["graue Auto", "grey car"]
        case .fromRight, .fromLeft: ["blaue Auto", "blue car"]
        }
    }

    @ViewBuilder var body: some View {
        if size == .solved {
            picture.containerRelativeFrame(.vertical) { length, _ in Self.solvedHeight(page: length) }
        } else {
            picture.frame(height: height)
        }
    }

    private var picture: some View {
        Canvas { page, real in
            // Alles wächst mit der Höhe, nur die Beschriftung behält ihre Größe.
            let k: CGFloat = max(real.height / height, 0.1)
            var ctx = page
            ctx.scaleBy(x: k, y: k)
            let size = CGSize(width: real.width / k, height: real.height / k)
            let c = CGPoint(x: size.width / 2, y: middle)
            ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Palette.ground))
            // Weißer Bordstein rundum, dann die Fahrbahn.
            let road = street(c, size)
            ctx.stroke(road, with: .color(.white.opacity(0.75)), lineWidth: 12)
            ctx.fill(road, with: Asphalt.shading)
            ctx.stroke(dashes(c, size), with: .color(.white), style: StrokeStyle(lineWidth: 2.6, dash: [15, 11]))
            for item in Self.cars(scene) { draw(item.car, turnsLeft: item.turnsLeft, in: ctx, center: c) }
            if showsOrder {
                for (car, n) in Self.order(scene, sign: sign) { badge(n, for: car, in: page, width: real.width, scale: k) }
            }
        }
        .clipped()
        .accessibilityElement()
        .accessibilityLabel(T("quiz.scene.a11y") + (showsOrder ? " " + Self.orderText(scene, sign: sign) : ""))
    }

    /// Fahrbahnen mit runden Ecken; an der Einmündung fehlt der obere Arm.
    private func street(_ c: CGPoint, _ size: CGSize) -> Path {
        let r: CGFloat = 20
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
        let gap = half + 22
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

    private static func paint(_ car: Car) -> CarArt.Paint {
        switch car { case .own: .own; case .oncoming: .grey; case .fromRight, .fromLeft: .blue }
    }

    /// Biegt das eigene Auto in die Spur ein, in der Blau geradeaus fährt? Dann endet der blaue Pfeil vorher, damit sich beide nicht decken.
    static func sharesLane(_ s: JunctionScene) -> Bool { s == .tee || s == .rightAndOncoming }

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
            way.move(to: CGPoint(x: lane, y: half - 4))
            if scene == .bothLeft {
                // Voreinander: Beide bleiben auf ihrer Seite der Mitte, die Wege kreuzen sich nicht.
                tip = CGPoint(x: -half - 40, y: -lane + 3)
                way.addQuadCurve(to: tip, control: CGPoint(x: lane * 0.45, y: lane * 0.2))
            } else {
                // Der Pfeil endet mitten in der eigenen Spur der Querstraße, nie an der Mittellinie.
                tip = CGPoint(x: -half - 54, y: -lane)
                way.addCurve(to: CGPoint(x: -half + 4, y: -lane), control1: CGPoint(x: lane, y: 4), control2: CGPoint(x: 6, y: -lane))
                way.addLine(to: tip)
            }
        } else {
            way.move(to: CGPoint(x: lane, y: side ? half + 12 : half - 3))
            tip = CGPoint(x: lane, y: !side ? -half - 18 : Self.sharesLane(scene) ? 6 : -half - 6)
            way.addLine(to: tip)
        }
        let line = StrokeStyle(lineWidth: 3.6, lineCap: .round, lineJoin: .round)
        ctx.stroke(way, with: .color(color), style: line)
        ctx.stroke(head(at: tip, left: turnsLeft), with: .color(color), style: line)
        let y = half + (side ? 47 : car == .own ? 38 : 35) - closer
        CarArt.draw(ctx, at: CGPoint(x: lane, y: y), angle: -.pi / 2, scale: carScale, paint: Self.paint(car),
                    blinksLeft: turnsLeft, turned: Self.turn(car))
    }

    /// Pfeilspitze: nach links oder nach oben.
    private func head(at t: CGPoint, left: Bool) -> Path {
        Path { p in
            p.move(to: CGPoint(x: left ? t.x + 8 : t.x - 7.5, y: left ? t.y - 7.5 : t.y + 8))
            p.addLine(to: t)
            p.addLine(to: CGPoint(x: left ? t.x + 8 : t.x + 7.5, y: left ? t.y + 7.5 : t.y + 8))
        }
    }

    /// Nummer und Name in einer Pille neben der Fahrbahn, immer ganz auf der hellen Ecke. Lange Namen werden kleiner statt abgeschnitten.
    private func badge(_ n: Int, for car: Car, in page: GraphicsContext, width: CGFloat, scale k: CGFloat) {
        let number = page.resolve(Text(verbatim: "\(n)").font(.custom("NataSans-SemiBold", fixedSize: 16)).foregroundColor(Palette.onAccent))
        let name = page.resolve(Text(verbatim: Self.label(car)).font(.custom("NataSans-SemiBold", fixedSize: 16)).foregroundColor(Palette.ink))
        let nameWidth: CGFloat = name.measure(in: CGSize(width: 400, height: 40)).width
        // 6 Rand, 28 Kreis, 8 Abstand, Name, 14 Rand
        let full = CGSize(width: nameWidth + 56, height: 40)
        // Von der Mitte bis neben den Bordstein, dazu 8 pt Luft auf beiden Seiten der Pille.
        let curb: CGFloat = (half + 6) * k + 8
        let room: CGFloat = max(width / 2 - curb - 8, 40)
        let fit: CGFloat = min(1, room / full.width)
        let halfPill: CGFloat = full.width * fit / 2
        let middleX: CGFloat = width / 2, middleY: CGFloat = middle * k
        let edgeY: CGFloat = (half + 6) * k
        let bottomY: CGFloat = height * k
        let p: CGPoint = switch car {
        case .own: CGPoint(x: middleX + curb + halfPill, y: middleY + (half + 38 - closer) * k)
        case .oncoming: CGPoint(x: middleX - curb - halfPill, y: (middleY - edgeY) / 2)
        case .fromRight: CGPoint(x: middleX + curb + room / 2, y: (middleY - edgeY) / 2)
        case .fromLeft: CGPoint(x: middleX - curb - room / 2, y: (middleY + edgeY + bottomY) / 2)
        }
        var ctx = page
        ctx.translateBy(x: p.x, y: p.y)
        ctx.scaleBy(x: fit, y: fit)
        let box = CGRect(x: -full.width / 2, y: -full.height / 2, width: full.width, height: full.height)
        ctx.fill(Path(roundedRect: box, cornerRadius: full.height / 2), with: .color(Palette.bg))
        let circle = CGRect(x: box.minX + 6, y: -14, width: 28, height: 28)
        ctx.fill(Path(ellipseIn: circle), with: .color(Palette.accent))
        ctx.draw(number, at: CGPoint(x: circle.midX, y: 0))
        ctx.draw(name, at: CGPoint(x: circle.maxX + 8, y: 0), anchor: .leading)
    }
}
