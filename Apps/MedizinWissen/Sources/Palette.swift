import SwiftUI
import UIKit
import PhotoCore

/// Grundstil „Antwortbogen“: kühles Blaupapier, Kreuz-Blau, Korrekturrot nur für „falsch“, nur Kästchen (keine runden Ecken),
/// Zahlen in Mono-Schrift. Alle Stil-Werte stehen hier, damit ein späterer Wechsel des Grundstils eine Datei betrifft.
enum Palette {
    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }

    /// Kreuz-Blau: Hauptfarbe, Quelle, „richtig“.
    static let blue = dynamic(0x1238A8, 0x7E9DFF)
    /// Korrekturrot: nur für „falsch“ und „bitte prüfen“.
    static let red = dynamic(0xD9461A, 0xFF7A4D)
    static let paper = dynamic(0xF3F7FF, 0x0B1430)
    static let card = dynamic(0xFFFFFF, 0x121D40)
    static let ink = dynamic(0x0D1A3A, 0xEEF2FF)
    static let muted = dynamic(0x5A6890, 0xA3B0D6)
    static let line = dynamic(0xB9C8EA, 0x2C3A66)
    static let blueSoft = dynamic(0xE3EAFB, 0x1A2A5C)

    /// Mono-Zahlen wie auf dem Bogen (wachsen mit der eingestellten Schriftgröße).
    static func number(_ style: Font.TextStyle = .title) -> Font {
        .system(style, design: .monospaced, weight: .semibold)
    }
}

extension View {
    /// Feld im Antwortbogen: weiße Fläche, feine blaue Kante, eckig.
    func bogenFeld(padding: CGFloat = 16) -> some View {
        self.padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.card)
            .overlay(Rectangle().stroke(Palette.line, lineWidth: 1))
    }

    func bogenHintergrund() -> some View {
        background(Palette.paper.ignoresSafeArea())
    }
}

/// Ankreuz-Kästchen (Markenzeichen): leer, angekreuzt (blau) oder als falsch markiert (rot).
struct Kaestchen: View {
    enum Mark { case empty, crossed, wrong }
    var state: Mark = .empty
    var size: CGFloat = 22

    var body: some View {
        Canvas { context, canvas in
            let s = min(canvas.width, canvas.height)
            let rect = CGRect(x: 1, y: 1, width: s - 2, height: s - 2)
            let color = state == .wrong ? Palette.red : Palette.blue
            context.stroke(Path(rect), with: .color(color), lineWidth: max(1.5, s / 12))
            guard state != .empty else { return }
            var cross = Path()
            let i = s * 0.26
            cross.move(to: CGPoint(x: i, y: i)); cross.addLine(to: CGPoint(x: s - i, y: s - i))
            cross.move(to: CGPoint(x: s - i, y: i)); cross.addLine(to: CGPoint(x: i, y: s - i))
            context.stroke(cross, with: .color(color), style: StrokeStyle(lineWidth: max(2, s / 7), lineCap: .square))
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
