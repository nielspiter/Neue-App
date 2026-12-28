import SwiftUI
import PhotoCore

/// Kopf der Mahlzeit-Ansicht auf der neuen Oberfläche (D27, Leitbild): große Kalorienzahl und drei Nährwerte
/// mit ihren Farben. Schätzungen gerundet, ohne „ca.“ (das eine „ca.“ steht unter „Herkunft“, Prüfliste P3).
/// Auch im Mengen-Blatt (D34) mit festen Werten.
struct NewMealSummaryHeader: View {
    /// GP-0214: große Anzeigezahl wächst mit der eingestellten Schriftgröße (vorher feste 40 pt).
    @ScaledMetric(relativeTo: .largeTitle) private var gp214Big40: CGFloat = 40
    let kcal: Double
    let protein: Double
    let carbs: Double
    let fat: Double
    let isEstimate: Bool
    /// D56: Änderung gegenüber der Ausgangsmenge („−38“), nur im Mengen-Blatt.
    var kcalDelta: Double? = nil
    /// Nachprüfung 28.12. (K4): Nährwerte ohne Angabe („keine Angabe“ statt „0 g“).
    var missing: Set<SurfaceMacro> = []

    init(meal: Meal) {
        self.init(kcal: meal.kcal, protein: meal.protein, carbs: meal.carbs, fat: meal.fat, isEstimate: meal.isEstimate,
                  missing: meal.missingMacros)
    }

    init(kcal: Double, protein: Double, carbs: Double, fat: Double, isEstimate: Bool, kcalDelta: Double? = nil,
         missing: Set<SurfaceMacro> = []) {
        self.missing = missing
        self.kcalDelta = kcalDelta
        self.kcal = kcal
        self.protein = protein
        self.carbs = carbs
        self.fat = fat
        self.isEstimate = isEstimate
    }
    private var style: SurfaceStyle { SurfaceStyle.current }
    @Environment(\.dynamicTypeSize) private var typeSize
    /// GP-0339: Vorschau „Eigener Ergebnis-Kopf“ (nur Stufe 2): Nährwerte als ein geteilter Balken.
    @AppStorage(Z2PreviewFlags.resultHeadKey) private var previewResultHead = false
    /// GP-0053 (D223): nur Stufe 2 und nur bei den größten Schriftstufen untereinander; sonst unverändert.
    private var stacked: Bool { SurfaceStyle.isStage2() && typeSize.isAccessibilitySize }

    @ViewBuilder private var parts: some View {
        part(.protein, protein, T("macro.protein"))
        part(.carbs, carbs, T("macro.carbs"))
        part(.fat, fat, T("macro.fat"))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            HStack(alignment: .firstTextBaseline, spacing: style.spacing.xs) {
                Text(kcalText)
                    .font(.system(size: gp214Big40, weight: .bold, design: .rounded))
                    .z2NumberLine(minScale: 0.6)
                    .monospacedDigit()
                    .foregroundColor(style.primaryText.color)
                Text("kcal")
                    .font(.headline)
                    .foregroundColor(style.secondaryText.color)
                if let label = NewMealSummaryHeader.deltaLabel(kcalDelta) {
                    Text(label)
                        .font(.caption.weight(.semibold))
                        .monospacedDigit()
                        .foregroundColor(style.secondaryTextOnTint.color)
                        .padding(.horizontal, style.spacing.s)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(style.cardBorder.color))
                }
            }
            if previewResultHead && SurfaceStyle.isStage2() {
                Z2MacroSplitBar(protein: protein, carbs: carbs, fat: fat, isEstimate: isEstimate)
            } else if stacked {
                VStack(spacing: style.spacing.s) { parts }
            } else {
                HStack(spacing: style.spacing.s) { parts }
            }
            if let note = MissingMacros.note(missing) {
                Text(note)
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var kcalText: String {
        // Gerundet ohne „ca.“: das eine „ca.“ dieser Seite steht unter „Herkunft“ (Prüfliste P3).
        isEstimate ? ApproxDisplay.kcal(kcal).whole : kcal.whole
    }

    private func part(_ macro: SurfaceMacro, _ grams: Double, _ title: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: style.spacing.xs) {
                Circle().fill(style.accent(for: macro).color).frame(width: 8, height: 8)
                Text(title).font(.caption).foregroundColor(style.secondaryText.color).lineLimit(stacked ? nil : 1)
            }
            Text(MissingMacros.text(macro, in: missing,
                                    else: isEstimate ? ApproxDisplay.tileGramsText(grams) : "\(grams.whole) g"))
                .font(missing.contains(macro) ? .subheadline : .headline).monospacedDigit()
                .foregroundColor(style.primaryText.color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// „+38“ oder „−38“; nichts bei weniger als 1 kcal Unterschied.
    static func deltaLabel(_ delta: Double?) -> String? {
        guard let delta, abs(delta) >= 1 else { return nil }
        let whole: Int = Int(delta.rounded())
        return whole > 0 ? "+\(whole)" : "\u{2212}\(abs(whole))"
    }
}
