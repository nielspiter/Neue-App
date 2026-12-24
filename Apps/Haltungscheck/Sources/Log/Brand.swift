import SwiftUI
import UIKit
import PhotoCore

/// Grundstil „Bogen“ (v3, gemeinsamer Platz 1 von Claude und Astra nach blinder Abstimmung, entwuerfe/bewertung.md, abstimmung.md):
/// alle Stil-Werte an einer Stelle, damit ein späterer Wechsel nur diese Datei und `AppRecipe.theme` betrifft.
/// Kühles Hellgrau und weiße Karten, ein Orange als einziger Akzent, Rekorde in Petrol; jeder Satz/jedes Training wird als kleiner Bogen gezeichnet
/// (Markenzeichen in Symbol, Wochenziel und Satzanzeige). Titel Plus Jakarta Sans, Text und Zahlen Outfit (Zahlen dünn und groß); Lizenzen Resources/Fonts/OFL-*.txt.
enum Brand {
    // MARK: Farben
    /// Akzent (Hauptknopf, aktueller Satz, Wochenziel); weiße Schrift darauf (5,2:1).
    static let accent = adaptive(light: 0xC2410C, dark: 0xFF9562)
    /// Akzent als Textfarbe (gleich wie Akzent, im Dunkelmodus hell).
    static let accentText = adaptive(light: 0xC2410C, dark: 0xFF9562)
    /// Rekorde und Hinweise (Petrol).
    static let record = adaptive(light: 0x087467, dark: 0x65D7C5)
    /// Schrift auf dem Akzent: Weiß, im Dunkeln fast Schwarz, weil Weiß auf dem hellen Orange nicht lesbar wäre.
    static let onAccent = adaptive(light: 0xFFFFFF, dark: 0x1A0E07)
    /// Bögen vergangener Sätze (feines Grau).
    static let oldArc = adaptive(light: 0xCBD2DA, dark: 0x46515F)
    static let ink = adaptive(light: 0x19212D, dark: 0xF1F5FA)
    /// Grundfläche (kühles Hellgrau) hinter weißen Karten.
    static let background = adaptive(light: 0xF3F6FA, dark: 0x101419)
    /// Seitengrund: Weiß, im Dunkeln dasselbe Blauschwarz wie die übrigen Flächen (kein hartes Schwarz daneben).
    static let page = adaptive(light: 0xFFFFFF, dark: 0x101419)
    /// Haarlinien und Ränder.
    static let line = adaptive(light: 0xE3E8EF, dark: 0x303945)
    /// Zweite Fläche (Felder, Stepper; „Eisgrau“).
    static let surface2 = adaptive(light: 0xEBEFF5, dark: 0x26303D)
    static let corner: CGFloat = 24

    // Scheibenfarben im Scheibenrechner (Wettkampf-Farbcode, keine Markenfarben).
    static let plateRed = Color(hex: 0xE0262B)
    static let plateYellow = Color(hex: 0xF5C400)
    static let chalk = Color(hex: 0xF2F2EF)

    private static func adaptive(light: UInt32, dark: UInt32) -> Color {
        Color(uiColor: UIColor { trait in
            let v = trait.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255, blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        })
    }

    // MARK: Schriften
    /// Dieselben Schriften für die Seiten des Kerns (Fragebogen, Bezahlseite, Einstellungen).
    static let typeface = Theme.Typeface(regular: Face.outfitRegular.rawValue, strong: Face.jakartaSemiBold.rawValue)

    /// Postscript-Namen der eingebetteten Schnitte (project.yml → UIAppFonts).
    private enum Face: String {
        case jakartaSemiBold = "PlusJakartaSans-SemiBold"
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

    /// Überschriften (Plus Jakarta Sans SemiBold).
    static func heading(_ style: Font.TextStyle) -> Font {
        custom(.jakartaSemiBold, style, scale: 1, fallback: .system(style, design: .rounded, weight: .semibold))
    }

    /// Große Überschrift in fester Grundgröße (Name der nächsten Routine).
    static func headingBig(_ size: CGFloat) -> Font {
        guard Face.jakartaSemiBold.isAvailable else { return .system(size: size, weight: .semibold) }
        return .custom(Face.jakartaSemiBold.rawValue, size: size, relativeTo: .largeTitle)
    }

    /// Alle Zahlen (Gewicht, Wiederholungen, Volumen, Uhr): groß und dünn (Outfit Light, etwas größer als der Textstil).
    static func number(_ style: Font.TextStyle) -> Font {
        custom(.outfitLight, style, scale: 1.15, fallback: .system(style, design: .rounded, weight: .light))
    }

    /// Sehr große Zahl in fester Grundgröße (Gewicht, Wiederholungen, Pausen-Uhr); wächst mit der Schriftgröße mit.
    static func big(_ size: CGFloat) -> Font {
        guard Face.outfitLight.isAvailable else { return .system(size: size, weight: .light) }
        return .custom(Face.outfitLight.rawValue, size: size, relativeTo: .largeTitle)
    }

    /// Kleine Etiketten (z. B. „Woche“).
    static func label(_ style: Font.TextStyle = .caption) -> Font {
        custom(.outfitMedium, style, scale: 1, fallback: .system(style, weight: .medium))
    }
}

/// Markenzeichen „Bogen“: Wochenziel als Reihe kleiner Bögen, ein Bogen je Training.
/// Erledigt = durchgezogener Bogen in Tinte, nächstes = gestrichelt im Akzent, weitere offen = feiner grauer Bogen.
struct BarbellGoal: View {
    let done: Int
    let goal: Int
    var color: Color = Brand.accent

    var body: some View {
        Canvas { context, size in
            let goal = max(goal, 1)
            let gap: CGFloat = 6
            let w = min(30, (size.width - gap * CGFloat(goal - 1)) / CGFloat(goal))
            let total = w * CGFloat(goal) + gap * CGFloat(goal - 1)
            var x = (size.width - total) / 2
            let base = size.height - 2
            let h = min(size.height - 4, w * 1.1)
            for index in 0..<goal {
                var arc = Path()
                arc.move(to: CGPoint(x: x, y: base))
                arc.addCurve(to: CGPoint(x: x + w, y: base),
                             control1: CGPoint(x: x, y: base - h * 1.33),
                             control2: CGPoint(x: x + w, y: base - h * 1.33))
                if index < done {
                    context.stroke(arc, with: .color(Brand.ink), style: StrokeStyle(lineWidth: 2, lineCap: .round))
                } else if index == done {
                    context.stroke(arc, with: .color(color), style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [3, 3]))
                } else {
                    context.stroke(arc, with: .color(.secondary.opacity(0.45)), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
                }
                x += w + gap
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("me.goal.a11y", done, goal))
    }
}
