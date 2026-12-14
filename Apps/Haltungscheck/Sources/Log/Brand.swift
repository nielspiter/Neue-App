import SwiftUI
import UIKit
import PhotoCore

/// Grundstil „Wettkampfscheibe“ (Platz 1, entwuerfe/bewertung.md, SOLL.md 7b): alle Stil-Werte an einer Stelle,
/// damit ein späterer Wechsel des Grundstils nur diese Datei und `AppRecipe.theme` betrifft.
/// Farben wie Wettkampf-Hantelscheiben (Gelb = jetzt dran, Rot = Rekord) auf Graphit; Zahlen in der schmalen
/// Tafel-Schrift Teko, Fließtext in Archivo (beide frei nutzbar, Lizenz in Resources/Fonts/OFL-*.txt).
enum Brand {
    // MARK: Farben
    static let plateYellow = Color(hex: 0xF5C400)
    static let plateRed = Color(hex: 0xE0262B)
    static let graphite = Color(hex: 0x111214)
    static let graphiteRaised = Color(hex: 0x1B1C20)
    static let line = Color(hex: 0x34363D)
    static let chalk = Color(hex: 0xF2F2EF)
    static let ink = Color(hex: 0x0B0B0B)
    static let corner: CGFloat = 3

    // MARK: Schriften
    /// Postscript-Namen der eingebetteten Schnitte (project.yml → UIAppFonts).
    private enum Face: String {
        case tekoMedium = "Teko-Medium"
        case tekoSemiBold = "Teko-SemiBold"
        case archivoRegular = "ArchivoRoman-Regular"
        case archivoSemiBold = "ArchivoRoman-SemiBold"
        case archivoBold = "ArchivoRoman-Bold"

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

    /// Fließtext und Beschriftungen (Archivo).
    static func font(_ style: Font.TextStyle, weight: Font.Weight = .regular) -> Font {
        let face: Face
        if weight == .bold || weight == .heavy || weight == .black {
            face = .archivoBold
        } else if weight == .semibold || weight == .medium {
            face = .archivoSemiBold
        } else {
            face = .archivoRegular
        }
        return custom(face, style, scale: 1, fallback: .system(style, weight: weight))
    }

    /// Überschriften (Teko, schmal und hoch wie auf der Anzeigetafel; etwas größer, weil Teko klein läuft).
    static func heading(_ style: Font.TextStyle) -> Font {
        custom(.tekoSemiBold, style, scale: 1.3, fallback: .system(style, weight: .heavy).width(.condensed))
    }

    /// Alle Zahlen (Gewicht, Wiederholungen, Volumen, Uhr): Tafel-Ziffern.
    static func number(_ style: Font.TextStyle) -> Font {
        custom(.tekoSemiBold, style, scale: 1.35, fallback: .system(style, weight: .heavy).width(.condensed))
    }

    /// Kleine Großbuchstaben-Etiketten (z. B. „WOCHE“).
    static func label(_ style: Font.TextStyle = .caption) -> Font {
        custom(.tekoMedium, style, scale: 1.3, fallback: .system(style, weight: .semibold))
    }
}

/// Eigenes Diagramm statt Ring (SOLL.md 7b, K3): Wochenziel als Hantelstange, je Training eine Scheibe.
/// Voll = erledigt, gestrichelter Umriss = noch offen; die Scheiben werden nach außen kleiner wie echte Scheiben.
struct BarbellGoal: View {
    let done: Int
    let goal: Int
    var color: Color = Brand.plateYellow

    var body: some View {
        Canvas { context, size in
            let w = size.width, h = size.height, cx = w / 2, mid = h / 2
            let goal = max(goal, 1)
            let perSide = (goal + 1) / 2
            let plateW = min(12, max(6, (w / 2 - 34) / CGFloat(max(perSide, 1)) - 3))
            let step = plateW + 3

            // Stange und Griffzone
            context.fill(Path(CGRect(x: 4, y: mid - 2.5, width: w - 8, height: 5)), with: .color(color.opacity(0.55)))
            context.fill(Path(CGRect(x: cx - 14, y: mid - 5, width: 28, height: 10)), with: .color(color.opacity(0.35)))
            for side in [-1.0, 1.0] {
                // Verschluss-Kragen
                let collarX = cx + side * 20 - (side < 0 ? 4 : 0)
                context.fill(Path(CGRect(x: collarX, y: mid - 9, width: 4, height: 18)), with: .color(color))
                for k in 0..<perSide {
                    let index = k * 2 + (side < 0 ? 0 : 1)
                    guard index < goal else { continue }
                    let x = cx + side * (30 + CGFloat(k) * step) - (side < 0 ? plateW : 0)
                    let plateH = max(h - 6 - CGFloat(k) * 6, h * 0.4)
                    let rect = CGRect(x: x, y: (h - plateH) / 2, width: plateW, height: plateH)
                    let shape = Path(roundedRect: rect, cornerRadius: 2)
                    if index < done {
                        context.fill(shape, with: .color(color))
                    } else {
                        let outline = Path(roundedRect: rect.insetBy(dx: 1, dy: 1), cornerRadius: 2)
                        context.stroke(outline, with: .color(color), style: StrokeStyle(lineWidth: 2, dash: [3, 2]))
                    }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("me.goal.a11y", done, goal))
    }
}
