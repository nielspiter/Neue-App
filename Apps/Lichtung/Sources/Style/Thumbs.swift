import SwiftUI
import UIKit

/// Vorschaubild eines Bildes oder Videos: echtes Bild aus der Mediathek oder (Demo) ein Beispiel.
struct AssetThumb: View {
    let item: LibItem
    var contentMode: ContentMode = .fill
    @State private var image: UIImage?
    @Environment(\.displayScale) private var displayScale

    var body: some View {
        GeometryReader { geo in
            ZStack {
                if let demo = item.demo {
                    DemoThumb(look: demo, variant: DemoThumb.variant(item.id))
                } else if let image {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: contentMode)
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
                } else {
                    LStyle.card
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .clipped()
            .task(id: item.id) {
                guard item.demo == nil else { return }
                let side = max(geo.size.width, geo.size.height) * displayScale
                image = await ThumbLoader.image(id: item.id, side: max(120, side))
            }
        }
        .accessibilityHidden(true)
    }
}

/// Beispielbild für den Demo-Modus: gemeinfreies Foto (Resources/DemoPhotos/LIZENZEN.md) oder gezeichneter Screenshot.
struct DemoThumb: View {
    let look: DemoLook
    /// Nummer des Bildes in seiner Serie: leicht anderer Ausschnitt.
    var variant = 0

    static let photos = ["demo-pasta", "demo-kaefer", "demo-fruehstueck", "demo-hund", "demo-salat", "demo-katze", "demo-pusteblume"]
    private static var cache: [String: UIImage] = [:]

    @MainActor static func photo(_ palette: Int) -> UIImage? {
        let name = photos[((palette % photos.count) + photos.count) % photos.count]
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
                    Image(uiImage: photo)
                        .resizable()
                        .scaledToFill()
                        // Aus der Hand geschossen: Ausschnitt und Neigung wandern ein wenig. Der Ausschnitt ist immer größer als der Rahmen,
                        // sonst käme beim Neigen und Weichzeichnen an der Kante der Grund durch.
                        .frame(width: geo.size.width, height: geo.size.height)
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
