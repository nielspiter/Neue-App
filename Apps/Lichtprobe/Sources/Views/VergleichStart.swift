import SwiftUI
import PhotoCore

/// Neue Gestaltung des Starts (`LookVariant.bold`): oben randlos bis unter die Uhr ein Foto mit einem Schnitt zwischen Original und Vorschlag,
/// mit demselben Schieber wie im Befund; darüber liegt unten eine weiße Fläche mit Frage und Knopf.
/// Zuerst mit dem Beispielfoto; wer schon etwas gerichtet hat, sieht sein letztes Foto.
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
    /// Unterkanten von Foto und Text beim Rollen.
    @State private var fotoEnde: CGFloat = 1000
    @State private var ende: CGFloat = 0

    struct Stand: Sendable {
        var vorher: UIImage?
        var nachher: UIImage?
        var fehler: [BefundArt]
        var eigen = false

        /// Aussage der linken Hälfte: was am Original nicht stimmt.
        var links: String {
            guard eigen else { return T("start.beispiel.vorher") }
            return fehler.isEmpty ? T("ergebnis.vorher") : BefundText.archivTitel(fehler)
        }

        /// Aussage der rechten Hälfte. Vom eigenen Foto ist nicht gespeichert, wie genau es gerade wurde: Darum nur „Nachher“.
        var rechts: String { T(eigen ? "ergebnis.nachher" : "start.beispiel.nachher") }

        /// Original und Vorschlag des Beispiels liegen klein und fertig in der App und stehen sofort da.
        static let anfang: Stand = {
            let paar = Bildwerk.fertigesPaar(AppRecipe.beispielFotoNeu)
            return Stand(vorher: paar?.vorher, nachher: paar?.nachher, fehler: [.horizont, .dunkel])
        }()

        /// Dasselbe scharf gerechnet und am Foto gemessen.
        static func gemessen() -> Stand {
            let bild = Bildwerk.beispiel(AppRecipe.beispielFotoNeu)
            let befunde: [Befund] = BefundRegeln.befunde(aus: Bildwerk.labor.messen(bild)).filter { !$0.art.istFarbe }
            let k = Korrektur.vorschlag(fuer: befunde, mitFarbe: false)
            let paar: [UIImage] = Bildwerk.fassungen([Korrektur(), k], von: bild, kante: 1200)
            guard paar.count == 2 else { return anfang }
            return Stand(vorher: paar[0], nachher: paar[1], fehler: befunde.map(\.art))
        }

        /// Das fertig gerechnete Beispiel, damit es beim nächsten Öffnen gleich scharf da ist.
        @MainActor static var beispiel: Stand?
    }

    private var gross: Bool { schrift.isAccessibilitySize }

    /// Ab dieser Schriftgröße rollt die Seite, und der Knopf steht fest darunter.
    nonisolated static func rollt(_ schrift: DynamicTypeSize, niedrig: Bool) -> Bool { schrift >= (niedrig ? .xLarge : .xxxLarge) }

    /// Höhe des Fotos ab dem oberen Bildschirmrand, wenn die Seite rollt: so viel, dass die ganze Frage auf den ersten Blick passt.
    nonisolated static func rollHoehe(_ ganz: CGFloat, niedrig: Bool, gross: Bool) -> CGFloat {
        if gross { return ganz * (niedrig ? 0.24 : 0.34) }
        return ganz * (niedrig ? 0.38 : 0.45)
    }

    var body: some View {
        GeometryReader { geo in
            let uhr: CGFloat = geo.safeAreaInsets.top
            let ganz: CGFloat = geo.size.height + uhr + geo.safeAreaInsets.bottom
            let niedrig = FotoMass.niedrig(ganz)
            if Self.rollt(schrift, niedrig: niedrig) {
                rollend(uhr, hoehe: Self.rollHoehe(ganz, niedrig: niedrig, gross: gross), niedrig: niedrig)
            } else {
                fest(uhr, niedrig: niedrig)
            }
        }
        .grund()
        .task(id: letztes?.datum) { await laden() }
    }

    // MARK: Aufbau

    /// Die weiße Fläche nimmt sich, was sie braucht; das Foto bekommt den Rest.
    private func fest(_ uhr: CGFloat, niedrig: Bool) -> some View {
        VStack(spacing: 0) {
            vergleich(uhr).frame(maxWidth: .infinity, maxHeight: .infinity)
            StartBlatt(niedrig: niedrig, rest: rest, pruefen: pruefen, beispiel: beispiel)
                .startFlaeche()
                .layoutPriority(1)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea(edges: .top)
        .uhr(.hell)
    }

    private func rollend(_ uhr: CGFloat, hoehe: CGFloat, niedrig: Bool) -> some View {
        let uhrImFoto: Bool = fotoEnde - StartBlatt.rundung > uhr + 8
        return ZStack(alignment: .top) {
            ScrollView {
                VStack(spacing: 0) {
                    vergleich(uhr)
                        .frame(height: hoehe)
                        .background { UnterkanteMesser(unterkante: $fotoEnde) }
                    rollText(niedrig)
                        .background { UnterkanteMesser(unterkante: $ende) }
                        .startFlaeche()
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .fuss(unten: 16, ende: ende) { rollFuss }
            .ignoresSafeArea(edges: .top)
            // Fester Grund hinter der Uhr, sobald dort kein Foto mehr liegt.
            Farbe.grund.frame(height: uhr).offset(y: -uhr).opacity(uhrImFoto ? 0 : 1).allowsHitTesting(false)
        }
        .uhr(uhrImFoto ? .hell : .eigen)
    }

    /// Bei sehr großer Schrift stehen die Aussagen hier statt im Foto, und der Datenschutzsatz direkt unter der Frage: Im Fuß nähme er zu viel Platz.
    private func rollText(_ niedrig: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            StartFrage(niedrig: niedrig)
            if gross {
                StartPrivat(mittig: false).padding(.top, 10)
                worte.padding(.top, 20)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .padding(.bottom, 16)
    }

    private var rollFuss: some View {
        VStack(spacing: 4) {
            StartKnoepfe(rest: rest, pruefen: pruefen, beispiel: beispiel)
            if !gross { StartPrivat() }
        }
    }

    private var marken: (links: String, rechts: String) {
        stand.eigen ? (links: T("ergebnis.vorher"), rechts: T("ergebnis.nachher")) : (links: T("streifen.original"), rechts: T("streifen.mitte"))
    }

    /// Nur, was mehr sagt als „Vorher“ und „Nachher“.
    private var paare: [(seite: String, satz: String)] {
        let alle: [(seite: String, satz: String)] = [(seite: marken.links, satz: stand.links), (seite: marken.rechts, satz: stand.rechts)]
        return alle.filter { $0.seite != $0.satz }
    }

    private var worte: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(paare, id: \.seite) { paar in
                VStack(alignment: .leading, spacing: 1) {
                    Text(paar.seite).schrift(.neben).foregroundStyle(Farbe.leise)
                    Text(paar.satz).schrift(.textStark).foregroundStyle(Farbe.tinte)
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(paar.seite): \(paar.satz)")
            }
        }
    }

    // MARK: Vergleich

    /// Die Aussagen im Foto werden mit dem Vergleich vorgelesen; bei sehr großer Schrift stehen sie als Text darunter.
    private var vergleichsName: String {
        let name: String = T(stand.eigen ? "start.vergleich.eigen" : "start.vergleich")
        guard !gross else { return name }
        let saetze: [String] = paare.map { "\($0.seite): \($0.satz)" }
        return ([name] + saetze).joined(separator: ". ")
    }

    private func titelbild(_ uhr: CGFloat) -> Titelbild {
        Titelbild(links: gross ? nil : stand.links, rechts: gross ? nil : stand.rechts, uhr: uhr, verdeckt: StartBlatt.rundung)
    }

    /// Ohne Linie am Horizont: Hier sah sie aus wie ein Bildfehler. Im Befund bleibt sie.
    @ViewBuilder
    private func vergleich(_ uhr: CGFloat) -> some View {
        if let vorher = stand.vorher, let nachher = stand.nachher {
            VergleichFoto(original: vorher, vorschlag: nachher, kante: $kante,
                          marken: marken, fuellt: true, lage: stand.eigen ? 0.3 : 0, titelbild: titelbild(uhr), schieber: true,
                          vergleichsName: vergleichsName)
                .overlay(alignment: .topLeading) {
                    if !stand.eigen {
                        FotoMarke(text: T("archiv.beispiel"), hell: true)
                            .padding(.leading, Titelbild.rand)
                            .padding(.top, uhr + 4)
                            .allowsHitTesting(false)
                    }
                }
                .accessibilityIdentifier("startVergleich")
        } else {
            Farbe.rahmen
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

/// Inhalt der weißen Fläche: Frage, Knopf, Beispiel und mit Luft darunter der Datenschutzsatz.
struct StartBlatt: View {
    let niedrig: Bool
    var rest: Int?
    let pruefen: () -> Void
    let beispiel: () -> Void

    /// Radius der oberen Ecken; genau so weit liegt die Fläche über dem Foto.
    static let rundung: CGFloat = 28

    var body: some View {
        VStack(spacing: 0) {
            StartFrage(niedrig: niedrig)
            StartKnoepfe(rest: rest, pruefen: pruefen, beispiel: beispiel)
                .padding(.top, niedrig ? 14 : 20)
            StartPrivat().padding(.top, niedrig ? 4 : 8)
        }
        .padding(.horizontal, 20)
        .padding(.top, niedrig ? 18 : 24)
        // Abstand zur Menüleiste.
        .padding(.bottom, niedrig ? 22 : 28)
    }
}

struct StartFrage: View {
    let niedrig: Bool

    var body: some View {
        Text(T("start.frage"))
            .schrift(niedrig ? .befund : .reiter)
            .tracking(-0.5)
            .foregroundStyle(Farbe.tinte)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

struct StartKnoepfe: View {
    var rest: Int?
    let pruefen: () -> Void
    let beispiel: () -> Void
    @Environment(\.dynamicTypeSize) private var schrift

    var body: some View {
        VStack(spacing: 6) {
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
            Verweis(titel: T(schrift.isAccessibilitySize ? "start.beispiel.kurz" : "start.beispiel"), stark: true, aktion: beispiel)
        }
    }
}

struct StartPrivat: View {
    var mittig = true

    var body: some View {
        Text(T("start.privat"))
            .schrift(.neben)
            .foregroundStyle(Farbe.leise)
            .multilineTextAlignment(mittig ? .center : .leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: mittig ? .center : .leading)
    }
}

private extension View {
    /// Weiße (dunkel: fast schwarze) Fläche mit runden oberen Ecken, die das Foto darüber überlappt.
    func startFlaeche() -> some View {
        frame(maxWidth: .infinity)
            .background(Farbe.grund, in: UnevenRoundedRectangle(topLeadingRadius: StartBlatt.rundung, topTrailingRadius: StartBlatt.rundung, style: .continuous))
            .padding(.top, -StartBlatt.rundung)
    }
}
