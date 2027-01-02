import SwiftUI
import SwiftData
import PhotoCore

/// Tagebuch: oben zwei Wochen als Sonnen, darunter jede Nacht als Linie auf einer gemeinsamen Zeitachse. Alle Tage gratis.
struct DiaryView: View {
    /// Gerade gespeicherte Nacht: Ihre Linie wächst einmal.
    var fresh: UUID?
    /// Öffnet eine Nacht oder eine nachzutragende.
    let onEdit: (MorningDraft) -> Void
    let onNight: () -> Void

    @Query(sort: \Night.bedtime, order: .reverse) private var nights: [Night]
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(CoreServices.self) private var core

    @AppStorage(LookVariant.key) private var look = ""
    /// Neue Gestaltung: „Alle Nächte“ ist offen, sonst die Seite mit der einen Nacht (`DiarySkyPage`).
    @State private var showsAll = UserDefaults.standard.string(forKey: "shotPage") == "allNights"

    private var isBold: Bool { LookVariant.make(look) == .bold }
    private var isBig: Bool { typeSize.isAccessibilitySize }
    private var finished: [Night] { nights.filter { $0.wakeTime != nil } }

    /// Der Satz zur Sonne steht nur da, bis man das Zeichen kennt.
    static let explainsUntil = 3

    struct MonthGroup: Identifiable {
        let start: Date
        let nights: [Night]
        var id: Date { start }
    }

    private func months(_ nights: [Night]) -> [MonthGroup] {
        let calendar = AppSprache.calendar()
        let groups = Dictionary(grouping: nights) { night in
            calendar.dateInterval(of: .month, for: night.facts.wakeDay(calendar))?.start ?? night.bedtime
        }
        return groups.keys.sorted(by: >).map { MonthGroup(start: $0, nights: groups[$0] ?? []) }
    }

    var body: some View {
        let finished = self.finished
        Group {
            if finished.isEmpty {
                ScrollView { empty }
                    .scrollBounceBehavior(.basedOnSize)
                    .bottomAction { emptyActions }
                    .coversStatusBar()
            } else if isBold, !showsAll {
                DiarySkyPage(nights: finished, fresh: fresh, onEdit: onEdit) { showsAll = true }
            } else {
                ScrollView { filled(finished) }.softBottom().coversStatusBar()
                    .accessibilityAction(.escape) { showsAll = false }
            }
        }
        .nachtBackground()
    }

    private func title(_ add: Bool) -> some View {
        TabHeader(title: T("tab.diary")) { if add { addButton } }
    }

    /// Kopf von „Alle Nächte“ mit dem Weg zurück.
    private var allHeader: some View {
        HStack(alignment: .top, spacing: 12) {
            RoundHeadButton(symbol: "chevron.left", label: T("tab.diary")) { showsAll = false }
            TabHeader(title: T("diary.all")) { addButton }
        }
    }

    private var addButton: some View {
        Button { onEdit(.missed(existing: finished.mainDays())) } label: { PillLabel(text: T("diary.add.text")).fixedSize() }
            .buttonStyle(.plain)
            .accessibilityLabel(T("diary.add"))
    }

    // MARK: Leer

    private var empty: some View {
        VStack(alignment: .leading, spacing: 0) {
            title(false)
            ExampleNights().padding(.top, 28)
            PageTitle(T("diary.empty.title"), size: 28).padding(.top, 36)
            Text(T("diary.empty.body")).font(Typo.text(17)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)
            InlineAction { emptyActions.padding(.top, 24) }
        }
        .padding(.horizontal, Metrics.side)
        .padding(.top, 8)
        .padding(.bottom, 28)
    }

    private var emptyActions: some View {
        VStack(spacing: 6) {
            Button(T("diary.empty.go"), action: onNight).buttonStyle(MainButtonStyle())
            Button(T("diary.add")) { onEdit(.missed(existing: [])) }.buttonStyle(TextButtonStyle())
        }
    }

    // MARK: Gefüllt

    private func filled(_ finished: [Night]) -> some View {
        let axis = NightLine.axis(BedSpan.nights(finished.counted.map(\.facts), short: true))
        let naps = finished.napIDs
        let groups = months(finished)
        let current = AppSprache.calendar().dateInterval(of: .month, for: .now)?.start
        return LazyVStack(alignment: .leading, spacing: 0) {
            if isBold { allHeader } else { title(true) }
            // Bei sehr großer Schrift genügt die Liste, sie zeigt dieselben Nächte.
            if !isBig {
                DiaryCalendar(nights: finished, onEdit: onEdit).padding(.top, 12)
                if finished.count <= Self.explainsUntil {
                    Text(T("diary.legend")).font(Typo.text(15)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 10)
                }
            }
            // Neue Gestaltung: steht im Verlauf beim Vergleich selbst.
            if !isBold { compareNote(finished) }
            ForEach(groups) { group in
                // Der laufende Monat steht schon über dem Kalender.
                if isBig || group.start != current {
                    Text(group.start.local(.dateTime.month(.wide).year())).font(Typo.title(21))
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 26).padding(.bottom, 12)
                        .accessibilityAddTraits(.isHeader)
                } else {
                    Color.clear.frame(height: 22)
                }
                ForEach(group.nights) { night in row(night, isNap: naps.contains(night.id), axis: axis) }
            }
            Hairline()
            Text(T("diary.foot")).font(Typo.text(14)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 14)
        }
        .padding(.horizontal, Metrics.side)
        .padding(.top, 8)
        .padding(.bottom, Metrics.softEdge(isBig: isBig))
    }

    /// Solange noch kein Vergleich möglich ist: wann er es frühestens wird. Danach steht hier nichts.
    private func compareText(_ finished: [Night]) -> String? {
        let left = SleepMath.nightsUntilComparison(finished.counted.map(\.facts))
        guard left > 0 else { return nil }
        let when = Self.waitText(left)
        return core.purchases.hasAccess ? when : when + " " + T("diary.compare.plus")
    }

    static func waitText(_ left: Int) -> String { left == 1 ? T("diary.compare.in.one") : T("diary.compare.in", left) }

    @ViewBuilder private func compareNote(_ finished: [Night]) -> some View {
        if let text = compareText(finished) {
            Text(text).font(Typo.text(15)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)
        }
    }

    private func row(_ night: Night, isNap: Bool, axis: ClosedRange<Double>) -> some View {
        Button { onEdit(MorningDraft(night: night)) } label: {
            Group {
                if isBig { bigRow(night, isNap: isNap) } else { lineRow(night, isNap: isNap, axis: axis) }
            }
            .contentShape(Rectangle())
            .overlay(alignment: .top) { Hairline() }
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken(night, isNap: isNap))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { onEdit(MorningDraft(night: night)) }
    }

    private func lineRow(_ night: Night, isNap: Bool, axis: ClosedRange<Double>) -> some View {
        let day = night.facts.wakeDay(.current)
        let span = BedSpan.nights([night.facts], short: true).first
        return HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 0) {
                // „Fr/Sa“ wie im Verlauf: Abend und Morgen dieser Nacht. Die Zahl ist der Tag des Aufstehens.
                Text(BedSpan.nightDays(night.facts, isNap: isNap)).font(Typo.scaled(14, weight: .regular, limit: 18)).foregroundStyle(Palette.muted)
                Text(day.local(.dateTime.day(.defaultDigits))).font(Typo.scaled(24, weight: .regular, limit: 30)).monospacedDigit()
            }
            .lineLimit(1).minimumScaleFactor(0.6)
            .frame(width: 48, alignment: .leading)
            VStack(alignment: .leading, spacing: 6) {
                // Ohne Bettzeit keine Linie: Sie zeigte eine Nacht, die niemand eingetragen hat.
                if isNap {
                    // Kein Strich auf der Achse der Nächte: Ein Schläfchen ist keine Nacht.
                    Text(T("kind.nap")).font(Typo.scaled(17, weight: .semibold, limit: 24))
                        .fixedSize(horizontal: false, vertical: true)
                } else if let span, !night.isOpen {
                    NightLine(start: span.start, end: span.end, feeling: night.feeling, axis: axis, radius: 15, grows: night.id == fresh)
                }
                Text(detail(night)).font(Typo.scaled(14, weight: .regular)).monospacedDigit().foregroundStyle(Palette.muted)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    // Beginnt genau unter der Zeitachse; rechts ohne Rand, damit eine Notiz in die Zeile passt.
                    .padding(.leading, night.isOpen || isNap ? 0 : 5)
            }
            if isNap { Spacer(minLength: 0) }
            if night.isOpen {
                Spacer(minLength: 0)
                RowArrow()
            } else {
                // Das Wort zur Höhe der Sonne.
                VStack(alignment: .trailing, spacing: 6) {
                    Text(duration(night)).font(Typo.scaled(17, weight: .semibold, limit: 24)).monospacedDigit()
                    // Platz für das längste Wort: So ist die Zeitachse in jeder Zeile gleich lang.
                    ZStack(alignment: .trailing) {
                        ForEach(Array(Feeling.range), id: \.self) { Text(Feeling.title($0)).hidden() }
                        Text(Feeling.title(night.feeling))
                    }
                    .font(Typo.scaled(14, weight: .regular)).foregroundStyle(Palette.muted)
                }
                .fixedSize()
            }
        }
        .foregroundStyle(Palette.ink)
        .padding(.vertical, 12)
        .frame(minHeight: 104)
    }

    private func bigRow(_ night: Night, isNap: Bool) -> some View {
        let day = night.facts.wakeDay(.current)
        return HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(BedSpan.nightDays(night.facts, isNap: isNap) + ", " + day.local(.dateTime.day().month(.abbreviated))).font(Typo.text(17, bold: true)).foregroundStyle(Palette.ink)
                if isNap { Text(T("kind.nap")).font(Typo.text(16)).foregroundStyle(Palette.ink) }
                Text(duration(night) + ", " + Feeling.title(night.feeling)).font(Typo.text(16)).foregroundStyle(Palette.ink)
                Text(detail(night)).font(Typo.text(15)).foregroundStyle(Palette.muted)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            RowArrow()
        }
        .padding(.vertical, 16)
    }

    private func duration(_ night: Night) -> String { night.isOpen ? "–" : night.inBed.map { SleepMath.durationText($0) } ?? "–" }

    private func detail(_ night: Night) -> String {
        if night.bedtimeIsOpen { return T("diary.bed.missing") }
        if night.wakeTimeIsOpen { return T("diary.wake.missing") }
        let facts = night.facts
        let from = night.bedtime.local(date: .omitted, time: .shortened, zone: facts.bedZone)
        let to = night.wakeTime?.local(date: .omitted, time: .shortened, zone: facts.wakeZone) ?? ""
        let notes = night.notes.map(\.title).joined(separator: ", ")
        return [from + "–" + to, notes].filter { !$0.isEmpty }.joined(separator: " · ")
    }

    private func spoken(_ night: Night, isNap: Bool) -> String {
        let day = night.facts.wakeDay(.current).local(.dateTime.weekday(.wide).day().month(.wide))
        let kind = isNap ? [T("kind.nap")] : []
        return ([day] + kind + [Feeling.title(night.feeling), duration(night), detail(night)]).joined(separator: ", ")
    }
}

/// Laufende und letzte Woche als Sonnen; „Ganzer Monat“ klappt den vollen Monat auf, auch frühere.
struct DiaryCalendar: View {
    let nights: [Night]
    let onEdit: (MorningDraft) -> Void
    @State private var expanded = false
    @State private var shownMonth: Date?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Volle Wochen um den heutigen Tag: letzte und laufende.
    static func twoWeeks(today: Date, calendar: Calendar) -> [Date?] {
        guard let week = calendar.dateInterval(of: .weekOfYear, for: today)?.start,
              let first = calendar.date(byAdding: .day, value: -7, to: week) else { return [] }
        return (0..<14).map { calendar.date(byAdding: .day, value: $0, to: first) }
    }

    /// Alle Tage eines Monats, vorn mit leeren Plätzen bis zum richtigen Wochentag.
    static func wholeMonth(_ month: Date, calendar: Calendar) -> [Date?] {
        guard let start = calendar.dateInterval(of: .month, for: month)?.start,
              let count = calendar.range(of: .day, in: .month, for: month)?.count else { return [] }
        let lead = (calendar.component(.weekday, from: start) - calendar.firstWeekday + 7) % 7
        let days = (0..<count).map { calendar.date(byAdding: .day, value: $0, to: start) }
        return [Date?](repeating: nil, count: lead) + days
    }

    /// Nacht je Tag des Aufstehens. Liegen zwei auf einem Tag, zählt die spätere; wer abends nur einnickt, verdeckt aber die Nacht dieses
    /// Tages nicht (`SleepDays.day`). Schläfchen stehen nur in der Liste.
    static func byDay(_ nights: [Night], calendar: Calendar) -> [Date: Night] {
        var result: [Date: Night] = [:]
        let naps = nights.napIDs
        for night in nights.sorted(by: { $0.bedtime < $1.bedtime }) where night.wakeTime != nil && !naps.contains(night.id) {
            let day = night.facts.wakeDay(calendar)
            result[result[day] == nil ? day : SleepDays.day(night.facts, calendar)] = night
        }
        return result
    }

    private var calendar: Calendar {
        var calendar = AppSprache.calendar()
        calendar.locale = AppSprache.locale
        return calendar
    }

    private func start(of date: Date) -> Date { calendar.dateInterval(of: .month, for: date)?.start ?? date }

    var body: some View {
        // Jede Minute geprüft: Nach Mitternacht rückt der dunkle Tag weiter.
        TimelineView(.everyMinute) { timeline in
            let calendar = self.calendar
            let today = calendar.startOfDay(for: timeline.date)
            let month = shownMonth ?? start(of: today)
            let days = expanded ? Self.wholeMonth(month, calendar: calendar) : Self.twoWeeks(today: today, calendar: calendar)
            VStack(alignment: .leading, spacing: 10) {
                header(month: expanded ? month : start(of: today), today: today)
                grid(days: days, today: today)
            }
        }
    }

    private func header(month: Date, today: Date) -> some View {
        let sameYear = calendar.isDate(month, equalTo: today, toGranularity: .year)
        let style: Date.FormatStyle = sameYear ? .dateTime.month(.wide) : .dateTime.month(.wide).year()
        let name = month.local(style)
        return HStack(spacing: 4) {
            Text(name).font(Typo.title(21)).lineLimit(1).minimumScaleFactor(0.7).accessibilityAddTraits(.isHeader)
            if expanded {
                arrow("chevron.left", T("diary.month.before"), by: -1, from: month, enabled: month > earliest)
                arrow("chevron.right", T("diary.month.after"), by: 1, from: month, enabled: month < start(of: today))
            }
            Spacer(minLength: 8)
            Button {
                withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) {
                    expanded.toggle()
                    shownMonth = nil
                }
            } label: {
                HStack(spacing: 7) {
                    Text(expanded ? T("diary.month.less") : T("diary.month.all")).font(Typo.scaled(17, weight: .regular, limit: 22))
                        .lineLimit(1).minimumScaleFactor(0.7)
                    Image(systemName: expanded ? "chevron.up" : "chevron.down").font(.system(size: 13, weight: .semibold))
                }
                .foregroundStyle(Palette.muted)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    private var earliest: Date { start(of: nights.compactMap(\.wakeTime).min() ?? .now) }

    private func arrow(_ symbol: String, _ label: String, by value: Int, from month: Date, enabled: Bool) -> some View {
        Button { shownMonth = calendar.date(byAdding: .month, value: value, to: month) } label: {
            Image(systemName: symbol).font(.system(size: 15, weight: .semibold))
                .foregroundStyle(enabled ? Palette.ink : Palette.quiet)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .accessibilityLabel(label)
    }

    private func grid(days: [Date?], today: Date) -> some View {
        let entries = Self.byDay(nights, calendar: calendar)
        let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)
        return LazyVGrid(columns: columns, spacing: 0) {
            ForEach(Self.weekdays(calendar), id: \.offset) { item in
                Text(item.element).font(Typo.scaled(13, weight: .regular, limit: 17)).foregroundStyle(Palette.muted)
                    .lineLimit(1).minimumScaleFactor(0.6)
                    .accessibilityHidden(true)
            }
            ForEach(days.indices, id: \.self) { index in
                if let day = days[index] {
                    cell(day, night: entries[day], today: today)
                } else {
                    Color.clear.frame(height: 68)
                }
            }
        }
    }

    /// Kurze Wochentage, beginnend mit dem ersten Tag der Woche.
    static func weekdays(_ calendar: Calendar) -> [(offset: Int, element: String)] {
        let names = calendar.shortStandaloneWeekdaySymbols
        let first = calendar.firstWeekday - 1
        return (0..<names.count).map { (offset: $0, element: names[($0 + first) % names.count]) }
    }

    @ViewBuilder
    private func cell(_ day: Date, night: Night?, today: Date) -> some View {
        if day > today {
            VStack(spacing: 5) {
                week
                number(day, color: Palette.horizon, isToday: false)
            }
                .frame(maxWidth: .infinity).frame(height: 68, alignment: .bottom)
                .accessibilityHidden(true)
        } else {
            Button { onEdit(night.map { MorningDraft(night: $0) } ?? .missed(on: day)) } label: {
                VStack(spacing: 5) {
                    VStack(spacing: 0) {
                        SunMark(night?.feeling ?? 0, radius: 15, horizon: nil, width: 32)
                        week
                    }
                    number(day, color: Palette.muted, isToday: day == today)
                }
                .frame(maxWidth: .infinity).frame(height: 68, alignment: .bottom)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(day.local(.dateTime.weekday(.wide).day().month(.wide)))
            .accessibilityValue(night.map { Feeling.title($0.feeling) } ?? T("diary.day.missing"))
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { onEdit(night.map { MorningDraft(night: $0) } ?? .missed(on: day)) }
        }
    }

    /// Teil des Horizonts der Woche; die Felder stoßen aneinander, so entsteht eine durchgehende Linie.
    private var week: some View { Rectangle().fill(Palette.skyline).frame(height: 2) }

    private func number(_ day: Date, color: Color, isToday: Bool) -> some View {
        Text(day.local(.dateTime.day(.defaultDigits)))
            .font(Typo.scaled(14, weight: isToday ? .semibold : .regular, limit: 17)).monospacedDigit()
            .foregroundStyle(isToday ? Palette.onPick : color)
            .frame(width: 30, height: 21)
            .background(isToday ? Palette.pick : .clear, in: Capsule())
    }
}
