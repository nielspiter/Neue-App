import SwiftUI
import SwiftData
import PhotoCore

/// Verlauf: Zeitraum als Wörter mit Unterstrich, alle weiteren Filter in einem Menü, Durchschnitt genau dieser Auswahl,
/// darunter die Messungen nach Tagen. Antippen = bearbeiten. Ein kleiner Punkt steht an Werten über dem eigenen Ziel.
struct HistoryView: View {
    let readings: [Reading]
    /// Öffnet „Wert eintragen“.
    let onAdd: () -> Void
    @Environment(People.self) private var people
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
                    PraxisTitle(text: T("tab.history"))
                    UnderlineTabs(items: Period.allCases, title: \.title, selection: $period)
                    if !readings.isEmpty { filterMenu }
                    if let average = Insights.average(shown.map(\.value)) {
                        averageCard(average)
                        ForEach(Self.groups(shown), id: \.day) { group in dayBlock(group.day, group.items) }
                    } else {
                        emptyState
                    }
                }
                .padding(.horizontal, Praxis.gutter)
                .padding(.vertical, 8)
            }
            Button(action: onAdd) { Text(T("entry.add")) }
                .buttonStyle(ActionButtonStyle())
                .padding(.horizontal, Praxis.gutter)
                .padding(.vertical, 10)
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
                Image(systemName: "chevron.up.chevron.down").font(.system(size: 13, weight: .semibold)).accessibilityHidden(true)
            }
            .font(Praxis.text(16, .semibold))
            .foregroundStyle(isFiltered ? Praxis.accent : Praxis.ink)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .accessibilityLabel(T("history.filter"))
        .accessibilityValue(isFiltered ? filterTitle : T("history.filter.all"))
    }

    private func averageCard(_ average: Average) -> some View {
        PraxisSheet {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline) {
                    averageLabel(average)
                    Spacer(minLength: 12)
                    averageValue(average)
                }
                VStack(alignment: .leading, spacing: 6) {
                    averageLabel(average)
                    averageValue(average)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func averageLabel(_ average: Average) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(T("history.avg")).font(Praxis.text(16, .semibold)).foregroundStyle(Praxis.ink)
            Text(TN("count.readings", average.count)).font(Praxis.text(14, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
        }
    }

    private func averageValue(_ average: Average) -> some View {
        VStack(alignment: .trailing, spacing: 2) {
            Text(average.text).font(Praxis.number(28, .regular, max: 60)).foregroundStyle(Praxis.ink)
            if average.pulse > 0 {
                Text(T("today.pulse", average.pulse)).font(Praxis.text(14, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
            }
        }
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(readings.isEmpty ? T("today.empty.title") : T("history.empty.title"))
                .font(Praxis.text(22, .semibold, relativeTo: .title2)).foregroundStyle(Praxis.ink)
            Text(readings.isEmpty ? T("today.empty.message") : T("history.empty.message"))
                .font(Praxis.text(17)).foregroundStyle(Praxis.mute)
            if isFiltered {
                Button(T("history.filter.reset")) { daypart = nil; tag = nil }.buttonStyle(QuietButtonStyle())
            }
        }
        .fixedSize(horizontal: false, vertical: true)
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

    private func dayBlock(_ day: Date, _ items: [Reading]) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(day.weekdayDay).font(Praxis.text(17, .semibold)).foregroundStyle(Praxis.ink)
                .accessibilityAddTraits(.isHeader)
            ForEach(items) { item in
                Button { editing = item } label: { line(item.value) }
                    .buttonStyle(.plain)
                    .accessibilityHint(T("history.edit"))
            }
        }
        .padding(.bottom, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .bottom) { Rectangle().fill(Praxis.line).frame(height: 1) }
    }

    private func line(_ item: ReadingValue) -> some View {
        let details = Insights.details(item)
        return HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        when(item).frame(minWidth: 124, alignment: .leading)
                        figures(item)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        when(item)
                        figures(item)
                    }
                }
                if !details.isEmpty {
                    Text(details).font(Praxis.text(14, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                        .multilineTextAlignment(.leading).lineLimit(3)
                }
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold)).foregroundStyle(Praxis.mute)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 6)
        .frame(minHeight: 44)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private func when(_ item: ReadingValue) -> some View {
        Text("\(item.daypart.title) \(item.date.shown(date: .omitted, time: .shortened))")
            .font(Praxis.text(15, relativeTo: .subheadline)).foregroundStyle(Praxis.mute)
    }

    private func figures(_ item: ReadingValue) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(item.pressure).font(Praxis.number(21, max: 44)).foregroundStyle(Praxis.ink)
            if let target = people.active.target, !target.contains(item) {
                Circle().fill(Praxis.accent).frame(width: 7, height: 7)
                    .accessibilityLabel(T("target.above"))
            }
            if item.hasPulse {
                Text(T("today.pulse", item.pulse)).font(Praxis.text(15, relativeTo: .subheadline)).foregroundStyle(Praxis.mute)
            }
        }
    }
}
