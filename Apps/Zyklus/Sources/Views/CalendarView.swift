import SwiftUI
import SwiftData
import PhotoCore

/// Kalender (Entwurf Kalender-A1): Monat mit runden Tagen, eigene Legende, „Periodentage bearbeiten“ (Tage antippen,
/// Speichern), gewählter Tag mit seinen Einträgen. Vorausschau und fruchtbare Tage nur geschätzt.
struct CalendarView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \DayLog.day) private var logs: [DayLog]
    @State private var month = CycleMath.calendar.date(from: CycleMath.calendar.dateComponents([.year, .month], from: .now)) ?? .now
    @State private var editing = false
    @State private var editDays: Set<Date> = []
    @State private var selected: Date? = CycleMath.day(.now)
    let onAdd: (Date) -> Void

    private var settings: CycleSettings { CycleSettings.load() }
    private var today: Date { CycleMath.day(.now) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: PremiumMetrics.section) {
                    monthHeader
                    Card { grid }
                    if !editing { legend }
                    if editing {
                        HStack(spacing: PremiumMetrics.row) {
                            Button(T("common.cancel")) { editing = false }.buttonStyle(OutlineButtonStyle(color: Palette.plum))
                            Button(T("common.save")) { saveEdit() }.buttonStyle(GarnetButtonStyle())
                        }
                        Text(T("cal.edit.hint")).textRole(.note).foregroundStyle(Color.readableSecondary).multilineTextAlignment(.center)
                    } else {
                        if let selected { dayCard(selected) }
                        Button { startEdit() } label: { Label(T("cal.edit"), systemImage: "pencil") }
                            .buttonStyle(OutlineButtonStyle())
                        EstimateNote()
                    }
                }
                .padding(.horizontal, PremiumMetrics.outer)
                .padding(.bottom, PremiumMetrics.section)
            }
            .screenBackground()
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var monthHeader: some View {
        HStack {
            Button { shift(-1) } label: { Image(systemName: "chevron.left").frame(width: 44, height: 44) }
                .accessibilityLabel(T("cal.prev"))
            Spacer()
            Text(month.monthYear).textRole(.bodyStrong)
            Spacer()
            Button { shift(1) } label: { Image(systemName: "chevron.right").frame(width: 44, height: 44) }
                .accessibilityLabel(T("cal.next"))
        }
        .foregroundStyle(Palette.plum)
        .padding(.top, PremiumMetrics.tight)
        .overlay(alignment: .bottom) {
            // „Zurück zu heute“ (Leitbild-Stärke laut Video-Auswertung), nur wenn ein anderer Monat offen ist.
            if !CycleMath.calendar.isDate(month, equalTo: today, toGranularity: .month) {
                Button(T("cal.backToday")) {
                    withAnimation(Motion.selectAnimation) {
                        month = CycleMath.calendar.date(from: CycleMath.calendar.dateComponents([.year, .month], from: today)) ?? today
                        selected = today
                    }
                }
                .textRole(.note)
                .foregroundStyle(Palette.garnet)
                .offset(y: 18)
            }
        }
        .padding(.bottom, 8)
    }

    private func shift(_ by: Int) {
        if let m = CycleMath.calendar.date(byAdding: .month, value: by, to: month) { withAnimation(Motion.selectAnimation) { month = m } }
    }

    // MARK: Raster

    private var monthDays: [Date?] {
        let cal = CycleMath.calendar
        let count = cal.range(of: .day, in: .month, for: month)?.count ?? 30
        let lead = (cal.component(.weekday, from: month) + 5) % 7
        return Array(repeating: nil, count: lead) + (0..<count).map { CycleMath.add($0, to: month) }
    }

    private var marks: (period: Set<Date>, forecast: Set<Date>, fertile: Set<Date>, ovulation: Set<Date>, entries: Set<Date>) {
        let s = settings
        let spans = Diary.periodSpans(logs)
        let period = Set(logs.filter(\.isPeriod).map(\.day))
        let entries = Set(logs.filter { !$0.symptomsRaw.isEmpty || !$0.note.isEmpty || $0.temperature != nil }.map(\.day))
        guard !spans.isEmpty, !s.paused else { return (period, [], [], [], entries) }
        let p = CycleMath.projected(periods: spans, today: today, usualCycle: s.usualCycle, usualPeriod: s.usualPeriod, cycles: 3)
        let showFertile = s.showFertile && FertileWindow.enabled
        return (period, p.period.subtracting(period), showFertile ? p.fertile : [], showFertile ? p.ovulation : [], entries)
    }

    private var grid: some View {
        let m = marks
        let symbols = weekdaySymbols
        return LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 0), count: 7), spacing: 4) {
            ForEach(0..<7, id: \.self) { i in
                Text(symbols[i]).textRole(.note).fontWeight(.semibold).foregroundStyle(Color.readableSecondary)
            }
            ForEach(Array(monthDays.enumerated()), id: \.offset) { _, d in
                if let d { dayCell(d, m) } else { Color.clear.frame(height: 44) }
            }
        }
    }

    private var weekdaySymbols: [String] {
        var cal = CycleMath.calendar
        cal.locale = AppLanguageChoice.locale
        let s = cal.veryShortStandaloneWeekdaySymbols
        return Array(s[1...]) + [s[0]]
    }

    private func dayCell(_ d: Date, _ m: (period: Set<Date>, forecast: Set<Date>, fertile: Set<Date>, ovulation: Set<Date>, entries: Set<Date>)) -> some View {
        let isPeriod = editing ? editDays.contains(d) : m.period.contains(d)
        let isToday = d == today
        let isFuture = d > today
        return Button {
            if editing {
                guard !isFuture else { return }
                if editDays.contains(d) { editDays.remove(d) } else { editDays.insert(d) }
                Haptics.tick()
            } else {
                selected = d
            }
        } label: {
            Text("\(CycleMath.calendar.component(.day, from: d))")
                .textRole(.body)
                .fontWeight(isToday || selected == d ? .bold : .regular)
                .frame(width: 38, height: 38)
                .foregroundStyle(textColor(isPeriod: isPeriod, isToday: isToday, dimmed: isFuture && editing))
                .background {
                    if isPeriod { Circle().fill(Palette.garnet) }
                    else if isToday { Circle().fill(Palette.plum) }
                    else if !editing, m.fertile.contains(d) { Circle().fill(Palette.sageSoft) }
                }
                .overlay {
                    if !editing, !isPeriod, m.forecast.contains(d) {
                        Circle().strokeBorder(Palette.garnet, style: StrokeStyle(lineWidth: 2, dash: [3, 2]))
                    } else if !editing, m.ovulation.contains(d) {
                        Circle().strokeBorder(Palette.sage, lineWidth: 2.5)
                    } else if editing, !isPeriod, !isFuture {
                        Circle().strokeBorder(Color.secondary.opacity(0.35), lineWidth: 1)
                    } else if !editing, selected == d, !isToday {
                        Circle().strokeBorder(Palette.plum, lineWidth: 1.5)
                    }
                }
                .overlay(alignment: .bottom) {
                    if !editing, m.entries.contains(d) { Circle().fill(Palette.plum).frame(width: 5, height: 5).offset(y: 4) }
                }
                .frame(maxWidth: .infinity, minHeight: 44)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibility(d, m, isPeriod: isPeriod))
    }

    private func textColor(isPeriod: Bool, isToday: Bool, dimmed: Bool) -> Color {
        if isPeriod { return .white }
        if isToday { return Color(uiColor: .systemBackground) }
        return dimmed ? Color.readableSecondary : Color.primary
    }

    private func accessibility(_ d: Date, _ m: (period: Set<Date>, forecast: Set<Date>, fertile: Set<Date>, ovulation: Set<Date>, entries: Set<Date>), isPeriod: Bool) -> String {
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

    private func dayCard(_ d: Date) -> some View {
        let log = logs.first { $0.day == d }
        return Card {
            VStack(alignment: .leading, spacing: PremiumMetrics.tight) {
                Text(d.longDay).textRole(.bodyStrong)
                if let log, !log.isEmpty {
                    FlowRows {
                        if let f = log.flow { Chip(f.title, systemImage: "drop.fill") } else if log.isPeriod { Chip(T("legend.period"), systemImage: "drop.fill") }
                        ForEach(Symptom.allCases.filter(log.symptoms.contains)) { Chip($0.title) }
                        if let t = log.temperature { Chip(t.twoDecimals + " °C", systemImage: "thermometer.medium") }
                    }
                    if !log.note.isEmpty { Text(log.note).textRole(.body).foregroundStyle(Color.readableSecondary) }
                } else {
                    Text(T("cal.day.empty")).textRole(.note).foregroundStyle(Color.readableSecondary)
                }
                if d <= today {
                    Button { onAdd(d) } label: { Label(T("cal.day.add"), systemImage: "plus") }
                        .textRole(.bodyStrong)
                        .foregroundStyle(Palette.garnet)
                        .padding(.top, 4)
                }
            }
        }
    }

    // MARK: Bearbeiten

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
