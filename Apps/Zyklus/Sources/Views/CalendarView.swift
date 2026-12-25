import SwiftUI
import SwiftData
import PhotoCore

/// Kalender: Monatskopf mit zwei Pfeilen und Wischen, ein Raster ohne Kästchen. Unter jeder Ziffer steht dasselbe Zeichen
/// wie auf „Heute“: volle Blüte auf einem Band = eingetragene Periode, Umriss = möglich, blaue Linie dicht unter den Ziffern
/// = fruchtbar, Blatt = Eintrag.
/// Darunter der gewählte Tag, was als Nächstes kommt und der Knopf zum Eintragen.
struct CalendarView: View {
    @Environment(\.modelContext) private var context
    @Environment(CycleStore.self) private var store
    @Query(sort: \DayLog.day) private var logs: [DayLog]
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var month = CycleMath.monthStart(.now)
    @State private var editing = false
    @State private var editDays: Set<Date> = []
    @State private var selected: Date = CycleMath.day(.now)
    @State private var showLegend = false
    @ScaledMetric(relativeTo: .largeTitle) private var titleSize: CGFloat = 32
    let onAdd: (Date) -> Void

    private var settings: CycleSettings { store.settings }
    private var today: Date { store.today }
    private var isLarge: Bool { typeSize.isAccessibilitySize }

    /// Alles, was das Raster zeigt, einmal je Bild berechnet.
    private struct Marks {
        var period: Set<Date> = []
        var flows: [Date: Flow] = [:]
        var entries: Set<Date> = []
        var starts = PossibleStarts()
        var fertile: Set<Date> = []
        var ovulation: Set<Date> = []
    }

    var body: some View {
        let marks = self.marks
        FootPage {
            VStack(alignment: .leading, spacing: 0) {
                monthHeader
                grid(marks)
                    .simultaneousGesture(swipe)
                    .padding(.top, 2)
                legend
                    .padding(.top, 8)
                    .padding(.bottom, 10)
                if editing {
                    NoteText(T("cal.edit.hint"), font: Typo.body)
                        .padding(.top, 12)
                        .ruled()
                } else {
                    dayBlock(selected, marks)
                    upcoming
                }
            }
            .padding(.horizontal, Metrics.gutter)
            .padding(.top, 4)
        } foot: {
            foot
        }
        .clearsTabBar()
        .coversStatusBar()
        .sheet(isPresented: $showLegend) { LegendSheet() }
        // Neuer Tag oder neue Zeitzone: wieder heute zeigen, außer es wird gerade bearbeitet.
        .onChange(of: store.today) { _, now in
            guard !editing else { return }
            selected = now
            month = CycleMath.monthStart(now)
        }
        .onAppear {
            #if DEBUG
            if UserDefaults.standard.string(forKey: "shotOpen") == "legend" { showLegend = true }
            #endif
        }
    }

    // MARK: Kopf

    private var monthHeader: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 0) {
                if isLarge {
                    VStack(alignment: .leading, spacing: 0) {
                        monthText
                        Text(verbatim: year).font(Typo.body).foregroundStyle(Palette.mute)
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(.isHeader)
                } else {
                    (monthText + Text(verbatim: " ") + yearText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .accessibilityAddTraits(.isHeader)
                }
                Spacer(minLength: 0)
                IconButton(systemImage: "info.circle", label: T("cal.legend.title"), color: Palette.mute) { showLegend = true }
                IconButton(systemImage: "chevron.left", label: T("cal.prev")) { shift(-1) }
                IconButton(systemImage: "chevron.right", label: T("cal.next"), alignment: .trailing) { shift(1) }
            }
            .frame(minHeight: 46)
            if !CycleMath.calendar.isDate(month, equalTo: today, toGranularity: .month) {
                LinkButton(title: T("cal.backToday")) {
                    withAnimation(Motion.selectAnimation) {
                        month = CycleMath.monthStart(today)
                        selected = today
                    }
                }
            }
        }
    }

    private var monthText: Text {
        Text(month.formatted(.dateTime.month(.wide).locale(AppLanguageChoice.locale)))
            .font(.system(size: titleSize, weight: .semibold))
            .foregroundColor(Palette.ink)
    }

    private var year: String { "\(CycleMath.calendar.component(.year, from: month))" }

    private var yearText: Text {
        Text(verbatim: year)
            .font(.system(size: titleSize, weight: .regular))
            .foregroundColor(Palette.mute)
    }

    /// Waagrecht wischen: nach links = nächster Monat, nach rechts = voriger. Senkrechtes Rollen bleibt frei.
    private var swipe: some Gesture {
        DragGesture(minimumDistance: 24)
            .onEnded { value in
                let dx = value.translation.width, dy = value.translation.height
                guard abs(dx) > 60, abs(dx) > abs(dy) * 1.5 else { return }
                shift(dx < 0 ? 1 : -1)
                Haptics.tick()
            }
    }

    private func shift(_ by: Int) {
        if let m = CycleMath.calendar.date(byAdding: .month, value: by, to: month) {
            withAnimation(Motion.selectAnimation) { month = m }
        }
    }

    // MARK: Raster

    private var marks: Marks {
        var marks = Marks()
        for log in logs {
            if log.isPeriod { marks.period.insert(log.day) }
            if let flow = log.flow { marks.flows[log.day] = flow }
            if !log.symptomsRaw.isEmpty || !log.note.isEmpty || log.temperature != nil || !(log.declinedRaw ?? "").isEmpty {
                marks.entries.insert(log.day)
            }
        }
        let spans = Diary.periodSpans(logs)
        guard !spans.isEmpty, !settings.paused else { return marks }
        marks.starts = PossibleStarts.make(store.forecast(spans), today: today)
        if store.showsFertile(logs) {
            let p = CycleMath.projected(periods: spans, today: today, usualCycle: settings.usualCycle, usualPeriod: settings.usualPeriod)
            marks.fertile = p.fertile
            marks.ovulation = p.ovulation
        }
        return marks
    }

    private func grid(_ marks: Marks) -> some View {
        let symbols = CycleMath.weekdaySymbols(AppLanguageChoice.locale)
        return VStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(0..<7, id: \.self) { i in
                    Text(isLarge ? String(symbols[i].prefix(1)) : symbols[i])
                        .font(isLarge ? Typo.label : .system(size: 14))
                        .foregroundStyle(Palette.mute)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.bottom, 8)
            .accessibilityHidden(true)
            ForEach(CycleMath.weeks(of: month), id: \.self) { monday in
                HStack(spacing: 0) {
                    ForEach(0..<7, id: \.self) { i in cell(CycleMath.add(i, to: monday), marks) }
                }
                .background { bands(monday, marks) }
            }
        }
    }

    /// Band der Periode und Linie der fruchtbaren Tage hinter einer Woche.
    private func bands(_ monday: Date, _ marks: Marks) -> some View {
        let week = (-1...7).map { mark(CycleMath.add($0, to: monday), marks) }
        return WeekBands(period: WeekRun.make(week.map(\.isOnBand)), fertile: WeekRun.make(week.map { $0.kind == .fertile }),
                         isLarge: isLarge)
    }

    /// Größe der Zeichen neben Schrift: Sie wachsen mit.
    private var signScale: CGFloat { isLarge ? 1.7 : 1 }

    /// Alle Zeichen des Rasters, jedes mit eigenem Namen. „nicht zur Verhütung“ steht bei den fruchtbaren Tagen; sind sie
    /// ausgeblendet, bei der geschätzten Periode.
    private var legend: some View {
        let showsFertile = store.showsFertile(logs), note = ", " + T("plant.notContraception")
        return FlowRows(spacing: 12, lineSpacing: isLarge ? 10 : 4) {
            legendItem(T("legend.period")) { PeriodSign(scale: 0.75 * signScale) }
            legendItem(T("legend.period.estimated") + (showsFertile ? "" : note)) { BloomView(radius: 8 * signScale, outline: true) }
            legendItem(T("legend.entry")) { LeafView(length: 17 * signScale) }
            if showsFertile {
                legendItem(T("flower.fertile") + note) { FertileSign(width: 16 * signScale, height: 4 * signScale) }
            }
        }
        .font(isLarge ? Typo.label : Typo.note)
        .foregroundStyle(Palette.mute)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("legend.period") + ", " + T("legend.entry") + ". " + T("cal.legend.note"))
    }

    private func legendItem<Signs: View>(_ text: String, @ViewBuilder signs: () -> Signs) -> some View {
        HStack(spacing: 5 * signScale) {
            signs()
            Text(text).fixedSize(horizontal: false, vertical: true)
        }
        .frame(minHeight: 18 * signScale)
    }

    private func cell(_ d: Date, _ marks: Marks) -> some View {
        let inMonth = CycleMath.calendar.isDate(d, equalTo: month, toGranularity: .month)
        let isFuture = d > today
        let mark = self.mark(d, marks)
        return Button {
            if editing {
                guard !isFuture else { return }
                if editDays.contains(d) { editDays.remove(d) } else { editDays.insert(d) }
                Haptics.tick()
            } else {
                selected = d
            }
        } label: {
            DayCell(day: CycleMath.calendar.component(.day, from: d), mark: mark, isToday: d == today,
                    isSelected: !editing && selected == d, isDimmed: !inMonth || (editing && isFuture), isLarge: isLarge)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(spoken(d, mark, marks))
        .accessibilityAddTraits(!editing && selected == d ? [.isSelected] : [])
    }

    private func mark(_ d: Date, _ marks: Marks) -> CalendarMark {
        if editing {
            return CalendarMark.make(isPeriod: editDays.contains(d), flow: editDays.contains(d) ? marks.flows[d] : nil,
                                     isLikely: false, isPossible: false, isFertile: false, hasEntry: false)
        }
        return CalendarMark.make(isPeriod: marks.period.contains(d), flow: marks.flows[d], isLikely: marks.starts.likely.contains(d),
                                 isPossible: marks.starts.possible.contains(d), isFertile: marks.fertile.contains(d),
                                 hasEntry: marks.entries.contains(d))
    }

    private func spoken(_ d: Date, _ mark: CalendarMark, _ marks: Marks) -> String {
        var parts = [d.longDay]
        switch mark.kind {
        case .period(let flow): parts.append(flow == .spotting ? Flow.spotting.title : T("legend.measured"))
        case .likely: parts.append(T("plant.day.likely"))
        case .possible: parts.append(T("plant.day.possible"))
        case .fertile: parts.append(marks.ovulation.contains(d) ? T("legend.ovulation") : T("flower.fertile"))
        case .none: break
        }
        if mark.hasEntry { parts.append(T("legend.entry")) }
        return parts.joined(separator: ", ")
    }

    // MARK: Gewählter Tag

    /// Zyklustag eines Tages (1 = erster Periodentag), nil ohne Periode davor oder nach mehr als 60 Tagen.
    private func cycleDay(_ d: Date) -> Int? {
        guard let start = Diary.periodSpans(logs).last(where: { $0.start <= d })?.start else { return nil }
        let n = CycleMath.days(from: start, to: d) + 1
        return n <= 60 ? n : nil
    }

    @ViewBuilder private func dayBlock(_ d: Date, _ marks: Marks) -> some View {
        let log = logs.first { $0.day == d && !$0.isEmpty }
        let name = d == today ? T("today.title") : d.longDay
        let state = [cycleDay(d).map { T("today.cycleDay", $0) }, log == nil && d <= today ? T("cal.day.empty") : nil]
            .compactMap { $0 }.joined(separator: ", ")
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                dayName(name).lineLimit(1)
                Spacer(minLength: 0)
                Text(state).font(Typo.body).foregroundStyle(Palette.mute).lineLimit(1)
            }
            VStack(alignment: .leading, spacing: 0) {
                dayName(name)
                if !state.isEmpty { Text(state).font(Typo.body).foregroundStyle(Palette.mute) }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 8)
        .frame(minHeight: 44)
        .ruled()
        let estimate = estimateText(d, marks)
        if !estimate.isEmpty { RuledRow(T("cal.day.estimate")) { Text(estimate) } }
        if let log { loggedRows(log) }
    }

    private func dayName(_ name: String) -> some View {
        Text(name).font(Typo.bodyStrong).foregroundStyle(Palette.ink).accessibilityAddTraits(.isHeader)
    }

    /// Was für diesen Tag nur geschätzt ist. Die Zeile heißt schon „Geschätzt“.
    private func estimateText(_ d: Date, _ marks: Marks) -> String {
        var parts: [String] = []
        if marks.starts.likely.contains(d) { parts.append(T("plant.day.likely.title")) }
        if marks.starts.possible.contains(d) { parts.append(T("cal.upcoming.start")) }
        if marks.ovulation.contains(d) {
            parts.append(T("legend.ovulation.plain"))
        } else if marks.fertile.contains(d) {
            parts.append(T("legend.fertile.short"))
        }
        return parts.joined(separator: NoBreak.dot)
    }

    /// Eingetragene Angaben: Blutung, Merkmale, ausdrücklich „nein“, Temperatur, Notiz.
    @ViewBuilder private func loggedRows(_ log: DayLog) -> some View {
        if let flow = log.flow {
            RuledRow(T("group.flow")) { Text(flow.title) }
        } else if log.isPeriod {
            RuledRow(T("group.flow")) { Text(T("legend.measured")) }
        }
        let symptoms = Symptom.allCases.filter(log.symptoms.contains)
        if !symptoms.isEmpty {
            RuledRow(T("csv.symptoms")) { Text(symptoms.map(\.standaloneTitle).joined(separator: ", ")) }
        }
        let declined = declinedTitles(log.declined)
        if !declined.isEmpty {
            RuledRow(T("cal.day.no")) { Text(declined.joined(separator: ", ")) }
        }
        if let t = log.temperature {
            RuledRow(T("report.col.temp")) { Text(t.twoDecimals + " °C") }
        }
        if !log.note.isEmpty {
            RuledRow(T("entry.note")) { Text(log.note) }
        }
    }

    private func declinedTitles(_ set: Set<EntryQuestion>) -> [String] {
        var result: [String] = []
        if set.contains(.flow) { result.append(T("group.flow")) }
        for g in SymptomGroup.allCases where set.contains(.group(g)) { result.append(g.title) }
        return result
    }

    // MARK: Was kommt (geschätzt)

    private enum Sign { case possible, fertile, ovulation }

    private struct Upcoming: Identifiable {
        let id: String
        let sign: Sign
        let title: String
        let when: String
        let date: Date
    }

    private var upcomingItems: [Upcoming] {
        let spans = Diary.periodSpans(logs)
        guard !spans.isEmpty, !settings.paused else { return [] }
        let f = store.forecast(spans)
        // Dieselbe Spanne wie auf „Heute“; ab ihrem ersten Tag kann die Periode jeden Tag beginnen.
        guard let span = StartSpan.dates(f) else { return [] }
        var items = [Upcoming(id: "period", sign: .possible, title: T("cal.upcoming.start"),
                              when: span.lowerBound <= today ? T("cal.upcoming.anyDay") : NoBreak.all(DayRange.text(span)),
                              date: max(span.lowerBound, today))]
        if store.showsFertile(logs), let next = CycleMath.upcomingFertile(f, today: today) {
            items.append(Upcoming(id: "fertile", sign: .fertile, title: T("legend.fertile.short").sentenceStart,
                                  when: NoBreak.all(DayRange.text(next.window)), date: next.window.lowerBound))
            if settings.goal == .conceive {
                items.append(Upcoming(id: "ovulation", sign: .ovulation, title: T("legend.ovulation.plain"),
                                      when: NoBreak.all(next.ovulation.dayMonth), date: next.ovulation))
            }
        }
        return items.sorted { $0.date < $1.date }
    }

    @ViewBuilder private var upcoming: some View {
        let items = upcomingItems
        if items.isEmpty {
            NoteText(settings.paused ? T("cal.upcoming.paused") : T("cal.upcoming.none"), font: Typo.body)
                .padding(.vertical, 12)
                .ruled()
        }
        ForEach(items) { item in
            HStack(spacing: 12) {
                sign(item.sign).frame(width: 28 * signScale)
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 8) {
                        Text(item.title).lineLimit(1)
                        Spacer(minLength: 0)
                        Text(item.when).lineLimit(1)
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        Text(item.title)
                        Text(item.when)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .font(Typo.body)
                .foregroundStyle(Palette.ink)
            }
            .padding(.vertical, 5)
            .frame(minHeight: 40)
            .ruled()
            .accessibilityElement(children: .combine)
        }
    }

    @ViewBuilder private func sign(_ sign: Sign) -> some View {
        switch sign {
        case .possible: BloomView(radius: 12.5 * signScale, outline: true)
        case .fertile: FertileSign(width: 24 * signScale, height: 6 * signScale)
        // Der Eisprung liegt im fruchtbaren Fenster: derselbe Punkt mit Ring.
        case .ovulation: DotView(radius: 4 * signScale).padding(4 * signScale).overlay { Circle().strokeBorder(Palette.fertile, lineWidth: 1.5) }
        }
    }

    // MARK: Knöpfe und Bearbeiten

    @ViewBuilder private var foot: some View {
        if editing {
            Button { saveEdit() } label: { Text(T("common.save")) }
                .buttonStyle(PillStyle())
            Button { editing = false } label: { Text(T("common.cancel")) }
                .buttonStyle(PillStyle(kind: .second))
        } else {
            // Für kommende Tage gibt es nichts einzutragen.
            if selected <= today {
                let hasLog = logs.contains { $0.day == selected && !$0.isEmpty }
                Button { onAdd(selected) } label: { Text(hasLog ? T("cal.add.change") : T("entry.add")) }
                    .buttonStyle(PillStyle())
            }
            Button { startEdit() } label: { Text(T("cal.edit")) }
                .buttonStyle(PillStyle(kind: .second))
        }
    }

    private func startEdit() {
        editDays = Set(logs.filter(\.isPeriod).map(\.day))
        editing = true
    }

    private func saveEdit() {
        Diary.setPeriodDays(editDays, inMonthsOf: Date.distantPast...today, in: context)
        // Nachgetragene Perioden gelten als beendet (keine automatische Fortführung).
        for s in CycleMath.spans(fromDays: editDays) where s.end < today { Diary.endPeriod(startedOn: s.start) }
        // Reicht die bearbeitete Periode bis heute, läuft sie wieder.
        if let last = CycleMath.spans(fromDays: editDays).last, last.end == today { Diary.reopenPeriod(startedOn: last.start) }
        editing = false
        Haptics.success()
    }
}

/// Ein Tag im Monatsraster: Ziffer (gewählt = Kreis in Tinte, heute = Ring), darunter das Zeichen.
struct DayCell: View {
    let day: Int
    let mark: CalendarMark
    let isToday: Bool
    let isSelected: Bool
    let isDimmed: Bool
    let isLarge: Bool
    @ScaledMetric(relativeTo: .body) private var digits: CGFloat = 19

    /// Streifen unter der Ziffer, bei normaler Schrift. Die blaue Linie liegt gleich unter den eigenen Ziffern, fast doppelt
    /// so weit weg von der Woche darunter; das Blatt hängt darunter. Eine Blüte steht nie am selben Tag wie die Linie.
    static let signs: CGFloat = 22
    static let line: CGFloat = 4
    static let lineY: CGFloat = 3.5
    static let leafY: CGFloat = 12.5
    static let strip: CGFloat = 31
    static let largeGap: CGFloat = 4
    static func circle(_ isLarge: Bool) -> CGFloat { isLarge ? 48 : 34 }
    static func scale(_ isLarge: Bool) -> CGFloat { isLarge ? 1.3 : 1 }

    var body: some View {
        let circle = Self.circle(isLarge), scale = Self.scale(isLarge)
        VStack(spacing: 0) {
            Text(verbatim: "\(day)")
                .font(.system(size: isLarge ? 28 : min(digits, 23), weight: isToday || isSelected ? .semibold : .regular))
                .foregroundStyle(isSelected ? Palette.onInk : isDimmed ? Palette.mute : Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(width: circle, height: circle)
                .background { if isSelected { Circle().fill(Palette.ink) } }
                .overlay { if isToday, !isSelected { Circle().strokeBorder(Palette.ink, lineWidth: 1.5) } }
            Canvas { context, size in draw(context, size, scale) }
                .frame(height: Self.strip * scale)
        }
        .frame(maxWidth: .infinity)
        .frame(height: circle + Self.strip * scale + (isLarge ? Self.largeGap : 0), alignment: .top)
        .contentShape(Rectangle())
    }

    private func draw(_ c: GraphicsContext, _ size: CGSize, _ z: CGFloat) {
        let y = Self.signs / 2 * z
        // Ohne Blüte steht das Blatt allein und mittig, unter der blauen Linie. Neben einer Blüte rücken beide auseinander.
        let isAlone = mark.kind == .none || mark.kind == .fertile
        let x = size.width / 2 - (mark.hasEntry && !isAlone ? 8 * z : 0)
        switch mark.kind {
        case .period(let flow):
            // Neben dem Blatt höchstens so groß, dass beide in die Spalte passen.
            let radius = (flow?.bloomRadius ?? Flow.unknownRadius) * 0.8 * z
            c.bloom(CGPoint(x: x, y: y), mark.hasEntry ? min(radius, 9 * z) : radius,
                    color: mark.isOnBand ? Palette.action : Palette.coral, count: flow?.petals)
        case .likely: c.bloom(CGPoint(x: x, y: y), 11 * z, outline: true)
        case .possible: c.bloom(CGPoint(x: x, y: y), 8 * z, outline: true)
        // Die blaue Linie zeichnet `WeekBands` für die ganze Woche.
        case .fertile, .none: break
        }
        if mark.hasEntry {
            let start = isAlone ? size.width / 2 - 8 * z : size.width / 2 + 4 * z
            c.leaf(CGPoint(x: start, y: (isAlone ? Self.leafY * z : y) + 4 * z), degrees: -28, length: (isAlone ? 18 : 16) * z)
        }
    }
}

extension CalendarMark {
    /// Periodentage liegen auf dem Band; Schmierblutung zählt nicht dazu.
    var isOnBand: Bool {
        if case .period(let flow) = kind { return flow != .spotting }
        return false
    }
}

/// Hinter einer Kalenderwoche: das Band der Periodentage und die blaue Linie der fruchtbaren Tage, beide ohne Lücke.
private struct WeekBands: View {
    let period: [WeekRun]
    let fertile: [WeekRun]
    let isLarge: Bool

    var body: some View {
        Canvas { context, size in
            let scale = DayCell.scale(isLarge), top = DayCell.circle(isLarge), column = size.width / 7
            for run in period {
                bar(run, context, column, top + DayCell.signs / 2 * scale, height: DayCell.signs * scale, inset: 3, color: Palette.band)
            }
            for run in fertile {
                bar(run, context, column, top + DayCell.lineY * scale, height: DayCell.line * scale, inset: 10, color: Palette.fertile)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// Runde Enden, wo die Tage beginnen und aufhören; gerade, wo es in der nächsten Woche weitergeht.
    private func bar(_ run: WeekRun, _ c: GraphicsContext, _ column: CGFloat, _ y: CGFloat, height: CGFloat, inset: CGFloat,
                     color: Color) {
        let left = CGFloat(run.first) * column + (run.continuesBefore ? 0 : inset)
        let right = CGFloat(run.last + 1) * column - (run.continuesAfter ? 0 : inset)
        let rect = CGRect(x: left, y: y - height / 2, width: right - left, height: height)
        let before: CGFloat = run.continuesBefore ? 0 : height / 2, after: CGFloat = run.continuesAfter ? 0 : height / 2
        let shape = UnevenRoundedRectangle(topLeadingRadius: before, bottomLeadingRadius: before, bottomTrailingRadius: after,
                                           topTrailingRadius: after)
        c.fill(shape.path(in: rect), with: .color(color))
    }
}

/// „Was die Zeichen heißen“: alle Zeichen des Kalenders in Worten.
struct LegendSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize

    private var scale: CGFloat { typeSize.isAccessibilitySize ? 1.6 : 1 }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    row(T("legend.measured"), T("cal.legend.flow")) { PeriodSign(scale: scale) }
                    row(T("plant.day.likely.title"), T("plant.estimated")) { BloomView(radius: 16 * scale, outline: true) }
                    row(T("cal.upcoming.start"), T("plant.estimated")) { BloomView(radius: 11 * scale, outline: true) }
                    if FertileWindow.enabled {
                        row(T("legend.fertile.short").sentenceStart, T("me.display.note")) { FertileSign(width: 24 * scale, height: 6 * scale) }
                    }
                    row(T("legend.entry"), T("cal.legend.entry")) { LeafView(length: 25 * scale) }
                }
                .padding(.horizontal, Metrics.gutter)
                .padding(.top, 8)
                .padding(.bottom, Metrics.pageBottom)
            }
            .scrollBounceBehavior(.basedOnSize)
            .appBackground()
            .navigationTitle(T("cal.legend.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) { SheetTitle(text: T("cal.legend.title")) }
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } }
            }
        }
        .presentationDetents([.height(440), .large])
        .limitsLargestType()
    }

    private func row<Icon: View>(_ title: String, _ detail: String, @ViewBuilder icon: () -> Icon) -> some View {
        HStack(spacing: 12) {
            icon().frame(width: 40 * scale)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(Typo.body).foregroundStyle(Palette.ink)
                Text(detail).font(Typo.label).foregroundStyle(Palette.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, 8)
        .frame(minHeight: 62)
        .ruled()
        .accessibilityElement(children: .combine)
    }
}
