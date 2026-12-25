import SwiftUI
import SwiftData
import PhotoCore

/// Start und erster Einstieg: ein Foto in fünf Streifen vom Fehler zum Ergebnis, ein Satz, ein Knopf.
/// Zuerst mit dem Beispielfoto; wer schon etwas gerichtet hat, sieht sein letztes Foto.
struct StartSeite: View {
    /// Letztes gerichtetes Foto, sonst nil.
    var letztes: Abzug?
    /// Gratis-Fotos dieser Woche; nil = nicht nennen (Voll oder erster Start).
    var rest: Int?
    let pruefen: () -> Void
    let beispiel: () -> Void

    @Environment(\.dynamicTypeSize) private var schrift
    @State private var bilder: [UIImage] = []
    @State private var fehler: [BefundArt] = [.horizont, .dunkel]
    @State private var horizont: Horizont?

    /// Ein eigenes Foto; von ihm ist die Lage des Horizonts nicht gespeichert.
    @State private var eigen = false

    /// Das Beispiel liegt fertig in der App und steht sofort da.
    private var gezeigt: [UIImage] { bilder.isEmpty && letztes == nil ? Bildwerk.startStreifen : bilder }
    private var gross: Bool { schrift.isAccessibilitySize }

    var body: some View {
        FotoSeite(bild: CGSize(width: 3, height: 4), obenHell: FotoMass.obenHell(gezeigt.first), niedrig: true) { groesse, _ in
            FotoStreifen(bilder: gezeigt, ausschnitt: gross ? 0.78 : 0.5)
                .overlay(alignment: .topLeading) { linie(groesse) }
                .overlay { if !gross { marken(groesse) } }
                .accessibilityElement()
                .accessibilityLabel(T("start.bild", BefundText.satz(fehler)))
        } inhalt: {
            VStack(alignment: .leading, spacing: 12) {
                if gross { WortPaar(links: BefundText.archivTitel(fehler), rechts: T("marke.gerichtet")).padding(.top, -8) }
                Satz(T("start.satz"))
            }
            .padding(.top, 4)
        } fuss: {
            VStack(spacing: 0) {
                HauptKnopf(titel: T("scan.button"), aktion: pruefen)
                unten
            }
        }
        .task(id: letztes?.datum) { await laden() }
    }

    /// Ab zwei übrigen Fotos zählt der Rest mehr als das Beispiel.
    @ViewBuilder
    private var unten: some View {
        if let rest, rest <= 2 {
            Text(rest == 0 ? T("start.rest.null", AppRecipe.gratisProWoche) : TZahl("start.rest", rest))
                .schrift(.text)
                .foregroundStyle(Farbe.leise)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 44)
        } else {
            Verweis(titel: T(gross ? "start.beispiel.kurz" : "start.beispiel"), aktion: beispiel)
        }
    }

    // MARK: Was am Foto falsch war

    /// Horizontlinie über knapp zwei Streifen, nur beim Beispiel (vom eigenen Foto ist die Lage nicht gespeichert).
    @ViewBuilder
    private func linie(_ g: CGSize) -> some View {
        if let horizont, let erstes = gezeigt.first {
            HorizontLinie(horizont: horizont, rahmen: rahmen(erstes, g), von: 0, bis: g.width * 0.38, gerade: false)
                .stroke(Color.white, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                .shadow(color: .black.opacity(0.5), radius: 1.5)
        }
    }

    private func rahmen(_ bild: UIImage, _ g: CGSize) -> CGRect {
        var r = FotoMass.gefuellt(bild.size, in: g)
        r.origin.y = (g.height - r.height) * (gross ? 0.78 : 0.5)
        return r
    }

    private func marken(_ g: CGSize) -> some View {
        let feld = g.width / 5
        return ZStack(alignment: .topLeading) {
            VStack(spacing: 6) {
                Spacer(minLength: 0)
                ForEach(fehler.filter { $0 != .horizont || eigen }, id: \.self) { FotoMarke(text: T("marke.\($0.rawValue)"), schmal: true) }
            }
            .frame(width: max(0, feld - 6), height: max(0, g.height - 12))
            .offset(x: 3)
            VStack {
                Spacer(minLength: 0)
                FotoMarke(text: T("marke.gerichtet"), schmal: true)
            }
            .frame(width: max(0, feld - 6), height: max(0, g.height - 12))
            .offset(x: 4 * feld + 3)
            if let horizont, let erstes = gezeigt.first {
                let r = rahmen(erstes, g)
                FotoMarke(text: T("marke.horizont"), schmal: true)
                    .frame(width: max(0, feld - 6))
                    .offset(x: 3, y: r.minY + CGFloat(horizont.lage) * r.height - 32)
            }
        }
        .frame(width: g.width, height: g.height, alignment: .topLeading)
    }

    // MARK: Fünf Fassungen

    private struct Fassungen: Sendable {
        let bilder: [UIImage]
        let fehler: [BefundArt]
        let horizont: Horizont?
        var eigen = false
    }

    private func laden() async {
        let eigenes = letztes.flatMap { eintrag in
            eintrag.korrektur.flatMap { k in k == Korrektur() ? nil : (daten: eintrag.vorher, korrektur: k, arten: eintrag.arten) }
        }
        let neu = await Task.detached(priority: .userInitiated) { () -> Fassungen in
            if let eigenes, let bild = Bildwerk.bild(aus: eigenes.daten) {
                return Fassungen(bilder: Self.reihe(bild, eigenes.korrektur), fehler: eigenes.arten.filter { !$0.istFarbe && $0 != .unscharf }, horizont: nil, eigen: true)
            }
            let bild = Bildwerk.beispiel(AppRecipe.beispielFoto)
            let messung = Bildwerk.labor.messen(bild), befunde = BefundRegeln.befunde(aus: messung)
            return Fassungen(bilder: Bildwerk.startStreifen, fehler: befunde.map(\.art).filter { !$0.istFarbe }, horizont: messung.horizont)
        }.value
        guard !Task.isCancelled else { return }
        horizont = neu.horizont
        eigen = neu.eigen
        fehler = neu.fehler
        bilder = neu.bilder
    }

    /// Feld 1 = Original, Feld 5 = fertig, dazwischen je ein Viertel der Korrektur mehr.
    nonisolated private static func reihe(_ bild: CIImage, _ k: Korrektur) -> [UIImage] {
        Bildwerk.fassungen((0..<5).map { k.anteil(Double($0) / 4) }, von: bild, kante: 1200)
    }
}
