import SwiftUI
import SwiftData
import PhotoCore

/// Start: Tage bis zum nächsten Check-in, daneben die eigenen Körperlinien. Die Figur steht auf dem Maßband der 12 Wochen.
/// Darunter Strichliste der Trainingswoche und Schwerpunkte.
struct HomeView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(PlanStore.self) private var planStore
    @Environment(BadgeStore.self) private var badges
    @Environment(CoreServices.self) private var core
    @Query(sort: \CheckIn.date, order: .reverse) private var checkIns: [CheckIn]
    @Query(sort: \Workout.date, order: .reverse) private var workouts: [Workout]

    /// Heute; wechselt um Mitternacht und bei der Rückkehr in die App.
    let now: Date
    let onCheckIn: () -> Void
    let onCompare: () -> Void

    private var plan: BodyPlan? { planStore.plan }
    private var latest: CheckIn? { checkIns.first }
    private var assessed: CheckIn? { checkIns.first { $0.analysisData != nil } }
    private var week: [Workout] { workouts.inWeek(of: now) }
    private var weekGoal: Int { plan?.trainingDays ?? 3 }
    private var next: Date { plan?.nextCheckIn(after: latest?.date) ?? now }
    private var days: Int { CheckInMath.daysUntil(next, now: now) }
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
        if plan.lowBMI { return T("care.lowbmi") }
        if let assessed, plan.needsCare(bodyFat: assessed.bodyFat) || (assessed.analysis?.wellbeingFlag ?? false) { return T("care.home") }
        if plan.wellbeingCaution, checkIns.isEmpty { return T("care.onboarding") }
        return nil
    }

    var body: some View {
        FormPage(title: nil) {
            top
            weeks
            if isDue {
                Button(latest == nil ? T("home.first.cta") : T("home.due.cta"), action: onCheckIn).buttonStyle(.formMain)
            }
            if let careText { CareNote(text: careText) }
            training
            if !focus.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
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
                contour(height: 300)
            }
        } else {
            HStack(alignment: .bottom, spacing: 8) {
                countdown
                    .padding(.top, 18)
                    .padding(.bottom, 44)
                    .frame(maxWidth: .infinity, minHeight: Self.figureHeight, alignment: .topLeading)
                contour(height: Self.figureHeight).frame(width: Self.figureWidth)
            }
            // Die Füße stehen auf der Grundlinie des Maßbands darunter: Abstand der Seite, Rand der Figur, Höhe des Bands.
            .padding(.bottom, -20 - ContourShape.inset - WeekTape.baseline)
        }
    }

    private static let figureHeight: CGFloat = 420
    private static let figureWidth: CGFloat = 172

    private var countdown: some View {
        VStack(alignment: .leading, spacing: 4) {
            if latest == nil {
                title(T("home.first.title"))
                Text(T("home.first.d")).font(.subheadline).foregroundStyle(Ink.sub).padding(.top, 4)
            } else if isDue {
                title(T("home.due.title"))
                Text(T("home.due.d")).font(.subheadline).foregroundStyle(Ink.sub).padding(.top, 4)
            } else {
                title(T("home.wait.before"))
                BigFigure("\(days)", size: 120, isWide: false).padding(.vertical, -10)
                Text(days == 1 ? T("home.day") : T("home.days")).font(.title3.weight(.semibold)).foregroundStyle(Ink.text)
                Text(T("home.wait.d", next.weekdayDay)).font(.subheadline).foregroundStyle(Ink.sub).padding(.top, 8)
                Button(T("home.early"), action: onCheckIn).buttonStyle(.formText)
            }
            if checkIns.count >= 2 {
                Button(T("home.compare"), action: onCompare).buttonStyle(.formText)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .contain)
    }

    private func title(_ text: String) -> some View {
        Text(text).font(.title3.weight(.semibold)).foregroundStyle(Ink.text).accessibilityAddTraits(.isHeader)
    }

    private func contour(height: CGFloat) -> some View {
        ContourStack(outlines: outlines)
            .frame(height: height)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
    }

    // MARK: 12 Wochen

    @ViewBuilder
    private var weeks: some View {
        if let plan {
            VStack(alignment: .leading, spacing: 6) {
                WeekTape(plan: plan, done: plan.doneDates(checkIns: checkIns.map(\.date)), now: now, gap: typeSize.isAccessibilitySize ? nil : 0.64...0.87)
                if plan.isOver(now: now) {
                    Text(T("plan.over")).font(.subheadline).foregroundStyle(Ink.sub).fixedSize(horizontal: false, vertical: true)
                    if !isDue {
                        Button(T("plan.again")) { planStore.startNextBlock(now: now) }.buttonStyle(.formText)
                    }
                } else {
                    Text(outlines.isEmpty ? T("contour.empty") : T("week.of", min(plan.week(now: now), BodyPlan.blockWeeks), BodyPlan.blockWeeks))
                        .font(.footnote).foregroundStyle(Ink.sub)
                }
            }
        }
    }

    // MARK: Training

    private var training: some View {
        VStack(alignment: .leading, spacing: 14) {
            FormHeading(T("home.week"))
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 18) {
                    TallyMarks(done: week.count, goal: weekGoal)
                    weekCount.lineLimit(1)
                }
                VStack(alignment: .leading, spacing: 8) {
                    TallyMarks(done: week.count, goal: weekGoal)
                    weekCount
                }
            }
            if isDue {
                // Ein Hauptknopf je Bildschirm: Solange ein Check-in ansteht, ist das der Check-in.
                Button(T("home.log"), action: logWorkout).buttonStyle(.formText)
            } else {
                Button(T("home.log"), action: logWorkout).buttonStyle(.formMain)
            }
            if let last = week.first, Calendar.current.isDate(last.date, inSameDayAs: now) {
                Button(T("home.undo")) { undo(last) }.buttonStyle(.formQuiet)
            }
        }
    }

    private var weekCount: some View {
        Text(T("home.week.count", week.count, weekGoal)).font(.subheadline).foregroundStyle(Ink.sub)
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
