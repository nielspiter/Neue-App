import SwiftUI
import PhotoCore

/// Schriften nach DESIGN_STANDARD.md: iOS-Systemschrift (SF Pro), Zahlen in SF Pro Rounded; Titel semibold, große Zahlen leicht.
/// Die Grundgröße wächst mit der Textgröße des iPhones mit (UIFontMetrics der passenden Textrolle).
enum Typo {
    static func head(_ size: CGFloat, _ style: Font.TextStyle = .largeTitle) -> Font {
        make(size, .semibold, style, rounded: false)
    }

    static func text(_ size: CGFloat, _ weight: Font.Weight = .regular, _ style: Font.TextStyle = .body) -> Font {
        make(size, weight, style, rounded: false)
    }

    /// Wertziffern (Codes, Beträge, Tage): SF Pro Rounded, gleich breite Ziffern; große Zahlen leicht.
    static func value(_ size: CGFloat, _ style: Font.TextStyle = .title) -> Font {
        make(size, size >= 40 ? .regular : .semibold, style, rounded: true).monospacedDigit()
    }

    /// Schrift des Briefs (New York): nur auf dem Blatt, nirgends sonst.
    static func serif(_ size: CGFloat, _ weight: Font.Weight = .regular, _ style: Font.TextStyle = .body) -> Font {
        Font(UIFontMetrics(forTextStyle: uiStyle(style)).scaledFont(for: serifFont(size, weight), maximumPointSize: size * 2.4))
    }

    /// Brief als Bild (Begrüßung, „Geld ist da“): feste Größe, das Blatt ist dort Schmuck.
    static func serifFixed(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font { Font(serifFont(size, weight)) }

    /// Unterschrift in Schreibschrift.
    static func signature(_ size: CGFloat, fixed: Bool) -> Font {
        let font = UIFont(name: "SnellRoundhand", size: size) ?? serifFont(size, .regular)
        return fixed ? Font(font) : Font(UIFontMetrics(forTextStyle: .body).scaledFont(for: font, maximumPointSize: size * 1.8))
    }

    private static func serifFont(_ size: CGFloat, _ weight: Font.Weight) -> UIFont {
        let font = UIFont.systemFont(ofSize: size, weight: uiWeight(weight))
        guard let d = font.fontDescriptor.withDesign(.serif) else { return font }
        return UIFont(descriptor: d, size: size)
    }

    static let label = text(13, .medium, .footnote)

    /// Große Beträge leicht (SF Pro Rounded, light), z. B. „422,48 €“ im Profil.
    static func light(_ size: CGFloat, _ style: Font.TextStyle = .largeTitle) -> Font {
        make(size, .light, style, rounded: true).monospacedDigit()
    }

    /// Für Leiste, Fristband und Monatsnamen: wächst nur wenig mit, der Platz ist fest.
    static func fixed(_ size: CGFloat, _ weight: Font.Weight = .regular, max: CGFloat) -> Font {
        let font = UIFont.systemFont(ofSize: size, weight: uiWeight(weight))
        return Font(UIFontMetrics(forTextStyle: .caption1).scaledFont(for: font, maximumPointSize: max))
    }

    private static func make(_ size: CGFloat, _ weight: Font.Weight, _ style: Font.TextStyle, rounded: Bool) -> Font {
        var font = UIFont.systemFont(ofSize: size, weight: uiWeight(weight))
        if rounded, let d = font.fontDescriptor.withDesign(.rounded) { font = UIFont(descriptor: d, size: size) }
        // Große Titel und Beträge wachsen nur bis zu einer Grenze: Bei größter Schrift bliebe sonst ein Wort je Zeile.
        // Fließtext wächst bis zum 2,6-Fachen, also mit jeder Stufe der Bedienungshilfen.
        let limit = size >= 26 ? max(size * 1.5, 52) : size * 2.6
        return Font(UIFontMetrics(forTextStyle: uiStyle(style)).scaledFont(for: font, maximumPointSize: limit))
    }

    private static func uiWeight(_ w: Font.Weight) -> UIFont.Weight {
        switch w {
        case .ultraLight: return .ultraLight
        case .thin: return .thin
        case .light: return .light
        case .medium: return .medium
        case .semibold: return .semibold
        case .bold: return .bold
        case .heavy: return .heavy
        case .black: return .black
        default: return .regular
        }
    }

    private static func uiStyle(_ s: Font.TextStyle) -> UIFont.TextStyle {
        switch s {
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
}
