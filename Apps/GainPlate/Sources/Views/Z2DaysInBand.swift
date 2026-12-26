import SwiftUI

/// GP-0376: „Kalorien je Tag“. Die letzten drei Wochen auf einem Maßstab: ein grünes Band ist der Zielbereich, jeder
/// gewertete Tag ein Punkt in seiner Höhe. Tage daneben tragen das Zeichen wie überall und hängen an einem Stiel am Band.
struct Z2DaysInBand: View {
    /// Drei ganze Kalenderwochen, die älteste zuerst; künftige Tage fehlen.
    let days: [Z2ProgressBoard.MonthDay]
    let range: Z2TargetRange.Range
    private var style: SurfaceStyle { SurfaceStyle.current }

    static let chartHeight: CGFloat = 190
    /// Rechts im Band stehen die Grenzwerte; dort liegt kein Punkt.
    static let limitRoom: CGFloat = 48
    /// Zeichen neben dem Band liegen mindestens so weit davon.
    static let markGap: CGFloat = 13

    struct Axis: Equatable {
        let low: Double
        let high: Double

        /// Vom Zielbereich mindestens 220 kcal nach beiden Seiten, weiter nur bis 900: Ein fast leerer Tag drückt das Band
        /// nicht zu einem Strich zusammen, sein Zeichen steht dann am Rand.
        static func make(eaten: [Double], low: Double, high: Double) -> Axis {
            Axis(low: max(min(eaten.min() ?? low, low - 220), low - 900), high: min(max(eaten.max() ?? high, high + 220), high + 900))
        }

        /// 0 oben, 1 unten.
        func share(_ value: Double) -> Double {
            guard high > low else { return 0.5 }
            return 1 - min(max((value - low) / (high - low), 0), 1)
        }
    }

    /// Ein gewerteter Tag; `id` ist seine Stelle in den drei Wochen.
    struct Dot: Identifiable, Equatable {
        let id: Int
        let eaten: Double
        let position: Z2TargetRange.Position
    }

    static func dots(_ days: [Z2ProgressBoard.MonthDay]) -> [Dot] {
        var out: [Dot] = []
        for (index, day) in days.enumerated() {
            guard let eaten = day.eaten, let position = day.position else { continue }
            out.append(Dot(id: index, eaten: eaten, position: position))
        }
        return out
    }

    var body: some View {
        let list: [Dot] = Self.dots(days)
        let axis: Axis = Axis.make(eaten: list.map { $0.eaten }, low: range.low, high: range.high)
        let inside: Int = list.filter { $0.position == .inside }.count
        let over: Int = list.filter { $0.position == .above }.count
        let below: Int = list.filter { $0.position == .below }.count
        VStack(alignment: .leading, spacing: style.spacing.m) {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("gp375.week.kcal"))
                    .font(.title3.weight(.semibold))
                    .foregroundColor(style.primaryText.color)
                    .accessibilityAddTraits(.isHeader)
                (Text(verbatim: "\(inside) " + T(list.count == 1 ? "gp375.week.of.one" : "gp375.week.of", list.count) + " ")
                    + Text(T("gp300.word.inside")).fontWeight(.semibold).foregroundColor(style.balanceGood.color))
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
            }
            .fixedSize(horizontal: false, vertical: true)
            chart(list, axis: axis)
            if over + below > 0 { legend(over: over, below: below) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Grafik

    private func chart(_ list: [Dot], axis: Axis) -> some View {
        VStack(spacing: style.spacing.s) {
            GeometryReader { geo in
                let width: CGFloat = geo.size.width
                let week: CGFloat = (width - Self.limitRoom) / 3
                let top: CGFloat = y(range.high, axis)
                let bottom: CGFloat = y(range.low, axis)
                ZStack(alignment: .topLeading) {
                    RoundedRectangle(cornerRadius: min(style.cardRadius, 10), style: .continuous)
                        .fill(Z2PlateTone.goal.color)
                        .frame(width: width, height: max(bottom - top, 4))
                        .offset(y: top)
                    ForEach(1..<3, id: \.self) { line in
                        Rectangle().fill(style.cardBorder.color)
                            .frame(width: 1, height: Self.chartHeight)
                            .offset(x: week * CGFloat(line))
                    }
                    limits(width: width, top: top, bottom: bottom)
                    ForEach(list) { day in
                        mark(day.position, x: x(day.id, width: width), y: y(day.eaten, axis), top: top, bottom: bottom)
                    }
                }
            }
            .frame(height: Self.chartHeight)
            HStack(spacing: 0) {
                weekName("gp376.weeks.two")
                weekName("gp376.weeks.last")
                weekName("gp376.weeks.this", isNow: true)
            }
            .padding(.trailing, Self.limitRoom)
        }
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .accessibilityHidden(true)
    }

    /// Bleibt an beiden Rändern so weit weg, dass kein Zeichen angeschnitten ist.
    private func y(_ value: Double, _ axis: Axis) -> CGFloat {
        style.spacing.s + CGFloat(axis.share(value)) * (Self.chartHeight - 2 * style.spacing.s)
    }

    /// Alle Wochen gleich breit; rechts daneben bleibt Platz für die Grenzwerte.
    private func x(_ index: Int, width: CGFloat) -> CGFloat {
        (width - Self.limitRoom) * (CGFloat(index) + 0.5) / 21
    }

    private func limits(width: CGFloat, top: CGFloat, bottom: CGFloat) -> some View {
        VStack(alignment: .trailing, spacing: 0) {
            Text(Z2Balance.energy(range.high))
            Spacer(minLength: 0)
            Text(Z2Balance.energy(range.low))
        }
        .font(.caption.weight(.semibold))
        .monospacedDigit()
        .foregroundColor(style.balanceGood.color)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .padding(style.spacing.xs)
        .frame(width: width, height: max(bottom - top, 40), alignment: .trailing)
        .offset(y: min(top, (top + bottom) / 2 - 20))
    }

    @ViewBuilder
    private func mark(_ position: Z2TargetRange.Position, x: CGFloat, y: CGFloat, top: CGFloat, bottom: CGFloat) -> some View {
        switch position {
        case .inside:
            Circle().fill(style.balanceGood.color).frame(width: 11, height: 11).position(x: x, y: y)
        case .above:
            let place: CGFloat = max(min(y, top - Self.markGap), 7)
            stem(x: x, from: place, to: top, color: Z2PlateTone.over.color)
            Z2LevelMark(level: .over, side: 14).position(x: x, y: place)
        case .below:
            let place: CGFloat = min(max(y, bottom + Self.markGap), Self.chartHeight - 7)
            stem(x: x, from: bottom, to: place, color: Z2PlateTone.below.color)
            Z2LevelMark(level: .below, side: 14).position(x: x, y: place)
        }
    }

    private func stem(x: CGFloat, from: CGFloat, to: CGFloat, color: Color) -> some View {
        Rectangle().fill(color)
            .frame(width: 2, height: max(to - from, 0))
            .position(x: x, y: (from + to) / 2)
    }

    private func weekName(_ key: String, isNow: Bool = false) -> some View {
        Text(T(key))
            .font(.footnote.weight(isNow ? .semibold : .regular))
            .foregroundColor(isNow ? style.accentTint.color : style.secondaryText.color)
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .minimumScaleFactor(0.8)
            .frame(maxWidth: .infinity)
    }

    // MARK: Legende

    private func legend(over: Int, below: Int) -> some View {
        Z2XxlStack(spacing: style.spacing.l) {
            if over > 0 { item(.over, T("gp374.level.over", over)) }
            if below > 0 { item(.below, T("gp374.level.below", below)) }
        }
    }

    private func item(_ level: Z2PlateDay.Level, _ text: String) -> some View {
        HStack(spacing: style.spacing.s) {
            Z2LevelMark(level: level, side: 14)
            Text(text).font(.subheadline).foregroundColor(style.secondaryText.color)
        }
        .accessibilityElement(children: .combine)
    }
}

/// GP-0386: „Diese Woche im Schnitt“ als ein Teller: ein Durchschnittstag, jede Tageszeit ein Stück mit Namen und Kalorien darauf.
/// Gemessen wird am Zielbereich (Entscheidung des Inhabers vom 13.12.); Verbrauch und Unterschied stehen in „Alle Zahlen“.
/// Abgesetzt der BMI mit dem Weg zu „Was der BMI sagt“.
struct Z2WeekAverageRows: View {
    let eaten: Double?
    let balance: Z2ProgressBoard.Balance?
    let goal: Z2TargetRange.Goal?
    let bmi: Double?
    var parts: [Z2WeekPlate.Part] = []
    var plate: Z2PlateDay? = nil
    var photos: [UUID: UIImage] = [:]
    var range: Z2TargetRange.Range? = nil
    /// Nur ohne „Alle Zahlen“: Verbrauch und Unterschied als Zeilen unter dem Teller.
    var showsBalance: Bool = false
    let onExplainBmi: (() -> Void)?
    @Environment(\.dynamicTypeSize) private var typeSize
    private var style: SurfaceStyle { SurfaceStyle.current }
    /// So groß, dass der BMI darunter noch im ersten Blick steht.
    static let plateSide: CGFloat = 208
    /// Schriftgröße der Schilder.
    static let tagSize: CGFloat = 11

    static func hasContent(eaten: Double?, balance: Z2ProgressBoard.Balance?, bmi: Double?) -> Bool {
        (eaten ?? 0) > 0 || balance != nil || bmi != nil
    }

    /// Beim Zunehmen bleibt oder fehlt etwas für den Aufbau; bei jedem anderen Ziel steht nur der Unterschied mit Vorzeichen.
    static func difference(_ balance: Z2ProgressBoard.Balance, goal: Z2TargetRange.Goal?) -> (key: String, value: String) {
        let amount: String = Z2Units.sentence("gp300.range.eaten", Z2Balance.energy(abs(balance.delta)))
        let sign: String = balance.delta >= 0 ? "+" : "−"
        guard goal == .gain else { return (key: "gp376.average.difference", value: sign + amount) }
        return balance.delta >= 0 ? (key: "gp376.average.left", value: sign + amount) : (key: "gp376.average.short", value: amount)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if (eaten ?? 0) > 0 || balance != nil {
                Text(T("gp376.average.title"))
                    .font(.title3.weight(.semibold))
                    .foregroundColor(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
            }
            if let eaten, eaten > 0 {
                averageLine(eaten).padding(.top, 2)
                if let plate { week(plate).padding(.top, style.spacing.s) }
            }
            if showsBalance, let balance {
                let rest: (key: String, value: String) = Self.difference(balance, goal: goal)
                VStack(alignment: .leading, spacing: 0) {
                    row(T("gp376.average.burned"), Z2Units.sentence("gp300.range.eaten", Z2Balance.energy(balance.expenditure)))
                    row(T(rest.key), rest.value)
                }
                .padding(.top, style.spacing.m)
            }
            if let bmi {
                bmiRow(bmi).padding(.top, (eaten ?? 0) > 0 || balance != nil ? style.spacing.m : 0)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// „2.870 kcal am Tag, im Zielbereich“; außerhalb steht darunter, wie viele Kalorien darunter oder darüber.
    private func averageLine(_ eaten: Double) -> some View {
        let value: Text = Text(Z2Units.sentence("gp295.kcalPerDay", Z2Balance.energy(eaten)))
            .fontWeight(.semibold).foregroundColor(style.primaryText.color)
        let isInside: Bool = range.map { Z2TargetRange.position(eaten: eaten, in: $0) == .inside } ?? false
        let line: Text = isInside
            ? value + Text(verbatim: ", ").foregroundColor(style.secondaryText.color)
                + Text(T("gp300.word.inside")).fontWeight(.semibold).foregroundColor(style.balanceGood.color)
            : value
        return VStack(alignment: .leading, spacing: 2) {
            line.monospacedDigit()
            if let text = outsideText(eaten) {
                Text(text).foregroundColor(style.secondaryText.color)
            }
        }
        .font(.body)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    private func outsideText(_ eaten: Double) -> String? {
        guard let range else { return nil }
        let deviation: Double = Z2MeasureStrips.rangeDeviation(average: eaten, low: range.low, high: range.high)
        guard deviation != 0 else { return nil }
        return Z2Units.sentence(deviation < 0 ? "gp356.strip.kcal.under" : "gp356.strip.kcal.over", Z2Balance.energy(abs(deviation)))
    }

    /// GP-0387: Name und Kalorien stehen auf den Stücken, ein sehr langer Name daneben. Größte Schrift: Teller und darunter alle Zeilen.
    private func week(_ plate: Z2PlateDay) -> some View {
        let isLarge: Bool = typeSize.isAccessibilitySize
        let tags: [Z2WeekPlate.Tag] = isLarge ? [] : Z2WeekPlate.tags(plate, texts: tagTexts, side: Self.plateSide,
                                                                     food: Z2PlateRing.foodRadius(side: Self.plateSide))
        let onPlate: Set<UUID> = Set(tags.map { $0.id })
        return VStack(spacing: style.spacing.m) {
            Z2PlateRing(plate: plate, side: Self.plateSide, photos: photos)
                .overlay(alignment: .topLeading) {
                    ForEach(tags) { tag in
                        tagView(tag).offset(x: tag.frame.minX, y: tag.frame.minY)
                    }
                }
                .allowsHitTesting(false)
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(spoken(onPlate))
                .accessibilityHidden(tags.isEmpty)
            ForEach(parts.filter { !onPlate.contains($0.id) }) { partRow($0) }
        }
    }

    /// Die Schilder in der Reihenfolge des Tages.
    private func spoken(_ ids: Set<UUID>) -> String {
        let shown: [Z2WeekPlate.Part] = parts.filter { ids.contains($0.id) }
        return shown.map { T($0.kind.titleKey) + ": " + energyText($0) }.joined(separator: ", ")
    }

    /// Text und Breite der Schilder.
    private var tagTexts: [UUID: (title: String, value: String, width: CGFloat)] {
        var out: [UUID: (title: String, value: String, width: CGFloat)] = [:]
        for part in parts {
            let title: String = T(part.kind.titleKey)
            let value: String = energyText(part)
            let wide: CGFloat = max(Z2PlateRing.width(of: title, size: Self.tagSize), Z2PlateRing.width(of: value, size: Self.tagSize))
            out[part.id] = (title: title, value: value, width: wide.rounded(.up) + 8)
        }
        return out
    }

    private func energyText(_ part: Z2WeekPlate.Part) -> String {
        Z2Units.sentence("gp300.range.eaten", Z2Balance.energy(part.kcal))
    }

    private func tagView(_ tag: Z2WeekPlate.Tag) -> some View {
        VStack(spacing: 0) {
            Text(verbatim: tag.title).fontWeight(.semibold).foregroundColor(style.primaryText.color)
            Text(verbatim: tag.value).monospacedDigit().foregroundColor(style.secondaryText.color)
        }
        .font(.system(size: Self.tagSize)) // fest, der Teller wächst nicht mit
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .frame(width: tag.frame.width, height: tag.frame.height)
        .background(style.card.color, in: RoundedRectangle(cornerRadius: style.spacing.s, style: .continuous))
    }

    private func partRow(_ part: Z2WeekPlate.Part) -> some View {
        Z2TwoPart(alignment: .firstTextBaseline, minGap: style.spacing.s) {
            Text(T(part.kind.titleKey)).foregroundColor(style.primaryText.color)
        } trailing: {
            Text(energyText(part)).monospacedDigit().foregroundColor(style.secondaryText.color)
        }
        .font(.body)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var line: some View { Rectangle().fill(style.cardBorder.color).frame(height: 1) }

    private func row(_ title: String, _ value: String) -> some View {
        Z2TwoPart(alignment: .firstTextBaseline, minGap: style.spacing.s) {
            Text(title).multilineTextAlignment(.leading)
        } trailing: {
            Text(value).monospacedDigit().fontWeight(.medium)
        }
        .font(.body)
        .foregroundColor(style.primaryText.color)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, minHeight: 54, alignment: .leading)
        .overlay(alignment: .top) { line }
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder private func bmiRow(_ bmi: Double) -> some View {
        if let onExplainBmi {
            Button(action: onExplainBmi) { bmiLabel(bmi) }
                .buttonStyle(.plain)
                .accessibilityHint(T("z2.bmi.link"))
        } else {
            bmiLabel(bmi)
        }
    }

    private func bmiLabel(_ bmi: Double) -> some View {
        let bands: [String] = ["ns.bmi.band0", "ns.bmi.band1", "ns.bmi.band2", "ns.bmi.band3"]
        return Z2TwoPart(minGap: style.spacing.s) {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("ns.bmi.title")).font(.body).foregroundColor(style.primaryText.color)
                Text(T("gp376.bmi.line", T(bands[NewProgressSummary.bmiBand(bmi)])))
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
                    .multilineTextAlignment(.leading)
                if onExplainBmi != nil {
                    Text(T("z2.bmi.link")).font(.subheadline.weight(.semibold)).foregroundColor(style.accentTint.color)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        } trailing: {
            Text(bmi.formatted(.number.precision(.fractionLength(1)).locale(AppLanguage.locale)))
                .font(.body.weight(.medium))
                .monospacedDigit()
                .foregroundColor(style.primaryText.color)
        }
        .padding(.vertical, style.spacing.s)
        .frame(maxWidth: .infinity, minHeight: 54, alignment: .leading)
        .contentShape(Rectangle())
        .overlay(alignment: .top) { line }
        .accessibilityElement(children: .combine)
    }
}
