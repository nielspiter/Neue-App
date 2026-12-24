import SwiftUI
import PhotoCore

/// Ziele je Mahlzeit einstellen (Restliste Nr. 18): ab Werk aus. Anteile in 5-Prozent-Schritten für kcal und Eiweiß,
/// daneben die Zahl für heute. Gespeichert wird nur, wenn beide Verteilungen zusammen 100 % ergeben; vorher steht
/// unten, wie viel noch fehlt oder zu viel ist. Im Tagebuch steht das Ziel dann am Kopf jeder Mahlzeit.
struct MealGoalsView: View {
    @Environment(PlanStore.self) private var planStore
    @AppStorage(MealGoals.enabledKey) private var enabled = false
    @AppStorage(MealGoals.kcalSharesKey) private var kcalRaw = ""
    @AppStorage(MealGoals.proteinSharesKey) private var proteinRaw = ""
    @State private var kcalDraft: MealGoalShares = MealGoals.standard
    @State private var proteinDraft: MealGoalShares = MealGoals.standard
    @State private var loaded = false

    private var state: GateState { GateState.current(plan: planStore.plan) }
    private var showsNumbers: Bool { ProtectionGate.showsNumbers(.diaryTotals, state) }
    private var today: DayMacros? { planStore.plan?.targets(on: .now) }

    var body: some View {
        Form {
            Section {
                Toggle(T("p3.goals.toggle"), isOn: $enabled)
            } footer: {
                Text(showsNumbers ? T("p3.goals.footer") : T("p3.goals.fewNumbers"))
            }
            if enabled && showsNumbers {
                sharesSection(title: T("p3.goals.kcal"), shares: $kcalDraft, value: { group in
                    today.map { Units.energyText($0.kcal * Double(kcalDraft[group]) / 100) }
                })
                sharesSection(title: T("p3.goals.protein"), shares: $proteinDraft, value: { group in
                    today.map { "\(($0.protein * Double(proteinDraft[group]) / 100).whole) g" }
                })
                Section {
                    Button(T("p3.goals.reset")) {
                        kcalDraft = MealGoals.standard
                        proteinDraft = MealGoals.standard
                    }
                } footer: {
                    Text(T("p3.goals.snackNote"))
                }
            }
        }
        .navigationTitle(T("p3.goals.title"))
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            guard !loaded else { return }
            kcalDraft = MealGoals.decode(kcalRaw)
            proteinDraft = MealGoals.decode(proteinRaw)
            loaded = true
        }
        // Nur gültige Verteilungen speichern: so gilt im Tagebuch nie eine halbe Änderung.
        .onChange(of: kcalDraft) { _, shares in
            if shares.isValid { kcalRaw = MealGoals.encode(shares) }
        }
        .onChange(of: proteinDraft) { _, shares in
            if shares.isValid { proteinRaw = MealGoals.encode(shares) }
        }
    }

    private func sharesSection(title: String, shares: Binding<MealGoalShares>,
                               value: @escaping (MealGoalGroup) -> String?) -> some View {
        Section {
            ForEach(MealGoalGroup.allCases) { group in
                Stepper(label: {
                    HStack {
                        Text(group.title)
                        Spacer()
                        Text(rowValue(percent: shares.wrappedValue[group], value: value(group)))
                            .monospacedDigit()
                            .foregroundStyle(Color.surfaceSecondary)
                    }
                }, onIncrement: {
                    shares.wrappedValue = MealGoals.adjusting(shares.wrappedValue, group, by: MealGoals.step)
                }, onDecrement: {
                    shares.wrappedValue = MealGoals.adjusting(shares.wrappedValue, group, by: -MealGoals.step)
                })
                .accessibilityValue(rowValue(percent: shares.wrappedValue[group], value: value(group)))
            }
        } header: {
            Text(title)
        } footer: {
            sumFooter(shares.wrappedValue)
        }
    }

    private func rowValue(percent: Int, value: String?) -> String {
        guard let value else { return "\(percent) %" }
        return "\(percent) % · \(value)"
    }

    @ViewBuilder
    private func sumFooter(_ shares: MealGoalShares) -> some View {
        let sum: Int = shares.sum
        if sum == 100 {
            Text(T("p3.goals.sumOK"))
        } else if sum < 100 {
            Text(T("p3.goals.sumLow", "\(100 - sum)")).foregroundStyle(Color.surfaceSecondary)
        } else {
            Text(T("p3.goals.sumHigh", "\(sum - 100)")).foregroundStyle(Color.surfaceSecondary)
        }
    }
}
