import SwiftUI
import SwiftData
import PhotoCore

/// Gewohnheiten (Vorbild MacroFactor, eigene Umsetzung): „Wiegen“ und „Tagebuch“ als 30-Tage-Raster mit „x/7 diese Woche“.
/// Ruhig: keine Serie, keine Warnung bei Lücken, ein leerer Tag ist nur ein leeres Feld. Bei Essstörung ohne „Wiegen“
/// (Protection.showsWeighHabit).
struct HabitsCard: View {
    @Environment(\.theme) private var theme
    @Query(sort: \WeightEntry.date) private var weights: [WeightEntry]

    let meals: [Meal]
    let plan: GainPlan?

    var body: some View {
        let showsWeigh = Protection.showsWeighHabit(plan: plan)
        VStack(alignment: .leading, spacing: 10) {
            GPSectionTitle(T("habits.title"))
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .top, spacing: 12) { tiles(showsWeigh: showsWeigh) }
                VStack(spacing: 12) { tiles(showsWeigh: showsWeigh) }
            }
        }
    }

    @ViewBuilder
    private func tiles(showsWeigh: Bool) -> some View {
        if showsWeigh {
            tile(title: T("habits.weigh"), dates: weights.map(\.date), color: .teal)
        }
        tile(title: T("habits.diary"), dates: meals.map(\.date), color: theme.accent)
    }

    private func tile(title: String, dates: [Date], color: Color) -> some View {
        let cells = HabitGrid.filled(dates: dates)
        let week = HabitGrid.thisWeek(dates: dates)
        return Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 10) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(title).font(theme.font(.subheadline, weight: .semibold))
                    Text(T("habits.last30")).font(.caption).foregroundStyle(Color.surfaceSecondary)
                }
                LazyVGrid(columns: Array(repeating: GridItem(.fixed(10), spacing: 3), count: 10), alignment: .leading, spacing: 3) {
                    ForEach(Array(cells.enumerated()), id: \.offset) { index, filled in
                        RoundedRectangle(cornerRadius: 3, style: .continuous)
                            .fill(filled ? color : Color.secondary.opacity(0.15))
                            .frame(width: 10, height: 10)
                            .overlay {
                                // Heute: feiner Rand, damit klar ist, wo das Raster endet.
                                if index == cells.count - 1 {
                                    RoundedRectangle(cornerRadius: 3, style: .continuous)
                                        .strokeBorder(Color.primary.opacity(0.5), lineWidth: 1)
                                }
                            }
                    }
                }
                .accessibilityHidden(true)
                Text(T("habits.thisWeek", week)).font(.footnote.monospacedDigit()).foregroundStyle(Color.surfaceSecondary)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(T("habits.ax", title, cells.filter { $0 }.count, week))
    }
}
