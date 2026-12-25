import SwiftUI
import StoreKit
import PhotoCore

/// "Dein 12-Wochen-Plan": Rhythmus, Check-in-Termine, Training, Eiweiß, Schutz-Hinweis.
struct PlanRevealView: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    let onContinue: () -> Void

    @State private var building = true
    @State private var buildProgress: Double = 0.05

    var body: some View {
        Group {
            if building {
                buildingView
            } else if let plan = planStore.plan {
                reveal(plan)
            } else {
                ProgressView()
            }
        }
        .screenBackground()
        .task {
            ScreenshotSupport.seedIfRequested(context: context, planStore: planStore, badges: badges)
            withAnimation(.easeInOut(duration: 2.0)) { buildProgress = 1 }
            try? await Task.sleep(nanoseconds: 2_200_000_000)
            withAnimation(.spring(response: 0.6, dampingFraction: 0.85)) { building = false }
            Haptics.success()
        }
    }

    private var buildingView: some View {
        VStack(spacing: 22) {
            ZStack {
                ProgressRing(progress: buildProgress, lineWidth: 10)
                Image(systemName: "figure.stand").font(.system(size: 40, weight: .bold)).foregroundStyle(theme.gradient)
            }
            .frame(width: 120, height: 120)
            Text(T("plan.building")).font(theme.heading(.title3))
            VStack(alignment: .leading, spacing: 10) {
                ForEach([T("plan.building.1"), T("plan.building.2"), T("plan.building.3")], id: \.self) { line in
                    Label(line, systemImage: "checkmark.circle.fill")
                        .foregroundStyle(.secondary)
                        .font(theme.font(.subheadline))
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func reveal(_ plan: BodyPlan) -> some View {
        ScrollView {
            VStack(spacing: 18) {
                VStack(spacing: 8) {
                    Text(T("plan.title")).font(theme.heading(.largeTitle)).multilineTextAlignment(.center)
                    Text(T("plan.subtitle", plan.goal.title, plan.blockEnd.formatted(.dateTime.day().month(.wide))))
                        .font(theme.font(.title3))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 28)

                HStack(spacing: 10) {
                    StatTile(value: T("plan.rhythm.value", plan.rhythmWeeks), label: T("plan.rhythm"), systemImage: "calendar.badge.checkmark")
                    StatTile(value: "\(plan.trainingDays)×", label: T("plan.training"), systemImage: "dumbbell.fill")
                    StatTile(value: "\(plan.checkInDates.count)", label: T("plan.checkins"), systemImage: "figure.stand")
                }

                Card {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(T("plan.how")).font(theme.heading(.headline))
                        step("1.circle.fill", T("plan.how.1"))
                        step("2.circle.fill", T("plan.how.2"))
                        step("3.circle.fill", T("plan.how.3"))
                    }
                }

                if !plan.focusWish.isEmpty {
                    Card {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(T("plan.focus")).font(theme.heading(.headline))
                            FlowLayout(spacing: 8) {
                                ForEach(plan.focusWish, id: \.self) { Chip(BodyRegion.title(for: $0), systemImage: BodyRegion.symbol(for: $0)) }
                            }
                        }
                    }
                }

                Card {
                    HStack(alignment: .top, spacing: 12) {
                        Image(systemName: "fork.knife")
                            .foregroundStyle(theme.onAccent)
                            .frame(width: 36, height: 36)
                            .background(theme.gradient, in: Circle())
                        VStack(alignment: .leading, spacing: 4) {
                            Text(T("plan.protein", plan.proteinLow.whole, plan.proteinHigh.whole)).font(theme.font(.subheadline, weight: .semibold))
                            Text(T("plan.protein.d")).font(theme.font(.caption)).foregroundStyle(.secondary)
                        }
                    }
                }

                if plan.lowBMI {
                    CareCard(text: T("care.lowBMI"))
                } else if plan.wellbeingCaution {
                    CareCard(text: T("care.onboarding"))
                }
                if plan.goal == .defined {
                    Text(T("plan.defined.note")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                }
                MedicalDisclaimer()
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 8) {
                Button(T("plan.cta"), action: onContinue)
                    .buttonStyle(.primary)
                // Preis vor dem ersten Foto nennen (Soll V1, Messlatte A2).
                if !core.purchases.hasAccess {
                    Text(priceLine)
                        .font(theme.font(.caption))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
                .padding(.horizontal, 22)
                .padding(.vertical, 10)
                .background(.bar)
        }
    }

    private var priceLine: String {
        let free = core.gate.freeScans
        if let yearly = core.purchases.yearly {
            return T("plan.price", free, yearly.displayPrice)
        }
        return T("plan.price.unknown", free)
    }

    private func step(_ icon: String, _ text: String) -> some View {
        Label {
            Text(text).font(theme.font(.subheadline))
        } icon: {
            Image(systemName: icon).foregroundStyle(theme.accent)
        }
    }
}
