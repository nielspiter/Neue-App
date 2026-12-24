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

    /// `text`: der Bereich der gelesenen Zeilen, `zeile`: die gewählte Zeile, `weitere`: die übrigen Zeilen einer Summe, `alle`: jede Zeile der
    /// Seite, alles in Pixeln der Seite. Die Seite füllt immer die Breite; die gewählte Zeile liegt in der Mitte, soweit der Rand das zulässt.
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
        let hoehen = alle.map(\.height).sorted()
        if mindestens > 0, let ueblich = ziel?.height ?? (hoehen.isEmpty ? nil : hoehen[hoehen.count / 2]), ueblich > 0 {
            faktor = max(faktor, mindestens / ueblich)
        }
        let breite = groesse.width * faktor, hoehe = groesse.height * faktor
        var x = min(0, max(fenster.width - breite, fenster.width / 2 - text.midX * faktor))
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
        for r in alle {
            let anfang = y + r.minY * faktor, ende = y + r.maxY * faktor
            if anfang < 1, ende > 1 { oben = max(oben, ende + 1) }
            if anfang < fenster.height - 1, ende > fenster.height - 1 { unten = min(unten, anfang - 1) }
        }
        if let marker {
            oben = min(oben, marker.minY)
            unten = max(unten, marker.maxY)
        }
        return Ausschnittlage(seite: CGRect(x: x, y: y, width: breite, height: hoehe), marker: marker, weitere: dazu, oben: oben, unten: max(oben, unten))
    }
}

/// Maße des Bands, das auf der Prüfseite vom Beleg zum Feld läuft: Beide Blätter lassen rechts Platz, das Band liegt ganz außen.
enum Prueflage {
    /// Auf dem kleinen iPhone etwas schmaler, sonst bräche der Name des Wertpapiers auf drei Zeilen um.
    static var platz: CGFloat { Geraet.klein ? 24 : 32 }
    static let breite: CGFloat = 14
    static let aussen: CGFloat = 16, innen: CGFloat = 6
}

/// Oberer Teil des Bands: von jeder markierten Belegzeile nach rechts und außen hinunter bis zum Ende des Belegs.
struct BandAbgang: Shape {
    /// Oberste markierte Zeile, im Fenster gemessen; `weitere` münden in dasselbe Band.
    var zeile: CGRect
    var weitere: [CGRect]
    /// Rechter Rand des Fensters und unteres Ende.
    let rand: CGFloat
    let ende: CGFloat

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(zeile.origin.y, zeile.size.height) }
        set {
            zeile.origin.y = newValue.first
            zeile.size.height = newValue.second
        }
    }

    func path(in rect: CGRect) -> Path {
        let aussen = rand + Prueflage.platz, innen = aussen - Prueflage.breite, start = rand - 1
        var p = Path()
        p.move(to: CGPoint(x: start, y: zeile.minY))
        p.addArc(tangent1End: CGPoint(x: aussen, y: zeile.minY), tangent2End: CGPoint(x: aussen, y: ende), radius: Prueflage.aussen)
        p.addLine(to: CGPoint(x: aussen, y: ende))
        p.addLine(to: CGPoint(x: innen, y: ende))
        p.addArc(tangent1End: CGPoint(x: innen, y: zeile.maxY), tangent2End: CGPoint(x: start, y: zeile.maxY), radius: Prueflage.innen)
        p.addLine(to: CGPoint(x: start, y: zeile.maxY))
        p.closeSubpath()
        for r in weitere { p.addRect(CGRect(x: start, y: r.minY, width: innen + 1 - start, height: r.height)) }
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

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(zeile.origin.y, zeile.size.height) }
        set {
            zeile.origin.y = newValue.first
            zeile.size.height = newValue.second
        }
    }

    func path(in rect: CGRect) -> Path {
        let aussen = rand + Prueflage.platz, innen = aussen - Prueflage.breite, oben: CGFloat = -10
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
    var hoehe: CGFloat = 140
    /// Das Band zum Feld; ohne steht nur der Marker auf dem Beleg.
    var mitBand = false
    /// Größte Schrift: volle Breite und so vergrößert, dass der Text auf dem Bild mindestens 17 Punkt hoch ist.
    var gross = false
    @State private var ganz = false
    @Environment(\.accessibilityReduceMotion) private var ruhig

    var body: some View {
        let stellen = entwurf.belegStellen(feld)
        let gesucht = stellen.first ?? entwurf.beschrifteteZeile(feld)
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
                .sheet(isPresented: $ganz) { GanzerBeleg(seiten: entwurf.seiten, zeilen: entwurf.zeilen, start: nummer) }
        }
    }

    private func vorgelesen(_ stellen: [DokumentLeser.GeleseneZeile]) -> String {
        stellen.isEmpty ? T("receipt.title") : T("confirm.original") + " " + stellen.map(\.text).joined(separator: ", ")
    }

    private func fenster(_ nummer: Int, stellen: [DokumentLeser.GeleseneZeile], gesucht: DokumentLeser.GeleseneZeile?) -> some View {
        let bild = entwurf.seiten[nummer]
        func pixel(_ r: CGRect) -> CGRect { DokumentLeser.pixelRahmen(r, bildgroesse: bild.size) }
        let text = pixel(entwurf.belegBereich(seite: nummer))
        let alle = entwurf.zeilen.filter { $0.seite == nummer }.map { pixel($0.rahmen) }
        let zeilen = stellen.map { pixel($0.rahmen) }
        return GeometryReader { geo in
            let lage = Ausschnittlage.rechne(seite: bild.size, text: text, zeile: zeilen.first, weitere: Array(zeilen.dropFirst()), alle: alle, fenster: geo.size,
                                             mitte: gesucht.map { pixel($0.rahmen) }, mindestens: gross ? 20.5 : 0, bisRand: mitBand)
            ZStack(alignment: .topLeading) {
                if mitBand, let erste = lage.alleMarker.first {
                    BandAbgang(zeile: erste, weitere: Array(lage.alleMarker.dropFirst()), rand: geo.size.width, ende: geo.size.height + 12)
                        .fill(stil.markeBand)
                }
                papier(bild, lage: lage, groesse: geo.size)
            }
            .animation(ruhig ? nil : .easeInOut(duration: 0.3), value: lage)
        }
        .frame(height: hoehe)
        .contentShape(Rectangle())
    }

    private func papier(_ bild: UIImage, lage: Ausschnittlage, groesse: CGSize) -> some View {
        ZStack(alignment: .topLeading) {
            Image(uiImage: bild).resizable().interpolation(.high)
                .frame(width: lage.seite.width, height: lage.seite.height)
                .offset(x: lage.seite.minX, y: lage.seite.minY)
            ForEach(Array(lage.alleMarker.enumerated()), id: \.offset) { _, m in
                // Wie ein echter Textmarker: Die Schrift auf dem Foto bleibt schwarz.
                Markerstrich().fill(Color(red: 0xCF / 255, green: 0xE8 / 255, blue: 0xF1 / 255))
                    .frame(width: m.width, height: m.height)
                    .offset(x: m.minX, y: m.minY)
                    .blendMode(.multiply)
            }
        }
        .frame(width: groesse.width, height: groesse.height, alignment: .topLeading)
        .compositingGroup()
        .mask(alignment: .top) { Rectangle().frame(height: max(0, lage.unten - lage.oben)).offset(y: lage.oben) }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: stil.radiusPapier, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: stil.radiusPapier, style: .continuous).strokeBorder(stil.papierRand, lineWidth: 1))
    }
}

/// Der ganze Beleg aus dem Arbeitsspeicher; doppelt tippen oder ziehen vergrößert.
struct GanzerBeleg: View {
    let seiten: [UIImage]
    let zeilen: [DokumentLeser.GeleseneZeile]
    let start: Int
    @State private var zoom: CGFloat = 1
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
                                seite(i).frame(width: max(1, geo.size.width - 24) * Self.begrenzt(zoom * zug)).id(i)
                            }
                        }
                        .padding(12)
                    }
                    .onAppear { if start > 0 { leser.scrollTo(start, anchor: .top) } }
                }
                .gesture(MagnifyGesture().updating($zug) { wert, stand, _ in stand = wert.magnification }
                    .onEnded { zoom = Self.begrenzt(zoom * $0.magnification) })
                .onTapGesture(count: 2) { withAnimation(ruhig ? nil : .easeInOut(duration: 0.25)) { zoom = zoom > 1 ? 1 : 2.5 } }
            }
            .background(stil.karte.ignoresSafeArea())
            .navigationTitle(T("receipt.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } } }
        }
        .tint(stil.akzent)
    }

    private func seite(_ i: Int) -> some View {
        Image(uiImage: seiten[i]).resizable().scaledToFit()
            .overlay(Rectangle().strokeBorder(stil.papierRand, lineWidth: 1))
            .accessibilityLabel(zeilen.filter { $0.seite == i }.map(\.text).joined(separator: ", "))
    }
}
