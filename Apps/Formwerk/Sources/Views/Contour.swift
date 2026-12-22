import SwiftUI
import PhotoCore

/// Eine Körperlinie als Form: Scheitel oben, Fußsohle unten, Rumpfmitte in der Mitte der Fläche.
struct ContourShape: Shape {
    let outline: BodyOutline

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard outline.points.count > 2 else { return path }
        path.addLines(outline.points.map { Self.place(outline.inBody($0), in: rect) })
        path.closeSubpath()
        return path
    }

    /// Rand oben und unten, damit die dicke Linie nicht angeschnitten wird.
    static let inset: CGFloat = 4

    static func place(_ point: CGPoint, in rect: CGRect) -> CGPoint {
        let height = rect.height - inset * 2
        return CGPoint(x: rect.midX + point.x * height, y: rect.minY + inset + point.y * height)
    }
}

/// Markenzeichen: alle Körperlinien übereinander. Älteste dünn und hell, heute kräftig in der Aktionsfarbe.
struct ContourStack: View {
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Älteste zuerst.
    let outlines: [BodyOutline]
    var draws = true
    @State private var shown: CGFloat = 0

    var body: some View {
        ZStack {
            if outlines.isEmpty {
                if let template = ExampleBody.template {
                    ContourShape(outline: template)
                        .stroke(Ink.lineOld, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, dash: [5, 6]))
                }
            } else {
                ForEach(outlines.indices, id: \.self) { index in
                    line(index)
                }
            }
        }
        .onAppear {
            if reduceMotion || !draws { shown = 1 } else { withAnimation(.easeInOut(duration: 1.1)) { shown = 1 } }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(outlines.isEmpty ? T("contour.a11y.empty") : T("contour.a11y", outlines.count))
    }

    @ViewBuilder
    private func line(_ index: Int) -> some View {
        let isNewest = index == outlines.count - 1
        if isNewest {
            ContourShape(outline: outlines[index])
                .trim(from: 0, to: shown)
                .stroke(theme.accent, style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
        } else {
            ContourShape(outline: outlines[index])
                .stroke(Ink.line(index, of: outlines.count - 1), style: StrokeStyle(lineWidth: index == 0 ? 1 : 1.4, lineJoin: .round))
        }
    }
}

/// Maßlinien an Schultern und Taille mit der Veränderung. Nur zeigen, wenn beide Fotos gleich ausgerichtet sind.
struct ContourMeasures: View {
    let outline: BodyOutline
    let comparison: OutlineComparison

    var body: some View {
        GeometryReader { geo in
            let rect = CGRect(origin: .zero, size: geo.size)
            if let span = outline.shoulders, let change = comparison.shoulders {
                measure(span, change, title: T("measure.shoulders"), in: rect)
            }
            if let span = outline.waist, let change = comparison.waist {
                measure(span, change, title: T("measure.waist"), in: rect)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.large)
        .accessibilityHidden(true)
    }

    private func measure(_ span: BodyOutline.Span, _ change: OutlineComparison.Change, title: String, in rect: CGRect) -> some View {
        let left = ContourShape.place(outline.inBody(CGPoint(x: span.left, y: span.y)), in: rect)
        let right = ContourShape.place(outline.inBody(CGPoint(x: span.right, y: span.y)), in: rect)
        // Die Beschriftung steht rechts neben den Händen, die Maßlinie läuft dorthin aus.
        let labelX = min(rect.midX + rect.height * 0.215, rect.maxX - 74)
        return ZStack(alignment: .topLeading) {
            Path { path in
                path.move(to: left)
                path.addLine(to: right)
                for end in [left, right] {
                    path.move(to: CGPoint(x: end.x, y: end.y - 5))
                    path.addLine(to: CGPoint(x: end.x, y: end.y + 5))
                }
            }
            .stroke(Ink.text, lineWidth: 1)
            Path { path in
                path.move(to: right)
                path.addLine(to: CGPoint(x: labelX - 4, y: right.y))
            }
            .stroke(Ink.sub, style: StrokeStyle(lineWidth: 0.8, dash: [2, 3]))
            VStack(alignment: .leading, spacing: 0) {
                Text(title).font(.caption).foregroundStyle(Ink.sub)
                Text(change.text).font(.wide(.subheadline, .semibold)).monospacedDigit().foregroundStyle(Ink.text)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .frame(width: max(rect.maxX - labelX, 40), alignment: .leading)
            .position(x: labelX + max(rect.maxX - labelX, 40) / 2, y: right.y)
        }
    }
}

/// Foto, so verschoben und vergrößert, dass der Körper immer gleich groß an derselben Stelle steht.
/// Ohne Linie (Körper nicht gefunden) füllt das Foto die Fläche.
struct AlignedPhoto: View {
    let image: UIImage?
    let outline: BodyOutline?

    static let bodyShare: CGFloat = 0.9

    /// Rahmen des ganzen Fotos in einer Fläche der Größe `size`.
    static func frame(for outline: BodyOutline, in size: CGSize) -> CGRect {
        let height = size.height * bodyShare / CGFloat(max(outline.bodyHeight, 0.05))
        let top = size.height * (1 - bodyShare) / 2 - CGFloat(outline.top) * height
        return CGRect(x: size.width / 2 - CGFloat(outline.axis) * height, y: top, width: height * CGFloat(outline.aspect), height: height)
    }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Ink.hair
                if let image {
                    if let outline, !outline.isCutOff {
                        let frame = Self.frame(for: outline, in: geo.size)
                        Image(uiImage: image)
                            .resizable()
                            .frame(width: frame.width, height: frame.height)
                            .position(x: frame.midX, y: frame.midY)
                    } else {
                        Image(uiImage: image).resizable().scaledToFill()
                            .frame(width: geo.size.width, height: geo.size.height)
                    }
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
            .clipped()
        }
    }
}

/// Foto mit der gefundenen Körperlinie darüber (Ergebnis-Seite).
struct PhotoWithContour: View {
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let image: UIImage
    let outline: BodyOutline?
    @State private var shown: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            let aspect = image.size.width / max(image.size.height, 1)
            // Wie `scaledToFill`: das Foto deckt die Fläche, der Rest wird mittig abgeschnitten.
            let height = max(geo.size.height, geo.size.width / max(aspect, 0.01))
            let origin = CGPoint(x: (geo.size.width - height * aspect) / 2, y: (geo.size.height - height) / 2)
            ZStack {
                Image(uiImage: image).resizable().scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                if let outline {
                    Path { path in
                        path.addLines(outline.points.map { CGPoint(x: origin.x + $0.x * height, y: origin.y + $0.y * height) })
                        path.closeSubpath()
                    }
                    .trim(from: 0, to: shown)
                    .stroke(theme.accent, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                    .onAppear {
                        if reduceMotion { shown = 1 } else { withAnimation(.easeInOut(duration: 1.2)) { shown = 1 } }
                    }
                }
            }
            .clipped()
        }
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityHidden(true)
    }
}

/// Foto eines gespeicherten Check-ins, die Fläche füllend.
struct CheckInPhoto: View {
    let checkIn: CheckIn
    var cornerRadius: CGFloat = 12

    var body: some View {
        Ink.hair
            .overlay {
                if let image = PhotoCache.shared.image(for: checkIn) {
                    Image(uiImage: image).resizable().scaledToFill()
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .accessibilityHidden(true)
    }
}
