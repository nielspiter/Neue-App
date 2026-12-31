import SwiftUI
import UIKit
import PhotoCore

// „Beißzeit“ in der neuen Gestaltung (`LookVariant.bold`): oben auf klarem Himmel die beste eigene Zeit, darunter der Tag als Lineal an der
// Wasserlinie. Je Art eine Zeile über die ganze Breite, je Fang ein Punkt genau auf seiner Uhrzeit mit einem kleinen Fisch daran.

/// Wo Punkte und Fische liegen. Reine Rechnung, getestet.
enum BoldBiteMath {
    /// Halber Durchmesser des Punkts auf der Uhrzeit und des Kreises mit Zahl.
    static let dot: CGFloat = 5
    static let badge: CGFloat = 9
    /// Freier Rand zwischen zwei Zeichen, trägt auch den dunklen Rand der Punkte.
    static let gap: CGFloat = 2
    /// Ein Fisch ist so lang wie 45 Minuten: Er soll nicht wie eine Zeitspanne wirken.
    static let body: Double = 0.75
    /// Ab so vielen Fängen innerhalb einer Stunde steht ein Kreis mit Zahl da.
    static let crowd = 5
    /// Himmel über der Linie, darin die Sonnen; darunter Balken, Striche und Zahlen.
    static let sky: CGFloat = 18
    static let ruler: CGFloat = 56
    /// Name der Art über ihren Punkten.
    static let label: CGFloat = 26
    static let foot: CGFloat = 8
    /// Zeile unter dem Bild: „Jetzt“.
    static let caption: CGFloat = 26

    /// Der Fisch hängt mit dem Maul am Punkt: `right` = Schwanz nach rechts, `left` = gespiegelt.
    enum Side { case right, left, none }

    struct Mark: Equatable {
        let x: CGFloat
        let count: Int
        let level: Int
        let side: Side
        var radius: CGFloat { count > 1 ? BoldBiteMath.badge : BoldBiteMath.dot }
    }

    struct Lane: Equatable {
        let top: CGFloat
        /// Abstand der Etagen.
        let pitch: CGFloat
        let marks: [Mark]

        func y(_ mark: Mark) -> CGFloat { top + BoldBiteMath.label + pitch * (CGFloat(mark.level) + 0.5) }
        var bottom: CGFloat {
            let levels: Int = (marks.map(\.level).max() ?? 0) + 1
            return top + BoldBiteMath.label + pitch * CGFloat(levels) + BoldBiteMath.foot
        }
    }

    struct Plan: Equatable {
        let axis: ClosedRange<CGFloat>
        let nowX: CGFloat
        let lanes: [Lane]
        /// Stücke der Linie „Jetzt“; Namen und Punkte lässt sie frei.
        let nowLine: [ClosedRange<CGFloat>]
        let bottom: CGFloat

        var height: CGFloat { bottom + BoldBiteMath.caption }
        var hour: CGFloat { (axis.upperBound - axis.lowerBound) / 24 }
        var fish: CGFloat { hour * CGFloat(BoldBiteMath.body) }
        var hasCrowd: Bool { lanes.contains { lane in lane.marks.contains { $0.count > 1 } } }
        func x(_ hour: Double) -> CGFloat { axis.lowerBound + CGFloat(min(max(hour, 0), 24)) * self.hour }
    }

    /// `names` = rechtes Ende des Namens je Zeile.
    static func plan(lanes: [[Double]], names: [CGFloat], width: CGFloat, now: Double) -> Plan {
        let axis: ClosedRange<CGFloat> = FangStyle.gutter...max(width - FangStyle.gutter, FangStyle.gutter + 24)
        let hour: CGFloat = (axis.upperBound - axis.lowerBound) / 24
        let nowX: CGFloat = axis.lowerBound + CGFloat(min(max(now, 0), 24)) * hour
        let first: CGFloat = sky + ruler
        var top: CGFloat = first
        var placed: [Lane] = []
        var free: [ClosedRange<CGFloat>] = []
        for (index, hours) in lanes.enumerated() {
            let found = marks(hours, axis: axis, nowX: nowX)
            let isCrowded: Bool = found.contains { $0.count > 1 }
            let lane = Lane(top: top, pitch: isCrowded ? 22 : 14, marks: found)
            let name: CGFloat = names.indices.contains(index) ? names[index] : 0
            if nowX < name + 4 { free.append(top...(top + label)) }
            for mark in found where abs(mark.x - nowX) < mark.radius + 3 {
                let y: CGFloat = lane.y(mark)
                free.append((y - mark.radius - 3)...(y + mark.radius + 3))
            }
            placed.append(lane)
            top = lane.bottom
        }
        return Plan(axis: axis, nowX: nowX, lanes: placed, nowLine: pieces(from: first, to: top + 4, without: free), bottom: top)
    }

    /// Ab `crowd` Fängen innerhalb einer Stunde ein Kreis in ihrer Mitte, sonst jeder Fang für sich. `hours` aufsteigend.
    static func groups(_ hours: [Double]) -> [(hour: Double, count: Int)] {
        var result: [(hour: Double, count: Int)] = []
        var index = 0
        while index < hours.count {
            let start: Double = hours[index]
            let near: Int = hours[index...].prefix { $0 < start + 1 }.count
            if near >= crowd {
                result.append((hour: (start + hours[index + near - 1]) / 2, count: near))
                index += near
            } else {
                result.append((hour: start, count: 1))
                index += 1
            }
        }
        return result
    }

    /// Nichts überdeckt sich: Zuerst zeigt der Fisch nach rechts, sonst nach links, sonst rückt er eine Etage tiefer. Über 24 Uhr und
    /// über „Jetzt“ ragt er nie. Reicht der Platz nicht, steht nur der Punkt da. Die Uhrzeit bleibt immer genau.
    static func marks(_ hours: [Double], axis: ClosedRange<CGFloat>, nowX: CGFloat) -> [Mark] {
        let hour: CGFloat = (axis.upperBound - axis.lowerBound) / 24
        let fish: CGFloat = hour * CGFloat(body)
        var taken: [Int: [ClosedRange<CGFloat>]] = [:]
        func isFree(_ range: ClosedRange<CGFloat>, _ level: Int) -> Bool {
            let used = taken[level] ?? []
            return !used.contains { range.lowerBound - gap < $0.upperBound && $0.lowerBound < range.upperBound + gap }
        }
        var result: [Mark] = []
        for group in groups(hours) {
            let x: CGFloat = axis.lowerBound + CGFloat(min(max(group.hour, 0), 24)) * hour
            let radius: CGFloat = group.count > 1 ? badge : dot
            var range: ClosedRange<CGFloat> = (x - radius)...(x + radius)
            var side = Side.none
            var level = 0
            if group.count == 1, let spot = fishSpot(x: x, fish: fish, axis: axis, nowX: nowX, isFree: isFree) {
                range = spot.range
                side = spot.side
                level = spot.level
            } else {
                while !isFree(range, level) { level += 1 }
            }
            taken[level, default: []].append(range)
            result.append(Mark(x: x, count: group.count, level: level, side: side))
        }
        return result
    }

    private static func fishSpot(x: CGFloat, fish: CGFloat, axis: ClosedRange<CGFloat>, nowX: CGFloat,
                                 isFree: (ClosedRange<CGFloat>, Int) -> Bool) -> (range: ClosedRange<CGFloat>, side: Side, level: Int)? {
        for level in 0..<3 {
            for side in [Side.right, .left] {
                let start: CGFloat = side == .right ? x + dot : x - dot - fish
                let end: CGFloat = start + fish
                let isInside: Bool = start >= axis.lowerBound && end <= axis.upperBound
                let hitsNow: Bool = start - 1.5 < nowX && nowX < end + 1.5
                guard isInside, !hitsNow else { continue }
                let range: ClosedRange<CGFloat> = min(start, x - dot)...max(end, x + dot)
                if isFree(range, level) { return (range, side, level) }
            }
        }
        return nil
    }

    /// Was von einer senkrechten Linie bleibt, wenn sie die Bereiche in `without` frei lässt. Reste unter 3 Punkten entfallen.
    static func pieces(from: CGFloat, to: CGFloat, without: [ClosedRange<CGFloat>]) -> [ClosedRange<CGFloat>] {
        var parts: [ClosedRange<CGFloat>] = []
        var start: CGFloat = from
        for hole in without.sorted(by: { $0.lowerBound < $1.lowerBound }) {
            let end: CGFloat = min(hole.lowerBound, to)
            if end - start >= 3 { parts.append(start...end) }
            start = max(start, hole.upperBound)
        }
        if to - start >= 3 { parts.append(start...to) }
        return parts
    }

    /// Arten mit eigenem Bild. Alle anderen bekommen nur einen hellen Umriss, damit kein fremder Fisch als ihrer gilt.
    static func hasOwnPicture(_ species: FishSpecies) -> Bool {
        switch species {
        case .pike, .perch, .zander, .brown_trout, .carp, .bream, .roach, .eel, .burbot, .catfish, .sturgeon: return true
        default: return false
        }
    }

    /// Uhrzeiten einer Art in Worten, für VoiceOver und die Liste bei großer Schrift. Viele Fänge fasst die Zeile zu Zeitfenstern zusammen.
    static func times(_ hours: [Double], label: (Double) -> String) -> String {
        guard hours.count > 6 else { return hours.map(label).joined(separator: ", ") }
        var counts = Array(repeating: 0, count: 24)
        for hour in hours { counts[min(max(Int((hour * 60).rounded()) / 60, 0), 23)] += 1 }
        let windows = CatchInsights.bestWindows(counts)
        let parts: [String] = windows.map { window in
            let span: String = T("result.range.short", window.startLabel, window.endLabel) + " " + T("bite.hour.unit")
            return span.glued + ": " + String(window.count)
        }
        return T("records.bait.count", hours.count) + ", " + parts.joined(separator: ", ")
    }
}

/// Die ganze Seite. `seasons` ist die Zeile Schonzeiten mit ihrem Weg zum Kalender.
struct BoldBite<Seasons: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let best: CatchInsights.BiteWindow?
    /// „6 von deinen 12 Fängen …“ oder der Hinweis, dass es für eine beste Zeit noch zu wenige sind.
    let words: String
    let counts: [Int]
    let lanes: [BiteLanes.Lane]
    let now: Date
    let sun: (rise: Double, set: Double)?
    let clock: Calendar
    let onScan: () -> Void
    @ViewBuilder let seasons: Seasons

    private var large: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        let nowHour: Double = DayLine.position(now, calendar: clock) * 24
        let names: [CGFloat] = lanes.map { BoldBiteLabel.end($0.species.title) }
        let plan = BoldBiteMath.plan(lanes: lanes.map(\.hours), names: names, width: FangScreen.bounds.width, now: nowHour)
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                head
                if large {
                    list
                } else {
                    BoldBiteChart(plan: plan, lanes: lanes, best: best, sun: sun, summary: BiteClock.accessibilityText(counts), time: time)
                }
                VStack(alignment: .leading, spacing: 0) {
                    Text(legend(plan))
                        .font(FangStyle.font(15))
                        .foregroundStyle(FangStyle.sub)
                        .lineSpacing(3)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 12)
                    Rectangle().fill(FangStyle.hairline).frame(height: 1).padding(.top, 14)
                    seasons
                }
                .padding(.horizontal, FangStyle.gutter)
                .padding(.bottom, 24)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(FangStyle.paper)
        }
        // Beim Ziehen über den Anfang hinaus kommt Himmel, über das Ende hinaus der Grund der Seite.
        .background {
            VStack(spacing: 0) {
                BoldPaySky.top
                FangStyle.paper
            }
            .ignoresSafeArea()
        }
        // Hinter der Uhr bleibt immer Himmel, auch wenn die Seite gerollt ist.
        .safeAreaInset(edge: .top, spacing: 0) {
            BoldPaySky.top
                .frame(height: 1)
                .background(BoldPaySky.top.ignoresSafeArea(edges: .top))
                .accessibilityHidden(true)
        }
    }

    /// Titel, beste Zeit und der Satz dazu auf klarem Himmel.
    private var head: some View {
        VStack(alignment: .leading, spacing: 0) {
            FangTabTitle(text: T("tab.bite"), fill: FangStyle.paper, onScan: onScan)
            VStack(alignment: .leading, spacing: 4) {
                if let best {
                    BigNumber(number: T("result.range.short", best.startLabel, best.endLabel), unit: T("bite.hour.unit"), size: large ? 68 : 84)
                }
                Text(words)
                    .font(FangStyle.font(17, .medium))
                    .foregroundStyle(FangStyle.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, best == nil ? 14 : 6)
            .accessibilityElement(children: .combine)
        }
        .padding(.horizontal, FangStyle.gutter)
        .padding(.top, 9)
        .padding(.bottom, large ? 20 : 14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background { BoldPaySkyView(endsOnPaper: large) }
    }

    /// Große Schrift: Text statt Bild, je Art die Uhrzeiten.
    private var list: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(lanes) { lane in
                VStack(alignment: .leading, spacing: 2) {
                    Text(lane.species.title)
                        .font(FangStyle.font(17, .semibold))
                        .foregroundStyle(FangStyle.ink)
                        .wholeWords(lane.species.title)
                    Text(BoldBiteMath.times(lane.hours, label: time))
                        .font(FangStyle.font(17))
                        .monospacedDigit()
                        .foregroundStyle(FangStyle.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay(alignment: .bottom) { Rectangle().fill(FangStyle.hairline).frame(height: 1) }
                .accessibilityElement(children: .combine)
            }
        }
        .padding(.horizontal, FangStyle.gutter)
    }

    /// Sonne in der Ortszeit am Wasser, darunter was ein Punkt ist. In der Liste gibt es keine Punkte, dafür steht dort die Uhrzeit von jetzt.
    private func legend(_ plan: BoldBiteMath.Plan) -> String {
        var lines: [String] = []
        if let sun { lines.append(T("bite.sun", time(sun.rise), time(sun.set))) }
        if large {
            lines.append(T("bite.now") + " " + CatchTable.timeText(now, calendar: clock))
        } else {
            lines.append(T("bite.legend.exact"))
            if plan.hasCrowd { lines.append(T("bite.legend.crowd")) }
        }
        return lines.joined(separator: "\n")
    }

    private func time(_ hour: Double) -> String { SunTimes.label(hour, on: now, calendar: clock) }
}

/// Bild und Name einer Art über ihrer Zeile.
private struct BoldBiteLabel: View {
    let species: FishSpecies
    /// Platz für das Bild, danach beginnen alle Namen.
    private static let picture: CGFloat = 46
    private static let space: CGFloat = 8

    /// Rechtes Ende des Namens auf der Seite.
    static func end(_ name: String) -> CGFloat {
        let font = UIFont.systemFont(ofSize: 14, weight: .medium)
        let wide: CGFloat = (name as NSString).size(withAttributes: [.font: font]).width
        return FangStyle.gutter + picture + space + wide.rounded(.up)
    }

    var body: some View {
        let ratio: CGFloat = FishFigure.of(species).ratio
        HStack(spacing: Self.space) {
            BoldBiteFish(species: species, width: min(Self.picture, 22 / ratio)).frame(width: Self.picture, alignment: .leading)
            // Feste Größe wie die Zahlen am Lineal; bei großer Schrift ersetzt die Liste das Bild.
            Text(species.title)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Color.white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(height: BoldBiteMath.label)
    }
}

/// Der kleine Fisch: das Bild der Art, ohne eigenes Bild ein heller Umriss.
private struct BoldBiteFish: View {
    let species: FishSpecies
    let width: CGFloat

    var body: some View {
        let figure = FishFigure.of(species)
        Group {
            if BoldBiteMath.hasOwnPicture(species) {
                FishView(picture: .drawing(figure), width: width)
            } else {
                Image(figure.assetName).renderingMode(.template).resizable().interpolation(.high)
                    .foregroundStyle(Color.white.opacity(0.8))
                    .frame(width: width, height: width * figure.ratio)
            }
        }
        .accessibilityHidden(true)
    }
}

/// Der Tag unter Wasser: Balken über der besten Zeit, Stunden, je Art eine Zeile, gestrichelt „Jetzt“. Dunkles Wasser ist Nacht, die
/// Sonnen an der Linie zeigen Auf- und Untergang.
private struct BoldBiteChart: View {
    let plan: BoldBiteMath.Plan
    let lanes: [BiteLanes.Lane]
    let best: CatchInsights.BiteWindow?
    let sun: (rise: Double, set: Double)?
    let summary: String
    let time: (Double) -> String

    /// Oberkante der Striche; der Balken steht direkt darüber.
    private static let ticks: CGFloat = BoldBiteMath.sky + 13
    private static let bar: CGFloat = 6

    var body: some View {
        let copy = self
        ZStack(alignment: .topLeading) {
            VStack(spacing: 0) {
                BoldPaySky.low.frame(height: BoldBiteMath.sky)
                LinearGradient(colors: [BoldWater.even, BoldWater.deep], startPoint: .top, endPoint: .bottom)
            }
            .accessibilityHidden(true)
            Canvas { context, _ in copy.drawSuns(&context) }.accessibilityHidden(true)
            BoldWaveLine(water: BoldWater.even).offset(y: BoldBiteMath.sky - 10)
            night
            Canvas { context, size in copy.draw(&context, size) }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(summary)
            ForEach(Array(lanes.enumerated()), id: \.element.id) { index, lane in
                if plan.lanes.indices.contains(index) { row(lane, plan.lanes[index]) }
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .frame(height: plan.height)
        .clipped()
        .accessibilityElement(children: .contain)
    }

    /// Dunkler vor Sonnenaufgang und nach Sonnenuntergang, mit einer Stunde Dämmerung; an der Wasserlinie beginnt es weich.
    @ViewBuilder private var night: some View {
        if let sun {
            Canvas { context, size in
                let dark = BoldWater.night.opacity(0.5), none = BoldWater.night.opacity(0)
                let rise: CGFloat = plan.x(sun.rise), set: CGFloat = plan.x(sun.set)
                let morning = CGRect(x: 0, y: 0, width: rise + plan.hour, height: size.height)
                let evening = CGRect(x: set - plan.hour, y: 0, width: max(size.width - set + plan.hour, 0), height: size.height)
                context.fill(Path(morning), with: .linearGradient(Gradient(colors: [dark, none]), startPoint: CGPoint(x: rise - plan.hour, y: 0),
                                                                  endPoint: CGPoint(x: rise + plan.hour, y: 0)))
                context.fill(Path(evening), with: .linearGradient(Gradient(colors: [none, dark]), startPoint: CGPoint(x: set - plan.hour, y: 0),
                                                                  endPoint: CGPoint(x: set + plan.hour, y: 0)))
            }
            .padding(.top, BoldBiteMath.sky + 6)
            .mask { LinearGradient(stops: [.init(color: .clear, location: 0.05), .init(color: .black, location: 0.35)], startPoint: .top, endPoint: .bottom) }
            .accessibilityHidden(true)
        }
    }

    private func drawSuns(_ context: inout GraphicsContext) {
        guard let sun else { return }
        for hour in [sun.rise, sun.set] {
            let circle = CGRect(x: plan.x(hour) - 11, y: BoldBiteMath.sky - 11, width: 22, height: 22)
            context.fill(Path(ellipseIn: circle), with: .color(BoldWater.sun))
        }
    }

    private func draw(_ context: inout GraphicsContext, _ size: CGSize) {
        for span in BiteLanes.spans(best) {
            let left: CGFloat = plan.x(span.lowerBound), wide: CGFloat = plan.x(span.upperBound) - left
            let light = CGRect(x: left, y: Self.ticks, width: wide, height: plan.bottom - Self.ticks)
            context.fill(Path(light), with: .color(Color.white.opacity(0.12)))
            context.fill(Path(CGRect(x: left, y: Self.ticks - Self.bar, width: wide, height: Self.bar)), with: .color(FangStyle.ink))
        }
        for hour in 0...24 {
            let isMajor: Bool = hour % 6 == 0
            let x: CGFloat = plan.x(Double(hour)), wide: CGFloat = isMajor ? 2 : 1.2
            let tick = CGRect(x: x - wide / 2, y: Self.ticks, width: wide, height: isMajor ? 13 : 7)
            context.fill(Path(tick), with: .color(Color.white.opacity(isMajor ? 1 : 0.75)))
            if isMajor {
                let number = context.resolve(Text(verbatim: String(hour)).font(.system(size: 15, weight: .bold)).foregroundColor(.white))
                draw(number, x: x, y: Self.ticks + 25, edge: 16, &context, size)
            }
        }
        var line = Path()
        for piece in plan.nowLine {
            line.move(to: CGPoint(x: plan.nowX, y: piece.lowerBound))
            line.addLine(to: CGPoint(x: plan.nowX, y: piece.upperBound))
        }
        context.stroke(line, with: .color(.white), style: StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
        let word = context.resolve(Text(T("bite.now")).font(.system(size: 14, weight: .semibold)).foregroundColor(.white))
        draw(word, x: plan.nowX, y: plan.bottom + 14, edge: 8, &context, size)
    }

    /// Ein Wort mittig auf `x`, am Rand ganz im Bild.
    private func draw(_ word: GraphicsContext.ResolvedText, x: CGFloat, y: CGFloat, edge: CGFloat, _ context: inout GraphicsContext, _ size: CGSize) {
        let half: CGFloat = word.measure(in: CGSize(width: size.width, height: 40)).width / 2 + edge
        let middle: CGFloat = min(max(x, half), max(size.width - half, half))
        context.draw(word, at: CGPoint(x: middle, y: y))
    }

    /// Name und Punkte einer Art. Vorgelesen wird der Name mit den Uhrzeiten.
    private func row(_ lane: BiteLanes.Lane, _ place: BoldBiteMath.Lane) -> some View {
        ZStack(alignment: .topLeading) {
            BoldBiteLabel(species: lane.species)
                .padding(.trailing, FangStyle.gutter)
                .offset(x: FangStyle.gutter, y: place.top)
            ForEach(Array(place.marks.enumerated()), id: \.offset) { _, mark in
                sign(mark, lane.species, y: place.y(mark))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .allowsHitTesting(false)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(CatchTable.list(lane.species.title, BoldBiteMath.times(lane.hours, label: time)))
    }

    /// Fisch mit dem Maul am Punkt; viele auf einmal sind ein Kreis mit Zahl.
    @ViewBuilder private func sign(_ mark: BoldBiteMath.Mark, _ species: FishSpecies, y: CGFloat) -> some View {
        let reach: CGFloat = BoldBiteMath.dot + plan.fish / 2
        switch mark.side {
        case .right: BoldBiteFish(species: species, width: plan.fish).position(x: mark.x + reach, y: y)
        case .left: BoldBiteFish(species: species, width: plan.fish).scaleEffect(x: -1, y: 1).position(x: mark.x - reach, y: y)
        case .none: EmptyView()
        }
        Circle()
            .fill(Color.white)
            .frame(width: mark.radius * 2, height: mark.radius * 2)
            .background { Circle().fill(BoldWater.deep).padding(-1.5) }
            .overlay {
                if mark.count > 1 {
                    Text(verbatim: String(mark.count))
                        .font(.system(size: 11, weight: .bold))
                        .monospacedDigit()
                        .foregroundStyle(BoldWater.onWhite)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .padding(.horizontal, 1)
                }
            }
            .position(x: mark.x, y: y)
    }
}
