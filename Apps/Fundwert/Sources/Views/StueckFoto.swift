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

    /// Ort im ursprünglichen Foto auf den Ausschnitt umrechnen; `nil`, wenn er außerhalb liegt.
    func place(_ spot: DamageSpot) -> CGPoint? { Freisteller.place(spot, in: box) }

    /// Höhenunterschied zwischen vorderstem und hinterstem Fuß als Anteil der Höhe.
    var spreizung: CGFloat { (fuesse.map(\.y).max() ?? 1) - (fuesse.map(\.y).min() ?? 1) }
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
        // Nur Bildschirmfotos: Der Simulator kann nicht freistellen. Für die drei Beispielfotos liegt das Ergebnis bei
        // (Vase quadratisch, Stuhl hochkant, Uhr quer).
        if UserDefaults.standard.bool(forKey: "seedDemo") {
            let ratio = image.size.width / max(image.size.height, 1)
            let sample: Beispielstueck = ratio > 1.2 ? .uhr : ratio < 0.8 ? .stuhl : .vase
            return sample.frei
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
    var spots: [DamageSpot] = []
    /// Schadstellen leuchten, solange „beschädigt“ gewählt ist.
    var showsSpots = false

    init(image: UIImage, spots: [DamageSpot] = [], showsSpots: Bool = false) {
        quelle = .bild(image)
        key = ""
        self.spots = spots
        self.showsSpots = showsSpots
    }

    init(find: Find, showsSpots: Bool = false) {
        quelle = find.photo.map(Quelle.daten) ?? .keins
        key = "\(find.id.uuidString)-\(find.photo?.count ?? 0)"
        symbol = find.analysis?.object.categorySymbol ?? "shippingbox"
        spots = find.analysis?.visibleSpots ?? []
        self.showsSpots = showsSpots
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

/// Stück auf seinem Brett. Das Brett ist so breit wie die Fläche, der Sockel etwas schmaler.
/// `art == nil`: kein Brett (Wert offen), das Stück steht frei.
struct StueckAufBrett: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var scheme
    let foto: StueckFoto
    var art: Preisbrett.Art? = .glas
    /// Höchste Höhe und Breite des Stücks.
    var hoehe: CGFloat
    var breite: CGFloat = 330
    var tiefe: CGFloat = 44
    var kante: CGFloat = 13
    /// Brett wächst von der Mitte, danach setzt sich das Stück darauf (nur beim frischen Ergebnis).
    var waechst = false

    @State private var geladen: FreiesFoto?
    @State private var geladenKey: String?
    @State private var brettDa = false
    @State private var stueckDa = false

    private var bild: FreiesFoto? { (geladenKey == foto.key ? geladen : nil) ?? foto.sofort }

    var body: some View {
        let ruhig = !waechst || reduceMotion
        ZStack(alignment: .bottom) {
            if let art {
                Preisbrett(art: art, tiefe: brettTiefe, kante: kante)
                    .frame(maxWidth: art == .sockel ? 190 : .infinity)
                    .scaleEffect(x: ruhig || brettDa ? 1 : 0.04)
            }
            stueck
                .padding(.bottom, art == nil ? 6 : kante + abstand)
                .opacity(ruhig || stueckDa ? 1 : 0)
                .offset(y: ruhig || stueckDa ? 0 : -12)
        }
        .frame(maxWidth: .infinity, alignment: .bottom)
        .frame(height: hoehe + (art == nil ? 6 : kante + tiefe * 0.36), alignment: .bottom)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(foto.showsSpots && !foto.spots.isEmpty
            ? T("vitrine.spot.a11y", foto.spots.map(\.label).joined(separator: ", ")) : T("vitrine.photo.a11y"))
        .animation(reduceMotion ? nil : .easeOut(duration: 0.25), value: foto.showsSpots)
        .task(id: foto.key) {
            let result = await foto.laden()
            guard !Task.isCancelled else { return }
            geladen = result
            geladenKey = foto.key
        }
        .onAppear {
            guard !ruhig else { return }
            withAnimation(.easeOut(duration: 0.5)) { brettDa = true }
            withAnimation(.easeOut(duration: 0.3).delay(0.45)) { stueckDa = true }
        }
    }

    // MARK: Maße

    /// Größe des Stücks: passt in Höhe und Breite, und seine Füße passen auf das Brett.
    private var groesse: CGSize {
        guard let bild, bild.image.size.width > 0, bild.image.size.height > 0 else { return CGSize(width: min(breite, hoehe * 0.7), height: hoehe) }
        let size = bild.image.size
        var scale = min(hoehe / size.height, breite / size.width)
        if art != nil, bild.spreizung > 0.01 { scale = min(scale, Self.tiefste(tiefe) * 0.86 / bild.spreizung / size.height) }
        return CGSize(width: size.width * scale, height: size.height * scale)
    }

    /// So tief darf ein Brett für weit auseinander stehende Füße höchstens werden.
    private static func tiefste(_ tiefe: CGFloat) -> CGFloat { tiefe * 2.1 }

    private var brettTiefe: CGFloat {
        guard let bild else { return tiefe }
        return min(max(tiefe, bild.spreizung * groesse.height / 0.86), Self.tiefste(tiefe))
    }

    /// Abstand des vordersten Fußes von der Vorderkante, so dass auch der hinterste noch auf dem Brett steht.
    private var abstand: CGFloat {
        let spread = (bild?.spreizung ?? 0) * groesse.height
        return min(brettTiefe * 0.36, max(brettTiefe * 0.1, brettTiefe * 0.96 - spread))
    }

    // MARK: Stück

    @ViewBuilder
    private var stueck: some View {
        let size = groesse
        if let bild {
            let dunkel = scheme == .dark && bild.frei
            Image(uiImage: bild.image).resizable()
                .clipShape(RoundedRectangle(cornerRadius: bild.frei ? 0 : 12, style: .continuous))
                // Heller Saum, damit schwarzes Holz auf Schwarz seinen Umriss behält.
                .shadow(color: dunkel && bild.dunkel ? Color(hex: 0xC8DEFA).opacity(0.9) : .clear, radius: 0.7)
                .overlay { marks(bild) }
                .frame(width: size.width, height: size.height)
                .background { if dunkel { licht(size, stark: bild.dunkel) } }
                .background { schatten(bild, size) }
        } else if foto.fehlt {
            RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Inv.card)
                .overlay { Image(systemName: foto.symbol).font(.system(size: min(size.height * 0.34, 40))).foregroundStyle(Inv.blue) }
                .frame(width: size.width, height: size.height * 0.8)
        } else {
            Color.clear.frame(width: size.width, height: size.height)
        }
    }

    /// Weicher Schatten unter jedem einzelnen Fuß.
    private func schatten(_ bild: FreiesFoto, _ size: CGSize) -> some View {
        ZStack {
            ForEach(bild.fuesse.indices, id: \.self) { index in
                let fuss = bild.fuesse[index]
                Ellipse().fill(Color(hex: 0x061C3A).opacity(scheme == .dark ? 0.7 : 0.5))
                    .frame(width: size.width * fuss.breite + size.height * 0.05, height: max(size.height * (fuss.breite < 0.12 ? 0.032 : 0.045), 3))
                    .blur(radius: max(1.2, size.height * 0.009))
                    .position(x: size.width * fuss.x + size.height * 0.012, y: size.height * fuss.y)
            }
        }
    }

    /// Im Dunkeln steht das Stück vor einem weichen Licht.
    private func licht(_ size: CGSize, stark: Bool) -> some View {
        let radius = size.height * 0.66
        return RadialGradient(colors: [Color(hex: 0x7EA4CE).opacity(stark ? 0.7 : 0.3), Color(hex: 0x7EA4CE).opacity(0)],
                              center: .center, startRadius: 0, endRadius: radius)
            .frame(width: radius * 2, height: radius * 2)
            .allowsHitTesting(false)
    }

    private func marks(_ bild: FreiesFoto) -> some View {
        GeometryReader { geo in
            if foto.showsSpots {
                ForEach(foto.spots, id: \.self) { spot in
                    if let point = bild.place(spot) {
                        Leuchtpunkt().position(x: point.x * geo.size.width, y: point.y * geo.size.height)
                    }
                }
            }
        }
        .allowsHitTesting(false)
    }
}

/// Ring mit Kern, der ruhig aufleuchtet. Bei „Bewegung reduzieren“ steht er still.
private struct Leuchtpunkt: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var grown = false

    var body: some View {
        ZStack {
            Circle().fill(Inv.warn.opacity(0.28)).frame(width: 44, height: 44)
                .scaleEffect(grown ? 1.25 : 0.9)
            Circle().stroke(.white, lineWidth: 3).frame(width: 24, height: 24)
            Circle().fill(Inv.warn).frame(width: 18, height: 18)
        }
        .onAppear {
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) { grown = true }
        }
    }
}
