import SwiftUI

/// Aussehen von Einstieg, Bezahlseite und „Ich“: dieselben Farben und Schriften wie im Rest der App.
struct KassenStil {
    var grund, tinte, leise, linie, akzent, aufAkzent, auswahl: Color
    var radius, knopfRadius: CGFloat
    var titelGross, titel, text, textStark, klein, preis: Font

    static var locale: Locale { AppLang.locale }

    static let app = KassenStil(
        grund: Palette.paper, tinte: Palette.ink, leise: Palette.muted, linie: Palette.line, akzent: Palette.accent,
        aufAkzent: Palette.onAccent, auswahl: Palette.paper, radius: Palette.radius, knopfRadius: 28,
        // Textstile statt `Typo`: Nur sie beachten die Obergrenze (`dynamicTypeSize`) der festen Fußzeilen.
        titelGross: .system(.largeTitle, weight: .semibold), titel: .system(.title, weight: .semibold), text: .system(.body),
        textStark: .system(.body, weight: .semibold), klein: .system(.footnote),
        preis: .system(.headline, design: .rounded).monospacedDigit()
    )
}

/// Erste Seite: ein Abholschein als Beispiel.
struct WillkommensBild: View {
    var body: some View {
        PickupSlip(place: "Packstation 127", code: "482 913", title: T("demo.jacket"),
                   stub: T("slip.days", 6), codeSize: 64, height: UIScreen.main.bounds.height * 0.46)
            .accessibilityHidden(true)
    }
}

/// Bezahlseite: der Abholschein klein und quer.
struct KassenBild: View {
    var body: some View {
        HStack(spacing: 16) {
            Text(verbatim: "482 913").font(.system(size: 28, weight: .bold, design: .rounded)).monospacedDigit()
                .foregroundStyle(Palette.ink).frame(maxWidth: .infinity)
            Path { p in
                p.move(to: CGPoint(x: 0, y: 4))
                p.addLine(to: CGPoint(x: 0, y: 72))
            }
            .stroke(Palette.slipEdge, style: StrokeStyle(lineWidth: 4, lineCap: .round, dash: [0.01, 8]))
            .frame(width: 1, height: 72)
            Text(T("slip.days", 6)).font(.system(size: 17, weight: .semibold)).foregroundStyle(Palette.accent)
                .lineLimit(2).minimumScaleFactor(0.7).multilineTextAlignment(.center).frame(width: 110)
        }
        .frame(height: 72)
        .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.slipEdge, lineWidth: 1))
    }
}
