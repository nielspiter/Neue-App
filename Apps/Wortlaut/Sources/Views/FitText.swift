import SwiftUI
import UIKit
import PhotoCore

/// Text, der bis zur größten Bedienungshilfen-Stufe mitwächst, ohne dass ein Wort zerbricht: Passt sein längstes Wort nicht in
/// eine Zeile, wird genau dieser Text so viel kleiner, dass es passt. In den normalen Größen ist es gewöhnlicher Text.
struct FitText: View {
    let text: String
    /// Größe in der Grundeinstellung.
    var size: CGFloat = 17
    var weight: Font.Weight = .regular
    var style: Font.TextStyle = .body
    /// Die Größe des Stils statt `size`.
    var isStyleSize = false
    /// So viel schmaler als die Seite ist der Platz (Einzug, Karte, Kästchen).
    var inset: CGFloat = 0
    /// Gleichrangige Texte daneben: Alle bekommen die Größe, in der auch das längste Wort der anderen passt.
    var peers: [String] = []
    /// Unterstrichen am Ende, z. B. „ganz lesen“.
    var tail: String?
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        sized.fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder private var sized: some View {
        if typeSize.isAccessibilitySize {
            words.font(.system(size: fitted, weight: weight))
        } else if isStyleSize {
            words.font(.system(style, weight: weight))
        } else {
            words.typo(size, weight, relativeTo: style)
        }
    }

    private var words: Text {
        guard let tail else { return Text(text) }
        return Text(text + " ") + Text(tail).underline()
    }

    private var fitted: CGFloat {
        WordFit.size(of: ([text, tail ?? ""] + peers).joined(separator: " "), size: size, weight: weight, style: style, isStyleSize: isStyleSize, typeSize: typeSize,
                     width: UIScreen.main.bounds.width - AppRecipe.margin * 2 - inset)
    }
}

/// Rechnet aus, wie groß ein Text höchstens stehen darf.
@MainActor
enum WordFit {
    /// Was iOS nicht umbricht: Ein geschütztes Leerzeichen hält zusammen, nach einem Bindestrich darf eine neue Zeile beginnen.
    static func words(_ text: String) -> [String] {
        text.split { $0 == " " || $0.isNewline || $0 == "-" }.map(String.init)
    }

    /// `wanted` oder kleiner, wenn das breiteste Wort sonst nicht in `width` passt. `measured` = seine Breite bei 100 Punkt.
    static func size(wanted: CGFloat, measured: CGFloat, width: CGFloat) -> CGFloat {
        guard measured > 0, width > 0 else { return wanted }
        // Vier Prozent Luft: San Francisco läuft in kleineren Größen etwas weiter als bei den gemessenen 100 Punkt.
        return min(wanted, (width / measured * 96).rounded(.down))
    }

    static func size(of text: String, size: CGFloat, weight: Font.Weight, style: Font.TextStyle, isStyleSize: Bool,
                     typeSize: DynamicTypeSize, width: CGFloat) -> CGFloat {
        let traits = UITraitCollection(preferredContentSizeCategory: category(typeSize))
        let metrics = uiStyle(style)
        let wanted = isStyleSize ? UIFont.preferredFont(forTextStyle: metrics, compatibleWith: traits).pointSize
            : UIFontMetrics(forTextStyle: metrics).scaledValue(for: size, compatibleWith: traits)
        return self.size(wanted: wanted, measured: widest(text, weight: weight), width: width)
    }

    /// Breite des breitesten Worts bei 100 Punkt.
    static func widest(_ text: String, weight: Font.Weight) -> CGFloat {
        let sample = UIFont.systemFont(ofSize: 100, weight: isStrong(weight) ? .semibold : .regular)
        return words(text).map { ($0 as NSString).size(withAttributes: [NSAttributedString.Key.font: sample]).width }.max() ?? 0
    }

    private static func isStrong(_ weight: Font.Weight) -> Bool { weight == .semibold || weight == .bold }

    private static func category(_ size: DynamicTypeSize) -> UIContentSizeCategory {
        switch size {
        case .accessibility1: return .accessibilityMedium
        case .accessibility2: return .accessibilityLarge
        case .accessibility3: return .accessibilityExtraLarge
        case .accessibility4: return .accessibilityExtraExtraLarge
        case .accessibility5: return .accessibilityExtraExtraExtraLarge
        default: return .large
        }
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
        default: return .body
        }
    }
}
