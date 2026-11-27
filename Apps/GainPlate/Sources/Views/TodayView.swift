import SwiftUI
import SwiftData
import PhotoCore

/// Start: Tagesziel, nächster Schritt, heutige Mahlzeiten.
struct TodayView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Environment(CoreServices.self) private var core
    @Query(sort: \Meal.date, order: .reverse) private var meals: [Meal]

    let onScan: () -> Void
    let onQuickAdd: () -> Void

    private var todayMeals: [Meal] { meals.on(.now) }
    private var totals: Nutrients { todayMeals.totals }
    private var kcalTarget: Double { planStore.plan?.kcalTarget ?? 2500 }
    private var proteinTarget: Double { planStore.plan?.proteinTarget ?? 120 }
    private var streak: Int { Streaks.compute(dates: meals.map(\.date)).current }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    goalCard
                    nextStepCard
                    mealsSection
                    MedicalDisclaimer().padding(.top, 8)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
            .background(Color.screenBackground)
            .navigationTitle(T("tab.today"))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: onQuickAdd) {
                        Image(systemName: "plus.circle.fill").font(.title3)
                    }
                    .accessibilityLabel(T("quick.title"))
                }
            }
        }
    }

    private var header: some View {
        HStack {
            Text(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                .font(theme.font(.subheadline, weight: .medium))
                .foregroundStyle(.secondary)
            Spacer()
            if streak > 0 {
                InfoPill(T("today.streak", streak), systemImage: "flame.fill", tint: theme.accent)
            }
            if !core.purchases.hasAccess {
                InfoPill(T("today.free", core.gate.freeScansLeft), systemImage: "camera", tint: .secondary)
            }
        }
    }

    private var goalCard: some View {
        Card(padding: 20) {
            HStack(spacing: 22) {
                ZStack {
                    ProgressRing(progress: totals.kcal / kcalTarget, lineWidth: 16)
                    ProgressRing(progress: totals.protein / proteinTarget, lineWidth: 9, color: theme.accentSecondary.opacity(0.9))
                        .padding(24)
                    VStack(spacing: 0) {
                        Text(max(kcalTarget - totals.kcal, 0).whole)
                            .font(theme.font(.title2, weight: .bold))
                            .monospacedDigit()
                            .contentTransition(.numericText())
                        Text(T("today.kcalLeft")).font(.caption2).foregroundStyle(.secondary)
                    }
                }
                .frame(width: 138, height: 138)

                VStack(alignment: .leading, spacing: 12) {
                    macroRow(T("macro.kcal"), value: totals.kcal, target: kcalTarget, unit: "", color: theme.accent)
                    macroRow(T("macro.protein"), value: totals.protein, target: proteinTarget, unit: "g", color: theme.accentSecondary)
                    if let plan = planStore.plan {
                        macroRow(T("macro.carbs"), value: totals.carbs, target: plan.carbsTarget, unit: "g", color: .blue.opacity(0.7))
                        macroRow(T("macro.fat"), value: totals.fat, target: plan.fatTarget, unit: "g", color: .purple.opacity(0.7))
                    }
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func macroRow(_ title: String, value: Double, target: Double, unit: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title).font(theme.font(.caption, weight: .semibold))
                Spacer()
                Text("\(value.whole)/\(target.whole)\(unit)")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            ProgressView(value: min(value / max(target, 1), 1)).tint(color)
        }
    }

    /// Der Nutzer soll immer wissen, was als Nächstes kommt.
    private var nextStepCard: some View {
        let remaining = kcalTarget - totals.kcal
        let (title, detail, icon): (String, String, String) = {
            let hour = Calendar.current.component(.hour, from: .now)
            if todayMeals.isEmpty {
                return (hour < 11 ? T("next.breakfast") : T("next.firstMeal"), T("next.firstMeal.d"), "sunrise.fill")
            }
            if remaining <= 0 {
                return (T("next.done"), T("next.done.d"), "checkmark.seal.fill")
            }
            if totals.protein < proteinTarget * 0.6 && hour >= 15 {
                return (T("next.protein", Int(proteinTarget - totals.protein)), T("next.protein.d"), "bolt.fill")
            }
            return (T("next.remaining", Int(remaining)), T("next.remaining.d"), "fork.knife")
        }()
        return Card {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 12) {
                    Image(systemName: icon)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(theme.onAccent)
                        .frame(width: 44, height: 44)
                        .background(theme.gradient, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("next.label")).font(.caption.weight(.semibold)).foregroundStyle(theme.accent)
                        Text(title).font(theme.font(.headline, weight: .bold))
                    }
                }
                Text(detail).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                if remaining > 0 {
                    Button(action: onScan) {
                        Label(T("next.scan"), systemImage: "camera.fill")
                    }
                    .buttonStyle(.primary)
                }
            }
        }
    }

    private var mealsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("today.meals"), trailing: todayMeals.isEmpty ? nil : T("today.mealsCount", todayMeals.count))
            if todayMeals.isEmpty {
                Card {
                    EmptyStateView(systemImage: "camera.viewfinder", title: T("today.empty.title"), message: T("today.empty.body"))
                }
            } else {
                ForEach(todayMeals) { meal in
                    NavigationLink {
                        MealDetailView(meal: meal)
                    } label: {
                        MealRow(meal: meal)
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button(role: .destructive) {
                            context.delete(meal)
                        } label: {
                            Label(T("common.delete"), systemImage: "trash")
                        }
                    }
                }
            }
        }
    }
}

/// Zeile einer Mahlzeit mit Vorschaubild.
struct MealRow: View {
    @Environment(\.theme) private var theme
    let meal: Meal

    var body: some View {
        Card(padding: 12) {
            HStack(spacing: 14) {
                MealThumb(data: meal.photo)
                VStack(alignment: .leading, spacing: 4) {
                    Text(meal.name).font(theme.font(.headline, weight: .semibold)).lineLimit(1)
                    Text(meal.date.formatted(date: .omitted, time: .shortened))
                        .font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(meal.kcal.whole) kcal").font(theme.font(.subheadline, weight: .bold)).monospacedDigit()
                    Text("\(meal.protein.whole) g \(T("macro.proteinShort"))").font(.caption).foregroundStyle(theme.accent).monospacedDigit()
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}

struct MealThumb: View {
    @Environment(\.theme) private var theme
    let data: Data?
    var size: CGFloat = 54

    var body: some View {
        Group {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                ZStack {
                    theme.accent.opacity(0.12)
                    Image(systemName: "fork.knife").foregroundStyle(theme.accent)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
