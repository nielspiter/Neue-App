import SwiftUI
import SwiftData
import PhotoCore

/// Start: nächster Check-in, Trainings-Fokus der Woche, Trainingseinheiten abhaken.
struct HomeView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query(sort: \CheckIn.date, order: .reverse) private var checkIns: [CheckIn]
    @Query(sort: \Workout.date, order: .reverse) private var workouts: [Workout]

    let onCheckIn: () -> Void
    let onCompare: () -> Void

    @State private var justLogged = false

    private var plan: BodyPlan? { planStore.plan }
    private var latest: CheckIn? { checkIns.first }
    private var weekCount: Int { workouts.inWeek(of: .now).count }
    private var weekGoal: Int { plan?.trainingDays ?? 3 }

    /// Fokus aus dem letzten Check-in, sonst die Wünsche aus dem Fragebogen.
    private var focus: [FocusArea] {
        if let areas = latest?.analysis?.focus, !areas.isEmpty { return Array(areas.prefix(3)) }
        return (plan?.focusWish ?? []).prefix(3).map { FocusArea(region: $0, why: "", exercises: []) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    checkInCard
                    if let plan, let latest, plan.needsCare(bodyFat: latest.bodyFat) || (latest.analysis?.wellbeingFlag ?? false) {
                        CareCard(text: T("care.home"))
                    } else if let plan, plan.wellbeingCaution, checkIns.isEmpty {
                        CareCard(text: T("care.onboarding"))
                    }
                    trainingCard
                    if !focus.isEmpty {
                        SectionHeader(T("home.focus"), trailing: latest == nil ? T("home.focus.wish") : latest?.date.shortDay)
                        ForEach(Array(focus.enumerated()), id: \.offset) { index, area in
                            FocusCard(focus: area, index: index + 1)
                        }
                    }
                    if checkIns.count >= 2 {
                        compareTeaser
                    }
                    MedicalDisclaimer().padding(.top, 4)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 100)
            }
            .screenBackground()
            .navigationTitle(T("tab.home"))
        }
    }

    private var header: some View {
        HStack {
            Text(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide)))
                .font(theme.font(.subheadline, weight: .medium))
                .foregroundStyle(.secondary)
            Spacer()
            if !core.purchases.hasAccess {
                InfoPill(T("home.free", core.gate.freeScansLeft), systemImage: "figure.stand", tint: .secondary)
            }
        }
    }

    /// Großer Countdown bis zum nächsten Check-in.
    private var checkInCard: some View {
        let next = plan?.nextCheckIn(after: latest?.date) ?? .now
        let days = CheckInMath.daysUntil(next)
        let rhythmDays = Double((plan?.rhythmWeeks ?? 2) * 7)
        let progress = latest == nil ? 1 : min(max(1 - Double(days) / rhythmDays, 0.03), 1)
        let due = latest == nil || days <= 0

        return Card(padding: 20) {
            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 20) {
                    ZStack {
                        ProgressRing(progress: progress, lineWidth: 12)
                        if due {
                            Image(systemName: "camera.fill").font(.title.weight(.bold)).foregroundStyle(theme.gradient)
                        } else {
                            VStack(spacing: 0) {
                                Text("\(days)").font(.system(size: 38, weight: .heavy, design: theme.fontDesign)).monospacedDigit()
                                Text(days == 1 ? T("home.day") : T("home.days")).font(.caption2).foregroundStyle(.secondary)
                            }
                        }
                    }
                    .frame(width: 112, height: 112)

                    VStack(alignment: .leading, spacing: 6) {
                        Text(T("home.next.label")).font(.caption.weight(.semibold)).foregroundStyle(theme.accent)
                        Text(latest == nil ? T("home.first.title") : due ? T("home.due.title") : T("home.wait.title"))
                            .font(theme.heading(.title3))
                        Text(latest == nil ? T("home.first.d") : due ? T("home.due.d") : T("home.wait.d", next.formatted(.dateTime.weekday(.wide).day().month(.wide))))
                            .font(theme.font(.subheadline))
                            .foregroundStyle(.secondary)
                    }
                }
                if due {
                    Button(action: onCheckIn) {
                        Label(latest == nil ? T("home.first.cta") : T("home.due.cta"), systemImage: "figure.stand")
                    }
                    .buttonStyle(.primary)
                }
                if let latest {
                    Divider()
                    HStack(spacing: 10) {
                        CheckInPhoto(data: latest.photo, cornerRadius: 10)
                            .frame(width: 44, height: 58)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("home.last", latest.date.shortDay)).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                            Text(plan?.hideBodyFat == true
                                 ? T("home.last.focus", latest.analysis?.focus.first.map { BodyRegion.title(for: $0.region) } ?? "–")
                                 : T("home.last.bf", latest.bodyFat.text))
                                .font(theme.font(.subheadline, weight: .bold))
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }
                        Spacer()
                        if !due {
                            Button(T("home.early"), action: onCheckIn)
                                .font(theme.font(.subheadline, weight: .semibold))
                        }
                    }
                }
            }
        }
    }

    /// Trainingseinheiten dieser Woche abhaken.
    private var trainingCard: some View {
        Card {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("home.week")).font(theme.heading(.headline))
                        Text(T("home.week.count", weekCount, weekGoal)).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    }
                    Spacer()
                    if weekCount >= weekGoal {
                        Image(systemName: "checkmark.seal.fill").font(.title2).foregroundStyle(theme.gradient)
                    }
                }
                HStack(spacing: 8) {
                    ForEach(0..<max(weekGoal, weekCount), id: \.self) { index in
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(index < weekCount ? AnyShapeStyle(theme.gradient) : AnyShapeStyle(Color.secondary.opacity(0.15)))
                            .frame(height: 12)
                    }
                }
                .accessibilityHidden(true)
                Button {
                    logWorkout()
                } label: {
                    Label(justLogged ? T("home.logged") : T("home.log"), systemImage: justLogged ? "checkmark" : "plus")
                }
                .buttonStyle(.secondary)
                .disabled(justLogged)
            }
        }
    }

    private var compareTeaser: some View {
        Button(action: onCompare) {
            Card(padding: 14) {
                HStack(spacing: 12) {
                    if let first = checkIns.last, let last = checkIns.first {
                        HStack(spacing: 4) {
                            CheckInPhoto(data: first.photo, cornerRadius: 10).frame(width: 40, height: 54)
                            CheckInPhoto(data: last.photo, cornerRadius: 10).frame(width: 40, height: 54)
                        }
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("home.compare")).font(theme.heading(.subheadline))
                        Text(T("home.compare.d", checkIns.count)).font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right").foregroundStyle(.secondary)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private func logWorkout() {
        context.insert(Workout(focus: focus.map(\.region)))
        try? context.save()
        Haptics.success()
        let reachedNow = weekCount + 1 == weekGoal
        withAnimation(.spring) { justLogged = true }
        if reachedNow { core.notePositiveMoment() }
        Achievements.evaluate(context: context, badges: badges, plan: plan)
        Task {
            try? await Task.sleep(nanoseconds: 2_500_000_000)
            withAnimation { justLogged = false }
        }
    }
}
