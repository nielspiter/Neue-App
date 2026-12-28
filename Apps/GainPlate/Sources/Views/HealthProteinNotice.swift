import SwiftUI
import PhotoCore

/// Satz oder Frage zum Eiweißziel nach einer geänderten Gesundheits-Angabe (`HealthProtein`). Bleibt stehen, bis jemand antwortet;
/// ohne offene Frage zeigt die Ansicht nichts.
struct HealthProteinNotice: View {
    @Environment(PlanStore.self) private var planStore
    @AppStorage(HealthProtein.pendingKey) private var raw = ""
    @AppStorage(LoseHealthCheck.storageKey) private var answer = ""
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers

    var body: some View {
        if let plan = planStore.plan, let pending = HealthProtein.open(raw, plan: plan, answer: answer) {
            VStack(alignment: .leading, spacing: 8) {
                switch pending {
                case .lowered:
                    Text(T("gp411.protein.lowered"))
                    button("gp411.protein.ok") {}
                case .ask:
                    Text(T(HealthProtein.askKey(plan)))
                    amount(HealthProtein.cautious(plan), plan: plan)
                    carbs(plan, after: HealthProtein.acceptingCautious(plan))
                    button("gp411.protein.ask.yes") { planStore.plan = HealthProtein.acceptingCautious(plan) }
                    button("gp411.protein.ask.no") { planStore.plan = HealthProtein.keeping(plan) }
                case .offer:
                    Text(T("gp411.protein.offer"))
                    amount(HealthProtein.offeredRaise(plan) ?? plan.proteinTarget, plan: plan)
                    carbs(plan, after: HealthProtein.acceptingRaise(plan))
                    button("gp411.protein.offer.yes") { planStore.plan = HealthProtein.acceptingRaise(plan) }
                    button("gp411.protein.offer.no") { planStore.plan = HealthProtein.keeping(plan) }
                }
            }
            .font(.system(.subheadline))
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 8)
        }
    }

    /// Vorgeschlagener Wert; im Schutzfall und zahlenarm ohne Zahl.
    @ViewBuilder
    private func amount(_ grams: Double, plan: GainPlan) -> some View {
        let gate = GateState(status: CareStatus.current(plan: plan), fewNumbersChosen: fewNumbers, planLocked: plan.isGoalLocked)
        if ProtectionGate.showsNumbers(.planHeader, gate) {
            Text(T("macro.protein") + ": " + grams.whole + " g").fontWeight(.semibold)
        }
    }

    private func carbs(_ plan: GainPlan, after next: GainPlan) -> some View {
        OwnCarbsLine(move: TargetPriority.carbsMove(from: plan, to: next), plan: plan)
    }

    private func button(_ key: String, action: @escaping () -> Void) -> some View {
        Button(T(key)) {
            action()
            raw = ""
        }
        .font(.system(.subheadline).weight(.semibold))
        // In einer Liste sonst eine Tippfläche für die ganze Zeile.
        .buttonStyle(.borderless)
        .frame(minHeight: 44)
    }
}
