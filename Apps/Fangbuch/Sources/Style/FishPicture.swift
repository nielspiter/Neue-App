import SwiftUI
import UIKit
import PhotoCore

/// Womit ein Fang am Lineal hängt: der eigene freigestellte Fisch, die Zeichnung der Art oder nur ihr Umriss.
enum FishPicture {
    case cutout(UIImage)
    case drawing(FishFigure)
    case outline(FishFigure)

    /// Höhe im Verhältnis zur Länge.
    var ratio: CGFloat {
        switch self {
        case .cutout(let image): return image.size.width > 0 ? image.size.height / image.size.width : 0.3
        case .drawing(let figure), .outline(let figure): return figure.ratio
        }
    }

    /// Das eigene Bild zuerst, sonst die Zeichnung der Art. Gilt überall gleich, auch in Rekorden, Gewässern und im Schwarm.
    @MainActor
    static func of(_ item: Catch) -> FishPicture { of(cutout: item.cutout, species: item.fishSpecies) }

    @MainActor
    static func of(cutout: Data?, species: FishSpecies) -> FishPicture {
        if let image = FangPhoto.image(cutout) { return .cutout(image) }
        return .drawing(.of(species))
    }

    var isCutout: Bool {
        if case .cutout = self { return true }
        return false
    }
}

/// Der Fisch, füllt die Breite seines Rahmens. Ohne Freisteller die Zeichnung der Art. Nur Geschätztes ohne eigenes Bild ist ein Umriss.
struct FishImage: View {
    let picture: FishPicture

    var body: some View {
        Group {
            switch picture {
            case .cutout(let image): Image(uiImage: image).resizable().interpolation(.high)
            case .drawing(let figure): Image(figure.assetName).resizable().interpolation(.high)
            case .outline(let figure):
                FishOutline(figure: figure).stroke(FangStyle.tick, style: StrokeStyle(lineWidth: 1.5, lineJoin: .round))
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

/// Kleines Bild einer Zeile, 64×48: der freigestellte Fisch, sonst das eigene Foto, sonst die Silhouette.
struct CatchThumb: View {
    let item: Catch

    var body: some View {
        if item.cutout == nil, let photo = FangPhoto.image(item.photo) {
            Color.clear
                .overlay { Image(uiImage: photo).resizable().scaledToFill() }
                .frame(width: 64, height: 48)
                .clipShape(RoundedRectangle(cornerRadius: FangStyle.cornerSmall, style: .continuous))
                .accessibilityHidden(true)
        } else {
            FishThumb(picture: .of(item))
        }
    }
}

/// Ein Fisch auf leiser Fläche, 64×48.
struct FishThumb: View {
    let picture: FishPicture

    var body: some View {
        let width = min(54, 42 / max(picture.ratio, 0.01))
        FishView(picture: picture, width: width)
            .frame(width: 64, height: 48)
            .background(FangStyle.shade, in: RoundedRectangle(cornerRadius: FangStyle.cornerSmall, style: .continuous))
            .accessibilityHidden(true)
    }
}
