import SwiftUI

/// Aussehen von Einstieg und Bezahlseite: dieselben Farben und Schriften wie im Rest der App.
struct KassenStil {
    var grund, tinte, leise, linie, akzent, aufAkzent, auswahl: Color
    var radius, knopfRadius: CGFloat
    var titelGross, titel, text, textStark, klein, preis: Font

    static var locale: Locale { AppSprache.locale }

    static let app = KassenStil(
        grund: stil.grund, tinte: stil.tinte, leise: stil.gedaempft, linie: stil.linie, akzent: stil.akzent, aufAkzent: stil.aufTaste,
        auswahl: stil.karte, radius: 20, knopfRadius: stil.radiusTaste,
        titelGross: Stil.schrift(.sora, .semibold, 32, .largeTitle), titel: stil.titel, text: Stil.schrift(.figtree, .regular, 17, .body),
        textStark: Stil.schrift(.figtree, .semibold, 17, .body), klein: stil.notiz, preis: Stil.schrift(.sora, .semibold, 17, .body)
    )
}

/// Erste Seite: eine Abrechnung mit vier echten Beispielzeilen, die gesuchte in der Marke. Darunter, wie sie sich rechnet. Das Markenzeichen von Belego.
struct WillkommensBild: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            MusterBeleg()
            Text(T("field.amount") + " = " + T("field.pieces") + " × " + T("field.price"))
                .font(KassenStil.app.textStark).foregroundStyle(stil.tinte)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Bezahlseite: eine kleine Gutschrift, die gesuchte Zeile in der Marke.
struct KassenBild: View {
    var body: some View {
        VStack(spacing: 0) {
            PapierZeile(links: T("field.gross"), rechts: 64.0.geldImmer, blass: true)
            PapierZeile(links: T("field.taxes"), rechts: 9.6.geldImmer, blass: true)
            PapierZeile(links: T("pay.slip.net"), rechts: 54.4.geldImmer, markiert: true)
        }
        .padding(.vertical, 2)
        .papier()
        .padding(.horizontal, 7).padding(.vertical, 4)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }
}
