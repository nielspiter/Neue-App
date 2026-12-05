import SwiftUI
import PhotoCore

/// Kopf der Mahlzeit-Ansicht auf der neuen Oberfläche (D27, Leitbild): große Kalorienzahl und drei Nährwerte
/// mit ihren Farben. Schätzungen gerundet, ohne „ca.“ (das eine „ca.“ steht unter „Herkunft“, Prüfliste P3).
struct NewMealSummaryHeader: View {
    let meal: Meal
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            HStack(alignment: .firstTextBaseline, spacing: style.spacing.xs) {
                Text(kcalText)
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundColor(style.primaryText.color)
                Text("kcal")
                    .font(.headline)
                    .foregroundColor(style.secondaryText.color)
            }
            HStack(spacing: style.spacing.s) {
                part(.protein, meal.protein, T("macro.protein"))
                part(.carbs, meal.carbs, T("macro.carbs"))
                part(.fat, meal.fat, T("macro.fat"))
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var kcalText: String {
        // Gerundet ohne „ca.“: das eine „ca.“ dieser Seite steht unter „Herkunft“ (Prüfliste P3).
        meal.isEstimate ? ApproxDisplay.kcal(meal.kcal).whole : meal.kcal.whole
    }

    private func part(_ macro: SurfaceMacro, _ grams: Double, _ title: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Circle().fill(style.accent(for: macro).color).frame(width: 8, height: 8)
                Text(title).font(.caption).foregroundColor(style.secondaryText.color).lineLimit(1)
            }
            Text(meal.isEstimate ? ApproxDisplay.tileGramsText(grams) : "\(grams.whole) g")
                .font(.headline).monospacedDigit()
                .foregroundColor(style.primaryText.color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
