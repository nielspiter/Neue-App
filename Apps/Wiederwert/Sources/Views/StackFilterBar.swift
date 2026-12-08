import SwiftUI
import PhotoCore

/// Paket WW-0036, nur mit `NewSurface.isOn`: Filter über der Stapel-Liste („Alle“, „Angaben prüfen“, „Übergeben“, „Online“,
/// „Verkauft“), je mit Zahl. Zahlen und Auswahl rechnet `StackFilter` (ohne Oberfläche testbar); hier wird nur gezeigt.
/// Tippflächen mindestens 44 pt; bei sehr großer Schrift stehen die Filter untereinander statt in einer Zeile zum Wischen.
struct StackFilterBar: View {
    @Environment(\.theme) private var theme
    @Environment(\.dynamicTypeSize) private var typeSize
    let counts: [StackFilter: Int]
    let selection: StackFilter
    let onSelect: (StackFilter) -> Void

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 8) { chips }
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) { chips }
                        .padding(.vertical, 4)
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(T("stack.filter.title"))
    }

    @ViewBuilder
    private var chips: some View {
        ForEach(StackFilter.allCases) { filter in
            chip(filter, count: counts[filter] ?? 0)
        }
    }

    /// Form der Filter: Tastenradius der nahen Fassung (`SurfaceStyle.buttonRadius`, 12 wie im Kern).
    private var chipShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: SurfaceStyle.current.buttonRadius, style: .continuous)
    }

    private func chip(_ filter: StackFilter, count: Int) -> some View {
        let selected = filter == selection
        return Button {
            guard !selected else { return }
            Haptics.tick()
            // Leitfaden Stufe C: Auswahl und Wertwechsel 0,18 Sekunden, ohne Nachfedern.
            WWMotion.change { onSelect(filter) }
        } label: {
            // WW-0060 (Leitfaden Fragen 15 und 16): Schrift nur in der Rolle „Zusatz“ (13 normal), Abstände aus der Leiste
            // 4, 8, 12. Die Auswahl zeigen Fläche, Rand und „ausgewählt“ für VoiceOver, nicht die Schriftstärke.
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(filter.label)
                    .textRole(.note)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Text("\(count)")
                    .textRole(.note)
                    .foregroundStyle(selected ? Color.primary : Color.quietText)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(minWidth: PremiumMetrics.tapTarget, minHeight: PremiumMetrics.tapTarget)
            .frame(maxWidth: typeSize.isAccessibilitySize ? .infinity : nil, alignment: .leading)
            // WW-0060 (Leitfaden Frage 17): Tastenradius der nahen Fassung statt Kapsel (sonst ein vierter Radius).
            .background(
                chipShape.fill(selected ? ToneContrast.selectedFill(accent: theme.accent) : AnyShapeStyle(Color.primary.opacity(0.06)))
            )
            .overlay(
                chipShape.strokeBorder(selected ? theme.accent : Color.clear, lineWidth: 1.5)
            )
            .contentShape(chipShape)
        }
        .buttonStyle(.plain)
        .foregroundStyle(Color.primary)
        // WW-0036: VoiceOver liest Name und Zahl („Online, 3 Teile“), dazu „ausgewählt“ beim aktiven Filter.
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(filter.accessibilityLabel(count: count))
        .accessibilityHint(T("stack.filter.hint"))
        .accessibilityAddTraits(.isButton)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
