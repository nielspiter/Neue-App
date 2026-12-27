import SwiftUI

/// Das Metronom-Zeichen: Gehäuse, Pendel senkrecht und ganz innen. So hat es eingeschaltet keinen schrägen Strich; ausgeschaltet fehlt
/// das Pendel, und genau ein Strich geht quer darüber. Gezeichnet auf 24 Punkte.
struct MetronomeIcon: View {
    var size: CGFloat = 24
    var line: CGFloat = 1.75
    var isOff = false

    var body: some View {
        let style = StrokeStyle(lineWidth: line * size / 24, lineCap: .round, lineJoin: .round)
        ZStack {
            MetronomeCase(hasPendulum: !isOff).stroke(style: style)
            if isOff {
                // Neben dem Strich bleibt ein schmaler Spalt frei, auf jedem Grund.
                MetronomeSlash().stroke(style: StrokeStyle(lineWidth: 5 * size / 24, lineCap: .round)).blendMode(.destinationOut)
                MetronomeSlash().stroke(style: style)
            } else {
                Circle().frame(width: 4.2 * size / 24, height: 4.2 * size / 24).position(x: size / 2, y: 10.4 * size / 24)
            }
        }
        .frame(width: size, height: size)
        .compositingGroup()
        .accessibilityHidden(true)
    }
}

private struct MetronomeCase: Shape {
    let hasPendulum: Bool

    func path(in rect: CGRect) -> Path {
        let k = rect.width / 24
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.minX + x * k, y: rect.minY + y * k) }
        var path = Path()
        path.addLines([p(9.2, 3), p(14.8, 3), p(19.2, 21), p(4.8, 21)])
        path.closeSubpath()
        path.move(to: p(6.1, 16.2))
        path.addLine(to: p(17.9, 16.2))
        if hasPendulum {
            path.move(to: p(12, 6.6))
            path.addLine(to: p(12, 16.2))
        }
        return path
    }
}

private struct MetronomeSlash: Shape {
    func path(in rect: CGRect) -> Path {
        let k = rect.width / 24
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + 3 * k, y: rect.minY + 3.5 * k))
        path.addLine(to: CGPoint(x: rect.minX + 21 * k, y: rect.minY + 20.5 * k))
        return path
    }
}
