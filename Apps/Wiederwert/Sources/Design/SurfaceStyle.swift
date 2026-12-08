import SwiftUI
import UIKit

// Paket WW-0002 (Bauplan WW-1): zentrale Gestaltungswerte der nahen Fassung. Stufe 1 = nahe Fassung,
// Stufe 2 = eigene Gestaltung (erst nach Niels' Ja). Alle Bausteine unten lesen nur aus `SurfaceStyle.current`.
// Noch in keiner Ansicht verdrahtet; die bisherige Oberfläche bleibt unverändert.
// Farbe: Violett wie das Wiederwert-Symbol (0x5B3DF5), nie Kleinanzeigen-Grün oder Vinted-Türkis (Leitbild, „Nie ähnlich“).

/// Eine Farbe als Hex-Paar (hell, dunkel). Rein rechnend, damit sie vergleichbar und testbar bleibt.
struct SurfaceColor: Equatable {
    let light: UInt32
    let dark: UInt32
    /// WW-0112: Werte für „Erhöhter Kontrast“ (Bedienungshilfen). `nil` = wie sonst.
    let lightHigh: UInt32?
    let darkHigh: UInt32?

    init(light: UInt32, dark: UInt32, lightHigh: UInt32? = nil, darkHigh: UInt32? = nil) {
        self.light = light
        self.dark = dark
        self.lightHigh = lightHigh
        self.darkHigh = darkHigh
    }

    /// Wert für Erscheinungsbild und Kontrast-Einstellung (reine Regel für Tests).
    func resolved(dark isDark: Bool, highContrast: Bool) -> UInt32 {
        if isDark { return highContrast ? (darkHigh ?? dark) : dark }
        return highContrast ? (lightHigh ?? light) : light
    }

    /// Passt sich hell und dunkel an; bei „Erhöhter Kontrast“ die kräftigeren Werte.
    var color: Color {
        let value = self
        return Color(uiColor: UIColor { traits in
            SurfaceColor.uiColor(value.resolved(dark: traits.userInterfaceStyle == .dark,
                                                highContrast: traits.accessibilityContrast == .high))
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

    /// WW-0024: der Zwischenabstand zwischen `s` und `m` (12), den mehrere Ansichten brauchten und bisher als `s + xs` rechneten.
    var cozy: CGFloat { s + xs }
}

struct SurfaceStyle: Equatable {
    // Flächen
    var background: SurfaceColor
    var card: SurfaceColor
    /// Rand und graue Fläche (Kapseln, Trennlinien).
    var cardBorder: SurfaceColor
    /// Zart violette Fläche, z. B. gewählte Preisart oder Hinweis.
    var accentTint: SurfaceColor

    // Akzent
    /// Violett: Füllung des Hauptknopfs, Fortschritt, Auswahl.
    var accent: SurfaceColor
    /// Violett als Schrift (Verweise, „Ändern“) auf Karte, Grund und Grau-Fläche, mindestens 4,5:1.
    var accentText: SurfaceColor
    /// Schrift auf der zart violetten Fläche, mindestens 4,5:1.
    var accentTextOnTint: SurfaceColor

    // Knöpfe
    var primaryButtonFill: SurfaceColor
    var primaryButtonText: SurfaceColor
    var secondaryButtonFill: SurfaceColor
    var secondaryButtonText: SurfaceColor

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
    /// Eckenradius der Vorschaubilder in der Fotoleiste (WW-2).
    var thumbnailRadius: CGFloat

    // Abstände
    var spacing: SurfaceSpacing

    // MARK: Fassungen

    /// Stufe 1, nahe Fassung: helle, leicht violett getönte Fläche, weiße Karten, violetter Hauptknopf.
    static let stage1 = SurfaceStyle(
        background: SurfaceColor(light: 0xF5F4F8, dark: 0x000000),
        card: SurfaceColor(light: 0xFFFFFF, dark: 0x1C1C1E),
        cardBorder: SurfaceColor(light: 0xECEAF2, dark: 0x38383A),
        accentTint: SurfaceColor(light: 0xEEEAFE, dark: 0x2A2342),
        accent: SurfaceColor(light: 0x5B3DF5, dark: 0xA898FF),
        accentText: SurfaceColor(light: 0x5B3DF5, dark: 0xA898FF),
        accentTextOnTint: SurfaceColor(light: 0x4A2FD9, dark: 0xB9ADFF),
        primaryButtonFill: SurfaceColor(light: 0x5B3DF5, dark: 0xA898FF),
        primaryButtonText: SurfaceColor(light: 0xFFFFFF, dark: 0x14112B),
        secondaryButtonFill: SurfaceColor(light: 0xFFFFFF, dark: 0x2C2C2E),
        secondaryButtonText: SurfaceColor(light: 0x5B3DF5, dark: 0xA898FF),
        primaryText: SurfaceColor(light: 0x15131C, dark: 0xFFFFFF),
        // WW-0112: Zweittext bei „Erhöhter Kontrast“ mindestens 7:1 auf allen Flächen.
        secondaryText: SurfaceColor(light: 0x6B6B70, dark: 0xA1A1A6, lightHigh: 0x48484D, darkHigh: 0xD1D1D6),
        secondaryTextOnTint: SurfaceColor(light: 0x5C5C61, dark: 0xB0B0B5, lightHigh: 0x404045, darkHigh: 0xD1D1D6),
        // WW-0026 (Leitfaden Frage 17): höchstens drei Eckenradien, dieselben wie im Kern (`PremiumMetrics`: Karte 16,
        // Taste 12, kleines Bild 8; vorher Taste 14 und Vorschaubild 10). Keine Schatten auf Listen: Karten mit feinem Rand.
        cardRadius: 16,
        buttonRadius: 12,
        buttonShape: .rounded,
        cardStyle: SurfaceCardStyle(shadow: false, border: true),
        buttonHeight: 52,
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
            ("primaryButtonText/primaryButtonFill", primaryButtonText, primaryButtonFill),
            ("secondaryButtonText/secondaryButtonFill", secondaryButtonText, secondaryButtonFill),
        ]
    }
}

// MARK: - Bausteine (lesen nur aus den Werten; noch in keiner Ansicht verwendet)

extension SurfaceStyle {
    /// WW-0024: Hauptknöpfe sind nie niedriger als 44 pt (Tippfläche), auch wenn ein Stil weniger vorgibt.
    static let minButtonHeight: CGFloat = 44

    /// Höhe, die Haupt- und Nebenknopf wirklich verwenden: der Wert aus `buttonHeight`, mindestens `minButtonHeight`.
    var effectiveButtonHeight: CGFloat { max(buttonHeight, SurfaceStyle.minButtonHeight) }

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

/// Hauptknopf der nahen Fassung: breit, violett gefüllt.
/// WW-0106 (Nr. 40): eigenes Aussehen für „gesperrt“ und Innenabstand, damit lange Texte bei großer Schrift nicht anstoßen.
struct SurfacePrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        SurfacePrimaryButtonBody(configuration: configuration)
    }

    /// Farben je Zustand (reine Regel für Tests): gesperrt Fläche `cardBorder`, Schrift `secondaryText`.
    static func colors(enabled: Bool, style: SurfaceStyle = .current) -> (fill: SurfaceColor, text: SurfaceColor) {
        enabled ? (style.primaryButtonFill, style.primaryButtonText) : (style.cardBorder, style.secondaryText)
    }
}

private struct SurfacePrimaryButtonBody: View {
    @Environment(\.isEnabled) private var isEnabled
    let configuration: ButtonStyleConfiguration

    var body: some View {
        let style = SurfaceStyle.current
        let colors = SurfacePrimaryButtonStyle.colors(enabled: isEnabled, style: style)
        configuration.label
            .font(.headline)
            .multilineTextAlignment(.center)
            .foregroundColor(colors.text.color)
            .padding(.horizontal, style.spacing.m)
            .frame(maxWidth: .infinity, minHeight: style.effectiveButtonHeight)
            .background(colors.fill.color, in: style.buttonClipShape)
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Nebenknopf der nahen Fassung: helle Fläche, violette Schrift, gleiche Form.
struct SurfaceSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        let style = SurfaceStyle.current
        configuration.label
            .font(.headline)
            .foregroundColor(style.secondaryButtonText.color)
            .frame(maxWidth: .infinity, minHeight: style.effectiveButtonHeight)
            .background(style.secondaryButtonFill.color, in: style.buttonClipShape)
            .overlay(style.buttonClipShape.stroke(style.cardBorder.color, lineWidth: 1))
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// WW-0024: gemeinsame Hauptknopf-Ansicht der neuen Oberfläche (Höhe mindestens `SurfaceStyle.minButtonHeight`).
/// Wer einen Hauptknopf der neuen Oberfläche braucht, nimmt diese Ansicht statt eigener Rahmen.
struct SurfacePrimaryButton<Label: View>: View {
    let action: () -> Void
    @ViewBuilder let label: () -> Label

    var body: some View {
        Button(action: action, label: label)
            .buttonStyle(SurfacePrimaryButtonStyle())
    }
}
