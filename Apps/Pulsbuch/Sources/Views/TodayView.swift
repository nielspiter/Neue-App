import SwiftUI
import SwiftData
import PhotoCore

/// Startseite „Heute“: die neueste Messung groß mit dem eigenen Ziel, darunter die letzten sieben Tage und was heute noch ansteht
/// (Messwoche: je 2 Werte morgens und abends). Keine Deutung: nur Vergleich mit dem selbst eingetragenen Ziel.
struct TodayView: View {
    let readings: [Reading]
    let onAdd: () -> Void
    let onGuide: () -> Void
    let onReport: () -> Void
    @Environment(People.self) private var people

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
                VStack(alignment: .leading, spacing: 18) {
                    latest(now: now)
                    if let due { secondReading(due, now: now) }
                    if readings.isEmpty { emptyState } else { week(values, now: now) }
                    VStack(alignment: .leading, spacing: 4) {
                        Button(T("guide.open"), action: onGuide).buttonStyle(QuietButtonStyle())
                        NotADoctorLine()
                    }
                }
                .padding(.horizontal, Praxis.gutter)
                .padding(.top, 6)
                .padding(.bottom, 32)
            }
            .softEdges()
            Button(action: onAdd) { Text(due == nil ? T("entry.add") : T("entry.add.second")) }
                .buttonStyle(ActionButtonStyle())
                .accessibilityIdentifier("today.add")
                .padding(.horizontal, Praxis.gutter)
                .padding(.bottom, 10)
        }
    }

    // MARK: Neueste Messung

    private func latest(now: Date) -> some View {
        let last = readings.first
        return VStack(alignment: .leading, spacing: 14) {
            if let last {
                Text(Self.caption(last.value, now: now))
                    .font(Praxis.text(17)).foregroundStyle(Praxis.mute)
                    .fixedSize(horizontal: false, vertical: true)
                if Insights.isVeryHigh(systolic: last.systolic, diastolic: last.diastolic),
                   now.timeIntervalSince(last.date) < 24 * 3600 { VeryHighNotice() }
            }
            // Dieselbe Ansicht mit und ohne Messung: So wächst auch der allererste Strich.
            MeasureColumn(value: last.map { MeasureColumn.Stroke(systolic: $0.systolic, diastolic: $0.diastolic) },
                          target: target, trigger: last?.date)
            if last != nil {
                Text(target.map { T("today.goal", $0.text) } ?? T("today.goal.none"))
                    .font(Praxis.text(16, relativeTo: .subheadline)).foregroundStyle(Praxis.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// „Zuletzt 7:42 · Puls 68“
    static func caption(_ reading: ReadingValue, now: Date) -> String {
        let time = T("today.latest", when(reading.date, now: now))
        return reading.hasPulse ? time + " · " + T("today.pulse", reading.pulse) : time
    }

    /// Heute nur die Uhrzeit, sonst mit Tag. Sonst sähe eine alte Messung wie eine von heute aus.
    static func when(_ date: Date, now: Date, calendar: Calendar = .current) -> String {
        let time = date.shown(date: .omitted, time: .shortened)
        return calendar.isDate(date, inSameDayAs: now) ? time : "\(date.weekdayDay), \(time)"
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("today.empty.title")).font(Praxis.text(24, .semibold, relativeTo: .title2)).foregroundStyle(Praxis.ink)
            Text(T("today.empty.message")).font(Praxis.text(17)).foregroundStyle(Praxis.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Was heute noch ansteht

    private func secondReading(_ due: Date, now: Date) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(now < due ? T("second.wait", due.shown(date: .omitted, time: .shortened)) : T("second.now"))
                .font(Praxis.text(20, .semibold, relativeTo: .title3)).foregroundStyle(Praxis.ink)
            Text(T("second.why")).font(Praxis.text(16, relativeTo: .subheadline)).foregroundStyle(Praxis.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    // MARK: Die Woche

    private func week(_ values: [ReadingValue], now: Date) -> some View {
        let days = Insights.week(values, now: now)
        let isFull = Insights.hasFullWeek(values, now: now)
        return VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text(isFull ? T("week.done") : T("week.title"))
                    .font(Praxis.text(20, .semibold, relativeTo: .title3)).foregroundStyle(Praxis.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                if isFull { Button(T("week.report"), action: onReport).buttonStyle(QuietButtonStyle()) }
            }
            WeekStrokes(days: Insights.weekColumns(values, now: now))
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("week.spoken", days.filter { $0.morning > 0 }.count, days.filter { $0.evening > 0 }.count))
            dayRows(values, now: now)
        }
        .padding(.top, 8)
    }

    /// Morgens und abends heute: „Eingetragen 7:12“, „Erinnerung 20:00“ oder „noch offen“. Zugleich die Legende der Striche.
    private func dayRows(_ values: [ReadingValue], now: Date) -> some View {
        let today = values.filter { Calendar.current.isDate($0.date, inSameDayAs: now) }
        let plan = ReminderPlan.load()
        return VStack(alignment: .leading, spacing: 12) {
            ForEach([Daypart.morning, Daypart.evening], id: \.self) { part in
                let label = HStack(spacing: 10) {
                    Capsule().fill(part == .morning ? Praxis.data : Praxis.dusk).frame(width: 7, height: 18)
                    Text(part.title).font(Praxis.text(17)).foregroundStyle(Praxis.ink)
                }
                let state = Text(Self.status(part, today: today, plan: plan)).font(Praxis.text(17)).foregroundStyle(Praxis.mute)
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline) { label; Spacer(minLength: 12); state }
                    VStack(alignment: .leading, spacing: 2) { label; state }
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .accessibilityElement(children: .combine)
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
