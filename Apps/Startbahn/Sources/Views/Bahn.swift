import SwiftUI
import UIKit
import PhotoCore

/// „Bewegung reduzieren“ und Bildschirmfotos zeigen sofort das Ende.
enum Moving {
    static func animation(_ animation: Animation?, reduced: Bool, shot: Bool = ShotTime.isShot) -> Animation? { reduced || shot ? nil : animation }
}

/// Die Bahn, gezeichnet: zwei Ausführungen, ein Maß (`RunwayTrack`). Alles, was wandert, ist animierbar.
private struct RunwayDrawing: View, Animatable {
    let track: RunwayTrack
    var nose: CGFloat
    var first: CGFloat
    var second: CGFloat
    /// Beginn der Winkel und wie viele davon schon da sind, von der Schwelle her gezählt.
    var planned: CGFloat
    var shown: CGFloat
    /// 0 = am Boden, 1 = über die Schwelle abgehoben.
    var lift: CGFloat
    /// Halte ohne Beschriftung darunter bedeuten nichts: Dann fehlen sie.
    let marks: Bool

    typealias Two = AnimatablePair<CGFloat, CGFloat>
    var animatableData: AnimatablePair<AnimatablePair<Two, Two>, Two> {
        get { AnimatablePair(AnimatablePair(Two(nose, first), Two(second, planned)), Two(shown, lift)) }
        set {
            (nose, first) = (newValue.first.first.first, newValue.first.first.second)
            (second, planned) = (newValue.first.second.first, newValue.first.second.second)
            (shown, lift) = (newValue.second.first, newValue.second.second)
        }
    }

    static let bleed = Layoutmass.edge
    private var look: RunwayLook { track.look }
    private var stops: [CGFloat] { track.stops.isEmpty ? [] : track.stops.count == 1 ? [first] : [first, second] }

    var body: some View {
        Canvas { ctx, size in
            // Die Randlinien der großen Bahn ragen bis zum Bildschirmrand.
            ctx.translateBy(x: Self.bleed, y: 0)
            if look.isWide { tarmac(ctx) } else { thread(ctx) }
            chevrons(ctx)
            keys(ctx)
        }
        .frame(width: track.width + 2 * Self.bleed, height: look.height)
        .overlay(alignment: .topLeading) {
            Icon(.plane, size: look.plane).foregroundStyle(Palette.ink)
                .rotationEffect(.degrees(-12 * Double(lift)))
                .position(x: Self.bleed + nose - look.plane / 2 + lift * (track.width - nose), y: look.height / 2 - lift * look.height * 0.8)
                .opacity(1 - Double(max(0, lift - 0.7) / 0.3))
        }
        .padding(.horizontal, -Self.bleed)
    }

    private func stroke(_ ctx: GraphicsContext, _ from: CGFloat, _ to: CGFloat, _ color: Color, _ style: StrokeStyle) {
        guard to > from else { return }
        var p = Path()
        p.move(to: CGPoint(x: from, y: look.height / 2))
        p.addLine(to: CGPoint(x: to, y: look.height / 2))
        ctx.stroke(p, with: .color(color), style: style)
    }

    /// Die Startbahn von oben: Randlinien, Mittelstriche von der Schwelle her gezählt, Halte als Striche am unteren Rand.
    private func tarmac(_ ctx: GraphicsContext) {
        let h = look.height, full = track.width + 2 * Self.bleed
        for y in [0, h - 1.5] { ctx.fill(Path(CGRect(x: -Self.bleed, y: y, width: full, height: 1.5)), with: .color(Palette.runwayAhead)) }
        let end = track.planned == nil ? track.end : planned - 4
        for dash in RunwayDashes.of(from: nose + 8, to: end) { stroke(ctx, dash.lowerBound, dash.upperBound, Palette.ink, StrokeStyle(lineWidth: 3)) }
        stroke(ctx, -Self.bleed, nose - look.plane - 5, Palette.ink, StrokeStyle(lineWidth: 3))
        for x in stops where marks { ctx.fill(Path(CGRect(x: x - 1.25, y: h - look.mark, width: 2.5, height: look.mark)), with: .color(Palette.ink)) }
    }

    /// Mehr als drei Stunden vorher: der feine Strich mit Ringen als Halten, bis zum ersten Halt gepunktet.
    private func thread(_ ctx: GraphicsContext) {
        let round = StrokeStyle(lineWidth: 4, lineCap: .round)
        var from = nose + 5
        if let dotted = track.dottedTo {
            stroke(ctx, nose + 8, dotted, Palette.runwayAhead, StrokeStyle(lineWidth: 4, lineCap: .round, dash: [0.01, 9]))
            from = dotted + 6
        }
        stroke(ctx, from, track.planned == nil ? track.end : planned - 6, Palette.runwayAhead, round)
        let behind = nose - look.plane - 6
        if behind > 4 { stroke(ctx, 2, behind, Palette.ink, round) }
        for x in stops where marks {
            let ring = Path(ellipseIn: CGRect(x: x - 5, y: look.height / 2 - 5, width: 10, height: 10))
            ctx.fill(ring, with: .color(Palette.paper))
            ctx.stroke(ring, with: .color(Palette.muted), lineWidth: 2)
        }
    }

    /// Zwischen geplantem und neuem Abflug: „›“ im Maß der Bahn, je Teilung einer.
    private func chevrons(_ ctx: GraphicsContext) {
        guard track.planned != nil else { return }
        let step = look.chevron, half = step / 2, y = look.height / 2
        let count = min(max(0, Int((track.end - planned) / step)), Int(shown.rounded(.up)))
        for i in 0..<count {
            let x = track.end - CGFloat(i + 1) * step + 2
            var p = Path()
            p.move(to: CGPoint(x: x, y: y - half))
            p.addLine(to: CGPoint(x: x + half, y: y))
            p.addLine(to: CGPoint(x: x, y: y + half))
            var layer = ctx
            layer.opacity = Double(min(1, shown - CGFloat(i)))
            layer.stroke(p, with: .color(Palette.ink), style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
        }
    }

    private func keys(_ ctx: GraphicsContext) {
        RunwayKeys.draw(ctx, look: look, x: track.width - look.key, y: look.height / 2)
    }
}

/// Mittellinie der großen Bahn: ganze Striche (12, Lücke 8), der letzte endet an `to`; ein angeschnittener unter 6 entfällt.
enum RunwayDashes {
    static func of(from: CGFloat, to: CGFloat) -> [ClosedRange<CGFloat>] {
        var out: [ClosedRange<CGFloat>] = []
        var right = to
        while right - from >= 6 {
            out.append(max(from, right - 12)...right)
            right -= 20
        }
        return out
    }
}

/// Schwelle der Bahn: Längsstreifen, wie auf einem echten Flughafen.
enum RunwayKeys {
    static func draw(_ ctx: GraphicsContext, look: RunwayLook, x: CGFloat, y: CGFloat, width: CGFloat? = nil, color: Color = Palette.accent) {
        let step = look.stripe + look.gap, high = CGFloat(look.stripes) * step - look.gap
        for i in 0..<look.stripes {
            let stripe = CGRect(x: x, y: y - high / 2 + CGFloat(i) * step, width: width ?? look.key, height: look.stripe)
            ctx.fill(Path(roundedRect: stripe, cornerRadius: 1), with: .color(color))
        }
    }
}

/// Markenzeichen „Die Bahn“. Sie zeigt sofort ihren Stand; das Flugzeug rückt jede Minute ohne Bewegung weiter und wandert nur, wenn ein neuer
/// Abflug eingetragen ist. Dann kommen auch die Winkel, einer nach dem anderen.
struct RunwayLine: View {
    let track: RunwayTrack
    var lift: CGFloat = 0
    var marks = true
    @State private var nose: CGFloat?
    @State private var chevrons: CGFloat?
    @State private var stops: [CGFloat] = []
    @State private var planned: CGFloat?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        RunwayDrawing(track: track, nose: nose ?? track.nose, first: at(0), second: at(1), planned: planned ?? track.planned ?? track.end,
                      shown: chevrons ?? CGFloat(track.chevrons), lift: lift, marks: marks)
            .frame(width: track.width, height: track.look.height)
            .accessibilityHidden(true)
            .onAppear {
                stops = track.stops
                planned = track.planned ?? track.end
                nose = track.nose
                chevrons = CGFloat(track.chevrons)
            }
            .onChange(of: track) { old, new in
                let moved = old.stops != new.stops || (old.planned == nil) != (new.planned == nil) || new.nose < old.nose
                withAnimation(moved ? Moving.animation(.easeInOut(duration: 0.5), reduced: reduceMotion) : nil) {
                    nose = new.nose
                    stops = new.stops
                    planned = new.planned ?? new.end
                }
                guard moved, new.chevrons > 0 else { chevrons = CGFloat(new.chevrons); return }
                chevrons = 0
                let all = CGFloat(new.chevrons)
                withAnimation(Moving.animation(.linear(duration: Double(all) * 0.05), reduced: reduceMotion)) { chevrons = all }
            }
    }

    private func at(_ i: Int) -> CGFloat {
        let known = stops.count == track.stops.count ? stops : track.stops
        return known.indices.contains(i) ? known[i] : 0
    }
}

/// Annulliert: So sperrt man echte Bahnen, mit Kreuzen. Ohne Flugzeug, Schwelle und Zeiten.
struct ClosedRunway: View {
    var body: some View {
        Canvas { ctx, size in
            for y in [0, size.height - 1.5] {
                ctx.fill(Path(CGRect(x: 0, y: y, width: size.width, height: 1.5)), with: .color(Palette.runwayAhead))
            }
            let row = size.width - 2 * Layoutmass.edge, places: [CGFloat] = [0.2, 0.5, 0.8]
            for place in places {
                let x = Layoutmass.edge + row * place, y = size.height / 2
                var p = Path()
                p.move(to: CGPoint(x: x - 13, y: y - 13))
                p.addLine(to: CGPoint(x: x + 13, y: y + 13))
                p.move(to: CGPoint(x: x + 13, y: y - 13))
                p.addLine(to: CGPoint(x: x - 13, y: y + 13))
                ctx.stroke(p, with: .color(Palette.ink), style: StrokeStyle(lineWidth: 4, lineCap: .round))
            }
        }
        .frame(height: (Screen.isSmall ? RunwayLook.wideSmall : .wide).height)
        .padding(.horizontal, -Layoutmass.edge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("flights.closed.a11y"))
    }
}

/// Wort und Uhrzeit unter den Halten, rechts der Abflug. Wird es eng, rückt die linke Beschriftung weiter nach links; ihr Halt bleibt.
struct RunwayCaptions: Layout {
    /// Stelle jedes Halts; die letzte Beschriftung ist der Abflug und schließt rechts ab.
    let stops: [CGFloat]
    static let gap: CGFloat = 12

    static func centers(stops: [CGFloat], widths: [CGFloat], width: CGFloat) -> [CGFloat] {
        var out = widths
        var limit = width
        for i in widths.indices.reversed() {
            let half = widths[i] / 2
            let wish = i < stops.count ? stops[i] : limit
            out[i] = max(half, min(wish, limit - half))
            limit = out[i] - half - gap
        }
        return out
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        CGSize(width: proposal.width ?? 0, height: subviews.map { $0.sizeThatFits(.unspecified).height }.max() ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let widths = subviews.map { $0.sizeThatFits(.unspecified).width }
        for (view, x) in zip(subviews, Self.centers(stops: stops, widths: widths, width: bounds.width)) {
            view.place(at: CGPoint(x: bounds.minX + x, y: bounds.minY), anchor: .top, proposal: .unspecified)
        }
    }
}

/// Die Startbahn mit Beschriftung: unter jedem Halt Wort und Uhrzeit, rechts immer die Abflugzeit. In der Luft die Strecke von Bahn zu Bahn
/// mit beiden Zeiten. Bei sehr großer Schrift stehen die Zeiten als Zeilen darunter.
struct DepartureRunway: View {
    /// Ein Ende der Strecke, wie es in der Luft dasteht: „VIE“ über „06:50“.
    struct End {
        let code: String
        let clock: String
    }

    let day: TravelDay
    let now: Date
    let zone: TimeZone?
    /// Verspätung des Abflugs in Minuten; ab 15 stehen die Winkel da.
    var late = 0
    /// „geplant 06:50“, nur zum Vorlesen.
    var planned = ""
    /// Ohne Angabe steht in der Luft nur die Linie (im Flug nennt die Bordkarte darüber beide Enden).
    var ends: (from: End, to: End)?
    /// Bei sehr großer Schrift nur, was noch kommt: Dann bleibt Platz für das, was jetzt zu tun ist.
    var onlyAhead = false
    /// Bei sehr großer Schrift die erste Zeile unter der Bahn, damit es kurz vor dem Boarding ohne Rollen dasteht.
    var gate = ""
    /// Steht dort beim Gate, ohne Gate für sich.
    var terminal = ""
    /// Zeilen bei sehr großer Schrift; die Begrüßung zeigt nur das Bild.
    var showsRows = true
    @State private var lift: CGFloat = 0
    /// Schon in der Luft: Strecke statt Bahn.
    @State private var route: Bool?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize

    static func word(_ kind: TravelDay.Kind) -> String {
        switch kind {
        case .leave: return T("runway.leave")
        case .boarding: return T("runway.boarding")
        case .departure: return T("runway.departure")
        case .arrival: return T("detail.arrival")
        }
    }

    /// Uhrzeit eines Halts, mit Wochentag davor, wenn sie auf einen anderen Tag fällt: am Reisetag als heute, sonst als der Abflug.
    static func clock(_ at: Date, day: TravelDay, now: Date, in zone: TimeZone?) -> String {
        at.clock(in: zone, unless: day.onRunway(now) ? now : day.departure)
    }

    private var big: Bool { typeSize.isAccessibilitySize }
    private var flying: Bool { day.inAir(now) }
    private var look: RunwayLook { day.onRunway(now) ? (Screen.isSmall ? .wideSmall : .wide) : .line }

    /// Bahn und zwei Zeilen Beschriftung; bei sehr großer Schrift stehen die Zeiten darunter in eigenen Zeilen.
    private func height(inAir: Bool) -> CGFloat {
        let line = inAir ? RouteArc.height : look.height
        if big || (inAir && ends == nil) { return line }
        return line + (inAir || look.isWide ? 8 : 0) + 36
    }

    var body: some View {
        let inAir = route ?? flying
        VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .top) {
                if inAir { trace.transition(.opacity) } else { runway.id(look.isWide).transition(.opacity) }
            }
            .frame(maxWidth: .infinity)
            .frame(height: height(inAir: inAir), alignment: .top)
            .animation(Moving.animation(.easeInOut(duration: 0.4), reduced: reduceMotion), value: look.isWide)
            let lines = big && showsRows ? rows(inAir: inAir) : []
            if !lines.isEmpty { VStack(spacing: 0) { ForEach(lines) { row($0) } } }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
        .onChange(of: flying) { _, up in if up { takeOff() } else { route = nil; lift = 0 } }
    }

    /// Eine Zeit bei sehr großer Schrift: links das Wort, rechts die Uhrzeit; fett, was als Nächstes kommt.
    private struct TimeRow: Identifiable {
        let word: String
        let time: String
        let strong: Bool
        var id: String { word }
    }

    private func rows(inAir: Bool) -> [TimeRow] {
        if inAir {
            guard let ends else { return [] }
            return [TimeRow(word: ends.from.code, time: ends.from.clock, strong: false), TimeRow(word: ends.to.code, time: ends.to.clock, strong: true)]
        }
        let next = day.next(now).kind
        // Im Flug nennt die Bordkarte darüber den Abflug schon.
        let all = day.stops + (ends == nil ? [] : [TravelDay.Stop(kind: .departure, at: day.departure)])
        let place = gate.isEmpty ? terminal : gate, shows = ends != nil && !place.isEmpty
        let word = gate.isEmpty ? T("detail.terminal") : T("detail.gate") + (terminal.isEmpty ? "" : ", " + T("detail.terminal").unbroken + "\u{00A0}" + terminal)
        // Mit Gate nur, was noch kommt: Dann braucht es keinen zusätzlichen Platz.
        let times = all.filter { !(onlyAhead || shows) || now < $0.at.addingTimeInterval(60) }.map { s in
            TimeRow(word: Self.word(s.kind), time: Self.clock(s.at, day: day, now: now, in: zone), strong: s.kind == next)
        }
        return (shows ? [TimeRow(word: word, time: place, strong: true)] : []) + times
    }

    /// Wort und Wert je Zeile am Boden, für Tests.
    var lines: [(String, String)] { rows(inAir: false).map { ($0.word, $0.time) } }

    private func row(_ r: TimeRow) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(r.word).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Text(r.time).lineLimit(1).fixedSize()
        }
        .schrift(r.strong ? .t17b : .t17).foregroundStyle(Palette.ink)
    }

    private var trace: some View {
        VStack(spacing: 8) {
            RouteArc(share: RouteTrace.enRoute(departure: day.departure, arrival: day.arrival, now: now))
            if !big, let ends {
                HStack(alignment: .top) {
                    end(ends.from, .leading, strong: false)
                    Spacer(minLength: 8)
                    end(ends.to, .trailing, strong: true)
                }
            }
        }
    }

    /// Das Ziel steht fett: Dahin geht es.
    private func end(_ e: End, _ align: HorizontalAlignment, strong: Bool) -> some View {
        VStack(alignment: align, spacing: 0) {
            Text(e.code).schrift(strong ? .t13b : .t13)
            Text(e.clock).schrift(strong ? .t13b : .t13)
        }
        .foregroundStyle(strong ? Palette.ink : Palette.muted)
        .lineLimit(1).fixedSize()
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    private var runway: some View {
        GeometryReader { geo in
            let track = RunwayTrack(day: day, now: now, late: late, width: geo.size.width, look: look)
            VStack(alignment: .leading, spacing: look.isWide ? 8 : 0) {
                RunwayLine(track: track, lift: lift, marks: !big)
                if !big { captions(track) }
            }
        }
    }

    private func captions(_ track: RunwayTrack) -> some View {
        let next = day.next(now).kind
        return RunwayCaptions(stops: track.stops) {
            ForEach(day.stops, id: \.kind) { caption($0.kind, $0.at, strong: next == $0.kind, align: .center) }
            caption(.departure, day.departure, strong: next == .departure, align: .trailing)
        }
    }

    private func caption(_ kind: TravelDay.Kind, _ at: Date, strong: Bool, align: HorizontalAlignment) -> some View {
        VStack(alignment: align, spacing: 0) {
            Text(Self.word(kind)).schrift(strong ? .t13b : .t13)
            Text(Self.clock(at, day: day, now: now, in: zone)).schrift(strong ? .t13b : .t13)
        }
        .foregroundStyle(strong ? Palette.ink : Palette.muted)
        .lineLimit(1).fixedSize()
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    /// „Los 04:20 vorbei, Boarding 06:10, Abflug 07:50, geplant 06:50“.
    private var spoken: String {
        if flying {
            guard let ends else { return T("flights.underway") }
            return [ends.from.code + " " + ends.from.clock, ends.to.code + " " + ends.to.clock, T("flights.underway")].joined(separator: ", ")
        }
        let stops = day.stops.map { s in
            Self.word(s.kind) + " " + Self.clock(s.at, day: day, now: now, in: zone) + (now >= s.at.addingTimeInterval(60) ? " " + T("runway.passed") : "")
        }
        let leaving = Self.word(.departure) + " " + Self.clock(day.departure, day: day, now: now, in: zone)
        return (stops + [leaving, planned]).filter { !$0.isEmpty }.joined(separator: ", ")
    }

    /// 0,8 s über die Schwelle, danach die Strecke. „Bewegung reduzieren“: nur überblenden.
    private func takeOff() {
        guard !reduceMotion else { withAnimation(.easeInOut(duration: 0.2)) { route = true }; return }
        route = false
        withAnimation(.easeIn(duration: 0.8)) { lift = 1 }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(850))
            withAnimation(.easeInOut(duration: 0.4)) { route = true }
            lift = 0
        }
    }
}

extension DepartureRunway {
    /// Die Bahn eines Flugs, auf dem Start mit den Enden der Strecke.
    init(flight f: Flight, now: Date, ends: (from: End, to: End)?, onlyAhead: Bool = false) {
        self.init(day: TravelDay(f), now: now, zone: f.originAirport?.timeZone, late: f.departureDelayMinutes,
                  planned: FlightsView.planned(f) ?? "", ends: ends, onlyAhead: onlyAhead, gate: f.gate.unbroken, terminal: f.terminal.unbroken)
    }
}

/// „Von Bahn zu Bahn“: links die Startbahn, rechts die Landebahn, beide bis zum Bildschirmrand, dazwischen ein flacher Bogen. Geflogen ist er
/// durchgezogen, der Rest gestrichelt; das Flugzeug liegt in Flugrichtung geneigt darauf. Nach der Landung steht es auf der Landebahn.
/// Gerechnet nur nach den eingetragenen Zeiten; was das heißt („laut Plan“), steht im Text.
struct RouteArc: View {
    let share: Double
    @State private var at: CGFloat?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @MainActor static var height: CGFloat { Screen.isSmall ? 56 : 64 }

    /// 0 bis 1: Stelle auf dem Bogen; 2: ausgerollt auf der Landebahn.
    static func stage(_ share: Double) -> CGFloat { share >= 1 ? 2 : CGFloat(max(0, share)) }

    var body: some View {
        let goal = Self.stage(share)
        GeometryReader { geo in
            RouteDrawing(course: RouteCourse(width: geo.size.width + 2 * Layoutmass.edge, height: Self.height), at: at ?? goal)
                .padding(.horizontal, -Layoutmass.edge)
        }
        .frame(height: Self.height)
        .accessibilityHidden(true)
        .onAppear { at = goal }
        .onChange(of: goal) { old, new in
            // Nur das Aufsetzen ist zu sehen; von Minute zu Minute rückt das Flugzeug ohne Bewegung weiter.
            withAnimation(new == 2 && old < 2 ? Moving.animation(.easeInOut(duration: 0.8), reduced: reduceMotion) : nil) { at = new }
        }
    }
}

/// Maße des Bogens über die ganze Bildschirmbreite.
struct RouteCourse: Equatable {
    let width: CGFloat
    let height: CGFloat

    static let plane: CGFloat = 30, keys: CGFloat = 16
    /// Länge der beiden Bahnen und Höhe ihres Bands.
    static let start: CGFloat = 56, landing: CGFloat = 88, band: CGFloat = 26

    /// Mittellinie beider Bahnen.
    var ground: CGFloat { height - Self.band / 2 - 0.75 }
    var from: CGPoint { CGPoint(x: Self.start + 6, y: ground) }
    var to: CGPoint { CGPoint(x: width - Self.landing - 6, y: ground) }
    /// Der Scheitel liegt so hoch, dass das Flugzeug gerade noch Platz hat.
    private var control: CGPoint { CGPoint(x: (from.x + to.x) / 2, y: 2 * (Self.plane / 2 + 3) - ground) }

    var arc: Path {
        var p = Path()
        p.move(to: from)
        p.addQuadCurve(to: to, control: control)
        return p
    }

    /// Mitte des Flugzeugs auf dem Bogen, kurz hinter dem Anfang bis kurz vor dem Ende: So steht es nie auf einer Schwelle.
    static func along(_ at: CGFloat) -> CGFloat { 0.08 + 0.84 * min(1, max(0, at)) }

    private func point(_ t: CGFloat) -> CGPoint {
        let a = (1 - t) * (1 - t), b = 2 * t * (1 - t), c = t * t
        return CGPoint(x: a * from.x + b * control.x + c * to.x, y: a * from.y + b * control.y + c * to.y)
    }

    private func slope(_ t: CGFloat) -> Double {
        let dx = (1 - t) * (control.x - from.x) + t * (to.x - control.x), dy = (1 - t) * (control.y - from.y) + t * (to.y - control.y)
        return Double(atan2(dy, dx)) * 180 / .pi
    }

    /// Stelle und Neigung des Flugzeugs.
    func plane(_ at: CGFloat) -> (center: CGPoint, degrees: Double) {
        let t = Self.along(at), air = point(t), angle = slope(t)
        guard at > 1 else { return (air, angle) }
        let down = min(1, at - 1), stand = CGPoint(x: width - Self.landing + Self.keys + 10 + Self.plane / 2, y: ground)
        return (CGPoint(x: air.x + (stand.x - air.x) * down, y: air.y + (stand.y - air.y) * down), angle * Double(1 - down))
    }

    /// Bis hierher ist geflogen, ab hier fehlt noch etwas (Anteile des Bogens); dazwischen Luft um das Flugzeug.
    func gap(_ at: CGFloat) -> (flown: CGFloat, ahead: CGFloat) {
        guard at <= 1 else { return (1, 1) }
        let t = Self.along(at), room = (Self.plane / 2 + 5) / max(1, (to.x - from.x) * 1.04)
        return (max(0, t - room), min(1, t + room))
    }
}

private struct RouteDrawing: View, Animatable {
    let course: RouteCourse
    var at: CGFloat

    var animatableData: CGFloat {
        get { at }
        set { at = newValue }
    }

    var body: some View {
        let plane = course.plane(at)
        Canvas { ctx, _ in
            runway(ctx, from: 0, to: RouteCourse.start)
            runway(ctx, from: course.width - RouteCourse.landing, to: course.width)
            RunwayKeys.draw(ctx, look: .line, x: RouteCourse.start - RouteCourse.keys, y: course.ground, color: Palette.runwayAhead)
            RunwayKeys.draw(ctx, look: .line, x: course.width - RouteCourse.landing, y: course.ground)
            let gap = course.gap(at)
            ctx.stroke(course.arc.trimmedPath(from: 0, to: gap.flown), with: .color(Palette.ink), style: StrokeStyle(lineWidth: 3, lineCap: .round))
            ctx.stroke(course.arc.trimmedPath(from: gap.ahead, to: 1), with: .color(Palette.ghost), style: StrokeStyle(lineWidth: 3, lineCap: .butt, dash: [7, 5]))
        }
        .frame(width: course.width, height: course.height)
        .overlay(alignment: .topLeading) {
            Icon(.plane, size: RouteCourse.plane).foregroundStyle(Palette.ink).rotationEffect(.degrees(plane.degrees)).position(plane.center)
        }
    }

    private func runway(_ ctx: GraphicsContext, from: CGFloat, to: CGFloat) {
        for y in [course.height - RouteCourse.band - 1.5, course.height - 1.5] {
            ctx.fill(Path(CGRect(x: from, y: y, width: to - from, height: 1.5)), with: .color(Palette.runwayAhead))
        }
    }
}

/// Wie weit ein Flug nach den eingetragenen Zeiten ist.
enum RouteTrace {
    /// Fortschritt auf der Strecke nach den eingetragenen Zeiten.
    static func enRoute(departure: Date, arrival: Date, now: Date) -> Double {
        guard arrival > departure else { return now < departure ? 0 : 1 }
        return min(1, max(0, now.timeIntervalSince(departure) / arrival.timeIntervalSince(departure)))
    }
}

/// Die laufende Runde um die Erde. Gerechnet wird mit den ganzen Kilometern, die groß darüber stehen: So passen Zahl, Bild und Text zusammen.
struct EarthLap: Equatable {
    /// 1 ist die erste Runde; nach jeder vollen beginnt die nächste.
    let number: Int
    /// Anteil dieser Runde, 0 bis unter 1.
    let share: Double
    let leftKm: Double

    init(km: Double) {
        let whole = LogbookStats.earthCircumferenceKm, total = max(0, km.rounded()), full = (total / whole).rounded(.down)
        number = Int(full) + 1
        share = (total - full * whole) / whole
        leftKm = whole - (total - full * whole)
    }
}

/// Maße der Erdumrundung: ein flacher Bogen von Schwelle zu Schwelle. Das Flugzeug steht waagrecht gemessen genau beim Anteil der Runde.
struct EarthCourse: Equatable {
    let width: CGFloat

    static let height: CGFloat = 78, plane: CGFloat = 26, keys: CGFloat = 16

    /// Mittellinie beider Bahnen.
    var ground: CGFloat { Self.height - 14 }
    var from: CGPoint { CGPoint(x: Self.keys + 2 + Self.plane / 2, y: ground) }
    var to: CGPoint { CGPoint(x: width - from.x, y: ground) }
    /// Der Scheitel liegt so hoch, dass das Flugzeug gerade noch Platz hat.
    private var control: CGPoint { CGPoint(x: width / 2, y: 2 * (Self.plane / 2 + 4) - ground) }

    var arc: Path {
        var p = Path()
        p.move(to: from)
        p.addQuadCurve(to: to, control: control)
        return p
    }

    /// Mitte und Neigung des Flugzeugs.
    func plane(_ share: Double) -> (center: CGPoint, degrees: Double) {
        let t = CGFloat(min(1, max(0, share))), dy = (1 - t) * (control.y - from.y) + t * (to.y - control.y)
        let y = (1 - t) * (1 - t) * from.y + 2 * t * (1 - t) * control.y + t * t * to.y
        return (CGPoint(x: from.x + (to.x - from.x) * t, y: y), Double(atan2(dy, (to.x - from.x) / 2)) * 180 / .pi)
    }

    /// Bis hierher ist geflogen, ab hier fehlt noch etwas (Anteile des Bogens); dazwischen Luft um das Flugzeug.
    func gap(_ share: Double) -> (flown: CGFloat, ahead: CGFloat) {
        let t = CGFloat(min(1, max(0, share))), room = (Self.plane / 2 + 5) / max(1, to.x - from.x)
        return (max(0, t - room), min(1, t + room))
    }
}

/// Das Logbuch als eine Runde um die Erde: geflogen durchgezogen, der Rest gestrichelt. Was sie heißt, steht als Text darunter.
struct EarthRunway: View {
    let share: Double

    var body: some View {
        GeometryReader { geo in
            let course = EarthCourse(width: geo.size.width), plane = course.plane(share), gap = course.gap(share)
            Canvas { ctx, _ in
                ctx.translateBy(x: Layoutmass.edge, y: 0)
                for x in [-Layoutmass.edge, course.width - EarthCourse.keys] {
                    for y in [course.ground - 13, course.ground + 11.5] {
                        ctx.fill(Path(CGRect(x: x, y: y, width: EarthCourse.keys + Layoutmass.edge, height: 1.5)), with: .color(Palette.runwayAhead))
                    }
                }
                RunwayKeys.draw(ctx, look: .line, x: 0, y: course.ground, color: Palette.runwayAhead)
                RunwayKeys.draw(ctx, look: .line, x: course.width - EarthCourse.keys, y: course.ground)
                ctx.stroke(course.arc.trimmedPath(from: gap.ahead, to: 1), with: .color(Palette.ghost), style: StrokeStyle(lineWidth: 2, dash: [7, 5]))
                if gap.flown > 0 { ctx.stroke(course.arc.trimmedPath(from: 0, to: gap.flown), with: .color(Palette.accent), style: StrokeStyle(lineWidth: 3, lineCap: .round)) }
            }
            .frame(width: geo.size.width + 2 * Layoutmass.edge)
            .overlay(alignment: .topLeading) {
                Icon(.plane, size: EarthCourse.plane).foregroundStyle(Palette.ink)
                    .rotationEffect(.degrees(plane.degrees)).position(x: Layoutmass.edge + plane.center.x, y: plane.center.y)
            }
            .padding(.horizontal, -Layoutmass.edge)
        }
        .frame(height: EarthCourse.height)
        .accessibilityHidden(true)
    }
}

/// Verspätung auf der Bahn gemessen: Erst hinter der Schwelle bei drei Stunden kann es Geld geben.
struct DelayLine: View {
    let minutes: Int
    /// Die Verordnung gilt sicher. Sonst misst die Bahn nur, und VoiceOver spricht nicht von Geld.
    var counts = true
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let late = max(0, minutes).hoursMinutes
        GeometryReader { geo in chart(DelayTrack(minutes: minutes, width: geo.size.width)) }
            .frame(height: typeSize.isAccessibilitySize ? 91 : 72)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(counts ? T("rights.line.spoken", late) : T("rights.check.delay", late))
    }

    private func chart(_ t: DelayTrack) -> some View {
        ZStack(alignment: .topLeading) {
            DelayDrawing(nose: t.nose, key: t.key, claims: t.claims).frame(height: 54)
            labels(t)
        }
    }

    @ViewBuilder private func labels(_ t: DelayTrack) -> some View {
        if typeSize.isAccessibilitySize {
            Clamped(x: t.key - 6) { Text(verbatim: "3\u{00A0}h").schrift(.t15).foregroundStyle(Palette.muted) }.offset(y: 54)
        } else {
            Group {
                Clamped(x: t.middle) { Text(max(0, minutes).hoursMinutes).schrift(.t13b).foregroundStyle(Palette.ink) }
                if minutes >= 60 { Text(T("rights.onTime")).schrift(.t13).foregroundStyle(Palette.muted).fixedSize().offset(y: 54) }
                Clamped(x: t.key - 6) { Text(verbatim: "3\u{00A0}h").schrift(.t13).foregroundStyle(Palette.muted) }.offset(y: 54)
            }
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
        }
    }
}

/// Dieselbe Bahn ohne Flug: zeigt, was drei Stunden bedeuten, solange nichts offen ist.
struct EmptyDelayLine: View {
    var body: some View {
        GeometryReader { geo in
            let key = geo.size.width * 0.7
            ZStack(alignment: .topLeading) {
                DelayDrawing(nose: DelayTrack.plane, key: key, claims: false).frame(height: 54).offset(y: -20)
                Group {
                    Text(T("rights.onTime")).schrift(.t13).fixedSize()
                    Clamped(x: key - 6) { Text(verbatim: "3\u{00A0}h").schrift(.t13) }
                }
                .foregroundStyle(Palette.muted).dynamicTypeSize(...DynamicTypeSize.xLarge).offset(y: 32)
            }
        }
        .frame(height: 50)
        .accessibilityHidden(true)
    }
}

private struct DelayDrawing: View {
    let nose: CGFloat
    let key: CGFloat
    let claims: Bool

    var body: some View {
        Canvas { ctx, _ in
            let y: CGFloat = 36, round = StrokeStyle(lineWidth: 4, lineCap: .round)
            func line(_ from: CGFloat, _ to: CGFloat, _ color: Color) {
                guard to > from else { return }
                var p = Path()
                p.move(to: CGPoint(x: from, y: y))
                p.addLine(to: CGPoint(x: to, y: y))
                ctx.stroke(p, with: .color(color), style: round)
            }
            let done = min(nose - 30, key - 18)
            if done > 4 { line(2, done, Palette.ink) }
            if !claims { line(nose + 5, key - 18, Palette.runwayAhead) }
            RunwayKeys.draw(ctx, look: .line, x: key - DelayTrack.stripe, y: y, width: DelayTrack.stripe)
        }
        .overlay(alignment: .topLeading) {
            Icon(.plane, size: DelayTrack.plane).foregroundStyle(Palette.ink).position(x: nose - DelayTrack.plane / 2, y: 36)
        }
    }
}

/// Setzt eine Beschriftung mittig auf `x`; am Rand schließt sie mit der Kante ab.
private struct Clamped: Layout {
    let x: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        CGSize(width: proposal.width ?? 0, height: subviews.first?.sizeThatFits(.unspecified).height ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let view = subviews.first else { return }
        let half = view.sizeThatFits(.unspecified).width / 2
        view.place(at: CGPoint(x: bounds.minX + max(half, min(bounds.width - half, x)), y: bounds.minY), anchor: .top, proposal: .unspecified)
    }
}

/// Zeichnung im Stil eines Bordkarten-Codes. Kein Code: runde Punkte, keine Ausrichtungsmarken, kein ruhiger Rand, also für kein Lesegerät gültig.
struct CodeArt: View {
    var color: Color = Palette.ink
    /// Mit grüner Suchlinie; auf der Karte vor der Kamera ohne.
    var scans = true
    static let size: CGFloat = 112

    /// Feste Punkte aus dem Entwurf, nie neu gewürfelt.
    static let dots = [
        "#..##.##..###..", "#....##.######.", "#.#.##....####.", "#.#..##.#.##..#", "##.........####", ".#.#.......#.#.",
        "####.........#.", "##.........#.##", ".###.......#.#.", "##.#.........##", "..##.........#.", "..###.#.#..##.#",
        "#...#.#######.#", "#.....###...#.#", ".#.#.......#..."
    ]

    var body: some View {
        Canvas { ctx, size in
            let c = Self.size / 15, left = (size.width - Self.size) / 2, middle = CGPoint(x: size.width / 2, y: Self.size / 2)
            for (y, row) in Self.dots.enumerated() {
                for (x, dot) in row.enumerated() where dot == "#" {
                    let at = CGPoint(x: left + (CGFloat(x) + 0.5) * c, y: (CGFloat(y) + 0.5) * c)
                    ctx.fill(Path(ellipseIn: CGRect(x: at.x - c * 0.4, y: at.y - c * 0.4, width: c * 0.8, height: c * 0.8)), with: .color(color))
                }
            }
            let frame = CGRect(x: middle.x - 2.7 * c, y: middle.y - 2.7 * c, width: 5.4 * c, height: 5.4 * c)
            ctx.stroke(Path(roundedRect: frame, cornerRadius: 1.2 * c), with: .color(color), lineWidth: 0.8 * c)
            let core = CGRect(x: middle.x - 0.9 * c, y: middle.y - 0.9 * c, width: 1.8 * c, height: 1.8 * c)
            ctx.fill(Path(roundedRect: core, cornerRadius: 0.6 * c), with: .color(color))
            guard scans else { return }
            var scan = Path()
            scan.move(to: CGPoint(x: left - 14, y: middle.y))
            scan.addLine(to: CGPoint(x: left + Self.size + 14, y: middle.y))
            ctx.stroke(scan, with: .color(Palette.accent), style: StrokeStyle(lineWidth: 2, lineCap: .round))
        }
        .frame(width: Self.size + 32, height: Self.size)
        .frame(maxWidth: .infinity)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Die größte Zahl einer Seite: eine Uhrzeit mit grünem Doppelpunkt, bei größter Schrift höchstens 96 pt.
struct BigTime: View {
    let text: String
    /// Grundgröße; die Begrüßung zeigt sie größer.
    var size: CGFloat = 72
    @ScaledMetric(relativeTo: .largeTitle) private var percent: CGFloat = 100

    var body: some View {
        let s = min(size * percent / 100, 96)
        let parts = text.split(separator: ":").map(String.init)
        HStack(spacing: 1) {
            digits(parts.first ?? text, s)
            if parts.count == 2 {
                VStack(spacing: s * 0.24) {
                    ForEach(0..<2, id: \.self) { _ in Circle().fill(Palette.accent).frame(width: s * 0.1, height: s * 0.1) }
                }
                .frame(width: s * 0.3)
                digits(parts[1], s)
            }
        }
        .frame(height: s + 4)
        // Die Ziffern beginnen sichtbar an der Textkante.
        .padding(.leading, -3)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(text)
    }

    private func digits(_ s: String, _ size: CGFloat) -> some View {
        Text(s).font(.custom("Outfit-Light", fixedSize: size)).foregroundStyle(Palette.ink).lineLimit(1).fixedSize()
    }
}

/// Der eine große Betrag einer Seite, höchstens 88 pt.
struct BigAmount: View {
    let text: String
    @ScaledMetric(relativeTo: .largeTitle) private var percent: CGFloat = 100

    init(_ text: String) { self.text = text }

    var body: some View {
        let s = min(72 * percent / 100, 88)
        Text(text).font(.custom("Outfit-Light", fixedSize: s)).foregroundStyle(Palette.ink)
            .lineLimit(1).minimumScaleFactor(0.5)
            // Volle Zeilenhöhe vor dem festen Maß, sonst verkleinert der Text sich, um in die Höhe zu passen.
            .fixedSize(horizontal: false, vertical: true).frame(height: s + 4).padding(.leading, -3)
    }
}
