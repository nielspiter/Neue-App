import SwiftUI
import PhotoCore

/// Lage der beiden Geländestücke auf der neuen Bezahlseite. Alle Bildmaße beziehen sich auf `reviere-hell` und `reviere-dunkel` (1312 × 935).
enum BoldTerrain {
    static let picture = CGSize(width: 1312, height: 935)
    /// Nur das Gelände, ohne die weichen Schatten am Rand.
    static let land = CGRect(x: 86, y: 74, width: 1158, height: 792)
    /// Hier läuft der Schatten links aus. So viel Rand bleibt auf beiden Seiten: Der Schatten endet weich, und rechts steht das zweite Revier frei.
    private static let shadeLeft: CGFloat = 13
    /// Fenster der Kanzel auf dem eigenen Revier: Dort beginnt die Windfahne.
    static let window = CGPoint(x: 452, y: 282)
    /// Dasselbe Fenster auf dem zweiten Revier.
    static let otherWindow = CGPoint(x: 1062, y: 196)
    /// Dach der Kanzel: Darüber steht der Name des eigenen Reviers.
    static let roof = CGPoint(x: 430, y: 234)
    /// Freie Fläche unter dem zweiten Revier: Dort steht dessen Name.
    static let corner = CGPoint(x: 925, y: 424)
    /// So weit reicht der Himmel unter die Statusleiste: mehr als die höchste Statusleiste (iPhone Air: 68), sonst bleibt am Bildrand ein Streifen.
    static let above: CGFloat = 120
    /// Freier Schnee unter der Kanzel: Hier steht das Urteil, wenn über ihr kein Platz ist.
    static let snow = CGPoint(x: 560, y: 500)
    /// Unterkante des Schließen-Knopfs mit etwas Luft, und die Breite, die er an der rechten Seite braucht.
    private static let close = CGSize(width: 72, height: 44)
    private static let bottom: CGFloat = 6

    /// Punkte je Bildpunkt: so breit wie der Bildschirm, wenn die Höhe reicht. Auf niedrigen Bildschirmen schmaler; dann steht das Gelände neben
    /// dem Schließen-Knopf statt darunter.
    static func scale(_ size: CGSize) -> CGFloat {
        let under = min(size.width / (2 * (land.midX - shadeLeft)), (size.height - close.height - bottom) / land.height)
        let beside = min((size.width - 2 * close.width) / land.width, (size.height - bottom) / land.height)
        return max(under, beside, 0.05)
    }

    /// Ein Bildpunkt auf der Fläche `size`: Das Gelände steht mittig und unten auf.
    static func place(_ point: CGPoint, in size: CGSize) -> CGPoint {
        let k = scale(size)
        return CGPoint(x: size.width / 2 + (point.x - land.midX) * k, y: size.height - bottom + (point.y - land.maxY) * k)
    }

    /// Wo Name und Urteil über der Kanzel stehen, damit die Fahne sie nicht kreuzt: meist links bis knapp hinter das Dach; zieht der Geruch gerade
    /// nach oben, weiter links; zieht er nach oben links, rechts vom Dach.
    enum NameSide: Equatable { case left, farLeft, right }

    static func nameSide(_ wind: WindDir?) -> NameSide {
        guard let wind else { return .left }
        let bearing = wind.scentDegrees.truncatingRemainder(dividingBy: 360)
        if bearing > 290, bearing < 340 { return .right }
        return bearing >= 340 || bearing < 20 ? .farLeft : .left
    }

    /// Eine Linie der Windfahne, Anteile von 0 bis 1. `side`: -1 bis 1 quer zum Wind, `phase` verschiebt die Wellen.
    /// `bearing`: Richtung, in die der Geruch zieht; das Gelände ist schräg von oben gesehen, darum ist Nord-Süd verkürzt.
    static func streak(side: Double, phase: Double, bearing: Double, steps: Int = 24) -> [CGPoint] {
        let angle = bearing * .pi / 180
        let aheadX = sin(angle), aheadY = -cos(angle) * 0.6
        let acrossX = cos(angle), acrossY = sin(angle) * 0.6
        return (0...max(steps, 1)).map { step -> CGPoint in
            let t = Double(step) / Double(max(steps, 1))
            let wave = sin(t * 7 + side * 2.4 - phase) * 0.028 * t
            let spread = side * 0.2 * pow(t, 0.75) + wave
            let x: Double = aheadX * t + acrossX * spread
            let y: Double = aheadY * t + acrossY * spread
            return CGPoint(x: x, y: y)
        }
    }

    static func image(isDark: Bool) -> UIImage? { isDark ? dark : light }
    private static let light = load("reviere-hell")
    private static let dark = load("reviere-dunkel")

    private static func load(_ name: String) -> UIImage? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "webp"), let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }
}

/// Zwei Geländestücke im Schnee: vorn das eigene Revier mit Kanzel und Windfahne, dahinter ein zweites als Beispiel. Genau das öffnet Premium.
struct BoldGrounds: View {
    let name: String
    /// Noch kein eigenes Revier: Auch das vordere ist ein Beispiel.
    let isExample: Bool
    /// Ohne Wind gibt es keine Fahne.
    let wind: WindDir?
    let fit: WindFit
    /// So viele Sitze passen jetzt; dieselbe Aussage wie auf der bisherigen Bezahlseite.
    let count: Int
    /// Wind, Urteil und Zahl im zweiten Revier, dem Beispiel.
    let other: (wind: WindDir, fit: WindFit, count: Int)
    @Environment(\.colorScheme) private var scheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Höhe einer Zeile neben den Revieren.
    private static let line: CGFloat = 21
    /// Luft zwischen Dach und Schrift.
    private static let air: CGFloat = 12

    private var isStill: Bool { reduceMotion || ScreenshotSupport.isShot }

    var body: some View {
        GeometryReader { g in
            let size = g.size
            let k = BoldTerrain.scale(size)
            ZStack(alignment: .topLeading) {
                sky(size)
                terrain(size, k)
                // Ohne eigenen Sitz mit Windangabe gäbe es zur Fahne nichts zu sagen.
                if let wind, fit != .unknown { flag(wind, fit, length: 300 * k, from: BoldTerrain.place(BoldTerrain.window, in: size)) }
                flag(other.wind, other.fit, length: 200 * k, from: BoldTerrain.place(BoldTerrain.otherWindow, in: size))
                ownName(size)
                exampleName(size, k)
            }
            .frame(width: size.width, height: size.height, alignment: .topLeading)
            // Die Schrift im Bild hat feste Plätze.
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
        }
    }

    private func sky(_ size: CGSize) -> some View {
        let top = scheme == .dark ? Color(hex: 0x141B26) : Color(hex: 0xE6ECF5)
        return LinearGradient(colors: [top, AppRecipe.page], startPoint: .top, endPoint: .bottom)
            .frame(width: size.width, height: size.height + BoldTerrain.above)
            .offset(y: -BoldTerrain.above)
    }

    @ViewBuilder private func terrain(_ size: CGSize, _ k: CGFloat) -> some View {
        if let image = BoldTerrain.image(isDark: scheme == .dark) {
            let origin = BoldTerrain.place(.zero, in: size)
            Image(uiImage: image).resizable()
                .frame(width: BoldTerrain.picture.width * k, height: BoldTerrain.picture.height * k)
                .offset(x: origin.x, y: origin.y)
        }
    }

    /// Die eine ruhige Bewegung der Seite: Die Fahne zieht langsam in Windrichtung. Mit „Bewegung reduzieren“ steht sie still.
    private func flag(_ wind: WindDir, _ fit: WindFit, length: CGFloat, from start: CGPoint) -> some View {
        TimelineView(.animation(minimumInterval: 1.0 / 24, paused: isStill)) { moment in
            let seconds = moment.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 1200)
            let phase = isStill ? 0.8 : seconds * 0.9
            Canvas { ctx, _ in draw(ctx, wind.scentDegrees, AppRecipe.flagColor(fit), length: length, from: start, phase: phase) }
        }
        .allowsHitTesting(false)
    }

    private func draw(_ ctx: GraphicsContext, _ bearing: Double, _ color: Color, length: CGFloat, from start: CGPoint, phase: Double) {
        let shading = GraphicsContext.Shading.radialGradient(Gradient(stops: [.init(color: color, location: 0), .init(color: color.opacity(0.85), location: 0.55),
                                                                              .init(color: color.opacity(0), location: 1)]),
                                                             center: start, startRadius: 0, endRadius: length)
        for index in 0..<13 {
            let side = Double(index) / 6 - 1
            let points = BoldTerrain.streak(side: side, phase: phase, bearing: bearing)
            let placed = points.map { CGPoint(x: start.x + $0.x * length, y: start.y + $0.y * length) }
            var path = Path()
            path.addLines(placed)
            ctx.stroke(path, with: shading, style: StrokeStyle(lineWidth: index % 3 == 0 ? 2.4 : 1.4, lineCap: .round, lineJoin: .round))
        }
    }

    /// Über der Kanzel, an der die Fahne beginnt: der Name und in ihrer Farbe, was sie sagt. Ist dort zu wenig Höhe, steht das Urteil im Schnee.
    @ViewBuilder private func ownName(_ size: CGSize) -> some View {
        let at = BoldTerrain.place(BoldTerrain.roof, in: size)
        let side = BoldTerrain.nameSide(wind)
        let lines: CGFloat = isExample ? 3 : 2
        let hasRoom = at.y >= lines * Self.line + Self.air
        let edge: CGFloat = side == .farLeft ? at.x - 24 : at.x + 26
        let room: CGFloat = side == .right ? 130 : max(edge - 12, 60)
        let height: CGFloat = lines * Self.line
        VStack(alignment: side == .right ? .leading : .trailing, spacing: 0) {
            Text(name).jk(15, .semibold).foregroundStyle(AppRecipe.ink)
            if isExample { exampleTag }
            if hasRoom { verdict(fit, count) }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .modifier(Halo())
        .frame(width: room, height: height, alignment: side == .right ? .bottomLeading : .bottomTrailing)
        .offset(x: side == .right ? edge : edge - room, y: at.y - (hasRoom ? Self.air : 6) - height)
        if !hasRoom {
            let snow = BoldTerrain.place(BoldTerrain.snow, in: size)
            verdict(fit, count)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .modifier(Halo())
                .frame(width: min(130, 620 * BoldTerrain.scale(size)), height: Self.line)
                .position(x: snow.x, y: snow.y)
        }
    }

    private func exampleName(_ size: CGSize, _ k: CGFloat) -> some View {
        let at = BoldTerrain.place(BoldTerrain.corner, in: size)
        let room = max(size.width - 12 - at.x, 60)
        return VStack(alignment: .leading, spacing: 0) {
            Text(T("demo.revier2")).jk(15, .semibold).foregroundStyle(AppRecipe.ink)
            // Auf niedrigen Bildschirmen reicht die Höhe bis zur Überschrift nur für zwei Zeilen.
            if k >= 0.2 { verdict(other.fit, other.count) }
            exampleTag
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .modifier(Halo())
        .frame(width: room, height: 3 * Self.line, alignment: .topLeading)
        .offset(x: at.x, y: at.y)
    }

    /// Was die Fahne heißt: „2 Sitze passen“. Ohne Wind oder ohne Sitze gibt es kein Urteil.
    @ViewBuilder private func verdict(_ fit: WindFit, _ count: Int) -> some View {
        if fit != .unknown {
            let text = count == 0 ? T("map.fit.now.none") : count == 1 ? T("map.fit.now.one") : T("map.fit.now", count)
            FitLabel(fit: fit, text: text, size: 15)
        }
    }

    private var exampleTag: some View { Text(T("map.example")).jk(13).foregroundStyle(AppRecipe.muted) }
}
