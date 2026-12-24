import SwiftUI
import SwiftData
import PhotoCore

/// Startseite „Heute“: die Säule mit den letzten sieben Messungen und dem eigenen Ziel, daneben die neuesten Zahlen, darunter
/// was heute noch ansteht und die letzten sieben Tage als Punkte (Messwoche: je 2 Werte morgens und abends).
/// Keine Deutung: nur Vergleich mit dem selbst eingetragenen Ziel.
struct TodayView: View {
    let readings: [Reading]
    let onAdd: () -> Void
    let onGuide: () -> Void
    @Environment(People.self) private var people
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var target: TargetRange? { people.active.target }

    var body: some View {
        // Einmal je Minute neu: Tageswechsel und „zweite Messung“ stimmen auch, wenn die App offen liegen bleibt.
        TimelineView(.everyMinute) { timeline in
            content(now: timeline.date)
        }
        .background(Praxis.paper)
    }

    private func content(now: Date) -> some View {
        let values = readings.map(\.value)
        let due = Insights.secondReadingDue(dates: readings.map(\.date), now: now)
        return VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    PraxisTitle(text: T("tab.today"), sub: now.shown(date: .complete, time: .omitted))
                    if let last = readings.first {
                        latest(last, now: now)
                        if Insights.isVeryHigh(systolic: last.systolic, diastolic: last.diastolic),
                           now.timeIntervalSince(last.date) < 24 * 3600 { VeryHighNotice() }
                    } else {
                        emptyState
                    }
                    if let due { secondReading(due, now: now) }
                    dayRows(values, now: now)
                    if !readings.isEmpty { WeekDots(days: Insights.week(values, now: now)) }
                    VStack(alignment: .leading, spacing: 0) {
                        Button(T("guide.open"), action: onGuide).buttonStyle(QuietButtonStyle())
                        NotADoctorLine()
                    }
                }
                .padding(.horizontal, Praxis.gutter)
                .padding(.top, 8)
                .padding(.bottom, 16)
            }
            Button(action: onAdd) { Text(due == nil ? T("entry.add") : T("entry.add.second")) }
                .buttonStyle(ActionButtonStyle())
                .accessibilityIdentifier("today.add")
                .padding(.horizontal, Praxis.gutter)
                .padding(.vertical, 10)
        }
    }

    // MARK: Neueste Messung

    @ViewBuilder
    private func latest(_ last: Reading, now: Date) -> some View {
        let strokes = readings.prefix(7).reversed().map { MeasureColumn.Stroke(systolic: $0.systolic, diastolic: $0.diastolic) }
        let column = MeasureColumn(strokes: strokes, target: target, trigger: last.date)
        if dynamicTypeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 16) {
                numbers(last, now: now)
                column.frame(height: 240)
            }
        } else {
            HStack(alignment: .top, spacing: 16) {
                column.frame(height: 310)
                numbers(last, now: now).frame(width: 176, alignment: .leading)
            }
        }
    }

    private func numbers(_ last: Reading, now: Date) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("today.latest", Self.when(last.wallDate, now: now)))
                .font(Praxis.text(15, .semibold, relativeTo: .subheadline)).foregroundStyle(Praxis.mute)
                .fixedSize(horizontal: false, vertical: true)
            valueBlock(T("value.top"), "\(last.systolic)", unit: "mmHg", size: 60)
            valueBlock(T("value.bottom"), "\(last.diastolic)", unit: "mmHg", size: 60)
            if last.pulse > 0 { valueBlock(T("value.pulse"), "\(last.pulse)", unit: T("unit.perMinute"), size: 30) }
            Text(target.map { T("today.goal", $0.text) } ?? T("today.goal.none"))
                .font(Praxis.text(14, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    /// Heute nur die Uhrzeit, sonst mit Tag. Sonst sähe eine alte Messung wie eine von heute aus.
    static func when(_ date: Date, now: Date, calendar: Calendar = .current) -> String {
        let time = date.shown(date: .omitted, time: .shortened)
        return calendar.isDate(date, inSameDayAs: now) ? time : "\(date.weekdayDay), \(time)"
    }

    private func valueBlock(_ label: String, _ value: String, unit: String, size: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(label).font(Praxis.text(15, relativeTo: .subheadline)).foregroundStyle(Praxis.mute)
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(value).font(Praxis.number(size, .regular, relativeTo: .largeTitle, max: 96)).foregroundStyle(Praxis.ink)
                    .lineLimit(1).minimumScaleFactor(0.7)
                Text(unit).font(Praxis.text(14, relativeTo: .footnote, max: 28)).foregroundStyle(Praxis.mute)
            }
        }
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("today.empty.title")).font(Praxis.text(22, .semibold, relativeTo: .title2)).foregroundStyle(Praxis.ink)
            Text(T("today.empty.message")).font(Praxis.text(17)).foregroundStyle(Praxis.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, 12)
    }

    // MARK: Was heute noch ansteht

    private func secondReading(_ due: Date, now: Date) -> some View {
        PraxisSheet {
            VStack(alignment: .leading, spacing: 4) {
                Text(now < due ? T("second.wait", due.shown(date: .omitted, time: .shortened)) : T("second.now"))
                    .font(Praxis.text(17, .semibold)).foregroundStyle(Praxis.ink)
                Text(T("second.why")).font(Praxis.text(15, relativeTo: .subheadline)).foregroundStyle(Praxis.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Morgens und abends heute: „Eingetragen 7:12“, „Erinnerung 20:00“ oder „noch offen“.
    private func dayRows(_ values: [ReadingValue], now: Date) -> some View {
        let today = values.filter { Calendar.current.isDate($0.date, inSameDayAs: now) }
        let plan = ReminderPlan.load()
        return VStack(spacing: 0) {
            Rectangle().fill(Praxis.line).frame(height: 1)
            ForEach([Daypart.morning, Daypart.evening], id: \.self) { part in
                LedgerRow(label: part.title) {
                    Text(Self.status(part, today: today, plan: plan))
                        .font(Praxis.text(17, .semibold)).foregroundStyle(Praxis.ink)
                }
            }
        }
    }

    static func status(_ part: Daypart, today: [ReadingValue], plan: ReminderPlan) -> String {
        if let done = today.filter({ $0.daypart == part }).max(by: { $0.date < $1.date }) {
            return T("today.done", done.date.shown(date: .omitted, time: .shortened))
        }
        if let time = plan.timeText(part) { return T("today.reminderAt", time) }
        return T("today.open")
    }
}

/// Die letzten sieben Tage als Punkte: oben morgens, unten abends, je Tag bis zu zwei. Bei sehr großer Schrift als Satz.
struct WeekDots: View {
    let days: [WeekDay]
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var spoken: String {
        T("week.spoken", days.filter { $0.morning > 0 }.count, days.filter { $0.evening > 0 }.count)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("week.title")).font(Praxis.text(17, .semibold)).foregroundStyle(Praxis.ink)
                .accessibilityAddTraits(.isHeader)
            if dynamicTypeSize.isAccessibilitySize {
                Text(spoken).font(Praxis.text(17)).foregroundStyle(Praxis.ink)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Grid(horizontalSpacing: 0, verticalSpacing: 10) {
                    GridRow {
                        Color.clear.frame(width: 1, height: 1)
                        ForEach(days) { item in
                            Text(item.day.weekdayLetter).font(Praxis.text(14, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                                .frame(maxWidth: .infinity)
                        }
                    }
                    row(Daypart.morning.title, color: Praxis.data) { $0.morning }
                    row(Daypart.evening.title, color: Praxis.dusk) { $0.evening }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(spoken)
                Text(T("week.hint")).font(Praxis.text(14, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func row(_ title: String, color: Color, count: @escaping (WeekDay) -> Int) -> some View {
        GridRow {
            Text(title).font(Praxis.text(14, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                .lineLimit(2).frame(width: 74, alignment: .leading)
            ForEach(days) { item in
                HStack(spacing: 4) {
                    dot(count(item) >= 1, color)
                    dot(count(item) >= 2, color)
                }
                .frame(maxWidth: .infinity)
            }
        }
    }

    private func dot(_ filled: Bool, _ color: Color) -> some View {
        Circle()
            .fill(filled ? color : Color.clear)
            .overlay { Circle().strokeBorder(filled ? color : Praxis.faint, lineWidth: 1) }
            .frame(width: 11, height: 11)
    }
}
