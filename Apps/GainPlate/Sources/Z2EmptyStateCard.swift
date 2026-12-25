import SwiftUI

/// GP-0143 (D297): eine gemeinsame Karte für die leeren Zustände der Stufe 2 (D248) im Stil von GP-0121:
/// weiße Karte mit Schatten statt Rand, ein Kapsel-Knopf, Farben und Maße nur aus `SurfaceStyle`. Sie ändert weder Sätze
/// noch Knöpfe noch Wege; sie ersetzt nur das Aussehen (Today leer, Verlauf leer).
enum Z2EmptyStateCardSpec {
    /// Kantenlänge der runden Symbolfläche, zugleich die kleinste Tippfläche (≥ 44 pt).
    static let iconSide: CGFloat = 44

    /// Karte ohne Rand, mit Schatten (Stil von Stufe 1 und 2 seit GP-0121).
    static func usesShadowNotBorder(_ style: SurfaceStyle) -> Bool { style.cardStyle.shadow && !style.cardStyle.border }

    /// Knopf als Kapsel mindestens in der Höhe der Tippfläche.
    static func buttonIsCapsule(_ style: SurfaceStyle) -> Bool { style.buttonShape == .capsule && style.effectiveButtonHeight >= 44 }

    /// Ob der Knopf erscheint: nur mit Beschriftung und Aktion (Schutzfall und zahlenarm entscheidet der Aufrufer).
    static func showsButton(title: String?, hasAction: Bool) -> Bool { title != nil && hasAction }
}

struct Z2EmptyStateCard: View {
    let symbol: String
    let sentence: String
    var buttonTitle: String? = nil
    var buttonSymbol: String? = nil
    var action: (() -> Void)? = nil
    private let style = SurfaceStyle.current

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Z2XxlStack(alignment: .center, spacing: style.spacing.m) {
                if symbol == "fork.knife" {
                    // GP-0373: Essensseiten zeigen den leeren Teller statt eines Symbols im Kasten.
                    Z2EmptyPlate()
                } else {
                    Image(systemName: symbol)
                        .font(.title2)
                        .foregroundColor(style.secondaryText.color)
                        .frame(width: Z2EmptyStateCardSpec.iconSide, height: Z2EmptyStateCardSpec.iconSide)
                        .accessibilityHidden(true)
                }
                Text(sentence)
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let buttonTitle, let action {
                Button(action: action) {
                    if let buttonSymbol {
                        Label(buttonTitle, systemImage: buttonSymbol)
                    } else {
                        Text(buttonTitle)
                    }
                }
                .buttonStyle(SurfaceSecondaryButtonStyle())
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }
}
