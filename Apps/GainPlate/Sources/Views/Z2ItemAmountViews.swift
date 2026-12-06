import SwiftUI

/// GP-0045 (D215, Stufe 2): Bausteine des Mengen-Blatts im Foto-Ergebnis. Rechnung steht in `Z2ItemAmounts`.

/// Gramm-Feld je Bestandteil: tippen, Zahl eintragen, fertig. Übernommen wird beim Verlassen des Feldes.
struct Z2GramField: View {
    /// Gezeigte Gramm (Menge mal Portion mal Anteil).
    let shownGrams: Double
    let itemName: String
    let enabled: Bool
    /// Eingetragene Gramm; nil, wenn der Text keine gültige Zahl ist (dann springt das Feld zurück).
    let onCommit: (Double?) -> Void

    private var style: SurfaceStyle { SurfaceStyle.current }
    @State private var text = ""
    @FocusState private var focused: Bool

    var body: some View {
        HStack(spacing: style.spacing.xs) {
            TextField(T("p1.grams.placeholder"), text: $text)
                .keyboardType(.numbersAndPunctuation)
                .submitLabel(.done)
                .onSubmit { focused = false }
                .multilineTextAlignment(.trailing)
                .font(GPText.body.font.monospacedDigit())
                .focused($focused)
                .frame(minWidth: 56, maxWidth: 96)
            Text("g").font(GPText.caption.font).foregroundStyle(.secondary)
        }
        .padding(.horizontal, style.spacing.s)
        .frame(minHeight: 44)
        .background(RoundedRectangle(cornerRadius: style.buttonRadius).strokeBorder(style.secondaryText.color.opacity(0.5), lineWidth: 1))
        .opacity(enabled ? 1 : 0.5)
        .disabled(!enabled)
        .onAppear { text = shownGrams.whole }
        .onChange(of: shownGrams) { _, _ in
            if !focused { text = shownGrams.whole }
        }
        .onChange(of: focused) { _, isFocused in
            guard !isFocused else { return }
            let parsed = ItemGrams.parse(text)
            onCommit(parsed)
            if parsed == nil { text = shownGrams.whole }
        }
        .accessibilityLabel(T("p1.grams.a11y", itemName, shownGrams.whole))
    }
}

/// Schnellwahl „Weniger / Passt / Mehr“ unter dem Namen eines Bestandteils.
struct Z2NudgeRow: View {
    let itemName: String
    let selected: Z2ItemAmounts.Nudge?
    let enabled: Bool
    let onPick: (Z2ItemAmounts.Nudge) -> Void

    var body: some View {
        HStack(spacing: Z2PhotoContrast.chipSpacing(stage2: true)) {
            ForEach(Z2ItemAmounts.Nudge.allCases) { option in
                let on = selected == option
                Button {
                    onPick(option)
                } label: {
                    Text(T(option.titleKey))
                        .font(GPText.section.font)
                        .lineLimit(2)
                        .minimumScaleFactor(0.7)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .gpChoice(on)
                }
                .buttonStyle(.plain)
                .disabled(!enabled)
                .accessibilityLabel(T("s2.items.nudge.a11y", itemName, T(option.titleKey)))
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
        .opacity(enabled ? 1 : 0.5)
    }
}

/// Zeile „Summe“ unter der Liste: Gramm und, wenn Zahlen gezeigt werden dürfen, kcal. Ohne „ca.“ (steht an der großen Zahl).
struct Z2ItemSumRow: View {
    let sum: Z2ItemAmounts.Sum
    let showsNumbers: Bool
    /// „g“ oder „ml“ (Getränke in der Suche).
    var unit: String = "g"

    private var valueText: String {
        showsNumbers
            ? "\(sum.grams.whole) \(unit) · \(ApproxDisplay.itemKcalText(sum.kcal))"
            : "\(sum.grams.whole) \(unit)"
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(T("s2.items.sum")).font(GPText.section.font)
            Spacer(minLength: 8)
            Text(valueText)
                .font(GPText.body.font.monospacedDigit())
                .multilineTextAlignment(.trailing)
        }
        .frame(minHeight: 44)
        .accessibilityElement(children: .combine)
    }
}
