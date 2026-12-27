import SwiftUI
import UIKit
import PDFKit
import Vision

/// Der Blick auf den eigenen Beleg, während er gelesen wird: gerade gerückt und auf die Zeilen mit den Angaben zugeschnitten. Er dient nur dem
/// Bild; gelesen und gerechnet wird davon unabhängig in `DokumentLeser`.
/// Datenschutz: nur im Arbeitsspeicher, nie gespeichert, nie übertragen.
enum Leseblick {
    /// Eine Zeile auf dem Foto mit drei ihrer Ecken (Pixel des aufrechten Bildes, Ursprung oben links).
    struct Zeile: Equatable, Sendable {
        var text: String
        /// Ecke oben links, oben rechts und unten links, vom Text aus gesehen.
        var links: CGPoint
        var rechts: CGPoint
        var unten: CGPoint

        var breite: CGFloat { hypot(rechts.x - links.x, rechts.y - links.y) }
        var winkel: CGFloat { atan2(rechts.y - links.y, rechts.x - links.x) }
        fileprivate var ecken: [CGPoint] {
            [links, rechts, unten, CGPoint(x: rechts.x + unten.x - links.x, y: rechts.y + unten.y - links.y)]
        }
    }

    /// Fertiges Bild für den Rahmen und die Mitte jeder Zeile darin (0 oben, 1 unten).
    struct Blick {
        let bild: UIImage
        let zeilen: [CGFloat]
    }

    /// Welcher Teil des Fotos gezeigt wird: das Foto um `winkel` zurückgedreht, davon das Rechteck `feld`.
    struct Lage: Equatable {
        var winkel: CGFloat
        var feld: CGRect
        var zeilen: [CGFloat]
        /// Linker und rechter Rand des Texts im Ausschnitt (0 bis 1).
        var textLinks: CGFloat = 0, textRechts: CGFloat = 1
    }

    /// Größe des Belegs im Rahmen auf einem iPhone von 402 Breite, und so viel Rand bleibt links und rechts vom Text.
    static let groesse = CGSize(width: 362, height: 262), rand: CGFloat = 16

    private static let wort = "^(?:isin|wkn|stück|stk|nominale|anzahl|kurs|ausführung|kurswert|schlu(?:ss|ß)tag|handels|valuta|zahltag|provision|\\w*gebühr|\\w*entgelt|"
        + "brutto|ausmachend|gesamt|kapital|kest|soli|kirchen|quellen|zu ihren|zu ihrer|dividende|wertpapier)"

    static func istAngabe(_ text: String) -> Bool {
        text.trimmingCharacters(in: .whitespaces).lowercased().range(of: wort, options: .regularExpression) != nil
    }

    /// Rein, damit sie sich prüfen lässt: Neigung aus den längsten Zeilen, Ausschnitt über die Zeilen mit Angaben, volle Breite des Texts, oben
    /// angelegt. `nil` ohne Zeilen.
    static func lage(_ alle: [Zeile]) -> Lage? {
        let lang = alle.filter { $0.breite > 1 }.sorted { $0.breite > $1.breite }
        guard !lang.isEmpty else { return nil }
        let winkel = lang.prefix(max(3, lang.count / 3)).map(\.winkel).sorted()
        let mitte = winkel[winkel.count / 2]
        let gerade = CGAffineTransform(rotationAngle: -mitte)
        let felder = alle.map { zeile -> (text: String, r: CGRect) in
            let punkte = zeile.ecken.map { $0.applying(gerade) }
            let x = punkte.map(\.x), y = punkte.map(\.y)
            let links = x.min() ?? 0, rechts = x.max() ?? 0, oben = y.min() ?? 0, unten = y.max() ?? 0
            return (text: zeile.text, r: CGRect(x: links, y: oben, width: rechts - links, height: unten - oben))
        }
        let angaben = felder.filter { istAngabe($0.text) }.map { $0.r }
        guard let erste = angaben.min(by: { $0.minY < $1.minY }) ?? felder.map({ $0.r }).min(by: { $0.minY < $1.minY }) else { return nil }
        // Die Werte stehen oft als eigene Stücke rechts daneben: Was auf derselben Höhe liegt, gehört dazu.
        let oben = erste.minY, unten = (angaben.map(\.maxY).max() ?? erste.maxY)
        let dabei = felder.map { $0.r }.filter { $0.midY >= oben && $0.midY <= unten }
        let text = dabei.reduce(erste) { $0.union($1) }
        let faktor = (groesse.width - 2 * rand) / max(text.width, 1)
        // Eine kurze Zeile wird nicht riesig: höchstens 21 Punkt hoch.
        let hoehen = dabei.map(\.height).sorted()
        let hoehe = max(hoehen.isEmpty ? erste.height : hoehen[hoehen.count / 2], 1)
        var massstab = min(faktor, 21 / hoehe)
        // Fehlt unten nur wenig, wird das Bild etwas kleiner, statt die letzte Zeile anzuschneiden.
        let passend = (groesse.height - 20) / max(unten - oben, 1)
        if passend < massstab, passend > massstab * 0.8, passend * hoehe >= 13 { massstab = passend }
        let breite = groesse.width / massstab
        // Bleibt links und rechts Platz, steht der Text mittig, sonst am linken Rand.
        let links = passend == massstab ? (breite - text.width) / 2 : rand / massstab
        let feld = CGRect(x: text.minX - links, y: oben - 10 / massstab, width: breite, height: groesse.height / massstab)
        let mitten = Set(dabei.map { (($0.midY - feld.minY) / feld.height * 1000).rounded() / 1000 }).filter { $0 > 0.03 && $0 < 0.97 }.sorted()
        return Lage(winkel: mitte, feld: feld, zeilen: mitten, textLinks: (text.minX - feld.minX) / feld.width, textRechts: (text.maxX - feld.minX) / feld.width)
    }

    /// Zeichnet den Ausschnitt dreifach so fein wie im Rahmen. Außerhalb des Fotos weiß.
    static func zeichne(_ bild: UIImage, _ lage: Lage) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 3
        format.opaque = true
        let massstab = groesse.width / max(lage.feld.width, 1)
        return UIGraphicsImageRenderer(size: groesse, format: format).image { kontext in
            UIColor.white.setFill()
            kontext.fill(CGRect(origin: .zero, size: groesse))
            let c = kontext.cgContext
            c.interpolationQuality = .high
            c.scaleBy(x: massstab, y: massstab)
            c.translateBy(x: -lage.feld.minX, y: -lage.feld.minY)
            c.rotate(by: -lage.winkel)
            bild.draw(at: .zero)
        }
    }

    /// Ohne erkannte Zeile: die obere Hälfte der Seite in voller Breite.
    static func ganz(_ bild: UIImage) -> Blick {
        let b = max(bild.size.width, 1)
        let feld = CGRect(x: 0, y: 0, width: b, height: b * groesse.height / groesse.width)
        return Blick(bild: zeichne(bild, Lage(winkel: 0, feld: feld, zeilen: [])), zeilen: [])
    }

    static func blick(_ bild: UIImage, zeilen: [Zeile]) -> Blick {
        guard let l = lage(zeilen) else { return ganz(bild) }
        let bild0 = zeichne(bild, l), ohne = ohneKanten(l, helligkeit(bild0))
        return ohne == l ? Blick(bild: bild0, zeilen: l.zeilen) : Blick(bild: zeichne(bild, ohne), zeilen: ohne.zeilen)
    }

    /// Rückt die Seiten nach innen, wenn neben dem Papier noch der dunkle Tisch zu sehen ist. `grau`: Helligkeit des Ausschnitts, Zeile für Zeile
    /// von oben. Vom Text geht nie etwas verloren, und ohne dunklen Rand bleibt alles, wie es ist.
    static func ohneKanten(_ lage: Lage, _ grau: [[UInt8]]) -> Lage {
        guard let breite = grau.first?.count, breite > 20, grau.count > 10 else { return lage }
        let sortiert = grau.joined().sorted(), papier = Double(sortiert[sortiert.count * 7 / 10])
        func dunkel(_ x: Int) -> Bool { grau.filter { Double($0[x]) < papier * 0.65 }.count * 8 > grau.count }
        let bisText = max(0, min(breite / 2, Int(lage.textLinks * CGFloat(breite)) - 1)), abText = min(breite, max(breite / 2, Int((lage.textRechts * CGFloat(breite)).rounded(.up)) + 1))
        let links = (0..<bisText).last(where: dunkel).map { min($0 + 2, bisText) } ?? 0
        let rechts = (abText..<breite).first(where: dunkel).map { max($0 - 1, abText) } ?? breite
        guard links > 0 || rechts < breite else { return lage }
        let anteil = CGFloat(rechts - links) / CGFloat(breite), anfang = CGFloat(links) / CGFloat(breite)
        var neu = lage
        neu.feld = CGRect(x: lage.feld.minX + anfang * lage.feld.width, y: lage.feld.minY, width: lage.feld.width * anteil, height: lage.feld.height * anteil)
        neu.zeilen = lage.zeilen.map { $0 / anteil }.filter { $0 < 0.97 }
        neu.textLinks = (lage.textLinks - anfang) / anteil
        neu.textRechts = (lage.textRechts - anfang) / anteil
        return neu
    }

    private static func helligkeit(_ bild: UIImage) -> [[UInt8]] {
        let b = 181, h = 131
        guard let cg = bild.cgImage else { return [] }
        var punkte = [UInt8](repeating: 255, count: b * h)
        let gelungen = punkte.withUnsafeMutableBytes { speicher -> Bool in
            guard let c = CGContext(data: speicher.baseAddress, width: b, height: h, bitsPerComponent: 8, bytesPerRow: b, space: CGColorSpaceCreateDeviceGray(),
                                    bitmapInfo: CGImageAlphaInfo.none.rawValue) else { return false }
            c.draw(cg, in: CGRect(x: 0, y: 0, width: b, height: h))
            return true
        }
        return gelungen ? (0..<h).map { Array(punkte[($0 * b)..<(($0 + 1) * b)]) } : []
    }

    /// Sucht die Zeilen mit der schnellen Texterkennung des iPhones und schneidet zu.
    static func blick(_ foto: UIImage) async -> Blick {
        let bild = DokumentLeser.aufrecht(foto, maxPixel: 1800)
        guard let cg = bild.cgImage else { return ganz(bild) }
        let zeilen = await Task.detached(priority: .userInitiated) { finde(cg) }.value
        return blick(bild, zeilen: zeilen)
    }

    private static func finde(_ bild: CGImage) -> [Zeile] {
        let anfrage = VNRecognizeTextRequest()
        anfrage.recognitionLevel = .fast
        anfrage.recognitionLanguages = ["de-DE", "en-US"]
        anfrage.usesLanguageCorrection = false
        guard (try? VNImageRequestHandler(cgImage: bild, orientation: .up, options: [:]).perform([anfrage])) != nil else { return [] }
        let b = CGFloat(bild.width), h = CGFloat(bild.height)
        func pixel(_ p: CGPoint) -> CGPoint { CGPoint(x: p.x * b, y: (1 - p.y) * h) }
        return (anfrage.results ?? []).compactMap { r in
            guard let text = r.topCandidates(1).first?.string else { return nil }
            return Zeile(text: text, links: pixel(r.topLeft), rechts: pixel(r.topRight), unten: pixel(r.bottomLeft))
        }
    }

    /// Erste Seite einer Datei, sobald sie geladen ist.
    static func ersteSeite(_ daten: Data, istPDF: Bool) -> UIImage? {
        guard istPDF else { return UIImage(data: daten) }
        guard let seite = PDFDocument(data: daten)?.page(at: 0) else { return nil }
        let rahmen = seite.bounds(for: .mediaBox), faktor = 1800 / max(rahmen.width, rahmen.height, 1)
        return seite.thumbnail(of: CGSize(width: rahmen.width * faktor, height: rahmen.height * faktor), for: .mediaBox)
    }
}

/// Der Lesemoment: Der eigene Beleg liegt in einem Eckrahmen wie vorher das Suchbild, ein Markerbalken läuft über seine Zeilen.
/// „Bewegung reduzieren“: Er steht auf der mittleren Zeile still.
struct LeseBild: View {
    let blick: Leseblick.Blick?
    /// Breite des Belegs; die Höhe folgt aus ihr.
    let breite: CGFloat
    /// So weit stehen die Ecken über den Beleg hinaus.
    let ecken: CGSize
    /// Ohne den Markerbalken liegt nur das eigene Foto im Rahmen.
    var mitMarker = true
    @State private var laeuft = false
    @Environment(\.accessibilityReduceMotion) private var ruhig

    private static let farbe = Color(red: 0xCF / 255, green: 0xE8 / 255, blue: 0xF1 / 255)

    private var hoehe: CGFloat { breite * Leseblick.groesse.height / Leseblick.groesse.width }
    private var still: Bool { ruhig || Foto.an }

    /// Mitte des Balkens am Anfang, am Ende und im Stillstand, in Punkten.
    private var weg: (anfang: CGFloat, ende: CGFloat, mitte: CGFloat) {
        let h = hoehe, z = blick?.zeilen ?? []
        func punkt(_ wert: CGFloat) -> CGFloat { min(h - 14, max(14, wert * h)) }
        guard let a = z.first, let e = z.last, z.count > 1 else { return (14, h - 14, h / 2) }
        return (punkt(a), punkt(e), punkt(z[z.count / 2]))
    }

    private var marker: some View {
        Markerstrich().fill(Self.farbe)
            .frame(height: Markerlage.hoehe)
            .padding(.horizontal, 5)
            .offset(y: (still ? weg.mitte : laeuft ? weg.ende : weg.anfang) - Markerlage.hoehe / 2)
            // Wie ein echter Textmarker: Die Schrift auf dem Foto bleibt schwarz.
            .blendMode(.multiply)
            .onAppear {
                guard !still else { return }
                withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: false)) { laeuft = true }
            }
    }

    var body: some View {
        ZStack(alignment: .top) {
            Color.white
            if let blick {
                Image(uiImage: blick.bild).resizable().transition(.opacity)
                if mitMarker { marker }
            }
        }
        .frame(width: breite, height: hoehe)
        .compositingGroup()
        .clipShape(RoundedRectangle(cornerRadius: stil.radiusPapier, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: stil.radiusPapier, style: .continuous).strokeBorder(Color(red: 0xB5 / 255, green: 0xCD / 255, blue: 0xD3 / 255), lineWidth: 1))
        .overlay {
            Sucherecken().stroke(stil.akzent, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .padding(.horizontal, 1.5 - ecken.width).padding(.vertical, 1.5 - ecken.height)
        }
        .accessibilityHidden(true)
    }
}
