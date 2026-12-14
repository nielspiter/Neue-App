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
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    PraxisTitle(text: T("tab.history"))
                    FlowLayout(spacing: 8) {
                        ForEach(Period.allCases) { p in
                            etikett(p.title, on: period == p) { period = p }
                        }
                    }
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            etikett(T("history.all"), on: daypart == nil && tag == nil) { daypart = nil; tag = nil }
                            etikett(Daypart.morning.title, on: daypart == .morning) { daypart = daypart == .morning ? nil : .morning }
                            etikett(Daypart.evening.title, on: daypart == .evening) { daypart = daypart == .evening ? nil : .evening }
                            ForEach(ReadingTag.allCases) { t in
                                etikett(t.title, on: tag == t) { tag = tag == t ? nil : t }
                            }
                        }
                    }

                    let values = selected.map(\.value)
                    if let avg = Insights.average(values) {
                        // Durchschnitt nur der Auswahl, mit Zahl der Messungen (nachvollziehbar, Astra Runde 1).
                        PraxisSheet {
                            ViewThatFits(in: .horizontal) {
                                HStack(alignment: .firstTextBaseline) {
                                    Text(T("history.avg", avg.count)).font(Praxis.text(16, .semibold)).foregroundStyle(Praxis.ink)
                                    Spacer()
                                    Text(avg.text).font(Praxis.number(26)).foregroundStyle(Praxis.ink)
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(T("history.avg", avg.count)).font(Praxis.text(16, .semibold)).foregroundStyle(Praxis.ink)
                                    Text(avg.text).font(Praxis.number(26)).foregroundStyle(Praxis.ink)
                                }
                            }
                        }
                        VStack(spacing: 0) {
                            Rectangle().fill(Praxis.ink).frame(height: Praxis.border)
                            ForEach(groups, id: \.day) { group in dayBlock(group.day, group.items) }
                        }
                    } else {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(T("history.empty.title")).font(Praxis.text(22, .bold, relativeTo: .title2)).foregroundStyle(Praxis.ink)
                            Text(T("history.empty.message")).font(Praxis.text(17)).foregroundStyle(Praxis.mute)
                        }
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
        .onAppear { target = TargetRange.load() }
        .sheet(item: $editing) { item in EntryView(existing: item) }
    }

    private var groups: [(day: Date, items: [Reading])] {
        let grouped = Dictionary(grouping: selected) { Calendar.current.startOfDay(for: $0.date) }
        return grouped.keys.sorted(by: >).map { ($0, grouped[$0]!.sorted { $0.date < $1.date }) }
    }

    /// Ein Tag wie auf dem Protokollblatt: Datum, darunter je Messung Tageszeit, Uhrzeit, Wert und Puls.
    /// Mehrere Messungen derselben Tageszeit stehen alle da (nichts wird überschrieben). Antippen = bearbeiten.
    private func dayBlock(_ day: Date, _ items: [Reading]) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(day.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).locale(LanguageChoice.locale)))
                .font(Praxis.text(17, .bold)).foregroundStyle(Praxis.ink)
                .padding(.top, 10)
            ForEach(items) { item in
                Button { editing = item } label: {
                    VStack(alignment: .leading, spacing: 0) {
                        HStack(alignment: .firstTextBaseline, spacing: 10) {
                            Text("\(Daypart(date: item.date).title) \(item.date.shown(date: .omitted, time: .shortened))")
                                .font(Praxis.text(16)).foregroundStyle(Praxis.mute)
                                .frame(minWidth: 120, alignment: .leading)
                            Text("\(item.systolic)/\(item.diastolic)").font(Praxis.number(21)).foregroundStyle(Praxis.ink)
                            Text(T("today.pulse", item.pulse)).font(Praxis.text(16)).foregroundStyle(Praxis.mute)
                            Spacer(minLength: 0)
                            Text("›").font(Praxis.text(22, .semibold)).foregroundStyle(Praxis.mute).accessibilityHidden(true)
                        }
                        .frame(minHeight: 44)
                        if !detail(item).isEmpty {
                            Text(detail(item)).font(Praxis.text(15, relativeTo: .footnote))
                                .foregroundStyle(Praxis.mute).lineLimit(2).padding(.bottom, 4)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.bottom, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .bottom) { Rectangle().fill(Praxis.soft).frame(height: 1) }
    }

    /// Stichworte und Notiz einer Messung, sonst leer.
    private func detail(_ item: Reading) -> String {
        (ReadingTag.allCases.filter(item.tags.contains).map(\.title) + (item.note.isEmpty ? [] : [item.note])).joined(separator: " · ")
    }

    private func etikett(_ title: String, on: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(Praxis.text(16, .semibold))
                .padding(.horizontal, 12).frame(minHeight: 44)
                .foregroundStyle(on ? Color.white : Praxis.ink)
                .background(on ? Praxis.accent : Praxis.paper, in: RoundedRectangle(cornerRadius: Praxis.radius))
                .overlay(RoundedRectangle(cornerRadius: Praxis.radius).strokeBorder(on ? Praxis.accent : Praxis.line, lineWidth: Praxis.border))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}
