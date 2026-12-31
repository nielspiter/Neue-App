import SwiftUI
import PhotoCore

// Die neue Gestaltung der Bezahlseite: zwei Zeiträume als zwei Reihen von Strichen zwischen denselben zwei Ziellinien. Links davor und
// blasser, rechts jetzt. Jeder Strich ist ein echtes Mittel aus eigenen Messungen, sonst gehört er zu dem benannten Beispiel.

/// Reine Rechnung zu den zwei Reihen.
enum BoldBars {
    struct Series: Equatable {
        /// `nil`: In diesem Abschnitt wurde nicht gemessen, sein Platz bleibt leer.
        let before: [Average?]
        let now: [Average?]
        var all: [Average] { (before + now).compactMap { $0 } }
    }

    /// Höchstens so viele Striche je Seite. Längere Zeiträume werden in gleich lange Abschnitte geteilt.
    static let most = 14

    /// Dieselben Messungen wie in `Insights.comparison`, je Abschnitt ihr Mittel.
    static func series(_ readings: [ReadingValue], part: Daypart, days: Int, now: Date = AppClock.now,
                       calendar: Calendar = TextLanguage.calendar) -> Series {
        let end = Insights.start(days: days, now: now, calendar: calendar)
        guard days > 0, let begin = calendar.date(byAdding: .day, value: -days, to: end) else { return Series(before: [], now: []) }
        let own = readings.filter { $0.daypart == part }
        return Series(before: means(own.filter { $0.date >= begin && $0.date < end }, first: begin, days: days, calendar: calendar),
                      now: means(own.filter { $0.date >= end }, first: end, days: days, calendar: calendar))
    }

    private static func means(_ readings: [ReadingValue], first: Date, days: Int, calendar: Calendar) -> [Average?] {
        let count = min(days, most)
        let grouped = Dictionary(grouping: readings) { reading -> Int in
            let day = calendar.dateComponents([.day], from: first, to: calendar.startOfDay(for: reading.date)).day ?? 0
            return min(max(day, 0) * count / days, count - 1)
        }
        return (0..<count).map { Insights.average(grouped[$0] ?? []) }
    }

    /// Erfundene Werte zu `OfferView.example`: Ihr Mittel ist links genau 141/88 und rechts genau 131/82.
    static let example = Series(
        before: pairs([(144, 91), (142, 91), (137, 86), (140, 91), (141, 88), (143, 90), (139, 87),
                       (140, 86), (137, 88), (145, 86), (140, 91), (145, 87), (137, 85), (144, 85)]),
        now: pairs([(135, 79), (132, 85), (134, 81), (128, 83), (132, 85), (128, 85), (129, 80),
                    (134, 79), (132, 82), (128, 82), (129, 82), (135, 84), (130, 81), (128, 80)]))

    private static func pairs(_ values: [(Int, Int)]) -> [Average?] { values.map { Average(systolic: $0.0, diastolic: $0.1) } }

    struct Row: Equatable {
        /// Von Strich zu Strich.
        let pitch: CGFloat
        let bar: CGFloat
    }

    /// Gleiche Abstände über die ganze Breite: Der erste Strich beginnt links, der letzte endet rechts.
    static func row(width: CGFloat, count: Int) -> Row {
        guard count > 1, width > 0 else { return Row(pitch: 0, bar: min(max(width, 1), 12)) }
        let gaps = CGFloat(count - 1)
        let bar = min(width / (gaps + 0.66) * 0.66, 12)
        return Row(pitch: (width - bar) / gaps, bar: bar)
    }

    /// Maßstab der Zeichnung. Über der oberen und unter der unteren Linie bleibt immer Platz für die Worte an ihnen.
    struct Scale: Equatable {
        let top: Double
        let bottom: Double
        let height: CGFloat

        init(_ means: [Average], target: TargetRange?, height: CGFloat, label: CGFloat) {
            let highs = means.map(\.exactSystolic) + (target.map { [Double($0.systolicBelow)] } ?? [])
            let lows = means.map(\.exactDiastolic) + (target.map { [Double($0.diastolicBelow)] } ?? [])
            var high = (highs.max() ?? 140) + 1
            var low = (lows.min() ?? 80) - 1
            if let target {
                // Der Platz für die Worte verkleinert den Maßstab, der kleinere Maßstab braucht mehr Platz: Das pendelt sich ein.
                for _ in 0..<12 {
                    let room = Double(label) * (high - low) / Double(max(height, 1))
                    high = max(high, Double(target.systolicBelow) + room)
                    low = min(low, Double(target.diastolicBelow) - room)
                }
            }
            top = high
            bottom = low
            self.height = height
        }

        func y(_ value: Double) -> CGFloat { CGFloat((top - value) / (top - bottom)) * height }
    }
}

/// Zwei Zahlen, ihr Urteil in Worten und darunter die zwei Reihen über die ganze Breite.
struct BoldCompare: View {
    let comparison: PeriodComparison
    let series: BoldBars.Series
    let part: Daypart
    let beforeTitle: String
    let nowTitle: String
    /// „Beispiel, morgens im Mittel, mmHg“ gehört zu beiden Seiten.
    let caption: String
    let height: CGFloat
    let digits: CGFloat
    /// Größte Schrift: Worte und Zahlen begrenzt, damit die Preise nah bleiben.
    var isCompact = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var grown: CGFloat = 0

    private var goalText: CGFloat { Praxis.size(height < 130 ? 13 : 15, relativeTo: .footnote, max: isCompact ? 18 : 19) }
    /// Platz rechts neben den Reihen für „unter 135“.
    private var side: CGFloat {
        guard let target = comparison.target else { return 0 }
        let words = [target.systolicBelow, target.diastolicBelow].map { Praxis.width(T("goal.limit", $0), goalText) }
        return min((words.max() ?? 0) + 14, 110)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top, spacing: 0) {
                head(comparison.previous, title: beforeTitle)
                head(comparison.current, title: nowTitle)
            }
            .padding(.trailing, max(side - 10, 0))
            BoldBarsView(series: series, target: comparison.target, part: part, side: side, goalText: goalText, progress: grown)
                .frame(height: height)
                .padding(.horizontal, -Praxis.gutter)
                .accessibilityHidden(true)
            Text(caption).font(Praxis.text(15, relativeTo: .footnote, max: isCompact ? 20 : .infinity)).foregroundStyle(Praxis.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        .onAppear {
            guard !reduceMotion else { grown = 1; return }
            withAnimation(.easeOut(duration: 1.1).delay(0.2)) { grown = 1 }
        }
    }

    private func head(_ mean: Average, title: String) -> some View {
        let check = comparison.target?.check(mean) ?? TargetCheck()
        let words = comparison.target == nil ? "" : T(check.isUnder ? "today.under" : "today.notunder")
        let size = isCompact ? 34 : digits
        return VStack(alignment: .leading, spacing: 0) {
            Text(title).font(Praxis.text(15, relativeTo: .footnote, max: isCompact ? 20 : 26)).foregroundStyle(Praxis.mute)
                .lineLimit(1).minimumScaleFactor(0.7)
            PairText.make(mean.shown(comparison.target), check: check)
                .font(.system(size: size, weight: size >= 36 ? .light : .regular)).kerning(InkMetrics.kern(size))
                .lineLimit(1).minimumScaleFactor(0.6)
            if !words.isEmpty {
                Text(words).font(Praxis.text(15, .semibold, relativeTo: .footnote, max: isCompact ? 20 : 26))
                    .foregroundStyle(check.isUnder ? Praxis.ink : Praxis.over)
                    .lineLimit(1).minimumScaleFactor(0.7)
            }
        }
        .padding(.trailing, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Spoken.mean(mean, target: comparison.target, meta: words))
        .accessibilityValue(title)
    }
}

/// Die zwei Reihen. Himbeere ist nur das Stück über der oberen Linie.
private struct BoldBarsView: View, Animatable {
    let series: BoldBars.Series
    let target: TargetRange?
    let part: Daypart
    let side: CGFloat
    let goalText: CGFloat
    /// 0 bis 1: erst wächst die linke Reihe, dann die rechte.
    var progress: CGFloat

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        Canvas { context, size in draw(in: context, size: size) }
    }

    private func draw(in context: GraphicsContext, size: CGSize) {
        let label = Praxis.lineHeight(goalText) + 4
        let scale = BoldBars.Scale(series.all, target: target, height: size.height, label: label)
        let gutter = Praxis.gutter
        // Die rechte Reihe beginnt genau unter ihrer Zahl.
        let middle = gutter + (size.width - 2 * gutter - max(side - 10, 0)) / 2
        let end = size.width - gutter - side
        // Beide Reihen sind gleich breit, die linke beginnt an der Textkante und endet kurz vor der rechten.
        let row = BoldBars.row(width: min(middle - gutter - 12, end - middle), count: max(series.before.count, series.now.count))
        if let target {
            zone(Double(target.systolicBelow), scale: scale, share: 0.42, in: context, width: size.width)
            zone(Double(target.diastolicBelow), scale: scale, share: 0.25, in: context, width: size.width)
        }
        draw(series.before, from: gutter, row: row, grown: min(progress * 2, 1), opacity: 0.6, scale: scale, in: context)
        draw(series.now, from: middle, row: row, grown: max(progress * 2 - 1, 0), opacity: 1, scale: scale, in: context)
        if let target {
            let right = size.width - gutter
            word(target.systolicBelow, at: CGPoint(x: right, y: scale.y(Double(target.systolicBelow)) - 3), anchor: .bottomTrailing, in: context)
            word(target.diastolicBelow, at: CGPoint(x: right, y: scale.y(Double(target.diastolicBelow)) + 3), anchor: .topTrailing, in: context)
        }
    }

    private func zone(_ value: Double, scale: BoldBars.Scale, share: CGFloat, in context: GraphicsContext, width: CGFloat) {
        let y = scale.y(value)
        let length = min(scale.height * share, scale.height - y)
        let fade = Gradient(colors: [BoldSky.zone, BoldSky.zone.opacity(0)])
        context.fill(Path(CGRect(x: 0, y: y, width: width, height: length)),
                     with: .linearGradient(fade, startPoint: CGPoint(x: 0, y: y), endPoint: CGPoint(x: 0, y: y + length)))
        context.fill(Path(CGRect(x: 0, y: y - 0.75, width: width, height: 1.5)), with: .color(Praxis.goal))
    }

    private func word(_ value: Int, at point: CGPoint, anchor: UnitPoint, in context: GraphicsContext) {
        context.draw(Text(T("goal.limit", value)).font(.system(size: goalText, weight: .medium)).foregroundColor(Praxis.mute),
                     at: point, anchor: anchor)
    }

    private func draw(_ means: [Average?], from: CGFloat, row: BoldBars.Row, grown: CGFloat, opacity: Double, scale: BoldBars.Scale,
                     in context: GraphicsContext) {
        guard grown > 0 else { return }
        var layer = context
        layer.opacity = opacity
        layer.drawLayer { inner in
            inner.addFilter(.shadow(color: BoldSky.shadow, radius: 4, x: 1.5, y: 3))
            for (index, mean) in means.enumerated() {
                guard let mean else { continue }
                bar(mean, x: from + CGFloat(index) * row.pitch, width: row.bar, grown: grown, scale: scale, in: inner)
            }
        }
    }

    private func bar(_ mean: Average, x: CGFloat, width: CGFloat, grown: CGFloat, scale: BoldBars.Scale, in context: GraphicsContext) {
        let top = scale.y(mean.exactSystolic)
        let full = max(scale.y(mean.exactDiastolic) - top, width)
        let rect = CGRect(x: x, y: top, width: width, height: max(full * grown, width))
        let shape = Path(roundedRect: rect, cornerRadius: width / 2)
        let from = CGPoint(x: x, y: 0)
        let to = CGPoint(x: x + width, y: 0)
        context.fill(shape, with: .linearGradient(BoldSky.light(BoldSky.body(part)), startPoint: from, endPoint: to))
        guard let target, target.check(mean).isUpperOver else { return }
        // Genau auf der Grenze bleibt ein kleines Stück zu sehen, wie am Strich auf den übrigen Seiten.
        let height = max(scale.y(Double(target.systolicBelow)) - top, BarSpan.least)
        var cap = context
        cap.clip(to: Path(CGRect(x: x, y: top, width: width, height: height)))
        cap.fill(shape, with: .linearGradient(BoldSky.light(BoldSky.over), startPoint: from, endPoint: to))
    }
}

/// Grund der Bezahlseite: am hellsten oben und unten, damit Preise und Bedingungen auf ruhigem Papier stehen.
struct BoldOfferGround: View {
    var body: some View {
        LinearGradient(stops: [.init(color: BoldSky.top, location: 0), .init(color: BoldSky.offer, location: 0.27),
                               .init(color: Praxis.paper, location: 0.55), .init(color: Praxis.paper, location: 1)],
                       startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
            .accessibilityHidden(true)
    }
}
