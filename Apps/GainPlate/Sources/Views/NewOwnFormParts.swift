import SwiftUI
import PhotoCore

/// GP-0047 (D217): Bausteine der neuen Formulare „Eigene Mahlzeit“ und „Eigenes Lebensmittel“.

/// Zahlenfeld mit Einheit: Name links, Zahl und Einheit rechts; bei sehr großer Schrift untereinander.
/// Tippfläche mindestens 44 pt, Vorlesetext „Name, Einheit“.
struct NewUnitField: View {
    let title: String
    @Binding var value: Double?
    let unit: String
    var decimals: ClosedRange<Int> = 0...1
    var decimalKeyboard: Bool = true

    @Environment(\.dynamicTypeSize) private var typeSize
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: style.spacing.xs) {
                label
                HStack(spacing: style.spacing.s) { field; unitText }
            }
            .frame(minHeight: 44)
        } else {
            HStack(spacing: style.spacing.s) {
                label
                Spacer(minLength: style.spacing.s)
                field
                unitText
            }
            .frame(minHeight: 44)
        }
    }

    private var label: some View {
        Text(title)
            .foregroundColor(style.primaryText.color)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var field: some View {
        TextField("0", value: $value, format: .number.precision(.fractionLength(decimals)))
            .keyboardType(decimalKeyboard ? .decimalPad : .numberPad)
            .multilineTextAlignment(.trailing)
            .font(.system(.body, design: style.numberDesign).monospacedDigit())
            .frame(minWidth: 72, maxWidth: 130, minHeight: 44)
            .accessibilityLabel("\(title), \(unit)")
    }

    private var unitText: some View {
        Text(unit)
            .foregroundColor(style.secondaryText.color)
            .frame(minWidth: 32, alignment: .leading)
            .accessibilityHidden(true)
    }
}

/// Hauptknopf unten im Formular. Solange etwas fehlt, ist er aus und der Grund steht darüber (ohne Wertung).
struct NewFormMainButton: View {
    let title: String
    let enabled: Bool
    let hint: String?
    let action: () -> Void

    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        VStack(spacing: style.spacing.s) {
            if !enabled, let hint {
                Text(hint)
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button(title, action: action)
                .buttonStyle(SurfacePrimaryButtonStyle())
                .disabled(!enabled)
                .opacity(enabled ? 1 : 0.45)
        }
        .padding(.horizontal, style.spacing.m)
        .padding(.vertical, style.spacing.s)
        .frame(maxWidth: .infinity)
        .background(style.background.color)
    }
}

extension View {
    /// Karten-Zeilen der neuen Formulare: Kartenfarbe statt System-Grau.
    func newFormCard() -> some View { listRowBackground(SurfaceStyle.current.card.color) }

    /// Seitenhintergrund der neuen Formulare (Formular mit Karten-Abschnitten).
    func newFormPage() -> some View {
        scrollContentBackground(.hidden).background(SurfaceStyle.current.background.color)
    }
}
