import SwiftUI
import UIKit
import PhotoCore

/// Schrift der App: Barlow (SIL Open Font License, `Resources/Fonts`). Sachlich und gut lesbar wie auf Schildern und
/// Werkzeug, mit gleich breiten Ziffern für Beträge. Wächst mit der Textgröße des iPhones.
enum AppFont {
    static let regular = "Barlow-Regular"
    static let medium = "Barlow-Medium"
    static let semibold = "Barlow-SemiBold"
    static let bold = "Barlow-Bold"
    static let light = "Barlow-Light"
    static let all = [light, regular, medium, semibold, bold]

    static func name(_ weight: Font.Weight) -> String {
        if weight == .light || weight == .thin || weight == .ultraLight { return light }
        if weight == .medium { return medium }
        if weight == .semibold { return semibold }
        if weight == .bold || weight == .heavy || weight == .black { return bold }
        return regular
    }

    /// Grundgröße je Textart (wie iOS bei normaler Textgröße).
    static func size(_ style: Font.TextStyle) -> CGFloat {
        switch style {
        case .largeTitle: 34
        case .title: 28
        case .title2: 22
        case .title3: 20
        case .headline, .body: 17
        case .callout: 16
        case .subheadline: 15
        case .footnote: 13
        case .caption: 12
        case .caption2: 11
        default: 17
        }
    }

    /// Für PDF und Navigationsleiste; ohne Schriftdatei die Systemschrift.
    static func ui(_ name: String, size: CGFloat) -> UIFont {
        guard let font = UIFont(name: name, size: size) else { return .monospacedDigitSystemFont(ofSize: size, weight: .regular) }
        let feature: [UIFontDescriptor.FeatureKey: Int] = [.type: 6, .selector: 0]  // gleich breite Ziffern (kNumberSpacingType, kMonospacedNumbersSelector)
        return UIFont(descriptor: font.fontDescriptor.addingAttributes([.featureSettings: [feature]]), size: size)
    }

    static func ui(size: CGFloat, weight: UIFont.Weight) -> UIFont {
        switch weight {
        case .medium: ui(medium, size: size)
        case .semibold: ui(semibold, size: size)
        case .bold: ui(bold, size: size)
        default: ui(regular, size: size)
        }
    }

    /// Titel der Navigationsleiste in derselben Schrift.
    @MainActor static func applyToNavigationBar() {
        let bar = UINavigationBar.appearance()
        bar.titleTextAttributes = [.font: ui(semibold, size: 17)]
        bar.largeTitleTextAttributes = [.font: ui(semibold, size: 34)]
    }
}

extension Font {
    static func app(_ style: Font.TextStyle, _ weight: Font.Weight? = nil) -> Font {
        let chosen: Font.Weight = weight ?? (style == .headline ? .semibold : .regular)
        return .custom(AppFont.name(chosen), size: AppFont.size(style), relativeTo: style)
    }

    /// Eigene Grundgröße, die mit der Textgröße des iPhones wächst.
    static func appSize(_ size: CGFloat, _ weight: Font.Weight = .regular, relativeTo style: Font.TextStyle) -> Font {
        .custom(AppFont.name(weight), size: size, relativeTo: style)
    }

    /// Feste Größe (Skalen, Blatt-Vorschau) oder eine schon mitgewachsene Größe.
    static func appFixed(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        .custom(AppFont.name(weight), fixedSize: size)
    }
}
