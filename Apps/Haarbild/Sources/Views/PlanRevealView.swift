import SwiftUI
import PhotoCore

/// "Dein Haar-Halbjahr": Termine, erwartete Skala, Routine aus dem Fragebogen, Hautarzt-Hinweis bei plötzlichem Ausfall.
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
            ScreenshotSupport.seedIfRequested(context: context, planStore: planStore, badges: badges)
            withAnimation(.easeInOut(duration: 1.8)) { buildProgress = 1 }
            try? await Task.sleep(nanoseconds: 2_000_000_000)
            withAnimation(.spring(response: 0.6, dampingFraction: 0.85)) { building = false }
            Haptics.success()
        }
    }

    private var buildingView: some View {
        VStack(spacing: 22) {
            ZStack {
                ProgressRing(progress: buildProgress, lineWidth: 8)
                Image(systemName: "camera.aperture").font(.system(size: 40, weight: .semibold)).foregroundStyle(theme.gradient)
            }
            .frame(width: 116, height: 116)
            Text(T("reveal.building")).font(theme.heading(.title3))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func reveal(_ plan: HairPlan) -> some View {
        ScrollView {
            VStack(spacing: 18) {
                VStack(spacing: 8) {
                    Text(T("reveal.title")).font(theme.heading(.largeTitle)).multilineTextAlignment(.center)
                    Text(T("reveal.sub", plan.blockEnd.formatted(.dateTime.month(.wide).year())))
                        .font(theme.font(.title3))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.top, 28)

                if plan.suggestsDoctor {
                    DoctorCard(text: T("doctor.sudden"))
                }

                // Zeitstrahl: alle Termine als Punkte.
                Card {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(T("reveal.dates", plan.checkDates.count, plan.rhythmWeeks)).font(theme.heading(.headline))
                        HStack(spacing: 0) {
                            ForEach(Array(plan.checkDates.enumerated()), id: \.offset) { index, date in
                                VStack(spacing: 6) {
                                    Circle()
                                        .fill(index == 0 ? AnyShapeStyle(theme.gradient) : AnyShapeStyle(theme.accent.opacity(0.25)))
                                        .frame(width: index == 0 ? 18 : 12, height: index == 0 ? 18 : 12)
                                    // Tag und Monat: zwei Termine im selben Monat sollen sich unterscheiden („2. Okt“, „30. Okt“).
                                    Text(date.formatted(.dateTime.day().month(.abbreviated)))
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                        .minimumScaleFactor(0.7)
                                }
                                .frame(maxWidth: .infinity)
                            }
                        }
                        .accessibilityHidden(true)
                        Text(T("reveal.dates.d")).font(theme.font(.caption)).foregroundStyle(.secondary)
                    }
                }

                Card {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(T("reveal.measure")).font(theme.heading(.headline))
                        step("1.circle.fill", T("reveal.measure.1"))
                        step("2.circle.fill", plan.expectedScale == .none ? T("reveal.measure.2.none") : T("reveal.measure.2", plan.expectedScale.title))
                        step("3.circle.fill", T("reveal.measure.3"))
                    }
                }

                Card {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(T("reveal.routine")).font(theme.heading(.headline))
                        ForEach(plan.routine) { item in
                            HStack(alignment: .top, spacing: 10) {
                                Image(systemName: "leaf.fill").foregroundStyle(theme.accentSecondary)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.title).font(theme.font(.subheadline, weight: .semibold))
                                    Text(item.isDaily ? T("care.daily") : T("care.perWeek", item.timesPerWeek))
                                        .font(.caption).foregroundStyle(.secondary)
                                }
                            }
                        }
                        Text(T("reveal.routine.d")).font(theme.font(.caption)).foregroundStyle(.secondary)
                    }
                }
                Label(T("reveal.price"), systemImage: "gift.fill")
                    .font(theme.font(.footnote))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                MedicalDisclaimer(text: T("disclaimer"))
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 24)
        }
        .safeAreaInset(edge: .bottom) {
            Button(T("reveal.cta"), action: onContinue)
                .buttonStyle(.primary)
                .padding(.horizontal, 22)
                .padding(.vertical, 10)
                .background(.bar)
        }
    }

    private func step(_ icon: String, _ text: String) -> some View {
        Label {
            Text(text).font(theme.font(.subheadline))
        } icon: {
            Image(systemName: icon).foregroundStyle(theme.accent)
        }
    }
}
