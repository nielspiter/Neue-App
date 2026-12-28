import SwiftUI
import UIKit
import PhotoCore

/// Zuschneiden: das ganze, schon gedrehte und gerichtete Foto mit einem Rahmen, darunter fünf Formate. Ganze Seite, ein Hauptknopf unten.
struct ZuschnittSeite: View {
    let vorschau: CIImage
    let korrektur: Korrektur
    let abbrechen: () -> Void
    let fertig: (Korrektur) -> Void

    @State private var bild: UIImage?
    @State private var form = ZuschnittForm.frei
    @State private var ausschnitt: Ausschnitt
    /// Beim Ziehen: wo es begann, was gegriffen wurde (nil = daneben) und wie der Rahmen vorher stand.
    @State private var zug: (start: CGPoint, griff: Ausschnitt.Griff?, von: Ausschnitt)?

    init(vorschau: CIImage, korrektur: Korrektur, abbrechen: @escaping () -> Void, fertig: @escaping (Korrektur) -> Void) {
        self.vorschau = vorschau
        self.korrektur = korrektur
        self.abbrechen = abbrechen
        self.fertig = fertig
        _ausschnitt = State(initialValue: korrektur.ausschnitt ?? .ganz)
    }

    private var groesse: CGSize { vorschau.extent.size }
    private var verhaeltnis: Double? { form.verhaeltnis(groesse).map { Ausschnitt.anteilig($0, bild: groesse) } }

    var body: some View {
        FotoSeite(bild: groesse, zurueck: abbrechen, art: .zuschnitt) { platz in
            foto(platz.flaeche)
        } inhalt: {
            VStack(alignment: .leading, spacing: 0) {
                Satz(T("zuschnitt.frage"))
                Umschalter(werte: ZuschnittForm.allCases, gewaehlt: form, name: { $0.name }, waehle: waehle).padding(.top, 12)
                Beitext(T("zuschnitt.hinweis")).padding(.top, 10)
            }
        } fuss: {
            HauptKnopf(titel: T("streifen.uebernehmen"), aktiv: bild != nil) { uebernehmen() }
        }
        .task { await laden() }
    }

    private func waehle(_ neu: ZuschnittForm) {
        guard neu != form else { return }
        Haptics.tick()
        form = neu
        // „Frei“ behält den Rahmen, jedes Format beginnt so groß wie möglich.
        if let v = neu.verhaeltnis(groesse) { ausschnitt = .groesster(v, bild: groesse, um: ausschnitt) }
    }

    private func uebernehmen() {
        var k = korrektur
        k.ausschnitt = ausschnitt.istGanz ? nil : ausschnitt
        fertig(k)
    }

    private func laden() async {
        let k = korrektur.ohneAusschnitt, quelle = vorschau
        let neu = await Task.detached(priority: .userInitiated) { Bildwerk.fassungen([k], von: quelle, kante: 1200).first }.value
        guard !Task.isCancelled else { return }
        bild = neu
        // Nur für Bildschirmfotos (`-shotForm quadrat`).
        if let wahl = UserDefaults.standard.string(forKey: "shotForm").flatMap(ZuschnittForm.init(rawValue:)) { waehle(wahl) }
        Bildwerk.fotoBereit()
    }

    // MARK: Foto mit Rahmen

    private func foto(_ g: CGSize) -> some View {
        let r = ausschnitt.rahmen(in: g)
        return ZStack(alignment: .topLeading) {
            if let bild {
                Image(uiImage: bild).resizable().frame(width: g.width, height: g.height)
                ZuschnittDecke(frei: r).fill(Color.black.opacity(0.55), style: FillStyle(eoFill: true))
                ZuschnittLinien(rahmen: r).stroke(Color.white.opacity(0.6), lineWidth: 1)
                ZuschnittEcken(rahmen: r).stroke(Color.white, style: StrokeStyle(lineWidth: 4, lineCap: .square))
            } else {
                Farbe.flaeche.overlay { ProgressView() }
            }
        }
        .frame(width: g.width, height: g.height, alignment: .topLeading)
        .contentShape(Rectangle())
        // Vor dem Rollen der Seite: Auf dem Foto gehört jeder Finger dem Rahmen.
        .highPriorityGesture(ziehen(g))
        .accessibilityElement()
        .accessibilityLabel(T("zuschnitt.name"))
        .accessibilityValue("\(prozent(ausschnitt.breite)) × \(prozent(ausschnitt.hoehe))")
        .accessibilityAdjustableAction { ausschnitt = ausschnitt.skaliert($0 == .increment ? 1.1 : 1 / 1.1) }
    }

    private func prozent(_ anteil: Double) -> String { (anteil * 100).whole + "\u{00A0}%" }

    private func ziehen(_ g: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 2).onChanged { wert in
            guard bild != nil, g.width > 0, g.height > 0 else { return }
            // An der Anfangsstelle erkannt: Bricht iOS einen Zug ab, meldet es kein Ende.
            let jetzt: (start: CGPoint, griff: Ausschnitt.Griff?, von: Ausschnitt)
            if let zug, zug.start == wert.startLocation {
                jetzt = zug
            } else {
                let griff = Ausschnitt.griff(bei: wert.startLocation, rahmen: ausschnitt.rahmen(in: g), seiten: form == .frei)
                jetzt = (start: wert.startLocation, griff: griff, von: ausschnitt)
                zug = jetzt
            }
            guard let griff = jetzt.griff else { return }
            ausschnitt = jetzt.von.gezogen(griff, dx: Double(wert.translation.width / g.width), dy: Double(wert.translation.height / g.height),
                                           verhaeltnis: verhaeltnis)
        }
        .onEnded { _ in zug = nil }
    }
}

/// Alles außerhalb des Rahmens.
private struct ZuschnittDecke: Shape {
    let frei: CGRect

    func path(in r: CGRect) -> Path {
        Path { p in
            p.addRect(r)
            p.addRect(frei)
        }
    }
}

/// Rahmen und Drittel-Linien.
private struct ZuschnittLinien: Shape {
    let rahmen: CGRect

    func path(in _: CGRect) -> Path {
        Path { p in
            p.addRect(rahmen.insetBy(dx: 0.5, dy: 0.5))
            for i in 1...2 {
                let x = rahmen.minX + rahmen.width * CGFloat(i) / 3, y = rahmen.minY + rahmen.height * CGFloat(i) / 3
                p.move(to: CGPoint(x: x, y: rahmen.minY))
                p.addLine(to: CGPoint(x: x, y: rahmen.maxY))
                p.move(to: CGPoint(x: rahmen.minX, y: y))
                p.addLine(to: CGPoint(x: rahmen.maxX, y: y))
            }
        }
    }
}

/// Kräftige Winkel an den vier Ecken: Dort greift der Finger.
private struct ZuschnittEcken: Shape {
    let rahmen: CGRect

    func path(in _: CGRect) -> Path {
        let r = rahmen.insetBy(dx: 2, dy: 2), l = min(20, r.width / 3, r.height / 3)
        return Path { p in
            for (x, y, quer, hoch) in [(r.minX, r.minY, l, l), (r.maxX, r.minY, -l, l), (r.minX, r.maxY, l, -l), (r.maxX, r.maxY, -l, -l)] {
                p.move(to: CGPoint(x: x + quer, y: y))
                p.addLine(to: CGPoint(x: x, y: y))
                p.addLine(to: CGPoint(x: x, y: y + hoch))
            }
        }
    }
}
