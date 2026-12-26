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
    }

    /// Größe des Belegs im Rahmen, und so viel Rand bleibt links und rechts vom Text.
    static let groesse = CGSize(width: 269, height: 168), rand: CGFloat = 16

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
        // Eine kurze Zeile wird nicht riesig: höchstens 17 Punkt hoch.
        let hoehen = dabei.map(\.height).sorted()
        let hoehe = max(hoehen.isEmpty ? erste.height : hoehen[hoehen.count / 2], 1)
        var massstab = min(faktor, 17 / hoehe)
        // Fehlt unten nur wenig, wird das Bild etwas kleiner, statt die letzte Zeile anzuschneiden.
        let passend = (groesse.height - 20) / max(unten - oben, 1)
        if passend < massstab, passend > massstab * 0.8, passend * hoehe >= 13 { massstab = passend }
        let breite = groesse.width / massstab
        // Bleibt links und rechts Platz, steht der Text mittig, sonst am linken Rand.
        let links = passend == massstab ? (breite - text.width) / 2 : rand / massstab
        let feld = CGRect(x: text.minX - links, y: oben - 10 / massstab, width: breite, height: groesse.height / massstab)
        let mitten = Set(dabei.map { (($0.midY - feld.minY) / feld.height * 1000).rounded() / 1000 }).filter { $0 > 0.03 && $0 < 0.97 }.sorted()
        return Lage(winkel: mitte, feld: feld, zeilen: mitten)
    }

    /// Zeichnet den Ausschnitt dreifach so fein wie im Rahmen. Neben dem Papier bleibt, was auf dem Foto war; außerhalb des Fotos weiß.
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
        return Blick(bild: zeichne(bild, l), zeilen: l.zeilen)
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

/// Der Lesemoment: Der eigene Beleg liegt im selben Eckrahmen wie vorher das Suchbild, ein Markerbalken läuft über seine Zeilen.
/// „Bewegung reduzieren“: Er steht auf der mittleren Zeile still.
struct LeseBild: View {
    let blick: Leseblick.Blick?
    /// Ohne den Markerbalken liegt nur das eigene Foto im Rahmen.
    var mitMarker = true
    @State private var laeuft = false
    @Environment(\.accessibilityReduceMotion) private var ruhig

    private static let farbe = Color(red: 0xCF / 255, green: 0xE8 / 255, blue: 0xF1 / 255)

    private var still: Bool { ruhig || Foto.an }

    /// Mitte des Balkens am Anfang, am Ende und im Stillstand, in Punkten.
    private var weg: (anfang: CGFloat, ende: CGFloat, mitte: CGFloat) {
        let h = Leseblick.groesse.height, z = blick?.zeilen ?? []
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
        .frame(width: Leseblick.groesse.width, height: Leseblick.groesse.height)
        .compositingGroup()
        .clipShape(RoundedRectangle(cornerRadius: stil.radiusPapier, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: stil.radiusPapier, style: .continuous).strokeBorder(Color(red: 0xB5 / 255, green: 0xCD / 255, blue: 0xD3 / 255), lineWidth: 1))
        .frame(width: SucherBild.breite, height: SucherBild.hoehe)
        .overlay { Sucherecken().stroke(stil.akzent, style: StrokeStyle(lineWidth: 3, lineCap: .round)).padding(1.5) }
        .accessibilityHidden(true)
    }
}
