import SwiftUI
import PhotoCore

/// Weicht eine neue Rechnung von einem selbst gesetzten Tagesziel ab, stehen hier beide Zahlen (`OwnTargets`). Bis zur Wahl gilt das eigene.
struct OwnTargetQuestions: View {
    @Environment(PlanStore.self) private var planStore
    var inList = false

    var body: some View {
        if let plan = planStore.plan, !OwnTargets.questions(plan).isEmpty {
            if inList {
                rows(plan)
            } else {
                SurfaceOrCard(padding: GPSpace.outer) { rows(plan) }
            }
        }
    }

    private func rows(_ plan: GainPlan) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(OwnTargets.questions(plan)) { question in
                OwnTargetChoice(question: question, plan: plan) { takes in
                    guard let current = planStore.plan else { return }
                    planStore.plan = takes ? OwnTargets.accepting(question.field, in: current)
                        : OwnTargets.keeping(question.field, in: current)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Eine Frage mit zwei Knöpfen. `taken`: schon gewählt (Vorschau vor dem Speichern), dann mit Häkchen.
struct OwnTargetChoice: View {
    let question: OwnTargets.Question
    let plan: GainPlan
    var taken: Bool? = nil
    let onChoose: (Bool) -> Void
    @AppStorage(ProtectionDefaults.fewNumbersKey) private var fewNumbers = ProtectionDefaults.fewNumbers

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(text).fixedSize(horizontal: false, vertical: true)
            button("gp412.own.keep", takes: false)
            button("gp412.own.take", takes: true)
        }
        .font(.system(.subheadline))
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var text: String {
        let name: String = T(question.field.titleKey)
        let gate = GateState(status: CareStatus.current(plan: plan), fewNumbersChosen: fewNumbers, planLocked: plan.isGoalLocked)
        guard ProtectionGate.showsNumbers(.planHeader, gate) else { return T("gp412.own.calm", name) }
        return T("gp412.own.question", name, newGoalText(question.field, question.own), newGoalText(question.field, question.suggested))
    }

    private func button(_ key: String, takes: Bool) -> some View {
        Button { onChoose(takes) } label: {
            if taken == takes {
                Label(T(key), systemImage: "checkmark")
            } else {
                Text(T(key))
            }
        }
        .font(.system(.subheadline).weight(.semibold))
        .multilineTextAlignment(.leading)
        // In einer Liste sonst eine Tippfläche für die ganze Zeile.
        .buttonStyle(.borderless)
        .frame(minHeight: 44)
        .accessibilityAddTraits(taken == takes ? .isSelected : [])
    }
}
