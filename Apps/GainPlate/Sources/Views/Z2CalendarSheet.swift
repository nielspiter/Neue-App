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
    private var cal: Calendar { Z2CalendarZoom.calendar() }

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
                VStack(alignment: .leading, spacing: style.spacing.m) {
                    Picker(T("gp181.title"), selection: $zoom) {
                        ForEach(Z2CalendarZoom.Zoom.allCases) { z in Text(T(z.titleKey)).tag(z) }
                    }
                    .pickerStyle(.segmented)
                    navigationRow
                    switch zoom {
                    case .week: weekView
                    case .month: monthGrid(anchor, compact: false)
                    case .year: yearView
                    }
                }
                .padding(style.spacing.m)
            }
            .background(style.background.color)
            .navigationTitle(T("gp181.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("gp181.today")) { pick(.now) }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.close")) { dismiss() }
                }
            }
            .onAppear { anchor = selected }
        }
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

    private var navigationRow: some View {
        HStack(spacing: style.spacing.s) {
            Button { move(-1) } label: {
                Image(systemName: "chevron.left").frame(minWidth: 44, minHeight: 44)
            }
            .accessibilityLabel(T("gp181.prev"))
            Spacer(minLength: 0)
            Text(title)
                .font(.headline)
                .foregroundColor(style.primaryText.color)
            Spacer(minLength: 0)
            Button { move(1) } label: {
                Image(systemName: "chevron.right").frame(minWidth: 44, minHeight: 44)
            }
            .disabled(!Z2CalendarZoom.canGoForward(anchor, zoom: zoom, today: .now, calendar: cal))
            .accessibilityLabel(T("gp181.next"))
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
        dismiss()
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
        let columns = Array(repeating: GridItem(.flexible(), spacing: compact ? 1 : style.spacing.xs), count: 7)
        return LazyVGrid(columns: columns, spacing: compact ? 1 : style.spacing.xs) {
            ForEach(Array(grid.enumerated()), id: \.offset) { _, date in
                if let date {
                    let has: Bool = days.contains(cal.component(.day, from: date))
                    if compact {
                        Circle()
                            .fill(has ? style.kcalAccent.color : style.cardBorder.color)
                            .frame(width: 5, height: 5)
                            .frame(maxWidth: .infinity, minHeight: 7)
                    } else {
                        dayCell(date, has: has, label: nil)
                    }
                } else {
                    Color.clear.frame(minHeight: compact ? 7 : 44)
                }
            }
        }
    }

    private var yearView: some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: style.spacing.s), count: 3)
        return LazyVGrid(columns: columns, spacing: style.spacing.m) {
            ForEach(Z2CalendarZoom.months(ofYear: anchor, calendar: cal), id: \.self) { month in
                Button {
                    Z2Motion.change { anchor = month; zoom = .month }
                } label: {
                    VStack(alignment: .leading, spacing: style.spacing.xs) {
                        Text(month.formatted(.dateTime.month(.abbreviated)))
                            .font(.caption.weight(.semibold))
                            .foregroundColor(style.primaryText.color)
                        monthGrid(month, compact: true)
                    }
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(month.formatted(.dateTime.month(.wide).year()))
            }
        }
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
                    .foregroundColor(selectable ? style.primaryText.color : style.secondaryText.color)
                Circle()
                    .fill(has ? style.kcalAccent.color : Color.clear)
                    .frame(width: 5, height: 5)
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(isSelected ? style.cardBorder.color : Color.clear, in: Capsule())
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(!selectable)
        .accessibilityLabel(Z2MonthDots.label(date: d, hasEntry: has, calendar: cal))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
