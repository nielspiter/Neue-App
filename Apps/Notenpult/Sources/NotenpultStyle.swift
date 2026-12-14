import SwiftUI
import UIKit

/// Das ganze Aussehen von Notenpult an einer Stelle: Farben, Schriften, Ecken, Linienstärken.
/// Alle Ansichten lesen nur hier (über `Stil`). Sobald der Inhaber einen Grundstil gewählt hat, wird nur
/// `NotenpultStyle.current` auf eine neue Fassung umgestellt; keine Ansicht muss geändert werden.
///
/// Gestaltungsregeln (SOLL.md Abschnitt 5, „kein KI-Look“): keine gleich runden Karten mit Schatten, keine 2×2-Kacheln,
/// keine Symbole in farbigen Kreisen, keine Verläufe, keine Emoji. Stattdessen Notenlinien, Taktstriche, Haarlinien.
struct NotenpultStyle {
    // MARK: Farben
    /// Papier: Hintergrund aller Seiten.
    var paper: Color
    /// Leicht abgesetzte Fläche (Werkzeugleiste, Eingabefelder).
    var paperShade: Color
    /// Text, fast Schwarz.
    var ink: Color
    /// Nebentext (mindestens 4,5:1 Kontrast auf `paper`).
    var muted: Color
    /// Notenlinien und Taktstriche.
    var staff: Color
    /// Feine Trennlinien.
    var hairline: Color
    /// Akzent für Markierungen, Linien und große Ziffern (Zinnoberrot).
    var accent: Color
    /// Fläche für Knöpfe mit heller Schrift. Etwas dunkler als `accent`, damit weiße Schrift 4,5:1 erreicht
    /// (#E0401F auf Weiß nur 4,3:1).
    var accentFill: Color
    /// Schrift auf `accentFill`.
    var onAccent: Color

    // MARK: Schriften
    var titleDesign: Font.Design
    var titleWeight: Font.Weight
    var textDesign: Font.Design
    /// Ziffern (Tempo, Minuten).
    var figureDesign: Font.Design
    /// Eigene Schriften des Grundstils (PostScript-Namen, in Resources/Fonts, UIAppFonts). nil = Systemschrift.
    var titleFamily: String? = nil
    var textFamily: String? = nil

    // MARK: Formen
    /// Ecken aller Flächen und Knöpfe (0 bis 2 pt).
    var corner: CGFloat
    var hairlineWidth: CGFloat
    var staffLineWidth: CGFloat
    var barLineWidth: CGFloat
    /// Dicke Linie unter dem Kopf („Pult-Kante“).
    var edgeWidth: CGFloat
    /// Seitenrand.
    var margin: CGFloat
    /// Abstand zwischen Abschnitten einer Seite.
    var gap: CGFloat
    /// Mindesthöhe großer Knöpfe.
    var buttonHeight: CGFloat

    // MARK: Schrift-Rollen (wachsen mit der eingestellten Schriftgröße)
    func title(_ style: Font.TextStyle = .largeTitle) -> Font {
        if let f = titleFamily { return Font.custom(f, size: Self.baseSize(style), relativeTo: style).weight(titleWeight) }
        return .system(style, design: titleDesign, weight: titleWeight)
    }
    func text(_ style: Font.TextStyle = .body, weight: Font.Weight = .regular) -> Font {
        if let f = textFamily { return Font.custom(f, size: Self.baseSize(style), relativeTo: style).weight(weight) }
        return .system(style, design: textDesign, weight: weight)
    }
    func figure(_ style: Font.TextStyle = .largeTitle, weight: Font.Weight = .regular) -> Font {
        if let f = titleFamily { return Font.custom(f, size: Self.baseSize(style), relativeTo: style).weight(weight).monospacedDigit() }
        return Font.system(style, design: figureDesign, weight: weight).monospacedDigit()
    }
    /// Kleine Überschrift über einem Abschnitt (wie eine Satzbezeichnung im Notentext).
    var label: Font { text(.caption, weight: .semibold) }

    /// Grundgrößen der Apple-Textstile (Standard-Schriftgröße), wachsen über `relativeTo` mit.
    static func baseSize(_ style: Font.TextStyle) -> CGFloat {
        switch style {
        case .largeTitle: return 34
        case .title: return 28
        case .title2: return 22
        case .title3: return 20
        case .headline, .body: return 17
        case .callout: return 16
        case .subheadline: return 15
        case .footnote: return 13
        case .caption: return 12
        case .caption2: return 11
        @unknown default: return 17
        }
    }

    /// Vorläufiger Grundstil (14.12.2026): weißes Papier, fast schwarze Schrift, Zinnoberrot, dünne Linien, fast eckig.
    static let vorlaeufig = NotenpultStyle(
        paper: .np(0xFFFFFF, 0x111111),
        paperShade: .np(0xF4F4F2, 0x1C1C1C),
        ink: .np(0x161616, 0xF0F0F0),
        muted: .np(0x5A5A5A, 0xB2B2B2),
        staff: .np(0x2A2A2A, 0xBDBDBD),
        hairline: .np(0xD8D8D8, 0x3A3A3A),
        accent: .np(0xE0401F, 0xFF6A4A),
        accentFill: .np(0xC8361A, 0xE0401F),
        onAccent: .np(0xFFFFFF, 0xFFFFFF),
        titleDesign: .serif,
        titleWeight: .semibold,
        textDesign: .default,
        figureDesign: .serif,
        corner: 2,
        hairlineWidth: 0.5,
        staffLineWidth: 1,
        barLineWidth: 1.5,
        edgeWidth: 3,
        margin: 16,
        gap: 28,
        buttonHeight: 50
    )

    /// Grundstil „Stichplatte“ (Platz 1 der Abstimmung 14.12.2026, Apps/Notenpult/entwuerfe/bewertung.md):
    /// reines Papierweiß, Notenlinien, Zinnober #D9381E, Titel Bodoni Moda, Text Hanken Grotesk, eckig.
    static let stichplatte: NotenpultStyle = {
        var s = vorlaeufig
        s.accent = .np(0xD9381E, 0xFF6A4A)
        s.accentFill = .np(0xC2301A, 0xD9381E)
        s.titleFamily = "BodoniModa-Regular"
        s.textFamily = "HankenGrotesk-Regular"
        s.corner = 0
        return s
    }()

    /// Gültiger Stil. Grundstil später nur hier austauschen.
    static let current = stichplatte
}

/// Kurzer Zugriff für alle Ansichten.
let Stil = NotenpultStyle.current

extension Color {
    /// Farbe mit Fassung für den dunklen Modus.
    static func np(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }
}

// MARK: - Knöpfe

/// Großer Knopf im Stil der App: fast eckig, ohne Schatten, ohne Verlauf.
struct PultButtonStyle: ButtonStyle {
    enum Kind { case primary, secondary }
    var kind: Kind = .primary
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Stil.text(.body, weight: .semibold))
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: Stil.buttonHeight)
            .padding(.horizontal, 12)
            .foregroundStyle(kind == .primary ? Stil.onAccent : Stil.ink)
            .background(
                RoundedRectangle(cornerRadius: Stil.corner)
                    .fill(kind == .primary ? Stil.accentFill : Stil.paper)
            )
            .overlay(
                RoundedRectangle(cornerRadius: Stil.corner)
                    .stroke(kind == .primary ? Color.clear : Stil.ink, lineWidth: Stil.staffLineWidth)
            )
            .opacity(isEnabled ? (configuration.isPressed ? 0.75 : 1) : 0.4)
            .contentShape(Rectangle())
    }
}

extension ButtonStyle where Self == PultButtonStyle {
    static var pult: PultButtonStyle { PultButtonStyle(kind: .primary) }
    static var pultSecondary: PultButtonStyle { PultButtonStyle(kind: .secondary) }
}

/// Textknopf in Akzentfarbe, unterstrichen wie ein Verweis im Notentext.
struct PultLinkStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Stil.text(.subheadline, weight: .semibold))
            .foregroundStyle(Stil.accent)
            .underline(true, color: Stil.accent.opacity(0.5))
            .opacity(configuration.isPressed ? 0.6 : 1)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
    }
}

extension ButtonStyle where Self == PultLinkStyle {
    static var pultLink: PultLinkStyle { PultLinkStyle() }
}

// MARK: - Kleine Bausteine

/// Feine Trennlinie über die ganze Breite.
struct Hairline: View {
    var body: some View {
        Rectangle().fill(Stil.hairline).frame(height: Stil.hairlineWidth)
            .accessibilityHidden(true)
    }
}

/// Dicke Linie unter dem Kopf: die Kante des Notenpults.
struct DeskEdge: View {
    var body: some View {
        Rectangle().fill(Stil.ink).frame(height: Stil.edgeWidth)
            .accessibilityHidden(true)
    }
}

/// Kleine Überschrift über einem Abschnitt, in Versalien mit Sperrung.
struct PultLabel: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(Stil.label)
            .textCase(.uppercase)
            .tracking(1.2)
            .foregroundStyle(Stil.muted)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Seitentitel in Serifenschrift.
struct PultTitle: View {
    let text: String
    var style: Font.TextStyle = .largeTitle
    init(_ text: String, style: Font.TextStyle = .largeTitle) {
        self.text = text
        self.style = style
    }

    var body: some View {
        Text(text)
            .font(Stil.title(style))
            .foregroundStyle(Stil.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Zeile „Begriff … Wert“ mit Haarlinie darunter.
struct FactLine: View {
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text(label).font(Stil.text(.subheadline)).foregroundStyle(Stil.muted)
                Spacer(minLength: 12)
                Text(value).font(Stil.text(.body, weight: .medium)).foregroundStyle(Stil.ink)
                    .multilineTextAlignment(.trailing)
            }
            .padding(.vertical, 10)
            Hairline()
        }
        .accessibilityElement(children: .combine)
    }
}

/// Schwierigkeit 1 bis 5 als kleine Quadrate (keine Sterne).
struct DifficultyMarks: View {
    let value: Int

    var body: some View {
        HStack(spacing: 3) {
            ForEach(1...5, id: \.self) { index in
                Rectangle()
                    .fill(index <= value ? Stil.ink : Color.clear)
                    .overlay(Rectangle().stroke(Stil.ink, lineWidth: Stil.hairlineWidth * 2))
                    .frame(width: 7, height: 7)
            }
        }
        .accessibilityElement()
        .accessibilityLabel(T("a11y.difficulty", value))
    }
}

extension View {
    /// Papier-Hintergrund über die ganze Fläche.
    func pultBackground() -> some View {
        background(Stil.paper.ignoresSafeArea())
    }

    /// Rand links und rechts.
    func pultMargins() -> some View {
        padding(.horizontal, Stil.margin)
    }

    /// Feiner Rahmen mit fast eckigen Ecken (statt Karte mit Schatten).
    func pultFrame(padding: CGFloat = 12) -> some View {
        self.padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay(RoundedRectangle(cornerRadius: Stil.corner).stroke(Stil.hairline, lineWidth: 1))
    }
}
