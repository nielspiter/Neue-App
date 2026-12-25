import SwiftUI
import UIKit
import PhotoCore

/// Womit ein Fang am Lineal hängt: der eigene freigestellte Fisch, die Silhouette der Art oder nur ihr Umriss.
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

    /// Das eigene Bild zuerst, sonst die Silhouette der Art. Gilt überall gleich, auch in Rekorden, Gewässern und im Schwarm.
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

/// Der Fisch, füllt die Breite seines Rahmens. Ohne Freisteller immer dieselbe ruhige Silhouette in einem Ton: Sie gibt nicht vor, ein
/// Foto zu sein. Nur Geschätztes ohne eigenes Bild ist ein Umriss.
struct FishImage: View {
    let picture: FishPicture
    /// Ton der Silhouette; klein in Zeilen etwas dunkler, sonst verschwände sie.
    var tone: Color = FangStyle.fish

    var body: some View {
        Group {
            switch picture {
            case .cutout(let image): Image(uiImage: image).resizable().interpolation(.high)
            case .drawing(let figure): FishOutline(figure: figure).fill(tone)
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
        FishImage(picture: picture, tone: FangStyle.tick)
            .frame(width: width, height: width * picture.ratio)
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
