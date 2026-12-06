import SwiftUI
import UIKit

// Paket HG-0003 (Bauplan HG-1): zentrale Gestaltungswerte der nahen Fassung. Stufe 1 = nahe Fassung,
// Stufe 2 = eigene Gestaltung (erst nach Niels' Ja). Alle Bausteine unten lesen nur aus `SurfaceStyle.current`.
// Bisher nur in der Garantie-Warnung (`ItemEditView`) verdrahtet, und nur bei eingeschaltetem Schalter.
// Farben aus dem eigenen App-Symbol und Theme: Tintenblau 0x2B4C7E und Messing 0xB8893B (`Recipe.swift`, `icon_motif.py`).
// Nie-Liste (Leitbild-Inventar, Abschnitt 3): Blau nie als einzige Handlungsfarbe für „Hinzufügen“ (dafür Messing),
// Ablauf-Warnung nie als rotes Schild (dafür gebranntes Ocker `warningText`), keine farbigen Zwischensummen-Zeilen.

/// Eine Farbe als Hex-Paar (hell, dunkel). Rein rechnend, damit sie vergleichbar und testbar bleibt.
struct SurfaceColor: Equatable {
    let light: UInt32
    let dark: UInt32

    init(light: UInt32, dark: UInt32) {
        self.light = light
        self.dark = dark
    }

    /// Passt sich hell und dunkel an.
    var color: Color {
        let light = self.light
        let dark = self.dark
        return Color(uiColor: UIColor { traits in
            SurfaceColor.uiColor(traits.userInterfaceStyle == .dark ? dark : light)
        })
    }

    private static func uiColor(_ hex: UInt32) -> UIColor {
        UIColor(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}

/// Form der Haupt- und Nebenknöpfe.
enum SurfaceButtonShape: String, CaseIterable, Equatable {
    case capsule, rounded, square
}

/// Kartenstil: Schatten und/oder Rand.
struct SurfaceCardStyle: Equatable {
    var shadow: Bool
    var border: Bool
}

/// Abstandsleiste, aufsteigend.
struct SurfaceSpacing: Equatable {
    var xs: CGFloat
    var s: CGFloat
    var m: CGFloat
    var l: CGFloat
    var xl: CGFloat

    var scale: [CGFloat] { [xs, s, m, l, xl] }
}

struct SurfaceStyle: Equatable {
    // Flächen
    var background: SurfaceColor
    var card: SurfaceColor
    /// Rand und graue Fläche (Kapseln, Trennlinien).
    var cardBorder: SurfaceColor
    /// Zart tintenblaue Fläche, z. B. gewählter Raum oder Hinweis.
    var accentTint: SurfaceColor

    // Akzent
    /// Tintenblau: Füllung des Hauptknopfs, Fortschritt, Auswahl.
    var accent: SurfaceColor
    /// Tintenblau als Schrift (Verweise, „Ändern“) auf Karte, Grund und Grau-Fläche, mindestens 4,5:1.
    var accentText: SurfaceColor
    /// Schrift auf der zart tintenblauen Fläche, mindestens 4,5:1.
    var accentTextOnTint: SurfaceColor
    /// Messing wie die Haken im App-Symbol: Haken, Marken, Fläche des Hinzufügen-Knopfs (keine Schrift darauf außer `addButtonText`).
    var brass: SurfaceColor
    /// Messing als Schrift auf Karte und Grund, mindestens 4,5:1.
    var brassText: SurfaceColor

    // Warnung (Garantie abgelaufen): gebranntes Ocker, nie Rot.
    var warningText: SurfaceColor
    var warningTint: SurfaceColor
    var warningTextOnTint: SurfaceColor

    // Knöpfe
    var primaryButtonFill: SurfaceColor
    var primaryButtonText: SurfaceColor
    var secondaryButtonFill: SurfaceColor
    var secondaryButtonText: SurfaceColor
    /// „Hinzufügen“ in Messing, damit Blau nicht die einzige Handlungsfarbe ist (Nie-Liste).
    var addButtonFill: SurfaceColor
    var addButtonText: SurfaceColor

    // Schrift
    var primaryText: SurfaceColor
    var secondaryText: SurfaceColor
    /// Nebentext auf der Grau-Fläche (`cardBorder`): kräftiger als `secondaryText`, mindestens 4,5:1.
    var secondaryTextOnTint: SurfaceColor

    // Formen
    var cardRadius: CGFloat
    var buttonRadius: CGFloat
    var buttonShape: SurfaceButtonShape
    var cardStyle: SurfaceCardStyle
    var buttonHeight: CGFloat
    /// Eckenradius der Vorschaubilder in Raum- und Gegenstandslisten.
    var thumbnailRadius: CGFloat

    // Abstände
    var spacing: SurfaceSpacing

    // MARK: Fassungen

    /// Stufe 1, nahe Fassung: warm-helle Fläche wie Papier, weiße Karten mit feinem Rand, tintenblauer Hauptknopf,
    /// Messing für Haken und „Hinzufügen“, Ocker für die Ablauf-Warnung.
    static let stage1 = SurfaceStyle(
        background: SurfaceColor(light: 0xF6F5F2, dark: 0x000000),
        card: SurfaceColor(light: 0xFFFFFF, dark: 0x1C1C1E),
        cardBorder: SurfaceColor(light: 0xE8E4DC, dark: 0x38383A),
        accentTint: SurfaceColor(light: 0xE6ECF5, dark: 0x1E2A3D),
        accent: SurfaceColor(light: 0x2B4C7E, dark: 0x8FB0E0),
        accentText: SurfaceColor(light: 0x2B4C7E, dark: 0x8FB0E0),
        accentTextOnTint: SurfaceColor(light: 0x2B4C7E, dark: 0xA9C3EA),
        brass: SurfaceColor(light: 0xB8893B, dark: 0xD6A957),
        brassText: SurfaceColor(light: 0x7A5A1F, dark: 0xD6A957),
        warningText: SurfaceColor(light: 0x8F4A0E, dark: 0xF2A65A),
        warningTint: SurfaceColor(light: 0xFBEFE3, dark: 0x3A2614),
        warningTextOnTint: SurfaceColor(light: 0x7F410C, dark: 0xF7B676),
        primaryButtonFill: SurfaceColor(light: 0x2B4C7E, dark: 0x8FB0E0),
        primaryButtonText: SurfaceColor(light: 0xFFFFFF, dark: 0x0F1A2B),
        secondaryButtonFill: SurfaceColor(light: 0xFFFFFF, dark: 0x2C2C2E),
        secondaryButtonText: SurfaceColor(light: 0x2B4C7E, dark: 0x8FB0E0),
        addButtonFill: SurfaceColor(light: 0xB8893B, dark: 0xD6A957),
        addButtonText: SurfaceColor(light: 0x1F1A12, dark: 0x1F1A12),
        primaryText: SurfaceColor(light: 0x1A1C22, dark: 0xFFFFFF),
        secondaryText: SurfaceColor(light: 0x6B6B70, dark: 0xA1A1A6),
        secondaryTextOnTint: SurfaceColor(light: 0x5C5C61, dark: 0xB0B0B5),
        cardRadius: 14,
        buttonRadius: 12,
        buttonShape: .capsule,
        cardStyle: SurfaceCardStyle(shadow: false, border: true),
        buttonHeight: 50,
        thumbnailRadius: 8,
        spacing: SurfaceSpacing(xs: 4, s: 8, m: 16, l: 24, xl: 32)
    )

    /// Stufe 2: vorerst gleich Stufe 1; wird erst nach Niels' Ja umgestellt (eigene Gestaltung).
    static let stage2 = stage1

    /// Aktive Fassung. Vorerst immer Stufe 1.
    static var current: SurfaceStyle { stage1 }

    /// Alle Paare (Schrift, Fläche), die mindestens 4,5:1 erreichen müssen (Test `SurfaceContrastTests`).
    var textPairs: [(name: String, text: SurfaceColor, on: SurfaceColor)] {
        [
            ("primaryText/card", primaryText, card),
            ("primaryText/background", primaryText, background),
            ("primaryText/cardBorder", primaryText, cardBorder),
            ("secondaryText/card", secondaryText, card),
            ("secondaryText/background", secondaryText, background),
            ("secondaryTextOnTint/cardBorder", secondaryTextOnTint, cardBorder),
            ("secondaryTextOnTint/card", secondaryTextOnTint, card),
            ("accentText/card", accentText, card),
            ("accentText/background", accentText, background),
            ("accentText/cardBorder", accentText, cardBorder),
            ("accentTextOnTint/accentTint", accentTextOnTint, accentTint),
            ("brassText/card", brassText, card),
            ("brassText/background", brassText, background),
            ("warningText/card", warningText, card),
            ("warningText/background", warningText, background),
            ("warningText/cardBorder", warningText, cardBorder),
            ("warningTextOnTint/warningTint", warningTextOnTint, warningTint),
            ("primaryButtonText/primaryButtonFill", primaryButtonText, primaryButtonFill),
            ("secondaryButtonText/secondaryButtonFill", secondaryButtonText, secondaryButtonFill),
            ("addButtonText/addButtonFill", addButtonText, addButtonFill),
        ]
    }
}

// MARK: - Bausteine (lesen nur aus den Werten; noch in keiner Ansicht verwendet)

extension SurfaceStyle {
    /// Knopfform für Hintergrund und Rand.
    fileprivate var buttonClipShape: AnyShape {
        switch buttonShape {
        case .capsule: return AnyShape(Capsule())
        case .rounded: return AnyShape(RoundedRectangle(cornerRadius: buttonRadius, style: .continuous))
        case .square: return AnyShape(Rectangle())
        }
    }
}

private struct SurfaceCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        let style = SurfaceStyle.current
        let shape = RoundedRectangle(cornerRadius: style.cardRadius, style: .continuous)
        content
            .padding(style.spacing.m)
            .background(style.card.color, in: shape)
            .overlay(
                shape.strokeBorder(style.cardBorder.color, lineWidth: style.cardStyle.border ? 1 : 0)
            )
            .shadow(color: Color.black.opacity(style.cardStyle.shadow ? 0.06 : 0), radius: 8, x: 0, y: 2)
    }
}

extension View {
    /// Karte im Stil der nahen Fassung.
    func surfaceCard() -> some View { modifier(SurfaceCardModifier()) }
}

/// Hauptknopf der nahen Fassung: breit, tintenblau gefüllt.
struct SurfacePrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        let style = SurfaceStyle.current
        configuration.label
            .font(.headline)
            .foregroundColor(style.primaryButtonText.color)
            .frame(maxWidth: .infinity, minHeight: style.buttonHeight)
            .background(style.primaryButtonFill.color, in: style.buttonClipShape)
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Nebenknopf der nahen Fassung: helle Fläche, tintenblaue Schrift, gleiche Form.
struct SurfaceSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        let style = SurfaceStyle.current
        configuration.label
            .font(.headline)
            .foregroundColor(style.secondaryButtonText.color)
            .frame(maxWidth: .infinity, minHeight: style.buttonHeight)
            .background(style.secondaryButtonFill.color, in: style.buttonClipShape)
            .overlay(style.buttonClipShape.stroke(style.cardBorder.color, lineWidth: 1))
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Hinzufügen-Knopf der nahen Fassung: Messing-Fläche, dunkle Schrift, gleiche Form.
struct SurfaceAddButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        let style = SurfaceStyle.current
        configuration.label
            .font(.headline)
            .foregroundColor(style.addButtonText.color)
            .frame(maxWidth: .infinity, minHeight: style.buttonHeight)
            .background(style.addButtonFill.color, in: style.buttonClipShape)
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}
