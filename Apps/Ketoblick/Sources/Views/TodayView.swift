import SwiftUI
import SwiftData
import PhotoCore

/// Start: Ampel des Tages, was vom Budget noch übrig ist, und was heute gegessen wurde.
struct TodayView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Query(sort: \KetoMeal.date) private var meals: [KetoMeal]

    let onScan: () -> Void
    let onManual: () -> Void
    let onDescribe: () -> Void

    private var today: [KetoMeal] { meals.on(.now) }
    private var totals: KetoMacros { today.totals }
    private var budget: Double { planStore.budget }
    private var light: CarbLight { CarbLight.forDay(netCarbs: totals.netCarbs, budget: budget) }
    private var remaining: Double { budget - totals.netCarbs }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    lightCard
                    macroRow
                    if let plan = planStore.plan, plan.hasCaution {
                        PlanCautions(plan: plan)
                    }
                    mealsSection
                    Text(T("today.measureHint"))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 8)
                    MedicalDisclaimer(text: T("disclaimer"))
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .screenBackground()
            .navigationTitle(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide)))
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var lightCard: some View {
        Card(padding: 22) {
            VStack(spacing: 14) {
                TrafficLight(light: light, lampSize: 34)
                VStack(spacing: 2) {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(abs(remaining).whole)
                            .font(.system(size: 64, weight: .heavy, design: theme.fontDesign))
                            .monospacedDigit()
                            .contentTransition(.numericText(value: remaining))
                        Text("g").font(theme.heading(.title2)).foregroundStyle(.secondary)
                    }
                    Text(remaining >= 0 ? T("today.left", budget.whole) : T("today.over", budget.whole))
                        .font(theme.font(.subheadline, weight: .semibold))
                        .foregroundStyle(.secondary)
                }
                CarbBlocks(used: totals.netCarbs, budget: budget)
                HStack(spacing: 8) {
                    Image(systemName: light.symbol).foregroundStyle(light.color)
                    Text(light.title).font(theme.font(.subheadline, weight: .bold))
                }
                Text(light.detail).font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
                Button(action: onScan) {
                    Label(T("today.scan"), systemImage: "viewfinder")
                }
                .buttonStyle(.primary)
                Button(action: onDescribe) {
                    Label(T("today.describe"), systemImage: "text.bubble")
                }
                .buttonStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
        }
    }

    private var macroRow: some View {
        HStack(spacing: 10) {
            StatTile(value: "\(totals.protein.whole)/\((planStore.plan?.proteinTarget ?? 0).whole) g", label: T("macro.protein"), systemImage: "bolt.fill")
            StatTile(value: "\(totals.fat.whole)/\((planStore.plan?.fatTarget ?? 0).whole) g", label: T("macro.fat"), systemImage: "drop.fill")
            StatTile(value: "\(totals.fiber.whole) g", label: T("macro.fiber"), systemImage: "leaf.fill")
        }
    }

    @ViewBuilder
    private var mealsSection: some View {
        SectionHeader(T("today.meals"), trailing: today.isEmpty ? nil : T("unit.net", totals.netCarbs.whole))
        if today.isEmpty {
            Card {
                EmptyStateView(systemImage: "fork.knife.circle", title: T("today.empty.title"), message: T("today.empty.body"),
                               actionTitle: T("today.scan"), action: onScan)
            }
        } else {
            Card {
                VStack(spacing: 12) {
                    ForEach(Array(today.reversed())) { meal in
                        MealRow(meal: meal, budget: budget)
                            .contextMenu {
                                Button { repeatMeal(meal) } label: {
                                    Label(T("meal.repeat"), systemImage: "arrow.counterclockwise")
                                }
                                Button(role: .destructive) { delete(meal) } label: {
                                    Label(T("common.delete"), systemImage: "trash")
                                }
                            }
                        if meal.id != today.first?.id { Divider() }
                    }
                }
            }
        }
        if !today.isEmpty {
            Text(T("today.longpress")).font(.caption).foregroundStyle(.secondary)
        }
        Button(action: onManual) {
            Label(T("today.manual"), systemImage: "square.and.pencil")
        }
        .buttonStyle(.secondary)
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
}
