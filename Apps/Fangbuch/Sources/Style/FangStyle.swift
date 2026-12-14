import SwiftUI
import UIKit
import PhotoCore

/// Grundstil „Chartreuse und Tusche“ (Entwürfe v3, Platz 1, `entwuerfe/bewertung.md`): steingrauer Grund, schwarze Tusche-Linien
/// statt Karten und Schatten, Chartreuse nur als Fläche mit Tusche-Schrift, schmale Titel (Sofia Sans Condensed) und eine
/// Textschrift für schlechte Sicht (Atkinson Hyperlegible). Alle Stil-Werte stehen nur hier, damit der Grundstil austauschbar bleibt.
/// Die Ampel (Grün maßig, Gelb knapp, Rot zurück) steht immer zusammen mit einem Wort.
enum FangStyle {
    // MARK: Farben

    /// Grund (hell #F1F2EF, dunkel #0E0F10).
    static let paper = dynamic(light: 0xF1F2EF, dark: 0x0E0F10)
    /// Tusche: Schrift und Linien (hell #121416, dunkel #ECEDE8).
    static let ink = dynamic(light: 0x121416, dark: 0xECEDE8)
    /// Chartreuse: nur als Fläche, darauf immer `onChartreuse`.
    static let chartreuse = Color(hex: 0xC9E22C)
    /// Schrift auf Chartreuse, in beiden Fassungen schwarz.
    static let onChartreuse = Color(hex: 0x121416)
    /// Nebentext (mindestens 4,5:1 auf dem Grund).
    static let sub = dynamic(light: 0x4A4E52, dark: 0xA9ACA6)
    /// Haarlinien der Tabellen.
    static let hairline = dynamic(light: 0xB4B8B1, dark: 0x3C3F42)
    /// Leise Fläche (z. B. Nacht im Beißzeit-Bild).
    static let shade = dynamic(light: 0xD6D9D2, dark: 0x25282B)
    /// Hintergrund hinter dem Fangfoto.
    static let photoBackdrop = Color(hex: 0x3A444C)
    /// Ampel: maßig.
    static let ok = dynamic(light: 0x2E7D32, dark: 0x6CC070)
    /// Ampel: knapp, prüfen.
    static let warn = dynamic(light: 0x8A5A00, dark: 0xE0A93B)
    /// Ampel: zurück, Schonzeit, Schonmaß-Linie.
    static let bad = dynamic(light: 0xC62828, dark: 0xFF6B60)

    /// Farbe mit eigenem Wert in der dunklen Fassung.
    static func dynamic(light: UInt32, dark: UInt32) -> Color {
        func ui(_ v: UInt32) -> UIColor {
            UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255, blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        }
        return Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? ui(dark) : ui(light) })
    }

    // MARK: Linien und Ecken

    /// Haarlinie (Tabellen, Trennlinien).
    static let hair: CGFloat = 1
    /// Tusche-Linie (unter Überschriften, Rahmen).
    static let rule: CGFloat = 2
    /// Ecken: klein 2, normal 3, groß 4 pt.
    static let cornerSmall: CGFloat = 2
    static let corner: CGFloat = 3
    static let cornerLarge: CGFloat = 4
    /// Seitenrand der Bildschirme.
    static let gutter: CGFloat = 20

    // MARK: Schriften

    /// PostScript-Namen der eingebundenen Schriften (Resources/Fonts, in project.yml unter `UIAppFonts`).
    enum Face {
        static let display = "SofiaSansCondensed-ExtraBold"
        static let displayBold = "SofiaSansCondensed-Bold"
        static let text = "AtkinsonHyperlegible-Regular"
        static let textBold = "AtkinsonHyperlegible-Bold"
        static let all = [display, displayBold, text, textBold]
    }

    /// Welche Schriften wirklich geladen sind. Fehlt eine, nimmt die App die Systemschrift.
    static let loadedFaces: Set<String> = Set(Face.all.filter { UIFont(name: $0, size: 12) != nil })

    /// Titel und Zahlen (Sofia Sans Condensed), wächst mit der Textgröße des iPhones.
    static func display(_ size: CGFloat, relativeTo style: Font.TextStyle = .largeTitle, bold: Bool = false) -> Font {
        let name = bold ? Face.displayBold : Face.display
        if loadedFaces.contains(name) { return .custom(name, size: size, relativeTo: style) }
        return .system(size: size, weight: bold ? .bold : .heavy).width(.condensed)
    }

    /// Kleine Überschrift in Großbuchstaben (z. B. „HEUTIGE SEITE · FANGLISTE“).
    static func label(_ size: CGFloat = 12) -> Font {
        display(size, relativeTo: .caption, bold: true)
    }

    /// Fließtext (Atkinson Hyperlegible), wächst mit der Textgröße des iPhones.
    static func text(_ style: Font.TextStyle = .body, bold: Bool = false) -> Font {
        let name = bold ? Face.textBold : Face.text
        if loadedFaces.contains(name) { return .custom(name, size: baseSize(style), relativeTo: style) }
        return .system(style, weight: bold ? .bold : .regular)
    }

    /// Grundgröße je Textstil (wie die Systemschrift bei Standard-Textgröße).
    static func baseSize(_ style: Font.TextStyle) -> CGFloat {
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
        default: return 17
        }
    }
}

extension View {
    /// Grund des Grundstils hinter dem ganzen Bildschirm.
    func fangBackground() -> some View {
        background(FangStyle.paper.ignoresSafeArea())
    }
}
