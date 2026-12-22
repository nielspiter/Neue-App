import SwiftUI
import SwiftData
import PhotoCore

/// Start: Tage bis zum nächsten Check-in neben den eigenen Körperlinien, Trainingswoche, Schwerpunkte.
struct HomeView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query(sort: \CheckIn.date, order: .reverse) private var checkIns: [CheckIn]
    @Query(sort: \Workout.date, order: .reverse) private var workouts: [Workout]

    let onCheckIn: () -> Void
    let onCompare: () -> Void

    private var plan: BodyPlan? { planStore.plan }
    private var latest: CheckIn? { checkIns.first }
    private var assessed: CheckIn? { checkIns.first { $0.analysisData != nil } }
    private var week: [Workout] { workouts.inWeek(of: .now) }
    private var weekGoal: Int { plan?.trainingDays ?? 3 }
    private var next: Date { plan?.nextCheckIn(after: latest?.date) ?? .now }
    private var days: Int { CheckInMath.daysUntil(next) }
    private var isDue: Bool { latest == nil || days <= 0 }

    /// Fokus aus dem letzten Check-in, sonst die Wünsche aus dem Fragebogen.
    private var focus: [FocusArea] {
        if let areas = assessed?.analysis?.focus, !areas.isEmpty { return Array(areas.prefix(2)) }
        return (plan?.focusWish ?? []).prefix(2).map { FocusArea(region: $0, why: "", exercises: []) }
    }

    private var outlines: [BodyOutline] {
        Array(checkIns.compactMap(\.outline).filter { !$0.isCutOff }.prefix(5).reversed())
    }

    private var careText: String? {
        guard let plan else { return nil }
        if let assessed, plan.needsCare(bodyFat: assessed.bodyFat) || (assessed.analysis?.wellbeingFlag ?? false) { return T("care.home") }
        if plan.wellbeingCaution, checkIns.isEmpty { return T("care.onboarding") }
        return nil
    }

    var body: some View {
        FormPage(title: T("tab.home")) {
            top
            if isDue {
                Button(latest == nil ? T("home.first.cta") : T("home.due.cta"), action: onCheckIn).buttonStyle(.formMain)
            }
            if let careText { CareNote(text: careText) }
            training
            if !focus.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    FormHeading(T("home.focus"))
                    ForEach(focus) { FocusLine(focus: $0) }
                }
            }
            Text(T("home.disclaimer")).font(.footnote).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Countdown und Körperlinie

    @ViewBuilder
    private var top: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 16) {
                countdown
                contour
            }
        } else {
            HStack(alignment: .top, spacing: 12) {
                countdown.frame(maxWidth: .infinity, alignment: .leading)
                contour.frame(width: 140)
            }
        }
    }

    private var countdown: some View {
        VStack(alignment: .leading, spacing: 4) {
            if latest == nil {
                Text(T("home.first.title")).font(.wide(.title2)).foregroundStyle(Ink.text)
                Text(T("home.first.d")).font(.body).foregroundStyle(Ink.sub).padding(.top, 4)
            } else if isDue {
                Text(T("home.due.title")).font(.wide(.title2)).foregroundStyle(Ink.text)
                Text(T("home.due.d")).font(.body).foregroundStyle(Ink.sub).padding(.top, 4)
            } else {
                Text(T("home.wait.before")).font(.wide(.title3)).foregroundStyle(Ink.text)
                BigFigure("\(days)")
                Text(days == 1 ? T("home.day") : T("home.days")).font(.wide(.title3)).foregroundStyle(Ink.text)
                Text(T("home.wait.d", next.weekdayDay)).font(.subheadline).foregroundStyle(Ink.sub).padding(.top, 8)
                Button(T("home.early"), action: onCheckIn).buttonStyle(.formText)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .contain)
    }

    private var contour: some View {
        VStack(spacing: 6) {
            ContourStack(outlines: outlines).frame(height: 260)
            if outlines.isEmpty {
                Text(T("contour.empty")).font(.caption).foregroundStyle(Ink.sub).multilineTextAlignment(.center)
            } else if checkIns.count >= 2 {
                Button(T("home.compare"), action: onCompare)
                    .buttonStyle(.formText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: Training

    private var training: some View {
        FormSurface {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("home.week")).font(.wide(.title3)).foregroundStyle(Ink.text)
                    Text(T("home.week.count", week.count, weekGoal)).font(.subheadline).foregroundStyle(Ink.sub)
                }
                HStack(spacing: 6) {
                    ForEach(0..<max(weekGoal, week.count), id: \.self) { index in
                        Capsule().fill(index < week.count ? theme.accent : Ink.hair).frame(height: 6)
                    }
                }
                .accessibilityHidden(true)
                if isDue {
                    // Ein Hauptknopf je Bildschirm: Solange ein Check-in ansteht, ist das der Check-in.
                    Button(T("home.log"), action: logWorkout).buttonStyle(.formText)
                } else {
                    Button(T("home.log"), action: logWorkout).buttonStyle(.formMain)
                }
                if let last = week.first, Calendar.current.isDateInToday(last.date) {
                    Button(T("home.undo")) { undo(last) }.buttonStyle(.formQuiet)
                }
            }
        }
    }

    private func logWorkout() {
        let reachesGoal = week.count + 1 == weekGoal
        withAnimation {
            context.insert(Workout(focus: focus.map(\.region)))
            try? context.save()
        }
        Haptics.success()
        if reachesGoal { core.notePositiveMoment() }
        Achievements.evaluate(context: context, badges: badges, plan: plan)
    }

    private func undo(_ workout: Workout) {
        withAnimation {
            context.delete(workout)
            try? context.save()
        }
        Haptics.tick()
    }
}
