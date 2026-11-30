import SwiftUI
import SwiftData
import PhotoCore

/// Kurzer Stand von Phase und Sperre für Zeilen („Halten · gesperrt“).
enum GoalModeText {
    static func short(_ plan: GainPlan?) -> String? {
        switch GoalModes.status(plan) {
        case .none: return nil
        case .locked: return T("g29.status.locked")
        case .maintaining: return T("g29.status.maintain")
        case .maintainingLocked: return T("g29.status.both")
        }
    }
}

/// Im Wochen-Abgleich ganz oben, solange gesperrt oder beim Halten: deutlich sichtbar, ohne Farbe als Alarm.
struct GoalModeBadge: View {
    let plan: GainPlan?

    var body: some View {
        let status = GoalModes.status(plan)
        if status != .none {
            Label(status == .maintaining ? T("g29.badge.maintain")
                  : status == .locked ? T("g29.badge.locked") : T("g29.badge.both"),
                  systemImage: status == .maintaining ? "equal.circle" : "lock.fill")
                .font(.footnote.weight(.semibold))
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.secondary.opacity(0.12), in: Capsule())
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// „Halten und Sperre“ (G-29): weiter zunehmen oder das Gewicht halten, und ob der Wochen-Abgleich die Ziele ändern darf.
/// Die Pause des Abgleichs steht daneben in den Abgleich-Einstellungen.
struct GoalModeView: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \WeightEntry.date) private var weights: [WeightEntry]
    @Query(sort: \Meal.date) private var meals: [Meal]

    private func currentKg(_ plan: GainPlan) -> Double {
        WeightTrend.smooth(weights.map { (date: $0.date, kg: $0.kg) }).last?.kg ?? plan.startWeight
    }

    /// Mitte des geschätzten Verbrauchs (Waage und Tagebuch, sonst Formel).
    private func expenditureMid(_ plan: GainPlan) -> Double? {
        let intake = IntakeDay.make(meals: meals, incompleteDays: DayCompleteness.incompleteDays(DayCompleteness.load()))
        return Expenditure.estimate(intake: intake, weights: weights.map { (date: $0.date, kg: $0.kg) }, plan: plan,
                                    settings: .load())?.mid
    }

    var body: some View {
        ScrollView {
            if let plan = planStore.plan {
                VStack(alignment: .leading, spacing: 16) {
                    PurposeHeader(text: T("g29.purpose"))
                    if Protection.showsSafetyNote(plan: plan) { GoalSafetyCard(plan: plan) }
                    phaseCard(plan)
                    lockCard(plan)
                    Card {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(T("g29.pause.title")).font(theme.font(.headline, weight: .semibold))
                            Text(T("g29.pause.d")).font(.footnote).foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                            NavigationLink(T("gx.check.title")) { GoalFineTuneView(focus: .check) }
                                .font(.subheadline.weight(.semibold))
                                .tint(theme.accent)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle(T("g29.title"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func phaseCard(_ plan: GainPlan) -> some View {
        let calm = Protection(plan: plan).isActive
        let maintenance = GoalModes.maintenanceKcal(plan: plan, currentKg: currentKg(plan), expenditureMid: expenditureMid(plan))
        return Card {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("g29.phase.title")).font(theme.font(.headline, weight: .semibold))
                Text(plan.isMaintaining ? T("g29.phase.now.maintain") : T("g29.phase.now.gain"))
                    .font(.subheadline)
                    .fixedSize(horizontal: false, vertical: true)
                if !Protection.allowsMaintainPhase(plan: plan) && !plan.isMaintaining {
                    Text(T("g29.phase.protected")).font(.footnote).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                } else if plan.isMaintaining {
                    Text(T("g29.phase.resume.d")).font(.footnote).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(T("g29.phase.resume")) {
                        planStore.plan = GoalModes.resumeGaining(plan)
                        Haptics.success()
                    }
                    .buttonStyle(.bordered)
                    .tint(theme.accent)
                } else {
                    if GoalModes.adjustsKcal(plan) && !calm {
                        LabeledContent(T("g29.phase.preview"),
                                       value: T("gx.goal.kcal.value", plan.kcalTarget.whole, maintenance.whole))
                            .monospacedDigit()
                    }
                    Text(plan.style == .manual ? T("g29.phase.maintain.manual") : T("g29.phase.maintain.d"))
                        .font(.footnote).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(T("g29.phase.maintain")) {
                        planStore.plan = GoalModes.startMaintaining(plan, maintenanceKcal: maintenance)
                        Haptics.success()
                    }
                    .buttonStyle(.bordered)
                    .tint(theme.accent)
                }
            }
        }
    }

    private func lockCard(_ plan: GainPlan) -> some View {
        Card {
            VStack(alignment: .leading, spacing: 8) {
                Toggle(isOn: Binding(
                    get: { plan.isGoalLocked },
                    set: { on in
                        guard let current = planStore.plan else { return }
                        planStore.plan = GoalModes.setLocked(on, current)
                        Haptics.tick()
                    }
                )) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("g29.lock"))
                        Text(T("g29.lock.d")).font(.footnote).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .tint(theme.accent)
                if plan.isGoalLocked, let since = plan.goalLockedSince {
                    Text(T("g29.lock.since", since.formatted(.dateTime.day().month(.wide).year())))
                        .font(.footnote).foregroundStyle(.secondary)
                }
            }
        }
    }
}
