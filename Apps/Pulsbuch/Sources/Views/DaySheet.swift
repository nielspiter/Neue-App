import SwiftUI
import SwiftData
import PhotoCore

/// Ein Tag mit jeder einzelnen Messung nebeneinander auf einer Skala. Antippen öffnet sie zum Ändern.
struct DaySheet: View {
    let day: Date
    @Environment(People.self) private var people
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Query(sort: \Reading.date) private var everyone: [Reading]
    @State private var editing: Reading?

    init(day: Date) { self.day = day }

    private var isLarge: Bool { dynamicTypeSize.isAccessibilitySize }
    private var target: TargetRange? { people.active.homeTarget }

    private var readings: [Reading] {
        everyone.alive.filter { $0.person == people.activeID && Calendar.current.isDate($0.wallDate, inSameDayAs: day) }
            .sorted { $0.wallDate < $1.wallDate }
    }

    var body: some View {
        let shown = readings
        VStack(spacing: 0) {
            head
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if isLarge { stacked(shown) } else { chart(shown) }
                    means(shown)
                    if Insights.hidesVeryHigh(shown.map(\.value), target: target) { SingleHighNote().padding(.top, 12) }
                    remarks(shown)
                    if people.active.practiceTarget != nil { PracticeReason(person: people.active).padding(.top, 12) }
                    Text(target.map { T("day.hint.goal", "\($0.systolicBelow)/\($0.diastolicBelow)") } ?? T("day.hint"))
                        .font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 12)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Praxis.gutter)
                .padding(.top, 14)
                .padding(.bottom, 24)
            }
            .scrollBounceBehavior(.basedOnSize)
            UndoBar()
        }
        .background(Praxis.paper.ignoresSafeArea())
        .tint(Praxis.ink)
        .presentationDetents(isLarge ? [.large] : [.fraction(0.72), .large])
        .presentationDragIndicator(.visible)
        .presentationCornerRadius(32)
        .fullScreenCover(item: $editing) { EntryView(existing: $0) }
        // Letzte Messung des Tages gelöscht oder auf einen anderen Tag gelegt: nichts mehr zu zeigen.
        .onChange(of: shown.isEmpty) { _, isEmpty in if isEmpty { dismiss() } }
    }

    private var head: some View {
        HStack(spacing: 12) {
            Text(day.longDay).font(Praxis.text(22, .semibold, relativeTo: .title2, max: 34)).foregroundStyle(Praxis.ink)
                .lineLimit(2).minimumScaleFactor(0.7)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 0)
            Button { dismiss() } label: { PillLabel(text: T("common.done")) }.buttonStyle(.plain)
        }
        .frame(minHeight: 52)
        .padding(.horizontal, Praxis.gutter)
        .padding(.top, 20)
    }

    // MARK: Zeichnung

    private struct Column: Identifiable {
        let id: Int
        let reading: Reading
        let value: ReadingValue
    }

    /// Alle Messungen des Tages auf einer Skala, beide Ziele gehören dazu.
    private struct Scale {
        let top: Int
        let unit: CGFloat
        let target: TargetRange?
        let height: CGFloat

        init(_ values: [ReadingValue], target: TargetRange?, height: CGFloat) {
            let highest = max(values.map(\.systolic).max() ?? 140, target?.systolicBelow ?? 0)
            let lowest = min(values.map(\.diastolic).min() ?? 80, target?.diastolicBelow ?? 999)
            top = highest
            unit = height / CGFloat(max(highest - lowest, 1))
            self.target = target
            self.height = height
        }

        func y(_ value: Double) -> CGFloat { CGFloat(Double(top) - value) * unit }
    }

    private struct PartColumns: Identifiable {
        let part: Daypart
        let columns: [Column]
        var id: Daypart { part }
    }

    private func groups(_ shown: [Reading]) -> [PartColumns] {
        let columns = shown.enumerated().map { Column(id: $0.offset, reading: $0.element, value: $0.element.value) }
        return [Daypart.night, .morning, .daytime, .evening].compactMap { part in
            let found = columns.filter { $0.value.daypart == part }
            guard !found.isEmpty else { return nil }
            return PartColumns(part: part, columns: found)
        }
    }

    /// Nebeneinander, bei mehr als vier Messungen waagerecht rollbar.
    @ViewBuilder
    private func chart(_ shown: [Reading]) -> some View {
        let width: CGFloat = 88
        let drawing = VStack(alignment: .leading, spacing: 22) {
            HStack(spacing: 0) {
                ForEach(groups(shown)) { group in
                    Text(group.part.title).font(Praxis.text(17, .semibold)).foregroundStyle(Praxis.ink)
                        .lineLimit(1).minimumScaleFactor(0.6)
                        .padding(.trailing, 6)
                        .frame(width: width * CGFloat(group.columns.count), alignment: .leading)
                }
            }
            figures(groups(shown).flatMap(\.columns), scale: Scale(shown.map(\.value), target: target, height: 168), width: width)
        }
        if shown.count > 4 {
            ScrollView(.horizontal) { drawing.padding(.bottom, 8) }
        } else {
            drawing
        }
    }

    /// Größte Schrift: die Tageszeiten untereinander.
    private func stacked(_ shown: [Reading]) -> some View {
        let scale = Scale(shown.map(\.value), target: target, height: 200)
        return VStack(alignment: .leading, spacing: 30) {
            ForEach(groups(shown)) { group in
                VStack(alignment: .leading, spacing: 16) {
                    Text(group.part.title).font(Praxis.text(17, .semibold)).foregroundStyle(Praxis.ink)
                    ScrollView(.horizontal) { figures(group.columns, scale: scale, width: 164) }
                        .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
                }
            }
        }
    }

    private func figures(_ columns: [Column], scale: Scale, width: CGFloat) -> some View {
        let digit = InkMetrics("0", size: numberSize).height
        let places = columns.map { Self.places(span($0.value, scale), digit: digit, height: scale.height) }
        // Eine Zahl über der oberen oder unter der unteren Grenze braucht am Rand etwas mehr Platz.
        let lead = max(-(places.map { $0.upper }.min() ?? 0), 0)
        let tail = max((places.map { $0.lower }.max() ?? 0) + digit - scale.height, 0)
        let spans = columns.map { span($0.value, scale, lead: lead) }
        return HStack(alignment: .top, spacing: 0) {
            ForEach(columns) { column in
                Button { editing = column.reading } label: { figure(column.value, scale: scale, lead: lead, tail: tail) }
                    .buttonStyle(.plain)
                    .frame(width: width, alignment: .leading)
                    .accessibilityHint(T("history.edit"))
            }
        }
        .background {
            GoalZonesView(zones: scale.target.map { goal in
                GoalZones(goal, spans: spans, bottom: lead + scale.height + tail + 5) { lead + scale.y($0) }
            })
        }
    }

    private func span(_ item: ReadingValue, _ scale: Scale, lead: CGFloat = 0) -> BarSpan {
        BarSpan(systolic: item.systolic, diastolic: item.diastolic, width: 12, target: target) { lead + scale.y($0) }
    }

    private func figure(_ item: ReadingValue, scale: Scale, lead: CGFloat, tail: CGFloat) -> some View {
        let span = self.span(item, scale)
        let places = Self.places(span, digit: InkMetrics("0", size: numberSize).height, height: scale.height)
        let time = item.date.shown(date: .omitted, time: .shortened)
        let pulse = item.hasPulse ? T("today.pulse", item.pulse) : ""
        return VStack(alignment: .leading, spacing: 2) {
            ZStack(alignment: .topLeading) {
                StrokeBar(span: span, part: item.daypart).offset(y: span.top)
                number(item.systolic, isOver: span.check.isUpperOver).offset(x: 17, y: places.upper)
                number(item.diastolic, isOver: span.check.isLowerOver).offset(x: 17, y: places.lower)
            }
            .frame(height: scale.height, alignment: .topLeading)
            .padding(.top, lead)
            .padding(.bottom, tail + 10)
            Text(time).font(Praxis.text(17)).foregroundStyle(Praxis.ink)
            Text(pulse).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Spoken.mean(Average(systolic: item.systolic, diastolic: item.diastolic), target: target,
                                        meta: pulse.isEmpty ? time : "\(time), \(pulse)"))
        .accessibilityAddTraits(.isButton)
    }

    private func number(_ value: Int, isOver: Bool) -> some View {
        InkNumber(value, size: numberSize, isOver: isOver)
        .padding(.horizontal, 3)
    }

    private var numberSize: CGFloat { isLarge ? 40 : 24 }

    /// Der obere Wert steht am oberen Ende des Strichs, der untere am unteren. Bei kurzen Strichen rücken sie auseinander. Keine Zahl sitzt
    /// auf einer Grenze: Was im Ziel ist, steht ganz darunter in seinem Bereich, was nicht, ganz darüber.
    static func places(_ span: BarSpan, digit: CGFloat, height: CGFloat) -> (upper: CGFloat, lower: CGFloat) {
        if let upperLine = span.upperLine, let lowerLine = span.lowerLine {
            let upper = clear(span.top, of: upperLine, isOver: span.check.isUpperOver, digit: digit)
            let lower = clear(span.top + span.height - digit, of: lowerLine, isOver: span.check.isLowerOver, digit: digit)
            // Nur bei sehr eng gesetzten Zielen ist dafür kein Platz; dann gelten die Enden des Strichs.
            if lower - upper >= digit + 8 { return (upper, lower) }
        }
        let upper = span.top
        let lower = max(span.top + span.height - digit, upper + digit + 8)
        let excess = max(lower + digit - height, 0)
        return (upper - excess, lower - excess)
    }

    /// Oberkante einer Zahl, die auf ihrer Seite der Linie bleibt.
    private static func clear(_ place: CGFloat, of line: CGFloat, isOver: Bool, digit: CGFloat) -> CGFloat {
        isOver ? min(place, line - lineGap - digit) : max(place, line + lineGap)
    }

    /// Luft zwischen Zahl und Grenze.
    static let lineGap: CGFloat = 5

    // MARK: Mittel

    /// Das Mittel je Tageszeit, so wie es im Verlauf steht, und wie viele der einzelnen Messungen im Ziel sind.
    private func means(_ shown: [Reading]) -> some View {
        let found = groups(shown).filter { $0.columns.count > 1 }
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(found) { group in
                let values = group.columns.map(\.value)
                if let mean = Insights.average(values) {
                    LedgerRow(label: "\(group.part.title), \(T("history.meanof", mean.count))") { meanValue(mean, values) }
                }
            }
        }
        .padding(.top, found.isEmpty ? 0 : 18)
    }

    private func meanValue(_ mean: Average, _ values: [ReadingValue]) -> some View {
        let check = target?.check(mean) ?? TargetCheck()
        let missed = target.map { Insights.hiddenByMean(values, mean: mean, target: $0) } ?? 0
        return VStack(alignment: .trailing, spacing: 2) {
            PairText.make(mean.shown(target), check: check).font(Praxis.text(20, max: 40))
            if missed > 0 {
                Text(T("history.single", values.count - missed, values.count)).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
            }
        }
        .padding(.vertical, 6)
    }

    // MARK: Notizen

    @ViewBuilder
    private func remarks(_ shown: [Reading]) -> some View {
        let items = shown.map(\.value).filter { !Insights.remarks($0).isEmpty }
        if !items.isEmpty {
            VStack(alignment: .leading, spacing: 8) {
                // Stehen darüber Mittel, schließt deren letzte Zeile schon mit einer Linie ab.
                if !groups(shown).contains(where: { $0.columns.count > 1 }) {
                    Rectangle().fill(Praxis.line).frame(height: 1).padding(.bottom, 6)
                }
                ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Text(item.date.shown(date: .omitted, time: .shortened)).foregroundStyle(Praxis.mute)
                        Text(Insights.remarks(item)).foregroundStyle(Praxis.ink)
                    }
                    .font(Praxis.text(17))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityElement(children: .combine)
                }
            }
            .padding(.top, 18)
        }
    }
}
