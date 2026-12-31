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
    /// Bündig am rechten Rand: Links daneben stehen der Zurück-Knopf und das kleine Original (`FotoMass.platzErgebnis`).
    var rechts = false
    /// Liegt das Foto unter der Uhr?
    var randlos: Bool { oben == 0 }
}

/// Wie groß ein Foto auf einer Seite steht und wo es darin liegt. Reine Rechnung, damit sie getestet werden kann.
enum FotoMass {
    /// `drehen`: ganzes Foto über der Winkelskala. `streifenGross`: Streifen zum Auswählen bei sehr großer Schrift.
    /// `stapel`: ein Querformat zweimal untereinander (Archiv). `zuschnitt`: Der Rahmen braucht rundum Platz für den Finger.
    enum Seitenart { case normal, serie, gross, start, startGross, drehen, streifenGross, stapel, zuschnitt }

    /// Kleine iPhones: Hier gibt das Foto nach, nie der Text.
    static func niedrig(_ ganz: CGFloat) -> Bool { ganz < 700 }

    /// Feste Bühne: Jedes Foto, das in voller Breite passt, beginnt oben am Bildschirmrand; der Befund folgt immer im selben Abstand.
    /// Läge der gefundene Horizont hinter dem Zurück-Knopf, beginnt das Foto erst darunter: Er ist dann die Hauptsache.
    /// Sehr hohe Fotos stehen neben dem Zurück-Knopf, sehr flache (Panorama) darunter. Nie beschnitten. `uhr` = Höhe der Statusleiste.
    /// `kopf`: Oben steht ein Umschalter über die ganze Breite; ein Foto, das nicht randlos ist, beginnt 10 darunter.
    static func platz(_ bild: CGSize, breite: CGFloat, ganz: CGFloat, uhr: CGFloat, art: Seitenart = .normal,
                      horizont: Horizont? = nil, kopf: Bool = false) -> FotoPlatz {
        let grenze: CGFloat
        switch art {
        case .start, .drehen: grenze = niedrig(ganz) ? 340 : ganz * 0.615
        case .normal, .stapel: grenze = ganz * 0.615
        case .streifenGross: grenze = ganz * 0.446
        case .serie, .zuschnitt: grenze = ganz * 0.66
        case .gross: grenze = ganz * 0.4
        case .startGross: grenze = ganz * 0.387
        }
        guard bild.width > 0, bild.height > 0, breite > 0 else { return FotoPlatz(flaeche: CGSize(width: max(1, breite), height: max(80, grenze)), oben: 0) }
        // Nur das Beispiel auf dem Start darf beschnitten werden.
        if art == .start || art == .startGross { return FotoPlatz(flaeche: CGSize(width: breite, height: min(breite * 4 / 3, grenze)), oben: 0) }
        let hoehe = breite * bild.height / bild.width
        if art == .stapel { return FotoPlatz(flaeche: CGSize(width: breite, height: 2 * hoehe + 2), oben: 0) }
        // Unter Uhr und Knopf muss genug Foto übrig bleiben. In der Serie steht oben die Zählung.
        let voll: CGFloat = art == .gross ? grenze : art == .streifenGross || art == .drehen ? grenze * 1.025 : ganz * 0.63
        let eingerueckt = art == .serie || art == .zuschnitt
        let verdeckt = horizont.map { VergleichFoto.amKnopf($0, CGRect(x: 0, y: 0, width: breite, height: hoehe)) } ?? false
        if !eingerueckt, !verdeckt, hoehe >= uhr + 150, hoehe <= voll {
            return FotoPlatz(flaeche: CGSize(width: breite, height: hoehe), oben: 0)
        }
        if kopf {
            let form = eingepasst(bild, in: CGSize(width: breite, height: max(80, grenze - uhr - 56))).size
            return FotoPlatz(flaeche: form, oben: uhr + 56)
        }
        // In der Serie steht das Foto eingerückt am Textrand, wie die Kacheln, aus denen es kommt.
        let darunter = eingepasst(bild, in: CGSize(width: eingerueckt ? breite - 40 : breite, height: max(80, grenze - uhr - 60))).size
        let daneben = eingepasst(bild, in: CGSize(width: max(80, breite - 136), height: max(80, grenze - uhr - 2))).size
        // Daneben beginnt das Foto höher; dafür darf es ein wenig schmaler sein.
        if !eingerueckt, !verdeckt, daneben.width >= darunter.width * 0.9 { return FotoPlatz(flaeche: daneben, oben: uhr + 2) }
        return FotoPlatz(flaeche: darunter, oben: uhr + 60)
    }

    /// Platz links neben einem Foto, das bündig rechts steht.
    static let spalte: CGFloat = 75

    /// Ergebnis zuerst (`LookVariant.bold`): das ganze gerichtete Foto so groß wie möglich, nie beschnitten. Passt es in voller Breite, randlos;
    /// ist es dafür zu hoch, bündig rechts neben dem Zurück-Knopf; ein flaches Panorama darunter.
    /// `inhalt` = Höhe von Text und Fuß: So viel bleibt unter dem Foto frei, damit jeder Hinweis ohne Rollen zu lesen ist.
    static func platzErgebnis(_ bild: CGSize, breite: CGFloat, ganz: CGFloat, uhr: CGFloat, gross: Bool, inhalt: CGFloat) -> FotoPlatz {
        guard bild.width > 0, bild.height > 0, breite > spalte else { return platz(bild, breite: breite, ganz: ganz, uhr: uhr) }
        let grenze: CGFloat = ganz * (gross ? 0.4 : 0.63)
        // Sehr viel Text (große Schrift): Das Foto bleibt erkennbar, dafür rollt die Seite.
        let unten: CGFloat = gross ? grenze : max(ganz * 0.36, min(grenze, ganz - inhalt))
        let hoehe: CGFloat = breite * bild.height / bild.width
        if hoehe < uhr + 150 {
            let form = eingepasst(bild, in: CGSize(width: breite, height: max(80, unten - uhr - 60))).size
            return FotoPlatz(flaeche: form, oben: uhr + 60)
        }
        if hoehe <= unten { return FotoPlatz(flaeche: CGSize(width: breite, height: hoehe), oben: 0) }
        let form = eingepasst(bild, in: CGSize(width: breite - spalte, height: max(80, unten - uhr))).size
        return FotoPlatz(flaeche: form, oben: uhr, rechts: true)
    }

    /// Sehr schmale oder sehr flache Fotos wären klein nicht mehr zu erkennen. Dann sagt ein Satz, dass Halten das Original zeigt.
    static func zeigtKlein(_ bild: CGSize) -> Bool {
        guard bild.width > 0, bild.height > 0 else { return false }
        let form: CGFloat = bild.width / bild.height
        return form >= 0.4 && form <= 3.2
    }

    /// Wo das kleine Original liegt, gemessen vom linken Seitenrand und der Oberkante des Fotos: unten links, und rechts, wenn es links
    /// mehr von einem Gesicht verdecken würde. Immer das ganze Bild. `gesicht`: 0…1, Ursprung unten links.
    static func kleinesOriginal(_ bild: CGSize, platz p: FotoPlatz, breite: CGFloat, uhr: CGFloat, gesicht: CGRect? = nil) -> CGRect? {
        guard zeigtKlein(bild) else { return nil }
        let rand: CGFloat = 20
        let unten: CGFloat = p.rechts ? 28 : 20
        // Bündig rechts steht der Zurück-Knopf in derselben Spalte: Das kleine Bild endet darunter.
        let hoch: CGFloat = p.rechts ? min(144, p.unten - unten - uhr - 56) : min(176, p.flaeche.height * 0.42)
        let form: CGSize = eingepasst(bild, in: CGSize(width: p.rechts ? 108 : 132, height: max(40, hoch))).size
        let y: CGFloat = p.flaeche.height - unten - form.height
        let links = CGRect(x: rand, y: y, width: form.width, height: form.height)
        guard let gesicht else { return links }
        let rechts = CGRect(x: breite - rand - form.width, y: y, width: form.width, height: form.height)
        let frei: CGFloat = breite - p.flaeche.width
        let fotoLinks: CGFloat = p.rechts ? frei : frei / 2
        let kopf = CGRect(x: fotoLinks + gesicht.minX * p.flaeche.width, y: (1 - gesicht.maxY) * p.flaeche.height,
                          width: gesicht.width * p.flaeche.width, height: gesicht.height * p.flaeche.height)
        return verdeckt(kopf, links) <= verdeckt(kopf, rechts) ? links : rechts
    }

    private static func verdeckt(_ a: CGRect, _ b: CGRect) -> CGFloat {
        let schnitt = a.intersection(b)
        return schnitt.isNull ? 0 : schnitt.width * schnitt.height
    }

    /// Passt ein Querformat zweimal in voller Breite auf die Seite, mit Titel, einer Zeile und zwei Knöpfen darunter?
    static func passtZweimal(_ bild: CGSize, breite: CGFloat, ganz: CGFloat) -> Bool {
        guard bild.width > bild.height, bild.height > 0 else { return false }
        return 2 * breite * bild.height / bild.width + 2 <= ganz - 253
    }

    /// So viel größer muss ein um `grad` gedrehtes Foto werden, damit in seinem Rahmen keine leeren Ecken bleiben (wie `Labor.gedreht`).
    static func drehFaktor(_ bild: CGSize, grad: Double) -> CGFloat {
        guard bild.width > 0, bild.height > 0 else { return 1 }
        let a = abs(grad) * .pi / 180
        return CGFloat(cos(a)) + CGFloat(sin(a)) * max(bild.width / bild.height, bild.height / bild.width)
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

    /// Ab dieser mittleren Helligkeit (Bildwerte 0…1) gilt eine Stelle als hell.
    static let obenHellAb: CGFloat = 0.5
    /// Darunter ist Weiß ohne Schatten gut zu lesen (über 6 : 1).
    static let obenMittelAb: CGFloat = 0.36

    /// Die Uhr ist auf jedem Foto weiß. Überall dunkel: ohne Schatten lesbar. Sonst liegt `UhrVerlauf` dahinter.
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

/// Schatten hinter der weißen Uhr, sobald das Foto dort irgendwo hell ist. Bis zum Ende der Uhr so dicht, dass Weiß selbst vor reinem Weiß
/// mindestens 4,5 : 1 Kontrast hat; darunter läuft er ohne Kante aus, damit kein Balken entsteht.
struct UhrVerlauf: View {
    /// Höhe der Statusleiste.
    var uhr: CGFloat = 59

    nonisolated static let dicht = 0.55
    nonisolated static let auslauf: CGFloat = 64

    /// Deckkraft an dieser Stelle, gemessen vom oberen Rand.
    nonisolated static func deckkraft(_ y: CGFloat, uhr: CGFloat) -> Double {
        guard y > uhr else { return dicht }
        let t = min(1, Double((y - uhr) / auslauf))
        return dicht * (1 - t * t * (3 - 2 * t))
    }

    private static func stufen(_ uhr: CGFloat) -> [Gradient.Stop] {
        var liste = [Gradient.Stop(color: .black.opacity(dicht), location: 0)]
        for i in 0...8 {
            let y = uhr + auslauf * CGFloat(i) / 8
            liste.append(Gradient.Stop(color: .black.opacity(deckkraft(y, uhr: uhr)), location: y / (uhr + auslauf)))
        }
        return liste
    }

    var body: some View {
        LinearGradient(stops: Self.stufen(uhr), startPoint: .top, endPoint: .bottom)
            .frame(height: uhr + Self.auslauf)
            .allowsHitTesting(false)
    }
}

/// Aufbau jeder Foto-Seite: oben das Foto, in festem Abstand darunter Satz und Zeilen, fest unten der Hauptknopf. Was übrig bleibt, bleibt unten frei.
/// Passt nicht alles, rollt die Seite; sobald das Foto die Uhr freigibt, bekommt die Uhr wieder festen Grund.
struct FotoSeite<Foto: View, Inhalt: View, Fuss: View>: View {
    /// Seitenverhältnis des Fotos (Breite mal Höhe in beliebiger Einheit).
    let bild: CGSize
    /// Ergebnis zuerst: Höhe von Text und Fuß bei dieser Seitenbreite, ohne den Rand unter dem Fuß. Gesetzt gilt `FotoMass.platzErgebnis`.
    var inhaltHoehe: ((CGFloat) -> CGFloat)?
    /// Liegt über dem Foto und darf links darüber hinausragen (kleines Original). Bekommt Platz, Seitenbreite und Höhe der Statusleiste.
    var ueberFoto: ((FotoPlatz, CGFloat, CGFloat) -> AnyView)?
    /// Runder Knopf oben rechts; `true` = er liegt auf dem Foto.
    var knopfRechts: ((Bool) -> AnyView)?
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
    /// Bei sehr großer Schrift rückt das Foto zusammen, damit alle Zeilen Platz haben. Die Streifen zum Auswählen bleiben etwas größer.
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
            let p = platz(geo.size.width, ganz: ganz, uhr: uhr, unten: geo.safeAreaInsets.bottom)
            let uhrImFoto = p.randlos && unterkante > uhr + 8
            ZStack(alignment: .top) {
                ScrollView { seite(p, uhr, geo.size.width) }
                    .scrollBounceBehavior(.basedOnSize)
                    .fuss(ende: ende) { fuss() }
                    .ignoresSafeArea(edges: .top)
                // Fester Grund hinter der Uhr, sobald dort kein Foto mehr liegt.
                Farbe.grund.frame(height: uhr).offset(y: -uhr).opacity(uhrImFoto ? 0 : 1).allowsHitTesting(false)
                kopfzeile(uhrImFoto)
            }
            .uhr(uhrImFoto ? .hell : .eigen)
            .environment(\.niedrig, FotoMass.niedrig(ganz))
        }
        .grund()
        .accessibilityAction(.escape) { zurueck?() }
    }

    private func platz(_ breite: CGFloat, ganz: CGFloat, uhr: CGFloat, unten: CGFloat) -> FotoPlatz {
        if let inhaltHoehe {
            return FotoMass.platzErgebnis(bild, breite: breite, ganz: ganz, uhr: uhr, gross: gross, inhalt: inhaltHoehe(breite) + unten)
        }
        var p = FotoMass.platz(bild, breite: breite, ganz: ganz, uhr: uhr, art: wirklicheArt, horizont: horizont, kopf: kopfRechts != nil)
        if kopfRechts != nil {
            // Der Umschalter endet 46 unter der Uhr; darüber und dahinter steht keine Linie.
            p.linienAb = max(0, uhr + 54 - p.oben)
        } else if p.randlos {
            p.linienAb = 58
        }
        return p
    }

    private var wirklicheArt: FotoMass.Seitenart {
        guard gross, art != .zuschnitt else { return art }
        guard schrumpft else { return .streifenGross }
        return art == .start ? .startGross : .gross
    }

    private func seite(_ p: FotoPlatz, _ uhr: CGFloat, _ breite: CGFloat) -> some View {
        let ecke: CGFloat = art == .serie ? 20 : 0
        let form = UnevenRoundedRectangle(topLeadingRadius: ecke, bottomLeadingRadius: p.rechts ? 20 : ecke, bottomTrailingRadius: ecke,
                                          topTrailingRadius: ecke, style: .continuous)
        return VStack(spacing: 0) {
            foto(p)
                .frame(width: p.flaeche.width, height: p.flaeche.height)
                .clipShape(form)
                .overlay(alignment: .top) { if oberRand != .dunkel && p.randlos { UhrVerlauf(uhr: uhr) } }
                .overlay(alignment: .topTrailing) {
                    // Randlos steht die Marke neben dem Zurück-Knopf, bei sehr großer Schrift unter dem Foto.
                    if let markeOben, !p.randlos, !gross, knopfRechts == nil { FotoMarke(text: markeOben).padding(12).allowsHitTesting(false) }
                }
                .frame(maxWidth: .infinity, alignment: p.rechts ? .trailing : .center)
                .overlay(alignment: .topLeading) { if let ueberFoto { ueberFoto(p, breite, uhr) } }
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
                if let markeOben, aufFoto || knopfRechts != nil, !gross { FotoMarke(text: markeOben) }
                if let knopfRechts { knopfRechts(aufFoto) }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 2)
        .frame(maxWidth: .infinity)
    }
}
