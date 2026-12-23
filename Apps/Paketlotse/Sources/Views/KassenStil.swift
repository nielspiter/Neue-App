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
                   stub: T("slip.days", 6), codeSize: 64, height: UIScreen.main.bounds.height * 0.46, holes: DayHoles(total: 7, left: 6))
            .accessibilityHidden(true)
    }
}

/// Bezahlseite: der Abholschein klein und quer, Kerben oben und unten, ein Loch je Tag.
struct KassenBild: View {
    private static let stub: CGFloat = 140

    var body: some View {
        HStack(spacing: 0) {
            Text(verbatim: "482 913").font(.system(size: 28, weight: .bold, design: .rounded)).monospacedDigit()
                .foregroundStyle(Palette.ink).frame(maxWidth: .infinity)
            Text(T("slip.days", 6)).font(.system(size: 17, weight: .semibold)).foregroundStyle(Palette.accent)
                .lineLimit(2).minimumScaleFactor(0.7).multilineTextAlignment(.center)
                .padding(.horizontal, 16).frame(width: Self.stub)
        }
        .frame(height: 84)
        .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.slipEdge, lineWidth: 1))
        .overlay {
            GeometryReader { geo in
                let x = geo.size.width - Self.stub
                ForEach(0..<6, id: \.self) { i in
                    Circle().fill(Palette.accent).frame(width: 5, height: 5).position(x: x, y: 19 + CGFloat(i) * (geo.size.height - 38) / 5)
                }
                notch(top: true).position(x: x, y: 0)
                notch(top: false).position(x: x, y: geo.size.height)
            }
        }
    }

    private func notch(top: Bool) -> some View {
        Circle().fill(Palette.paper).frame(width: 18, height: 18)
            .overlay(Circle().trim(from: top ? 0 : 0.5, to: top ? 0.5 : 1).stroke(Palette.slipEdge, lineWidth: 1))
    }
}
