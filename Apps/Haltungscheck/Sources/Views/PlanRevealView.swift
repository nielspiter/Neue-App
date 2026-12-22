import SwiftUI
import SwiftData
import PhotoCore

/// "Dein 4-Wochen-Technikplan": Übungen, Wochenziel, Etappen, Aufbau-Hilfe, Schmerz-Hinweis.
struct PlanRevealView: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(\.modelContext) private var context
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
            ScreenshotSupport.seedIfRequested(context: context, planStore: planStore, badges: badges, freshPlan: true)
            withAnimation(.easeInOut(duration: 1.8)) { buildProgress = 1 }
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            withAnimation(.spring(response: 0.6, dampingFraction: 0.85)) { building = false }
            Haptics.success()
        }
    }

    private var buildingView: some View {
        VStack(alignment: .leading, spacing: 22) {
            Spacer()
            ZStack {
                ProgressRing(progress: buildProgress, lineWidth: 10)
                Image(systemName: "angle").font(.system(size: 38, weight: .bold)).foregroundStyle(Brand.accentText)
            }
            .frame(width: 110, height: 110)
            Text(T("plan.building")).font(Brand.heading(.title2))
            VStack(alignment: .leading, spacing: 10) {
                ForEach([T("plan.building.1"), T("plan.building.2"), T("plan.building.3")], id: \.self) { line in
                    Label(line, systemImage: "checkmark.circle.fill")
                        .foregroundStyle(.secondary)
                        .font(Brand.font(.subheadline))
                }
            }
            Spacer()
        }
        .padding(.horizontal, 28)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func reveal(_ plan: TechniquePlan) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(T("plan.title")).font(Brand.heading(.largeTitle))
                    Text(T("plan.subtitle", plan.experienceTitle, plan.blockEnd.formatted(.dateTime.day().month(.wide).locale(AppLanguage.locale))))
                        .font(Brand.font(.title3))
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 28)

                // Gleich der erste Schritt statt Zahlen-Kacheln (Urteil Runde 1, Plan-Seite).
                if let first = plan.exercises.first {
                    VStack(alignment: .leading, spacing: 10) {
                        Label(T("plan.first.step"), systemImage: "1.circle.fill")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(theme.onAccent.opacity(0.9))
                        Text(T("plan.first.title", first.title)).font(Brand.heading(.title2)).foregroundStyle(theme.onAccent)
                        Text(first.checkpoint).font(Brand.font(.subheadline)).foregroundStyle(theme.onAccent.opacity(0.9))
                        Text(T("plan.first.week", plan.weeklyDrillGoal)).font(Brand.font(.footnote)).foregroundStyle(theme.onAccent.opacity(0.85))
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(theme.accent, in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
                }

                Card {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(T("plan.yours")).font(Brand.heading(.headline))
                        FlowLayout(spacing: 8) {
                            ForEach(plan.exercises) { Chip($0.title, systemImage: $0.symbol) }
                        }
                    }
                }

                SectionHeader(T("plan.steps"))
                RoadmapView(steps: [
                    RoadmapStep(id: "1", title: T("road.1"), detail: T("road.1.d"), state: .current),
                    RoadmapStep(id: "2", title: T("road.2"), detail: T("road.2.d", plan.drillGoal), state: .upcoming),
                    RoadmapStep(id: "3", title: T("road.3"), detail: T("road.3.d"), state: .upcoming),
                    RoadmapStep(id: "4", title: T("road.4"), detail: T("road.4.d"), state: .upcoming),
                    RoadmapStep(id: "5", title: T("road.5"), detail: T("road.5.d"), state: .upcoming)
                ])

                SectionHeader(T("picker.setup"))
                Card { SetupGuide(exercise: plan.exercises.first) }

                if plan.painCaution {
                    PainCard(text: T("pain.onboarding"))
                }
                MedicalDisclaimer(text: T("disclaimer"))
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) {
            Button(T("plan.cta")) {
                // Nach dem Plan direkt die Aufnahme der ersten Übung öffnen.
                FirstCheck.pending = true
                onContinue()
            }
                .buttonStyle(.primary)
                .padding(.horizontal, 22)
                .padding(.vertical, 10)
                .background(.bar)
        }
    }
}

/// Merkt sich, dass nach dem Plan gleich die erste Aufnahme starten soll.
@MainActor
enum FirstCheck {
    static var pending = false
}
