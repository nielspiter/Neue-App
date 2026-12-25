import SwiftUI
import PhotoCore

/// Die geflieste Wand mit dem Maßband darunter: das Bild der ersten Seite; die Bezahlseite nimmt nur das Band. Die Breite ist genau
/// 4,80 m, die Fliesen sind 60 × 60 cm und vom Boden aus gelegt.
enum WallPen {
    static let width: CGFloat = 4.8
    private static let tile: CGFloat = 0.6

    static func tiles(_ context: GraphicsContext, size: CGSize) {
        context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(AppRecipe.Palette.lime))
        let step = size.width / width * tile
        guard step > 1 else { return }
        var joints = Path()
        for y in stride(from: size.height - step, to: 0, by: -step) {
            joints.addRect(CGRect(x: 0, y: y - 0.5, width: size.width, height: 1))
        }
        for x in stride(from: step, to: size.width - 1, by: step) {
            joints.addRect(CGRect(x: x - 0.5, y: 0, width: 1, height: size.height))
        }
        context.fill(joints, with: .color(AppRecipe.Palette.tickOnLime.opacity(0.5)))
    }

    /// Ein Strich je 10 cm, Zahlen an den vollen Metern.
    static func tape(_ context: GraphicsContext, size: CGSize) {
        context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(AppRecipe.Palette.band))
        let metre = size.width / width
        for index in 1..<48 {
            let length: CGFloat = index % 10 == 0 ? 12 : (index % 5 == 0 ? 9 : 5)
            ScalePen.tick(context, x: CGFloat(index) * metre / 10, y: 0, length: length, color: AppRecipe.Palette.muted)
        }
        for number in 1...4 {
            let text = Text(verbatim: number == 4 ? "4\u{00A0}m" : "\(number)").font(.appFixed(13)).foregroundColor(AppRecipe.Palette.ink)
            context.draw(text, at: CGPoint(x: CGFloat(number) * metre, y: size.height - 9), anchor: .center)
        }
    }
}
