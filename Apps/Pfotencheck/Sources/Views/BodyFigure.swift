import SwiftUI
import PhotoCore

/// Weiche Linie durch gezeichnete Punkte, im Feld 320 x 230.
struct KnotShape: Shape {
    let knots: [BodyLine.Knot]
    let closed: Bool

    func path(in rect: CGRect) -> Path {
        let scale = min(rect.width / BodyLine.size.width, rect.height / BodyLine.size.height)
        let points = knots.map { CGPoint(x: rect.minX + $0.x * scale, y: rect.minY + $0.y * scale) }
        let count = points.count
        guard count > 1 else { return Path() }

        func at(_ index: Int) -> CGPoint {
            closed ? points[(index % count + count) % count] : points[min(max(index, 0), count - 1)]
        }
        func tangent(_ index: Int) -> CGVector {
            let wrapped = closed ? (index % count + count) % count : min(max(index, 0), count - 1)
            if knots[wrapped].corner { return CGVector(dx: 0, dy: 0) }
            let before = at(index - 1), after = at(index + 1)
            let length = max(hypot(after.x - before.x, after.y - before.y), 0.001)
            return CGVector(dx: (after.x - before.x) / length, dy: (after.y - before.y) / length)
        }

        var path = Path()
        path.move(to: points[0])
        for index in 0..<(closed ? count : count - 1) {
            let start = at(index), end = at(index + 1)
            let reach = hypot(end.x - start.x, end.y - start.y) * 0.36
            let out = tangent(index), into = tangent(index + 1)
            path.addCurve(to: end,
                          control1: CGPoint(x: start.x + out.dx * reach, y: start.y + out.dy * reach),
                          control2: CGPoint(x: end.x - into.dx * reach, y: end.y - into.dy * reach))
        }
        if closed { path.closeSubpath() }
        return path
    }
}

/// Zeichen auf der Körperlinie.
struct BodyMark: Identifiable {
    enum Kind: Equatable {
        /// Ein Befund in der Farbe seiner Dringlichkeit.
        case finding(Urgency)
        /// Gerade ausgewählt.
        case chosen
        /// Antippbare Stelle (Auge, Ohr, Maul, Pfote).
        case target
        /// Diese Woche an der Reihe.
        case due
    }

    let id: String
    let point: CGPoint
    let kind: Kind
    var label: String = ""
}

/// Das Tier als eine ruhige Linie mit Punkten an den Stellen, um die es geht. Das Erkennungszeichen der App.
struct BodyFigure: View {
    let species: Species
    var coat: Coat = .white
    var marks: [BodyMark] = []
    /// Tippen auf einen Befund.
    var onMark: ((BodyMark) -> Void)?
    /// Tippen auf eine beliebige Stelle, Punkt im Feld 320 x 230.
    var onTap: ((CGPoint) -> Void)?

    var body: some View {
        GeometryReader { geo in
            let scale = geo.size.width / BodyLine.size.width
            ZStack(alignment: .topLeading) {
                drawing(scale: scale)
                    .contentShape(Rectangle())
                    .gesture(SpatialTapGesture().onEnded { value in
                        onTap?(CGPoint(x: value.location.x / scale, y: value.location.y / scale))
                    }, including: onTap == nil ? .none : .all)
                    .accessibilityHidden(true)
                ForEach(marks) { mark in
                    markView(mark)
                        .position(x: mark.point.x * scale, y: mark.point.y * scale)
                }
            }
        }
        .aspectRatio(BodyLine.size.width / BodyLine.size.height, contentMode: .fit)
    }

    private func drawing(scale: CGFloat) -> some View {
        let line = BodyLine.of(species)
        let width = max(1.6, 2.4 * scale)
        let thin = StrokeStyle(lineWidth: max(1.2, 1.7 * scale), lineCap: .round, lineJoin: .round)
        return ZStack(alignment: .topLeading) {
            ForEach(line.behind.indices, id: \.self) { index in
                KnotShape(knots: line.behind[index], closed: true).fill(coat.color)
                KnotShape(knots: line.behind[index], closed: true).fill(Color.black.opacity(0.13))
                KnotShape(knots: line.behind[index], closed: true).stroke(Palette.ink.opacity(0.75), style: thin)
            }
            ForEach(line.strokes.indices, id: \.self) { index in
                KnotShape(knots: line.strokes[index], closed: false).stroke(Palette.ink, style: thin)
            }
            KnotShape(knots: line.outline, closed: true).fill(coat.color)
            ForEach(line.inner.indices, id: \.self) { index in
                KnotShape(knots: line.inner[index], closed: false).stroke(coat.detail.opacity(0.6), style: thin)
            }
            KnotShape(knots: line.outline, closed: true)
                .stroke(Palette.ink, style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
            if let eye = line.eye {
                Circle().fill(coat.detail).frame(width: 7 * scale, height: 7 * scale)
                    .position(x: eye.x * scale, y: eye.y * scale)
            }
            if let nose = line.nose {
                Circle().fill(Palette.ink).frame(width: 8.5 * scale, height: 8.5 * scale)
                    .position(x: (nose.x + 2) * scale, y: nose.y * scale)
            }
        }
    }

    @ViewBuilder
    private func markView(_ mark: BodyMark) -> some View {
        switch mark.kind {
        case .finding(let level):
            if let onMark {
                Button { onMark(mark) } label: {
                    dot(level.color, size: 16).frame(width: 44, height: 44).contentShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(mark.label)
            } else {
                dot(level.color, size: 16).accessibilityHidden(true)
            }
        case .chosen:
            dot(Palette.action, size: 20).allowsHitTesting(false).accessibilityHidden(true)
        case .target:
            Circle().fill(Palette.page).overlay(Circle().strokeBorder(Palette.action, lineWidth: 2))
                .frame(width: 13, height: 13)
                .allowsHitTesting(false).accessibilityHidden(true)
        case .due:
            Circle().strokeBorder(coat.isDark ? Color.white : Color(hex: 0x1467C8), style: StrokeStyle(lineWidth: 2, dash: [4, 3]))
                .frame(width: 20, height: 20)
                .allowsHitTesting(false).accessibilityHidden(true)
        }
    }

    private func dot(_ color: Color, size: CGFloat) -> some View {
        Circle().fill(color).frame(width: size, height: size)
            .padding(3)
            .background(Color.white, in: Circle())
    }
}

/// Die Figur auf ihrem Feld, mit Boden unter den Füßen. Oben auf Start, Akte und Bezahlseite.
struct FigureField<Figure: View>: View {
    var maxWidth: CGFloat = 330
    @ViewBuilder let figure: () -> Figure

    var body: some View {
        figure()
            .frame(maxWidth: maxWidth)
            .padding(.horizontal, 24)
            .frame(maxWidth: .infinity)
            // Die Füße (y = 220 von 230) stehen auf der Kante des Feldes.
            .padding(.bottom, -maxWidth * 0.022)
            .background(Palette.field)
    }
}
