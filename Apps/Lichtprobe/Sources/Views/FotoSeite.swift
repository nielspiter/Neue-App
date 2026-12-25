import SwiftUI
import UIKit

/// Wie groß ein Foto auf einer Seite steht und wo es darin liegt. Reine Rechnung, damit sie getestet werden kann.
enum FotoMass {
    /// Hochformat und Quadrat reichen bis an den oberen Rand, Querformat steht unter der Uhr.
    static func randlos(_ bild: CGSize) -> Bool { bild.height >= bild.width }

    /// Fläche in voller Breite. Nie höher als 3:4 und nie höher als `hoechstens`.
    static func flaeche(_ bild: CGSize, breite: CGFloat, hoechstens: CGFloat) -> CGSize {
        guard bild.width > 0, bild.height > 0, breite > 0 else { return CGSize(width: max(1, breite), height: max(1, hoechstens)) }
        let hoehe = min(breite * bild.height / bild.width, breite * 4 / 3, max(120, hoechstens))
        return CGSize(width: breite, height: hoehe)
    }

    /// Wo das ganze, unbeschnittene Foto in der Fläche liegt.
    static func eingepasst(_ bild: CGSize, in flaeche: CGSize) -> CGRect {
        lage(bild, in: flaeche, faktor: min)
    }

    /// Bis zu dieser Höhe setzt sich ein kürzeres Foto (Quadrat, Querformat) über seiner Oberkante weichgezeichnet fort, damit die Seite
    /// immer randlos mit dem Bild beginnt und Uhr und Zurück-Knopf nicht auf dem geprüften Foto liegen. Hochformat 3:4 braucht nichts.
    static func kopf(_ foto: CGSize, hoechstens: CGFloat, oben: CGFloat) -> CGFloat {
        let frei = min(foto.width * 4 / 3, hoechstens) - foto.height
        return max(0, min(frei, oben + 52, foto.height))
    }

    /// Wo das ganze Foto liegt, wenn die obersten `kopf` Punkte der Fläche der Fortsetzung gehören.
    static func rahmen(_ bild: CGSize, in flaeche: CGSize, kopf: CGFloat) -> CGRect {
        eingepasst(bild, in: CGSize(width: flaeche.width, height: max(1, flaeche.height - kopf))).offsetBy(dx: 0, dy: kopf)
    }

    /// Wo die Trennlinie am Anfang steht: mitten durch das erkannte Gesicht, sonst in der Mitte. Beide Seiten bleiben breit genug für ihre Marke.
    static func startKante(gesicht: CGRect?) -> CGFloat {
        guard let gesicht else { return 0.5 }
        return min(0.72, max(0.28, gesicht.midX))
    }

    /// Wo ein Foto liegt, das die Fläche ganz füllt (nur für Beispiele und Kacheln, nie für das geprüfte Foto).
    static func gefuellt(_ bild: CGSize, in flaeche: CGSize) -> CGRect {
        lage(bild, in: flaeche, faktor: max)
    }

    private static func lage(_ bild: CGSize, in flaeche: CGSize, faktor: (CGFloat, CGFloat) -> CGFloat) -> CGRect {
        guard bild.width > 0, bild.height > 0 else { return CGRect(origin: .zero, size: flaeche) }
        let s = faktor(flaeche.width / bild.width, flaeche.height / bild.height)
        let w = bild.width * s, h = bild.height * s
        return CGRect(x: (flaeche.width - w) / 2, y: (flaeche.height - h) / 2, width: w, height: h)
    }

    /// Ab dieser mittleren Helligkeit (Bildwerte 0…1) im oberen Zehntel braucht die helle Uhr einen Schatten.
    static let obenHellAb: CGFloat = 0.62

    /// Ist das obere Zehntel des Fotos sehr hell (weißer Himmel)?
    static func obenHell(_ bild: UIImage?) -> Bool {
        guard let cg = bild?.cgImage, cg.width > 0, cg.height >= 10,
              let oben = cg.cropping(to: CGRect(x: 0, y: 0, width: cg.width, height: cg.height / 10)) else { return false }
        var punkt: [UInt8] = [0, 0, 0, 0]
        guard let c = CGContext(data: &punkt, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4, space: CGColorSpaceCreateDeviceRGB(),
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
        c.interpolationQuality = .medium
        c.draw(oben, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        let hell = 0.299 * CGFloat(punkt[0]) + 0.587 * CGFloat(punkt[1]) + 0.114 * CGFloat(punkt[2])
        return hell / 255 >= obenHellAb
    }
}

/// Das ganze, unbeschnittene Foto in seiner Fläche. Was daneben oder darüber frei bleibt, füllt dasselbe Foto weichgezeichnet statt eines Balkens.
struct FotoGanz: View {
    let bild: UIImage
    let groesse: CGSize
    /// So viel der Fläche liegt über dem Foto.
    var kopf: CGFloat = 0
    /// false: Freies bleibt Seitengrund (Serien, dort steht das Foto unter der Kopfzeile).
    var fuellen = true

    var body: some View {
        let r = FotoMass.rahmen(bild.size, in: groesse, kopf: kopf)
        ZStack(alignment: .topLeading) {
            Farbe.grund
            if fuellen && r.minX > 0.5 { seiten }
            if fuellen && kopf > 0 { darueber(r) }
            Image(uiImage: bild).resizable()
                .frame(width: r.width, height: r.height)
                .offset(x: r.minX, y: r.minY)
        }
        .frame(width: groesse.width, height: groesse.height, alignment: .topLeading)
        .clipped()
    }

    private var seiten: some View {
        Image(uiImage: bild).resizable().scaledToFill()
            .frame(width: groesse.width, height: groesse.height)
            .blur(radius: 28, opaque: true)
            .overlay(Color.black.opacity(0.2))
    }

    /// Die obersten Bildzeilen, nach oben gezogen und weichgezeichnet: Himmel bleibt Himmel. Gespiegelt stünde ein Kopf ein zweites Mal da.
    @ViewBuilder
    private func darueber(_ r: CGRect) -> some View {
        if let cg = bild.cgImage, let rand = cg.cropping(to: CGRect(x: 0, y: 0, width: cg.width, height: max(1, cg.height / 25))) {
            Image(decorative: rand, scale: 1).resizable()
                .frame(width: r.width * 1.3, height: kopf + 120)
                .blur(radius: 24, opaque: true)
                .offset(x: r.minX - r.width * 0.15, y: -60)
        }
    }
}

/// Meldet, wo ein Bild auf dem Bildschirm endet (für die Farbe der Uhr beim Rollen).
struct UnterkanteMesser: View {
    @Binding var unterkante: CGFloat

    var body: some View {
        GeometryReader { g in
            let y = g.frame(in: .global).maxY
            Color.clear
                .onAppear { unterkante = y }
                .onChange(of: y) { _, neu in unterkante = neu }
        }
    }
}

/// Schatten hinter der hellen Uhr, wenn das Foto dort sehr hell ist.
struct UhrVerlauf: View {
    var body: some View {
        LinearGradient(colors: [.black.opacity(0.35), .clear], startPoint: .top, endPoint: .bottom)
            .frame(height: 100)
            .allowsHitTesting(false)
    }
}

/// Aufbau jeder Foto-Seite: Das Foto füllt oben die ganze Breite, darunter Satz und Zeilen, fest unten der Hauptknopf.
/// Passt nicht alles, rollt die Seite; sobald das Foto die Uhr freigibt, bekommt die Uhr wieder festen Grund.
struct FotoSeite<Foto: View, Inhalt: View, Fuss: View>: View {
    /// Seitenverhältnis des Fotos (Breite mal Höhe in beliebiger Einheit).
    let bild: CGSize
    /// Oberes Zehntel des Fotos sehr hell: Verlauf hinter der Uhr.
    var obenHell = false
    /// Symbol und Aufgabe des runden Knopfs oben; nil = keiner.
    var zurueck: (() -> Void)?
    var symbol = "chevron.left"
    /// Kleine Marke oben rechts im Foto.
    var markeOben: String?
    /// Titel oben in der Mitte (nur Serien).
    var titelOben: String?
    /// Foto beginnt immer unter der Kopfzeile (Serien).
    var immerUnterUhr = false
    /// Wenig Text unter dem Foto: etwas mehr Luft dazwischen.
    var luftig = false
    /// Niedrigeres Foto bei sehr großer Schrift. Nur für den Start, dessen Beispiel beschnitten werden darf.
    var niedrig = false
    /// Bekommt die ganze Fläche und wie viel davon über dem Foto liegt.
    @ViewBuilder let foto: (CGSize, CGFloat) -> Foto
    @ViewBuilder let inhalt: () -> Inhalt
    @ViewBuilder let fuss: () -> Fuss

    @Environment(\.dynamicTypeSize) private var schrift
    @State private var unterkante: CGFloat = 1000

    private var randlos: Bool { !immerUnterUhr }

    var body: some View {
        GeometryReader { geo in
            let oben = geo.safeAreaInsets.top
            let ganz = geo.size.height + oben + geo.safeAreaInsets.bottom
            let mass = FotoMass.flaeche(bild, breite: geo.size.width, hoechstens: ganz * anteil)
            let kopf = randlos ? FotoMass.kopf(mass, hoechstens: ganz * anteil, oben: oben) : 0
            let flaeche = CGSize(width: mass.width, height: mass.height + kopf)
            let abstand = randlos ? 0 : oben + 60
            let uhrImFoto = randlos && unterkante > oben + 8
            ZStack(alignment: .top) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        foto(flaeche, kopf)
                            .frame(width: flaeche.width, height: flaeche.height)
                            .overlay(alignment: .top) { if obenHell && randlos { UhrVerlauf() } }
                            .background { UnterkanteMesser(unterkante: $unterkante) }
                            .padding(.top, abstand)
                        inhalt()
                            .padding(.horizontal, 20)
                            .padding(.top, luftig ? 28 : 18)
                            .padding(.bottom, 24)
                    }
                }
                .scrollBounceBehavior(.basedOnSize)
                .fuss { fuss() }
                .ignoresSafeArea(edges: .top)
                // Fester Grund hinter der Uhr, sobald dort kein Foto mehr liegt.
                Farbe.grund.frame(height: oben).offset(y: -oben).opacity(uhrImFoto ? 0 : 1).allowsHitTesting(false)
                kopfzeile(uhrImFoto)
            }
            .uhr(hell: uhrImFoto)
        }
        .grund()
        .accessibilityAction(.escape) { zurueck?() }
    }

    private var anteil: CGFloat {
        if schrift.isAccessibilitySize && (niedrig || immerUnterUhr) { return 0.387 }
        return immerUnterUhr ? 0.555 : 0.615
    }

    private func kopfzeile(_ aufFoto: Bool) -> some View {
        ZStack {
            if let titelOben {
                Text(titelOben).schrift(.textStark).foregroundStyle(Farbe.tinte).lineLimit(1).minimumScaleFactor(0.7).padding(.horizontal, 60)
            }
            HStack(spacing: 12) {
                if let zurueck {
                    RundKnopf(symbol: symbol, name: T(symbol == "xmark" ? "allgemein.schliessen" : "allgemein.zurueck"), aufFoto: aufFoto, aktion: zurueck)
                }
                Spacer(minLength: 0)
                if let markeOben, aufFoto { FotoMarke(text: markeOben) }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 2)
        .frame(maxWidth: .infinity)
    }
}
