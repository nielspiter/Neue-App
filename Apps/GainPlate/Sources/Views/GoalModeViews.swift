import SwiftUI
import SwiftData
import PhotoCore

/// Kurzer Stand von Phase und Sperre für Zeilen („Halten · gesperrt“).
enum GoalModeText {
    static func short(_ plan: GainPlan?) -> String? {
        // Körperumbau rechnet wie Halten (gleicher Stand), heißt aber so, wie es gewählt wurde.
        if RecompGoal.isActive(plan) {
            return plan?.isGoalLocked == true ? T("recomp.status.locked") : T("recomp.status")
        }
        switch GoalModes.status(plan) {
        case .none: return nil
        case .locked: return T("g29.status.locked")
        case .maintaining: return T("g29.status.maintain")
        case .maintainingLocked: return T("g29.status.both")
        case .defining: return T("dec5.status.define")
        case .definingLocked: return T("dec5.status.defineLocked")
        case .losing: return T("all1.status.lose")
        case .losingLocked: return T("all1.status.loseLocked")
        }
    }
}

extension GoalModeText {
    /// Ruhiger Hinweis zum Halten bei Untergewicht (BMI unter `LoseRules.minBMI`): ärztlichen Rat suchen, ohne Zahlen.
    /// `nil`, wenn das Gewicht nicht im Bereich Untergewicht liegt oder Halten nicht zur Wahl steht.
    static func maintainUnderweightHint(plan: GainPlan, currentKg: Double) -> String? {
        guard plan.currentPhase == .gain || plan.isMaintaining else { return nil }
        let bmi: Double = GainPlan.bmi(weight: currentKg, heightCm: plan.heightCm)
        return bmi > 0 && bmi < LoseRules.minBMI ? T("g29.phase.maintain.underweight") : nil
    }
}

/// Im Wochen-Abgleich ganz oben, solange gesperrt oder beim Halten: deutlich sichtbar, ohne Farbe als Alarm.
struct GoalModeBadge: View {
    let plan: GainPlan?

    var body: some View {
        let status = GoalModes.status(plan)
        if status != .none {
            Label(badgeText(status), systemImage: badgeSymbol(status))
                .font(.footnote.weight(.semibold))
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.secondary.opacity(0.12), in: Capsule())
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func badgeText(_ status: GoalModes.Status) -> String {
        if status == .maintaining && RecompGoal.isActive(plan) { return T("recomp.badge") }
        switch status {
        case .maintaining: return T("g29.badge.maintain")
        case .locked: return T("g29.badge.locked")
        case .defining: return T("dec5.badge.define")
        case .definingLocked: return T("dec5.badge.defineLocked")
        case .losing: return T("all1.badge.lose")
        case .losingLocked: return T("all1.badge.loseLocked")
        default: return T("g29.badge.both")
        }
    }

    private func badgeSymbol(_ status: GoalModes.Status) -> String {
        switch status {
        case .maintaining: return "equal.circle"
        case .defining, .losing: return "arrow.down.right.circle"
        default: return "lock.fill"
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
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers
    /// Gesundheits-Abfrage vor dem Abnehmen (Auflage 5), einmalig.
    @AppStorage(LoseHealthCheck.storageKey) private var loseHealth: String = ""
    /// „Angabe ändern“ beim Abnehmen zeigt die Frage noch einmal; die alte Angabe gilt, bis eine neue da ist (N7).
    @State private var asksHealthAgain = false
    /// Gewählte Dauer für Definieren (Wochen).
    @State private var defineWeeks: Int = DefineRules.defaultWeeks

    private var gate: GateState {
        GateState(status: CareStatus.current(plan: planStore.plan), fewNumbersChosen: fewNumbers,
                  planLocked: planStore.plan?.isGoalLocked ?? false)
    }

    private func currentKg(_ plan: GainPlan) -> Double {
        WeightTrend.smooth(weights.map { (date: $0.date, kg: $0.kg) }).last?.kg ?? plan.startWeight
    }

    /// Phasenwechsel, wie er angezeigt und gespeichert wird: Der Schutz ändert das Tagesziel danach nicht mehr (N14).
    private func offered(_ next: GainPlan, from plan: GainPlan) -> GainPlan {
        TargetPriority.offered(next, from: plan, currentKg: TargetPriority.weightKg(
            plan: plan, weights: weights.map { (date: $0.date, kg: $0.kg) }))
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
                    PurposeHeader(text: T(LoseRules.offered || plan.isLosing ? "all1.g29.purpose" : "g29.purpose"))
                    if Protection.showsSafetyNote(plan: plan) { GoalSafetyCard(plan: plan) }
                    phaseCard(plan)
                    // Körperumbau (4.12.2026): wo Halten angeboten wird, unabhängig von der Abnehm-Freigabe.
                    if RecompGoal.offered(plan: plan) { recompCard(plan) }
                    // Definieren (Punkt 9): im Schutzfall weder sichtbar noch auslösbar (V3).
                    // Prüfer 4.12.2026: unter BMI 18,5 kein Defizit, also auch keine Karte. Dazu derselbe Schalter wie
                    // Abnehmen (`LoseRules.offered`, in `allowsDefinePhase`): ist er aus, keine Karte.
                    if plan.currentPhase == .gain && ProtectionGate.shows(.defineMode, gate)
                        && Protection.allowsDefinePhase(plan: plan, currentKg: currentKg(plan)) {
                        defineCard(plan)
                    }
                    // Abnehmen (3.12.2026): gleiche Sperre wie Definieren, dazu Ziel nie unter BMI 18,5.
                    if LoseRules.offered, plan.currentPhase == .gain || plan.isMaintaining,
                       ProtectionGate.shows(.defineMode, gate) {
                        loseCard(plan)
                    }
                    lockCard(plan)
                    Card(padding: GPSpace.outer) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(T("g29.pause.title")).font(theme.font(.headline, weight: .semibold))
                            Text(T("g29.pause.d")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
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
        return Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("g29.phase.title")).font(theme.font(.headline, weight: .semibold))
                Text(phaseNowText(plan))
                    .font(.subheadline)
                    .fixedSize(horizontal: false, vertical: true)
                if plan.isLosing {
                    // Abnehmen: jederzeit zurück zum Halten oder zum Aufbau, auch im Schutzfall.
                    Text(T("all1.lose.back.d")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    // Ärztlicher Rat, dauerhaft sichtbar (Auflage 5).
                    Label(T("all1.lose.doctor"), systemImage: "stethoscope")
                        .font(.footnote).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    kcalPreview(plan, after: offered(GoalModes.endLosing(plan, maintenanceKcal: maintenance), from: plan), calm: calm)
                    Button(T("all1.lose.hold")) {
                        planStore.plan = offered(GoalModes.endLosing(plan, maintenanceKcal: maintenance), from: plan)
                        Haptics.success()
                    }
                    .buttonStyle(.bordered)
                    .tint(Color.primary)
                } else if plan.isDefining {
                    // Klarer Weg zurück zum Aufbau, jederzeit (auch vor dem Ende).
                    Text(DefineRules.isOver(plan) ? T("dec5.define.over") : T("dec5.define.back.d"))
                        .font(.footnote).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    kcalPreview(plan, after: offered(GoalModes.endDefining(plan), from: plan), calm: calm)
                    Button(T("dec5.define.back")) {
                        planStore.plan = offered(GoalModes.endDefining(plan), from: plan)
                        Haptics.success()
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(theme.accent)
                } else if !Protection.allowsMaintainPhase(plan: plan) && !plan.isMaintaining {
                    Text(T("g29.phase.protected")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                } else if plan.isMaintaining {
                    if let hint = GoalModeText.maintainUnderweightHint(plan: plan, currentKg: currentKg(plan)) {
                        Label(hint, systemImage: "stethoscope")
                            .font(.footnote).foregroundStyle(Color.surfaceSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Text(T("g29.phase.resume.d")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    // N8: vorher sagen, welches Tagesziel danach gilt.
                    kcalPreview(plan, after: offered(GoalModes.resumeGaining(plan), from: plan), calm: calm)
                    Button(T("g29.phase.resume")) {
                        planStore.plan = offered(GoalModes.resumeGaining(plan), from: plan)
                        Haptics.success()
                    }
                    .buttonStyle(.bordered)
                    .tint(Color.primary)
                } else {
                    if let hint = GoalModeText.maintainUnderweightHint(plan: plan, currentKg: currentKg(plan)) {
                        Label(hint, systemImage: "stethoscope")
                            .font(.footnote).foregroundStyle(Color.surfaceSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    if GoalModes.adjustsKcal(plan) && !calm {
                        LabeledContent(T("g29.phase.preview"),
                                       value: T("gx.goal.kcal.value", plan.kcalTarget.whole, offered(
                                        GoalModes.startMaintaining(plan, maintenanceKcal: maintenance), from: plan).kcalTarget.whole))
                            .monospacedDigit()
                    }
                    Text(plan.style == .manual ? T("g29.phase.maintain.manual") : T("g29.phase.maintain.d"))
                        .font(.footnote).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(T("g29.phase.maintain")) {
                        planStore.plan = offered(GoalModes.startMaintaining(plan, maintenanceKcal: maintenance), from: plan)
                        Haptics.success()
                    }
                    .buttonStyle(.bordered)
                    .tint(Color.primary)
                }
            }
        }
    }

    /// Tagesziel vor und nach einem Phasenwechsel, wenn es sich ändert.
    @ViewBuilder
    private func kcalPreview(_ plan: GainPlan, after next: GainPlan, calm: Bool) -> some View {
        if GoalModes.adjustsKcal(plan), !calm, next.kcalTarget.rounded() != plan.kcalTarget.rounded() {
            LabeledContent(T("g29.phase.preview"), value: T("gx.goal.kcal.value", plan.kcalTarget.whole, next.kcalTarget.whole))
                .monospacedDigit()
        }
        OwnCarbsLine(move: TargetPriority.carbsMove(from: plan, to: next), plan: plan).font(.footnote)
    }

    private func phaseNowText(_ plan: GainPlan) -> String {
        switch plan.currentPhase {
        case .gain: return T("g29.phase.now.gain")
        case .maintain: return RecompGoal.isActive(plan) ? T("recomp.now") : T("g29.phase.now.maintain")
        case .define:
            let days: Int = DefineRules.daysLeft(plan)
            return days > 0 ? T("dec5.define.now", days) : T("dec5.define.nowLast")
        case .lose: return T("all1.phase.now.lose")
        }
    }

    /// Körperumbau als viertes Ziel: rechnet wie Halten, Eiweiß auf der höheren Stufe, sachlich ohne Versprechen.
    private func recompCard(_ plan: GainPlan) -> some View {
        let maintenance: Double = GoalModes.maintenanceKcal(plan: plan, currentKg: currentKg(plan),
                                                            expenditureMid: expenditureMid(plan))
        let active: Bool = plan.isRecomp
        return Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("recomp.card.title")).font(theme.font(.headline, weight: .semibold))
                Text(T("recomp.line")).font(.subheadline)
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("recomp.fact")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                HealthProteinNotice()
                if active {
                    Text(T("recomp.end.d")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(T("recomp.end")) {
                        guard let current = planStore.plan else { return }
                        planStore.plan = RecompGoal.end(current)
                        Haptics.success()
                    }
                    .buttonStyle(.bordered)
                    .tint(Color.primary)
                } else {
                    Text(T("recomp.card.d")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    // Gesundheitsfrage vor dem Start (gleiche Antwort wie beim Abnehmen, `LoseHealthCheck`). Nur im
                    // geführten Programm, denn nur dort ändert Körperumbau das Eiweiß.
                    let asks: Bool = plan.style == .guided
                        && loseHealth != LoseHealthCheck.none && loseHealth != LoseHealthCheck.applies
                    if asks {
                        Text(T("all1.q.health.title")).font(.subheadline.weight(.semibold))
                            .fixedSize(horizontal: false, vertical: true)
                        Text(T("all1.q.health.sub")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                        HStack {
                            Button(T("all1.q.health.none")) { HealthProtein.answer(LoseHealthCheck.none, planStore: planStore) }
                            Button(T("all1.q.health.applies")) { HealthProtein.answer(LoseHealthCheck.applies, planStore: planStore) }
                        }
                        .buttonStyle(.bordered)
                        .tint(Color.primary)
                    } else {
                        if plan.style == .guided {
                            let raises: Bool = RecompGoal.raisesProtein(plan: plan, healthAnswer: loseHealth)
                                && !plan.own.contains(.protein)
                            Text(T(raises ? "recomp.protein" : "recomp.protein.kept"))
                                .font(.footnote).foregroundStyle(Color.surfaceSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        kcalPreview(plan, after: offered(RecompGoal.start(plan, maintenanceKcal: maintenance, healthAnswer: loseHealth), from: plan),
                                    calm: Protection(plan: plan).isActive)
                        Button(plan.isMaintaining ? T("recomp.switch") : T("recomp.start")) {
                            guard let current = planStore.plan else { return }
                            planStore.plan = offered(RecompGoal.start(current, maintenanceKcal: maintenance,
                                                                      healthAnswer: loseHealth), from: current)
                            HealthProtein.noteRecompStart(planStore: planStore)
                            Haptics.success()
                        }
                        .buttonStyle(.bordered)
                        .tint(Color.primary)
                    }
                }
            }
        }
    }

    /// Definieren (Mini-Cut) als freiwillige, kurze Phase: neutral beschrieben, Dauer wählbar, Abstand gedeckelt.
    private func defineCard(_ plan: GainPlan) -> some View {
        let kg: Double = currentKg(plan)
        let maintenance: Double = GoalModes.maintenanceKcal(plan: plan, currentKg: kg, expenditureMid: expenditureMid(plan))
        let target: Double = DefineRules.targetKcal(plan: plan, maintenanceKcal: maintenance,
                                                    deficit: DefineRules.defaultDeficit, currentKg: kg)
        let allowed: Bool = ProtectionGate.mayTrigger(.startDefine, gate) && !plan.isGoalLocked
        let numbers: Bool = ProtectionGate.showsNumbers(.planHeader, gate)
        return Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("dec5.define.title")).font(theme.font(.headline, weight: .semibold))
                Text(T("dec5.define.d")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Picker(T("dec5.define.weeks"), selection: $defineWeeks) {
                    ForEach(DefineRules.weekChoices, id: \.self) { weeks in
                        Text(T("dec5.define.weeksValue", weeks)).tag(weeks)
                    }
                }
                .pickerStyle(.segmented)
                if numbers && GoalModes.adjustsKcal(plan) {
                    LabeledContent(T("dec5.define.preview"),
                                   value: T("dec5.define.previewValue", target.whole, maintenance.whole))
                        .monospacedDigit()
                }
                Text(plan.style == .manual ? T("dec5.define.manual") : T("dec5.define.limits"))
                    .font(.footnote).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                if plan.isGoalLocked {
                    Text(T("dec5.define.locked")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Button(T("dec5.define.start")) {
                    guard let current = planStore.plan, ProtectionGate.mayTrigger(.startDefine, gate) else { return }
                    planStore.plan = GoalModes.startDefining(current, maintenanceKcal: maintenance, weeks: defineWeeks,
                                                             currentKg: kg)
                    Haptics.success()
                }
                .buttonStyle(.bordered)
                .tint(Color.primary)
                .disabled(!allowed)
            }
        }
    }

    /// Abnehmen als eigene Phase: neutral beschrieben, Tempo gedeckelt, Untergrenzen sichtbar.
    private func loseCard(_ plan: GainPlan) -> some View {
        let kg: Double = currentKg(plan)
        let maintenance: Double = GoalModes.maintenanceKcal(plan: plan, currentKg: kg, expenditureMid: expenditureMid(plan))
        let target: Double = LoseRules.targetKcal(plan: plan, maintenanceKcal: maintenance, pace: LoseRules.defaultPace,
                                                  currentKg: kg)
        let allowed: Bool = ProtectionGate.mayTrigger(.startDefine, gate) && !plan.isGoalLocked
            && loseHealth == LoseHealthCheck.none
            && Protection.allowsLosePhase(plan: plan, currentKg: kg, healthFlag: false)
        let numbers: Bool = ProtectionGate.showsNumbers(.planHeader, gate)
        return Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("all1.lose.title")).font(theme.font(.headline, weight: .semibold))
                Text(T("all1.lose.d")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                if (loseHealth == LoseHealthCheck.applies) && !asksHealthAgain {
                    Text(T("all1.lose.health.flagged")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Button(T("all1.lose.health.change")) { asksHealthAgain = true }
                        .font(.footnote)
                        .buttonStyle(.borderless)
                        .tint(Color.primary)
                } else if loseHealth != LoseHealthCheck.none {
                    // Einmalige Abfrage vor dem Start (Auflage 5).
                    Text(T("all1.q.health.title")).font(.subheadline.weight(.semibold))
                        .fixedSize(horizontal: false, vertical: true)
                    Text(T("all1.q.health.sub")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    HStack {
                        Button(T("all1.q.health.none")) {
                            HealthProtein.answer(LoseHealthCheck.none, planStore: planStore)
                            asksHealthAgain = false
                        }
                        Button(T("all1.q.health.applies")) {
                            HealthProtein.answer(LoseHealthCheck.applies, planStore: planStore)
                            asksHealthAgain = false
                        }
                    }
                    .buttonStyle(.bordered)
                    .tint(Color.primary)
                } else if !Protection.allowsLosePhase(plan: plan, currentKg: kg) {
                    Text(T(plan.age > LoseRules.maxAge ? "all1.lose.age" : "all1.lose.notPossible"))
                        .font(.footnote).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if numbers && GoalModes.adjustsKcal(plan) {
                    LabeledContent(T("dec5.define.preview"),
                                   value: T("dec5.define.previewValue", target.whole, maintenance.whole))
                        .monospacedDigit()
                }
                Text(T("all1.lose.limits")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Label(T("all1.lose.doctor"), systemImage: "stethoscope")
                    .font(.footnote).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Button(T("all1.lose.start")) {
                    guard let current = planStore.plan, ProtectionGate.mayTrigger(.startDefine, gate) else { return }
                    planStore.plan = GoalModes.startLosing(current, maintenanceKcal: maintenance, currentKg: kg)
                    Haptics.success()
                }
                .buttonStyle(.bordered)
                .tint(Color.primary)
                .disabled(!allowed)
            }
        }
    }

    private func lockCard(_ plan: GainPlan) -> some View {
        Card(padding: GPSpace.outer) {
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
                        Text(T("g29.lock.d")).font(.footnote).foregroundStyle(Color.surfaceSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .tint(theme.accent)
                if plan.isGoalLocked, let since = plan.goalLockedSince {
                    Text(T("g29.lock.since", since.formatted(.dateTime.day().month(.wide).year())))
                        .font(.footnote).foregroundStyle(Color.surfaceSecondary)
                }
            }
        }
    }
}
