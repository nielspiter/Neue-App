import SwiftUI
import SwiftData
import PhotoCore

/// Verlauf: Zeitraum als Wörter, Tageszeit und Stichwort hinter „Filter“. Darunter eine Zeile je Tag mit dem Mittel morgens und abends,
/// alle Striche auf einer Skala. Antippen zeigt den Tag mit jeder einzelnen Messung.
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
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    UnderlineTabs(items: Period.allCases, title: \.title, selection: $period)
                    if shown.isEmpty { emptyState } else { list(shown) }
                }
                .padding(.horizontal, Praxis.gutter)
                .padding(.bottom, 32)
            }
            if let target, !shown.isEmpty { legend(target) }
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

    private func legend(_ target: TargetRange) -> some View {
        HStack(spacing: 8) {
            OverArrow(size: Praxis.size(11, max: 20))
            Text(T("history.legend", "\(target.systolicBelow)/\(target.diastolicBelow)"))
                .font(Praxis.text(15, relativeTo: .footnote, max: 24)).foregroundStyle(Praxis.mute)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .frame(minHeight: 40)
        .padding(.horizontal, Praxis.gutter)
        .modifier(FootEdge())
        .accessibilityElement(children: .combine)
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
                WeekStrokes(days: Insights.firstWeek(), height: 8, today: AppClock.now)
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
        let scale = HistoryScale(days, target: target, isLarge: isLarge)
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
    @ViewBuilder
    private func head(_ shown: [ReadingValue], isLarge: Bool) -> some View {
        let morning = Insights.average(shown, .morning)
        let evening = Insights.average(shown, .evening)
        VStack(alignment: .leading, spacing: 10) {
            if isFiltered, let all = Insights.average(shown) {
                Text("\(TN("count.readings", all.count)) · \(T("history.mean", all.shown(target).text))")
                    .font(Praxis.text(17)).foregroundStyle(Praxis.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if isLarge {
                headCell(.morning, morning)
                headCell(.evening, evening)
            } else {
                HStack(alignment: .top, spacing: 0) {
                    Color.clear.frame(width: HistoryRow.dayWidth, height: 1)
                    headCell(.morning, morning)
                    headCell(.evening, evening)
                }
            }
        }
        .padding(.vertical, 12)
    }

    private func headCell(_ part: Daypart, _ average: Average?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(part.title).font(Praxis.text(17, .semibold)).foregroundStyle(Praxis.ink).lineLimit(1).minimumScaleFactor(0.7)
            Text(average.map { T("history.mean", $0.shown(target).text) } ?? "–")
                .font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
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

    /// Neuester Tag zuerst.
    static func days(_ readings: [ReadingValue], calendar: Calendar = .current) -> [HistoryDay] {
        let grouped = Dictionary(grouping: readings) { calendar.startOfDay(for: $0.date) }
        return grouped.keys.sorted(by: >).map { HistoryDay(day: $0, readings: grouped[$0] ?? []) }
    }
}

/// Gemeinsame Skala aller Zeilen: So sieht man, welcher Tag höher liegt.
struct HistoryScale: Equatable {
    let top: Int
    let unit: CGFloat
    let height: CGFloat

    init(_ days: [HistoryDay], target: TargetRange?, isLarge: Bool) {
        let means = days.flatMap { day in day.parts.compactMap { Insights.average($0.readings) } }
        let highest = means.map(\.systolic).max() ?? 140
        let lowest = means.map(\.diastolic).min() ?? 80
        let span = CGFloat(max(highest - lowest, 1))
        // Liegen die Werte weit auseinander, wird der Maßstab kleiner, damit die Zeilen gleich hoch bleiben.
        unit = min(isLarge ? 1.5 : 1.02, (isLarge ? 96 : 66) / span)
        top = highest
        height = max(span * unit + 6, isLarge ? 86 : 60)
    }

    func y(_ value: Double) -> CGFloat { 5 + CGFloat(Double(top) - value) * unit }
}

private struct HistoryRow: View {
    static let dayWidth: CGFloat = 73
    let item: HistoryDay
    let scale: HistoryScale
    let target: TargetRange?
    /// Bei einem Filter heißt ein leerer Platz nicht „keine Messung“, er bleibt leer.
    let isFiltered: Bool
    let isLarge: Bool

    private var isToday: Bool { Calendar.current.isDate(item.day, inSameDayAs: AppClock.now) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Rectangle().fill(Praxis.line).frame(height: 1)
            Group {
                if isLarge {
                    VStack(alignment: .leading, spacing: 14) {
                        date
                        ForEach([Daypart.morning, .evening], id: \.self) { cell($0, isNamed: true) }
                        others
                        remark
                    }
                } else {
                    HStack(alignment: .top, spacing: 0) {
                        date.frame(width: Self.dayWidth, alignment: .leading)
                        VStack(alignment: .leading, spacing: 6) {
                            HStack(alignment: .top, spacing: 0) {
                                cell(.morning, isNamed: false)
                                cell(.evening, isNamed: false)
                            }
                            others
                            remark
                        }
                    }
                }
            }
            .padding(.vertical, 10)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var date: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(isToday ? T("tab.today") : item.day.weekday)
                .font(Praxis.text(17, isToday ? .semibold : .regular)).foregroundStyle(Praxis.ink)
                .lineLimit(1).minimumScaleFactor(0.7)
            Text(item.day.dayMonth()).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                .lineLimit(1).minimumScaleFactor(0.8)
        }
        .padding(.top, 5)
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
    private var remark: some View {
        let text = item.readings.map(Insights.remarks).filter { !$0.isEmpty }.joined(separator: " · ")
        if !text.isEmpty {
            Text(text).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.ink)
                .lineLimit(isLarge ? 2 : 1)
                .padding(.leading, 18)
        }
    }

    @ViewBuilder
    private func cell(_ part: Daypart, isNamed: Bool) -> some View {
        let readings = item.measured(part)
        VStack(alignment: .leading, spacing: 4) {
            if isNamed, !(readings.isEmpty && isFiltered) {
                Text(part.title).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
            }
            if let mean = Insights.average(readings) {
                figure(part, mean, readings).accessibilityElement(children: .ignore)
                    .accessibilityLabel(spoken(part, mean, readings))
            } else if !isFiltered {
                HStack(spacing: 12) {
                    Circle().stroke(Praxis.dusk, lineWidth: 1.2).frame(width: 5, height: 5)
                    Text(isToday ? T("today.open") : T("history.nothing"))
                        .font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(minHeight: isLarge ? 0 : 60)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(part.title), \(isToday ? T("today.open") : T("history.nothing"))")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func figure(_ part: Daypart, _ mean: Average, _ readings: [ReadingValue]) -> some View {
        let span = BarSpan(mean, width: 6, target: target, y: scale.y)
        let check = target?.check(mean) ?? TargetCheck()
        let single = singlesOver(mean, readings)
        return HStack(alignment: .top, spacing: 12) {
            StrokeBar(span, width: 6, color: part.color).padding(.top, span.top)
            VStack(alignment: .leading, spacing: isLarge ? 10 : 7) {
                HStack(alignment: .top, spacing: 6) {
                    InkNumber(mean.shown(target), check: check, size: isLarge ? 40 : 25)
                    if !check.isUnder { OverArrow(size: isLarge ? 18 : 11) }
                }
                if readings.count > 1 { note(T("history.meanof", readings.count)) }
                Text(readings.map { $0.date.shown(date: .omitted, time: .shortened) }.joined(separator: " · "))
                    .font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                    .lineLimit(isLarge ? 4 : 2).minimumScaleFactor(0.85)
                    .fixedSize(horizontal: false, vertical: true)
                if single > 0 {
                    // Das Mittel sagt nicht, wie viele Messungen das Ziel verfehlen: derselbe Pfeil, mit der Anzahl.
                    HStack(alignment: .firstTextBaseline, spacing: 5) {
                        OverArrow(size: isLarge ? 18 : 11).alignmentGuide(.firstTextBaseline) { $0[.bottom] }
                        note(T("history.single", single, readings.count))
                    }
                }
            }
            .padding(.top, 9)
        }
        .frame(minHeight: scale.height, alignment: .top)
    }

    private func note(_ text: String) -> some View {
        Text(text).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func singlesOver(_ mean: Average, _ readings: [ReadingValue]) -> Int {
        target.map { Insights.hiddenByMean(readings, mean: mean, target: $0) } ?? 0
    }

    private func spoken(_ part: Daypart, _ mean: Average, _ readings: [ReadingValue]) -> String {
        let single = singlesOver(mean, readings)
        let notes = [readings.count > 1 ? T("history.meanof", readings.count) : "",
                     single > 0 ? T("history.single.spoken", single, readings.count) : ""]
        let meta = notes.filter { !$0.isEmpty }.joined(separator: ". ")
        return "\(part.title), \(MeasureColumn.spokenMean(mean, target: target, meta: meta))"
    }
}
