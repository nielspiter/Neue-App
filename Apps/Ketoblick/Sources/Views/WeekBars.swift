import SwiftUI
import UIKit
import PhotoCore

/// Kleine iPhones (SE): Dort ist die Dose etwas niedriger.
@MainActor
enum SmallPhone {
    static var isCurrent: Bool { UIScreen.main.bounds.height < 700 }
}

/// Was der Verlauf in der neuen Gestaltung zeigen darf.
struct WeekRules: Equatable {
    /// Linie mit der Tagesgrenze. Nicht bei einer Essstörung und nicht bei niedrigem Gewicht.
    let showsLine: Bool
    /// Was über der Grenze liegt, farblich abgesetzt und mit Betrag. Nur ohne jeden Schutz-Hinweis.
    let marksOver: Bool

    init(plan: KetoPlan?) {
        let isSensitive: Bool = plan.map { $0.edCaution || $0.lowBMI } ?? false
        showsLine = !isSensitive
        marksOver = plan.map { $0.showsRewards && !$0.hasCaution } ?? true
    }
}

/// Gemeinsamer Maßstab der sieben Tage.
enum WeekScale {
    struct Bar: Equatable {
        let net: Double
        var limit: Double?
        /// Platz für „≈ 19 g drüber“; 0 = keine Beschriftung.
        var label: CGFloat = 0
    }

    /// Abstand zwischen der Grenzlinie und den Flächen links und rechts davon.
    static let lineGap: CGFloat = 3
    /// Abstand zwischen Balken und einer Beschriftung dahinter.
    static let labelGap: CGFloat = 6

    /// Breite des Teils über der Grenze.
    static func overWidth(_ bar: Bar, unit: CGFloat) -> CGFloat {
        guard let limit = bar.limit, bar.net > limit else { return 0 }
        return max(CGFloat(bar.net - limit) * unit - lineGap, 3)
    }

    /// Die Beschriftung steht im abgesetzten Teil, wenn sie ganz hineinpasst, sonst dahinter.
    static func labelIsInside(_ bar: Bar, unit: CGFloat) -> Bool { overWidth(bar, unit: unit) >= bar.label }

    /// Punkte je Gramm: so groß wie möglich, aber jeder Balken bleibt samt Beschriftung in `room`.
    static func unit(_ bars: [Bar], open: Double = 0, room: CGFloat) -> CGFloat {
        let largest: Double = bars.reduce(max(open, 1)) { max($0, $1.net, $1.limit ?? 0) }
        // Ein Punkt Luft, damit die Linie am rechten Rand ganz zu sehen ist.
        var unit: CGFloat = max(room - 1, 1) / CGFloat(largest)
        // Ein kleinerer Maßstab kann eine andere Beschriftung nach draußen schieben, daher so oft wie Balken.
        for _ in bars {
            for bar in bars where bar.label > 0 && !labelIsInside(bar, unit: unit) {
                let space: CGFloat = max(room - bar.label - labelGap, room * 0.3)
                unit = min(unit, space / CGFloat(bar.net))
            }
        }
        return unit
    }
}

/// Neue Gestaltung des Verlaufs: je Tag eine flache Dose, einfarbig gefüllt bis zum gegessenen Wert. Eine durchgehende, beschriftete
/// Linie zeigt die Grenze; was darüber liegt, steht abgesetzt dahinter und nennt seinen Betrag.
struct WeekBars: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let days: [DaySummary]
    let rules: WeekRules
    /// Stufe („passt“, „mehr als geplant“) mit vorlesen.
    let showsLevel: Bool

    @ScaledMetric(relativeTo: .body) private var dayWidth: CGFloat = 68
    @ScaledMetric(relativeTo: .body) private var textHeight: CGFloat = 44
    @ScaledMetric(relativeTo: .footnote) private var labelSize: CGFloat = 13

    private static let radius: CGFloat = 10

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var barHeight: CGFloat { isLarge ? 40 : SmallPhone.isCurrent ? 32 : 38 }
    private var rowHeight: CGFloat { max(SmallPhone.isCurrent ? 46 : 60, textHeight) }

    private func shownLimit(_ day: DaySummary) -> Double? { rules.showsLine ? day.limit : nil }
    private func isOver(_ day: DaySummary) -> Bool { shownLimit(day) != nil && day.hasMeals && day.light != .green }
    private func namesOver(_ day: DaySummary) -> Bool { rules.marksOver && isOver(day) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(days.indices, id: \.self) { index in
                if let limit = newLimit(at: index) { budgetLabel(limit) }
                row(days[index])
            }
        }
    }

    /// Die Linie ist beschriftet, wo sie beginnt und wo sich die Grenze in der Woche geändert hat.
    private func newLimit(at index: Int) -> Double? {
        guard let value = shownLimit(days[index]) else { return nil }
        if index > 0, shownLimit(days[index - 1]) == value { return nil }
        return value
    }

    // MARK: Maßstab

    private func scaleBar(_ day: DaySummary) -> WeekScale.Bar {
        let label: CGFloat = namesOver(day) && !isLarge ? width(of: overText(day)) + 8 : 0
        return WeekScale.Bar(net: day.netCarbs, limit: shownLimit(day), label: label)
    }

    private func unit(room: CGFloat) -> CGFloat {
        let hasLine: Bool = days.contains { shownLimit($0) != nil }
        let most: Double = days.map(\.netCarbs).max() ?? 0
        return WeekScale.unit(days.map { scaleBar($0) }, open: hasLine ? 0 : BoxScale.open(most), room: room)
    }

    private func width(of text: String) -> CGFloat {
        let font = UIFont.systemFont(ofSize: labelSize, weight: .semibold)
        return ((text as NSString).size(withAttributes: [.font: font]).width * 1.03).rounded(.up)
    }

    // MARK: Linie

    @ViewBuilder
    private func budgetLabel(_ limit: Double) -> some View {
        let text: String = T("week.budget", limit.whole)
        if isLarge {
            Text(text)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Tone.text)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 8)
        } else {
            GeometryReader { geo in
                let wide: CGFloat = width(of: text)
                let center: CGFloat = CGFloat(limit) * unit(room: geo.size.width)
                let most: CGFloat = max(geo.size.width - wide, 0)
                Text(text)
                    .font(.system(size: labelSize, weight: .semibold))
                    .foregroundStyle(Tone.text)
                    .lineLimit(1)
                    .frame(width: wide)
                    .offset(x: min(max(center - wide / 2, 0), most))
            }
            .frame(height: labelSize * 1.5)
            .padding(.leading, dayWidth)
        }
    }

    // MARK: Tag

    @ViewBuilder
    private func row(_ day: DaySummary) -> some View {
        Group {
            if isLarge {
                VStack(alignment: .leading, spacing: 4) {
                    VStack(alignment: .leading, spacing: 0) {
                        (weekday(day) + Text("  ") + Text(sum(day))).font(.body)
                        if namesOver(day) { Text(overText(day)).font(.footnote) }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    chart(day).frame(height: barHeight + 12)
                }
                .padding(.bottom, 12)
            } else {
                HStack(spacing: 0) {
                    VStack(alignment: .leading, spacing: 0) {
                        (weekday(day) + Text(" ") + Text(number(day)).foregroundColor(Tone.mute)).font(.body)
                        Text(sum(day)).font(.subheadline.weight(.semibold)).monospacedDigit()
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(width: dayWidth - 6, alignment: .leading)
                    .padding(.trailing, 6)
                    chart(day)
                }
                .frame(height: rowHeight)
            }
        }
        .foregroundStyle(Tone.text)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken(day))
    }

    private func chart(_ day: DaySummary) -> some View {
        GeometryReader { geo in
            let unit: CGFloat = self.unit(room: geo.size.width)
            ZStack(alignment: .leading) {
                if let limit = shownLimit(day) {
                    let edge: CGFloat = CGFloat(limit) * unit
                    box(day, edge: edge, unit: unit)
                    if isOver(day) { over(day, edge: edge, unit: unit) }
                    Rectangle()
                        .fill(Tone.text)
                        .frame(width: 1.5, height: geo.size.height)
                        .offset(x: edge - 0.75)
                } else if day.netCarbs >= BoxLayout.smallestMeal {
                    RoundedRectangle(cornerRadius: Self.radius, style: .continuous)
                        .fill(Tone.accent)
                        .frame(width: max(CGFloat(day.netCarbs) * unit, 6), height: barHeight)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .leading)
        }
    }

    /// Die Dose reicht bis an die Linie und ist so weit gefüllt, wie gegessen wurde.
    private func box(_ day: DaySummary, edge: CGFloat, unit: CGFloat) -> some View {
        let width: CGFloat = max(edge - WeekScale.lineGap, 8)
        let filled: CGFloat = day.netCarbs < BoxLayout.smallestMeal ? 0 : min(CGFloat(day.netCarbs) * unit, width)
        let right: CGFloat = isOver(day) ? 2 : Self.radius
        let shape = UnevenRoundedRectangle(topLeadingRadius: Self.radius, bottomLeadingRadius: Self.radius,
                                           bottomTrailingRadius: right, topTrailingRadius: right, style: .continuous)
        return ZStack(alignment: .leading) {
            Tone.floor
            Tone.accent.frame(width: filled)
        }
        .frame(width: width, height: barHeight)
        .clipShape(shape)
        .overlay { shape.strokeBorder(Tone.accent, lineWidth: 2) }
    }

    /// Der Teil hinter der Linie. Ohne Betrag (Schutz-Hinweis) in derselben Farbe wie davor.
    @ViewBuilder
    private func over(_ day: DaySummary, edge: CGFloat, unit: CGFloat) -> some View {
        let bar: WeekScale.Bar = scaleBar(day)
        let width: CGFloat = WeekScale.overWidth(bar, unit: unit)
        let start: CGFloat = edge + WeekScale.lineGap
        let right: CGFloat = min(Self.radius, width / 2)
        UnevenRoundedRectangle(topLeadingRadius: 2, bottomLeadingRadius: 2, bottomTrailingRadius: right, topTrailingRadius: right, style: .continuous)
            .fill(rules.marksOver ? Tone.over : Tone.accent)
            .frame(width: width, height: barHeight)
            .offset(x: start)
        if bar.label > 0 {
            let isInside: Bool = WeekScale.labelIsInside(bar, unit: unit)
            Text(overText(day))
                .font(.system(size: labelSize, weight: .semibold))
                .foregroundStyle(isInside ? Food.ink : Tone.text)
                .lineLimit(1)
                .frame(width: bar.label)
                .offset(x: isInside ? start + (width - bar.label) / 2 : start + width)
        }
    }

    // MARK: Texte

    private func weekday(_ day: DaySummary) -> Text {
        let name: String = day.day.formatted(Date.FormatStyle.dateTime.weekday(.abbreviated).gregorian)
        return Text(name.replacingOccurrences(of: ".", with: "")).fontWeight(.semibold)
    }

    private func number(_ day: DaySummary) -> String { day.day.formatted(Date.FormatStyle.dateTime.day().gregorian) }

    private func sum(_ day: DaySummary) -> String {
        guard day.hasMeals else { return "–" }
        return day.hasEstimate ? T("unit.g.approx", day.netCarbs.whole) : T("unit.g", day.netCarbs.whole)
    }

    private func overText(_ day: DaySummary) -> String {
        let amount: Double = max(day.netCarbs - (day.limit ?? day.netCarbs), 0)
        return day.hasEstimate ? T("box.overBy.approx", amount.whole) : T("box.overBy", amount.whole)
    }

    private func spoken(_ day: DaySummary) -> String {
        let date: String = day.day.formatted(Date.FormatStyle.dateTime.weekday(.wide).day().month(.wide).gregorian)
        let text: String = day.spoken(date, showsLevel: showsLevel)
        return namesOver(day) ? text + ", " + overText(day) : text
    }
}
