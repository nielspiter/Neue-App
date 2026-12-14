import SwiftUI
import UIKit
import PhotoCore

/// Farben von Nachtbuch: Grundstil 6 „Nachtdruck“ (Design-Abstimmung Claude + Astra, Runde 2, 14.12.2026, einig).
/// Immer dunkel (Info.plist UIUserInterfaceStyle = Dark). Farblogik (Astra Runde 2, 3.2):
/// Creme = Inhalt · Grau = Nebeninformation · Orange = Hauptaktion und Weckton · Mint = Auswahl, aktiver Reiter, bestätigter Zustand.
/// Orange nie für „schlechte Nacht“, Mint nie für „gute Nacht“.
enum Palette {
    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }

    /// Hauptaktion und Weckton (Orange, 9,5:1 auf dem Grund).
    static let accent = Color(hex: 0xFFB476)
    /// Schrift auf Orange (dunkel, 9,5:1).
    static let onAccent = Color(hex: 0x211D27)
    /// Auswahl, aktiver Reiter, bestätigter Zustand (Mint).
    static let mint = Color(hex: 0x8FDED1)
    /// Hinterlegung einer Auswahl.
    static let accentSoft = Color(hex: 0x23363A)
    static let ground = Color(hex: 0x211D27)
    static let card = Color(hex: 0x312A36)
    static let line = Color(hex: 0x4A4150)
    static let ink = Color(hex: 0xF5E9D5)
    static let muted = Color(hex: 0xC6B9C5)
    /// Zweite Farbe (früher Salbei) = Mint.
    static let sage = mint
    static let sageSoft = accentSoft
    /// Nachtbildschirm (noch dunkler als der Grund).
    static let night = Color(hex: 0x16131B)
    static let nightInk = Color(hex: 0xF5E9D5)
}

/// Schriften von Nachtdruck: Literata (Buchschrift) für Überschriften, große Uhrzeiten und einzelne Zahlen,
/// Source Sans 3 für Bedienung, Tabellen und Text. Beide unter SIL Open Font License (Resources/Fonts/OFL-*.txt).
/// Wachsen mit der eingestellten Schriftgröße (relativeTo).
enum Typo {
    static func book(_ size: CGFloat, relativeTo style: Font.TextStyle = .body, bold: Bool = false) -> Font {
        .custom(bold ? "Literata-SemiBold" : "Literata-Regular", size: size, relativeTo: style)
    }
    static func text(_ size: CGFloat = 17, relativeTo style: Font.TextStyle = .body, bold: Bool = false) -> Font {
        .custom(bold ? "SourceSans3-SemiBold" : "SourceSans3-Regular", size: size, relativeTo: style)
    }
    static let body = text(17)
    static let label = text(13, relativeTo: .footnote, bold: true)
}

extension View {
    /// Abschnitt im Stil Nachtdruck: keine Karte, sondern eine Linie darüber (Linien statt Karten, kein Schatten).
    func nachtCard(padding: CGFloat = 16) -> some View {
        self.padding(.vertical, padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
    }

    /// Dunkler Aubergine-Grund über die ganze Fläche, Grundschrift Source Sans 3.
    func nachtBackground() -> some View {
        self.font(Typo.body)
            .foregroundStyle(Palette.ink)
            .background(Palette.ground.ignoresSafeArea())
    }
}

/// Überschrift in der Buchschrift Literata (wächst mit der eingestellten Schriftgröße).
struct SerifTitle: View {
    let text: String
    var style: Font.TextStyle = .largeTitle

    init(_ text: String, style: Font.TextStyle = .largeTitle) {
        self.text = text
        self.style = style
    }

    var body: some View {
        Text(text)
            .font(Typo.book(Self.size(style), relativeTo: style))
            .foregroundStyle(Palette.ink)
            .accessibilityAddTraits(.isHeader)
    }

    static func size(_ style: Font.TextStyle) -> CGFloat {
        switch style {
        case .largeTitle: return 34
        case .title: return 30
        case .title2: return 24
        case .title3: return 21
        default: return 19
        }
    }
}

/// Kleine Überschrift über einem Abschnitt.
struct SectionLabel: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(Typo.label)
            .textCase(.uppercase)
            .tracking(0.6)
            .foregroundStyle(Palette.muted)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Gefühl 1 bis 5 als neutrale Zahl in der Buchschrift (Nachtdruck: keine Gesichter, keine Wertungsfarbe; Astra Runde 2).
/// Name bleibt für die Aufrufstellen.
struct FeelingFace: View {
    let value: Int
    var size: CGFloat = 28

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 1) {
            Text(value > 0 ? "\(value)" : "–").font(Typo.book(size * 0.9, bold: true)).foregroundStyle(Palette.ink)
            Text("/5").font(Typo.text(size * 0.45)).foregroundStyle(Palette.muted)
        }
        .frame(minWidth: size, minHeight: size)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Feeling.title(value))
    }

    /// Früher Wertungsfarbe je Gefühl; jetzt überall gleich (keine gute/schlechte Färbung).
    static func fill(_ value: Int) -> Color { Palette.card }
}
