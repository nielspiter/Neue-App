import SwiftUI
import UIKit
import PhotoCore

/// Das Foto der neuen Seite „Heute“: randlos bis unter die Uhr, unten liegt die weiße Fläche ein Stück darüber. Hat das Foto oben zu wenig Luft,
/// steht es tiefer, und sein weichgezeichneter oberer Rand füllt den Streifen hinter der Uhr. Was auf dem Foto steht (Frage, Schilder), bekommt
/// nur den freien Teil zwischen Uhr und weißer Fläche.
struct HeuteFoto<Auflage: View>: View {
    let bild: UIImage?
    /// Stellen, die frei bleiben (Anteile 0…1); ohne Angabe sucht das iPhone nach Gesichtern.
    let frei: [CGRect]
    /// Alle benannten Dinge im Foto (Anteile 0…1).
    let dinge: [CGRect]
    /// Das gefragte Ding; `nil` = möglichst alle Schilder zeigen.
    var gefragt: CGPoint?
    var schilder: [Schild] = []
    /// Höhe der Uhr.
    let uhr: CGFloat
    /// So weit liegt die weiße Fläche über dem Foto.
    let bedeckt: CGFloat
    let onFoto: () -> Void
    /// Bekommt die Lage des Fotos im freien Teil und die Stellen, die frei bleiben sollen.
    @ViewBuilder let auflage: (CGRect, [CGRect]) -> Auflage
    /// Auf dem iPhone gefundene Gesichter; werden nicht gespeichert.
    @State private var gesichter: [CGRect] = []

    var body: some View {
        // Schon einmal gefunden: Das Foto steht gleich richtig und rückt nicht nach.
        let bekannt: [CGRect] = gesichter.isEmpty ? (bild.flatMap { Gesichter.bekannt($0) } ?? []) : gesichter
        let stellen: [CGRect] = frei.isEmpty ? bekannt : frei
        let rand: UIImage? = bild.flatMap { FotoStreifen.bild($0) }
        GeometryReader { geo in
            let feld: CGRect = lage(geo.size, stellen: stellen)
            let hoehe: CGFloat = max(geo.size.height - uhr - bedeckt, 1)
            let kante: CGFloat = HeuteFeld.oben(frei: stellen, dinge: dinge) * feld.height
            ZStack(alignment: .topLeading) {
                grund(feld, rahmen: geo.size, rand: rand, saum: min(max(kante, 10), 30))
                auflage(feld.offsetBy(dx: 0, dy: -uhr), stellen)
                    .frame(width: geo.size.width, height: hoehe)
                    .offset(y: uhr)
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
        }
        .task(id: bild.map { ObjectIdentifier($0) }) {
            guard frei.isEmpty, let bild else { return }
            gesichter = await Gesichter.finde(bild)
        }
    }

    private func lage(_ rahmen: CGSize, stellen: [CGRect]) -> CGRect {
        HeuteFeld.feld(bild: bild?.size ?? .zero, rahmen: rahmen, uhr: uhr, bedeckt: bedeckt, oben: HeuteFeld.oben(frei: stellen, dinge: dinge),
                       unten: HeuteFeld.unten(frei: stellen, dinge: dinge), gefragt: gefragt, schilder: schilder)
    }

    private func grund(_ feld: CGRect, rahmen: CGSize, rand: UIImage?, saum: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            if let bild {
                Image(uiImage: bild)
                    .resizable()
                    .frame(width: max(feld.width, 1), height: max(feld.height, 1))
                    .offset(x: feld.minX, y: feld.minY)
                if let rand, feld.minY > 0.5 { streifen(rand, feld, saum: saum) }
                uhrSchatten
            } else {
                Stil.fotoGrund
            }
        }
        .frame(width: rahmen.width, height: rahmen.height, alignment: .topLeading)
        .clipped()
        .contentShape(Rectangle())
        .onTapGesture(perform: onFoto)
        .accessibilityHidden(true)
    }

    /// Läuft ein Stück in das Foto hinein aus: So ist keine Kante zu sehen. Beginnt das Motiv gleich am Rand, nur ein kleines.
    private func streifen(_ rand: UIImage, _ feld: CGRect, saum: CGFloat) -> some View {
        let hoehe: CGFloat = feld.minY + saum
        let voll: CGFloat = feld.minY / hoehe
        let verlauf = LinearGradient(stops: [Gradient.Stop(color: .black, location: 0), Gradient.Stop(color: .black, location: voll),
                                             Gradient.Stop(color: .clear, location: 1)], startPoint: .top, endPoint: .bottom)
        return Image(uiImage: rand)
            .resizable()
            .interpolation(.high)
            .frame(width: max(feld.width, 1), height: hoehe)
            .mask(verlauf)
            .offset(x: feld.minX)
    }

    /// Dunkler Verlauf hinter der hellen Uhr.
    private var uhrSchatten: some View {
        LinearGradient(stops: [Gradient.Stop(color: Color.black.opacity(0.6), location: 0), Gradient.Stop(color: Color.black.opacity(0.42), location: 0.5),
                               Gradient.Stop(color: Color.black.opacity(0), location: 1)], startPoint: .top, endPoint: .bottom)
            .frame(height: uhr + 40)
            .allowsHitTesting(false)
    }
}

/// Der oberste Rand eines Fotos auf sechs Farbfelder verkleinert; gestreckt ergibt er eine ganz weiche Fortsetzung nach oben.
@MainActor
enum FotoStreifen {
    /// So viel vom Foto zählt als oberer Rand: wenig, damit ein Kopf gleich darunter nicht mit hineingerät.
    private static let anteil: CGFloat = 0.01
    private static let gemerkt = NSMapTable<UIImage, UIImage>(keyOptions: [.weakMemory, .objectPointerPersonality], valueOptions: .strongMemory)

    static func bild(_ foto: UIImage) -> UIImage? {
        if let fertig = gemerkt.object(forKey: foto) { return fertig }
        guard foto.size.width > 0, foto.size.height > 0 else { return nil }
        let art = UIGraphicsImageRendererFormat()
        art.scale = 1
        art.opaque = true
        let groesse = CGSize(width: 6, height: 1)
        let klein = UIGraphicsImageRenderer(size: groesse, format: art).image { kontext in
            kontext.cgContext.interpolationQuality = .high
            foto.draw(in: CGRect(x: 0, y: 0, width: groesse.width, height: groesse.height / anteil))
        }
        gemerkt.setObject(klein, forKey: foto)
        return klein
    }
}

/// Wo das Foto der neuen Seite „Heute“ liegt: immer bis an beide Seiten und bis unter die weiße Fläche, oben höchstens um einen Streifen tiefer.
enum HeuteFeld {
    /// Luft zwischen Uhr und Motiv.
    static let luft: CGFloat = 8

    /// Oberkante des Motivs (Anteil 0…1). Was oben aus dem Foto ragt (Himmel, Decke), hat keine eigene Kante: Davon
    /// bleiben die unteren zwei Fünftel zu sehen, und dort sitzt auch sein Punkt (`Bildfeld.sicht`).
    static func oben(frei: [CGRect], dinge: [CGRect]) -> CGFloat {
        var kante: CGFloat = 1
        for stelle in frei { kante = min(kante, max(stelle.minY, 0)) }
        for ding in dinge {
            let eigene: CGFloat = ding.minY < 0.03 ? max(ding.minY + ding.height * 0.6, 0) : ding.minY
            kante = min(kante, eigene)
        }
        return kante
    }

    /// Unterkante des Motivs (Anteil 0…1).
    static func unten(frei: [CGRect], dinge: [CGRect]) -> CGFloat {
        var kante: CGFloat = 0
        for feld in frei + dinge { kante = max(kante, min(feld.maxY, 1)) }
        return kante
    }

    /// Wie weit das Foto nach unten rückt, damit sein Motiv unter der Uhr beginnt; 0, wenn es oben genug Luft hat.
    static func streifen(ganz: CGFloat, hoehe: CGFloat, uhr: CGFloat, oben: CGFloat) -> CGFloat {
        let beginn: CGFloat = uhr + luft
        let kante: CGFloat = min(max(oben, 0), 0.9)
        guard kante * max(ganz, hoehe) < beginn else { return 0 }
        // Steht das Foto tiefer, füllt es nur noch den Rest und wird kleiner.
        var weg: CGFloat = max((beginn - kante * hoehe) / (1 - kante), 0)
        if hoehe - weg < ganz { weg = max(beginn - kante * ganz, 0) }
        let hoechstens: CGFloat = uhr + 40
        // Fehlt ohnehin nur wenig Höhe, steht das Foto in voller Breite da, statt seitlich beschnitten zu werden.
        let rest: CGFloat = hoehe - ganz
        if rest > 0, rest <= hoechstens * 1.5 { weg = max(weg, rest) }
        return min(weg, hoechstens)
    }

    static func feld(bild: CGSize, rahmen: CGSize, uhr: CGFloat, bedeckt: CGFloat, oben: CGFloat, unten: CGFloat, gefragt: CGPoint?,
                     schilder: [Schild] = []) -> CGRect {
        guard bild.width > 0, bild.height > 0, rahmen.width > 0, rahmen.height > 0 else { return CGRect(origin: .zero, size: rahmen) }
        let ganz: CGFloat = rahmen.width / bild.width * bild.height
        let weg: CGFloat = streifen(ganz: ganz, hoehe: rahmen.height, uhr: uhr, oben: oben)
        let hoehe: CGFloat = max(ganz, rahmen.height - weg)
        let breite: CGFloat = hoehe / bild.height * bild.width
        let mitte: CGPoint = gefragt ?? CGPoint(x: 0.5, y: 0.5)

        // Senkrecht: das Wichtige in die Mitte des freien Teils, aber nichts unter die weiße Fläche und erst recht nichts unter die Uhr.
        let ende: CGFloat = rahmen.height - bedeckt
        var y: CGFloat = (uhr + ende) / 2 - mitte.y * hoehe
        y = min(y, ende - luft - unten * hoehe)
        y = max(y, uhr + luft - oben * hoehe)
        // Das gefragte Ding geht vor.
        if let gefragt { y = min(y, ende - 60 - gefragt.y * hoehe) }
        y = min(max(y, rahmen.height - hoehe), weg)

        // Waagerecht: das gefragte Ding in die Mitte, sonst so, dass möglichst viele Schilder im Bild sind.
        var x: CGFloat = min(max(rahmen.width / 2 - mitte.x * breite, rahmen.width - breite), 0)
        if gefragt == nil, !schilder.isEmpty {
            let ausgang = CGRect(x: x, y: 0, width: breite, height: hoehe)
            x = Bildfeld.passend(ausgang, rahmen: CGSize(width: rahmen.width, height: hoehe), schilder: schilder).minX
        }
        return CGRect(x: x, y: y, width: breite, height: hoehe)
    }
}
