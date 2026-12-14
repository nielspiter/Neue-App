import SwiftUI

/// Markenzeichen 2: die Woche als ein Band. Dicke je Tag = Strecke, Zielfahne (Reflexgelb) am Wochenziel.
struct WeekBandView: View {
    let band: WeekBand
    var height: CGFloat = 44
    var showsDays = true
    var today: Int? = nil

    private var dayLetters: [String] {
        var cal = Calendar(identifier: .iso8601)
        cal.locale = LanguageChoice.locale
        let symbols = cal.veryShortStandaloneWeekdaySymbols // So, Mo, …
        return (0..<7).map { symbols[($0 + 1) % 7] }
    }

    var body: some View {
        VStack(spacing: 4) {
            GeometryReader { geo in
                let w = geo.size.width, h = geo.size.height
                let cell = w / 7
                ZStack(alignment: .leading) {
                    // Grundlinie
                    Rectangle().fill(S.hair).frame(height: 2).position(x: w / 2, y: h / 2)
                    // Tagesbalken, symmetrisch um die Mitte
                    ForEach(0..<7, id: \.self) { i in
                        let t = band.thickness[i]
                        Rectangle()
                            .fill(i == today ? S.ac : S.ink)
                            .frame(width: cell - 3, height: max(t * h, t > 0 ? 6 : 0))
                            .position(x: cell * (CGFloat(i) + 0.5), y: h / 2)
                    }
                    // Zielfahne: wie weit das Wochenziel erreicht ist (Anteil der Breite)
                    let x = max(4, min(w - 4, w * band.goalShare))
                    Rectangle().fill(S.flag).frame(width: 6, height: h + 8)
                        .overlay(Rectangle().strokeBorder(S.edge, lineWidth: 1.5))
                        .position(x: x, y: h / 2)
                }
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
    var color: Color = S.ink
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
                ctx.stroke(dot, with: .color(S.edge), lineWidth: 1.2)
            }
        }
        .accessibilityHidden(true)
    }

    static func fit(_ pts: [GeoPoint], in size: CGSize, inset: CGFloat) -> [CGPoint] {
        let lat0 = pts[0].lat * .pi / 180
        let xs = pts.map { $0.lon * cos(lat0) }, ys = pts.map { $0.lat }
        guard let minX = xs.min(), let maxX = xs.max(), let minY = ys.min(), let maxY = ys.max() else { return [] }
        let w = max(maxX - minX, 1e-9), h = max(maxY - minY, 1e-9)
        let scale = min((size.width - 2 * inset) / w, (size.height - 2 * inset) / h)
        let ox = (size.width - w * scale) / 2, oy = (size.height - h * scale) / 2
        // Jeden n-ten Punkt nehmen, damit die Fläche schnell zeichnet.
        let step = max(1, pts.count / 300)
        return stride(from: 0, to: pts.count, by: step).map { i in
            CGPoint(x: ox + (xs[i] - minX) * scale, y: oy + (maxY - ys[i]) * scale)
        }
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
            ctx.stroke(line, with: .color(S.ink), lineWidth: 2)
        }
        .accessibilityHidden(true)
    }
}

/// Live-Leiste „Du“ gegen „Bestzeit-Ich“ auf der Strecke der Runde.
struct GapTrack: View {
    let progress: Double      // 0…1 eigene Position
    let bestProgress: Double  // 0…1 Position des Bestzeit-Ichs

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            ZStack(alignment: .leading) {
                Rectangle().fill(S.hair).frame(height: 6)
                Rectangle().fill(S.ink).frame(width: max(0, min(1, progress)) * w, height: 6)
                Rectangle().fill(S.flag)
                    .frame(width: 10, height: 22)
                    .overlay(Rectangle().strokeBorder(S.edge, lineWidth: 1.5))
                    .offset(x: max(0, min(1, bestProgress)) * w - 5)
                Rectangle().fill(S.ink)
                    .frame(width: 10, height: 22)
                    .offset(x: max(0, min(1, progress)) * w - 5)
            }
            .frame(height: 22)
        }
        .frame(height: 22)
        .accessibilityHidden(true)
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
                    .fill(seconds > 0 ? S.warn : S.ok)
                    .frame(width: abs(f) * half, height: 10)
                    .offset(x: f > 0 ? half : half + f * half)
            }
            .frame(maxHeight: .infinity)
        }
        .frame(height: 14)
        .accessibilityHidden(true)
    }
}
