import SwiftUI
import UIKit

/// Vorschaubild eines Bildes oder Videos: echtes Bild aus der Mediathek oder (Demo) gezeichnetes Beispiel.
struct AssetThumb: View {
    let item: LibItem
    var contentMode: ContentMode = .fill
    @State private var image: UIImage?
    @Environment(\.displayScale) private var displayScale

    var body: some View {
        GeometryReader { geo in
            ZStack {
                if let demo = item.demo {
                    DemoThumb(look: demo)
                } else if let image {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: contentMode)
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
                } else {
                    LStyle.tint.opacity(0.35)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .clipped()
            .task(id: item.id) {
                guard item.demo == nil, image == nil else { return }
                let side = max(geo.size.width, geo.size.height) * displayScale
                image = await ThumbLoader.image(id: item.id, side: max(120, side))
            }
        }
        .accessibilityHidden(true)
    }
}

/// Gezeichnetes Beispielbild für den Demo-Modus: Screenshot (Papier mit Kopfzeile) oder Foto (Fläche mit Horizont).
struct DemoThumb: View {
    let look: DemoLook

    var body: some View {
        if look.head.isEmpty {
            GeometryReader { geo in
                ZStack {
                    LStyle.tint.opacity(0.45 + look.tone * 0.4)
                    Path { p in
                        p.move(to: CGPoint(x: 0, y: geo.size.height * 0.62))
                        p.addLine(to: CGPoint(x: geo.size.width, y: geo.size.height * (0.42 + look.tone * 0.1)))
                        p.addLine(to: CGPoint(x: geo.size.width, y: geo.size.height))
                        p.addLine(to: CGPoint(x: 0, y: geo.size.height))
                        p.closeSubpath()
                    }
                    .fill(Color(white: 0.25 + look.tone * 0.25))
                }
            }
        } else {
            VStack(alignment: .leading, spacing: 0) {
                Text(look.head)
                    .lFont(.mono(8, .bold))
                    .lineLimit(1)
                    .foregroundStyle(Color(white: 0.1))
                    .padding(.horizontal, 5)
                    .padding(.vertical, 5)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(red: 0.73, green: 0.77, blue: 0.8))
                VStack(alignment: .leading, spacing: 5) {
                    ForEach(0..<6, id: \.self) { i in
                        Rectangle().fill(Color(white: 0.82)).frame(height: 3)
                            .padding(.trailing, CGFloat((i * 13) % 30))
                    }
                }
                .padding(6)
                Spacer(minLength: 0)
            }
            .background(Color.white)
        }
    }
}
