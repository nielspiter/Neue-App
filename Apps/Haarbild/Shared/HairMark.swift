import SwiftUI

/// Zeichen von Haarbild: drei feine, leicht geneigte Striche. Steht im Widget, im App-Symbol und dort, wo ein Foto fehlt.
struct HairMark: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        for index in 0..<3 {
            let x = rect.minX + rect.width * (0.1 + 0.32 * CGFloat(index))
            let bottom = CGPoint(x: x, y: rect.maxY)
            let top = CGPoint(x: x + rect.width * 0.18, y: rect.minY)
            let control = CGPoint(x: x + rect.width * 0.02, y: rect.midY)
            path.move(to: bottom)
            path.addQuadCurve(to: top, control: control)
        }
        return path
    }
}
