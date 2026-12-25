import SwiftUI
import UIKit
import CoreText

/// Schriften: nur die iOS-Systemschrift (SF Pro). Jede Größe wächst mit der Textgröße des iPhones mit, bis zu der Grenze aus
/// dem Entwurf für die größte Bedienungshilfe-Stufe (Titel 28, Hauptsatz 36, Frage 29, Text 27).
enum Typo {
    /// Seitentitel „Prüfen“, „Akten“ …
    static var title: Font { scaled(20, .semibold, .title3, max: 28) }

    /// Der große Satz einer Seite.
    static func sentence(_ size: CGFloat = 29, _ weight: Font.Weight = .regular) -> Font {
        scaled(size, weight, .title1, max: max(36, size + 4))
    }

    /// Frage oder Aufforderung über den Antwortknöpfen.
    static var question: Font { scaled(17, .semibold, .headline, max: 29) }

    static func text(_ size: CGFloat, _ weight: Font.Weight = .regular, _ style: Font.TextStyle = .body) -> Font {
        scaled(size, weight, uiStyle(style), max: size >= 26 ? size * 1.3 : size <= 14 ? 23 : 27)
    }

    /// Beträge und Tage, ohne tabellarische Ziffern (sonst klafft „1 3 Tage“). Große Zahlen wachsen nicht weiter, sie sind schon das Größte auf der Seite.
    static func value(_ size: CGFloat, _ style: Font.TextStyle = .title) -> Font {
        scaled(size, size >= 40 ? .regular : .semibold, uiStyle(style), max: max(size, 40))
    }

    /// Für Leiste und Beschriftungen an den Bahnen: wächst nur wenig mit, der Platz ist fest.
    static func fixed(_ size: CGFloat, _ weight: Font.Weight = .regular, max: CGFloat) -> Font {
        Font(fixedUI(size, weight, max: max))
    }

    /// Dieselbe Schrift zum Ausmessen (passt „Heute“ noch neben das Enddatum?).
    static func fixedUI(_ size: CGFloat, _ weight: Font.Weight = .regular, max: CGFloat) -> UIFont {
        UIFontMetrics(forTextStyle: .caption1).scaledFont(for: UIFont.systemFont(ofSize: size, weight: uiWeight(weight)), maximumPointSize: max)
    }

    static func width(_ text: String, _ font: UIFont) -> CGFloat {
        ceil((text as NSString).size(withAttributes: [.font: font]).width)
    }

    /// Wie weit die erste Ziffer eines großen Betrags von der Textkante wegsteht (jede Ziffer hat links etwas eigene Luft).
    static func leadingGap(_ text: String, size: CGFloat) -> CGFloat {
        let font = UIFont.systemFont(ofSize: size, weight: .regular)
        let line = CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: [.font: font]))
        let box = CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)
        return box.isNull || box.isInfinite ? 0 : max(box.minX, 0)
    }

    private static func scaled(_ size: CGFloat, _ weight: Font.Weight, _ style: UIFont.TextStyle, max limit: CGFloat) -> Font {
        let font = UIFont.systemFont(ofSize: size, weight: uiWeight(weight))
        return Font(UIFontMetrics(forTextStyle: style).scaledFont(for: font, maximumPointSize: limit))
    }

    private static func uiWeight(_ w: Font.Weight) -> UIFont.Weight {
        switch w {
        case .medium: return .medium
        case .semibold: return .semibold
        case .bold: return .bold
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
