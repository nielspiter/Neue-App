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
        PickupSlip(place: T("place.packstation") + " 127", code: "482 913", title: T("demo.jacket"),
                   stub: T("slip.days", 6), codeSize: 56, height: 280)
            .accessibilityHidden(true)
    }
}

/// Bezahlseite: das Paket flach in Pink, ohne Verlauf und Leuchten.
struct KassenBild: View {
    var body: some View {
        Image(systemName: "shippingbox")
            .font(.system(size: 26, weight: .regular))
            .foregroundStyle(Palette.onAccent)
            .frame(width: 56, height: 56)
            .background(Palette.accent, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
