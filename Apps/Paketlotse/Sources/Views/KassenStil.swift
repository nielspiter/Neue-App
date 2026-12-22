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
        titelGross: Typo.head(32), titel: Typo.head(28, .title), text: Typo.text(17), textStark: Typo.text(17, .semibold),
        klein: Typo.text(13, .regular, .footnote), preis: Typo.value(18, .headline)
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
