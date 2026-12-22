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
        let style = SurfaceStyle.current
        let rows = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 0))
        // Grundstil „Preisauszeichner“ (14.12.2026, Platz 1 „Laufband und Etiketten“): die vier Stationen als ein
        // zusammenhängendes Band mit Trennlinien statt einzelner Kacheln; die gewählte Station ist farbig gefüllt.
        VStack(alignment: .leading, spacing: 4) {
            rows {
                ForEach(Array(StackFilter.heroFilters.enumerated()), id: \.element) { index, filter in
                    if index > 0 {
                        Rectangle().fill(style.lineColor.color)
                            .frame(width: large ? nil : style.lineWidth, height: large ? style.lineWidth : nil)
                    }
                    cell(filter, count: counts[filter] ?? 0, large: large)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .clipShape(shape)
            .overlay(shape.strokeBorder(style.lineColor.color, lineWidth: style.lineWidth))
            // Mit „Inserate ansehen“ darunter erklärt sich das Band selbst (Bilder 22.12.: zu viele kleine Sätze über den Teilen).
            if !merged { Text(T("stack.flow.caption")).textRole(.note).foregroundStyle(Color.quietText)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityHidden(true) }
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
                    .font(WWFont.figure(26, relativeTo: .title2))
                    .foregroundStyle(selected ? Color.onAccentText
                                     : (filter == .toCheck && count > 0 ? Color.openText : Color.primary))
                Text(filter.tileLabel(merged: merged))
                    .textRole(.note)
                    .fontWeight(.semibold)
                    .foregroundStyle(selected ? Color.onAccentText : ToneContrast.labelOnFilter(selected: false))
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .frame(minHeight: PremiumMetrics.tapTarget)
            // Gewählte Station deckend in der Hauptfarbe, Schrift darauf mindestens 4,5:1 (wie der Hauptknopf).
            .background(selected ? theme.accent : Color.clear)
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(filter.accessibilityLabel(count: count, merged: merged))
        .accessibilityHint(T(selected ? "stack.filter.hint.again" : "stack.filter.hint"))
        .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
    }
}
