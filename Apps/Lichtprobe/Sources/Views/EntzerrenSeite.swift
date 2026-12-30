import SwiftUI
import UIKit
import PhotoCore

/// Schräg fotografiert: vier Punkte auf die Ecken ziehen, beim Ziehen vergrößert eine Lupe die Stelle. Ganze Seite, ein Hauptknopf unten.
struct EntzerrenSeite: View {
    let vorschau: CIImage
    let korrektur: Korrektur
    let abbrechen: () -> Void
    let fertig: (Korrektur) -> Void

    @State private var bild: UIImage?
    @State private var viereck: Viereck
    /// nil = noch nicht gesucht.
    @State private var erkannt: Bool?
    /// Selbst gezogen: Dann darf die Erkennung nichts mehr verschieben.
    @State private var beruehrt = false
    /// Welche Ecke gerade gezogen wird und wo sie beim Anfassen lag.
    @State private var zug: (ecke: Int, start: CGPoint, von: CGPoint)?

    private static let lupe: CGFloat = 112
    private static let vergroessert: CGFloat = 3
    private static let namen = ["ol", "or", "ur", "ul"]

    init(vorschau: CIImage, korrektur: Korrektur, abbrechen: @escaping () -> Void, fertig: @escaping (Korrektur) -> Void) {
        self.vorschau = vorschau
        self.korrektur = korrektur
        self.abbrechen = abbrechen
        self.fertig = fertig
        _viereck = State(initialValue: korrektur.viereck ?? .anfang)
    }

    var body: some View {
        FotoSeite(bild: vorschau.extent.size, zurueck: abbrechen, art: .zuschnitt) { platz in
            foto(platz.flaeche)
        } inhalt: {
            VStack(alignment: .leading, spacing: 0) {
                Satz(T("entzerren.frage"))
                Beitext(T(hinweis)).padding(.top, 8)
                if korrektur.viereck != nil {
                    Verweis(titel: T("entzerren.aus")) { fertig(korrektur.mitViereck(nil)) }.padding(.top, 4)
                }
            }
        } fuss: {
            // Ohne Fund und ohne eigenes Ziehen würde der Platzhalter-Rahmen das Foto nur beschneiden.
            HauptKnopf(titel: T("streifen.uebernehmen"), aktiv: bild != nil && (beruehrt || erkannt == true || korrektur.viereck != nil)) { fertig(korrektur.mitViereck(viereck)) }
        }
        .task { await laden() }
    }

    private var hinweis: String {
        switch erkannt {
        case .some(true): return "entzerren.gefunden"
        case .some(false): return "entzerren.nichts"
        case .none: return "entzerren.hinweis"
        }
    }

    private func laden() async {
        var k = korrektur.ohneViereck.ohneAusschnitt
        k.drehungGrad = 0
        let fassung = k, quelle = vorschau
        let neu = await Task.detached(priority: .userInitiated) { Bildwerk.fassungen([fassung], von: quelle, kante: 1200).first }.value
        guard !Task.isCancelled else { return }
        bild = neu
        guard korrektur.viereck == nil else { return }
        let fund = await Task.detached(priority: .userInitiated) { Bildwerk.labor.viereckSuchen(quelle) }.value
        guard !Task.isCancelled, !beruehrt else { return }
        if let fund { viereck = fund }
        erkannt = fund != nil
    }

    private func foto(_ g: CGSize) -> some View {
        let punkte: [CGPoint] = viereck.ecken.map { CGPoint(x: $0.x * g.width, y: $0.y * g.height) }
        return ZStack(alignment: .topLeading) {
            if let bild {
                Image(uiImage: bild).resizable().frame(width: g.width, height: g.height).accessibilityHidden(true)
                umriss(punkte).stroke(Color.black.opacity(0.5), lineWidth: 4).allowsHitTesting(false)
                umriss(punkte).stroke(Color.white, lineWidth: 2).allowsHitTesting(false)
                ForEach(0..<4, id: \.self) { i in griff(i, punkte[i], g) }
                if let zug { lupenBild(bild, punkte[zug.ecke], g) }
            } else {
                Farbe.flaeche.overlay { ProgressView() }
            }
        }
        .frame(width: g.width, height: g.height, alignment: .topLeading)
        .coordinateSpace(name: "entzerren")
    }

    private func umriss(_ punkte: [CGPoint]) -> Path {
        Path { p in
            p.addLines(punkte)
            p.closeSubpath()
        }
    }

    /// Sichtbar liegt der Punkt genau auf der Ecke; die Tippfläche (48) bleibt auch am Rand ganz im Foto.
    private func griff(_ i: Int, _ punkt: CGPoint, _ g: CGSize) -> some View {
        let mitte = CGPoint(x: min(g.width - 24, max(24, punkt.x)), y: min(g.height - 24, max(24, punkt.y)))
        return ZStack {
            Circle().strokeBorder(Color.white, lineWidth: 3)
                .background(Circle().fill(Color.black.opacity(0.25)))
                .frame(width: 24, height: 24)
                .offset(x: punkt.x - mitte.x, y: punkt.y - mitte.y)
        }
        .frame(width: 48, height: 48)
        .contentShape(Rectangle())
        .highPriorityGesture(ziehen(i, g))
        .accessibilityElement()
        .accessibilityLabel(T("entzerren.ecke.\(Self.namen[i])"))
        .accessibilityAction(named: Text(T("entzerren.links"))) { ruecken(i, -0.02, 0) }
        .accessibilityAction(named: Text(T("entzerren.rechts"))) { ruecken(i, 0.02, 0) }
        .accessibilityAction(named: Text(T("entzerren.hoch"))) { ruecken(i, 0, -0.02) }
        .accessibilityAction(named: Text(T("entzerren.runter"))) { ruecken(i, 0, 0.02) }
        .position(mitte)
    }

    private func ruecken(_ i: Int, _ dx: CGFloat, _ dy: CGFloat) {
        beruehrt = true
        let p = viereck.ecken[i]
        viereck = viereck.verschoben(i, nach: CGPoint(x: p.x + dx, y: p.y + dy))
    }

    private func ziehen(_ i: Int, _ g: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .named("entzerren")).onChanged { wert in
            guard g.width > 0, g.height > 0 else { return }
            beruehrt = true
            let jetzt: (ecke: Int, start: CGPoint, von: CGPoint)
            if let zug, zug.ecke == i, zug.start == wert.startLocation {
                jetzt = zug
            } else {
                jetzt = (ecke: i, start: wert.startLocation, von: viereck.ecken[i])
                zug = jetzt
            }
            let ziel = CGPoint(x: jetzt.von.x + wert.translation.width / g.width, y: jetzt.von.y + wert.translation.height / g.height)
            viereck = viereck.verschoben(i, nach: ziel)
        }
        .onEnded { _ in zug = nil }
    }

    /// Oben, auf der Seite gegenüber dem Finger.
    private func lupenBild(_ bild: UIImage, _ punkt: CGPoint, _ g: CGSize) -> some View {
        let d = Self.lupe, z = Self.vergroessert
        let x = punkt.x < g.width / 2 ? g.width - d / 2 - 8 : d / 2 + 8
        return ZStack(alignment: .topLeading) {
            Image(uiImage: bild).resizable()
                .frame(width: g.width * z, height: g.height * z)
                .offset(x: d / 2 - punkt.x * z, y: d / 2 - punkt.y * z)
        }
        .frame(width: d, height: d, alignment: .topLeading)
        .background(Color.black)
        .clipShape(Circle())
        .overlay {
            ZStack {
                Rectangle().frame(width: 1, height: 28)
                Rectangle().frame(width: 28, height: 1)
            }
            .foregroundStyle(Color.white)
            .shadow(color: .black, radius: 1)
        }
        .overlay(Circle().strokeBorder(Color.white, lineWidth: 2))
        .position(x: x, y: d / 2 + 8)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
