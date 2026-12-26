import SwiftUI
import SwiftData
import PhotoCore

/// Pflege: oben die Woche je Schritt, darunter, was von Foto zu Foto abgehakt wurde, und der eigene Stand.
struct CarePage: View {
    @Environment(PlanStore.self) private var planStore
    @Query private var logs: [CareLog]

    private static let rowInsets = EdgeInsets(top: 12, leading: Ink.margin, bottom: 12, trailing: Ink.margin)

    var body: some View {
        List {
            if let plan = planStore.plan {
                Section {
                    Text(T("profile.routine")).sectionTitle()
                        .listRowInsets(EdgeInsets(top: 12, leading: Ink.margin, bottom: 6, trailing: Ink.margin))
                        .listRowSeparator(.hidden)
                    ForEach(plan.routine) { item in
                        RoutineRow(item: item, done: logs.count(for: item.id, inWeekOf: CoreClock.now))
                            .listRowInsets(Self.rowInsets)
                            // Die Trennlinie endet mit dem Wert statt daneben.
                            .alignmentGuide(.listRowSeparatorTrailing) { $0[.trailing] }
                    }
                    .onDelete { offsets in planStore.plan?.routine.remove(atOffsets: offsets) }
                    Button(T("profile.routine.reset")) {
                        planStore.plan?.routine = HairPlan.baseRoutine(hairType: plan.hairType, washes: plan.washesPerWeek,
                                                                      concern: plan.concern, currentCare: plan.currentCare, sex: plan.sex)
                    }
                    .fontWeight(.medium)
                    .listRowInsets(Self.rowInsets)
                } footer: {
                    Text(T("profile.routine.footer")).font(.footnote).foregroundStyle(Ink.muted)
                }
                .listRowBackground(Ink.page)
                Section {
                    CareCount(plan: plan)
                        .listRowInsets(EdgeInsets(top: 20, leading: Ink.margin, bottom: 16, trailing: Ink.margin))
                        .listRowSeparator(.hidden)
                }
                .listRowBackground(Ink.page)
            }
            Section {
                NavigationLink { ProgressPage() } label: { Text(T("progress.title")) }
                    .listRowInsets(Self.rowInsets)
            }
            .listRowBackground(Ink.page)
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .foregroundStyle(Ink.text)
        .background(Ink.page.ignoresSafeArea())
        .navigationTitle(T("profile.care"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
    }
}

/// Ein Schritt mit seiner Woche: so viele Felder wie geplant (täglich = die ganze Breite), gefüllt ist, was abgehakt wurde.
private struct RoutineRow: View {
    let item: CareItem
    let done: Int

    private var planned: Int { min(max(item.timesPerWeek, 1), 7) }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            PairRow(title: item.shownTitle, value: T("care.week", min(done, planned), planned), line: false)
            WeekStrips(planned: planned, done: min(done, planned)).frame(height: 10)
        }
    }
}

/// Die letzten Termine als Zeilen, je mit der Zahl der Schritte seit dem Foto davor. Eine Wirkung wird damit nicht behauptet.
/// Die Fotos selbst stehen auf „Heute“ und im Vergleich.
struct CareCount: View {
    let plan: HairPlan
    @Query(sort: \HairCheck.date) private var checks: [HairCheck]
    @Query private var logs: [CareLog]

    private struct Row: Identifiable {
        let id: Int
        let day: String
        let count: String
    }

    private var places: [HairCheck] { HairMath.perPlace(checks.filter(\.countsForTrend), plan: plan) }

    private func rows(_ all: [HairCheck], since: Int) -> [Row] {
        var result: [Row] = []
        let first = max(all.count - 3, 0)
        for index in first..<all.count {
            var count = T("care.strip.start")
            if index > 0 {
                count = T("profile.care.steps", HairMath.careCount(logs, from: all[index - 1].date, to: all[index].date))
            }
            result.append(Row(id: index, day: all[index].date.dayMonth, count: count))
        }
        result.append(Row(id: all.count, day: T("tab.today"), count: T("care.strip.now", since)))
        return result
    }

    var body: some View {
        let all = places
        VStack(alignment: .leading, spacing: 0) {
            if let last = all.last {
                let since = HairMath.careCount(logs, from: last.date, to: CoreClock.now)
                Text(T("care.since", since)).sectionTitle().padding(.bottom, 10)
                ForEach(rows(all, since: since)) { row in
                    PairRow(title: row.day, value: row.count)
                }
                Text(T("care.strip.note")).font(.subheadline).foregroundStyle(Ink.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
