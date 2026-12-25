import SwiftUI
import PhotoCore

/// "Dein Keto-Plan" nach dem Fragebogen: Tagesbudget groß, dann Ziele und Hinweise.
struct KetoPlanView: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    let onContinue: () -> Void

    @State private var appeared = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Plan aus dem Fragebogen; falls noch keiner gespeichert ist, aus den gespeicherten Antworten berechnen.
                if let plan = planStore.plan ?? Optional(KetoPlan.make(from: OnboardingStore.load())) {
                    Text(T("plan.title"))
                        .font(theme.heading(.title))
                        .multilineTextAlignment(.center)
                        .padding(.top, 28)
                    budgetHero(plan)
                    lightExplainer(plan)
                    targets(plan)
                    PlanCautions(plan: plan)
                    firstDays
                    MedicalDisclaimer(text: T("disclaimer"))
                }
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 24)
        }
        .screenBackground()
        .safeAreaInset(edge: .bottom) {
            Button(T("plan.start"), action: onContinue)
                .buttonStyle(.primary)
                .padding(.horizontal, 22)
                .padding(.vertical, 10)
                .background(.bar)
        }
        .onAppear { withAnimation(.spring(response: 0.7, dampingFraction: 0.75).delay(0.2)) { appeared = true } }
    }

    private func budgetHero(_ plan: KetoPlan) -> some View {
        VStack(spacing: 6) {
            Text(T("plan.budget.label")).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                CountUp(plan.netCarbBudget, font: .system(size: 88, weight: .heavy, design: theme.fontDesign))
                    .foregroundStyle(theme.gradient)
                Text("g").font(theme.heading(.title)).foregroundStyle(.secondary)
            }
            Text(T("plan.style.\(plan.style.rawValue)")).font(theme.font(.headline, weight: .bold))
            Text(T("plan.budget.sub")).font(theme.font(.footnote)).foregroundStyle(.secondary).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .scaleEffect(appeared ? 1 : 0.9)
        .opacity(appeared ? 1 : 0)
    }

    private func lightExplainer(_ plan: KetoPlan) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(T("plan.light.title")).font(theme.heading(.headline))
                    Spacer()
                    TrafficLight(light: .green, lampSize: 16)
                }
                lightRow(.green, T("plan.light.green", plan.netCarbBudget.whole))
                lightRow(.yellow, T("plan.light.yellow", (plan.netCarbBudget * 1.5).whole))
                lightRow(.red, T("plan.light.red", (plan.netCarbBudget * 1.5).whole))
            }
        }
    }

    private func lightRow(_ light: CarbLight, _ text: String) -> some View {
        HStack(spacing: 10) {
            Circle().fill(light.color).frame(width: 12, height: 12)
            Text(text).font(theme.font(.subheadline))
        }
    }

    private func targets(_ plan: KetoPlan) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("plan.targets.title")).font(theme.font(.subheadline, weight: .semibold)).foregroundStyle(.secondary)
            HStack(spacing: 10) {
                StatTile(value: "≈\(Self.rounded(plan.proteinTarget, to: 5).whole) g", label: T("macro.protein"), systemImage: "bolt.fill")
                StatTile(value: "≈\(Self.rounded(plan.fatTarget, to: 10).whole) g", label: T("macro.fat"), systemImage: "drop.fill")
                if plan.showsCalories {
                    StatTile(value: "≈" + Self.rounded(plan.kcalTarget, to: 50).whole, label: T("macro.kcal"), systemImage: "flame.fill")
                }
            }
            Text(T("plan.targets.source", plan.hasDeficit && plan.showsCalories ? T("plan.targets.deficit") : ""))
                .font(theme.font(.caption)).foregroundStyle(.secondary)
        }
    }

    /// Richtwerte grob runden, damit sie nicht genauer wirken, als sie sind.
    static func rounded(_ value: Double, to step: Double) -> Double { (value / step).rounded() * step }

    private var firstDays: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Label(T("plan.first.title"), systemImage: "calendar.badge.clock")
                    .font(theme.heading(.headline))
                Text(T("plan.first.1")).font(theme.font(.subheadline))
                Text(T("plan.first.2")).font(theme.font(.subheadline))
                Text(T("plan.first.3")).font(theme.font(.subheadline))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
