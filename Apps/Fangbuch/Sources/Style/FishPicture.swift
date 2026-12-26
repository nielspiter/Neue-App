import SwiftUI
import UIKit
import PhotoCore

/// Womit ein Fang am Lineal hängt: immer mit der Zeichnung seiner Art, nie mit einem ausgeschnittenen Foto. Die Zeichnung misst, das
/// eigene Foto bleibt ein Foto (`CatchPhoto`). Der graue Schatten (`outline`) steht für Längen, die nicht als Rekord zählen, und
/// auf leeren Seiten für den ersten Fisch.
enum FishPicture: Equatable {
    case drawing(FishFigure)
    case outline(FishFigure)

    var figure: FishFigure {
        switch self {
        case .drawing(let figure), .outline(let figure): return figure
        }
    }

    /// Höhe im Verhältnis zur Länge.
    var ratio: CGFloat { figure.ratio }

    static func of(_ item: Catch) -> FishPicture { .drawing(.of(item.fishSpecies)) }
}

/// Der Fisch, füllt die Breite seines Rahmens. Der Schatten nimmt dasselbe Bild, seine Kanten sind also genauso fein.
struct FishImage: View {
    let picture: FishPicture
    /// Deckt Linien dahinter ab: Die Flossen sind leicht durchscheinend.
    var covers = false
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        Group {
            switch picture {
            case .drawing(let figure):
                Image(figure.assetName).resizable().interpolation(.high)
                    .brightness(scheme == .dark ? 0.05 : 0)
                    .background {
                        if covers {
                            Image(figure.assetName).renderingMode(.template).resizable().foregroundStyle(FangStyle.paper)
                        }
                    }
            case .outline(let figure):
                Image(figure.assetName).renderingMode(.template).resizable().interpolation(.high).foregroundStyle(FangStyle.shadow)
            }
        }
        .accessibilityHidden(true)
    }
}

/// Der liegende Fisch in fester Breite, für Zeilen und kleine Bilder.
struct FishView: View {
    let picture: FishPicture
    let width: CGFloat

    var body: some View {
        Group {
            if case .drawing(let figure) = picture, let small = SmallFish.image(figure, width: width) {
                Image(uiImage: small).resizable().interpolation(.high).accessibilityHidden(true)
            } else {
                FishImage(picture: picture)
            }
        }
        .frame(width: width, height: width * picture.ratio)
    }
}

/// Kleine Fassungen der Zeichnungen. Die Bilder sind 1200 Pixel breit; erst beim Zeichnen auf Daumennagelgröße verkleinert, bekämen
/// sie gezackte Ränder.
@MainActor
enum SmallFish {
    /// Bis zu dieser Breite in Punkten lohnt die kleine Fassung.
    static let limit: CGFloat = 130
    private static let cache = NSCache<NSString, UIImage>()

    static func image(_ figure: FishFigure, width: CGFloat) -> UIImage? {
        guard width > 0, width <= limit else { return nil }
        // In Stufen von 10 Punkten, damit nicht jede Länge ein eigenes Bild braucht.
        let step = (width / 10).rounded(.up) * 10
        let key = "\(figure.rawValue)-\(Int(step))" as NSString
        if let hit = cache.object(forKey: key) { return hit }
        guard let source = UIImage(named: figure.assetName) else { return nil }
        let size = CGSize(width: step, height: step * figure.ratio)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 3
        format.opaque = false
        let small = UIGraphicsImageRenderer(size: size, format: format).image { context in
            context.cgContext.interpolationQuality = .high
            source.draw(in: CGRect(origin: .zero, size: size))
        }
        cache.setObject(small, forKey: key)
        return small
    }
}

/// Gelesene Fangbilder, damit Listen beim Rollen nicht jedes Bild neu lesen.
@MainActor
enum FangPhoto {
    private static let cache: NSCache<NSData, UIImage> = {
        let cache = NSCache<NSData, UIImage>()
        cache.countLimit = 80
        return cache
    }()

    private static let small: NSCache<NSString, UIImage> = {
        let cache = NSCache<NSString, UIImage>()
        cache.countLimit = 120
        return cache
    }()

    /// Das Foto für eine kleine Kachel, ohne leeren Rand (`PhotoTrim`).
    /// In der Größe der Kachel gerechnet: Erst beim Zeichnen verkleinert, wirkten Gras und Kies überschärft.
    static func tile(_ data: Data?, size: CGSize, ends: FishEnds? = nil) -> UIImage? {
        guard let data, let full = Self.image(data) else { return nil }
        let key = "\(data.count)-\(data.hashValue)-\(Int(size.width))x\(Int(size.height))" as NSString
        if let hit = small.object(forKey: key) { return hit }
        // Ist bekannt, wo der Fisch liegt, rückt er in die Mitte; sonst fällt nur ein leerer Rand weg.
        let trimmed = ends == nil ? PhotoTrim.apply(full, aspect: size.width / max(size.height, 1)) : full
        let place = PhotoFrame.rect(image: trimmed.size, box: size, ends: ends)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 3
        format.opaque = true
        let tile = UIGraphicsImageRenderer(size: size, format: format).image { context in
            context.cgContext.interpolationQuality = .high
            trimmed.draw(in: place)
        }
        small.setObject(tile, forKey: key)
        return tile
    }

    static func image(_ data: Data?) -> UIImage? {
        guard let data, !data.isEmpty else { return nil }
        let key = data as NSData
        if let hit = cache.object(forKey: key) { return hit }
        guard let image = UIImage(data: data) else { return nil }
        cache.setObject(image, forKey: key)
        return image
    }
}

/// Ausschnitt für ein kleines Bild. Liegt der Fang auf einem einfarbigen Grund (Matte, Wanne, Nacht), fällt der leere Rand weg, sonst
/// bliebe vom Fisch nur ein Fleck. Der Fisch wird dabei nie angeschnitten. Reine Logik, getestet.
enum PhotoTrim {
    /// So weit darf ein Bildpunkt vom Grund abweichen (0 bis 255).
    private static let same = 34
    /// Breite des Rasters, auf dem gesucht wird.
    static let grid = 48

    /// Bereich des Motivs als Anteil des Bilds, `nil` = kein einfarbiger Rand oder nichts zu gewinnen.
    /// `pixels` = Rot, Grün, Blau, Alpha je Punkt, zeilenweise.
    static func subject(_ pixels: [UInt8], columns: Int, rows: Int) -> CGRect? {
        guard columns > 3, rows > 3, pixels.count >= columns * rows * 4 else { return nil }
        func color(_ x: Int, _ y: Int) -> [Int] {
            let start = (y * columns + x) * 4
            return pixels[start..<start + 3].map(Int.init)
        }
        func distance(_ a: [Int], _ b: [Int]) -> Int { zip(a, b).map { abs($0 - $1) }.max() ?? 0 }
        let ground = color(0, 0)
        // Alle vier Ränder müssen derselbe Grund sein, sonst gehört die Umgebung zum Bild.
        var edge: [(Int, Int)] = []
        for x in 0..<columns { edge += [(x, 0), (x, rows - 1)] }
        for y in 0..<rows { edge += [(0, y), (columns - 1, y)] }
        guard edge.allSatisfy({ distance(color($0.0, $0.1), ground) <= same }) else { return nil }
        var left = columns, right = -1, first = rows, last = -1
        for y in 0..<rows {
            for x in 0..<columns where distance(color(x, y), ground) > same {
                left = min(left, x)
                right = max(right, x)
                first = min(first, y)
                last = max(last, y)
            }
        }
        // Ein paar Punkte sind noch kein Fisch.
        guard right - left >= columns / 6, last - first >= rows / 10 else { return nil }
        return CGRect(x: CGFloat(left) / CGFloat(columns), y: CGFloat(first) / CGFloat(rows),
                      width: CGFloat(right - left + 1) / CGFloat(columns), height: CGFloat(last - first + 1) / CGFloat(rows))
    }

    /// Ausschnitt im Seitenverhältnis `aspect` (Breite durch Höhe) um das Motiv, mit etwas Luft, immer innerhalb des Bilds.
    static func frame(_ subject: CGRect, in size: CGSize, aspect: CGFloat) -> CGRect {
        guard size.width > 0, size.height > 0, aspect > 0 else { return CGRect(origin: .zero, size: size) }
        let width = subject.width * size.width * 1.06, height = subject.height * size.height * 1.06
        var wide = max(width, height * aspect)
        // Größer als das Bild geht nicht.
        wide = min(wide, size.width, size.height * aspect)
        let tall = wide / aspect
        let x = min(max(subject.midX * size.width - wide / 2, 0), size.width - wide)
        let y = min(max(subject.midY * size.height - tall / 2, 0), size.height - tall)
        return CGRect(x: x, y: y, width: wide, height: tall)
    }

    /// Wie `frame`, aber der Fisch bleibt immer ganz: Reicht das Bild dafür nicht, ragt der Ausschnitt oben und unten (oder an den Seiten)
    /// über den Rand, dort wird der Grund ergänzt.
    static func whole(_ subject: CGRect, in size: CGSize, aspect: CGFloat) -> CGRect {
        let inside = frame(subject, in: size, aspect: aspect)
        guard size.width > 0, size.height > 0, aspect > 0 else { return inside }
        let width = subject.width * size.width, height = subject.height * size.height
        guard inside.width < width || inside.height < height else { return inside }
        let wide = max(width, height * aspect) * 1.03
        let tall = wide / aspect
        return CGRect(x: subject.midX * size.width - wide / 2, y: subject.midY * size.height - tall / 2, width: wide, height: tall)
    }

    /// Das Bild auf den Ausschnitt gebracht; ohne leeren Rand unverändert.
    static func apply(_ image: UIImage, aspect: CGFloat) -> UIImage {
        guard image.size.width > 0, image.size.height > 0 else { return image }
        let columns = grid, rows = max(Int((CGFloat(grid) * image.size.height / image.size.width).rounded()), 4)
        var pixels = [UInt8](repeating: 0, count: columns * rows * 4)
        let drawn = pixels.withUnsafeMutableBytes { bytes -> Bool in
            guard let context = CGContext(data: bytes.baseAddress, width: columns, height: rows, bitsPerComponent: 8, bytesPerRow: columns * 4,
                                          space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
            else { return false }
            // Wie auf dem Bildschirm: oben ist oben, auch bei gedrehten Fotos.
            context.translateBy(x: 0, y: CGFloat(rows))
            context.scaleBy(x: 1, y: -1)
            UIGraphicsPushContext(context)
            image.draw(in: CGRect(x: 0, y: 0, width: columns, height: rows))
            UIGraphicsPopContext()
            return true
        }
        guard drawn, let found = Self.subject(pixels, columns: columns, rows: rows) else { return image }
        let part = Self.whole(found, in: image.size, aspect: aspect)
        guard part.width >= 1, part.height >= 1 else { return image }
        let shrink = min(1, 240 / part.width)
        let size = CGSize(width: part.width * shrink, height: part.height * shrink)
        let corners = [ground(pixels, at: 0), ground(pixels, at: columns * rows - 1)]
        return UIGraphicsImageRenderer(size: size).image { context in
            // Nur sichtbar, wo der Ausschnitt über das Bild hinausragt: oben und links wie die erste Ecke, unten und rechts wie die letzte.
            let bounds = CGRect(origin: .zero, size: size)
            corners[0].setFill()
            context.fill(bounds)
            corners[1].setFill()
            let isTall = part.height > image.size.height
            context.fill(isTall ? bounds.divided(atDistance: size.height / 2, from: .maxYEdge).slice
                         : bounds.divided(atDistance: size.width / 2, from: .maxXEdge).slice)
            image.draw(in: CGRect(x: -part.minX * shrink, y: -part.minY * shrink,
                                  width: image.size.width * shrink, height: image.size.height * shrink))
        }
    }

    /// Farbe des Grunds an einem Punkt des Rasters.
    private static func ground(_ pixels: [UInt8], at index: Int) -> UIColor {
        let parts = (0..<3).map { CGFloat(pixels[index * 4 + $0]) / 255 }
        return UIColor(red: parts[0], green: parts[1], blue: parts[2], alpha: 1)
    }
}

/// Das eigene Foto klein neben Art und Datum, immer rechteckig und mit Umgebung. Drei zu zwei wie ein Querformat: Vom Fisch fehlt nichts.
struct CatchPhoto: View {
    let image: UIImage
    let width: CGFloat
    let height: CGFloat

    /// Foto eines Fangs, `nil` = keins gespeichert oder nicht lesbar.
    @MainActor
    init?(_ data: Data?, width: CGFloat = 60, height: CGFloat = 40, ends: FishEnds? = nil) {
        guard let image = FangPhoto.tile(data, size: CGSize(width: width, height: height), ends: ends) else { return nil }
        self.image = image
        self.width = width
        self.height = height
    }

    var body: some View {
        Color.clear
            .overlay { Image(uiImage: image).resizable().scaledToFill() }
            .frame(width: width, height: height)
            .clipShape(RoundedRectangle(cornerRadius: FangStyle.cornerSmall, style: .continuous))
            .accessibilityHidden(true)
    }
}

/// Kleines Bild einer Zeile, 72×48: das eigene Foto, sonst die Zeichnung der Art.
struct CatchThumb: View {
    let item: Catch

    var body: some View {
        if let photo = CatchPhoto(item.photo, width: 72, height: 48, ends: item.analysis?.ends) {
            photo
        } else {
            FishThumb(picture: .of(item)).frame(width: 72)
        }
    }
}

/// Ein kleiner Fisch vor einer Zeile, 56×48.
struct FishThumb: View {
    let picture: FishPicture

    var body: some View {
        let width = min(56, 40 / max(picture.ratio, 0.01))
        FishView(picture: picture, width: width)
            .frame(width: 56, height: 48)
            .accessibilityHidden(true)
    }
}
