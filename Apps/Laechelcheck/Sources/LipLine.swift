import CoreGraphics
import SwiftUI
import UIKit

/// Äußerer Lippenrand: Ober- und Unterkante von Mundwinkel zu Mundwinkel, an gleich verteilten Stellen (0 bis 1 im Foto).
/// So gehört Punkt für Punkt dieselbe Stelle zweier Fotos zusammen.
struct LipLine: Equatable, Sendable {
    static let steps = 17
    var upper: [CGPoint]
    var lower: [CGPoint]

    var points: [CGPoint] { upper + lower }

    init(left: CGFloat, right: CGFloat, upper: [CGFloat], lower: [CGFloat]) {
        func line(_ heights: [CGFloat]) -> [CGPoint] {
            let last = CGFloat(max(heights.count - 1, 1))
            return heights.enumerated().map { index, y in
                CGPoint(x: left + (right - left) * CGFloat(index) / last, y: y)
            }
        }
        self.upper = line(upper)
        self.lower = line(lower)
    }

    /// Aus dem geschlossenen Umriss, wie ihn das iPhone im Foto findet.
    init?(contour: [CGPoint]) {
        guard contour.count > 2,
              let left = contour.min(by: { $0.x < $1.x }),
              let right = contour.max(by: { $0.x < $1.x }),
              right.x - left.x > 0.01 else { return nil }
        var top: [CGFloat] = [left.y]
        var bottom: [CGFloat] = [left.y]
        for step in 1..<(Self.steps - 1) {
            let x = left.x + (right.x - left.x) * CGFloat(step) / CGFloat(Self.steps - 1)
            let heights = Self.crossings(contour, at: x)
            guard let low = heights.min(), let high = heights.max() else { return nil }
            top.append(low)
            bottom.append(high)
        }
        top.append(right.y)
        bottom.append(right.y)
        self.init(left: left.x, right: right.x, upper: top, lower: bottom)
    }

    /// Höhen, in denen der Umriss die senkrechte Linie bei `x` schneidet.
    private static func crossings(_ contour: [CGPoint], at x: CGFloat) -> [CGFloat] {
        var heights: [CGFloat] = []
        for index in contour.indices {
            let a = contour[index]
            let b = contour[(index + 1) % contour.count]
            guard a.x != b.x, min(a.x, b.x) <= x, max(a.x, b.x) >= x else { continue }
            let share = (x - a.x) / (b.x - a.x)
            heights.append(a.y + (b.y - a.y) * share)
        }
        return heights
    }

    /// Für ein gespiegelt gezeigtes Foto.
    var mirrored: LipLine {
        var copy = self
        copy.upper = upper.reversed().map { CGPoint(x: 1 - $0.x, y: $0.y) }
        copy.lower = lower.reversed().map { CGPoint(x: 1 - $0.x, y: $0.y) }
        return copy
    }

    /// In Punkten, wenn das ganze Foto den Rahmen `frame` füllt.
    func placed(in frame: CGRect) -> LipLine {
        func place(_ point: CGPoint) -> CGPoint {
            CGPoint(x: frame.minX + point.x * frame.width, y: frame.minY + point.y * frame.height)
        }
        var copy = self
        copy.upper = upper.map(place)
        copy.lower = lower.map(place)
        return copy
    }

    /// Verschieben, gleichmäßig vergrößern und drehen, bis dieser Mund möglichst genau auf dem anderen liegt (kleinste
    /// Quadrate). Nie verzerrt. Unglaubwürdige Ergebnisse lassen das Foto, wie es ist.
    func aligned(to other: LipLine) -> CGAffineTransform {
        let from = points, to = other.points
        guard from.count == to.count, !from.isEmpty else { return .identity }
        let a = Self.middle(from), b = Self.middle(to)
        var size: CGFloat = 0, straight: CGFloat = 0, turned: CGFloat = 0
        for (p, q) in zip(from, to) {
            let px = p.x - a.x, py = p.y - a.y
            let qx = q.x - b.x, qy = q.y - b.y
            size += px * px + py * py
            straight += px * qx + py * qy
            turned += px * qy - py * qx
        }
        guard size > 0 else { return .identity }
        let c = straight / size, s = turned / size
        let scale = (c * c + s * s).squareRoot()
        guard scale > 0.5, scale < 2, abs(s) < scale * 0.35, c > 0 else { return .identity }
        let tx = b.x - (c * a.x - s * a.y)
        let ty = b.y - (s * a.x + c * a.y)
        return CGAffineTransform(a: c, b: s, c: -s, d: c, tx: tx, ty: ty)
    }

    static func middle(_ points: [CGPoint]) -> CGPoint {
        var x: CGFloat = 0, y: CGFloat = 0
        for point in points {
            x += point.x
            y += point.y
        }
        let count = CGFloat(max(points.count, 1))
        return CGPoint(x: x / count, y: y / count)
    }
}

/// Weiche Linie genau auf dem Lippenrand, mit spitzen Mundwinkeln.
struct LipOutline: Shape {
    /// In Punkten der Fläche.
    let lips: LipLine

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard let start = lips.upper.first else { return path }
        path.move(to: start)
        Self.add(lips.upper, to: &path)
        Self.add(lips.lower.reversed(), to: &path)
        path.closeSubpath()
        return path
    }

    private static func add(_ points: [CGPoint], to path: inout Path) {
        guard points.count > 1 else { return }
        for index in 0..<(points.count - 1) {
            let before = points[max(index - 1, 0)]
            let from = points[index]
            let to = points[index + 1]
            let after = points[min(index + 2, points.count - 1)]
            let first = CGPoint(x: from.x + (to.x - before.x) / 6, y: from.y + (to.y - before.y) / 6)
            let second = CGPoint(x: to.x - (after.x - from.x) / 6, y: to.y - (after.y - from.y) / 6)
            path.addCurve(to: to, control1: first, control2: second)
        }
    }
}

/// Lage zweier Fotos im Schieberegler und untereinander auf „Heute“: das neue wie in jedem Streifen, das frühere so, dass beide Münder aufeinander liegen.
struct PairPlacement {
    let oldSize: CGSize
    let newSize: CGSize
    let old: CGAffineTransform
    let new: CGAffineTransform

    /// - Parameter isClose: Der Mund füllt den Streifen so weit, wie die Zähne ganz zu sehen bleiben (`StripCrop.pairShare`).
    init(old before: SmilePicture, new after: SmilePicture, strip: CGSize, isClose: Bool = false) {
        let oldFrame: CGRect, newFrame: CGRect
        if isClose {
            let oldMouth: CGRect? = before.look.mouth ?? before.look.lips?.box
            let newMouth: CGRect? = after.look.mouth ?? after.look.lips?.box
            let share: CGFloat = min(StripCrop.pairShare(image: before.image.size, mouth: oldMouth, strip: strip),
                                     StripCrop.pairShare(image: after.image.size, mouth: newMouth, strip: strip))
            oldFrame = StripCrop.closeFrame(image: before.image.size, mouth: oldMouth, strip: strip, share: share, lift: StripCrop.pairLift(strip))
            newFrame = StripCrop.closeFrame(image: after.image.size, mouth: newMouth, strip: strip, share: share, lift: StripCrop.pairLift(strip))
        } else {
            oldFrame = StripCrop.frame(image: before.image.size, mouth: before.look.mouth, strip: strip)
            newFrame = StripCrop.frame(image: after.image.size, mouth: after.look.mouth, strip: strip)
        }
        var fit = CGAffineTransform.identity
        var pivot = CGPoint(x: strip.width / 2, y: strip.height / 2)
        if let from = before.look.lips?.placed(in: oldFrame), let to = after.look.lips?.placed(in: newFrame) {
            fit = from.aligned(to: to)
            pivot = LipLine.middle(to.points)
        }
        let oldBase = CGAffineTransform(translationX: oldFrame.minX, y: oldFrame.minY).concatenating(fit)
        let newBase = CGAffineTransform(translationX: newFrame.minX, y: newFrame.minY)
        // Beide gemeinsam etwas größer, bis nirgends ein leerer Rand bleibt.
        var zoom = CGAffineTransform.identity
        for step in 0...25 {
            zoom = Self.zoom(1 + CGFloat(step) * 0.02, around: pivot)
            let isOldFull = Self.covers(strip, size: oldFrame.size, transform: oldBase.concatenating(zoom))
            let isNewFull = Self.covers(strip, size: newFrame.size, transform: newBase.concatenating(zoom))
            if isOldFull, isNewFull { break }
        }
        oldSize = oldFrame.size
        newSize = newFrame.size
        old = oldBase.concatenating(zoom)
        new = newBase.concatenating(zoom)
    }

    private static func zoom(_ scale: CGFloat, around pivot: CGPoint) -> CGAffineTransform {
        CGAffineTransform(a: scale, b: 0, c: 0, d: scale, tx: pivot.x * (1 - scale), ty: pivot.y * (1 - scale))
    }

    static func covers(_ strip: CGSize, size: CGSize, transform: CGAffineTransform) -> Bool {
        let back = transform.inverted()
        let area = CGRect(origin: .zero, size: size).insetBy(dx: -0.5, dy: -0.5)
        let corners = [CGPoint.zero, CGPoint(x: strip.width, y: 0), CGPoint(x: 0, y: strip.height), CGPoint(x: strip.width, y: strip.height)]
        return corners.allSatisfy { area.contains($0.applying(back)) }
    }
}

extension Sample {
    /// Lippenrand der Beispielfotos, an den Bildern gemessen: In einem reinen Mund-Ausschnitt findet das iPhone kein Gesicht.
    var lips: LipLine? {
        switch self {
        case .first:
            return LipLine(left: 0.3200, right: 0.9143,
                           upper: [0.372, 0.350, 0.339, 0.335, 0.337, 0.342, 0.346, 0.350, 0.353, 0.354, 0.355, 0.357, 0.360, 0.368, 0.378, 0.392, 0.405],
                           lower: [0.372, 0.486, 0.581, 0.655, 0.708, 0.744, 0.765, 0.776, 0.780, 0.776, 0.766, 0.747, 0.716, 0.670, 0.604, 0.516, 0.405])
        case .second:
            return LipLine(left: 0.2957, right: 0.9329,
                           upper: [0.363, 0.351, 0.336, 0.324, 0.320, 0.321, 0.326, 0.329, 0.331, 0.329, 0.324, 0.319, 0.318, 0.322, 0.332, 0.347, 0.356],
                           lower: [0.363, 0.498, 0.604, 0.682, 0.737, 0.772, 0.793, 0.804, 0.807, 0.805, 0.795, 0.777, 0.745, 0.693, 0.615, 0.505, 0.356])
        case .fourth:
            return LipLine(left: 0.3143, right: 0.9264,
                           upper: [0.366, 0.343, 0.332, 0.325, 0.320, 0.316, 0.313, 0.312, 0.312, 0.314, 0.317, 0.320, 0.323, 0.323, 0.325, 0.330, 0.348],
                           lower: [0.366, 0.492, 0.590, 0.661, 0.709, 0.739, 0.755, 0.764, 0.767, 0.766, 0.760, 0.746, 0.719, 0.672, 0.599, 0.493, 0.348])
        case .today:
            return LipLine(left: 0.3143, right: 0.9443,
                           upper: [0.348, 0.338, 0.321, 0.305, 0.297, 0.295, 0.298, 0.305, 0.311, 0.315, 0.318, 0.319, 0.321, 0.325, 0.334, 0.347, 0.362],
                           lower: [0.348, 0.480, 0.586, 0.666, 0.724, 0.762, 0.787, 0.800, 0.805, 0.802, 0.792, 0.774, 0.742, 0.693, 0.618, 0.511, 0.362])
        default:
            return nil
        }
    }

    /// Lippenrand, wenn das Foto eines der Beispiele aus der Reihe ist.
    static func lips(of photo: Data) -> LipLine? {
        let measured: [Sample] = [.first, .second, .fourth, .today]
        return measured.first { $0.data == photo }?.lips
    }
}
