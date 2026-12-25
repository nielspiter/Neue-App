import SwiftUI
import UIKit
import PhotoCore

/// Text, der bis zur größten Bedienungshilfen-Stufe mitwächst, ohne dass ein Wort zerbricht: Passt sein längstes Wort nicht in
/// eine Zeile, wird genau dieser Text so viel kleiner, dass es passt. In den normalen Größen ist es gewöhnlicher Text.
struct FitText: View {
    let text: String
    /// Größe in der Grundeinstellung. Bei der Systemschrift gilt die des Stils.
    var size: CGFloat = 17
    var weight: Font.Weight = .regular
    var style: Font.TextStyle = .body
    /// Systemschrift statt Gantari.
    var isSystem = false
    /// So viel schmaler als die Seite ist der Platz (Einzug, Karte, Kästchen).
    var inset: CGFloat = 0
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Text(text).font(font).fixedSize(horizontal: false, vertical: true)
    }

    private var font: Font {
        guard typeSize.isAccessibilitySize else {
            return isSystem ? Font.system(style, weight: weight) : AppRecipe.Typo.gantari(size, weight, relativeTo: style)
        }
        let fitted = WordFit.size(of: text, size: size, weight: weight, style: style, isSystem: isSystem, typeSize: typeSize,
                                  width: UIScreen.main.bounds.width - AppRecipe.margin * 2 - inset)
        return isSystem ? Font.system(size: fitted, weight: weight) : Font.custom(AppRecipe.Typo.name(weight), fixedSize: fitted)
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
        // Zwei Prozent Luft: Kleine Größen laufen etwas weiter als die gemessenen 100 Punkt.
        return min(wanted, (width / measured * 98).rounded(.down))
    }

    static func size(of text: String, size: CGFloat, weight: Font.Weight, style: Font.TextStyle, isSystem: Bool,
                     typeSize: DynamicTypeSize, width: CGFloat) -> CGFloat {
        let traits = UITraitCollection(preferredContentSizeCategory: category(typeSize))
        let metrics = uiStyle(style)
        let wanted = isSystem ? UIFont.preferredFont(forTextStyle: metrics, compatibleWith: traits).pointSize
            : UIFontMetrics(forTextStyle: metrics).scaledValue(for: size, compatibleWith: traits)
        let sample = isSystem ? UIFont.systemFont(ofSize: 100, weight: isStrong(weight) ? .semibold : .regular)
            : UIFont(name: AppRecipe.Typo.name(weight), size: 100) ?? UIFont.systemFont(ofSize: 100)
        let widest = words(text).map { ($0 as NSString).size(withAttributes: [NSAttributedString.Key.font: sample]).width }.max() ?? 0
        return self.size(wanted: wanted, measured: widest, width: width)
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
