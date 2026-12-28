import SwiftUI

/// Aussehen von Einstieg und Bezahlseite: dieselben Farben und Schriften wie im Rest der App.
struct KassenStil {
    var grund, tinte, leise, linie, akzent, aufAkzent, auswahl: Color
    var radius: CGFloat
    var titel, text, textStark, klein, preis: Font

    static var locale: Locale { AppSprache.locale }

    static let app = KassenStil(
        grund: stil.grund, tinte: stil.tinte, leise: stil.gedaempft, linie: stil.linie, akzent: stil.akzent, aufAkzent: stil.aufTaste,
        auswahl: stil.grund, radius: 20,
        titel: stil.titel, text: Stil.schrift(.figtree, .regular, 17, .body),
        textStark: Stil.schrift(.figtree, .semibold, 17, .body), klein: stil.notiz, preis: Stil.schrift(.sora, .semibold, 20, .title3)
    )
}

enum Geraet {
    /// iPhone SE und ähnlich niedrige Bildschirme.
    static var klein: Bool { UIScreen.main.bounds.height < 700 }
    static var breite: CGFloat { Foto.breite ?? UIScreen.main.bounds.width }
}

extension View {
    /// Nur für Bildschirmfotos: zeichnet die Seite so schmal wie `-shotBreite`.
    @ViewBuilder func fotoBreite() -> some View {
        if let b = Foto.breite { frame(width: b).frame(maxWidth: .infinity).background(stil.linie.ignoresSafeArea()) } else { self }
    }

    /// Nur für Bildschirmfotos: meldet, dass das Blatt offen ist.
    func fotoBlatt() -> some View { onAppear { if Foto.an { FotoZiel.shared.blattOffen = true } } }

    /// Nur für Bildschirmfotos: `-shotUnten YES` zeigt das Ende einer langen Seite.
    @ViewBuilder func fotoUnten() -> some View {
        // `-shotRollen 0.1` rollt ein Zehntel des Wegs.
        let teil = Foto.schalter("shotUnten") ? 1 : Foto.an ? UserDefaults.standard.double(forKey: "shotRollen") : 0
        if teil > 0 { defaultScrollAnchor(UnitPoint(x: 0.5, y: teil)) } else { self }
    }
}
