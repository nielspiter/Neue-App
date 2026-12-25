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
    /// Titel oben in der Mitte (nur Querformat und Serien).
    var titelOben: String?
    /// Foto beginnt immer unter der Kopfzeile (Serien).
    var immerUnterUhr = false
    /// Viel Platz unter einem Querformat: Foto und Text rücken tiefer.
    var luftig = false
    @ViewBuilder let foto: (CGSize) -> Foto
    @ViewBuilder let inhalt: () -> Inhalt
    @ViewBuilder let fuss: () -> Fuss

    @Environment(\.dynamicTypeSize) private var schrift
    @State private var unterkante: CGFloat = 1000

    private var randlos: Bool { FotoMass.randlos(bild) && !immerUnterUhr }

    var body: some View {
        GeometryReader { geo in
            let oben = geo.safeAreaInsets.top
            let ganz = geo.size.height + oben + geo.safeAreaInsets.bottom
            let flaeche = FotoMass.flaeche(bild, breite: geo.size.width, hoechstens: ganz * anteil)
            let abstand = randlos ? 0 : oben + 52 + (luftig ? ganz * 0.07 : 8)
            let uhrImFoto = randlos && unterkante > oben + 8
            ZStack(alignment: .top) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        foto(flaeche)
                            .frame(width: flaeche.width, height: flaeche.height)
                            .overlay(alignment: .top) { verlauf }
                            .background { messer }
                            .padding(.top, abstand)
                        inhalt()
                            .padding(.horizontal, 20)
                            .padding(.top, luftig && !randlos ? 48 : 18)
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
        if schrift.isAccessibilitySize { return 0.387 }
        return immerUnterUhr ? 0.555 : 0.615
    }

    /// Meldet, wo das Foto endet (für die Farbe der Uhr beim Rollen).
    private var messer: some View {
        GeometryReader { g in
            let y = g.frame(in: .global).maxY
            Color.clear
                .onAppear { unterkante = y }
                .onChange(of: y) { _, neu in unterkante = neu }
        }
    }

    @ViewBuilder
    private var verlauf: some View {
        if obenHell && randlos {
            LinearGradient(colors: [.black.opacity(0.35), .clear], startPoint: .top, endPoint: .bottom)
                .frame(height: 100)
                .allowsHitTesting(false)
        }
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
