import SwiftUI
import UIKit

// Zentrale Gestaltungswerte der neuen Oberfläche von Zutatenklar (Paket ZK-0004).
// Noch in keiner Ansicht verdrahtet; die Ansichten folgen in späteren Paketen hinter dem Schalter `NewSurface`.
//
// Herkunft der Werte: Tintenblau, Bernstein, Eckenradius 14 und runde Knopfform stammen aus `AppRecipe.theme`
// (Recipe.swift), die Ampelfarben aus `Verdict.color` (Components.swift). Als Vorschlag für die neue Oberfläche
// neu sind nur Flächen (Hintergrund/Karte: iOS-Systemgrau, hell und dunkel), der Kartenradius 20 (wie die Hülle in
// RootView) und die Abstandsleiste; sie sind unten mit „Vorschlag“ gekennzeichnet.

/// Eine Farbe als Hex-Paar (hell, dunkel). Rein rechnend, damit sie vergleichbar und testbar bleibt.
struct SurfaceColor: Equatable {
    let light: UInt32
    let dark: UInt32

    /// Passt sich hell und dunkel an.
    var color: Color {
        Color(UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255,
                           green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255,
                           alpha: 1)
        })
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
    // Farben
    var background: SurfaceColor
    var card: SurfaceColor
    var cardBorder: SurfaceColor
    var accent: SurfaceColor
    var accentSecondary: SurfaceColor
    var onAccent: SurfaceColor
    var primaryText: SurfaceColor
    var secondaryText: SurfaceColor
    /// Ampel (wie `Verdict.color`): passt, unklar, Konflikt.
    var fits: SurfaceColor
    var unclear: SurfaceColor
    var conflicts: SurfaceColor

    // Formen
    var cardRadius: CGFloat
    var buttonRadius: CGFloat
    var buttonShape: SurfaceButtonShape
    var cardStyle: SurfaceCardStyle
    var buttonHeight: CGFloat

    // Abstände
    var spacing: SurfaceSpacing

    /// Die Fassung der neuen Oberfläche.
    static let standard = SurfaceStyle(
        // Aus dem Rezept (Stil „Klar und kühl“): Kobaltblau (hell/dunkel wie `AppRecipe.ink`), Gelb wie `AppRecipe.signal`.
        accent: SurfaceColor(light: 0x1F4FD8, dark: 0x6B8CFF),
        accentSecondary: SurfaceColor(light: 0xB58000, dark: 0xFFC414),
        onAccent: SurfaceColor(light: 0xFFFFFF, dark: 0x0B1626),
        // Aus `Verdict.color` (0,18/0,52/0,33 usw. in Hex).
        fits: SurfaceColor(light: 0x2E8554, dark: 0x2E8554),
        unclear: SurfaceColor(light: 0xCC8C12, dark: 0xCC8C12),
        conflicts: SurfaceColor(light: 0xBF2E26, dark: 0xBF2E26)
    )

    init(accent: SurfaceColor, accentSecondary: SurfaceColor, onAccent: SurfaceColor,
         fits: SurfaceColor, unclear: SurfaceColor, conflicts: SurfaceColor) {
        // Vorschlag: iOS-Systemgrau als Flächen, damit hell/dunkel ohne neue Farben stimmt.
        background = SurfaceColor(light: 0xF2F2F7, dark: 0x000000)
        card = SurfaceColor(light: 0xFFFFFF, dark: 0x1C1C1E)
        cardBorder = SurfaceColor(light: 0xE5E5EA, dark: 0x38383A)
        primaryText = SurfaceColor(light: 0x111111, dark: 0xFFFFFF)
        secondaryText = SurfaceColor(light: 0x5C5C61, dark: 0xB0B0B5)
        self.accent = accent
        self.accentSecondary = accentSecondary
        self.onAccent = onAccent
        self.fits = fits
        self.unclear = unclear
        self.conflicts = conflicts
        // Aus dem Rezept: Eckenradius 14, Knopfform „rounded“.
        buttonRadius = 14
        buttonShape = .rounded
        // Vorschlag: Karten wie die Hülle in RootView (Radius 20), mit Schatten statt Rand; Knopfhöhe 52.
        cardRadius = 20
        cardStyle = SurfaceCardStyle(shadow: true, border: false)
        buttonHeight = 52
        spacing = SurfaceSpacing(xs: 4, s: 8, m: 16, l: 24, xl: 32)
    }

    /// Aktive Fassung der Werte (heute nur eine).
    static var current: SurfaceStyle { standard }
}

// MARK: - Bausteine (lesen nur aus den Werten)

extension SurfaceStyle {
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
            .overlay(shape.strokeBorder(style.cardBorder.color, lineWidth: style.cardStyle.border ? 1 : 0))
            .shadow(color: Color.black.opacity(style.cardStyle.shadow ? 0.06 : 0), radius: 8, x: 0, y: 2)
    }
}

extension View {
    /// Karte im Stil der neuen Oberfläche.
    func surfaceCard() -> some View { modifier(SurfaceCardModifier()) }
}

/// Hauptknopf: breit, gefüllt.
struct SurfacePrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        let style = SurfaceStyle.current
        configuration.label
            .font(.headline)
            .foregroundColor(style.onAccent.color)
            .frame(maxWidth: .infinity, minHeight: style.buttonHeight)
            .background(style.accent.color, in: style.buttonClipShape)
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Nebenknopf: Kartenfläche mit Rand, gleiche Form.
struct SurfaceSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        let style = SurfaceStyle.current
        configuration.label
            .font(.headline)
            .foregroundColor(style.primaryText.color)
            .frame(maxWidth: .infinity, minHeight: style.buttonHeight)
            .background(style.card.color, in: style.buttonClipShape)
            .overlay(style.buttonClipShape.stroke(style.cardBorder.color, lineWidth: 1))
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}
