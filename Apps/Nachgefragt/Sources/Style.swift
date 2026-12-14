import SwiftUI
import UIKit
import PhotoCore

/// Alle Farben, Schriften, Linien und Maße von Nachgefragt an einer Stelle.
/// Grundstil „Rätselheft“ (entwuerfe/v1/stile.json, Marke „empfehlung“; Bewertung in entwuerfe/v1/bewertung.md):
/// schwarze 3-pt-Linien statt Schatten, 0-pt-Ecken, Rätselblau = handeln, Lösungsgelb = Hinweis, Stempelrot nur für Urteile.
/// Titelschrift Arvo (Slab), Grundschrift Inclusive Sans; beide SIL OFL, in Resources/Fonts. Fehlt eine Schrift,
/// nimmt die App die Systemschrift. Keine Verläufe, keine Schatten, keine Emojis, keine Funkel-Symbole (SOLL.md Abschnitt 9).
enum Look {
    // MARK: Farben (jeweils hell / dunkel; Text auf Papier mindestens 7:1)

    /// Papier: Hintergrund aller Seiten (`--bg`).
    static let paper = dynamic(light: 0xFFFFFF, dark: 0x0B0B0B)
    /// Zettel-Fläche, Eingabefelder, abgesetzte Bereiche (`--card`).
    static let card = dynamic(light: 0xEEF1F8, dark: 0x1A1D26)
    /// Haupttext (`--fg`).
    static let ink = dynamic(light: 0x111111, dark: 0xF4F4F4)
    /// Nebentext, gut lesbar (`--mute`).
    static let mute = dynamic(light: 0x454545, dark: 0xC9C9C9)
    /// Linien und Rahmen (`--line`).
    static let rule = dynamic(light: 0x111111, dark: 0xE6E6E6)
    /// Rätselblau: Haupt-Knöpfe, Sprechfeld, Auswahl (`--ac`).
    static let accent = dynamic(light: 0x1F44D6, dark: 0x8DA2FF)
    /// Schrift auf Rätselblau und auf Stempel-Flächen (`--on-ac`).
    static let onAccent = dynamic(light: 0xFFFFFF, dark: 0x000000)
    /// Lösungsgelb: Betrugs-Check-Leiste, Schritt-Kästchen, Filter-Auswahl (`--ac2`).
    static let highlight = dynamic(light: 0xFFD23F, dark: 0xFFD23F)
    /// Schrift auf Lösungsgelb (`--on-ac2`).
    static let onHighlight = dynamic(light: 0x111111, dark: 0x111111)
    /// Stempel „Vorsicht“, Warnungen, Löschen (`--warn`).
    static let caution = dynamic(light: 0xC4122F, dark: 0xFF8A8A)
    /// Stempel „Unklar“ (`--wait`).
    static let unclear = dynamic(light: 0xA15C00, dark: 0xFFC766)
    /// Stempel „Wohl harmlos“ (`--ok`).
    static let harmless = dynamic(light: 0x18733A, dark: 0x8FD694)
    /// Roter Notfall-Kasten (Fläche) und seine Schrift.
    static let emergencyFill = dynamic(light: 0xC4122F, dark: 0xC4122F)
    static let onEmergency = Color.white

    // MARK: Linien, Ecken, Maße

    /// Rahmenstärke aller Knöpfe, Kästen und Trennlinien (3 px im Entwurf).
    static let border: CGFloat = 3
    /// Dünne Trennlinie zwischen Listenzeilen.
    static let hairline: CGFloat = 2
    /// Linie unter Tages-Überschriften in „Meine Zettel“.
    static let dayRule: CGFloat = 5
    /// Ecken: eckig wie im Rätselheft.
    static let radius: CGFloat = 0
    /// Balken über dem gewählten Menüpunkt.
    static let menuMarker: CGFloat = 7
    /// Linker Balken bei Hinweis-Kästen („Was Sie jetzt tun“, Gesundheit/Geld/Recht).
    static let sideBar: CGFloat = 10
    /// Durchmesser der Lochrand-Punkte.
    static let punch: CGFloat = 9
    /// Seitenrand links und rechts.
    static let gutter: CGFloat = 20
    /// Abstand zwischen Blöcken.
    static let gap: CGFloat = 16
    /// Kleiner Abstand innerhalb eines Blocks.
    static let tight: CGFloat = 8
    /// Mindesthöhe jedes Knopfs.
    static let buttonHeight: CGFloat = 60
    /// Mindesthöhe des großen Sprechfelds.
    static let speakHeight: CGFloat = 150
    /// Neigung des großen Stempels und der Mini-Stempel (Grad).
    static let stampTilt: Double = -8
    static let stampTiltMini: Double = -5

    // MARK: Schriften

    /// Eingebettete Schriften (PostScript-Namen der Dateien in Resources/Fonts, eingetragen in project.yml → UIAppFonts).
    static let textRegularName = "InclusiveSans-Regular"
    static let textBoldName = "InclusiveSans-Bold"
    static let headName = "Arvo-Bold"

    /// Sind die eingebetteten Schriften geladen? Sonst Systemschrift.
    static let hasTextFont: Bool = UIFont(name: textRegularName, size: 12) != nil && UIFont(name: textBoldName, size: 12) != nil
    static let hasHeadFont: Bool = UIFont(name: headName, size: 12) != nil

    /// Arvo hat keine polnischen Sonderzeichen (ą, ę, ł, ś, ż …). Auf Polnisch darum Titel in der Systemschrift (Serif).
    static var usesHeadFont: Bool { hasHeadFont && AppLanguageChoice.resolvedCode != "pl" }

    enum Face { case text, textBold, head }

    /// Schrift mit fester Grundgröße, die mit der Schriftgröße des iPhones (Dynamic Type) und dem Profil mitwächst.
    static func font(_ face: Face, _ size: CGFloat, relativeTo style: Font.TextStyle) -> Font {
        switch face {
        case .text:
            return hasTextFont ? .custom(textRegularName, size: size, relativeTo: style) : .system(style, design: .default, weight: .regular)
        case .textBold:
            return hasTextFont ? .custom(textBoldName, size: size, relativeTo: style) : .system(style, design: .default, weight: .bold)
        case .head:
            return usesHeadFont ? .custom(headName, size: size, relativeTo: style) : .system(style, design: .serif, weight: .bold)
        }
    }

    // Schriftstufen (Grundgröße bei normaler Schrift; die App stellt ab Werk „Groß“ ein, dann ist alles rund ein Drittel größer).
    /// „Sprechen“ im Sprechfeld.
    static var display: Font { font(.head, 34, relativeTo: .largeTitle) }
    /// Große Seitenfrage („Was möchten Sie wissen?“).
    static var screenTitle: Font { font(.head, 28, relativeTo: .largeTitle) }
    /// Überschrift eines Zettels.
    static var noteTitle: Font { font(.head, 27, relativeTo: .title) }
    /// Kopfzeile („Nachgefragt“, „Betrugs-Check“, „Meine Zettel“).
    static var headerTitle: Font { font(.head, 21, relativeTo: .title3) }
    /// Abschnitts-Überschriften, Tages-Überschriften, Leisten-Titel.
    static var sectionTitle: Font { font(.head, 21, relativeTo: .title3) }
    /// Antworttext und Eingaben.
    static var lead: Font { font(.text, 19, relativeTo: .title3) }
    static var body: Font { font(.text, 17, relativeTo: .body) }
    static var bodyStrong: Font { font(.textBold, 17, relativeTo: .body) }
    /// Titel einer Listenzeile.
    static var rowTitle: Font { font(.textBold, 19, relativeTo: .title3) }
    static var button: Font { font(.textBold, 18, relativeTo: .body) }
    static var small: Font { font(.text, 15, relativeTo: .callout) }
    /// Kleine Überschrift in Großbuchstaben („SCHRIFT: SEHR GROSS“) und Stufenleiste.
    static var capsLabel: Font { font(.textBold, 15, relativeTo: .subheadline) }
    static var stepNumber: Font { font(.head, 18, relativeTo: .body).monospacedDigit() }
    static var stamp: Font { font(.head, 26, relativeTo: .title) }
    static var stampMini: Font { font(.textBold, 12, relativeTo: .caption) }
    static var tab: Font { font(.textBold, 17, relativeTo: .body) }

    // MARK: Aussehen der Kern-Bausteine (Profil, Bezahlseite, Fragebogen)

    static let theme: Theme = Theme.premium(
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

/// Großer Knopf mit Wort: blau gefüllt (Hauptsache), schwarz umrandet (Nebensache), rot umrandet (Löschen),
/// rot gefüllt (Notfall) oder schwarz gefüllt („Prüfen ›“). Eckig, 3-pt-Rahmen, keine Schatten, kein Verlauf.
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
            .padding(.horizontal, 12)
            .background(background)
            .overlay(Rectangle().stroke(border, lineWidth: Look.border))
            .opacity(isEnabled ? (configuration.isPressed ? 0.7 : 1) : 0.4)
            .contentShape(Rectangle())
    }

    private var foreground: Color {
        switch kind {
        case .filled: return Look.onAccent
        case .outlined: return Look.ink
        case .destructive: return Look.caution
        case .danger: return Look.onEmergency
        case .dark: return Look.paper
        }
    }

    private var background: Color {
        switch kind {
        case .filled: return Look.accent
        case .outlined, .destructive: return Look.paper
        case .danger: return Look.emergencyFill
        case .dark: return Look.ink
        }
    }

    private var border: Color {
        switch kind {
        case .filled: return Look.accent
        case .outlined: return Look.rule
        case .destructive: return Look.caution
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

/// Abgesetzter Kasten mit 3-pt-Rahmen (statt runder Karte mit Schatten).
struct BoxedModifier: ViewModifier {
    var color: Color = Look.rule
    var fill: Color = Look.paper

    func body(content: Content) -> some View {
        content
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(fill)
            .overlay(Rectangle().stroke(color, lineWidth: Look.border))
    }
}

extension View {
    func boxed(color: Color = Look.rule, fill: Color = Look.paper) -> some View {
        modifier(BoxedModifier(color: color, fill: fill))
    }
}
