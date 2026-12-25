import SwiftUI
import UIKit

/// Platz eines Fotos auf der Seite.
struct FotoPlatz: Equatable {
    /// So groß wie das Foto selbst: Daneben bleibt ruhiger Seitengrund, nie eine Füllung.
    let flaeche: CGSize
    /// Oberkante, gemessen vom oberen Bildschirmrand.
    let oben: CGFloat
    var unten: CGFloat { oben + flaeche.height }
    /// Liegt das Foto unter der Uhr?
    var randlos: Bool { oben == 0 }
}

/// Wie groß ein Foto auf einer Seite steht und wo es darin liegt. Reine Rechnung, damit sie getestet werden kann.
enum FotoMass {
    enum Seitenart { case normal, serie, gross, start, startGross }

    /// Ein Hochformat 3:4 reicht randlos bis an den oberen Rand. Jedes andere Foto steht ganz und unbeschnitten auf ruhigem Grund unter dem
    /// Zurück-Knopf, oder daneben, wenn es dort größer wird (schmale Fotos, sehr große Schrift). `uhr` = Höhe der Statusleiste.
    static func platz(_ bild: CGSize, breite: CGFloat, ganz: CGFloat, uhr: CGFloat, art: Seitenart = .normal) -> FotoPlatz {
        let grenze: CGFloat
        switch art {
        case .normal, .start: grenze = ganz * 0.615
        case .serie: grenze = ganz * 0.66
        case .gross: grenze = ganz * 0.4
        case .startGross: grenze = ganz * 0.387
        }
        guard bild.width > 0, bild.height > 0, breite > 0 else { return FotoPlatz(flaeche: CGSize(width: max(1, breite), height: max(80, grenze)), oben: 0) }
        // Nur das Beispiel auf dem Start darf beschnitten werden.
        if art == .start || art == .startGross { return FotoPlatz(flaeche: CGSize(width: breite, height: min(breite * 4 / 3, grenze)), oben: 0) }
        let hoehe = breite * bild.height / bild.width
        if art == .normal, (1.3...1.36).contains(bild.height / bild.width), hoehe <= ganz * 0.63 {
            return FotoPlatz(flaeche: CGSize(width: breite, height: hoehe), oben: 0)
        }
        let darunter = eingepasst(bild, in: CGSize(width: breite, height: max(80, grenze - uhr - 60))).size
        let daneben = eingepasst(bild, in: CGSize(width: max(80, breite - 136), height: max(80, grenze - uhr - 2))).size
        // In der Serie steht zwischen den Knöpfen die Zählung.
        if art != .serie, daneben.width > darunter.width { return FotoPlatz(flaeche: daneben, oben: uhr + 2) }
        return FotoPlatz(flaeche: darunter, oben: uhr + 60)
    }

    /// Wo das ganze, unbeschnittene Foto in der Fläche liegt.
    static func eingepasst(_ bild: CGSize, in flaeche: CGSize) -> CGRect {
        lage(bild, in: flaeche, faktor: min)
    }

    /// Wo die Trennlinie am Anfang steht: mitten durch das erkannte Gesicht, sonst in der Mitte. Beide Seiten bleiben breit genug für ihre Marke.
    static func startKante(gesicht: CGRect?) -> CGFloat {
        guard let gesicht else { return 0.5 }
        return min(0.66, max(0.34, gesicht.midX))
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

    /// Ab dieser mittleren Helligkeit (Bildwerte 0…1) braucht die helle Uhr einen Schatten. Darunter hat Weiß etwa 4 : 1 Kontrast.
    static let obenHellAb: CGFloat = 0.5

    /// Ist eines der Bilder dort hell, wo links die Uhr und rechts die Symbole stehen? Das erste und das letzte Drittel zählen einzeln.
    static func obenHell(_ bilder: [UIImage?]) -> Bool { bilder.contains { bild in bild.map { eckeHell($0) } ?? false } }

    private static func eckeHell(_ bild: UIImage) -> Bool {
        guard let cg = bild.cgImage, cg.width >= 3, cg.height >= 10 else { return false }
        let feld = cg.width / 3
        return [0, cg.width - feld].contains { x in
            guard let ecke = cg.cropping(to: CGRect(x: x, y: 0, width: feld, height: cg.height / 10)) else { return false }
            return helligkeit(ecke) >= obenHellAb
        }
    }

    private static func helligkeit(_ cg: CGImage) -> CGFloat {
        var punkt: [UInt8] = [0, 0, 0, 0]
        guard let c = CGContext(data: &punkt, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4, space: CGColorSpaceCreateDeviceRGB(),
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return 0 }
        c.interpolationQuality = .medium
        c.draw(cg, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        let hell = 0.299 * CGFloat(punkt[0]) + 0.587 * CGFloat(punkt[1]) + 0.114 * CGFloat(punkt[2])
        return hell / 255
    }
}

/// Das ganze, unbeschnittene Foto in seiner Fläche.
struct FotoGanz: View {
    let bild: UIImage
    let groesse: CGSize

    var body: some View {
        let r = FotoMass.eingepasst(bild.size, in: groesse)
        Image(uiImage: bild).resizable()
            .frame(width: r.width, height: r.height)
            .frame(width: groesse.width, height: groesse.height)
            .background(Farbe.grund)
            .clipped()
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

/// Meldet die Höhe des festen Fußes, damit der Text genau darüber abschließt.
struct HoehenMesser: View {
    @Binding var hoehe: CGFloat

    var body: some View {
        GeometryReader { g in
            Color.clear
                .onAppear { hoehe = g.size.height }
                .onChange(of: g.size.height) { _, neu in hoehe = neu }
        }
    }
}

/// Schatten hinter der hellen Uhr, wenn das Foto dort hell ist.
struct UhrVerlauf: View {
    var body: some View {
        LinearGradient(stops: [.init(color: .black.opacity(0.58), location: 0), .init(color: .black.opacity(0.42), location: 0.5),
                               .init(color: .clear, location: 1)], startPoint: .top, endPoint: .bottom)
            .frame(height: 104)
            .allowsHitTesting(false)
    }
}

/// Aufbau jeder Foto-Seite: oben das Foto, Satz und Zeilen direkt über dem festen Hauptknopf. Freier Raum gehört dem Foto, nie dem Text.
/// Passt nicht alles, rollt die Seite; sobald das Foto die Uhr freigibt, bekommt die Uhr wieder festen Grund.
struct FotoSeite<Foto: View, Inhalt: View, Fuss: View>: View {
    /// Seitenverhältnis des Fotos (Breite mal Höhe in beliebiger Einheit).
    let bild: CGSize
    /// Oberes Zehntel des Fotos hell: Verlauf hinter der Uhr.
    var obenHell = false
    /// Symbol und Aufgabe des runden Knopfs oben; nil = keiner.
    var zurueck: (() -> Void)?
    var symbol = "chevron.left"
    /// Kleine Marke oben rechts im Foto.
    var markeOben: String?
    /// Titel oben in der Mitte (nur Serien).
    var titelOben: String?
    var art = FotoMass.Seitenart.normal
    /// Bei sehr großer Schrift rückt das Foto zusammen, damit alle Zeilen Platz haben. Die Streifen zum Auswählen bleiben breit.
    var schrumpft = true
    /// Steht direkt unter dem Foto und ist genauso breit; der übrige Text schließt dann oben an (Streifen zum Auswählen).
    var zeileUnterFoto: AnyView?
    @ViewBuilder let foto: (FotoPlatz) -> Foto
    @ViewBuilder let inhalt: () -> Inhalt
    @ViewBuilder let fuss: () -> Fuss

    @Environment(\.dynamicTypeSize) private var schrift
    @State private var unterkante: CGFloat = 1000
    @State private var fussHoehe: CGFloat = 54

    private var gross: Bool { schrift.isAccessibilitySize }

    var body: some View {
        GeometryReader { geo in
            let uhr = geo.safeAreaInsets.top, ganz = geo.size.height + uhr + geo.safeAreaInsets.bottom
            let p = FotoMass.platz(bild, breite: geo.size.width, ganz: ganz, uhr: uhr, art: wirklicheArt)
            // Bis zum Fuß; 1 Punkt weniger, damit Gerundetes nicht rollt.
            let sichtbar = max(0, geo.size.height + uhr - fussHoehe - 17)
            // Kurze Fotos stehen in der Mitte ihres Raums, beim Prüfen und danach an derselben Stelle.
            let luft = p.randlos ? 0 : max(0, (ganz * 0.65 - p.unten) / 2)
            let uhrImFoto = p.randlos && unterkante > uhr + 8
            ZStack(alignment: .top) {
                ScrollView {
                    seite(p, luft: luft).frame(minHeight: sichtbar)
                }
                .scrollBounceBehavior(.basedOnSize)
                .fuss { fuss().background { HoehenMesser(hoehe: $fussHoehe) } }
                .ignoresSafeArea(edges: .top)
                // Fester Grund hinter der Uhr, sobald dort kein Foto mehr liegt.
                Farbe.grund.frame(height: uhr).offset(y: -uhr).opacity(uhrImFoto ? 0 : 1).allowsHitTesting(false)
                kopfzeile(uhrImFoto)
            }
            .uhr(hell: uhrImFoto)
        }
        .grund()
        .accessibilityAction(.escape) { zurueck?() }
    }

    private var wirklicheArt: FotoMass.Seitenart {
        guard gross, schrumpft else { return art }
        return art == .start ? .startGross : .gross
    }

    private func seite(_ p: FotoPlatz, luft: CGFloat) -> some View {
        VStack(spacing: 0) {
            Color.clear.frame(height: p.oben)
            Spacer(minLength: 0).frame(maxHeight: luft)
            foto(p)
                .frame(width: p.flaeche.width, height: p.flaeche.height)
                .overlay(alignment: .top) { if obenHell && p.randlos { UhrVerlauf() } }
                .overlay(alignment: .topTrailing) {
                    // Randlos steht die Marke neben dem Zurück-Knopf, bei sehr großer Schrift unter dem Foto.
                    if let markeOben, !p.randlos, !gross { FotoMarke(text: markeOben).padding(12).allowsHitTesting(false) }
                }
                .background { UnterkanteMesser(unterkante: $unterkante) }
            if let zeileUnterFoto { zeileUnterFoto.frame(width: p.flaeche.width) } else { Spacer(minLength: 0) }
            inhalt()
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.top, zeileUnterFoto == nil ? 18 : 0)
                .padding(.bottom, 20)
            if zeileUnterFoto != nil { Spacer(minLength: 0) }
        }
        .frame(maxWidth: .infinity)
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
