import SwiftUI
import PhotoCore

/// Umgelegtes Tuch: Farbe, weiche Falten vom Hals nach unten und feines Gewebe.
struct ClothView: View {
    let color: UInt32
    var center: CGFloat = 0.5

    var body: some View {
        let shape = DrapeShape(center: center)
        shape
            .fill(Color(hex: color))
            .overlay { ClothFolds(center: center).clipShape(shape) }
            .overlay { Weave().clipShape(shape) }
    }
}

/// Falten als weiche helle und dunkle Bahnen; der Farbton bleibt, nur die Helligkeit spielt.
private struct ClothFolds: View {
    let center: CGFloat
    /// Unterkante links und rechts (Anteil der Breite), Deckkraft, hell oder dunkel.
    private struct Fold {
        let from: CGFloat
        let to: CGFloat
        let opacity: Double
        let isLight: Bool
    }

    private static let folds: [Fold] = [
        Fold(from: 0.08, to: 0.22, opacity: 0.13, isLight: false),
        Fold(from: 0.29, to: 0.37, opacity: 0.11, isLight: true),
        Fold(from: 0.42, to: 0.48, opacity: 0.10, isLight: false),
        Fold(from: 0.54, to: 0.60, opacity: 0.11, isLight: true),
        Fold(from: 0.64, to: 0.73, opacity: 0.12, isLight: false),
        Fold(from: 0.84, to: 0.95, opacity: 0.10, isLight: true)
    ]

    var body: some View {
        Canvas { context, size in
            context.addFilter(.blur(radius: 9))
            let neck = size.width * min(max(center, 0.3), 0.7)
            for fold in Self.folds {
                let left = size.width * fold.from
                let right = size.width * fold.to
                let top = neck + (left - neck) * 0.42
                var path = Path()
                path.move(to: CGPoint(x: top, y: 20))
                path.addQuadCurve(to: CGPoint(x: left, y: size.height), control: CGPoint(x: (top + left) / 2 - 4, y: size.height * 0.45))
                path.addLine(to: CGPoint(x: right, y: size.height))
                path.addQuadCurve(to: CGPoint(x: top + 10, y: 24), control: CGPoint(x: (top + right) / 2 + 6, y: size.height * 0.45))
                path.closeSubpath()
                let shade: Color = fold.isLight ? .white : .black
                context.fill(path, with: .color(shade.opacity(fold.opacity)))
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Das eigene Foto mit einem Tuch unter dem Kinn; `other` liegt links daneben zum Vergleichen.
struct DrapeStage: View {
    let photo: UIImage?
    let face: FaceSpot?
    let size: CGSize
    let color: UInt32
    var other: UInt32? = nil
    let label: String

    var body: some View {
        let layout = DrapeLayout(image: photo?.size ?? .zero, view: size, face: face)
        let clothTop = photo == nil ? size.height * 0.66 : layout.clothTop
        let clothSize = CGSize(width: size.width, height: max(1, size.height - clothTop))
        ZStack(alignment: .topLeading) {
            if let photo {
                Color(hex: color)
                Image(uiImage: photo)
                    .resizable()
                    .frame(width: layout.imageFrame.width, height: layout.imageFrame.height)
                    .offset(x: layout.imageFrame.minX, y: layout.imageFrame.minY)
            } else {
                Ink.second
                placeholder(clothTop: clothTop)
            }
            cloth(size: clothSize, center: layout.clothCenter).offset(y: clothTop)
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .clipped()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
    }

    /// Ohne Foto: ein gestricheltes Oval zeigt, wo das eigene Gesicht hinkommt. Kein gezeichnetes Gesicht.
    private func placeholder(clothTop: CGFloat) -> some View {
        let height = max(1, clothTop * 0.66)
        return Ellipse()
            .strokeBorder(Ink.quiet, style: StrokeStyle(lineWidth: 1.2, dash: [4, 4]))
            .frame(width: height * 0.74, height: height)
            .overlay {
                Text(T("drape.yourface")).quietText(15).multilineTextAlignment(.center).padding(24)
                    .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            }
            .position(x: size.width / 2, y: clothTop - height / 2 + 6)
            .frame(width: size.width, height: clothTop + 40)
    }

    private func cloth(size: CGSize, center: CGFloat) -> some View {
        // Der Ausschnitt ragt oben über die Fläche hinaus, deshalb ist die Maske höher als das Tuch.
        ZStack(alignment: .bottom) {
            ClothView(color: color, center: center)
            if let other {
                ClothView(color: other, center: center)
                    .mask(alignment: .bottomLeading) {
                        Rectangle().frame(width: size.width / 2, height: size.height * 2)
                    }
            }
        }
        .frame(width: size.width, height: size.height)
        .compositingGroup()
        .shadow(color: .black.opacity(0.22), radius: 7, y: -1)
        .animation(.easeInOut(duration: 0.2), value: color)
    }
}
