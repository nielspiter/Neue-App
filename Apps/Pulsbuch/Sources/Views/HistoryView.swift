import SwiftUI
import SwiftData
import PhotoCore

/// Verlauf: Zeitraum als Wörter, Tageszeit und Stichwort hinter „Filter“. Darunter das Mittel, wie oft es im Ziel war, und eine Zeile je Tag, morgens und abends,
/// jeder Strich auf derselben Skala. Antippen zeigt den Tag mit jeder einzelnen Messung, Uhrzeit und Notiz.
struct HistoryView: View {
    let readings: [Reading]
    /// Öffnet „Wert eintragen“.
    let onAdd: () -> Void
    @Environment(People.self) private var people
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var period: Period = .week
    @State private var daypart: Daypart?
    @State private var tag: ReadingTag?
    @State private var opened: OpenDay?

    struct OpenDay: Identifiable {
        let day: Date
        var id: Date { day }
    }

    private var target: TargetRange? { people.active.target }
    private var isLarge: Bool { dynamicTypeSize.isAccessibilitySize }
    private var isFiltered: Bool { daypart != nil || tag != nil }

    private var selected: [ReadingValue] {
        let start = period.days.map { Insights.start(days: $0) }
        return readings.map(\.value).filter { item in
            if let start, item.date < start { return false }
            if let daypart, item.daypart != daypart { return false }
            if let tag, !item.tags.contains(tag) { return false }
            return true
        }
    }

    var body: some View {
        let shown = selected
        return VStack(spacing: 0) {
            PageHead(title: T("tab.history")) { filterMenu }
            .overlay(alignment: .bottom) { if isLarge { Rectangle().fill(Praxis.line).frame(height: 1) } }
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    UnderlineTabs(items: Period.allCases, title: \.title, selection: $period).padding(.top, isLarge ? 12 : 0)
                    if shown.isEmpty { emptyState } else { list(shown) }
                    // Größte Schrift: Die Legende rollt mit, sonst nähme sie der Liste ein Drittel der Seite.
                    if !shown.isEmpty, isLarge { legend.padding(.top, 28) }
                }
                .padding(.horizontal, Praxis.gutter)
                .padding(.bottom, 32)
            }
            if !shown.isEmpty, !isLarge {
                legend.padding(.horizontal, Praxis.gutter).padding(.vertical, 8).modifier(FootEdge())
            }
        }
        .background(Praxis.paper)
        .sheet(item: $opened) { DaySheet(day: $0.day) }
        .onAppear {
            #if DEBUG
            // Nur für automatische Bildschirmfotos: gestern geöffnet.
            if UserDefaults.standard.string(forKey: "shotOpen") == "day" { opened = OpenDay(day: Insights.start(days: 2)) }
            #endif
        }
    }

    /// Was jede Zahl ist, und die Grenzen neben dem Zeichen, nur wenn ein Mittel sie nicht einhält.
    private var legend: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("history.note")).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                .fixedSize(horizontal: false, vertical: true)
            if let target, HistoryDay.days(selected).contains(where: { $0.misses(target) }) { OverKey(target: target) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Auswahl

    /// „Filter“, der Name des einen aktiven Filters oder „2 Filter“.
    static func filterTitle(daypart: Daypart?, tag: ReadingTag?) -> String {
        switch (daypart, tag) {
        case (nil, nil): return T("history.filter.none")
        case (let part?, nil): return part.title
        case (nil, let tag?): return tag.title
        default: return T("history.filter.two")
        }
    }

    private var filterMenu: some View {
        Menu {
            Picker(T("history.filter.daypart"), selection: $daypart) {
                Text(T("history.filter.anytime")).tag(Daypart?.none)
                ForEach(Daypart.allCases, id: \.self) { Text($0.title).tag(Daypart?.some($0)) }
            }
            Picker(T("history.filter.tag"), selection: $tag) {
                Text(T("history.filter.anytag")).tag(ReadingTag?.none)
                ForEach(ReadingTag.allCases) { Text($0.title).tag(ReadingTag?.some($0)) }
            }
        } label: {
            PillLabel(text: Self.filterTitle(daypart: daypart, tag: tag))
        }
        .accessibilityLabel(T("history.filter"))
        .accessibilityValue(isFiltered ? [daypart?.title, tag?.title].compactMap { $0 }.joined(separator: ", ") : T("history.filter.all"))
        .accessibilityIdentifier("history.filter")
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 6) {
            if readings.isEmpty {
                // Die sieben Tage, die hier entstehen: noch lauter leere Plätze.
                WeekStrokes(days: Insights.firstWeek(), height: 48)
                    .accessibilityHidden(true)
                    .padding(.bottom, 24)
            }
            Text(readings.isEmpty ? T("today.empty.title") : T("history.empty.title"))
                .font(Praxis.text(26, .semibold, relativeTo: .title2, max: 38)).foregroundStyle(Praxis.ink)
            Text(readings.isEmpty ? T("history.none") : T("history.empty.message"))
                .font(Praxis.text(17)).foregroundStyle(Praxis.mute)
            if readings.isEmpty {
                Button(T("entry.add"), action: onAdd).buttonStyle(ActionButtonStyle()).padding(.top, 24)
            } else if isFiltered {
                Button(T("history.filter.reset")) { daypart = nil; tag = nil }.buttonStyle(QuietButtonStyle())
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 28)
    }

    // MARK: Liste

    @ViewBuilder
    private func list(_ shown: [ReadingValue]) -> some View {
        let isLarge = dynamicTypeSize.isAccessibilitySize
        let days = HistoryDay.days(shown)
        let scale = HistoryScale(days, isLarge: isLarge, target: target)
        head(shown, isLarge: isLarge)
        ForEach(days) { item in
            Button { opened = OpenDay(day: item.day) } label: {
                HistoryRow(item: item, scale: scale, target: target, isFiltered: isFiltered, isLarge: isLarge)
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("history.open"))
        }
    }

    /// Mittel dieser Auswahl, morgens und abends. Bei einem Filter auch die Zahl der Messungen und das Mittel aller.
    private func head(_ shown: [ReadingValue], isLarge: Bool) -> some View {
        let morning = Insights.average(shown, .morning)
        let evening = Insights.average(shown, .evening)
        return VStack(alignment: .leading, spacing: 12) {
            if isFiltered, let all = Insights.average(shown) {
                Text("\(TN("count.readings", all.count)) · \(T("history.mean", all.shown(target).text))")
                    .font(Praxis.text(17)).foregroundStyle(Praxis.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if isLarge {
                headName
                headCell(.morning, morning)
                headCell(.evening, evening)
            } else {
                HStack(alignment: .top, spacing: 0) {
                    headName.frame(width: HistoryRow.dayWidth, alignment: .leading)
                    headCell(.morning, morning)
                    headCell(.evening, evening)
                    Color.clear.frame(width: HistoryRow.arrowWidth, height: 1)
                }
            }
            // Gezählt werden Tage, wie im Bericht: das Mittel der Tageszeit je Tag.
            if let target {
                if isLarge { WeekSentences(readings: shown, target: target) } else { WeekLine(readings: shown, target: target).padding(.top, 2) }
            }
        }
        .padding(.top, 18)
        .padding(.bottom, 16)
    }

    private var headName: some View {
        VStack(alignment: .leading, spacing: 9) {
            Text(T("report.avg.all")).font(Praxis.text(17, .semibold)).foregroundStyle(Praxis.ink)
                .lineLimit(1).minimumScaleFactor(0.8).padding(.trailing, 8).frame(minHeight: 28)
            Text(verbatim: "mmHg").font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
        }
        .lineLimit(1).minimumScaleFactor(0.6)
        .padding(.trailing, 6)
    }

    private func headCell(_ part: Daypart, _ average: Average?) -> some View {
        let check = average.flatMap { mean in target?.check(mean) } ?? TargetCheck()
        let size: CGFloat = dynamicTypeSize.isAccessibilitySize ? 64 : 40
        let text = average?.shown(target).text ?? "–"
        let spoken = average.map { Spoken.mean($0, target: target) } ?? T("history.nothing")
        let limit: CGFloat = dynamicTypeSize.isAccessibilitySize ? 260 : 120
        return VStack(alignment: .leading, spacing: 9) {
            Group {
                if let average {
                    InkNumber(average.shown(target), size: InkMetrics.fitting([text], size: size, width: limit), check: check)
                } else {
                    InkNumber(text, size: size)
                }
            }
                .frame(minHeight: 28, alignment: .bottomLeading)
            PartKey(part: part).lineLimit(1).minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(part.title), \(spoken)")
    }
}

/// Ein Tag im Verlauf mit seinen Messungen.
struct HistoryDay: Identifiable {
    let day: Date
    let readings: [ReadingValue]
    let parts: [(part: Daypart, readings: [ReadingValue])]
    var id: Date { day }

    init(day: Date, readings: [ReadingValue]) {
        self.day = day
        self.readings = readings.sorted { $0.date < $1.date }
        parts = Insights.dayparts(readings)
    }

    func measured(_ part: Daypart) -> [ReadingValue] { parts.first { $0.part == part }?.readings ?? [] }

    /// Liegt ein Mittel dieses Tages nicht im Ziel?
    func misses(_ target: TargetRange) -> Bool {
        parts.contains { part in Insights.average(part.readings).map { !target.check($0).isUnder } ?? false }
    }

    /// Neuester Tag zuerst.
    static func days(_ readings: [ReadingValue], calendar: Calendar = .current) -> [HistoryDay] {
        let grouped = Dictionary(grouping: readings) { calendar.startOfDay(for: $0.date) }
        return grouped.keys.sorted(by: >).map { HistoryDay(day: $0, readings: grouped[$0] ?? []) }
    }
}

/// Gemeinsamer Maßstab aller Zeilen. Mit Ziel liegt jeder Strich auf derselben Skala, Himbeere sagt, welches Ende außerhalb liegt. Die
/// Zielzonen selbst stehen hier nicht: In jeder Zeile zweimal wiederholt, flimmerten sie. Ohne Ziel sitzt der Strich in der Mitte seiner Zeile, so lang wie sein Wert.
struct HistoryScale: Equatable {
    let unit: CGFloat
    let height: CGFloat
    /// Der Wert an der Oberkante. `nil` = ohne Ziel, jeder Strich beginnt bei seinem oberen Wert.
    let top: Double?

    init(_ days: [HistoryDay], isLarge: Bool, target: TargetRange? = nil) {
        let means = days.flatMap { day in day.parts.compactMap { Insights.average($0.readings) } }
        // Liegen die Werte weit auseinander, wird der Maßstab kleiner, damit die Zeilen gleich hoch bleiben.
        let wanted: CGFloat = isLarge ? 1.5 : 0.82
        let limit: CGFloat = isLarge ? 96 : 48
        guard let target else {
            let longest = CGFloat(max(means.map { $0.exactSystolic - $0.exactDiastolic }.max() ?? 50, 1))
            unit = min(wanted, limit / longest)
            height = longest * unit
            top = nil
            return
        }
        let high = max(means.map(\.exactSystolic).max() ?? 0, Double(target.systolicBelow))
        let low = min(means.map(\.exactDiastolic).min() ?? 999, Double(target.diastolicBelow))
        let scale = min(wanted, limit / CGFloat(max(high - low, 1)))
        unit = scale
        height = CGFloat(high - low) * scale
        top = high
    }

    func span(_ mean: Average, width: CGFloat, target: TargetRange?) -> BarSpan {
        let start = top ?? mean.exactSystolic
        return BarSpan(mean, width: width, target: target) { CGFloat(start - $0) * unit }
    }
}

private struct HistoryRow: View {
    static let dayWidth: CGFloat = 66
    static let arrowWidth: CGFloat = 15
    let item: HistoryDay
    let scale: HistoryScale
    let target: TargetRange?
    /// Bei einem Filter heißt ein leerer Platz nicht „keine Messung“, er bleibt leer.
    let isFiltered: Bool
    let isLarge: Bool

    private var isToday: Bool { Calendar.current.isDate(item.day, inSameDayAs: AppClock.now) }
    private var strokeWidth: CGFloat { isLarge ? 14 : 8 }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Rectangle().fill(Praxis.line).frame(height: 1)
            Group {
                if isLarge {
                    VStack(alignment: .leading, spacing: 14) {
                        HStack(spacing: 8) { date; Spacer(minLength: 0); Chevron() }
                        ForEach([Daypart.morning, .evening], id: \.self) { cell($0, isNamed: true) }
                        others
                    }
                    .padding(.vertical, 14)
                } else {
                    VStack(alignment: .leading, spacing: 0) {
                        HStack(alignment: .center, spacing: 0) {
                            date.frame(width: Self.dayWidth, alignment: .leading)
                            cell(.morning, isNamed: false)
                            cell(.evening, isNamed: false)
                            Chevron().frame(width: Self.arrowWidth, alignment: .trailing)
                        }
                        others.padding(.leading, Self.dayWidth)
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var date: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(isToday ? T("tab.today") : item.day.weekdayShort)
                .font(Praxis.text(17, .semibold)).foregroundStyle(Praxis.ink)
                .lineLimit(1).minimumScaleFactor(0.6)
            Text(item.day.dayMonth()).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                .lineLimit(1).minimumScaleFactor(0.7)
        }
        .padding(.trailing, 6)
    }

    /// Messungen tagsüber und nachts: eine eigene Zeile im selben Tag, mit diesem Wort.
    @ViewBuilder
    private var others: some View {
        ForEach([Daypart.night, .daytime], id: \.self) { part in
            if !item.measured(part).isEmpty { cell(part, isNamed: true) }
        }
    }

    @ViewBuilder
    private func cell(_ part: Daypart, isNamed: Bool) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            let mean = Insights.average(item.measured(part))
            if isNamed, mean != nil || !isFiltered {
                Text(part.title).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
            }
            if let mean {
                figure(part, mean)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(part.title), \(Spoken.mean(mean, target: target))")
            } else if !isFiltered {
                gap(part)
            }
        }
        .frame(maxWidth: .infinity, minHeight: isLarge ? 0 : 48, alignment: .leading)
    }

    /// Noch offen: kleiner blasser Strich. Ausgelassen: kurzer Strich.
    private func gap(_ part: Daypart) -> some View {
        let isOpen = Insights.isOpen(part, on: item.day, now: AppClock.now)
        let text = isOpen ? T("today.open") : T("history.nothing")
        return HStack(spacing: 9) {
            Group {
                if isOpen { GhostBar(width: 8, height: GhostBar.open, color: part.color) } else { Capsule().fill(Praxis.rest).frame(width: 8, height: 2) }
            }
            .frame(width: strokeWidth)
            Text(text).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(part.title), \(text)")
    }

    private func figure(_ part: Daypart, _ mean: Average) -> some View {
        let shown = mean.shown(target)
        let span = scale.span(mean, width: strokeWidth, target: target)
        return HStack(spacing: 9) {
            StrokeBar(span: span, part: part)
                .offset(y: span.top)
                .frame(width: strokeWidth, height: scale.height, alignment: scale.top == nil ? .center : .top)
            InkNumber(shown, size: InkMetrics.fitting([shown.text], size: isLarge ? 46 : 25, width: isLarge ? 220 : 90),
                      check: target?.check(mean) ?? TargetCheck())
        }
    }
}
