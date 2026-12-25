import SwiftUI
import UIKit
import SwiftData
import PhotoCore

/// Startseite „Heute“: die neueste Tageszeit als zwei Zahlen direkt untereinander und als Strich auf seiner Skala, darunter das Urteil,
/// die letzten sieben Tage und die nächste Messung. Gezeigt wird das Mittel der Tageszeit (Messwoche: je 2 Werte morgens und abends).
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
        let urgent = self.urgent(now: now)
        // Nach einem sehr hohen Wert gilt der Hinweis (Ruhe, nach 30 Minuten noch einmal), nicht die Pause von einer Minute.
        let due = urgent == nil ? Insights.secondReadingDue(dates: readings.map(\.date), now: now) : nil
        let next = urgent == nil && due == nil && !readings.isEmpty
            ? Self.next(readings.map(\.value), plan: ReminderPlan.load(), now: now) : nil
        return VStack(spacing: 0) {
            PageHead(title: T("tab.today")) {
                RoundButton(symbol: "gearshape", label: T("settings.open"), action: onSettings)
                    .accessibilityIdentifier("settings.open")
            }
            // Größte Schrift: Die Seite rollt unter dem Titel durch, eine klare Kante trennt beide.
            .overlay(alignment: .bottom) { if isLarge { Rectangle().fill(Praxis.line).frame(height: 1) } }
            GeometryReader { geo in
                ScrollView {
                    page(now: now, due: due, urgent: urgent, next: isLarge ? next : nil, field: field(geo.size.height))
                        .frame(minHeight: geo.size.height, alignment: .top)
                }
                .scrollBounceBehavior(.basedOnSize)
                .defaultScrollAnchor(Self.anchor)
                // Nur wo die Seite rollt, trennt eine Linie sie vom festen Knopf.
                .overlay(alignment: .bottom) {
                    if isLarge || geo.size.height < Self.smallest + Self.aroundField { Rectangle().fill(Praxis.line).frame(height: 1) }
                }
            }
            VStack(alignment: .leading, spacing: 12) {
                if !isLarge, let next { nextLine(next) }
                addButton(due)
            }
            .padding(.horizontal, Praxis.gutter)
            .padding(.top, 10)
            .padding(.bottom, 12)
        }
    }

    /// Nur für automatische Bildschirmfotos (`-shotScroll end`): gleich ganz unten.
    private static var anchor: UnitPoint? {
        #if DEBUG
        if UserDefaults.standard.string(forKey: "shotScroll") == "end" { return .bottom }
        #endif
        return nil
    }

    /// Alles auf der Seite außer dem großen Strich: Urteil, Woche, Legende und Abstände.
    private static let aroundField: CGFloat = 322
    private static let smallest: CGFloat = 150

    /// Höhe des großen Strichs: So viel, dass die Seite ohne Rollen passt.
    private func field(_ page: CGFloat) -> CGFloat { min(max(page - Self.aroundField, Self.smallest), 200) }

    /// Geprüft wird jede einzelne Messung, nie das Mittel, das groß auf der Seite steht.
    private func urgent(now: Date) -> ReadingValue? {
        Insights.veryHigh(readings.map { ReadingValue(date: $0.date, systolic: $0.systolic, diastolic: $0.diastolic, pulse: $0.pulse) }, now: now)
    }

    private func page(now: Date, due: Date?, urgent: ReadingValue?, next: String?, field: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if let sitting = Insights.newestSitting(readings.map(\.value)) {
                if isLarge { large(sitting, now: now) } else { normal(sitting, now: now, field: field) }
            } else {
                empty.padding(.top, 20)
            }
            if let urgent {
                VeryHighNotice(value: urgent.pressure).padding(.top, 28)
            } else if let due {
                SecondReadingBlock(due: due).padding(.top, 36)
            } else {
                Spacer(minLength: isLarge ? 28 : 20)
                if let next { nextLine(next).padding(.bottom, 24) }
                week(now: now)
            }
        }
        .padding(.horizontal, Praxis.gutter)
        .padding(.bottom, 20)
    }

    // MARK: Neueste Tageszeit

    private func normal(_ sitting: Insights.Sitting, now: Date, field: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            column(sitting, field: field).padding(.top, 20)
            VStack(alignment: .leading, spacing: 3) {
                if let target { GoalSentence(isUnder: target.check(sitting.mean).isUnder) }
                caption(sitting, now: now)
            }
            .padding(.top, 24)
        }
    }

    /// Größte Schrift: Das Urteil steht über den Zahlen, damit es im ersten Blick da ist.
    private func large(_ sitting: Insights.Sitting, now: Date) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            if let target { GoalSentence(isUnder: target.check(sitting.mean).isUnder) }
            column(sitting, field: 0)
            caption(sitting, now: now)
        }
        .padding(.top, 16)
    }

    private func column(_ sitting: Insights.Sitting, field: CGFloat) -> some View {
        MeasureColumn(mean: sitting.mean, part: sitting.part, target: target, trigger: readings.first?.date, height: field, isLarge: isLarge)
    }

    private func caption(_ sitting: Insights.Sitting, now: Date) -> some View {
        // Größte Schrift: jede Angabe in ihrer eigenen Zeile, statt mit einem Punkt am Zeilenende.
        Text(isLarge ? Self.caption(sitting, now: now).replacingOccurrences(of: " · ", with: "\n") : Self.caption(sitting, now: now)).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityIdentifier("today.caption")
    }

    /// „Heute Morgen · Puls 69 · Mittel aus 2 Messungen“
    static func caption(_ sitting: Insights.Sitting, now: Date, calendar: Calendar = .current) -> String {
        var parts = [when(sitting, now: now, calendar: calendar)]
        if sitting.mean.pulse > 0 { parts.append(T("today.pulse", sitting.mean.pulse)) }
        let count = sitting.mean.count
        if count > 1 {
            parts.append(TN("today.meanof", count))
        } else if sitting.part == .morning || sitting.part == .evening {
            parts.append(T("count.readings.of", count, Insights.readingsPerSitting))
        }
        return parts.joined(separator: " · ")
    }

    /// Heute „Heute Morgen“, sonst mit Datum. Sonst sähe eine alte Messung wie eine von heute aus.
    static func when(_ sitting: Insights.Sitting, now: Date, calendar: Calendar = .current) -> String {
        guard calendar.isDate(sitting.date, inSameDayAs: now) else {
            return "\(sitting.date.weekdayDay), \(sitting.part.title.lowercased(with: LanguageChoice.locale))"
        }
        switch sitting.part {
        case .morning: return T("today.morning")
        case .daytime: return T("today.daytime")
        case .evening: return T("today.evening")
        case .night: return T("today.night")
        }
    }

    /// Heute „Heute 7:40“, sonst mit Datum. Für eine einzelne Messung.
    static func when(_ date: Date, now: Date, calendar: Calendar = .current) -> String {
        let time = date.shown(date: .omitted, time: .shortened)
        return calendar.isDate(date, inSameDayAs: now) ? "\(T("tab.today"))\u{00A0}\(time)" : "\(date.weekdayDay), \(time)"
    }

    private var empty: some View {
        EmptyColumn(height: 230) {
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

    private func week(now: Date) -> some View {
        let values = readings.map(\.value)
        let isEmpty = values.isEmpty
        let days = Insights.week(values, now: now)
        let columns = isEmpty ? Insights.firstWeek(now: now) : Insights.weekColumns(values, now: now)
        let hasOther = columns.flatMap(\.readings).contains { $0.daypart == .daytime || $0.daypart == .night }
        return VStack(alignment: .leading, spacing: 0) {
            weekTitle(isEmpty: isEmpty)
            WeekStrokes(days: columns, height: isEmpty ? 48 : (isLarge ? 150 : 98), target: isEmpty ? nil : target, now: now)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("week.spoken", days.filter { $0.morning > 0 }.count, days.filter { $0.evening > 0 }.count))
                .padding(.top, isEmpty ? 0 : 4)
            StrokeLegend(hasTarget: target != nil && !isEmpty, hasOther: hasOther).padding(.top, 6)
        }
    }

    @ViewBuilder
    private func weekTitle(isEmpty: Bool) -> some View {
        let title = Text(isEmpty ? T("week.first") : T("week.title")).font(Praxis.text(17, .semibold)).foregroundStyle(Praxis.ink)
            .accessibilityAddTraits(.isHeader)
        if let target, !isEmpty {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 12) { title.lineLimit(1); Spacer(minLength: 0); GoalKey(target: target).lineLimit(1) }
                VStack(alignment: .leading, spacing: 4) { title; GoalKey(target: target) }
            }
        } else {
            title.fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Was als Nächstes kommt

    private func nextLine(_ text: String) -> some View {
        Text(text).font(Praxis.text(17, .semibold)).foregroundStyle(Praxis.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityIdentifier("today.next")
    }

    /// „Nächste Messung heute, 19:30“. Die Uhrzeit ist die der eigenen Erinnerung und steht nur da, solange sie noch kommt. Wer nur an
    /// eine Tageszeit erinnert werden will, bekommt auch hier nur diese.
    static func next(_ readings: [ReadingValue], plan: ReminderPlan, now: Date, calendar: Calendar = .current) -> String {
        func isWanted(_ part: Daypart) -> Bool { !plan.isOn || plan.timeText(part) != nil }
        func isMissing(_ part: Daypart) -> Bool {
            !readings.contains { $0.daypart == part && calendar.isDate($0.date, inSameDayAs: now) }
        }
        if isWanted(.morning), calendar.component(.hour, from: now) < 12, isMissing(.morning) {
            if let time = plan.timeText(.morning), !plan.isPast(.morning, now: now, calendar: calendar) { return T("next.today", time) }
            return T("next.today.morning")
        }
        if isWanted(.evening), isMissing(.evening) {
            if let time = plan.timeText(.evening), !plan.isPast(.evening, now: now, calendar: calendar) { return T("next.today", time) }
            return T("next.today.evening")
        }
        let part: Daypart = isWanted(.morning) ? .morning : .evening
        if let time = plan.timeText(part) { return T("next.tomorrow", time) }
        return T("next.tomorrow.morning")
    }

    /// Solange die Pause läuft, ist der Knopf weiß: tippbar, falls schon gemessen wurde. Danach ist er der Hauptknopf.
    @ViewBuilder
    private func addButton(_ due: Date?) -> some View {
        if let due {
            TimelineView(.periodic(from: due.addingTimeInterval(-Insights.secondReadingPause), by: 1)) { timeline in
                Button(action: onAdd) { Text(isLarge ? T("entry.add.short") : T("entry.add.second")) }
                    .buttonStyle(ActionButtonStyle(isPrimary: AppClock.at(timeline.date) >= due, isShort: isLarge))
                    .accessibilityLabel(T("entry.add.second"))
                    .accessibilityIdentifier("today.add")
            }
        } else {
            Button(action: onAdd) { Text(isLarge ? T("entry.add.short") : T("entry.add")) }
                .buttonStyle(ActionButtonStyle(isShort: isLarge))
                .accessibilityLabel(T("entry.add"))
                .accessibilityIdentifier("today.add")
        }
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
