import SwiftUI

/// Was der Winkel zeigt: ein Himmelskörper, eine Stelle aus dem Geburtshoroskop und der Winkel dazwischen, gestellt wie am Himmel
/// des Orts in dem Augenblick, für den gerechnet wird. Links ist Osten, rechts Westen, die Waagrechte ist der Horizont. Gemessen wird im
/// Tierkreis: Winkel stimmen, Höhen in Grad lassen sich hier nicht ablesen.
struct AngleScene: Equatable {
    var transiting: Planet
    var natal: Planet
    var kind: AspectKind
    /// Kürzerer Winkel in Grad, wie gerechnet.
    var angle: Double
    /// Längen im Tierkreis.
    var sky: Double
    var birth: Double
    /// Länge des Punkts, der gerade im Osten aufgeht.
    var ascendant: Double
    var moon: MoonLook

    init(proof: TransitProof, place: SkyPlace) {
        transiting = proof.hit.transiting
        natal = proof.hit.natal
        kind = proof.hit.kind
        angle = proof.angle
        sky = proof.sky
        birth = proof.birth
        ascendant = Ephemeris.angles(jdUT: Ephemeris.julianDay(proof.moment), latitude: place.latitude, longitude: place.longitude).ascendant
        moon = MoonLook(at: proof.moment, place: place)
    }

    /// Bildschirmwinkel in Grad: 0 = rechts, gegen den Uhrzeigersinn; 0 bis 180 liegt über dem Horizont.
    static func turn(_ longitude: Double, ascendant: Double) -> Double { Ephemeris.norm(180 + longitude - ascendant) }
    var skyTurn: Double { Self.turn(sky, ascendant: ascendant) }
    var birthTurn: Double { Self.turn(birth, ascendant: ascendant) }

    /// Steht eine der beiden Stellen unter dem Horizont, braucht das Bild die ganze Scheibe.
    var needsWholeDisc: Bool { [skyTurn, birthTurn].contains { sin($0 * .pi / 180) < -0.01 } }
}

/// Maße und Plätze des Bilds, ohne Oberfläche und darum prüfbar. Alle Zahlen gelten für 393 pt Breite und wachsen mit ihr.
struct DomeLayout {
    let size: CGSize
    let scale: CGFloat
    let whole: Bool
    let radius: CGFloat
    let center: CGPoint
    let moonRadius: CGFloat
    let skyPoint: CGPoint
    let birthPoint: CGPoint
    let scene: AngleScene

    /// Breite durch Höhe.
    static func aspect(whole: Bool, big: Bool) -> CGFloat {
        if whole { return big ? 393 / 280 : 393 / 306 }
        return big ? 393 / 162 : 393 / 194
    }

    init(scene: AngleScene, width: CGFloat, big: Bool) {
        self.scene = scene
        whole = scene.needsWholeDisc
        scale = width / 393
        size = CGSize(width: width, height: width / Self.aspect(whole: whole, big: big))
        let r: CGFloat = whole ? (big ? 137 : 150) : (big ? 150 : 182)
        radius = r * scale
        center = CGPoint(x: width / 2, y: whole ? size.height / 2 : (r + 2) * scale)
        moonRadius = (whole || big ? 28 : 33) * scale
        skyPoint = Self.point(center, radius * 0.692, scene.skyTurn)
        // Stehen beide fast an derselben Stelle, rückt der Geburtspunkt nach innen auf dieselbe Linie.
        birthPoint = Self.point(center, radius * (scene.angle < 24 ? 0.36 : 0.714), scene.birthTurn)
    }

    static func point(_ center: CGPoint, _ radius: CGFloat, _ degrees: Double) -> CGPoint {
        let a = degrees * .pi / 180
        return CGPoint(x: center.x + radius * CGFloat(cos(a)), y: center.y - radius * CGFloat(sin(a)))
    }

    /// Halbmesser der Scheibe, die den Himmelskörper zeigt.
    var bodyRadius: CGFloat { scene.transiting == .moon ? moonRadius : 9 * scale }

    /// Anfang und Weite des Bogens (Bildschirmwinkel), auf dem kürzeren Weg.
    var arc: (from: Double, sweep: Double) {
        let ahead = Ephemeris.norm(scene.skyTurn - scene.birthTurn)
        return ahead <= 180 ? (scene.birthTurn, ahead) : (scene.skyTurn, 360 - ahead)
    }

    /// Die zwölf Zeichen am Rand, nur wo die Fläche zu sehen ist.
    var signs: [(sign: Sign, point: CGPoint, isUp: Bool)] {
        Sign.allCases.compactMap { sign in
            let turn = AngleScene.turn(Double(sign.rawValue) * 30 + 15, ascendant: scene.ascendant)
            let isUp = turn < 180
            guard whole || (turn > 7 && turn < 173) else { return nil }
            return (sign, Self.point(center, radius * 0.934, turn), isUp)
        }
    }

    // MARK: Schrift ohne Überdeckung

    /// Ganz auf der Fläche, innerhalb des Tierkreises, und ganz über oder ganz unter dem Horizont.
    func fits(_ rect: CGRect) -> Bool {
        let edge = radius * 0.86
        // Die Ecke, die am weitesten vom Mittelpunkt liegt, entscheidet.
        let dx = max(abs(rect.minX - center.x), abs(rect.maxX - center.x)), dy = max(abs(rect.minY - center.y), abs(rect.maxY - center.y))
        if hypot(dx, dy) > edge { return false }
        if rect.maxY <= center.y - 4 { return true }
        return whole && rect.minY >= center.y + 4
    }

    private static func distance(_ p: CGPoint, _ rect: CGRect) -> CGFloat {
        hypot(max(rect.minX - p.x, 0, p.x - rect.maxX), max(rect.minY - p.y, 0, p.y - rect.maxY))
    }

    /// Liegt die Fläche frei von Mond, Geburtspunkt, beiden Linien und dem Bogen?
    func isFree(_ rect: CGRect) -> Bool {
        if Self.distance(skyPoint, rect) < bodyRadius + 4 { return false }
        if Self.distance(birthPoint, rect) < 15 * scale { return false }
        for end in [skyPoint, birthPoint] {
            for step in 0...40 {
                let t = CGFloat(step) / 40
                if Self.distance(CGPoint(x: center.x + (end.x - center.x) * t, y: center.y + (end.y - center.y) * t), rect) < 5 { return false }
            }
        }
        let (from, sweep) = arc
        for step in 0...24 where Self.distance(Self.point(center, 30 * scale, from + sweep * Double(step) / 24), rect) < 4 { return false }
        return true
    }

    /// Platz für den Namen neben dem Himmelskörper: rechts, links, darüber oder darunter.
    func nameSpot(_ box: CGSize) -> CGRect? {
        let half: CGFloat = box.width / 2
        let side: CGFloat = bodyRadius + 9 + half
        let above: CGFloat = bodyRadius + 9 + box.height / 2
        let heights: [CGFloat] = [-13, 0, 14, -28, 28]
        var offsets: [CGSize] = heights.map { CGSize(width: side, height: $0) }
        offsets += heights.map { CGSize(width: -side, height: $0) }
        offsets += [CGSize(width: 0, height: -above), CGSize(width: 0, height: above)]
        for offset in offsets {
            let dx = offset.width, dy = offset.height
            let rect = CGRect(x: skyPoint.x + dx - half, y: skyPoint.y + dy - box.height / 2, width: box.width, height: box.height)
            if fits(rect), isFree(rect) { return rect }
        }
        return nil
    }

    /// Platz für Zahl und Wort, so nah wie möglich an der Mitte des Winkels.
    func numberSpot(_ box: CGSize, name: CGRect?) -> CGRect? {
        let (from, sweep) = arc
        let wish = Self.point(center, radius * 0.5, from + sweep / 2)
        var best: (rect: CGRect, distance: CGFloat)?
        let step = max(4, 6 * scale)
        for y in stride(from: center.y - radius, through: whole ? center.y + radius : center.y, by: step) {
            for x in stride(from: center.x - radius, through: center.x + radius, by: step) {
                let away = hypot(x - wish.x, y - wish.y)
                if let best, best.distance <= away { continue }
                let rect = CGRect(x: x - box.width / 2, y: y - box.height / 2, width: box.width, height: box.height)
                if let name, name.insetBy(dx: -6, dy: -3).intersects(rect) { continue }
                if fits(rect), isFree(rect) { best = (rect, away) }
            }
        }
        return best?.rect
    }
}

/// Der Winkel: Himmel als Kuppel, der Mond mit echter Phase, die Stelle aus der Geburt in Orange. Die Tierkreiszeichen am Rand nennen
/// beim Antippen ihren Namen.
struct AngleDome: View {
    let scene: AngleScene
    /// Jahr der Geburt für „Stand von 1992“.
    let year: String
    /// Tierkreiszeichen am Rand: nur in der Rechnung, wo die Zahlen dazu stehen. Auf „Heute“ verlangten sie Vorwissen.
    var showsSigns = false
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var picked: Sign?

    private var big: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        VStack(spacing: 6) {
            GeometryReader { geo in
                let layout = DomeLayout(scene: scene, width: geo.size.width, big: big)
                Canvas { context, _ in draw(context, layout) }
                    .contentShape(Rectangle())
                    .gesture(SpatialTapGesture().onEnded { tap in pick(tap.location, layout) })
            }
            .aspectRatio(DomeLayout.aspect(whole: scene.needsWholeDisc, big: big), contentMode: .fit)
            if !big, !showsSigns { caption }
            if !big, showsSigns { birthCaption }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
        .accessibilityAddTraits(.isImage)
    }

    private var isTrailing: Bool { cos(scene.birthTurn * .pi / 180) >= 0 }

    /// Unter der Zeichnung, auf der Seite des orangen Punkts die Geburt; gegenüber, was gemessen wird. Der Bogen ist ein Winkel im
    /// Tierkreis: Die Höhe am Himmel steht in „So gerechnet“ und auf der Seite „Himmel“.
    private var caption: some View {
        HStack(alignment: .top, spacing: 16) {
            if isTrailing { measureLabel(.leading) }
            birthLabel(trailing: isTrailing)
            if !isTrailing { measureLabel(.trailing) }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, Ink.gutter)
    }

    private var birthCaption: some View {
        birthLabel(trailing: isTrailing)
            .frame(maxWidth: .infinity, alignment: isTrailing ? .trailing : .leading)
            .padding(.horizontal, Ink.gutter)
    }

    private func measureLabel(_ side: HorizontalAlignment) -> some View {
        Text(T("dome.measure")).font(InkFont.small()).foregroundStyle(Ink.mute)
            .multilineTextAlignment(side == .leading ? .leading : .trailing)
            .frame(maxWidth: .infinity, alignment: side == .leading ? .leading : .trailing)
    }

    private func birthLabel(trailing: Bool) -> some View {
        VStack(alignment: trailing ? .trailing : .leading, spacing: 1) {
            Text(T("your.\(scene.natal.rawValue)")).font(InkFont.text(15, weight: .semibold)).foregroundStyle(Ink.birthText)
            Text(T("dome.year", year)).font(InkFont.small()).foregroundStyle(Ink.mute)
        }
    }

    private var spoken: String {
        [TransitText.plain(scene.transiting, scene.kind, scene.natal),
         TransitText.body(scene.transiting) + ": " + TransitText.degree(scene.sky),
         T("your.\(scene.natal.rawValue)") + ": " + TransitText.degree(scene.birth)].joined(separator: " ")
    }

    private func pick(_ location: CGPoint, _ layout: DomeLayout) {
        guard !big, showsSigns else { return }
        let near = layout.signs.map { (sign: $0.sign, distance: hypot($0.point.x - location.x, $0.point.y - location.y)) }.min { $0.distance < $1.distance }
        guard let near, near.distance < 28 else { picked = nil; return }
        picked = picked == near.sign ? nil : near.sign
    }

    private func draw(_ context: GraphicsContext, _ layout: DomeLayout) {
        let c = layout.center, r = layout.radius, s = layout.scale
        func line(_ a: CGPoint, _ b: CGPoint) -> Path { Path { $0.move(to: a); $0.addLine(to: b) } }

        if layout.whole {
            context.fill(Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r)), with: .color(Ink.below))
        }
        context.fill(HalfDisc.path(center: c, radius: r), with: .color(Ink.sky))
        if !big, showsSigns { drawZodiac(context, layout) }
        context.stroke(line(CGPoint(x: 0, y: c.y), CGPoint(x: layout.size.width, y: c.y)), with: .color(Ink.horizon), lineWidth: 1.5)

        // Bogen des Winkels, dann die beiden Linien.
        let (from, sweep) = layout.arc
        if sweep > 8 {
            var bow = Path()
            for i in 0...60 {
                let p = DomeLayout.point(c, 30 * s, from + sweep * Double(i) / 60)
                if i == 0 { bow.move(to: p) } else { bow.addLine(to: p) }
            }
            context.stroke(bow, with: .color(layout.whole ? Ink.horizon : Ink.onSky), lineWidth: 2)
        }
        let skyIsUp = layout.skyPoint.y <= c.y + 0.5, birthIsUp = layout.birthPoint.y <= c.y + 0.5
        let round = StrokeStyle(lineWidth: 2.5, lineCap: .round)
        context.stroke(line(c, layout.skyPoint), with: .color(skyIsUp ? Ink.onSky : Ink.midnight), style: round)
        context.stroke(line(c, layout.birthPoint), with: .color(birthIsUp ? Ink.onSky : Ink.birth), style: round)

        if scene.transiting == .moon {
            MoonDisc.draw(in: context, center: layout.skyPoint, radius: layout.moonRadius, look: scene.moon)
        } else {
            context.fill(Path(ellipseIn: CGRect(x: layout.skyPoint.x - 9 * s, y: layout.skyPoint.y - 9 * s, width: 18 * s, height: 18 * s)),
                         with: .color(skyIsUp ? Ink.onSky : Ink.midnight))
        }
        let dot = (big ? 12 : 10) * s
        context.fill(Path(ellipseIn: CGRect(x: layout.birthPoint.x - dot, y: layout.birthPoint.y - dot, width: 2 * dot, height: 2 * dot)), with: .color(Ink.birth))
        CenterMark.draw(context, at: c, radius: 7 * s)
        drawWords(context, layout)
        if let picked { drawName(of: picked, context, layout) }
    }

    private func drawZodiac(_ context: GraphicsContext, _ layout: DomeLayout) {
        for sign in Sign.allCases {
            let turn = AngleScene.turn(Double(sign.rawValue) * 30, ascendant: scene.ascendant)
            let isUp = turn > 0 && turn < 180
            guard layout.whole || (turn > 2 && turn < 178) else { continue }
            let tick = Path {
                $0.move(to: DomeLayout.point(layout.center, layout.radius, turn))
                $0.addLine(to: DomeLayout.point(layout.center, layout.radius * 0.88, turn))
            }
            context.stroke(tick, with: .color(isUp ? Ink.skyMute.opacity(0.7) : Ink.horizon), lineWidth: 1)
        }
        for item in layout.signs {
            GlyphData.draw(GlyphData.signs[item.sign] ?? "", in: context, at: item.point, size: 14 * layout.scale,
                           color: item.isUp ? Ink.skyMute : Ink.mute, weight: 1.3)
        }
    }

    private func drawWords(_ context: GraphicsContext, _ layout: DomeLayout) {
        func tone(_ rect: CGRect) -> Color { rect.midY < layout.center.y ? Ink.onSky : Ink.ink }
        func text(_ value: String, _ font: Font) -> Text { Text(value).font(font) }
        let limit = CGSize(width: layout.size.width, height: 200)

        let name = text(TransitText.body(scene.transiting), InkFont.text(15, weight: .semibold))
        let nameBox = context.resolve(name).measure(in: limit)
        let nameSpot = big && scene.transiting == .moon ? nil : layout.nameSpot(nameBox)
        if let nameSpot { context.draw(name.foregroundColor(tone(nameSpot)), at: CGPoint(x: nameSpot.midX, y: nameSpot.midY)) }

        // Zuerst das Alltagswort, darunter klein die Zahl. Passt es nicht frei hin, wird das Wort kleiner, zuletzt bleibt die Zahl.
        let number = text("\(Int(scene.angle.rounded()))°", InkFont.text(15))
        let a = context.resolve(number).measure(in: limit)
        let choices: [(key: String, size: CGFloat)] = big ? [(".short", 17), (".short", 15)] : [("", 20), ("", 17), ("", 15), (".short", 15)]
        for choice in choices {
            let word = text(T("word.\(scene.kind)" + choice.key), InkFont.text(choice.size, weight: .semibold))
            let b = context.resolve(word).measure(in: limit)
            let both = CGSize(width: max(a.width, b.width), height: a.height + b.height)
            guard let spot = layout.numberSpot(both, name: nameSpot) else { continue }
            context.draw(word.foregroundColor(tone(spot)), at: CGPoint(x: spot.midX, y: spot.minY + b.height / 2))
            context.draw(number.foregroundColor(tone(spot)), at: CGPoint(x: spot.midX, y: spot.maxY - a.height / 2))
            return
        }
        if let spot = layout.numberSpot(a, name: nameSpot) {
            context.draw(number.foregroundColor(tone(spot)), at: CGPoint(x: spot.midX, y: spot.midY))
        }
    }

    private func drawName(of sign: Sign, _ context: GraphicsContext, _ layout: DomeLayout) {
        guard let item = layout.signs.first(where: { $0.sign == sign }) else { return }
        NameTag.draw(TransitText.sign(sign), in: context, near: item.point, towards: layout.center, width: layout.size.width)
    }
}

/// Obere Hälfte einer Scheibe.
enum HalfDisc {
    static func path(center: CGPoint, radius: CGFloat) -> Path {
        var path = Path()
        path.addArc(center: center, radius: radius, startAngle: .degrees(180), endAngle: .degrees(360), clockwise: false)
        path.closeSubpath()
        return path
    }
}

/// „Du“: der Mittelpunkt, von dem aus gemessen wird.
enum CenterMark {
    static func draw(_ context: GraphicsContext, at center: CGPoint, radius: CGFloat) {
        let box = CGRect(x: center.x - radius, y: center.y - radius, width: 2 * radius, height: 2 * radius)
        context.fill(Path(ellipseIn: box), with: .color(Ink.sky))
        context.stroke(Path(ellipseIn: box), with: .color(Ink.onSky), lineWidth: 2.5)
    }
}

/// Name eines angetippten Zeichens als kleines Schild daneben, immer ganz im Bild.
enum NameTag {
    static func draw(_ name: String, in context: GraphicsContext, near point: CGPoint, towards center: CGPoint, width: CGFloat) {
        let text = context.resolve(Text(name).font(InkFont.text(15, weight: .semibold)).foregroundColor(Color(hex: 0x111318)))
        let box = text.measure(in: CGSize(width: width - 60, height: 60))
        let length = max(1, hypot(center.x - point.x, center.y - point.y))
        let half = box.width / 2 + 12
        let x = min(max(point.x + (center.x - point.x) / length * 34, half + 4), width - half - 4)
        let y = point.y + (center.y - point.y) / length * 34
        let tag = CGRect(x: x - half, y: y - box.height / 2 - 6, width: 2 * half, height: box.height + 12)
        context.fill(Path(roundedRect: tag, cornerRadius: tag.height / 2), with: .color(.white))
        context.stroke(Path(roundedRect: tag, cornerRadius: tag.height / 2), with: .color(Color(hex: 0xC3CADF)), lineWidth: 1)
        context.draw(text, at: CGPoint(x: x, y: y))
    }
}

/// Bild der Begrüßung: der Mond in seiner heutigen Phase und ein Punkt für die Geburt, dazwischen ein Winkel. Reines Erklärbild; die
/// Phase ist überall auf der Erde dieselbe und braucht weder Ort noch Geburtsdaten.
struct WelcomeDome: View {
    var body: some View {
        Canvas { context, size in
            let s = size.width / 393, c = CGPoint(x: size.width / 2, y: 242 * s)
            context.fill(HalfDisc.path(center: c, radius: 240 * s), with: .color(Ink.sky))
            context.stroke(Path { $0.move(to: CGPoint(x: 0, y: c.y)); $0.addLine(to: CGPoint(x: size.width, y: c.y)) }, with: .color(Ink.horizon), lineWidth: 1.5)
            let moon = DomeLayout.point(c, 176 * s, 112), birth = DomeLayout.point(c, 180 * s, 28)
            var bow = Path()
            for i in 0...40 {
                let p = DomeLayout.point(c, 30 * s, 28 + 84 * Double(i) / 40)
                if i == 0 { bow.move(to: p) } else { bow.addLine(to: p) }
            }
            context.stroke(bow, with: .color(Ink.onSky), lineWidth: 2)
            for end in [moon, birth] {
                context.stroke(Path { $0.move(to: c); $0.addLine(to: end) }, with: .color(Ink.onSky), style: StrokeStyle(lineWidth: 2.5, lineCap: .round))
            }
            MoonDisc.draw(in: context, center: moon, radius: 62 * s, look: MoonLook(at: SkyClock.now))
            context.fill(Path(ellipseIn: CGRect(x: birth.x - 15 * s, y: birth.y - 15 * s, width: 30 * s, height: 30 * s)), with: .color(Ink.birth))
            CenterMark.draw(context, at: c, radius: 7 * s)
            let left = moon.x + 73 * s
            context.draw(FitText.line(T("welcome.moon"), in: context, size: 17, width: size.width - left - 14, color: Ink.onSky), at: CGPoint(x: left, y: moon.y), anchor: .leading)
            context.draw(FitText.line(T("welcome.birth"), in: context, size: 17, width: size.width * 0.5, color: Ink.onSky), at: CGPoint(x: size.width - 20, y: birth.y - 32 * s), anchor: .trailing)
        }
        .aspectRatio(393 / 252, contentMode: .fit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("welcome.moon") + ", " + T("welcome.birth"))
        .accessibilityAddTraits(.isImage)
    }
}

/// Schrift in einer Zeichnung: so groß wie eingestellt, aber nie breiter als ihr Platz.
enum FitText {
    static func line(_ text: String, in context: GraphicsContext, size: CGFloat, weight: Font.Weight = .semibold, width: CGFloat, color: Color) -> GraphicsContext.ResolvedText {
        func resolved(_ points: CGFloat) -> GraphicsContext.ResolvedText {
            context.resolve(Text(text).font(.system(size: points, weight: weight)).foregroundColor(color))
        }
        let wish = min(InkFont.scaled(size), size * 1.4)
        let needed = resolved(wish).measure(in: CGSize(width: 2000, height: 200)).width
        return resolved(needed > width ? wish * width / needed : wish)
    }
}
