import SwiftUI
import SwiftData
import PhotoCore

/// Verlauf: Zeitraum als Wörter mit Unterstrich, alle weiteren Filter in einem Menü, Durchschnitt genau dieser Auswahl,
/// darunter je Tag die Messungen nebeneinander als Striche mit Zahlen, alle auf derselben Skala. Antippen = bearbeiten. Ein kleiner
/// Punkt steht an Zahlen über dem eigenen Ziel.
struct HistoryView: View {
    let readings: [Reading]
    /// Öffnet „Wert eintragen“.
    let onAdd: () -> Void
    @Environment(People.self) private var people
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var period: Period = .month
    @State private var daypart: Daypart?
    @State private var tag: ReadingTag?
    @State private var editing: Reading?

    private var isFiltered: Bool { daypart != nil || tag != nil }

    private var selected: [Reading] {
        let start = period.days.map { Insights.start(days: $0) }
        return readings.filter { item in
            let date = item.wallDate
            if let start, date < start { return false }
            if let daypart, Daypart(date: date) != daypart { return false }
            if let tag, !item.tags.contains(tag) { return false }
            return true
        }
    }

    var body: some View {
        let shown = selected
        return VStack(spacing: 0) {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 14) {
                    UnderlineTabs(items: Period.allCases, title: \.title, selection: $period)
                    if !readings.isEmpty { summary(Insights.average(shown.map(\.value))) }
                    if shown.isEmpty {
                        emptyState
                    } else {
                        ForEach(Self.groups(shown), id: \.day) { group in dayBlock(group.day, group.items) }
                    }
                }
                .padding(.horizontal, Praxis.gutter)
                .padding(.top, 6)
                .padding(.bottom, 32)
            }
            .softEdges()
            Button(action: onAdd) { Text(T("entry.add")) }
                .buttonStyle(ActionButtonStyle())
                .padding(.horizontal, Praxis.gutter)
                .padding(.bottom, 10)
        }
        .background(Praxis.paper)
        .sheet(item: $editing) { item in EntryView(existing: item) }
    }

    // MARK: Auswahl

    private var filterTitle: String {
        [daypart?.title, tag?.title].compactMap { $0 }.joined(separator: " · ")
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
            HStack(spacing: 6) {
                Text(isFiltered ? filterTitle : T("history.filter.all")).multilineTextAlignment(.leading)
                Image(systemName: "chevron.up.chevron.down").font(Praxis.text(13, .semibold, max: 22)).accessibilityHidden(true)
            }
            .font(Praxis.text(16, .semibold))
            .foregroundStyle(isFiltered ? Praxis.accent : Praxis.ink)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .accessibilityLabel(T("history.filter"))
        .accessibilityValue(isFiltered ? filterTitle : T("history.filter.all"))
    }

    /// Durchschnitt der Auswahl und daneben, was ausgewählt ist.
    private func summary(_ average: Average?) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .lastTextBaseline, spacing: 12) {
                    averageBlock(average)
                    Spacer(minLength: 0)
                    filterMenu.fixedSize()
                }
                VStack(alignment: .leading, spacing: 4) {
                    averageBlock(average)
                    filterMenu
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            if let target = people.active.target, average != nil {
                HStack(alignment: .firstTextBaseline, spacing: 7) {
                    Circle().fill(Praxis.accent).frame(width: 7, height: 7).accessibilityHidden(true)
                    Text(T("history.legend", "\(target.systolicBelow)/\(target.diastolicBelow)"))
                        .font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    @ViewBuilder
    private func averageBlock(_ average: Average?) -> some View {
        if let average {
            VStack(alignment: .leading, spacing: 0) {
                Text("\(T("history.avg")), \(TN("count.readings", average.count))")
                    .font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                Text(average.text).font(Praxis.number(48, .regular, relativeTo: .largeTitle, max: 72)).foregroundStyle(Praxis.ink)
                    .lineLimit(1).minimumScaleFactor(0.8)
            }
            .accessibilityElement(children: .combine)
        }
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 18) {
            if readings.isEmpty {
                // Die sieben Tage, die hier entstehen: noch lauter leere Plätze.
                WeekStrokes(days: Insights.weekColumns([])).accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 6) {
                Text(readings.isEmpty ? T("today.empty.title") : T("history.empty.title"))
                    .font(Praxis.text(24, .semibold, relativeTo: .title2)).foregroundStyle(Praxis.ink)
                Text(readings.isEmpty ? T("history.none") : T("history.empty.message"))
                    .font(Praxis.text(17)).foregroundStyle(Praxis.mute)
                if isFiltered {
                    Button(T("history.filter.reset")) { daypart = nil; tag = nil }.buttonStyle(QuietButtonStyle())
                }
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 12)
    }

    // MARK: Liste

    /// Neuester Tag zuerst, im Tag von früh nach spät.
    private static func groups(_ items: [Reading]) -> [(day: Date, items: [Reading])] {
        let grouped = Dictionary(grouping: items) { Calendar.current.startOfDay(for: $0.wallDate) }
        return grouped.keys.sorted(by: >).map { day in
            (day: day, items: (grouped[day] ?? []).sorted { $0.wallDate < $1.wallDate })
        }
    }

    private var perRow: Int { dynamicTypeSize.isAccessibilitySize ? 2 : 4 }
    /// Länge je mmHg; bei großer Schrift länger, damit der Strich zu den Zahlen passt.
    private var unit: CGFloat { dynamicTypeSize.isAccessibilitySize ? 2 : 1.15 }

    private func dayBlock(_ day: Date, _ items: [Reading]) -> some View {
        let remarks = items.map(\.value).filter { !Insights.remarks($0).isEmpty }
        let rows = stride(from: 0, to: items.count, by: perRow).map { Array(items[$0..<min($0 + perRow, items.count)]) }
        return VStack(alignment: .leading, spacing: 10) {
            Rectangle().fill(Praxis.line).frame(height: 1)
            Text(day.weekdayDay).font(Praxis.text(17, .semibold)).foregroundStyle(Praxis.ink)
                .accessibilityAddTraits(.isHeader)
            ForEach(rows.indices, id: \.self) { index in row(rows[index]) }
            ForEach(Array(remarks.enumerated()), id: \.offset) { _, item in
                Text("\(item.date.shown(date: .omitted, time: .shortened)) \(Insights.remarks(item))")
                    .font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Bis zu vier Messungen nebeneinander. Je höher der obere Wert, desto höher beginnt der Strich.
    private func row(_ items: [Reading]) -> some View {
        let highest = items.map(\.systolic).max() ?? 0
        return HStack(alignment: .top, spacing: 0) {
            ForEach(items) { item in
                Button { editing = item } label: { figure(item.value, highest: highest) }
                    .buttonStyle(.plain)
                    .accessibilityHint(T("history.edit"))
            }
            ForEach(items.count..<max(perRow, items.count), id: \.self) { _ in
                Color.clear.frame(maxWidth: .infinity, maxHeight: 1)
            }
        }
    }

    private func figure(_ item: ReadingValue, highest: Int) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            small(item.date.shown(date: .omitted, time: .shortened))
            SpanFigure(systolic: item.systolic, diastolic: item.diastolic,
                       largest: dynamicTypeSize.isAccessibilitySize ? 46 : 28, unit: unit,
                       color: color(item.daypart), target: people.active.target)
                .padding(.top, CGFloat(highest - item.systolic) * unit)
            if item.hasPulse { small(T("today.pulse", item.pulse)) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private func small(_ text: String) -> some View {
        Text(text).font(Praxis.text(15, relativeTo: .footnote, max: 26)).foregroundStyle(Praxis.mute)
            .lineLimit(1).minimumScaleFactor(0.75)
    }

    private func color(_ part: Daypart) -> Color {
        switch part {
        case .morning: return Praxis.data
        case .evening: return Praxis.dusk
        case .daytime, .night: return Praxis.faint
        }
    }
}
