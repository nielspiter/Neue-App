import SwiftUI
import SwiftData
import PhotoCore

/// Kalender: Monatskopf mit zwei Pfeilen und Wischen, ein Raster ohne Kästchen. Hinter der Ziffer liegt,
/// was für den Tag gilt: Fläche in Koralle = eingetragene Periode, Umriss = möglich, blaue Fläche = fruchtbar. Unter der
/// Ziffer steht nur das Blatt für einen Eintrag. Die Erklärung liegt hinter dem Info-Zeichen.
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
    /// Vor dem Speichern: Sind alle Tage der geänderten Perioden eingetragen?
    @State private var askAllDays = false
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
                NoteText(T(store.showsFertile(logs) ? "cal.legend.note" : "cal.legend.note.period"), font: Typo.note)
                    .padding(.top, 4)
                    .padding(.bottom, 10)
                if editing {
                    NoteText(T("cal.edit.hint"), font: Typo.body)
                        .padding(.top, 12)
                        .ruled()
                } else {
                    EchoRow()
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
        .confirmationDialog(T("cal.edit.all"), isPresented: $askAllDays, titleVisibility: .visible) {
            Button(T("cal.edit.all.yes")) { saveEdit(areAllDays: true) }
            Button(T("cal.edit.all.no")) { saveEdit(areAllDays: false) }
            Button(T("common.cancel"), role: .cancel) {}
        } message: {
            Text(T("cal.edit.all.why"))
        }
        // Während des Bearbeitens anderswo eingetragen (Heute, Apple Health, Einlesen): mitnehmen, sonst löschte „Speichern“ es.
        .onChange(of: periodDays) { old, new in
            if editing { editDays = Diary.rebased(editDays, from: old, to: new) }
        }
        // Neuer Tag oder neue Zeitzone: wieder heute zeigen, außer es wird gerade bearbeitet.
        .onChange(of: store.today) { _, now in
            guard !editing else { return }
            selected = now
            month = CycleMath.monthStart(now)
        }
        .onChange(of: store.calendarMonth, initial: true) { _, wanted in
            guard let wanted else { return }
            month = CycleMath.monthStart(wanted)
            startEdit()
            store.calendarMonth = nil
        }
        .onAppear {
            #if DEBUG
            if UserDefaults.standard.string(forKey: "shotOpen") == "legend" { showLegend = true }
            // Bildschirmfotos: ein Tag in so vielen Tagen, etwa mit beiden Zeichen.
            let ahead = UserDefaults.standard.integer(forKey: "shotDay")
            if DemoData.isRequested, ahead > 0 {
                selected = CycleMath.add(ahead, to: today)
                month = CycleMath.monthStart(selected)
            }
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
        Text(month.appText(Date.FormatStyle().month(.wide)))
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
        let spans = store.spans(logs)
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

    /// Flächen der Periode und der fruchtbaren Tage hinter einer Woche.
    private func bands(_ monday: Date, _ marks: Marks) -> some View {
        let week = (-1...7).map { mark(CycleMath.add($0, to: monday), marks) }
        return WeekBands(period: WeekRun.make(week.map(\.isOnBand)), fertile: WeekRun.make(week.map(\.isFertile)),
                         isLarge: isLarge)
    }

    /// Größe der Zeichen neben Schrift: Sie wachsen mit.
    private var signScale: CGFloat { isLarge ? 1.7 : 1 }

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
        case .period(let flow):
            if flow != .spotting { parts.append(T("legend.measured")) }
            if let flow { parts.append(flow.title) }
        case .likely: parts.append(T("plant.day.likely"))
        case .possible: parts.append(T("plant.day.possible"))
        case .fertile, .none: break
        }
        if mark.isFertile { parts.append(marks.ovulation.contains(d) ? T("legend.ovulation") : T("flower.fertile")) }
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
        length(d)
    }

    /// Eine vergangene Periode: ob ihre Dauer bekannt ist, und beides ändern lassen. Weitere Tage kommen über „Periodentage
    /// ändern“ dazu.
    @ViewBuilder private func length(_ d: Date) -> some View {
        if let span = store.spans(logs).last(where: { $0.contains(d) }),
           Diary.endedFlag(span.start) || span.endsByEntry || span.end < CycleMath.add(-1, to: today) {
            let days = span.length == 1 ? T("cal.length.one") : T("hist.days", span.length)
            RuledRow(T("legend.period")) {
                Text(span.isLengthUnknown ? T("cal.length.unknown") : span.isOldEnd ? T("cal.length.old", days) : days)
            }
            if !span.endsByEntry {
                if span.isLengthUnknown || span.isOldEnd {
                    LinkButton(title: T("cal.length.isLast", NoBreak.all(span.end.dayMonth))) { setEnd(.known, span) }
                }
                if !span.isLengthUnknown {
                    LinkButton(title: T("cal.length.isUnknown")) { setEnd(.unknown, span) }
                }
            }
        }
    }

    private func setEnd(_ end: PeriodEnd, _ span: PeriodSpan) {
        Diary.setEnd(end, startedOn: span.start)
        store.noteChange()
        Haptics.tick()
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
        let spans = store.spans(logs)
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
            if settings.goal == .conceive, let ovulation = next.ovulation {
                items.append(Upcoming(id: "ovulation", sign: .ovulation, title: T("legend.ovulation.plain"),
                                      when: NoBreak.all(ovulation.dayMonth), date: ovulation))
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
        case .possible: PossibleSign(size: 24 * signScale)
        case .fertile: FertileSign(scale: signScale)
        // Der Eisprung liegt im fruchtbaren Fenster: dieselbe Fläche mit einem Punkt.
        case .ovulation: FertileSign(scale: signScale).overlay { DotView(radius: 4 * signScale) }
        }
    }

    // MARK: Knöpfe und Bearbeiten

    @ViewBuilder private var foot: some View {
        if editing {
            Button {
                if Diary.needsEnd(editDays, today: today, in: context) { askAllDays = true } else { saveEdit(areAllDays: false) }
            } label: { Text(T("common.save")) }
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

    private var periodDays: Set<Date> { Set(logs.filter(\.isPeriod).map(\.day)) }

    private func startEdit() {
        editDays = periodDays
        editing = true
    }

    private func saveEdit(areAllDays: Bool) {
        Diary.saveCalendar(editDays, areAllDays: areAllDays, today: today, in: context)
        guard store.noteChange() else { return }
        editing = false
        Haptics.success()
    }
}

/// Ein Tag im Monatsraster: Ziffer (gewählt = Kreis in Tinte, heute = Ring) auf ihrer Fläche, darunter nur das Blatt.
struct DayCell: View {
    let day: Int
    let mark: CalendarMark
    let isToday: Bool
    let isSelected: Bool
    let isDimmed: Bool
    let isLarge: Bool
    @ScaledMetric(relativeTo: .body) private var digits: CGFloat = 19

    /// Streifen unter der Ziffer, bei normaler Schrift. Das Blatt hängt mittig unter der eigenen Ziffer, ohne ihre Fläche zu
    /// berühren, und näher an ihr als an der Woche darunter.
    static let leafY: CGFloat = 8.5
    static let strip: CGFloat = 22
    static let largeGap: CGFloat = 4
    /// Höhe des Kreises und der Flächen hinter der Ziffer.
    static func circle(_ isLarge: Bool) -> CGFloat { isLarge ? 48 : 34 }
    static func scale(_ isLarge: Bool) -> CGFloat { isLarge ? 1.3 : 1 }

    var body: some View {
        let circle = Self.circle(isLarge), scale = Self.scale(isLarge)
        VStack(spacing: 0) {
            Text(verbatim: "\(day)")
                .font(.system(size: isLarge ? 28 : min(digits, 23), weight: isToday || isSelected ? .semibold : .regular))
                .foregroundStyle(digitColor)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(width: circle, height: circle)
                .background { if isSelected { Circle().fill(Palette.ink) } }
                .background { spotting(circle) }
                .overlay { if isToday, !isSelected { Circle().strokeBorder(Palette.ink, lineWidth: 1.5) } }
                .overlay { possible(circle) }
            Canvas { context, size in
                guard mark.hasEntry else { return }
                context.leaf(CGPoint(x: size.width / 2 - 8 * scale, y: (Self.leafY + 4) * scale), degrees: -28, length: 18 * scale)
            }
            .frame(height: Self.strip * scale)
        }
        .frame(maxWidth: .infinity)
        .frame(height: circle + Self.strip * scale + (isLarge ? Self.largeGap : 0), alignment: .top)
        .contentShape(Rectangle())
    }

    /// Auf einer Fläche wäre das übliche Grau zu blass.
    private var digitColor: Color {
        if isSelected { return Palette.onInk }
        guard isDimmed else { return Palette.ink }
        return mark.isOnBand || mark.isFertile ? Palette.ink.opacity(0.7) : Palette.mute
    }

    /// Schmierblutung zählt nicht zur Periode: ein kleiner Kreis für sich, kein Band.
    @ViewBuilder private func spotting(_ circle: CGFloat) -> some View {
        if mark.kind == .period(.spotting) {
            let size = isSelected ? circle + 7 : circle - 5
            Circle().fill(Palette.band).frame(width: size, height: size)
        }
    }

    /// Möglicher Beginn: Umriss, am wahrscheinlichsten Tag größer und dicker. Um „heute“ und den gewählten Tag liegt er außen.
    @ViewBuilder private func possible(_ circle: CGFloat) -> some View {
        if mark.kind == .likely || mark.kind == .possible {
            let isLikely = mark.kind == .likely
            let size = isToday || isSelected ? circle + (isLarge ? 5 : 7) : isLikely ? circle + 2 : circle - 3
            PossibleSign(size: size, isLikely: isLikely)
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

/// Hinter den Ziffern einer Kalenderwoche: die Flächen der Periodentage und der fruchtbaren Tage, beide ohne Lücke.
private struct WeekBands: View {
    let period: [WeekRun]
    let fertile: [WeekRun]
    let isLarge: Bool

    var body: some View {
        Canvas { context, size in
            let height = DayCell.circle(isLarge), column = size.width / 7
            for run in period { bar(run, context, column, height / 2, height: height, inset: 3, color: Palette.band) }
            for run in fertile { bar(run, context, column, height / 2, height: height, inset: 3, color: Palette.fertileBand, isDashed: true) }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// Runde Enden, wo die Tage beginnen und aufhören; gerade, wo es in der nächsten Woche weitergeht.
    private func bar(_ run: WeekRun, _ c: GraphicsContext, _ column: CGFloat, _ y: CGFloat, height: CGFloat, inset: CGFloat,
                     color: Color, isDashed: Bool = false) {
        let left = CGFloat(run.first) * column + (run.continuesBefore ? 0 : inset)
        let right = CGFloat(run.last + 1) * column - (run.continuesAfter ? 0 : inset)
        let rect = CGRect(x: left, y: y - height / 2, width: right - left, height: height)
        let before: CGFloat = run.continuesBefore ? 0 : height / 2, after: CGFloat = run.continuesAfter ? 0 : height / 2
        let shape = UnevenRoundedRectangle(topLeadingRadius: before, bottomLeadingRadius: before, bottomTrailingRadius: after,
                                           topTrailingRadius: after)
        c.fill(shape.path(in: rect), with: .color(color))
        guard isDashed else { return }
        // Fruchtbar auch ohne Farbe erkennbar: gestrichelter Rand. Geht es in der nächsten Woche weiter, bleibt die Seite offen.
        var edge = rect.insetBy(dx: 0.75, dy: 0.75)
        if run.continuesBefore { edge = CGRect(x: edge.minX - 20, y: edge.minY, width: edge.width + 20, height: edge.height) }
        if run.continuesAfter { edge.size.width += 20 }
        c.stroke(shape.path(in: edge), with: .color(Palette.fertile), style: StrokeStyle(lineWidth: 1.5, dash: [3, 3]))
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
                    row(T("legend.measured"), T("cal.legend.flow")) { PeriodSign(scale: 1.2 * scale) }
                    row(T("plant.day.likely.title"), T("plant.estimated")) { PossibleSign(size: 32 * scale, isLikely: true) }
                    row(T("cal.upcoming.start"), T("plant.estimated")) { PossibleSign(size: 26 * scale) }
                    if FertileWindow.enabled {
                        row(T("legend.fertile.short").sentenceStart, T("me.display.note")) { FertileSign(scale: 1.2 * scale) }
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
        .presentationDetents([.height(460), .large])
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
