import SwiftUI

/// Alle Tage bis zur Prüfung: eine Spalte je Woche ab Montag, ein Strich je Tag. Geschaffte Etappen sind gelb, heute ist dunkel,
/// am Prüfungstag liegt die Ziellinie.
struct DayGrid: View {
    enum Mark: Equatable, Sendable { case done, missed, today, open, exam }
    struct Week: Equatable, Sendable {
        /// Montag dieser Woche.
        let monday: Date
        /// Sieben Plätze, nil = gehört nicht zum Weg.
        let days: [Mark?]
    }

    static let maxWeeks = 8

    /// Vom ersten Lerntag bis zur Prüfung (ohne Termin vier Wochen). Passt das nicht in acht Wochen, beginnt das Bild in dieser Woche.
    static func weeks(done: [Date], today: Date, exam: Date?, calendar base: Calendar = .current) -> [Week] {
        var cal = base
        cal.firstWeekday = 2
        let now = cal.startOfDay(for: today)
        let doneDays = Set(done.map { cal.startOfDay(for: $0) })
        let examDay = exam.map { cal.startOfDay(for: $0) }.flatMap { $0 >= now ? $0 : nil }
        guard let end = examDay ?? cal.date(byAdding: .day, value: 27, to: now) else { return [] }
        func monday(_ d: Date) -> Date { cal.dateInterval(of: .weekOfYear, for: d)?.start ?? d }
        func count(from a: Date) -> Int { (cal.dateComponents([.day], from: a, to: monday(end)).day ?? 0) / 7 + 1 }
        var first = min(doneDays.min() ?? now, now)
        if count(from: monday(first)) > maxWeeks { first = monday(now) }
        let start = monday(first)
        return (0..<min(maxWeeks, max(1, count(from: start)))).compactMap { w in
            guard let m = cal.date(byAdding: .day, value: 7 * w, to: start) else { return nil }
            let days: [Mark?] = (0..<7).map { i in
                guard let raw = cal.date(byAdding: .day, value: i, to: m) else { return nil }
                let d = cal.startOfDay(for: raw)
                if d < first || d > end { return nil }
                if d == examDay { return .exam }
                if doneDays.contains(d) { return .done }
                if d == now { return .today }
                return d < now ? .missed : .open
            }
            return Week(monday: m, days: days)
        }
    }

    @Environment(LearningStore.self) private var store

    var body: some View {
        let weeks = Self.weeks(done: store.data.doneDays, today: .now, exam: store.data.examDate)
        VStack(alignment: .leading, spacing: 4) {
            Canvas { ctx, size in
                let column = size.width / CGFloat(Self.maxWeeks)
                for (w, week) in weeks.enumerated() {
                    for (i, mark) in week.days.enumerated() {
                        guard let mark else { continue }
                        draw(mark, in: CGRect(x: CGFloat(w) * column, y: CGFloat(i) * 15, width: 32, height: 8), ctx)
                    }
                }
            }
            .frame(height: 99)
            months(weeks)
        }
        .accessibilityElement()
        .accessibilityLabel(T("me.grid.a11y", store.data.doneDays.count) + " " + RoadText.days(store))
    }

    private func draw(_ mark: Mark, in r: CGRect, _ ctx: GraphicsContext) {
        guard mark == .exam else {
            let color: Color = switch mark { case .done: Palette.marker; case .today: Palette.ink; default: Palette.line }
            ctx.fill(Path(roundedRect: CGRect(x: r.minX, y: r.minY + 1, width: r.width, height: 6), cornerRadius: 1.5), with: .color(color))
            return
        }
        for i in 0..<8 {
            ctx.fill(Path(CGRect(x: r.minX + CGFloat(i) * 4, y: r.minY + CGFloat(i % 2) * 4, width: 4, height: 4)), with: .color(Palette.ink))
        }
        ctx.stroke(Path(r), with: .color(Palette.ink), lineWidth: 0.8)
    }

    /// Jeder Monat, den das Bild zeigt, bekommt seinen Namen; stehen zwei zu dicht beieinander, alle kurz („Dez.“, „Jan.“).
    private func months(_ weeks: [Week]) -> some View {
        let list = Self.monthColumns(weeks)
        let style: Date.FormatStyle = .dateTime.month(Self.needsShortMonths(list.map { $0.column }) ? .abbreviated : .wide).locale(AppLang.locale)
        return GeometryReader { geo in
            ForEach(Array(list.enumerated()), id: \.offset) { _, item in
                Text(item.date.formatted(style))
                    .font(AppFont.text(14, relativeTo: .footnote)).foregroundStyle(Palette.muted).fixedSize()
                    .offset(x: geo.size.width / CGFloat(Self.maxWeeks) * CGFloat(item.column))
            }
        }
        .frame(height: 22)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }

    /// Erste Spalte: Monat des ersten Tages; danach jede Spalte, in der ein neuer Monat beginnt. Leere Plätze zählen nicht.
    static func monthColumns(_ weeks: [Week], calendar: Calendar = .current) -> [(column: Int, date: Date)] {
        var out: [(column: Int, date: Date)] = []
        for (i, w) in weeks.enumerated() {
            let place = i == 0 ? w.days.firstIndex { $0 != nil } : w.days.lastIndex { $0 != nil }
            guard let place, let d = calendar.date(byAdding: .day, value: place, to: w.monday) else { continue }
            if let last = out.last, calendar.isDate(last.date, equalTo: d, toGranularity: .month) { continue }
            out.append((column: i, date: d))
        }
        return out
    }

    /// Ein ausgeschriebener Monat braucht zwei Spalten.
    static func needsShortMonths(_ columns: [Int]) -> Bool {
        zip(columns, columns.dropFirst()).contains { $1 - $0 < 2 } || (columns.last ?? 0) > maxWeeks - 2
    }
}
