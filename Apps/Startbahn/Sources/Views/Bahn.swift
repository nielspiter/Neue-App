import SwiftUI
import UIKit
import PhotoCore

/// Schwelle der Bahn: Längsstreifen, wie auf einem echten Flughafen.
struct RunwayKeys: View {
    var look = RunwayLook.line

    var body: some View {
        VStack(spacing: look.gap) {
            ForEach(0..<look.stripes, id: \.self) { _ in
                RoundedRectangle(cornerRadius: 1).fill(Palette.accent).frame(width: look.key, height: look.stripe)
            }
        }
    }
}

/// Waagerechte Linie mit runden Enden zwischen zwei Stellen; verschwindet, wenn sie zu kurz würde.
private struct Stretch: Shape {
    var from: CGFloat
    var to: CGFloat
    var least: CGFloat = 0
    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(from, to) }
        set { from = newValue.first; to = newValue.second }
    }

    func path(in rect: CGRect) -> Path {
        var p = Path()
        guard to - from > least else { return p }
        p.move(to: CGPoint(x: from, y: rect.midY))
        p.addLine(to: CGPoint(x: to, y: rect.midY))
        return p
    }
}

/// Ein Flugzeug in der Größe der Bahn, an seiner Nase gehalten.
private struct Plane: View {
    var size: CGFloat = RunwayTrack.plane

    var body: some View {
        Image(systemName: "airplane").resizable().scaledToFit().foregroundStyle(Palette.ink).frame(width: size, height: size)
    }
}

/// Markenzeichen „Die Bahn“: eine Linie, die Halte des Reisetags, ein Flugzeug. Sie zeigt, zwischen welchen Halten man steht.
/// Am Reisetag wird aus dem Strich die Startbahn von oben: zwei Randlinien über die volle Breite, gestrichelte Mitte, breite Schwelle.
/// Das Flugzeug rückt jede Minute ohne Bewegung weiter; nur beim Öffnen und wenn ein Halt erreicht ist, rollt es.
struct RunwayLine: View {
    let track: RunwayTrack
    /// 0 = am Boden, 1 = über die Schwelle abgehoben.
    var lift: CGFloat = 0
    @State private var nose: CGFloat = RunwayTrack.plane
    @State private var passed = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// So weit reicht die Startbahn über den Text hinaus: bis zum Rand des Bildschirms.
    static let bleed: CGFloat = 18
    private static let line = StrokeStyle(lineWidth: 4, lineCap: .round)
    private var look: RunwayLook { track.look }
    private var middle: CGFloat { look.height / 2 }

    /// „Bewegung reduzieren“ und Bildschirmfotos zeigen sofort das Ende.
    static func motion(_ animation: Animation?, reduced: Bool, shot: Bool = ShotTime.isShot) -> Animation? { reduced || shot ? nil : animation }

    var body: some View {
        ZStack(alignment: .topLeading) {
            if look.isWide { tarmac } else { thread }
            RunwayKeys(look: look).position(x: track.width - look.key / 2, y: middle)
            Plane(size: look.plane)
                .rotationEffect(.degrees(-12 * Double(lift)))
                .position(x: nose - look.plane / 2 + lift * (track.width - nose), y: middle - lift * look.height * 0.8)
                .opacity(1 - Double(max(0, lift - 0.7) / 0.3))
        }
        // Die Randlinien ragen über den Text hinaus, darum an der Ecke halten statt in der Mitte.
        .frame(width: track.width, height: look.height, alignment: .topLeading)
        .accessibilityHidden(true)
        .onAppear { move(.easeOut(duration: 0.6)) }
        .onChange(of: track) { old, new in move(new.passed > old.passed && old.rings == new.rings ? .easeInOut(duration: 0.6) : nil) }
    }

    /// Über drei Stunden vorher: der feine Strich mit Kreisen als Halten.
    @ViewBuilder private var thread: some View {
        Stretch(from: nose + 4, to: track.end).stroke(Palette.runwayAhead, style: Self.line)
        // Erst ab 8 pt Länge, sonst klebt nur ein Punkt am Heck.
        Stretch(from: 2, to: nose - look.plane - 4, least: 6).stroke(Palette.ink, style: Self.line)
        ForEach(Array(track.rings.enumerated()), id: \.offset) { i, x in
            Circle().fill(i < passed ? Palette.ink : Palette.paper)
                .overlay(Circle().stroke(i <= passed ? Palette.ink : Palette.muted, lineWidth: 2))
                .frame(width: 2 * RunwayTrack.ring, height: 2 * RunwayTrack.ring)
                .position(x: x, y: middle)
        }
    }

    /// Die Startbahn: nur Linien, keine Fläche. Die Striche der Mitte stehen fest, das Flugzeug rollt über sie.
    @ViewBuilder private var tarmac: some View {
        let edge = Rectangle().fill(Palette.runwayAhead).frame(width: track.width + 2 * Self.bleed, height: 1.5)
        edge.offset(x: -Self.bleed)
        edge.offset(x: -Self.bleed, y: look.height - 1.5)
        Stretch(from: 0, to: track.end)
            .stroke(Palette.ink, style: StrokeStyle(lineWidth: 3, dash: [Self.dash, Self.space], dashPhase: Self.phase(end: track.end)))
            .mask { Stretch(from: Self.firstDash(after: nose + 6, end: track.end), to: track.end).stroke(Color.black, lineWidth: look.height) }
        Stretch(from: -Self.bleed, to: nose - look.plane - 5).stroke(Palette.ink, lineWidth: 3)
        ForEach(Array(track.rings.enumerated()), id: \.offset) { i, x in
            RoundedRectangle(cornerRadius: 1).fill(i <= passed ? Palette.ink : Palette.muted)
                .frame(width: 2.5, height: look.height * 0.4)
                .position(x: x, y: middle)
        }
    }

    /// Striche der Mittellinie: gezählt von der Schwelle her, damit dort und vor dem Flugzeug nur ganze Striche stehen.
    static let dash: CGFloat = 12, space: CGFloat = 8

    static func phase(end: CGFloat) -> CGFloat {
        let rest = (dash - end).truncatingRemainder(dividingBy: dash + space)
        return rest < 0 ? rest + dash + space : rest
    }

    /// Beginn des ersten ganzen Strichs hinter `x`; das Ende, wenn keiner mehr passt.
    static func firstDash(after x: CGFloat, end: CGFloat) -> CGFloat {
        let count = ((end - x + space) / (dash + space)).rounded(.down)
        return count < 1 ? end : end - count * (dash + space) + space
    }

    private func move(_ animation: Animation?) {
        withAnimation(Self.motion(animation, reduced: reduceMotion)) {
            nose = track.nose
            passed = track.passed
        }
    }
}

/// Wort und Uhrzeit unter den Halten, rechts der Abflug. Wird es eng, rückt die linke Beschriftung weiter nach links; ihr Halt bleibt.
struct RunwayCaptions: Layout {
    /// Mitte jedes Halts; die letzte Beschriftung ist der Abflug und schließt rechts ab.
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

/// Die Startbahn mit Beschriftung: unter jedem Halt Wort und Uhrzeit, rechts immer die Abflugzeit. In der Luft die Strecke mit beiden Zeiten.
struct DepartureRunway: View {
    /// Ein Ende der Strecke, wie es in der Luft dasteht: „VIE“ über „06:50“.
    struct End {
        let code: String
        let clock: String
    }

    let day: TravelDay
    let now: Date
    let zone: TimeZone?
    /// Ohne Angabe steht in der Luft nur die Linie (im Flug nennt die Bordkarte darüber beide Enden).
    var ends: (from: End, to: End)?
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

    private var big: Bool { typeSize.isAccessibilitySize }
    private var flying: Bool { day.inAir(now) }
    private var look: RunwayLook { day.onRunway(now) ? (Screen.isSmall ? .wideSmall : .wide) : .line }

    /// Bahn und zwei Zeilen Beschriftung; bei sehr großer Schrift stehen die Zeiten darunter in eigenen Zeilen.
    private func height(inAir: Bool) -> CGFloat {
        let line = inAir ? RunwayLook.line : look
        if big || (inAir && ends == nil) { return line.height }
        return line.height + (line.isWide ? 8 : 0) + 36
    }

    var body: some View {
        let inAir = route ?? flying
        ZStack(alignment: .top) {
            if inAir { trace.transition(.opacity) } else { runway.id(look.isWide).transition(.opacity) }
        }
        .frame(maxWidth: .infinity)
        .frame(height: height(inAir: inAir), alignment: .top)
        .animation(RunwayLine.motion(.easeInOut(duration: 0.4), reduced: reduceMotion), value: look.isWide)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
        .onChange(of: flying) { _, up in if up { takeOff() } else { route = nil; lift = 0 } }
    }

    private var trace: some View {
        VStack(spacing: 0) {
            RouteTrace(share: RouteTrace.enRoute(departure: day.departure, arrival: day.arrival, now: now), ahead: true, plane: 26)
                .frame(height: RunwayLook.line.height)
            if !big, let ends {
                HStack(alignment: .top) {
                    end(ends.from, .leading)
                    Spacer(minLength: 8)
                    end(ends.to, .trailing)
                }
            }
        }
    }

    private func end(_ e: End, _ align: HorizontalAlignment) -> some View {
        VStack(alignment: align, spacing: 0) {
            Text(e.code).font(Typo.text(13, .regular, .caption)).foregroundStyle(Palette.muted)
            Text(e.clock).font(Typo.text(13, .semibold, .caption).monospacedDigit()).foregroundStyle(Palette.ink)
        }
        .lineLimit(1).fixedSize()
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    private var runway: some View {
        GeometryReader { geo in
            let track = RunwayTrack(day: day, now: now, width: geo.size.width, look: look)
            VStack(alignment: .leading, spacing: look.isWide ? 8 : 0) {
                RunwayLine(track: track, lift: lift)
                if !big { captions(track) }
            }
        }
    }

    private func captions(_ track: RunwayTrack) -> some View {
        let next = day.next(now).kind
        return RunwayCaptions(stops: track.rings) {
            ForEach(day.stops, id: \.kind) { caption($0.kind, $0.at, strong: next == $0.kind, align: .center) }
            caption(.departure, day.departure, strong: next == .departure, align: .trailing)
        }
    }

    private func caption(_ kind: TravelDay.Kind, _ at: Date, strong: Bool, align: HorizontalAlignment) -> some View {
        VStack(alignment: align, spacing: 0) {
            Text(Self.word(kind))
            Text(at.clock(in: zone)).monospacedDigit()
        }
        .font(Typo.text(13, strong ? .semibold : .regular, .caption))
        .foregroundStyle(strong ? Palette.ink : Palette.muted)
        .lineLimit(1).fixedSize()
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    /// „Los 04:20 vorbei, Boarding 06:10, Abflug 06:50“.
    private var spoken: String {
        if flying {
            guard let ends else { return T("flights.underway") }
            return [ends.from.code + " " + ends.from.clock, ends.to.code + " " + ends.to.clock, T("flights.underway")].joined(separator: ", ")
        }
        let stops = day.stops.map { s in
            Self.word(s.kind) + " " + s.at.clock(in: zone) + (now >= s.at.addingTimeInterval(60) ? " " + T("runway.passed") : "")
        }
        return (stops + [Self.word(.departure) + " " + day.departure.clock(in: zone)]).joined(separator: ", ")
    }

    /// 0,8 s über die Schwelle, danach die Strecke. „Bewegung reduzieren“: nur überblenden.
    private func takeOff() {
        guard !reduceMotion else { withAnimation(.easeInOut(duration: 0.4)) { route = true }; return }
        route = false
        withAnimation(.easeIn(duration: 0.8)) { lift = 1 }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(850))
            withAnimation(.easeInOut(duration: 0.4)) { route = true }
            lift = 0
        }
    }
}

/// Verspätung auf der Bahn gemessen: Erst hinter der Schwelle bei drei Stunden gibt es Geld. Das Flugzeug rollt beim Erscheinen darüber.
/// Nur mit `Flight.delayOnRunway` zeigen: Wo es nie Geld gibt, gibt es auch keine Schwelle.
struct DelayLine: View {
    let minutes: Int
    @State private var nose: CGFloat = RunwayTrack.plane
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize

    private var big: Bool { typeSize.isAccessibilitySize }
    private static let line = StrokeStyle(lineWidth: 4, lineCap: .round)

    var body: some View {
        GeometryReader { geo in chart(DelayTrack(minutes: minutes, width: geo.size.width)) }
            .frame(height: big ? 66 : 72)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("rights.line.spoken", max(0, minutes).hoursMinutes))
    }

    private func chart(_ t: DelayTrack) -> some View {
        let y: CGFloat = big ? 16 : 36
        return ZStack(alignment: .topLeading) {
            Group {
                Stretch(from: 2, to: min(t.key - 8, nose - RunwayTrack.plane - 4), least: 2).stroke(Palette.ink, style: Self.line)
                if !t.claims { Stretch(from: nose + 4, to: t.key - 8).stroke(Palette.runwayAhead, style: Self.line) }
            }
            .frame(height: 8).offset(y: y - 4)
            RunwayKeys().position(x: t.key + RunwayTrack.key / 2, y: y)
            Plane().position(x: nose - RunwayTrack.plane / 2, y: y)
            if big {
                Text(verbatim: "3 h").font(.custom("Outfit-Light", fixedSize: 28)).foregroundStyle(Palette.ink)
                    .position(x: t.key + RunwayTrack.key / 2, y: 50)
            } else {
                labels(t)
            }
        }
        .onAppear {
            if reduceMotion || ShotTime.isShot { nose = t.nose } else { withAnimation(.easeOut(duration: 0.7)) { nose = t.nose } }
        }
        .onChange(of: t) { _, new in nose = new.nose }
    }

    @ViewBuilder private func labels(_ t: DelayTrack) -> some View {
        let text = max(0, minutes).hoursMinutes
        let font = UIFont(name: "Onest-SemiBold", size: 15) ?? .systemFont(ofSize: 15, weight: .semibold)
        let wide = (text as NSString).size(withAttributes: [.font: font]).width + 4
        Group {
            // Am Rand schließt die Schrift mit der Kante ab, sonst steht sie mittig über dem Flugzeug.
            Text(text).font(Typo.text(13, .semibold, .caption).monospacedDigit()).foregroundStyle(Palette.ink).fixedSize()
                .frame(width: wide, alignment: t.middle < wide / 2 ? .leading : t.middle > t.width - wide / 2 ? .trailing : .center)
                .position(x: t.label(wide), y: 9)
            if minutes >= 60 {
                Text(T("rights.onTime")).font(Typo.label).foregroundStyle(Palette.muted).fixedSize()
                    .frame(width: 140, alignment: .leading).position(x: 70, y: 62)
            }
            Text(verbatim: "3 h").font(Typo.label).foregroundStyle(Palette.muted).fixedSize()
                .position(x: t.key + RunwayTrack.key / 2, y: 62)
        }
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }
}

/// Zeichnung im Stil eines Bordkarten-Codes. Kein Code: runde Punkte, keine Ausrichtungsmarken, kein ruhiger Rand, also für kein Lesegerät gültig.
struct CodeArt: View {
    var color: Color = Palette.ink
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

/// Die größte Zahl einer Seite: eine Uhrzeit mit grünem Doppelpunkt, höchstens 112 pt.
struct BigTime: View {
    let text: String
    @ScaledMetric(relativeTo: .largeTitle) private var unit: CGFloat = 1

    var body: some View {
        let size = min(72 * unit, 112)
        let parts = text.split(separator: ":").map(String.init)
        HStack(spacing: 0) {
            digits(parts.first ?? text, size)
            if parts.count == 2 {
                VStack(spacing: size * 0.32) {
                    ForEach(0..<2, id: \.self) { _ in Circle().fill(Palette.accent).frame(width: size * 0.1, height: size * 0.1) }
                }
                .frame(width: size * 0.3)
                digits(parts[1], size)
            }
        }
        .frame(height: size * 1.08)
        .padding(.leading, -2)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(text)
    }

    private func digits(_ s: String, _ size: CGFloat) -> some View {
        Text(s).font(.custom("Outfit-Light", fixedSize: size).monospacedDigit()).foregroundStyle(Palette.ink).lineLimit(1).fixedSize()
    }
}

/// Der eine große Betrag einer Seite, höchstens 88 pt.
struct BigAmount: View {
    let text: String
    @ScaledMetric(relativeTo: .largeTitle) private var unit: CGFloat = 1

    init(_ text: String) { self.text = text }

    var body: some View {
        let size = min(72 * unit, 88)
        Text(text).font(.custom("Outfit-Light", fixedSize: size).monospacedDigit()).foregroundStyle(Palette.ink)
            .lineLimit(1).minimumScaleFactor(0.5).frame(height: size * 1.06).padding(.leading, -3)
    }
}

/// Kleine iPhones (unter 700 pt hoch).
@MainActor
enum Screen {
    /// Auch größere Geräte mit vergrößerter Anzeige sind dann nur 320 pt breit.
    static var isSmall: Bool { UIScreen.main.bounds.height < 700 || UIScreen.main.bounds.width < 360 }
}
