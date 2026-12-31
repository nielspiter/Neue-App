import SwiftUI
import PhotoCore

/// Lage des Sitzmodells auf „Ich“ in der neuen Gestaltung. Das Gelände ist gerendert, alles darauf (Bogen, Fahnen, Himmelsrichtungen, Zahlen)
/// zeichnet die App aus den Daten des Sitzes. Damit beides aufeinander liegt, rechnet `project` mit derselben Kamera wie das Bild.
/// Bildmaße beziehen sich auf 420 × 360 (die Dateien sind doppelt so groß); Geländemaße: x nach Osten, y nach Norden, der Sitz steht bei 0.
enum SeatModel {
    static let picture = CGSize(width: 420, height: 360)
    /// Ausschnitt, der auf die Seite kommt: das Gelände ohne die leeren Ränder. Der weiche Schatten läuft darüber hinaus.
    static let land = CGRect(x: 35, y: 44, width: 350, height: 304)
    /// So weit rechts und links darf eine Zahl stehen.
    static let sides: ClosedRange<CGFloat> = 18...402
    /// Bis zu dieser Breite passt eine Zahl links und rechts neben den Kranz.
    static let widest: CGFloat = 96
    /// Kranz am Boden: innere und äußere Kante.
    static let inner: Double = 4.5
    static let outer: Double = 5.1
    /// Abstand einer Zahl zum Kranz: Der grüne Bogen bleibt immer frei.
    static let clear: CGFloat = 6

    // Kamera des Bilds: Neigung, Abstand, Höhe des Blickpunkts, Brennweite in Bildpunkten.
    private static let pitch: Double = 47 * .pi / 180
    private static let distance: Double = 44
    private static let aim: Double = 0.4
    private static let focal: Double = 74.0 / 36.0 * 360.0

    static func project(_ x: Double, _ y: Double, _ z: Double = 0) -> CGPoint {
        let ahead: Double = y + cos(pitch) * distance
        let above: Double = z - aim - sin(pitch) * distance
        let depth: Double = ahead * cos(pitch) - above * sin(pitch)
        let rise: Double = ahead * sin(pitch) + above * cos(pitch)
        return CGPoint(x: 210 + x / depth * focal, y: 180 - rise / depth * focal)
    }

    /// Punkt am Boden in dieser Himmelsrichtung, `radius` vom Sitz entfernt.
    static func ground(_ bearing: Double, _ radius: Double) -> CGPoint {
        let a: Double = bearing * .pi / 180
        return project(radius * sin(a), radius * cos(a))
    }

    /// Stück des Kranzes zwischen zwei Himmelsrichtungen.
    static func band(from start: Double, to end: Double) -> [CGPoint] {
        let steps = max(Int((end - start) / 3), 12)
        let angles: [Double] = (0...steps).map { start + (end - start) * Double($0) / Double(steps) }
        let near: [CGPoint] = angles.map { ground($0, inner) }
        let far: [CGPoint] = angles.reversed().map { ground($0, outer) }
        return near + far
    }

    /// Äußere Kante des Kranzes, dicht genug für `badge`.
    static let edge: [CGPoint] = (0..<120).map { ground(Double($0) * 3, outer) }

    /// Mitte einer Himmelsrichtung ohne Zahl. Norden steht etwas weiter draußen, sonst läge es auf dem Dach.
    static func letter(_ wind: WindDir) -> CGPoint { ground(wind.degrees, wind == .n ? 7.6 : 6.1) }

    /// Mitte einer Zahl der Größe `size`: in ihrer Himmelsrichtung so nah wie möglich, aber ganz außerhalb des Kranzes.
    static func badge(_ wind: WindDir, size: CGSize) -> CGPoint {
        let halfWidth: CGFloat = size.width / 2, halfHeight: CGFloat = size.height / 2
        var radius: Double = wind == .n ? 9.2 : outer
        var middle = CGPoint.zero
        while radius < 11 {
            let spot = ground(wind.degrees, radius)
            let low: CGFloat = sides.lowerBound + halfWidth, high: CGFloat = sides.upperBound - halfWidth
            middle = CGPoint(x: min(max(spot.x, low), high), y: spot.y)
            let box = CGRect(x: middle.x - halfWidth, y: middle.y - halfHeight, width: size.width, height: size.height)
            let room = box.insetBy(dx: -clear, dy: -clear)
            if !edge.contains(where: { room.contains($0) }) { return middle }
            radius += 0.1
        }
        return middle
    }

    /// Eine Linie des Windes, der aus `bearing` kommt: vom Sitz nach außen. `side`: -1 bis 1 quer dazu.
    static func stream(_ bearing: Double, side: Double) -> [CGPoint] {
        let a: Double = bearing * .pi / 180, length = 8.0
        let aheadX: Double = sin(a), aheadY: Double = cos(a)
        return (0...24).map { step -> CGPoint in
            let t: Double = Double(step) / 24
            let far: Double = 0.9 + t * length
            let wave: Double = 0.072 * length * sin(t * 5.2 + side * 1.5 + 0.6) * t
            let across: Double = side * (0.1 + 0.2 * length * pow(t, 0.82)) + wave
            let x: Double = aheadX * far + aheadY * across
            let y: Double = aheadY * far - aheadX * across
            return project(x, y, 0.15)
        }
    }

    /// Pfeil zwischen Kranz und Sitz: Dorthin weht der Wind.
    static func arrow(_ bearing: Double) -> [CGPoint] {
        [ground(bearing - 9, 3.2), ground(bearing, 2.4), ground(bearing + 9, 3.2)]
    }

    static func image(isDark: Bool) -> UIImage? { isDark ? dark : light }
    static func seat(isDark: Bool) -> UIImage? { isDark ? darkSeat : lightSeat }
    private static let light = BoldTerrain.load("sitzmodell-hell")
    private static let dark = BoldTerrain.load("sitzmodell-dunkel")
    /// Nur die Kanzel: Sie steht über Fahnen und Kranz.
    private static let lightSeat = BoldTerrain.load("sitzkanzel-hell")
    private static let darkSeat = BoldTerrain.load("sitzkanzel-dunkel")
}

/// Der Sitz als Modell: grüner Bogen und grüne Buchstaben = gute Winde, schwarze Zahl = Tage mit Erfolg bei Wind aus dieser Richtung,
/// die Fahne zeigt, woher er kam. Grau ist eine Fahne, wenn dieser Wind nicht als gut eingetragen ist.
struct SeatModelView: View {
    let good: [WindDir]
    let won: [WindWin]
    @Environment(\.colorScheme) private var scheme

    /// „2 Tage“
    static func days(_ count: Int) -> String { count == 1 ? T("me.wins.day.one") : T("me.wins.day.other", count) }
    /// „3 Tage mit Erfolg“
    static func total(_ count: Int) -> String { count == 1 ? T("me.wins.total.one") : T("me.wins.total.other", count) }

    var body: some View {
        GeometryReader { g in
            let k: CGFloat = g.size.width / SeatModel.land.width
            Canvas { ctx, _ in draw(ctx, k) }
                .frame(width: SeatModel.picture.width * k, height: SeatModel.picture.height * k)
                .offset(x: -SeatModel.land.minX * k, y: -SeatModel.land.minY * k)
        }
        .aspectRatio(SeatModel.land.width / SeatModel.land.height, contentMode: .fit)
        .frame(maxWidth: 440)
        .accessibilityHidden(true)
    }

    private func draw(_ ctx: GraphicsContext, _ k: CGFloat) {
        let isDark = scheme == .dark
        let whole = CGRect(x: 0, y: 0, width: SeatModel.picture.width * k, height: SeatModel.picture.height * k)
        if let land = SeatModel.image(isDark: isDark) { ctx.draw(Image(uiImage: land), in: whole) }
        ring(ctx, k)
        for win in won { flow(ctx, win.wind, k) }
        if let seat = SeatModel.seat(isDark: isDark) { ctx.draw(Image(uiImage: seat), in: whole) }
        for wind in WindDir.allCases where !won.contains(where: { $0.wind == wind }) { letter(ctx, wind, k) }
        for win in won { badge(ctx, win, k) }
    }

    private func path(_ points: [CGPoint], _ k: CGFloat) -> Path {
        var path = Path()
        path.addLines(points.map { CGPoint(x: $0.x * k, y: $0.y * k) })
        return path
    }

    private func ring(_ ctx: GraphicsContext, _ k: CGFloat) {
        // Ganz grau, darüber die guten Winde: So bleibt zwischen zwei Stücken keine Naht.
        var rest = path(SeatModel.band(from: 0, to: 360), k)
        rest.closeSubpath()
        ctx.fill(rest, with: .color(AppRecipe.other.opacity(0.6)))
        for wind in good {
            var part = path(SeatModel.band(from: wind.degrees - 23, to: wind.degrees + 23), k)
            part.closeSubpath()
            ctx.fill(part, with: .color(AppRecipe.flagGood))
        }
    }

    private func flow(_ ctx: GraphicsContext, _ wind: WindDir, _ k: CGFloat) {
        let color = good.contains(wind) ? AppRecipe.flagGood : AppRecipe.muted
        let start = SeatModel.ground(wind.degrees, 0.9), end = SeatModel.ground(wind.degrees, 8.9)
        let fade = Gradient(stops: [.init(color: color, location: 0), .init(color: color.opacity(0.8), location: 0.7), .init(color: color.opacity(0), location: 1)])
        let from = CGPoint(x: start.x * k, y: start.y * k), to = CGPoint(x: end.x * k, y: end.y * k)
        let shading = GraphicsContext.Shading.linearGradient(fade, startPoint: from, endPoint: to)
        for index in 0..<9 {
            let side = Double(index) / 4 - 1
            let line = path(SeatModel.stream(wind.degrees, side: side), k)
            ctx.stroke(line, with: shading, style: StrokeStyle(lineWidth: 1.6 * k, lineCap: .round, lineJoin: .round))
        }
        let arrow = path(SeatModel.arrow(wind.degrees), k)
        ctx.stroke(arrow, with: .color(color), style: StrokeStyle(lineWidth: 3.2 * k, lineCap: .round, lineJoin: .round))
    }

    /// Himmelsrichtung ohne Erfolg: gute Winde auf Grün, die übrigen auf dem Grund der Seite.
    private func letter(_ ctx: GraphicsContext, _ wind: WindDir, _ k: CGFloat) {
        let isGood = good.contains(wind)
        let text = Text(wind.title).font(.system(size: 14, weight: isGood ? .bold : .semibold))
        let label = ctx.resolve(text.foregroundColor(isGood ? AppRecipe.onInk : AppRecipe.ink))
        let size = label.measure(in: CGSize(width: 200, height: 100))
        let spot = SeatModel.letter(wind)
        let middle = CGPoint(x: spot.x * k, y: spot.y * k)
        let width: CGFloat = max(size.width + 12, 22)
        let box = CGRect(x: middle.x - width / 2, y: middle.y - 11, width: width, height: 22)
        ctx.fill(Path(roundedRect: box, cornerRadius: 11), with: .color(isGood ? AppRecipe.flagGood : AppRecipe.page.opacity(0.86)))
        ctx.draw(label, at: middle)
    }

    /// „W 2 Tage“ neben dem Kranz, nie auf dem grünen Bogen. Der Rand ist grün, wenn der Wind als gut eingetragen ist.
    private func badge(_ ctx: GraphicsContext, _ win: WindWin, _ k: CGFloat) {
        var label = dayText(ctx, win, size: 15)
        // Lange Wörter („12 giorni“) werden etwas kleiner, damit neben dem Kranz Platz bleibt.
        if label.measure(in: Self.room).width + 18 > SeatModel.widest * k { label = dayText(ctx, win, size: 13) }
        let width: CGFloat = label.measure(in: Self.room).width + 18, height: CGFloat = 26
        let spot = SeatModel.badge(win.wind, size: CGSize(width: width / k, height: height / k))
        let box = CGRect(x: spot.x * k - width / 2, y: spot.y * k - height / 2, width: width, height: height)
        let shape = Path(roundedRect: box, cornerRadius: height / 2)
        ctx.fill(shape, with: .color(AppRecipe.ink))
        ctx.stroke(shape, with: .color(good.contains(win.wind) ? AppRecipe.flagGood : AppRecipe.page), lineWidth: 2)
        ctx.draw(label, at: CGPoint(x: box.midX, y: box.midY))
    }

    private static let room = CGSize(width: 300, height: 100)

    private func dayText(_ ctx: GraphicsContext, _ win: WindWin, size: CGFloat) -> GraphicsContext.ResolvedText {
        let text = Text(win.wind.title + "\u{2002}" + Self.days(win.days)).font(.system(size: size, weight: .semibold)).monospacedDigit()
        return ctx.resolve(text.foregroundColor(AppRecipe.onInk))
    }
}
