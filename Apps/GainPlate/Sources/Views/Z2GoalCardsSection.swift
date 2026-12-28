import SwiftUI
import PhotoCore

/// GP-0088 (D258, Stufe 2): Tagesziele als vier Karten mit Zahlenfeld, Einheit und −/+ Knöpfen, „Speichern“ unten.
/// Schutz und Sperre wie die bestehende Ziel-Ansicht (`NewNutritionGoalsSection`): gesperrte Ziele sind nur lesbar,
/// der Sicherheitshinweis steht unverändert darunter. Regeln in `Z2GoalCards`.
struct Z2GoalCardsSection: View {
    @Environment(PlanStore.self) private var planStore
    let plan: GainPlan
    @State private var draft: NutritionGoalEdit.Values?
    /// Kohlenhydrate selbst geändert: Das ist die Wahl und braucht keine Ansage (N12).
    @State private var carbsTyped = false
    @State private var texts: [NutritionGoalField: String] = [:]
    @FocusState private var focus: NutritionGoalField?

    private var style: SurfaceStyle { SurfaceStyle.current }
    private var shown: NutritionGoalEdit.Values { draft ?? NutritionGoalEdit.values(plan) }

    var body: some View {
        Section {
            ForEach(Z2GoalCards.fields) { field in
                card(field)
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0))
            }
        } header: {
            Text(T("plan3.goal.targets.base"))
        } footer: {
            VStack(alignment: .leading, spacing: style.spacing.xs) {
                ForEach(Z2GoalCards.footerKeys, id: \.self) { Text(T($0)) }
                if Protection.showsSafetyNote(plan: plan) { Text(T("protect.profile.footer")) }
                if let draft, !carbsTyped {
                    OwnCarbsLine(move: TargetPriority.carbsMove(from: plan, to: NutritionGoalEdit.apply(draft, to: plan)), plan: plan)
                }
            }
        }
        Section {
            Button {
                save()
            } label: {
                Text(T("ns.goals.save"))
                    .font(.body.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.borderedProminent)
            .disabled(plan.isGoalLocked || !Z2GoalCards.hasChanges(draft: draft, plan: plan))
            .listRowBackground(Color.clear)
        }
        // Eine geänderte Gesundheits-Angabe setzt das Eiweißziel: Ein offener Entwurf darf den alten Wert nicht zurückschreiben.
        .onChange(of: plan.proteinTarget) { _, _ in
            draft = nil
            carbsTyped = false
            texts = [:]
        }
    }

    private func card(_ field: NutritionGoalField) -> some View {
        let value: Double = shown.value(field)
        let unit: String = Z2GoalCards.unit(field)
        return VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T(field.titleKey))
                .font(.subheadline.weight(.semibold))
                .foregroundColor(style.secondaryText.color)
            HStack(spacing: style.spacing.s) {
                stepButton("minus", field: field, delta: -Z2GoalCards.step(field))
                TextField(String(Int(value.rounded())), text: textBinding(field, value: value))
                    .keyboardType(.numberPad)
                    .focused($focus, equals: field)
                    .font(.title2.monospacedDigit().weight(.semibold))
                    .multilineTextAlignment(.trailing)
                    .frame(minHeight: 44)
                    .disabled(plan.isGoalLocked)
                    .accessibilityLabel(T(field.titleKey))
                    .accessibilityValue("\(Int(value.rounded())) \(unit)")
                    .onSubmit { commit(field) }
                Text(unit)
                    .font(.body)
                    .foregroundColor(style.secondaryText.color)
                stepButton("plus", field: field, delta: Z2GoalCards.step(field))
            }
        }
        .padding(style.spacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(style.card.color, in: RoundedRectangle(cornerRadius: style.cardRadius, style: .continuous))
        .onChange(of: focus) { old, _ in
            if let old, old == field { commit(field) }
        }
    }

    private func stepButton(_ symbol: String, field: NutritionGoalField, delta: Double) -> some View {
        Button {
            focus = nil
            change(field, shown.value(field) + delta)
        } label: {
            Image(systemName: symbol)
                .font(.body.weight(.semibold))
                .frame(minWidth: 44, minHeight: 44)
        }
        .buttonStyle(.bordered)
        .disabled(plan.isGoalLocked)
        .accessibilityLabel(T(delta < 0 ? "z2.goals.less" : "z2.goals.more", T(field.titleKey)))
    }

    /// Eingabetext: solange man tippt, gilt der Text; sonst die Zahl des Entwurfs.
    private func textBinding(_ field: NutritionGoalField, value: Double) -> Binding<String> {
        Binding(
            get: { texts[field] ?? String(Int(value.rounded())) },
            set: { texts[field] = $0 }
        )
    }

    /// Eingetippten Wert übernehmen (Grenzen und Rechnung wie `NutritionGoalEdit`).
    private func commit(_ field: NutritionGoalField) {
        guard let text = texts[field] else { return }
        texts[field] = nil
        if let parsed = Z2GoalCards.parse(text) { change(field, parsed) }
    }

    private func change(_ field: NutritionGoalField, _ raw: Double) {
        draft = Z2GoalCards.edit(field, raw, in: shown)
        // Kalorien oder Eiweiß danach geändert: Die Kohlenhydrate sind wieder nur Ausgleich.
        if field != .fat { carbsTyped = field == .carbs }
    }

    private func save() {
        if let field = focus { commit(field) }
        focus = nil
        guard let draft, let current = planStore.plan else { return }
        Z2GoalCards.save(draft, old: current, carbsTyped: carbsTyped, apply: { [planStore] in planStore.plan = $0 })
        self.draft = nil
        carbsTyped = false
        texts = [:]
    }
}
