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
        /// Breite von „≈ 19 g drüber“ hinter dem Balken, in zwei Zeilen; 0 = keine Beschriftung.
        var label: CGFloat = 0
    }

    /// Abstand zwischen der Grenzlinie und der Dose davor.
    static let lineGap: CGFloat = 3
    /// An einem Tag über der Grenze läuft derselbe Balken über die Linie hinaus; daneben bleibt nur ein feiner Spalt.
    static let overGap: CGFloat = 1.5
    /// Abstand zwischen Balken und einer Beschriftung dahinter.
    static let labelGap: CGFloat = 6

    /// Breite des Teils über der Grenze, im selben Maßstab wie davor.
    static func overWidth(_ bar: Bar, unit: CGFloat) -> CGFloat {
        guard let limit = bar.limit, bar.net > limit else { return 0 }
        return max(CGFloat(bar.net - limit) * unit - overGap, 3)
    }

    /// „≈ 19 g“ und darunter „drüber“: So bleibt neben dem Balken mehr Platz für den Maßstab.
    static func twoLines(_ text: String) -> String {
        guard let end = text.range(of: "g ") else { return text }
        return String(text[..<end.lowerBound]) + "g\n" + String(text[end.upperBound...])
    }

    /// Punkte je Gramm: so groß wie möglich, aber jeder Balken bleibt samt Beschriftung dahinter in `room`.
    static func unit(_ bars: [Bar], open: Double = 0, room: CGFloat) -> CGFloat {
        let largest: Double = bars.reduce(max(open, 1)) { max($0, $1.net, $1.limit ?? 0) }
        // Ein Punkt Luft, damit die Linie am rechten Rand ganz zu sehen ist.
        var unit: CGFloat = max(room - 1, 1) / CGFloat(largest)
        for bar in bars where bar.label > 0 {
            let space: CGFloat = max(room - bar.label - labelGap, room * 0.3)
            unit = min(unit, space / CGFloat(max(bar.net, 1)))
        }
        return unit
    }
}

/// Wo „gegessen“ und „frei“ in den Balken stehen: am ersten Tag, an dem beide Platz haben, sonst jedes Wort am ersten Tag, an dem es passt.
/// So erklärt sich das Bild an Ort und Stelle, ohne Legende und ohne Wiederholung.
struct WeekWords: Equatable {
    var eaten: Int?
    var free: Int?
    /// Luft links und rechts eines Worts.
    static let side: CGFloat = 8

    struct Parts {
        /// Breite des gefüllten und des leeren Teils; leer = 0, wenn der Tag über der Grenze liegt oder keine hat.
        let filled: CGFloat
        let empty: CGFloat
    }

    static func place(_ parts: [Parts], eaten: CGFloat, free: CGFloat) -> WeekWords {
        func fitsEaten(_ part: Parts) -> Bool { part.filled >= eaten + 2 * side }
        func fitsFree(_ part: Parts) -> Bool { part.empty >= free + side }
        if let both = parts.firstIndex(where: { fitsEaten($0) && fitsFree($0) }) { return WeekWords(eaten: both, free: both) }
        return WeekWords(eaten: parts.firstIndex(where: fitsEaten), free: parts.firstIndex(where: fitsFree))
    }
}

extension String {
    /// „net carbs“ als Überschrift: „Net carbs“.
    var firstUppercase: String { self.prefix(1).uppercased() + String(self.dropFirst()) }
}

/// Neue Gestaltung des Verlaufs: je Tag eine flache Dose, einfarbig gefüllt bis zum gegessenen Wert. Eine durchgehende, beschriftete
/// Linie zeigt die Grenze; was darüber liegt, läuft im selben Maßstab heller darüber hinaus, der Betrag steht schlicht daneben.
/// Was gegessen und was frei ist, steht einmal in den Balken selbst (`WeekWords`).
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
        let label: CGFloat = namesOver(day) && !isLarge ? overLabelWidth(day) : 0
        return WeekScale.Bar(net: day.netCarbs, limit: shownLimit(day), label: label)
    }

    private func overLabelWidth(_ day: DaySummary) -> CGFloat {
        WeekScale.twoLines(overText(day)).split(separator: "\n").map { width(of: String($0)) }.max() ?? 0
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

    private var eatenWord: String { T("today.meals").lowercased() }
    private var freeWord: String { T("box.free.word") }
    /// Nie höher als der Balken.
    private var wordSize: CGFloat { min(labelSize, barHeight * 0.5) }

    private func wordWidth(_ text: String) -> CGFloat {
        let font = UIFont.systemFont(ofSize: wordSize, weight: .semibold)
        return ((text as NSString).size(withAttributes: [.font: font]).width * 1.03).rounded(.up)
    }

    private func words(unit: CGFloat) -> WeekWords {
        let parts: [WeekWords.Parts] = days.map { (day: DaySummary) -> WeekWords.Parts in
            guard let limit = shownLimit(day), day.hasMeals else { return WeekWords.Parts(filled: 0, empty: 0) }
            let edge: CGFloat = CGFloat(limit) * unit - WeekScale.lineGap
            let filled: CGFloat = min(CGFloat(day.netCarbs) * unit, edge)
            return WeekWords.Parts(filled: filled, empty: isOver(day) ? 0 : edge - filled)
        }
        return WeekWords.place(parts, eaten: wordWidth(eatenWord), free: wordWidth(freeWord))
    }

    private func word(_ text: String, color: Color) -> some View {
        Text(text).font(.system(size: wordSize, weight: .semibold)).foregroundStyle(color).lineLimit(1).fixedSize()
    }

    private func chart(_ day: DaySummary) -> some View {
        GeometryReader { geo in
            let unit: CGFloat = self.unit(room: geo.size.width)
            let words: WeekWords = self.words(unit: unit)
            let index: Int? = days.firstIndex { $0.day == day.day }
            ZStack(alignment: .leading) {
                if let limit = shownLimit(day) {
                    let edge: CGFloat = CGFloat(limit) * unit
                    box(day, edge: edge, unit: unit)
                    if let index, index == words.eaten {
                        word(eatenWord, color: .white).offset(x: WeekWords.side + 2)
                    }
                    if let index, index == words.free {
                        word(freeWord, color: Tone.quiet)
                            .frame(width: max(edge - WeekScale.lineGap - CGFloat(day.netCarbs) * unit, 0))
                            .offset(x: CGFloat(day.netCarbs) * unit)
                    }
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
        let gap: CGFloat = isOver(day) ? WeekScale.overGap : WeekScale.lineGap
        let width: CGFloat = max(edge - gap, 8)
        let filled: CGFloat = day.netCarbs < BoxLayout.smallestMeal ? 0 : min(CGFloat(day.netCarbs) * unit, width)
        let right: CGFloat = isOver(day) ? 0 : Self.radius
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
        let start: CGFloat = edge + WeekScale.overGap
        let right: CGFloat = min(Self.radius, width / 2)
        UnevenRoundedRectangle(topLeadingRadius: 0, bottomLeadingRadius: 0, bottomTrailingRadius: right, topTrailingRadius: right, style: .continuous)
            .fill(rules.marksOver ? Tone.over : Tone.accent)
            .frame(width: width, height: barHeight)
            .offset(x: start)
        if bar.label > 0 {
            Text(WeekScale.twoLines(overText(day)))
                .font(.system(size: labelSize, weight: .semibold))
                .foregroundStyle(Tone.text)
                .lineLimit(2)
                .fixedSize()
                .frame(width: bar.label, alignment: .leading)
                .offset(x: start + width + WeekScale.labelGap)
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
