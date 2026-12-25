import SwiftUI

/// GP-0319 (D27): Nährwerte im Foto-Ergebnis im Aufbau der neuen Oberfläche, wie der Kopf der Mahlzeit-Ansicht
/// (`NewMealSummaryHeader`): Farbpunkt, Name, Gramm, gleiche Farben wie überall in Stufe 2. Bei den größten
/// Schriftstufen untereinander. VoiceOver liest die Zeile als einen Satz. Nur Stufe 2; sonst bleiben die alten Kacheln.
struct Z2ResultMacros: View {
    let protein: Double
    let carbs: Double
    let fat: Double
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        Z2XxlStack(alignment: .top, spacing: style.spacing.s) {
            part(.protein, protein, T("macro.protein"))
            part(.carbs, carbs, T("macro.carbs"))
            part(.fat, fat, T("macro.fat"))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Z2ResultMacros.spoken(protein: protein, carbs: carbs, fat: fat))
    }

    private func part(_ macro: SurfaceMacro, _ grams: Double, _ title: String) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.xs) {
            HStack(spacing: style.spacing.xs) {
                Circle().fill(style.accent(for: macro).color).frame(width: 8, height: 8)
                Text(title)
                    .font(.caption)
                    .foregroundColor(style.secondaryText.color)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            Text(ApproxDisplay.tileGramsText(grams))
                .font(.headline)
                .monospacedDigit()
                .foregroundColor(style.primaryText.color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Ein Satz für VoiceOver: „Eiweiß 40 g, Kohlenhydrate 80 g, Fett 20 g“.
    static func spoken(protein: Double, carbs: Double, fat: Double) -> String {
        [(T("macro.protein"), protein), (T("macro.carbs"), carbs), (T("macro.fat"), fat)]
            .map { $0.0 + " " + ApproxDisplay.tileGramsText($0.1) }
            .joined(separator: ", ")
    }
}
