import SwiftUI
import SwiftData
import PhotoCore

/// Kalender (Entwurfssatz 2, Kalender-2 „Wochenzeilen mit durchgehenden Bändern“): Monatskopf mit Monatsreitern,
/// Kalenderwochen am Rand, Periode als Band (gefüllt = eingetragen, schraffiert = geschätzt), fruchtbar als Linie,
/// Eisprung als Punkt; darunter der gewählte Tag und „Was kommt“ (Pflicht-Verbesserung Nr. 6). Alles Geschätzte
/// ist als „geschätzt“ beschriftet.
struct CalendarView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \DayLog.day) private var logs: [DayLog]
    @State private var month = CycleMath.calendar.date(from: CycleMath.calendar.dateComponents([.year, .month], from: .now)) ?? .now
    @State private var editing = false
    @State private var editDays: Set<Date> = []
    @State private var selected: Date? = CycleMath.day(.now)
    @ScaledMetric(relativeTo: .caption) private var weekColumn: CGFloat = 28
    @ScaledMetric(relativeTo: .title3) private var rowHeight: CGFloat = 64
    let onAdd: (Date) -> Void

    private var settings: CycleSettings { CycleSettings.load() }
    private var today: Date { CycleMath.day(.now) }

    typealias Marks = (period: Set<Date>, forecast: Set<Date>, fertile: Set<Date>, ovulation: Set<Date>, entries: Set<Date>)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                    monthHeader
                    weekGrid
                    if editing {
                        editBar
                    } else {
                        legend
                        if let selected { dayBlock(selected) }
                        upcoming
                        EstimateNote()
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, PremiumMetrics.section)
            }
            .paperBackground()
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    // MARK: Kopf

    private var monthHeader: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .bottom, spacing: 12) {
                VStack(alignment: .leading, spacing: 0) {
                    Kicker(text: "\(CycleMath.calendar.component(.year, from: month))")
                    Text(month.formatted(.dateTime.month(.wide).locale(AppLanguageChoice.locale)))
                        .font(Typo.title)
                        .foregroundStyle(Palette.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel(month.monthYear)
                Spacer(minLength: 8)
                if !editing {
                    Button { startEdit() } label: {
                        Text(T("cal.edit"))
                            .font(Typo.label)
                            .underline()
                            .foregroundStyle(Palette.stampText)
                            .multilineTextAlignment(.trailing)
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            monthTabs
        }
        .padding(.top, PremiumMetrics.tight)
    }

    /// Monatsreiter: voriger · dieser · nächster Monat, dazu „Zurück zu heute“.
    private var monthTabs: some View {
        let cal = CycleMath.calendar
        let prev = cal.date(byAdding: .month, value: -1, to: month) ?? month
        let next = cal.date(byAdding: .month, value: 1, to: month) ?? month
        return HStack(spacing: 6) {
            monthTab("‹ " + shortMonth(prev), on: false) { shift(-1) }
                .accessibilityLabel(T("cal.prev"))
            monthTab(shortMonth(month), on: true) {}
                .accessibilityLabel(month.monthYear)
            monthTab(shortMonth(next) + " ›", on: false) { shift(1) }
                .accessibilityLabel(T("cal.next"))
            Spacer(minLength: 0)
            if !cal.isDate(month, equalTo: today, toGranularity: .month) {
                Button(T("cal.backToday")) {
                    withAnimation(Motion.selectAnimation) {
                        month = cal.date(from: cal.dateComponents([.year, .month], from: today)) ?? today
                        selected = today
                    }
                }
                .font(Typo.label)
                .foregroundStyle(Palette.stampText)
                .frame(minHeight: 44)
            }
        }
    }

    private func monthTab(_ title: String, on: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(verbatim: title)
                .font(Typo.kicker)
                .tracking(1)
                .textCase(.uppercase)
                .lineLimit(1)
                .foregroundStyle(on ? Palette.paper : Palette.ink)
                .padding(.horizontal, 10)
                .frame(minWidth: 44, minHeight: 44)
                .background(on ? Palette.ink : Color.clear, in: RoundedRectangle(cornerRadius: 3))
                .overlay(RoundedRectangle(cornerRadius: 3).strokeBorder(Palette.ink, lineWidth: 1.5))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func shortMonth(_ d: Date) -> String {
        d.formatted(.dateTime.month(.abbreviated).locale(AppLanguageChoice.locale))
    }

    private func shift(_ by: Int) {
        if let m = CycleMath.calendar.date(byAdding: .month, value: by, to: month) { withAnimation(Motion.selectAnimation) { month = m } }
    }

    // MARK: Wochenraster

    /// Montage der Wochen, die den Monat berühren.
    private var weekStarts: [Date] {
        let cal = CycleMath.calendar
        let count = cal.range(of: .day, in: .month, for: month)?.count ?? 30
        let lead = (cal.component(.weekday, from: month) + 5) % 7
        let first = CycleMath.add(-lead, to: month)
        let weeks = (lead + count + 6) / 7
        return (0..<weeks).map { CycleMath.add($0 * 7, to: first) }
    }

    private var marks: Marks {
        let s = settings
        let spans = Diary.periodSpans(logs)
        let period = Set(logs.filter(\.isPeriod).map(\.day))
        let entries = Set(logs.filter { !$0.symptomsRaw.isEmpty || !$0.note.isEmpty || $0.temperature != nil }.map(\.day))
        guard !spans.isEmpty, !s.paused else { return (period, [], [], [], entries) }
        let p = CycleMath.projected(periods: spans, today: today, usualCycle: s.usualCycle, usualPeriod: s.usualPeriod, cycles: 3)
        let showFertile = s.showFertile && FertileWindow.enabled
        return (period, p.period.subtracting(period), showFertile ? p.fertile : [], showFertile ? p.ovulation : [], entries)
    }

    private var weekGrid: some View {
        let m = marks
        let symbols = weekdaySymbols
        let starts = weekStarts
        return VStack(spacing: 0) {
            HStack(spacing: 0) {
                Color.clear.frame(width: weekColumn, height: 1)
                ForEach(0..<7, id: \.self) { i in
                    Text(symbols[i])
                        .font(Typo.kicker)
                        .foregroundStyle(Palette.mute)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .padding(.leading, 5)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(.bottom, 4)
            .accessibilityHidden(true)
            ForEach(starts, id: \.self) { monday in
                weekRow(monday, m)
            }
            Rule(weight: 2)
        }
    }

    private func weekRow(_ monday: Date, _ m: Marks) -> some View {
        let iso = Calendar(identifier: .iso8601)
        return HStack(spacing: 0) {
            Text("\(iso.component(.weekOfYear, from: monday))")
                .font(Typo.note)
                .foregroundStyle(Palette.mute)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .padding(.top, 6)
                .frame(width: weekColumn, height: rowHeight, alignment: .topLeading)
                .accessibilityHidden(true)
            ForEach(0..<7, id: \.self) { i in
                dayCell(CycleMath.add(i, to: monday), m)
            }
        }
        .frame(height: rowHeight)
        .overlay(alignment: .top) { Rule() }
    }

    private var weekdaySymbols: [String] {
        var cal = CycleMath.calendar
        cal.locale = AppLanguageChoice.locale
        let s = cal.shortStandaloneWeekdaySymbols
        return Array(s[1...]) + [s[0]]
    }

    private func dayCell(_ d: Date, _ m: Marks) -> some View {
        let isPeriod = editing ? editDays.contains(d) : m.period.contains(d)
        let isFuture = d > today
        let inMonth = CycleMath.calendar.isDate(d, equalTo: month, toGranularity: .month)
        return Button {
            if editing {
                guard !isFuture else { return }
                if editDays.contains(d) { editDays.remove(d) } else { editDays.insert(d) }
                Haptics.tick()
            } else {
                selected = d
            }
        } label: {
            DayCell(day: CycleMath.calendar.component(.day, from: d),
                    isPeriod: isPeriod,
                    isForecast: !editing && !isPeriod && m.forecast.contains(d),
                    isFertile: !editing && m.fertile.contains(d),
                    isOvulation: !editing && m.ovulation.contains(d),
                    hasEntry: !editing && m.entries.contains(d),
                    isToday: d == today,
                    isSelected: !editing && selected == d,
                    dimmed: !inMonth || (editing && isFuture))
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity, minHeight: 44)
        .accessibilityLabel(accessibility(d, m, isPeriod: isPeriod))
        .accessibilityAddTraits(selected == d ? [.isSelected] : [])
    }

    private func accessibility(_ d: Date, _ m: Marks, isPeriod: Bool) -> String {
        var parts = [d.longDay]
        if isPeriod { parts.append(T("legend.period")) }
        if m.forecast.contains(d) { parts.append(T("legend.forecast")) }
        if m.ovulation.contains(d) { parts.append(T("legend.ovulation")) } else if m.fertile.contains(d) { parts.append(T("legend.fertile")) }
        if m.entries.contains(d) { parts.append(T("legend.entry")) }
        return parts.joined(separator: ", ")
    }

    private var legend: some View {
        let showFertile = settings.showFertile && FertileWindow.enabled
        return FlowRows(spacing: 12) {
            LegendItem(kind: .period, title: T("legend.period"))
            LegendItem(kind: .forecast, title: T("legend.forecast"))
            if showFertile {
                LegendItem(kind: .fertile, title: T("legend.fertile"))
                LegendItem(kind: .ovulation, title: T("legend.ovulation"))
            }
            LegendItem(kind: .entry, title: T("legend.entry"))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Bearbeiten

    private var editBar: some View {
        VStack(alignment: .leading, spacing: PremiumMetrics.row) {
            Text(T("cal.edit.hint"))
                .font(Typo.body)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: PremiumMetrics.row) {
                Button { editing = false } label: { Text(T("common.cancel")) }
                    .buttonStyle(BarButtonStyle())
                Button { saveEdit() } label: { Text(T("common.save")) }
                    .buttonStyle(BarButtonStyle(filled: true))
            }
        }
    }

    // MARK: Gewählter Tag

    private func dayBlock(_ d: Date) -> some View {
        let log = logs.first { $0.day == d }
        return VStack(alignment: .leading, spacing: 0) {
            Kicker(text: d.longDay, color: Palette.ink).padding(.bottom, 6)
            Rule(weight: 2)
            if let log, !log.isEmpty {
                if let f = log.flow {
                    RuledRow(T("group.flow")) { Text(f.title).font(Typo.body).foregroundStyle(Palette.ink) }
                } else if log.isPeriod {
                    RuledRow(T("group.flow")) { Text(T("legend.period")).font(Typo.body).foregroundStyle(Palette.ink) }
                }
                let symptoms = Symptom.allCases.filter(log.symptoms.contains)
                if !symptoms.isEmpty {
                    RuledRow(T("csv.symptoms")) {
                        Text(symptoms.map(\.title).joined(separator: " · "))
                            .font(Typo.body).foregroundStyle(Palette.ink)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                if let t = log.temperature {
                    RuledRow(T("report.col.temp")) { Text(t.twoDecimals + " °C").font(Typo.body).foregroundStyle(Palette.ink) }
                }
                if !log.note.isEmpty {
                    RuledRow(T("entry.note")) {
                        Text(log.note).font(Typo.body).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
                    }
                }
            } else {
                Text(T("cal.day.empty"))
                    .font(Typo.body)
                    .foregroundStyle(Palette.mute)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .overlay(alignment: .bottom) { Rule() }
            }
            if d <= today {
                Button { onAdd(d) } label: {
                    LineButtonLabel(title: "+ " + T("cal.day.add"), color: Palette.stampText, chevron: false)
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: Was kommt (geschätzt)

    private struct Upcoming: Identifiable {
        let id: String
        let kind: LegendItem.Kind
        let title: String
        let when: String
        let date: Date
    }

    private var upcomingItems: [Upcoming] {
        let s = settings
        let spans = Diary.periodSpans(logs)
        guard !spans.isEmpty, !s.paused else { return [] }
        let f = CycleMath.forecast(periods: spans, today: today, usualCycle: s.usualCycle, usualPeriod: s.usualPeriod)
        guard let next = f.nextStart else { return [] }
        var items: [Upcoming] = []
        let periodText: String
        let periodDate: Date
        if let r = f.nextRange {
            periodText = T("cal.upcoming.range", r.lowerBound.dayMonth, r.upperBound.dayMonth)
            periodDate = r.lowerBound
        } else {
            periodText = T("cal.upcoming.range", next.dayMonth, CycleMath.add(max(0, f.periodLength - 1), to: next).dayMonth)
            periodDate = next
        }
        items.append(Upcoming(id: "period", kind: .forecast, title: T("legend.forecast"), when: periodText, date: periodDate))
        if s.showFertile && FertileWindow.enabled, let fertile = f.fertile, let ovulation = f.ovulation {
            // Liegen die fruchtbaren Tage schon zurück, die der nächsten Runde zeigen.
            let shift = fertile.upperBound < today ? f.cycleLength : 0
            let lo = CycleMath.add(shift, to: fertile.lowerBound), hi = CycleMath.add(shift, to: fertile.upperBound)
            let ov = CycleMath.add(shift, to: ovulation)
            items.append(Upcoming(id: "fertile", kind: .fertile, title: T("legend.fertile"),
                                  when: T("cal.upcoming.range", lo.dayMonth, hi.dayMonth), date: lo))
            items.append(Upcoming(id: "ovulation", kind: .ovulation, title: T("legend.ovulation"),
                                  when: T("today.ribbon.next", ov.dayMonth), date: ov))
        }
        return items.sorted { $0.date < $1.date }
    }

    private var upcoming: some View {
        let items = upcomingItems
        return VStack(alignment: .leading, spacing: 0) {
            Kicker(text: T("cal.upcoming")).padding(.bottom, 6)
            Rule(weight: 2)
            if items.isEmpty {
                Text(T("cal.upcoming.none"))
                    .font(Typo.body)
                    .foregroundStyle(Palette.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 10)
            }
            ForEach(items) { item in
                HStack(alignment: .center, spacing: 10) {
                    LegendItem(kind: item.kind, title: item.title)
                    Spacer(minLength: 8)
                    Text(item.when)
                        .font(Typo.bodyStrong)
                        .foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.trailing)
                }
                .frame(minHeight: 44)
                .overlay(alignment: .bottom) { Rule() }
                .accessibilityElement(children: .combine)
            }
        }
    }

    // MARK: Bearbeiten speichern

    private func startEdit() {
        editDays = Set(logs.filter(\.isPeriod).map(\.day))
        editing = true
    }

    private func saveEdit() {
        let range = CycleMath.add(-400, to: today)...today
        Diary.setPeriodDays(editDays, inMonthsOf: range, in: context)
        // Nachgetragene Perioden gelten als beendet (keine automatische Fortführung).
        for s in CycleMath.spans(fromDays: editDays) where s.end < today { Diary.endPeriod(startedOn: s.start) }
        editing = false
        Haptics.success()
    }
}

/// Ein Tag im Wochenraster: Ziffer oben links, Bänder unten (durchgehend, weil die Zellen ohne Abstand stehen).
struct DayCell: View {
    let day: Int
    let isPeriod: Bool
    let isForecast: Bool
    let isFertile: Bool
    let isOvulation: Bool
    let hasEntry: Bool
    let isToday: Bool
    let isSelected: Bool
    let dimmed: Bool

    var body: some View {
        ZStack(alignment: .topLeading) {
            bands
            HStack(spacing: 2) {
                Text("\(day)")
                    .font(Typo.calendarDay)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .foregroundStyle(isToday ? Palette.paper : Palette.ink)
                    .padding(.horizontal, isToday ? 4 : 0)
                    .background(isToday ? Palette.ink : Color.clear)
                if hasEntry {
                    Circle().fill(Palette.stampText).frame(width: 5, height: 5)
                }
            }
            .padding(.leading, 5)
            .padding(.top, 5)
            .opacity(dimmed ? 0.35 : 1)
            if isOvulation {
                Circle()
                    .fill(Palette.mustard)
                    .frame(width: 10, height: 10)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    .padding(.top, 6)
                    .padding(.trailing, 5)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .overlay(alignment: .leading) { Rectangle().fill(Palette.ink).frame(width: 1) }
        .overlay {
            if isSelected { Rectangle().strokeBorder(Palette.ink, lineWidth: 2) }
        }
        .contentShape(Rectangle())
    }

    @ViewBuilder private var bands: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 0)
            if isPeriod {
                Rectangle().fill(Palette.stamp).frame(height: 18)
            } else if isForecast {
                Hatch(color: Palette.stamp)
                    .frame(height: 18)
                    .overlay(alignment: .top) { Rectangle().fill(Palette.stamp).frame(height: 2) }
                    .overlay(alignment: .bottom) { Rectangle().fill(Palette.stamp).frame(height: 2) }
            } else if isFertile {
                Rectangle().fill(Palette.pencil).frame(height: 6).padding(.bottom, 6)
            }
            Color.clear.frame(height: 8)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
