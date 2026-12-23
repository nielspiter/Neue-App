import SwiftUI

/// Aussehen von Einstieg, Bezahlseite und „Ich“: dieselben Farben und Schriften wie im Rest der App.
struct KassenStil {
    var grund, tinte, leise, linie, akzent, aufAkzent, auswahl: Color
    var radius, knopfRadius: CGFloat
    var titelGross, titel, text, textStark, klein, preis: Font

    static var locale: Locale { AppLang.locale }

    static let app = KassenStil(
        grund: Palette.paper, tinte: Palette.ink, leise: Palette.muted, linie: Palette.hair, akzent: Palette.accent,
        aufAkzent: Palette.onAccent, auswahl: Palette.paper, radius: Palette.radius, knopfRadius: Palette.radius,
        titelGross: Typo.head(36), titel: Typo.head(30, .title), text: Typo.text(17), textStark: Typo.text(17, .medium),
        klein: Typo.text(13, .regular, .footnote), preis: Typo.text(18, .semibold).monospacedDigit()
    )
}

/// Die Beispieltreppe für Begrüßung und Bezahlseite, nach derselben Zeichenregel wie jede echte. Ohne Zahlen im Bild.
enum Beispieltreppe {
    static let ziel = 75.0
    static func stufen(_ jetzt: Date, bisZiel: Bool) -> [StairGeometry.Step] {
        var tage: [(Double, Double)] = [(36, 93.9), (28, 89.9), (17, 86.9), (9, 81.9), (2, 76.9)]
        if bisZiel { tage.append((0, 75)) }
        return tage.map { StairGeometry.Step(date: jetzt.addingTimeInterval(-$0.0 * 86_400), price: $0.1) }
    }
}

/// Erste Seite: Die Preistreppe zeichnet sich einmal von der linken Kante bis auf die Goldlinie, die nicht nachgibt.
struct WillkommensBild: View {
    @State private var drawn: CGFloat = 0
    @State private var landed = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { geo in
            let line = geo.size.height - 8, end = geo.size.width * 0.8
            let jetzt = Date(timeIntervalSinceReferenceDate: 0)
            let corners = StairLine.corners(Beispieltreppe.stufen(jetzt, bisZiel: true), target: Beispieltreppe.ziel,
                                            in: CGSize(width: end, height: line - 10), now: jetzt).map { CGPoint(x: $0.x, y: $0.y + 12) }
            Path { p in
                p.move(to: CGPoint(x: 0, y: line))
                p.addLine(to: CGPoint(x: geo.size.width, y: line))
            }
            .stroke(Palette.mark, lineWidth: 3)
            Path { p in p.addLines(corners) }
                .trim(from: 0, to: drawn)
                .stroke(Palette.accent, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
            Circle().fill(Palette.accent).frame(width: 12, height: 12).position(x: end, y: line).opacity(landed ? 1 : 0)
        }
        .frame(height: Screen.isSmall ? 210 : 300)
        .padding(.horizontal, -20)
        .accessibilityHidden(true)
        .task {
            guard !reduceMotion, !ShotDemo.isShot else {
                drawn = 1
                landed = true
                return
            }
            withAnimation(.easeInOut(duration: 0.9)) { drawn = 1 }
            try? await Task.sleep(for: .milliseconds(850))
            landed = true
        }
    }
}

/// Bezahlseite: dieselbe Treppe, klein, die Linie von Bildkante zu Bildkante.
struct KassenBild: View {
    var body: some View {
        let jetzt = Date(timeIntervalSinceReferenceDate: 0)
        StairLine(steps: Beispieltreppe.stufen(jetzt, bisZiel: false), target: Beispieltreppe.ziel, now: jetzt, bleed: 20)
            .frame(height: 50).padding(.horizontal, -20)
    }
}
