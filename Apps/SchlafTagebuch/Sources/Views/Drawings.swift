import SwiftUI
import PhotoCore

// Ein Zeichen in der ganzen App: eine Sonne auf einem Horizont, mit zwei Bedeutungen. Mit Tonringen steht sie für den Wecker, immer
// gleich hoch und in derselben Farbe; mehr Ringe = lauter (grau noch nicht gestellt, Bernstein gestellt oder klingend).
// Ohne Ringe steht sie für einen Morgen: je höher, desto besser geschlafen. Beginnt die Nacht, geht sie unter. Voller Punkt = ins Bett.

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

/// Morgenlicht über einem Horizont der hellen Seiten: der Schein der Sonne, unten am wärmsten, nach oben verschwunden. So blass, dass jede
/// Schrift darauf lesbar bleibt. Füllt die angebotene Fläche; ihr unterer Rand liegt auf der Linie.
struct HorizonGlow: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let full = colorScheme == .dark ? 0.17 : 0.34
        LinearGradient(stops: [.init(color: Palette.sunLight.opacity(0), location: 0),
                               .init(color: Palette.sunLight.opacity(full * 0.3), location: 0.55),
                               .init(color: Palette.sunLight.opacity(full), location: 1)],
                       startPoint: .top, endPoint: .bottom)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// Noch nichts gewählt: der blasse Umriss einer Sonne über dem Horizont. Ihre Höhe kommt bei keinem Gefühl vor.
struct SunOutline: View {
    static let visible = 0.66
    let radius: CGFloat

    var body: some View {
        SunShape(visible: Self.visible).fill(Palette.card)
            .overlay { SunShape(visible: Self.visible).stroke(Palette.horizon, lineWidth: 2) }
            .frame(width: radius * 2, height: radius * 2)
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
    /// Dunst über dem Tal, 0…1: Die Ringe werden nach außen durchsichtiger.
    var haze = 0.0

    private static let far: [Double] = [0.9, 0.68, 0.48, 0.32, 0.2]

    private func opacity(_ index: Int) -> Double {
        guard index < count else { return 0 }
        return 1 - haze * (1 - Self.far[index])
    }

    var body: some View {
        ZStack {
            ForEach(0..<SunScene.ringSteps.count, id: \.self) { index in
                let step = SunScene.ringSteps[index]
                ToneRing(radius: radius + step.gap * scale, lift: lift)
                    .stroke(color, lineWidth: step.width * scale)
                    .opacity(opacity(index))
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
    /// Dunst über dem Horizont, 0…1 (nur vor dem Tal): Ringe und Sonne verlieren sich nach unten.
    var haze = 0.0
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

    var body: some View {
        let lift = 2 * radius * CGFloat(visible) - radius
        let scale = ringScale ?? min(1, radius / 74)
        // Alles als Überlagerung: Die Fläche bleibt genau so groß wie gewünscht, auch wenn Sonne oder Schein größer sind.
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .overlay(alignment: .bottom) { if glow > 0 { shine } }
            .overlay {
                ToneRings(count: rings, radius: radius, lift: lift, scale: scale, color: ringColor, haze: haze)
                    .mask { mist(from: 1 - radius / max(radius, height), left: 0.22) }
            }
            .overlay(alignment: .bottom) {
                SunDisc(visible: visible, radius: radius, top: top)
                    .mask { mist(from: 0.65, left: 0.5) }
            }
            .clipped()
        .overlay(alignment: .bottom) { Rectangle().fill(line).frame(height: 2) }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }

    /// Deckt oben ganz, ab `start` (Anteil der Höhe) immer weniger; am Horizont bleibt bei vollem Dunst `left`.
    private func mist(from start: CGFloat, left: Double) -> some View {
        let middle = start + (1 - start) * 0.55
        let half = 1 - haze * (1 - left) * 0.3
        let low = 1 - haze * (1 - left)
        return LinearGradient(stops: [.init(color: .black, location: start),
                                      .init(color: .black.opacity(half), location: middle),
                                      .init(color: .black.opacity(low), location: 1)],
                              startPoint: .top, endPoint: .bottom)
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

/// Sonnen auf Horizonten von Rand zu Rand, jede mit Wort und Zeitraum: Monate zu viert, die Wochen der letzten 30 Tage groß zu zweit.
struct SunRows: View {
    let items: [SunItem]
    /// Zwei große Sonnen je Reihe.
    var isWide = false
    @Environment(\.dynamicTypeSize) private var typeSize

    static func rows(_ items: [SunItem], columns: Int) -> [[SunItem]] {
        stride(from: 0, to: items.count, by: max(1, columns)).map { Array(items[$0..<min($0 + max(1, columns), items.count)]) }
    }

    private var columns: Int { isWide || typeSize.isAccessibilitySize ? 2 : 4 }
    private var radius: CGFloat { isWide ? 56 : 36 }

    var body: some View {
        let rows = Self.rows(items, columns: columns)
        VStack(alignment: .leading, spacing: isWide ? 26 : 18) {
            ForEach(rows.indices, id: \.self) { index in row(rows[index]) }
        }
        .environment(\.layoutDirection, .leftToRight)
    }

    private func row(_ items: [SunItem]) -> some View {
        VStack(spacing: 8) {
            HStack(alignment: .bottom, spacing: 0) {
                ForEach(items) { item in
                    // Zu jedem Wort gehört eine Höhe.
                    SunMark(average: item.feeling.rounded(), radius: radius, tint: item.isPale ? Palette.quiet : nil, horizon: nil, width: radius * 2)
                        .frame(maxWidth: .infinity)
                }
                gaps(items.count)
            }
            .overlay(alignment: .bottom) { Capsule().fill(Palette.skyline).frame(height: 2).offset(y: 0.5) }
            .accessibilityHidden(true)
            HStack(alignment: .top, spacing: 0) {
                ForEach(items) { item in words(item).frame(maxWidth: .infinity) }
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
            Text(Feeling.title(Int(item.feeling.rounded())))
                .font(Typo.scaled(isWide ? 18 : 16, weight: .semibold, limit: 26)).foregroundStyle(Palette.ink)
                .padding(.bottom, 1)
            Text(item.label)
        }
        .font(Typo.scaled(isWide ? 15 : 14, weight: .regular, limit: 24)).foregroundStyle(Palette.muted)
        .lineLimit(1).minimumScaleFactor(0.6)
        .padding(.horizontal, 2)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(item.label)
        .accessibilityValue(item.spoken)
    }
}

/// Die letzten sieben Nächte in einer Reihe, je Sonne und Tag, im Morgenlicht auf einem durchgehenden Horizont; Gefühl und Uhrzeit nennt die Zeile
/// darunter für die angetippte.
struct WeekSuns: View {
    let items: [SunItem]
    let selected: Date?
    let onSelect: (Date) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    private var isBig: Bool { typeSize.isAccessibilitySize }
    private var columns: Int { isBig ? 4 : 7 }
    /// Die Reihe bleibt im Seitenrand; Licht und Horizont reichen bis zum Bildschirmrand.
    static let edge: CGFloat = Metrics.side
    /// So groß, wie sieben nebeneinander erlauben.
    private var radius: CGFloat { isBig ? 32 : min(30, (UIScreen.main.bounds.width - 2 * Self.edge) / 14 - 1) }
    /// Himmel über den Sonnen.
    private var sky: CGFloat { isBig ? 8 : 20 }
    /// Mit Platz für die ganz aufgegangene Sonne, die leicht über dem Horizont schwebt.
    private var slot: CGFloat { radius * 2.36 }

    /// Die angetippte Nacht, sonst die jüngste.
    static func shown(_ items: [SunItem], selected: Date?) -> SunItem? { items.first { $0.id == selected } ?? items.last }

    var body: some View {
        let rows = SunRows.rows(items, columns: columns)
        VStack(spacing: 14) {
            ForEach(rows.indices, id: \.self) { index in row(rows[index]) }
        }
        .environment(\.layoutDirection, .leftToRight)
    }

    private func row(_ items: [SunItem]) -> some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(items) { item in button(item) }
            // Leere Plätze: Jede Nacht behält ihre Spalte.
            ForEach(0..<max(0, columns - items.count), id: \.self) { _ in
                Color.clear.frame(maxWidth: .infinity).frame(height: 1)
            }
        }
        .background(alignment: .top) { HorizonGlow().frame(height: slot + sky).padding(.horizontal, -Self.edge) }
        .overlay(alignment: .top) {
            Rectangle().fill(Palette.skyline).frame(height: 2).padding(.horizontal, -Self.edge).offset(y: slot + sky - 1)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    private func button(_ item: SunItem) -> some View {
        let on = item.id == selected
        let date = item.day.local(.dateTime.day().month(.wide))
        return Button { onSelect(item.id) } label: { cell(item, on: on) }
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(item.label + ", " + date + ", " + item.spoken)
            .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
            .accessibilityAction { onSelect(item.id) }
    }

    private func cell(_ item: SunItem, on: Bool) -> some View {
        VStack(spacing: 0) {
            SunDisc(visible: SunShape.visible(item.feeling), radius: radius).frame(height: slot + sky, alignment: .bottom)
            Text(item.label).font(Typo.scaled(14, weight: on ? .semibold : .regular, limit: 24))
                .foregroundStyle(on ? Palette.onPick : Palette.muted)
                .lineLimit(1).minimumScaleFactor(0.6)
                .padding(.horizontal, 5)
                .frame(maxWidth: .infinity, minHeight: isBig ? 38 : 26)
                .background(on ? Palette.pick : .clear, in: Capsule())
                .padding(.horizontal, 1)
                .padding(.top, 8)
        }
        .frame(maxWidth: .infinity)
        .contentShape(Rectangle())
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
            // Zuerst, dass es ein Beispiel ist, dann das Beispiel.
            Text(T("preview.example")).font(Typo.text(15)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 10)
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
        }
    }
}

/// So klingelt der Wecker, Schritt für Schritt: zu jeder Uhrzeit die Morgensonne mit den Tonringen, die der Nachtbildschirm dann zeigt. Je
/// mehr Ringe, desto lauter. Ohne sanften Anstieg nur ein Bild: sofort laut.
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

    static let radius: CGFloat = 14
    static let ringScale: CGFloat = 0.17
    /// Platz für die Sonne mit allen Ringen.
    static let height: CGFloat = radius * 2 + 110 * ringScale

    private func clock(_ before: Int) -> String { SleepMath.clockLabel(minutesOfDay: alarm - before) }
    private var quiet: String { T("window.quiet", clock(window)) }
    private var loud: String { T("window.loud", clock(0)) }

    var body: some View {
        let steps = Self.steps(window: window)
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 0) {
                ForEach(steps) { step in
                    SunScene(visible: NightHomeView.sunVisible, radius: Self.radius, rings: SunScene.rings(share: step.share),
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
                if let feeling { SunDisc(visible: SunShape.visible(feeling.rounded()), radius: Self.radius).accessibilityHidden(true) }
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

/// „Ich“: die Nächte, die im Protokoll stehen, als Sonnen auf einer Linie. Man sieht, was man teilt, bevor man es öffnet. Ein Tag ohne
/// Eintrag hat einen offenen Kreis; ein Tipp darauf trägt ihn nach.
struct ProtocolSuns: View {
    let nights: [NightFacts]
    /// Neue Gestaltung: genau zwei Reihen zu sieben Tagen, darunter, was Höhe und Kreis bedeuten.
    var isExplained = false
    let onMissing: (Date) -> Void

    enum Slot: Equatable {
        case night(NightFacts)
        /// Ein einzelner Tag ohne Eintrag.
        case missing(Date)
        /// Mehrere Tage ohne Eintrag auf einem Platz.
        case more
    }

    /// Bis zu zwei fehlende Tage stehen einzeln da, eine längere Pause auf einem Platz.
    static let singleDays = 2
    /// Darüber wird es eng: Dann steht nur noch ein einzelner fehlender Tag für sich.
    static let maxSlots = 20

    /// Die Nächte in ihrer Reihenfolge, dazwischen die Tage ohne Eintrag.
    static func slots(_ nights: [NightFacts], calendar: Calendar = TextLanguage.calendar) -> [Slot] {
        let all = slots(nights, single: singleDays, calendar: calendar)
        return all.count > maxSlots ? slots(nights, single: 1, calendar: calendar) : all
    }

    /// Die jüngsten 14 Plätze und die Zahl der Nächte davor. Fehlt dazwischen ein Tag, reicht das PDF mit seinen 14 Nächten weiter zurück.
    static func latest(_ slots: [Slot]) -> (shown: [Slot], older: Int) {
        let hidden = slots.dropLast(SleepProtocol.nightsCount)
        let older = hidden.filter { slot in
            if case .night = slot { return true }
            return false
        }
        return (Array(slots.suffix(SleepProtocol.nightsCount)), older.count)
    }

    private static func slots(_ nights: [NightFacts], single: Int, calendar: Calendar) -> [Slot] {
        var result: [Slot] = []
        var last: Date?
        for night in nights {
            let day = SleepDays.day(night, calendar)
            if let last, let days = calendar.dateComponents([.day], from: last, to: day).day, days > 1 {
                if days - 1 > single {
                    result.append(.more)
                } else {
                    result += (1..<days).compactMap { calendar.date(byAdding: .day, value: $0, to: last) }.map { .missing($0) }
                }
            }
            result.append(.night(night))
            last = day
        }
        return result
    }

    /// Ein Tag: Sonne oder offener Kreis, Linie, Datum. Noch nicht erreichte Tage zeigen nur die Linie.
    @ViewBuilder private func place(_ slot: Slot?, radius: CGFloat) -> some View {
        switch slot {
        case let .night(night):
            let day = SleepDays.day(night, .current)
            column(day.local(.dateTime.day(.defaultDigits)), radius: radius) {
                SunMark(night.feeling, radius: radius, horizon: nil, width: radius * 2)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(day.local(.dateTime.weekday(.wide).day().month(.wide)))
            .accessibilityValue(Feeling.title(night.feeling))
            .accessibilityHidden(!isExplained)
        case let .missing(day):
            Button { onMissing(day) } label: {
                column(day.local(.dateTime.day(.defaultDigits)), radius: radius) {
                    Circle().strokeBorder(Palette.muted, lineWidth: 1.5).frame(width: 10, height: 10).padding(.bottom, 2)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(day.local(.dateTime.weekday(.wide).day().month(.wide)))
            .accessibilityValue(T("diary.day.missing"))
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { onMissing(day) }
        case .more:
            column("…", radius: radius) { EmptyView() }.accessibilityHidden(true)
        case nil:
            column(" ", radius: radius) { EmptyView() }.accessibilityHidden(true)
        }
    }

    private func column<Mark: View>(_ label: String, radius: CGFloat, @ViewBuilder mark: () -> Mark) -> some View {
        let mark = mark()
        return VStack(spacing: 5) {
            ZStack(alignment: .bottom) {
                Color.clear
                mark
            }
            .frame(height: radius * 2.36)
            .overlay(alignment: .bottom) { horizon }
            Text(label)
                .font(Typo.scaled(14, weight: .regular, limit: 20)).monospacedDigit().foregroundStyle(Palette.muted)
                .lineLimit(1).minimumScaleFactor(0.6)
        }
    }

    /// Immer zwei Reihen: eine je Woche, bei fehlenden Tagen etwas länger.
    static func columns(_ slots: Int) -> Int { max(SleepProtocol.nightsCount / 2, (slots + 1) / 2) }

    private var horizon: some View { Rectangle().fill(Palette.skyline).frame(height: 2).offset(y: 0.5) }

    var body: some View {
        let all = Self.slots(nights)
        if isExplained {
            let latest = Self.latest(all)
            VStack(alignment: .leading, spacing: 12) {
                rows(latest.shown, columns: SleepProtocol.nightsCount / 2, radius: 16, spacing: 12)
                legend(latest.shown, older: latest.older)
            }
        } else {
            let columns = Self.columns(all.count)
            // Höchstens so groß, dass sich zwei Sonnen nicht berühren.
            rows(all, columns: columns, radius: min(19, 145 / CGFloat(columns)), spacing: 14)
        }
    }

    /// Nur, was gerade zu sehen ist: Ohne fehlenden Tag kein Satz zum Kreis.
    private func legend(_ shown: [Slot], older: Int) -> some View {
        let hasMissing = shown.contains { slot in
            if case .missing = slot { return true }
            return false
        }
        return VStack(alignment: .leading, spacing: 2) {
            Text(T("profile.suns.height"))
            if hasMissing { Text(T("profile.suns.circle")) }
            if older > 0 { Text(T("profile.suns.older", older)) }
        }
        .font(Typo.text(15)).foregroundStyle(Palette.muted)
        .fixedSize(horizontal: false, vertical: true)
    }

    private func rows(_ slots: [Slot], columns: Int, radius: CGFloat, spacing: CGFloat) -> some View {
        VStack(spacing: spacing) {
            ForEach(0..<2, id: \.self) { row in
                HStack(alignment: .top, spacing: 0) {
                    ForEach(0..<columns, id: \.self) { column in
                        let index = row * columns + column
                        place(index < slots.count ? slots[index] : nil, radius: radius).frame(maxWidth: .infinity)
                    }
                }
            }
        }
        .environment(\.layoutDirection, .leftToRight)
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

/// Eine Nacht als Linie: Punkt = ins Bett, am Ende die Sonne des Weckers mit ihren Bögen. Darüber ist links Platz für Text.
struct PlanLine<Note: View>: View {
    @ViewBuilder let note: () -> Note

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            HStack(alignment: .bottom, spacing: 8) {
                note().padding(.leading, 26).padding(.bottom, 14)
                Spacer(minLength: 0)
                // Drei Bögen: So bleibt mehr Platz für den Text.
                ToneSun(arcs: 3).frame(width: 125, alignment: .trailing)
            }
            .padding(.bottom, 7)
            Capsule().fill(Palette.ink).frame(height: 2).padding(.bottom, 6)
            Circle().fill(Palette.ink).frame(width: 14, height: 14)
        }
        // Licht und Horizont reichen von Rand zu Rand, die Nacht darauf bleibt im Seitenrand.
        .background(alignment: .bottom) {
            HorizonGlow()
                .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 2) }
                .padding(.horizontal, -Metrics.side)
                .padding(.bottom, 6)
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
    static let sun: CGFloat = 50
    /// Platz für die Tonringe um die Sonne.
    private static let ringRoom: CGFloat = 17
    /// Halbe Breite der Sonne mit ihren Ringen: So weit steht ihre Mitte vom Seitenrand weg, nichts ragt darüber hinaus.
    static let reach: CGFloat = sun + ringRoom
    /// Bei der längsten Nacht steht der Punkt ganz links.
    static let longest = IntroView.needs.max() ?? 540

    /// Mitte des Punkts; `width` = Breite ohne Seitenränder.
    static func dotX(need: Int, width: CGFloat) -> CGFloat {
        let sunX = width - reach
        return sunX - (sunX - 7) * CGFloat(need) / CGFloat(longest)
    }

    var body: some View {
        GeometryReader { proxy in
            let x = Self.dotX(need: need, width: proxy.size.width)
            let sunX = proxy.size.width - Self.reach
            ZStack(alignment: .topLeading) {
                HorizonGlow().frame(width: proxy.size.width + Metrics.side * 2, height: Self.reach)
                    .offset(x: -Metrics.side, y: -Self.ringRoom)
                Rectangle().fill(Palette.line).frame(width: proxy.size.width + Metrics.side * 2, height: 2)
                    .offset(x: -Metrics.side, y: Self.sun - 1)
                ToneRings(count: 3, radius: Self.sun, lift: 0, scale: 0.22)
                    .frame(width: Self.reach * 2, height: Self.reach)
                    .clipped()
                    .offset(x: sunX - Self.reach, y: -Self.ringRoom)
                SunDisc(visible: 0.5, radius: Self.sun).offset(x: sunX - Self.sun, y: -Self.sun)
                // Die Nacht endet mit dem Aufstehen, genau unter der Sonne.
                Capsule().fill(Palette.ink).frame(width: max(0, sunX - x), height: 3).offset(x: x, y: Self.sun - 1.5)
                Circle().fill(Palette.ink).frame(width: 14, height: 14).offset(x: x - 7, y: Self.sun - 7)
                time(SleepPlan.bedtime(wakeMinutes: wake, needMinutes: need), PlanOverview.bedTitle, .leading)
                    .offset(x: x - 7, y: Self.sun + 10)
                // Mittig unter der Sonne: Sie gehört zu dieser Uhrzeit.
                time(wake, T("plan.short.wake"), .center)
                    .frame(width: Self.reach * 2)
                    .offset(x: sunX - Self.reach, y: Self.sun + 10)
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
                PlanLine {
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
        let heights = Feeling.heights(left.average, right.average)
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 20)) : AnyLayout(HStackLayout(alignment: .top, spacing: 16))
        layout {
            half(left, words.0, height: heights.0)
            half(right, words.1, height: heights.1)
        }
    }

    private func half(_ side: Side, _ word: String, height: Double) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            SunMark(average: height, radius: radius, tint: locked ? Palette.quiet : nil, width: radius * 3)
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
