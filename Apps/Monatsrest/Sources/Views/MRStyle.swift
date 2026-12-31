import SwiftUI
import UIKit
import PhotoCore

// Zentrale Stil-Werte von Quedo: Farben, Schriften, Raster. Alle Bildschirme nehmen sie NUR von hier (`MR.ac`, `.mr(.text)` …).

/// Aussehen: wie das iPhone, immer hell, immer dunkel.
enum MRAppearance {
    static let key = "mr.appearance"
    static let choices = [0, 1, 2]

    static func title(_ value: Int) -> String {
        switch value {
        case 1: return T("look.light")
        case 2: return T("look.dark")
        default: return T("lang.system")
        }
    }

    static func scheme(_ value: Int) -> ColorScheme? {
        switch value {
        case 1: return .light
        case 2: return .dark
        default: return nil
        }
    }
}

/// Farben, hell und dunkel. Dunkle Blätter liegen eine Stufe heller als die Seite darunter.
enum MR {
    /// Seitengrund.
    static let bg = tone(0xFFFFFF, 0x15171E, sheet: 0x1B1E27)
    /// Suchfeld, Tasten, Kategorien.
    static let surf = tone(0xF6F7FB, 0x1F222B, sheet: 0x262A35)
    static let ink = tone(0x20232E, 0xECEEF4)
    /// Nebentext und dritte Textstufe.
    static let sub = tone(0x606678, 0xA4AABA)
    static let mute = tone(0x6B7184, 0x8E94A7)
    /// Trennlinien und Umrisse.
    static let hair = tone(0xEDF0F5, 0x252934)
    static let line = tone(0xDCE0E9, 0x343947)
    /// Violett: tippbar oder Bild der Restlinie.
    static let ac = tone(0x6542CE, 0xA690F7)
    static let btn = tone(0x6542CE, 0x7B5CE6)
    static let onBtn = Color.white
    static let tint = tone(0xF2EFFF, 0x2B2448)
    /// Rot: Minus, überzogener Topf, Fehler, Löschen. Sonst nichts.
    static let over = tone(0xBD3C56, 0xEC7C96)
    static let overTint = tone(0xFCEFF2, 0x3A212B)
    /// Bernstein: ein Topf, der knapp wird, Wort und Balken, und was die KI nicht sicher gelesen hat.
    static let warn = tone(0xA85A00, 0xF0B35A)
    static let ok = tone(0x24734E, 0x55C08E)
    /// Gesperrter Knopf.
    static let track = tone(0xEEF0F5, 0x2A2E39)
    /// Aus einem Topf ausgegeben, Vormonat und ausgeschaltet.
    static let bar = tone(0xC9CDD6, 0x4D5365)
    /// Bisheriger Verlauf neben dem neuen (Kurve beim Tippen).
    static let was = tone(0xB9ACE8, 0x6A59A6)
    /// Treppe der neuen Gestaltung (`StairRamp.swift`): Vorderseite oben und unten, Oberseite, schmale rechte Seite, Glanz der Kugel.
    static let stairFront = tone(0xD6CAFB, 0x4A3C86)
    static let stairFoot = tone(0xE6DEFD, 0x382E63)
    static let stairTop = tone(0xF0EBFF, 0x6555AC)
    static let stairSide = tone(0xBBA9F3, 0x2F2658)
    static let ballLight = tone(0xDCD1FF, 0xD9CEFF)
    static let ballOverLight = tone(0xF6B9C6, 0xFBD3DC)

    private static func tone(_ light: UInt32, _ dark: UInt32, sheet: UInt32? = nil) -> Color {
        Color(UIColor { traits in
            guard traits.userInterfaceStyle == .dark else { return color(light) }
            return color(traits.userInterfaceLevel == .elevated ? sheet ?? dark : dark)
        })
    }

    private static func color(_ v: UInt32) -> UIColor {
        UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255, blue: CGFloat(v & 0xFF) / 255, alpha: 1)
    }
}

/// Eingebettete Schriften, Dateien in Resources/Fonts: Manrope für Zahlen und Titel, DM Sans für Text.
enum MRFace: String {
    case light = "Manrope-Light"
    case regular = "Manrope-Regular"
    case medium = "Manrope-Medium"
    case semibold = "Manrope-SemiBold"
    case text = "DMSans-Regular"
    case textMedium = "DMSans-Medium"

    func ui(_ size: CGFloat) -> UIFont { UIFont(name: rawValue, size: size) ?? UIFont.systemFont(ofSize: size) }
    func font(_ size: CGFloat) -> Font { Font.custom(rawValue, fixedSize: size) }
}

/// Schrift-Rangordnung: Größe und Zeilenhöhe bei normaler Schrift, dazu die Obergrenze bei großer Schrift.
enum MRType {
    /// Seitentitel 28/34.
    case title
    /// Große Zahl 68/76 (Monat, Tippen) und Summe 44/49.
    case big, figure
    /// „109,29 €“ vor „pro Tag“ 25/32.
    case perDay
    /// Abschnitt 18/24.
    case section
    /// Betrag 20/24 (Topf, Danach, Preis) und 17/22 (Zeilen).
    case amountLarge, amount
    /// Text 16/22.
    case text, strong
    /// Verweis und Zusatz 15/20.
    case link
    /// Nebenzeile 13/18.
    case note, noteStrong
    /// Achse 13/18.
    case axis, axisStrong
    /// Menüleiste 11/14.
    case tab
    /// Ziffern der Tastatur.
    case digit
    /// Knopf 16.
    case button

    private var base: (size: CGFloat, line: CGFloat, maxSize: CGFloat, maxLine: CGFloat) {
        switch self {
        case .title: return (28, 34, 38, 45)
        case .big: return (68, 76, 76, 85)
        case .figure: return (44, 49, 58, 65)
        case .perDay: return (25, 32, 44, 52)
        case .section: return (18, 24, 34, 42)
        case .amountLarge: return (20, 24, 33, 40)
        case .amount: return (17, 22, 33, 40)
        case .text, .strong: return (16, 22, 32, 40)
        case .link: return (15, 20, 29, 36)
        case .note, .noteStrong: return (13, 18, 26, 33)
        case .axis, .axisStrong: return (13, 18, 22, 28)
        case .tab: return (11, 14, 13, 16)
        case .digit: return (26, 32, 34, 42)
        case .button: return (16, 22, 32, 40)
        }
    }

    var face: MRFace {
        switch self {
        case .title, .amountLarge, .amount, .digit: return .regular
        case .big, .figure: return .light
        case .perDay: return .semibold
        case .section: return .medium
        case .text, .link, .note, .axis: return .text
        case .strong, .noteStrong, .axisStrong, .tab, .button: return .textMedium
        }
    }

    /// Laufweite in em.
    var tracking: CGFloat {
        switch self {
        case .big, .figure: return -0.045
        case .title: return -0.02
        case .perDay, .amountLarge, .amount: return -0.01
        default: return 0
        }
    }

    /// Luft zwischen Wörtern in em, zusätzlich zum Leerzeichen: Das der Titelschrift ist so schmal, dass zwei Wörter wie eines aussehen.
    static let wordSpace: CGFloat = 0.1

    /// Titel mit weiteren Wortabständen; die Buchstaben behalten ihre Laufweite.
    func spaced(_ text: String, size: CGFloat, wordSpace: CGFloat = MRType.wordSpace) -> AttributedString {
        var out = AttributedString()
        for part in text.split(omittingEmptySubsequences: false, whereSeparator: { $0 == " " || $0 == "\u{00A0}" }) {
            if part.startIndex > text.startIndex {
                var gap = AttributedString(String(text[text.index(before: part.startIndex)]))
                gap[AttributeScopes.SwiftUIAttributes.TrackingAttribute.self] = size * (tracking + wordSpace)
                out += gap
            }
            var word = AttributedString(String(part))
            word[AttributeScopes.SwiftUIAttributes.TrackingAttribute.self] = size * tracking
            out += word
        }
        return out
    }

    private var style: UIFont.TextStyle {
        switch self {
        case .title, .big, .figure: return .title1
        case .perDay, .section, .amountLarge: return .title3
        case .tab: return .caption2
        default: return .body
        }
    }

    /// Größe und Zeilenhöhe bei der eingestellten Schriftgröße.
    func metrics(_ typeSize: DynamicTypeSize) -> (size: CGFloat, line: CGFloat) {
        let b = base
        let traits = UITraitCollection(preferredContentSizeCategory: UIContentSizeCategory(typeSize))
        let size = min(UIFontMetrics(forTextStyle: style).scaledValue(for: b.size, compatibleWith: traits), b.maxSize)
        return (size, min(size * b.line / b.size, b.maxLine))
    }

    func font(_ typeSize: DynamicTypeSize) -> Font { face.font(metrics(typeSize).size) }
}

struct MRTextModifier: ViewModifier {
    let type: MRType
    @Environment(\.dynamicTypeSize) private var typeSize

    func body(content: Content) -> some View {
        let m = type.metrics(typeSize)
        let gap = m.line - type.face.ui(m.size).lineHeight
        return content
            .font(type.face.font(m.size))
            .tracking(type.tracking * m.size)
            .lineSpacing(max(0, gap))
            .padding(.vertical, gap / 2)
    }
}

/// Raster: Rand 24, Titel 66 unter dem oberen Bildrand, auf dem kleinen iPhone 28.
@MainActor
enum MRGrid {
    static let margin: CGFloat = 24
    static var screen: CGSize { UIScreen.main.bounds.size }
    static var isSmall: Bool { screen.height < 700 }
    /// Breite des Textes.
    static var inner: CGFloat { screen.width - 2 * margin }
    /// Abstand des Titels zum sicheren Bereich.
    static var top: CGFloat { isSmall ? 8 : 7 }
    /// Unter dem Knopf am unteren Rand; große iPhones haben dort schon den Platz des Home-Strichs.
    static var bottom: CGFloat { isSmall ? 12 : 0 }
    /// Höhe der Restlinie auf Begrüßung und Sperrbild.
    static func sketch(large: Bool) -> CGFloat { large ? 170 : isSmall ? 350 : min(500, screen.height - 352) }
}

extension View {
    /// Schrift, Laufweite und Zeilenhöhe einer Rangstufe.
    func mr(_ type: MRType) -> some View { modifier(MRTextModifier(type: type)) }

    /// Seitengrund bis unter die Leisten; ein Streifen oben verdeckt, was darunter durchrollt.
    func mrScreen() -> some View {
        background(MR.bg.ignoresSafeArea())
            .overlay(alignment: .top) { Color.clear.frame(height: 0).background(MR.bg, ignoresSafeAreaEdges: .top) }
    }

    /// Tippfläche größer als das Sichtbare, ohne den Abstand zu ändern.
    func mrTap(_ vertical: CGFloat = 12, _ horizontal: CGFloat = 0) -> some View {
        padding(.vertical, vertical).padding(.horizontal, horizontal)
            .contentShape(Rectangle())
            .padding(.vertical, -vertical).padding(.horizontal, -horizontal)
    }

    /// Mehrzeilig in voller Höhe, linksbündig.
    func mrWrap() -> some View { multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true) }

    /// Setzt eine Zeile so, dass ihre Grundlinie 26 unter der Oberkante liegt, in einem 36 hohen Feld.
    func mrSentenceLine() -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            Color.clear.frame(width: 0, height: 26)
            self
        }
        .frame(minHeight: 36, alignment: .top)
    }
}

extension String {
    /// Ein letztes Wort unter fünf Buchstaben bleibt beim vorletzten: Am Ende eines Absatzes steht kein kurzes Wort allein. Längere dürfen
    /// das, sonst bräche die Zeile davor weit vor dem Rand um.
    var mrTied: String {
        let words = split(separator: " ")
        guard words.count > 3, let last = words.last, last.filter(\.isLetter).count < 5, last.count + words[words.count - 2].count < 20 else { return self }
        return words.dropLast().joined(separator: " ") + "\u{00A0}" + last
    }
}

/// Zeilenumbruch von Hand: gleich lange Zeilen („ausgewogen“), kein Wort wird getrennt.
enum MRBalance {
    static func lines(_ text: String, font: UIFont, tracking: CGFloat = 0, space: CGFloat = 0, width: CGFloat) -> [String] {
        let words = text.split(separator: " ").map(String.init)
        func size(_ s: String) -> CGFloat {
            (s as NSString).size(withAttributes: [.font: font, .kern: tracking]).width + space * CGFloat(s.filter { $0 == " " }.count)
        }
        func fill(_ limit: CGFloat) -> [String] {
            var out: [String] = []
            for word in words {
                if let last = out.last, size(last + " " + word) <= limit { out[out.count - 1] = last + " " + word } else { out.append(word) }
            }
            return out
        }
        let greedy = fill(width)
        guard greedy.count > 1 else { return greedy }
        var low = words.map(size).max() ?? 0, high = width
        for _ in 0..<12 {
            let middle = (low + high) / 2
            if fill(middle).count <= greedy.count { high = middle } else { low = middle }
        }
        return fill(high)
    }
}
