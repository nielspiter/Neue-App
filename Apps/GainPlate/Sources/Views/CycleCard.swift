import SwiftUI
import SwiftData
import PhotoCore

/// Zyklus (Zeile 166): Tage mit Periode antippen, sonst nichts. Ab Werk aus, im Profil unter „Körper“ einschaltbar.
/// Nur Daten auf dem iPhone: keine Vorhersage, kein Rat, nicht in Apple Health, nicht im Export, nie gesendet.
/// Wozu: Wer zyklusbedingte Wasser-Schwankungen auf der Waage einordnen möchte, sieht die Tage neben dem Gewicht.
struct CycleCard: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Query(sort: \CycleDay.day) private var days: [CycleDay]
    @State private var month = Calendar.current.dateInterval(of: .month, for: .now)?.start ?? .now

    private let calendar = Calendar.current

    var body: some View {
        Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 12) {
                BodyCardHeader(title: T("bodyx.cycle.title"), systemImage: "calendar.circle", purpose: T("bodyx.cycle.purpose"))
                monthHeader
                grid
                let periods = BodyMath.periods(days.map(\.day), calendar: calendar)
                if periods.isEmpty {
                    Text(T("bodyx.cycle.empty")).font(.subheadline).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    let gaps = BodyMath.gaps(periods, calendar: calendar)
                    VStack(alignment: .leading, spacing: 4) {
                        ForEach(Array(periods.prefix(4).enumerated()), id: \.offset) { index, period in
                            HStack {
                                Text(period.start.formatted(.dateTime.day().month(.abbreviated)))
                                Spacer()
                                Text(period.days == 1 ? T("bodyx.cycle.oneDay") : T("bodyx.cycle.days", period.days))
                                    .foregroundStyle(.secondary)
                                if index < gaps.count {
                                    Text(T("bodyx.cycle.gap", gaps[index])).foregroundStyle(.secondary)
                                }
                            }
                            .font(.subheadline.monospacedDigit())
                        }
                    }
                }
                Text(T("bodyx.cycle.private")).font(.caption).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var monthHeader: some View {
        HStack {
            Button { shift(-1) } label: {
                Image(systemName: "chevron.left").frame(width: 36, height: 36)
            }
            .accessibilityLabel(T("bodyx.cycle.prev"))
            Spacer()
            Text(month.formatted(.dateTime.month(.wide).year())).font(.subheadline.weight(.semibold))
            Spacer()
            Button { shift(1) } label: {
                Image(systemName: "chevron.right").frame(width: 36, height: 36)
            }
            .disabled(calendar.isDate(month, equalTo: .now, toGranularity: .month))
            .accessibilityLabel(T("bodyx.cycle.next"))
        }
        .tint(theme.accent)
    }

    /// Monatsraster, Montag zuerst; Tage in der Zukunft sind nicht wählbar.
    private var grid: some View {
        let cells = monthCells
        return LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 4) {
            ForEach(Array(cells.enumerated()), id: \.offset) { _, cell in
                if let date = cell {
                    dayButton(date)
                } else {
                    Color.clear.frame(height: 34)
                }
            }
        }
    }

    private func dayButton(_ date: Date) -> some View {
        let logged = days.contains { calendar.isDate($0.day, inSameDayAs: date) }
        let future = date > Date()
        return Button {
            toggle(date)
        } label: {
            Text("\(calendar.component(.day, from: date))")
                .font(.footnote.monospacedDigit().weight(logged ? .bold : .regular))
                .frame(maxWidth: .infinity, minHeight: 34)
                .background(logged ? AnyShapeStyle(theme.accent.opacity(0.85)) : AnyShapeStyle(Color.secondary.opacity(0.06)), in: Circle())
                .foregroundStyle(logged ? AnyShapeStyle(Color.white) : AnyShapeStyle(future ? Color.secondary.opacity(0.4) : Color.primary))
        }
        .buttonStyle(.plain)
        .disabled(future)
        .accessibilityLabel(date.formatted(date: .complete, time: .omitted))
        .accessibilityAddTraits(logged ? .isSelected : [])
    }

    /// Leere Zellen vor dem 1. (Montag zuerst), dann jeder Tag des Monats.
    private var monthCells: [Date?] {
        guard let range = calendar.range(of: .day, in: .month, for: month) else { return [] }
        let weekday = calendar.component(.weekday, from: month)
        let leading = (weekday + 5) % 7
        var cells: [Date?] = Array(repeating: nil, count: leading)
        for day in range {
            cells.append(calendar.date(byAdding: .day, value: day - 1, to: month))
        }
        return cells
    }

    private func shift(_ months: Int) {
        if let next = calendar.date(byAdding: .month, value: months, to: month) { month = next }
    }

    private func toggle(_ date: Date) {
        let start = calendar.startOfDay(for: date)
        if let existing = days.first(where: { calendar.isDate($0.day, inSameDayAs: start) }) {
            context.delete(existing)
        } else {
            context.insert(CycleDay(day: start))
        }
        try? context.save()
        Haptics.tick()
    }
}
