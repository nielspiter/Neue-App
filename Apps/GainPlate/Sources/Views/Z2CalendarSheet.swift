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
    let onPick: (Date) -> Void
    private var style: SurfaceStyle { SurfaceStyle.current }
    private var cal: Calendar { Z2CalendarZoom.calendar() }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.m) {
            if !inline {
                Picker(T("gp181.title"), selection: Binding(get: { zoom }, set: { new in Z2Motion.change { zoom = new } })) {
                    ForEach(Z2CalendarZoom.Zoom.allCases) { z in Text(T(z.titleKey)).tag(z) }
                }
                .pickerStyle(.segmented)
            }
            navigationRow
            switch zoom {
            case .week: weekView
            case .month: monthGrid(anchor, compact: false)
            case .year: inline ? AnyView(numberedYearView) : AnyView(yearView)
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
                Image(systemName: "chevron.left")
                    .font(.headline)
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
                Image(systemName: "chevron.right")
                    .font(.headline)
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
