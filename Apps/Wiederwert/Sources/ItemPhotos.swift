import Foundation
import UIKit

// Paket WW-0077 (nur mit `NewSurface.isOn`): alle Fotos einer Aufnahme am Teil speichern, bis 10 je Teil, damit der
// Einstell-Assistent sie auch später aus dem Stapel heraus als neueste Bilder ablegen kann (`BoersePhotoHook`).
// Bisher gab es nur das kleine Übergabefoto (`ClosetItem.photo`, 640 Pixel lange Kante); die weiteren Fotos lebten nur
// im Arbeitsspeicher der Ergebnisseite.
//
// Speicher: je Foto lange Kante höchstens `longEdge` (2048 Pixel) und JPEG-Güte `quality` (0,85); das reicht für alle
// Börsen (eBay empfiehlt mindestens 1600 Pixel) und liegt bei Handy-Fotos meist bei 0,4–0,9 MB je Foto, also höchstens
// etwa 9 MB je Teil bei 10 Fotos (heute liefert die Aufnahme bis 4 Fotos, also meist 1,5–3,5 MB). Abgelegt als eigene
// Datei neben dem Speicher (`externalStorage`), nur auf diesem Gerät. Nichts davon wird übertragen.

enum ItemPhotos {
    /// WW-0106: Wie viele gewählte Fotos nicht geladen werden konnten.
    static func failedCount(requested: Int, loaded: Int) -> Int { max(requested - loaded, 0) }

    /// Höchstens so viele Fotos je Teil (Fahrplan 7.12.: bis 10).
    static let maxPhotos = 10
    /// Lange Kante beim Speichern, in Pixeln.
    static let longEdge: CGFloat = 2048
    /// JPEG-Güte beim Speichern.
    static let quality: CGFloat = 0.85

    /// Fotos einer Aufnahme (erstes = Hauptfoto) verkleinert als JPEG, in dieser Reihenfolge, höchstens `maxPhotos`.
    static func stored(from images: [UIImage]) -> [Data] {
        images.prefix(maxPhotos).compactMap { scaled($0).jpegData(compressionQuality: quality) }
    }

    /// Verkleinert auf `longEdge` (größere Bilder), kleinere bleiben, wie sie sind. Maßstab 1: Pixel = Punkte.
    static func scaled(_ image: UIImage) -> UIImage {
        let size = image.size
        let longest = max(size.width * image.scale, size.height * image.scale)
        let factor = longest > longEdge ? longEdge / longest : 1
        let target = CGSize(width: (size.width * image.scale * factor).rounded(),
                            height: (size.height * image.scale * factor).rounded())
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        return UIGraphicsImageRenderer(size: target, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: target))
        }
    }

    /// Liste als ein Datenblock für den Speicher; leere Liste = `nil` (nichts gespeichert).
    static func encode(_ photos: [Data]) -> Data? {
        let list = Array(photos.filter { !$0.isEmpty }.prefix(maxPhotos))
        guard !list.isEmpty else { return nil }
        return try? PropertyListEncoder().encode(list)
    }

    /// Gespeicherter Block zurück als Liste; fehlt er oder ist er beschädigt: leer (ältere Teile).
    static func decode(_ data: Data?) -> [Data] {
        guard let data, let list = try? PropertyListDecoder().decode([Data].self, from: data) else { return [] }
        return Array(list.filter { !$0.isEmpty }.prefix(maxPhotos))
    }

    /// Fotos für die Börse: zuerst das Hauptfoto, dann die weiteren.
    /// - Gespeicherte Aufnahme vorhanden: Hauptfoto ist das große Original (erstes gespeichertes), außer der Verkäufer hat
    ///   das freigestellte Bild gewählt oder zugeschnitten; dann geht dieses (`handoverPhoto`) vor, das Original fällt weg.
    /// - Sonst (ältere Teile, alte Oberfläche): wie bisher Übergabefoto plus `fresh` (Fotos der gerade offenen Aufnahme).
    static func forBoerse(handover: Data?, stored: [Data], ownPick: Bool, fresh: [Data]) -> [Data] {
        guard let first = stored.first else { return PhotoPrep.photoList(main: handover, more: fresh) }
        let main = ownPick ? (handover ?? first) : first
        return PhotoPrep.photoList(main: main, more: Array(stored.dropFirst()))
    }
}

// MARK: Galerie (WW-0088)

extension ItemPhotos {
    /// Wie viele Fotos noch dazu dürfen.
    static func remaining(_ photos: [Data]) -> Int { max(maxPhotos - photos.count, 0) }

    /// Fotos dazu (hinten angehängt), höchstens `maxPhotos`. Hat das Teil noch keine gespeicherte Aufnahme (ältere Teile),
    /// steht das bisherige Übergabefoto vorn, damit das Hauptfoto bleibt.
    static func adding(_ new: [Data], to stored: [Data], handover: Data?) -> [Data] {
        let base = stored.isEmpty ? (handover.map { [$0] } ?? []) : stored
        return Array((base + new.filter { !$0.isEmpty }).prefix(maxPhotos))
    }

    /// Foto entfernen; das letzte verbleibende Foto bleibt (ein Teil ohne Foto ließe sich nicht inserieren).
    static func removing(at index: Int, from photos: [Data]) -> [Data] {
        guard photos.indices.contains(index), photos.count > 1 else { return photos }
        var list = photos
        list.remove(at: index)
        return list
    }

    /// Foto nach vorn: wird Hauptfoto.
    static func toFront(_ index: Int, in photos: [Data]) -> [Data] {
        guard photos.indices.contains(index), index > 0 else { return photos }
        var list = photos
        let photo = list.remove(at: index)
        list.insert(photo, at: 0)
        return list
    }
}

extension ClosetItem {
    /// WW-0077: alle gespeicherten Fotos der Aufnahme (erstes = Hauptfoto in groß); leer bei älteren Teilen.
    var scanPhotos: [Data] {
        get { ItemPhotos.decode(scanPhotosData) }
        set { scanPhotosData = ItemPhotos.encode(newValue) }
    }

    /// Der Verkäufer hat für die Übergabe ein eigenes Bild gewählt (freigestellt oder zugeschnitten).
    var hasOwnHandoverPick: Bool { (useStudioPhoto && studioPhoto != nil) || croppedPhoto != nil }

    /// Fotos für die Börse (Reihenfolge und Regeln in `ItemPhotos.forBoerse`).
    func boersePhotos(fresh: [Data] = []) -> [Data] {
        ItemPhotos.forBoerse(handover: handoverPhoto, stored: scanPhotos, ownPick: hasOwnHandoverPick, fresh: fresh)
    }
}
