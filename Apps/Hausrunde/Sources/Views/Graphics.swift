import SwiftUI
import PhotoCore

/// Die Woche als Säulen von einer Grundlinie: höher = mehr Strecke.
struct WeekBandView: View {
    let band: WeekBand
    var height: CGFloat = 56
    var showsDays = true
    var today: Int? = nil
    var color: Color = S.ink
    /// Gemeinsamer Maßstab für mehrere Wochen untereinander (km des stärksten Tages); nil = stärkster Tag dieser Woche.
    var maxKm: Double? = nil

    private func share(_ i: Int) -> Double {
        guard let maxKm, maxKm > 0 else { return band.thickness[i] }
        return min(1, band.kmPerDay[i] / maxKm)
    }

    static var dayLetters: [String] {
        var cal = Calendar(identifier: .iso8601)
        cal.locale = LanguageChoice.locale
        let symbols = cal.veryShortStandaloneWeekdaySymbols // So, Mo, …
        return (0..<7).map { symbols[($0 + 1) % 7] }
    }

    var body: some View {
        VStack(spacing: 4) {
            GeometryReader { geo in
                HStack(alignment: .bottom, spacing: 0) {
                    ForEach(0..<7, id: \.self) { i in
                        let t = share(i)
                        UnevenRoundedRectangle(topLeadingRadius: 4, topTrailingRadius: 4)
                            .fill(color)
                            .frame(width: 10, height: t > 0 ? max(CGFloat(t) * (geo.size.height - 1), 4) : 0)
                            .frame(maxWidth: .infinity)
                    }
                }
                .frame(maxHeight: .infinity, alignment: .bottom)
                .overlay(alignment: .bottom) { Rectangle().fill(S.hair).frame(height: 1) }
            }
            .frame(height: height)
            if showsDays {
                HStack(spacing: 0) {
                    ForEach(0..<7, id: \.self) { i in
                        Text(Self.dayLetters[i]).font(S.text(13, weight: i == today ? .bold : .regular))
                            .foregroundStyle(i == today ? S.ink : S.sub)
                            .frame(maxWidth: .infinity)
                    }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("week.a11y", Units.distance(band.total * Units.unitMeters), Units.distanceUnit,
                              Units.distance(band.goalKm * Units.unitMeters)))
    }
}

/// Abbildung einer Strecke auf eine Fläche, Nord oben.
enum RouteGlyph {
    /// Gezeichnete Runde für Bilder ohne eigene Strecke (Begrüßung, erster Tag, Bezahlseite).
    @MainActor static let sample = DemoData.timed(DemoData.loop(center: (47.990, 7.860), meters: 7400, wobble: 0.22, seed: 1), secPerKm: 312)

    /// Abbildung von Ort auf Fläche, passend zu dieser Strecke.
    static func projector(_ pts: [GeoPoint], in size: CGSize, inset: CGFloat) -> ((GeoPoint) -> CGPoint)? {
        guard let first = pts.first else { return nil }
        let k = cos(first.lat * .pi / 180)
        let xs = pts.map { $0.lon * k }, ys = pts.map { $0.lat }
        guard let minX = xs.min(), let maxX = xs.max(), let minY = ys.min(), let maxY = ys.max() else { return nil }
        let w = max(maxX - minX, 1e-9), h = max(maxY - minY, 1e-9)
        let scale = min((size.width - 2 * inset) / w, (size.height - 2 * inset) / h)
        let ox = (size.width - w * scale) / 2, oy = (size.height - h * scale) / 2
        return { p in CGPoint(x: ox + (p.lon * k - minX) * scale, y: oy + (maxY - p.lat) * scale) }
    }
}

/// Der äußerste Ring erzählt den letzten Lauf: je Stück der Referenz, ob er dort schneller, gleich oder langsamer war als die Bestzeit.
/// Ohne vergleichbaren Lauf (Abkürzung, andersherum, andere Reihenfolge, ohne Plus, oder er ist selbst die Bestzeit) bleibt der Ring schwarz oder grün.
struct LastRing: Equatable {
    /// Ein Eintrag je Punkt der Referenz; leer = ohne Vergleich.
    var verdicts: [RouteVerdict] = []
    /// Ein Eintrag je Punkt der Referenz: Das ist der eine Kilometer, den der Satz nennt; er ist dicker als alle anderen.
    var most: [Bool] = []
    /// Ein Eintrag je Kilometer (oder Meile) des Laufs, genau wie in der Auswertung.
    var sections: [RouteVerdict] = []
    /// „zuletzt +36 s“
    var note: String?

    /// Der Lauf ging der Referenz entgegen.
    var reversed = false

    var isCompared: Bool { !verdicts.isEmpty }
    /// Ein Abschnitt hat keinen Vergleich, andere schon.
    var hasUnknown: Bool { sections.contains(.unknown) }

    @MainActor static func make(route: HomeRoute, last: Activity?, best: Activity?, compares: Bool) -> LastRing {
        guard let last, let best, last.id != best.id else { return LastRing() }
        var ring = LastRing(note: Library.lastText(last, best: best, on: route))
        let mine = last.points, other = best.points
        guard compares, Library.fit(last, on: route) == .whole, mine.count > 1, other.count > 1,
              RouteMatcher.direction(mine, other) == .same, let along = RouteMatcher.direction(mine, route.shape) else { return ring }
        // Ganz nur nach eigener Angabe: Kilometer, die woanders liegen, bekommen keine Farbe.
        let claimed = Library.measured(last, on: route) != .whole || Library.measured(best, on: route) != .whole
        var rows = RouteBook.compareSplits(today: mine, best: other, every: Units.unitMeters, total: last.moving, bestTotal: claimed ? nil : best.moving)
        if claimed {
            let shared = RouteBook.sharedSplits(today: mine, best: other, every: Units.unitMeters)
            for i in rows.indices where i >= shared { rows[i].best = nil }
        }
        let gaps = rows.map { row in row.best.map { RouteMath.shownGap(row.today, $0) } }
        guard gaps.contains(where: { $0 != nil }) else { return ring }
        ring.sections = RouteVerdict.each(gaps)
        let most = RouteResult.highlight(gaps, total: RouteMath.shownGap(last.moving, best.moving))
        let shape = route.shape
        ring.reversed = along == .reversed
        // Der Lauf kann etwas länger gemessen sein als die Referenz: Der Abschnitt gilt nach dem Anteil am Weg. Liefen Bestzeit und letzter
        // Lauf beide der Referenz entgegen, beginnt ihr Kilometer 1 am Ende der Linie, auf die gemalt wird.
        let scale = max(RouteMath.length(shape), 1) / max(RouteMath.length(mine), 1)
        ring.verdicts = RouteBook.verdicts(ring.sections, along: shape, reversed: along == .reversed, scale: scale, every: Units.unitMeters)
        ring.most = RouteBook.verdicts(gaps.indices.map { $0 == most }, along: shape, reversed: along == .reversed, scale: scale, every: Units.unitMeters)
        return ring
    }
}

/// Eine Runde, die es noch nicht gibt: offen und gestrichelt, mit dem Startpunkt der echten Runden.
struct OpenLoop: View {
    @ScaledMetric(relativeTo: .subheadline) private var wordSize = 15.0

    var body: some View {
        Canvas { ctx, size in
            let loop = RouteGlyph.sample
            guard let place = RouteGlyph.projector(loop, in: size, inset: 12) else { return }
            var path = Path()
            path.addLines(loop.prefix(loop.count * 5 / 6).map(place))
            ctx.stroke(path, with: .color(S.dash), style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round, dash: [9, 9]))
            // Der Startpunkt liegt am rechten Rand: Sein Name steht innen daneben, wo die Runde leer ist.
            let start = place(loop[0])
            ctx.dot(start, radius: 6, color: S.ink)
            ctx.draw(Text(T("today.first.start")).font(.custom("Jost-Medium", fixedSize: min(wordSize, 20))).foregroundStyle(S.ink),
                     at: CGPoint(x: start.x - 14, y: start.y), anchor: .trailing)
        }
        .accessibilityHidden(true)
    }
}

/// Höhenprofil als gefüllte Fläche mit Tuschekante.
struct ElevationView: View {
    let profile: [(meters: Double, altitude: Double)]

    var body: some View {
        Canvas { ctx, size in
            guard profile.count > 1, let maxM = profile.last?.meters, maxM > 0 else { return }
            let alts = profile.map(\.altitude)
            let lo = (alts.min() ?? 0) - 5, hi = (alts.max() ?? 1) + 5
            func pt(_ p: (meters: Double, altitude: Double)) -> CGPoint {
                CGPoint(x: p.meters / maxM * size.width, y: size.height - (p.altitude - lo) / (hi - lo) * size.height)
            }
            var line = Path()
            line.addLines(profile.map(pt))
            var area = line
            area.addLine(to: CGPoint(x: size.width, y: size.height))
            area.addLine(to: CGPoint(x: 0, y: size.height))
            area.closeSubpath()
            ctx.fill(area, with: .color(S.tint))
            ctx.stroke(line, with: .color(S.ac), lineWidth: 1.5)
        }
        .accessibilityHidden(true)
    }
}

/// Markenzeichen: das Rennen gegen dich selbst auf der Form der Runde. Schwarz = du, Reflexgrün = deine Bestzeit.
/// Liegen beide unter 50 m auseinander, zeigt eine Lupe sie getrennt.
struct RouteRace: View {
    let shape: [GeoPoint]
    /// Gelaufene Strecke und Strecke der Bestzeit in Metern.
    let mine: Double
    /// nil: ohne Vergleich (gratis), dann sind nur die Strecke und der eigene Punkt zu sehen.
    let best: Double?
    /// Namen direkt an den Punkten statt einer Legende darunter.
    var names: (mine: String, best: String)?
    var lens: CGFloat = 64
    var nameSize: CGFloat = 15
    /// Bei sehr großer Schrift stehen die Namen unter der Runde statt in der Lupe, sonst verdeckte sie die halbe Strecke.
    var namesInLens = true
    /// Feste Lupe in der Mitte der Runde (Bezahlseite): in jeder Sprache an derselben Stelle.
    var isFixed = false

    static let inset: CGFloat = 16

    /// So weit (m) dürfen beide höchstens auseinander sein, damit die Lupe sie zeigt.
    static let lensReach = 50.0

    /// Höhe, in der die Runde die Breite füllt, höchstens `most`: Flache Runden lassen sonst oben und unten eine Lücke.
    static func height(_ shape: [GeoPoint], width: CGFloat, most: CGFloat) -> CGFloat {
        guard let place = RouteGlyph.projector(shape, in: CGSize(width: width, height: 10_000), inset: inset) else { return most }
        let ys = shape.map { place($0).y }
        return min(most, max(min(170, most), ((ys.max() ?? 0) - (ys.min() ?? 0) + 2 * inset).rounded(.up)))
    }

    /// Name in der Lupe, so groß, dass er zwischen ihre Ränder passt.
    private func label(_ name: String, in ctx: GraphicsContext, width: CGFloat) -> GraphicsContext.ResolvedText {
        let full = TextWidth.of(name, "Jost-Medium", nameSize)
        let size = full <= width ? nameSize : nameSize * width / full
        return ctx.resolve(Text(verbatim: name).font(.custom("Jost-Medium", fixedSize: size)).foregroundStyle(S.ink))
    }

    var body: some View {
        Canvas { ctx, size in
            guard shape.count > 1, let place = RouteGlyph.projector(shape, in: size, inset: isFixed ? 7 : Self.inset) else { return }
            let me = Self.point(at: mine, on: shape)
            let style = StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round)
            let line = shape.map(place)
            var all = Path()
            all.addLines(line)
            ctx.stroke(all, with: .color(S.track), style: style)
            var done = Path()
            done.addLines(Self.prefix(of: shape, meters: mine).map(place))
            ctx.stroke(done, with: .color(S.ink), style: style)

            let a = place(me)
            guard let best else {
                ctx.dot(a, radius: 11, color: S.ink)
                guard let names else { return }
                let text = label(names.mine, in: ctx, width: size.width / 3), box = Self.nameBox(text.measure(in: size), at: a, line: line, size: size, avoiding: [])
                ctx.draw(text, at: CGPoint(x: box.midX, y: box.midY))
                return
            }
            let b = place(Self.point(at: best, on: shape))
            guard abs(mine - best) < Self.lensReach else {
                ctx.dot(b, radius: 11, color: S.flag)
                ctx.dot(a, radius: 11, color: S.ink)
                if let names { apart(ctx, names, mine: a, best: b, line: line, size: size) }
                return
            }
            drawLens(ctx, a, b, best: best, place: place, size: size, style: style)
        }
        .accessibilityHidden(true)
    }

    /// Mehr als 50 m auseinander: Jeder Name steht neben seinem Punkt, frei von der Strecke und vom anderen Punkt.
    private func apart(_ ctx: GraphicsContext, _ names: (mine: String, best: String), mine a: CGPoint, best b: CGPoint, line: [CGPoint], size: CGSize) {
        let first = label(names.mine, in: ctx, width: size.width / 3), second = label(names.best, in: ctx, width: size.width / 3)
        let one = Self.nameBox(first.measure(in: size), at: a, line: line, size: size, avoiding: [Self.dotBox(b)])
        let two = Self.nameBox(second.measure(in: size), at: b, line: line, size: size, avoiding: [Self.dotBox(a), one])
        ctx.draw(first, at: CGPoint(x: one.midX, y: one.midY))
        ctx.draw(second, at: CGPoint(x: two.midX, y: two.midY))
    }

    static func dotBox(_ p: CGPoint) -> CGRect { CGRect(x: p.x - 14, y: p.y - 14, width: 28, height: 28) }

    /// Mindestabstand eines Namens zu jeder Linie, gemessen ab ihrem Rand.
    static let clearance: CGFloat = 6

    /// Platz für einen Namen neben dem Punkt `p`: zuerst waagrecht zur Mitte des Bilds hin, sonst rundherum, erst nah, dann weiter weg. Die
    /// erste Stelle, die ganz im Bild liegt und 6 pt Abstand zu jeder Linie hält; gibt es keine, die mit dem größten Abstand.
    static func nameBox(_ text: CGSize, at p: CGPoint, line: [CGPoint], size: CGSize, avoiding others: [CGRect]) -> CGRect {
        let frame = CGRect(origin: .zero, size: size), toMiddle = p.x < size.width / 2 ? 0 : 180.0
        var best = CGRect(x: p.x, y: p.y, width: text.width, height: text.height), bestScore = -CGFloat.infinity
        for reach in [20, 26, 34, 44] as [CGFloat] {
            for step in 0..<16 {
                let turn = Double((step + 1) / 2) * 22.5 * (step % 2 == 0 ? 1 : -1)
                let angle = (toMiddle + turn) * .pi / 180
                let dx = CGFloat(cos(angle)), dy = CGFloat(sin(angle))
                let middle = CGPoint(x: p.x + dx * (reach + text.width / 2), y: p.y + dy * (reach + text.height / 2))
                let box = CGRect(x: middle.x - text.width / 2, y: middle.y - text.height / 2, width: text.width, height: text.height)
                guard frame.contains(box), !others.contains(where: { $0.insetBy(dx: -4, dy: -4).intersects(box) }) else { continue }
                let free = gap(box, line) - 2.5
                if free >= clearance { return box }
                if free > bestScore { bestScore = free; best = box }
            }
        }
        return best
    }

    /// Abstand eines Rechtecks zur Mitte der Linie.
    nonisolated static func gap(_ box: CGRect, _ line: [CGPoint]) -> CGFloat {
        var least = CGFloat.infinity
        for i in 1..<max(line.count, 1) {
            let a = line[i - 1], b = line[i]
            let steps = max(1, Int(hypot(b.x - a.x, b.y - a.y) / 2))
            for k in 0...steps {
                let f = CGFloat(k) / CGFloat(steps), x = a.x + (b.x - a.x) * f, y = a.y + (b.y - a.y) * f
                least = min(least, hypot(max(box.minX - x, 0, x - box.maxX), max(box.minY - y, 0, y - box.maxY)))
            }
        }
        return least
    }

    private func drawLens(_ ctx: GraphicsContext, _ a: CGPoint, _ b: CGPoint, best: Double, place: (GeoPoint) -> CGPoint, size: CGSize, style: StrokeStyle) {
        // Mitte zwischen beiden, zur Flächenmitte hin versetzt.
        let mid = CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
        ctx.dot(mid, radius: 6, color: S.ink)
        let r = lens, zoom = min(1, r / 44)
        let dx = size.width / 2 - mid.x, dy = size.height / 2 - mid.y
        let long = max(hypot(dx, dy), 1)
        var center = CGPoint(x: size.width / 2, y: size.height / 2)
        if !isFixed {
            center.x = min(size.width - r - 2, max(r + 2, mid.x + dx / long * (r + 30)))
            center.y = min(size.height - r - 2, max(r + 2, mid.y + dy / long * (r + 30)))
        }
        var stem = Path()
        stem.move(to: mid)
        stem.addLine(to: center)
        ctx.stroke(stem, with: .color(S.ink), lineWidth: 1.5)
        let circle = Path(ellipseIn: CGRect(x: center.x - r, y: center.y - r, width: 2 * r, height: 2 * r))
        ctx.fill(circle, with: .color(S.bg))
        // Richtung der Strecke bleibt, der Abstand wird auf gut sichtbare 34 pt gestreckt.
        let ahead = place(Self.point(at: max(mine, best) + 40, on: shape)), behind = place(Self.point(at: min(mine, best) - 40, on: shape))
        let vx = ahead.x - behind.x, vy = ahead.y - behind.y
        let v = max(hypot(vx, vy), 0.001)
        let ux = v > 0.01 ? vx / v : 1, uy = v > 0.01 ? vy / v : 0
        let reach = r - 6
        var road = Path()
        road.move(to: CGPoint(x: center.x - ux * reach, y: center.y - uy * reach))
        road.addLine(to: CGPoint(x: center.x + ux * reach, y: center.y + uy * reach))
        ctx.stroke(road, with: .color(S.track), style: style)
        let side: CGFloat = (mine >= best ? 17 : -17) * zoom
        ctx.dot(CGPoint(x: center.x - ux * side, y: center.y - uy * side), radius: 11 * zoom, color: S.flag)
        ctx.dot(CGPoint(x: center.x + ux * side, y: center.y + uy * side), radius: 11 * zoom, color: S.ink)
        if let names, namesInLens {
            // Namen über und unter den Punkten, auf der Seite, auf der ihr Punkt liegt.
            let meUp = uy * side < 0 || (uy * side == 0 && side > 0)
            let off = 0.56 * r, edge = off + nameSize * 0.4
            let width = 2 * max(0, r * r - edge * edge).squareRoot() - 14
            ctx.draw(label(names.mine, in: ctx, width: width), at: CGPoint(x: center.x, y: center.y + (meUp ? -off : off)))
            ctx.draw(label(names.best, in: ctx, width: width), at: CGPoint(x: center.x, y: center.y + (meUp ? off : -off)))
        }
        ctx.stroke(circle, with: .color(S.ink), lineWidth: 1.5)
    }

    /// Ort nach `meters` Metern auf der Strecke (vor dem Start = Start, nach dem Ziel = Ziel).
    static func point(at meters: Double, on pts: [GeoPoint]) -> GeoPoint { prefix(of: pts, meters: meters).last ?? pts[0] }

    /// Anfang der Strecke bis `meters`, der letzte Punkt liegt genau dort.
    static func prefix(of pts: [GeoPoint], meters: Double) -> [GeoPoint] {
        guard let first = pts.first else { return [] }
        var out = [first]
        var dist = 0.0
        guard meters > 0 else { return out }
        for i in 1..<pts.count {
            let seg = pts[i - 1].step(to: pts[i])
            if seg > 0, dist + seg >= meters {
                let f = (meters - dist) / seg
                out.append(GeoPoint(lat: pts[i - 1].lat + (pts[i].lat - pts[i - 1].lat) * f,
                                    lon: pts[i - 1].lon + (pts[i].lon - pts[i - 1].lon) * f))
                return out
            }
            dist += seg
            out.append(pts[i])
        }
        return out
    }
}

/// Markenzeichen „Die Runde ist die Auswertung“: je Kilometer Farbe und Form nach dem Abstand zur Bestzeit.
/// Bis 3 s Abstand gleich (dünn und grau, Schwarz bleibt der Strecke), langsamer rot, schneller grün mit einem hohlen Punkt wie in der Tafel: Das geht auch ohne Farbe.
/// Was die Linien heißen, steht darunter (`RouteLegend`), die Lupe nennt den Abstand als Zahl.
enum RouteVerdict: Equatable, Hashable, Sendable {
    case faster, even, slower
    /// Nicht verglichen, obwohl andere Abschnitte es sind: grau gepunktet, nicht durchgezogen wie „gleich“.
    case unknown

    /// Die Wertung jedes Abschnitts. Gibt es gar keinen Vergleich, ist auch nichts zu unterscheiden, und die Linie bleibt schwarz.
    static func each(_ gaps: [TimeInterval?]) -> [RouteVerdict] {
        let compares = gaps.contains { $0 != nil }
        return gaps.map { $0 == nil && compares ? .unknown : of($0) }
    }

    /// Bis 3 s ist es GPS-Ungenauigkeit, kein Unterschied.
    static func of(_ gap: TimeInterval?) -> RouteVerdict {
        guard let gap, abs(gap.rounded()) > 3 else { return .even }
        return gap < 0 ? .faster : .slower
    }

    /// Nur der eine Abschnitt, den der Satz nennt (`isMost`), ist dick.
    func width(isMost: Bool) -> CGFloat {
        switch self {
        case .even: return 3
        case .unknown: return 2.4
        case .faster, .slower: return isMost ? 8 : 4
        }
    }

    /// Farbe der Linie: „gleich“ tritt zurück.
    var line: Color { self == .even ? S.ring : color }

    /// Reflexgrün gehört allein der Bestzeit; „schneller“ ist das dunkle Grün der Schrift.
    var color: Color {
        switch self {
        case .faster: return S.ahead
        case .even: return S.ink
        case .slower: return S.behind
        case .unknown: return S.unknown
        }
    }
}

/// Erklärt die Linien: Strich und Wort. In einer Zeile; passt das nicht, erst enger, dann in zwei gleichmäßigen Zeilen, nie ein Wort allein.
struct RouteLegend: View {
    /// Nur im Bild zum Teilen, wenn dort ein Abschnitt ohne Vergleich ist; in der App sagt es ein Satz.
    var showsUnknown = false
    @Environment(\.dynamicTypeSize) private var size

    private enum Entry: Hashable { case faster, slower, unknown }

    private var entries: [Entry] { showsUnknown ? [.faster, .slower, .unknown] : [.faster, .slower] }

    var body: some View {
        Group {
            if size.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 4) { ForEach(entries, id: \.self) { item($0, 22) } }
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 16) { ForEach(entries, id: \.self) { item($0, 22) } }
                    HStack(spacing: 10) { ForEach(entries, id: \.self) { item($0, 14) } }
                    rows
                }
            }
        }
        .font(S.text(13)).foregroundStyle(S.sub)
        .accessibilityElement(children: .combine)
    }

    private var rows: some View {
        let all = entries, first = (all.count + 1) / 2
        return Grid(alignment: .leading, horizontalSpacing: all.count > 4 ? 14 : 24, verticalSpacing: 4) {
            GridRow { ForEach(all.prefix(first), id: \.self) { item($0, 14) } }
            GridRow { ForEach(all.suffix(from: first), id: \.self) { item($0, 14) } }
        }
        .minimumScaleFactor(0.8)
    }

    private func item(_ entry: Entry, _ width: CGFloat) -> some View {
        HStack(spacing: 5) {
            line(entry).frame(width: width)
            Text(word(entry)).lineLimit(1)
        }
    }

    private func word(_ entry: Entry) -> String {
        switch entry {
        case .faster: return T("sum.faster")
        case .slower: return T("sum.slower")
        case .unknown: return T("sum.none")
        }
    }

    @ViewBuilder private func line(_ entry: Entry) -> some View {
        switch entry {
        case .faster:
            Rectangle().fill(S.ahead).frame(height: 4)
                .overlay { Circle().fill(S.bg).frame(width: 9, height: 9).overlay { Circle().strokeBorder(S.ahead, lineWidth: 2.2) } }
        case .slower: Rectangle().fill(S.behind).frame(height: 4)
        case .unknown: HStack(spacing: 2.8) { ForEach(0..<(size.isAccessibilitySize ? 4 : 3), id: \.self) { _ in Circle().fill(S.unknown).frame(width: 2.8, height: 2.8) } }
        }
    }
}

/// Inhalt der Lupe an einem Abschnitt: „km 6“ und der Abstand (ohne Vergleich die Zeit).
struct RouteLens: Equatable {
    let split: Int
    let title: String
    let value: String
    let verdict: RouteVerdict

    var color: Color { verdict == .even ? S.ink : (verdict == .slower ? S.behind : S.ahead) }

    /// Mitte der Lupe: so nah am Abschnitt wie möglich, aber dort, wo sie am wenigsten von der Runde verdeckt.
    static func center(at a: CGPoint, line: [CGPoint], size: CGSize, radius r: CGFloat) -> CGPoint {
        let middle = CGPoint(x: size.width / 2, y: size.height / 2)
        var best = middle, bestScore = CGFloat.infinity
        for k in 0..<24 {
            let angle = CGFloat(k) / 24 * 2 * .pi, reach = r + 28
            let c = CGPoint(x: min(size.width - r - 2, max(r + 2, a.x + cos(angle) * reach)),
                            y: min(size.height - r - 2, max(r + 2, a.y + sin(angle) * reach)))
            guard hypot(c.x - a.x, c.y - a.y) >= r + 8 else { continue }
            let covered = line.filter { hypot($0.x - c.x, $0.y - c.y) < r + 6 }.count
            let score = CGFloat(covered) / CGFloat(max(line.count, 1)) * 100 + hypot(c.x - middle.x, c.y - middle.y) / 1000
            if score < bestScore { best = c; bestScore = score }
        }
        return best
    }
}

/// Die Runde in den Farben der Kilometer. `whole`: Der Lauf war nicht die ganze Runde. Dann liegt sie gepunktet darunter, und der Lauf bleibt schwarz, bis ein Finger
/// die Linie berührt.
struct RouteResult: View {
    let points: [GeoPoint]
    /// Abschnitt je Punkt (`RouteBook.splitIndex`) und Abstand je Abschnitt; leer = ohne Vergleich.
    let index: [Int]
    let gaps: [TimeInterval?]
    var whole: [GeoPoint] = []
    /// Gewählter Abschnitt (Finger auf der Linie).
    var selected: Int?
    /// Der Abschnitt, den der Satz nennt: als einziger dick, seine Zahl farbig.
    var most: Int?
    /// Lupe am gewählten oder schwächsten Abschnitt.
    var lens: RouteLens?
    var showsNumbers = true
    var showsStart = true
    @ScaledMetric(relativeTo: .caption) private var numberSize = 15.0

    /// Rand der Zeichnung: So bleiben auch die Kilometerzahlen 16 pt vom Bildschirmrand.
    static let inset: CGFloat = 40
    static func lensRadius(_ height: CGFloat) -> CGFloat { height <= 250 ? 46 : 56 }

    /// Bleibt für die Zeichnung sehr wenig Platz (Fehlerhinweis auf dem kleinen iPhone), verdeckte die Lupe die Runde: Dann kommt sie erst beim Berühren.
    static func hasRoomForLens(_ height: CGFloat) -> Bool { height >= 190 }

    /// Lauf und ganze Runde liegen in derselben Einpassung.
    static func place(_ points: [GeoPoint], whole: [GeoPoint], in size: CGSize) -> ((GeoPoint) -> CGPoint)? {
        // In der niedrigen Zeichnung (Fehlerhinweis auf dem kleinen iPhone) reicht ein Rand, in den die Zahlen gerade passen: Sonst bliebe von der Runde kaum etwas.
        RouteGlyph.projector(whole + points, in: size, inset: whole.isEmpty ? (hasRoomForLens(size.height) ? inset : 30) : 14)
    }

    /// Ein Stück der Linie in einer Farbe und Stärke.
    private struct Piece {
        var path: Path
        var verdict: RouteVerdict
        var width: CGFloat
        var isQuiet: Bool
        /// Mitte des ersten Kilometers darin: Dort sitzt bei „schneller“ der hohle Punkt.
        var middle: CGPoint?
    }

    var body: some View {
        Canvas { ctx, size in
            guard points.count > 1, index.count == points.count, let place = Self.place(points, whole: whole, in: size) else { return }
            let mapped = points.map(place)
            if !whole.isEmpty {
                var under = Path()
                under.addLines(whole.map(place))
                ctx.stroke(under, with: .color(S.dash), style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round, dash: [0.01, 8]))
            }
            if !whole.isEmpty, selected == nil {
                var run = Path()
                for (i, p) in mapped.enumerated() { if i == 0 || points[i].gap == true { run.move(to: p) } else { run.addLine(to: p) } }
                ctx.stroke(run, with: .color(S.ink), style: RingDrawing.round(4))
            } else {
                let all = pieces(mapped)
                // Gleich zuerst: Die dicken Stücke liegen darüber.
                for piece in all where piece.verdict == .even { draw(piece, ctx) }
                for piece in all where piece.verdict != .even { draw(piece, ctx) }
            }
            if showsNumbers, whole.isEmpty {
                ticks(ctx, mapped)
                numbers(ctx, mapped: mapped, size: size)
            }
            if showsStart, let start = mapped.first { ctx.dot(start, radius: 5.5, color: S.ink) }
            if let lens { draw(lens, ctx, mapped: mapped, size: size) }
        }
    }

    private func draw(_ piece: Piece, _ ctx: GraphicsContext) {
        // Ohne Vergleich gibt es nichts zu unterscheiden, und was der Finger wählt, tritt nicht zurück: Beides ist schwarz.
        let isInk = piece.verdict == .even && (!gaps.contains { $0 != nil } || (selected != nil && !piece.isQuiet))
        ctx.stroke(piece.path, verdict: piece.verdict, width: piece.width, opacity: piece.isQuiet ? 0.35 : 1, color: isInk ? S.ink : nil)
        if piece.verdict == .faster, !piece.isQuiet, let middle = piece.middle { ctx.ring(middle) }
    }

    /// Gleiche Nachbarn werden ein Strich, sonst stünde zwischen zwei schnellen Kilometern eine Naht; ein gewählter Kilometer bleibt für sich.
    private func pieces(_ mapped: [CGPoint]) -> [Piece] {
        let each = RouteVerdict.each(gaps), verdicts = index.map { $0 < each.count ? each[$0] : .even }
        let widths = index.indices.map { verdicts[$0].width(isMost: index[$0] == most) }
        func joins(_ a: Int, _ b: Int) -> Bool {
            if index[a] == index[b] { return true }
            return verdicts[a] == verdicts[b] && widths[a] == widths[b] && index[a] != selected && index[b] != selected
        }
        var out: [Piece] = [], from = 0
        while from < points.count - 1 {
            var to = from + 1
            while to < points.count - 1, joins(to, from) { to += 1 }
            var path = Path()
            path.move(to: mapped[from])
            for i in (from + 1)...to {
                if points[i].gap == true { path.move(to: mapped[i]) } else { path.addLine(to: mapped[i]) }
            }
            out.append(Piece(path: path, verdict: verdicts[from], width: widths[from], isQuiet: selected != nil && selected != index[from],
                             middle: Self.middle(of: index[from], index: index, line: mapped).map { mapped[$0] }))
            from = to
        }
        return out
    }

    private func draw(_ lens: RouteLens, _ ctx: GraphicsContext, mapped: [CGPoint], size: CGSize) {
        guard let middle = Self.middle(of: lens.split, index: index, line: mapped) else { return }
        let anchor = mapped[middle], r = Self.lensRadius(size.height) * grow, center = lensCenter(anchor, mapped, size)
        var stem = Path()
        stem.move(to: anchor)
        stem.addLine(to: center)
        ctx.stroke(stem, with: .color(S.ink), lineWidth: 1.5)
        ctx.dot(anchor, radius: 6, color: S.ink)
        let circle = Path(ellipseIn: CGRect(x: center.x - r, y: center.y - r, width: 2 * r, height: 2 * r))
        ctx.fill(circle, with: .color(S.bg))
        ctx.stroke(circle, with: .color(S.ink), lineWidth: 1.5)
        ctx.draw(Text(verbatim: lens.title).font(.custom("Jost-Medium", fixedSize: 14 * grow)).foregroundStyle(S.sub),
                 at: CGPoint(x: center.x, y: center.y - 13 * grow))
        ctx.draw(Text(verbatim: lens.value).font(.custom("Jost-Medium", fixedSize: 22 * grow)).foregroundStyle(lens.color),
                 at: CGPoint(x: center.x, y: center.y + 9 * grow))
    }

    /// 112 pt breit, in der niedrigen Zeichnung des kleinen iPhones 92 pt, bei großer Schrift bis ein Drittel mehr.
    private var grow: CGFloat { min(max(CGFloat(numberSize) / 15, 1), 1.35) }

    private func lensCenter(_ anchor: CGPoint, _ line: [CGPoint], _ size: CGSize) -> CGPoint {
        RouteLens.center(at: anchor, line: line, size: size, radius: Self.lensRadius(size.height) * grow)
    }

    /// Lange Einheiten: nur jede zweite, fünfte … Zahl, sonst liegen sie übereinander.
    private var every: Int { [1, 2, 5, 10, 20].first { (index.last ?? 0) / $0 <= 12 } ?? 50 }

    /// Querstrich, wo ein Kilometer endet und der nächste beginnt.
    private func ticks(_ ctx: GraphicsContext, _ mapped: [CGPoint]) {
        for i in 1..<mapped.count where index[i] != index[i - 1] && index[i] % every == 0 {
            // Der letzte volle Kilometer endet bei einer geschlossenen Runde am Start: Dort steht der Punkt.
            if showsStart, let s = mapped.first, hypot(mapped[i].x - s.x, mapped[i].y - s.y) < 14 { continue }
            let p = mapped[i], n = Self.across(mapped, at: i)
            var tick = Path()
            tick.move(to: CGPoint(x: p.x - n.x * 7, y: p.y - n.y * 7))
            tick.addLine(to: CGPoint(x: p.x + n.x * 7, y: p.y + n.y * 7))
            ctx.stroke(tick, with: .color(S.ink), lineWidth: 1.5)
        }
    }

    /// Die Zahl jedes vollen Kilometers in der Mitte seines Stücks, außen daneben; die des genannten zuerst, größer und in seiner Farbe.
    private func numbers(_ ctx: GraphicsContext, mapped: [CGPoint], size: CGSize) {
        let full = index.last ?? 0, strong = selected ?? most, small = min(numberSize, 20)
        var taken: [CGPoint] = []
        for split in Self.order(full, first: strong) where split == strong || (split + 1) % every == 0 {
            guard let i = Self.middle(of: split, index: index, line: mapped) else { continue }
            let p = mapped[i], n = Self.across(mapped, at: i), isStrong = split == strong, reach: CGFloat = isStrong ? 21 : 18
            let dx = n.x * reach, dy = n.y * reach
            let sides = [CGPoint(x: p.x + dx, y: p.y + dy), CGPoint(x: p.x - dx, y: p.y - dy)]
            // Weg von der Lupe, sonst nach außen. Liegt dort schon eine Zahl (hin und zurück auf demselben Weg), auf die andere Seite.
            let from = lens?.split == split ? lensCenter(p, mapped, size) : CGPoint(x: size.width / 2, y: size.height / 2)
            func away(_ at: CGPoint) -> CGFloat { hypot(at.x - from.x, at.y - from.y) }
            let wanted = away(sides[0]) >= away(sides[1]) ? sides : [sides[1], sides[0]]
            guard let at = wanted.first(where: { side in taken.allSatisfy { hypot($0.x - side.x, $0.y - side.y) > small + 4 } }) else { continue }
            taken.append(at)
            // Ein gewählter Abschnitt ohne Vergleich steht in Schwarz: Die Zahl muss zu lesen sein.
            let color = isStrong ? RouteVerdict.of(split < gaps.count ? gaps[split] : nil).color : S.sub
            ctx.draw(Text(verbatim: "\(split + 1)").font(.custom(isStrong ? "Jost-SemiBold" : "Jost-Medium", fixedSize: isStrong ? small + 4 : small)).foregroundStyle(color), at: at)
        }
    }

    private static func order(_ full: Int, first: Int?) -> [Int] {
        guard let first, first < full else { return Array(0..<full) }
        return [first] + (0..<full).filter { $0 != first }
    }

    /// Der Punkt in der Mitte eines Abschnitts, nach gezeichnetem Weg: Dort sitzen Zahl und Lupe.
    static func middle(of split: Int, index: [Int], line: [CGPoint]) -> Int? {
        guard let from = index.firstIndex(of: split), let last = index.lastIndex(of: split) else { return nil }
        let to = min(last + 1, line.count - 1)
        guard to > from else { return from }
        let steps = ((from + 1)...to).map { hypot(line[$0].x - line[$0 - 1].x, line[$0].y - line[$0 - 1].y) }
        let half = steps.reduce(0, +) / 2
        var passed: CGFloat = 0
        for (k, step) in steps.enumerated() {
            passed += step
            if passed >= half { return from + k + 1 }
        }
        return to
    }

    /// Richtung quer zur Linie (Länge 1).
    private static func across(_ line: [CGPoint], at i: Int) -> CGPoint {
        let near = max(1, line.count / 60), a = line[max(0, i - near)], b = line[min(line.count - 1, i + near)]
        let long = max(hypot(b.x - a.x, b.y - a.y), 0.001)
        return CGPoint(x: (b.y - a.y) / long, y: -(b.x - a.x) / long)
    }

    /// Abschnitt unter dem Finger.
    static func hit(_ location: CGPoint, points: [GeoPoint], whole: [GeoPoint] = [], index: [Int], size: CGSize) -> Int? {
        guard points.count == index.count, let place = Self.place(points, whole: whole, in: size) else { return nil }
        let near = points.indices.min { a, b in
            let p = place(points[a]), q = place(points[b])
            return hypot(p.x - location.x, p.y - location.y) < hypot(q.x - location.x, q.y - location.y)
        }
        return near.map { index[$0] }
    }

    /// Der schwächste Abschnitt: Dort sitzt die Lupe, bevor ein Finger die Linie berührt. War keiner langsamer, der schnellste.
    static func weakest(_ gaps: [TimeInterval?]) -> Int? {
        let known = gaps.indices.filter { gaps[$0] != nil }
        guard let slow = known.max(by: { (gaps[$0] ?? 0) < (gaps[$1] ?? 0) }) else { return nil }
        return RouteVerdict.of(gaps[slow]) == .slower ? slow : strongest(gaps)
    }

    /// Der Abschnitt mit dem größten Gewinn.
    static func strongest(_ gaps: [TimeInterval?]) -> Int? {
        gaps.indices.filter { gaps[$0] != nil }.min { (gaps[$0] ?? 0) < (gaps[$1] ?? 0) }
    }

    /// Wo die Lupe sitzt, bevor jemand die Linie berührt: bei neuer Bestzeit der größte Gewinn, sonst die schwächste Stelle.
    static func highlight(_ gaps: [TimeInterval?], total: TimeInterval?) -> Int? {
        (total ?? 0) < 0 ? strongest(gaps) : weakest(gaps)
    }
}
