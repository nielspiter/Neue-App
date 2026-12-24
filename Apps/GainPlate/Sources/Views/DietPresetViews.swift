import SwiftUI
import PhotoCore

/// Paket P8 (Nr. 45): Vorlagen im Programm, unter dem Regler „Kohlenhydrate zu Fett“. Ein Tippen setzt nur den Regler;
/// danach lässt er sich frei weiter schieben. Die gewählte Vorlage ist markiert, eine eigene Aufteilung hat keine Marke.
struct DietPresetRow: View {
    /// Jetziger Anteil der Kohlenhydrate am Tag (0 bis 1).
    let share: Double
    /// Höchster Anteil, bei dem Fett noch 0,6 g je kg hat.
    let maxShare: Double
    /// Angebotene Vorlagen (`DietPreset.offered`).
    var presets: [DietPreset] = DietPreset.allCases
    let onPick: (DietPreset) -> Void

    private let columns: [GridItem] = [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)]

    var body: some View {
        let chosen: DietPreset? = DietPreset.matching(share: share, maxShare: maxShare).flatMap { presets.contains($0) ? $0 : nil }
        VStack(alignment: .leading, spacing: 8) {
            Text(T("p8.preset.title")).font(.subheadline.weight(.semibold))
            LazyVGrid(columns: columns, alignment: .leading, spacing: 8) {
                ForEach(presets) { preset in
                    tile(preset, selected: preset == chosen)
                }
            }
            if let chosen {
                Text(chosen.detail)
                    .font(.footnote).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                if chosen.isLimited(by: maxShare) {
                    Text(T("p8.preset.limited"))
                        .font(.footnote).foregroundStyle(Color.surfaceSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Text(T("p8.preset.note"))
                .font(.footnote).foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func tile(_ preset: DietPreset, selected: Bool) -> some View {
        Button {
            onPick(preset)
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(preset.title)
                    .font(.subheadline.weight(.semibold))
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
                Text(preset.splitText)
                    .font(.caption)
                    .monospacedDigit()
                    .foregroundStyle(Color.surfaceSecondary)
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(selected ? Color.primary : Color.secondary.opacity(0.25), lineWidth: selected ? 2 : 1)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("p8.preset.a11y", preset.title, String(preset.split.carbs), String(preset.split.fat)))
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
