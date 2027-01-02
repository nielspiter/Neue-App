import SwiftUI
import PhotoCore

/// Neue Gestaltung des Starts (`LookVariant.bold`): eine Frage, darunter ein Foto mit einem Schnitt zwischen Original und Vorschlag,
/// mit demselben Schieber wie im Befund. Zuerst mit dem Beispielfoto; wer schon etwas gerichtet hat, sieht sein letztes Foto.
struct VergleichStart: View {
    /// Letztes gerichtetes Foto, sonst nil.
    var letztes: Abzug?
    /// Gratis-Fotos dieser Woche; nil = nicht nennen.
    var rest: Int?
    let pruefen: () -> Void
    let beispiel: () -> Void

    @Environment(\.dynamicTypeSize) private var schrift
    @Environment(\.accessibilityReduceMotion) private var ruhig
    @State private var stand = Stand.anfang
    @State private var kante: CGFloat = 0.5
    @State private var ende: CGFloat = 0

    struct Stand: Sendable {
        var vorher: UIImage?
        var nachher: UIImage?
        var fehler: [BefundArt]
        /// Nur beim Beispiel; vom eigenen Foto ist nicht gespeichert, wie genau es gerade wurde.
        var befunde: [Befund] = []
        var korrektur = Korrektur()
        var horizont: Horizont?
        var eigen = false

        /// Was danach anders ist; nil beim eigenen Foto.
        var ergebnis: String? { eigen ? nil : BefundText.ergebnisSatz(befunde, korrektur: korrektur) }

        /// Original und Vorschlag des Beispiels liegen klein und fertig in der App und stehen sofort da.
        static let anfang: Stand = {
            let paar = Bildwerk.fertigesPaar(AppRecipe.beispielFotoNeu)
            let befunde = [Befund(art: .horizont, wert: 2.5), Befund(art: .dunkel, wert: 2)]
            return Stand(vorher: paar?.vorher, nachher: paar?.nachher, fehler: befunde.map(\.art), befunde: befunde,
                         korrektur: Korrektur.vorschlag(fuer: befunde, mitFarbe: false))
        }()

        /// Dasselbe scharf gerechnet und am Foto gemessen, mit der Lage des Horizonts.
        static func gemessen() -> Stand {
            let bild = Bildwerk.beispiel(AppRecipe.beispielFotoNeu)
            let messung = Bildwerk.labor.messen(bild)
            let befunde: [Befund] = BefundRegeln.befunde(aus: messung).filter { !$0.art.istFarbe }
            let k = Korrektur.vorschlag(fuer: befunde, mitFarbe: false)
            let paar: [UIImage] = Bildwerk.fassungen([Korrektur(), k], von: bild, kante: 1200)
            guard paar.count == 2 else { return anfang }
            return Stand(vorher: paar[0], nachher: paar[1], fehler: befunde.map(\.art), befunde: befunde, korrektur: k, horizont: messung.horizont)
        }

        /// Das fertig gerechnete Beispiel, damit es beim nächsten Öffnen gleich scharf da ist.
        @MainActor static var beispiel: Stand?
    }

    private var gross: Bool { schrift.isAccessibilitySize }

    /// Ab dieser Schriftgröße rollt die Seite, und der Knopf steht fest darunter.
    nonisolated static func rollt(_ schrift: DynamicTypeSize, niedrig: Bool) -> Bool { schrift >= (niedrig ? .xLarge : .xxxLarge) }

    var body: some View {
        GeometryReader { geo in
            let ganz: CGFloat = geo.size.height + geo.safeAreaInsets.top + geo.safeAreaInsets.bottom
            let niedrig = FotoMass.niedrig(ganz)
            if Self.rollt(schrift, niedrig: niedrig) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        kopf(niedrig)
                        vergleich.frame(height: ganz * 0.34)
                        worte(niedrig)
                        privat.padding(.top, 20).padding(.horizontal, 20)
                    }
                    .padding(.bottom, 20)
                    .background { UnterkanteMesser(unterkante: $ende) }
                }
                .scrollBounceBehavior(.basedOnSize)
                .deckendeUhr()
                .fuss(ende: ende) { knoepfe }
            } else {
                VStack(spacing: 0) {
                    VStack(alignment: .leading, spacing: 0) {
                        kopf(niedrig)
                        vergleich.frame(maxHeight: geo.size.width * 1.2)
                        worte(niedrig)
                    }
                    .frame(maxHeight: .infinity, alignment: .top)
                    // Den Platz für die Luft gibt das Foto her.
                    VStack(spacing: niedrig ? 4 : 8) {
                        knoepfe
                        privat
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, niedrig ? 20 : 24)
                    .padding(.bottom, 16)
                }
            }
        }
        .grund()
        .uhr(.eigen)
        .task(id: letztes?.datum) { await laden() }
    }

    // MARK: Text und Knöpfe

    private func kopf(_ niedrig: Bool) -> some View {
        Text(T("start.frage"))
            .schrift(niedrig ? .befund : .reiter)
            .tracking(-0.5)
            .foregroundStyle(Farbe.tinte)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, niedrig ? 12 : 18)
    }

    private var marken: (links: String, rechts: String) {
        stand.eigen ? (links: T("ergebnis.vorher"), rechts: T("ergebnis.nachher")) : (links: T("streifen.original"), rechts: T("streifen.mitte"))
    }

    /// Jeder Satz steht mittig unter seiner Hälfte: links, was am Original nicht stimmt, rechts, was danach anders ist.
    /// Beide in derselben dunklen Farbe: Blau sah aus wie ein Link.
    /// Fehlt rechts der Satz (eigenes Foto), bleibt die Hälfte leer, damit der linke nicht unter das ganze Foto rückt.
    @ViewBuilder
    private func worte(_ niedrig: Bool) -> some View {
        if gross {
            VStack(alignment: .leading, spacing: 10) {
                if !stand.fehler.isEmpty { wort(marken.links, BefundText.satz(stand.fehler), Farbe.tinte, .textStark) }
                if let ergebnis = stand.ergebnis { wort(marken.rechts, ergebnis, Farbe.tinte, .textStark) }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
        } else if !stand.fehler.isEmpty || stand.ergebnis != nil {
            // Auf dem SE eine Stufe kleiner: So bleibt jeder Satz auf Deutsch in einer Zeile.
            let stufe: Schrift = niedrig ? .nebenStark : .textStark
            HStack(alignment: .top, spacing: 0) {
                haelfte { if !stand.fehler.isEmpty { wort(marken.links, BefundText.satz(stand.fehler), Farbe.tinte, stufe) } }
                haelfte { if let ergebnis = stand.ergebnis { wort(marken.rechts, ergebnis, Farbe.tinte, stufe) } }
            }
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, niedrig ? 14 : 16)
        }
    }

    /// Genau so breit wie eine Bildhälfte.
    private func haelfte<Inhalt: View>(@ViewBuilder _ inhalt: () -> Inhalt) -> some View {
        ZStack(alignment: .top) {
            Color.clear.frame(height: 1)
            inhalt()
        }
        .padding(.horizontal, 8)
        .frame(maxWidth: .infinity)
    }

    /// Bei sehr großer Schrift zeigt `VergleichFoto` keine Wörter im Bild: Dann stehen sie hier darüber.
    private func wort(_ seite: String, _ satz: String, _ farbe: Color, _ stufe: Schrift) -> some View {
        VStack(alignment: gross ? .leading : .center, spacing: 1) {
            if gross { Text(seite).schrift(.neben).foregroundStyle(Farbe.leise) }
            Text(satz).schrift(stufe).foregroundStyle(farbe)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: gross ? .leading : .center)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(seite): \(satz)")
    }

    private var knoepfe: some View {
        VStack(spacing: 8) {
            HauptKnopf(titel: T("scan.button"), aktion: pruefen)
            unten
        }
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
                .padding(.vertical, gross ? 8 : 0)
        }
    }

    private var privat: some View {
        Text(T("start.privat"))
            .schrift(.neben)
            .foregroundStyle(Farbe.leise)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
    }

    // MARK: Vergleich

    @ViewBuilder
    private var vergleich: some View {
        if let vorher = stand.vorher, let nachher = stand.nachher {
            VergleichFoto(original: vorher, vorschlag: nachher, kante: $kante, horizont: stand.horizont, unterUhr: false,
                          marken: marken, fuellt: true, lage: 0.3, schieber: true,
                          vergleichsName: T(stand.eigen ? "start.vergleich.eigen" : "start.vergleich"))
                .overlay(alignment: .topLeading) {
                    if !stand.eigen { FotoMarke(text: T("archiv.beispiel"), hell: true).padding(12).allowsHitTesting(false) }
                }
                .accessibilityIdentifier("startVergleich")
        } else {
            Farbe.feld
        }
    }

    private func laden() async {
        // Nur für Bildschirmfotos: `-shotStartKante 0.85` schiebt die Linie.
        if let feste = UserDefaults.standard.string(forKey: "shotStartKante").flatMap({ Double($0) }) {
            kante = min(VergleichFoto.bereich.upperBound, max(VergleichFoto.bereich.lowerBound, CGFloat(feste)))
        }
        let eigenes = letztes.flatMap { eintrag in
            eintrag.isDeleted || eintrag.modelContext == nil ? nil : eintrag.korrektur.flatMap { k in
                k.ohneAusschnitt == Korrektur() || k.viereck != nil ? nil : (daten: eintrag.vorher, korrektur: k, arten: eintrag.arten)
            }
        }
        if eigenes == nil, let fertig = Stand.beispiel {
            stand = fertig
            Bildwerk.fotoBereit()
            return
        }
        let neu = await Task.detached(priority: .userInitiated) { () -> Stand in
            if let eigenes, let bild = Bildwerk.bild(aus: eigenes.daten) {
                let paar: [UIImage] = Bildwerk.fassungen([Korrektur(), eigenes.korrektur.ohneAusschnitt], von: bild, kante: 1200)
                if paar.count == 2 {
                    let arten: [BefundArt] = eigenes.arten.filter { !$0.istFarbe && $0 != .unscharf }
                    return Stand(vorher: paar[0], nachher: paar[1], fehler: arten, eigen: true)
                }
            }
            return Stand.gemessen()
        }.value
        guard !Task.isCancelled else { return }
        if !neu.eigen { Stand.beispiel = neu }
        withAnimation(ruhig ? nil : .easeOut(duration: 0.2)) { stand = neu }
        Bildwerk.fotoBereit()
    }
}
