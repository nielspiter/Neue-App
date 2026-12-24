import SwiftUI
import UIKit
import PhotoCore

/// Grundstil „Leicht · Klee“ (15.12.: Himmelblau war für Murento reserviert) nach koordination/DESIGN_STANDARD.md (14.12.2026): weiß/kühles Hellgrau, feine Karten (Radius 20),
/// eine Akzentfarbe Klee-Grün, Rot nur als kleiner Akzent für „falsch“, große Zahlen leicht (SF Pro Rounded).
/// Alle Stil-Werte stehen hier, damit ein späterer Wechsel des Grundstils eine Datei betrifft. (Variablennamen aus „Antwortbogen“ beibehalten.)
enum Palette {
    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }

    /// Akzent Klee-Grün: Hauptknopf, Lernpuls, „richtig“ (Name „blue“ aus älterem Stil beibehalten).
    static let blue = dynamic(0x12A150, 0x34D27A)
    /// Dunkleres Grün für kleine Schrift (Kontrast ≥ 4,5:1 auf Weiß).
    static let accentText = dynamic(0x0B7F3E, 0x5BE095)
    /// Korrekturrot: nur für „falsch“ und „bitte prüfen“.
    static let red = dynamic(0xE5484D, 0xFF6B6F)
    /// Rot für Schrift (Kontrast ≥ 4,5:1 auf Karte und Seite, hell wie dunkel).
    static let redText = dynamic(0xC0262C, 0xFF8A8D)
    static let paper = dynamic(0xF6F7F9, 0x0B0B0F)
    static let card = dynamic(0xFFFFFF, 0x16171C)
    static let ink = dynamic(0x111318, 0xF2F3F5)
    static let onInk = dynamic(0xFFFFFF, 0x111318)
    static let muted = dynamic(0x5B626E, 0xA6ACB8)
    static let line = dynamic(0xECEDF0, 0x26272E)
    static let blueSoft = dynamic(0xE8F7EE, 0x0E2A1A)

    /// Zahlen leicht und rund (wachsen mit der eingestellten Schriftgröße).
    static func number(_ style: Font.TextStyle = .title) -> Font {
        .system(style, design: .rounded, weight: .regular).monospacedDigit()
    }

    static let radius: CGFloat = 20
}

extension View {
    /// Karte: weiße Fläche, Radius 20, feine Linie, ohne Schatten (Blindtest 18.12.: ruhiger auf hellgrauem Grund).
    func bogenFeld(padding: CGFloat = 16) -> some View {
        self.padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.card, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.line, lineWidth: 1))
    }

    func bogenHintergrund() -> some View {
        background(Palette.paper.ignoresSafeArea())
    }
}

/// Antwort-Kästchen (Markenzeichen, abgerundet): leer, richtig (Haken, Akzent) oder falsch (Kreuz, Rot).
struct Kaestchen: View {
    enum Mark { case empty, crossed, wrong }
    var state: Mark = .empty
    var size: CGFloat = 22

    var body: some View {
        Canvas { context, canvas in
            let s = min(canvas.width, canvas.height)
            let rect = CGRect(x: 1, y: 1, width: s - 2, height: s - 2)
            let box = Path(roundedRect: rect, cornerRadius: s * 0.28)
            let color = state == .wrong ? Palette.red : Palette.blue
            guard state != .empty else {
                context.stroke(box, with: .color(Palette.muted.opacity(0.6)), lineWidth: max(1.2, s / 16))
                return
            }
            context.fill(box, with: .color(color))
            var mark = Path()
            if state == .crossed {
                mark.move(to: CGPoint(x: s * 0.28, y: s * 0.52)); mark.addLine(to: CGPoint(x: s * 0.44, y: s * 0.68))
                mark.addLine(to: CGPoint(x: s * 0.73, y: s * 0.34))
            } else {
                let i = s * 0.32
                mark.move(to: CGPoint(x: i, y: i)); mark.addLine(to: CGPoint(x: s - i, y: s - i))
                mark.move(to: CGPoint(x: s - i, y: i)); mark.addLine(to: CGPoint(x: i, y: s - i))
            }
            context.stroke(mark, with: .color(.white), style: StrokeStyle(lineWidth: max(1.6, s / 9), lineCap: .round, lineJoin: .round))
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// Fehlerspur (Astra-Runde 1): letzte Antworten als kleine Kästchen, älteste links: gewusst = Haken (Akzent, unsicher heller), nochmal = Kreuz (Rot).
struct ErrorTrail: View {
    let answers: [Repetition.Answer]
    var size: CGFloat = 16

    var body: some View {
        HStack(spacing: 4) {
            ForEach(Array(answers.enumerated()), id: \.offset) { _, answer in
                Kaestchen(state: answer == .again ? .wrong : .crossed, size: size)
                    .opacity(answer == .unsure ? 0.5 : 1)
            }
        }
        .accessibilityHidden(true)
    }
}

/// Hauptknopf der App in Tinte (Schwarz, im Dunkelmodus Weiß): eine einzige Hauptfarbe für Handlungen;
/// Klee-Grün bleibt für Richtig, Fortschritt und Lernpuls (Blindtest 18.12., entwuerfe/v2/BLINDTEST.md Runde 3).
struct InkButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        InkButton(configuration: configuration)
    }

    private struct InkButton: View {
        let configuration: ButtonStyleConfiguration
        @Environment(\.isEnabled) private var isEnabled

        var body: some View {
            configuration.label
                .font(.body.weight(.semibold))
                .multilineTextAlignment(.center)
                // Gesperrt: helle Fläche mit dunkler Schrift, damit das Wort lesbar bleibt.
                .foregroundStyle(isEnabled ? Palette.onInk : Palette.muted)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, minHeight: 52)
                .padding(.horizontal, 20)
                .background(isEnabled ? Palette.ink : Palette.line, in: Capsule())
                .opacity(configuration.isPressed ? 0.75 : 1)
                .contentShape(Capsule())
        }
    }
}

extension ButtonStyle where Self == InkButtonStyle {
    static var ink: InkButtonStyle { InkButtonStyle() }
}

/// Zeile „Name links, Wert rechts“, die bei großer Schrift untereinander steht (kein Umbruch mitten im Wort).
struct PairRow<Leading: View, Trailing: View>: View {
    @Environment(\.dynamicTypeSize) private var size
    @ViewBuilder let leading: () -> Leading
    @ViewBuilder let trailing: () -> Trailing

    var body: some View {
        if size.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 6) { leading(); trailing() }
                .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            HStack(spacing: 12) { leading(); Spacer(minLength: 8); trailing() }
        }
    }
}
