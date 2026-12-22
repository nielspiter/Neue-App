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

/// Erste Seite: eine Bordkarte als Beispiel, die Startbahn darunter, dann in drei Zeilen, was die App tut.
struct WillkommensBild: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(T("sample.tag")).font(KassenStil.app.klein).foregroundStyle(Palette.muted)
            FlightPass(number: "OS111", from: "VIE", to: "FRA", dep: Self.abflug, arr: Self.abflug.addingTimeInterval(85 * 60),
                       stubTop: (T("detail.seat"), "14A"), stubBottom: (T("detail.terminal"), "3"))
            RunwayLine(progress: 0.72)
            VStack(alignment: .leading, spacing: 12) {
                Text(T("q.welcome.b1"))
                Text(T("q.welcome.b2"))
                Text(T("q.welcome.b3"))
            }
            .font(KassenStil.app.text)
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 10)
        }
    }

    private static let abflug: Date = {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "Europe/Vienna") ?? .current
        return c.date(bySettingHour: 6, minute: 50, second: 0, of: .now) ?? .now
    }()
}

/// Bezahlseite: die Startbahn, sonst nichts.
struct KassenBild: View {
    var body: some View { RunwayLine(progress: 0.72).padding(.bottom, 4) }
}
