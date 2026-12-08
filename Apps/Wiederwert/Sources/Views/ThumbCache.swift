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

    /// Schlüssel aus Länge, Anfang und Ende des Fotos und der Größe. WW-0121: nicht mehr über das ganze Foto gerechnet
    /// (lief bei jedem Zeichnen); JPEG-Dateien unterscheiden sich am Ende (Bilddaten) und in der Länge.
    static func key(_ data: Data, pixels: CGFloat) -> String {
        var hasher = Hasher()
        hasher.combine(data.count)
        hasher.combine(data.prefix(64))
        hasher.combine(data.suffix(256))
        return "\(hasher.finalize())-\(data.count)-\(Int(pixels))"
    }

    /// WW-0121: nur nachsehen, nie im Hauptfaden verkleinern.
    static func cached(for data: Data, points: CGFloat) -> UIImage? {
        cache.object(forKey: key(data, pixels: pixels(for: points)) as NSString)
    }

    /// WW-0121: außerhalb des Hauptfadens verkleinern und merken.
    static func load(for data: Data, points: CGFloat) async -> UIImage? {
        if let hit = cached(for: data, points: points) { return hit }
        return await Task.detached(priority: .utility) { ThumbCache.image(for: data, points: points) }.value
    }

    /// Verkleinern (oder aus dem Speicher). Läuft in `load` im Hintergrund; direkt nur in Tests.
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
