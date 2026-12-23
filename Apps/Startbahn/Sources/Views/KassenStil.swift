import SwiftUI

/// Aussehen von Einstieg, Bezahlseite und „Ich“: dieselben Farben und Schriften wie im Rest der App.
struct KassenStil {
    var grund, tinte, leise, linie, akzent, aufAkzent, auswahl: Color
    var radius, knopfRadius: CGFloat
    var titelGross, titel, text, textStark, klein, preis: Font

    static var locale: Locale { AppLang.locale }

    static let app = KassenStil(
        grund: Palette.paper, tinte: Palette.ink, leise: Palette.muted, linie: Palette.hair, akzent: Palette.accent,
        aufAkzent: Palette.onAccent, auswahl: Palette.card, radius: Palette.radius, knopfRadius: 28,
        titelGross: Typo.head(32), titel: Typo.head(28, .title), text: Typo.text(17), textStark: Typo.text(17, .semibold),
        klein: Typo.text(13, .regular, .footnote), preis: Typo.text(18, .semibold).monospacedDigit()
    )
}

/// Erste Seite: eine große Bordkarte als Beispiel und ein Satz, was die App tut.
struct WillkommensBild: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("sample.tag")).font(KassenStil.app.klein).foregroundStyle(Palette.muted)
            WidePass(from: .init(code: "VIE", clock: "06:50", label: T("detail.departure")),
                     to: .init(code: "FRA", clock: "08:15", label: T("detail.arrival")),
                     note: "OS 111 · " + 85.hoursMinutes,
                     fields: [.init(label: T("detail.gate"), value: "F 27"), .init(label: T("detail.seat"), value: "14A"),
                              .init(label: T("detail.terminal"), value: "3")])
            Text(T("q.welcome.b1"))
                .font(KassenStil.app.text)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 18)
        }
    }
}
