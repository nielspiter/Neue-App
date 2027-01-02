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
    /// Steuern: Kreis, Ziffern, Wischfläche. Dunkel sind alle Tastenflächen tief und ohne Rand.
    static let pad = dyn(0xE3EAFF, 0x1E2850)
    static let onPad = dyn(0x151A33, 0x8FA8FF)
    static let blue = dyn(0x2F55F0, 0x7E9BFF)
    static let onBlue = dyn(0xFFFFFF, 0x0A0C16)
    /// Dunkel sind Ton und Sender dieselbe neutrale Fläche; ihre Farbe tragen Zeichen, Wort und Pegel. Dunkles Gelb wäre Oliv.
    static let tone = dyn(0xFFEFB0, 0x262A3D)
    static let onTone = dyn(0x151A33, 0xFFDC4A)
    /// Pegel unter der Zahl der Ton-Säule: bis zur gemeldeten Lautstärke und der leere Rest.
    static let gauge = dyn(0x151A33, 0xFFD84D)
    static let gaugeRest = dyn(0xDFC876, 0x454B68)
    static let channel = dyn(0xFFE0DA, 0x262A3D)
    static let onChannel = dyn(0x151A33, 0xFFB3A8)
    /// Flächen ohne Verbindung.
    static let idle = dyn(0xEEF0F6, 0x1A1D2E)
    /// OK, solange der Fernseher aus ist: zu sehen, aber keine Taste.
    static let okOff = dyn(0xDFE2EE, 0x2A2D45)
    static let onOkOff = dyn(0x5B6080, 0xA5A8CC)
    /// Der Dreiklang eines Fernsehers, von dem Zapuno nichts weiß.
    static let quiet = dyn(0xC9CCDD, 0x3A4060)
    /// Farbtasten, leere Codefelder, gesperrter Knopf.
    static let neutral = dyn(0xF1F3FA, 0x1A1D2E)
    static let bad = dyn(0xC5301F, 0xFF8F80)
    /// Vorgabetext in leeren Feldern.
    static let hint = dyn(0x686E88, 0xA3A9C8)
    /// Der Fernseher antwortet in der Farbe der Taste. Im Dunkeln leuchtet er beim Sender, beim Pegel und bei „Stumm“; `echoRest` ist der
    /// leere Teil über dem Pegel, dunkel so tief wie die Säulen. Die Zahl wechselt dort ihre Farbe, wo der Pegel endet (`LevelText`).
    static let echoChannel = dyn(0xFFB3A6, 0xFF9F93)
    static let onEchoChannel = dyn(0x0F1430, 0x14172E)
    static let echoTone = dyn(0xFFD95A, 0xFFD84D)
    static let echoRest = dyn(0xFFFFFF, 0x252A3C)
    static let onEchoRest = dyn(0x0F1430, 0xFFFFFF)
    static let onEchoTone = dyn(0x0F1430, 0x14172E)
    static let echoSteer = dyn(0x2B55EE, 0x1E2850)
    static let onEchoSteer = dyn(0xFFFFFF, 0xA9BBFF)
    /// Stumm: bleibt im Fernseher stehen, solange er es meldet.
    static let mute = dyn(0xFFDB5E, 0xFFD43B)
    static let onMute = dyn(0x12152E, 0x14172E)
    /// „Ton einschalten“ auf der Tafel: hell und dunkel gleich kräftig.
    static let sound = dyn(0xFFD95A, 0xFFD95A)
    static let onSound = dyn(0x12162E, 0x12162E)
    /// „Ton einschalten“ auf dem Pult: dunkel gefüllt, damit es neben der gelben Ton-Säule auffällt.
    static let unmute = dyn(0x151A33, 0xF0F2FF)
    static let onUnmute = dyn(0xFFFFFF, 0x0A0C16)
    /// „Bitte am Fernseher einschalten“: ein Satz frei auf dem Grund.
    static let say = dyn(0x12162E, 0xFFFFFF)
    /// Rahmen des gezeichneten Fernsehers, der antwortet.
    static let tvEdge = dyn(0x151A33, 0xFFFFFF)
    /// Marke im gezeichneten Fernseher (die Scheibe ist `blue`).
    static let markChannel = dyn(0xFFB3A6, 0xFF9C8C)
    static let markTone = dyn(0xFFDB66, 0xFFD23F)
    /// Farbtasten, nur als Punkt.
    static let red = dyn(0xD9362B, 0xFF6B5E)
    static let green = dyn(0x2E9E4B, 0x43C766)
    static let yellow = dyn(0xF2BE1A, 0xFFD23F)
    static let deepBlue = dyn(0x2F63C9, 0x6C9BFF)
    /// Abdunklung um den Rahmen der Kamera und die Tasten der Ziffern-Tastatur.
    static let camera = Color(uiColor: ui(0x0A0C14))
    static let padKey = dyn(0xFFFFFF, 0x3A3E58)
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
    static func title(_ size: CGFloat = 32) -> Font { .system(size: titlePoints(size), weight: .semibold) }
    static func titlePoints(_ size: CGFloat = 32) -> CGFloat { min(scaled(size, .title1), 44) }
    /// Gerätename und Kaufzustand: bis 34, damit „Wohnzimmer“ neben Haken und Menü ganz zu lesen ist.
    static var name: Font { .system(size: namePoints, weight: .semibold) }
    static var namePoints: CGFloat { min(scaled(26, .title1), DeviceLineMetrics.namePoints(narrow: Screen.isNarrow)) }
    /// Fließtext, Zeilen, Namen. Höchstens gut doppelt so groß, damit „Wiederherstellen“ nicht mitten im Wort bricht.
    static func text(_ size: CGFloat = 17, _ weight: Font.Weight = .regular) -> Font { .system(size: points(size), weight: weight) }
    static func points(_ size: CGFloat) -> CGFloat { min(scaled(size, .body), size * 2.2) }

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

    /// „Zapuno Voll“ ist mit festem Leerzeichen geschrieben und bleibt zusammen. Nur wo der Name allein breiter ist als die Zeile
    /// (320 pt, größte Schrift), darf er umbrechen: Sonst risse er mitten im Wort.
    static func name(_ text: String, _ size: CGFloat, in width: CGFloat) -> String {
        let tooWide = text.split(separator: " ").contains { $0.contains("\u{A0}") && self.width(String($0), size) > width }
        return tooWide ? text.replacingOccurrences(of: "\u{A0}", with: " ") : text
    }

    /// Ein Satz, der von selbst umbricht: größte Schrift bis `size`, in der er mit höchstens `lines` Zeilen in den Platz passt.
    static func block(_ text: String, in room: CGSize, _ size: CGFloat, lines: Int, least: CGFloat = 0.6, weight: UIFont.Weight = .semibold) -> CGFloat {
        let words = text.split(separator: " ").map(String.init)
        func fits(_ now: CGFloat) -> Bool {
            let font = UIFont.systemFont(ofSize: now, weight: weight)
            guard !words.contains(where: { self.width($0, now, weight) > room.width }) else { return false }
            let box = CGSize(width: room.width, height: 1000)
            let high = (text as NSString).boundingRect(with: box, options: [.usesLineFragmentOrigin], attributes: [.font: font], context: nil).height
            return high <= min(room.height, CGFloat(lines) * font.lineHeight) + 1
        }
        var now = size
        while now > size * least, !fits(now) { now -= 0.5 }
        return max(size * least, now)
    }
}

/// Größe des Bildschirms für Seiten, die auf dem kleinen iPhone (Höhe unter 750) enger werden.
enum Screen {
    static var size: CGSize { ShotArgs.frame ?? UIScreen.main.bounds.size }
    static var isLow: Bool { size.height < 750 }
    /// 320 pt: iPhone SE und mini mit „Anzeigezoom: Größerer Text“.
    static var isNarrow: Bool { size.width < 360 }
}

/// Angaben in einer Zeile mit Punkt dazwischen; bei großer Schrift jede in ihrer eigenen, damit kein Punkt am Rand hängt.
func dotted(_ parts: [String], large: Bool) -> String {
    parts.filter { !$0.isEmpty }.joined(separator: large ? "\n" : " · ")
}

/// Was unter einen Knopf rollt, blendet auf 32 pt weich aus, statt mitten im Buchstaben zu enden.
struct SoftBottom: ViewModifier {
    static let height: CGFloat = 32
    var on = true

    func body(content: Content) -> some View {
        content.overlay(alignment: .bottom) {
            if on {
                LinearGradient(colors: [Palette.bg.opacity(0), Palette.bg.opacity(0.85), Palette.bg], startPoint: .top, endPoint: .bottom)
                    // Ohne Knopf darunter reicht sie bis an den Rand des iPhones.
                    .ignoresSafeArea(edges: .bottom)
                    .frame(height: Self.height)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
    }
}

extension AnyTransition {
    /// Weich ein- und ausblenden; in Bildschirmfotos gar nicht.
    static func soft(_ animation: Animation) -> AnyTransition { ShotArgs.isActive ? .identity : .opacity.animation(animation) }
}

extension View {
    func softBottom(_ on: Bool = true) -> some View { modifier(SoftBottom(on: on)) }
    /// Grund über die ganze Fläche.
    func pageBackground() -> some View { background(Palette.bg.ignoresSafeArea()) }
}

/// Bildschirmfotos kleiner iPhones (`-shotSmall YES`, `-shotFrame 320x568`): die App als Ausschnitt auf dem großen Bildschirm.
struct SmallShot: ViewModifier {
    func body(content: Content) -> some View {
        sized(content).transaction { t in
            // Ein langsamer Mac fotografierte sonst mitten im Einblenden: In Bildschirmfotos steht jede Bewegung sofort an ihrem Ende.
            if ShotArgs.isActive { t.animation = nil; t.disablesAnimations = true }
        }
    }

    @ViewBuilder private func sized(_ content: Content) -> some View {
        if let frame = ShotArgs.frame {
            content.safeAreaInset(edge: .top, spacing: 0) { Color.clear.frame(height: frame.height > 680 ? 44 : 20) }
                .frame(width: frame.width, height: frame.height).clipped().border(Color.gray)
        } else { content }
    }
}
