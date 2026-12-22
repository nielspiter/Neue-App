import SwiftUI
import SwiftData
import CoreImage
import Photos
import PhotosUI
import CoreLocation
import ImageIO
import UniformTypeIdentifiers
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
        case .dunkel, .hell, .gesichtImSchatten: return blenden(b.wert)
        case .zuBlau: return T("wert.waermer")
        case .zuWarm: return T("wert.kuehler")
        case .unscharf: return T("wert.unscharf")
        }
    }

    /// „½ Stufe“, „1 Stufe“, „1½ Stufen“.
    static func blenden(_ wert: Double) -> String { T(wert <= 1 ? "wert.stufe" : "wert.stufen", wert.stufe) }

    /// Zeile im Ergebnis, z. B. „Horizont 2,4° gekippt – gerade gerichtet.“ Ehrlich „gelassen“, wenn die gewählte Stufe
    /// den Punkt gar nicht verändert hat.
    static func ergebnis(_ b: Befund, korrektur k: Korrektur) -> String {
        if b.reparierbar && !gerichtet(b.art, k) {
            return T(b.art.istFarbe ? "fertig.farbeGelassen" : "fertig.gelassen", titel(b.art))
        }
        return erledigt(b)
    }

    /// Hat die Korrektur diesen Punkt in die richtige Richtung verändert?
    static func gerichtet(_ art: BefundArt, _ k: Korrektur) -> Bool {
        switch art {
        case .horizont: return k.drehungGrad != 0
        case .dunkel: return k.belichtung > 0
        case .hell: return k.belichtung < 0
        case .gesichtImSchatten: return k.schatten > 0
        case .zuBlau: return k.waerme > 0
        case .zuWarm: return k.waerme < 0
        case .unscharf: return false
        }
    }

    static func erledigt(_ b: Befund) -> String {
        switch b.art {
        case .horizont: return T("fertig.horizont", abs(b.wert).oneDecimal)
        case .dunkel: return T("fertig.dunkel", blenden(b.wert))
        case .hell: return T("fertig.hell", blenden(b.wert))
        case .gesichtImSchatten: return T("fertig.gesicht", blenden(b.wert))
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

    // MARK: Fertige Datei in voller Auflösung

    /// Fertiges Foto mit den Angaben des Originals (Aufnahmedatum, Ort, Kamera) und dessen Farbraum.
    struct Datei: Sendable {
        let daten: Data
        /// „heic“ oder „jpg“.
        let endung: String
        let aufnahme: Date?
        let breitengrad: Double?
        let laengengrad: Double?
    }

    /// Richtet das Original in voller Größe. `quelle` = Originaldaten, aus denen die Angaben übernommen werden.
    /// Ein HEIC-Original bleibt HEIC (sonst oder falls das Gerät kein HEIC schreiben kann: JPEG).
    static func datei(_ k: Korrektur, original: CIImage, quelle: Data?) -> Datei? {
        let wunschraum = original.colorSpace.flatMap { $0.model == .rgb && $0.supportsOutput ? $0 : nil }
        guard let farbraum = wunschraum ?? CGColorSpace(name: CGColorSpace.sRGB),
              let roh = labor.context.createCGImage(labor.anwenden(k, auf: original), from: original.extent.integral,
                                                    format: .RGBA8, colorSpace: farbraum) else { return nil }
        let cg = ohneAlpha(roh)
        let bildquelle = quelle.flatMap { CGImageSourceCreateWithData($0 as CFData, nil) }
        let alt = bildquelle.flatMap { CGImageSourceCopyPropertiesAtIndex($0, 0, nil) as? [String: Any] } ?? [:]
        let angaben = uebernommen(alt, breite: cg.width, hoehe: cg.height)
        let typ = bildquelle.flatMap { CGImageSourceGetType($0) as String? }.flatMap { UTType($0) }
        var ziele: [UTType] = [.jpeg]
        if let typ, typ.conforms(to: .heic) || typ.conforms(to: .heif) { ziele.insert(.heic, at: 0) }
        for ziel in ziele {
            let puffer = NSMutableData()
            guard let schreiber = CGImageDestinationCreateWithData(puffer, ziel.identifier as CFString, 1, nil) else { continue }
            CGImageDestinationAddImage(schreiber, cg, angaben as CFDictionary)
            guard CGImageDestinationFinalize(schreiber), puffer.length > 0 else { continue }
            let ort = ortsangabe(alt)
            return Datei(daten: puffer as Data, endung: ziel == .heic ? "heic" : "jpg",
                         aufnahme: aufnahmeDatum(alt), breitengrad: ort?.breite, laengengrad: ort?.laenge)
        }
        return nil
    }

    /// Fotos haben keine Durchsichtigkeit; ohne diesen Schritt würde HEIC eine leere Durchsichtigkeits-Ebene mitspeichern.
    private static func ohneAlpha(_ cg: CGImage) -> CGImage {
        guard let daten = cg.dataProvider else { return cg }
        let info = CGBitmapInfo(rawValue: (cg.bitmapInfo.rawValue & ~CGBitmapInfo.alphaInfoMask.rawValue) | CGImageAlphaInfo.noneSkipLast.rawValue)
        return CGImage(width: cg.width, height: cg.height, bitsPerComponent: cg.bitsPerComponent, bitsPerPixel: cg.bitsPerPixel,
                       bytesPerRow: cg.bytesPerRow, space: cg.colorSpace ?? CGColorSpaceCreateDeviceRGB(), bitmapInfo: info,
                       provider: daten, decode: nil, shouldInterpolate: true, intent: .defaultIntent) ?? cg
    }

    /// Angaben des Originals ohne das, was nach dem Richten nicht mehr stimmt (Größe, Ausrichtung, Farbprofil, Apple-interne Verweise).
    private static func uebernommen(_ alt: [String: Any], breite: Int, hoehe: Int) -> [String: Any] {
        var neu = alt
        for key in [kCGImagePropertyPixelWidth, kCGImagePropertyPixelHeight, kCGImagePropertyProfileName, kCGImagePropertyColorModel,
                    kCGImagePropertyDepth, kCGImagePropertyHasAlpha, kCGImagePropertyMakerAppleDictionary] {
            neu[key as String] = nil
        }
        neu[kCGImagePropertyOrientation as String] = 1
        if var tiff = neu[kCGImagePropertyTIFFDictionary as String] as? [String: Any] {
            tiff[kCGImagePropertyTIFFOrientation as String] = 1
            neu[kCGImagePropertyTIFFDictionary as String] = tiff
        }
        if var exif = neu[kCGImagePropertyExifDictionary as String] as? [String: Any] {
            exif[kCGImagePropertyExifPixelXDimension as String] = breite
            exif[kCGImagePropertyExifPixelYDimension as String] = hoehe
            exif[kCGImagePropertyExifColorSpace as String] = nil
            neu[kCGImagePropertyExifDictionary as String] = exif
        }
        neu[kCGImageDestinationLossyCompressionQuality as String] = 0.95
        return neu
    }

    /// Aufnahmezeit aus den Foto-Angaben („2026:07:14 18:30:00“, wenn vorhanden mit Zeitzone).
    static func aufnahmeDatum(_ angaben: [String: Any]) -> Date? {
        guard let exif = angaben[kCGImagePropertyExifDictionary as String] as? [String: Any],
              let text = exif[kCGImagePropertyExifDateTimeOriginal as String] as? String else { return nil }
        let form = DateFormatter()
        form.locale = Locale(identifier: "en_US_POSIX")
        form.calendar = Calendar(identifier: .gregorian)
        if let zone = exif[kCGImagePropertyExifOffsetTimeOriginal as String] as? String {
            form.dateFormat = "yyyy:MM:dd HH:mm:ssXXXXX"
            if let datum = form.date(from: text + zone) { return datum }
        }
        form.dateFormat = "yyyy:MM:dd HH:mm:ss"
        return form.date(from: text)
    }

    static func ortsangabe(_ angaben: [String: Any]) -> (breite: Double, laenge: Double)? {
        guard let gps = angaben[kCGImagePropertyGPSDictionary as String] as? [String: Any],
              let breite = gps[kCGImagePropertyGPSLatitude as String] as? Double,
              let laenge = gps[kCGImagePropertyGPSLongitude as String] as? Double else { return nil }
        let sued = gps[kCGImagePropertyGPSLatitudeRef as String] as? String == "S"
        let west = gps[kCGImagePropertyGPSLongitudeRef as String] as? String == "W"
        return (breite: sued ? -breite : breite, laenge: west ? -laenge : laenge)
    }

    enum Sicherung: Sendable { case gesichert, keinRecht, fehler }

    /// Sichert als neues Foto (Original bleibt unverändert), mit Datum und Ort des Originals, damit die Kopie in Fotos daneben steht.
    /// Fragt nur nach dem Recht zum Hinzufügen.
    static func inFotosSichern(_ datei: Datei) async -> Sicherung {
        let status = await PHPhotoLibrary.requestAuthorization(for: .addOnly)
        guard status == .authorized || status == .limited else { return .keinRecht }
        do {
            try await PHPhotoLibrary.shared().performChanges {
                let anfrage = PHAssetCreationRequest.forAsset()
                anfrage.addResource(with: .photo, data: datei.daten, options: nil)
                if let aufnahme = datei.aufnahme { anfrage.creationDate = aufnahme }
                if let b = datei.breitengrad, let l = datei.laengengrad { anfrage.location = CLLocation(latitude: b, longitude: l) }
            }
            return .gesichert
        } catch {
            return .fehler
        }
    }

    // MARK: Beispiele

    /// Beispielfoto (gemeinfrei, docs/beispielfotos-lizenzen.md): Abend am Meer, absichtlich schief und zu dunkel.
    static func beispiel(_ name: String = "meer") -> CIImage {
        if let url = Bundle.main.url(forResource: "beispiel-\(name)", withExtension: "jpg"), let bild = CIImage(contentsOf: url) {
            return bild
        }
        return CIImage(color: .gray).cropped(to: CGRect(x: 0, y: 0, width: 1200, height: 900))
    }

    /// Nur für Bildschirmfotos (`-shotScan YES`): Kennzeichen „Ergebnis steht“, auf das `scripts/screenshots.sh` wartet.
    static func fotoBereit() {
        guard UserDefaults.standard.bool(forKey: "shotScan") else { return }
        let datei = FileManager.default.temporaryDirectory.appendingPathComponent("shot-result-ready")
        FileManager.default.createFile(atPath: datei.path, contents: Data())
    }

    /// Gemessene Lage des Beispielfotos (Tests: `testBeispielfotoHatBefund`), nur für Bildschirmfotos.
    static let beispielLage = Messung(helligkeit: 0, horizontGrad: -2.5, gesichtHelligkeit: nil, blauRot: 1)

    /// Fünf Fassungen eines Bildes nebeneinander (Probestreifen).
    static func fassungen(_ stufen: [Korrektur], von bild: CIImage, kante: CGFloat) -> [UIImage] {
        let klein = verkleinert(bild, kante: kante)
        return stufen.compactMap { ui(labor.anwenden($0, auf: klein)) }
    }
}

/// Das gerade geprüfte Foto (Reiter „Licht“). Gerechnet wird im Hintergrund, damit nichts hängt.
@MainActor
@Observable
final class Pruefung {
    var original: CIImage?
    /// Originaldaten, für Aufnahmedatum, Ort und Format der Kopie.
    var quelle: Data?
    var vorschau: CIImage?
    var vorschauBild: UIImage?
    var messung: Messung?
    var befunde: [Befund] = []
    var korrektur = Korrektur()
    var gerichtet: UIImage?
    var zeit: Date?
    var arbeitet = false
    /// Das Foto ließ sich nicht laden oder lesen (z. B. nur in iCloud und kein Internet).
    var ladefehler = false
    var istBeispiel = false
    private var lauf = 0
    private var fertigeDatei: (korrektur: Korrektur, datei: Bildwerk.Datei)?

    var hatFoto: Bool { vorschauBild != nil }

    /// Holt Fotodaten und prüft sie. Klappt das Laden nicht, bleibt das bisherige Foto stehen und `ladefehler` wird gesetzt.
    @discardableResult
    func laden(_ holen: () async throws -> Data?) async -> Bool {
        lauf += 1
        let dieser = lauf
        arbeitet = true
        ladefehler = false
        let daten = try? await holen()
        guard dieser == lauf else { return false }
        guard let daten, let bild = Bildwerk.bild(aus: daten) else {
            arbeitet = false
            ladefehler = true
            return false
        }
        return await pruefen(bild, quelle: daten, beispiel: false, dieser: dieser)
    }

    /// Prüft das mitgelieferte Beispielfoto (zählt nicht als Befund, kommt nicht ins Archiv).
    func beispielLaden() async {
        lauf += 1
        arbeitet = true
        ladefehler = false
        // Bildschirmfotos (`-seedDemo YES`): Horizont wie gemessen vorgeben, die Bilderkennung braucht im Simulator zu lange.
        let lage = UserDefaults.standard.bool(forKey: "seedDemo") ? Bildwerk.beispielLage : nil
        await pruefen(Bildwerk.beispiel(), quelle: nil, beispiel: true, dieser: lauf, lage: lage)
    }

    @discardableResult
    private func pruefen(_ bild: CIImage, quelle: Data?, beispiel: Bool, dieser: Int, lage: Messung? = nil) async -> Bool {
        let (klein, anzeige, m) = await Task.detached(priority: .userInitiated) {
            let klein = Bildwerk.verkleinert(bild, kante: 1400)
            return (klein, Bildwerk.ui(klein), Bildwerk.labor.messen(bild, lage: lage))
        }.value
        guard dieser == lauf else { return false }
        arbeitet = false
        guard let anzeige else { ladefehler = true; return false }
        original = bild
        self.quelle = quelle
        istBeispiel = beispiel
        vorschau = klein
        vorschauBild = anzeige
        messung = m
        befunde = BefundRegeln.befunde(aus: m)
        korrektur = Korrektur.vorschlag(fuer: befunde, mitFarbe: false)
        gerichtet = nil
        fertigeDatei = nil
        zeit = .now
        return true
    }

    /// Wendet die aktuelle Korrektur auf die Vorschau an.
    func richten() async {
        guard let vorschau else { return }
        let k = korrektur
        gerichtet = await Task.detached(priority: .userInitiated) { Bildwerk.ui(Bildwerk.labor.anwenden(k, auf: vorschau)) }.value
    }

    /// Volle Auflösung für „In Fotos sichern“ und „Teilen“ (einmal gerechnet, dann gemerkt).
    func datei() async -> Bildwerk.Datei? {
        guard let original else { return nil }
        let k = korrektur, quelle = self.quelle
        if let fertigeDatei, fertigeDatei.korrektur == k { return fertigeDatei.datei }
        let neu = await Task.detached(priority: .userInitiated) { Bildwerk.datei(k, original: original, quelle: quelle) }.value
        if let neu, korrektur == k, self.original === original { fertigeDatei = (korrektur: k, datei: neu) }
        return neu
    }

    /// Kleiner Archiv-Eintrag (1200 px, zum Ansehen und Vergleichen).
    func abzug() async -> Abzug? {
        guard let vorschau else { return nil }
        let k = korrektur
        let (vor, nach) = await Task.detached(priority: .utility) {
            let klein = Bildwerk.verkleinert(vorschau, kante: 1200)
            return (Bildwerk.jpeg(klein, qualitaet: 0.8), Bildwerk.jpeg(Bildwerk.labor.anwenden(k, auf: klein), qualitaet: 0.8))
        }.value
        guard let vor, let nach else { return nil }
        return Abzug(vorher: vor, nachher: nach, punkte: befunde.map(\.art.rawValue))
    }
}
