import SwiftUI
import UIKit
import SwiftData
import PhotoCore

/// Startseite „Heute“: zuerst, ob die neueste Tageszeit im Ziel ist, dann ihre Zahlen mit Namen, die letzten sieben Tage und die
/// nächste Messung. Gezeigt wird das Mittel der Tageszeit (Messwoche: je 2 Werte morgens und abends).
/// Keine Deutung: nur Vergleich mit dem selbst eingetragenen Ziel.
struct TodayView: View {
    let readings: [Reading]
    let onAdd: () -> Void
    let onGuide: () -> Void
    let onSettings: () -> Void
    @Environment(People.self) private var people
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// 0 bis 1: Nach einer neuen Messung wächst der Strich von heute.
    @State private var grown: CGFloat = 1

    private var target: TargetRange? { people.active.target }
    private var isLarge: Bool { dynamicTypeSize.isAccessibilitySize }

    var body: some View {
        // Einmal je Minute neu: Tageswechsel und „zweite Messung“ stimmen auch, wenn die App offen liegen bleibt.
        TimelineView(.everyMinute) { timeline in
            content(now: AppClock.at(timeline.date))
        }
        .background(Praxis.paper)
        .onChange(of: readings.first?.date) { old, new in
            guard old != nil, new != nil, !reduceMotion else { return }
            grown = 0
            withAnimation(.easeOut(duration: 0.6).delay(0.35)) { grown = 1 }
        }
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
                    page(now: now, due: due, urgent: urgent, next: isLarge ? next : nil, size: geo.size)
                        .frame(minHeight: geo.size.height, alignment: .top)
                }
                .scrollBounceBehavior(.basedOnSize)
                .defaultScrollAnchor(Self.anchor)
                // Nur wo die Seite rollt, trennt eine Linie sie vom festen Knopf.
                .overlay(alignment: .bottom) {
                    if isLarge || geo.size.height < Self.smallest + Self.aroundWeek { Rectangle().fill(Praxis.line).frame(height: 1) }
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

    /// Alles auf der Seite außer den Strichen der Woche: Urteil, Zeile zur Messung, Zahlen, Legende und Abstände.
    private static let aroundWeek: CGFloat = 336
    private static let smallest: CGFloat = 96
    /// Der Block „Zweite Messung in“ mit seinem Abstand.
    private static let pause: CGFloat = 150

    /// Höhe der Striche: so viel, dass die Seite ohne Rollen passt.
    private func field(_ page: CGFloat) -> CGFloat { min(max(page - Self.aroundWeek, Self.smallest), 208) }

    /// Geprüft wird jede einzelne Messung, nie das Mittel, das groß auf der Seite steht.
    private func urgent(now: Date) -> ReadingValue? {
        Insights.veryHigh(readings.map { ReadingValue(date: $0.date, systolic: $0.systolic, diastolic: $0.diastolic, pulse: $0.pulse) }, now: now)
    }

    private func page(now: Date, due: Date?, urgent: ReadingValue?, next: String?, size: CGSize) -> some View {
        let sitting = Insights.newestSitting(readings.map(\.value))
        return VStack(alignment: .leading, spacing: 0) {
            if let sitting {
                result(sitting, now: now, width: size.width - 2 * Praxis.gutter)
            } else {
                empty.padding(.top, 20)
            }
            if let urgent {
                VeryHighNotice(value: urgent.pressure).padding(.top, 28)
            } else if let due {
                SecondReadingBlock(due: due).padding(.top, isLarge ? 36 : 28)
                // Die Woche bleibt darunter stehen, wenn sie ohne Rollen passt.
                if !isLarge, size.height - Self.aroundWeek - Self.pause >= Self.smallest {
                    Spacer(minLength: 20)
                    week(sitting, now: now, height: field(size.height - Self.pause))
                }
            } else {
                Spacer(minLength: isLarge ? 28 : 20)
                if let next { nextLine(next).padding(.bottom, 28) }
                week(sitting, now: now, height: isLarge ? 180 : field(size.height))
                Spacer(minLength: 0)
            }
        }
        .padding(.horizontal, Praxis.gutter)
        .padding(.bottom, 16)
    }

    // MARK: Neueste Tageszeit

    /// Zuerst das Urteil für beide Werte, dann von wann sie sind, dann „133 Oben“, „84 Unten“ und der Puls.
    @ViewBuilder
    private func result(_ sitting: Insights.Sitting, now: Date, width: CGFloat) -> some View {
        if isLarge { large(sitting, now: now) } else { normal(sitting, now: now, width: width) }
    }

    private func normal(_ sitting: Insights.Sitting, now: Date, width: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if let target { GoalSentence(isUnder: target.check(sitting.mean).isUnder, base: 28).padding(.top, 6) }
            when(sitting, now: now, count: Self.countText(sitting)).padding(.top, 4)
            MeasureRow(mean: sitting.mean, target: target, width: width)
                .padding(.top, 20)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Spoken.mean(sitting.mean, target: target, meta: Self.unitText(sitting)))
                .accessibilityIdentifier("today.value")
        }
    }

    /// Größte Schrift: dieselbe Reihenfolge, die Zahlen untereinander neben ihrem Strich mit beiden Grenzen, danach jede Angabe in ihrer Zeile.
    private func large(_ sitting: Insights.Sitting, now: Date) -> some View {
        let count = Self.countText(sitting)
        return VStack(alignment: .leading, spacing: 10) {
            if let target { GoalSentence(isUnder: target.check(sitting.mean).isUnder, base: 22) }
            LargeMeasure(mean: sitting.mean, part: sitting.part, target: target, progress: grown)
                .accessibilityIdentifier("today.value")
            VStack(alignment: .leading, spacing: 3) {
                when(sitting, now: now, count: "")
                Text(Self.unitText(sitting, separator: "\n") + (count.isEmpty ? "" : "\n" + count))
                    .font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.top, 16)
    }

    /// „Morgens, Mittel aus 2 Messungen“
    private func when(_ sitting: Insights.Sitting, now: Date, count: String) -> some View {
        let lead = Text(Self.when(sitting, now: now)).font(Praxis.text(17, .semibold)).foregroundColor(Praxis.ink)
        let rest = Text(count.isEmpty ? "" : ", " + count).font(Praxis.text(17)).foregroundColor(Praxis.mute)
        return (lead + rest)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityIdentifier("today.caption")
    }

    /// „Mittel aus 2 Messungen“ oder „1 von 2 Messungen“. Tagsüber und nachts gehört eine einzelne Messung zu keinem Paar.
    static func countText(_ sitting: Insights.Sitting) -> String {
        let count = sitting.mean.count
        if count > 1 { return TN("today.meanof", count) }
        return sitting.part == .morning || sitting.part == .evening ? T("count.readings.of", count, Insights.readingsPerSitting) : ""
    }

    /// „mmHg, Puls 69“
    static func unitText(_ sitting: Insights.Sitting, separator: String = ", ") -> String {
        sitting.mean.pulse > 0 ? "mmHg" + separator + T("today.pulse", sitting.mean.pulse) : "mmHg"
    }

    /// Heute „Morgens“, sonst mit Datum. Sonst sähe eine alte Messung wie eine von heute aus.
    static func when(_ sitting: Insights.Sitting, now: Date, calendar: Calendar = .current) -> String {
        guard calendar.isDate(sitting.date, inSameDayAs: now) else {
            return "\(sitting.date.weekdayDay), \(sitting.part.title.lowercased(with: LanguageChoice.locale))"
        }
        return sitting.part.title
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

    private func week(_ sitting: Insights.Sitting?, now: Date, height: CGFloat) -> some View {
        let values = readings.map(\.value)
        let isEmpty = values.isEmpty
        let days = Insights.week(values, now: now)
        let columns = isEmpty ? Insights.firstWeek(now: now) : Insights.weekColumns(values, now: now)
        // Bei normaler Schrift erklären sich die sieben Tage selbst: Der letzte ist heute und steht kräftig.
        return VStack(alignment: .leading, spacing: 0) {
            if isEmpty || isLarge {
                Text(isEmpty ? T("week.first") : T("week.title")).font(Praxis.text(17, .semibold)).foregroundStyle(Praxis.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.bottom, isEmpty ? 0 : 16)
            }
            WeekStrokes(days: columns, height: isEmpty ? 48 : height, target: isEmpty ? nil : target, accent: sitting?.part, now: now, progress: grown)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("week.spoken", days.filter { $0.morning > 0 }.count, days.filter { $0.evening > 0 }.count))
            StrokeLegend(columns, target: target).padding(.top, 12)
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

/// Oberer und unterer Wert groß, der Puls klein daneben, unter jeder Zahl ihr Name. Passt die Reihe nicht, werden die Zahlen kleiner.
struct MeasureRow: View {
    let mean: Average
    let target: TargetRange?
    let width: CGFloat

    private static let gap: CGFloat = 24

    private struct Item: Identifiable {
        let id: Int
        let value: Int
        let name: String
        let isOver: Bool
        /// Anteil an der großen Zahl.
        var share: CGFloat = 1
    }

    private var items: [Item] {
        let shown = mean.shown(target)
        let check = target?.check(mean) ?? TargetCheck()
        var found = [Item(id: 0, value: shown.systolic, name: T("value.top") + ", mmHg", isOver: check.isUpperOver),
                     Item(id: 1, value: shown.diastolic, name: T("value.bottom") + ", mmHg", isOver: check.isLowerOver)]
        if mean.pulse > 0 { found.append(Item(id: 2, value: mean.pulse, name: T("value.pulse"), isOver: false, share: 0.5)) }
        return found
    }

    /// Größte Zahlen bis 84, mit denen alle Spalten nebeneinander passen.
    private func size(_ items: [Item], label: CGFloat, room: CGFloat) -> CGFloat {
        func needed(_ size: CGFloat) -> CGFloat {
            items.map { max(InkMetrics("\($0.value)", size: size * $0.share).width, Praxis.width($0.name, label)) }.reduce(0, +)
        }
        var size: CGFloat = 84
        while size > 44, needed(size) > room { size -= 4 }
        return size
    }

    var body: some View {
        let items = self.items
        let room = width - Self.gap * CGFloat(items.count - 1)
        let wanted = Praxis.size(15, relativeTo: .footnote)
        let names = items.map { Praxis.width($0.name, wanted) }.reduce(0, +)
        let label = names > room ? wanted * room / names : wanted
        let size = self.size(items, label: label, room: room)
        HStack(alignment: .bottom, spacing: Self.gap) {
            ForEach(items) { item in
                VStack(alignment: .leading, spacing: 9) {
                    InkNumber(item.value, size: size * item.share, isOver: item.isOver)
                    Text(item.name).font(.system(size: label)).foregroundStyle(Praxis.mute).lineLimit(1).fixedSize()
                }
            }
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
