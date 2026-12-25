import SwiftUI
import SwiftData
import CoreImage
import CoreImage.CIFilterBuiltins
import CoreVideo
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

    /// Kleine Zeile unter dem Befund, wenn die Reparatur Grenzen hat.
    static func grenze(_ b: Befund) -> String? {
        if !b.reparierbar { return T("befund.nichtReparierbar") }
        return b.ausgebrannt ? T("befund.ausgebrannt") : nil
    }

    /// „½ Stufe“, „1 Stufe“, „1½ Stufen“.
    static func blenden(_ wert: Double) -> String { T(wert <= 1 ? "wert.stufe" : "wert.stufen", wert.stufe) }

    /// Zeile im Ergebnis, z. B. „Horizont 2,4° gekippt – gerade gerichtet.“ Ehrlich „gelassen“, wenn die gewählte Stufe
    /// den Punkt gar nicht verändert hat.
    static func ergebnis(_ b: Befund, korrektur k: Korrektur) -> String {
        if b.reparierbar && !gerichtet(b, k) {
            return T(b.art.istFarbe ? "fertig.farbeGelassen" : "fertig.gelassen", titel(b.art))
        }
        return erledigt(b)
    }

    /// Hat die Korrektur diesen Punkt in die richtige Richtung verändert?
    static func gerichtet(_ b: Befund, _ k: Korrektur) -> Bool {
        switch b.art {
        // „Gerade“ nur, wenn von der Neigung höchstens ein halbes Grad bleibt; wer bewusst schief dreht, bekommt kein „gerade gerichtet“.
        case .horizont: return k.drehungGrad != 0 && abs(b.wert + k.drehungGrad) <= 0.5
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
        case .hell: return b.ausgebrannt ? T("fertig.ausgebrannt") : T("fertig.hell", blenden(b.wert))
        case .gesichtImSchatten: return T("fertig.gesicht", blenden(b.wert))
        case .zuBlau: return T("fertig.zuBlau")
        case .zuWarm: return T("fertig.zuWarm")
        case .unscharf: return T("fertig.unscharf")
        }
    }

    /// Beschriftung der fünf Streifen in der Einheit der Sache: Stufen beim Licht, Grad beim Horizont, Prozent bei der Farbe.
    /// Die Mitte trägt ein Wort: Eine „0“ sähe nach „unverändert“ aus, dort steht aber der Vorschlag.
    static func streifen(_ i: Int, art: BefundArt = .dunkel, mitte: String = T("streifen.mitte")) -> String {
        if i == 2 { return mitte }
        if art.istFarbe { return ["−12\u{00A0}%", "−6\u{00A0}%", "", "+6\u{00A0}%", "+12\u{00A0}%"][i] }
        return ["−1", "−½", "", "+½", "+1"][i] + (art == .horizont ? "°" : "")
    }

    /// Der gewählte Streifen als Satzteil, beim Licht mit dem Wort „Stufe“.
    static func gewaehlt(_ i: Int, art: BefundArt = .dunkel, mitte: String = T("streifen.mitte")) -> String {
        let text = streifen(i, art: art, mitte: mitte)
        return i == 2 || art.istFarbe || art == .horizont ? text : T("wert.stufe", text)
    }

    /// Satz unter „Nichts zu richten“: nennt nur, was wirklich gemessen wurde, und sagt offen, was nicht.
    static func unauffaellig(_ m: Messung) -> String {
        let offen = BefundRegeln.nichtBeurteilt(m)
        func namen(_ liste: [BefundRegeln.Pruefpunkt]) -> String { liste.map { T("messung.\($0.rawValue)") }.joined(separator: ", ") }
        let gut = T("befund.keiner.text", namen(BefundRegeln.Pruefpunkt.allCases.filter { !offen.contains($0) }))
        return offen.isEmpty ? gut : gut + " " + T("befund.keiner.offen", namen(offen))
    }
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

    /// Wie `verkleinert`, aber mit Mittelung aller Bildpunkte (Lanczos): zum Messen, damit Rauschen und feine Muster nicht stören.
    static func feinVerkleinert(_ bild: CIImage, kante: CGFloat) -> CIImage {
        let e = bild.extent, lang = max(e.width, e.height)
        guard lang > kante else { return bild }
        let s = kante / lang
        let f = CIFilter.lanczosScaleTransform()
        f.inputImage = bild.transformed(by: CGAffineTransform(translationX: -e.minX, y: -e.minY)).clampedToExtent()
        f.scale = Float(s)
        f.aspectRatio = 1
        let ziel = CGRect(x: 0, y: 0, width: max(1, (e.width * s).rounded(.down)), height: max(1, (e.height * s).rounded(.down)))
        return f.outputImage?.cropped(to: ziel) ?? verkleinert(bild, kante: kante)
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
    /// Ein HEIC-Original bleibt HEIC (sonst oder falls das Gerät kein HEIC schreiben kann: JPEG). HDR bleibt erhalten
    /// (zwei Wege, siehe unten). `mitOrt: false` (zum Teilen) lässt jeden Hinweis auf den Aufnahmeort weg.
    static func datei(_ k: Korrektur, original: CIImage, quelle: Data?, mitOrt: Bool = true) -> Datei? {
        let wunschraum = original.colorSpace.flatMap { $0.model == .rgb && $0.supportsOutput && !CGColorSpaceUsesITUR_2100TF($0) ? $0 : nil }
        guard let farbraum = wunschraum ?? CGColorSpace(name: CGColorSpace.displayP3),
              let roh = labor.context.createCGImage(labor.anwenden(k, auf: original), from: original.extent.integral,
                                                    format: .RGBA8, colorSpace: farbraum) else { return nil }
        let cg = ohneAlpha(roh)
        let bildquelle = quelle.flatMap { CGImageSourceCreateWithData($0 as CFData, nil) }
        var alt = bildquelle.flatMap { CGImageSourceCopyPropertiesAtIndex($0, 0, nil) as? [String: Any] } ?? [:]
        if !mitOrt {
            // Ort steht in den GPS-Angaben und manchmal als Klartext (Stadt, Land) in den IPTC-Angaben.
            alt[kCGImagePropertyGPSDictionary as String] = nil
            alt[kCGImagePropertyIPTCDictionary as String] = nil
        }
        let hdr = quelle.flatMap { hdrBild($0, grad: k.drehungGrad) }
        let angaben = uebernommen(alt, breite: cg.width, hoehe: cg.height, mitHDR: hdr != nil)
        let typ = bildquelle.flatMap { CGImageSourceGetType($0) as String? }.flatMap { UTType($0) }
        var ziele: [UTType] = [.jpeg]
        if let typ, typ.conforms(to: .heic) || typ.conforms(to: .heif) { ziele.insert(.heic, at: 0) }
        let ort = ortsangabe(alt)
        func fertig(_ daten: Data, _ ziel: UTType) -> Datei {
            Datei(daten: daten, endung: ziel == .heic ? "heic" : "jpg", aufnahme: aufnahmeDatum(alt), breitengrad: ort?.breite, laengengrad: ort?.laenge)
        }
        if hdr == nil, #available(iOS 18.0, *), let bildquelle, istHDR(bildquelle), let quelle {
            for ziel in ziele {
                if let daten = mitNormHDR(k, original: original, quelle: quelle, angaben: angaben, farbraum: farbraum, ziel: ziel) { return fertig(daten, ziel) }
            }
        }
        for ziel in ziele {
            let puffer = NSMutableData()
            guard let schreiber = CGImageDestinationCreateWithData(puffer, ziel.identifier as CFString, 1, nil) else { continue }
            CGImageDestinationAddImage(schreiber, cg, angaben as CFDictionary)
            if let hdr { CGImageDestinationAddAuxiliaryDataInfo(schreiber, kCGImageAuxiliaryDataTypeHDRGainMap, hdr as CFDictionary) }
            guard CGImageDestinationFinalize(schreiber), puffer.length > 0 else { continue }
            return fertig(puffer as Data, ziel)
        }
        return nil
    }

    // MARK: HDR und was beim Sichern verloren geht

    // Zwei Wege, je nachdem wie das Original sein HDR beschreibt:
    // 1. iPhones bis etwa iOS 17: ein Zusatzbild (Karte der Helligkeits-Verstärkung) nach Apples eigener Formel. Es wird mitgedreht und wieder eingesetzt.
    // 2. Neuere iPhones (ISO-Norm), HLG/PQ und andere Kameras: Core Image rechnet Foto und HDR-Fassung mit derselben Korrektur und schreibt beides (ab iOS 18).

    /// Zusatzbild nach Apples älterer Formel (Fassung 1). Fassung 2 so gelesen würde viel zu hell leuchten und geht darum Weg 2.
    private static func apfelKarte(_ src: CGImageSource) -> [CFString: Any]? {
        if #available(iOS 18.0, *), CGImageSourceCopyAuxiliaryDataInfoAtIndex(src, 0, kCGImageAuxiliaryDataTypeISOGainMap) != nil { return nil }
        guard let info = CGImageSourceCopyAuxiliaryDataInfoAtIndex(src, 0, kCGImageAuxiliaryDataTypeHDRGainMap) as? [CFString: Any],
              let form = info[kCGImageAuxiliaryDataInfoDataDescription] as? [CFString: Any],
              let punkt = form[kCGImagePropertyPixelFormat] as? NSNumber,
              punkt.uint32Value == kCVPixelFormatType_OneComponent8 else { return nil }
        if let angaben = info[kCGImageAuxiliaryDataInfoMetadata], CFGetTypeID(angaben as CFTypeRef) == CGImageMetadataGetTypeID(),
           let fassung = CGImageMetadataCopyStringValueWithPath(angaben as! CGImageMetadata, nil, "HDRGainMap:HDRGainMapVersion" as CFString) as String?,
           (Int(fassung) ?? 0) > 65_536 { return nil }
        return info
    }

    /// Hat das Original überhaupt HDR (Zusatzbild oder HLG/PQ)?
    private static func istHDR(_ src: CGImageSource) -> Bool {
        if CGImageSourceCopyAuxiliaryDataInfoAtIndex(src, 0, kCGImageAuxiliaryDataTypeHDRGainMap) != nil { return true }
        if #available(iOS 18.0, *), CGImageSourceCopyAuxiliaryDataInfoAtIndex(src, 0, kCGImageAuxiliaryDataTypeISOGainMap) != nil { return true }
        let angaben = CGImageSourceCopyPropertiesAtIndex(src, 0, nil) as? [String: Any]
        guard let profil = angaben?[kCGImagePropertyProfileName as String] as? String else { return false }
        return profil.contains("HLG") || profil.contains("PQ") || profil.contains("2100")
    }

    /// Die HDR-Fassung des Originals; nil, wenn dieses Gerät das HDR nicht lesen kann (dann ist nichts heller als Weiß).
    @available(iOS 18.0, *)
    private static func hdrFassung(_ quelle: Data) -> CIImage? {
        guard let bild = CIImage(data: quelle, options: [.expandToHDR: true, .applyOrientationProperty: true]), bild.contentHeadroom > 1 else { return nil }
        return bild
    }

    /// Weg 2: normales Foto und HDR-Fassung, beide gleich gerichtet, in einer Datei.
    @available(iOS 18.0, *)
    private static func mitNormHDR(_ k: Korrektur, original: CIImage, quelle: Data, angaben: [String: Any], farbraum: CGColorSpace, ziel: UTType) -> Data? {
        guard let leuchtend = hdrFassung(quelle) else { return nil }
        let normal = labor.anwenden(k, auf: original).settingProperties(angaben)
        let hell = labor.anwenden(k, auf: leuchtend)
        let optionen: [CIImageRepresentationOption: Any] = [
            .hdrImage: hell, CIImageRepresentationOption(rawValue: kCGImageDestinationLossyCompressionQuality as String): 0.95
        ]
        return ziel == .heic
            ? labor.context.heifRepresentation(of: normal, format: .RGBA8, colorSpace: farbraum, options: optionen)
            : labor.context.jpegRepresentation(of: normal, colorSpace: farbraum, options: optionen)
    }

    /// Weg 1: das Zusatzbild, wie das Foto ausgerichtet und um `grad` gedreht; nil = keines, das sich erhalten lässt.
    static func hdrBild(_ quelle: Data, grad: Double) -> [CFString: Any]? {
        guard let src = CGImageSourceCreateWithData(quelle as CFData, nil), let info = apfelKarte(src),
              let karte = CIImage(data: quelle, options: [.auxiliaryHDRGainMap: true, .applyOrientationProperty: true, .colorSpace: NSNull()])
        else { return nil }
        let fertig = grad == 0 ? karte : labor.gedreht(karte, grad: grad)
        let e = karte.extent.integral, w = Int(e.width), h = Int(e.height)
        guard w > 0, h > 0 else { return nil }
        let zeile = (w + 63) / 64 * 64
        var px = [UInt8](repeating: 0, count: zeile * h)
        // Rohwerte ohne Farbumrechnung: Das Zusatzbild ist eine Karte, kein Foto.
        CIContext(options: [.workingColorSpace: NSNull(), .outputColorSpace: NSNull()])
            .render(fertig, toBitmap: &px, rowBytes: zeile, bounds: e, format: .L8, colorSpace: nil)
        let beschreibung: [CFString: Any] = [kCGImagePropertyWidth: w, kCGImagePropertyHeight: h, kCGImagePropertyBytesPerRow: zeile,
                                             kCGImagePropertyPixelFormat: kCVPixelFormatType_OneComponent8]
        var neu = info
        neu[kCGImageAuxiliaryDataInfoData] = Data(px) as CFData
        neu[kCGImageAuxiliaryDataInfoDataDescription] = beschreibung as CFDictionary
        return neu
    }

    /// Was die Kopie nicht mehr kann. Die App sagt es vor dem Sichern.
    enum Verlust: String, CaseIterable, Sendable { case live, hdr, portraet, raw }

    static func verluste(_ quelle: Data?, istLive: Bool) -> [Verlust] {
        var liste: [Verlust] = istLive ? [.live] : []
        guard let quelle, let src = CGImageSourceCreateWithData(quelle as CFData, nil) else { return liste }
        func zusatz(_ art: CFString) -> Bool { CGImageSourceCopyAuxiliaryDataInfoAtIndex(src, 0, art) != nil }
        if istHDR(src), apfelKarte(src) == nil {
            // Weg 2 gibt es erst ab iOS 18, und nur, wenn das Gerät das HDR lesen kann. Sonst sagt die App den Verlust vorher.
            if #available(iOS 18.0, *), hdrFassung(quelle) != nil {} else { liste.append(.hdr) }
        }
        if zusatz(kCGImageAuxiliaryDataTypePortraitEffectsMatte) { liste.append(.portraet) }
        if let typ = (CGImageSourceGetType(src) as String?).flatMap({ UTType($0) }), typ.conforms(to: .rawImage) { liste.append(.raw) }
        return liste
    }

    // MARK: Teilen

    /// Eigener Ordner für Dateien, die gerade geteilt werden. Wird nach dem Teilen, beim Start und beim Löschen des Archivs geleert.
    static var teilOrdner: URL { FileManager.default.temporaryDirectory.appendingPathComponent("Teilen", isDirectory: true) }

    static func teilDatei(_ daten: Data, endung: String) -> URL? {
        teilenAufraeumen()
        try? FileManager.default.createDirectory(at: teilOrdner, withIntermediateDirectories: true)
        let url = teilOrdner.appendingPathComponent("\(AppRecipe.displayName).\(endung)")
        return (try? daten.write(to: url, options: .atomic)) == nil ? nil : url
    }

    static func teilenAufraeumen() { try? FileManager.default.removeItem(at: teilOrdner) }

    /// Fotos haben keine Durchsichtigkeit; ohne diesen Schritt würde HEIC eine leere Durchsichtigkeits-Ebene mitspeichern.
    private static func ohneAlpha(_ cg: CGImage) -> CGImage {
        guard let daten = cg.dataProvider else { return cg }
        let info = CGBitmapInfo(rawValue: (cg.bitmapInfo.rawValue & ~CGBitmapInfo.alphaInfoMask.rawValue) | CGImageAlphaInfo.noneSkipLast.rawValue)
        return CGImage(width: cg.width, height: cg.height, bitsPerComponent: cg.bitsPerComponent, bitsPerPixel: cg.bitsPerPixel,
                       bytesPerRow: cg.bytesPerRow, space: cg.colorSpace ?? CGColorSpaceCreateDeviceRGB(), bitmapInfo: info,
                       provider: daten, decode: nil, shouldInterpolate: true, intent: .defaultIntent) ?? cg
    }

    /// Angaben des Originals ohne das, was nach dem Richten nicht mehr stimmt (Größe, Ausrichtung, Farbprofil, Apple-interne Verweise).
    private static func uebernommen(_ alt: [String: Any], breite: Int, hoehe: Int, mitHDR: Bool) -> [String: Any] {
        var neu = alt
        for key in [kCGImagePropertyPixelWidth, kCGImagePropertyPixelHeight, kCGImagePropertyProfileName, kCGImagePropertyColorModel,
                    kCGImagePropertyDepth, kCGImagePropertyHasAlpha, kCGImagePropertyMakerAppleDictionary] {
            neu[key as String] = nil
        }
        // Ältere iPhones merken sich die HDR-Stärke nur in zwei Apple-Feldern; ohne sie wäre das Zusatzbild wirkungslos.
        // Alle anderen Apple-Felder (z. B. der Verweis auf den Film eines Live-Fotos) fallen weg.
        if mitHDR, let apple = alt[kCGImagePropertyMakerAppleDictionary as String] as? [String: Any] {
            let staerke = apple.filter { $0.key == "33" || $0.key == "48" }
            if !staerke.isEmpty { neu[kCGImagePropertyMakerAppleDictionary as String] = staerke }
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

    /// Beispielfoto (gemeinfrei, docs/beispielfotos-lizenzen.md): Kuh an der Küste, von Natur aus 2,5° schief, absichtlich 2 Stufen dunkler gemacht.
    static func beispiel(_ name: String = "kueste") -> CIImage {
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
    /// Was die gesicherte Kopie nicht mehr kann (Live, HDR, …).
    var verluste: [Bildwerk.Verlust] = []
    private var lauf = 0
    private var fertigeDatei: (korrektur: Korrektur, datei: Bildwerk.Datei)?

    var hatFoto: Bool { vorschauBild != nil }

    /// Holt Fotodaten und prüft sie. Klappt das Laden nicht, bleibt das bisherige Foto stehen und `ladefehler` wird gesetzt.
    @discardableResult
    func laden(istLive: Bool = false, _ holen: () async throws -> Data?) async -> Bool {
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
        return await pruefen(bild, quelle: daten, istLive: istLive, beispiel: false, dieser: dieser)
    }

    /// Prüft das mitgelieferte Beispielfoto (zählt nicht als Befund, kommt nicht ins Archiv).
    func beispielLaden(_ foto: CIImage? = nil) async {
        lauf += 1
        arbeitet = true
        ladefehler = false
        await pruefen(foto ?? Bildwerk.beispiel(), quelle: nil, istLive: false, beispiel: true, dieser: lauf)
    }

    @discardableResult
    private func pruefen(_ bild: CIImage, quelle: Data?, istLive: Bool, beispiel: Bool, dieser: Int) async -> Bool {
        let (klein, anzeige, m, weg) = await Task.detached(priority: .userInitiated) {
            let klein = Bildwerk.verkleinert(bild, kante: 1400)
            return (klein, Bildwerk.ui(klein), Bildwerk.labor.messen(bild), Bildwerk.verluste(quelle, istLive: istLive))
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
        verluste = weg
        zeit = .now
        return true
    }

    /// Wendet die aktuelle Korrektur auf die Vorschau an.
    func richten() async {
        guard let vorschau else { return }
        let k = korrektur
        gerichtet = await Task.detached(priority: .userInitiated) { Bildwerk.ui(Bildwerk.labor.anwenden(k, auf: vorschau)) }.value
    }

    /// Volle Auflösung zum Teilen, ohne Aufnahmeort. Die Datei liegt nur bis zum Ende des Teilens im Zwischenspeicher.
    func teilDatei() async -> URL? {
        guard let original else { return nil }
        let k = korrektur, quelle = self.quelle
        return await Task.detached(priority: .userInitiated) {
            Bildwerk.datei(k, original: original, quelle: quelle, mitOrt: false).flatMap { Bildwerk.teilDatei($0.daten, endung: $0.endung) }
        }.value
    }

    /// Volle Auflösung für „In Fotos sichern“ (einmal gerechnet, dann gemerkt).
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
