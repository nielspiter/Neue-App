import SwiftUI

/// Markenzeichen „Bewegungsbogen“: ein Satz als Bogen über die ganze Breite. `height` (0–1) ist der Anteil der Höhe.
/// Gemeinsam für App und Sperrbildschirm-Anzeige.
struct MotionArcShape: Shape {
    var height: Double

    var animatableData: Double {
        get { height }
        set { height = newValue }
    }

    func path(in rect: CGRect) -> Path {
        // Rand, damit runde Enden und dicke Striche nicht abgeschnitten werden.
        let inset: CGFloat = 5
        let left = rect.minX + inset
        let right = rect.maxX - inset
        let base = rect.maxY - inset
        let peak = max(0, rect.height - 2 * inset) * CGFloat(min(max(height, 0), 1))
        // Bei einer kubischen Kurve liegt der Scheitel auf drei Vierteln der Griffhöhe.
        let handle = peak / 0.75
        let lean = (right - left) * 0.18
        var path = Path()
        path.move(to: CGPoint(x: left, y: base))
        path.addCurve(to: CGPoint(x: right, y: base),
                      control1: CGPoint(x: left + lean, y: base - handle),
                      control2: CGPoint(x: right - lean, y: base - handle))
        return path
    }
}
