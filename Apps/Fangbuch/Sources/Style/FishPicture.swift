import SwiftUI
import UIKit
import PhotoCore

/// Womit ein Fang am Lineal liegt: der eigene freigestellte Fisch, die Zeichnung der Art oder nur ihr Umriss.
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

    /// Das eigene Bild zuerst, sonst die Zeichnung der Art.
    @MainActor
    static func of(_ item: Catch) -> FishPicture {
        if let image = FangPhoto.image(item.cutout) { return .cutout(image) }
        return .drawing(.of(item.fishSpecies))
    }

    /// Nebeneinander liegen Fische immer in einer Bildsprache: eigene Bilder nur, wenn es von allen eins gibt, sonst lauter
    /// Zeichnungen (reine Logik, getestet).
    static func showsOwn(_ cutouts: [Data?]) -> Bool {
        !cutouts.isEmpty && cutouts.allSatisfy { !($0 ?? Data()).isEmpty }
    }

    var isCutout: Bool {
        if case .cutout = self { return true }
        return false
    }
}

/// Der Fisch, füllt die Breite seines Rahmens.
struct FishImage: View {
    let picture: FishPicture

    var body: some View {
        Group {
            switch picture {
            case .cutout(let image): Image(uiImage: image).resizable().interpolation(.high)
            case .drawing(let figure): Image(figure.assetName).resizable()
            case .outline(let figure):
                FishOutline(figure: figure).stroke(FangStyle.tick, style: StrokeStyle(lineWidth: 1.6, lineJoin: .round))
            }
        }
        .accessibilityHidden(true)
    }
}

/// Der Fisch in fester Breite.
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

/// Der Fisch unter dem Lineal: Maul bei 0, Schwanzende bei seiner Länge, `top` ist das Ende des Lineals.
/// Die Höhe folgt immer der Breite, sonst stimmte der Maßstab nicht.
struct FishOnTape: View {
    let picture: FishPicture
    let length: Double
    let top: Double
    /// Wie weit der Fisch schon zu sehen ist (0 bis 1).
    var progress: Double = 1

    var body: some View {
        let share = CGFloat(TapeMath.position(length, max: top))
        let aspect = 1 / max(share * picture.ratio, 0.01)
        Color.clear
            .aspectRatio(aspect, contentMode: .fit)
            .frame(maxWidth: .infinity)
            .fixedSize(horizontal: false, vertical: true)
            .overlay {
                GeometryReader { geo in
                    FishImage(picture: picture).frame(width: geo.size.width * share, height: geo.size.height)
                }
            }
            .mask(alignment: .leading) {
                // Luft rundum, damit Umrisse nicht an der Kante abgeschnitten werden.
                Rectangle().padding(-3).scaleEffect(x: max(CGFloat(progress), 0.001), y: 1, anchor: .leading)
            }
            .padding(.horizontal, FangStyle.gutter)
            .accessibilityHidden(true)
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

/// Kleines Bild einer Zeile, 64×48: der freigestellte Fisch, sonst das eigene Foto, sonst die Zeichnung.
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
