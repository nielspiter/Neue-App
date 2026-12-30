import SwiftUI
import UIKit
import PhotoCore

/// Grundstil „Die Stange ist die Anzeige“: alle Stil-Werte an einer Stelle.
/// Weißer Grund ohne Karten, alles in Tinte und Grau. Orange heißt immer „mehr als letztes Mal“ und sonst nichts; Knöpfe sind dunkel.
/// Das eigene Bild ist die geladene Hantel (`LoadDrawing.swift`); sie steht nur für ein echtes Gewicht, andere Geräte haben ihr
/// eigenes Bild. Einzige Schrift ist Outfit (Zahlen dünn und groß, Titel SemiBold);
/// Lizenz Resources/Fonts/OFL-Outfit.txt. In den Dateien ist die Tabellen-Eins (`one.tf`) angeglichen: Im Original trägt sie einen
/// Fuß, die normale nicht, und beide Formen standen nebeneinander. Dazu verbinden
/// die Dateien „ft“ und „fft“ zu je einem Zeichen, sonst klafft in „Geschafft“ eine Naht. Beim Tauschen der Schrift beides wiederholen.
enum Brand {
    // MARK: Farben
    /// Nur für „mehr“: Scheiben, die heute dazukommen, „+5“ und „5 kg mehr“.
    static let accent = adaptive(light: 0xBE450F, dark: 0xFF9562)
    /// Nur im Technik-Check und nur für „daneben“: das Glied, das vom Ziel abweicht, und sein Wert. Nie neben Gewichten.
    static let miss = adaptive(light: 0xD92D20, dark: 0xFF6B5E)
    /// Schrift, Linien, Stange und Hauptknopf.
    static let ink = adaptive(light: 0x19212D, dark: 0xF1F5FA)
    /// Schrift auf dem Hauptknopf (gleich wie der Seitengrund).
    static let onInk = adaptive(light: 0xFFFFFF, dark: 0x101419)
    /// Nebentext.
    static let muted = adaptive(light: 0x5A6472, dark: 0xA5AFBC)
    /// Pfeile, Zielbereiche, Ränder.
    static let steel = adaptive(light: 0x8D97A5, dark: 0x7A8594)
    /// Ruhige Flächen: liegende Platten, Figur, Bodenlinie.
    static let oldArc = adaptive(light: 0xCBD2DA, dark: 0x3C4653)
    /// Seitengrund.
    static let page = adaptive(light: 0xFFFFFF, dark: 0x101419)
    /// Ruhegrund (Technik-Bild).
    static let calm = adaptive(light: 0xF3F6FA, dark: 0x101419)
    /// Haarlinien und Ränder.
    static let line = adaptive(light: 0xE3E8EF, dark: 0x2A323D)
    /// Felder, runde Tasten, Antworten.
    static let surface2 = adaptive(light: 0xEBEFF5, dark: 0x222A35)
    /// Mensch im Technik-Bild, im selben Licht wie die Hantel: oben heller, unten dunkler. Gedämpfte Haut, damit sie nie wie das Orange für „mehr“ wirkt.
    static let skinTop = adaptive(light: 0xE8C0A6, dark: 0xD9AC92)
    static let skinBottom = adaptive(light: 0xCF9F86, dark: 0xB5866E)
    static let skinShade = adaptive(light: 0x7E4530, dark: 0x7E4530)
    static let figureBack = adaptive(light: 0xA88372, dark: 0x6E5548)
    static let hairTop = adaptive(light: 0x4B3931, dark: 0x6E5647)
    static let hairBottom = adaptive(light: 0x33261F, dark: 0x4B3A30)
    static let hairShade = adaptive(light: 0x120B08, dark: 0x120B08)
    static let shirtTop = adaptive(light: 0xF2F5F9, dark: 0xEDF2F8)
    static let shirtBottom = adaptive(light: 0xD3DBE6, dark: 0xBAC5D3)
    static let shirtShade = adaptive(light: 0x5D6F8C, dark: 0x5D6F8C)
    static let shortsTop = adaptive(light: 0x46546E, dark: 0x76859B)
    static let shortsBottom = adaptive(light: 0x2F3B52, dark: 0x55637A)
    static let shoeTop = adaptive(light: 0x5A6981, dark: 0xF2F5F9)
    static let shoeBottom = adaptive(light: 0x46546B, dark: 0xC9D2DE)
    static let soleTop = adaptive(light: 0xF7F9FB, dark: 0xC9D2DE)
    static let soleBottom = adaptive(light: 0xD7DEE7, dark: 0x9AA6B6)
    /// Kernschatten auf Hose, Schuh und Scheibe; Schatten des Arms auf dem Körper.
    static let figureShade = adaptive(light: 0x1D2740, dark: 0x141B2A)
    static let figureCast = adaptive(light: 0x33415C, dark: 0x33415C)
    /// Nur für den Muskel, der in der Übung vor allem arbeitet, und den Punkt vor seinem Namen.
    static let muscle = adaptive(light: 0x3E6FD8, dark: 0x8DB2FF)
    /// Schein hinter den großen Motiven und der Raum im Technik-Bild (neue Gestaltung).
    static let glow = adaptive(light: 0xD9E2EE, dark: 0x2A3543)
    static let roomTop = adaptive(light: 0xF3F6FA, dark: 0x161C25)
    static let roomBottom = adaptive(light: 0xDCE4EE, dark: 0x2A3441)
    static let roomFloor = adaptive(light: 0xCBD5E2, dark: 0x1C232D)
    static let corner: CGFloat = 24

    private static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { trait in
            let v = trait.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255, blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        })
    }

    // MARK: Schriften
    /// Dieselben Schriften für die Seiten des Kerns (Fragebogen, Bezahlseite, Einstellungen).
    static let typeface = Theme.Typeface(regular: Face.outfitRegular.rawValue, strong: Face.outfitSemiBold.rawValue)

    /// Postscript-Namen der eingebetteten Schnitte (project.yml → UIAppFonts).
    private enum Face: String {
        case outfitLight = "Outfit-Light"
        case outfitRegular = "Outfit-Regular"
        case outfitMedium = "Outfit-Medium"
        case outfitSemiBold = "Outfit-SemiBold"

        /// Fehlt die Datei (z. B. in Vorschauen), fällt die Schrift auf die Systemschrift zurück.
        var isAvailable: Bool { UIFont(name: rawValue, size: 12) != nil }
    }

    /// Grundgröße je Textstil (iOS-Standard bei normaler Schriftgröße); `relativeTo:` skaliert mit der Einstellung des Nutzers.
    private static func baseSize(_ style: Font.TextStyle) -> CGFloat {
        switch style {
        case .largeTitle: return 34
        case .title: return 28
        case .title2: return 22
        case .title3: return 20
        case .headline: return 17
        case .body: return 17
        case .callout: return 16
        case .subheadline: return 15
        case .footnote: return 13
        case .caption: return 12
        case .caption2: return 11
        @unknown default: return 17
        }
    }

    private static func custom(_ face: Face, _ style: Font.TextStyle, scale: CGFloat, fallback: Font) -> Font {
        guard face.isAvailable else { return fallback }
        return .custom(face.rawValue, size: (baseSize(style) * scale).rounded(), relativeTo: style)
    }

    /// Fließtext und Beschriftungen (Outfit).
    static func font(_ style: Font.TextStyle, weight: Font.Weight = .regular) -> Font {
        let face: Face
        if weight == .bold || weight == .heavy || weight == .black || weight == .semibold {
            face = .outfitSemiBold
        } else if weight == .medium {
            face = .outfitMedium
        } else {
            face = .outfitRegular
        }
        return custom(face, style, scale: 1, fallback: .system(style, weight: weight))
    }

    /// Überschriften (Outfit SemiBold).
    static func heading(_ style: Font.TextStyle) -> Font {
        custom(.outfitSemiBold, style, scale: 1, fallback: .system(style, weight: .semibold))
    }

    /// Große Überschrift in fester Grundgröße (Name der nächsten Routine).
    static func headingBig(_ size: CGFloat) -> Font {
        guard Face.outfitSemiBold.isAvailable else { return .system(size: size, weight: .semibold) }
        return .custom(Face.outfitSemiBold.rawValue, size: size, relativeTo: .largeTitle)
    }

    /// Alle Zahlen (Gewicht, Wiederholungen, Volumen, Uhr): groß und dünn (Outfit Light, etwas größer als der Textstil).
    static func number(_ style: Font.TextStyle) -> Font {
        custom(.outfitLight, style, scale: 1.15, fallback: .system(style, weight: .light))
    }

    /// Sehr große Zahl in fester Grundgröße (Gewicht, Wiederholungen, Pausen-Uhr); wächst mit der Schriftgröße mit.
    static func big(_ size: CGFloat) -> Font {
        guard Face.outfitLight.isAvailable else { return .system(size: size, weight: .light) }
        return .custom(Face.outfitLight.rawValue, size: size, relativeTo: .largeTitle)
    }

    /// Zahl in fester Größe (schon mit der Schriftgröße gerechnet, siehe `NumberUnit`).
    static func bigFixed(_ size: CGFloat) -> Font {
        guard Face.outfitLight.isAvailable else { return .system(size: size, weight: .light) }
        return .custom(Face.outfitLight.rawValue, fixedSize: size)
    }

    /// Beschriftung in fester Größe (Menüleiste, Wochenbalken).
    static func fixed(_ size: CGFloat, medium: Bool = false) -> Font {
        let face: Face = medium ? .outfitMedium : .outfitRegular
        guard face.isAvailable else { return .system(size: size, weight: medium ? .medium : .regular) }
        return .custom(face.rawValue, fixedSize: size)
    }

    /// Beschriftung in eigener Grundgröße, die mit der Schriftgröße mitwächst.
    static func sized(_ size: CGFloat, medium: Bool = false) -> Font {
        let face: Face = medium ? .outfitMedium : .outfitRegular
        guard face.isAvailable else { return .system(size: size, weight: medium ? .medium : .regular) }
        return .custom(face.rawValue, size: size, relativeTo: .title3)
    }

    /// Zahl auf einer gezeichneten Scheibe.
    static func plateNumber(_ size: CGFloat) -> Font {
        guard Face.outfitSemiBold.isAvailable else { return .system(size: size, weight: .semibold) }
        return .custom(Face.outfitSemiBold.rawValue, fixedSize: size)
    }

    /// Kräftige Zeile neben einer großen Zahl („5 kg mehr“): 19 Medium.
    static var action: Font {
        guard Face.outfitMedium.isAvailable else { return .system(size: 19, weight: .medium) }
        return .custom(Face.outfitMedium.rawValue, size: 19, relativeTo: .headline)
    }

    /// Kleine Etiketten (z. B. „Woche“).
    static func label(_ style: Font.TextStyle = .caption) -> Font {
        custom(.outfitMedium, style, scale: 1, fallback: .system(style, weight: .medium))
    }
}
