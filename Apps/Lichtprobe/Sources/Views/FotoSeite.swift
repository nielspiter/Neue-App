import SwiftUI
import UIKit

/// Platz eines Fotos auf der Seite.
struct FotoPlatz: Equatable {
    /// So groß wie das Foto selbst: Daneben bleibt ruhiger Seitengrund, nie eine Füllung.
    let flaeche: CGSize
    /// Oberkante, gemessen vom oberen Bildschirmrand.
    let oben: CGFloat
    var unten: CGFloat { oben + flaeche.height }
    /// Ab hier, gemessen von der Oberkante des Fotos, dürfen Trennlinien beginnen: unter Uhr und Umschalter. Setzt `FotoSeite`.
    var linienAb: CGFloat = 0
    /// Liegt das Foto unter der Uhr?
    var randlos: Bool { oben == 0 }
}

/// Wie groß ein Foto auf einer Seite steht und wo es darin liegt. Reine Rechnung, damit sie getestet werden kann.
enum FotoMass {
    enum Seitenart { case normal, serie, gross, start, startGross }

    /// Feste Bühne: Jedes Foto, das in voller Breite passt, beginnt oben am Bildschirmrand; der Befund folgt immer im selben Abstand.
    /// Läge der gefundene Horizont hinter dem Zurück-Knopf, beginnt das Foto erst darunter: Er ist dann die Hauptsache.
    /// Sehr hohe Fotos stehen neben dem Zurück-Knopf, sehr flache (Panorama) darunter. Nie beschnitten. `uhr` = Höhe der Statusleiste.
    static func platz(_ bild: CGSize, breite: CGFloat, ganz: CGFloat, uhr: CGFloat, art: Seitenart = .normal,
                      horizont: Horizont? = nil) -> FotoPlatz {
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
        // Unter Uhr und Knopf muss genug Foto übrig bleiben. In der Serie steht oben die Zählung.
        let verdeckt = horizont.map { VergleichFoto.amKnopf($0, CGRect(x: 0, y: 0, width: breite, height: hoehe)) } ?? false
        if art != .serie, !verdeckt, hoehe >= uhr + 150, hoehe <= (art == .gross ? grenze : ganz * 0.63) {
            return FotoPlatz(flaeche: CGSize(width: breite, height: hoehe), oben: 0)
        }
        // In der Serie steht das Foto eingerückt am Textrand, wie die Kacheln, aus denen es kommt.
        let darunter = eingepasst(bild, in: CGSize(width: art == .serie ? breite - 40 : breite, height: max(80, grenze - uhr - 60))).size
        let daneben = eingepasst(bild, in: CGSize(width: max(80, breite - 136), height: max(80, grenze - uhr - 2))).size
        // Daneben beginnt das Foto höher; dafür darf es ein wenig schmaler sein.
        if art != .serie, !verdeckt, daneben.width >= darunter.width * 0.9 { return FotoPlatz(flaeche: daneben, oben: uhr + 2) }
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

    /// Wie das Foto dort aussieht, wo links die Uhr und rechts die Symbole stehen.
    enum OberRand { case dunkel, gemischt, hell }

    /// Ab dieser mittleren Helligkeit (Bildwerte 0…1) ist dunkle Schrift besser zu lesen als weiße. Weiß hat darunter etwa 4 : 1 Kontrast.
    static let obenHellAb: CGFloat = 0.5
    /// Dazwischen (etwa helle Wolken) bleibt die Uhr weiß, bekommt aber den leichten Schatten.
    static let obenMittelAb: CGFloat = 0.36

    /// Überall dunkel: helle Uhr. Überall hell: dunkle Uhr, kein Schatten im Foto. Gemischt (vorher dunkel, nachher hell): helle Uhr mit leichtem Schatten.
    static func oberRand(_ bilder: [UIImage?]) -> OberRand {
        let ecken = bilder.compactMap { $0 }.flatMap { eckenHell($0) }
        guard ecken.contains(where: { $0 >= obenMittelAb }) else { return .dunkel }
        return ecken.contains(where: { $0 < obenHellAb }) ? .gemischt : .hell
    }

    /// Das erste und das letzte Drittel zählen einzeln, so tief, wie die Statusleiste ins Foto reicht. Jedes in sechs Feldern:
    /// Eine einzelne helle Wolke hinter der Uhr ginge im Mittel über das ganze Drittel unter.
    private static func eckenHell(_ bild: UIImage) -> [CGFloat] {
        guard let cg = bild.cgImage, cg.width >= 7, cg.height >= 1 else { return [] }
        let feld = cg.width / 3, tief = min(cg.height, cg.width * 15 / 100)
        let zeilen = tief >= 2 ? 2 : 1, breit = feld / 3, hoch = tief / zeilen
        guard breit >= 1 else { return [] }
        return [0, cg.width - feld].flatMap { x in
            (0..<(3 * zeilen)).map { i in
                guard let ecke = cg.cropping(to: CGRect(x: x + i % 3 * breit, y: i / 3 * hoch, width: breit, height: hoch)) else { return 0 }
                return helligkeit(ecke)
            }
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

/// Meldet, wo ein Bild oder der Text auf dem Bildschirm endet (für die Farbe der Uhr und die Linie über dem Fuß).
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

/// Leichter Schatten hinter der hellen Uhr, nur wenn das Foto dort teils dunkel, teils hell ist. Läuft ohne Kante aus, damit kein Balken entsteht.
struct UhrVerlauf: View {
    var body: some View {
        LinearGradient(stops: [.init(color: .black.opacity(0.5), location: 0), .init(color: .black.opacity(0.46), location: 0.3),
                               .init(color: .black.opacity(0.27), location: 0.55), .init(color: .black.opacity(0.09), location: 0.8),
                               .init(color: .clear, location: 1)], startPoint: .top, endPoint: .bottom)
            .frame(height: 124)
            .allowsHitTesting(false)
    }
}

/// Aufbau jeder Foto-Seite: oben das Foto, in festem Abstand darunter Satz und Zeilen, fest unten der Hauptknopf. Was übrig bleibt, bleibt unten frei.
/// Passt nicht alles, rollt die Seite; sobald das Foto die Uhr freigibt, bekommt die Uhr wieder festen Grund.
struct FotoSeite<Foto: View, Inhalt: View, Fuss: View>: View {
    /// Seitenverhältnis des Fotos (Breite mal Höhe in beliebiger Einheit).
    let bild: CGSize
    /// Helligkeit des Fotos hinter der Uhr.
    var oberRand = FotoMass.OberRand.dunkel
    /// Symbol und Aufgabe des runden Knopfs oben; nil = keiner.
    var zurueck: (() -> Void)?
    var symbol = "chevron.left"
    /// Kleine Marke oben rechts im Foto.
    var markeOben: String?
    /// Titel oben in der Mitte (nur Serien).
    var titelOben: String?
    /// Steht oben neben dem Zurück-Knopf (Umschalter der Streifen).
    var kopfRechts: AnyView?
    /// Gefundener Horizont: Er darf nicht hinter dem Zurück-Knopf liegen.
    var horizont: Horizont?
    var art = FotoMass.Seitenart.normal
    /// Bei sehr großer Schrift rückt das Foto zusammen, damit alle Zeilen Platz haben. Die Streifen zum Auswählen bleiben breit.
    var schrumpft = true
    /// Steht direkt unter dem Foto und ist genauso breit (Werte der Streifen).
    var zeileUnterFoto: AnyView?
    @ViewBuilder let foto: (FotoPlatz) -> Foto
    @ViewBuilder let inhalt: () -> Inhalt
    @ViewBuilder let fuss: () -> Fuss

    @Environment(\.dynamicTypeSize) private var schrift
    @State private var unterkante: CGFloat = 1000
    @State private var ende: CGFloat = 0

    private var gross: Bool { schrift.isAccessibilitySize }

    var body: some View {
        GeometryReader { geo in
            let uhr = geo.safeAreaInsets.top, ganz = geo.size.height + uhr + geo.safeAreaInsets.bottom
            let p = platz(geo.size.width, ganz: ganz, uhr: uhr)
            let uhrImFoto = p.randlos && unterkante > uhr + 8
            ZStack(alignment: .top) {
                ScrollView { seite(p) }
                    .scrollBounceBehavior(.basedOnSize)
                    .fuss(ende: ende) { fuss() }
                    .ignoresSafeArea(edges: .top)
                // Fester Grund hinter der Uhr, sobald dort kein Foto mehr liegt.
                Farbe.grund.frame(height: uhr).offset(y: -uhr).opacity(uhrImFoto ? 0 : 1).allowsHitTesting(false)
                kopfzeile(uhrImFoto)
            }
            .uhr(uhrImFoto ? (oberRand == .hell ? .dunkel : .hell) : .eigen)
        }
        .grund()
        .accessibilityAction(.escape) { zurueck?() }
    }

    private func platz(_ breite: CGFloat, ganz: CGFloat, uhr: CGFloat) -> FotoPlatz {
        var p = FotoMass.platz(bild, breite: breite, ganz: ganz, uhr: uhr, art: wirklicheArt, horizont: horizont)
        if kopfRechts != nil {
            // Der Umschalter endet 46 unter der Uhr; darüber und dahinter steht keine Linie.
            p.linienAb = max(0, uhr + 54 - p.oben)
        } else if p.randlos {
            p.linienAb = 58
        }
        return p
    }

    private var wirklicheArt: FotoMass.Seitenart {
        guard gross, schrumpft else { return art }
        return art == .start ? .startGross : .gross
    }

    private func seite(_ p: FotoPlatz) -> some View {
        VStack(spacing: 0) {
            foto(p)
                .frame(width: p.flaeche.width, height: p.flaeche.height)
                .clipShape(RoundedRectangle(cornerRadius: art == .serie ? 20 : 0, style: .continuous))
                .overlay(alignment: .top) { if oberRand == .gemischt && p.randlos { UhrVerlauf() } }
                .overlay(alignment: .topTrailing) {
                    // Randlos steht die Marke neben dem Zurück-Knopf, bei sehr großer Schrift unter dem Foto.
                    if let markeOben, !p.randlos, !gross { FotoMarke(text: markeOben).padding(12).allowsHitTesting(false) }
                }
                .background { UnterkanteMesser(unterkante: $unterkante) }
                .padding(.top, p.oben)
            if let zeileUnterFoto { zeileUnterFoto.frame(width: p.flaeche.width) }
            inhalt()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background { UnterkanteMesser(unterkante: $ende) }
                .padding(.horizontal, 20)
                .padding(.top, zeileUnterFoto == nil ? 18 : 0)
                .padding(.bottom, 20)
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
                if let kopfRechts { kopfRechts } else { Spacer(minLength: 0) }
                if let markeOben, aufFoto, !gross { FotoMarke(text: markeOben) }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 2)
        .frame(maxWidth: .infinity)
    }
}
