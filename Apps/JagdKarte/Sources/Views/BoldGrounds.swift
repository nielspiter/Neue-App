import SwiftUI
import PhotoCore

/// Lage der beiden Geländestücke auf der neuen Bezahlseite. Alle Bildmaße beziehen sich auf `reviere-hell` und `reviere-dunkel` (1312 × 935).
enum BoldTerrain {
    static let picture = CGSize(width: 1312, height: 935)
    /// Nur das Gelände, ohne die weichen Schatten am Rand.
    static let land = CGRect(x: 86, y: 74, width: 1158, height: 792)
    /// Rand zwischen Gelände und Bildschirm, links wie rechts. Der weiche Schatten läuft darin aus.
    static let margin: CGFloat = 26
    /// Seitenrand der Seite: Hier beginnen und enden die Beschriftungen.
    static let gutter: CGFloat = 20
    /// Fenster der Kanzel auf dem eigenen Revier: Dort beginnt die Windfahne.
    static let window = CGPoint(x: 452, y: 282)
    /// Dasselbe Fenster auf dem zweiten Revier.
    static let otherWindow = CGPoint(x: 1062, y: 196)
    /// Dach der Kanzel: Links darüber steht der Name des eigenen Reviers.
    static let roof = CGPoint(x: 430, y: 234)
    /// Freie Fläche unter dem zweiten Revier: Dort steht dessen Name, mit Abstand zu beiden Geländestücken.
    static let corner = CGPoint(x: 936, y: 446)
    /// Rechte Kante des eigenen Reviers neben diesem Namen und Unterkante des zweiten über ihm, am Bild gemessen.
    static let besideCorner = CGPoint(x: 898, y: 404)
    /// So weit reicht der Himmel unter die Statusleiste: mehr als die höchste Statusleiste (iPhone Air: 68), sonst bleibt am Bildrand ein Streifen.
    static let above: CGFloat = 120
    /// Linke Ecke dieses Dachs und des zweiten Reviers: So weit nach rechts darf der Name reichen.
    private static let roofLeft: CGFloat = 397
    private static let otherLeft: CGFloat = 780
    /// Unterkante des Schließen-Knopfs mit etwas Luft, und die Breite, die er an der rechten Seite braucht.
    private static let close = CGSize(width: 72, height: 44)
    private static let bottom: CGFloat = 6

    /// Punkte je Bildpunkt: so breit wie der Bildschirm, wenn die Höhe reicht. Auf niedrigen Bildschirmen schmaler; dann steht das Gelände neben
    /// dem Schließen-Knopf statt darunter.
    static func scale(_ size: CGSize) -> CGFloat {
        let under = min((size.width - 2 * margin) / land.width, (size.height - close.height - bottom) / land.height)
        let beside = min((size.width - 2 * close.width) / land.width, (size.height - bottom) / land.height)
        return max(under, beside, 0.05)
    }

    /// Ein Bildpunkt auf der Fläche `size`: Das Gelände steht mittig und unten auf.
    static func place(_ point: CGPoint, in size: CGSize) -> CGPoint {
        let k = scale(size)
        return CGPoint(x: size.width / 2 + (point.x - land.midX) * k, y: size.height - bottom + (point.y - land.maxY) * k)
    }

    // MARK: Weitere Kanzeln

    /// Eine Kanzel steht schon im Bild. Passen mehrere Sitze, kommen so viele dazu, dass man sie nachzählen kann. Fußpunkte in der Reihenfolge,
    /// in der sie dazukommen, zugleich die Reihenfolge der Felder in `sitze-hell` und `sitze-dunkel`; das letzte Feld gehört zum zweiten Revier.
    static let feet: [CGPoint] = [CGPoint(x: 719, y: 516), CGPoint(x: 348, y: 596), CGPoint(x: 545, y: 567), CGPoint(x: 798, y: 674),
                                  CGPoint(x: 238, y: 699), CGPoint(x: 909, y: 259)]
    /// Ein Feld ist so breit wie hoch; so liegt darin der Fußpunkt.
    static let cell: CGFloat = 180
    private static let footInCell = CGPoint(x: 130, y: 158)

    /// Felder der Kanzeln, die zur ersten dazukommen, von hinten nach vorn. Platz ist für sechs Sitze im eigenen und zwei im zweiten Revier.
    static func extras(_ count: Int, isOther: Bool) -> [Int] {
        let last = feet.count - 1
        if isOther { return count > 1 ? [last] : [] }
        return Array(0..<min(max(count - 1, 0), last)).sorted { feet[$0].y < feet[$1].y }
    }

    /// Linke obere Ecke eines Felds im Bild.
    static func corner(of index: Int) -> CGPoint { CGPoint(x: feet[index].x - footInCell.x, y: feet[index].y - footInCell.y) }
    /// Fenster dieser Kanzel: Dort beginnt ihre Fahne.
    static func window(of index: Int) -> CGPoint { CGPoint(x: feet[index].x + 6, y: feet[index].y - 72) }

    // MARK: Name des eigenen Reviers

    struct Label: Equatable {
        let frame: CGRect
        /// Wenig Höhe: Name und „Beispiel“ teilen sich eine Zeile, alles steht neben dem Dach statt darüber.
        let isNarrow: Bool
    }

    /// Links oben am Seitenrand, über dem Gelände und über allem, was die Fahne der ersten Kanzel (`length`) dort erreicht.
    static func ownLabel(in size: CGSize, wind: WindDir?, length: CGFloat, lines: Int, line: CGFloat) -> Label {
        let k = scale(size)
        let right = min(gutter + 170, place(CGPoint(x: otherLeft, y: 0), in: size).x - 8)
        var bottom = place(roof, in: size).y - 10
        if let wind {
            let start = place(window, in: size)
            for side in [-1.0, -0.5, 0, 0.5, 1] {
                for point in streak(side: side, phase: 0.8, bearing: wind.scentDegrees) where start.x + point.x * length * k <= right {
                    bottom = min(bottom, start.y + point.y * length * k - 5)
                }
            }
        }
        let height = CGFloat(lines) * line
        if bottom >= height {
            return Label(frame: CGRect(x: gutter, y: bottom - height, width: right - gutter, height: height), isNarrow: false)
        }
        let beside = max(place(CGPoint(x: roofLeft, y: 0), in: size).x - 8 - gutter, 60)
        let low = min(CGFloat(lines), 2) * line
        return Label(frame: CGRect(x: gutter, y: max(bottom - low, 0), width: beside, height: low), isNarrow: true)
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

    /// Die weiteren Kanzeln mit ihrem Schatten, je Feld ein Bild.
    static func seats(isDark: Bool) -> [UIImage] { isDark ? darkSeats : lightSeats }
    private static let lightSeats = cut("sitze-hell")
    private static let darkSeats = cut("sitze-dunkel")

    private static func cut(_ name: String) -> [UIImage] {
        guard let sheet = load(name)?.cgImage else { return [] }
        return feet.indices.compactMap { index in
            let field = CGRect(x: CGFloat(index) * cell, y: 0, width: cell, height: cell)
            return sheet.cropping(to: field).map { UIImage(cgImage: $0) }
        }
    }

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
    /// Länge der Fahnen in Bildpunkten: an der ersten Kanzel, im zweiten Revier und an jeder weiteren.
    private static let ownFlag: CGFloat = 300
    private static let otherFlag: CGFloat = 200
    private static let extraFlag: CGFloat = 150

    private var isStill: Bool { reduceMotion || ScreenshotSupport.isShot }

    var body: some View {
        GeometryReader { g in
            let size = g.size
            let k = BoldTerrain.scale(size)
            ZStack(alignment: .topLeading) {
                sky(size)
                terrain(size, k)
                let own = BoldTerrain.extras(count, isOther: false)
                let next = BoldTerrain.extras(other.count, isOther: true)
                ForEach(own + next, id: \.self) { seat($0, size, k) }
                // Ohne eigenen Sitz mit Windangabe gäbe es zur Fahne nichts zu sagen.
                if let wind, fit != .unknown {
                    flag(wind, fit, length: Self.ownFlag * k, from: BoldTerrain.place(BoldTerrain.window, in: size))
                    ForEach(own, id: \.self) { index in
                        flag(wind, fit, length: Self.extraFlag * k, from: BoldTerrain.place(BoldTerrain.window(of: index), in: size))
                    }
                }
                ForEach(next, id: \.self) { index in
                    flag(other.wind, other.fit, length: Self.extraFlag * k, from: BoldTerrain.place(BoldTerrain.window(of: index), in: size))
                }
                flag(other.wind, other.fit, length: Self.otherFlag * k, from: BoldTerrain.place(BoldTerrain.otherWindow, in: size))
                ownName(size)
                exampleName(size)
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

    @ViewBuilder private func seat(_ index: Int, _ size: CGSize, _ k: CGFloat) -> some View {
        let images = BoldTerrain.seats(isDark: scheme == .dark)
        if images.indices.contains(index) {
            let origin = BoldTerrain.place(BoldTerrain.corner(of: index), in: size)
            Image(uiImage: images[index]).resizable()
                .frame(width: BoldTerrain.cell * k, height: BoldTerrain.cell * k)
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

    /// Links oben neben dem Gelände, bündig mit dem Text der Seite: der Name und in der Farbe der Fahnen, was sie sagen.
    private func ownName(_ size: CGSize) -> some View {
        let lines = 1 + (isExample ? 1 : 0) + (fit == .unknown ? 0 : 1)
        let label = BoldTerrain.ownLabel(in: size, wind: fit == .unknown ? nil : wind, length: Self.ownFlag, lines: lines, line: Self.line)
        return VStack(alignment: .leading, spacing: 0) {
            if label.isNarrow {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    title(name)
                    if isExample { exampleTag }
                }
            } else {
                title(name)
                if isExample { exampleTag }
            }
            verdict(fit, count)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .modifier(Halo())
        .frame(width: label.frame.width, height: label.frame.height, alignment: .bottomLeading)
        .offset(x: label.frame.minX, y: label.frame.minY)
    }

    /// Rechts unten neben dem zweiten Gelände, ebenso linksbündig und bis zum Seitenrand. Nur in den längsten Sprachen darf das Urteil dort zwei Zeilen haben.
    private func exampleName(_ size: CGSize) -> some View {
        let at = BoldTerrain.place(BoldTerrain.corner, in: size)
        let room = max(size.width - BoldTerrain.gutter - at.x, 60)
        return VStack(alignment: .leading, spacing: 0) {
            title(T("demo.revier2"))
            exampleTag
            verdict(other.fit, other.count, lines: 2)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .modifier(Halo())
        .frame(width: room, height: max(size.height - at.y, Self.line), alignment: .topLeading)
        .offset(x: at.x, y: at.y)
    }

    private func title(_ text: String) -> some View { Text(text).jk(15, .semibold).foregroundStyle(AppRecipe.ink) }

    /// Was die Fahne heißt: „2 Sitze passen“. Ohne Wind oder ohne Sitze gibt es kein Urteil. Ohne Zeichen davor, das sagt der Satz schon: So passt er
    /// neben „Erlengrund“ in eine Zeile, in langen Sprachen etwas kleiner.
    @ViewBuilder private func verdict(_ fit: WindFit, _ count: Int, lines: Int = 1) -> some View {
        if fit != .unknown {
            let text = count == 0 ? T("map.fit.now.none") : count == 1 ? T("map.fit.now.one") : T("map.fit.now", count)
            ViewThatFits(in: .horizontal) {
                Text(text).jk(15, .semibold).lineLimit(1)
                Text(text).jk(14, .semibold).lineLimit(1)
                Text(text).jk(13, .semibold).lineLimit(1)
                Text(text).jk(13, .semibold).lineLimit(lines).fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(AppRecipe.color(fit))
        }
    }

    private var exampleTag: some View { Text(T("map.example")).jk(13).foregroundStyle(AppRecipe.muted) }
}
