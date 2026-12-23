import SwiftUI
import UIKit

/// Farben „Form und Farbe“: Sender koralle, Ton gelb, Steuern blau; hell und dunkel. Alle Farben nur hier.
/// Farbe trägt nie allein eine Bedeutung: Jede Form hat dazu Wort oder Zeichen und ihren festen Platz.
enum Palette {
    static let bg = dyn(0xFFFFFF, 0x0A0C16)
    static let ink = dyn(0x151A33, 0xF0F2FF)
    static let sub = dyn(0x5C6280, 0xA3A9C8)
    static let line = dyn(0xE3E6F0, 0x282D45)
    /// Umriss von Stumm, Aus, leerer Auswahl.
    static let rim = dyn(0x8A90AC, 0x6E7492)
    /// Umriss der App-Pillen.
    static let pill = dyn(0xC9CEE0, 0x3A4060)
    /// Gewähltes (Geräte, Preis, zuletzt geöffnete App).
    static let steer = dyn(0xE3EAFF, 0x1D2850)
    /// Steuern: Kreis, Ziffern, Wischfläche. Dunkel sind alle Tastenflächen gleich ruhig, die Farbe trägt nur Kontur und Zeichen.
    static let pad = dyn(0xE3EAFF, 0x181B28)
    static let onPad = dyn(0x151A33, 0x7F9BFF)
    static let blue = dyn(0x2F55F0, 0x7E9BFF)
    static let onBlue = dyn(0xFFFFFF, 0x0A0C16)
    static let tone = dyn(0xFFEFB0, 0x181B28)
    static let onTone = dyn(0x151A33, 0xFFD43B)
    static let channel = dyn(0xFFE0DA, 0x181B28)
    static let onChannel = dyn(0x151A33, 0xFFA08C)
    /// Flächen ohne Verbindung.
    static let idle = dyn(0xEEF0F6, 0x1A1D2E)
    /// Farbtasten, leere Codefelder, gesperrter Knopf.
    static let neutral = dyn(0xF1F3FA, 0x1A1D2E)
    static let bad = dyn(0xC5301F, 0xFF8F80)
    /// Vorgabetext in leeren Feldern.
    static let hint = dyn(0x686E88, 0xA3A9C8)
    /// Der Fernseher antwortet in der Farbe der Taste, hell und dunkel gleich; `echoRest` ist der leere Teil über dem Pegel.
    static let echoChannel = dyn(0xFFB3A6, 0xFFB3A6)
    static let echoTone = dyn(0xFFD95A, 0xFFD95A)
    static let echoRest = dyn(0xFFFFFF, 0xFFF3C4)
    static let echoSteer = dyn(0x2B55EE, 0x2B55EE)
    static let onEcho = dyn(0x0F1430, 0x0F1430)
    static let onEchoSteer = dyn(0xFFFFFF, 0xFFFFFF)
    /// Marke im gezeichneten Fernseher (die Scheibe ist `blue`).
    static let markChannel = dyn(0xFFB3A6, 0xFF9C8C)
    static let markTone = dyn(0xFFDB66, 0xFFD23F)
    /// Farbtasten, nur als Punkt.
    static let red = dyn(0xD9362B, 0xFF6B5E)
    static let green = dyn(0x2E9E4B, 0x43C766)
    static let yellow = dyn(0xF2BE1A, 0xFFD23F)
    static let deepBlue = dyn(0x2F63C9, 0x6C9BFF)
    /// Rahmen auf dem Foto: hell und dunkel gleich.
    static let photoFrame = Color(uiColor: ui(0x2F55F0))

    private static func ui(_ v: UInt32) -> UIColor {
        UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255, blue: CGFloat(v & 0xFF) / 255, alpha: 1)
    }

    /// Farbe für hell und dunkel.
    private static func dyn(_ light: UInt32, _ dark: UInt32) -> Color {
        let l = ui(light), d = ui(dark)
        return Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? d : l })
    }
}

/// Schriften der Seiten, die mitwachsen und rollen. Pult und Tafel haben feste Maße je Schriftstufe (`PultLayout`, `TafelLayout`).
enum StyleFont {
    /// Titel wachsen bis 44: Sonst passt bei der größten Schrift kein Wort in die Zeile.
    static func title(_ size: CGFloat = 32) -> Font { .system(size: min(scaled(size, .title1), 44), weight: .semibold) }
    /// Gerätename und Kaufzustand: bis 34, damit „Wohnzimmer“ neben Haken und Menü ganz zu lesen ist.
    static var name: Font { .system(size: min(scaled(26, .title1), Screen.isNarrow ? 26 : 34), weight: .semibold) }
    /// Fließtext, Zeilen, Namen. Höchstens gut doppelt so groß, damit „Wiederherstellen“ nicht mitten im Wort bricht.
    static func text(_ size: CGFloat = 17, _ weight: Font.Weight = .regular) -> Font {
        .system(size: min(scaled(size, .body), size * 2.2), weight: weight)
    }

    private static func scaled(_ size: CGFloat, _ style: UIFont.TextStyle) -> CGFloat {
        UIFontMetrics(forTextStyle: style).scaledValue(for: size)
    }
}

/// Passt ein Wort in sein Feld? Gerechnet statt geraten: So haben alle Tasten einer Reihe dieselbe Schriftgröße.
enum Fit {
    static func width(_ word: String, _ size: CGFloat, _ weight: UIFont.Weight = .semibold) -> CGFloat {
        (word as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: size, weight: weight)]).width
    }

    /// Größte Schrift bis `size`, in der alle Wörter in `width` passen; nie kleiner als `least` mal `size`.
    static func size(_ words: [String], in width: CGFloat, _ size: CGFloat, least: CGFloat = 0.8, weight: UIFont.Weight = .semibold) -> CGFloat {
        // Buchstaben rücken je Größe verschieden eng zusammen: messen, bis es passt, nicht aus einer Größe hochrechnen.
        var now = size
        while now > size * least, words.contains(where: { self.width($0, now, weight) > width }) { now -= 0.25 }
        return max(size * least, now)
    }

    /// Bricht eines der Wörter um?
    static func needsTwoLines(_ words: [String], size: CGFloat, width: CGFloat) -> Bool {
        words.contains { self.width($0, size) > width }
    }
}

/// Größe des Bildschirms für Seiten, die auf dem kleinen iPhone (Höhe unter 750) enger werden.
enum Screen {
    static var size: CGSize { ShotArgs.frame ?? UIScreen.main.bounds.size }
    static var isLow: Bool { size.height < 750 }
    /// 320 pt: iPhone SE und mini mit „Anzeigezoom: Größerer Text“.
    static var isNarrow: Bool { size.width < 360 }
}

extension View {
    /// Grund über die ganze Fläche.
    func pageBackground() -> some View { background(Palette.bg.ignoresSafeArea()) }
}

/// Dunkel leuchten nur die Konturen: 2 pt innen am Rand, wie eine nachleuchtende Taste. Hell und ohne Verbindung nichts.
struct GlowEdge<S: Shape>: View {
    @Environment(\.colorScheme) private var scheme
    let shape: S
    let color: Color
    let on: Bool

    var body: some View {
        if on && scheme == .dark { shape.stroke(color, lineWidth: 4).clipShape(shape).allowsHitTesting(false) }
    }
}

/// Bildschirmfotos kleiner iPhones (`-shotSmall YES`, `-shotFrame 320x568`): die App als Ausschnitt auf dem großen Bildschirm.
struct SmallShot: ViewModifier {
    func body(content: Content) -> some View {
        if let frame = ShotArgs.frame {
            content.safeAreaInset(edge: .top, spacing: 0) { Color.clear.frame(height: frame.height > 680 ? 44 : 20) }
                .frame(width: frame.width, height: frame.height).clipped().border(Color.gray)
        } else { content }
    }
}
