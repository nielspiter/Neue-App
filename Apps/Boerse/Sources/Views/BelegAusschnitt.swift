import SwiftUI
import UIKit

/// Lage der Seite und des Markers in einem kleinen Fenster (Punkte, Ursprung oben links). Rein, damit sie sich prüfen lässt.
struct Ausschnittlage: Equatable {
    var seite: CGRect
    var marker: CGRect?
    /// Weitere markierte Zeilen, wenn ein Wert eine Summe ist.
    var weitere: [CGRect] = []
    /// Von hier bis dort ist die Seite zu sehen: Zeilen, die der Rand des Fensters durchschneiden würde, bleiben ganz weg.
    var oben: CGFloat = 0
    var unten: CGFloat = 0

    /// Alle Marker von oben nach unten.
    var alleMarker: [CGRect] { ((marker.map { [$0] } ?? []) + weitere).sorted { $0.minY < $1.minY } }

    /// Was über, zwischen und unter den Markern liegt; ohne Marker nichts.
    func ringsum(hoehe: CGFloat) -> [ClosedRange<CGFloat>] {
        guard !alleMarker.isEmpty else { return [] }
        var frei: [ClosedRange<CGFloat>] = [], beginn: CGFloat = 0
        for m in alleMarker {
            if m.minY > beginn { frei.append(beginn...m.minY) }
            beginn = max(beginn, m.maxY)
        }
        if beginn < hoehe { frei.append(beginn...hoehe) }
        return frei
    }

    /// `text`: der Bereich der gelesenen Zeilen, `zeile`: die gewählte Zeile, `weitere`: die übrigen Zeilen einer Summe, `alle`: jede Zeile der
    /// Seite, alles in Pixeln der Seite. Die Seite füllt immer die Breite; die gewählte Zeile liegt in der Mitte, soweit der Rand das zulässt.
    /// Der Text beginnt und endet, wo auch die Zeilen des Blatts darunter beginnen und enden, damit beide Spalten fluchten; nur wenn die Zeile
    /// dadurch zu hoch würde oder der Seite der Rand fehlt, liegt er mittig.
    /// `mitte`: ohne gewählte Zeile die Stelle, um die es geht (kein Marker). `mindestens`: so hoch muss eine Zeile werden, damit man sie bei
    /// größter Schrift lesen kann. `bisRand`: Der Marker läuft bis an den rechten Rand, wo das Band anschließt.
    static func rechne(seite groesse: CGSize, text: CGRect, zeile: CGRect?, weitere: [CGRect] = [], alle: [CGRect] = [], fenster: CGSize,
                       mitte: CGRect? = nil, mindestens: CGFloat = 0, bisRand: Bool = false) -> Ausschnittlage {
        guard groesse.width > 0, groesse.height > 0 else { return Ausschnittlage(seite: .zero, marker: nil) }
        let ganz = fenster.width / groesse.width
        var faktor = max(ganz, fenster.width / max(text.width * 1.08, groesse.width * 0.4))
        let ziel = zeile ?? mitte
        // Eine sehr kurze Zeile darf nicht riesig werden.
        if let ziel, ziel.height > 0 { faktor = max(ganz, min(faktor, 24 / ziel.height)) }
        let buendig = mindestens > 0 ? nil : fluchtend(groesse, text: text, zeile: ziel, breite: fenster.width)
        if let buendig { faktor = buendig.faktor }
        let hoehen = alle.map(\.height).sorted()
        if mindestens > 0, let ueblich = ziel?.height ?? (hoehen.isEmpty ? nil : hoehen[hoehen.count / 2]), ueblich > 0 {
            faktor = max(faktor, mindestens / ueblich)
        }
        let breite = groesse.width * faktor, hoehe = groesse.height * faktor
        var x = buendig?.x ?? min(0, max(fenster.width - breite, fenster.width / 2 - text.midX * faktor))
        // Stark vergrößert passt die Zeile nicht mehr ganz hinein: Dann zählt ihr rechtes Ende, dort steht der Wert.
        if mindestens > 0, let ziel, ziel.width * faktor > fenster.width - 16 {
            x = min(0, max(fenster.width - breite, fenster.width - 10 - ziel.maxX * faktor))
        }
        // Eine Summe steht ganz im Fenster, wenn ihre Zeilen hineinpassen.
        let gruppe = weitere.reduce(ziel ?? text) { $0.union($1) }
        let punkt = (gruppe.height * faktor <= fenster.height - 24 ? gruppe : ziel ?? text).midY * faktor
        let y = hoehe <= fenster.height ? (fenster.height - hoehe) / 2 : min(0, max(fenster.height - hoehe, fenster.height / 2 - punkt))
        func strich(_ z: CGRect) -> CGRect? {
            var r = CGRect(x: x + z.minX * faktor, y: y + z.minY * faktor, width: z.width * faktor, height: z.height * faktor)
                .insetBy(dx: -Markerlage.zeile.width, dy: -Markerlage.zeile.height)
            // Die schräge Kante liegt dann außerhalb des Fensters.
            if bisRand { r.size.width = fenster.width + 12 - r.minX }
            let s = r.intersection(CGRect(x: 2, y: 0, width: fenster.width - 4 + (bisRand ? 14 : 0), height: fenster.height))
            return s.isNull || s.height < 4 ? nil : s
        }
        let marker = zeile.flatMap(strich)
        // Von einer Zeile außerhalb des Fensters gibt es nichts zu zeigen.
        let dazu = weitere.compactMap(strich).filter { $0.minY > 0 && $0.maxY < fenster.height }
        var oben: CGFloat = 0, unten = fenster.height
        let luft: CGFloat = 4
        for r in alle {
            let anfang = y + r.minY * faktor, ende = y + r.maxY * faktor
            // Auch eine Zeile, die fast am Rand klebt, bleibt weg: Oben und unten ist immer etwas Luft.
            if anfang < luft, ende > 1 { oben = max(oben, ende + 1) }
            if anfang < fenster.height - 1, ende > fenster.height - luft { unten = min(unten, anfang - 1) }
        }
        if let marker {
            oben = min(oben, marker.minY)
            unten = max(unten, marker.maxY)
        }
        return Ausschnittlage(seite: CGRect(x: x, y: y, width: breite, height: hoehe), marker: marker, weitere: dazu, oben: oben, unten: max(oben, unten))
    }
}

extension Ausschnittlage {
    /// So stark liegt der Grund (hell: Weiß) über den Zeilen neben der markierten: Ihre Schrift bleibt auch auf dem Bildschirm, wo dünne Striche heller
    /// ausfallen, mit über 4,5 : 1 gut lesbar.
    static let schleier = 0.25

    /// Dieselbe Lage in einem Fenster, das nur so hoch ist wie die ganz sichtbaren Zeilen: über der ersten und unter der letzten gleich viel
    /// Rand, nie ein leerer Streifen. `alle`: jede Zeile der Seite in ihren Pixeln, `hoehe`: höchstens so hoch.
    func gestutzt(alle: [CGRect], bild: CGSize, hoehe: CGFloat, luft: CGFloat = 12) -> (lage: Ausschnittlage, hoehe: CGFloat) {
        guard bild.width > 0, seite.width > 0 else { return (self, hoehe) }
        let faktor = seite.width / bild.width
        let ganz = alle.map { (oben: seite.minY + $0.minY * faktor, unten: seite.minY + $0.maxY * faktor) }.filter { $0.oben >= oben - 0.5 && $0.unten <= unten + 0.5 }
        let erste = ganz.map(\.oben).min() ?? alleMarker.map(\.minY).min(), letzte = ganz.map(\.unten).max() ?? alleMarker.map(\.maxY).max()
        guard let erste, let letzte, letzte > erste else { return (self, hoehe) }
        let neu = min(hoehe, letzte - erste + 2 * luft), versatz = (neu - (letzte - erste)) / 2 - erste
        var lage = self
        lage.seite.origin.y += versatz
        lage.marker?.origin.y += versatz
        for i in lage.weitere.indices { lage.weitere[i].origin.y += versatz }
        // Ein Hauch über die Schrift hinaus, damit Unterlängen und Marker ganz sind.
        lage.oben = max(0, erste + versatz - 4)
        lage.unten = min(neu, letzte + versatz + 4)
        return (lage, neu)
    }

    /// Maßstab und linker Rand der Seite, bei denen der Text links und rechts genau so weit vom Rand steht wie im Blatt; `nil`, wenn das nicht geht.
    static func fluchtend(_ seite: CGSize, text: CGRect, zeile: CGRect?, breite: CGFloat) -> (faktor: CGFloat, x: CGFloat)? {
        guard text.width > 0 else { return nil }
        let innen = Prueflage.textrand, faktor = (breite - 2 * innen) / text.width
        let x = innen - text.minX * faktor
        guard faktor > 0, x <= 0, x + seite.width * faktor >= breite, (zeile?.height ?? 0) * faktor <= Markerlage.hoehe else { return nil }
        return (faktor, x)
    }
}

/// Maße des Bands, das auf der Prüfseite vom Beleg zum Feld läuft: Beide Blätter lassen rechts Platz, das Band liegt ganz außen.
enum Prueflage {
    /// Auf sehr schmalen iPhones etwas weniger, damit Beschriftung und Wert nebeneinander passen.
    static var platz: CGFloat { Geraet.breite < 370 ? 24 : 32 }
    static let breite: CGFloat = 14
    static let aussen: CGFloat = 16, innen: CGFloat = 6
    /// Vom Rand eines Blatts bis zum Text, im Beleg und im Blatt darunter gleich.
    static let textrand: CGFloat = 17

    /// Die senkrechte Strecke des Bands neben dem Blatt. Bei größter Schrift brauchen die Blätter die ganze Breite: Dann läuft es schmaler im
    /// Seitenrand.
    static func strecke(rand: CGFloat, gross: Bool) -> (innen: CGFloat, aussen: CGFloat) {
        gross ? (rand + 4, rand + 16) : (rand + platz - breite, rand + platz)
    }
}

/// Oberer Teil des Bands: vom Rand des Belegs nach rechts und außen hinunter bis zum Ende des Belegs. Mehrere markierte Zeilen verlassen das
/// Papier als eine Fläche von der ersten bis zur letzten.
struct BandAbgang: Shape {
    /// Oberste markierte Zeile, im Fenster gemessen; `weitere` münden in dasselbe Band.
    var zeile: CGRect
    var weitere: [CGRect]
    /// Rechter Rand des Fensters und unteres Ende.
    let rand: CGFloat
    let ende: CGFloat
    var gross = false

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(zeile.origin.y, zeile.size.height) }
        set {
            zeile.origin.y = newValue.first
            zeile.size.height = newValue.second
        }
    }

    func path(in rect: CGRect) -> Path {
        let (innen, aussen) = Prueflage.strecke(rand: rand, gross: gross), start = rand - 1
        let unten = weitere.map(\.maxY).reduce(zeile.maxY, max)
        var p = Path()
        p.move(to: CGPoint(x: start, y: zeile.minY))
        p.addArc(tangent1End: CGPoint(x: aussen, y: zeile.minY), tangent2End: CGPoint(x: aussen, y: ende), radius: Prueflage.aussen)
        p.addLine(to: CGPoint(x: aussen, y: ende))
        p.addLine(to: CGPoint(x: innen, y: ende))
        p.addArc(tangent1End: CGPoint(x: innen, y: unten), tangent2End: CGPoint(x: start, y: unten), radius: Prueflage.innen)
        p.addLine(to: CGPoint(x: start, y: unten))
        p.closeSubpath()
        return p
    }
}

/// Unterer Teil: außen herunter und in die markierte Zeile des Blatts. Er beginnt etwas über dem Blatt und überdeckt sich dort mit dem
/// oberen Teil; rollt das Blatt, verschwindet er unter dem Beleg. So ist nie eine Naht zu sehen.
struct BandAnkunft: Shape {
    /// Der Marker hinter der Zeile, im Blatt gemessen.
    var zeile: CGRect
    /// Rechter Rand des Blatts.
    let rand: CGFloat
    var gross = false

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(zeile.origin.y, zeile.size.height) }
        set {
            zeile.origin.y = newValue.first
            zeile.size.height = newValue.second
        }
    }

    func path(in rect: CGRect) -> Path {
        let (innen, aussen) = Prueflage.strecke(rand: rand, gross: gross), oben: CGFloat = -10
        var p = Path()
        p.move(to: CGPoint(x: innen, y: oben))
        p.addLine(to: CGPoint(x: aussen, y: oben))
        p.addArc(tangent1End: CGPoint(x: aussen, y: zeile.maxY), tangent2End: CGPoint(x: zeile.minX, y: zeile.maxY), radius: Prueflage.aussen)
        p.addLine(to: CGPoint(x: zeile.minX, y: zeile.maxY))
        p.addLine(to: CGPoint(x: zeile.minX + zeile.height * Markerstrich.neigung, y: zeile.minY))
        p.addArc(tangent1End: CGPoint(x: innen, y: zeile.minY), tangent2End: CGPoint(x: innen, y: oben), radius: Prueflage.innen)
        p.closeSubpath()
        return p
    }
}

/// Der eigene Beleg über der Prüfung: ein Ausschnitt der Seite, der Marker auf der Zeile, aus der das gewählte Feld gelesen wurde. Kennt der
/// Leser die Zeile nicht, bleibt der Ausschnitt ohne Marker. Ein Tipp zeigt den ganzen Beleg.
/// Datenschutz: Gezeigt wird das Bild, das beim Prüfen ohnehin im Speicher liegt. Es wird nicht gespeichert und nicht übertragen.
struct BelegAusschnitt: View {
    let entwurf: Entwurf
    let feld: PruefFeld
    /// Höchstens so hoch; sonst so hoch wie die Zeilen, die ganz hineinpassen.
    var hoehe: CGFloat = 95
    /// Das Band zum Feld; ohne steht nur der Marker auf dem Beleg.
    var mitBand = false
    /// Größte Schrift: volle Breite und so vergrößert, dass der Text auf dem Bild mindestens 17 Punkt hoch ist.
    var gross = false
    @State private var ganz = false
    /// Gemessene Breite; bis dahin die, die sich aus dem iPhone ergibt.
    @State private var gemessen: CGFloat?
    @Environment(\.accessibilityReduceMotion) private var ruhig
    @Environment(\.colorScheme) private var schema

    private var breite: CGFloat { gemessen ?? Geraet.breite - 2 * stil.rand - (gross ? 0 : Prueflage.platz) }

    var body: some View {
        let band = entwurf.bandStellen(feld)
        let stellen = band.isEmpty ? entwurf.belegStellen(feld) : band
        // Steht das Gesuchte nirgends auf dem Beleg, zeigt der Ausschnitt die Summe, die es erklären müsste, sonst die Gegend des Betrags.
        let gesucht = stellen.first ?? entwurf.beschrifteteZeile(feld) ?? entwurf.summenStelle(feld) ?? entwurf.belegStelle(.betrag)
        let nummer = gesucht?.seite ?? entwurf.belegStelle(.betrag)?.seite ?? entwurf.zeilen.first?.seite ?? 0
        if entwurf.seiten.indices.contains(nummer) {
            Button { ganz = true } label: { fenster(nummer, stellen: stellen.filter { $0.seite == nummer }, gesucht: gesucht) }
                .buttonStyle(.plain)
                .accessibilityLabel(vorgelesen(stellen))
                .accessibilityHint(T("receipt.open"))
                .accessibilityIdentifier("belegausschnitt")
                .task {
                    // Nur für ein Bildschirmfoto: `-shotOpen pruefen-ganz` tippt den Ausschnitt an.
                    guard Foto.an, UserDefaults.standard.string(forKey: "shotOpen") == "pruefen-ganz" else { return }
                    try? await Task.sleep(nanoseconds: 700_000_000)
                    ganz = true
                }
                .sheet(isPresented: $ganz) { GanzerBeleg(seiten: entwurf.seiten, zeilen: entwurf.zeilen, start: nummer, marken: stellen) }
        }
    }

    private func vorgelesen(_ stellen: [DokumentLeser.GeleseneZeile]) -> String {
        if stellen.isEmpty, entwurf.istLeer(feld), entwurf.offenePruefung.contains(feld) { return entwurf.titel(feld) + ": " + T("open.unread") }
        return stellen.isEmpty ? T("receipt.title") : T("confirm.original") + " " + stellen.map(\.text).joined(separator: ", ")
    }

    private func fenster(_ nummer: Int, stellen: [DokumentLeser.GeleseneZeile], gesucht: DokumentLeser.GeleseneZeile?) -> some View {
        let bild = entwurf.seiten[nummer]
        func pixel(_ r: CGRect) -> CGRect { DokumentLeser.pixelRahmen(r, bildgroesse: bild.size) }
        let text = pixel(entwurf.belegBereich(seite: nummer))
        let alle = entwurf.zeilen.filter { $0.seite == nummer }.map { pixel($0.rahmen) }
        let zeilen = stellen.map { pixel($0.rahmen) }
        let voll = Ausschnittlage.rechne(seite: bild.size, text: text, zeile: zeilen.first, weitere: Array(zeilen.dropFirst()), alle: alle,
                                         fenster: CGSize(width: breite, height: hoehe), mitte: gesucht.map { pixel($0.rahmen) }, mindestens: gross ? 20.5 : 0, bisRand: mitBand)
        let passend = voll.gestutzt(alle: alle, bild: bild.size, hoehe: hoehe)
        let groesse = CGSize(width: breite, height: passend.hoehe)
        return ZStack(alignment: .topLeading) {
            if mitBand, let erste = passend.lage.alleMarker.first {
                BandAbgang(zeile: erste, weitere: Array(passend.lage.alleMarker.dropFirst()), rand: groesse.width, ende: groesse.height + 12, gross: gross)
                    .fill(stil.markeBand)
            }
            papier(bild, lage: passend.lage, groesse: groesse)
            if mitBand {
                // Wo das Band das Papier verlässt, bleibt der Rahmen weg.
                ForEach(Array(passend.lage.alleMarker.enumerated()), id: \.offset) { _, m in
                    Rectangle().fill(stil.markeBand).frame(width: 1.5, height: m.height).offset(x: groesse.width - 1.5, y: m.minY)
                }
            }
        }
        .frame(maxWidth: .infinity, minHeight: groesse.height, maxHeight: groesse.height, alignment: .topLeading)
        // Nur der Wechsel des Felds bewegt sich.
        .animation(ruhig ? nil : .easeInOut(duration: 0.3), value: feld)
        .background { GeometryReader { geo in Color.clear.onChange(of: geo.size.width, initial: true) { _, neu in if neu > 0 { gemessen = neu } } } }
        .contentShape(Rectangle())
    }

    @ViewBuilder
    private func seite(_ bild: UIImage, _ dunkel: Bool) -> some View {
        let seite = Image(uiImage: bild).resizable().interpolation(.high)
        if dunkel { seite.colorInvert() } else { seite }
    }

    private func papier(_ bild: UIImage, lage: Ausschnittlage, groesse: CGSize) -> some View {
        let dunkel = schema == .dark
        return ZStack(alignment: .topLeading) {
            seite(bild, dunkel)
                .frame(width: lage.seite.width, height: lage.seite.height)
                .offset(x: lage.seite.minX, y: lage.seite.minY)
            // Im Dunkeln helle Schrift auf gedämpftem Grund: Aus dem Schwarz des umgekehrten Papiers wird die Fläche des Ausschnitts.
            if dunkel { Rectangle().fill(stil.belegGrund).frame(width: groesse.width, height: groesse.height).blendMode(.lighten) }
            ForEach(Array(lage.alleMarker.enumerated()), id: \.offset) { _, m in
                // Wie ein echter Textmarker: Die Schrift auf dem Foto bleibt schwarz, im Dunkeln hell.
                Markerstrich().fill(stil.markeBand)
                    .frame(width: m.width, height: m.height)
                    .offset(x: m.minX, y: m.minY)
                    .blendMode(dunkel ? .lighten : .multiply)
            }
            // Die Zeilen ringsum treten etwas zurück, bleiben aber zum Vergleichen gut lesbar.
            ForEach(Array(lage.ringsum(hoehe: groesse.height).enumerated()), id: \.offset) { _, r in
                Rectangle().fill(stil.belegGrund.opacity(Ausschnittlage.schleier)).frame(width: groesse.width, height: r.upperBound - r.lowerBound).offset(y: r.lowerBound)
            }
        }
        .frame(width: groesse.width, height: groesse.height, alignment: .topLeading)
        .compositingGroup()
        .mask(alignment: .top) { Rectangle().frame(height: max(0, lage.unten - lage.oben)).offset(y: lage.oben) }
        .background(stil.belegGrund)
        .clipShape(RoundedRectangle(cornerRadius: stil.radiusPapier, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: stil.radiusPapier, style: .continuous).strokeBorder(stil.papierRand, lineWidth: 1))
    }
}

/// Der ganze Beleg aus dem Arbeitsspeicher; doppelt tippen oder ziehen vergrößert.
struct GanzerBeleg: View {
    let seiten: [UIImage]
    let zeilen: [DokumentLeser.GeleseneZeile]
    let start: Int
    /// Die Zeilen, von denen man kommt: Dort liegt der Marker, und dorthin rollt die Seite beim Öffnen.
    var marken: [DokumentLeser.GeleseneZeile] = []
    @State private var zoom: CGFloat = 1
    @State private var gerollt = false
    @GestureState private var zug: CGFloat = 1
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var ruhig

    static func begrenzt(_ zoom: CGFloat) -> CGFloat { min(4, max(1, zoom)) }

    var body: some View {
        NavigationStack {
            GeometryReader { geo in
                ScrollViewReader { leser in
                    ScrollView([.vertical, .horizontal]) {
                        VStack(spacing: 12) {
                            ForEach(seiten.indices, id: \.self) { i in
                                seite(i, breite: max(1, geo.size.width - 24) * Self.begrenzt(zoom * zug)).id(i)
                            }
                        }
                        .padding(12)
                        .merktRollen($gerollt)
                    }
                    .coordinateSpace(name: Rollraum.name)
                    .deckenderKopf(gerollt)
                    .onAppear {
                        if !marken.isEmpty { leser.scrollTo(Self.marke, anchor: .center) } else if start > 0 { leser.scrollTo(start, anchor: .top) }
                    }
                }
                .gesture(MagnifyGesture().updating($zug) { wert, stand, _ in stand = wert.magnification }
                    .onEnded { zoom = Self.begrenzt(zoom * $0.magnification) })
                .onTapGesture(count: 2) { withAnimation(ruhig ? nil : .easeInOut(duration: 0.25)) { zoom = zoom > 1 ? 1 : 2.5 } }
            }
            .background(stil.grund.ignoresSafeArea())
            .navigationTitle(T("receipt.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { SchliessenKnopf { dismiss() } } }
        }
        .tint(stil.akzent)
    }

    private static let marke = "marke"

    private func seite(_ i: Int, breite: CGFloat) -> some View {
        let bild = seiten[i], hoehe = breite * bild.size.height / max(bild.size.width, 1)
        let hier = marken.filter { $0.seite == i }.map { DokumentLeser.pixelRahmen($0.rahmen, bildgroesse: CGSize(width: breite, height: hoehe)) }
        return Image(uiImage: bild).resizable()
            .frame(width: breite, height: hoehe)
            .overlay(alignment: .topLeading) {
                ForEach(Array(hier.enumerated()), id: \.offset) { _, r in
                    let m = r.insetBy(dx: -Markerlage.zeile.width, dy: -Markerlage.zeile.height)
                    Markerstrich().fill(Color(red: 0xDD / 255, green: 0xF0 / 255, blue: 0xF6 / 255))
                        .frame(width: m.width, height: m.height)
                        .offset(x: m.minX, y: m.minY)
                        .blendMode(.multiply)
                }
            }
            .overlay(alignment: .top) {
                // Nur ein Halt zum Hinrollen: `offset` verschöbe das Bild, nicht aber die Stelle, die iOS kennt.
                if let erste = hier.first {
                    VStack(spacing: 0) {
                        Color.clear.frame(width: 1, height: max(0, erste.minY))
                        Color.clear.frame(width: 1, height: max(1, erste.height)).id(Self.marke)
                    }
                    .accessibilityHidden(true)
                }
            }
            .compositingGroup()
            .overlay(Rectangle().strokeBorder(stil.papierRand, lineWidth: 1))
            .accessibilityElement()
            .accessibilityLabel(zeilen.filter { $0.seite == i }.map(\.text).joined(separator: ", "))
    }
}
