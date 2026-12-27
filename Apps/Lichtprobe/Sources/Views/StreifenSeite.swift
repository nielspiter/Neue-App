import SwiftUI
import UIKit
import PhotoCore

/// Eine Sache selbst einstellen: fünf Streifen vom Original bis zum Doppelten des Vorschlags. Ganze Seite, ein Hauptknopf unten.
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

    var body: some View {
        FotoSeite(bild: vorschau.extent.size, oberRand: oberRand, zurueck: abbrechen,
                  kopfRechts: punkte.count > 1 && !gross ? AnyView(umschalter) : nil, schrumpft: false,
                  zeileUnterFoto: AnyView(StreifenWorte(gewaehlt: gewaehlt, art: art, vorschlag: vorschlag).padding(.top, 9))) { platz in
            StreifenWahl(bilder: bilder, gewaehlt: $gewaehlt, gefuellt: $gefuellt, eigene: eigene, art: art, vorschlag: vorschlag,
                         linienAb: platz.linienAb)
        } inhalt: {
            VStack(alignment: .leading, spacing: 0) {
                if punkte.count > 1 && gross { umschalter.padding(.top, 10) }
                Satz(T("frage.\(art.rawValue)")).padding(.top, 16)
                Beitext(hinweis).padding(.top, 4)
                feinEinstellen.padding(.top, 8)
            }
        } fuss: {
            HauptKnopf(titel: T("streifen.uebernehmen"), aktiv: bilder.count == 5) { fertig(korrektur) }
        }
        .task(id: art) { await fassungenRechnen() }
        .task(id: feinWert) { await eigeneRechnen() }
        .onChange(of: gewaehlt) { _, neu in
            guard let neu, neu < werte.count else { return }
            korrektur = korrektur.mit(art, werte[neu])
            feinWert = werte[neu]
        }
    }

    private var hinweis: String {
        let text = T(gefuellt || gewaehlt == nil ? "streifen.zurueck" : "streifen.tippen")
        return mitGesicht && art != .horizont ? text + " " + T("streifen.haut") : text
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
        art = neu
        let wert = korrektur.wert(neu)
        gewaehlt = Self.stelle(wert, neu, Self.vorschlag(neu, befunde))
        feinWert = wert
    }

    // MARK: Schieber

    /// „Feiner einstellen“ macht an derselben Stelle dem Schieber Platz.
    @ViewBuilder
    private var feinEinstellen: some View {
        if fein {
            HStack(spacing: 14) {
                Slider(value: Binding(get: { feinWert * richtung }, set: { schieben($0 * richtung) }), in: grenzen, step: schritt)
                    .tint(Farbe.akzent)
                    .accessibilityLabel(T("streifen.feiner"))
                    .accessibilityValue(art == .horizont ? BefundText.gedreht(feinWert) : BefundText.zahl(feinWert, art))
                Text(zahlImSchieber)
                    .schrift(.wert)
                    .monospacedDigit()
                    .foregroundStyle(Farbe.tinte)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(minWidth: 58, alignment: .trailing)
                    .accessibilityHidden(true)
            }
            .frame(minHeight: 44)
        } else {
            Verweis(titel: T("streifen.feiner")) { fein = true }
        }
    }

    /// Beim Drehen liegt links, was nach links dreht (Plus); sonst links dunkler und kühler, rechts heller und wärmer.
    private var richtung: Double { art == .horizont ? -1 : 1 }

    /// Das Original liegt in der Mitte, damit es in beide Richtungen geht (nur Schatten beginnen links).
    private var grenzen: ClosedRange<Double> {
        let r = Korrektur.reichweite(art, vorschlag: vorschlag)
        return richtung < 0 ? -r.upperBound ... -r.lowerBound : r
    }

    /// Licht in Zehntel-Stufen, Drehen in Zehntelgrad, Farbe in ganzen Prozent.
    private var schritt: Double { art.istFarbe ? 1 : 0.1 }

    private var zahlImSchieber: String {
        if art.istFarbe || art == .horizont { return BefundText.zahl(feinWert, art) }
        return (feinWert < 0 ? "−" : "+") + abs(feinWert).oneDecimal
    }

    private func schieben(_ neu: Double) {
        // Der Schieber zählt in Zehnteln vom Rand aus: Die Mitte soll genau 0 sein, sonst gälte das Original als geändert.
        let wert = (neu * 10).rounded() / 10
        feinWert = wert
        korrektur = korrektur.mit(art, wert)
        gewaehlt = Self.stelle(wert, art, vorschlag)
        gefuellt = true
    }

    // MARK: Rechnen

    private func fassungenRechnen() async {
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
        // `-shotFein 3` oder `-shotFein m3` (minus): Schieber offen, auf diesem Wert.
        if let wert = UserDefaults.standard.string(forKey: "shotFein").flatMap({ Double($0.replacingOccurrences(of: "m", with: "-")) }) {
            fein = true
            schieben(wert)
            try? await Task.sleep(for: .seconds(1.5))
        }
        Bildwerk.fotoBereit()
    }

    /// Zwischenstufe aus dem Schieber. Läuft beim Schieben neu an, darum mit kurzer Wartezeit.
    private func eigeneRechnen() async {
        guard gewaehlt == nil else { return }
        try? await Task.sleep(for: .milliseconds(40))
        guard !Task.isCancelled else { return }
        let k = Korrektur().mit(art, feinWert), bild = vorschau
        let gerechnet = await Task.detached(priority: .userInitiated) { Bildwerk.fassungen([k], von: bild, kante: 900).first }.value
        guard !Task.isCancelled else { return }
        eigene = gerechnet
    }
}
