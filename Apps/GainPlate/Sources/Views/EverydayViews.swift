import SwiftUI
import PhotoCore

// Alltag (`FS-ALL`, F10): Wasser und Schritte nur zum Ansehen und Eintragen. Ziele ab Werk aus; im Schutzfall keine
// Ziele und keine Aufforderungen (`EverydayRules`). Nichts davon wird gesendet oder in den Verbrauch gerechnet.

/// Wasser unter Fortschritt › Alltag: heute in Gläsern, „+1 Glas“ und „−1“. Nur wenn Wasser eingeschaltet ist.
struct WaterCard: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @AppStorage(EverydaySettings.waterOnKey) private var waterOn = EverydaySettings.waterOn
    @AppStorage(EverydaySettings.waterGoalOnKey) private var goalOn = EverydaySettings.waterGoalOn
    @AppStorage(EverydaySettings.waterGoalKey) private var goal = EverydaySettings.waterGoal
    @AppStorage(EverydaySettings.glassMlKey) private var glassMl = EverydaySettings.glassMl
    /// Neu zeichnen nach jedem Tipp (die Gläser liegen in einer Tabelle, nicht in einem eigenen Schalter).
    @State private var glasses = 0

    var body: some View {
        if waterOn {
            Card(padding: GPSpace.outer) {
                VStack(alignment: .leading, spacing: 12) {
                    BodyCardHeader(title: T("alltag.water.title"), systemImage: "drop", purpose: T("alltag.water.purpose"))
                    let state: GateState = GateState.current(plan: planStore.plan)
                    let showsGoal: Bool = EverydayRules.showsWaterGoal(stored: goalOn, state)
                    let ml: Int = EverydayRules.milliliters(glasses: glasses, glassMl: glassMl)
                    HStack(alignment: .firstTextBaseline) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("alltag.water.today")).font(.caption).foregroundStyle(Color.surfaceSecondary)
                            Text(T("alltag.water.glasses", glasses))
                                .font(theme.font(.title2, weight: .bold)).monospacedDigit()
                            Text(T("alltag.water.ml", ml)).font(.caption).foregroundStyle(Color.surfaceSecondary)
                        }
                        Spacer()
                        if showsGoal {
                            Text(T("alltag.water.goal", goal)).font(.subheadline).foregroundStyle(Color.surfaceSecondary)
                        }
                    }
                    HStack(spacing: 10) {
                        Button {
                            change(1)
                        } label: {
                            Label(T("alltag.water.add"), systemImage: "plus")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(theme.accent)
                        Button {
                            change(-1)
                        } label: {
                            Image(systemName: "minus")
                                .accessibilityLabel(T("alltag.water.remove"))
                        }
                        .buttonStyle(.bordered).tint(Color.primary)
                        .disabled(glasses == 0)
                    }
                }
            }
            .onAppear { glasses = EverydayLog.standard.glasses(on: .now) }
        }
    }

    private func change(_ delta: Int) {
        EverydayLog.standard.addGlass(delta, on: .now)
        glasses = EverydayLog.standard.glasses(on: .now)
        Haptics.success()
    }
}

/// Wasser auf Heute (`H` Teil „Wasser“, E-33): eine Zeile mit „+1 Glas“. Nur wenn Wasser eingeschaltet ist und nicht im
/// Schutzfall; nie eine Trinkaufforderung.
struct WaterTodayRow: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @AppStorage(EverydaySettings.waterOnKey) private var waterOn = EverydaySettings.waterOn
    @AppStorage(EverydaySettings.waterGoalOnKey) private var goalOn = EverydaySettings.waterGoalOn
    @AppStorage(EverydaySettings.waterGoalKey) private var goal = EverydaySettings.waterGoal
    @State private var glasses = 0

    var body: some View {
        let state: GateState = GateState.current(plan: planStore.plan)
        if waterOn && ProtectionGate.shows(.waterSteps, state) {
            Card(padding: GPSpace.outer) {
                HStack(spacing: 12) {
                    Image(systemName: "drop").foregroundStyle(theme.accent)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("alltag.water.title")).font(.subheadline.weight(.semibold))
                        if EverydayRules.showsWaterGoal(stored: goalOn, state) {
                            Text(T("alltag.water.ofGoal", glasses, goal)).font(.caption).foregroundStyle(Color.surfaceSecondary)
                        } else {
                            Text(T("alltag.water.glasses", glasses)).font(.caption).foregroundStyle(Color.surfaceSecondary)
                        }
                    }
                    Spacer()
                    Button {
                        EverydayLog.standard.addGlass(1, on: .now)
                        glasses = EverydayLog.standard.glasses(on: .now)
                        Haptics.success()
                    } label: {
                        Label(T("alltag.water.add"), systemImage: "plus")
                    }
                    .buttonStyle(.bordered)
                    .tint(Color.primary)
                }
            }
            .onAppear { glasses = EverydayLog.standard.glasses(on: .now) }
        }
    }
}

/// Schritte von Hand (E-34), wenn Apple Health nicht eingeschaltet ist. Nur zum Ansehen: keine Kalorien-Gutschrift.
struct ManualStepsCard: View {
    @Environment(\.theme) private var theme
    @Environment(PlanStore.self) private var planStore
    @AppStorage(EverydaySettings.stepGoalOnKey) private var goalOn = EverydaySettings.stepGoalOn
    @AppStorage(EverydaySettings.stepGoalKey) private var goal = EverydaySettings.stepGoal
    @State private var today = 0
    @State private var input: Int?
    @State private var week: [HealthMerge.Reading] = []
    @FocusState private var focused: Bool

    var body: some View {
        Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 12) {
                BodyCardHeader(title: T("bodyx.steps.title"), systemImage: "figure.walk", purpose: T("alltag.steps.purpose"))
                let state: GateState = GateState.current(plan: planStore.plan)
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("bodyx.steps.today")).font(.caption).foregroundStyle(Color.surfaceSecondary)
                        Text(Double(today).whole).font(theme.font(.title2, weight: .bold)).monospacedDigit()
                    }
                    Spacer()
                    if let avg = HealthMerge.averageSteps(week) {
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(T("bodyx.steps.avg")).font(.caption).foregroundStyle(Color.surfaceSecondary)
                            Text(((avg / 10).rounded() * 10).whole).font(.headline).monospacedDigit()
                        }
                    }
                }
                if EverydayRules.showsStepGoal(stored: goalOn, state) {
                    Text(T("alltag.steps.goal", goal)).font(.subheadline).foregroundStyle(Color.surfaceSecondary)
                }
                HStack(spacing: 10) {
                    TextField(T("alltag.steps.placeholder"), value: $input, format: .number)
                        .keyboardType(.numberPad)
                        .focused($focused)
                        .textFieldStyle(.roundedBorder)
                    Button(T("alltag.steps.save")) { save() }
                        .buttonStyle(.borderedProminent)
                        .tint(theme.accent)
                        .disabled(input == nil)
                }
                Text(T("alltag.steps.note")).font(.caption).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .onAppear { reload() }
    }

    private func save() {
        guard let value = input else { return }
        EverydayLog.standard.setManualSteps(value, on: .now)
        input = nil
        focused = false
        reload()
        Haptics.success()
    }

    private func reload() {
        today = EverydayLog.standard.manualSteps(on: .now)
        week = EverydayLog.standard.manualHistory(days: 7)
    }
}

/// Einstellungen von Alltag (`FS-ALL#Einstellungen`): Wasser erfassen, Trinkziel, Glasgröße, Schrittziel.
/// Ziele ab Werk aus; im Schutzfall erscheinen die Ziel-Schalter nicht (gespeicherte Wahl bleibt, wirkt aber nicht).
struct EverydaySettingsCard: View {
    @Environment(PlanStore.self) private var planStore
    @AppStorage(EverydaySettings.waterOnKey) private var waterOn = EverydaySettings.waterOn
    @AppStorage(EverydaySettings.waterGoalOnKey) private var waterGoalOn = EverydaySettings.waterGoalOn
    @AppStorage(EverydaySettings.waterGoalKey) private var waterGoal = EverydaySettings.waterGoal
    @AppStorage(EverydaySettings.glassMlKey) private var glassMl = EverydaySettings.glassMl
    @AppStorage(EverydaySettings.stepGoalOnKey) private var stepGoalOn = EverydaySettings.stepGoalOn
    @AppStorage(EverydaySettings.stepGoalKey) private var stepGoal = EverydaySettings.stepGoal

    var body: some View {
        let state: GateState = GateState.current(plan: planStore.plan)
        Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: 12) {
                BodyCardHeader(title: T("alltag.settings.title"), systemImage: "slider.horizontal.3",
                               purpose: T("alltag.settings.purpose"))
                Toggle(T("alltag.settings.water"), isOn: $waterOn)
                if waterOn {
                    Stepper(value: $glassMl, in: EverydaySettings.glassRange, step: 50) {
                        Text(T("alltag.settings.glass", glassMl))
                    }
                    if EverydayRules.mayOfferWaterGoal(state) {
                        Toggle(T("alltag.settings.waterGoal"), isOn: $waterGoalOn)
                        if waterGoalOn {
                            Stepper(value: $waterGoal, in: EverydaySettings.waterGoalRange) {
                                Text(T("alltag.water.goal", waterGoal))
                            }
                        }
                    }
                }
                if EverydayRules.mayOfferStepGoal(state) {
                    Toggle(T("alltag.settings.stepGoal"), isOn: $stepGoalOn)
                    if stepGoalOn {
                        Stepper(value: $stepGoal, in: EverydaySettings.stepGoalRange, step: 500) {
                            Text(T("alltag.steps.goal", stepGoal))
                        }
                    }
                }
                Text(T("alltag.settings.note")).font(.caption).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
