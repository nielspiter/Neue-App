import SwiftUI
import UIKit
import PhotoCore

/// Eine Sache selbst einstellen: fünf Streifen vom Original bis zum Doppelten des Vorschlags, auf Wunsch feiner mit einem Regler.
/// Beim Horizont steht das ganze Foto da und dreht mit, darunter die Winkelskala. Ganze Seite, ein Hauptknopf unten.
/// Jede Fassung ändert nur diese eine Sache; übernommen werden alle zusammen.
struct StreifenSeite: View {
    let vorschau: CIImage
    let befunde: [Befund]
    /// Punkte im Umschalter. Bei einem einzigen entfällt er.
    let punkte: [BefundArt]
    /// Ist ein Gesicht im Bild? Nur dann steht der Hinweis zur Haut da.
    let mitGesicht: Bool
    let abbrechen: () -> Void
    let fertig: (Korrektur) -> Void

    @State private var korrektur: Korrektur
    @State private var art: BefundArt
    @State private var bilder: [UIImage] = []
    @State private var gewaehlt: Int?
    @State private var gefuellt = false
    @State private var fein = false
    @State private var feinWert: Double
    @State private var eigene: UIImage?
    /// Das ganze Foto zum Drehen.
    @State private var ganzes: UIImage?
    @State private var oberRand = FotoMass.OberRand.dunkel
    @Environment(\.dynamicTypeSize) private var schrift

    init(vorschau: CIImage, befunde: [Befund], punkte: [BefundArt], mitGesicht: Bool, korrektur: Korrektur, art: BefundArt,
         abbrechen: @escaping () -> Void, fertig: @escaping (Korrektur) -> Void) {
        self.vorschau = vorschau
        self.befunde = befunde
        self.punkte = punkte
        self.mitGesicht = mitGesicht
        self.abbrechen = abbrechen
        self.fertig = fertig
        let wert = korrektur.wert(art)
        _korrektur = State(initialValue: korrektur)
        _art = State(initialValue: art)
        _feinWert = State(initialValue: wert)
        _gewaehlt = State(initialValue: Self.stelle(wert, art, Self.vorschlag(art, befunde)))
    }

    /// Was Gradino für diese Sache vorschlägt; 0 = kein Befund dazu.
    nonisolated static func vorschlag(_ art: BefundArt, _ befunde: [Befund]) -> Double {
        Korrektur.vorschlag(fuer: befunde.filter { $0.art == art }).wert(art)
    }

    /// Welcher der fünf Streifen diesem Wert entspricht; nil = eine Zwischenstufe.
    nonisolated static func stelle(_ wert: Double, _ art: BefundArt, _ vorschlag: Double) -> Int? {
        Korrektur.stufenWerte(art, vorschlag: vorschlag).firstIndex { abs($0 - wert) < 0.001 }
    }

    private var gross: Bool { schrift.isAccessibilitySize }
    private var vorschlag: Double { Self.vorschlag(art, befunde) }
    private var werte: [Double] { Korrektur.stufenWerte(art, vorschlag: vorschlag) }
    private var mass: ReglerMass { Korrektur.regler(art, vorschlag: vorschlag) }
    private var dreht: Bool { art == .horizont }

    var body: some View {
        FotoSeite(bild: vorschau.extent.size, oberRand: oberRand, zurueck: abbrechen,
                  kopfRechts: punkte.count > 1 && !gross ? AnyView(umschalter) : nil, art: dreht ? .drehen : .normal, schrumpft: dreht,
                  zeileUnterFoto: dreht || fein ? nil : AnyView(StreifenWorte(gewaehlt: gewaehlt, art: art, vorschlag: vorschlag).padding(.top, 9))) { platz in
            if dreht {
                if let ganzes { DrehFoto(bild: ganzes, grad: feinWert, groesse: platz.flaeche) } else { Farbe.flaeche }
            } else {
                StreifenWahl(bilder: bilder, gewaehlt: $gewaehlt, gefuellt: $gefuellt, eigene: eigene, art: art, vorschlag: vorschlag,
                             linienAb: platz.linienAb)
            }
        } inhalt: {
            VStack(alignment: .leading, spacing: 0) {
                if punkte.count > 1 && gross { umschalter.padding(.top, 10) }
                // Steht nichts unter dem Foto, bringt die Seite ihren Abstand schon mit.
                Satz(T("frage.\(art.rawValue)")).padding(.top, dreht || fein ? (gross ? 8 : 0) : 16)
                if dreht {
                    WinkelSkala(mass: mass, wert: feinWert) { schieben($0) }
                        .padding(.top, 10)
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(T("punkt.horizont"))
                        .accessibilityValue(BefundText.einstellung(feinWert, art))
                        .accessibilityAdjustableAction { schieben(mass.weiter(feinWert, rechts: $0 == .increment)) }
                } else {
                    if !fein { Beitext(hinweis).padding(.top, 4) }
                    feinEinstellen.padding(.top, 8)
                }
            }
        } fuss: {
            // Alles auf Original: Der Knopf verspricht keine Änderung.
            if korrektur == Korrektur() {
                NebenKnopf(titel: T("streifen.behalten")) { fertig(korrektur) }
            } else {
                HauptKnopf(titel: T("streifen.uebernehmen"), aktiv: dreht ? ganzes != nil : bilder.count == 5) { fertig(korrektur) }
            }
        }
        .task(id: art) { await fassungenRechnen() }
        .task(id: feinWert) { await eigeneRechnen() }
        .onChange(of: gewaehlt) { _, neu in
            guard !dreht, let neu, neu < werte.count else { return }
            korrektur = korrektur.mit(art, werte[neu])
            feinWert = werte[neu]
        }
        // Ein Tipp auf das Foto zeigt wieder alle fünf Streifen: Dann ist auch der Regler zu Ende.
        .onChange(of: gefuellt) { _, neu in if !neu { fein = false } }
    }

    private var hinweis: String {
        let text = T(gefuellt || gewaehlt == nil ? "streifen.zurueck" : "streifen.tippen")
        return mitGesicht ? text + " " + T("streifen.haut") : text
    }

    // MARK: Umschalter

    /// Oben neben dem Zurück-Knopf und genauso hoch; bei sehr großer Schrift untereinander unter dem Foto.
    private var umschalter: some View {
        let anordnung = gross ? AnyLayout(VStackLayout(spacing: 0)) : AnyLayout(HStackLayout(spacing: 0))
        return anordnung {
            ForEach(punkte, id: \.self) { p in
                let an = p == art
                Button { wechsle(p) } label: {
                    Text(T("punkt.\(p.rawValue)"))
                        .schrift(an ? .nebenStark : .neben)
                        .foregroundStyle(an ? Farbe.tinte : Farbe.leise)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .frame(maxWidth: .infinity, minHeight: 38)
                        .background {
                            if an { Capsule().fill(Farbe.grund).shadow(color: .black.opacity(0.14), radius: 2, y: 1) }
                        }
                        .padding(3)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(an ? .isSelected : [])
            }
        }
        .background(Farbe.flaeche, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private func wechsle(_ neu: BefundArt) {
        guard neu != art else { return }
        Haptics.tick()
        bilder = []
        eigene = nil
        gefuellt = false
        fein = false
        art = neu
        let wert = korrektur.wert(neu)
        gewaehlt = Self.stelle(wert, neu, Self.vorschlag(neu, befunde))
        feinWert = wert
    }

    // MARK: Schieber

    /// „Feiner einstellen“ macht an derselben Stelle dem Regler Platz. Dann steht das ganze Foto in dieser Fassung da.
    @ViewBuilder
    private var feinEinstellen: some View {
        if fein {
            VStack(spacing: 4) {
                NullRegler(mass: mass, art: art, wert: feinWert) { schieben($0) }
                Verweis(titel: T("streifen.alle")) { alleZeigen() }
            }
        } else {
            Verweis(titel: T("streifen.feiner")) {
                fein = true
                gefuellt = true
            }
        }
    }

    /// Zurück zu den fünf Streifen. Gewählt ist dann der nächstliegende: Was markiert ist, gilt auch.
    private func alleZeigen() {
        if gewaehlt == nil { gewaehlt = ReglerMass.naechster(feinWert, werte) }
        gefuellt = false
        fein = false
    }

    private func schieben(_ wert: Double) {
        guard wert != feinWert else { return }
        // Beim Original ist es zu spüren.
        if wert == 0 { Haptics.tick() }
        feinWert = wert
        korrektur = korrektur.mit(art, wert)
        gewaehlt = Self.stelle(wert, art, vorschlag)
        gefuellt = true
    }

    // MARK: Rechnen

    private func fassungenRechnen() async {
        if dreht { return await drehenVorbereiten() }
        let stufen = Korrektur.probestreifen(art, vorschlag: vorschlag), bild = vorschau
        let gerechnet = await Task.detached(priority: .userInitiated) { Bildwerk.fassungen(stufen, von: bild, kante: 1200) }.value
        guard !Task.isCancelled else { return }
        bilder = gerechnet
        oberRand = FotoMass.oberRand(gerechnet)
        // Nur für Bildschirmfotos (`-shotStufe 4`): diese Fassung groß zeigen.
        if let nr = UserDefaults.standard.string(forKey: "shotStufe").flatMap(Int.init), (0..<5).contains(nr) {
            gewaehlt = nr
            gefuellt = true
        }
        if let wert = Self.shotFein {
            fein = true
            schieben(wert)
            try? await Task.sleep(for: .seconds(1.5))
        }
        Bildwerk.fotoBereit()
    }

    /// Nur für Bildschirmfotos: `-shotFein 3` oder `-shotFein m3` (minus) öffnet den Regler auf diesem Wert bzw. dreht so weit.
    private static var shotFein: Double? {
        UserDefaults.standard.string(forKey: "shotFein").flatMap { Double($0.replacingOccurrences(of: "m", with: "-")) }
    }

    /// Zum Drehen genügt ein Bild; gedreht wird es beim Zeichnen.
    private func drehenVorbereiten() async {
        if ganzes == nil {
            let bild = vorschau
            ganzes = await Task.detached(priority: .userInitiated) { Bildwerk.ui(Bildwerk.verkleinert(bild, kante: 1200)) }.value
        }
        guard !Task.isCancelled else { return }
        oberRand = FotoMass.oberRand([ganzes])
        if let wert = Self.shotFein {
            schieben(wert)
            try? await Task.sleep(for: .seconds(1))
        }
        Bildwerk.fotoBereit()
    }

    /// Zwischenstufe aus dem Schieber. Läuft beim Schieben neu an, darum mit kurzer Wartezeit.
    private func eigeneRechnen() async {
        guard !dreht, gewaehlt == nil else { return }
        try? await Task.sleep(for: .milliseconds(40))
        guard !Task.isCancelled else { return }
        let k = Korrektur().mit(art, feinWert), bild = vorschau
        let gerechnet = await Task.detached(priority: .userInitiated) { Bildwerk.fassungen([k], von: bild, kante: 900).first }.value
        guard !Task.isCancelled else { return }
        eigene = gerechnet
    }
}
