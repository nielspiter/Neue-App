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
        titelGross: Typo.head(30), titel: Typo.head(30), text: Typo.text(17), textStark: Typo.text(17, .semibold),
        klein: Typo.text(13, .regular, .footnote), preis: Typo.text(18, .semibold).monospacedDigit()
    )
}

/// Erste Seite: die Abflugzeit und die Bahn eines Beispielflugs, dazu ein Satz, was die App tut.
struct WillkommensBild: View {
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Feste Zeiten, keine echten: Abflug 06:50, Los 04:20, Boarding 06:10, gezeigt 20 Stunden vorher.
    static let tag: TravelDay = {
        let ab = Date(timeIntervalSinceReferenceDate: 6 * 3600 + 50 * 60)
        return TravelDay(departure: ab, arrival: ab.addingTimeInterval(85 * 60), leave: ab.addingTimeInterval(-150 * 60),
                         boarding: ab.addingTimeInterval(-40 * 60))
    }()

    var body: some View {
        let big = typeSize.isAccessibilitySize
        VStack(alignment: .leading, spacing: 0) {
            Group {
                BigTime(text: "06:50")
                // 18 breiter: Die Schwelle endet am Rand des Bildschirms.
                DepartureRunway(day: Self.tag, now: Self.tag.departure.addingTimeInterval(-20 * 3600), zone: TimeZone(identifier: "UTC"), overhang: 18)
                    .padding(.trailing, -18).padding(.top, big ? 12 : 16)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityHidden(true)
            Text(T("q.welcome.b1"))
                .font(KassenStil.app.text)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, big ? 12 : Screen.isSmall ? 24 : 32)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(T("sample.tag") + ": " + T("detail.departure") + " 06:50. " + T("q.welcome.b1"))
    }
}
