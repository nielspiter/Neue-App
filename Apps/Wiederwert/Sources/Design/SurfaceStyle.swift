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

    /// Entwurf „Preisauszeichner“ (14.12.2026): Farbe und Stärke der Ränder von Karten, Etiketten und Laufband.
    /// `nil` = wie bisher `cardBorder` mit 1 pt (Stufe 1 bleibt unverändert).
    var line: SurfaceColor? = nil
    var lineWidth: CGFloat = 1
    /// Schriftwelt des Stils (`WWFont`): `true` = Titel in Bricolage Grotesque, Zahlen und Preise in DM Mono.
    var ownFonts: Bool = false

    // Design „Schaufenster“ (23.12.2026): Kamera-Knopf (die eine gefüllte Akzent-Fläche), runde Knöpfe über dem Foto,
    // gewählter Teil eines Umschalters.
    var accentFill = SurfaceColor(light: 0xB5179F, dark: 0xB5179F)
    var onAccent = SurfaceColor(light: 0xFFFFFF, dark: 0xFFFFFF)
    var floating = SurfaceColor(light: 0xFFFFFF, dark: 0x24262D)
    var segment = SurfaceColor(light: 0xFFFFFF, dark: 0x3E424C)
    /// Eingeschalteter Schalter: Tiefschwarz; dunkel ein mittleres Grau, damit der weiße Knopf darin sichtbar bleibt.
    var toggleOn = SurfaceColor(light: 0x111216, dark: 0x858B99)
    /// Rand nicht gewählter Auswahlknöpfe: kräftiger als die Haarlinie, damit man sieht, dass man tippen kann.
    var chipBorder = SurfaceColor(light: 0xD3D6DE, dark: 0x454954)
    /// Löschen (nur Schrift).
    var destructive = SurfaceColor(light: 0xC4242B, dark: 0xFF7A7A)

    /// Rand von Karten, Etiketten und Laufband.
    var lineColor: SurfaceColor { line ?? cardBorder }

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

    /// Grundstil „Preisauszeichner“ (Design-Abstimmung 14.12.2026, Platz 1 beider Claude-Bewerter, vorab freigegeben nach
    /// SOLL.md Nachtrag 18:15 A; Entwürfe und die vier anderen Grundstile in `Apps/Wiederwert/entwuerfe/`).
    /// Schwarz auf Weiß, ein Etiketten-Pink für Preise und Handlungen, harte 3-pt-Ecken, 1,5-pt-Linien statt Schatten.
    /// Kontraste (WCAG AA) im Test `SurfaceContrastTests`; Hauptknopf etwas dunkler als das Entwurfs-Pink (#E8175D hätte 4,46:1).
    static let priceTag = SurfaceStyle(
        background: SurfaceColor(light: 0xFFFFFF, dark: 0x0E0E0E),
        card: SurfaceColor(light: 0xFFFFFF, dark: 0x1A1A1A),
        cardBorder: SurfaceColor(light: 0xF0F0F0, dark: 0x333333),  // dunkel 1,38:1 zur Karte (Test Ränder ≥ 1,3)
        accentTint: SurfaceColor(light: 0xFDE7EF, dark: 0x3A1222),
        accent: SurfaceColor(light: 0xD0104F, dark: 0xFF5C93),
        accentText: SurfaceColor(light: 0xC70F4E, dark: 0xFF7AA8),
        accentTextOnTint: SurfaceColor(light: 0xA80C41, dark: 0xFFA3C4),
        primaryButtonFill: SurfaceColor(light: 0xD0104F, dark: 0xFF5C93),
        primaryButtonText: SurfaceColor(light: 0xFFFFFF, dark: 0x140A0E),
        secondaryButtonFill: SurfaceColor(light: 0xFFFFFF, dark: 0x1A1A1A),
        secondaryButtonText: SurfaceColor(light: 0x141414, dark: 0xEDEDED),
        primaryText: SurfaceColor(light: 0x141414, dark: 0xF5F5F5),
        secondaryText: SurfaceColor(light: 0x5A5A5A, dark: 0xA8A8A8, lightHigh: 0x3F3F3F, darkHigh: 0xD1D1D6),
        secondaryTextOnTint: SurfaceColor(light: 0x4F4F4F, dark: 0xB8B8B8, lightHigh: 0x3A3A3A, darkHigh: 0xD1D1D6),
        cardRadius: 3,
        buttonRadius: 3,
        buttonShape: .rounded,
        cardStyle: SurfaceCardStyle(shadow: false, border: true),
        buttonHeight: 54,
        thumbnailRadius: 3,
        spacing: SurfaceSpacing(xs: 4, s: 8, m: 16, l: 24, xl: 32),
        line: SurfaceColor(light: 0x141414, dark: 0xEDEDED),
        lineWidth: 1.5,
        ownFonts: true
    )

    /// Grundstil „Orchidee“ nach Projektstandard Design (Inhaber 14.12.2026 23:25, `koordination/DESIGN_STANDARD.md`; Entwürfe
    /// `entwuerfe/v2/`, Platz 1 im Claude-Blindtest 15.12., Astra-Stimme offen): kühles Hellgrau, weiße Karten mit feiner Linie,
    /// Radius 20, ein Pillen-Hauptknopf in Orchidee #B5179E (Weiß darauf 5,9:1), Systemschrift (Zahlen gerundet), keine Etiketten,
    /// Stempel oder dicken Linien. Orchidee nur für Handlungen; Smaragd war an Zapuno vergeben, Grün erinnert an Kleinanzeigen.
    static let orchid = SurfaceStyle(
        background: SurfaceColor(light: 0xF4F5F7, dark: 0x0B0B0F),
        card: SurfaceColor(light: 0xFFFFFF, dark: 0x1C1C1E),
        cardBorder: SurfaceColor(light: 0xE6E8EC, dark: 0x38383A),  // Blindtest v2 (1): Linie #E6E8EC
        accentTint: SurfaceColor(light: 0xF8E6F4, dark: 0x3A1433),
        accent: SurfaceColor(light: 0xB5179E, dark: 0xF290E2),
        accentText: SurfaceColor(light: 0xA3168F, dark: 0xF290E2),
        accentTextOnTint: SurfaceColor(light: 0x8E1380, dark: 0xFBB8EE),
        primaryButtonFill: SurfaceColor(light: 0xB5179E, dark: 0xF290E2),
        primaryButtonText: SurfaceColor(light: 0xFFFFFF, dark: 0x1A0716),
        secondaryButtonFill: SurfaceColor(light: 0xFFFFFF, dark: 0x1C1C1E),
        secondaryButtonText: SurfaceColor(light: 0xA3168F, dark: 0xF290E2),
        primaryText: SurfaceColor(light: 0x111318, dark: 0xF5F5F7),
        secondaryText: SurfaceColor(light: 0x5B6270, dark: 0xA1A1A6, lightHigh: 0x3F4552, darkHigh: 0xD1D1D6),
        secondaryTextOnTint: SurfaceColor(light: 0x4B5260, dark: 0xB0B0B5, lightHigh: 0x3A3F4B, darkHigh: 0xD1D1D6),
        cardRadius: 20,
        buttonRadius: 27,
        buttonShape: .capsule,
        cardStyle: SurfaceCardStyle(shadow: false, border: true),
        buttonHeight: 54,
        thumbnailRadius: 12,
        spacing: SurfaceSpacing(xs: 4, s: 8, m: 16, l: 24, xl: 32)
    )

    /// Design „Schaufenster“ (Wahl des Inhabers B, 23.12.2026, mit den Änderungen der Gestaltungsleitung): weißer Grund, Karten nur
    /// als ruhige Fläche ohne Rand, Hauptknopf tiefschwarz. Orchidee nur für Kamera, offene Aufgabe, Häkchen, Fortschritt und
    /// Preisspanne. Dunkel eigens gewählt: Tiefgrau statt Schwarz, heller Hauptknopf, helle Orchidee für Schrift.
    static let showcase = SurfaceStyle(
        background: SurfaceColor(light: 0xFFFFFF, dark: 0x0E0F13),
        card: SurfaceColor(light: 0xF6F7F9, dark: 0x17191E),
        cardBorder: SurfaceColor(light: 0xE3E5EA, dark: 0x2C2F37),
        accentTint: SurfaceColor(light: 0xFBE9F7, dark: 0x3A1433),
        accent: SurfaceColor(light: 0xB5179F, dark: 0xF290E2),
        accentText: SurfaceColor(light: 0xA3168F, dark: 0xF290E2),
        accentTextOnTint: SurfaceColor(light: 0x8E1380, dark: 0xFBB8EE),
        primaryButtonFill: SurfaceColor(light: 0x111216, dark: 0xF4F5F7),
        primaryButtonText: SurfaceColor(light: 0xFFFFFF, dark: 0x111216),
        secondaryButtonFill: SurfaceColor(light: 0xF3F4F6, dark: 0x1F2128),
        secondaryButtonText: SurfaceColor(light: 0x111216, dark: 0xF4F5F7),
        primaryText: SurfaceColor(light: 0x111216, dark: 0xF4F5F7),
        secondaryText: SurfaceColor(light: 0x5F6673, dark: 0xA5A9B3, lightHigh: 0x3F4552, darkHigh: 0xD1D1D6),
        secondaryTextOnTint: SurfaceColor(light: 0x4B5260, dark: 0xB4B8C2, lightHigh: 0x363B47, darkHigh: 0xD9DAE0),
        cardRadius: 24,
        buttonRadius: 28,
        buttonShape: .capsule,
        cardStyle: SurfaceCardStyle(shadow: false, border: false),
        buttonHeight: 56,
        thumbnailRadius: 18,
        spacing: SurfaceSpacing(xs: 4, s: 8, m: 16, l: 24, xl: 32)
    )

    /// Aktive Fassung: „Schaufenster“. Vorher „Orchidee“ (Projektstandard Design), „Preisauszeichner“ (`priceTag`), davor `stage1`.
    static var current: SurfaceStyle { showcase }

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
            ("onAccent/accentFill", onAccent, accentFill),
            ("secondaryTextOnTint/secondaryButtonFill", secondaryTextOnTint, secondaryButtonFill),
            ("primaryText/segment", primaryText, segment),
            ("primaryText/floating", primaryText, floating),
            ("destructive/background", destructive, background),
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
                shape.strokeBorder(style.lineColor.color, lineWidth: style.cardStyle.border ? style.lineWidth : 0)
            )
            .shadow(color: Color.black.opacity(style.cardStyle.shadow ? 0.06 : 0), radius: 8, x: 0, y: 2)
    }
}

extension View {
    /// Karte im Stil der nahen Fassung.
    func surfaceCard() -> some View { modifier(SurfaceCardModifier()) }
}

/// Knöpfe bei Bedienungshilfen-Schrift: Die Aufschrift wächst bis 28 pt, der Knopf bis 64 pt. So bleibt Platz für die Auswahl
/// darüber; lange Aufschriften haben eine kurze Fassung (`ButtonText`).
enum ButtonLargeType {
    static let size: CGFloat = 28
    static let height: CGFloat = 64
    static func font(_ type: DynamicTypeSize) -> Font { type.isAccessibilitySize ? .system(size: size, weight: .semibold) : .headline }
    static func height(_ type: DynamicTypeSize, normal: CGFloat) -> CGFloat { type.isAccessibilitySize ? height : normal }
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
    @Environment(\.dynamicTypeSize) private var typeSize
    let configuration: ButtonStyleConfiguration

    private func shape(_ style: SurfaceStyle) -> AnyShape {
        typeSize.isAccessibilitySize ? AnyShape(RoundedRectangle(cornerRadius: 32, style: .continuous)) : AnyShape(style.buttonClipShape)
    }

    var body: some View {
        let style = SurfaceStyle.current
        let colors = SurfacePrimaryButtonStyle.colors(enabled: isEnabled, style: style)
        configuration.label
            .font(ButtonLargeType.font(typeSize))
            .multilineTextAlignment(.center)
            .foregroundColor(colors.text.color)
            .padding(.horizontal, style.spacing.m)
            .frame(maxWidth: .infinity, minHeight: ButtonLargeType.height(typeSize, normal: style.effectiveButtonHeight))
            .background(colors.fill.color, in: shape(style))
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Nebenknopf der nahen Fassung: helle Fläche, violette Schrift, gleiche Form.
struct SurfaceSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View { SurfaceSecondaryButtonBody(configuration: configuration) }
}

private struct SurfaceSecondaryButtonBody: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let configuration: ButtonStyleConfiguration

    var body: some View {
        let style = SurfaceStyle.current
        configuration.label
            .font(ButtonLargeType.font(typeSize))
            .foregroundColor(style.secondaryButtonText.color)
            .frame(maxWidth: .infinity, minHeight: ButtonLargeType.height(typeSize, normal: style.effectiveButtonHeight))
            .background(style.secondaryButtonFill.color, in: style.buttonClipShape)
            .overlay(style.buttonClipShape.stroke(style.lineColor.color, lineWidth: style.cardStyle.border ? style.lineWidth : 0))
            .multilineTextAlignment(.center)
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
