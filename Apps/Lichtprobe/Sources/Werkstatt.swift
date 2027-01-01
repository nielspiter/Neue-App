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
    /// Was gerichtet wurde (`Korrektur` als JSON), damit der Start das Foto in fünf Streifen zeigen kann. Fehlt bei alten Einträgen.
    var korrekturDaten: Data?

    init(datum: Date = .now, vorher: Data, nachher: Data, punkte: [String], korrektur: Korrektur? = nil) {
        self.datum = datum
        self.vorher = vorher
        self.nachher = nachher
        self.punkte = punkte
        self.korrekturDaten = korrektur.flatMap { try? JSONEncoder().encode($0) }
    }

    var korrektur: Korrektur? { korrekturDaten.flatMap { try? JSONDecoder().decode(Korrektur.self, from: $0) } }
    var arten: [BefundArt] { punkte.compactMap(BefundArt.init(rawValue:)) }

    /// Leert das Archiv Eintrag für Eintrag. `delete(model:)` löscht an den offenen Seiten vorbei:
    /// Sie halten den Eintrag dann noch, und das Lesen seiner ausgelagerten Fotos beendet die App.
    /// `false`: Es ließ sich nicht löschen, alles ist noch da.
    @discardableResult
    static func alleLoeschen(in context: ModelContext, durch schreiben: ((ModelContext) throws -> Void)? = nil) -> Bool {
        guard let alle = try? context.fetch(FetchDescriptor<Abzug>()) else { return false }
        for eintrag in alle { context.delete(eintrag) }
        return context.sichern(durch: schreiben)
    }
}

extension ModelContext {
    /// Sichert sofort. Geht es nicht, steht alles wieder wie davor. `schreiben` nur für Tests.
    func sichern(durch schreiben: ((ModelContext) throws -> Void)? = nil) -> Bool {
        do {
            if let schreiben { try schreiben(self) } else { try save() }
            return true
        } catch {
            rollback()
            return false
        }
    }
}

/// Ein gerade gelöschter Archiv-Eintrag, solange „Rückgängig“ da steht. Vor dem Löschen gelesen: Danach sind die Fotos weg.
struct AbzugKopie {
    let datum: Date
    let vorher: Data
    let nachher: Data
    let punkte: [String]
    let korrekturDaten: Data?

    init(_ abzug: Abzug) {
        datum = abzug.datum
        vorher = abzug.vorher
        nachher = abzug.nachher
        punkte = abzug.punkte
        korrekturDaten = abzug.korrekturDaten
    }

    /// nil, wenn der Eintrag schon gelöscht ist (zweimal schnell auf „Löschen“ getippt): Ihn noch einmal zu lesen, ließe die App abstürzen.
    static func vorDemLoeschen(_ abzug: Abzug) -> AbzugKopie? { abzug.isGone ? nil : AbzugKopie(abzug) }

    /// Derselbe Eintrag noch einmal; das Datum bringt ihn an seinen alten Platz.
    func eintrag() -> Abzug {
        let neu = Abzug(datum: datum, vorher: vorher, nachher: nachher, punkte: punkte)
        neu.korrekturDaten = korrekturDaten
        return neu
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

    /// Nur für Bildschirmfotos: ein fester Stand.
    func setze(verbraucht n: Int, _ jetzt: Date = .now) {
        defaults.set(wocheID(jetzt), forKey: Self.wocheKey)
        defaults.set(n, forKey: Self.zahlKey)
    }
}

/// Der Rest der Woche für alle Seiten (Start, Profil, Fotoauswahl). Die Seiten beobachten ihn: Zählt eine, stimmen sofort alle.
@MainActor
@Observable
final class GratisStand {
    static let gemeinsam = GratisStand(WochenKontingent(defaults: .standard))

    @ObservationIgnored private let kontingent: WochenKontingent
    /// Die Zahl selbst steht nur in den Einstellungen; hier steht, dass sie sich geändert haben kann.
    private var takt = 0

    init(_ kontingent: WochenKontingent) { self.kontingent = kontingent }

    var uebrig: Int { rest() }

    func rest(_ jetzt: Date = .now) -> Int {
        _ = takt
        return kontingent.uebrig(jetzt)
    }

    func zaehle() {
        kontingent.zaehle()
        takt += 1
    }

    /// Nur für Bildschirmfotos: ein fester Stand.
    func setze(verbraucht n: Int) {
        kontingent.setze(verbraucht: n)
        takt += 1
    }

    /// Neuer Tag oder zurück in der App: Am Montag gibt es wieder alle.
    func auffrischen() { takt += 1 }
}

/// Bittet iOS um etwas Zeit, damit begonnenes Sichern zu Ende läuft, wenn die App in den Hintergrund geht.
@MainActor
final class Restzeit {
    private var id = UIBackgroundTaskIdentifier.invalid

    init(_ name: String) {
        id = UIApplication.shared.beginBackgroundTask(withName: name) { [weak self] in
            MainActor.assumeIsolated { self?.ende() }
        }
    }

    func ende() {
        guard id != .invalid else { return }
        UIApplication.shared.endBackgroundTask(id)
        id = .invalid
    }
}

/// Ein offenes, noch nicht gesichertes Foto samt Einstellung. Liegt nur auf dem Gerät, solange die App im Hintergrund ist:
/// Beendet iOS sie dort, geht es beim nächsten Öffnen an derselben Stelle weiter. Danach wird die Ablage gelöscht.
struct Ablage {
    struct Stand: Codable, Equatable {
        var korrektur: Korrektur
        /// Stand schon das Ergebnis da (sonst der Befund)?
        var gerichtet: Bool
        var istLive: Bool
    }

    static let standard = Ablage(ordner: URL.applicationSupportDirectory.appendingPathComponent("OffenesFoto", isDirectory: true))

    let ordner: URL
    private var foto: URL { ordner.appendingPathComponent("foto") }
    private var stand: URL { ordner.appendingPathComponent("stand.json") }

    init(ordner: URL) { self.ordner = ordner }

    func legen(_ daten: Data, _ neu: Stand) {
        leeren()
        do {
            try FileManager.default.createDirectory(at: ordner, withIntermediateDirectories: true)
            var ziel = ordner, werte = URLResourceValues()
            werte.isExcludedFromBackup = true
            try ziel.setResourceValues(werte)
            try daten.write(to: foto, options: .atomic)
            // Zuletzt: Ohne diese Datei gilt die Ablage als leer.
            try JSONEncoder().encode(neu).write(to: stand, options: .atomic)
        } catch {
            leeren()
        }
    }

    /// Holt das Foto heraus und löscht die Ablage: Ein Foto, das die App zum Absturz bringt, kommt nicht wieder.
    func nehmen() -> (daten: Data, stand: Stand)? {
        defer { leeren() }
        guard let s = try? JSONDecoder().decode(Stand.self, from: Data(contentsOf: stand)), let daten = try? Data(contentsOf: foto) else { return nil }
        return (daten: daten, stand: s)
    }

    func leeren() { try? FileManager.default.removeItem(at: ordner) }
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
              let roh = voll(labor.anwenden(k, auf: original), farbraum) else { return nil }
        let cg = ohneAlpha(roh)
        let bildquelle = quelle.flatMap { CGImageSourceCreateWithData($0 as CFData, nil) }
        var alt = bildquelle.flatMap { CGImageSourceCopyPropertiesAtIndex($0, 0, nil) as? [String: Any] } ?? [:]
        if !mitOrt {
            // Ort steht in den GPS-Angaben und manchmal als Klartext (Stadt, Land) in den IPTC-Angaben.
            alt[kCGImagePropertyGPSDictionary as String] = nil
            alt[kCGImagePropertyIPTCDictionary as String] = nil
        }
        let hdr = quelle.flatMap { hdrBild($0, grad: k.drehungGrad, ausschnitt: k.ausschnitt, viereck: k.viereck) }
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

    /// Das gerichtete Bild in voller Größe; nach dem Zuschneiden ist es kleiner als das Original.
    private static func voll(_ bild: CIImage, _ farbraum: CGColorSpace) -> CGImage? {
        labor.context.createCGImage(bild, from: bild.extent.integral, format: .RGBA8, colorSpace: farbraum)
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

    /// Weg 1: das Zusatzbild, wie das Foto ausgerichtet, um `grad` gedreht und zugeschnitten; nil = keines, das sich erhalten lässt.
    static func hdrBild(_ quelle: Data, grad: Double, ausschnitt: Ausschnitt? = nil, viereck: Viereck? = nil) -> [CFString: Any]? {
        guard let src = CGImageSourceCreateWithData(quelle as CFData, nil), let info = apfelKarte(src),
              let karte = CIImage(data: quelle, options: [.auxiliaryHDRGainMap: true, .applyOrientationProperty: true, .colorSpace: NSNull()])
        else { return nil }
        let gerade: CIImage = viereck.map { labor.entzerrt(karte, $0) } ?? karte
        let fertig = labor.beschnitten(grad == 0 ? gerade : labor.gedreht(gerade, grad: grad), ausschnitt)
        let e = fertig.extent.integral, w = Int(e.width), h = Int(e.height)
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

    /// Beispielfoto (Herkunft: docs/beispielfotos-lizenzen.md). Ohne Namen: Brandung am Meer, absichtlich 2,5° schief und 2 Stufen dunkler gemacht.
    static func beispiel(_ name: String = "meer") -> CIImage {
        if let url = Bundle.main.url(forResource: "beispiel-\(name)", withExtension: "jpg"), let bild = CIImage(contentsOf: url) {
            return bild
        }
        return CIImage(color: .gray).cropped(to: CGRect(x: 0, y: 0, width: 1200, height: 900))
    }

    /// Beispielfoto, auf Wunsch absichtlich `licht` Blenden dunkler oder heller gemacht.
    static func beispiel(_ name: String, licht: Double, kante: CGFloat) -> CIImage {
        var bild = verkleinert(beispiel(name), kante: kante)
        if licht != 0 {
            let f = CIFilter.exposureAdjust()
            f.inputImage = bild
            f.ev = Float(licht)
            // Zwischendurch fest rechnen: So sind Werte über Weiß wirklich verloren, wie im echten Foto.
            bild = ui(f.outputImage ?? bild).flatMap { CIImage(image: $0) } ?? bild
        }
        return bild
    }

    /// Ein Beispielfoto vorher und nachher, gemessen und gerichtet mit den Regeln der App (Maßstab für die fertigen Paare unten).
    static func beispielPaar(_ name: String, licht: Double, kante: CGFloat = 640) -> Paar? {
        let bild = beispiel(name, licht: licht, kante: kante)
        let k = Korrektur.vorschlag(fuer: BefundRegeln.befunde(aus: labor.messen(bild)), mitFarbe: false)
        guard let vor = ui(bild), let nach = ui(labor.anwenden(k, auf: bild)) else { return nil }
        return Paar(vorher: vor, nachher: nach)
    }

    // Fertig gerechnete Beispiele im Paket: Start, Bezahlseite, Serie, Profil und leeres Archiv zeigen sofort Bilder statt grauer Felder.
    // Gerechnet mit denselben Formeln; `testFertigeBeispieleZeigenWasDieAppRechnet` vergleicht sie mit der App.

    /// Die Vorher/Nachher-Beispiele (Markt auf der Bezahlseite und im leeren Archiv, Hund im Profil): Name und künstliche Belichtung (das Meer ist schon als Datei 2 Blenden dunkler).
    static let bezahlBeispiele: [(name: String, licht: Double)] = [
        (name: "meer", licht: 0), (name: "hund", licht: -2), (name: "markt", licht: -2)
    ]
    static let fertigePaare: [Paar] = bezahlBeispiele.compactMap { fertigesPaar($0.name) }

    static func fertigesPaar(_ name: String) -> Paar? {
        guard let vor = fertig("paar-\(name)-vorher"), let nach = fertig("paar-\(name)-nachher") else { return nil }
        return Paar(vorher: vor, nachher: nach)
    }

    static let startStreifen = fertigeStreifen(AppRecipe.beispielFoto)
    /// Serie vor der Auswahl: viele Beispielfotos dicht nebeneinander, fünf Spalten wie die fünf Streifen, von links nach rechts heller.
    static let serienBild = fertig("raster-serie")

    /// Ein Feld im Raster: ein Ausschnitt 3:4 eines Beispielfotos (Lage und Breite als Anteil des Fotos), `licht` Blenden dunkler gerechnet.
    struct RasterFeld: Sendable {
        let name: String
        let x: Double
        let y: Double
        let breite: Double
        let licht: Double

        init(_ name: String, x: Double, y: Double, breite: Double, licht: Double) {
            self.name = name
            self.x = x
            self.y = y
            self.breite = breite
            self.licht = licht
        }
    }

    static let rasterSpalten = 5
    /// Zeile für Zeile. `tools/serienraster.py` rechnet daraus das Bild. Das Meer ist schon als Datei 2 Blenden dunkler.
    static let serienRaster: [RasterFeld] = [
        RasterFeld("meer", x: 0.0, y: 0.0, breite: 1.0, licht: 0),
        RasterFeld("katze", x: 0.05, y: 0.0, breite: 0.9, licht: -1.5),
        RasterFeld("strasse", x: 0.0, y: 0.0, breite: 0.5, licht: -1),
        RasterFeld("hund", x: 0.0, y: 0.0, breite: 1.0, licht: -0.5),
        RasterFeld("wanderung", x: 0.0, y: 0.0, breite: 1.0, licht: 0),
        RasterFeld("kueche", x: 0.0, y: 0.0, breite: 1.0, licht: -2),
        RasterFeld("see", x: 0.0, y: 0.0, breite: 0.5, licht: -1.5),
        RasterFeld("rose", x: 0.0, y: 0.0, breite: 1.0, licht: -1),
        RasterFeld("kuehl", x: 0.0, y: 0.0, breite: 1.0, licht: -0.5),
        RasterFeld("markt", x: 0.05, y: 0.0, breite: 0.56, licht: 0),
        RasterFeld("blueten", x: 0.0, y: 0.0, breite: 1.0, licht: -2),
        RasterFeld("brandung", x: 0.4, y: 0.0, breite: 0.56, licht: -1.5),
        RasterFeld("markt", x: 0.6, y: 0.4, breite: 0.33, licht: -1),
        RasterFeld("strand", x: 0.0, y: 0.0, breite: 1.0, licht: -0.5),
        RasterFeld("see", x: 0.3, y: 0.15, breite: 0.42, licht: 0),
        RasterFeld("wanderung", x: 0.25, y: 0.42, breite: 0.45, licht: -2),
        RasterFeld("schildkroete", x: 0.0, y: 0.0, breite: 1.0, licht: -1.5),
        RasterFeld("kueche", x: 0.05, y: 0.5, breite: 0.5, licht: -1),
        RasterFeld("kaefer", x: 0.22, y: 0.0, breite: 0.5, licht: -0.5),
        RasterFeld("strasse", x: 0.5, y: 0.0, breite: 0.5, licht: 0)
    ]

    /// Ein Bild, in dem die fünf Fassungen schon nebeneinander stehen; jedes Feld zeigt daraus sein Fünftel.
    private static func fertigeStreifen(_ name: String) -> [UIImage] {
        fertig("streifen-\(name)").map { Array(repeating: $0, count: 5) } ?? []
    }

    /// Feld 1 = Original, Feld 5 = fertig, dazwischen je ein Viertel der Korrektur mehr.
    static func streifen(_ k: Korrektur, von bild: CIImage) -> [UIImage] {
        fassungen((0..<5).map { k.anteil(Double($0) / 4) }, von: bild, kante: 1200)
    }

    private static func fertig(_ name: String) -> UIImage? {
        Bundle.main.url(forResource: name, withExtension: "jpg").flatMap { UIImage(contentsOfFile: $0.path) }
    }

    struct Paar: Sendable {
        let vorher: UIImage
        let nachher: UIImage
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
    /// Das Foto, das gerade gemessen wird: schon zu sehen, bevor der Befund da ist.
    var inArbeit: UIImage?
    var messung: Messung?
    var befunde: [Befund] = []
    var korrektur = Korrektur()
    /// Der Vorschlag ohne Farbe als Bild, für den Vergleich vor dem Richten.
    var vorschlagBild: UIImage?
    var gerichtet: UIImage?
    var gesichert = false
    /// Was vor „Zurück“ eingestellt war, ohne gesichert zu sein (Zuschnitt, Ecken, eigene Werte). So geht es nicht still verloren.
    var verworfen: Korrektur?
    /// Archiv-Eintrag dieses Fotos. Nachgestellte Fassungen ersetzen ihn, statt ihn zu verdoppeln.
    var eintrag: Abzug?
    var zeit: Date?
    var arbeitet = false
    /// Das Foto ließ sich nicht laden oder lesen (z. B. nur in iCloud und kein Internet).
    var ladefehler = false
    var istBeispiel = false
    /// Was die gesicherte Kopie nicht mehr kann (Live, HDR, …).
    var verluste: [Bildwerk.Verlust] = []
    /// Wohin die Kopie geht. Nur in Tests anders.
    @ObservationIgnored var ablegen: @MainActor (Bildwerk.Datei) async -> Bildwerk.Sicherung = { await Bildwerk.inFotosSichern($0) }
    /// Wie das Archiv schreibt. Nur in Tests anders.
    @ObservationIgnored var archivSchreiben: ((ModelContext) throws -> Void)?
    /// Das letzte Sichern in Fotos gelang, der Eintrag im Archiv nicht.
    @ObservationIgnored private(set) var archivFehlt = false
    private var lauf = 0
    private var fertigeDatei: (korrektur: Korrektur, datei: Bildwerk.Datei)?

    var hatFoto: Bool { vorschauBild != nil }

    /// Holt Fotodaten und prüft sie. Klappt das Laden nicht, bleibt das bisherige Foto stehen und `ladefehler` wird gesetzt.
    @discardableResult
    func laden(istLive: Bool = false, _ holen: () async throws -> Data?) async -> Bool {
        lauf += 1
        let dieser = lauf
        arbeitet = true
        inArbeit = nil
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
        inArbeit = nil
        ladefehler = false
        await pruefen(foto ?? Bildwerk.beispiel(AppRecipe.beispielFotoGezeigt), quelle: nil, istLive: false, beispiel: true, dieser: lauf)
    }

    @discardableResult
    private func pruefen(_ bild: CIImage, quelle: Data?, istLive: Bool, beispiel: Bool, dieser: Int) async -> Bool {
        let (klein, anzeige) = await Task.detached(priority: .userInitiated) {
            let klein = Bildwerk.verkleinert(bild, kante: 1400)
            return (klein, Bildwerk.ui(klein))
        }.value
        guard dieser == lauf else { return false }
        inArbeit = anzeige
        let (m, weg, besser) = await Task.detached(priority: .userInitiated) {
            let m = Bildwerk.labor.messen(bild)
            let k = Korrektur.vorschlag(fuer: BefundRegeln.befunde(aus: m), mitFarbe: false)
            let besser = k == Korrektur() ? nil : Bildwerk.ui(Bildwerk.labor.anwenden(k, auf: klein))
            return (m, Bildwerk.verluste(quelle, istLive: istLive), besser)
        }.value
        guard dieser == lauf else { return false }
        arbeitet = false
        inArbeit = nil
        guard let anzeige else { ladefehler = true; return false }
        original = bild
        self.quelle = quelle
        istBeispiel = beispiel
        vorschau = klein
        vorschauBild = anzeige
        messung = m
        befunde = BefundRegeln.befunde(aus: m)
        korrektur = Korrektur.vorschlag(fuer: befunde, mitFarbe: false)
        vorschlagBild = besser
        gerichtet = nil
        gesichert = false
        verworfen = nil
        eintrag = nil
        fertigeDatei = nil
        verluste = weg
        zeit = .now
        return true
    }

    /// Laden oder Prüfen abbrechen. Was danach noch eintrifft, wird verworfen und zählt nicht; ein Foto von vorher bleibt offen.
    func abbrechen() {
        lauf += 1
        arbeitet = false
        inArbeit = nil
    }

    /// Zurück zum Start.
    func schliessen() {
        lauf += 1
        arbeitet = false
        inArbeit = nil
        original = nil
        quelle = nil
        vorschau = nil
        vorschauBild = nil
        vorschlagBild = nil
        messung = nil
        befunde = []
        korrektur = Korrektur()
        gerichtet = nil
        gesichert = false
        verworfen = nil
        eintrag = nil
        fertigeDatei = nil
        verluste = []
        zeit = nil
    }

    /// Zurück vom Ergebnis zum Befund, wieder mit dem Vorschlag.
    func zumBefund() {
        gerichtet = nil
        gesichert = false
        let vorschlag = Korrektur.vorschlag(fuer: befunde, mitFarbe: false)
        verworfen = korrektur == vorschlag || korrektur == Korrektur() ? nil : korrektur
        korrektur = vorschlag
    }

    /// Wendet die aktuelle Korrektur auf die Vorschau an.
    func richten() async {
        guard let vorschau else { return }
        let k = korrektur
        gerichtet = await Task.detached(priority: .userInitiated) { Bildwerk.ui(Bildwerk.labor.anwenden(k, auf: vorschau)) }.value
    }

    /// Sichert die Fassung, die jetzt zu sehen ist, als Kopie in Fotos und trägt sie ins Archiv ein.
    /// Geht jemand währenddessen zurück oder ändert etwas, gilt trotzdem die Fassung vom Tippen, und „Gesichert“ steht nur da, wenn sie noch zu sehen ist.
    func sichern(in context: ModelContext) async -> Bildwerk.Sicherung {
        let k = korrektur, zeit = self.zeit
        archivFehlt = false
        let restzeit = Restzeit("Sichern")
        defer { restzeit.ende() }
        // Alles für den Eintrag jetzt festhalten: Beide Fassungen kommen aus demselben Foto, auch wenn inzwischen ein anderes offen ist.
        let klein = istBeispiel || k == Korrektur() ? nil : vorschau, punkte = befunde.map(\.art.rawValue)
        guard let fertig = await datei(k) else { return .fehler }
        let eintrag = await Self.abzug(k, von: klein, punkte: punkte)
        let ausgang = await ablegen(fertig)
        guard ausgang == .gesichert else { return ausgang }
        let steht = eintragen(eintrag, zeit: zeit, in: context)
        archivFehlt = klein != nil && !steht
        if self.zeit == zeit, gerichtet != nil, korrektur == k {
            gesichert = true
            // Lief das Sichern im Hintergrund zu Ende, soll das Foto beim nächsten Start nicht noch einmal ungesichert dastehen.
            Ablage.standard.leeren()
        }
        return ausgang
    }

    // MARK: Weitermachen, wo die App beendet wurde

    /// Beim Verlassen der App: das offene Foto ablegen, wenn daran etwas verloren ginge.
    func merken(in ablage: Ablage = .standard) {
        guard hatFoto, !istBeispiel, !gesichert, let quelle else { return ablage.leeren() }
        ablage.legen(quelle, Ablage.Stand(korrektur: korrektur, gerichtet: gerichtet != nil, istLive: verluste.contains(.live)))
    }

    /// Beim Start: das abgelegte Foto wieder öffnen. Es zählt nicht noch einmal.
    func weitermachen(_ daten: Data, _ stand: Ablage.Stand) async {
        guard await laden(istLive: stand.istLive, { daten }) else {
            ladefehler = false
            return
        }
        guard stand.gerichtet else { return }
        uebernehmen(stand.korrektur)
        await richten()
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
    func datei(_ fassung: Korrektur? = nil) async -> Bildwerk.Datei? {
        guard let original else { return nil }
        let k = fassung ?? korrektur, quelle = self.quelle
        if let fertigeDatei, fertigeDatei.korrektur == k { return fertigeDatei.datei }
        let neu = await Task.detached(priority: .userInitiated) { Bildwerk.datei(k, original: original, quelle: quelle) }.value
        if let neu, self.original === original { fertigeDatei = (korrektur: k, datei: neu) }
        return neu
    }

    /// Übernimmt eine neue Einstellung. Dieselbe noch einmal macht ein gesichertes Foto nicht wieder ungesichert.
    func uebernehmen(_ k: Korrektur) {
        if k != korrektur { gesichert = false }
        korrektur = k
        verworfen = nil
    }

    /// Kommt ins Archiv, sobald das Foto wirklich gesichert oder geteilt ist. Eine nachgestellte Fassung ersetzt den Eintrag desselben Fotos.
    /// `zeit` = `zeit` des Fotos, aus dem `neu` stammt: Ist inzwischen ein anderes offen, bleibt dessen Eintrag unberührt.
    /// `false`: Es steht nichts Neues im Archiv. Ließ es sich nicht schreiben, ist es wie davor, auch der alte Eintrag.
    @discardableResult
    func eintragen(_ neu: Abzug?, zeit: Date?, in context: ModelContext) -> Bool {
        guard let neu else { return false }
        let alt = self.zeit == zeit ? eintrag : nil
        if let alt, alt.modelContext != nil { context.delete(alt) }
        context.insert(neu)
        guard context.sichern(durch: archivSchreiben) else { return false }
        if self.zeit == zeit { eintrag = neu }
        return true
    }

    /// Das Beispiel und Unverändertes kommen nicht ins Archiv.
    func gehoertInsArchiv(_ k: Korrektur) -> Bool { !istBeispiel && k != Korrektur() }

    /// Eintrag für das Archiv. Das Beispiel und Unverändertes bekommen keinen.
    func archivEintrag(_ fassung: Korrektur? = nil) async -> Abzug? {
        let k = fassung ?? korrektur
        guard gehoertInsArchiv(k) else { return nil }
        return await Self.abzug(k, von: vorschau, punkte: befunde.map(\.art.rawValue))
    }

    /// Kleiner Archiv-Eintrag (1200 px, zum Ansehen und Vergleichen).
    func abzug() async -> Abzug? { await Self.abzug(korrektur, von: vorschau, punkte: befunde.map(\.art.rawValue)) }

    private static func abzug(_ k: Korrektur, von vorschau: CIImage?, punkte: [String]) async -> Abzug? {
        guard let vorschau else { return nil }
        let (vor, nach) = await Task.detached(priority: .utility) {
            let klein = Bildwerk.verkleinert(vorschau, kante: 1200)
            // Zugeschnitten zeigt auch das Vorher diesen Ausschnitt: Sonst lägen beide im Archiv nicht aufeinander.
            // Entzerrt liegt der Zuschnitt auf dem geraden Bild: Dann bleibt das Vorher das ganze Foto.
            let davor: CIImage = k.viereck == nil ? Bildwerk.labor.beschnitten(klein, k.ausschnitt) : klein
            return (Bildwerk.jpeg(davor, qualitaet: 0.8), Bildwerk.jpeg(Bildwerk.labor.anwenden(k, auf: klein), qualitaet: 0.8))
        }.value
        guard let vor, let nach else { return nil }
        return Abzug(vorher: vor, nachher: nach, punkte: punkte, korrektur: k)
    }
}

/// Gelöscht? Nach dem Löschen darf niemand mehr Felder lesen oder schreiben (SwiftData stürzt sonst ab).
extension PersistentModel {
    var isGone: Bool { isDeleted || modelContext == nil }
}
