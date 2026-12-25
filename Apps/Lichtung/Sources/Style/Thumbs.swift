import SwiftUI
import UIKit

/// Vorschaubild eines Bildes oder Videos: echtes Bild aus der Mediathek oder (Demo) ein Beispiel. Der Ausschnitt richtet sich nach dem
/// Motiv, damit niemandem der Kopf fehlt.
struct AssetThumb: View {
    let item: LibItem
    @State private var thumb: ThumbLoader.Thumb?
    @Environment(\.displayScale) private var displayScale

    var body: some View {
        GeometryReader { geo in
            ZStack {
                if let demo = item.demo {
                    DemoThumb(look: demo, variant: DemoThumb.variant(item.id))
                } else if let thumb {
                    CroppedPhoto(image: thumb.image, focus: thumb.focus, frame: geo.size).clipped()
                } else {
                    LStyle.card
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .clipped()
            .task(id: item.id) {
                guard item.demo == nil else { return }
                thumb = await ThumbLoader.thumb(item, frame: geo.size, scale: displayScale)
            }
        }
        .accessibilityHidden(true)
    }
}

/// Bild, das seinen Rahmen füllt und dabei das Motiv zeigt.
private struct CroppedPhoto: View {
    let image: UIImage
    let focus: CGPoint
    let frame: CGSize

    var body: some View {
        let place = PhotoCrop.place(image.size, in: frame, focus: focus)
        Image(uiImage: image)
            .resizable()
            .frame(width: place.width, height: place.height)
            .offset(x: place.minX, y: place.minY)
            .frame(width: frame.width, height: frame.height, alignment: .topLeading)
    }
}

/// Beispielbild für den Demo-Modus: gemeinfreies Foto (Resources/DemoPhotos/LIZENZEN.md) oder gezeichneter Screenshot.
struct DemoThumb: View {
    let look: DemoLook
    /// Nummer des Bildes in seiner Serie: leicht anderer Ausschnitt.
    var variant = 0

    static let photos = ["demo-pasta", "demo-kaefer", "demo-fruehstueck", "demo-hund", "demo-salat", "demo-katze", "demo-pusteblume"]
    /// Mitte des Motivs je Foto, in derselben Reihenfolge.
    private static let focuses = [CGPoint(x: 0.4, y: 0.4), CGPoint(x: 0.47, y: 0.55), CGPoint(x: 0.52, y: 0.5), CGPoint(x: 0.5, y: 0.15),
                                  CGPoint(x: 0.5, y: 0.5), CGPoint(x: 0.52, y: 0.44), CGPoint(x: 0.45, y: 0.55)]

    private static func index(_ palette: Int) -> Int { ((palette % photos.count) + photos.count) % photos.count }
    private static var cache: [String: UIImage] = [:]

    @MainActor static func photo(_ palette: Int) -> UIImage? {
        let name = photos[index(palette)]
        if let hit = cache[name] { return hit }
        guard let path = Bundle.main.path(forResource: name, ofType: "jpg"), let image = UIImage(contentsOfFile: path) else { return nil }
        cache[name] = image
        return image
    }

    /// "demo-ser-0-3" → 3; alles andere → 0 (Kopien sind gleich, Fotos im Durchgang ganz).
    static func variant(_ id: String) -> Int {
        guard id.hasPrefix("demo-ser-"), let last = id.split(separator: "-").last else { return 0 }
        return Int(last) ?? 0
    }

    private var step: Int { variant % 4 }

    var body: some View {
        if look.head.isEmpty {
            GeometryReader { geo in
                if let photo = Self.photo(look.palette) {
                    CroppedPhoto(image: photo, focus: Self.focuses[Self.index(look.palette)], frame: geo.size)
                        // Aus der Hand geschossen: Ausschnitt und Neigung wandern ein wenig. Der Ausschnitt ist immer größer als der Rahmen,
                        // sonst käme beim Neigen und Weichzeichnen an der Kante der Grund durch.
                        .scaleEffect(1 + (step > 0 ? 0.1 : 0) + CGFloat(step) * 0.05)
                        .rotationEffect(.degrees(Double(step) * (step % 2 == 0 ? 1.4 : -1.1)))
                        .clipped()
                        .blur(radius: look.flaw == .blurry ? geo.size.width * 0.025 : 0, opaque: true)
                        .brightness(look.flaw == .tooDark ? -0.42 : (look.flaw == .tooBright ? 0.36 : 0))
                        .clipped()
                } else {
                    LStyle.card
                }
            }
        } else {
            DemoScreen(head: look.head)
        }
    }
}
