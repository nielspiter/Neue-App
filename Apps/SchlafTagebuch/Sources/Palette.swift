import SwiftUI
import UIKit
import PhotoCore

/// Farben von Nachtbuch nach dem Projektstandard Design (koordination/DESIGN_STANDARD.md, 14.12.2026, Vorrang vor „Nachtdruck“):
/// helle, kühle Grundlage wie Cal AI, weiße Karten, eine eigene Akzentfarbe „Nachtlicht-Bernstein“ (15.12.2026: Lavendelblau fiel bei Astra
/// und im Blindtest durch, zu nah an Indigo; Grün ist im Portfolio vierfach belegt), echtes Dunkel im dunklen Modus.
/// Bernstein nur als Fläche (Knopf, Treppe, Unterstreichung); Schrift bleibt Grafit, weil Bernstein auf Weiß zu schwach ist.
/// Der Nachtbildschirm ist immer tiefschwarz (blendet nachts nicht).
enum Palette {
    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }

    /// Akzent Nachtlicht-Bernstein (Honig): Hauptknopf, Treppe, Auswahl-Strich. Nur Fläche, nie kleine Schrift auf Weiß.
    static let accent = dynamic(0xDE9226, 0xD99A3E)
    /// Schrift auf dem Akzent (Grafit, ca. 7:1).
    static let onAccent = dynamic(0x191C23, 0x0B0B0F)
    /// Hervorgehobene Schrift und Symbole: hell Grafit (lesbar), dunkel gedämpftes Bernstein.
    static let accentInk = dynamic(0x191C23, 0xE0A957)
    /// Früherer Name für hervorgehobene Schrift.
    static let mint = accentInk
    /// Helle Tönung des Akzents (Hinterlegung einer Auswahl).
    static let accentSoft = dynamic(0xFCF1DF, 0x2E2414)
    static let ground = dynamic(0xF6F7F9, 0x0B0B0F)
    static let card = dynamic(0xFFFFFF, 0x16171C)
    static let line = dynamic(0xECEDF0, 0x26272D)
    static let ink = dynamic(0x111827, 0xF3F4F6)
    static let muted = dynamic(0x6B7280, 0x9CA3AF)
    static let sage = accent
    static let sageSoft = accentSoft
    /// Nachtbildschirm (immer dunkel).
    static let night = Color(hex: 0x0B0B0F)
    static let nightInk = Color(hex: 0xF3F4F6)
    static let nightMuted = Color(hex: 0x9CA3AF)
    static let nightLine = Color(hex: 0x26272D)
    /// Gedämpftes Bernstein für den Nachtbildschirm (blendet im dunklen Raum nicht).
    static let nightAccent = Color(hex: 0xC98A2E)
}

/// Schrift nach Projektstandard: iOS-Systemschrift, große Zahlen und Uhrzeiten in SF Pro Rounded (leicht),
/// Titel semibold, Text regular. Wächst mit der eingestellten Schriftgröße.
enum Typo {
    /// Zahlen, Uhrzeiten (SF Pro Rounded). `bold` = semibold.
    static func book(_ size: CGFloat, relativeTo style: Font.TextStyle = .body, bold: Bool = false) -> Font {
        .system(size: size, weight: bold ? .semibold : (size >= 34 ? .light : .regular), design: .rounded)
    }
    static func text(_ size: CGFloat = 17, relativeTo style: Font.TextStyle = .body, bold: Bool = false) -> Font {
        .system(size: size, weight: bold ? .semibold : .regular)
    }
    static func title(_ size: CGFloat) -> Font { .system(size: size, weight: .semibold) }
    static let body = text(17)
    static let label = text(13, relativeTo: .footnote, bold: true)
}

extension View {
    /// Weiße Karte (Radius 20, sehr leichter Schatten, feine Linie) nach Projektstandard.
    func nachtCard(padding: CGFloat = 16) -> some View {
        self.padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Palette.line, lineWidth: 1))
            .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
    }

    /// Helle kühle Grundfläche, Grundschrift System.
    func nachtBackground() -> some View {
        self.font(Typo.body)
            .foregroundStyle(Palette.ink)
            .background(Palette.ground.ignoresSafeArea())
    }
}

/// Überschrift in SF Pro semibold (keine Serifen, Projektstandard).
struct SerifTitle: View {
    let text: String
    var style: Font.TextStyle = .largeTitle

    init(_ text: String, style: Font.TextStyle = .largeTitle) {
        self.text = text
        self.style = style
    }

    var body: some View {
        Text(text)
            .font(Typo.title(Self.size(style)))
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
            .foregroundStyle(Palette.muted)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Gefühl 1 bis 5 als neutrale Zahl in SF Pro Rounded (keine Gesichter, keine Wertungsfarbe; Astra Runde 2).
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
