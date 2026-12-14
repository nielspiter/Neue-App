import SwiftUI
import SwiftData
import PhotoCore

/// Kalender (Entwurfssatz 2, Kalender-2 „Wochenzeilen mit durchgehenden Bändern“): Monatskopf mit Vor/Zurück und
/// Wischen (Abstimmung Einbau Nr. 3), Kalenderwochen am Rand, Periode als Band (gefüllt = eingetragen, schraffiert = geschätzt), fruchtbar als Linie,
/// Eisprung als Raute; darunter der gewählte Tag und „Was kommt“ (Pflicht-Verbesserung Nr. 6). Alles Geschätzte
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
                        .simultaneousGesture(swipe)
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

    /// Monatskopf: ‹ Monat › (Vor/Zurück, je 44 pt), darunter „Zurück zu heute“ und „Periodentage bearbeiten“.
    private var monthHeader: some View {
        let cal = CycleMath.calendar
        return VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .center, spacing: 8) {
                arrowButton("‹", label: T("cal.prev")) { shift(-1) }
                VStack(alignment: .leading, spacing: 0) {
                    Kicker(text: "\(cal.component(.year, from: month))")
                    Text(month.formatted(.dateTime.month(.wide).locale(AppLanguageChoice.locale)))
                        .font(Typo.title)
                        .foregroundStyle(Palette.ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
                .accessibilityLabel(month.monthYear)
                arrowButton("›", label: T("cal.next")) { shift(1) }
            }
            HStack(alignment: .center, spacing: 12) {
                if !cal.isDate(month, equalTo: today, toGranularity: .month) {
                    Button {
                        withAnimation(Motion.selectAnimation) {
                            month = cal.date(from: cal.dateComponents([.year, .month], from: today)) ?? today
                            selected = today
                        }
                    } label: {
                        Text(T("cal.backToday"))
                            .font(Typo.label)
                            .foregroundStyle(Palette.stampText)
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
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
        }
        .padding(.top, PremiumMetrics.tight)
    }

    private func arrowButton(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(verbatim: symbol)
                .font(Typo.figure)
                .foregroundStyle(Palette.ink)
                .frame(width: 48, height: 48)
                .overlay(RoundedRectangle(cornerRadius: 3).strokeBorder(Palette.ink, lineWidth: 1.5))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    /// Waagrecht wischen: nach links = nächster Monat, nach rechts = voriger. Senkrechtes Scrollen bleibt frei.
    private var swipe: some Gesture {
        DragGesture(minimumDistance: 24)
            .onEnded { value in
                let dx = value.translation.width
                let dy = value.translation.height
                guard abs(dx) > 60, abs(dx) > abs(dy) * 1.5 else { return }
                shift(dx < 0 ? 1 : -1)
                Haptics.tick()
            }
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
        let entries = Set(logs.filter { log in
            !log.symptomsRaw.isEmpty || !log.note.isEmpty || log.temperature != nil || !(log.declinedRaw ?? "").isEmpty
        }.map(\.day))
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
        if isPeriod { parts.append(T("legend.measured")) }
        if m.forecast.contains(d) { parts.append(T("legend.forecast")) }
        if m.ovulation.contains(d) { parts.append(T("legend.ovulation")) } else if m.fertile.contains(d) { parts.append(T("legend.fertile")) }
        if m.entries.contains(d) { parts.append(T("legend.entry")) }
        return parts.joined(separator: ", ")
    }

    private var legend: some View {
        let showFertile = settings.showFertile && FertileWindow.enabled
        return FlowRows(spacing: 12) {
            LegendItem(kind: .period, title: T("legend.measured"))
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

    /// Zyklustag eines Tages (1 = erster Periodentag), nil ohne Periode davor oder nach mehr als 60 Tagen.
    private func cycleDay(_ d: Date) -> Int? {
        guard let start = Diary.periodSpans(logs).last(where: { $0.start <= d })?.start else { return nil }
        let n = CycleMath.days(from: start, to: d) + 1
        return n <= 60 ? n : nil
    }

    /// Tagesbereich unter dem Kalender: Datum, Zyklustag, Angaben, Schätzung, „Eintrag bearbeiten“.
    private func dayBlock(_ d: Date) -> some View {
        let log = logs.first { $0.day == d }
        let hasLog = log.map { !$0.isEmpty } ?? false
        return VStack(alignment: .leading, spacing: 0) {
            Text(d.longDay)
                .font(Typo.bodyStrong)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .padding(.bottom, 6)
            Rule(weight: 2)
            if let cd = cycleDay(d) {
                RuledRow(T("today.stamp")) { valueText("\(cd)") }
            }
            estimateRow(d)
            if let log, hasLog {
                loggedRows(log)
            } else {
                Text(T("cal.day.empty"))
                    .font(Typo.body)
                    .foregroundStyle(Palette.mute)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .overlay(alignment: .bottom) { Rule() }
            }
            if d <= today {
                Button { onAdd(d) } label: {
                    LineButtonLabel(title: hasLog ? T("cal.day.edit") : "+ " + T("cal.day.add"), color: Palette.stampText, chevron: hasLog)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func valueText(_ s: String) -> some View {
        Text(s).font(Typo.body).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
    }

    /// Was für diesen Tag nur geschätzt ist (vorausberechnete Periode, fruchtbar, Eisprung).
    @ViewBuilder private func estimateRow(_ d: Date) -> some View {
        let parts = estimateParts(d)
        if !parts.isEmpty {
            RuledRow(T("cal.day.estimate")) { valueText(parts.joined(separator: " · ")) }
        }
    }

    private func estimateParts(_ d: Date) -> [String] {
        let m = marks
        var parts: [String] = []
        if m.forecast.contains(d) { parts.append(T("legend.forecast")) }
        if m.ovulation.contains(d) {
            parts.append(T("legend.ovulation"))
        } else if m.fertile.contains(d) {
            parts.append(T("legend.fertile"))
        }
        return parts
    }

    /// Eingetragene Angaben: Blutung, Merkmale, ausdrücklich „nein“, Temperatur, Notiz.
    @ViewBuilder private func loggedRows(_ log: DayLog) -> some View {
        if let f = log.flow {
            RuledRow(T("group.flow")) { valueText(f.title) }
        } else if log.isPeriod {
            RuledRow(T("group.flow")) { valueText(T("legend.measured")) }
        }
        let symptoms = Symptom.allCases.filter(log.symptoms.contains)
        if !symptoms.isEmpty {
            RuledRow(T("csv.symptoms")) { valueText(symptoms.map(\.title).joined(separator: " · ")) }
        }
        let declined = declinedTitles(log.declined)
        if !declined.isEmpty {
            RuledRow(T("cal.day.no")) { valueText(declined.joined(separator: " · ")) }
        }
        if let t = log.temperature {
            RuledRow(T("report.col.temp")) { valueText(t.twoDecimals + " °C") }
        }
        if !log.note.isEmpty {
            RuledRow(T("entry.note")) { valueText(log.note) }
        }
    }

    private func declinedTitles(_ set: Set<EntryQuestion>) -> [String] {
        var result: [String] = []
        if set.contains(.flow) { result.append(T("group.flow")) }
        for g in SymptomGroup.allCases where set.contains(.group(g)) { result.append(g.title) }
        return result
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
                Diamond()
                    .fill(Palette.mustard)
                    .overlay(Diamond().stroke(Palette.ink, lineWidth: 1))
                    .frame(width: 12, height: 12)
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
