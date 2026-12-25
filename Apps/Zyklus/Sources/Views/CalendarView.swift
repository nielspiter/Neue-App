import SwiftUI
import SwiftData
import PhotoCore

/// Kalender: Monatskopf mit zwei Pfeilen und Wischen, ein Raster ohne Kästchen. Eingetragenes ist eine dicke Linie unter
/// den Tagen, Geschätztes sind dünne Linien: drei für die erwartete Periode, eine für die Tage, an denen sie schon beginnen
/// könnte, zwei blaue für fruchtbare Tage. Darunter der gewählte Tag mit dem Knopf zum Eintragen.
struct CalendarView: View {
    @Environment(\.modelContext) private var context
    @Environment(CycleStore.self) private var store
    @Query(sort: \DayLog.day) private var logs: [DayLog]
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var month = CycleMath.monthStart(.now)
    @State private var editing = false
    @State private var editDays: Set<Date> = []
    @State private var selected: Date? = CycleMath.day(.now)
    /// Zeilenhöhe des Rasters (Blindtest v7: kompakter, damit die Tageskarte früher sichtbar ist). 62 pt: Ziffernkreis 38
    /// (Eintrags-Punkt darin), 2 pt, Bänder-Zeile 10, dann 12 pt Luft plus 4 pt Zeilenabstand bis zur nächsten Woche
    /// (Blindtest v15: Bänder gehören sichtbar zur Zeile darüber; vom Band zur eigenen Ziffer ≈ 14 pt, zur nächsten ≈ 28 pt).
    @ScaledMetric(relativeTo: .title3) private var rowHeight: CGFloat = 62
    let onAdd: (Date) -> Void

    private var settings: CycleSettings { store.settings }
    private var today: Date { store.today }

    typealias Marks = (period: Set<Date>, possible: Set<Date>, forecast: Set<Date>, fertile: Set<Date>, ovulation: Set<Date>,
                       entries: Set<Date>)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    monthHeader
                    VStack(alignment: .leading, spacing: 12) {
                        weekGrid
                            .simultaneousGesture(swipe)
                        if !editing {
                            legend
                        }
                    }
                    if editing {
                        editBar
                    } else {
                        if let selected { dayBlock(selected) }
                        upcoming
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, Leicht.pageBottom)
            }
            .appBackground()
            .coversStatusBar()
            .toolbar(.hidden, for: .navigationBar)
        }
        // Neuer Tag oder neue Zeitzone: wieder heute zeigen, außer es wird gerade bearbeitet.
        .onChange(of: store.today) { _, now in
            guard !editing else { return }
            selected = now
            month = CycleMath.monthStart(now)
        }
    }

    // MARK: Kopf

    /// Monatskopf: „Dezember 2026“ mit zwei runden Pfeilen (je 44 pt), darunter „Zurück zu heute“ und
    /// „Periodentage bearbeiten“.
    private var monthHeader: some View {
        let cal = CycleMath.calendar
        return VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .center, spacing: 12) {
                (Text(month.formatted(.dateTime.month(.wide).locale(AppLanguageChoice.locale)))
                    .foregroundColor(Palette.ink)
                 + Text(verbatim: " \(cal.component(.year, from: month))")
                    .foregroundColor(Palette.mute))
                    .font(Typo.title)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityLabel(month.monthYear)
                    .accessibilityAddTraits(.isHeader)
                RoundIconButton(systemImage: "chevron.left", label: T("cal.prev")) { shift(-1) }
                RoundIconButton(systemImage: "chevron.right", label: T("cal.next")) { shift(1) }
            }
            .padding(.horizontal, 4)
            // Bei sehr großer Schrift untereinander, sonst brächen die Wörter in den Knöpfen.
            let buttons = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
                                                       : AnyLayout(HStackLayout(alignment: .center, spacing: 12))
            buttons {
                if !cal.isDate(month, equalTo: today, toGranularity: .month) {
                    Button {
                        withAnimation(Motion.selectAnimation) {
                            month = CycleMath.monthStart(today)
                            selected = today
                        }
                    } label: {
                        Text(T("cal.backToday"))
                            .font(Typo.bodyStrong)
                            .foregroundStyle(Palette.coralText)
                            .frame(minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
                if !typeSize.isAccessibilitySize { Spacer(minLength: 8) }
                if !editing {
                    Button { startEdit() } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "pencil")
                                .font(.system(size: 13, weight: .regular))
                                .accessibilityHidden(true)
                            Text(T("cal.edit"))
                                .font(Typo.label)
                                .multilineTextAlignment(.center)
                        }
                        .foregroundStyle(Palette.ink)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Palette.surface, in: Capsule())
                        .overlay(Capsule().strokeBorder(Palette.line, lineWidth: 1))
                        .frame(minHeight: 44)
                        .contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 4)
        }
        .padding(.top, PremiumMetrics.tight)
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

    private var marks: Marks {
        let spans = Diary.periodSpans(logs)
        let period = Set(logs.filter(\.isPeriod).map(\.day))
        let entries = Set(logs.filter { log in
            !log.symptomsRaw.isEmpty || !log.note.isEmpty || log.temperature != nil || !(log.declinedRaw ?? "").isEmpty
        }.map(\.day))
        guard !spans.isEmpty, !settings.paused else { return (period, [], [], [], [], entries) }
        let p = CycleMath.projected(periods: spans, today: today, usualCycle: settings.usualCycle,
                                    usualPeriod: settings.usualPeriod, cycles: 3)
        let showFertile = store.showsFertile(logs)
        let forecast = p.period
        let f = store.forecast(spans)
        let possible = StartSpan.earlyDays(f, today: today).subtracting(period).subtracting(forecast)
        return (period, possible, forecast.subtracting(period), showFertile ? p.fertile : [], showFertile ? p.ovulation : [],
                entries)
    }

    private var weekGrid: some View {
        let m = marks
        let symbols = CycleMath.weekdaySymbols(AppLanguageChoice.locale)
        let starts = CycleMath.weeks(of: month)
        return VStack(spacing: 4) {
            HStack(spacing: 0) {
                ForEach(0..<7, id: \.self) { i in
                    Text(symbols[i])
                        .font(Typo.label)
                        .foregroundStyle(Palette.mute)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.bottom, 4)
            .accessibilityHidden(true)
            ForEach(starts, id: \.self) { monday in
                weekRow(monday, m)
            }
        }
    }

    private func weekRow(_ monday: Date, _ m: Marks) -> some View {
        HStack(spacing: 0) {
            ForEach(0..<7, id: \.self) { i in
                dayCell(CycleMath.add(i, to: monday), m, column: i)
            }
        }
        .frame(height: rowHeight)
    }

    private func dayCell(_ d: Date, _ m: Marks, column: Int) -> some View {
        let isPeriod = editing ? editDays.contains(d) : m.period.contains(d)
        let prev = CycleMath.add(-1, to: d), next = CycleMath.add(1, to: d)
        // Bänder enden an jedem Wochenrand mit runder Kappe (Blindtest v15): Jede Zeile trägt nur ihre eigenen Tage, eine
        // Zeile beginnt nie am linken Rand vor der ersten Tageszelle (`CalendarBands.joinsBefore/After`). Vorher (v13)
        // liefen sie bis an den Rand und blendeten weich aus – das las sich wie eine Linie ab dem Bildschirmrand.
        let periodBefore = editing ? editDays.contains(prev) : m.period.contains(prev)
        let periodAfter = editing ? editDays.contains(next) : m.period.contains(next)
        let isFuture = d > today
        let inMonth = isInMonth(d)
        // Regel Nachbarmonat (Blindtest v15, `CalendarBands.visible`): Eingetragenes (Periode, Eintrags-Punkt) steht auch
        // an Tagen des Nachbarmonats, das Band in voller Farbe, nur die Ziffer gedimmt (Blindtest v19); Vorausberechnetes (Periode, früher möglich, fruchtbar,
        // Eisprung) nur im gezeigten Monat (Blindtest v7: sonst stand am 3. Jan. ein einzelnes Blau).
        let showsLogged = CalendarBands.visible(.logged, inMonth: inMonth, editing: editing)
        let showsEstimate = !editing && CalendarBands.visible(.estimate, inMonth: inMonth, editing: editing)
        let prevEstimate = !editing && CalendarBands.visible(.estimate, inMonth: isInMonth(prev), editing: editing)
        let nextEstimate = !editing && CalendarBands.visible(.estimate, inMonth: isInMonth(next), editing: editing)
        let forecastBefore = prevEstimate && m.forecast.contains(prev)
        let forecastAfter = nextEstimate && m.forecast.contains(next)
        let possibleBefore = prevEstimate && m.possible.contains(prev)
        // Die eine dünne Linie mündet in die drei der erwarteten Periode.
        let possibleAfter = nextEstimate && (m.possible.contains(next) || m.forecast.contains(next))
        let fertileBefore = prevEstimate && m.fertile.contains(prev)
        let fertileAfter = nextEstimate && m.fertile.contains(next)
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
                    isPeriod: showsLogged && isPeriod,
                    isForecast: showsEstimate && !isPeriod && m.forecast.contains(d),
                    isPossible: showsEstimate && !isPeriod && m.possible.contains(d),
                    isFertile: showsEstimate && m.fertile.contains(d),
                    joinsBefore: CalendarBands.joinsBefore(column: column, previousMarked: isPeriod ? periodBefore : forecastBefore),
                    joinsAfter: CalendarBands.joinsAfter(column: column, nextMarked: isPeriod ? periodAfter : forecastAfter),
                    possibleJoinsBefore: CalendarBands.joinsBefore(column: column, previousMarked: possibleBefore),
                    possibleJoinsAfter: CalendarBands.joinsAfter(column: column, nextMarked: possibleAfter),
                    fertileJoinsBefore: CalendarBands.joinsBefore(column: column, previousMarked: fertileBefore),
                    fertileJoinsAfter: CalendarBands.joinsAfter(column: column, nextMarked: fertileAfter),
                    hasEntry: showsLogged && !editing && m.entries.contains(d),
                    isToday: d == today,
                    isSelected: !editing && selected == d,
                    dimmed: !inMonth || (editing && isFuture))
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity, minHeight: 44)
        .accessibilityLabel(accessibility(d, m, isPeriod: isPeriod))
        .accessibilityAddTraits(selected == d ? [.isSelected] : [])
    }

    private func isInMonth(_ d: Date) -> Bool {
        CycleMath.calendar.isDate(d, equalTo: month, toGranularity: .month)
    }

    private func accessibility(_ d: Date, _ m: Marks, isPeriod: Bool) -> String {
        var parts = [d.longDay]
        // Nachbarmonat: nur Eingetragenes, wie im Raster (`CalendarBands.visible`).
        guard editing || isInMonth(d) else {
            if isPeriod { parts.append(T("legend.measured")) }
            if m.entries.contains(d) { parts.append(T("legend.entry")) }
            return parts.joined(separator: ", ")
        }
        if isPeriod { parts.append(T("legend.measured")) }
        if m.possible.contains(d) { parts.append(T("legend.possible")) }
        if m.forecast.contains(d) { parts.append(T("legend.forecast")) }
        if m.ovulation.contains(d) { parts.append(T("legend.ovulation")) } else if m.fertile.contains(d) { parts.append(T("legend.fertile")) }
        if m.entries.contains(d) { parts.append(T("legend.entry")) }
        return parts.joined(separator: ", ")
    }

    /// Legende in einer Zeile, nur mit dem, was im Raster zu sehen ist, darunter der Hinweis.
    private var legend: some View {
        let m = marks
        let starts = CycleMath.weeks(of: month)
        let gridStart = starts.first ?? month
        let gridEnd = CycleMath.add(starts.count * 7 - 1, to: gridStart)
        let all = CalendarLegend.kinds(period: m.period, possible: m.possible, forecast: m.forecast, fertile: m.fertile,
                                       ovulation: m.ovulation, entries: m.entries, inMonth: isInMonth,
                                       inGrid: { $0 >= gridStart && $0 <= gridEnd })
        let kinds = CalendarLegend.compact(all)
        return VStack(alignment: .leading, spacing: 6) {
            if !kinds.isEmpty {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 18) { legendItems(kinds) }
                    VStack(alignment: .leading, spacing: 6) { legendItems(kinds) }
                }
            }
            Text(T("cal.legend.note"))
                .font(Typo.note)
                .foregroundStyle(Palette.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 4)
    }

    private func legendItems(_ kinds: [LegendItem.Kind]) -> some View {
        ForEach(kinds, id: \.self) { kind in
            LegendItem(kind: kind, title: legendTitle(kind))
        }
    }

    private func legendTitle(_ kind: LegendItem.Kind) -> String {
        switch kind {
        case .period: return T("cal.legend.period")
        case .possible: return T("legend.possible")
        case .forecast, .forecastEarly: return T("cal.legend.forecast")
        case .fertile, .fertileOvulation: return T("cal.legend.fertile")
        case .ovulation: return T("legend.ovulation.plain")
        case .entry: return T("legend.entry")
        }
    }

    // MARK: Bearbeiten

    private var editBar: some View {
        Card(spacing: PremiumMetrics.row) {
            Text(T("cal.edit.hint"))
                .font(Typo.body)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: PremiumMetrics.row) {
                Button { editing = false } label: { Text(T("common.cancel")) }
                    .buttonStyle(PillButtonStyle(kind: .quiet))
                Button { saveEdit() } label: { Text(T("common.save")) }
                    .buttonStyle(PillButtonStyle())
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

    /// Der gewählte Tag: Datum, Zyklustag, Schätzung, Angaben und der Knopf zum Eintragen.
    private func dayBlock(_ d: Date) -> some View {
        let log = logs.first { $0.day == d }
        let hasLog = log.map { !$0.isEmpty } ?? false
        return VStack(alignment: .leading, spacing: 0) {
            dayHeader(d)
                .padding(.bottom, 6)
            estimateRow(d)
            if let log, hasLog {
                loggedRows(log)
            } else {
                Text(T("cal.day.empty"))
                    .font(Typo.body)
                    .foregroundStyle(Palette.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            }
            // Für kommende Tage gibt es nichts einzutragen.
            if d <= today {
                Button { onAdd(d) } label: { Text(hasLog ? T("cal.add.change") : T("entry.add")) }
                    .buttonStyle(PillButtonStyle())
                    .padding(.top, 14)
            }
        }
    }

    /// Kopf des gewählten Tages: Datum und „Zyklustag 24“ in einer Zeile, wenn beides ungekürzt passt, sonst der Zyklustag
    /// unter dem Datum (Blindtest v19, Portugiesisch: „sábado, 19 de / dezembro“ brach neben „Dia do ciclo 24“ um).
    /// Ohne Verkleinern der Schrift: In `ViewThatFits` kein `minimumScaleFactor` (Fotolauf 26: leere Seiten).
    @ViewBuilder private func dayHeader(_ d: Date) -> some View {
        if let cd = cycleDay(d) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(d.longDay)
                        .font(Typo.sheetTitle)
                        .foregroundStyle(Palette.ink)
                        .lineLimit(1)
                        .accessibilityAddTraits(.isHeader)
                    Spacer(minLength: 0)
                    Text(T("today.cycleDay", cd))
                        .font(Typo.label)
                        .foregroundStyle(Palette.mute)
                        .lineLimit(1)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(d.longDay)
                        .font(Typo.sheetTitle)
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    Text(T("today.cycleDay", cd))
                        .font(Typo.label)
                        .foregroundStyle(Palette.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        } else {
            CardHeader(d.longDay)
        }
    }

    private func valueText(_ s: String) -> some View {
        Text(s).font(Typo.body).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
    }

    /// Was für diesen Tag nur geschätzt ist (vorausberechnete Periode, fruchtbar, Eisprung).
    @ViewBuilder private func estimateRow(_ d: Date) -> some View {
        let parts = estimateParts(d)
        if !parts.isEmpty {
            RuledRow(T("cal.day.estimate")) { valueText(parts.joined(separator: NoBreak.dot)) }
        }
    }

    private func estimateParts(_ d: Date) -> [String] {
        let m = marks
        var parts: [String] = []
        // Die Zeile heißt schon „Geschätzt“: die Werte ohne zweiten Zusatz.
        if m.possible.contains(d) { parts.append(T("legend.possible")) }
        if m.forecast.contains(d) { parts.append(T("legend.period")) }
        if m.ovulation.contains(d) {
            parts.append(T("legend.ovulation.plain"))
        } else if m.fertile.contains(d) {
            parts.append(T("legend.fertile.plain"))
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
            RuledRow(T("csv.symptoms")) { valueText(symptoms.map(\.standaloneTitle).joined(separator: NoBreak.dot)) }
        }
        let declined = declinedTitles(log.declined)
        if !declined.isEmpty {
            RuledRow(T("cal.day.no")) { valueText(declined.joined(separator: NoBreak.dot)) }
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
        let spans = Diary.periodSpans(logs)
        guard !spans.isEmpty, !settings.paused else { return [] }
        let f = store.forecast(spans)
        guard let next = f.nextStart else { return [] }
        var items: [Upcoming] = []
        // Dieselbe Spanne wie auf „Heute“; ab ihrem ersten Tag kann die Periode jeden Tag beginnen.
        let span = StartSpan.dates(f) ?? next...next
        items.append(Upcoming(id: "period", kind: .forecast, title: T("cal.upcoming.start"),
                              when: span.lowerBound <= today ? T("cal.upcoming.anyDay") : NoBreak.all(DayRange.text(span)),
                              date: max(span.lowerBound, today)))
        if store.showsFertile(logs), let upcoming = CycleMath.upcomingFertile(f, today: today) {
            items.append(Upcoming(id: "fertile", kind: .fertile, title: T("cal.upcoming.fertile"),
                                  when: DayRange.text(upcoming.window), date: upcoming.window.lowerBound))
            // Kopfzeile „Was kommt · geschätzt“ deckt alle Zeilen ab: kein „ca.“/„(geschätzt)“ je Zeile.
            items.append(Upcoming(id: "ovulation", kind: .ovulation, title: T("legend.ovulation.plain"),
                                  when: upcoming.ovulation.dayMonth, date: upcoming.ovulation))
        }
        return items.sorted { $0.date < $1.date }
    }

    private var upcoming: some View {
        let items = upcomingItems
        return VStack(alignment: .leading, spacing: 0) {
            CardHeader(T("cal.upcoming"))
                .padding(.horizontal, 4)
                .padding(.bottom, 8)
            Hairline()
            if items.isEmpty {
                Text(settings.paused ? T("cal.upcoming.paused") : T("cal.upcoming.none"))
                    .font(Typo.body)
                    .foregroundStyle(Palette.mute)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 10)
            }
            ForEach(items) { item in
                HStack(alignment: .center, spacing: 12) {
                    LegendSwatch(kind: item.kind)
                    ViewThatFits(in: .horizontal) {
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text(item.title).font(Typo.body).foregroundStyle(Palette.ink)
                            Spacer(minLength: 8)
                            Text(item.when).font(Typo.body).foregroundStyle(Palette.ink).monospacedDigit()
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.title).font(Typo.body).foregroundStyle(Palette.ink)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(item.when).font(Typo.body).foregroundStyle(Palette.ink).monospacedDigit()
                        }
                    }
                }
                .padding(.horizontal, 4)
                .padding(.vertical, 10)
                .frame(minHeight: 48)
                .overlay(alignment: .bottom) { Hairline() }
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
        let range = Date.distantPast...today
        Diary.setPeriodDays(editDays, inMonthsOf: range, in: context)
        // Nachgetragene Perioden gelten als beendet (keine automatische Fortführung).
        for s in CycleMath.spans(fromDays: editDays) where s.end < today { Diary.endPeriod(startedOn: s.start) }
        // Reicht die bearbeitete Periode bis heute, läuft sie wieder.
        if let last = CycleMath.spans(fromDays: editDays).last, last.end == today { Diary.reopenPeriod(startedOn: last.start) }
        editing = false
        Haptics.success()
    }
}

/// Ein Tag im Monatsraster: Ziffer mittig (heute dunkler Kreis, gewählt neutrale Fläche mit Rand), Eintrag als Punkt im
/// Kreis, darunter die Linien: eine dicke = eingetragene Periode, drei dünne = erwartet, eine dünne = könnte schon
/// beginnen, zwei blaue = fruchtbar. Sie laufen über benachbarte Tage durch und enden an jedem Wochenrand rund.
struct DayCell: View {
    let day: Int
    let isPeriod: Bool
    let isForecast: Bool
    var isPossible: Bool = false
    let isFertile: Bool
    var joinsBefore: Bool = false
    var joinsAfter: Bool = false
    var possibleJoinsBefore: Bool = false
    var possibleJoinsAfter: Bool = false
    var fertileJoinsBefore: Bool = false
    var fertileJoinsAfter: Bool = false
    let hasEntry: Bool
    let isToday: Bool
    let isSelected: Bool
    let dimmed: Bool
    private static let circle: CGFloat = 38

    var body: some View {
        // Bänder direkt unter der Ziffer (2 pt unter dem Kreis), Luft darunter zur nächsten Woche (Blindtest v15: die
        // Linien hingen mittig zwischen zwei Zeilen). Der Eintrags-Punkt sitzt im Ziffernkreis unter der Ziffer.
        VStack(spacing: 0) {
            dayNumber
                .frame(maxWidth: .infinity)
            // Bänder immer in voller Farbe, auch im Nachbarmonat (Blindtest v19: der 30. Nov. stand blassrosa da, die Legende
            // zeigt kräftiges Koralle). Gedimmt ist nur die Ziffer: Sie sagt „anderer Monat“, das Band „Periode“ – wie im
            // Kalender des iPhones, wo Termine im Nachbarmonat ihre Farbe behalten. Im Nachbarmonat stehen nur eingetragene
            // Bänder (`CalendarBands.visible`), keine Vorausberechnung; beim Bearbeiten sind künftige Tage leer.
            bands
                .frame(height: 11)
                .padding(.top, 2)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .contentShape(Rectangle())
    }

    private var dayNumber: some View {
        Text("\(day)")
            .font(Typo.calendarDay)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .foregroundStyle(isToday ? Palette.onInk : Palette.ink)
            // Nur die Ziffer gedimmt (Blindtest v19), nicht Eintrags-Punkt und Auswahlkreis.
            .opacity(dimmed ? 0.4 : 1)
            .frame(width: Self.circle, height: Self.circle)
            .background {
                if isToday {
                    Circle().fill(Palette.ink)
                } else if isSelected {
                    Circle().fill(Palette.coralTint)
                }
            }
            .overlay {
                if isSelected, !isToday { Circle().strokeBorder(Palette.ink, lineWidth: 1.5) }
            }
            .overlay(alignment: .bottom) {
                // Eintrag: Punkt unter der Ziffer im Kreis (wie im Kalender des iPhones), am heutigen Tag hell.
                if hasEntry {
                    Circle()
                        .fill(isToday ? Palette.onInk : Palette.mute)
                        .frame(width: 5, height: 5)
                        .padding(.bottom, 4)
                        .accessibilityHidden(true)
                }
            }
    }

    @ViewBuilder private var bands: some View {
        ZStack {
            if isPeriod {
                BandShape(joinsBefore: joinsBefore, joinsAfter: joinsAfter)
                    .fill(Palette.coral)
                    .frame(height: 9)
                    .padding(.leading, joinsBefore ? 0 : 5)
                    .padding(.trailing, joinsAfter ? 0 : 5)
            } else if isForecast {
                ThinLines(count: 3, color: Palette.coral, joinsBefore: joinsBefore, joinsAfter: joinsAfter, inset: 5)
            } else if isPossible {
                ThinLines(count: 1, color: Palette.coral, joinsBefore: possibleJoinsBefore, joinsAfter: possibleJoinsAfter,
                          inset: 5)
            } else if isFertile {
                ThinLines(count: 2, color: Palette.fertile, joinsBefore: fertileJoinsBefore, joinsAfter: fertileJoinsAfter,
                          inset: 5)
            }
        }
        .frame(maxWidth: .infinity)
    }
}
