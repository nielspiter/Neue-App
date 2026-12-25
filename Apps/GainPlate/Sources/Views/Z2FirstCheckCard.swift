import SwiftUI
import PhotoCore

/// GP-0183: Karte „Erster Wochen-Abgleich“ auf „Fortschritt“ der Stufe 2 (Regel `Z2FirstCheck`). Ein ruhiger Balken
/// aus Tagesstücken, ein Satz, keine Wertung. Farben und Maße nur über `SurfaceStyle.current`.
struct Z2FirstCheckCard: View {
    let state: Z2FirstCheck.State
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        let done: Int = Int((Z2FirstCheck.progress(state) * Double(Z2FirstCheck.totalDays)).rounded())
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("gp183.title"))
                .font(.headline)
                .foregroundColor(style.primaryText.color)
            Text(Z2FirstCheck.line(state))
                .font(.subheadline)
                .foregroundColor(style.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: style.spacing.xs) {
                ForEach(0..<Z2FirstCheck.totalDays, id: \.self) { index in
                    Capsule()
                        .fill(index < done ? style.kcalAccent.color : style.cardBorder.color)
                        .frame(height: 6)
                }
            }
            .accessibilityHidden(true)
            Text(T("gp183.note"))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
        .accessibilityElement(children: .combine)
    }
}
