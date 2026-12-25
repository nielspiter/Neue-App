import SwiftUI
import UIKit

/// Gestaltung „Leuchtstift“ (Meisterentwurf 12/2026): Schwarz auf Weiß wie die Zutatenliste. Farbe trägt nur der Strich über
/// Auffälligem und der Fotografieren-Knopf (Mandarine). Es gibt nie Grün: Ohne Strich heißt nur „nichts Fragliches“.
enum ZKStyle {
    // MARK: Farben (hell / dunkel)
    static let ink = dyn(0x111318, 0xF2F3F5)          // Schrift, Hauptknopf, Auswahl
    static let onInk = dyn(0xFFFFFF, 0x111318)        // Schrift auf dem Hauptknopf
    static let page = dyn(0xFFFFFF, 0x0B0B0F)         // Seiten, Lücke im Strich
    static let soft = dyn(0xF3F4F7, 0x1A1B21)         // runde Kopfknöpfe, Erklärung, Suchfeld
    static let paper = dyn(0xF3F4F7, 0x0B0B0F)        // Grund der Blätter mit Formular
    static let card = dyn(0xFFFFFF, 0x1A1B21)         // Bildkarte zum Teilen
    static let line = dyn(0xE9EBEF, 0x25272E)         // feine Linien
    static let mute = dyn(0x646B78, 0xA0A6B2)         // Nebentext
    static let quiet = dyn(0xB4B9C4, 0x575C68)        // leere Auswahl, abgeschnittener Text
    static let accent = dyn(0xF2610D, 0xF2610D)       // Mandarine: nur Fotografieren
    static let onMark = dyn(0x111318, 0x111318)       // Schrift auf Strich und Mandarine
    static let danger = dyn(0xB3261E, 0xB3261E)       // Löschen beim Wischen

    // MARK: Leuchtstift: Fläche und dichteres Ende
    static let unclear = dyn(0xFFD05A, 0xF2B93B)      // fraglich
    static let unclearEnd = dyn(0xFFC23A, 0xE3A621)
    static let conflicts = dyn(0xFFA89E, 0xF28478)    // passt nicht
    static let conflictsEnd = dyn(0xFF9488, 0xE57165)

    /// Seitenrand.
    static let margin: CGFloat = 20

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
    /// Lesetext.
    static func text(_ size: CGFloat = 16, weight: Font.Weight = .regular, relativeTo style: Font.TextStyle = .body) -> Font {
        system(size, relativeTo: style, weight: weight)
    }
    /// Größe für große Wörter: wächst mit, wird aber kleiner, sobald das längste Wort nicht in eine Zeile passt.
    static func fitting(_ text: String, size: CGFloat, largest: CGFloat, width: CGFloat) -> CGFloat {
        let wanted = min(scaled(size, .largeTitle), largest)
        let font = UIFont.systemFont(ofSize: wanted, weight: .semibold)
        let widest = text.split(whereSeparator: \.isWhitespace)
            .map { (String($0) as NSString).size(withAttributes: [.font: font]).width }.max() ?? 0
        return widest > width && width > 0 ? wanted * width / widest : wanted
    }

    /// Breite des Inhalts zwischen den Rändern.
    @MainActor static var contentWidth: CGFloat { UIScreen.main.bounds.width - 2 * margin }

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
