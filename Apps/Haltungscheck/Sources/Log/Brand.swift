import SwiftUI
import UIKit
import PhotoCore

/// Grundstil „Limette“ (v2, Platz 1 nach SOLL.md 22:55 „leicht und modern“; entwuerfe/bewertung.md, Stilregister cznay1):
/// alle Stil-Werte an einer Stelle, damit ein späterer Wechsel nur diese Datei und `AppRecipe.theme` betrifft.
/// Weiß und tiefes Schwarz, Limette nur für Fortschritt und die Haupthandlung; Zahlen groß und dünn in Outfit Light,
/// Titel Outfit SemiBold, Fließtext Figtree (beide frei nutzbar, Lizenz in Resources/Fonts/OFL-*.txt).
enum Brand {
    // MARK: Farben
    /// Akzent (Knöpfe, erledigte Sätze, Wochenziel); Schrift darauf immer dunkel (`ink`), Kontrast 13:1.
    static let lime = Color(hex: 0xB9E82F)
    /// Grüne Schrift auf Weiß/hellem Grün (5,8:1); im Dunkelmodus die Limette selbst.
    static let limeText = adaptive(light: 0x456B00, dark: 0xB9E82F)
    static let ink = Color(hex: 0x111315)
    /// Haarlinien und Ränder.
    static let line = adaptive(light: 0xE9EBE7, dark: 0x2C2E30)
    /// Zweite Fläche (Felder, Stepper).
    static let surface2 = adaptive(light: 0xF3F4F2, dark: 0x1C1E1F)
    static let corner: CGFloat = 22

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
    /// Postscript-Namen der eingebetteten Schnitte (project.yml → UIAppFonts).
    private enum Face: String {
        case outfitLight = "Outfit-Light"
        case outfitSemiBold = "Outfit-SemiBold"
        case figtreeRegular = "Figtree-Regular"
        case figtreeSemiBold = "Figtree-SemiBold"
        case figtreeBold = "Figtree-Bold"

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

    /// Fließtext und Beschriftungen (Figtree).
    static func font(_ style: Font.TextStyle, weight: Font.Weight = .regular) -> Font {
        let face: Face
        if weight == .bold || weight == .heavy || weight == .black {
            face = .figtreeBold
        } else if weight == .semibold || weight == .medium {
            face = .figtreeSemiBold
        } else {
            face = .figtreeRegular
        }
        return custom(face, style, scale: 1, fallback: .system(style, weight: weight))
    }

    /// Überschriften (Outfit SemiBold, ruhig und rund).
    static func heading(_ style: Font.TextStyle) -> Font {
        custom(.outfitSemiBold, style, scale: 1, fallback: .system(style, weight: .semibold, design: .rounded))
    }

    /// Alle Zahlen (Gewicht, Wiederholungen, Volumen, Uhr): groß und dünn (Outfit Light, etwas größer als der Textstil).
    static func number(_ style: Font.TextStyle) -> Font {
        custom(.outfitLight, style, scale: 1.15, fallback: .system(style, weight: .light, design: .rounded))
    }

    /// Kleine Etiketten (z. B. „WOCHE“).
    static func label(_ style: Font.TextStyle = .caption) -> Font {
        custom(.figtreeSemiBold, style, scale: 1, fallback: .system(style, weight: .semibold))
    }
}

/// Eigenes Diagramm statt Ring (SOLL.md 7b, K3), leichte Fassung: dünne Stange, je Training eine schmale, runde Scheibe.
/// Gefüllt = erledigt, feiner Umriss = noch offen; die Scheiben werden nach außen kleiner wie echte Scheiben.
struct BarbellGoal: View {
    let done: Int
    let goal: Int
    var color: Color = Brand.lime

    var body: some View {
        Canvas { context, size in
            let w = size.width, h = size.height, cx = w / 2, mid = h / 2
            let goal = max(goal, 1)
            let perSide = (goal + 1) / 2
            let plateW = min(9, max(5, (w / 2 - 20) / CGFloat(max(perSide, 1)) - 4))
            let step = plateW + 4

            var bar = Path()
            bar.move(to: CGPoint(x: 6, y: mid))
            bar.addLine(to: CGPoint(x: w - 6, y: mid))
            context.stroke(bar, with: .color(.secondary.opacity(0.5)), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
            for side in [-1.0, 1.0] {
                for k in 0..<perSide {
                    let index = k * 2 + (side < 0 ? 0 : 1)
                    guard index < goal else { continue }
                    let x = cx + side * (16 + CGFloat(k) * step) - (side < 0 ? plateW : 0)
                    let plateH = max(h - 8 - CGFloat(k) * 7, h * 0.4)
                    let rect = CGRect(x: x, y: (h - plateH) / 2, width: plateW, height: plateH)
                    if index < done {
                        context.fill(Path(roundedRect: rect, cornerRadius: plateW / 2), with: .color(color))
                    } else {
                        let outline = Path(roundedRect: rect.insetBy(dx: 0.75, dy: 0.75), cornerRadius: plateW / 2)
                        context.stroke(outline, with: .color(.secondary.opacity(0.55)), lineWidth: 1.5)
                    }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("me.goal.a11y", done, goal))
    }
}
