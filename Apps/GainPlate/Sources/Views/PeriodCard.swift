import SwiftUI
import SwiftData
import PhotoCore

/// Woche und Monat auf einen Blick: Durchschnitt gegen Ziel und Tage im Ziel.
struct PeriodCard: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \Meal.date) private var meals: [Meal]
    @State private var days = 7

    private var summary: PeriodSummary { PeriodSummary.make(meals: meals, plan: planStore.plan, days: days) }

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Label(T("period.title"), systemImage: "calendar")
                        .font(theme.font(.headline, weight: .semibold))
                    Spacer()
                }
                Picker(T("period.title"), selection: $days) {
                    Text(T("period.week")).tag(7)
                    Text(T("period.month")).tag(30)
                }
                .pickerStyle(.segmented)
                let s = summary
                if s.loggedDays == 0 {
                    Text(T("period.empty")).font(.subheadline).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], alignment: .leading, spacing: 12) {
                        tile(T("period.avgKcal"), (s.hasEstimates ? "≈" : "") + s.avgKcal.whole,
                             detail: T("period.ofTarget", s.avgTarget.whole))
                        tile(T("period.avgProtein"), (s.hasEstimates ? "≈" : "") + s.avgProtein.whole + " g",
                             detail: planStore.plan.map { T("period.ofProtein", $0.proteinTarget.whole) } ?? "")
                        tile(T("period.reached"), "\(s.reachedDays) / \(s.loggedDays)",
                             detail: s.likelyDays > 0 ? T("period.likely", "\(s.likelyDays)") : T("period.loggedDays"))
                    }
                    Text(T("period.note")).font(.caption).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private func tile(_ title: String, _ value: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            Text(value).font(theme.font(.title3, weight: .bold)).monospacedDigit()
            if !detail.isEmpty {
                Text(detail).font(.caption).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
