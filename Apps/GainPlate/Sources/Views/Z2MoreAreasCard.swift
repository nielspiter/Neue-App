import SwiftUI
import PhotoCore

/// GP-0173: Liste „Weitere Auswertungen“ unten auf „Fortschritt“ der Stufe 2 (Regel `Z2MoreAreas`). Jede Zeile öffnet
/// den vorhandenen Bereich über `NavigationLink(value:)` (Ziel `progressDestinations()` der Seite).
/// Farben und Maße nur über `SurfaceStyle.current`.
struct Z2MoreAreasCard: View {
    let gate: GateState
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        let areas: [ProgressArea] = Z2MoreAreas.areas(gate: gate)
        if !areas.isEmpty {
            VStack(alignment: .leading, spacing: style.spacing.s) {
                Text(T("casc3.prog.more"))
                    .font(.headline)
                    .foregroundColor(style.primaryText.color)
                    .accessibilityAddTraits(.isHeader)
                ForEach(areas) { area in
                    NavigationLink(value: area) { row(area) }
                        .buttonStyle(.plain)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .surfaceCard()
        }
    }

    private func row(_ area: ProgressArea) -> some View {
        HStack(spacing: style.spacing.s) {
            Image(systemName: area.systemImage)
                .font(.body)
                .foregroundColor(style.secondaryText.color)
                .frame(minWidth: 28)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: style.spacing.xs) {
                Text(area.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(style.primaryText.color)
                Text(area.purpose)
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundColor(style.secondaryText.color)
                .accessibilityHidden(true)
        }
        .frame(minHeight: 44)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
