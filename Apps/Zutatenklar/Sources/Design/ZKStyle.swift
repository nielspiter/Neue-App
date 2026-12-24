import SwiftUI
import UIKit

/// Grundstil „Leicht“ nach dem Projektstandard Design (koordination/DESIGN_STANDARD.md, Inhaber 14.12.2026 23:25, Vorrang vor allen älteren Stilen).
/// Kühl-heller Grund, weiße Karten mit feiner Linie (Radius 20), iOS-Systemschrift, ein schwarzer Pillen-Hauptknopf,
/// eine eigene Akzentfarbe „Mandarine“ (Stilregister). Markenzeichen: angestrichene Zutaten in Mandarinen-Tönung mit Fußnoten-Zahlen.
/// Ersetzt „Zutatenverzeichnis“ (dicke Linien, schmale Großbuchstaben – fällt nach dem Standard durch).
/// Alle Werte liegen hier zentral, damit ein anderer Grundstil ohne Umbau der Abläufe möglich bleibt.
enum ZKStyle {
    // MARK: Farben (hell / dunkel)
    static let ink = dyn(0x111318, 0xF2F3F5)          // Schrift, Hauptknopf
    static let paper = dyn(0xF6F7F9, 0x0B0B0F)        // Hintergrund (kühles Hellgrau / echtes Dunkel)
    static let page = dyn(0xFFFFFF, 0x0B0B0F)         // Inhaltsseiten (Start, Ergebnis, Verlauf, Lexikon)
    static let paperTint = dyn(0xF6F7F9, 0x17181D)    // Fläche der aufgeklappten Erklärung
    static let card = dyn(0xFFFFFF, 0x17181D)         // Karten
    static let line = dyn(0xECEDF0, 0x2A2B31)         // feine Linien
    static let mute = dyn(0x6B7280, 0x9CA3AF)         // Nebentext
    static let accent = dyn(0xF2610D, 0xFF7A33)       // Mandarine: Kamera-Rahmen, Auswahl, Fußnoten
    static let accentInk = dyn(0xB2400A, 0xFF9A5E)    // Mandarine als Schrift (auf Weiß gut lesbar)
    static let marker = dyn(0xFFE2CC, 0x5A2A0E)       // Mandarinen-Tönung, nur hinter angestrichenen Zutaten
    static let strokeConflicts = dyn(0xFFC9C4, 0x6B2621) // Leuchtstift: passt nicht
    static let strokeUnclear = dyn(0xFFE0A8, 0x5E430D)   // Leuchtstift: fraglich
    static let onInk = dyn(0xFFFFFF, 0x111318)        // Schrift auf dem Hauptknopf

    // MARK: Urteilsfarben (Blindtest v2 Nr. 3): eigenes Bernstein für „fraglich“, klar getrennt von Mandarine.
    // Mandarine bleibt nur für Antippbares und Markierungen; Urteile haben ihre eigenen, gleich satten Farben.
    static let fits = dyn(0x1B7F4B, 0x4CC38A)         // nichts Fragliches
    static let unclear = dyn(0x966000, 0xE0A43A)      // fraglich (Bernstein, nicht Senfgelb)
    static let unclearDot = dyn(0xC98200, 0xE0A43A)   // fraglich als Punkt (heller als die Schrift)
    static let conflicts = dyn(0xB3261E, 0xF0705F)    // passt nicht

    // MARK: Linien und Formen (fein, rund)
    static let ruleHeavy: CGFloat = 1
    static let ruleMedium: CGFloat = 1
    static let ruleHair: CGFloat = 0.5
    static let corner: CGFloat = 20
    static let smallCorner: CGFloat = 12

    // MARK: Schriften: iOS-Systemschrift (SF Pro), wächst mit der Schriftgröße des iPhones mit
    /// Titel: semibold.
    static func head(_ size: CGFloat = 34, relativeTo style: Font.TextStyle = .largeTitle) -> Font {
        system(size, relativeTo: style, weight: .semibold)
    }
    /// Kleine Abschnitts-Beschriftung in normaler Schreibweise (grau, semibold).
    static func label(_ size: CGFloat = 13) -> Font {
        system(size, relativeTo: .footnote, weight: .semibold)
    }
    /// Lesetext.
    static func text(_ size: CGFloat = 16, weight: Font.Weight = .regular, relativeTo style: Font.TextStyle = .body) -> Font {
        system(size, relativeTo: style, weight: weight)
    }
    /// Große Zahl, leicht (SF Pro Rounded).
    static func number(_ size: CGFloat = 44) -> Font {
        .system(size: scaled(size, .largeTitle), weight: .light, design: .rounded)
    }

    /// Großes Urteilswort: wächst mit, aber nur so weit, dass kein Wort mitten durch bricht.
    static func verdict(_ size: CGFloat = 40) -> Font {
        .system(size: min(scaled(size, .largeTitle), 52), weight: .bold)
    }

    /// Maß, das mit der Schriftgröße mitwächst (Zeilenhöhe, Spaltenbreite). Oberhalb von „Bedienungshilfen 3“ bleibt es
    /// stehen, passend zur Grenze in `ZutatenklarApp`.
    static func scaled(_ size: CGFloat, _ style: UIFont.TextStyle = .body) -> CGFloat {
        let current = UITraitCollection.current.preferredContentSizeCategory
        let category: UIContentSizeCategory = current > .accessibilityExtraLarge ? .accessibilityExtraLarge : current
        return UIFontMetrics(forTextStyle: style).scaledValue(for: size, compatibleWith: UITraitCollection(preferredContentSizeCategory: category))
    }

    private static func system(_ size: CGFloat, relativeTo style: Font.TextStyle, weight: Font.Weight) -> Font {
        .system(size: scaled(size, uiStyle(style)), weight: weight)
    }

    private static func uiStyle(_ style: Font.TextStyle) -> UIFont.TextStyle {
        switch style {
        case .largeTitle: return .largeTitle
        case .title: return .title1
        case .title2: return .title2
        case .title3: return .title3
        case .headline: return .headline
        case .subheadline: return .subheadline
        case .callout: return .callout
        case .footnote: return .footnote
        case .caption: return .caption1
        case .caption2: return .caption2
        default: return .body
        }
    }

    private static func dyn(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }
}

/// Feine Trennlinie.
struct ZKRule: View {
    var weight: CGFloat = ZKStyle.ruleHair
    var body: some View {
        Rectangle().fill(ZKStyle.line).frame(height: max(weight, 0.5)).accessibilityHidden(true)
    }
}

/// Kleine Abschnitts-Beschriftung („Zuletzt geprüft“), normale Schreibweise.
struct ZKLabel: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        Text(text).font(ZKStyle.label()).foregroundStyle(ZKStyle.mute).accessibilityAddTraits(.isHeader)
    }
}

/// Weiße Karte mit Radius 20 und feiner Linie (statt Schatten).
struct ZKCard: ViewModifier {
    var radius: CGFloat = ZKStyle.corner
    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)
        return content
            .background(ZKStyle.card, in: shape)
            .clipShape(shape)
            .overlay(shape.strokeBorder(ZKStyle.line, lineWidth: 1))
    }
}

extension View {
    func zkCard(radius: CGFloat = ZKStyle.corner) -> some View { modifier(ZKCard(radius: radius)) }
}
