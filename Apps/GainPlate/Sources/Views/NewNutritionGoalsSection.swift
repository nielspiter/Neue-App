import SwiftUI
import PhotoCore

/// Neue Oberfläche, Profil › Ziele › Tagesziele: vier Zeilen statt Schrittschalter (Vorbild Branchenführer).
/// Antippen öffnet ein kleines Blatt mit einem Zahlenfeld. Die Rechnung steckt in `NutritionGoalEdit`.
struct NewNutritionGoalsSection: View {
    @Environment(PlanStore.self) private var planStore
    let plan: GainPlan
    @State private var editing: NutritionGoalField?

    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        let values: NutritionGoalEdit.Values = NutritionGoalEdit.values(plan)
        Section {
            ForEach(NutritionGoalField.allCases) { field in
                Button {
                    editing = field
                } label: {
                    row(field, values: values)
                }
                .buttonStyle(.plain)
                .disabled(plan.isGoalLocked)
            }
        } header: {
            Text(T("plan3.goal.targets.base"))
        } footer: {
            VStack(alignment: .leading, spacing: style.spacing.xs) {
                Text(T("ns.goals.balance"))
                if Protection.showsSafetyNote(plan: plan) { Text(T("protect.profile.footer")) }
            }
        }
        .sheet(item: $editing) { field in
            NewGoalValueSheet(field: field, current: values.value(field), plan: planStore.plan) { newValue in
                guard let current = planStore.plan else { return }
                let next = NutritionGoalEdit.applying(field, newValue, to: NutritionGoalEdit.values(current))
                planStore.plan = NutritionGoalEdit.apply(next, to: current, carbsTyped: field == .carbs)
            }
        }
    }

    private func row(_ field: NutritionGoalField, values: NutritionGoalEdit.Values) -> some View {
        HStack(spacing: style.spacing.m) {
            ZStack {
                Circle().stroke(color(field).opacity(0.2), lineWidth: 4)
                Circle()
                    .trim(from: 0, to: CGFloat(share(field, values)))
                    .stroke(color(field), style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .rotationEffect(.degrees(-90))
            }
            .frame(width: 32, height: 32)
            .accessibilityHidden(true)
            Text(T(field.titleKey)).foregroundStyle(.primary)
            Spacer(minLength: 8)
            Text(text(field, values.value(field)))
                .font(.subheadline)
                .foregroundColor(style.secondaryText.color)
                .monospacedDigit()
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .contentShape(Rectangle())
    }

    /// Anteil an den Kalorien (Kalorien selbst: voller Ring).
    private func share(_ field: NutritionGoalField, _ v: NutritionGoalEdit.Values) -> Double {
        guard v.kcal > 0 else { return 0 }
        switch field {
        case .kcal: return 1
        case .protein: return min(v.protein * 4 / v.kcal, 1)
        case .carbs: return min(v.carbs * 4 / v.kcal, 1)
        case .fat: return min(v.fat * 9 / v.kcal, 1)
        }
    }

    private func color(_ field: NutritionGoalField) -> Color {
        switch field {
        case .kcal: return style.kcalAccent.color
        case .protein: return style.proteinAccent.color
        case .carbs: return style.carbsAccent.color
        case .fat: return style.fatAccent.color
        }
    }
}

func newGoalText(_ field: NutritionGoalField, _ value: Double) -> String {
    field == .kcal ? Units.energyText(value) : "\(value.whole) g"
}

private extension NewNutritionGoalsSection {
    func text(_ field: NutritionGoalField, _ value: Double) -> String { newGoalText(field, value) }
}

/// Kleines Blatt: eine Zahl eintippen, „Sichern“ übernimmt sie (in den Grenzen), „Abbrechen“ lässt alles.
struct NewGoalValueSheet: View {
    @Environment(\.dismiss) private var dismiss
    let field: NutritionGoalField
    let current: Double
    /// Plan, um eine Verschiebung selbst gesetzter Kohlenhydrate vorher anzusagen (N12).
    var plan: GainPlan? = nil
    let onSave: (Double) -> Void
    @State private var input: String = ""
    @FocusState private var focused: Bool

    private var style: SurfaceStyle { SurfaceStyle.current }

    /// Nur ganze Zahlen (Zifferntastatur), Eingabe immer in kcal bzw. g.
    private var parsed: Double? {
        Int(input.filter(\.isNumber)).map(Double.init)
    }

    private func plain(_ value: Double) -> String { "\(Int(value.rounded())) \(field == .kcal ? "kcal" : "g")" }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        TextField(plain(current), text: $input)
                            .keyboardType(.numberPad)
                            .focused($focused)
                            .font(.title2.monospacedDigit())
                        Text(field == .kcal ? "kcal" : "g").foregroundStyle(Color.surfaceSecondary)
                    }
                } footer: {
                    VStack(alignment: .leading, spacing: style.spacing.xs) {
                        Text(T("ns.goals.range", plain(field.range.lowerBound), plain(field.range.upperBound)))
                        // Außerhalb der Grenzen: vor dem Sichern sagen, welcher Wert gespeichert wird (nichts still ändern).
                        if let parsed, NutritionGoalEdit.clamp(parsed, field) != parsed {
                            Text(T("ns.goals.clamped", plain(NutritionGoalEdit.clamp(parsed, field))))
                                .foregroundStyle(Color.surfaceSecondary)
                        }
                        // Kohlenhydrate selbst eintippen ist die Wahl; nur bei Kalorien und Eiweiß wandern sie mit.
                        if let parsed, let plan, field != .carbs {
                            let values = NutritionGoalEdit.applying(field, parsed, to: NutritionGoalEdit.values(plan))
                            OwnCarbsLine(move: TargetPriority.carbsMove(from: plan, to: NutritionGoalEdit.apply(values, to: plan)), plan: plan)
                        }
                    }
                }
            }
            .navigationTitle(T(field.titleKey))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(T("ns.goals.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("ns.goals.save")) {
                        if let parsed { onSave(parsed) }
                        dismiss()
                    }
                    .disabled(parsed == nil)
                }
            }
            .onAppear {
                input = String(Int(current.rounded()))
                focused = true
            }
        }
        .presentationDetents([.height(260)])
    }
}
