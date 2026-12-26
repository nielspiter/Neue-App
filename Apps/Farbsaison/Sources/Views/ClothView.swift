import SwiftUI
import PhotoCore

/// Umgelegtes Tuch für das eigene Foto: Farbe, weiche Falten vom Hals nach unten und feines Gewebe.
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
/// Ohne Foto ein Beispielmensch, sichtbar als „Beispielbild“ gekennzeichnet.
struct DrapeStage: View {
    let photo: UIImage?
    let face: FaceSpot?
    let size: CGSize
    let color: UInt32
    var other: UInt32? = nil
    /// Abstand des Schilds „Beispielbild“ von oben; `nil`, wenn es schon daneben steht.
    var tagTop: CGFloat? = 14
    let label: String

    var body: some View {
        let layout = DrapeLayout(image: photo?.size ?? .zero, view: size, face: face)
        let clothTop = layout.clothTop
        let clothSize = CGSize(width: size.width, height: max(1, size.height - clothTop))
        ZStack(alignment: .topLeading) {
            if let photo {
                Color(hex: cloths.last ?? color)
                Image(uiImage: photo)
                    .resizable()
                    .frame(width: layout.imageFrame.width, height: layout.imageFrame.height)
                    .offset(x: layout.imageFrame.minX, y: layout.imageFrame.minY)
                cloth(size: clothSize, center: layout.clothCenter).offset(y: clothTop)
            } else {
                SampleFace(colors: cloths, size: size)
                if let tagTop { SampleTag().padding(.leading, Ink.margin).padding(.top, tagTop) }
            }
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
        .clipped()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
    }

    /// Farben auf dem Tuch, von links nach rechts.
    private var cloths: [UInt32] {
        if let other { return [other, color] }
        return [color]
    }

    private func cloth(size: CGSize, center: CGFloat) -> some View {
        // Der Ausschnitt ragt oben über die Fläche hinaus, deshalb ist die Maske höher als das Tuch.
        ZStack(alignment: .bottom) {
            ForEach(Array(cloths.enumerated()), id: \.offset) { index, hex in
                // Jede Farbe beginnt an ihrer Kante und reicht bis rechts; die nächste liegt darüber. So bleibt keine Fuge.
                let start = size.width * CGFloat(index) / CGFloat(cloths.count)
                ClothView(color: hex, center: center)
                    .mask(alignment: .bottomTrailing) {
                        Rectangle().frame(width: size.width - start, height: size.height * 2)
                    }
            }
        }
        .frame(width: size.width, height: size.height)
        .compositingGroup()
        .shadow(color: .black.opacity(0.22), radius: 7, y: -1)
        .animation(.easeInOut(duration: 0.2), value: cloths)
    }
}

/// Zweimal dasselbe Gesicht, jedes mit einer anderen Farbe: Nur der Stoff unterscheidet sich, das Gesicht nie.
struct FaceTwice: View {
    let photo: UIImage?
    let face: FaceSpot?
    let colors: [UInt32]
    let size: CGSize
    var gap: CGFloat = 2
    var tagTop: CGFloat = 14

    var body: some View {
        let half = CGSize(width: max(1, (size.width - gap) / 2), height: size.height)
        HStack(spacing: gap) {
            ForEach(Array(colors.prefix(2).enumerated()), id: \.offset) { index, color in
                DrapeStage(photo: photo, face: face, size: half, color: color, tagTop: index == 0 ? tagTop : nil, label: "")
            }
        }
        .accessibilityHidden(true)
    }
}
