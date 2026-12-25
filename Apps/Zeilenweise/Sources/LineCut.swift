import SwiftUI
import UIKit

/// Ausschnitt aus dem Foto einer Seite: gerade geschnitten, dazu die Farbe des Papiers an dieser Stelle.
struct LineCut: @unchecked Sendable {
    let image: UIImage
    let paper: Color
    var aspect: CGFloat { image.size.height > 0 ? image.size.width / image.size.height : 14 }
}

/// Schneidet Zeilen aus dem Foto. Alles läuft auf dem iPhone, aus den Zeilenkoordinaten der Auswertung.
enum PaperCut {
    /// Mehr Bildpunkte braucht die Anzeige nicht.
    static let maxWidth: CGFloat = 1400

    static func make(from page: UIImage, top: Double, bottom: Double) -> LineCut? {
        guard let strip = LineGeometry.strip(of: page, top: top, bottom: bottom), let cg = strip.cgImage else { return nil }
        let scale = min(1, maxWidth / CGFloat(cg.width))
        let size = CGSize(width: max(2, (CGFloat(cg.width) * scale).rounded()), height: max(2, (CGFloat(cg.height) * scale).rounded()))
        // Eigenes kleines Bild: So bleibt nicht für jede Zeile das ganze Foto im Speicher.
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = true
        let image = UIGraphicsImageRenderer(size: size, format: format).image { _ in strip.draw(in: CGRect(origin: .zero, size: size)) }
        return LineCut(image: image, paper: Color(uiColor: paper(of: image)))
    }

    /// Farbe des Papiers: Mittel der helleren Bildpunkte. Die dunkelsten sind Tinte, die hellsten oft Glanz.
    static func paper(of image: UIImage) -> UIColor {
        let fallback = UIColor(white: 0.85, alpha: 1)
        let width = 64, height = 16
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        let drawn = pixels.withUnsafeMutableBytes { raw -> Bool in
            guard let cg = image.cgImage,
                  let context = CGContext(data: raw.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                          space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            context.interpolationQuality = .medium
            context.draw(cg, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        guard drawn else { return fallback }
        func light(_ i: Int) -> Int { Int(pixels[4 * i]) + Int(pixels[4 * i + 1]) + Int(pixels[4 * i + 2]) }
        let order = (0..<(width * height)).sorted { light($0) < light($1) }
        let bright = order[(order.count * 55 / 100)..<(order.count * 85 / 100)]
        func mean(_ channel: Int) -> CGFloat { CGFloat(bright.reduce(0) { $0 + Int(pixels[4 * $1 + channel]) }) / CGFloat(255 * bright.count) }
        return UIColor(red: mean(0), green: mean(1), blue: mean(2), alpha: 1)
    }
}

/// Streifen einer Seite für die Leseansicht: einmal schneiden und behalten. Gerechnet wird im Hintergrund; die Höhe jeder Zeile
/// steht schon vorher fest.
@MainActor
@Observable
final class PageStrips {
    let pages: [UIImage]
    private var cuts: [String: LineCut] = [:]
    private var inks: [String: InkLine] = [:]
    /// Lage je Zeile (mit der Verschiebung des Nutzers).
    @ObservationIgnored private var positions: [String: (top: Double, bottom: Double)] = [:]
    @ObservationIgnored private var inkPositions: [String: (top: Double, bottom: Double)] = [:]

    init(pages: [UIImage]) { self.pages = pages.map(LineGeometry.upright) }

    private func photo(_ line: ReadLine) -> UIImage? { pages.indices.contains(line.page - 1) ? pages[line.page - 1] : nil }

    func hasPhoto(_ line: ReadLine) -> Bool { photo(line) != nil }

    func cut(of line: ReadLine) -> LineCut? { cuts[line.id] }

    /// Freigestellte Tinte; `nil`, solange sie nicht verlangt wurde oder sich nicht sauber abheben lässt.
    func ink(of line: ReadLine) -> InkLine? { inks[line.id] }

    func aspect(of line: ReadLine, in text: PageText) -> CGFloat {
        let place = text.position(line)
        return LineGeometry.aspect(of: photo(line)?.size ?? .zero, top: place.top, bottom: place.bottom)
    }

    /// Schneidet die Zeilen. Fertige mit unveränderter Lage werden nicht noch einmal geschnitten.
    func prepare(_ lines: [ReadLine], in text: PageText) async {
        for line in lines {
            let place = text.position(line)
            if cuts[line.id] != nil, let old = positions[line.id], old == place { continue }
            guard let page = photo(line) else { continue }
            positions[line.id] = place
            let made = await Task.detached(priority: .userInitiated) { PaperCut.make(from: page, top: place.top, bottom: place.bottom) }.value
            guard !Task.isCancelled else { return }
            // Wurde die Zeile inzwischen weiter verschoben, gilt das neuere Ergebnis.
            if let now = positions[line.id], now == place { cuts[line.id] = made }
        }
    }

    /// Stellt die Tinte der Zeilen frei (nur für „Nur Tinte zeigen“).
    func prepareInk(_ lines: [ReadLine], in text: PageText) async {
        for line in lines {
            let place = text.position(line)
            if let old = inkPositions[line.id], old == place { continue }
            guard let page = photo(line), let strip = LineGeometry.strip(of: page, top: place.top, bottom: place.bottom) else { continue }
            let words = line.original
            let made = await Task.detached(priority: .userInitiated) { InkMask.make(from: strip, text: words) }.value
            guard !Task.isCancelled else { return }
            inkPositions[line.id] = place
            inks[line.id] = made
        }
    }
}

/// Einzelne Ausschnitte für Start, Mappe, Wörterbuch und „Namen und Daten“, mit kleinem Zwischenspeicher.
@MainActor
enum CutStore {
    private final class Box<Value> {
        let value: Value
        init(_ value: Value) { self.value = value }
    }

    private static let cuts: NSCache<NSString, Box<LineCut>> = {
        let cache = NSCache<NSString, Box<LineCut>>()
        cache.countLimit = 80
        return cache
    }()
    private static let inks: NSCache<NSString, Box<InkLine?>> = {
        let cache = NSCache<NSString, Box<InkLine?>>()
        cache.countLimit = 40
        return cache
    }()
    private static let photos: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.countLimit = 3
        return cache
    }()

    static func clear() {
        cuts.removeAllObjects()
        inks.removeAllObjects()
        photos.removeAllObjects()
    }

    private static func photo(_ source: PageSource, _ page: Int) -> UIImage? {
        let key = "\(source.id)|\(page)" as NSString
        if let known = photos.object(forKey: key) { return known }
        let all = source.images()
        guard all.indices.contains(page - 1) else { return nil }
        let image = LineGeometry.upright(all[page - 1])
        photos.setObject(image, forKey: key)
        return image
    }

    /// Lage mehrerer Zeilen einer Seite zusammen.
    static func place(_ lines: [ReadLine], in page: PageText) -> (top: Double, bottom: Double) {
        let all = lines.map(page.position)
        return (all.map(\.top).min() ?? 0, all.map(\.bottom).max() ?? 0)
    }

    static func key(_ source: PageSource, _ lines: [ReadLine]) -> String {
        let place = place(lines, in: source.page)
        return "\(source.id)|\(lines.first?.page ?? 1)|\(place.top)|\(place.bottom)"
    }

    /// Schon fertig geschnitten?
    static func ready(_ source: PageSource, _ lines: [ReadLine]) -> LineCut? { cuts.object(forKey: key(source, lines) as NSString)?.value }

    static func cut(_ source: PageSource, _ lines: [ReadLine]) async -> LineCut? {
        if let known = ready(source, lines) { return known }
        guard let first = lines.first, let page = photo(source, first.page) else { return nil }
        let place = place(lines, in: source.page)
        guard let made = await Task.detached(priority: .userInitiated, operation: { PaperCut.make(from: page, top: place.top, bottom: place.bottom) }).value
        else { return nil }
        cuts.setObject(Box(made), forKey: key(source, lines) as NSString)
        return made
    }

    /// Wortstellen einer Zeile; `nil`, wenn sich die Schrift nicht sauber abhebt.
    static func ink(_ source: PageSource, _ line: ReadLine) async -> InkLine? {
        let key = "\(key(source, [line]))|\(line.id)" as NSString
        if let known = inks.object(forKey: key) { return known.value }
        let place = source.page.position(line)
        guard let page = photo(source, line.page), let strip = LineGeometry.strip(of: page, top: place.top, bottom: place.bottom) else { return nil }
        let words = line.original
        let made = await Task.detached(priority: .userInitiated) { InkMask.make(from: strip, text: words) }.value
        inks.setObject(Box(made), forKey: key)
        return made
    }
}
