import SwiftUI
import UIKit
import PhotoCore

/// Farben von Nachtbuch (Entwurf Platz 1, „Morgenlicht“): Creme, Terrakotta, Salbei, eine dunkle Nachtkarte.
/// Jede Farbe hat eine Fassung für den dunklen Modus.
enum Palette {
    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }

    static let accent = dynamic(0xC4552B, 0xE8875F)
    static let accentSoft = dynamic(0xF6D9C6, 0x4A2A1E)
    static let ground = dynamic(0xFBF3E8, 0x1E1714)
    static let card = dynamic(0xFFFFFF, 0x2A211D)
    static let line = dynamic(0xEBDCC8, 0x3A2E28)
    static let ink = dynamic(0x33241E, 0xF3E8DC)
    static let muted = dynamic(0x74625A, 0xC9B6A8)
    static let sage = dynamic(0x4F7F68, 0x8FC1A8)
    static let sageSoft = dynamic(0xDCE9DF, 0x24362D)
    /// Dunkle Karte für „Heute Abend“ und den Nachtbildschirm (in beiden Modi dunkel).
    static let night = dynamic(0x3A2630, 0x2B1C24)
    static let nightInk = Color(hex: 0xF6EDE4)
}

extension View {
    /// Karte im Stil der App: weiße Fläche mit feiner Kante.
    func nachtCard(padding: CGFloat = 16) -> some View {
        self.padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.card, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous).stroke(Palette.line, lineWidth: 1))
    }

    /// Creme-Hintergrund der App über die ganze Fläche.
    func nachtBackground() -> some View {
        background(Palette.ground.ignoresSafeArea())
    }
}

/// Überschrift in Serifenschrift wie im Entwurf (wächst mit der eingestellten Schriftgröße).
struct SerifTitle: View {
    let text: String
    var style: Font.TextStyle = .largeTitle

    init(_ text: String, style: Font.TextStyle = .largeTitle) {
        self.text = text
        self.style = style
    }

    var body: some View {
        Text(text)
            .font(.system(style, design: .serif, weight: .semibold))
            .foregroundStyle(Palette.ink)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Kleine Überschrift über einem Abschnitt.
struct SectionLabel: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(.footnote.weight(.semibold))
            .foregroundStyle(Palette.muted)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Gesicht für das Gefühl 1 bis 5 (eigene Zeichnung, keine Emoji).
struct FeelingFace: View {
    let value: Int
    var size: CGFloat = 28

    var body: some View {
        Canvas { context, canvas in
            let s = min(canvas.width, canvas.height)
            let rect = CGRect(x: 1, y: 1, width: s - 2, height: s - 2)
            context.fill(Path(ellipseIn: rect), with: .color(Self.fill(value)))
            context.stroke(Path(ellipseIn: rect), with: .color(Palette.ink.opacity(0.55)), lineWidth: max(1.2, s / 18))
            let eye = s * 0.07
            for x in [0.36, 0.64] {
                context.fill(Path(ellipseIn: CGRect(x: s * x - eye / 2, y: s * 0.38, width: eye, height: eye)), with: .color(Palette.ink.opacity(0.8)))
            }
            var mouth = Path()
            let curve = CGFloat(value - 3) * s * 0.06
            mouth.move(to: CGPoint(x: s * 0.32, y: s * 0.64))
            mouth.addQuadCurve(to: CGPoint(x: s * 0.68, y: s * 0.64), control: CGPoint(x: s * 0.5, y: s * 0.64 + curve * 2))
            context.stroke(mouth, with: .color(Palette.ink.opacity(0.8)), style: StrokeStyle(lineWidth: max(1.4, s / 16), lineCap: .round))
        }
        .frame(width: size, height: size)
        .accessibilityLabel(Feeling.title(value))
    }

    static func fill(_ value: Int) -> Color {
        switch value {
        case 1: return Palette.dynamic(0xF2C4B3, 0x6B3A2C)
        case 2: return Palette.dynamic(0xF6D6B0, 0x6B4E2C)
        case 3: return Palette.dynamic(0xF4E3A6, 0x5E5530)
        case 4: return Palette.dynamic(0xD6E6C4, 0x3E5536)
        case 5: return Palette.dynamic(0xC3E0CF, 0x2F5444)
        default: return Palette.line
        }
    }
}
