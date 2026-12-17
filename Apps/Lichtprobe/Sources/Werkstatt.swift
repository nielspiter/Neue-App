import SwiftUI
import SwiftData
import CoreImage
import Photos
import PhotosUI
import UIKit

/// Ein Eintrag im Archiv: kleine Vorher-/Nachher-Bilder und die gefundenen Punkte. Bleibt auf dem Gerät.
@Model
final class Abzug {
    var datum: Date
    @Attribute(.externalStorage) var vorher: Data
    @Attribute(.externalStorage) var nachher: Data
    /// Befund-Arten (rawValue von `BefundArt`), in der Reihenfolge der Liste.
    var punkte: [String]

    init(datum: Date = .now, vorher: Data, nachher: Data, punkte: [String]) {
        self.datum = datum
        self.vorher = vorher
        self.nachher = nachher
        self.punkte = punkte
    }
}

/// Gratis-Befunde pro Kalenderwoche (SOLL.md Abschnitt 3). Reine Logik, damit sie getestet werden kann.
struct WochenKontingent {
    static let wocheKey = "lichtprobe.woche"
    static let zahlKey = "lichtprobe.wochenZahl"

    let defaults: UserDefaults
    var grenze = AppRecipe.gratisProWoche
    var kalender = Calendar(identifier: .iso8601)

    func wocheID(_ datum: Date) -> String {
        let c = kalender.dateComponents([.yearForWeekOfYear, .weekOfYear], from: datum)
        return "\(c.yearForWeekOfYear ?? 0)-\(c.weekOfYear ?? 0)"
    }

    func verbraucht(_ jetzt: Date = .now) -> Int {
        defaults.string(forKey: Self.wocheKey) == wocheID(jetzt) ? defaults.integer(forKey: Self.zahlKey) : 0
    }

    func uebrig(_ jetzt: Date = .now) -> Int { max(0, grenze - verbraucht(jetzt)) }

    func zaehle(_ jetzt: Date = .now) {
        let n = verbraucht(jetzt) + 1
        defaults.set(wocheID(jetzt), forKey: Self.wocheKey)
        defaults.set(n, forKey: Self.zahlKey)
    }
}

/// Texte zu einem Befund, knapp wie ein Laborant.
enum BefundText {
    static func titel(_ art: BefundArt) -> String { T("befund.\(art.rawValue)") }

    static func wert(_ b: Befund) -> String {
        switch b.art {
        case .horizont: return T("wert.grad", abs(b.wert).oneDecimal)
        case .dunkel, .hell, .gesichtImSchatten: return T("wert.stufen", b.wert.stufe)
        case .zuBlau: return T("wert.waermer")
        case .zuWarm: return T("wert.kuehler")
        case .unscharf: return T("wert.unscharf")
        }
    }

    /// Ergebnis-Zeile nach dem Richten, z. B. „Horizont 2,4° gekippt – gerade gerichtet.“
    /// Zeile im Ergebnis: ehrlich „gelassen“, wenn ein Farbstich nicht gerichtet wurde.
    static func ergebnis(_ b: Befund, korrektur: Korrektur) -> String {
        if b.art.istFarbe && korrektur.waerme == 0 { return T("fertig.farbeGelassen", titel(b.art)) }
        return erledigt(b)
    }

    static func erledigt(_ b: Befund) -> String {
        switch b.art {
        case .horizont: return T("fertig.horizont", abs(b.wert).oneDecimal)
        case .dunkel: return T("fertig.dunkel", b.wert.stufe)
        case .hell: return T("fertig.hell", b.wert.stufe)
        case .gesichtImSchatten: return T("fertig.gesicht", b.wert.stufe)
        case .zuBlau: return T("fertig.zuBlau")
        case .zuWarm: return T("fertig.zuWarm")
        case .unscharf: return T("fertig.unscharf")
        }
    }

    /// Beschriftung der fünf Streifen.
    static let streifen = ["−1", "−½", "0", "+½", "+1"]
}

extension Double {
    /// Blendenstufen mit Halben als Bruch, z. B. „1½“.
    var stufe: String {
        let ganz = Int(self.rounded(.down))
        let halb = self - Double(ganz) >= 0.25
        if ganz == 0 { return halb ? "½" : "0" }
        return halb ? "\(ganz)½" : "\(ganz)"
    }
}

/// Lädt, misst, richtet und sichert Bilder. Alles auf dem Gerät.
enum Bildwerk {
    static let labor = Labor()

    /// Bild aus Fotodaten, mit richtiger Ausrichtung.
    static func bild(aus daten: Data) -> CIImage? {
        CIImage(data: daten, options: [.applyOrientationProperty: true])
    }

    /// Verkleinert ein Bild auf die längste Kante `kante`.
    static func verkleinert(_ bild: CIImage, kante: CGFloat) -> CIImage {
        let lang = max(bild.extent.width, bild.extent.height)
        guard lang > kante else { return bild }
        let s = kante / lang
        let out = bild.transformed(by: CGAffineTransform(scaleX: s, y: s))
        return out.transformed(by: CGAffineTransform(translationX: -out.extent.minX, y: -out.extent.minY))
    }

    static func ui(_ bild: CIImage) -> UIImage? {
        guard let cg = labor.context.createCGImage(bild, from: bild.extent) else { return nil }
        return UIImage(cgImage: cg)
    }

    static func jpeg(_ bild: CIImage, qualitaet: CGFloat = 0.92) -> Data? {
        ui(bild)?.jpegData(compressionQuality: qualitaet)
    }

    /// Sichert ein Bild als neues Foto (Original bleibt unverändert). Fragt nur nach dem Recht zum Hinzufügen.
    static func inFotosSichern(_ daten: Data) async -> Bool {
        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard status == .authorized || status == .limited else { return false }
        do {
            try await PHPhotoLibrary.shared().performChanges {
                PHAssetCreationRequest.forAsset().addResource(with: .photo, data: daten, options: nil)
            }
            return true
        } catch {
            return false
        }
    }

    /// Beispielbild für Bildschirmfotos und Vorschauen: Meer mit gekipptem Horizont, Person im Schatten, leichter Blaustich.
    static func beispiel() -> CIImage {
        let groesse = CGSize(width: 1200, height: 900)
        let bild = UIGraphicsImageRenderer(size: groesse).image { ctx in
            let c = ctx.cgContext
            UIColor(red: 0.55, green: 0.66, blue: 0.78, alpha: 1).setFill()
            c.fill(CGRect(origin: .zero, size: groesse))
            let meer = UIBezierPath()
            meer.move(to: CGPoint(x: 0, y: 520))
            meer.addLine(to: CGPoint(x: 1200, y: 470))
            meer.addLine(to: CGPoint(x: 1200, y: 900))
            meer.addLine(to: CGPoint(x: 0, y: 900))
            meer.close()
            UIColor(red: 0.27, green: 0.37, blue: 0.47, alpha: 1).setFill()
            meer.fill()
            UIColor(red: 0.86, green: 0.85, blue: 0.78, alpha: 1).setFill()
            c.fillEllipse(in: CGRect(x: 820, y: 150, width: 110, height: 110))
            UIColor(red: 0.12, green: 0.14, blue: 0.17, alpha: 1).setFill()
            c.fill(CGRect(x: 360, y: 300, width: 90, height: 330))
        }
        return CIImage(image: bild) ?? CIImage(color: .gray).cropped(to: CGRect(origin: .zero, size: groesse))
    }
}

/// Das gerade geprüfte Foto (Reiter „Licht“).
@MainActor
@Observable
final class Pruefung {
    var original: CIImage?
    var vorschau: CIImage?
    var vorschauBild: UIImage?
    var messung: Messung?
    var befunde: [Befund] = []
    var korrektur = Korrektur()
    var gerichtet: UIImage?
    var zeit: Date?
    var arbeitet = false

    var hatFoto: Bool { vorschauBild != nil }

    func laden(_ bild: CIImage) {
        arbeitet = true
        original = bild
        let klein = Bildwerk.verkleinert(bild, kante: 1400)
        vorschau = klein
        vorschauBild = Bildwerk.ui(klein)
        let m = Bildwerk.labor.messen(klein)
        messung = m
        befunde = BefundRegeln.befunde(aus: m)
        korrektur = Korrektur.vorschlag(fuer: befunde, mitFarbe: false)
        gerichtet = nil
        zeit = .now
        arbeitet = false
    }

    /// Wendet die aktuelle Korrektur auf die Vorschau an.
    func richten() {
        guard let vorschau else { return }
        gerichtet = Bildwerk.ui(Bildwerk.labor.anwenden(korrektur, auf: vorschau))
    }

    /// Volle Auflösung für „In Fotos sichern“ und „Teilen“.
    func vollbild() -> Data? {
        guard let original else { return nil }
        return Bildwerk.jpeg(Bildwerk.labor.anwenden(korrektur, auf: original))
    }

    func zuruecksetzen() {
        original = nil; vorschau = nil; vorschauBild = nil; messung = nil
        befunde = []; korrektur = Korrektur(); gerichtet = nil; zeit = nil
    }

    /// Kleiner Archiv-Eintrag.
    func abzug() -> Abzug? {
        guard let vorschau else { return nil }
        let klein = Bildwerk.verkleinert(vorschau, kante: 480)
        guard let vor = Bildwerk.jpeg(klein, qualitaet: 0.8),
              let nach = Bildwerk.jpeg(Bildwerk.labor.anwenden(korrektur, auf: klein), qualitaet: 0.8) else { return nil }
        return Abzug(vorher: vor, nachher: nach, punkte: befunde.map(\.art.rawValue))
    }
}
