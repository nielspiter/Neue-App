import SwiftUI
import PhotoCore

/// Rechnung für das Lineal: Endwert, Beschriftung und Lage. Reine Logik, getestet.
enum TapeMath {
    /// So lange gleitet der Fisch am Lineal hinunter.
    static let duration: Double = 0.6
    /// Mögliche Endwerte in cm.
    static let ends: [Double] = [30, 40, 60, 80, 100, 150, 200, 250]

    /// Ende des Lineals: der kleinste Endwert mit mindestens 5 % Luft über Länge, Spanne und Schonmaß. Ohne Werte 40 cm.
    static func top(length: Double, range: ClosedRange<Double>? = nil, minSize: Double = 0) -> Double {
        let value = max(length, range?.upperBound ?? 0, minSize)
        guard value > 0 else { return 40 }
        let needed = value * 1.05
        return ends.first { $0 >= needed } ?? (needed / 50).rounded(.up) * 50
    }

    /// Abstand der Zahlen: alle 10 cm, wenn dafür Platz ist, sonst 20, 50 oder 100. `scale` = Punkte je Zentimeter.
    /// `room` = Platz, den eine Zahl braucht.
    static func labelStep(scale: CGFloat, room: CGFloat = 22) -> Double {
        for step in [10.0, 20, 50] where CGFloat(step) * scale >= room { return step }
        return 100
    }

    /// Abstand der Teilstriche: 1 cm, wenn dafür Platz ist, sonst 5 cm.
    static func tickStep(scale: CGFloat) -> Double { scale >= 2.8 ? 1 : 5 }

    /// Lage eines Werts auf dem Lineal (0 bis 1).
    static func position(_ cm: Double, max top: Double) -> Double {
        guard top > 0 else { return 0 }
        return Swift.min(Swift.max(cm / top, 0), 1)
    }

    /// Wert an einer Stelle des Lineals, auf halbe Zentimeter (Ziehen beim Nachmessen).
    static func value(at position: Double, top: Double) -> Double {
        let raw = Swift.min(Swift.max(position, 0), 1) * top
        return Swift.max((raw * 2).rounded() / 2, 0.5)
    }

    /// Bleibt der Fisch sicher unter dem Schonmaß? Bei einer Schätzung erst, wenn auch ihr oberes Ende darunter liegt.
    /// Nur dann ist die Maßlinie rot.
    static func isBelow(_ info: LengthInfo, minSize: Double) -> Bool {
        guard minSize > 0, let best = info.best, best > 0 else { return false }
        return (info.span?.upperBound ?? best) < minSize
    }

    /// Geht die Länge beim Nachmessen über das Schonmaß (in eine der beiden Richtungen)?
    static func crosses(from old: Double, to new: Double, minSize: Double) -> Bool {
        minSize > 0 && (old >= minSize) != (new >= minSize)
    }
}

/// Maße des hängenden Lineals. Reine Logik, getestet.
enum HangMath {
    /// Lage der Latte, die Zahlen stehen links davon.
    static let tape: CGFloat = 48
    /// Hier beginnt der erste Fisch.
    static let fish: CGFloat = 72
    /// Rechtes Ende aller Linien und Bänder; nur der Anschlag läuft über die volle Breite.
    static func end(_ width: CGFloat) -> CGFloat { width - FangStyle.gutter }
    /// Halbe Stärke des Anschlags: dort ist 0 cm.
    static let zero: CGFloat = 1
    /// Luft zwischen einer Längenlinie und den Worten darunter.
    static let air: CGFloat = 16
    /// Luft zwischen zwei Fischen. Eine Längenlinie endet mit ihrer Spalte und läuft nie durch die Worte des Nachbarn.
    static let gap: CGFloat = 16

    /// Höhe des Lineals, bei der ein Fisch höchstens `widest` Punkte breit wird. `ratio` = Höhe durch Länge des Fischs,
    /// `share` = Anteil des Lineals, den er füllt.
    static func height(most: CGFloat, ratio: CGFloat, share: Double, widest: CGFloat) -> CGFloat {
        let width = most * CGFloat(share) * ratio
        return width > widest ? most * widest / width : most
    }

    /// Rechte Kante des Fischs.
    static func edge(length: Double, scale: CGFloat, ratio: CGFloat) -> CGFloat { fish + CGFloat(length) * scale * ratio }

    /// Breite je Spalte. Passen alle nebeneinander, teilen sie den Platz auf, sonst rollt die Reihe seitlich.
    static func columns(_ widths: [CGFloat], room: CGFloat, least: CGFloat = 128) -> (widths: [CGFloat], scrolls: Bool) {
        guard !widths.isEmpty else { return ([], false) }
        let base = widths.map { max($0, least) }
        let used = base.reduce(0, +) + gap * CGFloat(base.count - 1)
        guard used <= room else { return (base, true) }
        let extra = (room - used) / CGFloat(base.count)
        return (base.map { $0 + extra }, false)
    }

    /// Verteilt Fische der Reihe nach auf Anschläge: höchstens drei je Reihe und nur, was in `room` passt.
    static func shelves(_ widths: [CGFloat], room: CGFloat, least: CGFloat = 84, spacing: CGFloat = 10, most: Int = 3) -> [Range<Int>] {
        var rows: [Range<Int>] = []
        var start = 0
        var used: CGFloat = 0
        for (index, width) in widths.enumerated() {
            let column = max(width, least)
            if index > start, index - start >= most || used + spacing + column > room {
                rows.append(start..<index)
                start = index
                used = column
            } else {
                used += (index > start ? spacing : 0) + column
            }
        }
        if start < widths.count { rows.append(start..<widths.count) }
        return rows
    }

    /// Ende der Latte einer Reihe: der nächste Zwanziger.
    static func shelfTop(_ longest: Double) -> Double { max((longest / 20).rounded(.up) * 20, 20) }
}

/// Das hängende Lineal: oben der Anschlag über die volle Breite (0 cm), links die Latte mit Teilstrichen und Zahlen.
/// Darauf die Spanne als helles Band und kräftige Striche bei den Längen der Fische daneben. Nur Bild; vorgelesen wird der Fisch.
struct HangingScale: View {
    /// Ende des Lineals in cm (`TapeMath.top`).
    let top: Double
    /// Punkte je Zentimeter.
    let scale: CGFloat
    var range: ClosedRange<Double>? = nil
    /// Rechtes Ende des Bands, `nil` = Seitenrand.
    var bandEnd: CGFloat? = nil
    /// 0 = kein Schonmaß bekannt.
    var minSize: Double = 0
    var isBelow = false
    /// Längen, die auf der Latte einen kräftigen Strich bekommen.
    var marks: [Double] = []

    /// Platz unter dem letzten Strich, damit seine Zahl nicht angeschnitten ist.
    static let foot: CGFloat = 10
    /// Schriftgröße der Zahlen, bei den Bedienungshilfen-Schriftgrößen größer.
    static func numberSize(large: Bool) -> CGFloat { large ? 22 : 13 }
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let copy = self
        let digits = Self.numberSize(large: typeSize.isAccessibilitySize)
        return Canvas { context, size in copy.draw(&context, size, digits: digits) }
            .frame(height: HangMath.zero + CGFloat(top) * scale + Self.foot)
            .frame(maxWidth: .infinity)
            .accessibilityHidden(true)
    }

    private func y(_ cm: Double) -> CGFloat { HangMath.zero + CGFloat(cm) * scale }

    private func draw(_ context: inout GraphicsContext, _ size: CGSize, digits: CGFloat) {
        let left = HangMath.tape
        if let range, range.upperBound > range.lowerBound {
            let band = CGRect(x: left, y: y(range.lowerBound), width: min(bandEnd ?? .infinity, HangMath.end(size.width)) - left,
                              height: y(range.upperBound) - y(range.lowerBound))
            context.fill(Path(band), with: .color(FangStyle.band))
        }
        context.fill(Path(CGRect(x: left, y: 0, width: 1, height: y(top))), with: .color(FangStyle.tick))
        let step = TapeMath.tickStep(scale: scale)
        var cm = step
        while cm <= top + 0.001 {
            let width: CGFloat = isMultiple(cm, 10) ? 14 : (isMultiple(cm, 5) ? 10 : 6)
            context.fill(Path(CGRect(x: left, y: y(cm) - 0.5, width: width, height: 1)), with: .color(FangStyle.tick))
            cm += step
        }
        drawNumbers(&context, digits: digits)
        for mark in marks where mark > 0 {
            context.fill(Path(CGRect(x: left, y: y(mark) - 1, width: 18, height: 2)), with: .color(FangStyle.ink))
        }
        context.fill(Path(CGRect(x: 0, y: 0, width: size.width, height: 2)), with: .color(FangStyle.ink))
    }

    private func drawNumbers(_ context: inout GraphicsContext, digits: CGFloat) {
        let step = TapeMath.labelStep(scale: scale, room: digits + 9)
        var cm = step
        while cm <= top + 0.001 {
            // Neben dem Schonmaß bleibt Luft: „26“ und „30“ stehen sonst gedrängt.
            let near = minSize > 0 && abs(y(cm) - y(minSize)) < digits + 7
            if !near {
                let label = Text(cm.whole).font(.system(size: digits).monospacedDigit()).foregroundColor(FangStyle.sub)
                context.draw(label, at: CGPoint(x: HangMath.tape - 8, y: y(cm)), anchor: .trailing)
            }
            cm += step
        }
        if minSize > 0, minSize <= top {
            let number = CatchTable.cmText(lengthCm: minSize, measured: true)
            let label = Text(number).font(.system(size: digits, weight: .semibold).monospacedDigit())
                .foregroundColor(isBelow ? FangStyle.bad : FangStyle.ink)
            context.draw(label, at: CGPoint(x: HangMath.tape - 8, y: y(minSize)), anchor: .trailing)
        }
    }

    private func isMultiple(_ value: Double, _ step: Double) -> Bool {
        abs(value.truncatingRemainder(dividingBy: step)) < 0.001
    }
}

/// Der hängende Fisch: Maul oben, Rücken rechts. `length` ist seine Länge in Punkten, die Breite folgt ihr, sonst stimmte der Maßstab nicht.
struct HungFish: View {
    let picture: FishPicture
    let length: CGFloat
    /// Wie weit der Fisch schon zu sehen ist (0 bis 1).
    var progress: Double = 1

    var body: some View {
        let long = max(length, 1)
        let wide = long * picture.ratio
        FishImage(picture: picture, covers: true)
            .frame(width: long, height: wide)
            .rotationEffect(.degrees(90))
            .frame(width: wide, height: long)
            .mask(alignment: .top) {
                // Luft rundum, damit Umrisse nicht an der Kante abgeschnitten werden.
                Rectangle().padding(-3).scaleEffect(x: 1, y: max(CGFloat(progress), 0.001), anchor: .top)
            }
            .accessibilityHidden(true)
    }
}

/// Ein Fisch am hängenden Lineal. Gemessen läuft eine Linie am Schwanzende, geschätzt liegt dort die Spanne als helles Band.
/// Das Schonmaß ist eine dunkle Linie, rot nur, wenn der Fisch darunter bleibt. Alle Linien liegen hinter dem Fisch.
struct HangingFish: View {
    let picture: FishPicture
    /// Unbekannt = nur das Lineal.
    let info: LengthInfo
    var minSize: Double = 0
    /// Fester Endwert, sonst der passende.
    var top: Double? = nil
    /// Höhe der Latte.
    var height: CGFloat = 300
    /// Längenlinie und Band enden am Fisch, weil daneben Worte stehen; sonst am Seitenrand.
    var isShort = false
    /// Die Linie am Schonmaß läuft bis zum Seitenrand, sonst endet sie am Fisch.
    var fullMinimum = false
    /// Aus, wenn auf dieser Höhe schon die große Zahl steht; das Urteil darunter nennt das Maß dann in Worten.
    var namesMinimum = true
    /// Spanne der Schätzung, die zusätzlich zur eigenen Messung sichtbar bleibt (Nachmessen).
    var guess: ClosedRange<Double>? = nil
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let known = info.best ?? 0
        let range = info.span ?? guess
        let end = top ?? TapeMath.top(length: known, range: range, minSize: minSize)
        let scale = height / CGFloat(end)
        let edge = HangMath.edge(length: known, scale: scale, ratio: picture.ratio) + 10
        let below = TapeMath.isBelow(info, minSize: minSize)
        ZStack(alignment: .topLeading) {
            HangingScale(top: end, scale: scale, range: range, bandEnd: isShort ? edge : nil, minSize: minSize, isBelow: below)
            if known > 0, info.span == nil {
                line(FangStyle.ink, 1, to: isShort ? edge : nil)
                    .offset(y: HangMath.zero + CGFloat(known) * scale - 0.5)
            }
            if minSize > 0, minSize <= end {
                let short = max(edge, HangMath.fish + 60)
                line(below ? FangStyle.bad : FangStyle.ink, 1.5, to: fullMinimum ? nil : short)
                    .offset(y: HangMath.zero + CGFloat(minSize) * scale - 0.75)
                // Neben der kurzen Linie steht, was sie bedeutet, außer die Länge liegt fast auf derselben Höhe.
                if namesMinimum, !fullMinimum, known <= 0 || abs(known - minSize) * Double(scale) > (isShort ? 14 : 60) {
                    let room: CGFloat = typeSize.isAccessibilitySize ? 40 : 24
                    Text(T("board.a11y.min", CatchInsights.cm(minSize).glued))
                        .font(FangStyle.font(13, .semibold))
                        .foregroundStyle(below ? FangStyle.bad : FangStyle.ink)
                        .lineLimit(1).minimumScaleFactor(0.5)
                        .frame(height: room)
                        .padding(.leading, short + 8)
                        .padding(.trailing, FangStyle.gutter)
                        .offset(y: HangMath.zero + CGFloat(minSize) * scale - room / 2)
                }
            }
            if known > 0 {
                HungFish(picture: picture, length: CGFloat(known) * scale).offset(x: HangMath.fish, y: HangMath.zero)
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Self.spoken(info, minSize: minSize))
        // Ohne Länge ist das Lineal nur Bild (leere Seiten).
        .accessibilityHidden(known <= 0 && minSize == 0)
    }

    /// Von der Latte bis `end`, sonst bis zum Seitenrand.
    private func line(_ color: Color, _ thickness: CGFloat, to end: CGFloat?) -> some View {
        Rectangle().fill(color)
            .frame(width: end.map { $0 - HangMath.tape }, height: thickness)
            .padding(.leading, HangMath.tape)
            .padding(.trailing, end == nil ? FangStyle.gutter : 0)
    }

    /// „Länge 52 cm, Schonmaß 26 cm“
    static func spoken(_ info: LengthInfo, minSize: Double) -> String {
        let known = info.best ?? 0
        let text = info.span.map { T("measure.span", CatchTable.cmText(lengthCm: $0.lowerBound, measured: true), CatchInsights.cm($0.upperBound)) }
            ?? CatchInsights.cm(known)
        var parts = [known > 0 ? T("board.a11y.length", text) : T("length.none")]
        if minSize > 0 { parts.append(T("board.a11y.min", CatchInsights.cm(minSize))) }
        return parts.joined(separator: ", ")
    }
}

/// Der Fisch am Lineal, rechts neben seinem Schwanzende die große Zahl: Beim Messen steht sie auf der Längenlinie, beim Schätzen über
/// der Spanne.
struct HangingHero: View {
    let picture: FishPicture
    let info: LengthInfo
    var minSize: Double = 0
    var height: CGFloat = 360
    var numberSize: CGFloat = 72

    var body: some View {
        let label = LengthLabel(info)
        let length = info.best ?? 0
        let end = TapeMath.top(length: length, range: info.span, minSize: minSize)
        // Neben dem Fisch bleiben mindestens 110 Punkte frei für die Zahl.
        let tall = HangMath.height(most: height, ratio: picture.ratio, share: TapeMath.position(length, max: end), widest: 180)
        let scale = tall / CGFloat(end)
        let line = CGFloat(info.span?.lowerBound ?? length) * scale
        let left = HangMath.edge(length: length, scale: scale, ratio: picture.ratio) + 10
        let minimum = CGFloat(minSize) * scale
        let isFree = minimum + 12 < line - numberSize * 1.3 || minimum - 12 > line
        HangingFish(picture: picture, info: info, minSize: minSize, top: end, height: tall, namesMinimum: isFree)
            .overlay {
                GeometryReader { geo in
                    BigNumber(number: label.number, unit: T("table.cm"), size: numberSize)
                        .frame(width: max(geo.size.width - FangStyle.gutter - left, 0), height: max(line, 1), alignment: .bottomTrailing)
                        .offset(x: left)
                }
                .accessibilityHidden(true)
            }
    }
}

/// Wo auf der Fangkarte Zahl und „Schonmaß“ stehen, damit keine Linie durch ein Wort läuft. Reine Logik, getestet.
struct CardPlan: Equatable {
    enum Label: Equatable { case none, below, above }

    /// `nil`: Die Zahl steht auf ihrer Linie. Sonst beginnt sie hier, unter allen Linien.
    let numberTop: CGFloat?
    /// Lage der Worte „Schonmaß 26 cm“ zu ihrer Linie. `none`: Die Linie endet am Fisch, weil dort schon die Art steht.
    let label: Label

    /// Art, Herkunft und „Andere Art“ brauchen oben so viel Platz.
    static let head: CGFloat = 96
    /// Höhe der Worte am Schonmaß samt Abstand.
    static let word: CGFloat = 22

    /// `low` und `high`: Lage der Länge (gemessen gleich) oder der Spanne. `minimum`: Lage des Schonmaßes. `number`: Höhe der Zahl.
    /// `head`: Platz für Worte am Anschlag, 0 = dort steht nichts.
    init(low: CGFloat, high: CGFloat, minimum: CGFloat?, number: CGFloat, head: CGFloat = CardPlan.head) {
        let free = low - number >= head ? nil : max(high + 6, head)
        guard let minimum, minimum >= head else {
            (numberTop, label) = (free, .none)
            return
        }
        if minimum > low {
            (numberTop, label) = (max(minimum + Self.word, high + 6), .below)
        } else if low - minimum >= number + Self.word {
            (numberTop, label) = (nil, .below)
        } else if low - minimum >= Self.word {
            (numberTop, label) = (high + 6, .below)
        } else {
            (numberTop, label) = (high + 6, minimum - Self.word >= head ? .above : .none)
        }
    }
}

/// Maße einer Fangkarte: Lineal, Fisch und die Lage der Linien. Reine Rechnung.
struct CardLayout {
    /// Übliche Höhe des Lineals auf der Fangkarte.
    static let standard: CGFloat = 270

    /// Schriftgröße der Zahl.
    static let measured: CGFloat = 64
    static let guessed: CGFloat = 48

    let end: Double
    let tall: CGFloat
    /// Rechte Kante des Fischs.
    let edge: CGFloat
    let low: CGFloat
    let high: CGFloat
    let minimum: CGFloat?
    let numberSize: CGFloat
    let plan: CardPlan

    init(picture: FishPicture, info: LengthInfo, minSize: Double, height: CGFloat) {
        let length = info.best ?? 0
        let top = TapeMath.top(length: length, range: info.span, minSize: minSize)
        // Höchstens so breit, dass die Worte daneben auch auf dem kleinsten iPhone Platz haben.
        let ruler = HangMath.height(most: height, ratio: picture.ratio, share: TapeMath.position(length, max: top), widest: 140)
        let scale = ruler / CGFloat(top)
        let start = HangMath.zero + CGFloat(info.span?.lowerBound ?? length) * scale
        let stop = HangMath.zero + CGFloat(info.span?.upperBound ?? length) * scale
        let line: CGFloat? = minSize > 0 ? HangMath.zero + CGFloat(minSize) * scale : nil
        let size: CGFloat = info.span == nil ? Self.measured : Self.guessed
        end = top
        tall = ruler
        edge = HangMath.edge(length: length, scale: scale, ratio: picture.ratio)
        low = start
        high = stop
        minimum = line
        numberSize = size
        plan = CardPlan(low: start, high: stop, minimum: line, number: size + 4)
    }
}

/// Der Fisch am Lineal, rechts daneben oben die Art, unten Länge, woher sie kommt und „Nachmessen“: Fangkarte, Fang im Fangbuch, Bezahlseite.
struct HangingCard<Head: View>: View {
    let picture: FishPicture
    let info: LengthInfo
    var minSize: Double = 0
    var height: CGFloat = CardLayout.standard
    /// Woher die Länge kommt.
    let note: String
    /// Weg zum Nachmessen, `nil` = keiner.
    var action: (() -> Void)? = nil
    /// Der Weg liegt auf der Zahl selbst, ein kleines Lineal daneben zeigt es an; sonst steht darunter ein Knopf.
    var tapsNumber = false
    @ViewBuilder let head: Head

    var body: some View {
        let layout = CardLayout(picture: picture, info: info, minSize: minSize, height: height)
        let left = max(layout.edge + 14, 170)
        ZStack(alignment: .topLeading) {
            HangingFish(picture: picture, info: info, minSize: minSize, top: layout.end, height: layout.tall,
                        isShort: layout.high < CardPlan.head, fullMinimum: layout.plan.label != .none)
            head
                .padding(.top, 8)
                .padding(.leading, left)
                .padding(.trailing, FangStyle.gutter)
            minimumLabel(layout).allowsHitTesting(false)
            words(layout)
                .padding(.leading, left)
                .padding(.trailing, FangStyle.gutter)
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .fixedSize(horizontal: false, vertical: true)
        // Neben dem Fisch ist der Platz fest. Ab den Bedienungshilfen-Größen stehen die Worte darunter und wachsen voll mit.
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    @ViewBuilder private func minimumLabel(_ layout: CardLayout) -> some View {
        if let line = layout.minimum, layout.plan.label != .none {
            let text = Text(T("board.a11y.min", CatchInsights.cm(minSize).glued))
                .font(FangStyle.font(13, .semibold))
                .foregroundStyle(TapeMath.isBelow(info, minSize: minSize) ? FangStyle.bad : FangStyle.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.trailing, FangStyle.gutter)
                .padding(.leading, layout.edge + 14)
                // Steht schon in der Ansage des Fischs.
                .accessibilityHidden(true)
            if layout.plan.label == .below {
                text.padding(.top, line + 3)
            } else {
                text.frame(height: max(line - 3, 1), alignment: .bottom)
            }
        }
    }

    @ViewBuilder private func words(_ layout: CardLayout) -> some View {
        if let top = layout.plan.numberTop {
            VStack(alignment: .leading, spacing: 0) {
                number(layout)
                under(layout)
            }
            .padding(.top, top)
        } else {
            number(layout)
                .frame(maxWidth: .infinity, alignment: .leading)
                // Unter der Grundlinie lässt die Schrift Platz, die Zahl soll aber auf ihrer Linie stehen.
                .offset(y: layout.numberSize * 0.14)
                .frame(height: max(layout.low - 2, 1), alignment: .bottomLeading)
            under(layout).padding(.top, layout.high + 5)
        }
    }

    @ViewBuilder private func number(_ layout: CardLayout) -> some View {
        let big = BigNumber(number: LengthLabel(info).number, unit: T("table.cm"), size: layout.numberSize)
        if tapsNumber, let action {
            Button(action: action) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    big
                    Image(systemName: "ruler")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(FangStyle.chartreuse)
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(CatchTable.list(T("result.measure.action"), LengthLabel(info).text, note))
        } else {
            big
        }
    }

    /// Steht „Nachmessen“ als eigener Knopf unter der Zahl?
    private var showsButton: Bool { action != nil && !tapsNumber }

    /// Herkunft und Knopf nebeneinander, sonst untereinander.
    private func under(_ layout: CardLayout) -> some View {
        let origin = Text(note).font(FangStyle.font(15)).foregroundStyle(FangStyle.sub)
        return ViewThatFits(in: .horizontal) {
            HStack(alignment: .center, spacing: 10) {
                origin.lineLimit(1)
                Spacer(minLength: 0)
                if showsButton { button.fixedSize() }
            }
            VStack(alignment: .leading, spacing: 6) {
                origin.fixedSize(horizontal: false, vertical: true)
                if showsButton { button }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Ein richtiger Knopf, denn erst gemessen zählt die Länge.
    @ViewBuilder private var button: some View {
        if let action {
            Button(action: action) {
                Text(T("result.measure.action"))
                    .font(FangStyle.font(15, .semibold))
                    .foregroundStyle(FangStyle.chartreuse)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.horizontal, 16)
                    .frame(minHeight: 44)
                    .background(Capsule().fill(FangStyle.petrolSoft))
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
        }
    }
}

// MARK: - Liegendes Lineal

/// Das liegende Lineal: oben der Strich, darunter Teilstriche und Zahlen, 0 am linken Seitenrand. Nur Bild.
struct LyingScale: View {
    /// Ende in cm.
    let top: Double
    /// Punkte je Zentimeter.
    let scale: CGFloat
    /// Abstand der Zahlen; `nil` = so eng, wie Platz ist.
    var step: Double? = nil
    /// Abstand der Striche; `nil` = jeder Zentimeter, wenn Platz ist.
    var ticks: Double? = nil
    var minSize: Double = 0
    var isBelow = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let copy = self
        let digits = HangingScale.numberSize(large: typeSize.isAccessibilitySize)
        return Canvas { context, size in copy.draw(&context, size, digits: digits) }
            .frame(height: 22 + digits)
            .frame(maxWidth: .infinity)
            .accessibilityHidden(true)
    }

    private func x(_ cm: Double) -> CGFloat { FangStyle.gutter + CGFloat(cm) * scale }

    private func draw(_ context: inout GraphicsContext, _ size: CGSize, digits: CGFloat) {
        context.fill(Path(CGRect(x: 0, y: 0, width: size.width, height: 2)), with: .color(FangStyle.ink))
        let ticks: Double = self.ticks ?? (scale >= 4.5 ? 1 : 5)
        var cm = 0.0
        while cm <= top + 0.001 {
            let tall: CGFloat = cm.truncatingRemainder(dividingBy: 10) == 0 ? 14 : (cm.truncatingRemainder(dividingBy: 5) == 0 ? 10 : 6)
            context.fill(Path(CGRect(x: x(cm) - 0.5, y: 2, width: 1, height: tall)), with: .color(FangStyle.tick))
            cm += ticks
        }
        let numbers = max(step ?? 0, TapeMath.labelStep(scale: scale, room: digits * 2.2))
        let y = 18 + digits / 2
        cm = 0
        while cm <= top + 0.001 {
            if minSize <= 0 || abs(x(cm) - x(minSize)) >= digits * 1.8 {
                let label = Text(cm.whole).font(.system(size: digits).monospacedDigit()).foregroundColor(FangStyle.sub)
                // Jede Zahl steht mittig unter ihrem Strich, nur eine sehr breite rückt vom Bildschirmrand ab.
                let half = digits * 0.32 * CGFloat(cm.whole.count)
                let middle = min(max(x(cm), half), size.width - half)
                context.draw(label, at: CGPoint(x: middle, y: y), anchor: .center)
            }
            cm += numbers
        }
        if minSize > 0, minSize <= top {
            let label = Text(CatchTable.cmText(lengthCm: minSize, measured: true)).font(.system(size: digits, weight: .semibold).monospacedDigit())
                .foregroundColor(isBelow ? FangStyle.bad : FangStyle.ink)
            context.draw(label, at: CGPoint(x: x(minSize), y: y), anchor: .center)
        }
    }
}

/// Maße des liegenden Lineals. Reine Logik, getestet.
enum LyingMath {
    /// Punkte je Zentimeter: volle Breite, bei hohen Fischen weniger. Verkleinert wird der Maßstab, nie das Seitenverhältnis.
    static func scale(width: CGFloat, top: Double, ratio: CGFloat, tallest: CGFloat) -> CGFloat {
        guard top > 0, ratio > 0 else { return 1 }
        let full = max(width - FangStyle.gutter * 2, 1) / CGFloat(top)
        return min(full, tallest / (CGFloat(top) * ratio))
    }
}

/// Ein Fisch liegt am Lineal, das Schonmaß steht als senkrechte Linie darin. Waagerechtes Ziehen ändert die Länge.
struct LyingStage: View {
    let picture: FishPicture
    @Binding var value: Double
    var minSize: Double = 0
    var tallest: CGFloat = 136
    @State private var width: CGFloat = 393
    /// Beim Ziehen bleibt der Maßstab stehen, sonst liefe der Fisch dem Finger davon.
    @State private var heldTop: Double?
    /// Erst die Richtung der ersten Bewegung entscheidet: waagerecht misst, senkrecht rollt die Seite.
    @State private var isSideways: Bool?
    /// Beginn der laufenden Bewegung: Übernimmt das Rollen, endet die alte ohne Meldung.
    @State private var origin: CGPoint?

    /// Luft zwischen Fisch und Lineal.
    private static let air: CGFloat = 10
    private static let word: CGFloat = 24

    var body: some View {
        let info: LengthInfo = value > 0 ? .measured(value) : .unknown
        let top = heldTop ?? TapeMath.top(length: value, minSize: minSize)
        let scale = LyingMath.scale(width: width, top: top, ratio: picture.ratio, tallest: tallest)
        let below = TapeMath.isBelow(info, minSize: minSize)
        // Unabhängig von der Länge gleich hoch, damit beim Ziehen nichts springt.
        let area = CGFloat(top) * scale * picture.ratio
        VStack(spacing: 0) {
            if minSize > 0 { label(scale: scale, below: below) }
            ZStack(alignment: .bottomLeading) {
                if minSize > 0, minSize <= top {
                    Rectangle().fill(below ? FangStyle.bad : FangStyle.ink)
                        .frame(width: 2)
                        .padding(.leading, FangStyle.gutter + CGFloat(minSize) * scale - 1)
                }
                if value > 0 {
                    FishImage(picture: picture, covers: true)
                        .frame(width: CGFloat(value) * scale, height: CGFloat(value) * scale * picture.ratio)
                        .padding(.leading, FangStyle.gutter)
                        .padding(.bottom, Self.air)
                }
            }
            .frame(maxWidth: .infinity, alignment: .bottomLeading)
            .frame(height: area + Self.air, alignment: .bottomLeading)
            LyingScale(top: top, scale: scale, minSize: minSize, isBelow: below)
        }
        .readsWidth($width)
        .contentShape(Rectangle())
        .simultaneousGesture(drag(scale: scale, top: top), including: value > 0 ? .all : .subviews)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(HangingFish.spoken(info, minSize: minSize))
    }

    /// „Schonmaß 50 cm“ über der Linie, nie über den Seitenrand hinaus.
    private func label(scale: CGFloat, below: Bool) -> some View {
        let line = FangStyle.gutter + CGFloat(minSize) * scale
        let isRight = line > width / 2
        return Text(T("board.a11y.min", CatchInsights.cm(minSize).glued))
            .font(FangStyle.font(13, .semibold))
            .foregroundStyle(below ? FangStyle.bad : FangStyle.ink)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .padding(.leading, isRight ? FangStyle.gutter : max(line - 60, FangStyle.gutter))
            .padding(.trailing, isRight ? max(width - line - 60, FangStyle.gutter) : FangStyle.gutter)
            .frame(maxWidth: .infinity, minHeight: Self.word, alignment: isRight ? .trailing : .leading)
    }

    private func drag(scale: CGFloat, top: Double) -> some Gesture {
        DragGesture(minimumDistance: 8)
            .onChanged { move in
                if origin != move.startLocation {
                    origin = move.startLocation
                    heldTop = nil
                    isSideways = abs(move.translation.width) > abs(move.translation.height)
                }
                guard isSideways == true else { return }
                if heldTop == nil { heldTop = top }
                let full = heldTop ?? top
                let new = TapeMath.value(at: Double((move.location.x - FangStyle.gutter) / (CGFloat(full) * scale)), top: full)
                guard new != value else { return }
                if TapeMath.crosses(from: value, to: new, minSize: minSize) {
                    Haptics.tap()
                } else if Int(new) != Int(value) {
                    Haptics.tick()
                }
                value = new
            }
            .onEnded { _ in
                origin = nil
                isSideways = nil
                withAnimation(.easeOut(duration: 0.2)) { heldTop = nil }
            }
    }
}

extension View {
    /// Merkt sich die Breite dieser Ansicht.
    func readsWidth(_ width: Binding<CGFloat>) -> some View {
        background {
            GeometryReader { geo in
                Color.clear
                    .onAppear { width.wrappedValue = geo.size.width }
                    .onChange(of: geo.size.width) { _, new in width.wrappedValue = new }
            }
        }
    }
}

// MARK: - Mehrere Fische

/// Ein Fisch in einer Reihe: Bild, Länge, wofür er steht und zwei Zeilen darunter.
struct ShelfItem: Identifiable {
    let id: String
    let picture: FishPicture
    let info: LengthInfo
    /// Steht groß über dem Fisch.
    let name: String
    let count: String
    let detail: String
    let spoken: String
}

/// Fische im selben Maßstab, höchstens zwei je Anschlag. Groß darüber steht, wofür der Fisch steht (das Gewässer), darunter leise die
/// Zahl der Fänge und der längste. Antippen von Name oder Fisch öffnet es.
struct HangingShelves: View {
    let items: [ShelfItem]
    let onOpen: (String) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var width: CGFloat = 393

    private static let least: CGFloat = 120
    private static let spacing: CGFloat = 16

    var body: some View {
        let large = typeSize.isAccessibilitySize
        let lengths = items.map { CGFloat($0.info.best ?? 0) }
        let scale = min(3.4, 300 / max(lengths.max() ?? 0, 1))
        let fish = zip(items, lengths).map { $0.picture.ratio * $1 * scale }
        let room = width - HangMath.fish - FangStyle.gutter
        let rows = HangMath.shelves(fish, room: room, least: Self.least, spacing: Self.spacing, most: large ? 1 : 2)
        VStack(alignment: .leading, spacing: 32) {
            ForEach(rows, id: \.lowerBound) { range in shelf(range, fish: fish, scale: scale, room: room) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .readsWidth($width)
    }

    private func shelf(_ range: Range<Int>, fish: [CGFloat], scale: CGFloat, room: CGFloat) -> some View {
        let longest = range.map { items[$0].info.best ?? 0 }.max() ?? 0
        let widths = columns(range, fish: fish, room: room)
        return VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .bottom, spacing: Self.spacing) {
                ForEach(range, id: \.self) { index in
                    name(items[index]).frame(width: widths[index - range.lowerBound], alignment: .leading)
                }
            }
            .padding(.leading, HangMath.fish)
            ZStack(alignment: .topLeading) {
                HangingScale(top: HangMath.shelfTop(longest), scale: scale, marks: range.map { items[$0].info.best ?? 0 })
                HStack(alignment: .top, spacing: Self.spacing) {
                    ForEach(range, id: \.self) { index in
                        column(items[index], longest: longest, scale: scale)
                            .frame(width: widths[index - range.lowerBound], alignment: .leading)
                    }
                }
                .padding(.leading, HangMath.fish)
                .padding(.top, HangMath.zero)
            }
        }
    }

    /// Der freie Platz einer Reihe verteilt sich gleichmäßig auf ihre Spalten.
    private func columns(_ range: Range<Int>, fish: [CGFloat], room: CGFloat) -> [CGFloat] {
        let base = range.map { max(fish[$0], Self.least) }
        let gaps = Self.spacing * CGFloat(range.count - 1)
        let used = base.reduce(0, +) + gaps
        let extra = max(room - used, 0) / CGFloat(range.count)
        return base.map { $0 + extra }
    }

    private func name(_ item: ShelfItem) -> some View {
        Button { onOpen(item.id) } label: {
            Text(item.name)
                .font(FangStyle.font(24, .semibold))
                .foregroundStyle(FangStyle.ink)
                .wholeWords(item.name)
                .multilineTextAlignment(.leading)
                .padding(.bottom, 7)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .bottomLeading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(item.spoken)
    }

    /// Der Fisch und seine Worte; vorgelesen wird alles schon beim Namen.
    private func column(_ item: ShelfItem, longest: Double, scale: CGFloat) -> some View {
        Button { onOpen(item.id) } label: {
            VStack(alignment: .leading, spacing: HangMath.air) {
                HungFish(picture: item.picture, length: CGFloat(item.info.best ?? 0) * scale)
                    .frame(height: CGFloat(longest) * scale, alignment: .top)
                VStack(alignment: .leading, spacing: 1) {
                    Text(item.count)
                        .font(FangStyle.font(17))
                        .foregroundStyle(FangStyle.ink)
                    Text(item.detail)
                        .font(FangStyle.font(13))
                        .foregroundStyle(FangStyle.sub)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHidden(true)
    }
}

// MARK: - Große Zahl

/// Große leichte Zahl mit Einheit. Optisch 4 pt nach links gerückt, damit sie auf dem Rand steht.
struct BigNumber: View {
    let number: String
    let unit: String
    var size: CGFloat = 76
    var tint: Color = FangStyle.ink

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 3) {
            Text(number)
                .font(FangStyle.font(size, .light))
                .tracking(-size * 0.034)
                .monospacedDigit()
                .contentTransition(.numericText())
            if !unit.isEmpty {
                Text(unit)
                    .font(FangStyle.font(size < 60 ? 15 : 22))
                    .foregroundStyle(tint == FangStyle.ink ? FangStyle.sub : tint)
            }
        }
        .foregroundStyle(tint)
        .lineLimit(1)
        .minimumScaleFactor(0.4)
        .padding(.leading, -4)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Länge einstellen

/// Länge eintragen: Minus, große Zahl, Plus. Die Zahl lässt sich antippen und tippen.
struct LengthEntry: View {
    @Binding var value: Double
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var text = ""
    @FocusState private var focused: Bool

    /// „63,5“ oder „63.5“; leer, null und Unsinn sind `nil`.
    static func parse(_ text: String) -> Double? {
        let clean = text.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: ",", with: ".")
        guard let number = Double(clean), number.isFinite, number > 0 else { return nil }
        return min(number, 250)
    }

    static func format(_ value: Double) -> String {
        guard value > 0 else { return "" }
        return value.formatted(.number.precision(.fractionLength(0...1)).grouping(.never).locale(FangLanguage.locale))
    }

    /// Ein halber Zentimeter mehr oder weniger, zwischen 0,5 und 250 cm (reine Logik, getestet).
    static func stepped(_ value: Double, up: Bool) -> Double {
        let rounded = (value * 2).rounded() / 2
        return min(max(rounded + (up ? 0.5 : -0.5), 0.5), 250)
    }

    var body: some View {
        HStack(spacing: 8) {
            stepButton("minus", up: false)
            Spacer(minLength: 0)
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                TextField("–", text: $text)
                    .keyboardType(.decimalPad)
                    .focused($focused)
                    // „152,5“ ist breiter als „52“: kleiner, damit Minus und Plus am Seitenrand bleiben.
                    .font(FangStyle.font(text.count > 3 ? 60 : (typeSize.isAccessibilitySize ? 76 : 88), .light))
                    .monospacedDigit()
                    .multilineTextAlignment(.center)
                    .fixedSize()
                    .accessibilityLabel(T("measure.title"))
                Text(T("table.cm"))
                    .font(FangStyle.font(typeSize.isAccessibilitySize ? 17 : 22))
                    .foregroundStyle(FangStyle.sub)
                    .fixedSize()
            }
            .foregroundStyle(FangStyle.ink)
            .contentShape(Rectangle())
            .onTapGesture { focused = true }
            Spacer(minLength: 0)
            stepButton("plus", up: true)
        }
        .frame(minHeight: 88)
        .onAppear { text = Self.format(value) }
        .onChange(of: text) { _, new in
            guard focused else { return }
            let parsed = Self.parse(new) ?? 0
            if parsed != value { value = parsed }
        }
        .onChange(of: value) { _, new in
            if (Self.parse(text) ?? 0) != new { text = Self.format(new) }
        }
        .onChange(of: focused) { _, now in
            if !now { text = Self.format(value) }
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                if focused {
                    Spacer()
                    Button(T("water.at.done")) { focused = false }
                }
            }
        }
    }

    /// Plus und Minus wirken erst, wenn eine Zahl dasteht: Aus dem leeren Feld wird nie durch Tippen auf Plus ein Messwert.
    private func stepButton(_ symbol: String, up: Bool) -> some View {
        Button {
            Haptics.tick()
            value = Self.stepped(value, up: up)
        } label: {
            Image(systemName: symbol)
                .font(.system(size: 22, weight: .medium))
                .foregroundStyle(FangStyle.chartreuse)
                .frame(width: 56, height: 56)
                .background(Circle().fill(FangStyle.petrolSoft))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .buttonRepeatBehavior(.enabled)
        .disabled(value <= 0)
        .opacity(value > 0 ? 1 : 0.4)
        .accessibilityLabel(T(up ? "measure.more" : "measure.less"))
    }
}
