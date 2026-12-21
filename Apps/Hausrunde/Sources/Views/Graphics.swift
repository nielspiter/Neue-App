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

    private var dayLetters: [String] {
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
                        Text(dayLetters[i]).font(S.text(11, weight: i == today ? .bold : .regular))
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
            let mapped = Self.fit(points, in: size, inset: lineWidth + 3)
            var path = Path()
            path.addLines(mapped)
            ctx.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
            if showsStart, let s = mapped.first {
                let r = lineWidth * 1.8
                let dot = Path(ellipseIn: CGRect(x: s.x - r, y: s.y - r, width: 2 * r, height: 2 * r))
                ctx.fill(dot, with: .color(S.flag))
            }
        }
        .accessibilityHidden(true)
    }

    static func fit(_ pts: [GeoPoint], in size: CGSize, inset: CGFloat) -> [CGPoint] {
        guard let place = projector(pts, in: size, inset: inset) else { return [] }
        // Jeden n-ten Punkt nehmen, damit die Fläche schnell zeichnet.
        let step = max(1, pts.count / 300)
        return stride(from: 0, to: pts.count, by: step).map { place(pts[$0]) }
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
                return
            }
            // Lupe: Mitte zwischen beiden, zur Flächenmitte hin versetzt.
            let mid = CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
            Self.dot(&ctx, at: mid, radius: 6, fill: S.ink)
            let r: CGFloat = 44
            let dx = size.width / 2 - mid.x, dy = size.height / 2 - mid.y
            let len = max(hypot(dx, dy), 1)
            let center = CGPoint(x: min(size.width - r - 2, max(r + 2, mid.x + dx / len * 74)),
                                 y: min(size.height - r - 2, max(r + 2, mid.y + dy / len * 74)))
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
            let seg = pts[i - 1].distance(to: pts[i])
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

/// Abweichungsbalken je Abschnitt: links schneller (grün), rechts langsamer (rot), Mitte = Bestzeit.
struct DeviationBar: View {
    let seconds: TimeInterval
    var maxSeconds: TimeInterval = 20

    var body: some View {
        GeometryReader { geo in
            let half = geo.size.width / 2
            let f = CGFloat(max(-1, min(1, seconds / maxSeconds)))
            ZStack(alignment: .leading) {
                Rectangle().fill(S.hair).frame(width: 1.5).offset(x: half)
                Rectangle()
                    .fill(seconds > 0 ? S.warn.opacity(0.8) : S.ok.opacity(0.8))
                    .frame(width: abs(f) * half, height: 6)
                    .offset(x: f > 0 ? half : half + f * half)
            }
            .frame(maxHeight: .infinity)
        }
        .frame(height: 14)
        .accessibilityHidden(true)
    }
}
