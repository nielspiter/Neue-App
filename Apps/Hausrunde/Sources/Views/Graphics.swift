import SwiftUI
import PhotoCore

/// Die Woche als Säulen von einer Grundlinie: höher = mehr Strecke, heute in Reflexgelb. Das Ziel steht als Satz daneben.
struct WeekBandView: View {
    let band: WeekBand
    var height: CGFloat = 56
    var showsDays = true
    var today: Int? = nil
    /// Farbe der Säulen; nil: Schwarz, heute in Reflexgelb.
    var color: Color? = nil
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
                            .fill(color ?? (i == today ? S.flag : S.ac))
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

/// Umriss einer Strecke (Runden-Silhouette), auf die Fläche eingepasst, Nord oben.
struct RouteGlyph: View {
    let points: [GeoPoint]
    var lineWidth: CGFloat = 3
    var color: Color = S.ac
    var showsStart = true

    /// Gezeichnete Runde für Bilder ohne eigene Strecke (Begrüßung, erster Tag, Bezahlseite).
    static let sample = DemoData.timed(DemoData.loop(center: (47.990, 7.860), meters: 7400, wobble: 0.22, seed: 1), secPerKm: 312)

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

/// Der äußerste Ring erzählt den letzten Lauf: je Stück der Referenz, ob er dort schneller, gleich oder langsamer war als die Bestzeit.
/// Ohne vergleichbaren Lauf (Abkürzung, andersherum, andere Reihenfolge, ohne Plus, oder er ist selbst die Bestzeit) bleibt der Ring schwarz oder grün.
struct LastRing: Equatable {
    /// Ein Eintrag je Punkt der Referenz; leer = ohne Vergleich.
    var verdicts: [RouteVerdict] = []
    /// Ein Eintrag je Kilometer (oder Meile) des Laufs, genau wie in der Auswertung.
    var sections: [RouteVerdict] = []
    /// „zuletzt +36 s“
    var note: String?

    var isCompared: Bool { !verdicts.isEmpty }

    @MainActor static func make(route: HomeRoute, last: Activity?, best: Activity?, compares: Bool) -> LastRing {
        guard let last, let best, last.id != best.id else { return LastRing() }
        var ring = LastRing(note: Library.lastText(last, best: best, on: route))
        let mine = last.points, other = best.points
        guard compares, Library.fit(last, on: route) == .whole, mine.count > 1, other.count > 1,
              RouteMatcher.direction(mine, other) == .same, let along = RouteMatcher.direction(mine, route.shape) else { return ring }
        var rows = RouteBook.compareSplits(today: mine, best: other, every: Units.unitMeters)
        // Ganz nur nach eigener Angabe: Kilometer, die woanders liegen, bekommen keine Farbe.
        if Library.measured(last, on: route) != .whole || Library.measured(best, on: route) != .whole {
            let shared = RouteBook.sharedSplits(today: mine, best: other, every: Units.unitMeters)
            for i in rows.indices where i >= shared { rows[i].best = nil }
        }
        ring.sections = rows.map { row in RouteVerdict.of(row.best.map { RouteMath.shownGap(row.today, $0) }) }
        let shape = route.shape
        // Der Lauf kann etwas länger gemessen sein als die Referenz: Der Abschnitt gilt nach dem Anteil am Weg. Liefen Bestzeit und letzter
        // Lauf beide der Referenz entgegen, beginnt ihr Kilometer 1 am Ende der Linie, auf die gemalt wird.
        let scale = max(RouteMath.length(shape), 1) / max(RouteMath.length(mine), 1)
        ring.verdicts = RouteBook.verdicts(ring.sections, along: shape, reversed: along == .reversed, scale: scale, every: Units.unitMeters)
        return ring
    }
}

/// Markenzeichen „Jahresringe“: Jeder Lauf legt einen feinen Ring um die Runde, der Lauf mit der Bestzeit ist grün und trägt seine Zeit.
/// Der äußerste ist der letzte Lauf (`LastRing`).
/// Die Ringe liegen außen, weil sie dort bei jeder Streckenform sauber bleiben (eingeschnürt, Acht, hin und zurück, gerader Weg);
/// innen liefen sie an engen Stellen zusammen. Gezeichnet als breite Striche, je Ring einer in Ringfarbe und ein etwas schmalerer
/// in Hintergrundfarbe: So kann keine Linie die Strecke kreuzen.
struct GrowthRings: View, Animatable {
    let points: [GeoPoint]
    /// Ein Eintrag je Ring von innen (ältester) nach außen (neuester); true = Bestzeit.
    let rings: [Bool]
    var last = LastRing()
    /// 0…1: Wie weit der neueste Ring schon herausgewachsen ist.
    var grow = 1.0
    /// Nach dem Speichern: Der neueste Ring ist die Hauptsache, also kräftig und nie grau.
    var bold = false

    var animatableData: Double {
        get { grow }
        set { grow = newValue }
    }

    static let most = 12
    private static let gap: CGFloat = 4
    /// In einer sehr niedrigen Zeichnung liegen die Ringe enger, sonst bliebe von der Runde nichts übrig.
    static func spacing(_ height: CGFloat) -> CGFloat { height < 150 ? 2.5 : gap }
    /// Zeit am grünen Ring („39:43“); nil ohne Bestzeit.
    var time: String?
    @ScaledMetric(relativeTo: .subheadline) private var timeSize = 15.0
    @ScaledMetric(relativeTo: .footnote) private var noteSize = 13.0

    /// Die letzten zwölf Läufe; liegt die Bestzeit weiter zurück, steht sie innen statt des ältesten davon. `runs`: ältester zuerst.
    static func rings(runs: [UUID], best: UUID?) -> [Bool] {
        let shown = runs.suffix(most).map { $0 == best }
        guard let best, runs.contains(best), !shown.contains(true) else { return shown }
        return [true] + shown.dropFirst()
    }

    /// Abstand der Ringmitte `i` von der Linie der Runde.
    static func radius(_ i: Int, gap: CGFloat = 4) -> CGFloat { CGFloat(i + 1) * gap + 1.5 }

    /// Der äußerste Ring ist kräftiger und bekommt etwas mehr Abstand zum Nachbarn.
    static func radius(_ i: Int, of count: Int, gap: CGFloat = 4) -> CGFloat { radius(i, gap: gap) + (i == count - 1 && count > 1 ? 2 : 0) }

    /// Rand um die Runde, bei dem alle Ringe und die Zeit am grünen Ring ins Bild passen. Erst wenn an keiner Seite Platz für die Zeit
    /// ist, wird die Runde etwas kleiner.
    static func layout(_ points: [GeoPoint], rings: [Bool], text: CGSize?, note: CGSize? = nil, in size: CGSize)
        -> (inset: CGFloat, tag: (from: CGPoint, to: CGPoint, box: CGRect)?, note: (from: CGPoint, to: CGPoint, box: CGRect)?) {
        // Mindestens sechs Ringe: Die Runde bleibt gleich groß, während sie ihre ersten bekommt.
        let gap = spacing(size.height)
        let inset = radius(max(rings.count, 6) - 1, gap: gap) + 5
        guard !rings.isEmpty, text != nil || note != nil else { return (inset: inset, tag: nil, note: nil) }
        // Zuerst das Wort zum letzten Lauf unten rechts (dafür darf die Runde etwas kleiner werden), dann irgendwo, sonst nur die Bestzeit.
        let tries: [(both: Bool, turns: Int, most: CGFloat)] = note == nil ? [(false, 24, 60)] : [(true, 5, 36), (true, 24, 60), (false, 24, 60)]
        for attempt in tries {
            for more in stride(from: CGFloat(0), through: attempt.most, by: 6) where (inset + more) * 2 <= size.height - 20 {
                guard let place = RouteGlyph.projector(points, in: size, inset: inset + more) else { break }
                let line = points.map(place)
                let tag = text.flatMap { rings.contains(true) ? Self.tag(line: line, rings: rings, text: $0, in: size) : nil }
                if tag == nil, text != nil, rings.contains(true) { continue }
                guard attempt.both, let note else { return (inset: inset + more, tag: tag, note: nil) }
                if let low = Self.tag(line: line, rings: rings, text: note, in: size, ring: rings.count - 1, from: 45, turns: attempt.turns, avoiding: tag?.box) {
                    return (inset: inset + more, tag: tag, note: low)
                }
            }
        }
        return (inset: inset, tag: nil, note: nil)
    }

    /// Kurzer Strich vom Ring `ring` (sonst dem grünen) nach außen und die Fläche für das Wort daran: ab `start` Grad (−45 = rechts oben,
    /// 45 = rechts unten, `turns` Richtungen in Schritten von 15 Grad), sonst die nächste Stelle, an der es ganz ins Bild passt und weder einen Ring noch das andere Wort berührt.
    static func tag(line: [CGPoint], rings: [Bool], text: CGSize, in size: CGSize, ring: Int? = nil, from start: Double = -45, turns: Int = 24,
                    avoiding other: CGRect? = nil) -> (from: CGPoint, to: CGPoint, box: CGRect)? {
        guard let marked = ring ?? rings.firstIndex(of: true), !line.isEmpty else { return nil }
        let gap = spacing(size.height), outer = radius(rings.count - 1, of: rings.count, gap: gap) + 1.5
        var options: [(from: CGPoint, to: CGPoint, box: CGRect)] = []
        for step in 0..<turns {
            // Vom Start abwechselnd nach beiden Seiten.
            let angle = start + Double((step + 1) / 2 * 15) * (step % 2 == 0 ? 1 : -1)
            let d = CGPoint(x: cos(angle * .pi / 180), y: sin(angle * .pi / 180))
            // Der äußerste Punkt in dieser Richtung: Von dort kreuzt der Strich die Runde nie.
            guard let p = line.max(by: { $0.x * d.x + $0.y * d.y < $1.x * d.x + $1.y * d.y }) else { continue }
            let reach = radius(marked, of: rings.count, gap: gap)
            let from = CGPoint(x: p.x + d.x * reach, y: p.y + d.y * reach)
            let to = CGPoint(x: p.x + d.x * (outer + 12), y: p.y + d.y * (outer + 12))
            // Das Wort schließt mit 4 pt Luft an das Ende des Strichs an.
            let box = CGRect(x: to.x + d.x * 4 - text.width / 2 * (1 - d.x), y: to.y + d.y * 4 - text.height / 2 * (1 - d.y),
                             width: text.width, height: text.height)
            options.append((from: from, to: to, box: box))
        }
        let frame = CGRect(origin: .zero, size: size)
        return options.first { option in
            frame.contains(option.box) && !line.contains { near(option.box, $0) < outer + 2 }
                && !(other.map { $0.insetBy(dx: -8, dy: -6).intersects(option.box) } ?? false)
        }
    }

    private static func near(_ box: CGRect, _ p: CGPoint) -> CGFloat {
        hypot(max(box.minX - p.x, 0, p.x - box.maxX), max(box.minY - p.y, 0, p.y - box.maxY))
    }

    var body: some View {
        Canvas { ctx, size in
            let text = time.map { time in
                ctx.resolve(Text(verbatim: time).font(.custom("Jost-SemiBold", fixedSize: min(CGFloat(timeSize), 22))).foregroundStyle(S.ink))
            }
            let word = last.note.map { note in
                ctx.resolve(Text(verbatim: note).font(.custom("Jost-Medium", fixedSize: min(CGFloat(noteSize), 20))).foregroundStyle(S.ink))
            }
            let layout = Self.layout(points, rings: rings, text: text?.measure(in: size), note: size.height > 170 ? word?.measure(in: size) : nil, in: size)
            guard points.count > 1, let place = RouteGlyph.projector(points, in: size, inset: layout.inset + (bold ? 6 : 0)) else { return }
            let mapped = points.map(place), line = RouteGlyph.path(points, place: place), light = ctx.environment.colorScheme == .light
            func stroke(_ path: Path, _ width: CGFloat, _ color: Color, cap: CGLineCap = .round) {
                ctx.stroke(path, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: cap, lineJoin: .round))
            }
            /// Ein Ring: breiter Strich in Ringfarbe, schmalerer in Hintergrundfarbe darüber. `edge`: dunkle Kontur um Reflexgelb.
            func ring(_ path: Path, _ out: CGFloat, _ width: CGFloat, _ color: Color, edge: Bool, cap: CGLineCap) {
                if edge { stroke(path, 2 * out + width + 1, S.flagEdge, cap: cap) }
                stroke(path, 2 * out + width, color, cap: cap)
                if edge { stroke(path, 2 * out - width, S.flagEdge, cap: cap) }
                stroke(path, 2 * out - width - (edge ? 1 : 0), S.bg, cap: cap)
            }
            for i in rings.indices.reversed() {
                let newest = i == rings.count - 1, strong = newest && bold
                let out = Self.radius(i, of: rings.count, gap: Self.spacing(size.height)) + (strong ? 1 : 0)
                // Der neueste Ring läuft einmal um die Runde.
                let partly = newest && grow < 1
                let path = partly ? line.trimmedPath(from: 0, to: grow) : line, cap: CGLineCap = partly ? .butt : .round
                if rings[i] {
                    ring(path, out, strong ? 4 : (bold ? 3 : 2.5), S.flag, edge: light, cap: cap)
                } else if newest, last.isCompared, last.verdicts.count == mapped.count {
                    let width: CGFloat = strong ? 4 : 2.5
                    colored(mapped, out, width: width, light: light, ctx)
                    stroke(path, 2 * out - width - 1, S.bg, cap: cap)
                } else if strong || (newest && last.note != nil) {
                    ring(path, out, strong ? 4 : 2.5, S.ink, edge: false, cap: cap)
                } else {
                    ring(path, out, 1, S.ring, edge: false, cap: cap)
                }
            }
            // Geschlossene Runde: innen leer, damit der Umriss frei steht.
            if let a = points.first, let b = points.last, a.distance(to: b) <= RouteMatcher.endpointTolerance {
                var inside = Path()
                inside.addLines(points.map(place))
                ctx.fill(inside, with: .color(S.bg))
            }
            stroke(line, 3.5, S.ac)
            if let s = points.first.map(place) {
                // Startpunkt in Schwarz: Grün heißt hier nur „Bestzeit“.
                ctx.fill(Path(ellipseIn: CGRect(x: s.x - 8.5, y: s.y - 8.5, width: 17, height: 17)), with: .color(S.bg))
                ctx.fill(Path(ellipseIn: CGRect(x: s.x - 6, y: s.y - 6, width: 12, height: 12)), with: .color(S.ink))
            }
            if let text, let tag = layout.tag { draw(text, tag, ctx) }
            // Das Wort zum letzten Lauf kommt, wenn sein Ring herum ist.
            if let word, let tag = layout.note, grow >= 1 { draw(word, tag, ctx) }
        }
        .accessibilityHidden(true)
    }

    private func draw(_ word: GraphicsContext.ResolvedText, _ tag: (from: CGPoint, to: CGPoint, box: CGRect), _ ctx: GraphicsContext) {
        var stem = Path()
        stem.move(to: tag.from)
        stem.addLine(to: tag.to)
        ctx.stroke(stem, with: .color(S.ink), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
        ctx.draw(word, at: CGPoint(x: tag.box.midX, y: tag.box.midY))
    }

    /// Der letzte Lauf Stück für Stück in den Farben der Auswertung. Benachbarte Stücke überlappen um zwei Punkte, damit außen keine Lücke bleibt.
    private func colored(_ line: [CGPoint], _ out: CGFloat, width: CGFloat, light: Bool, _ ctx: GraphicsContext) {
        let end = max(1, Int((Double(line.count - 1) * min(1, grow)).rounded()))
        for part in Self.parts(last.verdicts) where part.lowerBound < end {
            var path = Path()
            path.addLines(Array(line[max(0, part.lowerBound - 2)...min(end, part.upperBound + 2)]))
            let verdict = last.verdicts[part.lowerBound]
            // „Schneller“ hat wie in der Auswertung eine dunkle Kante, „langsamer“ nicht: So geht es auch ohne Farbe.
            if verdict == .faster, light { ctx.stroke(path, with: .color(S.flagEdge), style: StrokeStyle(lineWidth: 2 * out + width + 1, lineCap: .butt, lineJoin: .round)) }
            ctx.stroke(path, with: .color(verdict.color), style: StrokeStyle(lineWidth: 2 * out + width, lineCap: .butt, lineJoin: .round))
        }
    }

    /// Zusammenhängende Stücke gleicher Wertung als Punktbereiche (erster und letzter Punkt).
    static func parts(_ verdicts: [RouteVerdict]) -> [ClosedRange<Int>] {
        var out: [ClosedRange<Int>] = [], from = 0
        guard verdicts.count > 1 else { return [] }
        while from < verdicts.count - 1 {
            var to = from + 1
            while to < verdicts.count - 1, verdicts[to] == verdicts[from] { to += 1 }
            out.append(from...to)
            from = to
        }
        return out
    }
}

/// Die Runde mit ihren Ringen; kommt ein Lauf dazu, läuft sein Ring in 0,8 s einmal um die Runde.
struct GrowingRoute: View {
    let route: HomeRoute
    let activities: [Activity]
    /// Farben je Abschnitt gehören zum Abschnittsvergleich (Plus).
    let compares: Bool
    @State private var grow = 1.0
    @State private var memo = RingMemo()
    @Environment(\.accessibilityReduceMotion) private var still

    var body: some View {
        let runs = Library.runs(of: route, in: activities)
        let best = Library.best(of: route, in: activities)
        GrowthRings(points: route.shape, rings: GrowthRings.rings(runs: runs.reversed().map(\.id), best: best?.id), 
                    last: memo.ring(route, last: runs.first, best: best, compares: compares), grow: grow,
                    time: best.map { RouteMath.durationText($0.moving) })
            .onChange(of: runs.count) { old, new in
                guard new > old, !still else { return }
                grow = 0
                Task {
                    // Erst wenn die Auswertung nach dem Speichern weg ist.
                    try? await Task.sleep(for: .seconds(0.5))
                    withAnimation(.easeInOut(duration: 0.8)) { grow = 1 }
                }
            }
    }
}

/// Der letzte Ring, einmal gerechnet: „Heute“ zeichnet öfter neu, als ein Lauf dazukommt.
@MainActor final class RingMemo {
    nonisolated init() {}
    private var key = ""
    private var kept = LastRing()

    func ring(_ route: HomeRoute, last: Activity?, best: Activity?, compares: Bool) -> LastRing {
        let now = [route.id.uuidString, last?.id.uuidString ?? "", last?.fitRaw ?? "", "\(last?.ownWhole == true) \(last?.moving ?? 0) \(best?.moving ?? 0)", best?.id.uuidString ?? "", "\(compares) \(Prefs.miles)", LanguageChoice.effective].joined(separator: " ")
        if now != key {
            kept = LastRing.make(route: route, last: last, best: best, compares: compares)
            key = now
        }
        return kept
    }
}

/// Eine Runde, die es noch nicht gibt: offen und gestrichelt, mit dem Startpunkt der echten Runden.
struct OpenLoop: View {
    var body: some View {
        Canvas { ctx, size in
            let loop = RouteGlyph.sample
            guard let place = RouteGlyph.projector(loop, in: size, inset: 9) else { return }
            var path = Path()
            path.addLines(loop.prefix(loop.count * 5 / 6).map(place))
            ctx.stroke(path, with: .color(S.dash), style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round, dash: [9, 9]))
            let s = place(loop[0])
            ctx.fill(Path(ellipseIn: CGRect(x: s.x - 7, y: s.y - 7, width: 14, height: 14)), with: .color(S.flag))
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

/// Markenzeichen: das Rennen gegen dich selbst auf der Form der Runde. Schwarz = du, Reflexgelb = dein Bestzeit-Ich.
/// Liegen beide unter 50 m auseinander, zeigt eine Lupe sie getrennt.
struct RouteRace: View {
    let shape: [GeoPoint]
    /// Gelaufene Strecke und Strecke des Bestzeit-Ichs in Metern.
    let mine: Double
    let best: Double
    /// Namen direkt an den Punkten statt einer Legende darunter.
    var names: (mine: String, best: String)?
    /// Sehr große Schrift: Namen in 20 pt, oder keine, wenn das Bild dafür zu niedrig ist.
    var big = false
    /// Standbild (Bezahlseite): Die Lupe sucht den freien Platz neben der Linie. Beim Laufen spränge sie dadurch, dort bleibt sie zur Mitte hin.
    var avoidsLine = false
    /// Feste Lupe mit diesem Halbmesser in der Mitte der Runde (Bezahlseite): in jeder Sprache an derselben Stelle.
    var fixedLens: CGFloat?
    @ScaledMetric(relativeTo: .caption) private var nameSize = 13.0

    /// Name in der Lupe, so groß, dass er zwischen ihre Ränder passt.
    private func label(_ name: String, in ctx: GraphicsContext, width: CGFloat) -> GraphicsContext.ResolvedText {
        let wanted: CGFloat = big ? 20 : min(CGFloat(nameSize), 17)
        func text(_ s: CGFloat) -> GraphicsContext.ResolvedText {
            ctx.resolve(Text(name).font(.custom("Jost-Medium", fixedSize: s)).foregroundStyle(S.ink))
        }
        let full = text(wanted).measure(in: CGSize(width: 1000, height: 100)).width
        return full <= width ? text(wanted) : text(wanted * width / full)
    }

    var body: some View {
        Canvas { ctx, size in
            let names = big && size.height < 220 ? nil : self.names
            guard shape.count > 1, let place = RouteGlyph.projector(shape, in: size, inset: fixedLens == nil ? 16 : 7) else { return }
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
                    for (name, p) in [(names.best, b), (names.mine, a)] {
                        let text = label(name, in: ctx, width: size.width / 3)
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
            let r: CGFloat = fixedLens ?? (names == nil ? 44 : (big ? 72 : 58)), zoom = fixedLens.map { min(1, $0 / 44) } ?? 1
            let dx = size.width / 2 - mid.x, dy = size.height / 2 - mid.y
            let len = max(hypot(dx, dy), 1)
            let center = fixedLens != nil ? CGPoint(x: size.width / 2, y: size.height / 2)
                : avoidsLine ? RouteLens.center(at: mid, line: shape.map(place), size: size, radius: r)
                : CGPoint(x: min(size.width - r - 2, max(r + 2, mid.x + dx / len * (r + 30))),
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
            let side: CGFloat = (mine >= best ? 17 : -17) * zoom
            Self.dot(&inside, at: CGPoint(x: center.x - ux * side, y: center.y - uy * side), radius: 11 * zoom, fill: S.flag)
            Self.dot(&inside, at: CGPoint(x: center.x + ux * side, y: center.y + uy * side), radius: 11 * zoom, fill: S.ink)
            if let names {
                // Namen über und unter den Punkten, auf der Seite, auf der ihr Punkt liegt.
                let meUp = uy * side < 0 || (uy * side == 0 && side > 0)
                let off: CGFloat = big ? 46 : 39, width: CGFloat = big ? 90 : 74
                ctx.draw(label(names.mine, in: ctx, width: width), at: CGPoint(x: center.x, y: center.y + (meUp ? -off : off)))
                ctx.draw(label(names.best, in: ctx, width: width), at: CGPoint(x: center.x, y: center.y + (meUp ? off : -off)))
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
/// Bis 3 s Abstand gleich (dünn schwarz), darüber wächst die Strichstärke mit dem Abstand; „schneller“ hat zusätzlich eine dunkle Kante
/// und ist so auch ohne Farbe zu erkennen. Was die Farben heißen, steht darunter (`RouteLegend`), die Lupe nennt den Abstand als Zahl.
enum RouteVerdict: Equatable {
    case faster, even, slower

    /// Bis 3 s ist es GPS-Ungenauigkeit, kein Unterschied.
    static func of(_ gap: TimeInterval?) -> RouteVerdict {
        guard let gap, abs(gap.rounded()) > 3 else { return .even }
        return gap < 0 ? .faster : .slower
    }

    /// Ab 10 s so dick, dass die Stelle zuerst ins Auge fällt.
    static func width(_ gap: TimeInterval?) -> CGFloat {
        guard let gap, of(gap) != .even else { return 3 }
        return abs(gap.rounded()) >= 10 ? 7 : 4
    }

    var color: Color { self == .faster ? S.flag : (self == .even ? S.ink : S.behind) }
}

/// Erklärt die Farben auf der Runde: Strich und Wort.
struct RouteLegend: View {
    var body: some View {
        FlowLayout(spacing: 16) {
            item(.faster, T("sum.faster"))
            item(.slower, T("sum.slower"))
            item(.even, T("sum.same"))
        }
        .font(S.text(13)).foregroundStyle(S.sub)
    }

    private func item(_ verdict: RouteVerdict, _ word: String) -> some View {
        HStack(spacing: 6) {
            Capsule().fill(verdict.color)
                .overlay { if verdict == .faster { Capsule().strokeBorder(S.flagEdge, lineWidth: 1) } }
                .frame(width: 22, height: verdict == .even ? 3 : 7)
            Text(word)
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

struct RouteResult: View {
    let points: [GeoPoint]
    /// Abschnitt je Punkt (`RouteBook.splitIndex`) und Abstand je Abschnitt; leer = ohne Vergleich.
    let index: [Int]
    let gaps: [TimeInterval?]
    /// Gewählter Abschnitt (Finger auf der Linie).
    var selected: Int?
    /// Lupe am gewählten oder schwächsten Abschnitt.
    var lens: RouteLens?
    var showsNumbers = true
    var showsStart = true
    @ScaledMetric(relativeTo: .caption) private var numberSize = 14.0

    static let inset: CGFloat = 26
    static func lensRadius(_ height: CGFloat) -> CGFloat { height < 250 ? 46 : 58 }

    var body: some View {
        Canvas { ctx, size in
            guard points.count > 1, index.count == points.count,
                  let place = RouteGlyph.projector(points, in: size, inset: Self.inset) else { return }
            let mapped = points.map(place)
            let own = index.map { $0 < gaps.count ? gaps[$0] : nil }
            let verdicts = own.map { RouteVerdict.of($0) }, widths = own.map { RouteVerdict.width($0) }
            // Stück für Stück, damit Farbe und Breite wechseln. Gleiche Nachbarn werden ein Strich, sonst stünde zwischen zwei schnellen
            // Kilometern eine Naht; ein gewählter Kilometer bleibt für sich.
            func joins(_ a: Int, _ b: Int) -> Bool {
                index[a] == index[b] || (verdicts[a] == verdicts[b] && widths[a] == widths[b] && index[a] != selected && index[b] != selected)
            }
            var from = 0
            while from < points.count - 1 {
                var to = from + 1
                while to < points.count - 1, joins(to, from) { to += 1 }
                var path = Path()
                path.move(to: mapped[from])
                for i in (from + 1)...to {
                    if points[i].gap == true { path.move(to: mapped[i]) } else { path.addLine(to: mapped[i]) }
                }
                let verdict = verdicts[from]
                let quiet = selected != nil && selected != index[from]
                if verdict == .faster, !quiet, ctx.environment.colorScheme == .light {
                    ctx.stroke(path, with: .color(S.flagEdge), style: StrokeStyle(lineWidth: widths[from] + 2, lineCap: .round, lineJoin: .round))
                }
                ctx.stroke(path, with: .color(verdict.color.opacity(quiet ? 0.35 : 1)),
                           style: StrokeStyle(lineWidth: widths[from], lineCap: .round, lineJoin: .round))
                from = to
            }
            if showsNumbers { numbers(ctx, mapped: mapped, size: size) }
            if showsStart, let s = mapped.first {
                ctx.fill(Path(ellipseIn: CGRect(x: s.x - 8, y: s.y - 8, width: 16, height: 16)), with: .color(S.bg))
                ctx.fill(Path(ellipseIn: CGRect(x: s.x - 5.5, y: s.y - 5.5, width: 11, height: 11)), with: .color(S.ink))
            }
            if let lens { draw(lens, ctx, mapped: mapped, size: size) }
        }
    }

    private func draw(_ lens: RouteLens, _ ctx: GraphicsContext, mapped: [CGPoint], size: CGSize) {
        let part = index.indices.filter { index[$0] == lens.split }
        guard !part.isEmpty else { return }
        let anchor = mapped[part[part.count / 2]]
        // 116 pt breit, in der niedrigen Zeichnung des kleinen iPhones 92 pt, bei großer Schrift bis ein Drittel mehr.
        let grow = min(max(CGFloat(numberSize) / 14, 1), 1.35), r = Self.lensRadius(size.height) * grow
        let center = RouteLens.center(at: anchor, line: mapped, size: size, radius: r)
        var stem = Path()
        stem.move(to: anchor)
        stem.addLine(to: center)
        ctx.stroke(stem, with: .color(S.ink), lineWidth: 1.5)
        for (radius, color) in [(CGFloat(8.5), S.bg), (6, S.ink)] {
            ctx.fill(Path(ellipseIn: CGRect(x: anchor.x - radius, y: anchor.y - radius, width: 2 * radius, height: 2 * radius)), with: .color(color))
        }
        let circle = Path(ellipseIn: CGRect(x: center.x - r, y: center.y - r, width: 2 * r, height: 2 * r))
        ctx.fill(circle, with: .color(S.bg))
        ctx.stroke(circle, with: .color(S.ink), lineWidth: 1.5)
        ctx.draw(Text(verbatim: lens.title).font(.custom("Jost-Medium", fixedSize: 13 * grow)).foregroundStyle(S.sub),
                 at: CGPoint(x: center.x, y: center.y - 15 * grow))
        ctx.draw(Text(verbatim: lens.value).font(.custom("Jost-Medium", fixedSize: 20 * grow)).foregroundStyle(lens.color),
                 at: CGPoint(x: center.x, y: center.y + 7 * grow))
    }

    /// Kilometerzahl neben der Stelle, an der der Kilometer voll ist, nach außen versetzt.
    private func numbers(_ ctx: GraphicsContext, mapped: [CGPoint], size: CGSize) {
        let full = (index.last ?? 0)
        guard full > 0 else { return }
        // Lange Einheiten: nur jede zweite, fünfte … Zahl, sonst liegen sie übereinander.
        let every = [1, 2, 5, 10, 20].first { full / $0 <= 12 } ?? 50
        for i in 1..<mapped.count where index[i] != index[i - 1] && index[i] % every == 0 {
            // Der letzte volle Kilometer liegt bei einer geschlossenen Runde auf dem Start: Dort steht der Punkt.
            if showsStart, let s = mapped.first, hypot(mapped[i].x - s.x, mapped[i].y - s.y) < 14 { continue }
            let p = mapped[i]
            let dx = p.x - size.width / 2, dy = p.y - size.height / 2
            let len = max(hypot(dx, dy), 1)
            ctx.draw(Text(verbatim: "\(index[i])").font(.custom("Jost-Medium", fixedSize: min(numberSize, 20))).foregroundStyle(S.number),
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
