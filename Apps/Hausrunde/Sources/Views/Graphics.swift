import SwiftUI

/// Die Woche als Säulen von einer Grundlinie: höher = mehr Strecke, heute in Reflexgelb. Das Ziel steht als Satz daneben.
struct WeekBandView: View {
    let band: WeekBand
    var height: CGFloat = 56
    var showsDays = true
    var today: Int? = nil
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
                            .fill(i == today ? S.flag : S.ac)
                            .frame(width: 12, height: t > 0 ? max(CGFloat(t) * (geo.size.height - 1), 4) : 0)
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
                        Text(Self.dayLetters[i]).font(S.text(11, weight: i == today ? .bold : .regular))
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

/// Umriss einer Strecke (Runden-Silhouette), auf die Fläche eingepasst, Nord oben.
struct RouteGlyph: View {
    let points: [GeoPoint]
    var lineWidth: CGFloat = 3
    var color: Color = S.ac
    var showsStart = true

    var body: some View {
        Canvas { ctx, size in
            guard points.count > 1 else { return }
            guard let place = Self.projector(points, in: size, inset: lineWidth + 3) else { return }
            ctx.stroke(Self.path(points, place: place), with: .color(color), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
            if showsStart, let s = points.first.map(place) {
                let r = lineWidth * 1.8
                let dot = Path(ellipseIn: CGRect(x: s.x - r, y: s.y - r, width: 2 * r, height: 2 * r))
                ctx.fill(dot, with: .color(S.flag))
            }
        }
        .accessibilityHidden(true)
    }

    /// Linie der Spur; nach einer Unterbrechung beginnt sie neu. Jeder n-te Punkt genügt, damit die Fläche schnell zeichnet.
    static func path(_ pts: [GeoPoint], place: (GeoPoint) -> CGPoint) -> Path {
        var path = Path()
        let step = max(1, pts.count / 300)
        for (i, p) in pts.enumerated() {
            if i == 0 || p.gap == true { path.move(to: place(p)) } else if i % step == 0 || i == pts.count - 1 { path.addLine(to: place(p)) }
        }
        return path
    }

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

/// Markenzeichen: das Rennen gegen dich selbst auf der Form der Runde. Schwarz = du, Reflexgelb = dein Bestzeit-Ich.
/// Liegen beide unter 50 m auseinander, zeigt eine Lupe sie getrennt.
struct RouteRace: View {
    let shape: [GeoPoint]
    /// Gelaufene Strecke und Strecke des Bestzeit-Ichs in Metern.
    let mine: Double
    let best: Double
    /// Namen direkt an den Punkten statt einer Legende darunter.
    var names: (mine: String, best: String)?
    @ScaledMetric(relativeTo: .caption) private var nameSize = 13.0

    var body: some View {
        Canvas { ctx, size in
            guard shape.count > 1, let place = RouteGlyph.projector(shape, in: size, inset: 16) else { return }
            let me = Self.point(at: mine, on: shape), other = Self.point(at: best, on: shape)
            let style = StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round)
            var all = Path()
            all.addLines(shape.map(place))
            ctx.stroke(all, with: .color(S.track), style: style)
            var done = Path()
            done.addLines(Self.prefix(of: shape, meters: mine).map(place))
            ctx.stroke(done, with: .color(S.ink), style: style)

            let a = place(me), b = place(other)
            guard abs(mine - best) < 50 else {
                Self.dot(&ctx, at: b, radius: 11, fill: S.flag)
                Self.dot(&ctx, at: a, radius: 11, fill: S.ink)
                if let names {
                    let font = Font.custom("Jost-Medium", fixedSize: min(nameSize, 17))
                    for (name, p) in [(names.best, b), (names.mine, a)] {
                        let text = ctx.resolve(Text(name).font(font).foregroundStyle(S.ink))
                        let w = text.measure(in: size).width / 2
                        // Zur Mitte der Fläche hin, damit der Name nicht auf der Linie liegt oder abgeschnitten wird.
                        ctx.draw(text, at: CGPoint(x: min(size.width - w, max(w, p.x + (p.x < size.width / 2 ? w + 18 : -w - 18))), y: p.y))
                    }
                }
                return
            }
            // Lupe: Mitte zwischen beiden, zur Flächenmitte hin versetzt.
            let mid = CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
            Self.dot(&ctx, at: mid, radius: 6, fill: S.ink)
            let r: CGFloat = names == nil ? 44 : 58
            let dx = size.width / 2 - mid.x, dy = size.height / 2 - mid.y
            let len = max(hypot(dx, dy), 1)
            let center = CGPoint(x: min(size.width - r - 2, max(r + 2, mid.x + dx / len * (r + 30))),
                                 y: min(size.height - r - 2, max(r + 2, mid.y + dy / len * (r + 30))))
            var stem = Path()
            stem.move(to: mid)
            stem.addLine(to: center)
            ctx.stroke(stem, with: .color(S.ink), lineWidth: 1.5)
            let circle = Path(ellipseIn: CGRect(x: center.x - r, y: center.y - r, width: 2 * r, height: 2 * r))
            ctx.fill(circle, with: .color(S.bg))
            var inside = ctx
            inside.clip(to: circle)
            // Richtung der Strecke bleibt, der Abstand wird auf gut sichtbare 34 pt gestreckt.
            let ahead = place(Self.point(at: max(mine, best) + 40, on: shape)), behind = place(Self.point(at: min(mine, best) - 40, on: shape))
            let vx = ahead.x - behind.x, vy = ahead.y - behind.y
            let v = max(hypot(vx, vy), 0.001)
            let ux = v > 0.01 ? vx / v : 1, uy = v > 0.01 ? vy / v : 0
            var road = Path()
            road.move(to: CGPoint(x: center.x - ux * 60, y: center.y - uy * 60))
            road.addLine(to: CGPoint(x: center.x + ux * 60, y: center.y + uy * 60))
            inside.stroke(road, with: .color(S.track), style: style)
            let side: CGFloat = mine >= best ? 17 : -17
            Self.dot(&inside, at: CGPoint(x: center.x - ux * side, y: center.y - uy * side), radius: 11, fill: S.flag)
            Self.dot(&inside, at: CGPoint(x: center.x + ux * side, y: center.y + uy * side), radius: 11, fill: S.ink)
            if let names {
                // Namen über und unter den Punkten, auf der Seite, auf der ihr Punkt liegt.
                let meUp = uy * side < 0 || (uy * side == 0 && side > 0)
                let font = Font.custom("Jost-Medium", fixedSize: min(nameSize, 17))
                ctx.draw(Text(names.mine).font(font).foregroundStyle(S.ink), at: CGPoint(x: center.x, y: center.y + (meUp ? -39 : 39)))
                ctx.draw(Text(names.best).font(font).foregroundStyle(S.ink), at: CGPoint(x: center.x, y: center.y + (meUp ? 39 : -39)))
            }
            ctx.stroke(circle, with: .color(S.ink), lineWidth: 1.5)
        }
        .accessibilityHidden(true)
    }

    private static func dot(_ ctx: inout GraphicsContext, at p: CGPoint, radius r: CGFloat, fill: Color) {
        let rim = r + 2.5
        ctx.fill(Path(ellipseIn: CGRect(x: p.x - rim, y: p.y - rim, width: 2 * rim, height: 2 * rim)), with: .color(S.bg))
        ctx.fill(Path(ellipseIn: CGRect(x: p.x - r, y: p.y - r, width: 2 * r, height: 2 * r)), with: .color(fill))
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

/// Markenzeichen „Die Runde ist die Auswertung“: je Kilometer Farbe und Strichstärke nach dem Abstand zur Bestzeit.
/// Schneller = breit in Reflexgelb, gleichauf = dünn schwarz, langsamer = rot. Die Farbe ist nie allein: Die Breite unterscheidet mit.
enum RouteVerdict: Equatable {
    case faster, even, slower

    /// Unter 2 s ist es GPS-Ungenauigkeit, kein Unterschied.
    static func of(_ gap: TimeInterval?) -> RouteVerdict {
        guard let gap, abs(gap) >= 2 else { return .even }
        return gap < 0 ? .faster : .slower
    }

    var color: Color { self == .faster ? S.flag : (self == .even ? S.ink : S.behind) }
    var width: CGFloat { self == .faster ? 10 : (self == .even ? 4 : 7) }
}

struct RouteResult: View {
    let points: [GeoPoint]
    /// Abschnitt je Punkt (`RouteBook.splitIndex`) und Abstand je Abschnitt; leer = ohne Vergleich.
    let index: [Int]
    let gaps: [TimeInterval?]
    /// Gewählter Abschnitt (Finger auf der Linie).
    var selected: Int?
    var showsNumbers = true
    var showsStart = true
    @ScaledMetric(relativeTo: .caption) private var numberSize = 13.0

    static let inset: CGFloat = 26

    var body: some View {
        Canvas { ctx, size in
            guard points.count > 1, index.count == points.count,
                  let place = RouteGlyph.projector(points, in: size, inset: Self.inset) else { return }
            let mapped = points.map(place)
            // Stück für Stück, damit Farbe und Breite am Abschnitt wechseln.
            var from = 0
            while from < points.count - 1 {
                var to = from + 1
                while to < points.count - 1, index[to] == index[from] { to += 1 }
                var path = Path()
                path.move(to: mapped[from])
                for i in (from + 1)...to {
                    if points[i].gap == true { path.move(to: mapped[i]) } else { path.addLine(to: mapped[i]) }
                }
                let verdict = RouteVerdict.of(index[from] < gaps.count ? gaps[index[from]] : nil)
                let quiet = selected != nil && selected != index[from]
                ctx.stroke(path, with: .color(verdict.color.opacity(quiet ? 0.35 : 1)),
                           style: StrokeStyle(lineWidth: verdict.width, lineCap: .round, lineJoin: .round))
                from = to
            }
            if showsNumbers { numbers(ctx, mapped: mapped, size: size) }
            if showsStart, let s = mapped.first {
                ctx.fill(Path(ellipseIn: CGRect(x: s.x - 8, y: s.y - 8, width: 16, height: 16)), with: .color(S.bg))
                ctx.fill(Path(ellipseIn: CGRect(x: s.x - 5.5, y: s.y - 5.5, width: 11, height: 11)), with: .color(S.ink))
            }
        }
    }

    /// Kilometerzahl neben der Stelle, an der der Kilometer voll ist, nach außen versetzt.
    private func numbers(_ ctx: GraphicsContext, mapped: [CGPoint], size: CGSize) {
        let full = (index.last ?? 0)
        guard full > 0 else { return }
        // Lange Einheiten: nur jede zweite, fünfte … Zahl, sonst liegen sie übereinander.
        let every = [1, 2, 5, 10, 20].first { full / $0 <= 12 } ?? 50
        for i in 1..<mapped.count where index[i] != index[i - 1] && index[i] % every == 0 {
            let p = mapped[i]
            let dx = p.x - size.width / 2, dy = p.y - size.height / 2
            let len = max(hypot(dx, dy), 1)
            ctx.draw(Text(verbatim: "\(index[i])").font(.custom("Jost-Medium", fixedSize: min(numberSize, 18))).foregroundStyle(S.sub),
                     at: CGPoint(x: p.x + dx / len * 17, y: p.y + dy / len * 17))
        }
    }

    /// Abschnitt unter dem Finger.
    static func hit(_ location: CGPoint, points: [GeoPoint], index: [Int], size: CGSize) -> Int? {
        guard points.count == index.count, let place = RouteGlyph.projector(points, in: size, inset: inset) else { return nil }
        let near = points.indices.min { a, b in
            let p = place(points[a]), q = place(points[b])
            return hypot(p.x - location.x, p.y - location.y) < hypot(q.x - location.x, q.y - location.y)
        }
        return near.map { index[$0] }
    }

    /// Der auffälligste Abschnitt: Er steht da, bevor ein Finger die Linie berührt.
    static func widest(_ gaps: [TimeInterval?]) -> Int? {
        gaps.indices.filter { gaps[$0] != nil }.max { abs(gaps[$0] ?? 0) < abs(gaps[$1] ?? 0) }
    }
}
