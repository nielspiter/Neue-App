import SwiftUI
import PhotoCore

/// WW-0079 (nur mit `NewSurface.isOn`): Die Zahlen im Kopf des Stapels sind selbst die Filter (Niels' Video 7.12.: die
/// Reiter darunter wirkten doppelt). Antippen zeigt nur diesen Stand, noch einmal antippen wieder alle
/// (`StackFilter.tapped`). Bewegung nur über `WWMotion`, Schrift nur in den Rollen „Zahl“ und „Zusatz“.
struct StackCountFilters: View {
    @Environment(\.theme) private var theme
    @Environment(\.dynamicTypeSize) private var typeSize
    let counts: [StackFilter: Int]
    let selection: StackFilter
    /// WW-0277 (Video 10.12.): erste Kachel „Angebot prüfen und einstellen“ (`Video12Overview`). Steht vor `onSelect`,
    /// damit der nachgestellte Block weiter `onSelect` füllt.
    var merged = false
    let onSelect: (StackFilter) -> Void

    var body: some View {
        let large = typeSize.isAccessibilitySize
        let rows = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(spacing: 4))
        rows {
            ForEach(StackFilter.heroFilters) { filter in
                cell(filter, count: counts[filter] ?? 0, large: large)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(T("stack.filter.title"))
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: SurfaceStyle.current.buttonRadius, style: .continuous)
    }

    private func cell(_ filter: StackFilter, count: Int, large: Bool) -> some View {
        let selected = filter == selection
        return Button {
            Haptics.tick()
            // Leitfaden Stufe C: Auswahl und Wertwechsel über `WWMotion`, ohne eigene Animation.
            WWMotion.change { onSelect(filter.tapped(current: selection)) }
        } label: {
            let cell = large ? AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
                             : AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            cell {
                Text("\(count)")
                    .textRole(.figure)
                    .foregroundStyle(filter == .toCheck && count > 0 ? Color.openText : Color.primary)
                Text(filter.tileLabel(merged: merged))
                    .textRole(.note)
                    .foregroundStyle(ToneContrast.labelOnFilter(selected: selected))
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: PremiumMetrics.tapTarget, alignment: .leading)
            // WW-0105: gewählte Fläche deckend getönt (Zusatztext sonst nur knapp 4:1).
            .background(shape.fill(selected ? ToneContrast.selectedFill(accent: theme.accent) : AnyShapeStyle(Color.clear)))
            .overlay(shape.stroke(selected ? theme.accent : Color.clear, lineWidth: 1))
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(filter.accessibilityLabel(count: count, merged: merged))
        .accessibilityHint(T(selected ? "stack.filter.hint.again" : "stack.filter.hint"))
        .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
    }
}
