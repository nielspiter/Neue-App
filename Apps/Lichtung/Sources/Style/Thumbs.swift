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

    /// Weiche Verläufe wie in den Entwürfen (keine echten Fotos).
    static let palettes: [[UInt32]] = [
        [0x9CC3E6, 0xE9D6B8, 0xC7A47E], [0xF4D6C7, 0xD88E7A, 0x7B5148], [0xB9D7C6, 0x6E9C84, 0x3F5E4E],
        [0xD9DDE8, 0x8E97B5, 0x4A5172], [0xF2E3B3, 0xE0B464, 0x9C6B2E], [0xCFE3F3, 0x87A9C9, 0x55708F],
        [0xEAD1DC, 0xC27C98, 0x6E3E54]
    ]

    static func color(_ hex: UInt32) -> Color {
        Color(red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }

    var body: some View {
        if look.head.isEmpty {
            let colors = Self.palettes[((look.palette % Self.palettes.count) + Self.palettes.count) % Self.palettes.count]
            GeometryReader { geo in
                ZStack {
                    LinearGradient(colors: colors.map(Self.color), startPoint: .topLeading, endPoint: .bottom)
                    Path { p in
                        let w = geo.size.width, h = geo.size.height
                        p.move(to: CGPoint(x: 0, y: h * (0.70 - look.tone * 0.12)))
                        p.addQuadCurve(to: CGPoint(x: w, y: h * (0.58 + look.tone * 0.08)),
                                       control: CGPoint(x: w * 0.45, y: h * (0.48 + look.tone * 0.05)))
                        p.addLine(to: CGPoint(x: w, y: h))
                        p.addLine(to: CGPoint(x: 0, y: h))
                        p.closeSubpath()
                    }
                    .fill(Self.color(colors[2]).opacity(0.55))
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
