import UIKit
import PhotoCore

/// WW-0108 (Leistung bei vielen Teilen): Vorschaubilder im Stapel werden einmal verkleinert und gemerkt, statt bei jedem
/// Zeichnen ein 640-Pixel-JPEG im Hauptfaden zu entschlüsseln. Schlüssel: Inhalt des Fotos und Größe; ein geändertes Foto
/// bekommt so von selbst ein neues Bild. Nur im Speicher (nichts auf der Platte), das System leert ihn bei Bedarf.
/// Nur mit `NewSurface.isOn` genutzt (`ItemThumb`). `NSCache` ist fadensicher; der Zähler dient nur Tests.
enum ThumbCache {
    private static let cache: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.countLimit = 600
        return cache
    }()

    /// Wie oft wirklich verkleinert wurde (für den Leistungstest).
    private(set) static var decodes = 0

    /// Pixel der längeren Seite für eine Breite in Punkten (3-fache Bildschirmdichte, aufgerundet).
    static func pixels(for points: CGFloat) -> CGFloat { (points * 3).rounded(.up) }

    /// Schlüssel aus Fotoinhalt, Länge und Größe.
    static func key(_ data: Data, pixels: CGFloat) -> String {
        var hasher = Hasher()
        hasher.combine(data)
        return "\(hasher.finalize())-\(data.count)-\(Int(pixels))"
    }

    static func image(for data: Data, points: CGFloat) -> UIImage? {
        let pixels = pixels(for: points)
        let key = key(data, pixels: pixels) as NSString
        if let hit = cache.object(forKey: key) { return hit }
        decodes += 1
        guard let image = ImagePrep.downsampled(data: data, maxSide: pixels) else { return nil }
        cache.setObject(image, forKey: key)
        return image
    }

    /// Für Tests: leeren und Zähler zurücksetzen.
    static func reset() {
        cache.removeAllObjects()
        decodes = 0
    }
}
