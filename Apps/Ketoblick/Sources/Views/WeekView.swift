import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Wochenverlauf: Balken je Tag in Ampelfarbe, Budget-Linie, Kennzahlen und das Tagebuch der letzten zwei Wochen.
struct WeekView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \KetoMeal.date, order: .reverse) private var meals: [KetoMeal]
    @State private var editMeal: KetoMeal?

    let onScan: () -> Void

    private var budget: Double { planStore.budget }
    private var week: [DaySummary] { KetoStats.days(meals, budget: budget, count: 7) }
    private var logged: [DaySummary] { week.filter(\.hasMeals) }
    private var average: Double { logged.isEmpty ? 0 : logged.reduce(0.0) { $0 + $1.netCarbs } / Double(logged.count) }

    var body: some View {
        content
            .sheet(item: $editMeal) { ManualAddSheet(editing: $0) }
    }

    private var content: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if meals.isEmpty {
                        Card {
                            EmptyStateView(systemImage: "chart.bar.xaxis", title: T("week.empty.title"), message: T("week.empty.body"),
                                           actionTitle: T("today.scan"), action: onScan)
                        }
                    } else {
                        chartCard
                        stats
                        monthCard
                        diary
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(T("tab.week"))
            .toolbar {
                if !meals.isEmpty {
                    ToolbarItem(placement: .topBarTrailing) {
                        ShareLink(item: KetoExport.csv(meals: Array(meals.reversed())), preview: SharePreview(T("export.title"))) {
                            Image(systemName: "square.and.arrow.up")
                        }
                        .accessibilityLabel(T("export.title"))
                    }
                }
            }
        }
    }

    private var chartCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("week.average")).font(.caption).foregroundStyle(.secondary)
                        Text(Array(meals).containsEstimate ? T("unit.net.approx", average.whole) : T("unit.net", average.whole))
                            .font(theme.heading(.title))
                    }
                    Spacer()
                    lightCounts
                }
                Chart {
                    ForEach(week) { day in
                        BarMark(
                            x: .value("week.day", day.day, unit: .day),
                            y: .value(T("macro.netCarbs"), day.netCarbs)
                        )
                        .foregroundStyle(day.hasMeals ? day.light.color : Color.secondary.opacity(0.2))
                        // Tage mit Schätzungen heller: Höhe ist die Mitte der Spanne, kein genauer Wert.
                        .opacity(day.hasEstimate ? 0.55 : 1)
                        .cornerRadius(6)
                    }
                    RuleMark(y: .value(T("week.budget"), budget))
                        .foregroundStyle(Color.primary.opacity(0.6))
                        .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
                        .annotation(position: .top, alignment: .leading) {
                            Text(T("week.budgetValue", budget.whole)).font(.caption2).foregroundStyle(.secondary)
                        }
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day)) { _ in
                        AxisValueLabel(format: .dateTime.weekday(.narrow))
                    }
                }
                .frame(height: 200)
                if week.contains(where: \.hasEstimate) {
                    // Direkt unter den Balken erklären, was hell bedeutet.
                    HStack(spacing: 6) {
                        RoundedRectangle(cornerRadius: 3).fill(CarbLight.green.color.opacity(0.55)).frame(width: 14, height: 10)
                        Text(T("week.lightBars")).font(.caption).foregroundStyle(.secondary)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    private var lightCounts: some View {
        HStack(spacing: 8) {
            ForEach(CarbLight.allCases, id: \.self) { light in
                let count = logged.filter { $0.light == light }.count
                HStack(spacing: 3) {
                    Circle().fill(light.color).frame(width: 10, height: 10)
                    Text("\(count)").font(.subheadline.weight(.bold).monospacedDigit())
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("\(light.title): \(count)")
            }
        }
    }

    private var stats: some View {
        let streak = KetoStats.greenStreak(meals, budget: budget)
        let saved = meals.reduce(0.0) { $0 + $1.carbsSaved }
        return HStack(spacing: 10) {
            StatTile(value: "\(streak)", label: T("week.streak"), systemImage: "flame.fill")
            StatTile(value: "\(logged.filter { $0.light == .green }.count)/7", label: T("week.greenDays"), systemImage: "checkmark.circle.fill")
            StatTile(value: "\(saved.whole) g", label: T("week.saved"), systemImage: "arrow.triangle.swap")
        }
    }

    private var diary: some View {
        let calendar = Calendar.current
        let cutoff = calendar.date(byAdding: .day, value: -13, to: calendar.startOfDay(for: .now)) ?? .distantPast
        let recent = meals.filter { $0.date >= cutoff }
        let days = Dictionary(grouping: recent) { calendar.startOfDay(for: $0.date) }
            .sorted { $0.key > $1.key }
        return VStack(alignment: .leading, spacing: 12) {
            SectionHeader(T("week.diary"))
            ForEach(days, id: \.key) { day, list in
                let carbs = list.reduce(0.0) { $0 + $1.netCarbs }
                let light = CarbLight.forDay(netCarbs: carbs, budget: budget)
                Card {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Circle().fill(light.color).frame(width: 10, height: 10)
                            Text(day.formatted(.dateTime.weekday(.wide).day().month()))
                                .font(theme.font(.subheadline, weight: .bold))
                            Spacer()
                            Text(T("week.dayTotal", carbs.whole, budget.whole))
                                .font(.footnote.monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                        ForEach(list.sorted { $0.date < $1.date }) { meal in
                            MealRow(meal: meal, budget: budget)
                                .contextMenu {
                                    Button { repeatMeal(meal) } label: {
                                        Label(T("meal.repeat"), systemImage: "arrow.counterclockwise")
                                    }
                                    Button { editMeal = meal } label: {
                                        Label(T("meal.edit"), systemImage: "pencil")
                                    }
                                    Button(role: .destructive) { delete(meal) } label: {
                                        Label(T("common.delete"), systemImage: "trash")
                                    }
                                }
                        }
                    }
                }
            }
        }
    }

    private func repeatMeal(_ meal: KetoMeal) {
        context.insert(meal.repeated())
        try? context.save()
        Haptics.success()
        Achievements.evaluate(context: context, badges: badges, budget: budget)
    }

    private func delete(_ meal: KetoMeal) {
        context.delete(meal)
        try? context.save()
        Achievements.evaluate(context: context, badges: badges, budget: budget)
    }

    // MARK: 30 Tage als Kalender-Raster (Ampelfarbe je Tag)

    private var month: [DaySummary] { KetoStats.days(Array(meals), budget: budget, count: 35) }

    private var monthCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("month.title")).font(theme.heading(.headline))
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 7), spacing: 6) {
                    ForEach(month, id: \.day) { day in
                        VStack(spacing: 2) {
                            Text(day.day.formatted(.dateTime.day()))
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(day.hasMeals ? Color.white : Color.secondary)
                        }
                        .frame(maxWidth: .infinity, minHeight: 32)
                        .background(day.hasMeals ? day.light.color : Color.secondary.opacity(0.12),
                                    in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(day.hasMeals
                            ? T("month.day.a11y", day.day.formatted(date: .abbreviated, time: .omitted), day.netCarbs.whole, day.light.title)
                            : T("month.empty.a11y", day.day.formatted(date: .abbreviated, time: .omitted)))
                    }
                }
                Text(T("month.caption")).font(.caption).foregroundStyle(.secondary)
                if Array(meals).containsEstimate {
                    Text(T("week.estimateNote")).font(.caption).foregroundStyle(.secondary)
                }
            }
        }
    }
}
