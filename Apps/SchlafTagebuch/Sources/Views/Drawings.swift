import SwiftUI
import PhotoCore

// Ein Zeichen in der ganzen App: eine Sonne auf einem Horizont. Abends sinkt sie beim Stellen, morgens steigt sie mit dem Ton, danach
// zeigt ihre Höhe das Gefühl. Ringe = der Ton klingt. Voller Punkt = ins Bett.

/// Sonne über dem Horizont: ein Kreis, unten waagrecht abgeschnitten. `visible` = sichtbarer Anteil der Höhe, 0…1.
struct SunShape: Shape {
    var visible: Double

    var animatableData: Double {
        get { visible }
        set { visible = newValue }
    }

    /// Sichtbarer Anteil je Gefühl (0 = keine Angabe).
    static let steps: [Double] = [0, 0.17, 0.36, 0.55, 0.78, 1]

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
    var top: Color = Palette.sunTop

    private var gradient: LinearGradient {
        let hidden = CGFloat(1 - min(1, max(0, visible)))
        return LinearGradient(stops: [.init(color: top, location: 0), .init(color: Palette.accent, location: 0.55),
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
    let radius: CGFloat
    var lift: CGFloat

    var animatableData: CGFloat {
        get { lift }
        set { lift = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.maxY - lift)
        return Path(ellipseIn: CGRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
    }
}

/// Das große Bild: Sonne, Tonringe und Schein auf einem Horizont von Rand zu Rand. Unten schließt die Fläche mit dem Horizont ab.
struct SunScene: View {
    /// Sichtbarer Anteil der Sonne, 0…1.
    var visible: Double
    let radius: CGFloat
    /// Zahl der klingenden Ringe, 0…5.
    var rings = 0
    /// Schein hinter der Sonne, 0…1 (nur auf Schwarz).
    var glow = 0.0
    var top: Color = Palette.sunTop
    var line: Color = Palette.skyline
    var height: CGFloat

    /// Abstand vom Sonnenrand und Dicke je Ring, bei Radius 84.
    static let ringSteps: [(gap: CGFloat, width: CGFloat)] = [(22, 13), (48, 10), (71.5, 7), (91.5, 4.5), (107.5, 2.5)]

    /// Klingende Ringe: je lauter, desto mehr, beim ersten leisen Ton schon einer.
    static func rings(share: Double) -> Int { min(5, max(1, Int((5 * share).rounded(.up)))) }

    /// Sichtbarer Anteil beim Klingeln; beim ersten leisen Ton schon ein schmaler Rand.
    static func risen(share: Double) -> Double { min(1, max(0.12, share)) }

    var body: some View {
        let lift = 2 * radius * CGFloat(visible) - radius
        let scale = min(1, radius / 74)
        // Alles als Überlagerung: Die Fläche bleibt genau so groß wie gewünscht, auch wenn Sonne oder Schein größer sind.
        Color.clear
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .overlay(alignment: .bottom) { if glow > 0 { shine } }
            .overlay {
                ForEach(0..<Self.ringSteps.count, id: \.self) { index in
                    let step = Self.ringSteps[index]
                    ToneRing(radius: radius + step.gap * scale, lift: lift)
                        .stroke(Palette.accent, lineWidth: step.width * scale)
                        .opacity(index < rings ? 1 : 0)
                }
            }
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
            .frame(width: radius * 3.4, height: radius * 2.5)
            .offset(y: radius * 1.35)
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

    /// Kleine Sonnen brauchen eine Lücke zum Horizont, große stehen auf ihm.
    private var gap: CGFloat { radius >= 30 ? 0 : 1.5 }

    var body: some View {
        VStack(spacing: 0) {
            SunDisc(visible: SunShape.visible(feeling), radius: radius, tint: tint)
                .padding(.bottom, gap)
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
            Capsule().fill(ink)
                .frame(width: length, height: 2.5)
                .offset(x: from, y: base - 1.25)
            Circle().fill(ink)
                .frame(width: 9, height: 9)
                .offset(x: from - 4.5, y: base - 4.5)
            SunDisc(visible: isDrawn ? SunShape.visible(Double(feeling)) : 0, radius: radius, tint: isExample ? Palette.quiet : nil)
                .offset(x: to - radius, y: base - 3 - radius * 2)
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
    var isPale = false
}

/// Sonnen mehrerer Nächte auf Horizonten von Rand zu Rand. Wenige Nächte stehen groß mit Wort und Uhrzeit, ein ganzer Monat klein ohne.
struct SunRows: View {
    let items: [SunItem]
    /// 30 Tage: kleine Sonnen, 15 in einer Reihe.
    var isDense = false
    var isExample = false
    @Environment(\.dynamicTypeSize) private var typeSize

    static func rows(_ items: [SunItem], columns: Int) -> [[SunItem]] {
        stride(from: 0, to: items.count, by: max(1, columns)).map { Array(items[$0..<min($0 + max(1, columns), items.count)]) }
    }

    private var columns: Int { isDense ? 15 : (typeSize.isAccessibilitySize ? 2 : 4) }
    private var radius: CGFloat { isDense ? 9 : 36 }

    var body: some View {
        let rows = Self.rows(items, columns: columns)
        VStack(alignment: .leading, spacing: isDense ? 16 : 18) {
            ForEach(rows.indices, id: \.self) { index in row(rows[index]) }
        }
        .environment(\.layoutDirection, .leftToRight)
    }

    private func row(_ items: [SunItem]) -> some View {
        VStack(spacing: 8) {
            HStack(alignment: .bottom, spacing: 0) {
                ForEach(items) { item in
                    SunMark(average: item.feeling, radius: radius, tint: isExample || item.isPale ? Palette.quiet : nil, horizon: nil, width: radius * 2)
                        .accessibilityLabel(item.label + ", " + item.spoken)
                        .frame(maxWidth: .infinity)
                }
                gaps(items.count)
            }
            .overlay(alignment: .bottom) { Capsule().fill(Palette.skyline).frame(height: 2).offset(y: 1) }
            .accessibilityHidden(!isDense)
            if !isDense {
                HStack(alignment: .top, spacing: 0) {
                    ForEach(items) { item in words(item).frame(maxWidth: .infinity) }
                    gaps(items.count)
                }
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
        .font(Typo.scaled(13, weight: .regular, limit: 24)).foregroundStyle(Palette.muted)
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

/// Der Schlafplan als Nachtlinie: Punkt = ins Bett, Linie = die Nacht, am Ende geht die Sonne mit dem Ton auf. Die Erinnerung steht
/// nicht auf der Linie: 15 Minuten wären hier kaum einen Fingerbreit lang.
struct PlanLine: View {
    private static let sun: CGFloat = 16

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let base = proxy.size.height - 6
            let x = width - Self.sun
            ForEach(0..<2, id: \.self) { index in
                let radius = Self.sun + CGFloat(8 + index * 9)
                // Nach rechts ist die Seite zu Ende: nur der linke Bogen.
                Path { path in
                    path.addRelativeArc(center: CGPoint(x: x, y: base), radius: radius, startAngle: .degrees(180), delta: .degrees(74 - Double(index) * 16))
                }
                .stroke(Palette.accent, style: StrokeStyle(lineWidth: 5 - CGFloat(index) * 2, lineCap: .round))
            }
            SunDisc(visible: 0.5, radius: Self.sun).position(x: x, y: base - Self.sun)
            Capsule().fill(Palette.ink).frame(width: width, height: 2.5).position(x: width / 2, y: base)
            Circle().fill(Palette.ink).frame(width: 12, height: 12).position(x: 6, y: base)
        }
        .frame(height: 54)
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }
}

/// Zubettgeh- und Weckzeit des Schlafplans, je antippbar. Bei sehr großer Schrift als Liste.
struct PlanOverview: View {
    let bedtime: Int
    let wake: Int
    var onBed: (() -> Void)?
    var onWake: (() -> Void)?
    @Environment(\.dynamicTypeSize) private var typeSize

    private func clock(_ minutes: Int) -> String { SleepMath.clockLabel(minutesOfDay: minutes) }

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(spacing: 0) {
                row(T("plan.short.bed"), clock(bedtime), onBed)
                row(T("settings.alarm.title"), clock(wake), onWake)
            }
        } else {
            VStack(spacing: 8) {
                PlanLine()
                HStack(alignment: .top, spacing: 16) {
                    entry(clock(bedtime), T("plan.short.bed"), .leading, onBed)
                    Spacer(minLength: 0)
                    entry(clock(wake), T("settings.alarm.title"), .trailing, onWake)
                }
            }
        }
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
            Text(value).font(Typo.scaled(26, weight: .regular, limit: 30)).monospacedDigit().foregroundStyle(Palette.ink)
            Text(title).font(Typo.scaled(15, weight: .regular, limit: 22)).foregroundStyle(Palette.muted)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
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

/// Ausschnitt des Protokolls: die jüngsten zwei Nächte mit vier der neun Spalten.
struct ProtocolExcerpt: View {
    let facts: [NightFacts]
    static let nights = 2
    static let columns = 4

    /// Kopfzeile und die jüngsten Nächte zuerst, wörtlich wie im PDF.
    static func table(_ facts: [NightFacts]) -> [[String]] {
        let head = [T("pdf.col.day"), T("pdf.col.bed"), T("pdf.col.wake"), T("pdf.col.inbed")]
        return [head] + SleepProtocol.rows(facts).suffix(nights).reversed().map { Array($0.prefix(columns)) }
    }

    var body: some View {
        let table = Self.table(facts)
        VStack(spacing: 0) {
            ForEach(table.indices, id: \.self) { row in
                HStack(spacing: 8) {
                    ForEach(table[row].indices, id: \.self) { column in
                        Text(table[row][column])
                            .frame(maxWidth: .infinity, alignment: column == 0 ? .leading : .trailing)
                    }
                }
                .foregroundStyle(row == 0 ? Palette.muted : Palette.ink)
                .frame(minHeight: 24)
                .overlay(alignment: .top) { if row > 0 { Hairline() } }
            }
        }
        .font(Typo.scaled(13, weight: .regular, limit: 16)).monospacedDigit()
        .lineLimit(1).minimumScaleFactor(0.7)
        .accessibilityHidden(true)
    }
}
