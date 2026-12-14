import SwiftUI
import UIKit
import PhotoCore

/// Alle Farben, Schriften, Abstände und Radien von Nachgefragt an einer Stelle.
/// Der endgültige Grundstil (Abstimmung Claude + Astra) wird nur hier eingesetzt; die Ansichten benutzen
/// ausschließlich diese Werte. Vorerst: große Schrift, hoher Kontrast, Knöpfe mit Wort, keine Verläufe,
/// keine Schatten, keine Emojis, keine Funkel-Symbole (SOLL.md Abschnitt 9).
enum Look {
    // MARK: Farben (jeweils hell / dunkel, Kontrast zum Papier mindestens 7:1 für Text)

    /// Hintergrund aller Seiten.
    static let paper = dynamic(light: 0xFFFFFF, dark: 0x000000)
    /// Fläche für Eingabefelder und abgesetzte Bereiche (ohne Schatten).
    static let field = dynamic(light: 0xF1F1EE, dark: 0x1A1A1A)
    /// Haupttext.
    static let ink = dynamic(light: 0x111111, dark: 0xF4F4F4)
    /// Nebentext (immer noch gut lesbar, kein helles Grau).
    static let mute = dynamic(light: 0x3B3B3B, dark: 0xC9C9C9)
    /// Linien und Rahmen.
    static let rule = dynamic(light: 0x111111, dark: 0xDADADA)
    /// Akzent: tiefes Blau, für Haupt-Knöpfe und Auswahl.
    static let accent = dynamic(light: 0x0B3D91, dark: 0x8FB4FF)
    /// Schrift auf dem Akzent.
    static let onAccent = dynamic(light: 0xFFFFFF, dark: 0x000000)
    /// Stempel „Vorsicht“ und Notfall.
    static let caution = dynamic(light: 0xA3001B, dark: 0xFF8C8C)
    /// Stempel „Unklar“.
    static let unclear = dynamic(light: 0x7A4B00, dark: 0xFFC766)
    /// Stempel „Wohl harmlos“.
    static let harmless = dynamic(light: 0x1C5E22, dark: 0x8FD694)
    /// Roter Notfall-Kasten (Fläche) und seine Schrift.
    static let emergencyFill = dynamic(light: 0xA3001B, dark: 0xC4122F)
    static let onEmergency = Color.white

    // MARK: Schriften (wachsen mit der Schriftgröße; Grundgröße wählt der Nutzer im Profil)

    /// Schriftart der Überschriften. Für den späteren Grundstil hier tauschen.
    static let headingDesign: Font.Design = .serif
    /// Schriftart des Fließtexts.
    static let bodyDesign: Font.Design = .default

    static let screenTitle = Font.system(.largeTitle, design: headingDesign, weight: .bold)
    static let noteTitle = Font.system(.title, design: headingDesign, weight: .bold)
    static let sectionTitle = Font.system(.title3, design: headingDesign, weight: .bold)
    static let lead = Font.system(.title3, design: bodyDesign, weight: .regular)
    static let body = Font.system(.body, design: bodyDesign, weight: .regular)
    static let bodyStrong = Font.system(.body, design: bodyDesign, weight: .semibold)
    static let button = Font.system(.title3, design: bodyDesign, weight: .semibold)
    static let speakButton = Font.system(.largeTitle, design: bodyDesign, weight: .bold)
    static let small = Font.system(.callout, design: bodyDesign, weight: .regular)
    static let stepNumber = Font.system(.title2, design: headingDesign, weight: .bold).monospacedDigit()
    static let stamp = Font.system(.title, design: headingDesign, weight: .heavy)
    static let tab = Font.system(.headline, design: bodyDesign, weight: .semibold)

    // MARK: Maße

    /// Seitenrand links und rechts.
    static let gutter: CGFloat = 20
    /// Abstand zwischen Blöcken.
    static let gap: CGFloat = 18
    /// Kleiner Abstand innerhalb eines Blocks.
    static let tight: CGFloat = 8
    /// Ecken: fast eckig, keine weichen runden Karten.
    static let radius: CGFloat = 4
    /// Rahmenstärke von Knöpfen und Kästen.
    static let border: CGFloat = 2
    /// Mindesthöhe jedes Knopfs.
    static let buttonHeight: CGFloat = 60
    /// Höhe des großen Sprechknopfs.
    static let speakHeight: CGFloat = 170
    /// Neigung des Betrugs-Stempels (Grad).
    static let stampTilt: Double = -3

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

/// Großer Knopf mit Wort: voll gefüllt (Hauptsache) oder mit Rahmen (Nebensache). Keine Schatten, kein Verlauf.
struct WordButtonStyle: ButtonStyle {
    enum Kind { case filled, outlined, danger }
    var kind: Kind = .filled
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Look.button)
            .multilineTextAlignment(.center)
            .foregroundStyle(foreground)
            .frame(maxWidth: .infinity, minHeight: Look.buttonHeight)
            .padding(.horizontal, 14)
            .background(background, in: RoundedRectangle(cornerRadius: Look.radius))
            .overlay(RoundedRectangle(cornerRadius: Look.radius).stroke(border, lineWidth: Look.border))
            .opacity(isEnabled ? (configuration.isPressed ? 0.75 : 1) : 0.45)
            .contentShape(Rectangle())
    }

    private var foreground: Color {
        switch kind {
        case .filled: return Look.onAccent
        case .outlined: return Look.ink
        case .danger: return Look.onEmergency
        }
    }

    private var background: Color {
        switch kind {
        case .filled: return Look.accent
        case .outlined: return Look.paper
        case .danger: return Look.emergencyFill
        }
    }

    private var border: Color {
        switch kind {
        case .filled: return Look.accent
        case .outlined: return Look.rule
        case .danger: return Look.emergencyFill
        }
    }
}

extension ButtonStyle where Self == WordButtonStyle {
    static var word: WordButtonStyle { WordButtonStyle(kind: .filled) }
    static var wordOutlined: WordButtonStyle { WordButtonStyle(kind: .outlined) }
    static var wordDanger: WordButtonStyle { WordButtonStyle(kind: .danger) }
}

/// Abgesetzter Kasten mit Rahmen (statt runder Karte mit Schatten).
struct BoxedModifier: ViewModifier {
    var color: Color = Look.rule
    var fill: Color = Look.paper

    func body(content: Content) -> some View {
        content
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(fill, in: RoundedRectangle(cornerRadius: Look.radius))
            .overlay(RoundedRectangle(cornerRadius: Look.radius).stroke(color, lineWidth: Look.border))
    }
}

extension View {
    func boxed(color: Color = Look.rule, fill: Color = Look.paper) -> some View {
        modifier(BoxedModifier(color: color, fill: fill))
    }
}
