import SwiftUI
import PhotoCore

// GP-0133 (Inventar Nr. 30): fertiger Plan in Stufe 2 mit direkt änderbaren Werten und aufklappbaren Mikronährstoffen.
// Regeln in `Z2PlanEdit` und `Z2PlanMicros`. Farben und Maße nur aus `SurfaceStyle`, Bewegung nur über `Z2Motion`.

/// Kalorien groß und Eiweiß, Kohlenhydrate, Fett als Kacheln mit Stift. Antippen öffnet das vorhandene Zahlen-Blatt
/// (`NewGoalValueSheet`); die Rechnung ist die der Tagesziel-Seite (`NutritionGoalEdit`).
struct Z2PlanTargetsGrid: View {
    let plan: GainPlan
    let onEdit: (NutritionGoalField) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        let values: NutritionGoalEdit.Values = NutritionGoalEdit.values(plan)
        let macros: [NutritionGoalField] = [.protein, .carbs, .fat]
        VStack(alignment: .leading, spacing: style.spacing.s) {
            tile(.kcal, values: values, large: true)
            let layout: AnyLayout = typeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(spacing: style.spacing.s))
                : AnyLayout(HStackLayout(spacing: style.spacing.s))
            layout {
                ForEach(macros) { field in
                    tile(field, values: values, large: false)
                }
            }
            Text(T("z2s.plan.tapToEdit"))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func tile(_ field: NutritionGoalField, values: NutritionGoalEdit.Values, large: Bool) -> some View {
        let text: String = newGoalText(field, values.value(field))
        return Button {
            onEdit(field)
        } label: {
            VStack(alignment: .leading, spacing: style.spacing.xs) {
                HStack(spacing: style.spacing.xs) {
                    Circle()
                        .fill(color(field))
                        .frame(width: 8, height: 8)
                        .accessibilityHidden(true)
                    Text(T(field.titleKey))
                        .font(.caption)
                        .foregroundColor(style.secondaryTextOnTint.color)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Spacer(minLength: 0)
                    Image(systemName: "pencil")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(style.secondaryTextOnTint.color)
                }
                Text(text)
                    .font(large ? .largeTitle.weight(.bold) : .headline)
                    .fontDesign(style.numberDesign)
                    .monospacedDigit()
                    .foregroundColor(style.primaryText.color)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .padding(style.spacing.s)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: style.cardRadius, style: .continuous).fill(style.cardBorder.color))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T(field.titleKey) + ": " + text)
        .accessibilityHint(T("z2s.plan.edit.hint"))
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

/// „Mikronährstoffe anzeigen“: aufklappbare Zeilen mit den vorhandenen Richtwerten und ihrer Quelle.
struct Z2PlanMicrosCard: View {
    let plan: GainPlan
    @AppStorage(NutrientTargets.storageKey) private var overridesRaw = ""
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var open = false

    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        let rows: [Z2PlanMicros.Row] = Z2PlanMicros.rows(plan: plan, overridesRaw: overridesRaw)
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Button {
                Z2Motion.change(reduceMotion: reduceMotion) { open.toggle() }
            } label: {
                HStack(spacing: style.spacing.s) {
                    Text(T(open ? "z2s.plan.micros.hide" : "z2s.plan.micros.show"))
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Image(systemName: open ? "chevron.up" : "chevron.down")
                        .font(.footnote.weight(.semibold))
                        .foregroundColor(style.secondaryText.color)
                        .accessibilityHidden(true)
                }
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(T(open ? "z2s.plan.micros.open" : "z2s.plan.micros.closed"))
            if open {
                ForEach(rows, id: \.key) { row in
                    HStack(alignment: .firstTextBaseline, spacing: style.spacing.s) {
                        Text(row.title).foregroundColor(style.secondaryText.color)
                        Spacer(minLength: style.spacing.s)
                        Text(row.value)
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(style.primaryText.color)
                            .multilineTextAlignment(.trailing)
                    }
                    .font(.subheadline)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityElement(children: .combine)
                }
                Text(T("z2s.plan.micros.source"))
                    .font(.caption)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
