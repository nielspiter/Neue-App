import CoreImage
import SwiftUI
import UIKit
import Vision
import PhotoCore

/// Ein Fuß des Stücks im freigestellten Bild (Anteile 0 bis 1): Mitte, unterster Punkt, Breite. Unter jedem Fuß liegt ein Schatten.
struct Fuss: Equatable, Sendable {
    var x: CGFloat
    var y: CGFloat
    var breite: CGFloat
}

/// Freigestelltes Stück und der Ausschnitt, den es im ursprünglichen Foto einnimmt (0 bis 1). Den Ausschnitt braucht die Schadstelle.
struct FreiesFoto: @unchecked Sendable {
    let image: UIImage
    let box: CGRect
    /// Wo das Stück aufsteht, von links nach rechts.
    var fuesse = [Fuss(x: 0.5, y: 1, breite: 0.5)]
    /// Sehr dunkles Stück: bekommt im dunklen Aussehen mehr Licht dahinter, sonst verschwindet es.
    var dunkel = false
    /// `false` = das Freistellen ist nicht gelungen, `image` ist das ganze Foto.
    var frei = true

    /// Höhenunterschied zwischen vorderstem und hinterstem Fuß als Anteil der Höhe.
    var spreizung: CGFloat { (fuesse.map(\.y).max() ?? 1) - (fuesse.map(\.y).min() ?? 1) }

    /// So breit steht das Stück auf, vom linken bis zum rechten Fuß, als Anteil der Breite.
    var standbreite: CGFloat {
        let links = fuesse.map { $0.x - $0.breite / 2 }.min() ?? 0
        let rechts = fuesse.map { $0.x + $0.breite / 2 }.max() ?? 1
        return min(max(rechts - links, 0.05), 1)
    }
}

/// Stellt das Stück auf dem iPhone frei (Vision, iOS 17). Es wird nichts verschickt.
enum Freisteller {
    static func place(_ spot: DamageSpot, in box: CGRect) -> CGPoint? {
        guard box.width > 0, box.height > 0 else { return nil }
        let point = CGPoint(x: (spot.x - box.minX) / box.width, y: (spot.y - box.minY) / box.height)
        return (-0.02...1.02).contains(point.x) && (-0.02...1.02).contains(point.y) ? point : nil
    }

    /// `nil`, wenn kein Motiv zu erkennen ist (oder im Simulator, der das nicht kann): Dann bleibt das ganze Foto stehen.
    @MainActor
    static func cut(_ image: UIImage) async -> FreiesFoto? {
        #if DEBUG
        // Nur Bildschirmfotos: Der Simulator kann nicht freistellen. Für die Beispielfotos liegt das Ergebnis bei;
        // jedes hat ein anderes Seitenverhältnis und ist daran zu erkennen.
        if UserDefaults.standard.bool(forKey: "seedDemo") {
            return Beispielstueck.zu(verhaeltnis: image.size.width / max(image.size.height, 1)).frei
        }
        #endif
        return await Werkbank.shared.cut(image)
    }

    /// Ein Foto nach dem anderen freistellen: Eine lange Sammlung soll nicht alle Bilder zugleich im Speicher halten.
    private actor Werkbank {
        static let shared = Werkbank()

        func cut(_ image: UIImage) -> FreiesFoto? {
            guard !Task.isCancelled else { return nil }
            // Verkleinern dreht das Foto zugleich aufrecht.
            guard let source = ImagePrep.resized(image, maxSide: 1200).cgImage else { return nil }
            let request = VNGenerateForegroundInstanceMaskRequest()
            let handler = VNImageRequestHandler(cgImage: source, options: [:])
            do {
                try handler.perform([request])
                guard let found = request.results?.first, !found.allInstances.isEmpty else { return nil }
                let buffer = try found.generateMaskedImage(ofInstances: found.allInstances, from: handler, croppedToInstancesExtent: false)
                let masked = CIImage(cvPixelBuffer: buffer)
                guard let result = CIContext().createCGImage(masked, from: masked.extent) else { return nil }
                return Freisteller.cropped(result)
            } catch {
                return nil
            }
        }
    }

    /// Auf das sichtbare Motiv zuschneiden. Zu kleine oder bildfüllende Motive gelten als nicht erkannt.
    static func cropped(_ image: CGImage) -> FreiesFoto? {
        guard let box = visibleBox(image), box.width * box.height > 0.03, box.width * box.height < 0.99 else { return nil }
        let rect = CGRect(x: box.minX * CGFloat(image.width), y: box.minY * CGFloat(image.height),
                          width: box.width * CGFloat(image.width), height: box.height * CGFloat(image.height)).integral
        guard let cut = image.cropping(to: rect) else { return nil }
        return fertig(cut, box: box)
    }

    /// Schon zugeschnittenes Bild: Füße und Helligkeit bestimmen.
    static func fertig(_ cut: CGImage, box: CGRect) -> FreiesFoto {
        let looked = ansehen(cut)
        return FreiesFoto(image: UIImage(cgImage: cut), box: box, fuesse: fuesse(profil: looked.profil), dunkel: looked.helligkeit < 0.32)
    }

    /// Rechteck der nicht durchsichtigen Punkte (0 bis 1, Ursprung oben links).
    static func visibleBox(_ image: CGImage) -> CGRect? {
        guard let pixels = punkte(image) else { return nil }
        var minX = side, minY = side, maxX = -1, maxY = -1
        for y in 0..<side {
            for x in 0..<side where pixels[(y * side + x) * 4 + 3] > 24 {
                minX = min(minX, x); maxX = max(maxX, x)
                minY = min(minY, y); maxY = max(maxY, y)
            }
        }
        guard maxX >= minX, maxY >= minY else { return nil }
        let unit = 1 / CGFloat(side)
        return CGRect(x: CGFloat(minX) * unit, y: CGFloat(minY) * unit,
                      width: CGFloat(maxX - minX + 1) * unit, height: CGFloat(maxY - minY + 1) * unit)
    }

    /// Je Spalte der unterste sichtbare Punkt (0 = leere Spalte, 1 = unterer Bildrand) und die mittlere Helligkeit des Stücks.
    static func ansehen(_ image: CGImage) -> (profil: [CGFloat], helligkeit: Double) {
        guard let pixels = punkte(image) else { return ([], 1) }
        var profil = [CGFloat](repeating: 0, count: side)
        var light = 0.0, weight = 0.0
        for y in 0..<side {
            for x in 0..<side {
                let i = (y * side + x) * 4
                guard pixels[i + 3] > 24 else { continue }
                profil[x] = CGFloat(y + 1) / CGFloat(side)
                // Die Farben sind schon mit der Deckung malgenommen, daher durch die Summe der Deckung teilen.
                light += 0.299 * Double(pixels[i]) + 0.587 * Double(pixels[i + 1]) + 0.114 * Double(pixels[i + 2])
                weight += Double(pixels[i + 3])
            }
        }
        return (profil, weight > 0 ? light / weight : 1)
    }

    /// Füße aus dem unteren Umriss: Stellen, die deutlich tiefer reichen als alles daneben (Stuhlbeine, Vasenfuß).
    static func fuesse(profil: [CGFloat]) -> [Fuss] {
        let count = profil.count
        guard count > 0 else { return [Fuss(x: 0.5, y: 1, breite: 0.5)] }
        let v = [0] + profil + [0]
        var found: [Fuss] = []
        var i = 1
        while i <= count {
            guard v[i] > v[i - 1] else { i += 1; continue }
            var end = i
            while end < count, v[end + 1] == v[i] { end += 1 }
            let peak = v[i]
            if v[end + 1] < peak, peak >= 0.6 {
                var left = peak, right = peak
                var k = i - 1
                while k >= 0, v[k] <= peak { left = min(left, v[k]); k -= 1 }
                k = end + 1
                while k < v.count, v[k] < peak { right = min(right, v[k]); k += 1 }
                if peak - max(left, right) >= 0.06 {
                    var from = i, to = end
                    while from > 1, v[from - 1] >= peak - 0.03 { from -= 1 }
                    while to < count, v[to + 1] >= peak - 0.03 { to += 1 }
                    found.append(Fuss(x: (CGFloat(from + to) / 2 - 0.5) / CGFloat(count), y: peak, breite: CGFloat(to - from + 1) / CGFloat(count)))
                }
            }
            i = end + 1
        }
        return found.isEmpty ? [Fuss(x: 0.5, y: 1, breite: 0.5)] : found
    }

    private static let side = 160

    /// Bild auf 160 mal 160 Punkte verkleinert, als Rot, Grün, Blau, Deckung.
    private static func punkte(_ image: CGImage) -> [UInt8]? {
        var pixels = [UInt8](repeating: 0, count: side * side * 4)
        let drawn = pixels.withUnsafeMutableBytes { raw -> Bool in
            guard let context = CGContext(data: raw.baseAddress, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side * 4,
                                          space: CGColorSpaceCreateDeviceRGB(),
                                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            context.draw(image, in: CGRect(x: 0, y: 0, width: side, height: side))
            return true
        }
        return drawn ? pixels : nil
    }
}

/// Merkt sich freigestellte Stücke, solange die App läuft. Bei wenig Speicher räumt das iPhone sie weg.
@MainActor
enum Bildlager {
    private final class Fach {
        let foto: FreiesFoto
        init(_ foto: FreiesFoto) { self.foto = foto }
    }

    private static let lager: NSCache<NSString, Fach> = {
        let cache = NSCache<NSString, Fach>()
        cache.countLimit = 30
        return cache
    }()

    static func holen(_ key: String) -> FreiesFoto? { key.isEmpty ? nil : lager.object(forKey: key as NSString)?.foto }

    static func legen(_ foto: FreiesFoto, _ key: String) {
        if !key.isEmpty { lager.setObject(Fach(foto), forKey: key as NSString) }
    }

    /// Nach „Alle Daten löschen“.
    static func leeren() { lager.removeAllObjects() }
}

/// Das Foto eines Stücks: woher es kommt und welche Schadstellen darauf leuchten.
struct StueckFoto {
    private enum Quelle {
        case bild(UIImage)
        case daten(Data)
        case beispiel(Beispielstueck)
        case keins
    }

    private var quelle: Quelle
    /// Kennung zum Merken; leer = nicht merken (frisches Foto).
    let key: String
    /// Zeichen der Art, wenn es kein Foto gibt.
    var symbol = "shippingbox"

    init(image: UIImage) {
        quelle = .bild(image)
        key = ""
    }

    init(find: Find) {
        quelle = find.photo.map(Quelle.daten) ?? .keins
        key = "\(find.id.uuidString)-\(find.photo?.count ?? 0)"
        symbol = find.analysis?.object.categorySymbol ?? "shippingbox"
    }

    init(piece: Piece) {
        quelle = piece.photo.map(Quelle.daten) ?? .keins
        key = "\(piece.id.uuidString)-\(piece.photo?.count ?? 0)"
        symbol = "chair.lounge"
    }

    init(beispiel: Beispielstueck) {
        quelle = .beispiel(beispiel)
        key = "beispiel-\(beispiel.rawValue)"
    }

    var fehlt: Bool { if case .keins = quelle { return true } else { return false } }

    /// Ohne Warten: Beispiele und schon freigestellte Stücke.
    @MainActor
    var sofort: FreiesFoto? {
        if case .beispiel(let sample) = quelle { return sample.frei }
        return Bildlager.holen(key)
    }

    /// Freistellen; gelingt es nicht, steht das ganze Foto da.
    @MainActor
    func laden() async -> FreiesFoto? {
        if let sofort { return sofort }
        let image: UIImage?
        switch quelle {
        case .bild(let photo): image = photo
        case .daten(let data): image = UIImage(data: data)
        case .beispiel, .keins: image = nil
        }
        guard let image else { return nil }
        let cut = await Freisteller.cut(image)
        guard !Task.isCancelled else { return nil }
        let result = cut ?? FreiesFoto(image: ImagePrep.resized(image, maxSide: 1200), box: CGRect(x: 0, y: 0, width: 1, height: 1),
                                       fuesse: [Fuss(x: 0.5, y: 1, breite: 0.96)], frei: false)
        Bildlager.legen(result, key)
        return result
    }
}

/// Stück auf dem weißen Brett. Es steht auf seinem Preisteil, ist schmaler als er und ragt nie über das Brett hinaus.
struct StueckAufBrett: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var scheme
    let foto: StueckFoto
    /// Farbiger Preisteil; `nil` = noch kein Wert, das Brett bleibt weiß.
    var teil: Preisteil?
    /// Mitte des Stücks als Anteil der Brettlänge; ohne Angabe auf dem Preisteil, sonst in der Mitte.
    var stelle: CGFloat?
    /// `false` = nur das Stück (kleine Bilder in Listen, mehrere Stücke auf einem Brett).
    var brett = true
    /// Höchste Höhe und Breite des Stücks.
    var hoehe: CGFloat
    var breite: CGFloat = 330
    var tiefe: CGFloat = 26
    var kante: CGFloat = 10
    /// Größe im Vergleich mit den anderen gezeigten Stücken (`Schaustueck.mass`).
    var mass: CGFloat = 1
    /// Das Stück setzt sich aufs Brett, dann wächst der Preisteil von seiner Mitte aus (nur beim frischen Ergebnis).
    var waechst = false
    /// Breitester Preisteil eines Vergleichs: Nach ihm richtet sich die Größe, damit das Stück beim Umschalten gleich groß bleibt.
    /// Ist der gezeigte Teil für seinen Fuß zu schmal, steht es daneben.
    var massteil: Preisteil?
    /// `true` = nur der Fuß muss auf den blauen Teil passen, das Stück darf darüber breiter sein.
    var nachFuss = false
    /// Stellen im ganzen Foto; daneben stehen die Ziffern 1, 2, 3.
    var punkte: [DamageSpot] = []

    @State private var geladen: FreiesFoto?
    @State private var geladenKey: String?
    @State private var brettDa = false
    @State private var stueckDa = false

    private var bild: FreiesFoto? { (geladenKey == foto.key ? geladen : nil) ?? foto.sofort }

    /// Höhe der ganzen Ansicht. Rechts unten bleibt Platz für die Vorderkante.
    static func hoehe(_ stueck: CGFloat, tiefe: CGFloat, kante: CGFloat) -> CGFloat { stueck + kante + tiefe * 0.4 }

    var body: some View {
        let ruhig = !waechst || reduceMotion
        GeometryReader { geo in
            let size = groesse(geo.size.width)
            let mitte = standort(size, geo.size.width)
            let halb = min(size.width / 2 + (brett ? 6 : 0), geo.size.width / 2)
            ZStack(alignment: .bottomLeading) {
                if brett {
                    if scheme == .dark { licht(size) }
                    Preisbrett(teil: gezeigt(ruhig), tiefe: brettTiefe(size), kante: kante)
                }
                stueck(size)
                    .padding(.bottom, brett ? kante + abstand(size) : 0)
                    .offset(x: min(max(mitte, halb), geo.size.width - halb) - size.width / 2, y: ruhig || stueckDa ? 0 : -12)
                    .opacity(ruhig || stueckDa ? 1 : 0)
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .bottomLeading)
        }
        .frame(maxWidth: .infinity)
        .frame(height: brett ? Self.hoehe(hoehe, tiefe: tiefe, kante: kante) : hoehe)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("vitrine.photo.a11y"))
        .task(id: foto.key) {
            let result = await foto.laden()
            guard !Task.isCancelled else { return }
            geladen = result
            geladenKey = foto.key
        }
        .onAppear {
            guard !ruhig else { return }
            withAnimation(.easeOut(duration: 0.3)) { stueckDa = true }
            withAnimation(.easeOut(duration: 0.5).delay(0.25)) { brettDa = true }
        }
    }

    /// Vor dem Wachsen ist der Preisteil auf seine Mitte zusammengezogen.
    private func gezeigt(_ ruhig: Bool) -> Preisteil? {
        guard let teil, !ruhig, !brettDa else { return teil }
        return Preisteil(von: teil.mitte, bis: teil.mitte, art: teil.art)
    }

    // MARK: Ort

    /// Mitte des Stücks in Punkten.
    private func standort(_ size: CGSize, _ platz: CGFloat) -> CGFloat {
        if let stelle { return stelle * platz }
        guard let teil else { return platz / 2 }
        guard massteil != nil, let bild else { return teil.mitte * platz }
        let links = bild.fuesse.map { $0.x - $0.breite / 2 }.min() ?? 0
        let rechts = bild.fuesse.map { $0.x + $0.breite / 2 }.max() ?? 1
        return Self.stand(teil, stueck: size.width, fussLinks: links, fussRechts: rechts, platz: platz)
    }

    /// Abstand des Fußes vom blauen Teil, wenn das Stück daneben steht.
    static let daneben: CGFloat = 14

    /// Auf dem Preisteil, solange neben dem Fuß (Anteile der Breite `stueck`) noch Blau zu sehen ist; sonst direkt daneben auf der freieren Seite.
    static func stand(_ teil: Preisteil, stueck: CGFloat, fussLinks: CGFloat, fussRechts: CGFloat, platz: CGFloat) -> CGFloat {
        let kanten = Preisteil.kanten(von: teil.von, bis: teil.bis, breite: platz)
        let fuss = (fussRechts - fussLinks) * stueck
        if fuss <= (kanten.rechts - kanten.links) * anteil { return (kanten.links + kanten.rechts) / 2 }
        if platz - kanten.rechts >= kanten.links { return kanten.rechts + daneben + (0.5 - fussLinks) * stueck }
        return kanten.links - daneben - (fussRechts - 0.5) * stueck
    }

    // MARK: Maße

    /// So breit darf das Stück im Verhältnis zu seinem blauen Teil sein.
    static let anteil: CGFloat = 0.84
    /// Kleiner als die Hälfte wird kein Stück, sonst erkennt man es nicht mehr. Der Fuß bleibt auch dann schmaler als eine schmale Spanne.
    static let kleinstes: CGFloat = 0.5

    /// Verkleinerung eines Stücks der Breite `stueck`, damit links und rechts von ihm Blau zu sehen bleibt. Eigene Beträge (schwarz) sind
    /// keine Spanne und ändern nichts.
    static func faktor(_ teil: Preisteil?, stueck: CGFloat, platz: CGFloat) -> CGFloat {
        guard let teil, teil.art != .sockel, stueck > 0, platz > 0 else { return 1 }
        let kanten = Preisteil.kanten(von: teil.von, bis: teil.bis, breite: platz)
        let ziel = (kanten.rechts - kanten.links) * anteil / stueck
        return min(max(ziel, kleinstes), 1)
    }

    /// Größe des Stücks: passt in Höhe und Breite, weit auseinander stehende Füße passen auf das Brett, und es ist schmaler als sein Preisteil.
    private func groesse(_ platz: CGFloat) -> CGSize {
        let hoch = hoehe * mass
        let breit = min(breite * mass, max(platz - 12, 1))
        guard let bild, bild.image.size.width > 0, bild.image.size.height > 0 else { return CGSize(width: min(breit, hoch * 0.7), height: hoch) }
        let size = bild.image.size
        var scale = min(hoch / size.height, breit / size.width)
        if brett, bild.spreizung > 0.01 { scale = min(scale, Self.tiefste(tiefe) * 0.86 / bild.spreizung / size.height) }
        if brett {
            let gemessen: CGFloat = nachFuss ? bild.standbreite : 1
            scale *= Self.faktor(massteil ?? teil, stueck: size.width * scale * gemessen, platz: platz)
        }
        return CGSize(width: size.width * scale, height: size.height * scale)
    }

    /// So tief darf ein Brett für weit auseinander stehende Füße höchstens werden.
    private static func tiefste(_ tiefe: CGFloat) -> CGFloat { tiefe * 2.1 }

    private func brettTiefe(_ size: CGSize) -> CGFloat {
        guard let bild else { return tiefe }
        return min(max(tiefe, bild.spreizung * size.height / 0.86), Self.tiefste(tiefe))
    }

    /// Abstand des vordersten Fußes von der Vorderkante, so dass auch der hinterste noch auf dem Brett steht.
    private func abstand(_ size: CGSize) -> CGFloat {
        let tief = brettTiefe(size)
        return min(tiefe * 0.4, max(tief * 0.1, tief * 0.96 - (bild?.spreizung ?? 0) * size.height))
    }

    // MARK: Stück

    @ViewBuilder
    private func stueck(_ size: CGSize) -> some View {
        if let bild {
            Image(uiImage: bild.image).resizable()
                .clipShape(RoundedRectangle(cornerRadius: bild.frei ? 0 : 12, style: .continuous))
                // Heller Saum, damit schwarzes Holz auf Schwarz seinen Umriss behält.
                .shadow(color: scheme == .dark && bild.frei && bild.dunkel ? Color(hex: 0xC8DEFA).opacity(0.9) : .clear, radius: 0.7)
                .frame(width: size.width, height: size.height)
                .background { schatten(bild, size) }
                .overlay { ziffern(bild, size) }
        } else if foto.fehlt {
            RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Inv.card)
                .overlay { Image(systemName: foto.symbol).font(.system(size: min(size.height * 0.34, 40))).foregroundStyle(Inv.blue) }
                .frame(width: size.width, height: size.height * 0.8)
        } else {
            Color.clear.frame(width: size.width, height: size.height)
        }
    }

    /// Mitte der Ziffer zu einer Stelle: daneben, auf der näheren Seite nach außen, damit die Stelle selbst frei bleibt.
    /// Zwei Ziffern auf derselben Seite rücken auseinander.
    static func ziffernorte(_ orte: [CGPoint], breite: CGFloat) -> [CGPoint] {
        var fertig: [CGPoint] = []
        for ort in orte {
            var ziffer = CGPoint(x: ort.x + (ort.x < breite / 2 ? -36 : 36), y: ort.y)
            for _ in fertig {
                guard let andere = fertig.first(where: { abs($0.x - ziffer.x) < 30 && abs($0.y - ziffer.y) < 30 }) else { break }
                ziffer.y = andere.y + 30
            }
            fertig.append(ziffer)
        }
        return fertig
    }

    /// Kleiner Ring an der Stelle, ein Strich, daneben die Ziffer.
    private func ziffern(_ bild: FreiesFoto, _ size: CGSize) -> some View {
        let sichtbar: [(zahl: Int, ort: CGPoint)] = punkte.indices.compactMap { index in
            guard let ort = Freisteller.place(punkte[index], in: bild.box) else { return nil }
            return (zahl: index + 1, ort: CGPoint(x: ort.x * size.width, y: ort.y * size.height))
        }
        let ziele = Self.ziffernorte(sichtbar.map { $0.ort }, breite: size.width)
        return ZStack {
            ForEach(sichtbar.indices, id: \.self) { index in
                let ort = sichtbar[index].ort, ziel = ziele[index]
                let strich = Path { path in
                    let laenge = max(hypot(ziel.x - ort.x, ziel.y - ort.y), 1)
                    path.move(to: CGPoint(x: ort.x + (ziel.x - ort.x) * 7 / laenge, y: ort.y + (ziel.y - ort.y) * 7 / laenge))
                    path.addLine(to: ziel)
                    path.addEllipse(in: CGRect(x: ort.x - 7, y: ort.y - 7, width: 14, height: 14))
                }
                strich.stroke(Inv.paper, lineWidth: 4)
                strich.stroke(Inv.ink, lineWidth: 1.5)
                Ziffer(zahl: sichtbar[index].zahl).position(ziel)
            }
        }
    }

    /// Schatten unter jedem einzelnen Fuß: schmal und dunkel, wo er aufsteht, darum herum weich und schwach. Beide sind so breit wie der Fuß, nicht pauschal breiter.
    private func schatten(_ bild: FreiesFoto, _ size: CGSize) -> some View {
        let staerke = scheme == .dark ? 1.5 : 1
        return ZStack {
            ForEach(bild.fuesse.indices, id: \.self) { index in
                let fuss = bild.fuesse[index]
                let breite = size.width * fuss.breite
                let hoehe = max(min(breite * 0.3, size.height * 0.045), 3)
                Ellipse().fill(Color(hex: 0x061C3A).opacity(0.26 * staerke))
                    .frame(width: breite * 1.25, height: hoehe * 1.5)
                    .blur(radius: max(1.5, hoehe * 0.32))
                    .position(x: size.width * fuss.x + breite * 0.08, y: size.height * fuss.y - hoehe * 0.1)
                Ellipse().fill(Color(hex: 0x061C3A).opacity(0.5 * staerke))
                    .frame(width: breite * 0.96, height: hoehe)
                    .blur(radius: max(0.8, hoehe * 0.12))
                    .position(x: size.width * fuss.x, y: size.height * fuss.y - hoehe * 0.28)
            }
        }
    }

    /// Im Dunkeln steigt vom Brett ein schwaches Licht die Wand hinauf: ein flacher Bogen, der an allen Seiten auf null ausläuft, also ohne Kante.
    private func licht(_ size: CGSize) -> some View {
        let farbe = Color(hex: 0x7EA4CE)
        let stufen: [Gradient.Stop] = [
            Gradient.Stop(color: farbe.opacity(0.2), location: 0), Gradient.Stop(color: farbe.opacity(0.13), location: 0.3),
            Gradient.Stop(color: farbe.opacity(0.05), location: 0.62), Gradient.Stop(color: farbe.opacity(0), location: 1)
        ]
        // Die obere Hälfte einer Ellipse, deren Mitte an der Hinterkante des Bretts liegt.
        return EllipticalGradient(stops: stufen, center: .center, startRadiusFraction: 0, endRadiusFraction: 0.5)
            .frame(height: size.height * 2)
            .frame(height: size.height, alignment: .top)
            .clipped()
            .padding(.bottom, kante + brettTiefe(size))
            .allowsHitTesting(false)
    }
}

/// Schwarze Ziffer im Kreis: dieselbe am Stück und an der Frage dazu.
struct Ziffer: View {
    let zahl: Int

    var body: some View {
        Text(verbatim: "\(zahl)").font(.system(size: 13, weight: .semibold)).foregroundStyle(Inv.paper)
            .frame(width: 26, height: 26)
            .background(Inv.ink, in: Circle())
            .accessibilityHidden(true)
    }
}
