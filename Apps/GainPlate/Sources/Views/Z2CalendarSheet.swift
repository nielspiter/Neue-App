import SwiftUI
import PhotoCore

/// GP-0181: ganzer Kalender auf „Heute“ (Woche, Monat, Jahr; Regel `Z2CalendarZoom`). Tage mit Einträgen tragen einen
/// ruhigen Punkt (`Z2MonthDots`), sonst nichts. Antippen eines Tages wählt ihn auf „Heute“; ein Monat im Jahr öffnet
/// den Monat. Farben und Maße nur über `SurfaceStyle.current`.
struct Z2CalendarSheet: View {
    let dates: [Date]
    let selected: Date
    let onPick: (Date) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var zoom: Z2CalendarZoom.Zoom
    @State private var anchor: Date = .now
    private var style: SurfaceStyle { SurfaceStyle.current }

    /// GP-0261: `startZoom` nur für Bildschirmfotos (`-shotCalendarZoom`); sonst wie bisher „Monat“.
    init(dates: [Date], selected: Date, startZoom: Z2CalendarZoom.Zoom = .month, onPick: @escaping (Date) -> Void) {
        self.dates = dates
        self.selected = selected
        self.onPick = onPick
        _zoom = State(initialValue: startZoom)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                Z2CalendarPanel(dates: dates, selected: selected, zoom: $zoom, anchor: $anchor) { day in
                    onPick(day)
                    dismiss()
                }
                .padding(style.spacing.m)
            }
            .background(style.background.color)
            .navigationTitle(T("gp181.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("gp181.today")) { onPick(.now); dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.close")) { dismiss() }
                }
            }
            .onAppear { anchor = selected }
        }
    }
}

/// GP-0292 (Soll-Video 9.12.2026, Paket 2): derselbe Kalender ohne eigenes Fenster, damit er auf „Heute“ an Ort und Stelle
/// aufklappen kann (Woche → Monat → Jahr). Tag wählen passiert direkt hier; `onPick` bekommt den Tag.
struct Z2CalendarPanel: View {
    let dates: [Date]
    let selected: Date
    @Binding var zoom: Z2CalendarZoom.Zoom
    @Binding var anchor: Date
    /// GP-0298: auf „Heute“ ohne Umschalter; Monat wechseln mit Dreiecken, Überschrift antippen öffnet das Jahr.
    var inline: Bool = false
    /// GP-0374: Wertung und kleine Teller je Tag (`NewTodayView`); `nil` = nur Punkte für „eingetragen“ wie bisher.
    var marks: (([Date], Bool) -> [Date: Z2DayMark])? = nil
    /// GP-0377: auf dem eigenen Blatt von „Heute“: der Zeitraum ist der Titel, rechts „Fertig“, die Pfeile neben „Monat | Jahr“.
    var onDone: (() -> Void)? = nil
    /// „Heute“ unter dem Kalender; `nil`, wenn der heutige Tag schon gewählt und zu sehen ist.
    var onToday: (() -> Void)? = nil
    let onPick: (Date) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    private var style: SurfaceStyle { SurfaceStyle.current }
    private var cal: Calendar { Z2CalendarZoom.calendar() }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.m) {
            if let onDone {
                sheetHeader(onDone)
            } else if marks != nil {
                // GP-0374: zeigt die Stufe, durch die das Kalender-Symbol schaltet, und lässt sie direkt wählen.
                Z2Segments(items: Z2CalendarZoom.Zoom.allCases.map { .init(value: $0, title: T($0.titleKey)) },
                           selection: zoom) { new in Z2Motion.change { zoom = new } }
            } else if !inline {
                Picker(T("gp181.title"), selection: Binding(get: { zoom }, set: { new in Z2Motion.change { zoom = new } })) {
                    ForEach(Z2CalendarZoom.Zoom.allCases) { z in Text(T(z.titleKey)).tag(z) }
                }
                .pickerStyle(.segmented)
            }
            if onDone == nil { navigationRow }
            switch zoom {
            case .week: weekView
            case .month:
                if let marks { platesMonth(marks) } else { monthGrid(anchor, compact: false) }
            case .year:
                if let marks { dotsYear(marks) } else if inline { numberedYearView } else { yearView }
            }
            if let onToday {
                Button(action: onToday) {
                    Text(T("gp355.today"))
                        .font(.body.weight(.semibold))
                        .foregroundColor(style.accentTint.color)
                        .frame(maxWidth: .infinity, minHeight: 48)
                        .background(Z2PlateTone.accentSoft.color, in: Capsule())
                        .contentShape(Capsule())
                }
                .buttonStyle(.borderless)
                .accessibilityHint(T("gp355.today.hint"))
            }
        }
        // GP-0355 (Video 10.12., B7): Monate (bzw. Woche, Jahr) auch per Wischen blättern. Nur eine deutlich waagrechte
        // Bewegung zählt (`Z2TodayCalendar.swipeStep`), damit die Seite senkrecht weiter scrollt; Tippen bleibt frei.
        .contentShape(Rectangle())
        .simultaneousGesture(DragGesture(minimumDistance: 24).onEnded { value in
            let step: Int = Z2TodayCalendar.swipeStep(dx: value.translation.width, dy: value.translation.height)
            if step != 0 { move(step) }
        })
        .accessibilityAction(named: Text(T(zoom == .month ? "gp355.calendar.prevMonth" : "gp181.prev"))) { move(-1) }
        .accessibilityAction(named: Text(T(zoom == .month ? "gp355.calendar.nextMonth" : "gp181.next"))) { move(1) }
    }

    /// „Dezember 2026“ und „Fertig“, darunter die Wahl Monat oder Jahr zwischen den beiden Pfeilen.
    private func sheetHeader(_ onDone: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.m) {
            Z2TwoPart(minGap: style.spacing.s) {
                Text(title)
                    .font(.title.weight(.semibold))
                    .foregroundColor(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
            } trailing: {
                Button(action: onDone) {
                    Text(T("gp355.calendar.ok"))
                        .font(.body.weight(.semibold))
                        .foregroundColor(style.accentTint.color)
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.borderless)
                .accessibilityHint(T("gp355.calendar.ok.hint"))
            }
            HStack(spacing: style.spacing.xs) {
                sheetArrow("chevron.left", step: -1)
                Z2Segments(items: [Z2CalendarZoom.Zoom.month, .year].map { .init(value: $0, title: T($0.titleKey)) },
                           selection: zoom) { new in Z2Motion.change { zoom = new } }
                sheetArrow("chevron.right", step: 1)
                    .disabled(!Z2CalendarZoom.canGoForward(anchor, zoom: zoom, today: .now, calendar: cal))
            }
        }
    }

    private func sheetArrow(_ symbol: String, step: Int) -> some View {
        let isBack: Bool = step < 0
        let key: String = zoom == .month ? (isBack ? "gp355.calendar.prevMonth" : "gp355.calendar.nextMonth")
            : (isBack ? "gp181.prev" : "gp181.next")
        return Button { move(step) } label: {
            Image(systemName: symbol)
                .font(.body.weight(.semibold))
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
        .tint(style.primaryText.color)
        .accessibilityLabel(T(key))
    }

    private var title: String {
        switch zoom {
        case .week:
            let days = NewTodayWeek.stripDays(containing: anchor, stage2: true)
            guard let first = days.first, let last = days.last else { return "" }
            return first.formatted(.dateTime.day().month(.abbreviated)) + " – " + last.formatted(.dateTime.day().month(.abbreviated))
        case .month: return anchor.formatted(.dateTime.month(.wide).year())
        case .year: return anchor.formatted(.dateTime.year())
        }
    }

    /// GP-0355 (Video 10.12., B7, Fehler „im aufgeklappten Kalender ließ sich nichts antippen und nicht blättern“):
    /// Ursache: Auf „Heute“ steht dieser Kalender in einer Zeile der Liste (`List`). Die beiden Pfeile hatten die
    /// Standard-Knopfform; dann macht SwiftUI die ganze Listenzeile zu einer einzigen Tippfläche und löst bei einem Tipp
    /// die Standard-Knöpfe der Zeile gemeinsam aus („Zurück“ und „Weiter“ heben sich auf), statt den getroffenen Knopf.
    /// Wischen gab es im offenen Kalender gar nicht. Behoben: jeder Knopf hier hat die Form `.borderless` (Tage `.plain`)
    /// mit eigener 44-pt-Fläche, dazu Wischen (oben) und deutliche Pfeile.
    private var navigationRow: some View {
        HStack(spacing: style.spacing.s) {
            Button { move(-1) } label: {
                Image(systemName: "arrowtriangle.left.fill")
                    .font(.footnote)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.borderless)
            .accessibilityLabel(T(zoom == .month ? "gp355.calendar.prevMonth" : "gp181.prev"))
            Spacer(minLength: 0)
            // GP-0313: ohne Jahresansicht ist die Überschrift kein (toter) Knopf, sondern eine Überschrift.
            if inline, zoom != .week, Z2CalendarZoom.yearOn() || zoom == .year {
                // GP-0298: Überschrift antippen wechselt Monat ↔ Jahr (Jahr nur mit Schalter), wie im iPhone-Kalender.
                Button {
                    Z2Motion.change { zoom = Z2CalendarZoom.headerTapped(zoom, yearOn: Z2CalendarZoom.yearOn()) }
                } label: {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(style.primaryText.color)
                        .frame(minHeight: 44)
                }
                .buttonStyle(.plain)
                .accessibilityHint(Z2CalendarZoom.yearOn() ? T("gp298.header.hint") : "")
            } else {
                Text(title)
                    .font(.headline)
                    .foregroundColor(style.primaryText.color)
                    .accessibilityAddTraits(.isHeader)
            }
            Spacer(minLength: 0)
            Button { move(1) } label: {
                Image(systemName: "arrowtriangle.right.fill")
                    .font(.footnote)
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.borderless)
            .disabled(!Z2CalendarZoom.canGoForward(anchor, zoom: zoom, today: .now, calendar: cal))
            .accessibilityLabel(T(zoom == .month ? "gp355.calendar.nextMonth" : "gp181.next"))
        }
        .foregroundColor(style.primaryText.color)
    }

    private func move(_ step: Int) {
        Z2Motion.change {
            switch zoom {
            case .week: anchor = Z2CalendarZoom.shiftWeek(anchor, by: step, today: .now, calendar: cal)
            case .month: anchor = Z2CalendarZoom.shiftMonth(anchor, by: step, today: .now, calendar: cal)
            case .year: anchor = Z2CalendarZoom.shiftYear(anchor, by: step, today: .now, calendar: cal)
            }
        }
    }

    private func pick(_ day: Date) {
        onPick(day)
    }

    // MARK: GP-0374 Tage als Teller und Punkte

    private func days(of month: Date) -> [Date] { Z2MonthDots.grid(month: month, calendar: cal).compactMap { $0 } }

    private func counts(_ days: [Date], _ info: [Date: Z2DayMark]) -> Z2LevelLegend.Counts {
        Z2LevelLegend.Counts.make(days.map { (date: $0, level: info[cal.startOfDay(for: $0)]?.level) }, calendar: cal)
    }

    /// Monat: je Tag die Zahl und darunter sein kleiner Teller; kommende Tage nur die Zahl.
    private func platesMonth(_ marks: ([Date], Bool) -> [Date: Z2DayMark]) -> some View {
        let grid: [Date?] = Z2MonthDots.grid(month: anchor, calendar: cal)
        let all: [Date] = grid.compactMap { $0 }
        let info: [Date: Z2DayMark] = marks(all, true)
        // Oben bündig: Tage ohne Teller stehen auf derselben Höhe wie ihre Nachbarn.
        let columns = Array(repeating: GridItem(.flexible(), spacing: 0, alignment: .top), count: 7)
        let sum = counts(all, info)
        return VStack(alignment: .leading, spacing: style.spacing.m) {
            LazyVGrid(columns: columns, spacing: style.spacing.s) {
                ForEach(NewTodayWeek.stripDays(containing: anchor, stage2: true), id: \.self) { d in
                    Text(NewTodayWeek.weekdayLabel(d))
                        .font(.caption)
                        .foregroundColor(style.secondaryText.color)
                        .accessibilityHidden(true)
                }
                ForEach(Array(grid.enumerated()), id: \.offset) { _, date in
                    if let date {
                        plateCell(date, info[cal.startOfDay(for: date)])
                    } else {
                        Color.clear.frame(height: 1)
                    }
                }
            }
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            if sum != Z2LevelLegend.Counts() { Z2LevelLegend(counts: sum) }
        }
    }

    private func plateCell(_ d: Date, _ mark: Z2DayMark?) -> some View {
        let isSelected: Bool = cal.isDate(d, inSameDayAs: selected)
        let selectable: Bool = Z2CalendarZoom.isSelectable(d, today: .now, calendar: cal)
        var label: String = Z2MonthDots.label(date: d, hasEntry: mark?.has == true, calendar: cal)
        if cal.isDateInToday(d), mark?.has == true {
            label += ", " + T("gp375.day.running")
        } else if let level = mark?.level {
            label += ", " + T(Self.levelKey(level))
        }
        return Button { pick(d) } label: {
            VStack(spacing: 2) {
                Text(d.formatted(.dateTime.day()))
                    .font(.footnote.weight(isSelected ? .semibold : .regular))
                    .monospacedDigit()
                    .lineLimit(1).minimumScaleFactor(0.7)
                    .foregroundColor(isSelected ? style.accentTint.color
                                     : (selectable ? style.primaryText.color : style.secondaryText.color))
                if selectable {
                    Z2DayPlate(mark: mark, side: 42, isRunning: cal.isDateInToday(d) && mark?.has == true)
                } else {
                    Color.clear.frame(width: 42, height: 14)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .top)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!selectable)
        .accessibilityLabel(label)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    static func levelKey(_ level: Z2PlateDay.Level) -> String {
        switch level {
        case .below: return "gp300.word.below"
        case .inside: return "gp300.word.inside"
        case .over: return "gp300.word.above"
        }
    }

    /// Jahr ab dem Monat des ersten Eintrags (frühere Monate wären nur leer), bis zum laufenden Monat.
    static func shownMonths(_ months: [Date], firstEntry: Date?, today: Date = .now, calendar: Calendar) -> [Date] {
        let current: Date = Z2TodayCalendar.monthStart(today, calendar: calendar)
        let first: Date = firstEntry.map { Z2TodayCalendar.monthStart($0, calendar: calendar) } ?? current
        let shown: [Date] = months.filter { $0 >= first && $0 <= current }
        return shown.isEmpty ? months.filter { $0 <= current } : shown
    }

    /// Jahr: je Tag ein Punkt, ein Monat antippen öffnet ihn. Bis vier Monate zwei, sonst drei je Reihe.
    private func dotsYear(_ marks: ([Date], Bool) -> [Date: Z2DayMark]) -> some View {
        let first: Date? = dates.min()
        let months: [Date] = Self.shownMonths(Z2CalendarZoom.months(ofYear: anchor, calendar: cal), firstEntry: first, calendar: cal)
        let all: [Date] = months.flatMap { days(of: $0) }
        let info: [Date: Z2DayMark] = marks(all, false)
        let wide: Bool = months.count <= 4
        let perRow: Int = typeSize.isAccessibilitySize ? 1 : (wide ? 2 : 3)
        let columns = Array(repeating: GridItem(.flexible(), spacing: wide ? 28 : 16, alignment: .top), count: perRow)
        let sum = counts(all, info)
        return VStack(alignment: .leading, spacing: style.sectionSpacing) {
            LazyVGrid(columns: columns, alignment: .leading, spacing: style.sectionSpacing) {
                ForEach(months, id: \.self) { month in
                    dotsMonth(month, info: info, dot: wide ? 16 : 9)
                }
            }
            if sum != Z2LevelLegend.Counts() { Z2LevelLegend(counts: sum) }
            if let first {
                Text(T("gp374.calendar.first", first.formatted(.dateTime.day().month(.wide).year())))
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func dotsMonth(_ month: Date, info: [Date: Z2DayMark], dot: CGFloat) -> some View {
        let grid: [Date?] = Z2MonthDots.grid(month: month, calendar: cal)
        let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)
        let isCurrent: Bool = cal.isDate(month, equalTo: .now, toGranularity: .month)
        let entries: Int = grid.compactMap { $0 }.filter { info[cal.startOfDay(for: $0)]?.has == true }.count
        return Button {
            Z2Motion.change { anchor = month; zoom = .month }
        } label: {
            VStack(alignment: .leading, spacing: style.spacing.s) {
                Text(month.formatted(.dateTime.month(.wide)))
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(isCurrent ? style.accentTint.color : style.primaryText.color)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                LazyVGrid(columns: columns, spacing: dot * 0.45) {
                    ForEach(Array(grid.enumerated()), id: \.offset) { _, date in
                        if let date { dayDot(date, mark: info[cal.startOfDay(for: date)], side: dot) }
                        else { Color.clear.frame(height: dot) }
                    }
                }
            }
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .topLeading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(month.formatted(.dateTime.month(.wide).year()))
        .accessibilityValue(T("gp292.year.days", entries))
    }

    /// Ohne Wertung (Schutzfall, zahlenarm, laufender Tag) bleibt „eingetragen“ ein blauer Punkt.
    @ViewBuilder private func dayDot(_ d: Date, mark: Z2DayMark?, side: CGFloat) -> some View {
        ZStack {
            if mark?.has == true, mark?.level == nil || cal.isDateInToday(d) {
                Circle().fill(style.accentTint.color).frame(width: side * 0.5, height: side * 0.5)
            } else {
                Z2LevelDot(level: mark?.level, side: side)
            }
            if cal.isDateInToday(d) {
                Circle().strokeBorder(style.accentTint.color, lineWidth: 1.5).frame(width: side + 3, height: side + 3)
            }
        }
        .frame(height: side)
    }

    private var weekView: some View {
        let days: [Date] = NewTodayWeek.stripDays(containing: anchor, stage2: true)
        return HStack(spacing: style.spacing.xs) {
            ForEach(days, id: \.self) { d in
                dayCell(d, has: hasEntry(d), label: NewTodayWeek.weekdayLabel(d))
            }
        }
    }

    private func hasEntry(_ d: Date) -> Bool {
        dates.contains { cal.isDate($0, inSameDayAs: d) }
    }

    private func monthGrid(_ month: Date, compact: Bool) -> some View {
        let grid: [Date?] = Z2MonthDots.grid(month: month, calendar: cal)
        let days: Set<Int> = Z2MonthDots.daysWithEntries(dates: dates, month: month, calendar: cal)
        let columns = Array(repeating: GridItem(.flexible(), spacing: compact ? 2 : style.spacing.xs), count: 7)
        return LazyVGrid(columns: columns, spacing: compact ? 2 : style.spacing.xs) {
            ForEach(Array(grid.enumerated()), id: \.offset) { _, date in
                if let date {
                    let has: Bool = days.contains(cal.component(.day, from: date))
                    if compact {
                        // GP-0292: Jahresansicht lesbar (Soll-Video: „man sieht nichts“): größere Felder, Tage mit
                        // Einträgen kräftig, die übrigen nur als Umriss.
                        Rectangle()
                            .fill(has ? style.kcalAccent.color : style.background.color)
                            .overlay(Rectangle().strokeBorder(style.cardBorder.color, lineWidth: has ? 0 : 1))
                            .aspectRatio(1, contentMode: .fit)
                            .frame(maxWidth: .infinity)
                    } else {
                        dayCell(date, has: has, label: nil)
                    }
                } else {
                    Color.clear.frame(minHeight: compact ? 1 : 44)
                }
            }
        }
    }

    private var yearView: some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: style.spacing.s), count: 3)
        return LazyVGrid(columns: columns, spacing: style.spacing.m) {
            ForEach(Z2CalendarZoom.months(ofYear: anchor, calendar: cal), id: \.self) { month in
                let count: Int = Z2MonthDots.daysWithEntries(dates: dates, month: month, calendar: cal).count
                Button {
                    Z2Motion.change { anchor = month; zoom = .month }
                } label: {
                    let current: Bool = cal.isDate(month, equalTo: .now, toGranularity: .month)
                    VStack(alignment: .leading, spacing: style.spacing.xs) {
                        HStack(alignment: .firstTextBaseline, spacing: style.spacing.xs) {
                            Text(month.formatted(.dateTime.month(.abbreviated)))
                                .font(.subheadline.weight(.bold))
                                .foregroundColor(style.primaryText.color)
                            Spacer(minLength: 0)
                            if count > 0 {
                                Text("\(count)")
                                    .font(.caption.weight(.semibold))
                                    .monospacedDigit()
                                    .foregroundColor(style.secondaryText.color)
                            }
                        }
                        monthGrid(month, compact: true)
                    }
                    .padding(style.spacing.xs)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .background(current ? style.cardBorder.color : Color.clear,
                                in: RoundedRectangle(cornerRadius: style.buttonRadius / 4, style: .continuous))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(month.formatted(.dateTime.month(.wide).year()))
                .accessibilityValue(T("gp292.year.days", count))
            }
        }
    }

    /// GP-0298: Jahr wie im iPhone-Kalender: zwölf kleine Monate mit Tageszahlen; Tage mit Einträgen hervorgehoben,
    /// ein Monat antippen öffnet ihn.
    private var numberedYearView: some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: style.spacing.s), count: 3)
        return LazyVGrid(columns: columns, alignment: .leading, spacing: style.spacing.m) {
            ForEach(Z2CalendarZoom.months(ofYear: anchor, calendar: cal), id: \.self) { month in
                Button {
                    Z2Motion.change { anchor = month; zoom = .month }
                } label: {
                    VStack(alignment: .leading, spacing: style.spacing.xs) {
                        Text(month.formatted(.dateTime.month(.abbreviated)))
                            .font(.caption.weight(.bold))
                            .foregroundColor(cal.isDate(month, equalTo: .now, toGranularity: .month)
                                             ? style.balanceGood.color : style.primaryText.color)
                        miniMonth(month)
                    }
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(month.formatted(.dateTime.month(.wide).year()))
                .accessibilityValue(T("gp292.year.days",
                                      Z2MonthDots.daysWithEntries(dates: dates, month: month, calendar: cal).count))
            }
        }
    }

    private func miniMonth(_ month: Date) -> some View {
        let grid: [Date?] = Z2MonthDots.grid(month: month, calendar: cal)
        let days: Set<Int> = Z2MonthDots.daysWithEntries(dates: dates, month: month, calendar: cal)
        let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)
        return LazyVGrid(columns: columns, spacing: 1) {
            ForEach(Array(grid.enumerated()), id: \.offset) { _, date in
                if let date {
                    let number: Int = cal.component(.day, from: date)
                    let has: Bool = days.contains(number)
                    Text("\(number)")
                        .font(.system(.caption2, design: style.numberDesign).weight(has ? .bold : .regular))
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .foregroundColor(has ? style.primaryText.color : style.secondaryText.color)
                        .frame(maxWidth: .infinity)
                        .background(has ? style.cardBorder.color : Color.clear, in: Circle())
                } else {
                    Color.clear.frame(height: 1)
                }
            }
        }
        .accessibilityHidden(true)
    }

    private func dayCell(_ d: Date, has: Bool, label: String?) -> some View {
        let isSelected: Bool = cal.isDate(d, inSameDayAs: selected)
        let selectable: Bool = Z2CalendarZoom.isSelectable(d, today: .now, calendar: cal)
        return Button { pick(d) } label: {
            VStack(spacing: style.spacing.xs) {
                if let label {
                    Text(label)
                        .font(.caption)
                        .foregroundColor(style.secondaryText.color)
                }
                Text(d.formatted(.dateTime.day()))
                    .font(.subheadline.weight(isSelected ? .bold : .regular))
                    .monospacedDigit()
                    // GP-0313: zweistellige Tage brechen bei größter Schrift nicht um.
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .foregroundColor(selectable ? style.primaryText.color : style.secondaryText.color)
                Circle()
                    .fill(has ? style.kcalAccent.color : Color.clear)
                    .frame(width: 5, height: 5)
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .background(isSelected ? style.cardBorder.color : Color.clear, in: Capsule())
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!selectable)
        .accessibilityLabel(Z2MonthDots.label(date: d, hasEntry: has, calendar: cal))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
