import SwiftUI
import UIKit
import PhotoCore

/// Alle Farben, Schriften, Linien und Maße von Nachgefragt an einer Stelle.
/// Grundstil v2 „Smaragd leicht“ (Blindtest-Platz 1 von 3, entwuerfe/v2/bewertung.md) nach koordination/DESIGN_STANDARD.md (14.12.2026 23:25, Vorrang; Entwürfe in entwuerfe/v2/):
/// weißer Grund, hellgraue Flächen mit Radius 20 und feiner Linie, Systemschrift (SF Pro), EINE Akzentfarbe (Smaragd, nur als Akzent)
/// für Sprech-Knopf, Hauptknöpfe und Auswahl. Markenzeichen: der Zettel mit umgeknickter Ecke. Keine Stempel, keine Serifen, keine dicken Rahmen, keine Emojis.
/// Große Schrift für Menschen ab 60 bleibt (Text auf Grund mindestens 7:1).
enum Look {
    // MARK: Farben (jeweils hell / dunkel)

    /// Seitengrund (kühles Hellgrau; dunkel: echtes Dunkel).
    static let paper = dynamic(light: 0xFFFFFF, dark: 0x0B0B0F)
    /// Karten, Eingabefelder, abgesetzte Bereiche.
    static let card = dynamic(light: 0xF6F7F9, dark: 0x17181D)
    /// Haupttext.
    static let ink = dynamic(light: 0x111317, dark: 0xF4F4F6)
    /// Nebentext, gut lesbar.
    static let mute = dynamic(light: 0x4E5462, dark: 0xB9BDC7)
    /// Feine Linien und Rahmen.
    static let rule = dynamic(light: 0xE6E8EC, dark: 0x2A2C33)
    /// Rand des Zettels und seine umgeknickte Ecke.
    static let noteEdge = dynamic(light: 0xD5DCE3, dark: 0x3A3D46)
    static let foldFill = dynamic(light: 0xE3F3EB, dark: 0x1E4A37)
    /// Akzent-Variante (Platz 1 „smaragd“; vorbereitete Alternativen aus entwuerfe/v2: „orchidee“ = Stil A, „pflaume“ = Stil C).
    /// Umschalten ohne Neubau per Startargument `-accentVariant orchidee` (z. B. für Bildschirmfotos zum Vergleich).
    static let accentVariant: String = UserDefaults.standard.string(forKey: "accentVariant") ?? "smaragd"
    /// Je Variante: Akzent hell/dunkel, Schrift auf Akzent hell/dunkel, Tönung hell/dunkel, Schrift auf Tönung hell/dunkel.
    private static let palette: [UInt32] = {
        switch accentVariant {
        case "orchidee": return [0xA4268F, 0xE07BCF, 0xFFFFFF, 0x1E0519, 0xF8E6F4, 0x3A1033, 0x7A1A6A, 0xF5D3EE]
        case "pflaume": return [0x6E2A8C, 0xC39BE0, 0xFFFFFF, 0x160822, 0xF1E9F6, 0x2A1636, 0x531F6A, 0xE6D6F2]
        default: return [0x0E7C53, 0x5CCB98, 0xFFFFFF, 0x04170F, 0xE6F3EE, 0x123326, 0x0A5C3D, 0xC5EEDB]
        }
    }()
    /// Akzent (Smaragd): Sprech-Knopf, Hauptknöpfe, Auswahl.
    static let accent = dynamic(light: palette[0], dark: palette[1])
    /// Schrift auf dem Akzent.
    static let onAccent = dynamic(light: palette[2], dark: palette[3])
    /// Helle Tönung: Hinweis-Flächen, Schritt-Nummern, Filter-Auswahl.
    static let highlight = dynamic(light: palette[4], dark: palette[5])
    /// Schrift auf der Tönung.
    static let onHighlight = dynamic(light: palette[6], dark: palette[7])
    /// Urteil „Vorsicht“, Warnungen, Löschen.
    static let caution = dynamic(light: 0xC5233B, dark: 0xFF7A8A)
    /// Urteil „Unklar“.
    static let unclear = dynamic(light: 0x9A5B00, dark: 0xF5B94A)
    /// Urteil „Wohl harmlos“.
    static let harmless = dynamic(light: 0x17784A, dark: 0x6FD49E)
    /// Roter Notfall-Kasten (Fläche) und seine Schrift.
    static let emergencyFill = dynamic(light: 0xC5233B, dark: 0xC5233B)
    static let onEmergency = Color.white

    // MARK: Linien, Ecken, Maße

    /// Stärke feiner Linien und Rahmen.
    static let border: CGFloat = 1
    /// Dünne Trennlinie zwischen Listenzeilen.
    static let hairline: CGFloat = 1
    /// Ecken der Karten und Kästen.
    static let radius: CGFloat = 20
    /// Ecken kleiner Elemente (Nummern, Vorschaubilder).
    static let smallRadius: CGFloat = 12
    /// Umgeknickte Ecke des Zettels (Markenzeichen).
    static let fold: CGFloat = 28
    /// Seitenrand links und rechts.
    static let gutter: CGFloat = 20
    /// Abstand zwischen Blöcken.
    static let gap: CGFloat = 16
    /// Kleiner Abstand innerhalb eines Blocks.
    static let tight: CGFloat = 8
    /// Mindesthöhe jedes Knopfs.
    static let buttonHeight: CGFloat = 58
    /// Durchmesser des runden Sprech-Knopfs (Markenzeichen 1).
    static let speakHeight: CGFloat = 168

    // MARK: Schriften (iOS-Systemschrift SF Pro, Zahlen SF Pro Rounded)

    enum Face { case text, textBold, head }

    /// Systemschrift in der Textstufe `style`: wächst mit der Schriftgröße des iPhones und mit der Einstellung im Profil
    /// (SwiftUI-Umgebung `dynamicTypeSize`). `size` ist die Größe bei normaler Schrift und nur zur Orientierung.
    static func font(_ face: Face, _ size: CGFloat, relativeTo style: Font.TextStyle) -> Font {
        switch face {
        case .text: return .system(style, design: .default, weight: .regular)
        case .textBold, .head: return .system(style, design: .default, weight: .semibold)
        }
    }

    // Schriftstufen (Grundgröße bei normaler Schrift; die App stellt ab Werk „Groß“ ein, dann ist alles rund ein Drittel größer).
    static var display: Font { font(.head, 30, relativeTo: .largeTitle) }
    static var screenTitle: Font { font(.head, 28, relativeTo: .largeTitle) }
    static var noteTitle: Font { font(.head, 26, relativeTo: .title) }
    static var headerTitle: Font { font(.head, 20, relativeTo: .title3) }
    static var sectionTitle: Font { font(.head, 20, relativeTo: .title3) }
    static var lead: Font { font(.text, 19, relativeTo: .title3) }
    static var body: Font { font(.text, 17, relativeTo: .body) }
    static var bodyStrong: Font { font(.textBold, 17, relativeTo: .body) }
    static var rowTitle: Font { font(.textBold, 19, relativeTo: .title3) }
    static var button: Font { font(.textBold, 18, relativeTo: .body) }
    static var small: Font { font(.text, 15, relativeTo: .callout) }
    /// Kleine Überschrift (normale Schreibweise, keine Großbuchstaben-Etiketten).
    static var capsLabel: Font { font(.textBold, 15, relativeTo: .subheadline) }
    static var stepNumber: Font { Font.system(.callout, design: .rounded, weight: .semibold).monospacedDigit() }
    /// Urteil groß (Betrugs-Check).
    static var verdict: Font { Font.system(.largeTitle, design: .default, weight: .bold) }
    static var tab: Font { font(.textBold, 14, relativeTo: .footnote) }

    // MARK: Aussehen der Kern-Bausteine (Profil, Bezahlseite, Fragebogen)

    static let theme: Theme = {
        var theme = baseTheme
        // Fragebogen und Bezahlseite auf demselben Grund wie die App.
        theme.page = paper
        return theme
    }()

    private static let baseTheme: Theme = Theme.premium(
        accent: accent,
        onAccent: onAccent,
        scanSymbol: "camera",
        layout: LayoutVariants(
            shell: .classic,
            onboardingProgress: .counter,
            onboardingOptions: .rows,
            onboardingCentered: false,
            entry: .planThenMain,
            paywall: .calm,
            discovery: .calm,
            captureFrame: .none,
            roadmap: .stepper,
            consent: .rows,
            privacyLine: .belowTitle,
            profile: .list
        )
    )

    // MARK: Hilfen

    private static func dynamic(light: UInt32, dark: UInt32) -> Color {
        Color(UIColor { traits in
            uiColor(traits.userInterfaceStyle == .dark ? dark : light)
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

/// Großer Knopf mit Wort in Pillenform: Smaragd gefüllt (Hauptsache), hell mit feiner Linie (Nebensache), rot beschriftet (Löschen),
/// rot gefüllt (Notfall) oder schwarz gefüllt. Keine Schatten, kein Verlauf.
struct WordButtonStyle: ButtonStyle {
    enum Kind { case filled, outlined, destructive, danger, dark }
    var kind: Kind = .filled

    init(kind: Kind = .filled) {
        self.kind = kind
    }

    func makeBody(configuration: Configuration) -> some View {
        WordButtonBody(kind: kind, configuration: configuration)
    }
}

struct WordButtonBody: View {
    let kind: WordButtonStyle.Kind
    let configuration: ButtonStyleConfiguration
    @Environment(\.isEnabled) private var isEnabled

    init(kind: WordButtonStyle.Kind, configuration: ButtonStyleConfiguration) {
        self.kind = kind
        self.configuration = configuration
    }

    var body: some View {
        configuration.label
            .font(Look.button)
            .multilineTextAlignment(.center)
            .foregroundStyle(foreground)
            .frame(maxWidth: .infinity, minHeight: Look.buttonHeight)
            .padding(.horizontal, 16)
            .background(background, in: Capsule())
            .overlay(Capsule().strokeBorder(border, lineWidth: Look.border))
            .opacity(configuration.isPressed ? 0.7 : 1)
            .contentShape(Capsule())
    }

    // Gesperrt: ruhige Fläche und Nebentext-Farbe, damit das Wort lesbar bleibt (nicht nur durchscheinend).
    private var foreground: Color {
        guard isEnabled else { return Look.mute }
        switch kind {
        case .filled: return Look.onAccent
        case .outlined: return Look.ink
        case .destructive: return Look.caution
        case .danger: return Look.onEmergency
        case .dark: return Look.paper
        }
    }

    private var background: Color {
        guard isEnabled else { return Look.card }
        switch kind {
        case .filled: return Look.accent
        case .outlined, .destructive: return Look.card
        case .danger: return Look.emergencyFill
        case .dark: return Look.ink
        }
    }

    private var border: Color {
        guard isEnabled else { return Look.rule }
        switch kind {
        case .filled: return Look.accent
        case .outlined, .destructive: return Look.rule
        case .danger: return Look.emergencyFill
        case .dark: return Look.ink
        }
    }
}

extension ButtonStyle where Self == WordButtonStyle {
    static var word: WordButtonStyle { WordButtonStyle(kind: .filled) }
    static var wordOutlined: WordButtonStyle { WordButtonStyle(kind: .outlined) }
    static var wordDestructive: WordButtonStyle { WordButtonStyle(kind: .destructive) }
    static var wordDanger: WordButtonStyle { WordButtonStyle(kind: .danger) }
}

/// Abgesetzte Fläche: Radius 20, feine Linie, kein Schatten.
struct BoxedModifier: ViewModifier {
    var color: Color = Look.rule
    var fill: Color = Look.card

    func body(content: Content) -> some View {
        content
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(fill, in: RoundedRectangle(cornerRadius: Look.radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Look.radius, style: .continuous).strokeBorder(color, lineWidth: Look.border))
    }
}

/// Runde Ecken + feine Linie für Flächen, die ihren Hintergrund schon gesetzt haben.
struct CardFrameModifier: ViewModifier {
    var radius: CGFloat = Look.radius
    var color: Color = Look.rule

    func body(content: Content) -> some View {
        content
            .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous).strokeBorder(color, lineWidth: Look.border))
    }
}

extension View {
    func boxed(color: Color = Look.rule, fill: Color = Look.card) -> some View {
        modifier(BoxedModifier(color: color, fill: fill))
    }

    func cardFrame(radius: CGFloat = Look.radius, color: Color = Look.rule) -> some View {
        modifier(CardFrameModifier(radius: radius, color: color))
    }
}
