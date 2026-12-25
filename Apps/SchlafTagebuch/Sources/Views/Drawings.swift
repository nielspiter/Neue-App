import SwiftUI
import PhotoCore

// Ein Zeichen in der ganzen App: eine Sonne auf einem Horizont. Abends sinkt sie bei „Gute Nacht“, morgens steigt sie mit dem Ton, danach
// zeigt ihre Höhe das Gefühl. Ringe = der Ton: grau noch nicht gestellt, Bernstein gestellt oder klingend. Voller Punkt = ins Bett.

/// Sonne über dem Horizont: ein Kreis, unten waagrecht abgeschnitten. `visible` = sichtbarer Anteil der Höhe, 0…1.
struct SunShape: Shape {
    var visible: Double

    var animatableData: Double {
        get { visible }
        set { visible = newValue }
    }

    /// Sichtbarer Anteil je Gefühl (0 = keine Angabe).
    static let steps: [Double] = [0, 0.14, 0.30, 0.54, 0.78, 1]

    /// Auch Zwischenwerte (Mittel mehrerer Nächte).
    static func visible(_ feeling: Double) -> Double {
        let value = min(5, max(0, feeling))
        let low = Int(value.rounded(.down))
        guard low < 5 else { return 1 }
        return steps[low] + (steps[low + 1] - steps[low]) * (value - Double(low))
    }

    /// Kreis am unteren Rand der Fläche, Radius = halbe Breite.
    func path(in rect: CGRect) -> Path {
        let share = CGFloat(min(1, max(0, visible)))
        let radius = rect.width / 2
        guard share > 0.005, radius > 0 else { return Path() }
        // Abstand vom Horizont bis zur Mitte; negativ = Mitte liegt darunter.
        let lift = 2 * radius * share - radius
        let center = CGPoint(x: rect.midX, y: rect.maxY - lift)
        if share > 0.995 {
            return Path(ellipseIn: CGRect(x: rect.minX, y: center.y - radius, width: radius * 2, height: radius * 2))
        }
        let edge = Double(asin(lift / radius))
        var path = Path()
        // Vom linken Schnittpunkt über den Scheitel zum rechten.
        path.addRelativeArc(center: center, radius: radius, startAngle: .radians(Double.pi - edge),
                            delta: .radians(Double.pi + 2 * edge))
        path.closeSubpath()
        return path
    }
}

/// Die gezeichnete Sonne: `SunShape` mit senkrechtem Verlauf, der mit ihr sinkt und steigt. Ganz oben schwebt sie leicht über dem Horizont.
struct SunDisc: View {
    var visible: Double
    let radius: CGFloat
    /// `nil` = Sonnenfarbe; sonst eine ruhige Farbe (Beispiel, gesperrt).
    var tint: Color?
    /// Eigener Farbton oben (nachts); `nil` = wie immer.
    var top: Color?

    private var gradient: LinearGradient {
        let hidden = CGFloat(1 - min(1, max(0, visible)))
        return LinearGradient(stops: [.init(color: top ?? Palette.sunTop, location: 0),
                                      .init(color: Palette.accent, location: 0.55),
                                      .init(color: Palette.sunBottom, location: 1)],
                              startPoint: UnitPoint(x: 0.5, y: hidden), endPoint: UnitPoint(x: 0.5, y: hidden + 1))
    }

    var body: some View {
        Group {
            if let tint { SunShape(visible: visible).fill(tint) } else { SunShape(visible: visible).fill(gradient) }
        }
        .frame(width: radius * 2, height: radius * 2)
        .offset(y: visible > 0.995 ? -radius * 0.16 : 0)
    }
}

/// Ein Wort mittig im sichtbaren Teil einer Sonne, so breit, wie sie dort ist.
struct SunWord: View {
    let text: String
    let visible: Double
    let radius: CGFloat
    let size: CGFloat

    static func width(visible: Double, radius: CGFloat) -> CGFloat {
        let hidden = CGFloat(1 - min(1, max(0, visible)))
        return 2 * radius * (1 - hidden * hidden).squareRoot() * 0.86
    }

    var body: some View {
        Text(text).font(.system(size: size, weight: .semibold)).foregroundStyle(Palette.onAccent)
            .lineLimit(1).minimumScaleFactor(0.4)
            .frame(width: Self.width(visible: visible, radius: radius), height: 2 * radius * CGFloat(visible))
    }
}

/// Ein Tonring um die Sonne; `lift` = Höhe ihrer Mitte über dem unteren Rand.
struct ToneRing: Shape {
    var radius: CGFloat
    var lift: CGFloat

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(radius, lift) }
        set {
            radius = newValue.first
            lift = newValue.second
        }
    }

    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.maxY - lift)
        return Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
    }
}

/// Die Tonringe um eine Sonne; der untere Rand der Fläche ist der Horizont.
struct ToneRings: View {
    /// Klingende Ringe, 0…5; die übrigen sind unsichtbar, damit sie weich dazukommen.
    let count: Int
    let radius: CGFloat
    let lift: CGFloat
    let scale: CGFloat
    var color: Color = Palette.accent

    var body: some View {
        ZStack {
            ForEach(0..<SunScene.ringSteps.count, id: \.self) { index in
                let step = SunScene.ringSteps[index]
                ToneRing(radius: radius + step.gap * scale, lift: lift)
                    .stroke(color, lineWidth: step.width * scale)
                    .opacity(index < count ? 1 : 0)
            }
        }
        .accessibilityHidden(true)
    }
}

/// Das große Bild: Sonne, Tonringe und Schein auf einem Horizont von Rand zu Rand. Unten schließt die Fläche mit dem Horizont ab.
struct SunScene: View {
    /// Sichtbarer Anteil der Sonne, 0…1.
    var visible: Double
    let radius: CGFloat
    /// Zahl der klingenden Ringe, 0…5.
    var rings = 0
    /// Größe der Ringe gegenüber Radius 84; `nil` = nach der Sonne.
    var ringScale: CGFloat?
    var ringColor: Color = Palette.accent
    /// Schein hinter der Sonne, 0…1 (nur auf Schwarz).
    var glow = 0.0
    var top: Color?
    var line: Color = Palette.skyline
    var height: CGFloat

    /// Abstand vom Sonnenrand und Dicke je Ring, bei Radius 84.
    static let ringSteps: [(gap: CGFloat, width: CGFloat)] = [(22, 13), (48, 10), (71.5, 7), (91.5, 4.5), (107.5, 2.5)]

    /// Klingende Ringe: je lauter, desto mehr, beim ersten leisen Ton schon einer.
    static func rings(share: Double) -> Int { min(5, max(1, Int((5 * share).rounded(.up)))) }

    /// Ringe eines gestellten Weckers: je vier Minuten sanfter Anstieg einer, ohne Anstieg keiner.
    static func rings(window: Int) -> Int { window > 0 ? min(5, Int((Double(window) / 4).rounded(.up))) : 0 }

    /// Sichtbarer Anteil beim Klingeln; beim ersten leisen Ton schon ein schmaler Rand.
    static func risen(share: Double) -> Double { min(1, max(0.12, share)) }

    var body: some View {
        let lift = 2 * radius * CGFloat(visible) - radius
        let scale = ringScale ?? min(1, radius / 74)
        // Alles als Überlagerung: Die Fläche bleibt genau so groß wie gewünscht, auch wenn Sonne oder Schein größer sind.
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .overlay(alignment: .bottom) { if glow > 0 { shine } }
            .overlay { ToneRings(count: rings, radius: radius, lift: lift, scale: scale, color: ringColor) }
            .overlay(alignment: .bottom) { SunDisc(visible: visible, radius: radius, top: top) }
            .clipped()
        .overlay(alignment: .bottom) { Rectangle().fill(line).frame(height: 2) }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }

    private var shine: some View {
        EllipticalGradient(stops: [.init(color: Palette.accent.opacity(glow), location: 0),
                                   .init(color: Palette.accent.opacity(glow * 0.3), location: 0.45),
                                   .init(color: Palette.accent.opacity(glow * 0.07), location: 0.75),
                                   .init(color: Palette.accent.opacity(0), location: 1)],
                           center: .center, startRadiusFraction: 0, endRadiusFraction: 0.5)
            .frame(width: radius * 3.4, height: radius * 2.17)
            .offset(y: radius * 1.16)
    }
}

/// Gefühl am Morgen als Sonne: je höher, desto besser. Ohne Angabe bleibt nur der Horizont.
struct SunMark: View {
    let feeling: Double
    var radius: CGFloat = 11
    /// `nil` = Sonnenfarbe.
    var tint: Color?
    /// `nil` = der Horizont wird außerhalb gezeichnet.
    var horizon: Color? = Palette.horizon
    var width: CGFloat?

    init(_ feeling: Int, radius: CGFloat = 11, tint: Color? = nil, horizon: Color? = Palette.horizon, width: CGFloat? = nil) {
        self.init(average: Double(feeling), radius: radius, tint: tint, horizon: horizon, width: width)
    }

    init(average: Double, radius: CGFloat = 11, tint: Color? = nil, horizon: Color? = Palette.horizon, width: CGFloat? = nil) {
        feeling = average
        self.radius = radius
        self.tint = tint
        self.horizon = horizon
        self.width = width
    }

    var body: some View {
        VStack(spacing: 0) {
            SunDisc(visible: SunShape.visible(feeling), radius: radius, tint: tint)
            if let horizon { Capsule().fill(horizon).frame(width: width ?? radius * 2.8, height: 1.5) }
        }
        .frame(width: width ?? radius * 2.8)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Feeling.title(Int(feeling.rounded())))
    }
}

/// Eine Nacht waagrecht: Punkt = ins Bett, Linie = Zeit im Bett, am Ende die Sonne des Morgens.
struct NightLine: View {
    let start: Double
    let end: Double
    let feeling: Int
    /// Gemeinsame Zeitachse aller Zeilen, Stunden ab 18:00.
    let axis: ClosedRange<Double>
    var radius: CGFloat = 10
    /// Gerade gespeichert: Die Linie wächst, dann geht die Sonne auf.
    var grows = false
    /// Blasses Beispiel auf leeren Seiten.
    var isExample = false
    @State private var grown = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// 22 bis 9 Uhr, bei Schichtarbeit so weit wie nötig.
    static func axis(_ spans: [BedSpan]) -> ClosedRange<Double> {
        let low = min(4, (spans.map(\.start).min() ?? 4).rounded(.down))
        let high = max(15, (spans.map(\.end).max() ?? 15).rounded(.up))
        return low...high
    }

    private var isDrawn: Bool { !grows || grown }

    var body: some View {
        GeometryReader { proxy in
            let base = proxy.size.height - 5
            let room = max(1, proxy.size.width - 10 - radius * 2)
            let hours = axis.upperBound - axis.lowerBound
            let from = 5 + room * CGFloat((start - axis.lowerBound) / hours)
            let to = max(from + 4, 5 + room * CGFloat((end - axis.lowerBound) / hours))
            // Die Linie endet mit der Nacht; die Sonne steht genau auf der Aufstehzeit.
            let length = isDrawn ? to - from : 1
            let ink = isExample ? Palette.quiet : Palette.ink
            // Die ganze Zeitachse: Ohne sie hinge die Sonne in der Luft.
            Capsule().fill(Palette.line)
                .frame(width: proxy.size.width - 10, height: 2)
                .offset(x: 5, y: base - 1)
            Capsule().fill(ink)
                .frame(width: length, height: 2.5)
                .offset(x: from, y: base - 1.25)
            Circle().fill(ink)
                .frame(width: 9, height: 9)
                .offset(x: from - 4.5, y: base - 4.5)
            SunDisc(visible: isDrawn ? SunShape.visible(Double(feeling)) : 0, radius: radius, tint: isExample ? Palette.quiet : nil)
                .offset(x: to - radius, y: base - 1 - radius * 2)
        }
        .frame(height: radius * 2 + 10)
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
        .onAppear {
            guard grows, !grown else { return }
            if reduceMotion { grown = true } else { withAnimation(.easeOut(duration: 0.5).delay(0.25)) { grown = true } }
        }
    }
}

/// Eine Sonne im Verlauf: eine Nacht oder der Schnitt eines Monats.
struct SunItem: Identifiable, Equatable {
    let id: Date
    let feeling: Double
    /// „Fr/Sa“ oder der Monat.
    let label: String
    /// „23:12“ oder leer.
    let detail: String
    let spoken: String
    /// Tag des Aufstehens.
    let day: Date
    var isPale = false
}

/// Sonnen einzelner Nächte oder ganzer Monate auf Horizonten von Rand zu Rand, mit Wort und Uhrzeit.
struct SunRows: View {
    let items: [SunItem]
    var isExample = false
    @Environment(\.dynamicTypeSize) private var typeSize

    static func rows(_ items: [SunItem], columns: Int) -> [[SunItem]] {
        stride(from: 0, to: items.count, by: max(1, columns)).map { Array(items[$0..<min($0 + max(1, columns), items.count)]) }
    }

    private var isBig: Bool { typeSize.isAccessibilitySize }
    private var columns: Int { isBig ? 2 : 4 }
    private let radius: CGFloat = 36

    var body: some View {
        let rows = Self.rows(items, columns: columns)
        VStack(alignment: .leading, spacing: 18) {
            ForEach(rows.indices, id: \.self) { index in row(rows[index]) }
        }
        .environment(\.layoutDirection, .leftToRight)
    }

    private func row(_ items: [SunItem]) -> some View {
        VStack(spacing: 8) {
            HStack(alignment: .bottom, spacing: 0) {
                ForEach(items) { item in
                    SunMark(average: item.feeling, radius: radius, tint: isExample || item.isPale ? Palette.quiet : nil, horizon: nil, width: radius * 2)
                        .frame(maxWidth: .infinity)
                }
                gaps(items.count)
            }
            .overlay(alignment: .bottom) { Capsule().fill(Palette.skyline).frame(height: 2).offset(y: 0.5) }
            .accessibilityHidden(true)
            HStack(alignment: .top, spacing: 0) {
                ForEach(items) { item in
                    words(item).frame(maxWidth: .infinity)
                }
                gaps(items.count)
            }
        }
    }

    /// Leere Plätze, damit jede Reihe dieselben Spalten hat.
    private func gaps(_ used: Int) -> some View {
        ForEach(0..<max(0, columns - used), id: \.self) { _ in Color.clear.frame(maxWidth: .infinity).frame(height: 1) }
    }

    private func words(_ item: SunItem) -> some View {
        VStack(spacing: 1) {
            Text(Feeling.title(Int(item.feeling.rounded()))).font(Typo.scaled(16, weight: .semibold, limit: 26)).foregroundStyle(Palette.ink)
                .padding(.bottom, 1)
            Text(item.label)
            if !item.detail.isEmpty { Text(item.detail).monospacedDigit() }
        }
        .font(Typo.scaled(14, weight: .regular, limit: 24)).foregroundStyle(Palette.muted)
        .lineLimit(1).minimumScaleFactor(0.6)
        .padding(.horizontal, 2)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(item.label)
        .accessibilityValue(item.spoken)
    }
}

/// Noch keine Nacht: drei blasse Zeilen zeigen, wie das Tagebuch aussehen wird, und heißen auch Beispiel.
struct ExampleNights: View {
    private struct Line: Identifiable {
        let span: BedSpan
        let feeling: Int
        var id: Date { span.id }
    }

    private var lines: [Line] {
        let nights = PlusPreview.example(days: 3, step: 1).sorted { $0.bedtime < $1.bedtime }
        return zip(BedSpan.nights(nights, short: true), nights).map { Line(span: $0, feeling: $1.feeling) }.reversed()
    }

    var body: some View {
        let lines = self.lines
        let axis = NightLine.axis(lines.map(\.span))
        VStack(alignment: .leading, spacing: 0) {
            ForEach(lines) { line in
                HStack(spacing: 14) {
                    Text(line.span.label).frame(width: 40, alignment: .leading)
                    NightLine(start: line.span.start, end: line.span.end, feeling: line.feeling, axis: axis, isExample: true)
                    Text(SleepMath.durationText(line.span.length)).monospacedDigit().fixedSize()
                }
                .font(Typo.scaled(15, weight: .regular, limit: 20))
                .lineLimit(1).minimumScaleFactor(0.7)
                .foregroundStyle(Palette.horizon)
                .frame(minHeight: 66)
                .overlay(alignment: .top) { Hairline() }
                .accessibilityHidden(true)
            }
            Hairline()
            Text(T("preview.example")).font(Typo.text(15)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)
        }
    }
}

/// So klingelt der Wecker, Schritt für Schritt: zu jeder Uhrzeit die Sonne und die Tonringe, die der Nachtbildschirm dann zeigt. Je höher die
/// Sonne und je mehr Ringe, desto lauter. Ohne sanften Anstieg nur ein Bild: sofort laut.
struct LoudSteps: View {
    /// Weckzeit in Minuten ab Mitternacht.
    let alarm: Int
    /// Minuten, die der Ton lauter wird.
    let window: Int
    @Environment(\.dynamicTypeSize) private var typeSize

    struct Step: Identifiable, Equatable {
        /// Minuten vor der Weckzeit.
        let before: Int
        /// Anteil des Anstiegs, 0…1.
        let share: Double
        var id: Int { before }
    }

    /// Fünf Zeitpunkte in gleichen Abständen auf ganzen Minuten; bei sehr kurzem Anstieg entsprechend weniger.
    static func steps(window: Int) -> [Step] {
        guard window > 0 else { return [Step(before: 0, share: 1)] }
        var result: [Step] = []
        for index in 0...4 {
            let before = window - Int((Double(window * index) / 4).rounded())
            if result.last?.before != before { result.append(Step(before: before, share: 1 - Double(before) / Double(window))) }
        }
        return result
    }

    private static let radius: CGFloat = 14
    private static let ringScale: CGFloat = 0.17
    /// Platz für die volle Sonne mit allen Ringen.
    static let height: CGFloat = radius * 2 + 110 * ringScale

    private func clock(_ before: Int) -> String { SleepMath.clockLabel(minutesOfDay: alarm - before) }
    private var quiet: String { T("window.quiet", clock(window)) }
    private var loud: String { T("window.loud", clock(0)) }

    var body: some View {
        let steps = Self.steps(window: window)
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 0) {
                ForEach(steps) { step in
                    SunScene(visible: SunScene.risen(share: step.share), radius: Self.radius, rings: SunScene.rings(share: step.share),
                             ringScale: Self.ringScale, height: Self.height)
                }
            }
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 4) {
                    if window > 0 { Text(quiet) }
                    Text(loud)
                }
                .font(Typo.text(17, bold: true)).monospacedDigit().foregroundStyle(Palette.ink)
            } else {
                HStack(alignment: .top, spacing: 0) {
                    ForEach(steps) { step in label(step).frame(maxWidth: .infinity) }
                }
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(window > 0 ? quiet + ", " + loud : loud)
    }

    /// Anfang und Ende kräftig, mit Wort; dazwischen nur die Uhrzeit.
    private func label(_ step: Step) -> some View {
        let isLoud = step.before == 0, isQuiet = step.before == window && window > 0
        let isEnd = isLoud || isQuiet
        return VStack(spacing: 0) {
            Text(clock(step.before)).font(Typo.scaled(15, weight: isEnd ? .semibold : .regular, limit: 18)).monospacedDigit()
                .foregroundStyle(isEnd ? Palette.ink : Palette.muted)
            if isEnd {
                Text(T(isLoud ? "facts.loud" : "facts.quiet")).font(Typo.scaled(15, weight: .regular, limit: 18)).foregroundStyle(Palette.muted)
            }
        }
        .lineLimit(1).minimumScaleFactor(0.6)
        .padding(.horizontal, 2)
    }
}

/// Die mittlere Nacht als Linie: Punkt = Zubettgehzeit, Länge = Zeit im Bett, die Höhe der Sonne = Gefühl am Morgen.
struct AverageNight: View {
    let bed: String
    /// „± 35 Min“
    let spread: String?
    let length: String
    let feeling: Double?
    private static let radius: CGFloat = 30

    var body: some View {
        VStack(spacing: 8) {
            line
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 1) {
                    HStack(alignment: .firstTextBaseline, spacing: 7) {
                        Text(bed).font(Typo.text(17, bold: true)).monospacedDigit()
                        if let spread { note(spread) }
                    }
                    note(T("trend.bedtime"))
                }
                .accessibilityElement(children: .combine)
                Spacer(minLength: 0)
                if let feeling {
                    VStack(alignment: .trailing, spacing: 1) {
                        Text(Feeling.title(Int(feeling.rounded()))).font(Typo.text(17, bold: true))
                        note(T("trend.feeling"))
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
        .foregroundStyle(Palette.ink)
        .lineLimit(1).minimumScaleFactor(0.6)
        .environment(\.layoutDirection, .leftToRight)
    }

    private var line: some View {
        ZStack(alignment: .bottomLeading) {
            HStack(alignment: .bottom, spacing: 8) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(length).font(Typo.title(21)).monospacedDigit()
                    note(T("trend.inbed"))
                }
                .padding(.leading, 26).padding(.bottom, 12)
                .accessibilityElement(children: .combine)
                Spacer(minLength: 0)
                if let feeling { SunDisc(visible: SunShape.visible(feeling), radius: Self.radius).accessibilityHidden(true) }
            }
            .padding(.bottom, 7)
            Capsule().fill(Palette.ink).frame(height: 2).padding(.bottom, 6)
            Circle().fill(Palette.ink).frame(width: 14, height: 14)
        }
    }

    private func note(_ text: String) -> some View {
        Text(text).font(Typo.text(15)).monospacedDigit().foregroundStyle(Palette.muted)
    }
}

/// „Ich“: die Nächte, die im Protokoll stehen, als Sonnen auf einer Linie. Man sieht, was man teilt, bevor man es öffnet.
struct ProtocolSuns: View {
    let nights: [NightFacts]
    private static let radius: CGFloat = 10.5

    private func day(_ night: NightFacts) -> String { (night.wakeTime ?? night.bedtime).local(.dateTime.day().month(.abbreviated)) }

    var body: some View {
        VStack(spacing: 6) {
            HStack(alignment: .bottom, spacing: 0) {
                ForEach(nights, id: \.bedtime) { night in
                    SunMark(night.feeling, radius: Self.radius, horizon: nil, width: Self.radius * 2).frame(maxWidth: .infinity)
                }
                // Gleiche Plätze, auch wenn es noch keine 14 Nächte sind.
                ForEach(0..<max(0, SleepProtocol.nightsCount - nights.count), id: \.self) { _ in
                    Color.clear.frame(height: 1).frame(maxWidth: .infinity)
                }
            }
            .frame(minHeight: Self.radius * 2.4, alignment: .bottom)
            .overlay(alignment: .bottom) { Capsule().fill(Palette.skyline).frame(height: 2).offset(y: 0.5) }
            HStack {
                if let first = nights.first { Text(day(first)) }
                Spacer(minLength: 8)
                if nights.count > 1, let last = nights.last { Text(day(last)) }
            }
            .font(Typo.scaled(13, weight: .regular, limit: 22)).foregroundStyle(Palette.muted)
            .lineLimit(1).minimumScaleFactor(0.6)
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

/// Kleine Sonne, halb über dem Horizont, mit Tonbögen nach links: der Ton, der lauter wird. Mitte der Sonne am rechten Rand minus Radius.
struct ToneSun: View {
    /// Zahl der Bögen, 0…5.
    var arcs = 5
    static let radius: CGFloat = 30
    /// Radius, Dicke und Länge (Grad ab dem Horizont) je Bogen.
    static let steps: [(radius: CGFloat, width: CGFloat, angle: Double)] = [(47, 11, 80), (69, 8.5, 64), (91, 6.5, 50), (113, 4.5, 37), (134, 2.5, 26)]
    static let size = CGSize(width: 168, height: 84)

    var body: some View {
        let center = CGPoint(x: Self.size.width - Self.radius, y: Self.size.height)
        ZStack(alignment: .topLeading) {
            ForEach(0..<min(arcs, Self.steps.count), id: \.self) { index in
                Path { path in
                    path.addRelativeArc(center: center, radius: Self.steps[index].radius, startAngle: .degrees(180),
                                        delta: .degrees(Self.steps[index].angle))
                }
                .stroke(Palette.accent, style: StrokeStyle(lineWidth: Self.steps[index].width, lineCap: .round))
            }
            SunDisc(visible: 0.5, radius: Self.radius).position(x: center.x, y: center.y - Self.radius)
        }
        .frame(width: Self.size.width, height: Self.size.height)
        .clipped()
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

/// Eine Nacht als Linie: Punkt = ins Bett, am Ende die Sonne, mit Bögen, wenn sie für den Wecker steht. Darüber ist links Platz für Text.
struct PlanLine<Note: View>: View {
    var arcs = 3
    @ViewBuilder let note: () -> Note

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            HStack(alignment: .bottom, spacing: 8) {
                note().padding(.leading, 26).padding(.bottom, 14)
                Spacer(minLength: 0)
                // Mit weniger Bögen bleibt mehr Platz für den Text.
                ToneSun(arcs: arcs).frame(width: arcs == 0 ? 60 : 125, alignment: .trailing)
            }
            .padding(.bottom, 7)
            Capsule().fill(Palette.ink).frame(height: 2).padding(.bottom, 6)
            Circle().fill(Palette.ink).frame(width: 14, height: 14)
        }
        .environment(\.layoutDirection, .leftToRight)
    }
}

/// Einstieg: die Nacht als Linie, maßstäblich. Mehr Schlaf heißt längere Linie, der Punkt „ins Bett“ rückt nach links, die Sonne der
/// Weckzeit bleibt stehen.
struct NeedLine: View {
    /// Schlafbedarf und Weckzeit in Minuten.
    let need: Int
    let wake: Int
    static let sun: CGFloat = 56
    /// Bei der längsten Nacht steht der Punkt ganz links.
    static let longest = IntroView.needs.max() ?? 540

    /// Mitte des Punkts; `width` = Breite ohne Seitenränder.
    static func dotX(need: Int, width: CGFloat) -> CGFloat {
        let sunX = width - sun
        return sunX - (sunX - 7) * CGFloat(need) / CGFloat(longest)
    }

    var body: some View {
        GeometryReader { proxy in
            let x = Self.dotX(need: need, width: proxy.size.width)
            ZStack(alignment: .topLeading) {
                Rectangle().fill(Palette.line).frame(width: proxy.size.width + Metrics.side * 2, height: 2)
                    .offset(x: -Metrics.side, y: Self.sun - 1)
                SunDisc(visible: 0.5, radius: Self.sun).offset(x: proxy.size.width - Self.sun * 2, y: -Self.sun)
                Capsule().fill(Palette.ink).frame(width: proxy.size.width - x, height: 3).offset(x: x, y: Self.sun - 1.5)
                Circle().fill(Palette.ink).frame(width: 14, height: 14).offset(x: x - 7, y: Self.sun - 7)
                time(SleepPlan.bedtime(wakeMinutes: wake, needMinutes: need), PlanOverview.bedTitle, .leading)
                    .offset(x: x - 7, y: Self.sun + 10)
                time(wake, T("plan.short.wake"), .trailing)
                    .frame(width: proxy.size.width, alignment: .trailing)
                    .offset(y: Self.sun + 10)
            }
        }
        .frame(height: Self.sun + 92)
        .environment(\.layoutDirection, .leftToRight)
    }

    private func time(_ minutes: Int, _ title: String, _ side: HorizontalAlignment) -> some View {
        let text = SleepMath.clockLabel(minutesOfDay: minutes)
        // „11:15 PM“ ist zu lang für die große Schrift: Bei kurzer Nacht stieße es an die Weckzeit.
        let isLong = text.count > 5
        return VStack(alignment: side, spacing: 0) {
            Text(text).font(Typo.scaled(isLong ? 30 : 44, weight: .light, limit: isLong ? 32 : 48)).monospacedDigit()
                .foregroundStyle(Palette.ink)
                .contentTransition(.numericText())
            Text(title).font(Typo.scaled(15, weight: .regular, limit: 20)).foregroundStyle(Palette.muted)
        }
        .lineLimit(1)
        .fixedSize()
        .accessibilityElement(children: .combine)
    }
}

/// Zubettgeh- und Weckzeit des Schlafplans, je antippbar. Bei sehr großer Schrift als Liste.
struct PlanOverview: View {
    let bedtime: Int
    let wake: Int
    /// Schlafbedarf in Minuten.
    let need: Int
    /// Tonbögen an der Sonne; 0, wo der Ton eine eigene Zeichnung hat.
    var arcs = 3
    var onBed: (() -> Void)?
    var onWake: (() -> Void)?
    @Environment(\.dynamicTypeSize) private var typeSize

    private func clock(_ minutes: Int) -> String { SleepMath.clockLabel(minutesOfDay: minutes) }

    /// Steht allein wie „Weckzeit“ daneben, darum groß.
    static var bedTitle: String {
        let title = T("plan.short.bed")
        return title.prefix(1).uppercased() + title.dropFirst()
    }

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 0) {
                row(Self.bedTitle, clock(bedtime), onBed)
                row(T("plan.short.wake"), clock(wake), onWake)
                VStack(alignment: .leading, spacing: 2) { needText }.padding(.vertical, 12)
            }
        } else {
            VStack(spacing: 6) {
                PlanLine(arcs: arcs) {
                    VStack(alignment: .leading, spacing: 1) { needText }
                        .lineLimit(1).minimumScaleFactor(0.6)
                }
                HStack(alignment: .top, spacing: 16) {
                    entry(clock(bedtime), Self.bedTitle, .leading, onBed)
                    Spacer(minLength: 0)
                    entry(clock(wake), T("plan.short.wake"), .trailing, onWake)
                }
            }
        }
    }

    /// Schlaf und Einschlafen getrennt: Zusammen ergeben sie die Zeit im Bett.
    @ViewBuilder private var needText: some View {
        Text(T("plan.need", IntroView.needTitle(need))).font(Typo.text(17)).foregroundStyle(Palette.ink)
        Text(T("plan.fallasleep")).font(Typo.text(14)).foregroundStyle(Palette.muted)
    }

    @ViewBuilder private func row(_ title: String, _ value: String, _ action: (() -> Void)?) -> some View {
        if let action {
            Button(action: action) { ListRow(title, value) }.buttonStyle(.plain)
        } else {
            ListRow(title, value, arrow: false)
        }
    }

    @ViewBuilder private func entry(_ value: String, _ title: String, _ side: HorizontalAlignment, _ action: (() -> Void)?) -> some View {
        let label = VStack(alignment: side, spacing: 0) {
            Text(value).font(Typo.scaled(44, weight: .light, limit: 52)).monospacedDigit().foregroundStyle(Palette.ink)
            HStack(spacing: 6) {
                Text(title).font(Typo.scaled(15, weight: .regular, limit: 22)).foregroundStyle(Palette.muted)
                if action != nil { RowArrow() }
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .contentShape(Rectangle())
        if let action {
            Button(action: action) { label }.buttonStyle(.plain).accessibilityElement(children: .combine)
        } else {
            label.accessibilityElement(children: .combine)
        }
    }
}

/// Zwei mittlere Sonnen nebeneinander, darunter je das Wort und wofür sie steht. Bei sehr großer Schrift untereinander.
struct SunPair: View {
    struct Side {
        let title: String
        let average: Double
    }

    let left: Side
    let right: Side
    var radius: CGFloat = 22
    /// Vorschau ohne Werte (gesperrt).
    var locked = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let words = Feeling.contrast(left.average, right.average)
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 20)) : AnyLayout(HStackLayout(alignment: .top, spacing: 16))
        layout {
            half(left, words.0)
            half(right, words.1)
        }
    }

    private func half(_ side: Side, _ word: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            SunMark(average: side.average, radius: radius, tint: locked ? Palette.quiet : nil, width: radius * 3)
                .padding(.bottom, 8)
            if !locked {
                Text(word).font(Typo.text(radius > 30 ? 26 : 17, bold: true)).foregroundStyle(Palette.ink)
            }
            Text(side.title).font(Typo.text(radius > 30 ? 17 : 15)).foregroundStyle(Palette.muted)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(side.title)
        .accessibilityValue(locked ? "" : word)
    }
}

/// Vergleich einer Abend-Notiz: zwei Sonnen, mit und ohne.
struct CompareSuns: View {
    let item: SleepMath.NoteComparison
    var radius: CGFloat = 22
    var locked = false

    var body: some View {
        SunPair(left: .init(title: T("trend.compare.on"), average: item.withNote),
                right: .init(title: T("trend.compare.off"), average: item.withoutNote), radius: radius, locked: locked)
    }
}
