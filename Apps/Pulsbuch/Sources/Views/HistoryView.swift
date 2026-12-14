import SwiftUI
import SwiftData
import PhotoCore

/// Verlauf (Entwurf Verlauf-A1): Zeitraum, Stichwort-Filter, Mittel nur der Auswahl, Messungen nach Tagen; antippen = bearbeiten.
struct HistoryView: View {
    /// Öffnet „Wert eintragen“ (Knopf auf dieser Seite, Design-Abstimmung Runde 2).
    var onAdd: () -> Void = {}
    @Query(sort: \Reading.date, order: .reverse) private var readings: [Reading]
    @State private var period: Period = .month
    @State private var daypart: Daypart?
    @State private var tag: ReadingTag?
    @State private var editing: Reading?
    @State private var target = TargetRange.load()

    private var selected: [Reading] {
        let days = period.days
        let start = days.flatMap { Calendar.current.date(byAdding: .day, value: -($0 - 1), to: Calendar.current.startOfDay(for: .now)) }
        return readings.filter { r in
            (start == nil || r.date >= start!) && (daypart == nil || Daypart(date: r.date) == daypart)
                && (tag == nil || r.tags.contains(tag!))
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: PremiumMetrics.row) {
                    Picker(T("history.period"), selection: $period) {
                        ForEach(Period.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: PremiumMetrics.tight) {
                            filterChip(T("history.all"), on: daypart == nil && tag == nil) { daypart = nil; tag = nil }
                            filterChip(Daypart.morning.title, on: daypart == .morning) { daypart = daypart == .morning ? nil : .morning }
                            filterChip(Daypart.evening.title, on: daypart == .evening) { daypart = daypart == .evening ? nil : .evening }
                            ForEach(ReadingTag.allCases) { t in
                                filterChip(t.title, on: tag == t) { tag = tag == t ? nil : t }
                            }
                        }
                    }

                    let values = selected.map(\.value)
                    if let avg = Insights.average(values) {
                        Card {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(T("history.avg", avg.count)).textRole(.note).foregroundStyle(Color.readableSecondary)
                                HStack(alignment: .firstTextBaseline) {
                                    Text(avg.text).textRole(.figure)
                                    Text(T("today.pulse", avg.pulse)).textRole(.body).foregroundStyle(Color.readableSecondary)
                                }
                            }
                        }
                        ForEach(groups, id: \.day) { group in
                            GroupedSection(group.day.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(LanguageChoice.locale))) {
                                ForEach(group.items) { item in
                                    row(item)
                                    if item.id != group.items.last?.id { GroupedDivider() }
                                }
                            }
                        }
                    } else {
                        EmptyStateView(systemImage: "list.bullet", title: T("history.empty.title"), message: T("history.empty.message"))
                    }
                }
                .padding(PremiumMetrics.outer)
            }
            .screenBackground()
            .navigationTitle(T("tab.history"))
            .onAppear { target = TargetRange.load() }
            .sheet(item: $editing) { item in EntryView(existing: item) }
        }
    }

    private var groups: [(day: Date, items: [Reading])] {
        let grouped = Dictionary(grouping: selected) { Calendar.current.startOfDay(for: $0.date) }
        return grouped.keys.sorted(by: >).map { ($0, grouped[$0]!.sorted { $0.date > $1.date }) }
    }

    private func row(_ item: Reading) -> some View {
        Button { editing = item } label: {
            HStack(spacing: PremiumMetrics.row) {
                Text(item.date.shown(date: .omitted, time: .shortened))
                    .textRole(.body).foregroundStyle(Color.readableSecondary).frame(minWidth: 52, alignment: .leading)
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(item.systolic)/\(item.diastolic) · \(T("today.pulse", item.pulse))").textRole(.bodyStrong)
                    let detail = ([Daypart(date: item.date).title] + ReadingTag.allCases.filter(item.tags.contains).map(\.title)).joined(separator: " · ")
                    Text(item.note.isEmpty ? detail : "\(detail) · \(item.note)")
                        .textRole(.note).foregroundStyle(Color.readableSecondary).lineLimit(2)
                }
                Spacer(minLength: 4)
                if let target, !target.contains(item.value) { TargetPill(inTarget: false) }
            }
            .padding(.horizontal, PremiumMetrics.outer)
            .padding(.vertical, PremiumMetrics.row)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func filterChip(_ title: String, on: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).textRole(.body)
                .padding(.horizontal, 12).frame(minHeight: 36)
                .foregroundStyle(on ? .white : .primary)
                .background(on ? AppRecipe.theme.accent : Color.cardBackground, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}
