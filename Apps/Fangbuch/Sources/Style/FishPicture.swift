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

    static func image(_ data: Data?) -> UIImage? {
        guard let data, !data.isEmpty else { return nil }
        let key = data as NSData
        if let hit = cache.object(forKey: key) { return hit }
        guard let image = UIImage(data: data) else { return nil }
        cache.setObject(image, forKey: key)
        return image
    }
}

/// Das eigene Foto klein neben Art und Datum, immer rechteckig und mit Umgebung.
struct CatchPhoto: View {
    let image: UIImage
    let width: CGFloat
    let height: CGFloat

    init(image: UIImage, width: CGFloat = 48, height: CGFloat = 48) {
        self.image = image
        self.width = width
        self.height = height
    }

    /// Foto eines Fangs, `nil` = keins gespeichert oder nicht lesbar.
    @MainActor
    init?(_ data: Data?, width: CGFloat = 48, height: CGFloat = 48) {
        guard let image = FangPhoto.image(data) else { return nil }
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

/// Kleines Bild einer Zeile, 56×48: immer die Zeichnung der Art, damit die Liste ruhig bleibt und sich die Arten vergleichen lassen. Das Foto
/// ist einen Tipp entfernt. Nur ohne bekannte Art steht das Foto hier.
struct CatchThumb: View {
    let item: Catch

    var body: some View {
        if item.fishSpecies == .other, let photo = CatchPhoto(item.photo, width: 56) {
            photo
        } else {
            FishThumb(picture: .of(item))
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
