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

/// Erste Seite: genau das Bild des Treffers. Die Treppe zeichnet sich einmal von der linken Kante, der Punkt fällt, die Linie gibt nach.
struct WillkommensBild: View {
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        RingingStairs(steps: Beispieltreppe.stufen(Date(timeIntervalSinceReferenceDate: 0), bisZiel: true), target: Beispieltreppe.ziel,
                      key: PlayedHits.welcome, start: 0)
            // Bei sehr großer Schrift flacher, damit der Satz darunter ganz zu lesen ist.
            .frame(height: (typeSize.isAccessibilitySize ? 140 : Screen.isSmall ? 200 : 292) + StringGeometry.below)
            .padding(.horizontal, -20)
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
