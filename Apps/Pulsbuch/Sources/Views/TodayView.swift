import SwiftUI
import UIKit
import SwiftData
import PhotoCore

/// Startseite „Heute“: Der Strich der neuesten Messung trägt die Seite, zwischen den Zahlen steht der eine Satz zum eigenen Ziel.
/// Darunter die letzten sieben Tage und was heute noch ansteht (Messwoche: je 2 Werte morgens und abends).
/// Keine Deutung: nur Vergleich mit dem selbst eingetragenen Ziel.
struct TodayView: View {
    let readings: [Reading]
    let onAdd: () -> Void
    let onGuide: () -> Void
    let onSettings: () -> Void
    @Environment(People.self) private var people
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var target: TargetRange? { people.active.target }
    private var isLarge: Bool { dynamicTypeSize.isAccessibilitySize }

    var body: some View {
        // Einmal je Minute neu: Tageswechsel und „zweite Messung“ stimmen auch, wenn die App offen liegen bleibt.
        TimelineView(.everyMinute) { timeline in
            content(now: AppClock.at(timeline.date))
        }
        .background(Praxis.paper)
    }

    private func content(now: Date) -> some View {
        let isUrgent = self.isUrgent(now: now)
        // Nach einem sehr hohen Wert gilt der Hinweis (Ruhe, nach 30 Minuten noch einmal), nicht die Pause von einer Minute.
        let due = isUrgent ? nil : Insights.secondReadingDue(dates: readings.map(\.date), now: now)
        return VStack(spacing: 0) {
            PageHead(title: T("tab.today")) {
                RoundButton(symbol: "gearshape", label: T("settings.open"), action: onSettings)
                    .accessibilityIdentifier("settings.open")
            }
            GeometryReader { geo in
                ScrollView {
                    page(now: now, due: due, isUrgent: isUrgent, field: field(geo.size, now: now))
                        .frame(minHeight: geo.size.height, alignment: .top)
                }
                .scrollBounceBehavior(.basedOnSize)
                // Nur wo die Seite rollt, trennt eine Linie sie vom festen Knopf.
                .overlay(alignment: .bottom) {
                    if isLarge || geo.size.height < 230 + Self.aroundField { Rectangle().fill(Praxis.line).frame(height: 1) }
                }
            }
            addButton(due)
                .padding(.horizontal, Praxis.gutter)
                .padding(.top, 10)
                .padding(.bottom, 12)
        }
    }

    /// Alles auf der Seite außer dem großen Strich: Abstände, Woche und Legende.
    private static let aroundField: CGFloat = 292

    /// Wochenbild bei größter Schrift.
    private static let largeWeek: CGFloat = 96

    /// Höhe des großen Strichs: So viel, dass die Seite ohne Rollen passt, auf kleinen iPhones mindestens 230. Bei größter Schrift so,
    /// dass das Wochenbild mit seinen Tagen noch ganz über dem Knopf steht; die Legende beginnt darunter.
    private func field(_ page: CGSize, now: Date) -> CGFloat {
        guard isLarge else { return min(max(page.height - Self.aroundField, 230), 278) }
        let width = page.width - 2 * Praxis.gutter
        func height(_ text: String, _ size: CGFloat) -> CGFloat {
            max(ceil(Praxis.width(text, size) * 1.06 / width), 1) * ceil(UIFont.systemFont(ofSize: size).lineHeight)
        }
        let size = Praxis.size(17, max: 32)
        let caption = readings.first.map { height(Self.caption($0.value, now: now), size) } ?? 0
        let week = height(T("week.title"), size) + 12 + WeekStrokes.height(Self.largeWeek, labelSize: 15)
        return min(max(page.height - (40 + 18 + caption + 20 + week + 8), 236), 314)
    }

    private func isUrgent(now: Date) -> Bool {
        guard let last = readings.first, now.timeIntervalSince(last.date) < 24 * 3600 else { return false }
        return Insights.isVeryHigh(systolic: last.systolic, diastolic: last.diastolic)
    }

    private func page(now: Date, due: Date?, isUrgent: Bool, field: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            newest(now: now, field: field)
            // Die untere Ziel-Linie darf bis 14 unter das Feld reichen und soll nicht an dem kleben, was folgt.
            if isUrgent {
                VeryHighNotice().padding(.top, 40)
            } else if let due {
                SecondReadingBlock(due: due).padding(.top, 40)
            } else if isLarge {
                // Zeit und Puls stehen schon unter dem Feld: Die Woche folgt dicht darauf.
                weekTitle.padding(.top, 20)
                week(now: now).padding(.top, 12)
            } else {
                Spacer(minLength: 40)
                weekTitle
                week(now: now).padding(.top, 16)
            }
        }
        .padding(.horizontal, Praxis.gutter)
        .padding(.bottom, 10)
    }

    private func newest(now: Date, field: CGFloat) -> some View {
        Group {
            if let last = readings.first?.value { latest(last, now: now, field: field) } else { empty(field) }
        }
        .padding(.top, 40)
    }

    /// Solange die Pause läuft, ist der Knopf weiß: tippbar, falls schon gemessen wurde. Danach ist er der Hauptknopf.
    @ViewBuilder
    private func addButton(_ due: Date?) -> some View {
        if let due {
            TimelineView(.periodic(from: due.addingTimeInterval(-Insights.secondReadingPause), by: 1)) { timeline in
                Button(action: onAdd) { Text(T("entry.add.second")) }
                    .buttonStyle(ActionButtonStyle(isPrimary: AppClock.at(timeline.date) >= due))
                    .accessibilityIdentifier("today.add")
            }
        } else {
            Button(action: onAdd) { Text(T("entry.add")) }
                .buttonStyle(ActionButtonStyle())
                .accessibilityIdentifier("today.add")
        }
    }

    // MARK: Neueste Messung

    private func latest(_ last: ReadingValue, now: Date, field: CGFloat) -> some View {
        let meta = Self.caption(last, now: now)
        return VStack(alignment: .leading, spacing: 18) {
            MeasureColumn(value: .init(systolic: last.systolic, diastolic: last.diastolic), daypart: last.daypart, target: target,
                          meta: meta, trigger: readings.first?.date, height: field, isLarge: isLarge)
            if isLarge {
                Text(meta).font(Praxis.text(17, max: 32)).foregroundStyle(Praxis.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityHidden(true)
            }
        }
    }

    /// „Heute 7:40 · Puls 68“
    static func caption(_ reading: ReadingValue, now: Date) -> String {
        let time = when(reading.date, now: now)
        return reading.hasPulse ? time + " · " + T("today.pulse", reading.pulse) : time
    }

    /// Heute „Heute 7:40“, sonst mit Datum. Sonst sähe eine alte Messung wie eine von heute aus.
    static func when(_ date: Date, now: Date, calendar: Calendar = .current) -> String {
        let time = date.shown(date: .omitted, time: .shortened)
        return calendar.isDate(date, inSameDayAs: now) ? "\(T("tab.today"))\u{00A0}\(time)" : "\(date.weekdayDay), \(time)"
    }

    private func empty(_ field: CGFloat) -> some View {
        EmptyColumn(height: field) {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("today.empty.title")).font(Praxis.text(26, .semibold, relativeTo: .title2, max: 38)).foregroundStyle(Praxis.ink)
                Text(T("today.empty.message")).font(Praxis.text(17)).foregroundStyle(Praxis.mute)
                Button(action: onGuide) {
                    HStack(spacing: 6) {
                        Text(T("guide.open")).multilineTextAlignment(.leading)
                        Chevron()
                    }
                }
                .buttonStyle(QuietButtonStyle())
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Die Woche

    private var weekTitle: some View {
        Text(readings.isEmpty ? T("week.first") : T("week.title")).font(Praxis.text(17, .semibold, max: 32)).foregroundStyle(Praxis.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    private func week(now: Date) -> some View {
        let values = readings.map(\.value)
        let days = Insights.week(values, now: now)
        let isEmpty = values.isEmpty
        let columns = isEmpty ? Insights.firstWeek(now: now) : Insights.weekColumns(values, now: now)
        let today = values.filter { Calendar.current.isDate($0.date, inSameDayAs: now) }
        let plan = ReminderPlan.load()
        return VStack(alignment: .leading, spacing: 0) {
            WeekStrokes(days: columns, height: isEmpty ? 8 : (isLarge ? Self.largeWeek : 104), target: isEmpty ? nil : target, today: now)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("week.spoken", days.filter { $0.morning > 0 }.count, days.filter { $0.evening > 0 }.count))
            WeekLegend(morning: Self.status(.morning, today: today, plan: plan), evening: Self.status(.evening, today: today, plan: plan))
                .padding(.top, 12)
        }
    }

    /// „erledigt“, „1 von 2“, die Uhrzeit der Erinnerung oder „noch offen“. Die Uhrzeiten der Messungen stehen im Verlauf.
    static func status(_ part: Daypart, today: [ReadingValue], plan: ReminderPlan) -> DayStatus {
        func same(_ text: String) -> DayStatus { DayStatus(text: text, spoken: text) }
        let count = today.filter { $0.daypart == part }.count
        if count >= Insights.readingsPerSitting { return same(T("today.done")) }
        if count > 0 { return same(T("count.of", count, Insights.readingsPerSitting)) }
        if let time = plan.timeText(part) { return DayStatus(text: time, spoken: T("today.reminderAt", time)) }
        return same(T("today.open"))
    }
}

/// Pause vor der zweiten Messung: Der Zähler läuft ab der ersten, danach steht da, dass es jetzt geht.
struct SecondReadingBlock: View {
    let due: Date

    var body: some View {
        TimelineView(.periodic(from: due.addingTimeInterval(-Insights.secondReadingPause), by: 1)) { timeline in
            block(Self.remaining(until: due, now: AppClock.at(timeline.date)))
        }
    }

    static func remaining(until due: Date, now: Date) -> Int { max(Int(due.timeIntervalSince(now).rounded(.up)), 0) }
    static func clock(_ seconds: Int) -> String { String(format: "%d:%02d", seconds / 60, seconds % 60) }

    private func block(_ remaining: Int) -> some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(remaining > 0 ? T("second.wait") : T("second.now"))
                    .font(Praxis.text(22, .semibold, relativeTo: .title2, max: 34)).foregroundStyle(Praxis.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                if remaining > 0 {
                    Text(verbatim: Self.clock(remaining))
                        .font(.system(size: Praxis.size(34, relativeTo: .title, max: 48))).monospacedDigit()
                        .foregroundStyle(Praxis.ink)
                        .fixedSize()
                }
            }
            .accessibilityElement(children: .combine)
            GeometryReader { geo in
                let share = 1 - min(CGFloat(remaining) / CGFloat(Insights.secondReadingPause), 1)
                Capsule().fill(Praxis.line)
                    .overlay(alignment: .leading) { Capsule().fill(Praxis.dusk).frame(width: max(geo.size.width * share, 8)) }
            }
            .frame(height: 8)
            .accessibilityHidden(true)
            Text(T("second.why")).font(Praxis.text(17)).foregroundStyle(Praxis.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        .onChange(of: remaining == 0) { _, isDone in
            guard isDone else { return }
            Haptics.tick()
            AccessibilityNotification.Announcement(T("second.now")).post()
        }
    }
}
