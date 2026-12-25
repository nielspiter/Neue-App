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
        // GP-0380: klein in einer Zeile unter den Kalorien; wo das nicht passt, drei Spalten.
        ViewThatFits(in: .horizontal) {
            HStack(spacing: style.spacing.m) {
                short(protein, T("macro.protein"))
                short(carbs, T("macro.carbs"))
                short(fat, T("macro.fat"))
            }
            Z2XxlStack(alignment: .top, spacing: style.spacing.s) {
                part(protein, T("macro.protein"))
                part(carbs, T("macro.carbs"))
                part(fat, T("macro.fat"))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Z2ResultMacros.spoken(protein: protein, carbs: carbs, fat: fat))
    }

    private func short(_ grams: Double, _ title: String) -> some View {
        let value: Text = Text(verbatim: "\u{00A0}" + ApproxDisplay.tileGramsText(grams))
            .fontWeight(.semibold)
            .foregroundColor(style.primaryText.color)
        return (Text(title).foregroundColor(style.secondaryText.color) + value)
            .font(.subheadline)
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .fixedSize()
    }

    private func part(_ grams: Double, _ title: String) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.xs) {
            Text(title)
                .font(.subheadline)
                .foregroundColor(style.secondaryText.color)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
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
