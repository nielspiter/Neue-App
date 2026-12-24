import SwiftUI

/// Aussehen von Einstieg und Bezahlseite: dieselben Farben und Schriften wie im Rest der App.
struct KassenStil {
    var grund, tinte, leise, linie, akzent, aufAkzent, auswahl: Color
    var radius, knopfRadius: CGFloat
    var titelGross, titel, text, textStark, klein, preis: Font

    static var locale: Locale { AppSprache.locale }

    static let app = KassenStil(
        grund: stil.grund, tinte: stil.tinte, leise: stil.gedaempft, linie: stil.linie, akzent: stil.akzent, aufAkzent: stil.aufTaste,
        auswahl: stil.grund, radius: 20, knopfRadius: stil.radiusTaste,
        titelGross: Stil.schrift(.sora, .semibold, 30, .largeTitle), titel: stil.titel, text: Stil.schrift(.figtree, .regular, 17, .body),
        textStark: Stil.schrift(.figtree, .semibold, 17, .body), klein: stil.notiz, preis: Stil.schrift(.sora, .semibold, 17, .body)
    )
}

enum Geraet {
    /// iPhone SE und ähnlich niedrige Bildschirme.
    static var klein: Bool { UIScreen.main.bounds.height < 700 }
}

/// Erste Seite: der Beispielbeleg mit fünf Zeilen, die erklärte mit dem Marker.
struct WillkommensBild: View {
    var body: some View { MusterBeleg() }
}

/// Bezahlseite: das oberste Blatt eines Stapels, eine Zeile mit dem Marker.
struct KassenBild: View {
    var body: some View {
        VStack(spacing: 0) {
            PapierZeile(links: T("field.amount"), rechts: Beispielbeleg.kurswert.geldImmer, markiert: true)
                .padding(.vertical, 6)
                .papier()
            Blattkanten(belege: 4)
        }
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }
}
