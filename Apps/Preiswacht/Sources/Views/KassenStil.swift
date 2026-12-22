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
        titelGross: Typo.head(34), titel: Typo.head(28, .title), text: Typo.text(17), textStark: Typo.text(17, .medium),
        klein: Typo.text(13, .regular, .footnote), preis: Typo.text(18, .semibold).monospacedDigit()
    )
}

/// Erste Seite: die Preistreppe zeichnet sich einmal bis zur Goldlinie.
struct WillkommensBild: View {
    var body: some View {
        DrawnStairs(prices: [349, 329, 319, 299, 279], target: 279).frame(height: 220)
            .padding(.horizontal, -20)
            .accessibilityHidden(true)
    }
}

/// Bezahlseite: dieselbe Treppe, klein.
struct KassenBild: View {
    var body: some View { StairLine(prices: [349, 329, 319, 299, 284], target: 279).frame(height: 64) }
}

/// Treppe, die sich beim Erscheinen einmal von links nach rechts zeichnet.
struct DrawnStairs: View {
    let prices: [Double]
    let target: Double
    @State private var drawn: CGFloat = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { geo in
            let y = StairLine.targetY(prices, target: target, in: geo.size, inset: 12) ?? 0
            Path { p in
                p.move(to: CGPoint(x: 0, y: y))
                p.addLine(to: CGPoint(x: geo.size.width, y: y))
            }
            .stroke(Palette.mark, lineWidth: 3)
            Path { p in p.addLines(StairLine.corners(prices, target: target, in: geo.size, inset: 12)) }
                .trim(from: 0, to: drawn)
                .stroke(Palette.accent, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
        }
        .onAppear {
            if reduceMotion { drawn = 1 } else { withAnimation(.easeInOut(duration: 1.4)) { drawn = 1 } }
        }
    }
}
