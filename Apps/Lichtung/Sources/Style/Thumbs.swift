import SwiftUI
import UIKit

/// Vorschaubild eines Bildes oder Videos: echtes Bild aus der Mediathek oder (Demo) ein Beispiel. Der Ausschnitt richtet sich nach dem
/// Motiv, damit niemandem der Kopf fehlt.
struct AssetThumb: View {
    let item: LibItem
    /// Das ganze Bild zeigen, auch wenn an den Seiten Grund frei bleibt (Tickets).
    var whole = false
    @State private var thumb: ThumbLoader.Thumb?
    @Environment(\.displayScale) private var displayScale

    var body: some View {
        GeometryReader { geo in
            ZStack {
                if let demo = item.demo {
                    if whole { LStyle.card }
                    DemoThumb(look: demo, variant: DemoThumb.variant(item.id), whole: whole)
                } else if let thumb, whole {
                    LStyle.card
                    Image(uiImage: thumb.image).resizable().scaledToFit()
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

private struct NamesFlawsKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    /// Unter den Bildern steht der Grund („unscharf“): Beispielbilder zeigen ihn dann so, dass man ihn auch klein erkennt.
    var namesFlaws: Bool {
        get { self[NamesFlawsKey.self] }
        set { self[NamesFlawsKey.self] = newValue }
    }
}

/// Beispielbild für den Demo-Modus: Foto (Herkunft: Resources/DemoPhotos/LIZENZEN.md) oder gezeichneter Screenshot.
struct DemoThumb: View {
    let look: DemoLook
    /// Nummer des Bildes in seiner Serie: eine andere Aufnahme oder, wenn es keine gibt, ein leicht anderer Ausschnitt.
    var variant = 0
    /// Gilt für gezeichnete Screenshots.
    var whole = false
    @Environment(\.namesFlaws) private var namesFlaws

    private static var cache: [String: UIImage] = [:]

    @MainActor static func photo(_ palette: Int, variant: Int = 0, blurry: Bool = false, clearly: Bool = false) -> UIImage? {
        let name = DemoMotif.at(palette).file(variant, blurry: blurry, clearly: clearly)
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

    private var motif: DemoMotif { DemoMotif.at(look.palette) }
    private var step: Int { motif.round(variant) }

    private var brightness: Double {
        switch look.flaw {
        case .tooDark: return -motif.dim
        case .tooBright: return 0.36
        default: return 0
        }
    }

    var body: some View {
        if look.head.isEmpty {
            GeometryReader { geo in
                if let photo = Self.photo(look.palette, variant: variant, blurry: look.flaw == .blurry, clearly: namesFlaws) {
                    CroppedPhoto(image: photo, focus: motif.focus, frame: geo.size)
                        // Gibt es nur eine Aufnahme, ist sie aus der Hand geschossen: Ausschnitt und Neigung wandern ein wenig. Der Ausschnitt ist immer größer als der Rahmen,
                        // sonst käme beim Neigen an der Kante der Grund durch.
                        // „Unscharf“ wird nicht nachgeholfen: Diese Aufnahmen sind selbst verwackelt.
                        .scaleEffect(1 + (step > 0 ? 0.1 : 0) + CGFloat(step) * 0.05)
                        .rotationEffect(.degrees(Double(step) * (step % 2 == 0 ? 1.4 : -1.1)))
                        .clipped()
                        .brightness(brightness)
                        .clipped()
                } else {
                    LStyle.card
                }
            }
        } else {
            DemoScreen(head: look.head, whole: whole)
        }
    }
}
