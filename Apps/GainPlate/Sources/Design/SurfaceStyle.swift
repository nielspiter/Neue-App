import SwiftUI
import PhotoCore

// Zentrale Gestaltungswerte der neuen Oberfläche (Paket P2). Stufe 1 = nahe Fassung, Stufe 2 = eigene Verfremdung.
// Alle Bausteine unten lesen nur aus `SurfaceStyle.current`; Stufe 2 stellt daher überwiegend Werte um.
// Noch in keiner Ansicht verdrahtet (das ist Paket P4).

/// Eine Farbe als Hex-Paar (hell, dunkel). Rein rechnend, damit sie vergleichbar und testbar bleibt.
struct SurfaceColor: Equatable {
    let light: UInt32
    let dark: UInt32

    init(light: UInt32, dark: UInt32) {
        self.light = light
        self.dark = dark
    }

    /// Passt sich hell und dunkel an (nutzt den vorhandenen Helfer).
    var color: Color { GPColor.dynamic(light: light, dark: dark) }
}

/// Form der Haupt- und Nebenknöpfe.
enum ButtonShape: String, CaseIterable, Equatable {
    case capsule, rounded, square
}

/// Anordnung der drei Nährwert-Kacheln.
enum TileArrangement: String, CaseIterable, Equatable {
    case horizontal, vertical, grid
}

/// Die drei Nährwerte, deren Reihenfolge einstellbar ist.
enum SurfaceMacro: String, CaseIterable, Equatable {
    case protein, carbs, fat
}

/// Kartenstil: Schatten und/oder Rand.
struct CardStyle: Equatable {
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
    var primaryButtonFill: SurfaceColor
    var primaryButtonText: SurfaceColor
    var secondaryButtonFill: SurfaceColor
    var secondaryButtonText: SurfaceColor
    var primaryText: SurfaceColor
    var secondaryText: SurfaceColor
    /// Nebentext auf der Grau-Fläche der Kapseln (`cardBorder`): dunkler/heller als `secondaryText`, mindestens 4,5:1.
    var secondaryTextOnTint: SurfaceColor
    var kcalAccent: SurfaceColor
    var proteinAccent: SurfaceColor
    var carbsAccent: SurfaceColor
    var fatAccent: SurfaceColor

    // Formen
    var cardRadius: CGFloat
    var buttonRadius: CGFloat
    var buttonShape: ButtonShape
    var cardStyle: CardStyle
    var buttonHeight: CGFloat

    // Abstände und Anordnung
    var spacing: SurfaceSpacing
    var tileArrangement: TileArrangement
    var macroOrder: [SurfaceMacro]

    /// Schriftart der Zahlen (D195, Nr. 23): Stufe 1 Standard, Stufe 2 gerundet.
    var numberDesign: Font.Design = .default

    /// D204: Deckkraft der Restspur des Fett-Rings (Anteil der Ringfarbe über der Karte). Stufe 1 wie bisher 0,2;
    /// Eiweiß und Kohlenhydrate behalten 0,2.
    var fatRingTrackOpacity: Double = 0.2

    func ringTrackOpacity(for macro: SurfaceMacro) -> Double { macro == .fat ? fatRingTrackOpacity : 0.2 }

    /// Restspur als feste Farbe (Ringfarbe über Karte gemischt), damit sie rechnend prüfbar ist.
    func ringTrack(for macro: SurfaceMacro) -> SurfaceColor {
        let accent = accent(for: macro)
        return SurfaceColor(light: SurfaceStyle.mix(accent.light, over: card.light, opacity: ringTrackOpacity(for: macro)),
                            dark: SurfaceStyle.mix(accent.dark, over: card.dark, opacity: ringTrackOpacity(for: macro)))
    }

    static func mix(_ top: UInt32, over base: UInt32, opacity: Double) -> UInt32 {
        func channel(_ shift: UInt32) -> UInt32 {
            let t = Double((top >> shift) & 0xFF), b = Double((base >> shift) & 0xFF)
            return UInt32((t * opacity + b * (1 - opacity)).rounded()) << shift
        }
        return channel(16) | channel(8) | channel(0)
    }

    /// Farbe eines Nährwerts.
    func accent(for macro: SurfaceMacro) -> SurfaceColor {
        switch macro {
        case .protein: return proteinAccent
        case .carbs: return carbsAccent
        case .fat: return fatAccent
        }
    }

    // MARK: Fassungen

    /// Stufe 1, nahe Fassung: helle Fläche, weiße runde Karten, dunkle Kapsel-Knöpfe, Ring plus drei Kacheln nebeneinander.
    static let stage1 = SurfaceStyle(
        background: SurfaceColor(light: 0xF4F4F6, dark: 0x000000),
        card: SurfaceColor(light: 0xFFFFFF, dark: 0x1C1C1E),
        cardBorder: SurfaceColor(light: 0xE5E5EA, dark: 0x38383A),
        primaryButtonFill: SurfaceColor(light: 0x111111, dark: 0xFFFFFF),
        primaryButtonText: SurfaceColor(light: 0xFFFFFF, dark: 0x111111),
        secondaryButtonFill: SurfaceColor(light: 0xFFFFFF, dark: 0x2C2C2E),
        secondaryButtonText: SurfaceColor(light: 0x111111, dark: 0xFFFFFF),
        primaryText: SurfaceColor(light: 0x111111, dark: 0xFFFFFF),
        secondaryText: SurfaceColor(light: 0x6B6B70, dark: 0xA1A1A6),
        secondaryTextOnTint: SurfaceColor(light: 0x5C5C61, dark: 0xB0B0B5),
        kcalAccent: SurfaceColor(light: 0x111111, dark: 0xFFFFFF),
        proteinAccent: SurfaceColor(light: 0xD9534F, dark: 0xFF7A75),
        carbsAccent: SurfaceColor(light: 0xE0A030, dark: 0xF2B94E),
        fatAccent: SurfaceColor(light: 0x4F7FD9, dark: 0x7FA3F0),
        cardRadius: 20,
        buttonRadius: 28,
        buttonShape: .capsule,
        cardStyle: CardStyle(shadow: true, border: false),
        buttonHeight: 56,
        spacing: SurfaceSpacing(xs: 4, s: 8, m: 16, l: 24, xl: 32),
        tileArrangement: .horizontal,
        macroOrder: [.protein, .carbs, .fat]
    )

    /// Stufe 2, eigenes Aussehen (D191): warmes „Papier“ statt kühlem Grau, Tiefgrün als Hauptknopf, Anthrazit statt Schwarz,
    /// eigene Nährwert-Farben (Petrol, Ocker, Oliv), abgerundet-eckige Formen mit feinem Rand statt Schatten, dunkleres
    /// Nebentext-Grau. Abstände, Anordnung und Reihenfolge bleiben wie in Stufe 1. Kontraste: `SurfaceContrastTests`.
    static let stage2 = SurfaceStyle(
        background: SurfaceColor(light: 0xF6F4EF, dark: 0x1C1D20),
        card: SurfaceColor(light: 0xFFFFFF, dark: 0x26282C),
        // D274: Rand im Dunkeln etwas heller (Kontrast zur Karte rund 1,56:1 statt 1,35:1): sichtbar, aber ruhig.
        cardBorder: SurfaceColor(light: 0xE3DFD6, dark: 0x43464B),
        primaryButtonFill: SurfaceColor(light: 0x1E4D3A, dark: 0x8FD1AE),
        primaryButtonText: SurfaceColor(light: 0xFFFFFF, dark: 0x0F2A1E),
        secondaryButtonFill: SurfaceColor(light: 0xFFFFFF, dark: 0x32353A),
        secondaryButtonText: SurfaceColor(light: 0x1B1B19, dark: 0xF2F2EF),
        primaryText: SurfaceColor(light: 0x1B1B19, dark: 0xF2F2EF),
        secondaryText: SurfaceColor(light: 0x5E5B55, dark: 0xB4B6BA),
        secondaryTextOnTint: SurfaceColor(light: 0x55524C, dark: 0xC2C4C8),
        kcalAccent: SurfaceColor(light: 0x1E4D3A, dark: 0x8FD1AE),
        proteinAccent: SurfaceColor(light: 0x1F7A80, dark: 0x5CBFC5),
        carbsAccent: SurfaceColor(light: 0xB07A10, dark: 0xE0B450),
        // D204: Oliv kräftiger (hell dunkler, dunkel heller) und Restspur deutlicher; Ring/Spur mindestens 3:1.
        fatAccent: SurfaceColor(light: 0x4F6B1F, dark: 0xB8CF86),
        cardRadius: 16,
        buttonRadius: 14,
        buttonShape: .rounded,
        cardStyle: CardStyle(shadow: false, border: true),
        buttonHeight: 52,
        spacing: stage1.spacing,
        tileArrangement: stage1.tileArrangement,
        macroOrder: stage1.macroOrder,
        numberDesign: .rounded,
        fatRingTrackOpacity: 0.35
    )

    /// Schalter für Stufe 2 „eigenes Aussehen“ (Inhaber 6.12.2026: freigegeben, „mindestens die gleichen Funktionen,
    /// besser, auf keinen Fall schlechter“). Ab Werk AUS, bis Vorher-Nachher-Bilder belegen, dass Stufe 2 nicht schlechter
    /// ist; Startargument `-surfaceStage2 YES` für Bilder. Stufe 1 bleibt als Fassung erhalten (FASSUNGEN.md, Fassung 3).
    static let stage2DefaultsKey = "surfaceStage2"

    /// D202 (6.12.2026): Blindvergleich D193 ergab Stufe 2 in 12 von 14 Bildpaaren besser, 2 gleich, keins schlechter.
    /// Darum in der TestFlight-Fassung ab Werk an (wie die neue Oberfläche); App Store, Tests und Bilder: aus.
    static var stage2Default: Bool { NewSurface.testDefault }

    /// Aktive Fassung: Stufe 2, wenn der Schalter an ist; ohne gespeicherte Wahl gilt der Ab-Werk-Wert.
    static var current: SurfaceStyle { current(defaults: .standard) }

    static func current(defaults: UserDefaults, fallback: Bool = SurfaceStyle.stage2Default) -> SurfaceStyle {
        isStage2(defaults: defaults, fallback: fallback) ? stage2 : stage1
    }

    /// Ist Stufe 2 aktiv? Ohne gespeicherte Wahl gilt der Ab-Werk-Wert (TestFlight an). Alle Stufe-2-Stellen fragen hier,
    /// nie den Schlüssel roh ab (Befund B, abgleich-z2.md 6.12.2026: sechs Stellen waren ab Werk aus).
    static func isStage2(defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        defaults.object(forKey: stage2DefaultsKey) == nil ? fallback : defaults.bool(forKey: stage2DefaultsKey)
    }
}

// MARK: - Bausteine (lesen nur aus den Werten)

extension SurfaceStyle {
    /// D239: Hauptknöpfe sind nie niedriger als 44 pt (Tippfläche), auch wenn ein Stil weniger vorgibt.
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
    /// Karte im Stil der aktuellen Fassung.
    func surfaceCard() -> some View { modifier(SurfaceCardModifier()) }
}

/// Hauptknopf: breit, gefüllt, Schrift in Knopf-Textfarbe.
struct SurfacePrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        let style = SurfaceStyle.current
        configuration.label
            .font(.headline)
            .foregroundColor(style.primaryButtonText.color)
            .frame(maxWidth: .infinity, minHeight: style.effectiveButtonHeight)
            .background(style.primaryButtonFill.color, in: style.buttonClipShape)
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Nebenknopf: helle Fläche mit dunkler Schrift, gleiche Form.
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

/// D69: Karte, die auf der neuen Oberfläche wie die übrigen neuen Seiten aussieht und sonst die alte Kern-Karte bleibt.
/// So wechseln ältere Seiten (Foto-Ergebnis) das Aussehen, ohne dass sich ihr Ablauf ändert.
struct SurfaceOrCard<Content: View>: View {
    private let padding: CGFloat?
    private let content: Content

    init(padding: CGFloat? = nil, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }

    var body: some View {
        if NewSurface.isOn {
            content
                .frame(maxWidth: .infinity, alignment: .leading)
                .surfaceCard()
        } else {
            Card(padding: padding) { content }
        }
    }
}

/// D70: Formular-Seiten der alten Oberfläche bekommen auf der neuen Oberfläche den Seitenhintergrund der neuen Seiten.
private struct SurfaceFormBackground: ViewModifier {
    func body(content: Content) -> some View {
        if NewSurface.isOn {
            content
                .scrollContentBackground(.hidden)
                .background(SurfaceStyle.current.background.color)
        } else {
            content
        }
    }
}

extension View {
    /// Seitenhintergrund der neuen Oberfläche für Form und List; ohne neue Oberfläche unverändert.
    func surfaceFormBackground() -> some View { modifier(SurfaceFormBackground()) }
}

/// D117: Hauptknopf im Stil der neuen Oberfläche (schwarz wie im Leitbild), sonst der bisherige Kern-Knopf.
extension View {
    @ViewBuilder func surfacePrimaryButton() -> some View {
        if NewSurface.isOn { buttonStyle(SurfacePrimaryButtonStyle()) } else { buttonStyle(.primary) }
    }

    @ViewBuilder func surfaceSecondaryButton() -> some View {
        if NewSurface.isOn { buttonStyle(SurfaceSecondaryButtonStyle()) } else { buttonStyle(.secondary) }
    }
}

/// D123/D124: Grau für Nebentexte; auf der neuen Oberfläche kontrastreicher (über 4,5:1), sonst System-Grau.
extension Color {
    static var surfaceSecondary: Color { NewSurface.isOn ? SurfaceStyle.current.secondaryText.color : .secondary }
}
