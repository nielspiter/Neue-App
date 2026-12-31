import SwiftUI
import PhotoCore

/// Lage der fünf Stufen auf dem Start (`LookVariant.bold`): vier schmale und die gewählte breite, von links nach rechts sanft höher.
/// Reine Rechnung, damit sie getestet werden kann.
struct StufenMass: Equatable {
    static let anzahl = 5
    static let luecke: CGFloat = 3
    /// Platz unter den Stufen für den Balken der gewählten.
    static let boden: CGFloat = 8
    static let griff: CGFloat = 52

    let groesse: CGSize
    let gewaehlt: Int
    /// So viel höher als die vorige ist jede Stufe.
    let anstieg: CGFloat

    var schmal: CGFloat { (groesse.width * 0.11).rounded() }
    var breit: CGFloat { max(schmal, groesse.width - CGFloat(Self.anzahl - 1) * schritt) }
    /// Von einer schmalen Stufe zur nächsten; so weit zieht der Finger für eine Stufe.
    var schritt: CGFloat { schmal + Self.luecke }

    func feld(_ i: Int) -> CGRect {
        let davor: CGFloat = i > gewaehlt ? breit - schmal : 0
        let x: CGFloat = CGFloat(i) * schritt + davor
        let y: CGFloat = CGFloat(Self.anzahl - 1 - i) * anstieg
        let hoehe: CGFloat = max(1, groesse.height - Self.boden - y)
        return CGRect(x: x, y: y, width: i == gewaehlt ? breit : schmal, height: hoehe)
    }

    /// Der Griff sitzt an der linken Kante der gewählten Stufe, bei der ersten ganz im Bild.
    var griffMitte: CGPoint {
        let kante: CGFloat = feld(gewaehlt).minX - Self.luecke / 2
        let x: CGFloat = max(Self.griff / 2 + 8, kante)
        return CGPoint(x: x, y: (groesse.height - Self.boden) * 0.7)
    }

    /// Welche Stufe an dieser Stelle steht.
    func stufe(bei x: CGFloat) -> Int {
        for i in 0..<Self.anzahl where x < feld(i).maxX + Self.luecke / 2 { return i }
        return Self.anzahl - 1
    }

    /// Welche Stufe nach dem Ziehen gewählt ist.
    func gezogen(von: Int, weg: CGFloat) -> Int {
        let stufen = Int((weg / max(1, schritt)).rounded())
        return min(Self.anzahl - 1, max(0, von + stufen))
    }
}

/// Neue Gestaltung des Starts (`LookVariant.bold`): eine Frage, darunter das Foto in fünf Stufen vom Original bis zum gerichteten Foto,
/// mit dem Griff, einem Tipp oder VoiceOver wählbar. Zuerst mit dem Beispielfoto; wer schon etwas gerichtet hat, sieht sein letztes Foto.
struct StufenStart: View {
    /// Letztes gerichtetes Foto, sonst nil.
    var letztes: Abzug?
    /// Gratis-Fotos dieser Woche; nil = nicht nennen.
    var rest: Int?
    let pruefen: () -> Void
    let beispiel: () -> Void

    @Environment(\.dynamicTypeSize) private var schrift
    @Environment(\.accessibilityReduceMotion) private var ruhig
    @State private var stand = Stand.anfang
    @State private var gewaehlt = StufenMass.anzahl - 1
    /// Wo der Finger ansetzte und welche Stufe da gewählt war.
    @State private var zug: Zug?
    @State private var ende: CGFloat = 0

    private struct Zug { var ort: CGPoint, von: Int }

    /// Fünf Fassungen, 1 = Original, 5 = gerichtet; nil, solange eine noch gerechnet wird.
    struct Stand: Sendable {
        var bilder: [UIImage?]
        var fehler: [BefundArt]
        /// Nur beim Beispiel; vom eigenen Foto ist nicht gespeichert, wie genau es gerade wurde.
        var befunde: [Befund]
        var korrektur: Korrektur
        var horizont: Horizont?

        /// Original und Ergebnis des Beispiels liegen fertig in der App und stehen sofort da.
        static let anfang: Stand = {
            let paar = Bildwerk.fertigesPaar(AppRecipe.beispielFoto)
            let befunde = [Befund(art: .horizont, wert: 2.5), Befund(art: .dunkel, wert: 2)]
            return Stand(bilder: [paar?.vorher, nil, nil, nil, paar?.nachher], fehler: befunde.map(\.art), befunde: befunde,
                         korrektur: Korrektur.vorschlag(fuer: befunde, mitFarbe: false), horizont: nil)
        }()
        /// Das fertig gerechnete Beispiel, damit die Stufen beim nächsten Öffnen gleich da sind.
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
                        treppe(niedrig).frame(height: ganz * 0.34)
                        worte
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
                        treppe(niedrig).frame(maxHeight: geo.size.width * 1.2)
                        worte
                    }
                    .frame(maxHeight: .infinity, alignment: .top)
                    VStack(spacing: niedrig ? 0 : 4) {
                        knoepfe
                        privat
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, niedrig ? 10 : 16)
                    .padding(.bottom, niedrig ? 10 : 16)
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

    /// Unter der ersten Stufe, was am Original nicht stimmt; unter der letzten, was danach anders ist.
    private var worte: some View {
        let anordnung = gross ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10)) : AnyLayout(HStackLayout(alignment: .top, spacing: 16))
        return anordnung {
            VStack(alignment: .leading, spacing: 1) {
                Text(T("streifen.original")).schrift(.neben).foregroundStyle(Farbe.leise)
                if !stand.fehler.isEmpty {
                    Text(BefundText.satz(stand.fehler)).schrift(.nebenStark).foregroundStyle(gewaehlt == 0 ? Farbe.akzent : Farbe.tinte)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Text(ergebnis)
                .schrift(.nebenStark)
                .foregroundStyle(gewaehlt == StufenMass.anzahl - 1 ? Farbe.akzent : Farbe.tinte)
                .multilineTextAlignment(gross ? .leading : .trailing)
                .frame(maxWidth: .infinity, alignment: gross ? .leading : .trailing)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.horizontal, 20)
        .padding(.top, 4)
        .accessibilityHidden(true) // steht schon in der Beschreibung der Stufen
    }

    private var ergebnis: String {
        stand.befunde.isEmpty ? T("ergebnis.nachher") : BefundText.ergebnisSatz(stand.befunde, korrektur: stand.korrektur)
    }

    private var knoepfe: some View {
        VStack(spacing: 0) {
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

    // MARK: Stufen

    private func treppe(_ niedrig: Bool) -> some View {
        GeometryReader { geo in
            let mass = StufenMass(groesse: geo.size, gewaehlt: gewaehlt, anstieg: niedrig ? 10 : 14)
            ZStack(alignment: .topLeading) {
                ForEach(0..<StufenMass.anzahl, id: \.self) { stufe($0, mass) }
                linie(mass)
                Capsule().fill(Farbe.akzent)
                    .frame(width: mass.feld(gewaehlt).width, height: 4)
                    .offset(x: mass.feld(gewaehlt).minX, y: geo.size.height - 4)
                griff.position(mass.griffMitte)
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
            .contentShape(Rectangle())
            .onTapGesture(coordinateSpace: .local) { waehle(mass.stufe(bei: $0.x)) }
            .simultaneousGesture(DragGesture(minimumDistance: 8).onChanged { ziehen($0, mass) })
        }
        .accessibilityElement()
        .accessibilityLabel(T("start.bild", BefundText.satz(stand.fehler)))
        .accessibilityValue(T("start.stufe", gewaehlt + 1, StufenMass.anzahl))
        .accessibilityAdjustableAction { richtung in
            switch richtung {
            case .increment: waehle(gewaehlt + 1)
            case .decrement: waehle(gewaehlt - 1)
            @unknown default: break
            }
        }
        .accessibilityIdentifier("startStufen")
    }

    /// Das ganze Foto liegt hinter allen Stufen an derselben Stelle; jede zeigt davon ihren Ausschnitt in ihrer Fassung.
    private func rahmen(_ bild: UIImage, _ mass: StufenMass) -> CGRect {
        var r = FotoMass.gefuellt(bild.size, in: mass.groesse)
        r.origin.y = (mass.groesse.height - r.height) * 0.35
        return r
    }

    private func stufe(_ i: Int, _ mass: StufenMass) -> some View {
        let feld = mass.feld(i)
        let links: CGFloat = i == 0 ? 0 : 10, rechts: CGFloat = i == StufenMass.anzahl - 1 ? 0 : 10
        return Farbe.feld
            .frame(width: feld.width, height: feld.height)
            .overlay(alignment: .topLeading) {
                if let bild = stand.bilder[i] {
                    let r = rahmen(bild, mass)
                    Image(uiImage: bild).resizable()
                        .frame(width: r.width, height: r.height)
                        .offset(x: r.minX - feld.minX, y: r.minY - feld.minY)
                }
            }
            .clipShape(UnevenRoundedRectangle(topLeadingRadius: links, topTrailingRadius: rechts, style: .continuous))
            .offset(x: feld.minX, y: feld.minY)
    }

    /// Der schiefe Horizont, nur im Original und nur beim Beispiel (vom eigenen Foto ist die Lage nicht gespeichert).
    @ViewBuilder
    private func linie(_ mass: StufenMass) -> some View {
        if let horizont = stand.horizont, let original = stand.bilder[0] {
            HorizontLinie(horizont: horizont, rahmen: rahmen(original, mass), von: 6, bis: mass.feld(0).maxX - 6, gerade: false)
                .stroke(Color.white, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                .shadow(color: .black.opacity(0.5), radius: 1.5)
                .allowsHitTesting(false)
        }
    }

    private var griff: some View {
        HStack(spacing: 5) {
            Image(systemName: "chevron.left")
            Image(systemName: "chevron.right")
        }
        .font(.system(size: 16, weight: .bold))
        .foregroundStyle(Farbe.dynamisch(0x006F91, 0x006F91)) // der Griff ist in Hell und Dunkel weiß
        .frame(width: StufenMass.griff, height: StufenMass.griff)
        .background(Color.white, in: Circle())
        .shadow(color: .black.opacity(0.3), radius: 5, y: 2)
    }

    private func ziehen(_ wert: DragGesture.Value, _ mass: StufenMass) {
        // Senkrechtes Wischen gehört dem Rollen der Seite.
        guard abs(wert.translation.width) > abs(wert.translation.height) else { return }
        if zug?.ort != wert.startLocation { zug = Zug(ort: wert.startLocation, von: gewaehlt) }
        waehle(mass.gezogen(von: zug?.von ?? gewaehlt, weg: wert.translation.width))
    }

    private func waehle(_ i: Int) {
        let neu = min(StufenMass.anzahl - 1, max(0, i))
        guard neu != gewaehlt else { return }
        Haptics.tick()
        withAnimation(ruhig ? nil : .easeOut(duration: 0.25)) { gewaehlt = neu }
    }

    // MARK: Fünf Fassungen

    private func laden() async {
        // Nur für Bildschirmfotos: `-shotStartStufe 0` bis `4`.
        if let feste = UserDefaults.standard.string(forKey: "shotStartStufe").flatMap({ Int($0) }), (0..<StufenMass.anzahl).contains(feste) { gewaehlt = feste }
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
        let neu = await Task.detached(priority: .userInitiated) { () -> (stand: Stand, eigen: Bool) in
            if let eigenes, let bild = Bildwerk.bild(aus: eigenes.daten) {
                let arten: [BefundArt] = eigenes.arten.filter { !$0.istFarbe && $0 != .unscharf }
                let k = eigenes.korrektur.ohneAusschnitt
                return (Stand(bilder: Bildwerk.streifen(k, von: bild), fehler: arten, befunde: [],
                              korrektur: k, horizont: nil), true)
            }
            let bild = Bildwerk.beispiel(AppRecipe.beispielFoto)
            let messung = Bildwerk.labor.messen(bild)
            let befunde: [Befund] = BefundRegeln.befunde(aus: messung).filter { !$0.art.istFarbe }
            let k = Korrektur.vorschlag(fuer: befunde, mitFarbe: false)
            return (Stand(bilder: Bildwerk.streifen(k, von: bild), fehler: befunde.map(\.art), befunde: befunde, korrektur: k, horizont: messung.horizont), false)
        }.value
        guard !Task.isCancelled, neu.stand.bilder.count == StufenMass.anzahl else { return }
        if !neu.eigen { Stand.beispiel = neu.stand }
        withAnimation(ruhig ? nil : .easeOut(duration: 0.2)) { stand = neu.stand }
        Bildwerk.fotoBereit()
    }
}
