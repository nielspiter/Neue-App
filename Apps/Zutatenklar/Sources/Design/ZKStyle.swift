import SwiftUI
import UIKit
import CoreText

/// Grundstil „Zutatenverzeichnis“ (Platz 1 der Entwurfs-Fassung 2 vom 14.12.2026, `entwuerfe/gen_frage2.py`, SOLL.md Abschnitt 16).
/// Vorbild ist die Packung selbst: Schwarz auf Weiß, Balkenlinien in drei Stärken wie die Nährwerttabelle,
/// schmale Großbuchstaben-Titel (Archivo Narrow), Text in Libre Franklin, Textmarker-Gelb nur für angestrichene Zutaten.
/// Alle Werte liegen hier zentral, damit ein anderer Grundstil (Kassenbon, Kreidetafel, …) ohne Umbau der Abläufe möglich bleibt.
enum ZKStyle {
    // MARK: Farben (hell / dunkel)
    static let ink = dyn(0x111111, 0xF2F2F2)          // Schrift, Linien, Hauptknopf
    static let paper = dyn(0xFFFFFF, 0x0E0E0E)        // Hintergrund
    static let mute = dyn(0x4A4A4A, 0xB4B4B4)         // Nebentext (dunkel genug für Ladenlicht)
    static let marker = dyn(0xFFE14D, 0x8A6E00)       // Textmarker-Gelb, nur für angestrichene Zutaten
    static let onInk = dyn(0xFFFFFF, 0x111111)        // Schrift auf dem Hauptknopf

    // MARK: Linien wie die Nährwerttabelle
    static let ruleHeavy: CGFloat = 8
    static let ruleMedium: CGFloat = 3
    static let ruleHair: CGFloat = 1
    static let corner: CGFloat = 0

    // MARK: Schriften (drei klar verschiedene Stufen)
    static let headFamily = "Archivo Narrow"
    static let textFamily = "Libre Franklin"

    /// Titel: schmale Großbuchstaben, groß.
    static func head(_ size: CGFloat = 34, relativeTo style: Font.TextStyle = .largeTitle) -> Font {
        custom(headFamily, size: size, relativeTo: style, weight: .bold)
    }
    /// Etikett-Beschriftung: klein, gesperrt, Großbuchstaben (mit `.tracking(1.2)` und `.textCase(.uppercase)` verwenden).
    static func label(_ size: CGFloat = 12) -> Font {
        custom(headFamily, size: size, relativeTo: .caption, weight: .bold)
    }
    /// Lesetext.
    static func text(_ size: CGFloat = 16, weight: Font.Weight = .regular, relativeTo style: Font.TextStyle = .body) -> Font {
        custom(textFamily, size: size, relativeTo: style, weight: weight)
    }

    private static func custom(_ family: String, size: CGFloat, relativeTo style: Font.TextStyle, weight: Font.Weight) -> Font {
        registerFonts()
        guard UIFont(name: family, size: size) != nil || !UIFont.fontNames(forFamilyName: family).isEmpty else {
            return .system(style, design: .default, weight: weight)   // Rückfall, falls die Datei fehlt
        }
        return Font.custom(family, size: size, relativeTo: style).weight(weight)
    }

    // MARK: Schriften aus dem App-Paket anmelden (ohne Info.plist-Eintrag)
    static let fontFiles = ["ArchivoNarrow-Variable", "LibreFranklin-Variable"]
    private static var registered = false
    static func registerFonts(bundle: Bundle = .main) {
        guard !registered else { return }
        registered = true
        for name in fontFiles {
            if let url = bundle.url(forResource: name, withExtension: "ttf") {
                CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
            }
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

/// Balkenlinie wie in der Nährwerttabelle (schwer, mittel, fein).
struct ZKRule: View {
    var weight: CGFloat = ZKStyle.ruleHeavy
    var body: some View {
        Rectangle().fill(ZKStyle.ink).frame(height: weight).accessibilityHidden(true)
    }
}

/// Kleine Etikett-Beschriftung über einem Abschnitt („ZULETZT GEPRÜFT“).
struct ZKLabel: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        Text(text).font(ZKStyle.label()).tracking(1.2).textCase(.uppercase)
            .foregroundStyle(ZKStyle.ink).accessibilityAddTraits(.isHeader)
    }
}
